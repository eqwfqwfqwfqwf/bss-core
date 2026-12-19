// Atlas BSS Telemetry Ingest + Multi-Account Sprout Hop Relay Worker (v3)
// Endpoints:
//   GET  /health            -> health check (version: 3, relay: true, debug: true)
//   POST /ingest            -> immutable telemetry chunk ingest (LOGS_KV, 14-day TTL)
//   POST /v1/hop/scout      -> Scout/Twink reports server visit & any spotted sprouts
//   POST /v1/hop/claim      -> Main account atomically claims highest-rarity eligible sprout
//   POST /v1/hop/event      -> Live lifecycle events from Main/Scout (boot, join_fail, farm, popped, err)
//   GET  /v1/hop/status     -> Live room summary (scouts, mains, queue, scanned, claims, popped)
//   GET  /v1/hop/debug      -> Full live room diagnostics (accounts, queue entries, 80-event timeline)

import { DurableObject } from "cloudflare:workers";

const MAX_BODY_BYTES = 98304;
const MAX_CONTENT_CHARS = 85000;
const TTL_SECONDS = 14 * 24 * 60 * 60;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const SID_RE = /^[A-Za-z0-9_-]{8,80}$/;
const FILE_RE = /^(meta\.json|chunk_\d{4}\.jsonl)$/;
const ROOM_RE = /^[A-Za-z0-9_-]{3,40}$/;
const JOB_RE = /^[A-Za-z0-9_-]{8,80}$/;

const SPROUT_TTL_MS = 120 * 1000;
const CLAIM_TTL_MS = 180 * 1000;
const SCOUT_ONLINE_MS = 150 * 1000;   // 2.5 min: tolerates 50-90s mobile Roblox server loads
const MAIN_ONLINE_MS = 180 * 1000;    // 3.0 min: covers long sprout fight + server load
const ACCOUNT_PRUNE_MS = 30 * 60 * 1000;
const FULL_SERVER_HOLD_MS = 6000;     // 6s grace so Scout exits slot 6/6 before Main joins
const VISITED_TTL_MS = 25 * 60 * 1000;
const VISITED_MAX = 320;
const QUEUE_MAX = 40;
const EVENT_LOG_MAX = 80;

async function readBoundedText(request, maxBytes) {
  const cl = Number(request.headers.get("content-length") || "0");
  if (Number.isFinite(cl) && cl > maxBytes) {
    return { tooLarge: true, text: "" };
  }
  if (!request.body) {
    return { tooLarge: false, text: "" };
  }
  const reader = request.body.getReader();
  const chunks = [];
  let total = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > maxBytes) {
        try { await reader.cancel(); } catch (_) {}
        return { tooLarge: true, text: "" };
      }
      chunks.push(value);
    }
  } finally {
    try { reader.releaseLock(); } catch (_) {}
  }
  const merged = new Uint8Array(total);
  let offset = 0;
  for (const c of chunks) {
    merged.set(c, offset);
    offset += c.byteLength;
  }
  return { tooLarge: false, text: new TextDecoder().decode(merged) };
}

function safeShort(val, maxLen) {
  if (val === undefined || val === null) return "";
  return String(val).slice(0, maxLen);
}

export class HopRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.scouts = new Map();       // scoutId -> state object
    this.mains = new Map();        // mainId -> state object
    this.visited = new Map();      // jobId -> seenAtMs (shared anti-collision across scouts)
    this.claimed = new Map();      // jobId -> claimedAtMs
    this.queue = new Map();        // jobId -> sprout entry
    this.events = [];              // newest-last ring buffer (max EVENT_LOG_MAX)
    this.serversScanned = 0;
    this.sproutsFound = 0;
    this.claimsTotal = 0;
    this.joinFailsTotal = 0;
    this.sproutsPoppedTotal = 0;

    ctx.blockConcurrencyWhile(async () => {
      this.ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS sprout_queue (
          job_id TEXT PRIMARY KEY,
          payload TEXT NOT NULL,
          reported_at INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS room_stats (
          k TEXT PRIMARY KEY,
          v INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS room_accounts (
          acc_key TEXT PRIMARY KEY,
          role TEXT NOT NULL,
          payload TEXT NOT NULL,
          last_seen INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS room_events (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          ts INTEGER NOT NULL,
          ev_type TEXT NOT NULL,
          actor TEXT NOT NULL,
          msg TEXT NOT NULL,
          meta TEXT
        );
      `);
      const now = Date.now();
      for (const row of this.ctx.storage.sql.exec("SELECT job_id, payload, reported_at FROM sprout_queue")) {
        if (now - Number(row.reported_at) < SPROUT_TTL_MS) {
          try {
            const parsed = JSON.parse(String(row.payload));
            if (parsed && parsed.jobId) {
              this.queue.set(String(row.job_id), parsed);
            }
          } catch (_) {}
        }
      }
      for (const row of this.ctx.storage.sql.exec("SELECT k, v FROM room_stats")) {
        const num = Number(row.v) || 0;
        if (row.k === "serversScanned") this.serversScanned = num;
        else if (row.k === "sproutsFound") this.sproutsFound = num;
        else if (row.k === "claimsTotal") this.claimsTotal = num;
        else if (row.k === "joinFailsTotal") this.joinFailsTotal = num;
        else if (row.k === "sproutsPoppedTotal") this.sproutsPoppedTotal = num;
      }
      for (const row of this.ctx.storage.sql.exec("SELECT acc_key, role, payload, last_seen FROM room_accounts")) {
        if (now - Number(row.last_seen) < ACCOUNT_PRUNE_MS) {
          try {
            const parsed = JSON.parse(String(row.payload));
            if (parsed && parsed.id) {
              if (row.role === "scout") this.scouts.set(parsed.id, parsed);
              else if (row.role === "main") this.mains.set(parsed.id, parsed);
            }
          } catch (_) {}
        }
      }
      const evRows = [];
      for (const row of this.ctx.storage.sql.exec(
        "SELECT id, ts, ev_type, actor, msg, meta FROM room_events ORDER BY id DESC LIMIT ?",
        EVENT_LOG_MAX
      )) {
        let metaObj = undefined;
        if (row.meta) {
          try { metaObj = JSON.parse(String(row.meta)); } catch (_) {}
        }
        evRows.push({
          id: Number(row.id) || 0,
          ts: Number(row.ts) || 0,
          type: String(row.ev_type || ""),
          actor: String(row.actor || ""),
          msg: String(row.msg || ""),
          meta: metaObj,
        });
      }
      evRows.reverse();
      this.events = evRows;
    });
  }

  _persistStat(k, v) {
    this.ctx.storage.sql.exec(
      "INSERT INTO room_stats (k, v) VALUES (?, ?) ON CONFLICT(k) DO UPDATE SET v = excluded.v",
      k,
      Math.floor(v)
    );
  }

  _persistAccount(role, rec) {
    const key = `${role}:${rec.id}`;
    this.ctx.storage.sql.exec(
      "INSERT INTO room_accounts (acc_key, role, payload, last_seen) VALUES (?, ?, ?, ?) ON CONFLICT(acc_key) DO UPDATE SET payload = excluded.payload, last_seen = excluded.last_seen",
      key,
      role,
      JSON.stringify(rec),
      rec.lastSeen
    );
  }

  _appendEvent(now, evType, actor, msg, meta) {
    const cleanType = safeShort(evType || "info", 32);
    const cleanActor = safeShort(actor || "unknown", 48);
    const cleanMsg = safeShort(msg || "", 220);
    let metaJson = null;
    if (meta && typeof meta === "object") {
      try {
        const s = JSON.stringify(meta);
        if (s.length <= 600) metaJson = s;
      } catch (_) {}
    }
    this.ctx.storage.sql.exec(
      "INSERT INTO room_events (ts, ev_type, actor, msg, meta) VALUES (?, ?, ?, ?, ?)",
      now,
      cleanType,
      cleanActor,
      cleanMsg,
      metaJson
    );
    this.events.push({
      ts: now,
      type: cleanType,
      actor: cleanActor,
      msg: cleanMsg,
      meta: metaJson ? JSON.parse(metaJson) : undefined,
    });
    if (this.events.length > EVENT_LOG_MAX) {
      this.events = this.events.slice(-EVENT_LOG_MAX);
      this.ctx.storage.sql.exec(
        "DELETE FROM room_events WHERE id NOT IN (SELECT id FROM room_events ORDER BY id DESC LIMIT ?)",
        EVENT_LOG_MAX
      );
    }
  }

  _countOnline(map, ttlMs, now) {
    let n = 0;
    for (const rec of map.values()) {
      if (now - (rec.lastSeen || 0) <= ttlMs) n += 1;
    }
    return n;
  }

  _prune(now) {
    let prunedAcc = false;
    for (const [sid, rec] of this.scouts.entries()) {
      if (now - (rec.lastSeen || 0) > ACCOUNT_PRUNE_MS) {
        this.scouts.delete(sid);
        prunedAcc = true;
      }
    }
    for (const [mid, rec] of this.mains.entries()) {
      if (now - (rec.lastSeen || 0) > ACCOUNT_PRUNE_MS) {
        this.mains.delete(mid);
        prunedAcc = true;
      }
    }
    if (prunedAcc) {
      this.ctx.storage.sql.exec("DELETE FROM room_accounts WHERE last_seen < ?", now - ACCOUNT_PRUNE_MS);
    }
    for (const [jid, ts] of this.claimed.entries()) {
      if (now - ts > CLAIM_TTL_MS) this.claimed.delete(jid);
    }
    let deletedQueue = false;
    for (const [jid, entry] of this.queue.entries()) {
      if (now - entry.reportedAt > SPROUT_TTL_MS) {
        this.queue.delete(jid);
        deletedQueue = true;
      }
    }
    if (deletedQueue) {
      this.ctx.storage.sql.exec("DELETE FROM sprout_queue WHERE reported_at < ?", now - SPROUT_TTL_MS);
    }
    for (const [jid, ts] of this.visited.entries()) {
      if (now - ts > VISITED_TTL_MS) this.visited.delete(jid);
    }
    if (this.visited.size > VISITED_MAX) {
      const sorted = Array.from(this.visited.entries()).sort((a, b) => b[1] - a[1]);
      this.visited = new Map(sorted.slice(0, VISITED_MAX));
    }
  }

  async reportScout(data) {
    const now = Date.now();
    this._prune(now);

    const scoutId = safeShort(data.scoutId || "scout", 48);
    const jobId = safeShort(data.jobId || "", 80);
    const placeId = Number(data.placeId) || 1537690962;
    const players = Math.max(0, Math.min(100, Math.floor(Number(data.players) || 0)));
    const maxPlayers = Math.max(1, Math.min(100, Math.floor(Number(data.maxPlayers) || 6)));
    const build = safeShort(data.build || "", 40);

    let isNewServer = false;
    if (JOB_RE.test(jobId)) {
      if (!this.visited.has(jobId)) {
        isNewServer = true;
        this.serversScanned += 1;
        this._persistStat("serversScanned", this.serversScanned);
      }
      this.visited.set(jobId, now);
    }

    const rawSprouts = Array.isArray(data.sprouts) ? data.sprouts : [];
    const cleanSprouts = [];
    for (const sp of rawSprouts.slice(0, 8)) {
      if (sp && typeof sp === "object") {
        const rarity = Math.max(1, Math.min(5, Math.floor(Number(sp.rarity) || 1)));
        const reqBees = Math.max(0, Math.min(50, Math.floor(Number(sp.reqBees) || 0)));
        const field = safeShort(sp.field || "Unknown", 48);
        const rarityName = safeShort(sp.rarityName || "Basic", 24);
        const mondo = sp.mondo === true;
        cleanSprouts.push({ field, rarity, rarityName, reqBees, mondo });
      }
    }

    let queued = false;
    let bestSummary = null;
    if (cleanSprouts.length > 0 && JOB_RE.test(jobId) && !this.claimed.has(jobId)) {
      cleanSprouts.sort((a, b) => b.rarity - a.rarity);
      const best = cleanSprouts[0];
      bestSummary = `${best.rarityName} @ ${best.field}`;
      const existing = this.queue.get(jobId);
      // If Scout itself is holding the final player slot (players >= maxPlayers), hold claim for 6s
      // so Scout has time to teleport OUT before Main tries to TeleportToPlaceInstance into it!
      const isFullNow = players >= maxPlayers;
      const readyAt = isFullNow ? (now + FULL_SERVER_HOLD_MS) : now;
      const entry = {
        jobId,
        placeId,
        players,
        maxPlayers,
        scoutId,
        bestRarity: best.rarity,
        bestRarityName: best.rarityName,
        bestField: best.field,
        sprouts: cleanSprouts,
        reportedAt: now,
        readyAt,
      };
      if (!existing || best.rarity >= existing.bestRarity) {
        if (!existing) {
          this.sproutsFound += 1;
          this._persistStat("sproutsFound", this.sproutsFound);
        }
        this.queue.set(jobId, entry);
        this.ctx.storage.sql.exec(
          "INSERT INTO sprout_queue (job_id, payload, reported_at) VALUES (?, ?, ?) ON CONFLICT(job_id) DO UPDATE SET payload = excluded.payload, reported_at = excluded.reported_at",
          jobId,
          JSON.stringify(entry),
          now
        );
        if (this.queue.size > QUEUE_MAX) {
          const ordered = Array.from(this.queue.values()).sort((a, b) =>
            b.bestRarity !== a.bestRarity ? b.bestRarity - a.bestRarity : b.reportedAt - a.reportedAt
          );
          for (const drop of ordered.slice(QUEUE_MAX)) {
            this.queue.delete(drop.jobId);
            this.ctx.storage.sql.exec("DELETE FROM sprout_queue WHERE job_id = ?", drop.jobId);
          }
        }
        queued = true;
      }
    }

    const prevSc = this.scouts.get(scoutId) || { id: scoutId, scanned: 0, found: 0 };
    const scRec = {
      id: scoutId,
      lastSeen: now,
      jobId: jobId.slice(0, 12),
      players,
      maxPlayers,
      scanned: (prevSc.scanned || 0) + (isNewServer ? 1 : 0),
      found: (prevSc.found || 0) + (queued ? 1 : 0),
      lastSprout: bestSummary || prevSc.lastSprout || null,
      build: build || prevSc.build || "",
    };
    this.scouts.set(scoutId, scRec);
    this._persistAccount("scout", scRec);

    if (queued && bestSummary) {
      this._appendEvent(now, "scout_sprout", scoutId, `Found ${bestSummary} (${players}/${maxPlayers}p, job ${jobId.slice(0, 8)})`, {
        jobId: jobId.slice(0, 12),
        players,
        maxPlayers,
        holdMs: players >= maxPlayers ? FULL_SERVER_HOLD_MS : 0,
        sprouts: cleanSprouts.map((s) => `${s.rarityName}:${s.field}${s.mondo ? "(mondo)" : ""}`).slice(0, 4),
      });
    } else if (isNewServer) {
      this._appendEvent(now, "scout_empty", scoutId, `Scanned empty (${players}/${maxPlayers}p, job ${jobId.slice(0, 8)})`, {
        jobId: jobId.slice(0, 12),
        players,
        maxPlayers,
      });
    }

    const recentVisited = Array.from(this.visited.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 80)
      .map(([jid]) => jid);

    const scoutsOnline = this._countOnline(this.scouts, SCOUT_ONLINE_MS, now);
    const mainsOnline = this._countOnline(this.mains, MAIN_ONLINE_MS, now);

    return {
      ok: true,
      queued,
      isNewServer,
      scoutsOnline,
      mainsOnline,
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
      recentVisited,
    };
  }

  async claimSprout(data) {
    const now = Date.now();
    this._prune(now);

    const mainId = safeShort(data.mainId || "main", 48);
    const curJobId = safeShort(data.curJobId || "", 80);
    const minRarity = Math.max(1, Math.min(5, Math.floor(Number(data.minRarity) || 1)));
    const beeCount = Math.max(0, Math.min(100, Math.floor(Number(data.beeCount) || 50)));
    const build = safeShort(data.build || "", 40);
    const phase = safeShort(data.phase || "polling", 64);
    const popped = Math.max(0, Math.floor(Number(data.popped) || 0));
    const blockedArr = Array.isArray(data.blockedFields) ? data.blockedFields.map((x) => String(x)).slice(0, 16) : [];
    const blockedSet = new Set(blockedArr);

    const prevMain = this.mains.get(mainId) || { id: mainId, claims: 0 };
    const mainRec = {
      id: mainId,
      lastSeen: now,
      jobId: curJobId.slice(0, 12),
      beeCount,
      minRarity,
      blockedFields: blockedArr,
      phase,
      popped: Math.max(popped, prevMain.popped || 0),
      claims: prevMain.claims || 0,
      lastClaim: prevMain.lastClaim || null,
      lastEvent: prevMain.lastEvent || "poll",
      build: build || prevMain.build || "",
    };

    const candidates = [];
    let heldCount = 0;
    let filteredByBossOrBees = 0;
    for (const entry of this.queue.values()) {
      if (entry.jobId === curJobId || this.claimed.has(entry.jobId)) continue;
      if (Number(entry.readyAt || 0) > now) {
        heldCount += 1;
        continue;
      }
      const eligibleSprouts = (entry.sprouts || []).filter(
        (sp) =>
          sp.rarity >= minRarity &&
          sp.reqBees <= beeCount &&
          !blockedSet.has(sp.field) &&
          !(sp.mondo === true && sp.field === "Mountain Top Field")
      );
      if (eligibleSprouts.length === 0) {
        filteredByBossOrBees += 1;
        continue;
      }
      eligibleSprouts.sort((a, b) => b.rarity - a.rarity);
      candidates.push({ entry, best: eligibleSprouts[0] });
    }

    const scoutsOnline = this._countOnline(this.scouts, SCOUT_ONLINE_MS, now);

    if (candidates.length === 0) {
      this.mains.set(mainId, mainRec);
      this._persistAccount("main", mainRec);
      const mainsOnline = this._countOnline(this.mains, MAIN_ONLINE_MS, now);
      return {
        ok: true,
        found: false,
        heldCount,
        filteredCount: filteredByBossOrBees,
        scoutsOnline,
        mainsOnline,
        queueSize: this.queue.size,
        serversScanned: this.serversScanned,
        sproutsFound: this.sproutsFound,
        claimsTotal: this.claimsTotal,
      };
    }

    // Prefer non-full servers first, then highest rarity, then freshest report
    candidates.sort((a, b) => {
      const aFull = (a.entry.players || 0) >= (a.entry.maxPlayers || 6) ? 1 : 0;
      const bFull = (b.entry.players || 0) >= (b.entry.maxPlayers || 6) ? 1 : 0;
      if (aFull !== bFull) return aFull - bFull;
      if (b.best.rarity !== a.best.rarity) return b.best.rarity - a.best.rarity;
      return b.entry.reportedAt - a.entry.reportedAt;
    });

    const chosen = candidates[0];
    this.queue.delete(chosen.entry.jobId);
    this.claimed.set(chosen.entry.jobId, now);
    this.claimsTotal += 1;
    this._persistStat("claimsTotal", this.claimsTotal);
    this.ctx.storage.sql.exec("DELETE FROM sprout_queue WHERE job_id = ?", chosen.entry.jobId);

    const ageSec = Math.max(0, Math.floor((now - chosen.entry.reportedAt) / 1000));
    mainRec.claims = (mainRec.claims || 0) + 1;
    mainRec.lastClaim = `${chosen.best.rarityName} @ ${chosen.best.field} (${chosen.entry.jobId.slice(0, 8)}, ${ageSec}s)`;
    mainRec.lastEvent = "claimed";
    this.mains.set(mainId, mainRec);
    this._persistAccount("main", mainRec);

    this._appendEvent(
      now,
      "main_claim",
      mainId,
      `Claimed ${chosen.best.rarityName} @ ${chosen.best.field} (${chosen.entry.players}/${chosen.entry.maxPlayers}p, age ${ageSec}s, job ${chosen.entry.jobId.slice(0, 8)})`,
      {
        targetJobId: chosen.entry.jobId.slice(0, 12),
        field: chosen.best.field,
        rarityName: chosen.best.rarityName,
        players: chosen.entry.players,
        maxPlayers: chosen.entry.maxPlayers,
        ageSec,
      }
    );

    const mainsOnline = this._countOnline(this.mains, MAIN_ONLINE_MS, now);
    return {
      ok: true,
      found: true,
      target: {
        placeId: chosen.entry.placeId,
        jobId: chosen.entry.jobId,
        field: chosen.best.field,
        rarity: chosen.best.rarity,
        rarityName: chosen.best.rarityName,
        players: chosen.entry.players,
        maxPlayers: chosen.entry.maxPlayers,
        ageSec,
        scoutId: chosen.entry.scoutId,
      },
      scoutsOnline,
      mainsOnline,
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
    };
  }

  async recordEvent(data) {
    const now = Date.now();
    this._prune(now);

    const role = data.role === "scout" ? "scout" : "main";
    const actorId = safeShort(data.actorId || (role === "scout" ? "scout" : "main"), 48);
    const evType = safeShort(data.type || "info", 32);
    const msg = safeShort(data.msg || "", 220);
    const jobId = safeShort(data.jobId || "", 80);
    const build = safeShort(data.build || "", 40);
    const meta = (data.meta && typeof data.meta === "object") ? data.meta : undefined;

    if (evType === "main_join_fail") {
      this.joinFailsTotal += 1;
      this._persistStat("joinFailsTotal", this.joinFailsTotal);
    } else if (evType === "main_sprout_popped") {
      this.sproutsPoppedTotal += 1;
      this._persistStat("sproutsPoppedTotal", this.sproutsPoppedTotal);
    }

    if (role === "main") {
      const prev = this.mains.get(actorId) || { id: actorId, claims: 0, popped: 0 };
      const rec = {
        ...prev,
        id: actorId,
        lastSeen: now,
        jobId: jobId ? jobId.slice(0, 12) : (prev.jobId || ""),
        phase: safeShort(data.phase || prev.phase || evType, 64),
        lastEvent: `${evType}: ${msg}`.slice(0, 120),
        build: build || prev.build || "",
      };
      if (typeof data.beeCount === "number") rec.beeCount = data.beeCount;
      if (typeof data.popped === "number") rec.popped = Math.max(data.popped, prev.popped || 0);
      if (evType === "main_sprout_popped") rec.popped = (prev.popped || 0) + 1;
      this.mains.set(actorId, rec);
      this._persistAccount("main", rec);
    } else {
      const prev = this.scouts.get(actorId) || { id: actorId, scanned: 0, found: 0 };
      const rec = {
        ...prev,
        id: actorId,
        lastSeen: now,
        jobId: jobId ? jobId.slice(0, 12) : (prev.jobId || ""),
        build: build || prev.build || "",
        lastEvent: `${evType}: ${msg}`.slice(0, 120),
      };
      this.scouts.set(actorId, rec);
      this._persistAccount("scout", rec);
    }

    this._appendEvent(now, evType, actorId, msg, meta);
    return {
      ok: true,
      scoutsOnline: this._countOnline(this.scouts, SCOUT_ONLINE_MS, now),
      mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
      joinFailsTotal: this.joinFailsTotal,
      sproutsPoppedTotal: this.sproutsPoppedTotal,
    };
  }

  async getStatus() {
    const now = Date.now();
    this._prune(now);
    let lastScoutAgoSec = null;
    for (const r of this.scouts.values()) {
      const ago = Math.max(0, Math.floor((now - (r.lastSeen || 0)) / 1000));
      if (lastScoutAgoSec === null || ago < lastScoutAgoSec) lastScoutAgoSec = ago;
    }
    let lastMainAgoSec = null;
    for (const r of this.mains.values()) {
      const ago = Math.max(0, Math.floor((now - (r.lastSeen || 0)) / 1000));
      if (lastMainAgoSec === null || ago < lastMainAgoSec) lastMainAgoSec = ago;
    }
    return {
      ok: true,
      scoutsOnline: this._countOnline(this.scouts, SCOUT_ONLINE_MS, now),
      mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
      joinFailsTotal: this.joinFailsTotal,
      sproutsPoppedTotal: this.sproutsPoppedTotal,
      lastScoutAgoSec,
      lastMainAgoSec,
    };
  }

  async getDebug() {
    const now = Date.now();
    this._prune(now);
    const scouts = Array.from(this.scouts.values())
      .map((r) => ({
        ...r,
        online: (now - (r.lastSeen || 0)) <= SCOUT_ONLINE_MS,
        seenAgoSec: Math.max(0, Math.floor((now - (r.lastSeen || 0)) / 1000)),
      }))
      .sort((a, b) => a.seenAgoSec - b.seenAgoSec);

    const mains = Array.from(this.mains.values())
      .map((r) => ({
        ...r,
        online: (now - (r.lastSeen || 0)) <= MAIN_ONLINE_MS,
        seenAgoSec: Math.max(0, Math.floor((now - (r.lastSeen || 0)) / 1000)),
      }))
      .sort((a, b) => a.seenAgoSec - b.seenAgoSec);

    const queue = Array.from(this.queue.values())
      .map((e) => ({
        jobId: e.jobId.slice(0, 12),
        field: e.bestField,
        rarity: e.bestRarity,
        rarityName: e.bestRarityName,
        players: e.players,
        maxPlayers: e.maxPlayers,
        scoutId: e.scoutId,
        ageSec: Math.max(0, Math.floor((now - (e.reportedAt || now)) / 1000)),
        readyInSec: Math.max(0, Math.ceil((Number(e.readyAt || 0) - now) / 1000)),
        sprouts: e.sprouts,
      }))
      .sort((a, b) => b.rarity - a.rarity || a.ageSec - b.ageSec);

    const events = this.events.slice(-60).reverse().map((ev) => ({
      t: new Date(ev.ts).toISOString(),
      agoSec: Math.max(0, Math.floor((now - ev.ts) / 1000)),
      type: ev.type,
      actor: ev.actor,
      msg: ev.msg,
      meta: ev.meta,
    }));

    return {
      ok: true,
      nowIso: new Date(now).toISOString(),
      scoutsOnline: scouts.filter((s) => s.online).length,
      mainsOnline: mains.filter((m) => m.online).length,
      queueSize: queue.length,
      stats: {
        serversScanned: this.serversScanned,
        sproutsFound: this.sproutsFound,
        claimsTotal: this.claimsTotal,
        joinFailsTotal: this.joinFailsTotal,
        sproutsPoppedTotal: this.sproutsPoppedTotal,
      },
      scouts,
      mains,
      queue,
      events,
    };
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return Response.json({ ok: true, service: "atlas-bss-logs", version: 3, relay: true, debug: true });
    }

    if (request.method === "POST" && url.pathname === "/ingest") {
      if (request.headers.get("x-atlas-ingest") !== "atlas-bss-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }
      const { tooLarge, text } = await readBoundedText(request, MAX_BODY_BYTES);
      if (tooLarge) {
        return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
      }
      let body;
      try {
        body = JSON.parse(text);
      } catch (_) {
        return Response.json({ ok: false, error: "invalid_json" }, { status: 400 });
      }
      if (!body || typeof body !== "object") {
        return Response.json({ ok: false, error: "invalid_payload" }, { status: 400 });
      }
      const sessionDate = String(body.sessionDate || "");
      const sessionId = String(body.sessionId || "");
      const fileName = String(body.fileName || "");
      const content = typeof body.content === "string" ? body.content : "";

      if (!DATE_RE.test(sessionDate) || !SID_RE.test(sessionId) || !FILE_RE.test(fileName)) {
        return Response.json({ ok: false, error: "invalid_metadata" }, { status: 400 });
      }
      if (content.length === 0 || content.length > MAX_CONTENT_CHARS) {
        return Response.json({ ok: false, error: "invalid_content_length" }, { status: 400 });
      }

      const key = `sessions/${sessionDate}/${sessionId}/${fileName}`;
      const existing = await env.LOGS_KV.get(key);
      if (existing !== null) {
        return Response.json({ ok: true, dedup: true, key }, { status: 200 });
      }

      await env.LOGS_KV.put(key, content, {
        expirationTtl: TTL_SECONDS,
      });

      return Response.json({ ok: true, key, bytes: content.length }, { status: 200 });
    }

    // --- Multi-Account Sprout Hop Relay + Live Diagnostics Endpoints ---
    if (url.pathname.startsWith("/v1/hop/")) {
      if (request.headers.get("x-atlas-hop") !== "atlas-hop-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }

      if (request.method === "GET" && (url.pathname === "/v1/hop/status" || url.pathname === "/v1/hop/debug")) {
        const room = String(url.searchParams.get("room") || "").trim().toLowerCase();
        if (!ROOM_RE.test(room)) {
          return Response.json({ ok: false, error: "invalid_room" }, { status: 400 });
        }
        const stub = env.HOP_ROOM.getByName(room);
        const st = url.pathname === "/v1/hop/debug" ? await stub.getDebug() : await stub.getStatus();
        return Response.json({ ...st, room }, { status: 200 });
      }

      if (
        request.method === "POST" &&
        (url.pathname === "/v1/hop/scout" || url.pathname === "/v1/hop/claim" || url.pathname === "/v1/hop/event")
      ) {
        const { tooLarge, text } = await readBoundedText(request, 16384);
        if (tooLarge) {
          return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
        }
        let body;
        try {
          body = JSON.parse(text);
        } catch (_) {
          return Response.json({ ok: false, error: "invalid_json" }, { status: 400 });
        }
        if (!body || typeof body !== "object") {
          return Response.json({ ok: false, error: "invalid_payload" }, { status: 400 });
        }
        const room = String(body.room || "").trim().toLowerCase();
        if (!ROOM_RE.test(room)) {
          return Response.json({ ok: false, error: "invalid_room" }, { status: 400 });
        }
        const stub = env.HOP_ROOM.getByName(room);
        if (url.pathname === "/v1/hop/scout") {
          const res = await stub.reportScout(body);
          return Response.json(res, { status: 200 });
        }
        if (url.pathname === "/v1/hop/event") {
          const res = await stub.recordEvent(body);
          return Response.json(res, { status: 200 });
        }
        const res = await stub.claimSprout(body);
        return Response.json(res, { status: 200 });
      }
    }

    return Response.json({ ok: false, error: "not_found" }, { status: 404 });
  },
};
