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
local moduleCache = {}
local moduleLoaded = {}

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
    local url = REMOTE_BASE .. "/" .. safeRel
    local delays = { 0.35, 0.8, 1.5 }
    for attempt = 1, 4 do
      local okGet, src = pcall(function() return game:HttpGet(url) end)
      if okGet and type(src) == "string" and #src > 0 then
        local trimmed = string.match(src, "^%s*(.-)%s*$") or src
        if string.sub(trimmed, 1, 1) == "<" or string.sub(trimmed, 1, 14) == "404: Not Found" then
          err = "HttpGet returned error page for " .. url .. " (attempt " .. attempt .. "/4)"
        else
          local c, cErr = loadstring(src, "@" .. safeRel)
          if c then
            chunk, err = c, nil
            break
          else
            err = "Compile/truncated download for " .. url .. " (attempt " .. attempt .. "/4): " .. tostring(cErr)
          end
        end
      else
        err = "HttpGet failed for " .. url .. " (attempt " .. attempt .. "/4): " .. tostring(src)
      end
      if attempt < 4 and type(task) == "table" and type(task.wait) == "function" then
        task.wait(delays[attempt] or 1)
      end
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
  local RuntimeMod = loadModule("core/runtime.lua")
  local Atlas = RuntimeMod.createContext()
  Atlas.BaseDir = BASE_DIR
  Atlas.RemoteBase = REMOTE_BASE
  Atlas.LoadModule = loadModule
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
    if _res[1] == "__ATLAS_STOP__" then return table.unpack(_res, 2, _res.n) end
  end
  local mod_core_bss_modules = loadModule("core/bss_modules.lua")
  mod_core_bss_modules(Atlas)
  local mod_core_config = loadModule("core/config.lua")
  mod_core_config(Atlas)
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
    if Atlas.UI and Atlas.UI.MainFrame then
      pcall(function() Atlas.UI.MainFrame.Visible = true end)
    end
    if _res[1] == "__ATLAS_STOP__" then if _res.n > 1 then return table.unpack(_res, 2, _res.n) end return Atlas end
  end

  if Atlas.UI and Atlas.UI.MainFrame then
    pcall(function() Atlas.UI.MainFrame.Visible = true end)
  end
  return Atlas
end

local _bootPacked = table.pack(pcall(bootAtlas))
_G.__ATLAS_LOADING = nil
if not _bootPacked[1] then
  if _G.__ATLAS and _G.__ATLAS.UI and _G.__ATLAS.UI.MainFrame then
    pcall(function() _G.__ATLAS.UI.MainFrame.Visible = true end)
  end
  error(_bootPacked[2], 0)
end
return table.unpack(_bootPacked, 2, _bootPacked.n)
