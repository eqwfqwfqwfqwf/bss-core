-- ============================================================================
-- Atlas BSS - Modular Entry Loader (init.lua)
-- Run in Roblox executor:
--   assert(loadfile("bss/atlas_bss/init.lua"))()
-- Or pass a custom base directory:
--   assert(loadfile("path/to/atlas_bss/init.lua"))("path/to/atlas_bss")
-- ============================================================================

local CUSTOM_BASE = ...

local function isHttpUrl(s)
  return type(s) == "string" and (string.sub(s, 1, 7) == "http://" or string.sub(s, 1, 8) == "https://")
end

local function detectBaseDir()
  if type(CUSTOM_BASE) == "string" and #CUSTOM_BASE > 0 and not isHttpUrl(CUSTOM_BASE) then
    return (CUSTOM_BASE:gsub("/+$", ""))
  end
  if type(__ATLAS_BASE_DIR) == "string" and #__ATLAS_BASE_DIR > 0 and not isHttpUrl(__ATLAS_BASE_DIR) then
    return (__ATLAS_BASE_DIR:gsub("/+$", ""))
  end
  if type(isfile) == "function" then
    local candidates = {
      "bss/atlas_bss",
      "atlas_bss",
      "workspace/bss/atlas_bss",
      "workspace/atlas_bss",
    }
    for _, dir in ipairs(candidates) do
      if isfile(dir .. "/core/runtime.lua") then
        return dir
      end
    end
  end
  return "bss/atlas_bss"
end

local DEFAULT_REMOTE_BASE = "https://raw.githubusercontent.com/eqwfqwfqwfqwf/bss-core/main/atlas_bss"
local BASE_DIR = detectBaseDir()
local REMOTE_BASE = nil
if isHttpUrl(CUSTOM_BASE) then
  REMOTE_BASE = CUSTOM_BASE:gsub("/+$", "")
elseif not (type(__ATLAS_LOADFILE) == "function" or (type(isfile) == "function" and isfile(BASE_DIR .. "/core/runtime.lua"))) then
  if isHttpUrl(_G.__ATLAS_REMOTE_BASE) then
    REMOTE_BASE = _G.__ATLAS_REMOTE_BASE:gsub("/+$", "")
  elseif isHttpUrl(DEFAULT_REMOTE_BASE) then
    REMOTE_BASE = DEFAULT_REMOTE_BASE:gsub("/+$", "")
  end
end
local moduleCache = {}

local function loadModule(relPath)
  if moduleCache[relPath] ~= nil then
    return moduleCache[relPath]
  end
  local fullPath = BASE_DIR .. "/" .. relPath
  local chunk, err
  if type(__ATLAS_LOADFILE) == "function" then
    chunk, err = __ATLAS_LOADFILE(fullPath, relPath)
  elseif REMOTE_BASE and type(loadstring) == "function" then
    local url = REMOTE_BASE .. "/" .. relPath
    local okGet, src = pcall(function() return game:HttpGet(url) end)
    if okGet and type(src) == "string" and #src > 0 then
      chunk, err = loadstring(src, "@" .. relPath)
    else
      err = "HttpGet failed for " .. url .. ": " .. tostring(src)
    end
  elseif type(readfile) == "function" and type(loadstring) == "function" then
    local src = readfile(fullPath)
    chunk, err = loadstring(src, "@" .. relPath)
  elseif type(loadfile) == "function" then
    chunk, err = loadfile(fullPath)
  else
    error("[Atlas] No loadfile/readfile/HttpGet available to load " .. fullPath)
  end
  if not chunk then
    error("[Atlas] Failed to load module '" .. fullPath .. "': " .. tostring(err))
  end
  local res = chunk()
  moduleCache[relPath] = res
  return res
end

local RuntimeMod = loadModule("core/runtime.lua")
local Atlas = RuntimeMod.createContext()
Atlas.BaseDir = BASE_DIR
Atlas.RemoteBase = REMOTE_BASE
Atlas.LoadModule = loadModule
_G.__ATLAS = Atlas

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
mod_features_toys.registerBoosters(Atlas)
mod_features_combat.registerMondoAndVicious(Atlas)
mod_features_autofarm.registerSproutsAndPuffs(Atlas)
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
local mod_ui_tabs_home = loadModule("ui/tabs/home.lua")
mod_ui_tabs_home(Atlas)
local mod_ui_tabs_progression = loadModule("ui/tabs/progression.lua")
mod_ui_tabs_progression(Atlas)
local mod_ui_tabs_farming = loadModule("ui/tabs/farming.lua")
mod_ui_tabs_farming(Atlas)
local mod_ui_tabs_combat = loadModule("ui/tabs/combat.lua")
mod_ui_tabs_combat(Atlas)
local mod_ui_tabs_quests = loadModule("ui/tabs/quests.lua")
mod_ui_tabs_quests(Atlas)
local mod_ui_tabs_planters = loadModule("ui/tabs/planters.lua")
mod_ui_tabs_planters(Atlas)
local mod_ui_tabs_toys = loadModule("ui/tabs/toys.lua")
mod_ui_tabs_toys(Atlas)
local mod_ui_tabs_rbc = loadModule("ui/tabs/rbc.lua")
mod_ui_tabs_rbc(Atlas)
local mod_ui_tabs_webhook = loadModule("ui/tabs/webhook.lua")
mod_ui_tabs_webhook(Atlas)
local mod_ui_tabs_config = loadModule("ui/tabs/config.lua")
mod_ui_tabs_config(Atlas)
local mod_ui_tabs_debug = loadModule("ui/tabs/debug.lua")
mod_ui_tabs_debug(Atlas)
local mod_startup = loadModule("startup.lua")
do
  local _res = table.pack(mod_startup(Atlas))
  if _res[1] == "__ATLAS_STOP__" then if _res.n > 1 then return table.unpack(_res, 2, _res.n) end return Atlas end
end

return Atlas
