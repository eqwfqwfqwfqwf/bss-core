-- ============================================================================
-- Atlas BSS - Modular Entry Loader (init.lua)
-- Run in Roblox executor:
--   assert(loadfile("bss/atlas_bss/init.lua"))()
-- Or pass a custom base directory:
--   assert(loadfile("path/to/atlas_bss/init.lua"))("path/to/atlas_bss")
-- ============================================================================

local CUSTOM_BASE = ...

local function isSafeHttpUrl(s)
  if type(s) ~= "string" or #s == 0 or #s > 2048 then
    return false
  end
  if string.find(s, "[%c%s\\]") then
    return false
  end
  if string.sub(s, 1, 8) == "https://" then
    return #s > 8
  end
  if string.sub(s, 1, 7) == "http://" then
    local host = string.match(s, "^http://([^/:]+)")
    return host == "localhost" or host == "127.0.0.1"
  end
  return false
end

local function sanitizeBaseDir(s)
  if type(s) ~= "string" or #s == 0 or #s > 512 then
    return nil
  end
  if string.find(s, "[%c]") then
    return nil
  end
  local norm = (s:gsub("\\", "/"):gsub("/+$", ""))
  if #norm == 0 or string.find(norm, "^%.%.$") or string.find(norm, "^%.%./") or string.find(norm, "/%.%./") or string.find(norm, "/%.%.$") then
    return nil
  end
  return norm
end

local function sanitizeRelPath(relPath)
  if type(relPath) ~= "string" or #relPath == 0 or #relPath > 256 then
    return nil
  end
  if string.find(relPath, "[%c%s%?%#:]") then
    return nil
  end
  local norm = (relPath:gsub("\\", "/"))
  if string.sub(norm, 1, 1) == "/" or string.find(norm, "//", 1, true) then
    return nil
  end
  if norm == ".." or string.find(norm, "^%.%./") or string.find(norm, "/%.%./") or string.find(norm, "/%.%.$") then
    return nil
  end
  if not (string.sub(norm, -4) == ".lua" or string.sub(norm, -5) == ".luau") then
    return nil
  end
  return norm
end

local function safeIsFile(path)
  if type(isfile) ~= "function" then
    return false
  end
  local ok, res = pcall(isfile, path)
  return ok and res == true
end

local function detectBaseDir()
  if type(CUSTOM_BASE) == "string" and #CUSTOM_BASE > 0 and not isSafeHttpUrl(CUSTOM_BASE) then
    local clean = sanitizeBaseDir(CUSTOM_BASE)
    if clean then
      return clean
    end
  end
  if type(__ATLAS_BASE_DIR) == "string" and #__ATLAS_BASE_DIR > 0 and not isSafeHttpUrl(__ATLAS_BASE_DIR) then
    local clean = sanitizeBaseDir(__ATLAS_BASE_DIR)
    if clean then
      return clean
    end
  end
  if type(isfile) == "function" then
    local candidates = {
      "bss/atlas_bss",
      "atlas_bss",
      "workspace/bss/atlas_bss",
      "workspace/atlas_bss",
    }
    for _, dir in ipairs(candidates) do
      if safeIsFile(dir .. "/core/runtime.lua") then
        return dir
      end
    end
  end
  return "bss/atlas_bss"
end

local DEFAULT_REMOTE_BASE = "https://raw.githubusercontent.com/eqwfqwfqwfqwf/bss-core/main/atlas_bss"
local BUILD_TAG = "20261218-audit63-deck"
local prefetchAborted = false
local BASE_DIR = detectBaseDir()
local REMOTE_BASE = nil
if isSafeHttpUrl(CUSTOM_BASE) then
  REMOTE_BASE = CUSTOM_BASE:gsub("/+$", "")
elseif not (type(__ATLAS_LOADFILE) == "function" or safeIsFile(BASE_DIR .. "/core/runtime.lua")) then
  if isSafeHttpUrl(_G.__ATLAS_REMOTE_BASE) then
    REMOTE_BASE = _G.__ATLAS_REMOTE_BASE:gsub("/+$", "")
  elseif isSafeHttpUrl(DEFAULT_REMOTE_BASE) then
    REMOTE_BASE = DEFAULT_REMOTE_BASE:gsub("/+$", "")
  end
end

-- Priority prefetch order: 1.2MB data/nav_graph.lua starts immediately alongside core modules
local PREFETCH_MODULES = {
  "core/runtime.lua",
  "core/services.lua",
  "data/nav_graph.lua",
  "core/bss_modules.lua",
  "core/config.lua",
  "core/telemetry.lua",
  "core/movement.lua",
  "data/prog_profiles.lua",
  "features/world_trackers.lua",
  "features/quests.lua",
  "features/quest_director.lua",
  "features/autofarm.lua",
  "features/planters.lua",
  "features/webhooks.lua",
  "features/rbc.lua",
  "features/hive_amulets.lua",
  "features/combat.lua",
  "features/toys.lua",
  "features/misc.lua",
  "features/autoprog.lua",
  "features/autofarm_tasks.lua",
  "features/autohop.lua",
  "features/tg_remote.lua",
  "ui/theme.lua",
  "ui/console.lua",
  "ui/library.lua",
  "ui/modals.lua",
  "ui/tabs/home.lua",
  "ui/tabs/progression.lua",
  "ui/tabs/farming.lua",
  "ui/tabs/combat.lua",
  "ui/tabs/quests.lua",
  "ui/tabs/planters.lua",
  "ui/tabs/toys.lua",
  "ui/tabs/rbc.lua",
  "ui/tabs/webhook.lua",
  "ui/tabs/config.lua",
  "ui/tabs/debug.lua",
  "startup.lua",
}

local function hashShort(str)
  local h = 5381
  for i = 1, #str do
    h = (h * 33 + string.byte(str, i)) % 4294967296
  end
  return string.format("%08x", h)
end

local CAN_DISK_CACHE = (REMOTE_BASE ~= nil)
  and (type(__ATLAS_LOADFILE) ~= "function")
  and (type(isfile) == "function")
  and (type(readfile) == "function")
  and (type(writefile) == "function")
  and (type(makefolder) == "function")
  and (type(loadstring) == "function")
local CACHE_KEY = REMOTE_BASE and (BUILD_TAG .. "_" .. hashShort(REMOTE_BASE)) or nil
local CACHE_ROOT = CACHE_KEY and ("atlas1/_cache/" .. CACHE_KEY) or nil
local createdDirs = {}

local function ensureDir(path)
  if createdDirs[path] then return true end
  local ok = pcall(function()
    if type(isfolder) == "function" then
      if not isfolder(path) then makefolder(path) end
    else
      makefolder(path)
    end
  end)
  if ok then createdDirs[path] = true end
  return ok
end

local function ensureCacheDirsFor(safeRel)
  if not (CAN_DISK_CACHE and CACHE_ROOT) then return nil end
  ensureDir("atlas1")
  ensureDir("atlas1/_cache")
  ensureDir(CACHE_ROOT)
  local acc = CACHE_ROOT
  for seg in string.gmatch(safeRel, "([^/]+)/") do
    acc = acc .. "/" .. seg
    ensureDir(acc)
  end
  return CACHE_ROOT .. "/" .. safeRel
end

local function cacheInitScriptAsync()
  if not (CAN_DISK_CACHE and CACHE_ROOT and REMOTE_BASE and type(task) == "table" and type(task.spawn) == "function") then
    return
  end
  local initCachePath = CACHE_ROOT .. "/init.lua"
  if safeIsFile(initCachePath) then
    return
  end
  task.spawn(function()
    pcall(function()
      ensureCacheDirsFor("init.lua")
      local src = game:HttpGet(REMOTE_BASE .. "/init.lua")
      if type(src) == "string" and #src > 1000 then
        local head = string.match(string.sub(src, 1, 64), "^%s*(.-)$") or ""
        if string.sub(head, 1, 1) ~= "<" and string.sub(head, 1, 14) ~= "404: Not Found" then
          writefile(initCachePath, src)
        end
      end
    end)
  end)
end

-- ============================================================================
-- Turbo Fast-Path AutoHop (runs BEFORE loading 39 modules / nav_graph / hive / UI)
-- On empty servers (~90% of hops): scans workspace.Sprouts in ~0.8s, sends due
-- Telegram reports, and hops immediately via cached init.lua + smart server pool.
-- If a reachable sprout exists (or user taps [STOP]), falls through to bootAtlas().
-- ============================================================================
local function tryTurboAutoHop()
  if _G.__ATLAS_SKIP_TURBO_HOP == true or type(__ATLAS_LOADFILE) == "function" then
    return false
  end
  if type(readfile) ~= "function" or type(writefile) ~= "function" then
    return false
  end
  if not (game and game.GetService) then
    return false
  end
  local okHttpSvc, httpSvc = pcall(function() return game:GetService("HttpService") end)
  if not (okHttpSvc and httpSvc) then
    return false
  end
  local function jDec(raw)
    if type(raw) ~= "string" or #raw == 0 then return nil end
    local ok, res = pcall(httpSvc.JSONDecode, httpSvc, raw)
    return (ok and type(res) == "table") and res or nil
  end
  local function jEnc(tbl)
    local ok, res = pcall(httpSvc.JSONEncode, httpSvc, tbl)
    return (ok and type(res) == "string") and res or nil
  end
  local function readJ(path)
    if not safeIsFile(path) then return nil end
    local ok, raw = pcall(readfile, path)
    return (ok and type(raw) == "string") and jDec(raw) or nil
  end
  local function writeJ(path, tbl)
    local enc = jEnc(tbl)
    if not enc then return false end
    ensureDir("atlas1")
    return pcall(writefile, path, enc) == true
  end

  -- Resolve per-account LocalPlayer.UserId so multi-account autoexecute never clashes!
  local okPlrs0, plrs0 = pcall(function() return game:GetService("Players") end)
  local lp0 = (okPlrs0 and plrs0) and plrs0.LocalPlayer or nil
  local lpWait0 = os.clock()
  while not lp0 and okPlrs0 and plrs0 and (os.clock() - lpWait0) < 4.0 do
    lp0 = plrs0.LocalPlayer
    if lp0 then break end
    task.wait(0.05)
  end
  local uidStr = (lp0 and lp0.UserId and lp0.UserId ~= 0) and tostring(lp0.UserId) or nil
  local accPath = uidStr and ("atlas1/autohop_acc_" .. uidStr .. ".json") or "atlas1/autohop_fast.json"
  local statePath = uidStr and ("atlas1/autohop_state_" .. uidStr .. ".json") or "atlas1/autohop_state.json"

  local fastCfg = readJ(accPath)
  if type(fastCfg) ~= "table" then
    -- No per-account config yet: check cluster auto-scout policy written by Main account!
    local cluster = readJ("atlas1/autohop_cluster.json")
    if type(cluster) == "table" and cluster.active == true and cluster.autoScoutOthers == true
      and uidStr and tostring(cluster.mainUserId or "") ~= uidStr then
      fastCfg = {
        enabled = true,
        mode = "Scout (Twink)",
        room = tostring(cluster.room or "atlas1"),
        minRarity = 1,
        turbo = true,
        scanSec = tonumber(cluster.scanSec) or 0.6,
        tgEnabled = false,
        tgIntervalMin = 5,
        beeCount = 0,
        relayUrl = tostring(cluster.relayUrl or "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev"),
        autoAssigned = true,
      }
    else
      fastCfg = readJ("atlas1/autohop_fast.json")
    end
  elseif fastCfg.manual ~= true and fastCfg.userStopped ~= true and fastCfg.mode ~= "Main" then
    -- Allow cluster active state to start/stop non-manual auto-scout alts automatically
    local cluster = readJ("atlas1/autohop_cluster.json")
    if type(cluster) == "table" and cluster.autoScoutOthers == true
      and uidStr and tostring(cluster.mainUserId or "") ~= uidStr then
      if cluster.active == true then
        fastCfg.enabled = true
        fastCfg.mode = "Scout (Twink)"
        fastCfg.room = tostring(cluster.room or fastCfg.room or "atlas1")
        fastCfg.turbo = true
        fastCfg.scanSec = tonumber(cluster.scanSec) or fastCfg.scanSec or 0.6
        fastCfg.relayUrl = tostring(cluster.relayUrl or fastCfg.relayUrl or "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev")
      elseif fastCfg.autoAssigned == true then
        fastCfg.enabled = false
      end
    end
  end

  if not (type(fastCfg) == "table" and fastCfg.enabled == true and fastCfg.turbo ~= false) then
    return false
  end
  local hopMode = tostring(fastCfg.mode or "Solo")
  if hopMode == "Main" then
    -- Main account always boots full client (claims hive via standalone Tween + farms/loots scout-reported sprouts)
    _G.__ATLAS_AUTOHOP_TWEEN_BOOT = true
    return false
  end
  local isScoutMode = (hopMode == "Scout (Twink)")
  local roomCode = string.lower((tostring(fastCfg.room or "atlas1"):gsub("^%s*(.-)%s*$", "%1")))
  local relayUrl = (tostring(fastCfg.relayUrl or "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev"):gsub("/+$", ""))
  local minRarity = math.clamp(math.floor(tonumber(fastCfg.minRarity) or 1), 1, 5)

  cacheInitScriptAsync()

  -- Tiny non-blocking top pill with 1-tap [STOP] so user can always halt Turbo hopping
  local userStopped = false
  local turboGui, turboLbl = nil, nil
  pcall(function()
    local parent = nil
    if type(gethui) == "function" then
      local okH, rH = pcall(gethui)
      if okH and rH then parent = rH end
    end
    if not parent then
      local okC, rC = pcall(function() return game:GetService("CoreGui") end)
      if okC and rC then parent = rC end
    end
    if not parent then
      local okP, plrs = pcall(function() return game:GetService("Players") end)
      if okP and plrs and plrs.LocalPlayer then
        parent = plrs.LocalPlayer:FindFirstChildOfClass("PlayerGui")
      end
    end
    if not parent then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "AtlasTurboHopGui"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 260
    pcall(function() sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
    pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
    sg.Parent = parent

    local pill = Instance.new("Frame")
    pill.Name = "TurboPill"
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 12)
    pill.Size = UDim2.fromOffset(296, 36)
    pill.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
    pill.BackgroundTransparency = 0.04
    pill.BorderSizePixel = 0
    pill.Parent = sg
    local cor = Instance.new("UICorner")
    cor.CornerRadius = UDim.new(0, 10)
    cor.Parent = pill
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(245, 158, 11)
    st.Thickness = 1.4
    st.Parent = pill

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.Size = UDim2.new(1, -74, 1, 0)
    lbl.Font = Enum.Font.RobotoMono
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(243, 244, 246)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = "TURBO HOP · Scanning..."
    lbl.Parent = pill

    local stopBtn = Instance.new("TextButton")
    stopBtn.Name = "StopTurboBtn"
    stopBtn.AnchorPoint = Vector2.new(1, 0.5)
    stopBtn.Position = UDim2.new(1, -6, 0.5, 0)
    stopBtn.Size = UDim2.fromOffset(56, 24)
    stopBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
    stopBtn.BorderSizePixel = 0
    stopBtn.AutoButtonColor = true
    stopBtn.Font = Enum.Font.SourceSansBold
    stopBtn.TextSize = 12
    stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    stopBtn.Text = "STOP"
    stopBtn.Parent = pill
    local bCor = Instance.new("UICorner")
    bCor.CornerRadius = UDim.new(0, 6)
    bCor.Parent = stopBtn

    stopBtn.MouseButton1Click:Connect(function()
      userStopped = true
      fastCfg.enabled = false
      fastCfg.userStopped = true
      fastCfg.manual = true
      writeJ(accPath, fastCfg)
      _G.__ATLAS_AUTOHOP_USER_STOP = true
      pcall(function() lbl.Text = "Stopping Turbo -> Loading UI..." end)
    end)

    turboGui = sg
    turboLbl = lbl
  end)

  local function setTurboText(txt)
    if turboLbl then
      pcall(function() turboLbl.Text = txt end)
    end
  end
  local function destroyTurboHud()
    if turboGui then
      pcall(function() turboGui:Destroy() end)
      turboGui = nil
      turboLbl = nil
    end
  end

  -- Wait minimally for initial world & Sprouts container (NO hive claim, NO nav_graph!)
  local tWait = os.clock()
  while not userStopped and (os.clock() - tWait) < 6.0 do
    local okL, loaded = pcall(function() return game:IsLoaded() end)
    if okL and loaded then break end
    task.wait(0.05)
  end
  if userStopped then
    destroyTurboHud()
    return false
  end

  local sproutsFolder = workspace and workspace:FindFirstChild("Sprouts")
  local spWaitT = os.clock()
  while not userStopped and not sproutsFolder and (os.clock() - spWaitT) < 3.5 do
    sproutsFolder = workspace and workspace:FindFirstChild("Sprouts")
    task.wait(0.08)
  end
  if userStopped then
    destroyTurboHud()
    return false
  end

  -- Exact same bee-gate bounds as core/movement.lua GetZoneBeeRequirement
  local function getZoneBeeReq(p)
    local x, y, z = p.X, p.Y, p.Z
    if y >= 38 and ((x <= -175 and z >= 355) or (x <= -100 and z >= 440)) then return 35 end
    if y >= 200 or (z <= -290 and x < 250) then return 30 end
    if y >= 135 and x > -100 and x < 235 and z > -265 and z < -45 then return 25 end
    if x >= -10 and x <= 230 and z >= 400 then return 20 end
    if y >= 14 and x <= -245 and z >= 45 and z <= 255 then return 15 end
    if y >= 50 and x <= -125 and z <= 125 then return 15 end
    if y >= 55 and x >= 75 and z <= -35 then return 10 end
    if y >= 17 and z <= 82 and x >= -245 and x <= 215 then return 5 end
    return 0
  end

  local function isPosInZone(pos, zonePart)
    if not (pos and zonePart and zonePart:IsA("BasePart")) then return false end
    local zp, zs = zonePart.Position, zonePart.Size
    return math.abs(pos.X - zp.X) <= (zs.X * 0.5 + 14)
      and math.abs(pos.Z - zp.Z) <= (zs.Z * 0.5 + 14)
      and math.abs(pos.Y - zp.Y) <= 28
  end

  local SPROUT_COLOR_RARITY = {
    ["Sage green"] = 1,
    ["Light grey metallic"] = 2,
    ["Medium blue"] = 3,
    Alder = 4,
  }
  local SPROUT_RARITY_LABELS = { [1] = "Basic", [2] = "Rare", [3] = "Moon", [4] = "Gummy", [5] = "Epic+" }

  local function resolveZoneName(pos, fz)
    if not (pos and fz) then return "Unknown" end
    local bestName, bestDSq = nil, 4900
    for _, zone in ipairs(fz:GetChildren()) do
      if zone:IsA("BasePart") then
        local zp, zs = zone.Position, zone.Size
        if math.abs(pos.X - zp.X) <= (zs.X * 0.5 + 14)
          and math.abs(pos.Z - zp.Z) <= (zs.Z * 0.5 + 14)
          and math.abs(pos.Y - zp.Y) <= 28 then
          local dx, dz = pos.X - zp.X, pos.Z - zp.Z
          local dSq = dx * dx + dz * dz
          if dSq < bestDSq then
            bestDSq = dSq
            bestName = zone.Name
          end
        end
      end
    end
    return bestName or "Unknown"
  end

  local function scanSproutsTurbo()
    local list = {}
    if not sproutsFolder then return list end
    local beeCount = tonumber(fastCfg.beeCount) or 35
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local monsters = workspace and workspace:FindFirstChild("Monsters") or nil
    local cocoZone = fz and fz:FindFirstChild("Coconut Field")
    local stumpZone = fz and fz:FindFirstChild("Stump Field")
    local hasCrab, hasSnail, hasMondo = false, false, false
    if monsters then
      for _, m in ipairs(monsters:GetChildren()) do
        if m and type(m.Name) == "string" then
          if string.find(m.Name, "Mondo Chick", 1, true) then hasMondo = true end
          if not isScoutMode then
            if string.find(m.Name, "Coconut Crab", 1, true) then hasCrab = true end
            if string.find(m.Name, "Stump Snail", 1, true) then hasSnail = true end
          end
        end
      end
    end
    for _, child in ipairs(sproutsFolder:GetChildren()) do
      if child and child.Parent and child.Name == "Sprout" then
        local okP, pos = pcall(function() return child.Position end)
        if okP and pos then
          local reqB = getZoneBeeReq(pos)
          local bCol = nil
          pcall(function() bCol = child.BrickColor and child.BrickColor.Name end)
          local rar = (bCol and SPROUT_COLOR_RARITY[bCol]) or 5
          local rName = SPROUT_RARITY_LABELS[rar] or "Epic+"
          if isScoutMode then
            -- Scouts report ALL sprouts (even 0-bee alt sees 35-bee zone sprouts!)
            local fName = resolveZoneName(pos, fz)
            list[#list + 1] = {
              field = fName,
              rarity = rar,
              rarityName = rName,
              reqBees = reqB,
              mondo = (fName == "Mountain Top Field" and hasMondo) or false,
            }
          else
            if rar >= minRarity and reqB <= beeCount then
              local bossBlocked = (hasCrab and isPosInZone(pos, cocoZone)) or (hasSnail and isPosInZone(pos, stumpZone))
              if not bossBlocked then
                list[#list + 1] = {
                  field = resolveZoneName(pos, fz),
                  rarity = rar,
                  rarityName = rName,
                  reqBees = reqB,
                }
              end
            end
          end
        end
      end
    end
    return list
  end

  local scanSec = tonumber(fastCfg.scanSec)
  if type(scanSec) ~= "number" or scanSec <= 0 then
    scanSec = 0.6
  else
    scanSec = math.clamp(scanSec, 0.5, 15.0)
  end

  local state = readJ(statePath) or {}
  local nowU = os.time()
  state.sessionStartUnix = tonumber(state.sessionStartUnix) or nowU
  state.lastReportUnix = tonumber(state.lastReportUnix) or nowU
  state.serversChecked = tonumber(state.serversChecked) or 0
  state.periodServers = tonumber(state.periodServers) or 0
  state.sproutsPopped = tonumber(state.sproutsPopped) or 0
  state.periodSprouts = tonumber(state.periodSprouts) or 0
  state.scoutReported = tonumber(state.scoutReported) or 0
  state.sproutsByRarity = type(state.sproutsByRarity) == "table" and state.sproutsByRarity or {}
  state.periodByRarity = type(state.periodByRarity) == "table" and state.periodByRarity or {}
  state.periodDrops = type(state.periodDrops) == "table" and state.periodDrops or {}
  state.totalDrops = type(state.totalDrops) == "table" and state.totalDrops or {}
  state.periodHoney = tonumber(state.periodHoney) or 0
  state.totalHoney = tonumber(state.totalHoney) or 0
  state.visitedJobs = type(state.visitedJobs) == "table" and state.visitedJobs or {}
  state.serverPool = (type(state.serverPool) == "table" and type(state.serverPool.servers) == "table")
    and state.serverPool or { fetchedAt = 0, servers = {} }

  if isScoutMode then
    setTurboText(string.format("SCOUT [%s] · Srv:%d Found:%d", roomCode, state.serversChecked + 1, state.scoutReported))
  else
    setTurboText(string.format("TURBO · Srv:%d Spr:%d · Scan %.1fs", state.serversChecked + 1, state.sproutsPopped, scanSec))
  end

  local foundSprouts = {}
  local scanStart = os.clock()
  while not userStopped do
    foundSprouts = scanSproutsTurbo()
    if #foundSprouts > 0 then
      if not isScoutMode then
        setTurboText("SPROUT FOUND! Loading farmer...")
        _G.__ATLAS_TURBO_FOUND_SPROUT = true
        _G.__ATLAS_AUTOHOP_TWEEN_BOOT = true
        destroyTurboHud()
        return false -- Solo mode: fall through to bootAtlas() to claim hive via Tween & farm!
      end
      break -- Scout mode: report to relay and hop IMMEDIATELY!
    end
    if (os.clock() - scanStart) >= scanSec then
      break
    end
    task.wait(0.1)
  end
  if userStopped then
    destroyTurboHud()
    return false
  end

  -- Record visit
  local curJob = tostring(game.JobId or "")
  if #curJob > 0 then
    state.visitedJobs[curJob] = nowU
  end
  state.serversChecked = state.serversChecked + 1
  state.periodServers = state.periodServers + 1

  local reqFn = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
    or (type(http) == "table" and type(http.request) == "function" and http.request)
    or nil

  -- Scout mode: report server & any spotted sprouts to Cloudflare HopRoom relay + sync sibling visitedJobs!
  if isScoutMode and reqFn and #roomCode >= 3 then
    local okPl, plrsSvc = pcall(function() return game:GetService("Players") end)
    local curPlayers = (okPl and plrsSvc) and #plrsSvc:GetPlayers() or 1
    local maxP = (okPl and plrsSvc and plrsSvc.MaxPlayers) or 6
    local uid = (okPl and plrsSvc and plrsSvc.LocalPlayer and plrsSvc.LocalPlayer.UserId) or 0
    local plrName = (okPl and plrsSvc and plrsSvc.LocalPlayer and tostring(plrsSvc.LocalPlayer.Name or "")) or ""
    local scoutBody = jEnc({
      room = roomCode,
      scoutId = "s_" .. tostring(uid),
      name = (#plrName > 0) and plrName or nil,
      placeId = game.PlaceId,
      jobId = curJob,
      players = curPlayers,
      maxPlayers = maxP,
      beeCount = tonumber(fastCfg.beeCount) or 0,
      build = BUILD_TAG,
      sprouts = foundSprouts,
    })
    if scoutBody then
      if #foundSprouts > 0 then
        setTurboText(string.format("SCOUT · SENT %s (%s)!", tostring(foundSprouts[1].rarityName), tostring(foundSprouts[1].field)))
      end
      local okRep, respRep = pcall(reqFn, {
        Url = relayUrl .. "/v1/hop/scout",
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json", ["x-atlas-hop"] = "atlas-hop-v1" },
        Body = scoutBody,
      })
      local decRep = (okRep and type(respRep) == "table" and type(respRep.Body) == "string") and jDec(respRep.Body) or nil
      if decRep and decRep.ok == true then
        if decRep.queued == true then
          state.scoutReported = state.scoutReported + 1
        end
        if type(decRep.recentVisited) == "table" then
          for _, sibJob in ipairs(decRep.recentVisited) do
            if type(sibJob) == "string" and #sibJob > 0 and not state.visitedJobs[sibJob] then
              state.visitedJobs[sibJob] = nowU
            end
          end
        end
        -- Handle remote Telegram commands pushed to this Turbo Scout!
        if type(decRep.commands) == "table" and #decRep.commands > 0 then
          local needWake = false
          for _, cmd in ipairs(decRep.commands) do
            if type(cmd) == "table" then
              local ct = tostring(cmd.type or "")
              if ct == "set_cfg" and cmd.sec == "autohop" then
                if cmd.key == "enabled" then
                  fastCfg.enabled = (cmd.val == true)
                  if not fastCfg.enabled then needWake = true end
                elseif cmd.key == "mode" then
                  fastCfg.mode = tostring(cmd.val or "Solo")
                  if fastCfg.mode ~= "Scout (Twink)" then needWake = true end
                elseif cmd.key == "turbo" then
                  fastCfg.turbo = (cmd.val == true)
                  if not fastCfg.turbo then needWake = true end
                elseif cmd.key == "min_rarity" then
                  fastCfg.min_rarity = tostring(cmd.val or "Any")
                elseif cmd.key == "hop_delay" then
                  local hd = tonumber(cmd.val) or 0
                  fastCfg.hop_delay = hd
                  fastCfg.scanSec = (hd <= 0) and 0.6 or math.clamp(hd, 0.5, 15)
                elseif cmd.key == "tg_enabled" then
                  fastCfg.tg_enabled = (cmd.val == true)
                  fastCfg.tgEnabled = fastCfg.tg_enabled
                elseif cmd.key == "tg_interval" then
                  fastCfg.tg_interval = tostring(cmd.val or "5 min")
                elseif cmd.key == "auto_convert" then
                  fastCfg.auto_convert = (cmd.val == true)
                elseif cmd.key == "auto_scout_others" then
                  fastCfg.auto_scout_others = (cmd.val == true)
                end
              elseif ct ~= "hop_now" then
                -- Any non-autohop config edit, pause, preset, report, or Autofarm ON wakes full UI!
                if ct == "set_cfg" and cmd.sec == "autofarm" and cmd.key == "enabled" and cmd.val == true then
                  fastCfg.enabled = false
                end
                needWake = true
              end
            end
          end
          fastCfg.manual = true
          writeJ(accPath, fastCfg)
          if needWake then
            _G.__ATLAS_PENDING_TG_COMMANDS = decRep.commands
            if fastCfg.mode == "Main" and fastCfg.enabled == true then
              _G.__ATLAS_AUTOHOP_TWEEN_BOOT = true
            end
            setTurboText("TG CMD -> Loading Full Atlas...")
            destroyTurboHud()
            return false
          end
        end
        if #foundSprouts > 0 then
          setTurboText(string.format("SCOUT [%s] · Sent #%d · On:%d", roomCode, state.scoutReported, tonumber(decRep.scoutsOnline) or 1))
        end
      end
    end
  end

  -- Prune visitedJobs (30 min TTL, max 200)
  do
    local kept = {}
    for jid, ts in pairs(state.visitedJobs) do
      local tNum = tonumber(ts) or 0
      if type(jid) == "string" and #jid > 0 and (nowU - tNum) < 1800 then
        kept[#kept + 1] = { id = jid, ts = tNum }
      end
    end
    if #kept > 200 then
      table.sort(kept, function(a, b) return a.ts > b.ts end)
    end
    local nextV = {}
    for i = 1, math.min(#kept, 200) do
      nextV[kept[i].id] = kept[i].ts
    end
    state.visitedJobs = nextV
  end

  -- Send due Telegram report directly from Turbo Fast-Path (Solo mode only; Cloud Bot primary -> deduped!)
  local tgIntMin = math.clamp(math.floor(tonumber(fastCfg.tgIntervalMin) or 5), 1, 60)
  if (not isScoutMode) and fastCfg.tgEnabled == true and reqFn and (nowU - state.lastReportUnix) >= (tgIntMin * 60) then
    setTurboText("TURBO · Sending TG report...")
    local function fmtItems(m)
      local arr = {}
      for k, v in pairs(m) do
        local c = math.floor(tonumber(v) or 0)
        if c > 0 then
          local disp = (type(k) == "string") and (k:gsub("(%l)(%u)", "%1 %2")) or tostring(k)
          arr[#arr + 1] = { name = disp, count = c }
        end
      end
      table.sort(arr, function(a, b) return (a.count ~= b.count) and (a.count > b.count) or (a.name < b.name) end)
      return arr
    end
    local function fmtDur(sec)
      local s = math.max(0, math.floor(tonumber(sec) or 0))
      local h = math.floor(s / 3600)
      local m = math.floor((s % 3600) / 60)
      return (h > 0) and string.format("%dч %02dм", h, m) or string.format("%dм %02dс", m, s % 60)
    end
    local elapsed = math.max(1, nowU - state.sessionStartUnix)
    local rate10m = math.floor((state.serversChecked / elapsed) * 600 + 0.5)
    local pMin = math.max(1, math.floor(((nowU - state.lastReportUnix) / 60) + 0.5))
    local pList = fmtItems(state.periodDrops)
    local tList = fmtItems(state.totalDrops)
    local tg = readJ("atlas1/autohop_telegram.json")
    local sentOk = false

    if not (type(tg) == "table" and tg.customOverride == true and type(tg.token) == "string" and #tg.token >= 20 and type(tg.chatId) == "string" and #tg.chatId > 0) then
      local cloudBody = jEnc({
        room = "atlas1",
        uid = uidStr or "0",
        mode = "Solo",
        isManual = false,
        periodMin = math.max(pMin, tgIntMin),
        periodServers = state.periodServers,
        ratePer10m = rate10m,
        periodSprouts = state.periodSprouts,
        periodDrops = pList,
        periodHoney = math.floor(tonumber(state.periodHoney) or 0),
        elapsedStr = fmtDur(elapsed),
        totalServers = state.serversChecked,
        totalSprouts = state.sproutsPopped,
        totalDrops = tList,
      })
      if cloudBody then
        local okR, resp = pcall(reqFn, {
          Url = relayUrl .. "/v1/tg/report",
          Method = "POST",
          Headers = { ["Content-Type"] = "application/json", ["x-atlas-hop"] = "atlas-hop-v1" },
          Body = cloudBody,
        })
        local dec = (okR and type(resp) == "table" and type(resp.Body) == "string") and jDec(resp.Body) or nil
        if dec and dec.ok == true then
          sentOk = true
        end
      end
    elseif type(tg) == "table" and type(tg.token) == "string" and #tg.token >= 20 and type(tg.chatId) == "string" and #tg.chatId > 0 then
      local function escH(s)
        return (tostring(s or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
      end
      local lines = {
        "🌱 <b>Atlas AutoHop Turbo — Спрауты</b>",
        "⏱ <i>За последние ~" .. tostring(math.max(pMin, tgIntMin)) .. " мин</i>",
        string.format("🌐 Серверов: <b>%d</b> (~%d/10м) | Спраутов: <b>%d</b>", state.periodServers, rate10m, state.periodSprouts),
      }
      if #pList > 0 then
        lines[#lines + 1] = ""
        lines[#lines + 1] = "📦 <b>Добыто за период:</b>"
        for i = 1, math.min(#pList, 25) do
          lines[#lines + 1] = string.format("• %s: <b>+%d</b>", escH(pList[i].name), pList[i].count)
        end
      else
        lines[#lines + 1] = ""
        lines[#lines + 1] = "📦 За период ресурсов со спраутов пока не было."
      end
      lines[#lines + 1] = ""
      lines[#lines + 1] = string.format("📊 <b>Всего (%dм):</b> Серверов <b>%d</b> | Спраутов <b>%d</b>", math.floor(elapsed / 60), state.serversChecked, state.sproutsPopped)
      if #tList > 0 then
        local chunks = {}
        for i = 1, math.min(#tList, 15) do
          chunks[#chunks + 1] = escH(tList[i].name) .. " +" .. tostring(tList[i].count)
        end
        lines[#lines + 1] = "<code>" .. table.concat(chunks, " | ") .. "</code>"
      end
      local body = jEnc({
        chat_id = tg.chatId,
        text = table.concat(lines, "\n"),
        parse_mode = "HTML",
        disable_web_page_preview = true,
      })
      if body then
        local okR, resp = pcall(reqFn, {
          Url = "https://api.telegram.org/bot" .. tg.token .. "/sendMessage",
          Method = "POST",
          Headers = { ["Content-Type"] = "application/json" },
          Body = body,
        })
        local dec = (okR and type(resp) == "table" and type(resp.Body) == "string") and jDec(resp.Body) or nil
        if dec and dec.ok == true then
          sentOk = true
        end
      end
    end

    if sentOk then
      state.lastReportUnix = nowU
      state.periodDrops = {}
      state.periodHoney = 0
      state.periodServers = 0
      state.periodSprouts = 0
      state.periodByRarity = {}
    end
  end

  -- Smart 3-tier server pool fetcher (prioritizes 2..4-player low-ping servers with >=2 open slots!)
  local function fetchPoolTurbo()
    local placeId = tostring(game.PlaceId)
    local tier1, tier2, tier3 = {}, {}, {}
    local seen = {}
    local urls = {
      "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true",
      "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true",
    }
    for _, url in ipairs(urls) do
      local rawBody = nil
      if reqFn then
        local okR, resp = pcall(reqFn, { Url = url, Method = "GET" })
        if okR and type(resp) == "table" and (tonumber(resp.StatusCode) or 0) == 200 and type(resp.Body) == "string" then
          rawBody = resp.Body
        elseif okR and type(resp) == "table" and tonumber(resp.StatusCode) == 429 then
          break
        end
      end
      if not rawBody then
        local okG, bG = pcall(function() return game:HttpGet(url) end)
        if okG and type(bG) == "string" then rawBody = bG end
      end
      local dec = rawBody and jDec(rawBody) or nil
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
    -- Shuffle within each tier, concat best-first so we always pick low-ping non-full servers first!
    local function shuffle(arr)
      for i = #arr, 2, -1 do
        local j = math.random(1, i)
        arr[i], arr[j] = arr[j], arr[i]
      end
    end
    shuffle(tier1); shuffle(tier2); shuffle(tier3)
    local merged = {}
    -- In Scout mode, prefer servers with >=2 open slots so Scout does not fill 5/6 -> 6/6 and block Main!
    local tierLists = (isScoutMode and (#tier1 + #tier2) > 0) and { tier1, tier2 } or { tier1, tier2, tier3 }
    for _, list in ipairs(tierLists) do
      for _, sid in ipairs(list) do merged[#merged + 1] = sid end
    end
    if #merged > 0 then
      state.serverPool = { fetchedAt = nowU, servers = merged }
    end
    return merged
  end

  local function pickNextServerTurbo()
    local pool = state.serverPool
    local fresh = (type(pool) == "table" and type(pool.servers) == "table" and (nowU - (tonumber(pool.fetchedAt) or 0)) < 300)
    local cands = {}
    if fresh then
      for _, sid in ipairs(pool.servers) do
        if type(sid) == "string" and #sid > 0 and sid ~= curJob and not state.visitedJobs[sid] then
          cands[#cands + 1] = sid
        end
      end
    end
    if #cands == 0 then
      cands = fetchPoolTurbo()
    end
    if #cands == 0 then return nil end
    -- Take from front (already shuffled within tier1 -> tier2 -> tier3)
    local picked = table.remove(cands, 1)
    state.serverPool = { fetchedAt = (state.serverPool and state.serverPool.fetchedAt) or nowU, servers = cands }
    state.visitedJobs[picked] = nowU
    return picked
  end

  local function buildFastQueuePayload()
    if REMOTE_BASE and CACHE_ROOT then
      local initCache = CACHE_ROOT .. "/init.lua"
      return string.format(
        "local f=%q; local s=(type(isfile)=='function' and isfile(f) and type(readfile)=='function' and readfile(f)) or nil; if s and #s>1000 then local c=loadstring(s,'@init.lua'); if c then return c(%q) end end; loadstring(game:HttpGet(%q))(%q)",
        initCache, REMOTE_BASE, REMOTE_BASE .. "/init.lua", REMOTE_BASE
      )
    end
    if REMOTE_BASE then
      return string.format("loadstring(game:HttpGet(%q))(%q)", REMOTE_BASE .. "/init.lua", REMOTE_BASE)
    end
    local bd = BASE_DIR or "bss/atlas_bss"
    return string.format("local f=loadfile(%q); if f then f(%q) end", bd .. "/init.lua", bd)
  end

  local clearTpQ = clear_teleport_queue or clearteleportqueue or clearqueueonteleport
  local queueOnTp = queue_on_teleport or queueonteleport or queueteleport
  local okTs, ts = pcall(function() return game:GetService("TeleportService") end)
  local okPlrs, plrs = pcall(function() return game:GetService("Players") end)
  local lp = (okPlrs and plrs) and plrs.LocalPlayer or nil
  if not (okTs and ts and lp) then
    destroyTurboHud()
    return false
  end

  local tpFailed = false
  local tpFailReason = nil
  local failConn = nil
  if ts.TeleportInitFailed then
    failConn = ts.TeleportInitFailed:Connect(function(plr, tpRes, errMsg)
      if plr == lp then
        tpFailed = true
        tpFailReason = tostring(tpRes) .. " " .. tostring(errMsg or "")
      end
    end)
  end

  local payload = buildFastQueuePayload()
  for attempt = 1, 4 do
    if userStopped then
      pcall(function() ts:TeleportCancel() end)
      if failConn then pcall(function() failConn:Disconnect() end) end
      destroyTurboHud()
      return false
    end
    local targetId = pickNextServerTurbo()
    writeJ(statePath, state)
    tpFailed = false
    if type(clearTpQ) == "function" then pcall(clearTpQ) end
    if type(queueOnTp) == "function" then pcall(queueOnTp, payload) end
    pcall(function() ts:TeleportCancel() end)

    if targetId then
      setTurboText(string.format("TURBO · Hop #%d (%s)", state.serversChecked, string.sub(targetId, 1, 6)))
      local okTp = pcall(function() ts:TeleportToPlaceInstance(game.PlaceId, targetId, lp) end)
      if not okTp then tpFailed = true end
    else
      setTurboText("TURBO · Fallback Teleport...")
      pcall(function() ts:Teleport(game.PlaceId, lp) end)
    end

    local wStart = os.clock()
    while not userStopped and (os.clock() - wStart) < 8.5 do
      if tpFailed then break end
      task.wait(0.10)
    end
    task.wait(0.20)
  end

  if failConn then pcall(function() failConn:Disconnect() end) end
  if userStopped then
    pcall(function() ts:TeleportCancel() end)
    destroyTurboHud()
    return false
  end

  -- Final fallback teleport (report consecutive hop failure to HopRoom in Scout mode)
  if isScoutMode and reqFn and #roomCode >= 3 then
    local evBody = jEnc({
      room = roomCode,
      role = "scout",
      actorId = "s_" .. tostring(lp.UserId or 0),
      type = "scout_hop_fail",
      msg = "4 hop attempts failed (" .. tostring(tpFailReason or "timeout") .. ") -> fallback Teleport",
      jobId = curJob,
      build = BUILD_TAG,
    })
    if evBody then
      pcall(reqFn, {
        Url = relayUrl .. "/v1/hop/event",
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json", ["x-atlas-hop"] = "atlas-hop-v1" },
        Body = evBody,
      })
    end
  end
  if type(clearTpQ) == "function" then pcall(clearTpQ) end
  if type(queueOnTp) == "function" then pcall(queueOnTp, payload) end
  pcall(function() ts:TeleportCancel() end)
  pcall(function() ts:Teleport(game.PlaceId, lp) end)
  return true
end

-- Compact Atlas Deck v5 loading pill (warm Honey Carbon matte + ExtraBold Montserrat)
local bootSplashGui, bootSplashCountLbl, bootSplashBarFill = nil, nil, nil
local bootTotalCount = #PREFETCH_MODULES

local function createBootSplash()
  if type(Instance) ~= "table" and type(Instance) ~= "userdata" then return end
  pcall(function()
    local parent = nil
    if type(gethui) == "function" then
      local okH, rH = pcall(gethui)
      if okH and rH then parent = rH end
    end
    if not parent and game and game.GetService then
      local okC, rC = pcall(function() return game:GetService("CoreGui") end)
      if okC and rC then parent = rC end
    end
    if not parent and game and game.GetService then
      local okP, plrs = pcall(function() return game:GetService("Players") end)
      if okP and plrs and plrs.LocalPlayer then
        parent = plrs.LocalPlayer:FindFirstChildOfClass("PlayerGui")
      end
    end
    if not parent then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "AtlasBootSplashGui"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 250
    pcall(function() sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
    pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)

    local bootTopY = 22
    pcall(function()
      if game and game.GetService then
        local gs = game:GetService("GuiService")
        if gs and type(gs.GetGuiInset) == "function" then
          local topL = gs:GetGuiInset()
          if topL and type(topL.Y) == "number" and topL.Y > 0 then
            bootTopY = math.floor(topL.Y) + 14
          end
        end
      end
    end)

    local pill = Instance.new("Frame")
    pill.Name = "BootPill"
    pill.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
    pill.BackgroundTransparency = 0.03
    pill.BorderSizePixel = 0
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, bootTopY)
    pill.Size = UDim2.fromOffset(296, 50)
    pill.Parent = sg

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 13)
    c.Parent = pill

    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(245, 158, 11)
    st.Thickness = 1.4
    st.Transparency = 0.18
    pcall(function() st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    st.Parent = pill

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    pcall(function() title.Font = Enum.Font.BuilderSansExtraBold end)
    pcall(function()
      if type(Font) == "table" or type(Font) == "userdata" then
        title.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
      end
    end)
    title.Text = "ATLAS DECK v5"
    title.TextColor3 = Color3.fromRGB(248, 250, 252)
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Position = UDim2.fromOffset(14, 8)
    title.Size = UDim2.fromOffset(164, 20)
    title.Parent = pill

    local cnt = Instance.new("TextLabel")
    cnt.BackgroundTransparency = 1
    pcall(function() cnt.Font = Enum.Font.RobotoMono end)
    pcall(function()
      if type(Font) == "table" or type(Font) == "userdata" then
        cnt.FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
      end
    end)
    cnt.Text = "Loading 0/" .. tostring(bootTotalCount)
    cnt.TextColor3 = Color3.fromRGB(251, 191, 36)
    cnt.TextSize = 11
    cnt.TextXAlignment = Enum.TextXAlignment.Right
    cnt.TextTruncate = Enum.TextTruncate.AtEnd
    cnt.Position = UDim2.new(1, -118, 0, 8)
    cnt.Size = UDim2.fromOffset(104, 20)
    cnt.Parent = pill

    local track = Instance.new("Frame")
    track.BackgroundColor3 = Color3.fromRGB(11, 12, 16)
    track.BackgroundTransparency = 0.05
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Position = UDim2.fromOffset(14, 34)
    track.Size = UDim2.new(1, -28, 0, 6)
    track.Parent = pill
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 999)
    tc.Parent = track

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0.05, 0, 1, 0)
    fill.Parent = track
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 999)
    fc.Parent = fill
    pcall(function()
      local fg = Instance.new("UIGradient")
      fg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 158, 11)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(251, 191, 36)),
      })
      fg.Parent = fill
    end)

    sg.Parent = parent
    bootSplashGui = sg
    bootSplashCountLbl = cnt
    bootSplashBarFill = fill
  end)
end

local function updateBootSplash(done, total, phaseText)
  if not bootSplashGui then return end
  pcall(function()
    local ratio = math.clamp((done or 0) / math.max(1, total or bootTotalCount), 0.05, 1)
    if bootSplashCountLbl then
      bootSplashCountLbl.Text = phaseText or ("Loading " .. tostring(done) .. "/" .. tostring(total))
    end
    if bootSplashBarFill then
      bootSplashBarFill.Size = UDim2.new(ratio, 0, 1, 0)
    end
  end)
end

local function destroyBootSplash()
  if bootSplashGui then
    local sg = bootSplashGui
    bootSplashGui = nil
    bootSplashCountLbl = nil
    bootSplashBarFill = nil
    pcall(function() sg:Destroy() end)
  end
end

local moduleCache = {}
local moduleLoaded = {}
local prefetchedChunk = {}
local prefetchedErr = {}
local prefetchInFlight = {}
local bootStats = { cacheHits = 0, httpDownloads = 0, loaded = 0, buildTag = BUILD_TAG }

local function fetchRemoteChunk(safeRel, maxAttempts)
  if prefetchedChunk[safeRel] then
    return prefetchedChunk[safeRel], nil
  end
  -- 1. Try verified local disk cache first (0ms network wait on warm boot)
  if CAN_DISK_CACHE and CACHE_ROOT then
    local cPath = CACHE_ROOT .. "/" .. safeRel
    if safeIsFile(cPath) then
      local okR, cachedSrc = pcall(readfile, cPath)
      if okR and type(cachedSrc) == "string" and #cachedSrc > 0 then
        local c = loadstring(cachedSrc, "@" .. safeRel)
        if c then
          prefetchedChunk[safeRel] = c
          bootStats.cacheHits = bootStats.cacheHits + 1
          bootStats.loaded = bootStats.loaded + 1
          updateBootSplash(bootStats.loaded, bootTotalCount)
          return c, nil
        end
      end
    end
  end

  -- 2. Download from REMOTE_BASE with resilience (network / HTML / truncated Luau)
  local url = REMOTE_BASE .. "/" .. safeRel .. ((REMOTE_BASE == DEFAULT_REMOTE_BASE) and ("?v=" .. BUILD_TAG) or "")
  local totalAttempts = tonumber(maxAttempts) or 4
  local delays = { 0.25, 0.6, 1.2 }
  local chunk, err = nil, nil
  for attempt = 1, totalAttempts do
    if prefetchAborted then
      return nil, "Boot aborted"
    end
    local okGet, src = pcall(function() return game:HttpGet(url) end)
    if prefetchAborted then
      return nil, "Boot aborted"
    end
    if okGet and type(src) == "string" and #src > 0 then
      local head = string.match(string.sub(src, 1, 64), "^%s*(.-)$") or ""
      if string.sub(head, 1, 1) == "<" or string.sub(head, 1, 14) == "404: Not Found" then
        err = "HttpGet returned error page for " .. url .. " (attempt " .. attempt .. "/" .. totalAttempts .. ")"
      else
        local c, cErr = loadstring(src, "@" .. safeRel)
        if c then
          chunk, err = c, nil
          if CAN_DISK_CACHE then
            local cPath = ensureCacheDirsFor(safeRel)
            if cPath then
              pcall(writefile, cPath, src)
            end
          end
          break
        else
          err = "Compile/truncated download for " .. url .. " (attempt " .. attempt .. "/" .. totalAttempts .. "): " .. tostring(cErr)
        end
      end
    else
      err = "HttpGet failed for " .. url .. " (attempt " .. attempt .. "/" .. totalAttempts .. "): " .. tostring(src)
    end
    if attempt < totalAttempts and type(task) == "table" and type(task.wait) == "function" then
      task.wait(delays[attempt] or 0.9)
    end
  end
  if chunk then
    prefetchedChunk[safeRel] = chunk
    bootStats.httpDownloads = bootStats.httpDownloads + 1
    bootStats.loaded = bootStats.loaded + 1
    updateBootSplash(bootStats.loaded, bootTotalCount)
    return chunk, nil
  end
  if totalAttempts >= 4 then
    prefetchedErr[safeRel] = err or ("HttpGet failed for " .. url)
  end
  return nil, err or ("HttpGet failed for " .. url)
end

local function startParallelPrefetch()
  if not (REMOTE_BASE and type(__ATLAS_LOADFILE) ~= "function" and type(loadstring) == "function") then
    return
  end
  -- Queue only modules that are not yet cached on disk
  local missingList = {}
  for _, rel in ipairs(PREFETCH_MODULES) do
    if not (CAN_DISK_CACHE and CACHE_ROOT and safeIsFile(CACHE_ROOT .. "/" .. rel)) then
      table.insert(missingList, rel)
    end
  end
  if #missingList == 0 then
    return
  end
  if not (type(task) == "table" and type(task.spawn) == "function") then
    return
  end
  local queueIdx = 0
  local workerCount = math.min(18, #missingList)
  local function worker()
    while not prefetchAborted do
      queueIdx = queueIdx + 1
      local rel = missingList[queueIdx]
      if not rel then
        return
      end
      if not prefetchedChunk[rel] and not prefetchedErr[rel] and not prefetchInFlight[rel] then
        prefetchInFlight[rel] = true
        -- Single fast attempt in background pool so one flaky file never blocks workers;
        -- loadModule() performs full 4-attempt retry with backoff if prefetch missed it.
        pcall(fetchRemoteChunk, rel, 1)
        prefetchInFlight[rel] = nil
      end
    end
  end
  for _ = 1, workerCount do
    if queueIdx >= #missingList then
      break
    end
    task.spawn(worker)
  end
end

local function pruneStaleDiskCaches()
  if not (CAN_DISK_CACHE and CACHE_KEY and type(listfiles) == "function" and type(delfolder) == "function") then
    return
  end
  if type(task) == "table" and type(task.spawn) == "function" then
    task.spawn(function()
      pcall(function()
        if type(isfolder) == "function" and not isfolder("atlas1/_cache") then return end
        local entries = listfiles("atlas1/_cache")
        if type(entries) ~= "table" then return end
        for _, entry in ipairs(entries) do
          local norm = (tostring(entry):gsub("\\", "/"):gsub("/+$", ""))
          local base = string.match(norm, "([^/]+)$")
          if base and base ~= CACHE_KEY and not string.find(norm, "..", 1, true) then
            pcall(delfolder, norm)
          end
        end
      end)
    end)
  end
end

local function loadModule(relPath)
  local safeRel = sanitizeRelPath(relPath)
  if not safeRel then
    error("[Atlas] Invalid module path: " .. tostring(relPath))
  end
  if moduleLoaded[safeRel] then
    return moduleCache[safeRel]
  end
  local fullPath = BASE_DIR .. "/" .. safeRel
  local chunk, err
  if type(__ATLAS_LOADFILE) == "function" then
    chunk, err = __ATLAS_LOADFILE(fullPath, safeRel)
  elseif REMOTE_BASE and type(loadstring) == "function" then
    if prefetchedChunk[safeRel] then
      chunk = prefetchedChunk[safeRel]
    elseif prefetchInFlight[safeRel] and type(task) == "table" and type(task.wait) == "function" then
      local deadline = ((type(os) == "table" and type(os.clock) == "function") and os.clock() or 0) + 30
      while prefetchInFlight[safeRel] and not prefetchedChunk[safeRel] and not prefetchedErr[safeRel] do
        task.wait()
        if type(os) == "table" and type(os.clock) == "function" and os.clock() > deadline then
          prefetchInFlight[safeRel] = nil
          break
        end
      end
      chunk = prefetchedChunk[safeRel]
      err = prefetchedErr[safeRel]
    end
    if not chunk then
      prefetchInFlight[safeRel] = true
      chunk, err = fetchRemoteChunk(safeRel)
      prefetchInFlight[safeRel] = nil
    end
  elseif type(readfile) == "function" and type(loadstring) == "function" then
    local okRead, src = pcall(readfile, fullPath)
    if okRead and type(src) == "string" and #src > 0 then
      chunk, err = loadstring(src, "@" .. safeRel)
    else
      err = "readfile failed for " .. fullPath .. ": " .. tostring(src)
    end
  elseif type(loadfile) == "function" then
    local okLoad, c, cErr = pcall(loadfile, fullPath)
    if okLoad then
      chunk, err = c, cErr
    else
      err = "loadfile threw for " .. fullPath .. ": " .. tostring(c)
    end
  else
    error("[Atlas] No loadfile/readfile/HttpGet available to load " .. fullPath)
  end
  if not chunk then
    error("[Atlas] Failed to load module '" .. fullPath .. "': " .. tostring(err))
  end
  local res = chunk()
  moduleCache[safeRel] = res
  moduleLoaded[safeRel] = true
  return res
end

local _nowLoad = (type(os) == "table" and type(os.clock) == "function") and os.clock() or 0
if type(_G.__ATLAS_LOADING) == "number" then
  local _elapsedLoad = _nowLoad - _G.__ATLAS_LOADING
  if _elapsedLoad >= 0 and _elapsedLoad < 45 then
    if type(warn) == "function" then
      warn("[Atlas] Loader already in progress; skipping duplicate execution")
    end
    return _G.__ATLAS
  end
end
_G.__ATLAS_LOADING = _nowLoad

local function bootAtlas()
  cacheInitScriptAsync()
  local bootT0 = (type(os) == "table" and type(os.clock) == "function") and os.clock() or 0
  if REMOTE_BASE and type(__ATLAS_LOADFILE) ~= "function" then
    createBootSplash()
    startParallelPrefetch()
  end

  local RuntimeMod = loadModule("core/runtime.lua")
  local Atlas = RuntimeMod.createContext()
  Atlas.BaseDir = BASE_DIR
  Atlas.RemoteBase = REMOTE_BASE
  Atlas.CacheRoot = CACHE_ROOT
  Atlas.LoadModule = loadModule
  Atlas.BootMetrics = bootStats
  Atlas.BUILD_TAG = BUILD_TAG
  _G.__ATLAS = Atlas

  local function runUiTab(relPath)
    local okM, mod = pcall(loadModule, relPath)
    if not okM or type(mod) ~= "function" then
      if type(warn) == "function" then
        warn("[Atlas] Failed to load UI tab " .. tostring(relPath) .. ": " .. tostring(mod))
      end
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
        pcall(Atlas.UI.Console.error, "[UI]", "Failed to load " .. tostring(relPath) .. ": " .. tostring(mod))
      end
      return false
    end
    local okRun, runErr = pcall(mod, Atlas)
    if not okRun then
      if type(warn) == "function" then
        warn("[Atlas] UI tab error in " .. tostring(relPath) .. ": " .. tostring(runErr))
      end
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
        pcall(Atlas.UI.Console.error, "[UI]", tostring(relPath) .. ": " .. tostring(runErr))
      end
      if Atlas.Telemetry and type(Atlas.Telemetry.RecordEvent) == "function" then
        pcall(Atlas.Telemetry.RecordEvent, "ui_tab_error", { tab = tostring(relPath), err = tostring(runErr) })
      end
      return false
    end
    return true
  end

  -- Execute all Atlas BSS modules in exact original initialization order
  local mod_core_services = loadModule("core/services.lua")
  do
    local _res = table.pack(mod_core_services(Atlas))
    if _res[1] == "__ATLAS_STOP__" then
      prefetchAborted = true
      destroyBootSplash()
      return table.unpack(_res, 2, _res.n)
    end
  end
  local mod_core_bss_modules = loadModule("core/bss_modules.lua")
  mod_core_bss_modules(Atlas)
  local mod_core_config = loadModule("core/config.lua")
  mod_core_config(Atlas)
  local mod_core_telemetry = loadModule("core/telemetry.lua")
  mod_core_telemetry(Atlas)
  local mod_core_movement = loadModule("core/movement.lua")
  mod_core_movement(Atlas)
  local mod_data_nav_graph = loadModule("data/nav_graph.lua")
  if _G.__ATLAS_AUTOHOP_TWEEN_BOOT == true then
    _G.__ATLAS_AUTOHOP_TWEEN_BOOT = nil
    Atlas.State._forceTweenOnce = true
    local okNav, errNav = pcall(mod_data_nav_graph, Atlas)
    Atlas.State._forceTweenOnce = nil
    if not okNav then error(errNav, 0) end
  else
    mod_data_nav_graph(Atlas)
  end
  local mod_data_prog_profiles = loadModule("data/prog_profiles.lua")
  mod_data_prog_profiles(Atlas)
  local mod_features_world_trackers = loadModule("features/world_trackers.lua")
  mod_features_world_trackers(Atlas)
  local mod_features_quests = loadModule("features/quests.lua")
  mod_features_quests.initCore(Atlas)
  local mod_features_quest_director = loadModule("features/quest_director.lua")
  mod_features_quest_director(Atlas)
  local mod_features_autofarm = loadModule("features/autofarm.lua")
  mod_features_autofarm.initBuffs(Atlas)
  local mod_features_planters = loadModule("features/planters.lua")
  mod_features_planters.initData(Atlas)
  local mod_features_webhooks = loadModule("features/webhooks.lua")
  mod_features_webhooks(Atlas)
  mod_features_autofarm.initRunner(Atlas)
  local mod_features_rbc = loadModule("features/rbc.lua")
  mod_features_rbc.initCore(Atlas)
  local mod_features_hive_amulets = loadModule("features/hive_amulets.lua")
  mod_features_hive_amulets(Atlas)
  local mod_features_combat = loadModule("features/combat.lua")
  mod_features_combat.registerBosses(Atlas)
  local mod_features_toys = loadModule("features/toys.lua")
  mod_features_toys.registerRare(Atlas)
  mod_features_combat.registerMondoAndVicious(Atlas)
  mod_features_autofarm.registerSproutsAndPuffs(Atlas)
  mod_features_toys.registerBoosters(Atlas)
  mod_features_combat.registerMobs(Atlas)
  mod_features_planters.registerTasks(Atlas)
  mod_features_quests.registerClaimQuests(Atlas)
  local mod_features_misc = loadModule("features/misc.lua")
  mod_features_misc.registerProgression(Atlas)
  mod_features_quests.registerQuestPriority(Atlas)
  mod_features_combat.registerAntChallenge(Atlas)
  mod_features_toys.registerToysAndShrine(Atlas)
  mod_features_rbc.registerStart(Atlas)
  mod_features_autofarm.registerFieldModes(Atlas)
  mod_features_combat.registerStumpSnail(Atlas)
  mod_features_quests.registerQuestFarming(Atlas)
  mod_features_misc.registerBadges(Atlas)
  local mod_features_autoprog = loadModule("features/autoprog.lua")
  mod_features_autoprog(Atlas)
  local mod_features_autofarm_tasks = loadModule("features/autofarm_tasks.lua")
  mod_features_autofarm_tasks(Atlas)
  local mod_features_autohop = loadModule("features/autohop.lua")
  mod_features_autohop(Atlas)
  local mod_features_tg_remote = loadModule("features/tg_remote.lua")
  mod_features_tg_remote(Atlas)
  updateBootSplash(bootTotalCount - 1, bootTotalCount, "Building Atlas Deck...")
  local mod_ui_theme = loadModule("ui/theme.lua")
  mod_ui_theme(Atlas)
  local mod_ui_console = loadModule("ui/console.lua")
  mod_ui_console(Atlas)
  local mod_ui_library = loadModule("ui/library.lua")
  mod_ui_library(Atlas)
  local mod_ui_modals = loadModule("ui/modals.lua")
  mod_ui_modals(Atlas)
  runUiTab("ui/tabs/home.lua")
  runUiTab("ui/tabs/progression.lua")
  runUiTab("ui/tabs/farming.lua")
  runUiTab("ui/tabs/combat.lua")
  runUiTab("ui/tabs/quests.lua")
  runUiTab("ui/tabs/planters.lua")
  runUiTab("ui/tabs/toys.lua")
  runUiTab("ui/tabs/rbc.lua")
  runUiTab("ui/tabs/webhook.lua")
  runUiTab("ui/tabs/config.lua")
  runUiTab("ui/tabs/debug.lua")
  local mod_startup = loadModule("startup.lua")
  do
    local _res = table.pack(mod_startup(Atlas))
    destroyBootSplash()
    if Atlas.UI and Atlas.UI.MainFrame then
      pcall(function() Atlas.UI.MainFrame.Visible = true end)
    end
    local bootElapsed = ((type(os) == "table" and type(os.clock) == "function") and os.clock() or bootT0) - bootT0
    bootStats.elapsedMs = math.floor(math.max(0, bootElapsed) * 1000)
    if REMOTE_BASE and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
      pcall(Atlas.UI.Console.log, string.format("[Boot] Ready in %.2fs (cache=%d, net=%d)", bootElapsed, bootStats.cacheHits, bootStats.httpDownloads))
    end
    pruneStaleDiskCaches()
    if _res[1] == "__ATLAS_STOP__" then if _res.n > 1 then return table.unpack(_res, 2, _res.n) end return Atlas end
  end

  destroyBootSplash()
  if Atlas.UI and Atlas.UI.MainFrame then
    pcall(function() Atlas.UI.MainFrame.Visible = true end)
  end
  pruneStaleDiskCaches()
  return Atlas
end

local _okTurbo, _turboHandled = pcall(tryTurboAutoHop)
if _okTurbo and _turboHandled == true then
  _G.__ATLAS_LOADING = nil
  return nil
end

local _bootPacked = table.pack(pcall(bootAtlas))
destroyBootSplash()
_G.__ATLAS_LOADING = nil
if not _bootPacked[1] then
  prefetchAborted = true
  if _G.__ATLAS and _G.__ATLAS.UI and _G.__ATLAS.UI.MainFrame then
    pcall(function() _G.__ATLAS.UI.MainFrame.Visible = true end)
  end
  error(_bootPacked[2], 0)
end
return table.unpack(_bootPacked, 2, _bootPacked.n)
