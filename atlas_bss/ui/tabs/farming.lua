-- ============================================================================
-- Atlas BSS :: ui/tabs/farming.lua
-- UI Tab 2: Farming (Fields, Conversion, Sprinklers, Sprouts, Guiding Star, Face Settings, Badges)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _toU32 = _RT._toU32

  local section, v9, tab, v13, v14, section2, k, v, v20, k2, v2, onAllowedFields
  local v25, convertCfg, beesmasCfg, sproutsCfg, faceCfg, puffshroomsCfg, miscCfg, farmingUI
  farmingUI = {}
  Atlas.UI.Elements.farming = farmingUI
  tab, v13, v14 = Atlas.UI.AddTab("Farming", _toU32(0 --[[vm_key_m]] + 2068660139), "rbxassetid://10723407389", true)
  puffshroomsCfg = Atlas.Config.puffshrooms
  v13 = Atlas.Config.autofarm
  convertCfg = Atlas.Config.convert
  sproutsCfg = Atlas.Config.sprouts
  beesmasCfg = Atlas.Config.beesmas
  faceCfg = Atlas.Config.face
  miscCfg = Atlas.Config.misc

  -- Section: Farming
  section = Atlas.UI.AddSection("Farming", tab)
  farmingUI.farmingfolder = section
  v20 = function(p1, p2)
    if p2 ~= p1 then
      if Atlas.TaskManager.task1 and not (Atlas.TaskManager.task1.name ~= "setfield") then
        Atlas.TaskManager.context.cancelled = true
        return
      else
        return
      end
    else
      return
    end
  end
  farmingUI.field1 = Atlas.UI.AddDropdown("Field 1", section, Atlas.State.FieldTokens, true, v20, v13, "field1", { Field = true })
  farmingUI.field2 = Atlas.UI.AddDropdown("Field 2", section, Atlas.State.FieldTokens, true, v20, v13, "field2", { Field = true, Start = "None" })
  farmingUI.field3 = Atlas.UI.AddDropdown("Field 3", section, Atlas.State.FieldTokens, true, v20, v13, "field3", { Field = true, Start = "None" })
  farmingUI.fieldinterval = Atlas.UI.AddSlider("Field Interval (minutes)", section, nil, 1, 60, v13, "fieldinterval", { Left = true })
  k = function(p1)
    if p1 then
      return
    else
      Atlas.TaskManager.context.cancelled = true
      return
    end
  end
  farmingUI.autofarm = Atlas.UI.AddToggle("Autofarm", section, k, v13, "enabled")
  k = function(p1)
    Atlas.TaskManager:Cancel("sprinklers", p1, Atlas.TaskManager.task2, "cancelled2", true)
    return
  end
  farmingUI.sprinklers = Atlas.UI.AddToggle("Auto Sprinkler", section, k, v13, "sprinklers")
  k = function(p1)
    local v27
    if p1 then
      if Atlas.ThreadManager:Get("autodig") then
        if p1 then
          return
        end
      else
        v27 = function()
          local v5
          local COMBAT_DIG_TASKS = {
            ant = true, antchallenge = true, rbc = true, puffshrooms = true, sprouts = true,
            mondo = true, vicious = true, snail = true, stumpsnail = true, crab = true,
            windy = true, tunnelbear = true, kingbeetle = true, mob = true, mobs = true,
            snowbear = true, roboparty = true, stickbug = true,
          }
          v5 = Atlas.Modules.LocalCollect
          while Atlas.Services.RunService.Heartbeat:Wait() do
            if Atlas.State.IsRunning and not Atlas.State.DigPaused then
              local inField = Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= nil
              local tName = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
              if inField or (tName and COMBAT_DIG_TASKS[tName]) then
                pcall(Atlas.ClientStatCache, v5)
                task.wait(0.1)
              end
            end
          end
          return
        end
        Atlas.ThreadManager:Add("autodig", v27)
        return
      end
    end
    Atlas.ThreadManager:Cancel("autodig")
    return
  end
  farmingUI.autodig = Atlas.UI.AddToggle("Auto Dig", section, k, v13, "autodig")
  Atlas.UI.Controls.ToggleFolder(section, true)

  -- Section: Farm Settings
  section = Atlas.UI.AddSection("Farm Settings", tab)
  k = (function(_c1_1)
    return function(p1)
      if p1 or _c1_1.flames then
        return
      else
        Atlas.TaskManager.tasks.flames = nil
        return
      end
    end
  end)(v13)
  farmingUI.scorching = Atlas.UI.AddToggle("Auto Scorching Star", section, k, v13, "scorching")
  farmingUI.scorchingscore = Atlas.UI.AddSlider("Maximum Scorching Score", section, nil, 0, 250, v13, "scorchingscore", { Left = true })
  k = function(p1)
    local v2, v4
    v2 = Atlas.TaskManager.tasks
    if p1 then
      v4 = p1
    end
    v2.xflamelineup = v4
    Atlas.ConnectionManager.passives(p1)
    return
  end
  farmingUI.xflame = Atlas.UI.AddToggle("Auto Line Up X-Flame (When >= 18)", section, k, v13, "xflame")
  farmingUI.xflametokens = Atlas.UI.AddSlider("Minimum Scorching Tokens To Line Up", section, nil, 0, 29, v13, "xflametokens", { Left = true })
  k = (function(_c1_1)
    return function(p1)
      if p1 or _c1_1.bubbles then
        return
      else
        Atlas.TaskManager.tasks.bubbles = nil
        return
      end
    end
  end)(v13)
  farmingUI.pop = Atlas.UI.AddToggle("Auto Pop Star", section, k, v13, "pop")
  farmingUI.gummy = Atlas.UI.AddToggle("Auto Gummy Star", section, nil, v13, "gummy")
  k = function(p1)
    Atlas.ConnectionManager.blooms(p1)
    Atlas.State.Timers.petals()
    return
  end
  farmingUI.blooms = Atlas.UI.AddToggle("Farm Blooms", section, k, v13, "blooms")
  farmingUI.petals = Atlas.UI.AddToggle("Farm Petals", section, Atlas.State.Timers.petals, v13, "petals")
  k = (function(_c1_1)
    return function(p1)
      if p1 or _c1_1.pop then
        return
      else
        Atlas.TaskManager.tasks.bubbles = nil
        return
      end
    end
  end)(v13)
  farmingUI.bubbles = Atlas.UI.AddToggle("Farm Bubbles", section, k, v13, "bubbles")
  k = function(p1)
    if p1 then
      return
    else
      Atlas.TaskManager.tasks.coconuts = nil
      return
    end
  end
  farmingUI.coconuts = Atlas.UI.AddToggle("Farm Coconuts", section, k, v13, "coconuts")
  k = function(p1)
    if p1 then
      return
    else
      Atlas.TaskManager.tasks.combococonut = nil
      return
    end
  end
  farmingUI.combococonuts = Atlas.UI.AddToggle("Farm Combo Coconuts", section, k, v13, "combococonuts")
  farmingUI.combofield = Atlas.UI.AddToggle("Change Field (Alt)", section, nil, v13, "combofield", { Icon = "rbxassetid://10709812485" })
  farmingUI.comboamount = Atlas.UI.AddSlider("Maximum Combo Amount", section, nil, 1, 100, v13, "comboamount", { Left = true })
  Atlas.UI.AddLabel("Set this to 100 to always farm", section)
  k = function(p1)
    Atlas.ConnectionManager.duped(p1)
    Atlas.ConnectionManager.marks(p1)
    return
  end
  farmingUI.dupedtokens = Atlas.UI.AddToggle("Farm Duped Tokens", section, k, v13, "dupedtokens")
  farmingUI.smileyboosts = Atlas.UI.AddToggle("Require Boosts For Smiley", section, nil, v13, "smileyboosts")
  _R[65]("Configure Boosts", "Boosts Required For Smiley", section, v13, "smileyboosts2", _toU32(0 --[[vm_key_m]] + 3164256197))
  k = (function(_c1_1)
    return function(p1)
      if p1 or _c1_1.scorching then
        return
      else
        Atlas.TaskManager.tasks.flames = nil
        return
      end
    end
  end)(v13)
  farmingUI.flames = Atlas.UI.AddToggle("Farm Fires", section, k, v13, "flames")
  farmingUI.fuzzbombs = Atlas.UI.AddToggle("Farm Fuzz Bombs", section, nil, v13, "fuzzbombs")
  farmingUI.leaves = Atlas.UI.AddToggle("Farm Leaves", section, Atlas.ConnectionManager.flowers, v13, "leaves")
  k = (function(_c1_1)
    return function(p1)
      _c1_1:task(p1)
      Atlas.ConnectionManager.marks(p1)
      return
    end
  end)(_R[144])
  farmingUI.marks = Atlas.UI.AddToggle("Farm Marks", section, k, v13, "marks")
  k = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 or (_c1_1.precisemark or _c1_2.precisestand) then
        return
      else
        Atlas.TaskManager.tasks.precise = nil
        return
      end
    end
  end)(v13, convertCfg)
  farmingUI.precise = Atlas.UI.AddToggle("Farm Precise", section, k, v13, "precise")
  k = (function(_c1_1, _c1_2)
    return function(p1)
      if not (p1 or (_c1_1.precise or _c1_2.precisestand)) then
        Atlas.TaskManager.tasks.precise = nil
      end
      Atlas.ConnectionManager.marks(p1)
      return
    end
  end)(v13, convertCfg)
  farmingUI.precisemark = Atlas.UI.AddToggle("Farm Precise Mark", section, k, v13, "precisemark")
  farmingUI.precisemarkstand = Atlas.UI.AddToggle("Stand In Mark To Build Scorching Boost Tokens", section, nil, v13, "precisemarkstand", { Icon = "rbxassetid://10709812485" })
  k = function(p1)
    if p1 then
      return
    else
      Atlas.TaskManager.tasks.showers = nil
      return
    end
  end
  farmingUI.showers = Atlas.UI.AddToggle("Farm Showers", section, k, v13, "showers")
  farmingUI.clouds = Atlas.UI.AddToggle("Farm Under Clouds", section, Atlas.ConnectionManager.clouds, v13, "clouds")
  k = (function(_c1_1)
    return function(p1)
      Atlas.ConnectionManager.balloons(p1)
      _c1_1:task(p1)
      return
    end
  end)(_R[144])
  farmingUI.balloons = Atlas.UI.AddToggle("Farm Under Balloons", section, k, v13, "balloons")
  farmingUI.ignorehoney = Atlas.UI.AddToggle("Ignore Honey Tokens", section, nil, v13, "ignorehoney")
  v9 = {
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
  section2 = {
    Snowflake = "6087969886",
    ["Gingerbread Bear"] = "6077173317",
    ["Sunflower Seed"] = "1952682401",
    Strawberry = "1952679735",
    Pineapple = "1952681305",
    Blueberry = "1952680613",
    Coconut = "1952681863",
    Neonberry = "6087992633",
    Bitterberry = "6087985073",
    Honey = "1952683491",
  }
  v25 = {}
  for _f_18, _f_19 in pairs(v9) do
    k = _f_18
    v = _f_19
    v25[k] = v
  end
  for _f_21, _f_22 in pairs(section2) do
    k2 = _f_21
    v2 = _f_22
    v25[k2] = v2
  end
  Atlas.UI.AddLabel("Some tokens like inspire are enabled by default", section)
  k2 = (function(_c1_1, _c1_2)
    return function(p1)
      local k, v, k2, v2
      for k, v in pairs(_c1_1) do
        k2 = Atlas.State.WorldObjects.autofarm
        if p1 then
          v2 = p1[k]
          if v2 then
            v2 = true
            if not v2 then
              v2 = nil
            end
          else
            v2 = nil
          end
        else
          v2 = p1
          if v2 then
            v2 = true
            if not v2 then
              v2 = nil
            end
          else
            v2 = nil
          end
        end
        k2[v] = v2
      end
      for k2, v2 in pairs(_c1_2) do
        k = k2 == "Neonberry"
        if k or k2 == "Bitterberry" then
          k = Atlas.State.WorldObjects.autofarm
          if p1 then
            v = p1[k2]
            if v then
              v = true
              if not v then
                v = nil
              end
            else
              v = nil
            end
          else
            v = p1
            if v then
              v = true
              if not v then
                v = nil
              end
            else
              v = nil
            end
          end
          k[v2] = v
        elseif p1 and p1[k2] then
          Atlas.State.WorldObjects.autofarm[v2] = true
          Atlas.State.WorldObjects.sprout[v2] = true
        else
          Atlas.State.WorldObjects.autofarm[v2] = nil
          Atlas.State.WorldObjects.sprout[v2] = nil
        end
      end
      return
    end
  end)(v9, section2)
  farmingUI.priority = Atlas.UI.AddDropdown("Priority Tokens", section, v25, true, k2, v13, "priority", { Multiple = true })
  k2 = (function(_c1_1)
    return function(p1)
      local k, v, v5, v6
      for k, v in pairs(_c1_1) do
        v5 = Atlas.State.WorldObjects.duped
        if p1 then
          v6 = p1[k]
          if v6 then
            v6 = true
            if not v6 then
              v6 = nil
            end
          else
            v6 = nil
          end
        else
          v6 = p1
          if v6 then
            v6 = true
            if not v6 then
              v6 = nil
            end
          else
            v6 = nil
          end
        end
        v5[v] = v6
      end
      return
    end
  end)(v9)
  farmingUI.dupedtokens2 = Atlas.UI.AddDropdown("Allowed Duped Tokens", section, v9, true, k2, v13, "dupedtokens2", { Multiple = true })
  farmingUI.sprinklerpos = Atlas.UI.AddDropdown("Sprinkler Position", section, { "Top", "Center", "Bottom" }, nil, nil, v13, "sprinklerpos")
  k = function()
    Atlas.TaskManager:Cancel("convert", true, Atlas.TaskManager.task2, "cancelled")
    return
  end

  -- Section: Convert Settings
  section = Atlas.UI.AddSection("Convert Settings", tab)
  farmingUI.honey = Atlas.UI.AddToggle("Convert Honey", section, k, convertCfg, "honey")
  farmingUI.honeyat = Atlas.UI.AddSlider("Convert Honey At", section, k, 1, 100, convertCfg, "honeyat", { Left = true })
  farmingUI.balloon = Atlas.UI.AddToggle("Convert Hive Balloon", section, k, convertCfg, "balloon")
  farmingUI.balloonat = Atlas.UI.AddSlider("Convert Balloon At (blessing minutes)", section, k, 5, 55, convertCfg, "balloonat", { Left = true })
  farmingUI.wait = Atlas.UI.AddToggle("Wait Before Converting", section, nil, convertCfg, "wait")
  farmingUI.waittime = Atlas.UI.AddSlider("Time To Wait (seconds)", section, nil, 1, 60, convertCfg, "waittime", { Left = true })
  k = (function(_c1_1)
    return function(p1)
      if p1 or (_c1_1.precise or _c1_1.precisemark) then
        return
      else
        Atlas.TaskManager:Cancel("precise", nil, Atlas.TaskManager.task2, "cancelled2", true)
        return
      end
    end
  end)(v13)
  farmingUI.precisestand = Atlas.UI.AddToggle("Stand In Precise Crosshair", section, k, convertCfg, "precisestand")
  farmingUI.precisestandat = Atlas.UI.AddSlider("Stand In Precise Crosshair At", section, nil, 1, 100, convertCfg, "precisestandat", { Left = true })
  farmingUI.coconut = Atlas.UI.AddToggle("Use Coconut To Convert", section, nil, convertCfg, "coconut")
  farmingUI.coconutat = Atlas.UI.AddSlider("Use Coconut At Percentage", section, nil, 1, 100, convertCfg, "coconutat", { Left = true })
  if Atlas.State.IsBeesmas then
    farmingUI.snowflake = Atlas.UI.AddToggle("Use Snowflake To Convert", section, nil, beesmasCfg, "snowflake")
    farmingUI.snowflakeat = Atlas.UI.AddSlider("Use Snowflake At Percentage", section, nil, 1, 100, beesmasCfg, "snowflakeat", { Left = true })
  end
  farmingUI.instant = Atlas.UI.AddToggle("Instant Convert", section, nil, convertCfg, "instant")
  section2 = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }
  if _R[74] then
    if type(convertCfg.instants) == "table" then
      convertCfg.instants["Honey Wreath"] = nil
    end
    table.remove(section2, 1)
  end
  farmingUI.instants = Atlas.UI.AddDropdown("Instant Convert Type", section, section2, nil, nil, convertCfg, "instants", { Multiple = true, Width = 250 })
  farmingUI.honeymask = Atlas.UI.AddToggle("Auto Honey Mask For Balloon", section, Atlas.State.Timers.mask, convertCfg, "honeymask")
  if Atlas.State.IsBeesmas then
    farmingUI.honeymaskwreath = Atlas.UI.AddToggle("Auto Honey Mask For Honey Wreath", section, Atlas.State.Timers.mask, beesmasCfg, "honeymaskwreath")
  end
  k2 = (function(_c1_1, _c1_2)
    return function(p1)
      local v3, v21, v22, v24
      if Atlas.Player.Character:FindFirstChild(p1) then
        return
      else
        v3 = Atlas.TaskManager
        v22 = v3
        v21 = v3.Cancel
        v24 = _c1_1.honeymask
        if not v24 then
          v24 = _c1_2.honeymaskwreath
        end
        v21(v22, "mask", v24, Atlas.TaskManager.task2, "cancelled")
        return
      end
    end
  end)(convertCfg, beesmasCfg)
  farmingUI.defaultmask = Atlas.UI.AddDropdown("Default Mask", section, {
    "Demon Mask",
    "Diamond Mask",
    "Gummy Mask",
    "Bubble Mask",
    "Fire Mask",
  }, nil, k2, convertCfg, "defaultmask", { Width = 250 })
  farmingUI.balloonbag = Atlas.UI.AddToggle("Convert Balloon When Bag Full", section, nil, convertCfg, "balloonbag")
  farmingUI.balloonbloat = Atlas.UI.AddToggle("Require Max Bubble Bloat", section, nil, convertCfg, "balloonbloat", { Icon = "rbxassetid://10709812485" })
  farmingUI.festivegift = Atlas.UI.AddToggle("Collect Festive Blessing", section, nil, convertCfg, "festivegift")
  farmingUI.convertfield = Atlas.UI.AddToggle("Convert Only When In Field", section, nil, convertCfg, "convertfield")
  if Atlas.State.IsBeesmas then
    farmingUI.coolbreeze = Atlas.UI.AddToggle("Maintain Cool Breeze When Converting", section, nil, beesmasCfg, "coolbreeze")
  end
  farmingUI.enzymes = Atlas.UI.AddToggle("Use Enzymes For Converting Balloon", section, nil, convertCfg, "enzymes")
  farmingUI.resetconvert = Atlas.UI.AddToggle("Reset When Converting", section, nil, convertCfg, "resetconvert")
  onAllowedFields = (function(_c1_1)
    return function()
      local v6, v7, v9
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = _c1_1.guiding
      if v9 then
        v9 = next(Atlas.State.Trackers.guiding)
        if v9 then
          v9 = true
        end
      end
      v6(v7, "guiding", v9, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(v13)

  -- Section: Guiding Star Settings
  section = Atlas.UI.AddSection("Guiding Star Settings", tab)
  k = (function(_c1_1)
    return function(I)
      local Q = I
      if Q then
        local I = ipairs
        for _, E in I(workspace.Particles:GetChildren()) do
          if E.Name == "Guiding Star" then
            Atlas.State.Trackers.guiding[E] = {}
          end
        end
      end
      _c1_1()
    end
  end)(onAllowedFields)
  farmingUI.guiding = Atlas.UI.AddToggle("Farm Guiding Star", section, k, v13, "guiding")
  farmingUI.guidingfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", section, Atlas.State.FieldTokens, true, onAllowedFields, v13, "guidingfieldsbl", { Field = true, Multiple = true, Blacklist = true })

  -- Section: Sprout Settings
  section2 = Atlas.UI.AddSection("Sprout Settings", tab, v14)
  farmingUI.sprouts = Atlas.UI.AddToggle("Farm Sprouts", section2, Atlas.State.Timers.sprouts, sproutsCfg, "enabled")
  farmingUI.fieldsbl2 = Atlas.UI.AddDropdown("Allowed Fields", section2, Atlas.State.FieldTokens, true, Atlas.State.Timers.sprouts, sproutsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.raritybl = Atlas.UI.AddDropdown("Sprout Rarity", section2, {
    "Basic",
    "Rare",
    "Moon",
    "Gummy",
    "Epic+",
  }, nil, Atlas.State.Timers.sprouts, sproutsCfg, "raritybl", { Multiple = true, Blacklist = true })
  farmingUI.plant = Atlas.UI.AddToggle("Auto Plant Sprouts", section2, Atlas.State.Timers.sprouts, sproutsCfg, "plant")
  farmingUI.plantday = Atlas.UI.AddToggle("Day Only", section2, Atlas.State.Timers.sprouts, sproutsCfg, "plantday", { Icon = "rbxassetid://10709812485" })
  farmingUI.plantnight = Atlas.UI.AddToggle("Night Only", section2, Atlas.State.Timers.sprouts, sproutsCfg, "plantnight", { Icon = "rbxassetid://10709812485" })
  farmingUI.collect = Atlas.UI.AddToggle("Collect Tokens", section2, nil, sproutsCfg, "collect")
  v20 = (function(_c1_1, _c1_2)
    return function(p1)
      local v1
      v1 = tonumber(p1)
      if v1 and 0 < v1 then
        _c1_1.sproutsleft.Text = "Amount Left: " .. v1
        _c1_2.amount = v1
        _c1_2.left = v1
        Atlas.Utils.SaveConfig()
        Atlas.State.Timers.sprouts()
        return
      else
        _c1_1.sproutsleft.Text = "Amount Left: ?"
        _c1_2.amount = false
        _c1_2.left = 0
        Atlas.Utils.SaveConfig()
        return
      end
    end
  end)(farmingUI, sproutsCfg)
  farmingUI.amount = Atlas.UI.AddTextBox("Amount To Plant", bit32.bxor(_R[5], 30383050), section2, v20, sproutsCfg, "amount")
  farmingUI.sproutsleft = Atlas.UI.AddLabel("Amount Left: 0?", section2)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Face Settings
  section = Atlas.UI.AddSection("Face Settings", tab)
  k = (function(_c1_1)
    return function(p1)
      Atlas.ConnectionManager.balloons(p1)
      _c1_1(p1)
      return
    end
  end)(_R[110])
  farmingUI.balloons2 = Atlas.UI.AddToggle("Face Balloons During Tidal Surge", section, k, faceCfg, "balloons")
  k = (function(_c1_1)
    return function(p1)
      Atlas.ConnectionManager.balloons(p1)
      _c1_1(p1)
      return
    end
  end)(_R[110])
  farmingUI.gballoons = Atlas.UI.AddToggle("Face Golden Balloons During Tidal Surge", section, k, faceCfg, "gballoons")
  farmingUI.bubbles2 = Atlas.UI.AddToggle("Face Bubbles", section, _R[110], faceCfg, "bubbles")
  farmingUI.gbubbles = Atlas.UI.AddToggle("Face Golden Bubbles", section, _R[110], faceCfg, "gbubbles")
  k = (function(_c1_1)
    return function(p1)
      Atlas.ConnectionManager.blooms(p1)
      _c1_1(p1)
      return
    end
  end)(_R[110])
  farmingUI.blooms2 = Atlas.UI.AddToggle("Face Blooms", section, k, faceCfg, "blooms")
  farmingUI.center = Atlas.UI.AddToggle("Face Center", section, _R[110], faceCfg, "center")
  farmingUI.fires = Atlas.UI.AddToggle("Face Fires", section, _R[110], faceCfg, "fires")
  farmingUI.refresh = Atlas.UI.AddToggle("Refresh Flames", section, nil, faceCfg, "refresh", { FaceFires = true, Icon = "rbxassetid://10709812485" })
  farmingUI.shiftlock = Atlas.UI.AddToggle("Farm With Shift Lock", section, nil, faceCfg, "shiftlock")
  farmingUI.method = Atlas.UI.AddDropdown("Face Method", section, { "Shift Lock", "BodyGyro" }, nil, nil, faceCfg, "method")
  farmingUI.direction = Atlas.UI.AddDropdown("Shift Lock Direction", section, { "North", "East", "South", "West" }, nil, nil, faceCfg, "direction")

  -- Section: Puffshrooms
  section2 = Atlas.UI.AddSection("Puffshrooms", tab, v14)
  farmingUI.puffshrooms = Atlas.UI.AddToggle("Farm Puffshrooms", section2, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "enabled")
  farmingUI.highlvlpriority = Atlas.UI.AddToggle("High Level Priority", section2, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "highlvlpriority")
  farmingUI.maintain = Atlas.UI.AddToggle("Maintain 100x Blessing", section2, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "maintain")
  farmingUI.min = Atlas.UI.AddSlider("Minimum Level", section2, Atlas.State.Timers.puffshrooms, 1, 30, puffshroomsCfg, "min", { Left = true })
  farmingUI.max = Atlas.UI.AddSlider("Maximum Level", section2, Atlas.State.Timers.puffshrooms, 1, 30, puffshroomsCfg, "max", { Left = true })
  farmingUI.mintime = Atlas.UI.AddSlider("Minimum Time (seconds)", section2, Atlas.State.Timers.puffshrooms, 1, 60, puffshroomsCfg, "mintime", { Left = true })
  farmingUI.rarity = Atlas.UI.AddDropdown("Minimum Rarity", section2, { "Common", "Rare", "Epic" }, nil, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "rarity")
  farmingUI.fieldsbl = Atlas.UI.AddDropdown("Allowed Fields", section2, Atlas.State.FieldTokens, true, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.priorityfields = Atlas.UI.AddDropdown("Priority Fields", section2, Atlas.State.FieldTokens, true, Atlas.State.Timers.puffshrooms, puffshroomsCfg, "priorityfields", { Field = true, Multiple = true })

  -- Section: Follow Player
  section2 = Atlas.UI.AddSection("Follow Player", tab, v14)
  Atlas.UI.AddLabel("This will not work if hide other players is enabled", section2)
  k2 = function(p1)
    local v2, v3, v4, v12, v13, v16, v17, v18
    Atlas.State.Gates.followfield = nil
    Atlas.State.Gates.following = v13
    Atlas.State.Gates.followed = v12
    v2 = Atlas.TaskManager.tasks
    if p1 and p1 ~= "None" then
      v4 = true
    end
    v2.follow = v4
    if Atlas.Net.MainSocket then
      if p1 then
        v3 = p1 ~= "None"
        if v3 then
          v3 = Atlas.Services.Players:FindFirstChild(p1)
        end
      else
        v3 = p1
      end
      v4 = Atlas.Services.HttpService
      v17 = v4
      v2 = v4.JSONEncode
      v18 = { type = "follow" }
      if p1 and p1 ~= "None" and v3 then
        v3 = v3.UserId
        if not v3 then
          v3 = nil
        end
      else
        v3 = nil
      end
      v18.data = v3
      v16 = v2(v17, v18)
      Atlas.Net.MainSocket:Send(v16)
      return
    else
      return
    end
  end
  farmingUI.follow = Atlas.UI.AddDropdown("Follow Player", section2, "Players", nil, k2, miscCfg, "follow", { Start = "None" })
  k2 = (function(_c1_1)
    return function()
      Atlas.State.Gates.followfield = nil
      Atlas.TaskManager:Cancel("follow", _c1_1.follow, Atlas.TaskManager.task1, "cancelled")
      return
    end
  end)(miscCfg)
  farmingUI.followfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", section2, Atlas.State.FieldTokens, true, k2, miscCfg, "followfieldsbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.sprinkleronly = Atlas.UI.AddToggle("Place Sprinkler Only", section2, k2, miscCfg, "sprinkleronly")

  -- Section: Badges
  section2 = Atlas.UI.AddSection("Badges", tab, v14)
  farmingUI.badges = Atlas.UI.AddToggle("Farm Badges", section2, Atlas.State.Timers.badges, v13, "badges")
  farmingUI.badgesbl = Atlas.UI.AddDropdown("Allowed Badges", section2, Atlas.State.FieldTokens, true, Atlas.State.Timers.badges, v13, "badgesbl", { Field = true, Multiple = true, Blacklist = true })
  farmingUI.badgesp = Atlas.UI.AddDropdown("Priority", section2, { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, nil, Atlas.State.Timers.badges, v13, "badgesp")
  farmingUI.badgesclaim = Atlas.UI.AddToggle("Auto Claim Badges", section2, Atlas.State.Timers.badgesclaim, v13, "badgesclaim")
  return
end
