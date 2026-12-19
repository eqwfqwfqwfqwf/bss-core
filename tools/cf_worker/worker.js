// Atlas BSS Telemetry Ingest + Multi-Account Sprout Hop Relay + Telegram Remote Control Hub (v4)
// Endpoints:
//   GET  /health            -> health check (version: 4, relay: true, debug: true, tgBot: true)
//   POST /ingest            -> immutable telemetry chunk ingest (LOGS_KV, 14-day TTL)
//   POST /v1/hop/scout      -> Scout/Twink reports server visit, sprouts & receives pending remote commands
//   POST /v1/hop/claim      -> Main account atomically claims highest-rarity eligible sprout
//   POST /v1/hop/event      -> Live lifecycle events from Main/Scout
//   GET  /v1/hop/status     -> Live room summary
//   GET  /v1/hop/debug      -> Full live room diagnostics
//   POST /v1/ctrl/sync      -> Roblox client pushes config/status snapshot & pops pending Telegram commands
//   POST /v1/tg/report      -> Deduplicated Premium-emoji AutoHop report routed through Worker secret TG_BOT_TOKEN
//   POST /tg/webhook        -> Telegram Bot API webhook (protected by X-Telegram-Bot-Api-Secret-Token)

import { DurableObject } from "cloudflare:workers";
import {
  BSS_FIELDS,
  SETTINGS_CATEGORIES,
  findSettingItem,
  renderHome,
  renderSettingsHub,
  renderCategory,
  renderFieldPicker,
  renderPresets,
  renderRoomLog,
  renderSproutReport,
  tgApi,
} from "./tg_ui.js";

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
const SCOUT_ONLINE_MS = 45 * 1000;
const MAIN_ONLINE_MS = 45 * 1000;
const CTRL_ONLINE_MS = 30 * 1000;
const CTRL_TURBO_ONLINE_MS = 45 * 1000;
const ACCOUNT_PRUNE_MS = 30 * 60 * 1000;
const CTRL_PRUNE_MS = 24 * 60 * 60 * 1000;
const CMD_TTL_MS = 5 * 60 * 1000;
const FULL_SERVER_HOLD_MS = 6000;
const REPORT_DEDUP_MS = 30 * 1000;
const VISITED_TTL_MS = 25 * 60 * 1000;
const VISITED_MAX = 320;
const QUEUE_MAX = 40;
const EVENT_LOG_MAX = 80;
const DEFAULT_CTRL_ROOM = "atlas1";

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

function extractUidFromActor(actorId) {
  const s = String(actorId || "");
  const m = s.match(/(\d{4,20})$/);
  return m ? m[1] : s.replace(/[^A-Za-z0-9_-]/g, "").slice(0, 32);
}

export class HopRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.scouts = new Map();
    this.mains = new Map();
    this.ctrlAccounts = new Map(); // uid -> account state + cfg snapshot
    this.botState = new Map();     // k -> v
    this.visited = new Map();
    this.claimed = new Map();
    this.queue = new Map();
    this.events = [];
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
        CREATE TABLE IF NOT EXISTS ctrl_accounts (
          uid TEXT PRIMARY KEY,
          payload TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS ctrl_commands (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          target_uid TEXT NOT NULL,
          payload TEXT NOT NULL,
          created_at INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS bot_state (
          k TEXT PRIMARY KEY,
          v TEXT NOT NULL
        );
      `);
      const now = Date.now();
      for (const row of this.ctx.storage.sql.exec("SELECT job_id, payload, reported_at FROM sprout_queue")) {
        if (now - Number(row.reported_at) < SPROUT_TTL_MS) {
          try {
            const parsed = JSON.parse(String(row.payload));
            if (parsed && parsed.jobId) this.queue.set(String(row.job_id), parsed);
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
      for (const row of this.ctx.storage.sql.exec("SELECT uid, payload, updated_at FROM ctrl_accounts")) {
        if (now - Number(row.updated_at) < CTRL_PRUNE_MS) {
          try {
            const parsed = JSON.parse(String(row.payload));
            if (parsed && parsed.uid) this.ctrlAccounts.set(String(row.uid), parsed);
          } catch (_) {}
        }
      }
      for (const row of this.ctx.storage.sql.exec("SELECT k, v FROM bot_state")) {
        this.botState.set(String(row.k), String(row.v));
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

  _persistBotState(k, v) {
    const valStr = String(v ?? "");
    this.botState.set(k, valStr);
    this.ctx.storage.sql.exec(
      "INSERT INTO bot_state (k, v) VALUES (?, ?) ON CONFLICT(k) DO UPDATE SET v = excluded.v",
      k,
      valStr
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

  _persistCtrlAccount(rec) {
    this.ctrlAccounts.set(rec.uid, rec);
    this.ctx.storage.sql.exec(
      "INSERT INTO ctrl_accounts (uid, payload, updated_at) VALUES (?, ?, ?) ON CONFLICT(uid) DO UPDATE SET payload = excluded.payload, updated_at = excluded.updated_at",
      rec.uid,
      JSON.stringify(rec),
      rec.lastSeen
    );
  }

  _enqueueCommand(targetUid, cmdObj, now) {
    this.ctx.storage.sql.exec(
      "INSERT INTO ctrl_commands (target_uid, payload, created_at) VALUES (?, ?, ?)",
      String(targetUid),
      JSON.stringify(cmdObj),
      now
    );
    // Prune stale commands older than CMD_TTL_MS
    this.ctx.storage.sql.exec("DELETE FROM ctrl_commands WHERE created_at < ?", now - CMD_TTL_MS);
  }

  _popCommandsFor(uid, now) {
    const cutoff = now - CMD_TTL_MS;
    const cmds = [];
    const ids = [];
    for (const row of this.ctx.storage.sql.exec(
      "SELECT id, payload, created_at FROM ctrl_commands WHERE target_uid = ? ORDER BY id ASC LIMIT 25",
      String(uid)
    )) {
      ids.push(Number(row.id));
      if (Number(row.created_at) >= cutoff) {
        try {
          const parsed = JSON.parse(String(row.payload));
          if (parsed && typeof parsed === "object") cmds.push(parsed);
        } catch (_) {}
      }
    }
    if (ids.length > 0) {
      for (const id of ids) {
        this.ctx.storage.sql.exec("DELETE FROM ctrl_commands WHERE id = ?", id);
      }
    }
    return cmds;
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

  _mirrorMainToCtrl(mainId, mainRec, now) {
    const uid = extractUidFromActor(mainId);
    if (!uid) return;
    const prevCtrl = this.ctrlAccounts.get(uid) || { uid, cfg: {}, presets: ["Preset 1"] };
    const nextCfg = { ...(prevCtrl.cfg || {}) };
    nextCfg.autohop = {
      ...(nextCfg.autohop || {}),
      enabled: prevCtrl.hasCtrlSync ? (nextCfg.autohop && nextCfg.autohop.enabled) : true,
      mode: prevCtrl.hasCtrlSync ? ((nextCfg.autohop && nextCfg.autohop.mode) || "Main") : "Main",
    };
    this._persistCtrlAccount({
      ...prevCtrl,
      uid,
      name: prevCtrl.name || "Main",
      shortName: prevCtrl.shortName || "Main",
      role: prevCtrl.hasCtrlSync ? (prevCtrl.role || "Main") : "Main",
      isTurboScout: false,
      isRunning: prevCtrl.isRunning !== false,
      lastSeen: Math.max(now, Number(prevCtrl.lastSeen) || 0),
      jobId: mainRec.jobId || prevCtrl.jobId || "",
      beeCount: Number(mainRec.beeCount) || Number(prevCtrl.beeCount) || 0,
      popped: Math.max(Number(mainRec.popped) || 0, Number(prevCtrl.popped) || 0),
      phase: prevCtrl.hasCtrlSync ? (prevCtrl.phase || mainRec.phase || "") : (mainRec.phase || prevCtrl.phase || "Main"),
      build: mainRec.build || prevCtrl.build || "",
      cfg: nextCfg,
    });
  }

  _listCtrlAccounts(now) {
    // Ensure any live Main accounts in this.mains are mirrored into ctrlAccounts immediately
    for (const [mid, mRec] of this.mains.entries()) {
      const uid = extractUidFromActor(mid);
      if (uid && !this.ctrlAccounts.has(uid)) {
        this._mirrorMainToCtrl(mid, mRec, Number(mRec.lastSeen) || now);
      }
    }
    const out = [];
    for (const rec of this.ctrlAccounts.values()) {
      const ttl = rec.isTurboScout ? CTRL_TURBO_ONLINE_MS : (rec.hasCtrlSync ? CTRL_ONLINE_MS : MAIN_ONLINE_MS);
      const seenAgoSec = Math.max(0, Math.floor((now - (rec.lastSeen || 0)) / 1000));
      out.push({
        ...rec,
        online: (now - (rec.lastSeen || 0)) <= ttl,
        seenAgoSec,
      });
    }
    // Sort: Online FIRST, then Main before Twink/Solo, then highest beeCount
    out.sort((a, b) => {
      if (a.online !== b.online) return a.online ? -1 : 1;
      const aMain = a.role === "Main" ? 1 : 0;
      const bMain = b.role === "Main" ? 1 : 0;
      if (aMain !== bMain) return bMain - aMain;
      return (Number(b.beeCount) || 0) - (Number(a.beeCount) || 0);
    });
    return out;
  }

  async reportScout(data) {
    const now = Date.now();
    this._prune(now);

    const scoutId = safeShort(data.scoutId || "scout", 48);
    const uid = extractUidFromActor(scoutId);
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

    // Mirror Turbo Scout into ctrl_accounts so Telegram panel ALWAYS sees online Twinks!
    if (uid) {
      const prevCtrl = this.ctrlAccounts.get(uid) || { uid, cfg: {}, presets: ["Preset 1"] };
      const nextCfg = { ...(prevCtrl.cfg || {}) };
      nextCfg.autohop = {
        ...(nextCfg.autohop || {}),
        enabled: true,
        mode: "Scout (Twink)",
        turbo: true,
      };
      this._persistCtrlAccount({
        ...prevCtrl,
        uid,
        name: safeShort(data.name || prevCtrl.name || "Twink", 32),
        shortName: safeShort(data.shortName || data.name || prevCtrl.shortName || "Twink", 14),
        role: "Scout (Twink)",
        isTurboScout: true,
        isRunning: true,
        lastSeen: now,
        jobId: jobId.slice(0, 12),
        beeCount: Number(data.beeCount) || Number(prevCtrl.beeCount) || 0,
        scanned: Number(scRec.scanned) || Number(prevCtrl.scanned) || 0,
        phase: bestSummary ? `Turbo Scout · ${bestSummary}` : `Turbo Scout · Srv #${scRec.scanned}`,
        build: build || prevCtrl.build || "",
        cfg: nextCfg,
      });
    }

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

    // Pop any remote Telegram commands queued for this Scout (e.g. wake_full_ui / stop / change role!)
    const commands = uid ? this._popCommandsFor(uid, now) : [];

    const recentVisited = Array.from(this.visited.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 80)
      .map(([jid]) => jid);

    return {
      ok: true,
      queued,
      isNewServer,
      scoutsOnline: this._countOnline(this.scouts, SCOUT_ONLINE_MS, now),
      mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
      recentVisited,
      commands,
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
      this._mirrorMainToCtrl(mainId, mainRec, now);
      return {
        ok: true,
        found: false,
        heldCount,
        filteredCount: filteredByBossOrBees,
        scoutsOnline,
        mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
        queueSize: this.queue.size,
        serversScanned: this.serversScanned,
        sproutsFound: this.sproutsFound,
        claimsTotal: this.claimsTotal,
      };
    }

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
    this._mirrorMainToCtrl(mainId, mainRec, now);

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
      mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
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
      this._mirrorMainToCtrl(actorId, rec, now);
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

  // --- Remote Control Sync from Roblox Full Client (features/tg_remote.lua) ---
  async syncClient(data) {
    const now = Date.now();
    this._prune(now);

    const uid = extractUidFromActor(data.uid || data.userId || "");
    if (!uid) return { ok: false, error: "missing_uid" };

    const prev = this.ctrlAccounts.get(uid) || { uid, cfg: {}, presets: ["Preset 1"] };
    const incomingCfg = (data.cfg && typeof data.cfg === "object") ? data.cfg : null;
    const mergedCfg = incomingCfg ? { ...(prev.cfg || {}), ...incomingCfg } : (prev.cfg || {});
    const ahMode = (mergedCfg.autohop && mergedCfg.autohop.mode) || data.role || prev.role || "Solo";

    const rec = {
      uid,
      name: safeShort(data.name || prev.name || `Acc_${uid.slice(-4)}`, 32),
      shortName: safeShort(data.shortName || data.name || prev.shortName || `Acc_${uid.slice(-4)}`, 14),
      role: safeShort(ahMode, 24),
      isTurboScout: false,
      hasCtrlSync: true,
      isRunning: data.isRunning !== false,
      beeCount: Number(data.beeCount) || Number(prev.beeCount) || 0,
      honey: Number(data.honey) || 0,
      bagPct: Number(data.bagPct) || 0,
      curField: safeShort(data.curField || "", 40),
      phase: safeShort(data.phase || data.lastStatus || "", 64),
      configName: safeShort(data.configName || prev.configName || "Preset 1", 40),
      presets: Array.isArray(data.presets) ? data.presets.slice(0, 20).map((x) => safeShort(x, 40)) : (prev.presets || ["Preset 1"]),
      jobId: safeShort(data.jobId || "", 12),
      build: safeShort(data.build || prev.build || "", 40),
      lastSeen: now,
      cfg: mergedCfg,
    };
    this._persistCtrlAccount(rec);

    const commands = this._popCommandsFor(uid, now);
    return {
      ok: true,
      ownerBound: this.botState.has("owner_chat_id"),
      commands,
    };
  }

  // --- Deduplicated Premium AutoHop Report (POST /v1/tg/report) ---
  async sendCloudReport(data) {
    const now = Date.now();
    const ownerChatId = this.botState.get("owner_chat_id");
    if (!ownerChatId) {
      return { ok: false, error: "send_start_to_bot" };
    }
    const isManual = data.isManual === true;
    const mode = String(data.mode || "Main");
    const uid = extractUidFromActor(data.uid || data.userId || "global");

    if (!isManual) {
      if (mode === "Scout (Twink)") {
        return { ok: true, dedup: true, reason: "scout_skipped" };
      }
      const dedupKey = `last_rpt_${uid}`;
      const lastSent = Number(this.botState.get(dedupKey) || "0");
      if (now - lastSent < REPORT_DEDUP_MS) {
        return { ok: true, dedup: true, reason: "cooldown_30s" };
      }
      const lastGlobal = Number(this.botState.get("last_rpt_global") || "0");
      if (now - lastGlobal < 15000) {
        return { ok: true, dedup: true, reason: "global_15s" };
      }
      this._persistBotState(dedupKey, String(now));
      this._persistBotState("last_rpt_global", String(now));
    }

    const rendered = renderSproutReport({
      ...data,
      scoutsOnline: this._countOnline(this.scouts, SCOUT_ONLINE_MS, now),
      roomScanned: this.serversScanned,
    });
    const res = await tgApi(this.env.TG_BOT_TOKEN, "sendMessage", {
      chat_id: ownerChatId,
      text: rendered.text,
      parse_mode: "HTML",
      disable_web_page_preview: true,
      reply_markup: rendered.reply_markup,
    });
    if (!res || !res.ok) {
      return { ok: false, error: String((res && res.description) || "telegram_send_failed") };
    }
    return { ok: true, messageId: res.result && res.result.message_id };
  }

  // --- Telegram Webhook Handler (100% Inline UI) ---
  async handleTelegramUpdate(update) {
    const now = Date.now();
    this._prune(now);
    const token = this.env.TG_BOT_TOKEN;
    if (!token) return { ok: false, error: "no_bot_token" };

    const msg = update.message;
    const cbq = update.callback_query;
    const chatId = String((msg && msg.chat && msg.chat.id) || (cbq && cbq.message && cbq.message.chat && cbq.message.chat.id) || "");
    const chatType = (msg && msg.chat && msg.chat.type) || (cbq && cbq.message && cbq.message.chat && cbq.message.chat.type) || "";
    if (!chatId) return { ok: true, ignored: true };

    // Security: single-owner private-chat binding on first /start
    let ownerId = this.botState.get("owner_chat_id");
    if (!ownerId) {
      if (msg && chatType === "private" && typeof msg.text === "string" && msg.text.trim().startsWith("/start")) {
        this._persistBotState("owner_chat_id", chatId);
        ownerId = chatId;
      } else {
        if (cbq) {
          await tgApi(token, "answerCallbackQuery", { callback_query_id: cbq.id, text: "Сначала напиши /start боту", show_alert: true });
        }
        return { ok: true, unbound: true };
      }
    }
    if (chatId !== ownerId) {
      if (cbq) {
        await tgApi(token, "answerCallbackQuery", { callback_query_id: cbq.id, text: "Доступ закрыт", show_alert: true });
      } else if (msg && chatType === "private") {
        await tgApi(token, "sendMessage", { chat_id: chatId, text: "Доступ к этому пульту закрыт." });
      }
      return { ok: true, denied: true };
    }

    const accounts = this._listCtrlAccounts(now);
    let selectedUid = this.botState.get("selected_uid") || (accounts[0] && accounts[0].uid) || "none";
    const explicitAccSwitch = cbq && String(cbq.data || "").startsWith("acc:");
    if (selectedUid !== "all" && accounts.length > 0) {
      const selObj = accounts.find((a) => a.uid === selectedUid);
      if (!selObj) {
        selectedUid = accounts[0].uid;
        this._persistBotState("selected_uid", selectedUid);
      } else if (!explicitAccSwitch && !selObj.online && accounts[0].online && (msg || (cbq && String(cbq.data || "") === "nav:home"))) {
        // Auto-focus an online account when opening /start, /menu, or refreshing Home
        selectedUid = accounts[0].uid;
        this._persistBotState("selected_uid", selectedUid);
      }
    }

    const getTargets = () => {
      if (selectedUid === "all") return accounts;
      const one = accounts.find((a) => a.uid === selectedUid) || accounts[0];
      return one ? [one] : [];
    };

    const getRoomSummary = async () => ({
      room: DEFAULT_CTRL_ROOM,
      scoutsOnline: this._countOnline(this.scouts, SCOUT_ONLINE_MS, now),
      mainsOnline: this._countOnline(this.mains, MAIN_ONLINE_MS, now),
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      claimsTotal: this.claimsTotal,
      sproutsPoppedTotal: this.sproutsPoppedTotal,
    });

    const editOrSend = async (chat, messageId, rendered) => {
      if (messageId) {
        const ed = await tgApi(token, "editMessageText", {
          chat_id: chat,
          message_id: messageId,
          text: rendered.text,
          parse_mode: "HTML",
          disable_web_page_preview: true,
          reply_markup: rendered.reply_markup,
        });
        if (ed && ed.ok) return ed;
        if (ed && typeof ed.description === "string" && ed.description.toLowerCase().includes("message is not modified")) {
          return { ok: true, unchanged: true };
        }
      }
      return tgApi(token, "sendMessage", {
        chat_id: chat,
        text: rendered.text,
        parse_mode: "HTML",
        disable_web_page_preview: true,
        reply_markup: rendered.reply_markup,
      });
    };

    // --- Slash Commands (/start, /menu, /status, /report) ---
    if (msg && typeof msg.text === "string") {
      const cmd = msg.text.trim().split(/\s+/)[0].toLowerCase().replace(/@.*$/, "");
      if (cmd === "/status" || cmd === "/log") {
        const dbg = await this.getDebug();
        await editOrSend(chatId, null, renderRoomLog({ roomDebug: { ...dbg, room: DEFAULT_CTRL_ROOM } }));
        return { ok: true };
      }
      if (cmd === "/report") {
        const targets = getTargets();
        for (const t of targets) {
          this._enqueueCommand(t.uid, { type: "send_report" }, now);
        }
        const rendered = renderHome({
          accounts: this._listCtrlAccounts(now),
          selectedUid,
          roomStats: await getRoomSummary(),
          notice: targets.length > 0 ? "Запросил свежий отчёт у клиента (~2-3 сек)..." : "Нет подключённых аккаунтов",
        });
        await editOrSend(chatId, null, rendered);
        return { ok: true };
      }
      const rendered = renderHome({
        accounts,
        selectedUid,
        roomStats: await getRoomSummary(),
        notice: cmd === "/start" ? "Пульт привязан к твоему аккаунту Telegram!" : undefined,
      });
      await editOrSend(chatId, null, rendered);
      return { ok: true };
    }

    // --- Inline Callback Query Handling ---
    if (cbq) {
      const dataStr = String(cbq.data || "");
      const msgId = cbq.message && cbq.message.message_id;
      const parts = dataStr.split(":");
      const action = parts[0];
      let toast = "";
      let rendered = null;

      const applyCfgMutation = (sec, key, val, extraCmd) => {
        const targets = getTargets();
        for (const t of targets) {
          const nextCfg = { ...(t.cfg || {}) };
          nextCfg[sec] = { ...(nextCfg[sec] || {}), [key]: val };
          if (sec === "autofarm" && key === "enabled" && val === true) {
            nextCfg.autohop = { ...(nextCfg.autohop || {}), enabled: false };
          } else if (sec === "autohop" && key === "enabled" && val === true) {
            nextCfg.autofarm = { ...(nextCfg.autofarm || {}), enabled: false };
          }
          const updated = { ...t, cfg: nextCfg };
          if (sec === "autohop" && key === "mode") updated.role = String(val);
          this._persistCtrlAccount(updated);
          this._enqueueCommand(t.uid, extraCmd || { type: "set_cfg", sec, key, val }, now);
        }
        return targets.length;
      };

      if (action === "acc" && parts[1]) {
        selectedUid = parts[1];
        this._persistBotState("selected_uid", selectedUid);
        toast = selectedUid === "all" ? "Выбраны все аккаунты" : "Аккаунт переключён";
        rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary() });
      } else if (action === "nav") {
        const dest = parts[1] || "home";
        if (dest === "hub") {
          rendered = renderSettingsHub({ accounts, selectedUid });
        } else if (dest === "presets") {
          rendered = renderPresets({ accounts, selectedUid });
        } else if (dest === "log") {
          const dbg = await this.getDebug();
          const logMode = parts[2] === "all" ? "all" : "sprouts";
          rendered = renderRoomLog({ roomDebug: { ...dbg, room: DEFAULT_CTRL_ROOM }, logMode });
        } else {
          rendered = renderHome({ accounts, selectedUid, roomStats: await getRoomSummary() });
        }
      } else if (action === "cat" && parts[1]) {
        rendered = renderCategory({ accounts, selectedUid, catKey: parts[1], page: Number(parts[2]) || 0 });
      } else if (action === "fpk" && parts[1]) {
        rendered = renderFieldPicker({ accounts, selectedUid, fieldKey: parts[1] });
      } else if (action === "fset" && parts[1]) {
        const fKey = parts[1];
        const idx = Number(parts[2]);
        const newField = idx < 0 ? "None" : (BSS_FIELDS[idx] || "Dandelion Field");
        applyCfgMutation("autofarm", fKey, newField);
        toast = `${fKey} -> ${newField}`;
        rendered = renderCategory({ accounts: this._listCtrlAccounts(now), selectedUid, catKey: "farm", page: 0, notice: `${fKey}: ${newField}` });
      } else if (action === "q") {
        const sub = parts[1];
        const refAcc = getTargets()[0];
        if (!refAcc) {
          toast = "Нет аккаунтов";
          rendered = renderHome({ accounts, selectedUid, roomStats: await getRoomSummary(), notice: "Нет подключённых аккаунтов" });
        } else if (sub === "af") {
          const next = !(refAcc.cfg && refAcc.cfg.autofarm && refAcc.cfg.autofarm.enabled === true);
          applyCfgMutation("autofarm", "enabled", next);
          toast = `Autofarm -> ${next ? "ON" : "OFF"}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "ah") {
          const next = !(refAcc.cfg && refAcc.cfg.autohop && refAcc.cfg.autohop.enabled === true);
          applyCfgMutation("autohop", "enabled", next);
          toast = `AutoHop -> ${next ? "ON" : "OFF"}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "aq") {
          const next = !(refAcc.cfg && refAcc.cfg.autoquest && refAcc.cfg.autoquest.enabled === true);
          applyCfgMutation("autoquest", "enabled", next);
          toast = `AutoQuest -> ${next ? "ON" : "OFF"}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "ap") {
          const next = !(refAcc.cfg && refAcc.cfg.autoprog && refAcc.cfg.autoprog.enabled === true);
          applyCfgMutation("autoprog", "enabled", next);
          toast = `AutoProg -> ${next ? "ON" : "OFF"}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "run") {
          const next = !(refAcc.isRunning !== false);
          for (const t of getTargets()) {
            this._persistCtrlAccount({ ...t, isRunning: next });
            this._enqueueCommand(t.uid, { type: "set_running", val: next }, now);
          }
          toast = next ? "Скрипт запущен" : "Скрипт на паузе";
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "role_cyc") {
          const roles = ["Main", "Scout (Twink)", "Solo"];
          const curRole = String((refAcc.cfg && refAcc.cfg.autohop && refAcc.cfg.autohop.mode) || refAcc.role || "Solo");
          const nextRole = roles[(roles.indexOf(curRole) + 1) % roles.length];
          applyCfgMutation("autohop", "mode", nextRole);
          toast = `Роль -> ${nextRole}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        } else if (sub === "role" && parts[2]) {
          const newRole = parts.slice(2).join(":");
          applyCfgMutation("autohop", "mode", newRole);
          toast = `Роль -> ${newRole}`;
          rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
        }
      } else if ((action === "tog" || action === "cyc") && parts[1] && parts[2]) {
        const catKey = parts[1];
        const itemId = parts[2];
        const page = Number(parts[3]) || 0;
        const item = findSettingItem(catKey, itemId);
        const refAcc = getTargets()[0];
        if (item && refAcc) {
          const curVal = refAcc.cfg && refAcc.cfg[item.sec] ? refAcc.cfg[item.sec][item.key] : undefined;
          let nextVal;
          if (item.type === "bool") {
            nextVal = !(curVal === true);
          } else if (item.type === "cycle" && Array.isArray(item.opts)) {
            const idx = item.opts.findIndex((o) => String(o) === String(curVal));
            nextVal = item.opts[(idx + 1) % item.opts.length];
          }
          applyCfgMutation(item.sec, item.key, nextVal);
          toast = `${item.label} -> ${nextVal}`;
          rendered = renderCategory({
            accounts: this._listCtrlAccounts(now),
            selectedUid,
            catKey,
            page,
            notice: `${item.label}: ${nextVal}`,
          });
        } else {
          toast = "Настройка недоступна";
          rendered = renderCategory({ accounts, selectedUid, catKey, page });
        }
      } else if (action === "act" && parts[1]) {
        const act = parts[1];
        const targets = getTargets();
        if (act === "hop") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "hop_now" }, now);
          toast = "Команда Hop Now отправлена";
        } else if (act === "rpt") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "send_report" }, now);
          toast = "Запросил отчёт (~2-3с)";
        } else if (act === "rst_hop") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "reset_hop_stats" }, now);
          toast = "Статистика AutoHop сброшена";
        }
        rendered = renderHome({ accounts: this._listCtrlAccounts(now), selectedUid, roomStats: await getRoomSummary(), notice: toast });
      } else if (action === "prs" && parts[1]) {
        const sub = parts[1];
        const targets = getTargets();
        const refAcc = targets[0];
        if (sub === "load" && refAcc) {
          const pIdx = Number(parts[2]) || 0;
          const pName = (Array.isArray(refAcc.presets) && refAcc.presets[pIdx]) || "Preset 1";
          for (const t of targets) {
            this._persistCtrlAccount({ ...t, configName: pName });
            this._enqueueCommand(t.uid, { type: "load_preset", name: pName }, now);
          }
          toast = `Загружаю пресет: ${pName}`;
        } else if (sub === "new") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "create_preset" }, now);
          toast = "Создаю новый пресет...";
        } else if (sub === "save") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "save_preset" }, now);
          toast = "Конфиг сохранён";
        } else if (sub === "isolate") {
          for (const t of targets) this._enqueueCommand(t.uid, { type: "isolate_preset" }, now);
          toast = "Создаю и привязываю личный профиль...";
        }
        rendered = renderPresets({ accounts: this._listCtrlAccounts(now), selectedUid, notice: toast });
      }

      if (!rendered) {
        rendered = renderHome({ accounts, selectedUid, roomStats: await getRoomSummary() });
      }
      await tgApi(token, "answerCallbackQuery", { callback_query_id: cbq.id, text: toast || undefined });
      await editOrSend(chatId, msgId, rendered);
      return { ok: true };
    }

    return { ok: true };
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
      ctrlAccounts: this.ctrlAccounts.size,
      ownerBound: this.botState.has("owner_chat_id"),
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
      ownerBound: this.botState.has("owner_chat_id"),
      ctrlAccounts: this._listCtrlAccounts(now).map((a) => ({
        uid: a.uid,
        name: a.name,
        role: a.role,
        online: a.online,
        seenAgoSec: a.seenAgoSec,
        beeCount: a.beeCount,
        configName: a.configName,
        phase: a.phase,
      })),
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
      return Response.json({
        ok: true,
        service: "atlas-bss-logs",
        version: 4,
        relay: true,
        debug: true,
        tgBot: Boolean(env.TG_BOT_TOKEN),
      });
    }

    // --- Telegram Bot Webhook (X-Telegram-Bot-Api-Secret-Token verified) ---
    if (request.method === "POST" && url.pathname === "/tg/webhook") {
      const expectedSec = env.TG_WEBHOOK_SECRET || "";
      const gotSec = request.headers.get("x-telegram-bot-api-secret-token") || "";
      if (!expectedSec || gotSec !== expectedSec) {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }
      const { tooLarge, text } = await readBoundedText(request, 65536);
      if (tooLarge) return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
      let update;
      try { update = JSON.parse(text); } catch (_) { return Response.json({ ok: false, error: "invalid_json" }, { status: 400 }); }
      if (!update || typeof update !== "object") return Response.json({ ok: false, error: "invalid_update" }, { status: 400 });
      const stub = env.HOP_ROOM.getByName(DEFAULT_CTRL_ROOM);
      await stub.handleTelegramUpdate(update);
      return Response.json({ ok: true }, { status: 200 });
    }

    if (request.method === "POST" && url.pathname === "/ingest") {
      if (request.headers.get("x-atlas-ingest") !== "atlas-bss-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }
      const { tooLarge, text } = await readBoundedText(request, MAX_BODY_BYTES);
      if (tooLarge) return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
      let body;
      try { body = JSON.parse(text); } catch (_) { return Response.json({ ok: false, error: "invalid_json" }, { status: 400 }); }
      if (!body || typeof body !== "object") return Response.json({ ok: false, error: "invalid_payload" }, { status: 400 });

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
      if (existing !== null) return Response.json({ ok: true, dedup: true, key }, { status: 200 });
      await env.LOGS_KV.put(key, content, { expirationTtl: TTL_SECONDS });
      return Response.json({ ok: true, key, bytes: content.length }, { status: 200 });
    }

    // --- Remote Control Sync & Cloud Telegram Reports ---
    if (request.method === "POST" && (url.pathname === "/v1/ctrl/sync" || url.pathname === "/v1/tg/report")) {
      if (request.headers.get("x-atlas-hop") !== "atlas-hop-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }
      const { tooLarge, text } = await readBoundedText(request, 65536);
      if (tooLarge) return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
      let body;
      try { body = JSON.parse(text); } catch (_) { return Response.json({ ok: false, error: "invalid_json" }, { status: 400 }); }
      if (!body || typeof body !== "object") return Response.json({ ok: false, error: "invalid_payload" }, { status: 400 });
      const room = ROOM_RE.test(String(body.room || "").trim().toLowerCase())
        ? String(body.room).trim().toLowerCase()
        : DEFAULT_CTRL_ROOM;
      const stub = env.HOP_ROOM.getByName(room);
      if (url.pathname === "/v1/ctrl/sync") {
        const res = await stub.syncClient(body);
        return Response.json(res, { status: 200 });
      }
      const res = await stub.sendCloudReport(body);
      return Response.json(res, { status: 200 });
    }

    // --- Multi-Account Sprout Hop Relay + Live Diagnostics ---
    if (url.pathname.startsWith("/v1/hop/")) {
      if (request.headers.get("x-atlas-hop") !== "atlas-hop-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }
      if (request.method === "GET" && (url.pathname === "/v1/hop/status" || url.pathname === "/v1/hop/debug")) {
        const room = String(url.searchParams.get("room") || "").trim().toLowerCase();
        if (!ROOM_RE.test(room)) return Response.json({ ok: false, error: "invalid_room" }, { status: 400 });
        const stub = env.HOP_ROOM.getByName(room);
        const st = url.pathname === "/v1/hop/debug" ? await stub.getDebug() : await stub.getStatus();
        return Response.json({ ...st, room }, { status: 200 });
      }
      if (
        request.method === "POST" &&
        (url.pathname === "/v1/hop/scout" || url.pathname === "/v1/hop/claim" || url.pathname === "/v1/hop/event")
      ) {
        const { tooLarge, text } = await readBoundedText(request, 16384);
        if (tooLarge) return Response.json({ ok: false, error: "payload_too_large" }, { status: 413 });
        let body;
        try { body = JSON.parse(text); } catch (_) { return Response.json({ ok: false, error: "invalid_json" }, { status: 400 }); }
        if (!body || typeof body !== "object") return Response.json({ ok: false, error: "invalid_payload" }, { status: 400 });
        const room = String(body.room || "").trim().toLowerCase();
        if (!ROOM_RE.test(room)) return Response.json({ ok: false, error: "invalid_room" }, { status: 400 });
        const stub = env.HOP_ROOM.getByName(room);
        if (url.pathname === "/v1/hop/scout") return Response.json(await stub.reportScout(body), { status: 200 });
        if (url.pathname === "/v1/hop/event") return Response.json(await stub.recordEvent(body), { status: 200 });
        return Response.json(await stub.claimSprout(body), { status: 200 });
      }
    }

    return Response.json({ ok: false, error: "not_found" }, { status: 404 });
  },
};
