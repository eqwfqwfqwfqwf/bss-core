-- ============================================================================
-- Atlas BSS :: core/telemetry.lua
-- Structured Flight Recorder (NDJSON local sink + optional private GitHub sink)
-- Captures tracebacks, task transitions, ping-pong loops, mob/boss diagnostics,
-- stalled quests/AutoProg goals, convert no-ops, and periodic state snapshots.
-- ============================================================================

return function(Atlas)
  local CONFIG_PATH = "atlas1/telemetry_github.json"
  local LOCAL_DIR = "atlas1/telemetry"
  local MAX_LOCAL_FILE_BYTES = 2 * 1024 * 1024
  local MAX_MEM_EVENTS = 400
  local MAX_REMOTE_CHUNK_BYTES = 56 * 1024
  local DEDUP_WINDOW_SEC = 30

  local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local B64_TABLE = {}
  for i = 1, 64 do
    B64_TABLE[i - 1] = string.sub(B64_CHARS, i, i)
  end

  local function pureBase64Encode(data)
    if type(data) ~= "string" or #data == 0 then
      return ""
    end
    local out = {}
    local len = #data
    local idx = 1
    local oi = 1
    while idx <= len do
      local b1 = string.byte(data, idx) or 0
      local b2 = string.byte(data, idx + 1)
      local b3 = string.byte(data, idx + 2)
      local n = bit32.lshift(b1, 16) + bit32.lshift(b2 or 0, 8) + (b3 or 0)
      out[oi] = B64_TABLE[bit32.band(bit32.rshift(n, 18), 63)]
      out[oi + 1] = B64_TABLE[bit32.band(bit32.rshift(n, 12), 63)]
      out[oi + 2] = b2 and B64_TABLE[bit32.band(bit32.rshift(n, 6), 63)] or "="
      out[oi + 3] = b3 and B64_TABLE[bit32.band(n, 63)] or "="
      oi = oi + 4
      idx = idx + 3
    end
    return table.concat(out)
  end

  local function base64Encode(data)
    if type(data) ~= "string" or #data == 0 then
      return ""
    end
    if type(crypt) == "table" and type(crypt.base64encode) == "function" then
      local ok, res = pcall(crypt.base64encode, data)
      if ok and type(res) == "string" and #res > 0 then
        return res
      end
    end
    if type(base64_encode) == "function" then
      local ok, res = pcall(base64_encode, data)
      if ok and type(res) == "string" and #res > 0 then
        return res
      end
    end
    return pureBase64Encode(data)
  end

  local function hash8(str)
    local h = 5381
    local s = tostring(str or "")
    for i = 1, #s do
      h = (h * 33 + string.byte(s, i)) % 4294967296
    end
    return string.format("%08x", h)
  end

  local function trimStr(s)
    if type(s) ~= "string" then
      return ""
    end
    return (string.match(s, "^%s*(.-)%s*$")) or ""
  end

  local function safeServerNow()
    if Atlas.Features and type(Atlas.Features.GetServerTimeNow) == "function" then
      local ok, t = pcall(Atlas.Features.GetServerTimeNow)
      if ok and type(t) == "number" and t == t and t > 1000000000 then
        return t
      end
    end
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local ok, t = pcall(workspace.GetServerTimeNow, workspace)
      if ok and type(t) == "number" and t == t and t > 1000000000 then
        return t
      end
    end
    return os.time()
  end

  local function safeExecutorName()
    if type(identifyexecutor) == "function" then
      local ok, n = pcall(identifyexecutor)
      if ok and type(n) == "string" and #n > 0 then
        return n
      end
    end
    return "Executor"
  end

  local function ensureFolders()
    if type(makefolder) ~= "function" then
      return false
    end
    local ok = pcall(function()
      if type(isfolder) ~= "function" or not isfolder("atlas1") then
        makefolder("atlas1")
      end
      if type(isfolder) ~= "function" or not isfolder(LOCAL_DIR) then
        makefolder(LOCAL_DIR)
      end
    end)
    return ok
  end

  local DEFAULT_WORKER_URL = "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev"
  local WORKER_INGEST_HEADER = "atlas-bss-v1"

  local cfg = {
    enabled = true,
    workerEnabled = true,
    workerUrl = DEFAULT_WORKER_URL,
    githubEnabled = false,
    owner = "eqwfqwfqwfqwf",
    repo = "bss-logs",
    branch = "main",
    token = "",
    flushIntervalSec = 240,
    snapshotIntervalSec = 120,
    anonymizeUser = true,
  }

  local function jsonEncodeSafe(tbl)
    local http = Atlas.Services and Atlas.Services.HttpService
    if not (http and type(http.JSONEncode) == "function") then
      return nil
    end
    local ok, res = pcall(http.JSONEncode, http, tbl)
    return ok and type(res) == "string" and res or nil
  end

  local function jsonDecodeSafe(raw)
    if type(raw) ~= "string" or #raw == 0 then
      return nil
    end
    local http = Atlas.Services and Atlas.Services.HttpService
    if not (http and type(http.JSONDecode) == "function") then
      return nil
    end
    local ok, res = pcall(http.JSONDecode, http, raw)
    return ok and res or nil
  end

  local function loadConfig()
    if type(readfile) ~= "function" then
      return
    end
    if type(isfile) == "function" then
      local okEx, ex = pcall(isfile, CONFIG_PATH)
      if not (okEx and ex) then
        return
      end
    end
    local okR, raw = pcall(readfile, CONFIG_PATH)
    if not (okR and type(raw) == "string" and #raw > 0) then
      return
    end
    local dec = jsonDecodeSafe(raw)
    if type(dec) ~= "table" then
      return
    end
    if type(dec.enabled) == "boolean" then cfg.enabled = dec.enabled end
    if type(dec.workerEnabled) == "boolean" then cfg.workerEnabled = dec.workerEnabled end
    if type(dec.workerUrl) == "string" and string.sub(trimStr(dec.workerUrl), 1, 8) == "https://" then cfg.workerUrl = (trimStr(dec.workerUrl):gsub("/+$", "")) end
    if type(dec.githubEnabled) == "boolean" then cfg.githubEnabled = dec.githubEnabled end
    if type(dec.owner) == "string" and #trimStr(dec.owner) > 0 then cfg.owner = trimStr(dec.owner) end
    if type(dec.repo) == "string" and #trimStr(dec.repo) > 0 then cfg.repo = trimStr(dec.repo) end
    if type(dec.branch) == "string" and #trimStr(dec.branch) > 0 then cfg.branch = trimStr(dec.branch) end
    if type(dec.token) == "string" then cfg.token = trimStr(dec.token) end
    if type(dec.flushIntervalSec) == "number" then cfg.flushIntervalSec = math.clamp(math.floor(dec.flushIntervalSec), 30, 900) end
    if type(dec.snapshotIntervalSec) == "number" then cfg.snapshotIntervalSec = math.clamp(math.floor(dec.snapshotIntervalSec), 30, 600) end
    if type(dec.anonymizeUser) == "boolean" then cfg.anonymizeUser = dec.anonymizeUser end
  end

  local function saveConfig()
    if type(writefile) ~= "function" then
      return false
    end
    ensureFolders()
    local encoded = jsonEncodeSafe(cfg)
    if not encoded then
      return false
    end
    local ok = pcall(writefile, CONFIG_PATH, encoded)
    return ok == true
  end

  loadConfig()

  local function getPlayerNameSafe()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if lp then
      local ok, nm = pcall(function() return lp.Name end)
      if ok and type(nm) == "string" and #nm > 0 then
        return nm
      end
    end
    return nil
  end

  local function getUserHash()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local uid = 0
    if lp then
      local ok, id = pcall(function() return lp.UserId end)
      if ok and id then
        uid = id
      end
    end
    return "u_" .. hash8("atlas_uid_" .. tostring(uid))
  end

  local function sanitizeText(s, maxLen)
    local str = tostring(s or "")
    local cap = maxLen or 1200
    -- Strip secrets & tokens before any disk or network write
    str = string.gsub(str, "github_pat_[%w_]+", "<REDACTED_GH_PAT>")
    str = string.gsub(str, "gh[pousr]_[%w_]+", "<REDACTED_GH_TOKEN>")
    str = string.gsub(str, "Bearer%s+[%w_%-%.]+", "Bearer <REDACTED>")
    str = string.gsub(str, "https?://[%w%.%-]*discord[%w%.%-]*/api/webhooks/%S+", "<REDACTED_WEBHOOK>")
    if cfg.token and #cfg.token >= 8 then
      local escaped = string.gsub(cfg.token, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
      str = string.gsub(str, escaped, "<REDACTED_TOKEN>")
    end
    if cfg.anonymizeUser ~= false then
      local pname = getPlayerNameSafe()
      if pname and #pname >= 3 then
        local ep = string.gsub(pname, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
        str = string.gsub(str, ep, "<PLAYER>")
      end
    end
    if #str > cap then
      str = string.sub(str, 1, cap - 3) .. "..."
    end
    return str
  end

  local SECRET_KEYS = {
    token = true,
    pat = true,
    key = true,
    apikey = true,
    password = true,
    secret = true,
    url = true,
    webhook = true,
    webhookurl = true,
  }

  local function sanitizeValue(val, depth, seen)
    local d = depth or 0
    if d > 5 then
      return "<max_depth>"
    end
    local tv = type(val)
    if tv == "nil" or tv == "boolean" then
      return val
    elseif tv == "number" then
      if val ~= val or val == math.huge or val == -math.huge then
        return nil
      end
      return val
    elseif tv == "string" then
      return sanitizeText(val, d == 0 and 2400 or 1200)
    elseif tv == "table" then
      seen = seen or {}
      if seen[val] then
        return "<cycle>"
      end
      seen[val] = true
      -- Detect array vs dictionary to keep JSONEncode valid
      local isArr = true
      local count = 0
      local maxIdx = 0
      for k in pairs(val) do
        count = count + 1
        if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then
          isArr = false
        elseif k > maxIdx then
          maxIdx = k
        end
        if count > 64 then
          break
        end
      end
      if isArr and count > 0 and maxIdx <= count + 4 then
        local arr = {}
        local n = math.min(maxIdx, 64)
        for i = 1, n do
          local sv = sanitizeValue(val[i], d + 1, seen)
          if sv ~= nil then
            table.insert(arr, sv)
          end
        end
        seen[val] = nil
        return arr
      else
        local obj = {}
        local added = 0
        for k, v in pairs(val) do
          if added >= 64 then
            obj._truncated = true
            break
          end
          local ks = tostring(k)
          local kl = string.lower(ks)
          if SECRET_KEYS[kl] then
            if type(v) == "string" and #v > 0 then
              obj[ks] = "<REDACTED>"
              added = added + 1
            end
          else
            local sv = sanitizeValue(v, d + 1, seen)
            if sv ~= nil then
              obj[ks] = sv
              added = added + 1
            end
          end
        end
        seen[val] = nil
        return obj
      end
    else
      -- Roblox userdata (Vector3, Instance, EnumItem, etc.)
      if typeof then
        local okT, tname = pcall(typeof, val)
        if okT then
          if tname == "Vector3" then
            return { x = math.floor(val.X + 0.5), y = math.floor(val.Y + 0.5), z = math.floor(val.Z + 0.5) }
          elseif tname == "Instance" then
            local okN, nm = pcall(function() return val.Name end)
            return okN and tostring(nm) or "<Instance>"
          end
        end
      end
      return sanitizeText(tostring(val), 256)
    end
  end

  local function buildSanitizedConfigSnapshot()
    local c = Atlas.Config
    if type(c) ~= "table" then
      return {}
    end
    local snap = {}
    for section, tbl in pairs(c) do
      if section ~= "webhook" and type(tbl) == "table" then
        local sub = {}
        local n = 0
        for k, v in pairs(tbl) do
          if n >= 40 then break end
          if v == true or (type(v) == "string" and #v > 0 and #v <= 64 and not SECRET_KEYS[string.lower(tostring(k))]) or type(v) == "number" then
            sub[tostring(k)] = v
            n = n + 1
          end
        end
        if next(sub) ~= nil then
          snap[tostring(section)] = sub
        end
      end
    end
    return snap
  end

  -- Session identity
  local buildTagRaw = tostring(Atlas.BUILD_TAG or Atlas.BuildTag or Atlas.Version or "dev")
  local buildSlug = string.gsub(buildTagRaw, "[^%w%-_]", "")
  if #buildSlug == 0 then buildSlug = "dev" end
  local randSeed = tostring(os.clock()) .. "_" .. tostring(os.time()) .. "_" .. tostring(getUserHash())
  local sessionDate = tostring(os.date("!%Y-%m-%d"))
  local sessionId = tostring(os.date("!%Y%m%d_%H%M%S")) .. "_" .. string.sub(buildSlug, 1, 20) .. "_" .. string.sub(hash8(randSeed), 1, 4)

  local localPartIdx = 1
  local localFileBytes = 0
  local localQueue = {}
  local remoteQueue = {}
  local remoteQueueBytes = 0
  local totalEventsEmitted = 0
  local uploadedChunks = 0
  local metaUploaded = false
  local nextChunkSeq = 1
  local lastUploadAt = 0
  local lastUploadOk = nil
  local lastUploadErr = nil
  local backoffStep = 0
  local nextRetryAt = 0
  local errorBurstCount = 0
  local started = false
  local unloading = false

  local dedupState = {}
  local recentTransitions = {}
  local lastPingPongEmitAt = 0
  local questProgressTracker = {}
  local autoProgGoalStreak = { goal = nil, count = 0, lastAnomalyAt = 0 }

  local function currentLocalPath()
    return string.format("%s/%s_p%02d.jsonl", LOCAL_DIR, sessionId, localPartIdx)
  end

  local function flushLocal()
    if #localQueue == 0 then
      return true
    end
    local chunk = table.concat(localQueue)
    table.clear(localQueue)
    if type(writefile) ~= "function" and type(appendfile) ~= "function" then
      return false
    end
    ensureFolders()
    if (localFileBytes + #chunk) > MAX_LOCAL_FILE_BYTES then
      localPartIdx = localPartIdx + 1
      localFileBytes = 0
    end
    local path = currentLocalPath()
    local ok = pcall(function()
      if localFileBytes == 0 or type(appendfile) ~= "function" then
        if type(writefile) == "function" then
          writefile(path, chunk)
          localFileBytes = #chunk
        elseif type(appendfile) == "function" then
          appendfile(path, chunk)
          localFileBytes = localFileBytes + #chunk
        end
      else
        appendfile(path, chunk)
        localFileBytes = localFileBytes + #chunk
      end
    end)
    return ok == true
  end

  local function isRemoteUploadEnabled()
    local workerOk = (cfg.workerEnabled ~= false) and type(cfg.workerUrl) == "string" and string.sub(trimStr(cfg.workerUrl), 1, 8) == "https://"
    local ghOk = (cfg.githubEnabled == true) and trimStr(cfg.token) ~= "" and trimStr(cfg.owner) ~= "" and trimStr(cfg.repo) ~= ""
    return workerOk or ghOk, workerOk, ghOk
  end

  local function enqueueEventObj(ev)
    local encoded = jsonEncodeSafe(ev)
    if not encoded then
      return false
    end
    local line = encoded .. "\n"
    totalEventsEmitted = totalEventsEmitted + 1
    table.insert(localQueue, line)
    if #localQueue > MAX_MEM_EVENTS then
      table.remove(localQueue, 1)
    end
    if isRemoteUploadEnabled() then
      table.insert(remoteQueue, line)
      remoteQueueBytes = remoteQueueBytes + #line
      while (#remoteQueue > MAX_MEM_EVENTS or remoteQueueBytes > (MAX_REMOTE_CHUNK_BYTES * 3)) and #remoteQueue > 1 do
        local dropped = table.remove(remoteQueue, 1)
        remoteQueueBytes = math.max(0, remoteQueueBytes - #dropped)
      end
    end
    if ev.sev == "error" or #localQueue >= 25 then
      flushLocal()
    end
    return true
  end

  local function emitEvent(kind, sev, data, dedupKey)
    if not cfg.enabled then
      return false
    end
    local nowClk = os.clock()
    if dedupKey ~= nil then
      local dk = tostring(kind) .. "::" .. tostring(dedupKey)
      local prev = dedupState[dk]
      if prev and (nowClk - prev.at) < DEDUP_WINDOW_SEC then
        prev.count = (prev.count or 1) + 1
        return false
      end
      local prevRepeats = (prev and prev.count and prev.count > 1) and (prev.count - 1) or nil
      dedupState[dk] = { at = nowClk, count = 1 }
      if prevRepeats and type(data) == "table" then
        data.prevSuppressed = prevRepeats
      end
    end
    local ev = {
      t = os.date("!%Y-%m-%dT%H:%M:%SZ"),
      up = math.floor(nowClk * 10) / 10,
      srv = math.floor(safeServerNow()),
      sid = sessionId,
      kind = tostring(kind or "info"),
      sev = tostring(sev or "info"),
      data = sanitizeValue(data, 0),
    }
    if ev.sev == "error" then
      errorBurstCount = errorBurstCount + 1
    end
    return enqueueEventObj(ev)
  end

  local function githubPutFile(relPath, rawContent, commitMsg)
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false, 0, "HttpRequestRaw unavailable"
    end
    local owner = trimStr(cfg.owner)
    local repo = trimStr(cfg.repo)
    local branch = trimStr(cfg.branch)
    if branch == "" then branch = "main" end
    local token = trimStr(cfg.token)
    if owner == "" or repo == "" or token == "" then
      return false, 0, "GitHub owner/repo/token not configured"
    end
    local url = "https://api.github.com/repos/" .. owner .. "/" .. repo .. "/contents/" .. relPath
    local bodyJson = jsonEncodeSafe({
      message = commitMsg or ("telemetry: " .. relPath),
      content = base64Encode(rawContent),
      branch = branch,
    })
    if not bodyJson then
      return false, 0, "JSONEncode failed"
    end
    local resp = Atlas.Utils.HttpRequestRaw({
      Method = "PUT",
      Url = url,
      Headers = {
        ["Authorization"] = "Bearer " .. token,
        ["Accept"] = "application/vnd.github+json",
        ["X-GitHub-Api-Version"] = "2022-11-28",
        ["Content-Type"] = "application/json",
        ["User-Agent"] = "AtlasBSS-Telemetry",
      },
      Body = bodyJson,
    })
    if resp and resp.ok and (resp.status == 200 or resp.status == 201) then
      return true, resp.status, nil
    end
    local status = resp and resp.status or 0
    local errText = sanitizeText(resp and (resp.err or resp.body) or "HTTP request failed", 240)
    return false, status, ("HTTP " .. tostring(status) .. ": " .. errText)
  end

  local function buildMetaPayload()
    local srvNow = safeServerNow()
    local osNow = os.time()
    return {
      sessionId = sessionId,
      sessionDate = sessionDate,
      startedAtUtc = os.date("!%Y-%m-%dT%H:%M:%SZ"),
      buildTag = buildTagRaw,
      version = tostring(Atlas.Version or ""),
      executor = safeExecutorName(),
      placeId = game and game.PlaceId or 0,
      userHash = getUserHash(),
      clockSkewSec = math.floor((srvNow - osNow) * 10) / 10,
      beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0,
      config = buildSanitizedConfigSnapshot(),
    }
  end

  local function workerPutFile(fileName, rawContent)
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false, 0, "HttpRequestRaw unavailable"
    end
    local baseUrl = (trimStr(cfg.workerUrl or DEFAULT_WORKER_URL):gsub("/+$", ""))
    if string.sub(baseUrl, 1, 8) ~= "https://" then
      return false, 0, "Invalid Worker URL"
    end
    local bodyJson = jsonEncodeSafe({
      sessionDate = sessionDate,
      sessionId = sessionId,
      fileName = fileName,
      content = rawContent,
    })
    if not bodyJson then
      return false, 0, "JSONEncode failed"
    end
    local resp = Atlas.Utils.HttpRequestRaw({
      Method = "POST",
      Url = baseUrl .. "/ingest",
      Headers = {
        ["Content-Type"] = "application/json",
        ["X-Atlas-Ingest"] = WORKER_INGEST_HEADER,
        ["User-Agent"] = "AtlasBSS-Telemetry",
      },
      Body = bodyJson,
    })
    if resp and resp.ok and (resp.status == 200 or resp.status == 201) then
      return true, resp.status, nil
    end
    local status = resp and resp.status or 0
    local errText = sanitizeText(resp and (resp.err or resp.body) or "Worker HTTP request failed", 240)
    return false, status, ("Worker HTTP " .. tostring(status) .. ": " .. errText)
  end

  local function putRemoteFile(fileName, rawContent, commitMsg, useGitHub, useWorker)
    if useGitHub then
      local basePrefix = "sessions/" .. sessionDate .. "/" .. sessionId .. "/"
      local okG, stG, errG = githubPutFile(basePrefix .. fileName, rawContent, commitMsg)
      if okG or not useWorker then
        return okG, stG, errG
      end
    end
    if useWorker then
      return workerPutFile(fileName, rawContent)
    end
    return false, 0, "No remote telemetry sink configured"
  end

  local uploadingNow = false
  local function uploadRemote(reason, forceNow)
    local anyRemote, useWorker, useGitHub = isRemoteUploadEnabled()
    if uploadingNow or not cfg.enabled or not anyRemote then
      return false, "disabled_or_busy"
    end
    local nowClk = os.clock()
    if not forceNow and nowClk < nextRetryAt then
      return false, "backoff"
    end
    uploadingNow = true
    local okAll, errOut = true, nil

    if not metaUploaded then
      local metaJson = jsonEncodeSafe(buildMetaPayload())
      if metaJson then
        local okM, stM, errM = putRemoteFile("meta.json", metaJson .. "\n", "telemetry: session meta " .. sessionId, useGitHub, useWorker)
        if okM then
          metaUploaded = true
        else
          okAll = false
          errOut = errM
          lastUploadOk = false
          lastUploadErr = errM
          if stM == 401 or stM == 403 then
            backoffStep = 3
            nextRetryAt = os.clock() + 600
          else
            backoffStep = math.min(backoffStep + 1, 3)
            local delays = { 60, 180, 600 }
            nextRetryAt = os.clock() + delays[backoffStep]
          end
        end
      end
    end

    if okAll and #remoteQueue > 0 then
      local batchLines = {}
      local batchBytes = 0
      while #remoteQueue > 0 do
        local nxt = remoteQueue[1]
        if #batchLines > 0 and (batchBytes + #nxt) > MAX_REMOTE_CHUNK_BYTES then
          break
        end
        table.remove(remoteQueue, 1)
        remoteQueueBytes = math.max(0, remoteQueueBytes - #nxt)
        table.insert(batchLines, nxt)
        batchBytes = batchBytes + #nxt
      end
      if #batchLines > 0 then
        local payloadStr = table.concat(batchLines)
        local chunkName = string.format("chunk_%04d.jsonl", nextChunkSeq)
        local okC, stC, errC = putRemoteFile(chunkName, payloadStr, "telemetry: " .. sessionId .. " " .. chunkName .. " (" .. tostring(reason or "auto") .. ")", useGitHub, useWorker)
        if okC then
          nextChunkSeq = nextChunkSeq + 1
          uploadedChunks = uploadedChunks + 1
          lastUploadAt = os.clock()
          lastUploadOk = true
          lastUploadErr = nil
          backoffStep = 0
          nextRetryAt = 0
          errorBurstCount = 0
        else
          -- Re-queue lines at front so data is not lost on transient error
          for i = #batchLines, 1, -1 do
            table.insert(remoteQueue, 1, batchLines[i])
            remoteQueueBytes = remoteQueueBytes + #batchLines[i]
          end
          okAll = false
          errOut = errC
          lastUploadOk = false
          lastUploadErr = errC
          if stC == 401 or stC == 403 then
            backoffStep = 3
            nextRetryAt = os.clock() + 600
          else
            backoffStep = math.min(backoffStep + 1, 3)
            local delays = { 60, 180, 600 }
            nextRetryAt = os.clock() + delays[backoffStep]
          end
        end
      end
    end

    uploadingNow = false
    return okAll, errOut
  end

  local function readCoreNumber(statName)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and (lp:FindFirstChild("CoreStats") or (type(lp) == "table" and lp.CoreStats or nil))
    local obj = cs and (cs:FindFirstChild(statName) or (type(cs) == "table" and cs[statName] or nil))
    local v = obj and obj.Value
    return (type(v) == "number" and v == v) and v or nil
  end

  local function readStatsSafe()
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if not (csc and type(csc.Get) == "function") then
      return nil
    end
    local ok1, st1 = pcall(Atlas.ClientStatCache, csc.Get, csc)
    if ok1 and type(st1) == "table" then
      return st1
    end
    local ok2, st2 = pcall(Atlas.ClientStatCache, csc.Get)
    if ok2 and type(st2) == "table" then
      return st2
    end
    return nil
  end

  local function countTableKeys(tbl)
    if type(tbl) ~= "table" then
      return 0
    end
    local n = 0
    for _ in pairs(tbl) do
      n = n + 1
    end
    return n
  end

  local function summarizeActiveQuests(nowClk)
    local out = {}
    local stalled = {}
    local stats = readStatsSafe()
    local active = (type(stats) == "table" and type(stats.Quests) == "table") and stats.Quests.Active or nil
    if type(active) ~= "table" then
      return out, stalled
    end
    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local qMod = Atlas.Modules and Atlas.Modules.Quests
    local aqCfg = (Atlas.Config and Atlas.Config.autoquest) or {}
    local aqEnabled = (aqCfg.enabled == true)
    local checkNpcFn = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.CheckNpc
    local isRunning = (Atlas.State and Atlas.State.IsRunning) == true
    local seenTitles = {}
    for _, item in ipairs(active) do
      if type(item) == "table" then
        local qName = item.Name
        local qDef = (qName and type(qTypes) == "table") and qTypes[qName] or nil
        if type(qDef) == "table" and not qDef.Hidden then
          local title = tostring(qDef.DisplayName or qDef.Name or qName or "Unknown")
          seenTitles[title] = true
          local themeOk = (aqCfg.xmas == true and qDef.Theme == "Xmas") or (qDef.Theme ~= "Xmas")
          local npcTracked = themeOk and (type(checkNpcFn) ~= "function" or checkNpcFn(qDef.NPC, aqCfg, qDef) == true)
          local sumPct, cnt = 0, 0
          local unfin = {}
          if type(qMod) == "table" and type(qMod.Progress) == "function" and type(qDef.Tasks) == "table" then
            local okP, progList = pcall(Atlas.ClientStatCache, qMod.Progress, nil, qDef.Name or qName, stats)
            if not (okP and type(progList) == "table") then
              okP, progList = pcall(Atlas.ClientStatCache, qMod.Progress, qMod, qDef.Name or qName, stats)
            end
            if okP and type(progList) == "table" then
              for taskIdx, progEntry in pairs(progList) do
                local pct = (type(progEntry) == "table" and tonumber(progEntry[1])) or 1
                pct = math.clamp(pct, 0, 1)
                sumPct = sumPct + pct
                cnt = cnt + 1
                local tDef = qDef.Tasks[taskIdx]
                if pct < 1 and #unfin < 8 and type(tDef) == "table" then
                  local detail = tDef.Zone or tDef.MonsterType or tDef.Toy or tDef.Tag or tDef.Item or tDef.Color
                  local detStr = (type(detail) == "string" and #detail > 0) and ("(" .. detail .. ")") or ""
                  table.insert(unfin, tostring(tDef.Type or "?") .. detStr .. ":" .. tostring(math.floor(pct * 100)) .. "%")
                end
              end
            end
          end
          local avgPct = (cnt > 0) and (math.floor((sumPct / cnt) * 1000) / 10) or nil
          if #out < 20 then
            table.insert(out, {
              title = title,
              npc = qDef.NPC and tostring(qDef.NPC) or nil,
              tracked = npcTracked,
              pct = avgPct,
              left = unfin,
            })
          end
          if aqEnabled and npcTracked and isRunning and avgPct ~= nil and avgPct < 100 then
            local prev = questProgressTracker[title]
            if not prev or math.abs((prev.pct or -1) - avgPct) >= 0.1 then
              questProgressTracker[title] = { pct = avgPct, changedAt = nowClk, lastAnomalyAt = 0 }
            else
              local stalledSec = nowClk - (prev.changedAt or nowClk)
              if stalledSec >= 600 and (nowClk - (prev.lastAnomalyAt or 0)) >= 600 then
                prev.lastAnomalyAt = nowClk
                table.insert(stalled, {
                  quest = title,
                  npc = qDef.NPC and tostring(qDef.NPC) or nil,
                  pct = avgPct,
                  stalledSec = math.floor(stalledSec),
                  left = unfin,
                })
              end
            end
          end
        end
      end
    end
    for title in pairs(questProgressTracker) do
      if not seenTitles[title] then
        questProgressTracker[title] = nil
      end
    end
    return out, stalled
  end

  local function buildRuntimeSnapshot()
    local nowClk = os.clock()
    local srvNow = safeServerNow()
    local osNow = os.time()
    local hrp = Atlas.Player and Atlas.Player.HRP
    local curField = Atlas.State and Atlas.State.CurrentField
    local rawField = nil
    if hrp and hrp.Position and Atlas.Movement and type(Atlas.Movement.RawHelper) == "function" then
      local okR, rf = pcall(Atlas.Movement.RawHelper, hrp.Position)
      if okR then rawField = rf end
    end
    local pollen = readCoreNumber("Pollen")
    local cap = readCoreNumber("Capacity")
    local honey = readCoreNumber("Honey")
    local ft = Atlas.State and Atlas.State.FarmTelemetry
    local ftSnap = nil
    if type(ft) == "table" then
      local tot = math.max(1, (ft.fieldTime or 0) + (ft.travelTime or 0) + (ft.convertTime or 0))
      ftSnap = {
        fieldPct = math.floor(((ft.fieldTime or 0) / tot) * 1000) / 10,
        travelPct = math.floor(((ft.travelTime or 0) / tot) * 1000) / 10,
        convertPct = math.floor(((ft.convertTime or 0) / tot) * 1000) / 10,
        pollenRate = math.floor(tonumber(ft.pollenRate) or 0),
        stuckAborts = tonumber(ft.stuckAborts) or 0,
      }
    end
    local activeTaskFlags = {}
    if Atlas.TaskManager and type(Atlas.TaskManager.tasks) == "table" then
      for k, v in pairs(Atlas.TaskManager.tasks) do
        if v then
          table.insert(activeTaskFlags, tostring(k))
        end
      end
      table.sort(activeTaskFlags)
    end
    local backoffs = {}
    local trk = Atlas.State and Atlas.State.Trackers
    if type(trk) == "table" then
      if type(trk.mobNoAggroUntil) == "table" then
        for sp, ut in pairs(trk.mobNoAggroUntil) do
          if type(ut) == "number" and ut > nowClk then
            backoffs["mob:" .. tostring(sp)] = math.floor(ut - nowClk)
          end
        end
      end
      if type(trk.bossMissingUntil) == "table" then
        for sp, ut in pairs(trk.bossMissingUntil) do
          if type(ut) == "number" and ut > nowClk then
            backoffs["boss:" .. tostring(sp)] = math.floor(ut - nowClk)
          end
        end
      end
    end
    local questsSummary, stalledQuests = summarizeActiveQuests(nowClk)
    local apDiag = Atlas.State and Atlas.State.AutoProgDiag
    local qState = Atlas.State and Atlas.State.Quests
    local liveTrackers = type(trk) == "table" and {
      mobs = countTableKeys(trk.mob),
      vicious = countTableKeys(trk.vicious) + countTableKeys(trk.viciousgifted),
      windy = (trk.windymob ~= nil and next(trk.windymob) ~= nil),
      mondo = (trk.mondo ~= nil),
      sprouts = countTableKeys(trk.sprout),
      puffs = countTableKeys(trk.puffshroom),
    } or nil
    return {
      isRunning = (Atlas.State and Atlas.State.IsRunning) == true,
      autofarmOn = (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.enabled) == true,
      autoquestOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled) == true,
      autoprogOn = (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) == true,
      status = Atlas.TaskManager and Atlas.TaskManager.status or nil,
      lastStatus = Atlas.State and Atlas.State.LastStatusText or nil,
      currentQuest = qState and qState.CurrentLabel or nil,
      questQueueFarm = (qState and type(qState.list) == "table") and #qState.list or 0,
      questQueuePrio = (qState and type(qState.priority) == "table") and #qState.priority or ((qState and type(qState.prio) == "table") and #qState.prio or 0),
      task1 = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name or nil,
      task2 = Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name or nil,
      curField = curField,
      rawField = rawField,
      pos = hrp and hrp.Position or nil,
      pollen = pollen,
      cap = cap,
      bagPct = (pollen and cap and cap > 0) and math.floor((pollen / cap) * 1000) / 10 or nil,
      honey = honey,
      beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0,
      clockSkewSec = math.floor((srvNow - osNow) * 10) / 10,
      farmTel = ftSnap,
      activeTasks = activeTaskFlags,
      liveTrackers = liveTrackers,
      backoffs = backoffs,
      quests = questsSummary,
      autoprog = apDiag,
      toysDiag = Atlas.State and Atlas.State.ToysDiag or nil,
      plantersDiag = Atlas.State and Atlas.State.PlantersDiag or nil,
    }, stalledQuests
  end

  local function emitPeriodicSnapshot()
    if not cfg.enabled then
      return
    end
    local snap, stalledQuests = buildRuntimeSnapshot()
    emitEvent("snapshot", "info", snap)
    if type(stalledQuests) == "table" and #stalledQuests > 0 then
      local qdNeeds = Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.needs or nil
      for _, sq in ipairs(stalledQuests) do
        emitEvent("anomaly", "warn", {
          type = "quest_stalled",
          quest = sq.quest,
          npc = sq.npc,
          pct = sq.pct,
          stalledSec = sq.stalledSec,
          left = sq.left,
          curField = snap.curField,
          activeTasks = snap.activeTasks,
          qdNeeds = qdNeeds,
        }, "qstall:" .. tostring(sq.quest))
      end
    end
    local ap = snap.autoprog
    if type(ap) == "table" and snap.autoprogOn and snap.isRunning then
      local gKey = tostring(ap.nextGoal or "")
      if gKey ~= "" and ap.canAfford == true then
        if autoProgGoalStreak.goal == gKey then
          autoProgGoalStreak.count = autoProgGoalStreak.count + 1
        else
          autoProgGoalStreak.goal = gKey
          autoProgGoalStreak.count = 1
        end
        local nowClk = os.clock()
        if autoProgGoalStreak.count >= 3 and (nowClk - autoProgGoalStreak.lastAnomalyAt) >= 360 then
          autoProgGoalStreak.lastAnomalyAt = nowClk
          emitEvent("anomaly", "warn", {
            type = "autoprog_stalled",
            goal = gKey,
            streak = autoProgGoalStreak.count,
            tier = ap.tier,
            honey = snap.honey,
            lastFail = ap.lastFail,
          }, "apstall:" .. gKey)
        end
      else
        autoProgGoalStreak.goal = nil
        autoProgGoalStreak.count = 0
      end
    end
  end

  local Telemetry = {}

  Telemetry.Emit = emitEvent

  Telemetry.RecordError = function(source, errMsg, traceback)
    local msgStr = sanitizeText(errMsg, 800)
    local tbStr = traceback and sanitizeText(traceback, 2200) or nil
    local sig = tostring(source) .. ":" .. string.gsub(msgStr, "%d+", "#")
    return emitEvent("err", "error", {
      source = tostring(source or "unknown"),
      message = msgStr,
      traceback = tbStr,
      field = Atlas.State and Atlas.State.CurrentField or nil,
      task1 = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name or nil,
      task2 = Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name or nil,
    }, sig)
  end

  Telemetry.RecordTaskTransition = function(info)
    if not cfg.enabled or type(info) ~= "table" then
      return
    end
    local nowClk = os.clock()
    local entry = {
      t = math.floor(nowClk * 10) / 10,
      name = tostring(info.name or "unknown"),
      res = info.res ~= nil and tostring(info.res) or "nil",
      dur = info.dur and (math.floor(info.dur * 100) / 100) or 0,
      moved = info.moved and (math.floor(info.moved * 10) / 10) or nil,
      cancelled = info.cancelled == true,
      field = info.field and tostring(info.field) or nil,
      status = Atlas.State and Atlas.State.LastStatusText or nil,
    }
    table.insert(recentTransitions, entry)
    while #recentTransitions > 20 do
      table.remove(recentTransitions, 1)
    end
    if entry.dur >= 1.5 or entry.cancelled or (entry.res ~= "farm" and entry.res ~= "nil") then
      emitEvent("task", entry.dur >= 10 and "warn" or "info", entry)
    end
    -- Ping-pong detector: >= 6 switches among competing non-dialog/non-rare tasks within 25 seconds
    local PING_PONG_IGNORED = { menus = true, rare = true }
    local swCount = 0
    local prevName = nil
    for i = #recentTransitions, 1, -1 do
      local it = recentTransitions[i]
      if (nowClk - it.t) > 25 then
        break
      end
      if not PING_PONG_IGNORED[it.name] and it.name ~= prevName then
        swCount = swCount + 1
        prevName = it.name
      end
    end
    if swCount >= 6 and (nowClk - lastPingPongEmitAt) >= 45 then
      lastPingPongEmitAt = nowClk
      local slice = {}
      local startIdx = math.max(1, #recentTransitions - 14)
      for i = startIdx, #recentTransitions do
        table.insert(slice, recentTransitions[i])
      end
      emitEvent("anomaly", "warn", {
        type = "ping_pong",
        switches = swCount,
        windowSec = 25,
        recent = slice,
      }, "ping_pong")
    end
  end

  Telemetry.MarkBugMoment = function(note)
    local snap = buildRuntimeSnapshot()
    local slice = {}
    for _, it in ipairs(recentTransitions) do
      table.insert(slice, it)
    end
    emitEvent("user_bug_mark", "warn", {
      note = sanitizeText(note or "Manual bug marker", 300),
      snapshot = snap,
      recentTasks = slice,
    })
    flushLocal()
    if isRemoteUploadEnabled() and type(task) == "table" and type(task.spawn) == "function" then
      task.spawn(function()
        uploadRemote("user_bug_mark", true)
      end)
    end
    return true
  end

  Telemetry.FlushNow = function(reason)
    flushLocal()
    if isRemoteUploadEnabled() then
      return uploadRemote(reason or "manual", true)
    end
    return true, nil
  end

  Telemetry.TestConnection = function()
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false, "HttpRequestRaw unavailable"
    end
    local _, useWorker, useGitHub = isRemoteUploadEnabled()
    if useGitHub then
      local owner = trimStr(cfg.owner)
      local repo = trimStr(cfg.repo)
      local token = trimStr(cfg.token)
      local resp = Atlas.Utils.HttpRequestRaw({
        Method = "GET",
        Url = "https://api.github.com/repos/" .. owner .. "/" .. repo,
        Headers = {
          ["Authorization"] = "Bearer " .. token,
          ["Accept"] = "application/vnd.github+json",
          ["X-GitHub-Api-Version"] = "2022-11-28",
          ["User-Agent"] = "AtlasBSS-Telemetry",
        },
      })
      if resp and resp.ok then
        local parsed = jsonDecodeSafe(resp.body)
        local isPriv = type(parsed) == "table" and parsed.private == true
        return true, isPriv and ("OK: private GitHub repo " .. owner .. "/" .. repo) or ("OK (WARNING: repo is PUBLIC!)")
      end
      return false, sanitizeText("GitHub HTTP " .. tostring(resp and resp.status or 0) .. ": " .. tostring(resp and (resp.err or resp.body) or "failed"), 180)
    end
    if useWorker then
      local baseUrl = (trimStr(cfg.workerUrl or DEFAULT_WORKER_URL):gsub("/+$", ""))
      local resp = Atlas.Utils.HttpRequestRaw({
        Method = "GET",
        Url = baseUrl .. "/health",
        Headers = { ["User-Agent"] = "AtlasBSS-Telemetry" },
      })
      if resp and resp.ok then
        return true, "OK: Cloudflare Worker online (zero-config)"
      end
      return false, sanitizeText("Worker HTTP " .. tostring(resp and resp.status or 0) .. ": " .. tostring(resp and (resp.err or resp.body) or "failed"), 180)
    end
    return false, "Enable Cloud Upload (Worker) or GitHub PAT first"
  end

  Telemetry.GetConfig = function()
    return cfg
  end

  Telemetry.SaveConfig = function(updates)
    if type(updates) == "table" then
      if type(updates.enabled) == "boolean" then cfg.enabled = updates.enabled end
      if type(updates.workerEnabled) == "boolean" then cfg.workerEnabled = updates.workerEnabled end
      if type(updates.workerUrl) == "string" and string.sub(trimStr(updates.workerUrl), 1, 8) == "https://" then cfg.workerUrl = (trimStr(updates.workerUrl):gsub("/+$", "")) end
      if type(updates.githubEnabled) == "boolean" then cfg.githubEnabled = updates.githubEnabled end
      if type(updates.owner) == "string" then cfg.owner = trimStr(updates.owner) end
      if type(updates.repo) == "string" then cfg.repo = trimStr(updates.repo) end
      if type(updates.branch) == "string" and #trimStr(updates.branch) > 0 then cfg.branch = trimStr(updates.branch) end
      if type(updates.token) == "string" then cfg.token = trimStr(updates.token) end
      if type(updates.anonymizeUser) == "boolean" then cfg.anonymizeUser = updates.anonymizeUser end
      if type(updates.flushIntervalSec) == "number" then cfg.flushIntervalSec = math.clamp(math.floor(updates.flushIntervalSec), 30, 900) end
    end
    backoffStep = 0
    nextRetryAt = 0
    return saveConfig()
  end

  Telemetry.GetStatus = function()
    local _, useWorker, useGitHub = isRemoteUploadEnabled()
    return {
      sessionId = sessionId,
      localPath = currentLocalPath(),
      enabled = cfg.enabled,
      workerEnabled = cfg.workerEnabled ~= false,
      githubEnabled = cfg.githubEnabled,
      activeSink = useGitHub and ("GitHub (" .. cfg.owner .. "/" .. cfg.repo .. ")") or (useWorker and "Cloudflare Worker (Auto)" or "Local Only"),
      repo = cfg.owner .. "/" .. cfg.repo,
      hasToken = (#trimStr(cfg.token) > 0),
      totalEvents = totalEventsEmitted,
      pendingRemote = #remoteQueue,
      uploadedChunks = uploadedChunks,
      lastUploadOk = lastUploadOk,
      lastUploadErr = lastUploadErr,
    }
  end

  Telemetry.Start = function()
    if started then
      return
    end
    started = true
    emitEvent("meta", "info", buildMetaPayload())
    flushLocal()
    if not (Atlas.ThreadManager and Atlas.ThreadManager.Add) then
      return
    end
    Atlas.ThreadManager:Add("telemetry_local", function()
      while not unloading and Atlas.State and Atlas.State.SyncCounter ~= nil do
        task.wait(3)
        flushLocal()
      end
      flushLocal()
    end)
    Atlas.ThreadManager:Add("telemetry_snapshot", function()
      task.wait(10)
      if not unloading and Atlas.State and Atlas.State.SyncCounter ~= nil then
        pcall(emitPeriodicSnapshot)
      end
      while not unloading and Atlas.State and Atlas.State.SyncCounter ~= nil do
        local waitSec = math.clamp(tonumber(cfg.snapshotIntervalSec) or 120, 30, 600)
        task.wait(waitSec)
        if not unloading and Atlas.State and Atlas.State.SyncCounter ~= nil then
          pcall(emitPeriodicSnapshot)
        end
      end
    end)
    Atlas.ThreadManager:Add("telemetry_github", function()
      while not unloading and Atlas.State and Atlas.State.SyncCounter ~= nil do
        task.wait((lastUploadAt == 0) and 6 or 15)
        if not unloading and cfg.enabled and isRemoteUploadEnabled() and Atlas.State and Atlas.State.SyncCounter ~= nil then
          local nowClk = os.clock()
          local interval = math.clamp(tonumber(cfg.flushIntervalSec) or 240, 30, 900)
          local dueByTime = (lastUploadAt == 0 and #remoteQueue > 0) or ((nowClk - lastUploadAt) >= interval and #remoteQueue > 0)
          local dueBySize = remoteQueueBytes >= (48 * 1024)
          local dueByErr = (errorBurstCount >= 3) and ((nowClk - lastUploadAt) >= 30)
          if dueByTime or dueBySize or dueByErr then
            pcall(uploadRemote, dueByErr and "error_burst" or (dueBySize and "size_cap" or "interval"), false)
          end
        end
      end
    end)
  end

  Telemetry.Shutdown = function()
    unloading = true
    flushLocal()
    if isRemoteUploadEnabled() and #remoteQueue > 0 then
      pcall(uploadRemote, "unload", true)
    end
  end

  Atlas.Telemetry = Telemetry
end
