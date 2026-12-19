-- ============================================================================
-- Atlas BSS :: features/autohop.lua
-- Standalone Sprout AutoHop (any rarity) + Persistent Telegram Bot Loot Reports
-- Isolated from main Autofarm: runs independently, survives server hops via
-- disk state (atlas1/autohop_state.json + atlas1/autohop_telegram.json), and
-- always flies via standalone Tween mode without touching Setup -> Movement.
-- ============================================================================

return function(Atlas)
  local LEGACY_STATE_PATH = "atlas1/autohop_state.json"
  local TG_PATH = "atlas1/autohop_telegram.json"
  local LEGACY_FAST_PATH = "atlas1/autohop_fast.json"
  local CLUSTER_PATH = "atlas1/autohop_cluster.json"
  local DEFAULT_RELAY_URL = "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev"
  local RELAY_HEADER_KEY = "x-atlas-hop"
  local RELAY_HEADER_VAL = "atlas-hop-v1"
  local VISITED_TTL_SEC = 1800 -- 30 min memory of visited servers
  local VISITED_MAX = 200
  local POOL_TTL_SEC = 300 -- 5 min cache for Roblox public server list
  local MAX_SPROUT_SEC = 240 -- safety cap per sprout
  local LOOT_MAX_SEC = 28
  local LOOT_MIN_SEC = 3.5 -- guarantee full sprout burst finishes spawning & landing
  local LOOT_IDLE_EXIT_SEC = 2.5
  local LOOT_EMPTY_EXIT_SEC = 5.5
  local TOKEN_LINK_ICON = "1629547638"
  local HONEY_TOKEN_ICON = "1472135114"

  local function getUserIdStr()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp and Atlas.Services and Atlas.Services.Players then
      lp = Atlas.Services.Players.LocalPlayer
    end
    local uid = lp and lp.UserId
    if type(uid) == "number" and uid ~= 0 then
      return tostring(uid)
    end
    return nil
  end

  local function getAccPath()
    local uid = getUserIdStr()
    return uid and ("atlas1/autohop_acc_" .. uid .. ".json") or LEGACY_FAST_PATH
  end

  local function getStatePath()
    local uid = getUserIdStr()
    return uid and ("atlas1/autohop_state_" .. uid .. ".json") or LEGACY_STATE_PATH
  end

  local SPROUT_RARITY_BY_COLOR = {
    ["Sage green"] = 1,
    ["Light grey metallic"] = 2,
    ["Medium blue"] = 3,
    Alder = 4,
  }

  local SPROUT_RARITY_NAMES = {
    [1] = "Basic",
    [2] = "Rare",
    [3] = "Moon",
    [4] = "Gummy",
    [5] = "Epic+",
  }

  local MIN_RARITY_MAP = {
    ["Any"] = 1,
    ["Rare+"] = 2,
    ["Moon+"] = 3,
    ["Gummy+"] = 4,
    ["Epic+"] = 5,
  }

  local function parseMinRarity(raw)
    if type(raw) == "number" then
      return math.clamp(math.floor(raw), 1, 5)
    end
    return MIN_RARITY_MAP[tostring(raw or "Any")] or 1
  end

  local function sanitizeRoomCode(raw)
    local s = string.lower(tostring(raw or ""))
    s = (string.match(s, "^%s*(.-)%s*$") or "")
    s = string.gsub(s, "[^%w_%-]", "")
    if #s < 3 then
      return "atlas1"
    end
    return string.sub(s, 1, 40)
  end

  local function trimStr(s)
    if type(s) ~= "string" then
      return ""
    end
    return (string.match(s, "^%s*(.-)%s*$")) or ""
  end

  local function ensureAtlasDir()
    if type(makefolder) ~= "function" then
      return false
    end
    local ok = pcall(function()
      if type(isfolder) ~= "function" or not isfolder("atlas1") then
        makefolder("atlas1")
      end
    end)
    return ok == true
  end

  local function jsonEncodeSafe(tbl)
    local http = Atlas.Services and Atlas.Services.HttpService
    if not (http and type(http.JSONEncode) == "function") then
      return nil
    end
    local ok, res = pcall(http.JSONEncode, http, tbl)
    return (ok and type(res) == "string") and res or nil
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
    return (ok and type(res) == "table") and res or nil
  end

  local function readJsonFile(path)
    if type(readfile) ~= "function" then
      return nil
    end
    if type(isfile) == "function" then
      local okEx, ex = pcall(isfile, path)
      if not (okEx and ex) then
        return nil
      end
    end
    local okR, raw = pcall(readfile, path)
    if not (okR and type(raw) == "string" and #raw > 0) then
      return nil
    end
    return jsonDecodeSafe(raw)
  end

  local function writeJsonFile(path, tbl)
    if type(writefile) ~= "function" then
      return false
    end
    ensureAtlasDir()
    local enc = jsonEncodeSafe(tbl)
    if not enc then
      return false
    end
    local ok = pcall(writefile, path, enc)
    return ok == true
  end

  local function consoleLog(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.log) == "function" then
      pcall(Atlas.UI.Console.log, ...)
    end
  end

  local function consoleWarn(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.warn) == "function" then
      pcall(Atlas.UI.Console.warn, ...)
    end
  end

  local function consoleStatus(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.status) == "function" then
      pcall(Atlas.UI.Console.status, nil, ...)
    end
  end

  local function setLiveAction(text, cat)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.setLiveAction) == "function" then
      pcall(Atlas.UI.Console.setLiveAction, text, cat or "farm")
    end
  end

  local function clearLiveAction(text)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.clearLiveAction) == "function" then
      pcall(Atlas.UI.Console.clearLiveAction, text)
    end
  end

  local function escapeHtml(s)
    local out = tostring(s or "")
    out = string.gsub(out, "&", "&amp;")
    out = string.gsub(out, "<", "&lt;")
    out = string.gsub(out, ">", "&gt;")
    return out
  end

  local function prettifyItemName(eggKey)
    local keyStr = tostring(eggKey or "Unknown")
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) == "table" then
      local def = eggTypes[keyStr]
      if type(def) == "table" and type(def.DisplayName) == "string" and #def.DisplayName > 0 then
        return def.DisplayName
      end
    end
    local spaced = string.gsub(keyStr, "(%l)(%u)", "%1 %2")
    return spaced
  end

  local function formatDurationHM(sec)
    local s = math.max(0, math.floor(tonumber(sec) or 0))
    local h = math.floor(s / 3600)
    local m = math.floor((s % 3600) / 60)
    if h > 0 then
      return string.format("%dч %02dм", h, m)
    end
    return string.format("%dм %02dс", m, s % 60)
  end

  local function formatNumberShort(n)
    if Atlas.Utils and type(Atlas.Utils.FormatNumber) == "function" then
      local ok, s = pcall(Atlas.Utils.FormatNumber, n)
      if ok and type(s) == "string" then
        return s
      end
    end
    return tostring(math.floor(tonumber(n) or 0))
  end

  -- --------------------------------------------------------------------------
  -- Persistent Session State & Telegram Secret Config
  -- --------------------------------------------------------------------------
  local function newDefaultState()
    local nowU = os.time()
    return {
      sessionStartUnix = nowU,
      lastReportUnix = nowU,
      serversChecked = 0,
      periodServers = 0,
      sproutsPopped = 0,
      periodSprouts = 0,
      sproutsByRarity = {},
      periodByRarity = {},
      periodDrops = {},
      totalDrops = {},
      periodHoney = 0,
      totalHoney = 0,
      lastKnownBeeCount = 0,
      pendingClaim = nil,
      visitedJobs = {},
      serverPool = { fetchedAt = 0, servers = {} },
    }
  end

  local state = newDefaultState()
  local tgCfg = {
    token = "",
    chatId = "",
    chatLabel = "",
    botUsername = "",
    customOverride = false,
  }
  local CTRL_ROOM = "atlas1"
  local _sendingReport = false
  local _lastPeriodicSentClk = -1000

  local runtimeStatus = {
    phase = "Idle",
    lastError = nil,
    tgLastStatus = "Not tested",
    tgLastOk = nil,
    lastReportAt = 0,
    running = false,
    scoutsOnline = 0,
    mainsOnline = 0,
    queueSize = 0,
    roomScanned = 0,
    roomSprouts = 0,
    claimsTotal = 0,
    roomStatusText = "",
  }
  local _statusListeners = {}
  local _countedJobId = nil
  local _activeCtx = nil
  local _tpFailedFlag = false
  local _tpFailedMsg = nil

  local function notifyUiStatus()
    for i = 1, #_statusListeners do
      local cb = _statusListeners[i]
      if type(cb) == "function" then
        pcall(cb)
      end
    end
  end

  local function setPhase(phaseText)
    runtimeStatus.phase = tostring(phaseText or "Idle")
    notifyUiStatus()
  end

  local function loadStateFromDisk()
    local dec = readJsonFile(getStatePath()) or readJsonFile(LEGACY_STATE_PATH)
    if type(dec) ~= "table" then
      state = newDefaultState()
      return
    end
    local def = newDefaultState()
    state = {
      sessionStartUnix = tonumber(dec.sessionStartUnix) or def.sessionStartUnix,
      lastReportUnix = tonumber(dec.lastReportUnix) or def.lastReportUnix,
      serversChecked = tonumber(dec.serversChecked) or 0,
      periodServers = tonumber(dec.periodServers) or 0,
      sproutsPopped = tonumber(dec.sproutsPopped) or 0,
      periodSprouts = tonumber(dec.periodSprouts) or 0,
      sproutsByRarity = type(dec.sproutsByRarity) == "table" and dec.sproutsByRarity or {},
      periodByRarity = type(dec.periodByRarity) == "table" and dec.periodByRarity or {},
      periodDrops = type(dec.periodDrops) == "table" and dec.periodDrops or {},
      totalDrops = type(dec.totalDrops) == "table" and dec.totalDrops or {},
      periodHoney = tonumber(dec.periodHoney) or 0,
      totalHoney = tonumber(dec.totalHoney) or 0,
      lastKnownBeeCount = tonumber(dec.lastKnownBeeCount) or 0,
      pendingClaim = (type(dec.pendingClaim) == "table" and type(dec.pendingClaim.jobId) == "string") and dec.pendingClaim or nil,
      visitedJobs = type(dec.visitedJobs) == "table" and dec.visitedJobs or {},
      serverPool = (type(dec.serverPool) == "table" and type(dec.serverPool.servers) == "table")
        and { fetchedAt = tonumber(dec.serverPool.fetchedAt) or 0, servers = dec.serverPool.servers }
        or { fetchedAt = 0, servers = {} },
    }
  end

  local function pruneVisitedJobs(nowUnix)
    local nowU = nowUnix or os.time()
    local kept = {}
    for jid, ts in pairs(state.visitedJobs) do
      local tNum = tonumber(ts) or 0
      if type(jid) == "string" and #jid > 0 and (nowU - tNum) < VISITED_TTL_SEC then
        kept[#kept + 1] = { id = jid, ts = tNum }
      end
    end
    if #kept > VISITED_MAX then
      table.sort(kept, function(a, b) return a.ts > b.ts end)
    end
    local nextMap = {}
    local limit = math.min(#kept, VISITED_MAX)
    for i = 1, limit do
      nextMap[kept[i].id] = kept[i].ts
    end
    state.visitedJobs = nextMap
  end

  local function saveStateToDisk()
    pruneVisitedJobs(os.time())
    writeJsonFile(getStatePath(), state)
  end

  local function loadTgFromDisk()
    local dec = readJsonFile(TG_PATH)
    if type(dec) ~= "table" then
      return
    end
    if type(dec.token) == "string" then tgCfg.token = trimStr(dec.token) end
    if type(dec.chatId) == "string" or type(dec.chatId) == "number" then
      tgCfg.chatId = trimStr(tostring(dec.chatId))
    end
    if type(dec.chatLabel) == "string" then tgCfg.chatLabel = trimStr(dec.chatLabel) end
    if type(dec.botUsername) == "string" then tgCfg.botUsername = trimStr(dec.botUsername) end
    tgCfg.customOverride = (dec.customOverride == true)
  end

  local function saveTgToDisk()
    return writeJsonFile(TG_PATH, tgCfg)
  end

  local function parseIntervalMin(rawVal)
    if type(rawVal) == "number" then
      return math.clamp(math.floor(rawVal), 1, 60)
    end
    local n = tonumber(string.match(tostring(rawVal or "5"), "%d+"))
    return math.clamp(math.floor(n or 5), 1, 60)
  end

  local function getSafeBeeCount()
    local b = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
    if b <= 0 and Atlas.ClientStatCache and Atlas.GameModules and Atlas.GameModules.ClientStatCache
      and Atlas.Modules and Atlas.Modules.StatTools and type(Atlas.Modules.StatTools.CountBees) == "function" then
      local okS, stData = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okS and type(stData) == "table" then
        local okC, cnt = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.CountBees, stData)
        if okC and type(cnt) == "number" and cnt > 0 then
          b = cnt
          if Atlas.Player then Atlas.Player.BeeCount = cnt end
        end
      end
    end
    if b > 0 then
      if (tonumber(state.lastKnownBeeCount) or 0) ~= b then
        state.lastKnownBeeCount = b
      end
      return b
    end
    local cached = tonumber(state.lastKnownBeeCount) or 0
    return (cached > 0) and cached or 0
  end

  local function getBlockedFieldsList()
    local blocked = {}
    if Atlas.Features and type(Atlas.Features.IsFieldBlockedByBoss) == "function" then
      for _, fName in ipairs({ "Stump Field", "Coconut Field" }) do
        local okB, isB = pcall(Atlas.Features.IsFieldBlockedByBoss, fName)
        if okB and isB == true then
          blocked[#blocked + 1] = fName
        end
      end
    end
    return blocked
  end

  local function syncFastConfig(forceDisabled, isManual)
    local cfg = Atlas.Config and Atlas.Config.autohop or {}
    local isOn = (not forceDisabled) and (cfg.enabled == true)
    local scanVal = tonumber(cfg.hop_delay)
    local scanSec = (type(scanVal) == "number" and scanVal <= 0) and 0.6 or math.clamp(scanVal or 1, 0.5, 15)
    local bees = getSafeBeeCount()
    if bees <= 0 then bees = 35 end
    local mode = tostring(cfg.mode or "Solo")
    if mode ~= "Solo" and mode ~= "Scout (Twink)" and mode ~= "Main" then
      mode = "Solo"
    end
    local room = sanitizeRoomCode(cfg.room)
    local accPath = getAccPath()
    local prevAcc = readJsonFile(accPath)
    local manualFlag = (isManual == true) or (type(prevAcc) == "table" and prevAcc.manual == true) or false
    local okW = writeJsonFile(accPath, {
      enabled = isOn,
      mode = mode,
      room = room,
      min_rarity = tostring(cfg.min_rarity or "Any"),
      minRarity = parseMinRarity(cfg.min_rarity),
      turbo = (cfg.turbo ~= false),
      auto_scout_others = (cfg.auto_scout_others ~= false),
      auto_convert = (cfg.auto_convert ~= false),
      hop_delay = tonumber(cfg.hop_delay) or 1,
      scanSec = scanSec,
      tg_enabled = (cfg.tg_enabled == true),
      tg_interval = tostring(cfg.tg_interval or "5 min"),
      tgEnabled = (cfg.tg_enabled == true),
      tgIntervalMin = parseIntervalMin(cfg.tg_interval),
      beeCount = bees,
      relayUrl = DEFAULT_RELAY_URL,
      manual = manualFlag,
      userStopped = false,
    })

    -- Update shared cluster policy when this account is Main (or was previously Main)
    local uid = getUserIdStr()
    if uid then
      local curCluster = readJsonFile(CLUSTER_PATH)
      local isThisMain = (mode == "Main")
      local wasThisMain = (type(curCluster) == "table" and tostring(curCluster.mainUserId or "") == uid)
      if isThisMain then
        writeJsonFile(CLUSTER_PATH, {
          mainUserId = uid,
          room = room,
          active = isOn and (cfg.auto_scout_others ~= false),
          autoScoutOthers = (cfg.auto_scout_others ~= false),
          scanSec = 0.6,
          relayUrl = DEFAULT_RELAY_URL,
        })
      elseif wasThisMain then
        curCluster.active = false
        writeJsonFile(CLUSTER_PATH, curCluster)
      end
    end
    return okW
  end

  local function applyAccountConfig()
    local cfg = Atlas.Config and Atlas.Config.autohop
    if type(cfg) ~= "table" then
      return false
    end
    loadStateFromDisk()
    local uid = getUserIdStr()
    local acc = readJsonFile(getAccPath())
    if type(acc) == "table" then
      if type(acc.enabled) == "boolean" then cfg.enabled = acc.enabled end
      if type(acc.mode) == "string" then cfg.mode = acc.mode end
      if type(acc.room) == "string" and #acc.room >= 3 then cfg.room = sanitizeRoomCode(acc.room) end
      if type(acc.min_rarity) == "string" then cfg.min_rarity = acc.min_rarity end
      if type(acc.turbo) == "boolean" then cfg.turbo = acc.turbo end
      if type(acc.auto_scout_others) == "boolean" then cfg.auto_scout_others = acc.auto_scout_others end
      if type(acc.auto_convert) == "boolean" then cfg.auto_convert = acc.auto_convert end
      if type(acc.hop_delay) == "number" then cfg.hop_delay = acc.hop_delay end
      if type(acc.tg_enabled) == "boolean" then cfg.tg_enabled = acc.tg_enabled end
      if type(acc.tg_interval) == "string" then cfg.tg_interval = acc.tg_interval end
      return true
    end
    -- Unconfigured alt account: inherit Scout role if Main enabled Auto-Scout Alts!
    local cluster = readJsonFile(CLUSTER_PATH)
    if type(cluster) == "table" and cluster.active == true and cluster.autoScoutOthers == true
      and uid and tostring(cluster.mainUserId or "") ~= uid then
      cfg.enabled = true
      cfg.mode = "Scout (Twink)"
      cfg.room = sanitizeRoomCode(cluster.room)
      cfg.turbo = true
      cfg.hop_delay = 0
      cfg.tg_enabled = false
      return true
    end
    return false
  end

  local function relayRequest(method, path, payloadTbl)
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false, nil, "HTTP unavailable"
    end
    local req = {
      Url = DEFAULT_RELAY_URL .. path,
      Method = method,
      Headers = { [RELAY_HEADER_KEY] = RELAY_HEADER_VAL },
    }
    if payloadTbl then
      local body = jsonEncodeSafe(payloadTbl)
      if not body then
        return false, nil, "JSON encode failed"
      end
      req.Headers["Content-Type"] = "application/json"
      req.Body = body
    end
    local resp = Atlas.Utils.HttpRequestRaw(req)
    if not resp then
      return false, nil, "Empty response"
    end
    local dec = type(resp.body) == "string" and jsonDecodeSafe(resp.body) or nil
    if resp.ok and dec and dec.ok == true then
      if dec.scoutsOnline ~= nil then runtimeStatus.scoutsOnline = tonumber(dec.scoutsOnline) or 0 end
      if dec.mainsOnline ~= nil then runtimeStatus.mainsOnline = tonumber(dec.mainsOnline) or 0 end
      if dec.queueSize ~= nil then runtimeStatus.queueSize = tonumber(dec.queueSize) or 0 end
      if dec.serversScanned ~= nil then runtimeStatus.roomScanned = tonumber(dec.serversScanned) or 0 end
      if dec.sproutsFound ~= nil then runtimeStatus.roomSprouts = tonumber(dec.sproutsFound) or 0 end
      if dec.claimsTotal ~= nil then runtimeStatus.claimsTotal = tonumber(dec.claimsTotal) or 0 end
      return true, dec, nil
    end
    return false, dec, tostring((dec and dec.error) or resp.err or ("HTTP " .. tostring(resp.status)))
  end

  local function reportHopEvent(evType, msg, meta, roleOverride, syncCall)
    local cfg = Atlas.Config and Atlas.Config.autohop
    local roomCode = sanitizeRoomCode(cfg and cfg.room)
    local ahMode = tostring((cfg and cfg.mode) or "Solo")
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      pcall(Atlas.Telemetry.Emit, "autohop", (string.find(tostring(evType), "fail", 1, true) or string.find(tostring(evType), "err", 1, true)) and "warn" or "info", {
        type = tostring(evType),
        mode = ahMode,
        room = roomCode,
        msg = tostring(msg or ""),
        meta = meta,
      })
    end
    if ahMode ~= "Main" and ahMode ~= "Scout (Twink)" and not roleOverride then
      return
    end
    local role = roleOverride or ((ahMode == "Scout (Twink)") and "scout" or "main")
    local uid = getUserIdStr() or "0"
    local payload = {
      room = roomCode,
      role = role,
      actorId = ((role == "scout") and "s_" or "m_") .. uid,
      type = tostring(evType or "info"),
      msg = tostring(msg or ""),
      jobId = tostring(game.JobId or ""),
      build = tostring(Atlas.BUILD_TAG or ""),
      phase = tostring(runtimeStatus.phase or ""),
      beeCount = getSafeBeeCount(),
      popped = math.floor(tonumber(state.sproutsPopped) or 0),
      meta = meta,
    }
    if syncCall then
      pcall(relayRequest, "POST", "/v1/hop/event", payload)
    elseif type(task) == "table" and type(task.spawn) == "function" then
      task.spawn(function()
        pcall(relayRequest, "POST", "/v1/hop/event", payload)
      end)
    else
      pcall(relayRequest, "POST", "/v1/hop/event", payload)
    end
  end

  local function consumeUserStopFlag()
    local accPath = getAccPath()
    local f = readJsonFile(accPath)
    if type(f) == "table" and f.userStopped == true then
      f.userStopped = false
      f.enabled = false
      f.manual = true
      writeJsonFile(accPath, f)
      return true
    end
    return false
  end

  loadStateFromDisk()
  loadTgFromDisk()

  -- --------------------------------------------------------------------------
  -- Inventory Snapshot & Exact Sprout Drop Delta
  -- --------------------------------------------------------------------------
  local function getHoneyValue()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp:FindFirstChild("CoreStats")
    local hv = cs and cs:FindFirstChild("Honey")
    if hv and type(hv.Value) == "number" then
      return hv.Value
    end
    return 0
  end

  local function getPollenPct()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp:FindFirstChild("CoreStats")
    local pol = cs and cs:FindFirstChild("Pollen")
    local cap = cs and cs:FindFirstChild("Capacity")
    local pVal = (pol and type(pol.Value) == "number") and pol.Value or 0
    local cVal = (cap and type(cap.Value) == "number") and cap.Value or 0
    if cVal <= 0 then
      return 0
    end
    return (pVal / cVal) * 100
  end

  local function snapshotInventory()
    local snap = { eggs = {}, honey = getHoneyValue() }
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if csc and type(csc.Get) == "function" then
      local ok, stats = pcall(Atlas.ClientStatCache, csc.Get)
      if ok and type(stats) == "table" and type(stats.Eggs) == "table" then
        for k, v in pairs(stats.Eggs) do
          if type(k) == "string" and type(v) == "number" and v == v then
            snap.eggs[k] = v
          end
        end
      end
    end
    return snap
  end

  local function computeAndRecordDelta(beforeSnap, afterSnap, rarityName)
    local gainedList = {}
    if type(beforeSnap) == "table" and type(afterSnap) == "table" then
      local bEggs = beforeSnap.eggs or {}
      local aEggs = afterSnap.eggs or {}
      for k, afterVal in pairs(aEggs) do
        local beforeVal = tonumber(bEggs[k]) or 0
        local diff = math.floor(afterVal - beforeVal)
        if diff > 0 and diff < 10000000 then
          state.periodDrops[k] = (tonumber(state.periodDrops[k]) or 0) + diff
          state.totalDrops[k] = (tonumber(state.totalDrops[k]) or 0) + diff
          gainedList[#gainedList + 1] = { key = k, name = prettifyItemName(k), count = diff }
        end
      end
      local hDiff = (tonumber(afterSnap.honey) or 0) - (tonumber(beforeSnap.honey) or 0)
      if hDiff > 0 then
        state.periodHoney = (tonumber(state.periodHoney) or 0) + hDiff
        state.totalHoney = (tonumber(state.totalHoney) or 0) + hDiff
      end
    end
    state.sproutsPopped = (tonumber(state.sproutsPopped) or 0) + 1
    state.periodSprouts = (tonumber(state.periodSprouts) or 0) + 1
    if type(rarityName) == "string" and #rarityName > 0 then
      state.sproutsByRarity[rarityName] = (tonumber(state.sproutsByRarity[rarityName]) or 0) + 1
      state.periodByRarity[rarityName] = (tonumber(state.periodByRarity[rarityName]) or 0) + 1
    end
    saveStateToDisk()
    return gainedList
  end

  -- --------------------------------------------------------------------------
  -- Telegram Bot API Client (Auto chat_id via getUpdates + HTML Reports)
  -- --------------------------------------------------------------------------
  local function isValidBotToken(tok)
    if type(tok) ~= "string" then
      return false
    end
    local clean = trimStr(tok)
    if #clean < 20 or #clean > 128 or string.find(clean, "[%s%c]") then
      return false
    end
    return string.match(clean, "^%d+:[%w_%-]+$") ~= nil
  end

  local function isValidChatId(cid)
    if type(cid) ~= "string" then
      return false
    end
    local clean = trimStr(cid)
    return string.match(clean, "^%-?%d+$") ~= nil
  end

  local function tgApiCall(token, method, jsonPayload)
    if not isValidBotToken(token) then
      return false, nil, "Invalid Bot Token format"
    end
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false, nil, "Executor HTTP unavailable"
    end
    local req = {
      Url = "https://api.telegram.org/bot" .. token .. "/" .. method,
      Method = jsonPayload and "POST" or "GET",
    }
    if jsonPayload then
      local body = jsonEncodeSafe(jsonPayload)
      if not body then
        return false, nil, "JSON encode failed"
      end
      req.Headers = { ["Content-Type"] = "application/json" }
      req.Body = body
    end
    local resp = Atlas.Utils.HttpRequestRaw(req)
    if not resp then
      return false, nil, "Empty HTTP response"
    end
    local dec = type(resp.body) == "string" and jsonDecodeSafe(resp.body) or nil
    if dec and dec.ok == true then
      return true, dec.result, nil
    end
    local errDesc = (dec and dec.description) or resp.err or ("HTTP " .. tostring(resp.status))
    return false, dec, tostring(errDesc)
  end

  local function extractChatFromUpdates(updates)
    if type(updates) ~= "table" then
      return nil, nil
    end
    for i = #updates, 1, -1 do
      local u = updates[i]
      if type(u) == "table" then
        local msg = u.message or u.edited_message or u.channel_post or u.my_chat_member
        local chat = type(msg) == "table" and msg.chat or nil
        if type(chat) == "table" and chat.id ~= nil then
          local cid = tostring(chat.id)
          local label = ""
          if type(chat.username) == "string" and #chat.username > 0 then
            label = "@" .. chat.username
          elseif type(chat.title) == "string" and #chat.title > 0 then
            label = chat.title
          elseif type(chat.first_name) == "string" and #chat.first_name > 0 then
            label = chat.first_name
          end
          return cid, label
        end
      end
    end
    return nil, nil
  end

  local function detectChatId(forceRefresh)
    local token = trimStr(tgCfg.token)
    if not isValidBotToken(token) then
      runtimeStatus.tgLastOk = false
      runtimeStatus.tgLastStatus = "Invalid Bot Token"
      notifyUiStatus()
      return false, "Вставь корректный Bot Token от @BotFather"
    end
    local okMe, meRes, errMe = tgApiCall(token, "getMe", nil)
    if not okMe then
      runtimeStatus.tgLastOk = false
      runtimeStatus.tgLastStatus = "Token err: " .. tostring(errMe)
      notifyUiStatus()
      return false, "Ошибка токена: " .. tostring(errMe)
    end
    if type(meRes) == "table" and type(meRes.username) == "string" then
      tgCfg.botUsername = meRes.username
    end
    if not forceRefresh and isValidChatId(tgCfg.chatId) then
      saveTgToDisk()
      return true, tgCfg.chatId
    end
    local okUpd, updRes, errUpd = tgApiCall(token, "getUpdates?limit=25", nil)
    if not okUpd and type(errUpd) == "string" and string.find(string.lower(errUpd), "webhook", 1, true) then
      tgApiCall(token, "deleteWebhook?drop_pending_updates=false", nil)
      okUpd, updRes, errUpd = tgApiCall(token, "getUpdates?limit=25", nil)
    end
    if not okUpd then
      runtimeStatus.tgLastOk = false
      runtimeStatus.tgLastStatus = "getUpdates err: " .. tostring(errUpd)
      notifyUiStatus()
      return false, "Ошибка getUpdates: " .. tostring(errUpd)
    end
    local cid, label = extractChatFromUpdates(updRes)
    if not cid then
      local botHint = (#tgCfg.botUsername > 0) and ("@" .. tgCfg.botUsername) or "своему боту"
      runtimeStatus.tgLastOk = false
      runtimeStatus.tgLastStatus = "Send /start to " .. botHint
      notifyUiStatus()
      return false, "Напиши /start " .. botHint .. " в Telegram и нажми Test снова"
    end
    tgCfg.chatId = cid
    tgCfg.chatLabel = label or ""
    saveTgToDisk()
    runtimeStatus.tgLastOk = true
    runtimeStatus.tgLastStatus = "Connected: " .. ((#tgCfg.chatLabel > 0) and tgCfg.chatLabel or ("ID " .. cid))
    notifyUiStatus()
    return true, cid
  end

  local function sortedDropEntries(dropMap)
    local list = {}
    if type(dropMap) == "table" then
      for k, v in pairs(dropMap) do
        local cnt = math.floor(tonumber(v) or 0)
        if cnt > 0 then
          list[#list + 1] = { key = k, name = prettifyItemName(k), count = cnt }
        end
      end
    end
    table.sort(list, function(a, b)
      if a.count ~= b.count then
        return a.count > b.count
      end
      return a.name < b.name
    end)
    return list
  end

  local function formatRarityInner(rMap)
    if type(rMap) ~= "table" then
      return ""
    end
    local parts = {}
    for _, rName in ipairs({ "Epic+", "Gummy", "Moon", "Rare", "Basic" }) do
      local c = math.floor(tonumber(rMap[rName]) or 0)
      if c > 0 then
        parts[#parts + 1] = rName .. ": " .. tostring(c)
      end
    end
    return table.concat(parts, ", ")
  end

  local function formatRarityBreakdown(rMap)
    local inner = formatRarityInner(rMap)
    return (#inner > 0) and (" (" .. inner .. ")") or ""
  end

  local function sendCloudReport(intervalMin, isManual)
    local nowU = os.time()
    local elapsedSec = math.max(0, nowU - (tonumber(state.sessionStartUnix) or nowU))
    local periodMin = math.max(1, math.floor(((nowU - (tonumber(state.lastReportUnix) or nowU)) / 60) + 0.5))
    local ahModeNow = tostring((Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.mode) or "Solo")
    local rate10m = math.floor(((tonumber(state.serversChecked) or 0) / math.max(1, elapsedSec)) * 600 + 0.5)

    local pDrops = {}
    local periodList = sortedDropEntries(state.periodDrops)
    for i = 1, math.min(#periodList, 30) do
      pDrops[#pDrops + 1] = { name = periodList[i].name, count = periodList[i].count }
    end
    local tDrops = {}
    local totalList = sortedDropEntries(state.totalDrops)
    for i = 1, math.min(#totalList, 20) do
      tDrops[#tDrops + 1] = { name = totalList[i].name, count = totalList[i].count }
    end

    local payload = {
      room = CTRL_ROOM,
      uid = getUserIdStr() or "0",
      mode = ahModeNow,
      isManual = (isManual == true),
      periodMin = math.max(periodMin, tonumber(intervalMin) or 5),
      periodServers = math.floor(tonumber(state.periodServers) or 0),
      ratePer10m = rate10m,
      periodSprouts = math.floor(tonumber(state.periodSprouts) or 0),
      periodRarityStr = formatRarityInner(state.periodByRarity),
      periodDrops = pDrops,
      periodHoney = math.floor(tonumber(state.periodHoney) or 0),
      elapsedStr = formatDurationHM(elapsedSec),
      totalServers = math.floor(tonumber(state.serversChecked) or 0),
      totalSprouts = math.floor(tonumber(state.sproutsPopped) or 0),
      totalRarityStr = formatRarityInner(state.sproutsByRarity),
      totalDrops = tDrops,
    }

    local ok, res, err = relayRequest("POST", "/v1/tg/report", payload)
    if ok then
      runtimeStatus.tgLastOk = true
      runtimeStatus.lastReportAt = os.time()
      if type(res) == "table" and res.dedup == true then
        runtimeStatus.tgLastStatus = "Cloud Bot: dedup (" .. tostring(res.reason or "ok") .. ")"
      else
        runtimeStatus.tgLastStatus = "Cloud Bot @hermeememef_bot OK"
      end
      notifyUiStatus()
      return true, "OK"
    end
    local errStr = tostring(err or "cloud_report_failed")
    if errStr == "send_start_to_bot" then
      errStr = "Напиши /start боту @hermeememef_bot в Telegram"
    end
    runtimeStatus.tgLastOk = false
    runtimeStatus.tgLastStatus = errStr
    notifyUiStatus()
    return false, errStr
  end

  local function formatReportHtml(intervalMin, isManual)
    local nowU = os.time()
    local elapsedSec = math.max(0, nowU - (tonumber(state.sessionStartUnix) or nowU))
    local periodMin = math.max(1, math.floor(((nowU - (tonumber(state.lastReportUnix) or nowU)) / 60) + 0.5))
    local headerTag = isManual
      and "Ручной отчёт"
      or ("За последние ~" .. tostring(math.max(periodMin, tonumber(intervalMin) or 5)) .. " мин")

    local lines = {}
    local ahModeNow = tostring((Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.mode) or "Solo")
    local rate10m = math.floor(((tonumber(state.serversChecked) or 0) / math.max(1, elapsedSec)) * 600 + 0.5)
    lines[#lines + 1] = "🌱 <b>Atlas AutoHop (" .. escapeHtml(ahModeNow) .. ") — Спрауты</b>"
    lines[#lines + 1] = "⏱ <i>" .. escapeHtml(headerTag) .. "</i>"
    if ahModeNow == "Main" then
      lines[#lines + 1] = string.format(
        "🛰 Твинков онлайн: <b>%d</b> | Проверено комнатой: <b>%d</b> | Спраутов: <b>%d</b>%s",
        math.floor(tonumber(runtimeStatus.scoutsOnline) or 0),
        math.floor(tonumber(runtimeStatus.roomScanned) or 0),
        math.floor(tonumber(state.periodSprouts) or 0),
        escapeHtml(formatRarityBreakdown(state.periodByRarity))
      )
    else
      lines[#lines + 1] = string.format(
        "🌐 Серверов: <b>%d</b> (~%d/10м) | Спраутов: <b>%d</b>%s",
        math.floor(tonumber(state.periodServers) or 0),
        rate10m,
        math.floor(tonumber(state.periodSprouts) or 0),
        escapeHtml(formatRarityBreakdown(state.periodByRarity))
      )
    end

    local periodList = sortedDropEntries(state.periodDrops)
    if #periodList > 0 then
      lines[#lines + 1] = ""
      lines[#lines + 1] = "📦 <b>Добыто за период:</b>"
      local maxShow = math.min(#periodList, 25)
      for i = 1, maxShow do
        local it = periodList[i]
        lines[#lines + 1] = string.format("• %s: <b>+%s</b>", escapeHtml(it.name), formatNumberShort(it.count))
      end
      if #periodList > maxShow then
        lines[#lines + 1] = string.format("<i>...и ещё %d видов</i>", #periodList - maxShow)
      end
    else
      lines[#lines + 1] = ""
      lines[#lines + 1] = "📦 За период ресурсов со спраутов пока не было."
    end
    if (tonumber(state.periodHoney) or 0) > 0 then
      lines[#lines + 1] = "🍯 Мёд со спраутов: <b>+" .. escapeHtml(formatNumberShort(state.periodHoney)) .. "</b>"
    end

    lines[#lines + 1] = ""
    lines[#lines + 1] = string.format(
      "📊 <b>Всего за сессию (%s):</b>",
      escapeHtml(formatDurationHM(elapsedSec))
    )
    lines[#lines + 1] = string.format(
      "Серверов: <b>%d</b> | Спраутов: <b>%d</b>%s",
      math.floor(tonumber(state.serversChecked) or 0),
      math.floor(tonumber(state.sproutsPopped) or 0),
      escapeHtml(formatRarityBreakdown(state.sproutsByRarity))
    )
    local totalList = sortedDropEntries(state.totalDrops)
    if #totalList > 0 then
      local maxTot = math.min(#totalList, 15)
      local chunks = {}
      for i = 1, maxTot do
        local it = totalList[i]
        chunks[#chunks + 1] = escapeHtml(it.name) .. " +" .. formatNumberShort(it.count)
      end
      lines[#lines + 1] = "<code>" .. table.concat(chunks, " | ") .. "</code>"
    end

    local text = table.concat(lines, "\n")
    if #text > 3950 then
      text = string.sub(text, 1, 3920) .. "\n<i>...обрезано</i>"
    end
    return text
  end

  local function sendTelegramText(htmlText)
    local token = trimStr(tgCfg.token)
    if not isValidBotToken(token) then
      return false, "Bot Token не задан"
    end
    if not isValidChatId(tgCfg.chatId) then
      local okDet, detErr = detectChatId(true)
      if not okDet then
        return false, detErr
      end
    end
    local okSend, _, errSend = tgApiCall(token, "sendMessage", {
      chat_id = tgCfg.chatId,
      text = htmlText,
      parse_mode = "HTML",
      disable_web_page_preview = true,
    })
    if not okSend then
      runtimeStatus.tgLastOk = false
      runtimeStatus.tgLastStatus = "Send err: " .. tostring(errSend)
      notifyUiStatus()
      return false, tostring(errSend)
    end
    runtimeStatus.tgLastOk = true
    runtimeStatus.lastReportAt = os.time()
    runtimeStatus.tgLastStatus = "Sent OK (" .. ((#tgCfg.chatLabel > 0) and tgCfg.chatLabel or ("ID " .. tgCfg.chatId)) .. ")"
    notifyUiStatus()
    return true, "OK"
  end

  local function maybeSendPeriodicReport(forceManual)
    if _sendingReport then
      return false, "in_flight"
    end
    local cfg = Atlas.Config and Atlas.Config.autohop
    local intervalMin = parseIntervalMin(cfg and cfg.tg_interval)
    local ahModeNow = tostring((cfg and cfg.mode) or "Solo")
    local useCustom = (tgCfg.customOverride == true and isValidBotToken(tgCfg.token))

    if not forceManual then
      if ahModeNow == "Scout (Twink)" then
        return false, "scout_skipped"
      end
      if not (cfg and cfg.tg_enabled == true) then
        return false, "disabled"
      end
      if (os.clock() - _lastPeriodicSentClk) < 25 then
        return false, "local_cooldown"
      end
      local nowU = os.time()
      if (nowU - (tonumber(state.lastReportUnix) or nowU)) < (intervalMin * 60) then
        return false, "not_due"
      end
    end

    _sendingReport = true
    local ok, err
    if useCustom then
      local htmlText = formatReportHtml(intervalMin, forceManual == true)
      ok, err = sendTelegramText(htmlText)
    else
      ok, err = sendCloudReport(intervalMin, forceManual == true)
    end
    _sendingReport = false

    if ok then
      if not forceManual then
        _lastPeriodicSentClk = os.clock()
      end
      state.lastReportUnix = os.time()
      state.periodDrops = {}
      state.periodHoney = 0
      state.periodServers = 0
      state.periodSprouts = 0
      state.periodByRarity = {}
      saveStateToDisk()
      consoleLog("[AutoHop] Telegram report sent")
      return true, "OK"
    end
    consoleWarn("[AutoHop] Telegram report failed:", tostring(err))
    return false, err
  end

  -- --------------------------------------------------------------------------
  -- Standalone Sprout Detection, Farming, Full-Bag Convert & Loot Sweep
  -- --------------------------------------------------------------------------
  local function resolveFieldAtPos(pos)
    if not pos then
      return nil
    end
    if Atlas.Movement and type(Atlas.Movement.RawHelper) == "function" then
      local f = Atlas.Movement.RawHelper(pos)
      if type(f) == "string" and #f > 0 then
        return f
      end
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    if fz then
      local bestName, bestDistSq = nil, 2500
      for _, zone in ipairs(fz:GetChildren()) do
        if zone:IsA("BasePart") then
          local zp, zs = zone.Position, zone.Size
          local halfX = zs.X * 0.5 + 14
          local halfZ = zs.Z * 0.5 + 14
          if math.abs(pos.X - zp.X) <= halfX and math.abs(pos.Z - zp.Z) <= halfZ and math.abs(pos.Y - zp.Y) <= 28 then
            local dx, dz = pos.X - zp.X, pos.Z - zp.Z
            local dSq = dx * dx + dz * dz
            if dSq < bestDistSq then
              bestDistSq = dSq
              bestName = zone.Name
            end
          end
        end
      end
      return bestName
    end
    return nil
  end

  local function isSproutAccessible(pos, fieldName)
    if not (pos and fieldName) then
      return false
    end
    if not (Atlas.State and Atlas.State.FieldTokens and Atlas.State.FieldTokens[fieldName]) then
      return false
    end
    if Atlas.Movement and type(Atlas.Movement.GetZoneBeeRequirement) == "function" then
      local req = tonumber(Atlas.Movement.GetZoneBeeRequirement(pos)) or 0
      local bees = getSafeBeeCount()
      if req > bees then
        return false
      end
    end
    if Atlas.Features and type(Atlas.Features.IsFieldBlockedByBoss) == "function" then
      local okB, blocked = pcall(Atlas.Features.IsFieldBlockedByBoss, fieldName)
      if okB and blocked == true then
        return false
      end
    end
    return true
  end

  local function diagnoseLocalSprouts()
    local sproutsFolder = workspace and workspace:FindFirstChild("Sprouts")
    local minRar = parseMinRarity(Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.min_rarity)
    local bees = getSafeBeeCount()
    local rawCount = 0
    local reasons = {}
    if sproutsFolder then
      for _, child in ipairs(sproutsFolder:GetChildren()) do
        if child and child.Parent and child.Name == "Sprout" then
          rawCount = rawCount + 1
          local okP, pos = pcall(function() return child.Position end)
          if okP and pos then
            local fName = resolveFieldAtPos(pos)
            local bCol = nil
            pcall(function() bCol = child.BrickColor and child.BrickColor.Name end)
            local rar = (bCol and SPROUT_RARITY_BY_COLOR[bCol]) or 5
            local rName = SPROUT_RARITY_NAMES[rar] or "Epic+"
            if not fName then
              reasons[#reasons + 1] = "unmapped_field"
            elseif not (Atlas.State and Atlas.State.FieldTokens and Atlas.State.FieldTokens[fName]) then
              reasons[#reasons + 1] = "no_field_token:" .. fName
            elseif Atlas.Movement and type(Atlas.Movement.GetZoneBeeRequirement) == "function" and (tonumber(Atlas.Movement.GetZoneBeeRequirement(pos)) or 0) > bees then
              reasons[#reasons + 1] = "bee_req:" .. fName .. "(" .. tostring(Atlas.Movement.GetZoneBeeRequirement(pos)) .. ">" .. tostring(bees) .. ")"
            elseif Atlas.Features and type(Atlas.Features.IsFieldBlockedByBoss) == "function" and Atlas.Features.IsFieldBlockedByBoss(fName) == true then
              reasons[#reasons + 1] = "boss_blocked:" .. fName
            elseif rar < minRar then
              reasons[#reasons + 1] = "min_rarity:" .. rName .. "<" .. tostring(minRar)
            else
              reasons[#reasons + 1] = "skipped_or_eligible:" .. rName .. "@" .. fName
            end
          else
            reasons[#reasons + 1] = "no_pos"
          end
        end
      end
    end
    return rawCount, (#reasons > 0) and table.concat(reasons, "; ") or "gone"
  end

  local function findAllSproutsForScout()
    local sproutsFolder = workspace and workspace:FindFirstChild("Sprouts")
    local list = {}
    if not sproutsFolder then
      return list
    end
    local hasMondo = false
    local monsters = workspace and workspace:FindFirstChild("Monsters")
    if monsters then
      for _, m in ipairs(monsters:GetChildren()) do
        if m and type(m.Name) == "string" and string.find(m.Name, "Mondo Chick", 1, true) then
          hasMondo = true
          break
        end
      end
    end
    for _, child in ipairs(sproutsFolder:GetChildren()) do
      if child and child.Parent and child.Name == "Sprout" then
        local okP, pos = pcall(function() return child.Position end)
        if okP and pos then
          local fieldName = resolveFieldAtPos(pos) or "Unknown"
          local bColorName = nil
          pcall(function() bColorName = child.BrickColor and child.BrickColor.Name end)
          local rarity = (bColorName and SPROUT_RARITY_BY_COLOR[bColorName]) or 5
          local rarityName = SPROUT_RARITY_NAMES[rarity] or "Epic+"
          local reqB = (Atlas.Movement and type(Atlas.Movement.GetZoneBeeRequirement) == "function")
            and (tonumber(Atlas.Movement.GetZoneBeeRequirement(pos)) or 0) or 0
          list[#list + 1] = {
            field = fieldName,
            rarity = rarity,
            rarityName = rarityName,
            reqBees = reqB,
            mondo = (fieldName == "Mountain Top Field" and hasMondo) or false,
          }
        end
      end
    end
    return list
  end

  local function findBestSprout(skipSet)
    local sproutsFolder = workspace and workspace:FindFirstChild("Sprouts")
    if not sproutsFolder then
      return nil, nil
    end
    local minRar = parseMinRarity(Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.min_rarity)
    local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
    local bestObj, bestInfo, bestDistSq = nil, nil, math.huge
    for _, child in ipairs(sproutsFolder:GetChildren()) do
      if child and child.Parent and child.Name == "Sprout" and not (skipSet and skipSet[child]) then
        local okP, pos = pcall(function() return child.Position end)
        if okP and pos then
          local fieldName = resolveFieldAtPos(pos)
          if fieldName and isSproutAccessible(pos, fieldName) then
            local bColorName = nil
            pcall(function()
              bColorName = child.BrickColor and child.BrickColor.Name
            end)
            local rarity = (bColorName and SPROUT_RARITY_BY_COLOR[bColorName]) or 5
            if rarity >= minRar then
              local rarityName = SPROUT_RARITY_NAMES[rarity] or "Epic+"
              local distSq = 0
              if hrpPos then
                local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
                distSq = dx * dx + dz * dz
              end
              if not bestObj or rarity > bestInfo.Rarity or (rarity == bestInfo.Rarity and distSq < bestDistSq) then
                bestObj = child
                bestInfo = {
                  Rarity = rarity,
                  RarityName = rarityName,
                  Field = fieldName,
                  Position = pos,
                }
                bestDistSq = distSq
              end
            end
          end
        end
      end
    end
    return bestObj, bestInfo
  end

  local function equipToolAndDig(lastEquipRef)
    local nowC = os.clock()
    if (nowC - (lastEquipRef.t or 0)) >= 1.5 then
      lastEquipRef.t = nowC
      local char = Atlas.Player and Atlas.Player.Character
      local hum = Atlas.Player and Atlas.Player.Humanoid
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      if char and hum and lp and type(char.FindFirstChildOfClass) == "function" and not char:FindFirstChildOfClass("Tool") then
        local bp = lp:FindFirstChild("Backpack")
        local tool = bp and type(bp.FindFirstChildOfClass) == "function" and bp:FindFirstChildOfClass("Tool")
        if tool and type(hum.EquipTool) == "function" then
          pcall(hum.EquipTool, hum, tool)
        end
      end
    end
    local collectFn = Atlas.Modules and Atlas.Modules.LocalCollect
    if type(collectFn) == "function" then
      pcall(Atlas.ClientStatCache, collectFn)
    end
  end

  local function convertFullBagIfNeeded(ctx, sproutObj)
    local cfg = Atlas.Config and Atlas.Config.autohop
    if not (cfg and cfg.auto_convert ~= false) then
      return false
    end
    if getPollenPct() < 99 then
      return false
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local spObj = lp and lp:FindFirstChild("SpawnPos")
    local spVal = spObj and spObj.Value
    local hiveSpawn = spVal and spVal.Position
    local hive = Atlas.Player and Atlas.Player.Hive
    if not (hiveSpawn and hive) then
      return false
    end
    setPhase("Converting full bag")
    setLiveAction("AutoHop: Converting full bag at Hive", "convert")
    if not Atlas.Movement.WalkTo(ctx, hiveSpawn, "Hive", nil, nil, true, true) then
      return false
    end
    if ctx.cancelled or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return false
    end
    local platRef = hive:FindFirstChild("Platform")
    local platVal = platRef and platRef.Value
    local convStart = os.clock()
    local lastPress = 0
    while not ctx.cancelled and Atlas.State.IsRunning and Atlas.Player.IsAlive() and (os.clock() - convStart) < 45 do
      if getPollenPct() <= 1 then
        break
      end
      if sproutObj and not sproutObj.Parent then
        -- Sprout popped while converting: get back fast to loot!
        break
      end
      if platVal and Atlas.Modules and Atlas.Modules.Hives and (os.clock() - lastPress) >= 3.5 then
        local isMaking = false
        local okM, lpData = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okM and type(lpData) == "table" and lpData.MakingHoney == true then
          isMaking = true
        end
        if not isMaking then
          lastPress = os.clock()
          pcall(Atlas.ClientStatCache, Atlas.Modules.Hives, lp, platVal)
        end
      end
      task.wait(0.25)
    end
    return true
  end

  local function pickNextTokenTarget(fieldName, anchorPos, isLootPhase, recentParts)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return nil, nil, nil, nil
    end
    local hrpPos = hrp.Position
    local fb = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[fieldName]

    local function scanBucket(bucketTbl, maxRadiusSq)
      if type(bucketTbl) ~= "table" then
        return nil, nil, math.huge
      end
      local bestKey, bestPos, bestDSq = nil, nil, math.huge
      for k, entry in pairs(bucketTbl) do
        local pos = (typeof(entry) == "Vector3") and entry or (type(entry) == "table" and entry.Position or nil)
        if pos and not (Atlas.Movement.IsRecentlyReached and Atlas.Movement.IsRecentlyReached(bucketTbl, k)) then
          local adx, adz = pos.X - anchorPos.X, pos.Z - anchorPos.Z
          if not maxRadiusSq or (adx * adx + adz * adz) <= maxRadiusSq then
            local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
            local dSq = dx * dx + dz * dz
            if dSq < bestDSq then
              bestDSq = dSq
              bestKey = k
              bestPos = pos
            end
          end
        end
      end
      return bestKey, bestPos, bestDSq
    end

    if fb then
      -- 1. Token Link ALWAYS first (instantly collects EVERY sprout resource drop across the whole field!)
      local k, p = scanBucket(fb.tokenlink, nil)
      if k and p then return p, fb.tokenlink, k, "tokenlink" end

      -- 2. Rare & high-value sprout loot (Star Jelly, Glitter, Magic Bean, Tickets, Extracts, Eggs, etc.)
      k, p = scanBucket(fb.priotokenloot, nil)
      if k and p then return p, fb.priotokenloot, k, "priotokenloot" end

      k, p = scanBucket(fb.priotoken, nil)
      if k and p then return p, fb.priotoken, k, "priotoken" end

      -- 3. ALL real resource tokens (fruits, gumdrops, treats, royal jelly, moon charms, etc.)
      --    Honey Tokens (fb.treattoken, icon 1472135114) are STRICTLY IGNORED in AutoHop!
      local maxRSq = isLootPhase and nil or 2500
      k, p = scanBucket(fb.token, maxRSq)
      if k and p then return p, fb.token, k, "token" end

      -- 4. Bee buffs (Haste/Focus/Boosts/Bombs) ONLY during sprout fight — never waste loot sweep time on buffs!
      if not isLootPhase then
        k, p = scanBucket(fb.bufftoken, 2025)
        if k and p then return p, fb.bufftoken, k, "bufftoken" end
      end
    end

    -- 5. Direct scan of workspace.Collectibles during Loot Sweep (catches ALL non-honey drops,
    --    even tokens spawned before join or missed by event tracker!)
    if isLootPhase then
      local collFolder = workspace and workspace:FindFirstChild("Collectibles")
      if collFolder then
        local nowC = os.clock()
        local bestPart, bestPos, bestDSq = nil, nil, math.huge
        for _, part in ipairs(collFolder:GetChildren()) do
          if part and part.Parent and part:IsA("BasePart") then
            local prevExp = recentParts[part]
            if not (prevExp and nowC < prevExp) then
              local okT, tr = pcall(function() return part.Transparency end)
              if okT and type(tr) == "number" and tr < 0.7 then
                -- Strictly reject Honey Tokens (1472135114) by decal texture!
                local fd = part:FindFirstChild("FrontDecal") or part:FindFirstChild("BackDecal")
                local tex = (fd and type(fd.Texture) == "string") and fd.Texture or ""
                if string.find(tex, HONEY_TOKEN_ICON, 1, true) == nil then
                  local pos = part.Position
                  local adx, adz = pos.X - anchorPos.X, pos.Z - anchorPos.Z
                  if math.abs(pos.Y - anchorPos.Y) <= 20 and (adx * adx + adz * adz) <= 5625 then
                    local pf = resolveFieldAtPos(pos)
                    if pf == fieldName or (adx * adx + adz * adz) <= 2025 then
                      local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
                      local dSq = dx * dx + dz * dz
                      local isLink = string.find(tex, TOKEN_LINK_ICON, 1, true) ~= nil
                      local isAirborne = (pos.Y - anchorPos.Y) > 6.5
                      local score = isLink and (dSq * 0.001) or (isAirborne and (dSq * 2.5 + 100) or dSq)
                      if score < bestDSq then
                        bestDSq = score
                        bestPart = part
                        bestPos = pos
                      end
                    end
                  end
                end
              end
            end
          end
        end
        if bestPart and bestPos then
          return bestPos, recentParts, bestPart, "collectible"
        end
      end
    end

    return nil, nil, nil, nil
  end

  local function farmAndLootSprout(ctx, sproutObj, info)
    local fieldName = info.Field
    local rarityName = info.RarityName
    local anchorPos = info.Position
    -- AutoHop is fully independent of Setup -> Movement and always flies via Tween
    local moveMode = "Tween"
    local verb = "Flying"

    setPhase(verb .. " -> " .. rarityName .. " (" .. fieldName .. ")")
    consoleStatus("AutoHop:", verb, "to", rarityName, "Sprout in", fieldName)
    setLiveAction("AutoHop: " .. rarityName .. " Sprout (" .. fieldName .. ")", "farm")
    reportHopEvent("main_farm_start", verb .. " -> " .. rarityName .. " @ " .. fieldName, {
      field = fieldName,
      rarityName = rarityName,
      movement = moveMode,
    })

    if Atlas.State then
      Atlas.State.CurrentField = fieldName
    end

    local beforeSnap = snapshotInventory()

    -- Always fly directly to sprout via Tween (independent of Setup -> Movement)
    local arrived = Atlas.Movement.WalkTo(ctx, anchorPos, fieldName, nil, nil, nil, true)
    if ctx.cancelled or not Atlas.State.IsRunning or not Atlas.Player.IsAlive() then
      return false
    end
    if not arrived then
      consoleWarn("[AutoHop] Could not reach", rarityName, "Sprout in", fieldName)
      reportHopEvent("main_walk_fail", "WalkTo failed -> " .. rarityName .. " @ " .. fieldName, {
        field = fieldName,
        rarityName = rarityName,
        movement = moveMode,
      })
      return false
    end

    local equipRef = { t = 0 }
    local recentParts = {}
    local fightStart = os.clock()
    local orbitIdx = 0
    local orbitOffsets = {
      Vector3.new(6, 0, 0),
      Vector3.new(0, 0, 6),
      Vector3.new(-6, 0, 0),
      Vector3.new(0, 0, -6),
    }

    -- Phase A: Pop the sprout
    setPhase("Farming " .. rarityName .. " (" .. fieldName .. ")")
    while not ctx.cancelled and Atlas.State.IsRunning and Atlas.Player.IsAlive()
      and sproutObj and sproutObj.Parent and (os.clock() - fightStart) < MAX_SPROUT_SEC do
      if Atlas.Player.HRP then
        local curF = resolveFieldAtPos(Atlas.Player.HRP.Position)
        if curF ~= fieldName then
          Atlas.Movement.WalkTo(ctx, anchorPos, fieldName, nil, nil, nil, true)
          if ctx.cancelled or not sproutObj.Parent then
            break
          end
        end
      end

      if convertFullBagIfNeeded(ctx, sproutObj) then
        if ctx.cancelled or not Atlas.State.IsRunning or not Atlas.Player.IsAlive() then
          return false
        end
        Atlas.Movement.WalkTo(ctx, anchorPos, fieldName, nil, nil, nil, true)
        setPhase("Farming " .. rarityName .. " (" .. fieldName .. ")")
      end

      equipToolAndDig(equipRef)

      local tokPos, tokTbl, tokKey = pickNextTokenTarget(fieldName, anchorPos, false, recentParts)
      if tokPos and tokTbl and tokKey ~= nil then
        Atlas.Movement.MoveInField(nil, ctx, tokPos, 3.2, tokTbl, tokKey, "soft", nil, nil, nil, { brake = true, earlyBrake = true })
        if Atlas.Movement.MarkRecentlyReached then
          Atlas.Movement.MarkRecentlyReached(tokTbl, tokKey, 1.5)
        end
      else
        orbitIdx = (orbitIdx % #orbitOffsets) + 1
        local targetPt = anchorPos + orbitOffsets[orbitIdx]
        Atlas.Movement.MoveInField(nil, ctx, targetPt, 4.0)
      end
      task.wait(0.05)
    end

    if ctx.cancelled or not Atlas.State.IsRunning or not Atlas.Player.IsAlive() then
      return false
    end

    -- If sprout is still alive after MAX_SPROUT_SEC timeout, bail out so we don't freeze forever
    if sproutObj and sproutObj.Parent then
      consoleWarn("[AutoHop] Sprout timed out after", MAX_SPROUT_SEC, "s in", fieldName)
      reportHopEvent("main_sprout_timeout", rarityName .. " @ " .. fieldName .. " timed out after " .. tostring(MAX_SPROUT_SEC) .. "s", {
        field = fieldName,
        rarityName = rarityName,
      })
      return false
    end

    -- Phase B: Full Loot Sweep (collect every single drop from the popped sprout!)
    setPhase("Looting " .. rarityName .. " (" .. fieldName .. ")")
    setLiveAction("AutoHop: Looting " .. rarityName .. " Sprout (" .. fieldName .. ")", "farm")
    local lootStart = os.clock()
    local lastTokenAt = nil

    while not ctx.cancelled and Atlas.State.IsRunning and Atlas.Player.IsAlive()
      and (os.clock() - lootStart) < LOOT_MAX_SEC do
      if Atlas.Player.HRP then
        local curF = resolveFieldAtPos(Atlas.Player.HRP.Position)
        if curF ~= fieldName then
          Atlas.Movement.WalkTo(ctx, anchorPos, fieldName, nil, nil, nil, true)
        end
      end

      equipToolAndDig(equipRef)

      local tokPos, tokTbl, tokKey, tokKind = pickNextTokenTarget(fieldName, anchorPos, true, recentParts)
      if tokPos and tokTbl and tokKey ~= nil then
        lastTokenAt = os.clock()
        if tokKind == "collectible" then
          Atlas.Movement.MoveInField(nil, ctx, tokPos, 2.2, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true })
          recentParts[tokKey] = os.clock() + 0.7
        else
          Atlas.Movement.MoveInField(nil, ctx, tokPos, 2.2, tokTbl, tokKey, "soft", nil, nil, nil, { brake = true, earlyBrake = true })
          if Atlas.Movement.MarkRecentlyReached then
            Atlas.Movement.MarkRecentlyReached(tokTbl, tokKey, 0.7)
          end
        end
      else
        local lootElapsed = os.clock() - lootStart
        if lootElapsed >= LOOT_MIN_SEC then
          if lastTokenAt and (os.clock() - lastTokenAt) >= LOOT_IDLE_EXIT_SEC then
            break
          end
          if not lastTokenAt and lootElapsed >= LOOT_EMPTY_EXIT_SEC then
            break
          end
        end
        -- Slight sweep around sprout crater while waiting for final falling tokens
        orbitIdx = (orbitIdx % #orbitOffsets) + 1
        Atlas.Movement.MoveInField(nil, ctx, anchorPos + orbitOffsets[orbitIdx], 3.8)
        task.wait(0.06)
      end
    end

    -- Give ClientStatCache a brief moment to sync final collected drops
    task.wait(0.65)
    local afterSnap = snapshotInventory()
    local gained = computeAndRecordDelta(beforeSnap, afterSnap, rarityName)

    local topSummary = ""
    if #gained > 0 then
      table.sort(gained, function(a, b) return a.count > b.count end)
      local topParts = {}
      for i = 1, math.min(#gained, 5) do
        topParts[#topParts + 1] = gained[i].name .. " +" .. tostring(gained[i].count)
      end
      topSummary = table.concat(topParts, ", ")
      consoleLog("[AutoHop] Popped", rarityName, "in", fieldName, "->", topSummary)
    else
      consoleLog("[AutoHop] Popped", rarityName, "in", fieldName)
    end
    reportHopEvent(
      "main_sprout_popped",
      "Popped " .. rarityName .. " @ " .. fieldName .. ((#topSummary > 0) and (" (" .. topSummary .. ")") or ""),
      { field = fieldName, rarityName = rarityName, durSec = math.floor(os.clock() - fightStart) }
    )
    notifyUiStatus()
    return true
  end

  -- --------------------------------------------------------------------------
  -- Random Public Server Hopper (Disk-Cached Pool + queue_on_teleport)
  -- --------------------------------------------------------------------------
  local function buildRejoinPayload()
    if type(Atlas.RemoteBase) == "string" and #Atlas.RemoteBase > 0 then
      if type(Atlas.CacheRoot) == "string" and #Atlas.CacheRoot > 0 then
        local initCache = Atlas.CacheRoot .. "/init.lua"
        return string.format(
          "local f=%q; local s=(type(isfile)=='function' and isfile(f) and type(readfile)=='function' and readfile(f)) or nil; if s and #s>1000 then local c=loadstring(s,'@init.lua'); if c then return c(%q) end end; loadstring(game:HttpGet(%q))(%q)",
          initCache, Atlas.RemoteBase, Atlas.RemoteBase .. "/init.lua", Atlas.RemoteBase
        )
      end
      return string.format("loadstring(game:HttpGet(%q))(%q)", Atlas.RemoteBase .. "/init.lua", Atlas.RemoteBase)
    end
    local baseDir = (type(Atlas.BaseDir) == "string" and #Atlas.BaseDir > 0) and Atlas.BaseDir or "bss/atlas_bss"
    return string.format(
      "local p=%q; local f=(type(loadfile)=='function' and loadfile(p)) or (type(readfile)=='function' and loadstring(readfile(p))); if f then f(%q) end",
      baseDir .. "/init.lua",
      baseDir
    )
  end

  local function queueBootstrapForHop()
    local clearTpQueue = clear_teleport_queue or clearteleportqueue or clearqueueonteleport
    local queueOnTp = queue_on_teleport or queueonteleport or queueteleport
    if type(clearTpQueue) == "function" then
      pcall(clearTpQueue)
    end
    if type(queueOnTp) == "function" then
      pcall(queueOnTp, buildRejoinPayload())
      return true
    end
    return false
  end

  local function fetchPublicServerPool()
    local placeId = tostring(game.PlaceId)
    local curJob = tostring(game.JobId or "")
    local nowU = os.time()
    pruneVisitedJobs(nowU)

    local tier1, tier2, tier3 = {}, {}, {}
    local seen = {}
    local urls = {
      "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true",
      "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true",
    }

    for _, url in ipairs(urls) do
      local rawBody = nil
      if Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function" then
        local resp = Atlas.Utils.HttpRequestRaw({ Url = url, Method = "GET" })
        if resp and resp.ok and type(resp.body) == "string" then
          rawBody = resp.body
        elseif resp and resp.status == 429 then
          consoleWarn("[AutoHop] Roblox servers API 429 rate-limit")
          break
        end
      end
      if not rawBody then
        local okGet, bodyGet = pcall(function() return game:HttpGet(url) end)
        if okGet and type(bodyGet) == "string" then
          rawBody = bodyGet
        end
      end
      local dec = rawBody and jsonDecodeSafe(rawBody) or nil
      if dec and type(dec.data) == "table" then
        for _, srv in ipairs(dec.data) do
          if type(srv) == "table" and type(srv.id) == "string" and #srv.id > 0 then
            local sid = srv.id
            local playing = tonumber(srv.playing) or 0
            local maxP = tonumber(srv.maxPlayers) or 6
            local ping = tonumber(srv.ping) or 999
            if sid ~= curJob and playing < maxP and not state.visitedJobs[sid] and not seen[sid] then
              seen[sid] = true
              local openSlots = maxP - playing
              if openSlots >= 2 and playing >= 1 and ping <= 220 then
                tier1[#tier1 + 1] = sid
              elseif openSlots >= 2 then
                tier2[#tier2 + 1] = sid
              else
                tier3[#tier3 + 1] = sid
              end
            end
          end
        end
      end
    end

    local function shuffle(arr)
      for i = #arr, 2, -1 do
        local j = math.random(1, i)
        arr[i], arr[j] = arr[j], arr[i]
      end
    end
    shuffle(tier1); shuffle(tier2); shuffle(tier3)
    local isScout = tostring((Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.mode) or "Solo") == "Scout (Twink)"
    local tierLists = (isScout and (#tier1 + #tier2) > 0) and { tier1, tier2 } or { tier1, tier2, tier3 }
    local collected = {}
    for _, list in ipairs(tierLists) do
      for _, sid in ipairs(list) do
        collected[#collected + 1] = sid
      end
    end

    if #collected > 0 then
      state.serverPool = { fetchedAt = nowU, servers = collected }
      saveStateToDisk()
    end
    return collected
  end

  local function pickRandomServerId()
    local nowU = os.time()
    local curJob = tostring(game.JobId or "")
    pruneVisitedJobs(nowU)

    local pool = state.serverPool
    local freshPool = (type(pool) == "table" and type(pool.servers) == "table" and (nowU - (tonumber(pool.fetchedAt) or 0)) < POOL_TTL_SEC)
    local candidates = {}
    if freshPool then
      for _, sid in ipairs(pool.servers) do
        if type(sid) == "string" and #sid > 0 and sid ~= curJob and not state.visitedJobs[sid] then
          candidates[#candidates + 1] = sid
        end
      end
    end

    if #candidates == 0 then
      candidates = fetchPublicServerPool()
    end

    if #candidates == 0 then
      return nil
    end
    -- Front of list is already shuffled within Tier 1 (low-ping, >=2 open slots) -> Tier 2 -> Tier 3
    local picked = table.remove(candidates, 1)
    state.serverPool = { fetchedAt = (state.serverPool and state.serverPool.fetchedAt) or nowU, servers = candidates }
    state.visitedJobs[picked] = nowU
    saveStateToDisk()
    return picked
  end

  local function hopToRandomServer(ctx, reason)
    local ts = Atlas.Services and Atlas.Services.TeleportService
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not (ts and lp) then
      return false
    end

    -- Flush pending Telegram report right before leaving server if interval is due
    pcall(maybeSendPeriodicReport, false)
    syncFastConfig(false)

    if Atlas.State then
      Atlas.State._autoHopTeleporting = true
    end
    Atlas.Movement.SafeMove(0, 0)
    saveStateToDisk()

    local failConn = nil
    if ts.TeleportInitFailed then
      failConn = ts.TeleportInitFailed:Connect(function(plr, tpResult, errMsg)
        if plr == lp then
          _tpFailedFlag = true
          _tpFailedMsg = tostring(tpResult) .. " " .. tostring(errMsg or "")
        end
      end)
    end

    local function cleanupHop()
      if failConn then
        pcall(function() failConn:Disconnect() end)
        failConn = nil
      end
      if Atlas.State then
        Atlas.State._autoHopTeleporting = nil
      end
    end

    for attempt = 1, 4 do
      if ctx and ctx.cancelled then
        cleanupHop()
        return false
      end
      local targetId = pickRandomServerId()
      _tpFailedFlag = false
      _tpFailedMsg = nil
      queueBootstrapForHop()
      pcall(function() ts:TeleportCancel() end)

      if targetId then
        setPhase("Hopping (attempt " .. tostring(attempt) .. ")")
        setLiveAction("AutoHop: Hopping to random server...", "move")
        consoleLog("[AutoHop] Hopping to server", string.sub(targetId, 1, 8), "(" .. tostring(reason or "no sprouts") .. ")")
        local okTp, errTp = pcall(function()
          ts:TeleportToPlaceInstance(game.PlaceId, targetId, lp)
        end)
        if not okTp then
          consoleWarn("[AutoHop] TeleportToPlaceInstance error:", tostring(errTp))
          _tpFailedFlag = true
        end
      else
        setPhase("Hopping (fallback Teleport)")
        consoleLog("[AutoHop] Server pool empty -> fallback Teleport(PlaceId)")
        pcall(function()
          ts:Teleport(game.PlaceId, lp)
        end)
      end

      local waitStart = os.clock()
      while (os.clock() - waitStart) < 8.5 do
        if ctx and ctx.cancelled then
          cleanupHop()
          return false
        end
        if _tpFailedFlag then
          consoleWarn("[AutoHop] Hop failed:", tostring(_tpFailedMsg), "-> trying another server")
          break
        end
        task.wait(0.10)
      end
      task.wait(0.20)
    end

    -- Final fallback if 3 targeted instances failed
    if not (ctx and ctx.cancelled) then
      queueBootstrapForHop()
      pcall(function() ts:TeleportCancel() end)
      pcall(function() ts:Teleport(game.PlaceId, lp) end)
      task.wait(5)
    end
    cleanupHop()
    return false
  end

  -- --------------------------------------------------------------------------
  -- Main Standalone AutoHop Loop
  -- --------------------------------------------------------------------------
  local function teleportToTargetServer(ctx, placeId, targetJobId, label, targetInfo)
    local ts = Atlas.Services and Atlas.Services.TeleportService
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not (ts and lp and type(targetJobId) == "string" and #targetJobId >= 8) then
      return false
    end
    pcall(maybeSendPeriodicReport, false)
    syncFastConfig(false)
    if Atlas.State then
      Atlas.State._autoHopTeleporting = true
    end
    Atlas.Movement.SafeMove(0, 0)
    state.pendingClaim = {
      jobId = targetJobId,
      field = tostring((type(targetInfo) == "table" and targetInfo.field) or ""),
      rarityName = tostring((type(targetInfo) == "table" and targetInfo.rarityName) or ""),
      claimedAt = os.time(),
    }
    saveStateToDisk()

    local tpFailedLocal = false
    local tpErrMsg = nil
    local tpResultName = ""
    local failConn = nil
    if ts.TeleportInitFailed then
      failConn = ts.TeleportInitFailed:Connect(function(plr, tpRes, msg)
        if plr == lp then
          tpFailedLocal = true
          tpResultName = tostring(tpRes or "")
          tpErrMsg = tpResultName .. " " .. tostring(msg or "")
        end
      end)
    end

    for attempt = 1, 2 do
      if ctx and ctx.cancelled then break end
      tpFailedLocal = false
      tpErrMsg = nil
      tpResultName = ""
      queueBootstrapForHop()
      pcall(function() ts:TeleportCancel() end)
      setPhase((attempt == 1 and "Joining " or "Retrying ") .. tostring(label or "sprout"))
      setLiveAction("AutoHop Main: Joining " .. tostring(label or "sprout") .. "...", "move")
      consoleLog("[AutoHop Main] Joining server", string.sub(targetJobId, 1, 8), "(" .. tostring(label or "") .. ", try " .. tostring(attempt) .. "/2)")
      local okTp, errTp = pcall(function()
        ts:TeleportToPlaceInstance(tonumber(placeId) or game.PlaceId, targetJobId, lp)
      end)
      if not okTp then
        consoleWarn("[AutoHop Main] TeleportToPlaceInstance error:", tostring(errTp))
        tpFailedLocal = true
        tpErrMsg = "pcall: " .. tostring(errTp)
      end

      local wStart = os.clock()
      while not (ctx and ctx.cancelled) and (os.clock() - wStart) < 10.0 do
        if tpFailedLocal then
          consoleWarn("[AutoHop Main] Join failed:", tostring(tpErrMsg))
          break
        end
        task.wait(0.15)
      end

      -- Retry ONCE after 2.5s if the server was momentarily GameFull while Scout exited slot 6/6!
      local isFullErr = string.find(string.lower(tostring(tpErrMsg or "")), "full", 1, true) ~= nil
      if attempt == 1 and isFullErr and not (ctx and ctx.cancelled) then
        setPhase("Server 6/6, retry in 2.5s...")
        task.wait(2.5)
      else
        break
      end
    end

    if failConn then pcall(function() failConn:Disconnect() end) end
    if Atlas.State then
      Atlas.State._autoHopTeleporting = nil
    end
    if not (ctx and ctx.cancelled) then
      state.pendingClaim = nil
      saveStateToDisk()
      reportHopEvent(
        "main_join_fail",
        "Failed joining " .. tostring(label or targetJobId) .. ": " .. tostring(tpErrMsg or "10s timeout"),
        { targetJobId = string.sub(targetJobId, 1, 12), err = tostring(tpErrMsg or "timeout") },
        "main",
        false
      )
    end
    return false
  end

  local function disableMainAutofarmIfNeeded()
    if Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.enabled then
      Atlas.Config.autofarm.enabled = false
      if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.autofarm then
        pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.farming.autofarm, false, true)
      end
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
      -- Pause Autofarm in-memory ONLY so shared Preset 1.json is not clobbered for other accounts!
      consoleLog("[AutoHop] Main Autofarm paused in-memory (standalone Sprout AutoHop active)")
    end
  end

  local function recordCurrentServerVisit()
    local curJob = tostring(game.JobId or "")
    if #curJob > 0 and _countedJobId ~= curJob then
      _countedJobId = curJob
      state.visitedJobs[curJob] = os.time()
      state.serversChecked = (tonumber(state.serversChecked) or 0) + 1
      state.periodServers = (tonumber(state.periodServers) or 0) + 1
      saveStateToDisk()
      notifyUiStatus()
    end
  end

  local function stopAutoHop(skipDiskSync)
    runtimeStatus.running = false
    if _activeCtx then
      _activeCtx.cancelled = true
    end
    if Atlas.State then
      Atlas.State._autoHopTeleporting = nil
    end
    if Atlas.ThreadManager then
      Atlas.ThreadManager:Cancel("autohop")
      Atlas.ThreadManager:Cancel("autohop_tg")
    end
    if Atlas.Movement and Atlas.Movement.SafeMove then
      pcall(Atlas.Movement.SafeMove, 0, 0)
    end
    if not skipDiskSync then
      syncFastConfig(true)
    end
    clearLiveAction()
    setPhase("Idle")
  end

  local function startAutoHop()
    local cfg = Atlas.Config and Atlas.Config.autohop
    if not (cfg and cfg.enabled == true) then
      stopAutoHop(false)
      return
    end
    if runtimeStatus.running and Atlas.ThreadManager and Atlas.ThreadManager:Get("autohop") then
      syncFastConfig(false)
      return
    end
    disableMainAutofarmIfNeeded()
    stopAutoHop(true)
    syncFastConfig(false)

    local ctx = { cancelled = false }
    _activeCtx = ctx
    runtimeStatus.running = true
    setPhase("Starting...")

    -- Lightweight Telegram ticker thread (checks every 15s even while fighting a big sprout)
    Atlas.ThreadManager:Add("autohop_tg", function()
      while not ctx.cancelled and Atlas.State and Atlas.State.SyncCounter ~= nil do
        if Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.enabled then
          pcall(maybeSendPeriodicReport, false)
        end
        task.wait(15)
      end
    end)

    Atlas.ThreadManager:Add("autohop", function()
      -- Wait for character & nav/field readiness after joining server
      local bootWait = os.clock()
      while not ctx.cancelled and Atlas.State and Atlas.State.SyncCounter ~= nil and (os.clock() - bootWait) < 15 do
        if Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive() and Atlas.State.FieldTokens then
          break
        end
        task.wait(0.25)
      end
      if ctx.cancelled then
        return
      end

      recordCurrentServerVisit()

      -- Immediate report check on boot (handles timer expiring during teleport load!)
      pcall(maybeSendPeriodicReport, false)

      local skippedSprouts = {}
      local mainBootLogged = false
      local mainFirstScanDone = false
      while not ctx.cancelled and Atlas.State and Atlas.State.SyncCounter ~= nil do
        local ahCfg = Atlas.Config and Atlas.Config.autohop
        if not (ahCfg and ahCfg.enabled == true) then
          break
        end
        if not Atlas.State.IsRunning then
          setPhase("Paused (Stop Everything)")
          task.wait(0.5)
          continue
        end
        if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
          setPhase("Waiting for respawn...")
          task.wait(0.5)
          continue
        end

        local ahMode = tostring(ahCfg.mode or "Solo")
        local roomCode = sanitizeRoomCode(ahCfg.room)

        if ahMode == "Scout (Twink)" then
          -- First-hop Scout handler before Turbo Fast-Path takes over on subsequent servers
          local rawDelay = tonumber(ahCfg.hop_delay)
          local scanWait = (type(rawDelay) == "number" and rawDelay <= 0) and 0.6 or math.clamp(rawDelay or 1, 0.5, 15)
          setPhase("Scout [" .. roomCode .. "] scanning...")
          local scoutSprouts = findAllSproutsForScout()
          local sStart = os.clock()
          while #scoutSprouts == 0 and not ctx.cancelled and Atlas.State.IsRunning and (os.clock() - sStart) < scanWait do
            task.wait(0.15)
            scoutSprouts = findAllSproutsForScout()
          end
          if ctx.cancelled then break end
          local lp = Atlas.Player and Atlas.Player.LocalPlayer
          local uid = (lp and lp.UserId) or 0
          local plrsSvc = Atlas.Services and Atlas.Services.Players
          local okRep, resRep = relayRequest("POST", "/v1/hop/scout", {
            room = roomCode,
            scoutId = "s_" .. tostring(uid),
            placeId = game.PlaceId,
            jobId = tostring(game.JobId or ""),
            players = plrsSvc and #plrsSvc:GetPlayers() or 1,
            maxPlayers = (plrsSvc and plrsSvc.MaxPlayers) or 6,
            build = tostring(Atlas.BUILD_TAG or ""),
            sprouts = scoutSprouts,
          })
          if okRep and type(resRep) == "table" and type(resRep.recentVisited) == "table" then
            local nowU = os.time()
            for _, sibJob in ipairs(resRep.recentVisited) do
              if type(sibJob) == "string" and #sibJob > 0 and not state.visitedJobs[sibJob] then
                state.visitedJobs[sibJob] = nowU
              end
            end
            saveStateToDisk()
          end
          if #scoutSprouts > 0 then
            consoleLog("[AutoHop Scout] Reported", scoutSprouts[1].rarityName, "in", scoutSprouts[1].field, "-> hopping!")
          end
          hopToRandomServer(ctx, "scout hop")
          task.wait(1.5)
        elseif ahMode == "Main" then
          -- Main Account Sniper: wait briefly on arrival for Sprouts replication, farm local sprouts first,
          -- then poll HopRoom every 2s for Scout targets with boss/bee filtering and live diagnostics!
          local curJobNow = tostring(game.JobId or "")
          local pend = state.pendingClaim
          local claimedMatch = (type(pend) == "table" and pend.jobId == curJobNow)
          if not mainBootLogged then
            mainBootLogged = true
            local bCnt = getSafeBeeCount()
            local blkList = getBlockedFieldsList()
            local rawCnt, rawDiag = diagnoseLocalSprouts()
            reportHopEvent(
              "main_boot",
              string.format(
                "Main online (bees:%d, claimedMatch:%s, rawSpr:%d, move:Tween)",
                bCnt,
                tostring(claimedMatch),
                rawCnt
              ),
              {
                bees = bCnt,
                minRarity = tostring(ahCfg.min_rarity or "Any"),
                blocked = blkList,
                claimedMatch = claimedMatch,
                claimedField = claimedMatch and pend.field or nil,
                rawSprouts = rawCnt,
                diag = rawDiag,
              },
              "main",
              false
            )
          end

          local foundObj, foundInfo = findBestSprout(skippedSprouts)
          if not foundObj and not mainFirstScanDone then
            mainFirstScanDone = true
            local arrivalWait = claimedMatch and 3.5 or 1.0
            setPhase(claimedMatch and ("Checking claimed " .. tostring(pend.field or "sprout") .. "...") or "Scanning arrival sprouts...")
            local arrStart = os.clock()
            while not foundObj and not ctx.cancelled and Atlas.State.IsRunning and (os.clock() - arrStart) < arrivalWait do
              task.wait(0.15)
              foundObj, foundInfo = findBestSprout(skippedSprouts)
            end
            if ctx.cancelled then break end
            if not foundObj and claimedMatch then
              local rawCnt, rawDiag = diagnoseLocalSprouts()
              consoleWarn("[AutoHop Main] Claimed sprout unavailable on arrival:", tostring(pend.rarityName), tostring(pend.field), "->", rawDiag)
              reportHopEvent(
                "main_arrived_gone",
                string.format("Claimed %s @ %s missing on arrival (raw:%d -> %s)", tostring(pend.rarityName or "?"), tostring(pend.field or "?"), rawCnt, rawDiag),
                { field = pend.field, rarityName = pend.rarityName, rawCount = rawCnt, reason = rawDiag },
                "main",
                false
              )
              state.pendingClaim = nil
              saveStateToDisk()
            end
          else
            mainFirstScanDone = true
          end

          if foundObj and foundInfo then
            if claimedMatch then
              state.pendingClaim = nil
              saveStateToDisk()
            end
            local okFarm = farmAndLootSprout(ctx, foundObj, foundInfo)
            if not okFarm and foundObj and foundObj.Parent then
              skippedSprouts[foundObj] = true
            end
          else
            local lp = Atlas.Player and Atlas.Player.LocalPlayer
            local uid = (lp and lp.UserId) or 0
            local safeBees = getSafeBeeCount()
            local okCl, resCl, errCl = relayRequest("POST", "/v1/hop/claim", {
              room = roomCode,
              mainId = "m_" .. tostring(uid),
              curJobId = curJobNow,
              minRarity = parseMinRarity(ahCfg.min_rarity),
              beeCount = (safeBees > 0) and safeBees or 50,
              blockedFields = getBlockedFieldsList(),
              build = tostring(Atlas.BUILD_TAG or ""),
              phase = tostring(runtimeStatus.phase or "polling"),
              popped = math.floor(tonumber(state.sproutsPopped) or 0),
            })
            if okCl and type(resCl) == "table" and resCl.found == true and type(resCl.target) == "table" then
              local tgt = resCl.target
              local lbl = tostring(tgt.rarityName or "Sprout") .. " (" .. tostring(tgt.field or "?") .. ", " .. tostring(tgt.ageSec or 0) .. "s)"
              teleportToTargetServer(ctx, tgt.placeId, tgt.jobId, lbl, tgt)
              task.wait(1.0)
            else
              local scOn = tonumber(runtimeStatus.scoutsOnline) or 0
              local qSz = tonumber(runtimeStatus.queueSize) or 0
              local heldN = (okCl and type(resCl) == "table" and tonumber(resCl.heldCount)) or 0
              local statusTxt
              if not okCl then
                statusTxt = "Main [" .. roomCode .. "] · Relay err: " .. tostring(errCl)
              elseif heldN > 0 then
                statusTxt = string.format("Main [%s] · Waiting 6/6 exit (%d)...", roomCode, heldN)
              else
                statusTxt = string.format("Main [%s] · Waiting · Scouts:%d Q:%d", roomCode, scOn, qSz)
              end
              setPhase(statusTxt)
              setLiveAction("AutoHop " .. statusTxt, "farm")
              local wEnd = os.clock() + ((heldN > 0) and 1.2 or 2.0)
              while not ctx.cancelled and Atlas.State.IsRunning and os.clock() < wEnd do
                if findBestSprout(skippedSprouts) ~= nil then
                  break
                end
                task.wait(0.25)
              end
            end
          end
        else
          -- Solo Mode: scan server (0s extra wait when Turbo already spotted one!) -> farm or hop
          local turboSpotted = (_G.__ATLAS_TURBO_FOUND_SPROUT == true)
          if turboSpotted then
            _G.__ATLAS_TURBO_FOUND_SPROUT = nil
          end
          local rawDelay = tonumber(ahCfg.hop_delay)
          local scanWait = turboSpotted and 0 or ((type(rawDelay) == "number" and rawDelay <= 0) and 0.6 or math.clamp(rawDelay or 1, 0.5, 15))
          setPhase(turboSpotted and "Locking sprout..." or ("Scanning sprouts (" .. tostring(scanWait) .. "s)..."))
          setLiveAction("AutoHop: Scanning server for sprouts...", "farm")

          local foundObj, foundInfo = findBestSprout(skippedSprouts)
          local scanStart = os.clock()
          while not foundObj and not ctx.cancelled and Atlas.State.IsRunning and (os.clock() - scanStart) < scanWait do
            task.wait(0.15)
            foundObj, foundInfo = findBestSprout(skippedSprouts)
          end
          if ctx.cancelled then
            break
          end
          if not Atlas.State.IsRunning then
            continue
          end

          if foundObj and foundInfo then
            local okFarm = farmAndLootSprout(ctx, foundObj, foundInfo)
            if not okFarm and foundObj and foundObj.Parent then
              skippedSprouts[foundObj] = true
            end
          else
            hopToRandomServer(ctx, "no sprouts")
            task.wait(2.0)
          end
        end
      end

      runtimeStatus.running = false
      setPhase("Idle")
    end)
  end

  -- --------------------------------------------------------------------------
  -- Public API (Atlas.Features.AutoHop)
  -- --------------------------------------------------------------------------
  Atlas.Features.AutoHop = {
    Start = startAutoHop,
    Stop = stopAutoHop,
    ApplyAccountConfig = applyAccountConfig,
    SyncFastConfig = function(isManual)
      syncFastConfig(false, isManual == true)
    end,
    ConsumeUserStopFlag = consumeUserStopFlag,
    TestRoom = function()
      local rm = sanitizeRoomCode(Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.room)
      local ok, res, err = relayRequest("GET", "/v1/hop/status?room=" .. rm, nil)
      if ok and type(res) == "table" then
        local txt = string.format(
          "Room [%s] OK · Scouts:%d Mains:%d · Q:%d · Srv:%d Claims:%d",
          rm,
          tonumber(res.scoutsOnline) or 0,
          tonumber(res.mainsOnline) or 0,
          tonumber(res.queueSize) or 0,
          tonumber(res.serversScanned) or 0,
          tonumber(res.claimsTotal) or 0
        )
        runtimeStatus.roomStatusText = txt
        notifyUiStatus()
        return true, txt
      end
      local errTxt = "Room [" .. rm .. "] err: " .. tostring(err)
      runtimeStatus.roomStatusText = errTxt
      notifyUiStatus()
      return false, errTxt
    end,
    HopNow = function()
      task.spawn(function()
        local hopCtx = _activeCtx or { cancelled = false }
        hopToRandomServer(hopCtx, "manual hop")
      end)
    end,
    ResetStats = function()
      local savedPool = state.serverPool
      local savedVisited = state.visitedJobs
      state = newDefaultState()
      state.serverPool = savedPool or { fetchedAt = 0, servers = {} }
      state.visitedJobs = savedVisited or {}
      saveStateToDisk()
      notifyUiStatus()
      consoleLog("[AutoHop] Session stats reset")
    end,
    GetTelegramConfig = function()
      return {
        token = tgCfg.token,
        chatId = tgCfg.chatId,
        chatLabel = tgCfg.chatLabel,
        botUsername = tgCfg.botUsername,
        customOverride = tgCfg.customOverride == true,
      }
    end,
    SetTelegramToken = function(rawTok)
      local clean = trimStr(rawTok)
      if #clean == 0 then
        tgCfg.token = ""
        tgCfg.botUsername = ""
        tgCfg.chatLabel = ""
        tgCfg.customOverride = false
      elseif clean ~= tgCfg.token or not tgCfg.customOverride then
        tgCfg.token = clean
        tgCfg.botUsername = ""
        tgCfg.chatLabel = ""
        tgCfg.customOverride = isValidBotToken(clean)
      end
      saveTgToDisk()
      notifyUiStatus()
    end,
    SetTelegramChatId = function(rawCid)
      tgCfg.chatId = trimStr(rawCid)
      if #tgCfg.chatId == 0 then
        tgCfg.chatLabel = ""
      end
      saveTgToDisk()
      notifyUiStatus()
    end,
    TestTelegram = function()
      if not (tgCfg.customOverride == true and isValidBotToken(tgCfg.token)) then
        local okSt, resSt, errSt = relayRequest("GET", "/v1/hop/status?room=" .. CTRL_ROOM, nil)
        if not okSt then
          runtimeStatus.tgLastOk = false
          runtimeStatus.tgLastStatus = "Cloud err: " .. tostring(errSt)
          notifyUiStatus()
          return false, "Ошибка Cloud Bot: " .. tostring(errSt)
        end
        if type(resSt) == "table" and resSt.ownerBound == true then
          runtimeStatus.tgLastOk = true
          runtimeStatus.tgLastStatus = "Cloud Bot @hermeememef_bot OK"
          notifyUiStatus()
          return true, "Cloud Bot @hermeememef_bot подключён (Remote Control активен)"
        end
        runtimeStatus.tgLastOk = false
        runtimeStatus.tgLastStatus = "Send /start to @hermeememef_bot"
        notifyUiStatus()
        return false, "Напиши /start боту @hermeememef_bot в Telegram и нажми Test снова"
      end
      local okDet, resDet = detectChatId(not isValidChatId(tgCfg.chatId))
      if not okDet then
        return false, resDet
      end
      local botName = (#tgCfg.botUsername > 0) and ("@" .. tgCfg.botUsername) or "Atlas Bot"
      local testMsg = "✅ <b>Atlas AutoHop подключён!</b>\n"
        .. "Бот: <code>" .. escapeHtml(botName) .. "</code>\n"
        .. "Отчёты по спраутам будут приходить сюда."
      local okS, errS = sendTelegramText(testMsg)
      if okS then
        return true, "Connected: " .. ((#tgCfg.chatLabel > 0) and tgCfg.chatLabel or ("ID " .. tgCfg.chatId))
      end
      return false, errS
    end,
    SendReportNow = function()
      return maybeSendPeriodicReport(true)
    end,
    GetStatus = function()
      local elapsed = math.max(1, os.time() - (tonumber(state.sessionStartUnix) or os.time()))
      local srvCount = math.floor(tonumber(state.serversChecked) or 0)
      local rate10m = math.floor((srvCount / elapsed) * 600 + 0.5)
      return {
        running = runtimeStatus.running,
        phase = runtimeStatus.phase,
        mode = tostring((Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.mode) or "Solo"),
        room = sanitizeRoomCode(Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.room),
        serversChecked = srvCount,
        ratePer10m = rate10m,
        sproutsPopped = math.floor(tonumber(state.sproutsPopped) or 0),
        periodSprouts = math.floor(tonumber(state.periodSprouts) or 0),
        scoutsOnline = math.floor(tonumber(runtimeStatus.scoutsOnline) or 0),
        mainsOnline = math.floor(tonumber(runtimeStatus.mainsOnline) or 0),
        queueSize = math.floor(tonumber(runtimeStatus.queueSize) or 0),
        roomScanned = math.floor(tonumber(runtimeStatus.roomScanned) or 0),
        claimsTotal = math.floor(tonumber(runtimeStatus.claimsTotal) or 0),
        roomStatusText = runtimeStatus.roomStatusText,
        tgLastStatus = runtimeStatus.tgLastStatus,
        tgLastOk = runtimeStatus.tgLastOk,
        hasToken = isValidBotToken(tgCfg.token),
        cloudBot = not (tgCfg.customOverride == true and isValidBotToken(tgCfg.token)),
        chatId = tgCfg.chatId,
        chatLabel = tgCfg.chatLabel,
      }
    end,
    OnStatusChanged = function(cb)
      if type(cb) == "function" then
        _statusListeners[#_statusListeners + 1] = cb
      end
    end,
    -- Exposed pure helpers for isolated checks
    _EscapeHtml = escapeHtml,
    _ExtractChatFromUpdates = extractChatFromUpdates,
    _FormatReportHtml = formatReportHtml,
  }
end
