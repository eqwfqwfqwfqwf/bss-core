-- ============================================================================
-- Atlas BSS :: ui/tabs/farming.lua
-- Hub 2 (Farm) -> Sub-Views: Fields, Tokens, Convert, Events, Auto Hop
-- ============================================================================

return function(Atlas)
  local farmingUI = {}
  Atlas.UI.Elements.farming = farmingUI

  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("Farming", 3, Icons.Ids.farming, true)
  local fCol1, fCol2 = tabRec.AddSubTab("Fields", "farming", true)
  local tokCol1, tokCol2 = tabRec.AddSubTab("Tokens", "sparkles", false)
  local convCol1, convCol2 = tabRec.AddSubTab("Convert", "refresh", false)
  local evCol1, evCol2 = tabRec.AddSubTab("Events", "cloud", false)
  local hopCol1, hopCol2 = tabRec.AddSubTab("Auto Hop", "compass", false)

  local autofarmCfg = Atlas.Config.autofarm
  local convertCfg = Atlas.Config.convert
  local sproutsCfg = Atlas.Config.sprouts
  local beesmasCfg = Atlas.Config.beesmas
  local faceCfg = Atlas.Config.face
  local puffshroomsCfg = Atlas.Config.puffshrooms
  local miscCfg = Atlas.Config.misc
  local autohopCfg = Atlas.Config.autohop

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function callTimer(name, ...)
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers[name]
    if type(fn) == "function" then return fn(...) end
  end

  local function callConn(name, ...)
    local fn = Atlas.ConnectionManager and Atlas.ConnectionManager[name]
    if type(fn) == "function" then return fn(...) end
  end

  local function callOverlapTask(enabled)
    local overlap = Atlas._R and Atlas._R[144]
    if type(overlap) == "table" and type(overlap.task) == "function" then
      overlap:task(enabled)
    end
  end

  local function callFaceRunner(enabled)
    local faceFn = Atlas._R and Atlas._R[110]
    if type(faceFn) == "function" then faceFn(enabled) end
  end

  -- ==========================================================================
  -- SUB-VIEW 1: FIELDS (Core Fields, Sprinklers, Star Passives, Guiding, Badges)
  -- ==========================================================================
  local farmSec = Atlas.UI.AddSection("Core Autofarm", fCol1, nil, { Icon = "farming", ToggleGrid = true })
  farmingUI.farmingfolder = farmSec

  local function onFieldSelected(newVal, oldVal)
    if oldVal ~= newVal and Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" then
      if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
    end
  end

  farmingUI.autofarm = Atlas.UI.AddToggle("Enable Autofarm", farmSec, function(enabled)
    if enabled then
      if autohopCfg and autohopCfg.enabled then
        autohopCfg.enabled = false
        if farmingUI.autohop_enabled and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
          pcall(Atlas.UI.Controls.ToggleSwitch, farmingUI.autohop_enabled, false, true)
        end
        if Atlas.Features and Atlas.Features.AutoHop then
          if Atlas.Features.AutoHop.Stop then pcall(Atlas.Features.AutoHop.Stop) end
          if Atlas.Features.AutoHop.SyncFastConfig then pcall(Atlas.Features.AutoHop.SyncFastConfig, true) end
        end
        if Atlas.Utils and type(Atlas.Utils.SaveConfig) == "function" then
          pcall(Atlas.Utils.SaveConfig)
        end
      end
    else
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
      if Atlas.State and Atlas.State.IsRunning and Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
    end
  end, autofarmCfg, "enabled", { FullWidth = true })

  farmingUI.field1 = Atlas.UI.AddDropdown("Field 1", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field1", { Field = true })
  farmingUI.field2 = Atlas.UI.AddDropdown("Field 2", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field2", { Field = true, Start = "None" })
  farmingUI.field3 = Atlas.UI.AddDropdown("Field 3", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field3", { Field = true, Start = "None" })
  farmingUI.fieldinterval = Atlas.UI.AddSlider("Rotate Interval (min)", farmSec, nil, 1, 60, autofarmCfg, "fieldinterval", { Left = true })
  farmingUI.sprinklerpos = Atlas.UI.AddDropdown("Sprinkler Pos", farmSec, { "Top", "Center", "Bottom" }, nil, function()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.sprinklers = nil
      Atlas.State.Trackers.sprinklerType = nil
    end
  end, autofarmCfg, "sprinklerpos")

  farmingUI.sprinklers = Atlas.UI.AddToggle("Auto Sprinkler", farmSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("sprinklers", enabled, Atlas.TaskManager.task2, "cancelled2", true)
    end
  end, autofarmCfg, "sprinklers")

  local COMBAT_DIG_TASKS = {
    ant = true, antchallenge = true, rbc = true, puffshrooms = true, sprouts = true,
    mondo = true, vicious = true, snail = true, stumpsnail = true, crab = true,
    windy = true, tunnelbear = true, kingbeetle = true, mob = true, mobs = true,
    snowbear = true, roboparty = true, stickbug = true,
  }

  farmingUI.autodig = Atlas.UI.AddToggle("Auto Dig", farmSec, function(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("autodig") then return end
      Atlas.ThreadManager:Add("autodig", function()
        local lastEquipChk = 0
        while Atlas.State and Atlas.State.SyncCounter ~= nil and Atlas.Services.RunService.Heartbeat:Wait() do
          local isAlive = not (Atlas.Player and Atlas.Player.IsAlive) or Atlas.Player.IsAlive()
          local tmSt = Atlas.TaskManager and Atlas.TaskManager.status
          local tName = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
          local isConverting = (tmSt == "convert") or (tName == "convert")
          if Atlas.State.IsRunning and not Atlas.State.DigPaused and isAlive and not isConverting then
            local hrp = Atlas.Player and Atlas.Player.HRP
            local hrpPos = hrp and hrp.Position
            local inField = hrpPos and Atlas.Movement and (
              (Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(hrpPos) ~= nil)
              or (Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(hrpPos))
            )
            if inField or (tName and COMBAT_DIG_TASKS[tName]) then
              local nowEq = os.clock()
              if (nowEq - lastEquipChk) >= 1.5 then
                lastEquipChk = nowEq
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
              if collectFn then pcall(Atlas.ClientStatCache, collectFn) end
              task.wait(0.06)
            else
              task.wait(0.1)
            end
          else
            task.wait(0.1)
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("autodig")
  end, autofarmCfg, "autodig")

  -- Col 2 of Fields: Star Passives, Guiding Star & Badges
  local starSec = Atlas.UI.AddSection("Star Passives", fCol1, fCol2, { Icon = "star", ToggleGrid = true })
  farmingUI.scorching = Atlas.UI.AddToggle("Scorching Star", starSec, function(enabled)
    if not (enabled or autofarmCfg.flames) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.flames = nil
    end
    callConn("passives", enabled)
  end, autofarmCfg, "scorching")
  farmingUI.xflame = Atlas.UI.AddToggle("X-Flame (≥18)", starSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.xflamelineup = enabled and true or nil
    end
    callConn("passives", enabled)
  end, autofarmCfg, "xflame")
  farmingUI.pop = Atlas.UI.AddToggle("Pop Star", starSec, function(enabled)
    if not (enabled or autofarmCfg.bubbles) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.bubbles = nil
    end
  end, autofarmCfg, "pop")
  farmingUI.gummy = Atlas.UI.AddToggle("Gummy Star", starSec, nil, autofarmCfg, "gummy")
  farmingUI.scorchingscore = Atlas.UI.AddSlider("Max Scorch Score", starSec, nil, 0, 250, autofarmCfg, "scorchingscore", { Left = true })
  farmingUI.xflametokens = Atlas.UI.AddSlider("Min Scorch Tokens", starSec, nil, 0, 29, autofarmCfg, "xflametokens", { Left = true })

  local guidingSec = Atlas.UI.AddSection("Guiding Star & Badges", fCol1, fCol2, { Icon = "award", ToggleGrid = true })
  local function onGuidingAllowedFields()
    local hasActive = (autofarmCfg.guiding and Atlas.State.Trackers and Atlas.State.Trackers.guiding and next(Atlas.State.Trackers.guiding) ~= nil) and true or nil
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("guiding", hasActive, Atlas.TaskManager.task1, "cancelled", true)
    end
  end
  local function onBadgesChanged() callTimer("badges") end

  farmingUI.guiding = Atlas.UI.AddToggle("Guiding Star", guidingSec, function(enabled)
    if enabled then
      local particles = workspace:FindFirstChild("Particles")
      if particles and Atlas.State.Trackers and Atlas.State.Trackers.guiding then
        for _, child in ipairs(particles:GetChildren()) do
          if child.Name == "Guiding Star" then Atlas.State.Trackers.guiding[child] = {} end
        end
      end
    end
    onGuidingAllowedFields()
  end, autofarmCfg, "guiding")
  farmingUI.badges = Atlas.UI.AddToggle("Farm Badges", guidingSec, onBadgesChanged, autofarmCfg, "badges")
  farmingUI.badgesclaim = Atlas.UI.AddToggle("Claim Badges", guidingSec, function(enabled) callTimer("badgesclaim", enabled) end, autofarmCfg, "badgesclaim", { FullWidth = true })
  farmingUI.guidingfieldsbl = Atlas.UI.AddDropdown("Guiding Fields", guidingSec, Atlas.State.FieldTokens, true, onGuidingAllowedFields, autofarmCfg, "guidingfieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.badgesbl = Atlas.UI.AddDropdown("Badge Fields", guidingSec, Atlas.State.FieldTokens, true, onBadgesChanged, autofarmCfg, "badgesbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.badgesp = Atlas.UI.AddDropdown("Badge Priority", guidingSec, { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, nil, onBadgesChanged, autofarmCfg, "badgesp")

  -- ==========================================================================
  -- SUB-VIEW 2: TOKENS (Compact 2-Col Field Mechanics Grid + Priority Pickers)
  -- ==========================================================================
  local mechSec = Atlas.UI.AddSection("Field Mechanics", tokCol1, nil, { Icon = "sparkles", ToggleGrid = true })
  farmingUI.blooms = Atlas.UI.AddToggle("Blooms", mechSec, function(enabled) callConn("blooms", enabled); callTimer("petals") end, autofarmCfg, "blooms")
  farmingUI.petals = Atlas.UI.AddToggle("Petals", mechSec, function() callTimer("petals") end, autofarmCfg, "petals")
  farmingUI.bubbles = Atlas.UI.AddToggle("Bubbles", mechSec, function(enabled)
    if not (enabled or autofarmCfg.pop) and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.bubbles = nil end
  end, autofarmCfg, "bubbles")
  farmingUI.flames = Atlas.UI.AddToggle("Fires", mechSec, function(enabled)
    if not (enabled or autofarmCfg.scorching) and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.flames = nil end
  end, autofarmCfg, "flames")
  farmingUI.coconuts = Atlas.UI.AddToggle("Coconuts", mechSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.coconuts = nil end
  end, autofarmCfg, "coconuts")
  farmingUI.fuzzbombs = Atlas.UI.AddToggle("Fuzz Bombs", mechSec, function(enabled)
    if not enabled then
      if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.fuzzbomb) == "table" then table.clear(Atlas.State.Trackers.fuzzbomb) end
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then Atlas.TaskManager:Cancel("fuzzbombs", false, Atlas.TaskManager.task2, "cancelled2", true) end
      return
    end
    if Atlas.Features and type(Atlas.Features.ScanFuzzBombs) == "function" then
      Atlas.Features.ScanFuzzBombs()
    else
      local particles = workspace and workspace:FindFirstChild("Particles")
      if particles and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.fuzzbomb then
        for _, child in ipairs(particles:GetChildren()) do
          if child and child.Name == "DustBunnyInstance" then
            local plane = child:FindFirstChild("Plane")
            if plane and plane.Parent then
              local fName = plane.Position and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(plane.Position) or nil
              Atlas.State.Trackers.fuzzbomb[child] = { Plane = plane, Field = fName, AddedAt = os.clock() }
              if Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.fuzzbombs = true end
            end
          end
        end
      end
    end
  end, autofarmCfg, "fuzzbombs")
  farmingUI.leaves = Atlas.UI.AddToggle("Leaves/Sparkle", mechSec, function(enabled)
    callConn("flowers", enabled)
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      local hasSp = false
      if enabled and autofarmCfg.sparklesany ~= false and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" then
        for lk, lv in pairs(Atlas.State.Trackers.leaves) do
          if lk and lk.Parent and type(lv) == "table" and lv.Kind == "Sparkles" then hasSp = true; break end
        end
      end
      Atlas.TaskManager:Cancel("sparkles", hasSp, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autofarmCfg, "leaves")
  farmingUI.sparklesany = Atlas.UI.AddToggle("Any Sparkles", mechSec, function(enabled)
    if enabled and autofarmCfg.leaves then callConn("flowers", true) end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      local hasSp = false
      if enabled and autofarmCfg.leaves and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" then
        for lk, lv in pairs(Atlas.State.Trackers.leaves) do
          if lk and lk.Parent and type(lv) == "table" and lv.Kind == "Sparkles" then hasSp = true; break end
        end
      end
      Atlas.TaskManager:Cancel("sparkles", hasSp, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autofarmCfg, "sparklesany")
  farmingUI.marks = Atlas.UI.AddToggle("Marks", mechSec, function(enabled) callOverlapTask(enabled); callConn("marks", enabled) end, autofarmCfg, "marks")
  farmingUI.precise = Atlas.UI.AddToggle("Precise", mechSec, function(enabled)
    if not (enabled or autofarmCfg.precisemark or convertCfg.precisestand) and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.precise = nil end
  end, autofarmCfg, "precise")
  farmingUI.precisemark = Atlas.UI.AddToggle("Precise Mark", mechSec, function(enabled)
    if not (enabled or autofarmCfg.precise or convertCfg.precisestand) and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.precise = nil end
    callConn("marks", enabled)
  end, autofarmCfg, "precisemark")
  farmingUI.precisemarkstand = Atlas.UI.AddToggle("Stand In Mark", mechSec, nil, autofarmCfg, "precisemarkstand")
  farmingUI.showers = Atlas.UI.AddToggle("Showers", mechSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.showers = nil end
  end, autofarmCfg, "showers")
  farmingUI.clouds = Atlas.UI.AddToggle("Under Clouds", mechSec, function(enabled) callConn("clouds", enabled) end, autofarmCfg, "clouds")
  farmingUI.balloons = Atlas.UI.AddToggle("Under Balloons", mechSec, function(enabled) callConn("balloons", enabled); callOverlapTask(enabled) end, autofarmCfg, "balloons")
  farmingUI.ignorehoney = Atlas.UI.AddToggle("Ignore Honey", mechSec, nil, autofarmCfg, "ignorehoney")

  -- Col 2 of Tokens: Priority Tokens, Duped, Combo Coconuts & Smiley
  local prioSec = Atlas.UI.AddSection("Token Priority & Combo", tokCol1, tokCol2, { Icon = "sliders", ToggleGrid = true })
  local ABILITY_TOKENS = {
    ["Blue Boost"] = "1442863423", ["Red Boost"] = "1442859163", Haste = "65867881", Focus = "1629649299",
    ["Baby Love"] = "1472256444", Melody = "253828517", ["Inflate Balloon"] = "8083436978",
    ["Surprise Party"] = "8083943936", ["Fuzz Bombs"] = "4889322534", ["Pollen Haze"] = "4889470194",
    ["Target Practice"] = "8173559749", Inferno = "4519549299", ["Flame Fuel"] = "4528208186",
    ["Summon Frog"] = "4528414666", Triangulate = "4519523935", ["Pollen Mark"] = "2499540966",
    ["Honey Mark"] = "2499514197", ["Mark Surge"] = "4528379338", ["Festive Gift"] = "1874564120",
    Tornado = "3582519526",
  }
  local COLLECTIBLE_TOKENS = {
    Snowflake = "6087969886", ["Gingerbread Bear"] = "6077173317", ["Sunflower Seed"] = "1952682401",
    Strawberry = "1952740625", Pineapple = "1952796032", Blueberry = "2028453802",
    Coconut = "3012679515", Neonberry = "4483267595", Bitterberry = "4483236276", Honey = "1472135114",
  }
  local allPriorityTokens = {}
  for k, v in pairs(ABILITY_TOKENS) do allPriorityTokens[k] = v end
  for k, v in pairs(COLLECTIBLE_TOKENS) do allPriorityTokens[k] = v end

  farmingUI.priority = Atlas.UI.AddDropdown("Priority Tokens", prioSec, allPriorityTokens, true, function(selected)
    local tbl = type(selected) == "table" and selected or nil
    local woAutofarm = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.autofarm
    local woSprout = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.sprout
    if type(woAutofarm) ~= "table" then return end
    for tokName, assetId in pairs(ABILITY_TOKENS) do woAutofarm[assetId] = (tbl and tbl[tokName]) and true or nil end
    for tokName, assetId in pairs(COLLECTIBLE_TOKENS) do
      local on = (tbl and tbl[tokName]) and true or nil
      woAutofarm[assetId] = on
      if tokName ~= "Neonberry" and tokName ~= "Bitterberry" and type(woSprout) == "table" then woSprout[assetId] = on end
    end
  end, autofarmCfg, "priority", { Multiple = true })

  farmingUI.dupedtokens = Atlas.UI.AddToggle("Duped Tokens", prioSec, function(enabled) callConn("duped", enabled); callConn("marks", enabled) end, autofarmCfg, "dupedtokens")
  farmingUI.smileyboosts = Atlas.UI.AddToggle("Smiley Boosts", prioSec, nil, autofarmCfg, "smileyboosts")
  farmingUI.dupedtokens2 = Atlas.UI.AddDropdown("Allowed Duped", prioSec, ABILITY_TOKENS, true, function(selected)
    local tbl = type(selected) == "table" and selected or nil
    local woDuped = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.duped
    if type(woDuped) ~= "table" then return end
    for tokName, assetId in pairs(ABILITY_TOKENS) do woDuped[assetId] = (tbl and tbl[tokName]) and true or nil end
  end, autofarmCfg, "dupedtokens2", { Multiple = true })
  openModalButton("Configure Boosts", "Boosts Required For Smiley", prioSec, autofarmCfg, "smileyboosts2")

  Atlas.UI.AddDivider(prioSec, 8, { Title = "Combo Coconuts" })
  farmingUI.combococonuts = Atlas.UI.AddToggle("Combo Coconuts", prioSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.combococonut = nil
      Atlas.TaskManager.tasks.combococonutfield = nil
    end
  end, autofarmCfg, "combococonuts")
  farmingUI.combofield = Atlas.UI.AddToggle("Alt Field", prioSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.combococonutfield = nil end
  end, autofarmCfg, "combofield")
  farmingUI.comboamount = Atlas.UI.AddSlider("Max Combo (100=All)", prioSec, nil, 1, 100, autofarmCfg, "comboamount", { Left = true })

  -- ==========================================================================
  -- SUB-VIEW 3: CONVERT (2 Columns: Triggers & Thresholds | Masks & Instant)
  -- ==========================================================================
  local convTrigSec = Atlas.UI.AddSection("Convert Triggers", convCol1, nil, { Icon = "refresh", ToggleGrid = true })
  local function onConvertOptionChanged()
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("convert", true, Atlas.TaskManager.task2, "cancelled2")
    end
  end
  farmingUI.honey = Atlas.UI.AddToggle("Convert Honey", convTrigSec, onConvertOptionChanged, convertCfg, "honey")
  farmingUI.balloon = Atlas.UI.AddToggle("Hive Balloon", convTrigSec, onConvertOptionChanged, convertCfg, "balloon")
  farmingUI.honeyat = Atlas.UI.AddSlider("Convert At (%)", convTrigSec, onConvertOptionChanged, 1, 100, convertCfg, "honeyat", { Left = true, Suffix = "%" })
  farmingUI.balloonat = Atlas.UI.AddSlider("Balloon (min)", convTrigSec, onConvertOptionChanged, 5, 55, convertCfg, "balloonat", { Left = true })
  farmingUI.wait = Atlas.UI.AddToggle("Wait Before", convTrigSec, nil, convertCfg, "wait")
  farmingUI.precisestand = Atlas.UI.AddToggle("Precise Stand", convTrigSec, function(enabled)
    if not (enabled or autofarmCfg.precise or autofarmCfg.precisemark) and Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("precise", nil, Atlas.TaskManager.task2, "cancelled2", true)
    end
  end, convertCfg, "precisestand")
  farmingUI.waittime = Atlas.UI.AddSlider("Wait Time (sec)", convTrigSec, nil, 1, 60, convertCfg, "waittime", { Left = true })
  farmingUI.precisestandat = Atlas.UI.AddSlider("Precise At (%)", convTrigSec, nil, 1, 100, convertCfg, "precisestandat", { Left = true, Suffix = "%" })
  farmingUI.coconut = Atlas.UI.AddToggle("Use Coconut", convTrigSec, nil, convertCfg, "coconut")
  if Atlas.State.IsBeesmas then
    farmingUI.snowflake = Atlas.UI.AddToggle("Use Snowflake", convTrigSec, nil, beesmasCfg, "snowflake")
  end
  farmingUI.coconutat = Atlas.UI.AddSlider("Coconut At (%)", convTrigSec, nil, 1, 100, convertCfg, "coconutat", { Left = true, Suffix = "%" })
  if Atlas.State.IsBeesmas then
    farmingUI.snowflakeat = Atlas.UI.AddSlider("Snowflake At (%)", convTrigSec, nil, 1, 100, beesmasCfg, "snowflakeat", { Left = true, Suffix = "%" })
  end

  local convMaskSec = Atlas.UI.AddSection("Masks, Instant & Extras", convCol1, convCol2, { Icon = "shield", ToggleGrid = true })
  farmingUI.instant = Atlas.UI.AddToggle("Instant Convert", convMaskSec, nil, convertCfg, "instant")
  farmingUI.honeymask = Atlas.UI.AddToggle("Honey Mask", convMaskSec, function()
    if Atlas.Features and Atlas.Features.ClearGearBackoff then Atlas.Features.ClearGearBackoff("Honey Mask") end
    callTimer("mask")
  end, convertCfg, "honeymask")
  if Atlas.State.IsBeesmas then
    farmingUI.honeymaskwreath = Atlas.UI.AddToggle("Mask Wreath", convMaskSec, function()
      if Atlas.Features and Atlas.Features.ClearGearBackoff then Atlas.Features.ClearGearBackoff("Honey Mask") end
      callTimer("mask")
    end, beesmasCfg, "honeymaskwreath")
    farmingUI.coolbreeze = Atlas.UI.AddToggle("Cool Breeze", convMaskSec, nil, beesmasCfg, "coolbreeze")
  end
  local instantConvertOptions = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }
  if not Atlas.State.IsBeesmas then
    if type(convertCfg.instants) == "table" then convertCfg.instants["Honey Wreath"] = nil end
    table.remove(instantConvertOptions, 1)
  end
  farmingUI.instants = Atlas.UI.AddDropdown("Instant Items", convMaskSec, instantConvertOptions, nil, nil, convertCfg, "instants", { Multiple = true })
  farmingUI.defaultmask = Atlas.UI.AddDropdown("Default Mask", convMaskSec, {
    "Demon Mask", "Diamond Mask", "Gummy Mask", "Bubble Mask", "Fire Mask", "Honey Mask", "Beekeeper's Mask",
  }, nil, function(maskName)
    if Atlas.State then Atlas.State.RequestedMask = nil; Atlas.State._requestedMaskOneShot = nil end
    if Atlas.Features and Atlas.Features.ClearGearBackoff then Atlas.Features.ClearGearBackoff(maskName) end
    callTimer("mask")
  end, convertCfg, "defaultmask")

  farmingUI.balloonbag = Atlas.UI.AddToggle("Balloon Full Bag", convMaskSec, nil, convertCfg, "balloonbag")
  farmingUI.balloonbloat = Atlas.UI.AddToggle("Max Bloat Req", convMaskSec, nil, convertCfg, "balloonbloat")
  farmingUI.festivegift = Atlas.UI.AddToggle("Festive Blessing", convMaskSec, nil, convertCfg, "festivegift")
  farmingUI.convertfield = Atlas.UI.AddToggle("In Field Only", convMaskSec, nil, convertCfg, "convertfield")
  farmingUI.enzymes = Atlas.UI.AddToggle("Balloon Enzymes", convMaskSec, nil, convertCfg, "enzymes")
  farmingUI.resetconvert = Atlas.UI.AddToggle("Reset Convert", convMaskSec, nil, convertCfg, "resetconvert")

  -- ==========================================================================
  -- SUB-VIEW 4: EVENTS (Sprouts & Puffshrooms | Field Facing & Follow)
  -- ==========================================================================
  local sproutSec = Atlas.UI.AddSection("Sprouts & Puffshrooms", evCol1, nil, { Icon = "planters", ToggleGrid = true })
  local function onSproutsChanged() callTimer("sprouts") end
  local function onPuffChanged() callTimer("puffshrooms") end

  farmingUI.sprouts = Atlas.UI.AddToggle("Farm Sprouts", sproutSec, onSproutsChanged, sproutsCfg, "enabled")
  farmingUI.plant = Atlas.UI.AddToggle("Auto Plant", sproutSec, onSproutsChanged, sproutsCfg, "plant")
  farmingUI.plantday = Atlas.UI.AddToggle("Day Only", sproutSec, onSproutsChanged, sproutsCfg, "plantday")
  farmingUI.plantnight = Atlas.UI.AddToggle("Night Only", sproutSec, onSproutsChanged, sproutsCfg, "plantnight")
  farmingUI.collect = Atlas.UI.AddToggle("Collect Tokens", sproutSec, nil, sproutsCfg, "collect", { FullWidth = true })
  farmingUI.fieldsbl2 = Atlas.UI.AddDropdown("Sprout Fields", sproutSec, Atlas.State.FieldTokens, true, onSproutsChanged, sproutsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.raritybl = Atlas.UI.AddDropdown("Sprout Rarity", sproutSec, { "Basic", "Rare", "Moon", "Gummy", "Epic+" }, nil, onSproutsChanged, sproutsCfg, "raritybl", { Multiple = true, Blacklist = true })
  farmingUI.amount = Atlas.UI.AddTextBox("Amount To Plant", 0, sproutSec, function(rawVal)
    local num = tonumber(rawVal)
    if num and num == num and math.abs(num) ~= math.huge and num >= 1 then
      num = math.floor(num)
      if farmingUI.sproutsleft then farmingUI.sproutsleft.Text = "Amount Left: " .. tostring(num) end
      sproutsCfg.amount = num; sproutsCfg.left = num
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
      callTimer("sprouts")
    else
      if farmingUI.sproutsleft then farmingUI.sproutsleft.Text = "Amount Left: ?" end
      sproutsCfg.amount = false; sproutsCfg.left = 0
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
    end
  end, sproutsCfg, "amount", { Caption = "Count" })
  farmingUI.sproutsleft = Atlas.UI.AddLabel("Amount Left: ?", sproutSec, false, { FontRole = "Mono", Muted = true })

  Atlas.UI.AddDivider(sproutSec, 8, { Title = "Puffshrooms" })
  farmingUI.puffshrooms = Atlas.UI.AddToggle("Farm Puffs", sproutSec, onPuffChanged, puffshroomsCfg, "enabled")
  farmingUI.highlvlpriority = Atlas.UI.AddToggle("High Lv Prio", sproutSec, onPuffChanged, puffshroomsCfg, "highlvlpriority")
  farmingUI.maintain = Atlas.UI.AddToggle("100x Blessing", sproutSec, onPuffChanged, puffshroomsCfg, "maintain", { FullWidth = true })
  farmingUI.min = Atlas.UI.AddSlider("Puff Min Lv", sproutSec, onPuffChanged, 1, 30, puffshroomsCfg, "min", { Left = true })
  farmingUI.max = Atlas.UI.AddSlider("Puff Max Lv", sproutSec, onPuffChanged, 1, 30, puffshroomsCfg, "max", { Left = true })
  farmingUI.mintime = Atlas.UI.AddSlider("Min Time (sec)", sproutSec, onPuffChanged, 1, 60, puffshroomsCfg, "mintime", { Left = true })
  farmingUI.rarity = Atlas.UI.AddDropdown("Min Rarity", sproutSec, { "Common", "Rare", "Epic" }, nil, onPuffChanged, puffshroomsCfg, "rarity")
  farmingUI.fieldsbl = Atlas.UI.AddDropdown("Puff Fields", sproutSec, Atlas.State.FieldTokens, true, onPuffChanged, puffshroomsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.priorityfields = Atlas.UI.AddDropdown("Priority Fields", sproutSec, Atlas.State.FieldTokens, true, onPuffChanged, puffshroomsCfg, "priorityfields", { Field = true, Multiple = true })

  local faceSec = Atlas.UI.AddSection("Field Facing & Follow", evCol1, evCol2, { Icon = "eye", ToggleGrid = true })
  local function onFaceBalloon(enabled) callConn("balloons", enabled); callFaceRunner(enabled) end
  farmingUI.balloons2 = Atlas.UI.AddToggle("Face Balloons", faceSec, onFaceBalloon, faceCfg, "balloons")
  farmingUI.gballoons = Atlas.UI.AddToggle("Gold Balloons", faceSec, onFaceBalloon, faceCfg, "gballoons")
  farmingUI.bubbles2 = Atlas.UI.AddToggle("Face Bubbles", faceSec, callFaceRunner, faceCfg, "bubbles")
  farmingUI.gbubbles = Atlas.UI.AddToggle("Gold Bubbles", faceSec, callFaceRunner, faceCfg, "gbubbles")
  farmingUI.blooms2 = Atlas.UI.AddToggle("Face Blooms", faceSec, function(enabled) callConn("blooms", enabled); callFaceRunner(enabled) end, faceCfg, "blooms")
  farmingUI.center = Atlas.UI.AddToggle("Face Center", faceSec, callFaceRunner, faceCfg, "center")
  farmingUI.fires = Atlas.UI.AddToggle("Face Fires", faceSec, callFaceRunner, faceCfg, "fires")
  farmingUI.refresh = Atlas.UI.AddToggle("Refresh Flames", faceSec, nil, faceCfg, "refresh", { FaceFires = true })
  farmingUI.shiftlock = Atlas.UI.AddToggle("Shift Lock Farm", faceSec, callFaceRunner, faceCfg, "shiftlock", { FullWidth = true })
  farmingUI.method = Atlas.UI.AddDropdown("Face Method", faceSec, { "Shift Lock", "BodyGyro" }, nil, nil, faceCfg, "method")
  farmingUI.direction = Atlas.UI.AddDropdown("Face Direction", faceSec, { "North", "East", "South", "West" }, nil, function()
    if faceCfg.shiftlock then callFaceRunner(true) end
  end, faceCfg, "direction")

  Atlas.UI.AddDivider(faceSec, 8, { Title = "Follow Player" })
  farmingUI.follow = Atlas.UI.AddDropdown("Follow Target", faceSec, "Players", nil, function(plrName)
    if Atlas.State and Atlas.State.Gates then
      Atlas.State.Gates.followfield = nil; Atlas.State.Gates.following = nil; Atlas.State.Gates.followed = nil
    end
    local hasTarget = (type(plrName) == "string" and plrName ~= "" and plrName ~= "None")
    if Atlas.TaskManager and Atlas.TaskManager.tasks then Atlas.TaskManager.tasks.follow = hasTarget or nil end
    if Atlas.Net and Atlas.Net.MainSocket then
      local targetPlr = hasTarget and Atlas.Services.Players:FindFirstChild(plrName) or nil
      local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, { type = "follow", data = targetPlr and targetPlr.UserId or nil })
      if okEnc and type(encoded) == "string" then pcall(function() Atlas.Net.MainSocket:Send(encoded) end) end
    end
  end, miscCfg, "follow", { Start = "None" })

  local function onFollowFilterChanged()
    if Atlas.State and Atlas.State.Gates then Atlas.State.Gates.followfield = nil end
    local isFollowing = (type(miscCfg.follow) == "string" and miscCfg.follow ~= "" and miscCfg.follow ~= "None")
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("follow", isFollowing, Atlas.TaskManager.task1, "cancelled")
    end
  end
  farmingUI.followfieldsbl = Atlas.UI.AddDropdown("Follow Fields", faceSec, Atlas.State.FieldTokens, true, onFollowFilterChanged, miscCfg, "followfieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.sprinkleronly = Atlas.UI.AddToggle("Sprinkler Only", faceSec, onFollowFilterChanged, miscCfg, "sprinkleronly", { FullWidth = true })

  -- ==========================================================================
  -- SUB-VIEW 5: AUTO HOP (Standalone Sprout Hopper + Telegram Loot Reports)
  -- ==========================================================================
  local hopSec = Atlas.UI.AddSection("Auto Hop (Sprouts)", hopCol1, nil, {
    Icon = "compass",
    Badge = "SPROUTS",
    BadgeVariant = "accent",
    BadgeWidth = 64,
    ToggleGrid = true,
  })
  local hopStatusLbl = Atlas.UI.AddLabel("Idle | Servers: 0 | Sprouts: 0", hopSec, true, { Muted = true, Size = 11, FontRole = "Mono" })

  local tgSec = Atlas.UI.AddSection("Telegram Reports", hopCol1, hopCol2, {
    Icon = "radio",
    Badge = "TG BOT",
    BadgeVariant = "info",
    BadgeWidth = 58,
    ToggleGrid = true,
  })
  local tgStatusLbl = Atlas.UI.AddLabel("Cloud Bot: @hermeememef_bot (send /start to bind)", tgSec, true, { Muted = true, Size = 11, FontRole = "Mono" })

  local function refreshAutoHopUi(extraTgNote)
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if not (ah and type(ah.GetStatus) == "function") then
      return
    end
    local st = ah.GetStatus()
    if hopStatusLbl then
      pcall(function()
        local modeStr = tostring(st.mode or "Solo")
        if modeStr == "Main" or modeStr == "Scout (Twink)" then
          hopStatusLbl.Text = string.format(
            "%s\nScouts: %d | Mains: %d | Q: %d | Srv: %d | Pop: %d",
            tostring(st.phase or "Idle"),
            tonumber(st.scoutsOnline) or 0,
            tonumber(st.mainsOnline) or 0,
            tonumber(st.queueSize) or 0,
            tonumber(st.roomScanned) or 0,
            tonumber(st.sproutsPopped) or 0
          )
        else
          hopStatusLbl.Text = string.format(
            "%s\nServers: %d (~%d/10m) | Sprouts: %d",
            tostring(st.phase or "Idle"),
            tonumber(st.serversChecked) or 0,
            tonumber(st.ratePer10m) or 0,
            tonumber(st.sproutsPopped) or 0
          )
        end
      end)
    end
    if tgStatusLbl then
      local line
      if st.cloudBot ~= false then
        line = string.format("Cloud Bot: @hermeememef_bot (Remote + Reports)\n%s", tostring(extraTgNote or st.tgLastStatus or "Ready"))
      else
        local chatInfo = (type(st.chatLabel) == "string" and #st.chatLabel > 0) and st.chatLabel
          or ((type(st.chatId) == "string" and #st.chatId > 0) and ("ID " .. st.chatId) or "Auto (send /start)")
        local tokInfo = st.hasToken and "Custom Token: OK" or "Token: missing"
        line = string.format("%s | Chat: %s\n%s", tokInfo, chatInfo, tostring(extraTgNote or st.tgLastStatus or "Idle"))
      end
      pcall(function()
        tgStatusLbl.Text = line
      end)
    end
  end

  farmingUI.autohop_enabled = Atlas.UI.AddToggle("Enable Auto Hop", hopSec, function(enabled)
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if not ah then return end
    if enabled then
      if ah.SyncFastConfig then ah.SyncFastConfig(true) end
      ah.Start()
    else
      ah.Stop()
      if ah.SyncFastConfig then ah.SyncFastConfig(true) end
    end
    refreshAutoHopUi()
  end, autohopCfg, "enabled", { FullWidth = true, Desc = "Per-account (UserId) sprout hopper; ignores honey tokens" })

  farmingUI.autohop_mode = Atlas.UI.AddDropdown("Role Mode", hopSec, { "Solo", "Scout (Twink)", "Main" }, nil, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah then
      if ah.SyncFastConfig then ah.SyncFastConfig(true) end
      if autohopCfg and autohopCfg.enabled and ah.Stop and ah.Start then
        ah.Stop()
        ah.Start()
      end
    end
    refreshAutoHopUi()
  end, autohopCfg, "mode")

  farmingUI.autohop_min_rarity = Atlas.UI.AddDropdown("Min Rarity", hopSec, { "Any", "Rare+", "Moon+", "Gummy+", "Epic+" }, nil, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
    refreshAutoHopUi()
  end, autohopCfg, "min_rarity")

  farmingUI.autohop_room = Atlas.UI.AddTextBox("Room Code (same on Twinks & Main)", 0, hopSec, function(rawVal)
    local s = string.lower(tostring(rawVal or ""))
    s = (string.match(s, "^%s*(.-)%s*$") or "")
    s = string.gsub(s, "[^%w_%-]", "")
    if #s < 3 then s = "atlas1" end
    s = string.sub(s, 1, 40)
    autohopCfg.room = s
    if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
    refreshAutoHopUi()
  end, autohopCfg, "room", { Caption = "ROOM" })

  farmingUI.autohop_turbo = Atlas.UI.AddToggle("Turbo Fast-Hop", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
    refreshAutoHopUi()
  end, autohopCfg, "turbo", { Desc = "Skips hive claim & UI on empty/Scout servers (2x+ faster)" })
  farmingUI.autohop_auto_scout = Atlas.UI.AddToggle("Auto-Scout Alts", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
    refreshAutoHopUi()
  end, autohopCfg, "auto_scout_others", { Desc = "When Main is ON, unconfigured alts auto-run as Scouts" })
  farmingUI.autohop_convert = Atlas.UI.AddToggle("Convert Full Bag", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
  end, autohopCfg, "auto_convert", { FullWidth = true, Desc = "Convert at hive at 100% bag during big sprouts" })
  farmingUI.autohop_delay = Atlas.UI.AddSlider("Scan Wait (sec)", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig(true) end
  end, 0, 15, autohopCfg, "hop_delay", { Left = true })

  Atlas.UI.AddButton("Test Room Sync", hopSec, function()
    task.spawn(function()
      local ah = Atlas.Features and Atlas.Features.AutoHop
      if not (ah and ah.TestRoom) then return end
      local okR, msgR = ah.TestRoom()
      if Atlas.UI and Atlas.UI.Notify then
        Atlas.UI.Notify("Hop Room", tostring(msgR))
      end
      if hopStatusLbl then
        pcall(function() hopStatusLbl.Text = tostring(msgR) end)
      end
    end)
  end, { Variant = "secondary", Icon = "radio" })

  Atlas.UI.AddButton("Hop Server Now", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.HopNow then
      ah.HopNow()
      refreshAutoHopUi()
    end
  end, { Variant = "primary", Icon = "refresh" })

  Atlas.UI.AddButton("Reset Hop Stats", hopSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.ResetStats then
      ah.ResetStats()
      refreshAutoHopUi("Session counters reset")
      if Atlas.UI and Atlas.UI.Notify then
        Atlas.UI.Notify("Auto Hop", "Sprout session stats reset.")
      end
    end
  end, { Variant = "secondary", Icon = "trash" })

  -- Right column: Telegram Bot Reports
  farmingUI.autohop_tg_enabled = Atlas.UI.AddToggle("Enable Telegram", tgSec, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig() end
    refreshAutoHopUi()
  end, autohopCfg, "tg_enabled", { FullWidth = true, Desc = "Sends sprout resource summary on interval across hops" })

  farmingUI.autohop_tg_interval = Atlas.UI.AddDropdown("Report Interval", tgSec, { "5 min", "10 min", "15 min", "30 min" }, nil, function()
    local ah = Atlas.Features and Atlas.Features.AutoHop
    if ah and ah.SyncFastConfig then ah.SyncFastConfig() end
    refreshAutoHopUi()
  end, autohopCfg, "tg_interval")

  local ahMod = Atlas.Features and Atlas.Features.AutoHop
  local savedTg = (ahMod and ahMod.GetTelegramConfig) and ahMod.GetTelegramConfig() or {}

  local tgTokenBox = Atlas.UI.AddTextBox("Custom Bot Token Override (optional; blank = Cloud Bot)", 0, tgSec, function(raw)
    local s = type(raw) == "string" and (string.match(raw, "^%s*(.-)%s*$") or "") or ""
    if string.sub(s, 1, 7) == "<saved:" then
      return
    end
    if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.SetTelegramToken then
      Atlas.Features.AutoHop.SetTelegramToken(s)
      if tgTokenBox and tgTokenBox.Instance then
        pcall(function()
          tgTokenBox.Instance.Text = (#s > 0) and ("<saved: " .. string.sub(s, 1, 6) .. "...>") or ""
        end)
      end
      refreshAutoHopUi((#s > 0) and "Custom token saved (press Test)" or "Switched back to Cloud Bot @hermeememef_bot")
    end
  end, nil, nil, { Caption = "TOKEN" })
  if tgTokenBox and tgTokenBox.Instance and savedTg.customOverride == true and type(savedTg.token) == "string" and #savedTg.token > 0 then
    pcall(function() tgTokenBox.Instance.Text = "<saved: " .. string.sub(savedTg.token, 1, 6) .. "...>" end)
  end

  local tgChatBox = Atlas.UI.AddTextBox("Chat ID (leave blank for Auto)", 0, tgSec, function(raw)
    local s = type(raw) == "string" and (string.match(raw, "^%s*(.-)%s*$") or "") or ""
    if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.SetTelegramChatId then
      Atlas.Features.AutoHop.SetTelegramChatId(s)
      refreshAutoHopUi((#s > 0) and ("Chat ID saved: " .. s) or "Chat ID set to Auto")
    end
  end, nil, nil, { Caption = "CHAT" })
  if tgChatBox and tgChatBox.Instance and type(savedTg.chatId) == "string" and #savedTg.chatId > 0 then
    pcall(function() tgChatBox.Instance.Text = savedTg.chatId end)
  end

  Atlas.UI.AddButton("Test / Detect Chat", tgSec, function()
    refreshAutoHopUi("Testing Telegram bot...")
    task.spawn(function()
      local ah = Atlas.Features and Atlas.Features.AutoHop
      if not (ah and ah.TestTelegram) then return end
      local okT, msgT = ah.TestTelegram()
      refreshAutoHopUi(tostring(msgT))
      if Atlas.UI and Atlas.UI.Notify then
        Atlas.UI.Notify("Telegram Bot", okT and ("OK: " .. tostring(msgT)) or tostring(msgT))
      end
    end)
  end, { Variant = "primary", Icon = "radio" })

  Atlas.UI.AddButton("Send Report Now", tgSec, function()
    refreshAutoHopUi("Sending report...")
    task.spawn(function()
      local ah = Atlas.Features and Atlas.Features.AutoHop
      if not (ah and ah.SendReportNow) then return end
      local okR, msgR = ah.SendReportNow()
      refreshAutoHopUi(okR and "Manual report sent!" or ("Error: " .. tostring(msgR)))
      if Atlas.UI and Atlas.UI.Notify then
        Atlas.UI.Notify("Telegram Report", okR and "Report sent to Telegram!" or tostring(msgR))
      end
    end)
  end, { Variant = "secondary", Icon = "download" })

  if ahMod and ahMod.OnStatusChanged then
    ahMod.OnStatusChanged(function()
      refreshAutoHopUi()
    end)
  end
  refreshAutoHopUi()
end
