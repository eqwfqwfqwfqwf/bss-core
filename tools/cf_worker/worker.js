// Atlas BSS Write-Only Telemetry Ingest Worker (Cloudflare Workers + KV)
// Exposes ONLY GET /health and POST /ingest (immutable write-once chunks, 14-day TTL).
// No public read endpoints exist; logs are read exclusively via authenticated Cloudflare account/MCP.

const MAX_BODY_BYTES = 98304;
const MAX_CONTENT_CHARS = 85000;
const TTL_SECONDS = 14 * 24 * 60 * 60;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const SID_RE = /^[A-Za-z0-9_-]{8,80}$/;
const FILE_RE = /^(meta\.json|chunk_\d{4}\.jsonl)$/;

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

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return Response.json({ ok: true, service: "atlas-bss-logs", version: 1 });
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
        metadata: {
          sessionId,
          sessionDate,
          fileName,
          bytes: content.length,
          uploadedAt: new Date().toISOString(),
        },
      });
      console.log(JSON.stringify({ event: "ingest", sessionId, fileName, bytes: content.length }));
      return Response.json({ ok: true, key, bytes: content.length }, { status: 201 });
    }

    return Response.json({ ok: false, error: "not_found" }, { status: 404 });
  },
};
