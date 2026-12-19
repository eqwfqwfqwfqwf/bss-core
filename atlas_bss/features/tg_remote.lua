-- ============================================================================
-- Atlas BSS :: features/tg_remote.lua
-- Cloud Telegram Remote Control Sync & Command Executor
-- Polls Cloudflare HopRoom (/v1/ctrl/sync) every 2.5s (0.6s burst after command),
-- publishes live telemetry + whitelisted config snapshot (zero secrets), and
-- executes all remote setting toggles, role switches, AutoHop actions, and
-- isolated per-account config preset operations directly on live Atlas UI/Config.
-- ============================================================================

return function(Atlas)
  local RELAY_URL = "https://atlas-bss-logs.atlas-bss-eqwf.workers.dev"
  local RELAY_HEADER_KEY = "x-atlas-hop"
  local RELAY_HEADER_VAL = "atlas-hop-v1"
  local CTRL_ROOM = "atlas1"
  local SYNC_INTERVAL_SEC = 2.5
  local BURST_INTERVAL_SEC = 0.6
  local CFG_FULL_INTERVAL_SEC = 30

  local RESERVED_PRESETS = {
    default = true,
    autoprog = true,
    manual_backup = true,
    session = true,
  }

  local running = false
  local burstUntil = 0
  local lastCfgHash = ""
  local lastCfgSentAt = 0
  local ownerBound = false
  local lastSyncOk = nil
  local lastSyncAt = 0

  local function consoleLog(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.log) == "function" then
      pcall(Atlas.UI.Console.log, ...)
    end
  end

  local function jsonEncodeSafe(tbl)
    local http = Atlas.Services and Atlas.Services.HttpService
    if not (http and type(http.JSONEncode) == "function") then return nil end
    local ok, res = pcall(http.JSONEncode, http, tbl)
    return (ok and type(res) == "string") and res or nil
  end

  local function jsonDecodeSafe(raw)
    if type(raw) ~= "string" or #raw == 0 then return nil end
    local http = Atlas.Services and Atlas.Services.HttpService
    if not (http and type(http.JSONDecode) == "function") then return nil end
    local ok, res = pcall(http.JSONDecode, http, raw)
    return (ok and type(res) == "table") and res or nil
  end

  local function safeIsFile(path)
    if type(isfile) ~= "function" then return false end
    local ok, res = pcall(isfile, path)
    return ok and res == true
  end

  local function safeReadFile(path)
    if type(readfile) ~= "function" then return nil end
    local ok, raw = pcall(readfile, path)
    return (ok and type(raw) == "string") and raw or nil
  end

  local function safeWriteFile(path, content)
    if type(writefile) ~= "function" then return false end
    if type(isfolder) == "function" and type(makefolder) == "function" then
      local okF, ex = pcall(isfolder, "atlas1")
      if okF and not ex then pcall(makefolder, "atlas1") end
    end
    return pcall(writefile, path, content) == true
  end

  local function sanitizePresetName(raw)
    if type(raw) ~= "string" then return nil end
    local s = string.match(raw, "^%s*(.-)%s*$")
    if not s or #s == 0 or #s > 40 then return nil end
    if Atlas.Utils and type(Atlas.Utils.SanitizeConfigName) == "function" then
      local clean = Atlas.Utils.SanitizeConfigName(s, false)
      if not clean then return nil end
      s = clean
    else
      if string.find(s, "..", 1, true) or string.find(s, "[/\\:%*%?\"<>|%c]") then
        return nil
      end
    end
    local lo = string.lower(s)
    if RESERVED_PRESETS[lo] or string.sub(lo, 1, 8) == "autohop_" then
      return nil
    end
    return s
  end

  local function getSafePlayerName()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp and Atlas.Services and Atlas.Services.Players then
      lp = Atlas.Services.Players.LocalPlayer
    end
    local raw = lp and tostring(lp.Name or "") or ""
    local clean = (raw:gsub("[^%w_]", ""))
    if #clean > 24 then clean = string.sub(clean, 1, 24) end
    return (#clean > 0) and clean or nil
  end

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
    return math.max(0, math.floor(b))
  end

  local function getHoneyAndBagPct()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp and Atlas.Services and Atlas.Services.Players then
      lp = Atlas.Services.Players.LocalPlayer
    end
    local cs = lp and lp:FindFirstChild("CoreStats")
    local hObj = cs and cs:FindFirstChild("Honey")
    local pObj = cs and cs:FindFirstChild("Pollen")
    local cObj = cs and cs:FindFirstChild("Capacity")
    local honey = (hObj and type(hObj.Value) == "number" and hObj.Value == hObj.Value) and hObj.Value or 0
    local pol = (pObj and type(pObj.Value) == "number" and pObj.Value == pObj.Value) and pObj.Value or 0
    local cap = (cObj and type(cObj.Value) == "number" and cObj.Value == cObj.Value) and cObj.Value or 0
    local pct = (cap > 0) and math.clamp((pol / cap) * 100, 0, 100) or 0
    return honey, pct
  end

  local function listPresets()
    local list = {}
    local seen = {}
    if type(listfiles) == "function" then
      local okL, entries = pcall(function()
        if type(isfolder) == "function" and not isfolder("atlas1") then return {} end
        return listfiles("atlas1")
      end)
      if okL and type(entries) == "table" then
        for _, rawEntry in ipairs(entries) do
          local norm = (tostring(rawEntry):gsub("\\", "/"))
          if not string.find(norm, "..", 1, true) then
            local fname = string.match(norm, "([^/]+)$") or norm
            if string.sub(fname, -5) == ".json" then
              local base = string.sub(fname, 1, -6)
              local clean = sanitizePresetName(base)
              if clean and not seen[clean] then
                seen[clean] = true
                list[#list + 1] = clean
              end
            end
          end
        end
      end
    end
    local cur = sanitizePresetName(Atlas.State and Atlas.State.ConfigName or "Preset 1") or "Preset 1"
    if not seen[cur] then
      list[#list + 1] = cur
    end
    table.sort(list, function(a, b)
      if a == cur then return true end
      if b == cur then return false end
      return a < b
    end)
    if #list > 20 then
      local trimmed = {}
      for i = 1, 20 do trimmed[i] = list[i] end
      return trimmed
    end
    return list
  end

  -- Strict whitelisted snapshot of remote-controllable settings (ZERO secrets/webhooks!)
  local function pickKeys(src, keys)
    local out = {}
    if type(src) ~= "table" then return out end
    for i = 1, #keys do
      local k = keys[i]
      local v = src[k]
      if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
        out[k] = v
      end
    end
    return out
  end

  local function buildCfgSnapshot()
    local cfg = Atlas.Config or {}
    local aqSnap = pickKeys(cfg.autoquest, {
      "enabled", "pollen", "goo", "mobs", "ants", "puffshrooms", "toys", "planters",
      "memorymatch", "sharebeans", "windshrine", "craft", "levelbees",
      "blackbear", "brownbear", "motherbear", "pandabear", "sciencebear", "polarbear",
      "buckobee", "rileybee", "honeybee", "dapperbear", "spiritbear", "onett",
    })
    local rawClaim = cfg.autoquest and cfg.autoquest.claim
    aqSnap.claim = (type(rawClaim) == "table" and next(rawClaim) ~= nil) or (rawClaim == true)

    return {
      autohop = pickKeys(cfg.autohop, {
        "enabled", "mode", "min_rarity", "turbo", "auto_scout_others",
        "auto_convert", "hop_delay", "tg_enabled", "tg_interval",
      }),
      autofarm = pickKeys(cfg.autofarm, {
        "enabled", "field1", "field2", "field3", "autodig", "sprinklers",
        "ignorehoney", "bubbles", "flames", "marks", "precise", "coconuts",
        "balloons", "clouds", "blooms", "petals", "leaves", "sparklesany",
        "guiding", "badges",
      }),
      convert = pickKeys(cfg.convert, {
        "honey", "honeyat", "balloon", "balloonat", "honeymask", "defaultmask",
        "instant", "convertfield", "resetconvert", "enzymes",
      }),
      combat = pickKeys(cfg.combat, {
        "avoidmobs", "vicious", "windy", "mondo", "lootmondo", "crab", "crabmethod",
        "tunnelbear", "kingbeetle", "snail", "ant", "stingers", "babylove",
        "ladybug", "beetle", "spider", "mantis", "scorpion", "werewolf", "aphid",
      }),
      autoquest = aqSnap,
      autoprog = pickKeys(cfg.autoprog, {
        "enabled", "hive_color", "target_bees", "after_goal", "farm_crab",
        "farm_snail", "buy_ticket_shop_items", "auto_amulets", "craft_gear_mats",
        "auto_beequips",
      }),
      planters = pickKeys(cfg.planters, { "enabled", "method" }),
      toys = pickKeys(cfg.toys, {
        "enabled", "wealthclock", "honeystorm", "meteor", "sproutsummoner", "stacker",
      }),
      boosters = pickKeys(cfg.boosters, { "enabled" }),
      sprouts = pickKeys(cfg.sprouts, { "enabled" }),
      puffshrooms = pickKeys(cfg.puffshrooms, { "enabled" }),
      rbc = pickKeys(cfg.rbc, { "enabled" }),
      dispensers = pickKeys(cfg.dispensers, {
        "glue", "royaljelly", "coconut", "blueberry", "strawberry",
      }),
      memorymatch = pickKeys(cfg.memorymatch, { "basic", "mega", "extreme" }),
      vars = pickKeys(cfg.vars, {
        "movement", "wsenabled", "walkspeed", "tweenspeed", "antiglide",
        "cannon", "jumpshortcuts",
      }),
      misc = pickKeys(cfg.misc, { "autorejoin" }),
      antilag = pickKeys(cfg.antilag, { "particles", "flowers", "decorations", "norender" }),
    }
  end

  local function getLivePhase()
    if Atlas.State and Atlas.State.IsRunning == false then
      return "Paused"
    end
    local cfg = Atlas.Config or {}
    if cfg.autohop and cfg.autohop.enabled == true and Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.GetStatus then
      local okS, st = pcall(Atlas.Features.AutoHop.GetStatus)
      if okS and type(st) == "table" and type(st.phase) == "string" and #st.phase > 0 then
        return st.phase
      end
    end
    if cfg.autoprog and cfg.autoprog.enabled == true then
      local progTxt = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.progression
        and Atlas.UI.Elements.progression.stage and Atlas.UI.Elements.progression.stage.Text
      if type(progTxt) == "string" and #progTxt > 0 then
        return progTxt
      end
      return "AutoProg Active"
    end
    if cfg.autofarm and cfg.autofarm.enabled == true then
      local cf = (Atlas.State and Atlas.State.CurrentField) or cfg.autofarm.field1 or "Field"
      return "Farming " .. tostring(cf)
    end
    return "Idle"
  end

  -- --------------------------------------------------------------------------
  -- Preset Isolation & Profile Operations (mirrors ui/tabs/config.lua safely)
  -- --------------------------------------------------------------------------
  local function refreshPresetDropdown(newName)
    local els = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.config
    local ctrls = Atlas.UI and Atlas.UI.Controls
    if not (els and els.config and els.settingsfolder and ctrls) then return end
    if newName and type(ctrls.AddDropdownItem) == "function" then
      pcall(ctrls.AddDropdownItem, els.config, els.settingsfolder, newName)
    end
    if type(ctrls.SetDropdown) == "function" then
      pcall(ctrls.SetDropdown, els.config, Atlas.State.ConfigName)
    end
  end

  local function isolatePresetForThisAccount()
    local safePlr = getSafePlayerName()
    local targetName = safePlr and sanitizePresetName("Acc_" .. safePlr) or sanitizePresetName("Acc_" .. tostring(getUserIdStr() or "1"))
    if not targetName then return false end
    local curName = tostring((Atlas.State and Atlas.State.ConfigName) or "Preset 1")
    if curName == targetName then
      if Atlas.Utils and Atlas.Utils.SaveConfig then pcall(Atlas.Utils.SaveConfig) end
      return true
    end
    Atlas.State.ConfigName = targetName
    local enc = jsonEncodeSafe(Atlas.Config)
    if enc then
      safeWriteFile("atlas1/" .. targetName .. ".json", enc)
    end
    if safePlr then
      safeWriteFile("atlas1-" .. safePlr .. ".json", targetName .. ".json")
    end
    refreshPresetDropdown(targetName)
    consoleLog("[TgRemote] Isolated per-account preset ->", targetName)
    return true
  end

  local function loadPresetByName(rawName)
    local selName = sanitizePresetName(rawName)
    if not selName then return false end
    local targetPath = "atlas1/" .. selName .. ".json"
    if not safeIsFile(targetPath) then return false end
    if Atlas.State.ConfigName == selName then return true end

    local defRaw = safeReadFile("atlas1/default.json")
    local defTbl = defRaw and jsonDecodeSafe(defRaw) or nil
    local cfgRaw = safeReadFile(targetPath)
    local cfgTbl = cfgRaw and jsonDecodeSafe(cfgRaw) or nil
    if type(cfgTbl) ~= "table" then return false end

    if Atlas.State.AutoProgLocked or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
      if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.Disable then
        pcall(Atlas.Features.AutoProg.Disable, true)
      end
      Atlas.State.AutoProgLocked = false
      if Atlas.Config.autoprog then Atlas.Config.autoprog.enabled = false end
    end
    if type(defTbl) == "table" and Atlas.Utils and Atlas.Utils.MergeConfig then
      Atlas.Utils.MergeConfig(defTbl)
    end
    if Atlas.Utils and Atlas.Utils.MergeConfig then
      Atlas.Utils.MergeConfig(cfgTbl)
    end
    Atlas.State.ConfigName = selName
    local safePlr = getSafePlayerName()
    if safePlr then
      safeWriteFile("atlas1-" .. safePlr .. ".json", selName .. ".json")
    end
    if type(Atlas.ConfigApply) == "function" then
      pcall(Atlas.ConfigApply, Atlas.UI and Atlas.UI.Elements)
    end
    consoleLog("[TgRemote] Loaded preset ->", selName)
    return true
  end

  local function createNewPreset()
    local idx = 1
    while safeIsFile("atlas1/Preset " .. idx .. ".json") and idx < 9999 do
      idx = idx + 1
    end
    local newName = "Preset " .. tostring(idx)
    local enc = jsonEncodeSafe(Atlas.Config)
    if not enc then return false end
    if not safeWriteFile("atlas1/" .. newName .. ".json", enc) then return false end
    Atlas.State.ConfigName = newName
    local safePlr = getSafePlayerName()
    if safePlr then
      safeWriteFile("atlas1-" .. safePlr .. ".json", newName .. ".json")
    end
    refreshPresetDropdown(newName)
    consoleLog("[TgRemote] Created & activated preset ->", newName)
    return true
  end

  -- --------------------------------------------------------------------------
  -- Apply Single Config Setting with Exact UI Control Dispatch
  -- --------------------------------------------------------------------------
  local AUTOHOP_UI_MAP = {
    enabled = "autohop_enabled",
    mode = "autohop_mode",
    min_rarity = "autohop_min_rarity",
    turbo = "autohop_turbo",
    auto_scout_others = "autohop_auto_scout",
    auto_convert = "autohop_convert",
    hop_delay = "autohop_delay",
    tg_enabled = "autohop_tg_enabled",
    tg_interval = "autohop_tg_interval",
  }

  local SLIDER_KEYS = {
    ["autohop.hop_delay"] = true,
    ["convert.honeyat"] = true,
    ["convert.balloonat"] = true,
    ["autoprog.target_bees"] = true,
    ["vars.walkspeed"] = true,
    ["vars.tweenspeed"] = true,
  }

  local DROPDOWN_KEYS = {
    ["autohop.mode"] = true,
    ["autohop.min_rarity"] = true,
    ["autohop.tg_interval"] = true,
    ["autofarm.field1"] = true,
    ["autofarm.field2"] = true,
    ["autofarm.field3"] = true,
    ["convert.defaultmask"] = true,
    ["combat.crabmethod"] = true,
    ["autoprog.hive_color"] = true,
    ["autoprog.after_goal"] = true,
    ["planters.method"] = true,
    ["vars.movement"] = true,
  }

  local CLAIM_BEARS = {
    "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear", "Honey Bee",
    "Mother Bear", "Onett", "Panda Bear", "Polar Bear", "Riley Bee",
    "Science Bear", "Spirit Bear",
  }

  local function resolveUiElement(sec, key)
    local els = Atlas.UI and Atlas.UI.Elements
    if type(els) ~= "table" then return nil end
    if sec == "autofarm" then
      if key == "enabled" then return els.farming and els.farming.autofarm end
      return els.farming and els.farming[key]
    elseif sec == "autohop" then
      local uiKey = AUTOHOP_UI_MAP[key]
      return uiKey and els.farming and els.farming[uiKey] or nil
    elseif sec == "convert" then
      return els.farming and els.farming[key]
    elseif sec == "sprouts" and key == "enabled" then
      return els.farming and els.farming.sprouts
    elseif sec == "puffshrooms" and key == "enabled" then
      return els.farming and els.farming.puffshrooms
    elseif sec == "combat" then
      return els.combat and els.combat[key]
    elseif sec == "autoquest" then
      return els.quests and els.quests[key]
    elseif sec == "autoprog" then
      return els.progression and els.progression[key]
    elseif sec == "planters" then
      return els.planters and els.planters[key]
    elseif sec == "toys" then
      return els.toys and els.toys[key]
    elseif sec == "boosters" and key == "enabled" then
      return els.toys and els.toys.boosters
    elseif sec == "dispensers" then
      return els.toys and els.toys[key]
    elseif sec == "memorymatch" then
      return els.toys and els.toys[key]
    elseif sec == "rbc" and key == "enabled" then
      return els.rbc and els.rbc.enabled
    elseif sec == "vars" then
      return els.config and els.config[key]
    elseif sec == "misc" and key == "autorejoin" then
      return els.debug and els.debug.autorejoin
    elseif sec == "antilag" then
      if key == "norender" then return els.debug and els.debug.rendering end
      return els.debug and els.debug[key]
    end
    return nil
  end

  local function applySetCfg(sec, key, val)
    if type(sec) ~= "string" or type(key) ~= "string" then return false end
    local cfgSec = Atlas.Config and Atlas.Config[sec]
    if type(cfgSec) ~= "table" then return false end

    -- Auto-isolate shared "Preset 1" when editing regular config from Telegram so Main & Twink stay independent
    if sec ~= "autohop" and sec ~= "autoprog" and tostring(Atlas.State and Atlas.State.ConfigName or "") == "Preset 1" then
      isolatePresetForThisAccount()
    end

    local ctrls = Atlas.UI and Atlas.UI.Controls
    local el = resolveUiElement(sec, key)
    local fullKey = sec .. "." .. key

    -- Special case 1: AutoHop <-> Autofarm mutual exclusion
    if sec == "autohop" and key == "enabled" and val == true then
      if Atlas.Config.autofarm and Atlas.Config.autofarm.enabled then
        Atlas.Config.autofarm.enabled = false
        local afEl = resolveUiElement("autofarm", "enabled")
        if afEl and ctrls and ctrls.ToggleSwitch then
          pcall(ctrls.ToggleSwitch, afEl, false)
        end
      end
    elseif sec == "autofarm" and key == "enabled" and val == true then
      if Atlas.Config.autohop and Atlas.Config.autohop.enabled then
        Atlas.Config.autohop.enabled = false
        local ahEl = resolveUiElement("autohop", "enabled")
        if ahEl and ctrls and ctrls.ToggleSwitch then
          pcall(ctrls.ToggleSwitch, ahEl, false)
        end
        if Atlas.Features and Atlas.Features.AutoHop then
          if Atlas.Features.AutoHop.Stop then pcall(Atlas.Features.AutoHop.Stop) end
          if Atlas.Features.AutoHop.SyncFastConfig then pcall(Atlas.Features.AutoHop.SyncFastConfig, true) end
        end
      end
    end

    -- Special case 2: autoquest.claim is a multi-select NPC dropdown
    if fullKey == "autoquest.claim" then
      local claimVal = false
      if val == true then
        claimVal = {}
        for i = 1, #CLAIM_BEARS do claimVal[CLAIM_BEARS[i]] = true end
        if Atlas.State and Atlas.State.IsBeesmas then claimVal["Bee Bear"] = true end
      end
      cfgSec.claim = claimVal
      if el and ctrls and ctrls.SetDropdown then
        pcall(ctrls.SetDropdown, el, claimVal)
      end
      if Atlas.Utils and Atlas.Utils.SaveConfig then pcall(Atlas.Utils.SaveConfig) end
      return true
    end

    -- Special case 3: rbc.enabled bypasses interactive 4s drive double-tap warning
    if fullKey == "rbc.enabled" then
      local on = (val == true)
      cfgSec.enabled = on
      if el and ctrls and ctrls.ToggleSwitch then
        pcall(ctrls.ToggleSwitch, el, on, true)
      end
      if Atlas.ConnectionManager then
        if Atlas.ConnectionManager.rbc then pcall(Atlas.ConnectionManager.rbc, on) end
        if Atlas.ConnectionManager.rbcmobs then pcall(Atlas.ConnectionManager.rbcmobs, on) end
      end
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        pcall(Atlas.TaskManager.Cancel, Atlas.TaskManager, "rbc", on, Atlas.TaskManager.task1, "cancelled", true)
      end
      if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.rbcstart then
        pcall(Atlas.State.Timers.rbcstart)
      end
      if Atlas.Utils and Atlas.Utils.SaveConfig then pcall(Atlas.Utils.SaveConfig) end
      return true
    end

    -- Special case 4: autoprog settings persist to autoprog.json & notify AutoProg director
    if sec == "autoprog" then
      cfgSec[key] = val
      if key == "enabled" then
        if el and ctrls and ctrls.ToggleSwitch then
          pcall(ctrls.ToggleSwitch, el, val == true)
        elseif Atlas.Features and Atlas.Features.AutoProg then
          if val == true and Atlas.Features.AutoProg.Enable then
            pcall(Atlas.Features.AutoProg.Enable)
          elseif val ~= true and Atlas.Features.AutoProg.Disable then
            pcall(Atlas.Features.AutoProg.Disable)
          end
        end
      else
        if el and ctrls then
          if SLIDER_KEYS[fullKey] and ctrls.SetSlider then
            pcall(ctrls.SetSlider, el, tonumber(val))
          elseif DROPDOWN_KEYS[fullKey] and ctrls.SetDropdown then
            pcall(ctrls.SetDropdown, el, val)
          elseif type(val) == "boolean" and ctrls.ToggleSwitch then
            pcall(ctrls.ToggleSwitch, el, val)
          end
        end
        if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
          pcall(Atlas.Utils.SaveAutoProgConfig)
        end
        if Atlas.Features and Atlas.Features.AutoProg then
          if Atlas.Features.AutoProg.InvalidateDiff then pcall(Atlas.Features.AutoProg.InvalidateDiff) end
          if Atlas.Features.AutoProg.RefreshUI then pcall(Atlas.Features.AutoProg.RefreshUI) end
        end
      end
      return true
    end

    -- Standard config mutation + UI control trigger
    cfgSec[key] = val
    if el and ctrls then
      if SLIDER_KEYS[fullKey] and ctrls.SetSlider then
        pcall(ctrls.SetSlider, el, tonumber(val))
      elseif DROPDOWN_KEYS[fullKey] and ctrls.SetDropdown then
        pcall(ctrls.SetDropdown, el, val)
      elseif type(val) == "boolean" and ctrls.ToggleSwitch then
        pcall(ctrls.ToggleSwitch, el, val)
      end
    end

    if sec == "autohop" and Atlas.Features and Atlas.Features.AutoHop then
      if Atlas.Features.AutoHop.SyncFastConfig then
        pcall(Atlas.Features.AutoHop.SyncFastConfig, true)
      end
      if not el and key == "enabled" then
        if val == true and Atlas.Features.AutoHop.Start then
          pcall(Atlas.Features.AutoHop.Start)
        elseif val ~= true and Atlas.Features.AutoHop.Stop then
          pcall(Atlas.Features.AutoHop.Stop)
        end
      end
    end
    if Atlas.Utils and Atlas.Utils.SaveConfig then
      pcall(Atlas.Utils.SaveConfig)
    end
    return true
  end

  local function executeCommand(cmd)
    if type(cmd) ~= "table" then return end
    local cType = tostring(cmd.type or "")
    if cType == "set_cfg" then
      applySetCfg(cmd.sec, cmd.key, cmd.val)
      consoleLog("[TgRemote] Applied", tostring(cmd.sec) .. "." .. tostring(cmd.key), "=", tostring(cmd.val))
    elseif cType == "set_running" then
      local runOn = (cmd.val ~= false)
      local stopEl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything
      if stopEl and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
        pcall(Atlas.UI.Controls.ToggleSwitch, stopEl, not runOn)
      else
        Atlas.State.IsRunning = runOn
      end
      consoleLog("[TgRemote] Running ->", tostring(runOn))
    elseif cType == "hop_now" then
      if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.HopNow then
        pcall(Atlas.Features.AutoHop.HopNow)
      end
    elseif cType == "reset_hop_stats" then
      if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.ResetStats then
        pcall(Atlas.Features.AutoHop.ResetStats)
      end
    elseif cType == "send_report" then
      if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.SendReportNow then
        task.spawn(function()
          pcall(Atlas.Features.AutoHop.SendReportNow)
        end)
      end
    elseif cType == "load_preset" then
      loadPresetByName(cmd.name)
    elseif cType == "create_preset" then
      createNewPreset()
    elseif cType == "save_preset" then
      if Atlas.Utils and Atlas.Utils.SaveConfig then pcall(Atlas.Utils.SaveConfig) end
      if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then pcall(Atlas.Utils.SaveAutoProgConfig) end
      if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.SyncFastConfig then
        pcall(Atlas.Features.AutoHop.SyncFastConfig, true)
      end
    elseif cType == "isolate_preset" then
      isolatePresetForThisAccount()
    end
  end

  local function drainPendingWakeCommands()
    local pending = _G.__ATLAS_PENDING_TG_COMMANDS
    if type(pending) ~= "table" or #pending == 0 then return end
    _G.__ATLAS_PENDING_TG_COMMANDS = nil
    for i = 1, #pending do
      pcall(executeCommand, pending[i])
    end
    burstUntil = os.clock() + 8.0
    lastCfgHash = ""
  end

  local function syncOnce(forceFullCfg)
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequestRaw) == "function") then
      return false
    end
    local uid = getUserIdStr()
    if not uid then return false end

    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local plrName = (lp and tostring(lp.Name or "")) or ("Acc_" .. string.sub(uid, -4))
    local honey, bagPct = getHoneyAndBagPct()
    local ahMode = tostring((Atlas.Config and Atlas.Config.autohop and Atlas.Config.autohop.mode) or "Solo")
    local curField = tostring((Atlas.State and Atlas.State.CurrentField) or (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or "")

    local cfgSnap = buildCfgSnapshot()
    local cfgJson = jsonEncodeSafe(cfgSnap) or ""
    local nowClk = os.clock()
    local sendCfg = forceFullCfg or (cfgJson ~= lastCfgHash) or ((nowClk - lastCfgSentAt) >= CFG_FULL_INTERVAL_SEC)

    local payload = {
      room = CTRL_ROOM,
      uid = uid,
      name = plrName,
      shortName = string.sub(plrName, 1, 14),
      role = ahMode,
      isRunning = (Atlas.State and Atlas.State.IsRunning ~= false) or false,
      beeCount = getSafeBeeCount(),
      honey = math.floor(honey),
      bagPct = math.floor(bagPct + 0.5),
      curField = curField,
      phase = getLivePhase(),
      configName = tostring((Atlas.State and Atlas.State.ConfigName) or "Preset 1"),
      presets = listPresets(),
      jobId = tostring(game and game.JobId or ""),
      build = tostring(Atlas.BUILD_TAG or ""),
    }
    if sendCfg then
      payload.cfg = cfgSnap
    end

    local body = jsonEncodeSafe(payload)
    if not body then return false end

    local resp = Atlas.Utils.HttpRequestRaw({
      Url = RELAY_URL .. "/v1/ctrl/sync",
      Method = "POST",
      Headers = {
        ["Content-Type"] = "application/json",
        [RELAY_HEADER_KEY] = RELAY_HEADER_VAL,
      },
      Body = body,
    })
    local dec = (resp and resp.ok and type(resp.body) == "string") and jsonDecodeSafe(resp.body) or nil
    if not (dec and dec.ok == true) then
      lastSyncOk = false
      return false
    end

    lastSyncOk = true
    lastSyncAt = os.time()
    ownerBound = (dec.ownerBound == true)
    if sendCfg then
      lastCfgHash = cfgJson
      lastCfgSentAt = nowClk
    end

    local cmds = dec.commands
    if type(cmds) == "table" and #cmds > 0 then
      for i = 1, #cmds do
        pcall(executeCommand, cmds[i])
      end
      burstUntil = os.clock() + 8.0
      lastCfgHash = "" -- Force immediate confirmed cfg push on next burst tick!
    end
    return true
  end

  local function startRemote()
    if running then return end
    running = true
    drainPendingWakeCommands()
    if type(task) == "table" and type(task.spawn) == "function" then
      task.spawn(function()
        -- Immediate initial sync so account appears in Telegram within ~1s of boot
        pcall(syncOnce, true)
        while running do
          local delay = (os.clock() < burstUntil) and BURST_INTERVAL_SEC or SYNC_INTERVAL_SEC
          task.wait(delay)
          if not running then break end
          pcall(syncOnce, false)
        end
      end)
    end
  end

  local function stopRemote()
    running = false
  end

  Atlas.Features.TgRemote = {
    Start = startRemote,
    Stop = stopRemote,
    SyncNow = function()
      return syncOnce(true)
    end,
    GetStatus = function()
      return {
        running = running,
        ownerBound = ownerBound,
        lastSyncOk = lastSyncOk,
        lastSyncAt = lastSyncAt,
      }
    end,
    -- Exposed pure helpers for isolated verification
    _BuildCfgSnapshot = buildCfgSnapshot,
    _SanitizePresetName = sanitizePresetName,
    _ExecuteCommand = executeCommand,
  }
end
