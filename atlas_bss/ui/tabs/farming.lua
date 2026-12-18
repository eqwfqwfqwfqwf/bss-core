-- ============================================================================
-- Atlas BSS :: ui/tabs/farming.lua
-- UI Tab 3: Farming — Atlas Glass UI v4 (Sub-Tabs: Fields & Core, Conversion, Sprouts & Puffs, Extras)
-- ============================================================================

return function(Atlas)
  local farmingUI = {}
  Atlas.UI.Elements.farming = farmingUI

  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("Farming", 3, Icons.Ids.farming, true)
  local coreCol1, coreCol2 = tabRec.AddSubTab("Fields & Core", "farming", true)
  local convCol1 = tabRec.AddSubTab("Conversion", "refresh", false)
  local spCol1, spCol2 = tabRec.AddSubTab("Sprouts & Puffs", "cloud", false)
  local extCol1, extCol2 = tabRec.AddSubTab("Extras", "eye", false)

  local autofarmCfg = Atlas.Config.autofarm
  local convertCfg = Atlas.Config.convert
  local sproutsCfg = Atlas.Config.sprouts
  local beesmasCfg = Atlas.Config.beesmas
  local faceCfg = Atlas.Config.face
  local puffshroomsCfg = Atlas.Config.puffshrooms
  local miscCfg = Atlas.Config.misc

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function callTimer(name, ...)
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers[name]
    if type(fn) == "function" then
      return fn(...)
    end
  end

  local function callConn(name, ...)
    local fn = Atlas.ConnectionManager and Atlas.ConnectionManager[name]
    if type(fn) == "function" then
      return fn(...)
    end
  end

  local function callOverlapTask(enabled)
    local overlap = Atlas._R and Atlas._R[144]
    if type(overlap) == "table" and type(overlap.task) == "function" then
      overlap:task(enabled)
    end
  end

  local function callFaceRunner(enabled)
    local faceFn = Atlas._R and Atlas._R[110]
    if type(faceFn) == "function" then
      faceFn(enabled)
    end
  end

  -- === Sub-Tab 1 (Fields & Core): Farming ===
  local farmSec = Atlas.UI.AddSection("Farming", coreCol1, nil, { Icon = "farming" })
  farmingUI.farmingfolder = farmSec

  local function onFieldSelected(newVal, oldVal)
    if oldVal ~= newVal and Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" then
      if Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
    end
  end

  farmingUI.field1 = Atlas.UI.AddDropdown("Field 1", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field1", { Field = true })
  farmingUI.field2 = Atlas.UI.AddDropdown("Field 2", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field2", { Field = true, Start = "None" })
  farmingUI.field3 = Atlas.UI.AddDropdown("Field 3", farmSec, Atlas.State.FieldTokens, true, onFieldSelected, autofarmCfg, "field3", { Field = true, Start = "None" })
  farmingUI.fieldinterval = Atlas.UI.AddSlider("Field Interval (minutes)", farmSec, nil, 1, 60, autofarmCfg, "fieldinterval", { Left = true })

  farmingUI.autofarm = Atlas.UI.AddToggle("Autofarm", farmSec, function(enabled)
    if not enabled then
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
      if Atlas.State and Atlas.State.IsRunning and Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
    end
  end, autofarmCfg, "enabled")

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
      if Atlas.ThreadManager:Get("autodig") then
        return
      end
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
              -- Auto-equip collector tool from Backpack if unequipped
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
              if collectFn then
                pcall(Atlas.ClientStatCache, collectFn)
              end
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

  Atlas.UI.Controls.ToggleFolder(farmSec, true)

  -- === Sub-Tab 1 (Fields & Core, Col 2): Farm Settings ===
  local farmSettingsSec = Atlas.UI.AddSection("Farm Settings", coreCol1, coreCol2, { Icon = "sliders" })
  Atlas.UI.AddDivider(farmSettingsSec, 22, { Title = "Star Passives" })

  farmingUI.scorching = Atlas.UI.AddToggle("Auto Scorching Star", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.flames) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.flames = nil
    end
    callConn("passives", enabled)
  end, autofarmCfg, "scorching")
  farmingUI.scorchingscore = Atlas.UI.AddSlider("Max Scorching Score", farmSettingsSec, nil, 0, 250, autofarmCfg, "scorchingscore", { Left = true })

  farmingUI.xflame = Atlas.UI.AddToggle("X-Flame Lineup (≥ 18)", farmSettingsSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.xflamelineup = enabled and true or nil
    end
    callConn("passives", enabled)
  end, autofarmCfg, "xflame")
  farmingUI.xflametokens = Atlas.UI.AddSlider("Min Scorching Tokens", farmSettingsSec, nil, 0, 29, autofarmCfg, "xflametokens", { Left = true })

  farmingUI.pop = Atlas.UI.AddToggle("Auto Pop Star", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.bubbles) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.bubbles = nil
    end
  end, autofarmCfg, "pop")
  farmingUI.gummy = Atlas.UI.AddToggle("Auto Gummy Star", farmSettingsSec, nil, autofarmCfg, "gummy")

  Atlas.UI.AddDivider(farmSettingsSec, 22, { Title = "Field Mechanics" })

  farmingUI.blooms = Atlas.UI.AddToggle("Farm Blooms", farmSettingsSec, function(enabled)
    callConn("blooms", enabled)
    callTimer("petals")
  end, autofarmCfg, "blooms")
  farmingUI.petals = Atlas.UI.AddToggle("Farm Petals", farmSettingsSec, function()
    callTimer("petals")
  end, autofarmCfg, "petals")

  farmingUI.bubbles = Atlas.UI.AddToggle("Farm Bubbles", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.pop) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.bubbles = nil
    end
  end, autofarmCfg, "bubbles")

  farmingUI.coconuts = Atlas.UI.AddToggle("Farm Coconuts", farmSettingsSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.coconuts = nil
    end
  end, autofarmCfg, "coconuts")

  farmingUI.combococonuts = Atlas.UI.AddToggle("Farm Combo Coconuts", farmSettingsSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.combococonut = nil
      Atlas.TaskManager.tasks.combococonutfield = nil
    end
  end, autofarmCfg, "combococonuts")
  farmingUI.combofield = Atlas.UI.AddToggle("Change Field (Alt)", farmSettingsSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.combococonutfield = nil
    end
  end, autofarmCfg, "combofield", { Icon = Icons.Ids.subitem })
  farmingUI.comboamount = Atlas.UI.AddSlider("Maximum Combo Amount", farmSettingsSec, nil, 1, 100, autofarmCfg, "comboamount", { Left = true })
  Atlas.UI.AddLabel("Set this to 100 to always farm", farmSettingsSec, true, { Muted = true })

  farmingUI.dupedtokens = Atlas.UI.AddToggle("Farm Duped Tokens", farmSettingsSec, function(enabled)
    callConn("duped", enabled)
    callConn("marks", enabled)
  end, autofarmCfg, "dupedtokens")
  farmingUI.smileyboosts = Atlas.UI.AddToggle("Require Boosts For Smiley", farmSettingsSec, nil, autofarmCfg, "smileyboosts")
  openModalButton("Configure Boosts", "Boosts Required For Smiley", farmSettingsSec, autofarmCfg, "smileyboosts2")

  farmingUI.flames = Atlas.UI.AddToggle("Farm Fires", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.scorching) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.flames = nil
    end
  end, autofarmCfg, "flames")
  farmingUI.fuzzbombs = Atlas.UI.AddToggle("Farm Fuzz Bombs", farmSettingsSec, function(enabled)
    if not enabled then
      if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.fuzzbomb) == "table" then
        table.clear(Atlas.State.Trackers.fuzzbomb)
      end
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("fuzzbombs", false, Atlas.TaskManager.task2, "cancelled2", true)
      end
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
              if Atlas.TaskManager and Atlas.TaskManager.tasks then
                Atlas.TaskManager.tasks.fuzzbombs = true
              end
            end
          end
        end
      end
    end
  end, autofarmCfg, "fuzzbombs")
  farmingUI.leaves = Atlas.UI.AddToggle("Farm Leaves", farmSettingsSec, function(enabled)
    callConn("flowers", enabled)
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      local hasSp = false
      if enabled and autofarmCfg.sparklesany ~= false and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" then
        for lk, lv in pairs(Atlas.State.Trackers.leaves) do
          if lk and lk.Parent and type(lv) == "table" and lv.Kind == "Sparkles" then
            hasSp = true
            break
          end
        end
      end
      Atlas.TaskManager:Cancel("sparkles", hasSp, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autofarmCfg, "leaves")
  farmingUI.sparklesany = Atlas.UI.AddToggle("Sparkles Any Field", farmSettingsSec, function(enabled)
    if enabled and autofarmCfg.leaves then
      callConn("flowers", true)
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      local hasSp = false
      if enabled and autofarmCfg.leaves and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" then
        for lk, lv in pairs(Atlas.State.Trackers.leaves) do
          if lk and lk.Parent and type(lv) == "table" and lv.Kind == "Sparkles" then
            hasSp = true
            break
          end
        end
      end
      Atlas.TaskManager:Cancel("sparkles", hasSp, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autofarmCfg, "sparklesany", { Icon = Icons.Ids.subitem })

  farmingUI.marks = Atlas.UI.AddToggle("Farm Marks", farmSettingsSec, function(enabled)
    callOverlapTask(enabled)
    callConn("marks", enabled)
  end, autofarmCfg, "marks")

  farmingUI.precise = Atlas.UI.AddToggle("Farm Precise", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.precisemark or convertCfg.precisestand) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.precise = nil
    end
  end, autofarmCfg, "precise")

  farmingUI.precisemark = Atlas.UI.AddToggle("Farm Precise Mark", farmSettingsSec, function(enabled)
    if not (enabled or autofarmCfg.precise or convertCfg.precisestand) and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.precise = nil
    end
    callConn("marks", enabled)
  end, autofarmCfg, "precisemark")
  farmingUI.precisemarkstand = Atlas.UI.AddToggle("Stand In Mark (Scorching)", farmSettingsSec, nil, autofarmCfg, "precisemarkstand", { Icon = Icons.Ids.subitem })

  farmingUI.showers = Atlas.UI.AddToggle("Farm Showers", farmSettingsSec, function(enabled)
    if not enabled and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.showers = nil
    end
  end, autofarmCfg, "showers")
  farmingUI.clouds = Atlas.UI.AddToggle("Farm Under Clouds", farmSettingsSec, function(enabled)
    callConn("clouds", enabled)
  end, autofarmCfg, "clouds")
  farmingUI.balloons = Atlas.UI.AddToggle("Farm Under Balloons", farmSettingsSec, function(enabled)
    callConn("balloons", enabled)
    callOverlapTask(enabled)
  end, autofarmCfg, "balloons")
  farmingUI.ignorehoney = Atlas.UI.AddToggle("Ignore Honey Tokens", farmSettingsSec, nil, autofarmCfg, "ignorehoney")

  local ABILITY_TOKENS = {
    ["Blue Boost"] = "1442863423",
    ["Red Boost"] = "1442859163",
    Haste = "65867881",
    Focus = "1629649299",
    ["Baby Love"] = "1472256444",
    Melody = "253828517",
    ["Inflate Balloon"] = "8083436978",
    ["Surprise Party"] = "8083943936",
    ["Fuzz Bombs"] = "4889322534",
    ["Pollen Haze"] = "4889470194",
    ["Target Practice"] = "8173559749",
    Inferno = "4519549299",
    ["Flame Fuel"] = "4528208186",
    ["Summon Frog"] = "4528414666",
    Triangulate = "4519523935",
    ["Pollen Mark"] = "2499540966",
    ["Honey Mark"] = "2499514197",
    ["Mark Surge"] = "4528379338",
    ["Festive Gift"] = "1874564120",
    Tornado = "3582519526",
  }

  local COLLECTIBLE_TOKENS = {
    Snowflake = "6087969886",
    ["Gingerbread Bear"] = "6077173317",
    ["Sunflower Seed"] = "1952682401",
    Strawberry = "1952740625",
    Pineapple = "1952796032",
    Blueberry = "2028453802",
    Coconut = "3012679515",
    Neonberry = "4483267595",
    Bitterberry = "4483236276",
    Honey = "1472135114",
  }

  local allPriorityTokens = {}
  for k, v in pairs(ABILITY_TOKENS) do
    allPriorityTokens[k] = v
  end
  for k, v in pairs(COLLECTIBLE_TOKENS) do
    allPriorityTokens[k] = v
  end

  Atlas.UI.AddLabel("Some tokens like inspire are enabled by default", farmSettingsSec, true, { Muted = true })

  farmingUI.priority = Atlas.UI.AddDropdown("Priority Tokens", farmSettingsSec, allPriorityTokens, true, function(selected)
    local tbl = type(selected) == "table" and selected or nil
    local woAutofarm = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.autofarm
    local woSprout = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.sprout
    if type(woAutofarm) ~= "table" then
      return
    end
    for tokName, assetId in pairs(ABILITY_TOKENS) do
      woAutofarm[assetId] = (tbl and tbl[tokName]) and true or nil
    end
    for tokName, assetId in pairs(COLLECTIBLE_TOKENS) do
      local on = (tbl and tbl[tokName]) and true or nil
      woAutofarm[assetId] = on
      if tokName ~= "Neonberry" and tokName ~= "Bitterberry" and type(woSprout) == "table" then
        woSprout[assetId] = on
      end
    end
  end, autofarmCfg, "priority", { Multiple = true })

  farmingUI.dupedtokens2 = Atlas.UI.AddDropdown("Allowed Duped Tokens", farmSettingsSec, ABILITY_TOKENS, true, function(selected)
    local tbl = type(selected) == "table" and selected or nil
    local woDuped = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.duped
    if type(woDuped) ~= "table" then
      return
    end
    for tokName, assetId in pairs(ABILITY_TOKENS) do
      woDuped[assetId] = (tbl and tbl[tokName]) and true or nil
    end
  end, autofarmCfg, "dupedtokens2", { Multiple = true })

  farmingUI.sprinklerpos = Atlas.UI.AddDropdown("Sprinkler Position", farmSettingsSec, { "Top", "Center", "Bottom" }, nil, function()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.sprinklers = nil
      Atlas.State.Trackers.sprinklerType = nil
    end
  end, autofarmCfg, "sprinklerpos")

  -- === Sub-Tab 2 (Conversion): Convert Settings ===
  local convertSec = Atlas.UI.AddSection("Convert Settings", convCol1, nil, { Icon = "refresh" })
  Atlas.UI.AddDivider(convertSec, 22, { Title = "Triggers" })
  local function onConvertOptionChanged()
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("convert", true, Atlas.TaskManager.task2, "cancelled2")
    end
  end

  farmingUI.honey = Atlas.UI.AddToggle("Convert Honey", convertSec, onConvertOptionChanged, convertCfg, "honey")
  farmingUI.honeyat = Atlas.UI.AddSlider("Convert Honey At", convertSec, onConvertOptionChanged, 1, 100, convertCfg, "honeyat", { Left = true })
  farmingUI.balloon = Atlas.UI.AddToggle("Convert Hive Balloon", convertSec, onConvertOptionChanged, convertCfg, "balloon")
  farmingUI.balloonat = Atlas.UI.AddSlider("Balloon Convert (mins)", convertSec, onConvertOptionChanged, 5, 55, convertCfg, "balloonat", { Left = true })
  farmingUI.wait = Atlas.UI.AddToggle("Wait Before Converting", convertSec, nil, convertCfg, "wait")
  farmingUI.waittime = Atlas.UI.AddSlider("Time To Wait (seconds)", convertSec, nil, 1, 60, convertCfg, "waittime", { Left = true })

  farmingUI.precisestand = Atlas.UI.AddToggle("Stand In Precise Crosshair", convertSec, function(enabled)
    if not (enabled or autofarmCfg.precise or autofarmCfg.precisemark) and Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("precise", nil, Atlas.TaskManager.task2, "cancelled2", true)
    end
  end, convertCfg, "precisestand")
  farmingUI.precisestandat = Atlas.UI.AddSlider("Precise Crosshair At", convertSec, nil, 1, 100, convertCfg, "precisestandat", { Left = true })
  farmingUI.coconut = Atlas.UI.AddToggle("Use Coconut To Convert", convertSec, nil, convertCfg, "coconut")
  farmingUI.coconutat = Atlas.UI.AddSlider("Use Coconut At Percentage", convertSec, nil, 1, 100, convertCfg, "coconutat", { Left = true })

  if Atlas.State.IsBeesmas then
    farmingUI.snowflake = Atlas.UI.AddToggle("Use Snowflake To Convert", convertSec, nil, beesmasCfg, "snowflake")
    farmingUI.snowflakeat = Atlas.UI.AddSlider("Use Snowflake At Percentage", convertSec, nil, 1, 100, beesmasCfg, "snowflakeat", { Left = true })
  end

  Atlas.UI.AddDivider(convertSec, 22, { Title = "Instant & Masks" })
  farmingUI.instant = Atlas.UI.AddToggle("Instant Convert", convertSec, nil, convertCfg, "instant")
  local instantConvertOptions = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }
  if not Atlas.State.IsBeesmas then
    if type(convertCfg.instants) == "table" then
      convertCfg.instants["Honey Wreath"] = nil
    end
    table.remove(instantConvertOptions, 1)
  end
  farmingUI.instants = Atlas.UI.AddDropdown("Instant Convert Type", convertSec, instantConvertOptions, nil, nil, convertCfg, "instants", { Multiple = true })

  farmingUI.honeymask = Atlas.UI.AddToggle("Auto Honey Mask For Convert", convertSec, function()
    if Atlas.Features and Atlas.Features.ClearGearBackoff then
      Atlas.Features.ClearGearBackoff("Honey Mask")
    end
    callTimer("mask")
  end, convertCfg, "honeymask")
  if Atlas.State.IsBeesmas then
    farmingUI.honeymaskwreath = Atlas.UI.AddToggle("Honey Mask For Wreath", convertSec, function()
      if Atlas.Features and Atlas.Features.ClearGearBackoff then
        Atlas.Features.ClearGearBackoff("Honey Mask")
      end
      callTimer("mask")
    end, beesmasCfg, "honeymaskwreath")
  end

  farmingUI.defaultmask = Atlas.UI.AddDropdown("Default Mask", convertSec, {
    "Demon Mask",
    "Diamond Mask",
    "Gummy Mask",
    "Bubble Mask",
    "Fire Mask",
    "Honey Mask",
    "Beekeeper's Mask",
  }, nil, function(maskName)
    if Atlas.State then
      Atlas.State.RequestedMask = nil
      Atlas.State._requestedMaskOneShot = nil
    end
    if Atlas.Features and Atlas.Features.ClearGearBackoff then
      Atlas.Features.ClearGearBackoff(maskName)
    end
    callTimer("mask")
  end, convertCfg, "defaultmask")

  Atlas.UI.AddDivider(convertSec, 22, { Title = "Balloons & Extras" })
  farmingUI.balloonbag = Atlas.UI.AddToggle("Convert Balloon When Bag Full", convertSec, nil, convertCfg, "balloonbag")
  farmingUI.balloonbloat = Atlas.UI.AddToggle("Require Max Bubble Bloat", convertSec, nil, convertCfg, "balloonbloat", { Icon = Icons.Ids.subitem })
  farmingUI.festivegift = Atlas.UI.AddToggle("Collect Festive Blessing", convertSec, nil, convertCfg, "festivegift")
  farmingUI.convertfield = Atlas.UI.AddToggle("Convert Only When In Field", convertSec, nil, convertCfg, "convertfield")
  if Atlas.State.IsBeesmas then
    farmingUI.coolbreeze = Atlas.UI.AddToggle("Cool Breeze When Converting", convertSec, nil, beesmasCfg, "coolbreeze")
  end
  farmingUI.enzymes = Atlas.UI.AddToggle("Enzymes For Balloon Convert", convertSec, nil, convertCfg, "enzymes")
  farmingUI.resetconvert = Atlas.UI.AddToggle("Reset When Converting", convertSec, nil, convertCfg, "resetconvert")

  -- === Sub-Tab 3 (Sprouts & Puffs, Col 2): Guiding Star Settings ===
  local guidingSec = Atlas.UI.AddSection("Guiding Star Settings", spCol1, spCol2, { Icon = "star" })
  local function onGuidingAllowedFields()
    local hasActive = (autofarmCfg.guiding and Atlas.State.Trackers and Atlas.State.Trackers.guiding and next(Atlas.State.Trackers.guiding) ~= nil) and true or nil
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("guiding", hasActive, Atlas.TaskManager.task1, "cancelled", true)
    end
  end

  farmingUI.guiding = Atlas.UI.AddToggle("Farm Guiding Star", guidingSec, function(enabled)
    if enabled then
      local particles = workspace:FindFirstChild("Particles")
      if particles and Atlas.State.Trackers and Atlas.State.Trackers.guiding then
        for _, child in ipairs(particles:GetChildren()) do
          if child.Name == "Guiding Star" then
            Atlas.State.Trackers.guiding[child] = {}
          end
        end
      end
    end
    onGuidingAllowedFields()
  end, autofarmCfg, "guiding")
  farmingUI.guidingfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", guidingSec, Atlas.State.FieldTokens, true, onGuidingAllowedFields, autofarmCfg, "guidingfieldsbl", { Field = true, Multiple = true, Blacklist = true })

  -- === Sub-Tab 3 (Sprouts & Puffs, Col 1): Sprout Settings ===
  local sproutSec = Atlas.UI.AddSection("Sprout Settings", spCol1, nil, { Icon = "planters" })
  local function onSproutsChanged()
    callTimer("sprouts")
  end

  farmingUI.sprouts = Atlas.UI.AddToggle("Farm Sprouts", sproutSec, onSproutsChanged, sproutsCfg, "enabled")
  farmingUI.fieldsbl2 = Atlas.UI.AddDropdown("Allowed Fields", sproutSec, Atlas.State.FieldTokens, true, onSproutsChanged, sproutsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.raritybl = Atlas.UI.AddDropdown("Sprout Rarity", sproutSec, {
    "Basic",
    "Rare",
    "Moon",
    "Gummy",
    "Epic+",
  }, nil, onSproutsChanged, sproutsCfg, "raritybl", { Multiple = true, Blacklist = true })
  farmingUI.plant = Atlas.UI.AddToggle("Auto Plant Sprouts", sproutSec, onSproutsChanged, sproutsCfg, "plant")
  farmingUI.plantday = Atlas.UI.AddToggle("Day Only", sproutSec, onSproutsChanged, sproutsCfg, "plantday", { Icon = Icons.Ids.subitem })
  farmingUI.plantnight = Atlas.UI.AddToggle("Night Only", sproutSec, onSproutsChanged, sproutsCfg, "plantnight", { Icon = Icons.Ids.subitem })
  farmingUI.collect = Atlas.UI.AddToggle("Collect Tokens", sproutSec, nil, sproutsCfg, "collect")

  farmingUI.amount = Atlas.UI.AddTextBox("Amount To Plant", 0, sproutSec, function(rawVal)
    local num = tonumber(rawVal)
    if num and num == num and math.abs(num) ~= math.huge and num >= 1 then
      num = math.floor(num)
      if farmingUI.sproutsleft then
        farmingUI.sproutsleft.Text = "Amount Left: " .. tostring(num)
      end
      sproutsCfg.amount = num
      sproutsCfg.left = num
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      callTimer("sprouts")
    else
      if farmingUI.sproutsleft then
        farmingUI.sproutsleft.Text = "Amount Left: ?"
      end
      sproutsCfg.amount = false
      sproutsCfg.left = 0
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
    end
  end, sproutsCfg, "amount", { Caption = "Count" })
  farmingUI.sproutsleft = Atlas.UI.AddLabel("Amount Left: ?", sproutSec, false, { FontRole = "MonoReg", Muted = true })

  -- === Sub-Tab 3 (Sprouts & Puffs, Col 2): Puffshrooms ===
  local puffSec = Atlas.UI.AddSection("Puffshrooms", spCol1, spCol2, { Icon = "cloud" })
  local function onPuffChanged()
    callTimer("puffshrooms")
  end

  farmingUI.puffshrooms = Atlas.UI.AddToggle("Farm Puffshrooms", puffSec, onPuffChanged, puffshroomsCfg, "enabled")
  farmingUI.highlvlpriority = Atlas.UI.AddToggle("High Level Priority", puffSec, onPuffChanged, puffshroomsCfg, "highlvlpriority")
  farmingUI.maintain = Atlas.UI.AddToggle("Maintain 100x Blessing", puffSec, onPuffChanged, puffshroomsCfg, "maintain")
  farmingUI.min = Atlas.UI.AddSlider("Minimum Level", puffSec, onPuffChanged, 1, 30, puffshroomsCfg, "min", { Left = true })
  farmingUI.max = Atlas.UI.AddSlider("Maximum Level", puffSec, onPuffChanged, 1, 30, puffshroomsCfg, "max", { Left = true })
  farmingUI.mintime = Atlas.UI.AddSlider("Minimum Time (seconds)", puffSec, onPuffChanged, 1, 60, puffshroomsCfg, "mintime", { Left = true })
  farmingUI.rarity = Atlas.UI.AddDropdown("Minimum Rarity", puffSec, { "Common", "Rare", "Epic" }, nil, onPuffChanged, puffshroomsCfg, "rarity")
  farmingUI.fieldsbl = Atlas.UI.AddDropdown("Allowed Fields", puffSec, Atlas.State.FieldTokens, true, onPuffChanged, puffshroomsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.priorityfields = Atlas.UI.AddDropdown("Priority Fields", puffSec, Atlas.State.FieldTokens, true, onPuffChanged, puffshroomsCfg, "priorityfields", { Field = true, Multiple = true })

  -- === Sub-Tab 4 (Extras, Col 1): Face Settings ===
  local faceSec = Atlas.UI.AddSection("Face Settings", extCol1, nil, { Icon = "eye" })
  local function onFaceBalloon(enabled)
    callConn("balloons", enabled)
    callFaceRunner(enabled)
  end

  farmingUI.balloons2 = Atlas.UI.AddToggle("Face Balloons (Tidal Surge)", faceSec, onFaceBalloon, faceCfg, "balloons")
  farmingUI.gballoons = Atlas.UI.AddToggle("Face Gold Balloons (Tidal)", faceSec, onFaceBalloon, faceCfg, "gballoons")
  farmingUI.bubbles2 = Atlas.UI.AddToggle("Face Bubbles", faceSec, callFaceRunner, faceCfg, "bubbles")
  farmingUI.gbubbles = Atlas.UI.AddToggle("Face Golden Bubbles", faceSec, callFaceRunner, faceCfg, "gbubbles")
  farmingUI.blooms2 = Atlas.UI.AddToggle("Face Blooms", faceSec, function(enabled)
    callConn("blooms", enabled)
    callFaceRunner(enabled)
  end, faceCfg, "blooms")
  farmingUI.center = Atlas.UI.AddToggle("Face Center", faceSec, callFaceRunner, faceCfg, "center")
  farmingUI.fires = Atlas.UI.AddToggle("Face Fires", faceSec, callFaceRunner, faceCfg, "fires")
  farmingUI.refresh = Atlas.UI.AddToggle("Refresh Flames", faceSec, nil, faceCfg, "refresh", { FaceFires = true, Icon = Icons.Ids.subitem })
  farmingUI.shiftlock = Atlas.UI.AddToggle("Farm With Shift Lock", faceSec, callFaceRunner, faceCfg, "shiftlock")
  farmingUI.method = Atlas.UI.AddDropdown("Face Method", faceSec, { "Shift Lock", "BodyGyro" }, nil, nil, faceCfg, "method")
  farmingUI.direction = Atlas.UI.AddDropdown("Shift Lock Direction", faceSec, { "North", "East", "South", "West" }, nil, function()
    if faceCfg.shiftlock then
      callFaceRunner(true)
    end
  end, faceCfg, "direction")

  -- === Sub-Tab 4 (Extras, Col 2): Follow Player ===
  local followSec = Atlas.UI.AddSection("Follow Player", extCol1, extCol2, { Icon = "compass" })
  Atlas.UI.AddLabel("This will not work if hide other players is enabled", followSec, true, { Muted = true })

  farmingUI.follow = Atlas.UI.AddDropdown("Follow Player", followSec, "Players", nil, function(plrName)
    if Atlas.State and Atlas.State.Gates then
      Atlas.State.Gates.followfield = nil
      Atlas.State.Gates.following = nil
      Atlas.State.Gates.followed = nil
    end
    local hasTarget = (type(plrName) == "string" and plrName ~= "" and plrName ~= "None")
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.follow = hasTarget or nil
    end
    if Atlas.Net and Atlas.Net.MainSocket then
      local targetPlr = hasTarget and Atlas.Services.Players:FindFirstChild(plrName) or nil
      local payload = { type = "follow", data = targetPlr and targetPlr.UserId or nil }
      local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, payload)
      if okEnc and type(encoded) == "string" then
        pcall(function() Atlas.Net.MainSocket:Send(encoded) end)
      end
    end
  end, miscCfg, "follow", { Start = "None" })

  local function onFollowFilterChanged()
    if Atlas.State and Atlas.State.Gates then
      Atlas.State.Gates.followfield = nil
    end
    local isFollowing = (type(miscCfg.follow) == "string" and miscCfg.follow ~= "" and miscCfg.follow ~= "None")
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("follow", isFollowing, Atlas.TaskManager.task1, "cancelled")
    end
  end

  farmingUI.followfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", followSec, Atlas.State.FieldTokens, true, onFollowFilterChanged, miscCfg, "followfieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.sprinkleronly = Atlas.UI.AddToggle("Place Sprinkler Only", followSec, onFollowFilterChanged, miscCfg, "sprinkleronly")

  -- === Sub-Tab 4 (Extras, Col 2): Badges ===
  local badgesSec = Atlas.UI.AddSection("Badges", extCol1, extCol2, { Icon = "award" })
  local function onBadgesChanged()
    callTimer("badges")
  end

  farmingUI.badges = Atlas.UI.AddToggle("Farm Badges", badgesSec, onBadgesChanged, autofarmCfg, "badges")
  farmingUI.badgesbl = Atlas.UI.AddDropdown("Allowed Badges", badgesSec, Atlas.State.FieldTokens, true, onBadgesChanged, autofarmCfg, "badgesbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.badgesp = Atlas.UI.AddDropdown("Priority", badgesSec, { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, nil, onBadgesChanged, autofarmCfg, "badgesp")
  farmingUI.badgesclaim = Atlas.UI.AddToggle("Auto Claim Badges", badgesSec, function(enabled)
    callTimer("badgesclaim", enabled)
  end, autofarmCfg, "badgesclaim")
end
