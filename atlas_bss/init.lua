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
local BUILD_TAG = "20261218-audit53-glass"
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

-- Lightweight Liquid Glass / Frosted Slate loading pill (shows instant progress on cold/warm boot)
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
    pill.BackgroundColor3 = Color3.fromRGB(13, 19, 31)
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, bootTopY)
    pill.Size = UDim2.fromOffset(304, 52)
    pill.Parent = sg

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 14)
    c.Parent = pill

    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(255, 255, 255)
    st.Thickness = 1
    st.Transparency = 0.22
    pcall(function() st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    st.Parent = pill
    pcall(function()
      local sgGrad = Instance.new("UIGradient")
      sgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 198, 245)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(99, 102, 241)),
      })
      sgGrad.Rotation = 135
      sgGrad.Parent = st
    end)

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    pcall(function() title.Font = Enum.Font.BuilderSansBold end)
    pcall(function()
      if type(Font) == "table" or type(Font) == "userdata" then
        title.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
      end
    end)
    title.Text = "Atlas Glass v4"
    title.TextColor3 = Color3.fromRGB(248, 250, 252)
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Position = UDim2.fromOffset(14, 9)
    title.Size = UDim2.fromOffset(168, 20)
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
    cnt.TextColor3 = Color3.fromRGB(125, 211, 252)
    cnt.TextSize = 11
    cnt.TextXAlignment = Enum.TextXAlignment.Right
    cnt.TextTruncate = Enum.TextTruncate.AtEnd
    cnt.Position = UDim2.new(1, -118, 0, 9)
    cnt.Size = UDim2.fromOffset(104, 20)
    cnt.Parent = pill

    local track = Instance.new("Frame")
    track.BackgroundColor3 = Color3.fromRGB(10, 15, 25)
    track.BackgroundTransparency = 0.15
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Position = UDim2.fromOffset(14, 36)
    track.Size = UDim2.new(1, -28, 0, 6)
    track.Parent = pill
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 999)
    tc.Parent = track

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0.05, 0, 1, 0)
    fill.Parent = track
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 999)
    fc.Parent = fill
    pcall(function()
      local fg = Instance.new("UIGradient")
      fg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(99, 102, 241)),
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
  local workerCount = math.min(10, #missingList)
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
        task.wait(0.02)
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
  local bootT0 = (type(os) == "table" and type(os.clock) == "function") and os.clock() or 0
  if REMOTE_BASE and type(__ATLAS_LOADFILE) ~= "function" then
    createBootSplash()
    startParallelPrefetch()
  end

  local RuntimeMod = loadModule("core/runtime.lua")
  local Atlas = RuntimeMod.createContext()
  Atlas.BaseDir = BASE_DIR
  Atlas.RemoteBase = REMOTE_BASE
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
  mod_data_nav_graph(Atlas)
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
  updateBootSplash(bootTotalCount - 1, bootTotalCount, "Building Glass UI...")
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
