// Atlas BSS Telemetry Ingest + Multi-Account Sprout Hop Relay Worker
// Endpoints:
//   GET  /health            -> health check
//   POST /ingest            -> immutable telemetry chunk ingest (LOGS_KV, 14-day TTL)
//   POST /v1/hop/scout      -> Scout/Twink reports server visit & any spotted sprouts
//   POST /v1/hop/claim      -> Main account atomically claims highest-rarity fresh sprout
//   GET  /v1/hop/status     -> Live room stats (scouts online, queue size, servers scanned)

import { DurableObject } from "cloudflare:workers";

const MAX_BODY_BYTES = 98304;
const MAX_CONTENT_CHARS = 85000;
const TTL_SECONDS = 14 * 24 * 60 * 60;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const SID_RE = /^[A-Za-z0-9_-]{8,80}$/;
const FILE_RE = /^(meta\.json|chunk_\d{4}\.jsonl)$/;
const ROOM_RE = /^[A-Za-z0-9_-]{3,40}$/;
const JOB_RE = /^[A-Za-z0-9_-]{8,80}$/;

const SPROUT_TTL_MS = 115 * 1000;
const CLAIM_TTL_MS = 180 * 1000;
const SCOUT_ONLINE_MS = 50 * 1000;
const VISITED_TTL_MS = 25 * 60 * 1000;
const VISITED_MAX = 320;
const QUEUE_MAX = 40;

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

export class HopRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.scouts = new Map();       // scoutId -> lastSeenMs
    this.visited = new Map();      // jobId -> seenAtMs (shared anti-collision across scouts)
    this.claimed = new Map();      // jobId -> claimedAtMs
    this.queue = new Map();        // jobId -> sprout entry
    this.serversScanned = 0;
    this.sproutsFound = 0;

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
        if (row.k === "serversScanned") this.serversScanned = Number(row.v) || 0;
        if (row.k === "sproutsFound") this.sproutsFound = Number(row.v) || 0;
      }
    });
  }

  _prune(now) {
    for (const [sid, ts] of this.scouts.entries()) {
      if (now - ts > SCOUT_ONLINE_MS) this.scouts.delete(sid);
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

  _persistStat(k, v) {
    this.ctx.storage.sql.exec(
      "INSERT INTO room_stats (k, v) VALUES (?, ?) ON CONFLICT(k) DO UPDATE SET v = excluded.v",
      k,
      Math.floor(v)
    );
  }

  async reportScout(data) {
    const now = Date.now();
    this._prune(now);

    const scoutId = String(data.scoutId || "scout").slice(0, 48);
    const jobId = String(data.jobId || "");
    const placeId = Number(data.placeId) || 1537690962;
    const players = Number(data.players) || 0;
    const maxPlayers = Number(data.maxPlayers) || 6;

    this.scouts.set(scoutId, now);

    let isNewServer = false;
    if (JOB_RE.test(jobId)) {
      if (!this.visited.has(jobId)) {
        isNewServer = true;
        this.serversScanned += 1;
      }
      this.visited.set(jobId, now);
    }

    const rawSprouts = Array.isArray(data.sprouts) ? data.sprouts : [];
    const cleanSprouts = [];
    for (const sp of rawSprouts.slice(0, 8)) {
      if (sp && typeof sp === "object") {
        const rarity = Math.max(1, Math.min(5, Math.floor(Number(sp.rarity) || 1)));
        const reqBees = Math.max(0, Math.min(50, Math.floor(Number(sp.reqBees) || 0)));
        const field = String(sp.field || "Unknown").slice(0, 48);
        const rarityName = String(sp.rarityName || "Basic").slice(0, 24);
        cleanSprouts.push({ field, rarity, rarityName, reqBees });
      }
    }

    let queued = false;
    if (cleanSprouts.length > 0 && JOB_RE.test(jobId) && !this.claimed.has(jobId)) {
      cleanSprouts.sort((a, b) => b.rarity - a.rarity);
      const best = cleanSprouts[0];
      const existing = this.queue.get(jobId);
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
      };
      if (!existing || best.rarity >= existing.bestRarity) {
        if (!existing) {
          this.sproutsFound += 1;
          this._persistStat("sproutsFound", this.sproutsFound);
          this._persistStat("serversScanned", this.serversScanned);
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

    // Return up to 80 newest visited JobIds from sibling scouts so scouts never collide on the same server
    const recentVisited = Array.from(this.visited.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 80)
      .map(([jid]) => jid);

    return {
      ok: true,
      queued,
      isNewServer,
      scoutsOnline: this.scouts.size,
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
      recentVisited,
    };
  }

  async claimSprout(data) {
    const now = Date.now();
    this._prune(now);

    const curJobId = String(data.curJobId || "");
    const minRarity = Math.max(1, Math.min(5, Math.floor(Number(data.minRarity) || 1)));
    const beeCount = Math.max(0, Math.min(100, Math.floor(Number(data.beeCount) || 50)));

    const candidates = [];
    for (const entry of this.queue.values()) {
      if (entry.jobId === curJobId || this.claimed.has(entry.jobId)) continue;
      const eligibleSprouts = (entry.sprouts || []).filter(
        (sp) => sp.rarity >= minRarity && sp.reqBees <= beeCount
      );
      if (eligibleSprouts.length === 0) continue;
      eligibleSprouts.sort((a, b) => b.rarity - a.rarity);
      candidates.push({ entry, best: eligibleSprouts[0] });
    }

    if (candidates.length === 0) {
      return {
        ok: true,
        found: false,
        scoutsOnline: this.scouts.size,
        queueSize: this.queue.size,
        serversScanned: this.serversScanned,
        sproutsFound: this.sproutsFound,
      };
    }

    candidates.sort((a, b) => {
      if (b.best.rarity !== a.best.rarity) return b.best.rarity - a.best.rarity;
      return b.entry.reportedAt - a.entry.reportedAt;
    });

    const chosen = candidates[0];
    this.queue.delete(chosen.entry.jobId);
    this.claimed.set(chosen.entry.jobId, now);
    this.ctx.storage.sql.exec("DELETE FROM sprout_queue WHERE job_id = ?", chosen.entry.jobId);

    return {
      ok: true,
      found: true,
      target: {
        placeId: chosen.entry.placeId,
        jobId: chosen.entry.jobId,
        field: chosen.best.field,
        rarity: chosen.best.rarity,
        rarityName: chosen.best.rarityName,
        ageSec: Math.max(0, Math.floor((now - chosen.entry.reportedAt) / 1000)),
        scoutId: chosen.entry.scoutId,
      },
      scoutsOnline: this.scouts.size,
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
    };
  }

  async getStatus() {
    const now = Date.now();
    this._prune(now);
    return {
      ok: true,
      scoutsOnline: this.scouts.size,
      queueSize: this.queue.size,
      serversScanned: this.serversScanned,
      sproutsFound: this.sproutsFound,
    };
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return Response.json({ ok: true, service: "atlas-bss-logs", version: 2, relay: true });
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

    // --- Multi-Account Sprout Hop Relay Endpoints ---
    if (url.pathname.startsWith("/v1/hop/")) {
      if (request.headers.get("x-atlas-hop") !== "atlas-hop-v1") {
        return Response.json({ ok: false, error: "forbidden" }, { status: 403 });
      }

      if (request.method === "GET" && url.pathname === "/v1/hop/status") {
        const room = String(url.searchParams.get("room") || "").trim().toLowerCase();
        if (!ROOM_RE.test(room)) {
          return Response.json({ ok: false, error: "invalid_room" }, { status: 400 });
        }
        const stub = env.HOP_ROOM.getByName(room);
        const st = await stub.getStatus();
        return Response.json({ ...st, room }, { status: 200 });
      }

      if (request.method === "POST" && (url.pathname === "/v1/hop/scout" || url.pathname === "/v1/hop/claim")) {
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
        const res = await stub.claimSprout(body);
        return Response.json(res, { status: 200 });
      }
    }

    return Response.json({ ok: false, error: "not_found" }, { status: 404 });
  },
};
