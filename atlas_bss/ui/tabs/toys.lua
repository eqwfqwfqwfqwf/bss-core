-- ============================================================================
-- Atlas BSS :: ui/tabs/toys.lua
-- UI Tab 6: Toys & Hive (Boosters, Beesmas, Gummy Beacon, Dispensers, Memory Matches, Wind Shrine, Stickers, Hive)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv, _newCell, _prepGenIter = _RT._toU32, _RT._openUpv, _RT._closeUpv, _RT._newCell, _RT._prepGenIter
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end

  local section, v9, tab, v13, v14, section2, v17, v18, toysCfg, v21, v23, v24
  local v25, v26, v27, beesmasCfg, v31, dispensersCfg, memorymatchCfg, onFeedType, i, i2, item, i3
  local item2, i4, item3, k, v, miscCfg, amuletCfg, hiveCfg, toysUI
  toysUI = {}
  Atlas.UI.Elements.toys = toysUI
  tab, v13, v14 = Atlas.UI.AddTab("Toys", 0 --[[vm_key_m]] + 530969177, "rbxassetid://10747361919", true)
  dispensersCfg = Atlas.Config.dispensers
  memorymatchCfg = Atlas.Config.memorymatch
  v13 = Atlas.Config.boosters
  beesmasCfg = Atlas.Config.beesmas
  amuletCfg = Atlas.Config.amulet
  miscCfg = Atlas.Config.misc
  toysCfg = Atlas.Config.toys
  hiveCfg = Atlas.Config.hive

  -- Section: Toys
  section = Atlas.UI.AddSection("Toys", tab)
  v18 = function(p1)
    Atlas.State.Timers.toys("toggle", p1)
    return
  end
  toysUI.enabled = Atlas.UI.AddToggle("Auto Toys", section, v18, toysCfg, "enabled")
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      _c1_1.intwhitelist.Instance.Visible = not p1
      Atlas.UI.Controls.RefreshFolder(_c1_2)
      return
    end
  end)(toysUI, section)
  toysUI.interrupt = Atlas.UI.AddToggle("Allow Gather Interrupt", section, v18, toysCfg, "interrupt", { Tooltip = "If to stop farming when planters\nor other things are ready" })
  toysUI.intwhitelist = Atlas.UI.AddDropdown("Gather Interrupt Whitelist", section, { "Combat", "Planters", "Quests", "Toys" }, nil, nil, toysCfg, "intwhitelist", { Multiple = true, Width = 250 })
  Atlas.UI.Controls.ToggleFolder(section, true)

  -- Section: Miscellaneous
  section2 = Atlas.UI.AddSection("Miscellaneous", tab, v14)
  section = {}
  _R[40] = section
  _R[40][1] = { "Auto Honeystorm", "honeystorm" }
  _R[40][2] = { "Auto Wealth Clock", "wealthclock" }
  _R[40][3] = { "Auto Sprout Summoner", "sproutsummoner" }
  _R[40][4] = { "Auto Meteor Shower", "meteor", "Mythic Meteor Shower" }
  for _f_39, _f_40 in ipairs(section) do
    i = _f_39
    _R[40] = _f_40
    v21 = _R[40][1]
    v25 = _R[40][2]
    section = _R[40][3]
    v23 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
      return function(p1)
        local v4, v8
        v8 = Atlas.State.Timers.toys
        v4 = _c1_1
        if not _c1_1 then
          v4 = string.sub(_c1_2, 6)
        end
        v8(v4, p1)
        if p1 and not _c1_3.enabled then
          Atlas.UI.Controls.ToggleSwitch(_c1_4.enabled, true)
          return
        else
          return
        end
      end
    end)(section, v21, toysCfg, toysUI)
    v26 = v21 == "Auto Meteor Shower"
    if v26 then
      v26 = { Cannon = true }
      if not v26 then
        v26 = nil
      end
    else
      v26 = nil
    end
    toysUI[v25] = Atlas.UI.AddToggle(v21, section2, v23, toysCfg, v25, v26)
  end
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Boosters
  section = Atlas.UI.AddSection("Boosters", tab)
  v23 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.boosters(p1)
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.boosters = Atlas.UI.AddToggle("Auto Boosters", section, v23, v13, "enabled")
  toysUI.required = Atlas.UI.AddToggle("Require Field Booster", section, Atlas.State.Timers.boosters, v13, "required", { Tooltip = "Requires a field booster before using\nany other boosters" })
  toysUI.fieldsbl = Atlas.UI.AddDropdown("Allowed Fields", section, Atlas.State.FieldTokens, true, Atlas.State.Timers.boosters, v13, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  toysUI.allowed = Atlas.UI.AddDropdown("Allowed Boosters", section, {
    "Field Booster",
    "Blue Field Booster",
    "Red Field Booster",
    "Loaded Dice",
    "Smooth Dice",
    "Field Dice",
    "Glitter",
  }, nil, Atlas.State.Timers.boosters, v13, "allowed", { Multiple = true })
  toysUI.min = Atlas.UI.AddSlider("Minimum Field Boost To Farm", section, Atlas.State.Timers.boosters, 1, 4, v13, "min", { Left = true })
  toysUI.wanted = Atlas.UI.AddSlider("Wanted Field Boost", section, Atlas.State.Timers.boosters, 1, 4, v13, "wanted", { Left = true })
  toysUI.dicetime = Atlas.UI.AddSlider("Min Time Left To Roll Dice", section, Atlas.State.Timers.boosters, 0, 120, v13, "dicetime", { Left = true })
  if Atlas.State.IsBeesmas then

    -- Section: Beesmas
    section2 = Atlas.UI.AddSection("Beesmas", tab, v14)
    section = {}
    item = section
    item[1] = { "Auto Beesmas Feast", "beesmasfeast" }
    item[2] = { "Auto Candles", "candles", "Honeyday Candles" }
    item[3] = { "Auto Gingerbread House", "gingerbreadhouse" }
    item[4] = { "Auto Onett's Lid Art", "onettlidart" }
    item[5] = { "Auto Samovar", "samovar" }
    item[6] = { "Auto Stockings", "stockings" }
    item[7] = { "Auto Snow Machine", "snowmachine" }
    for _f_42, _f_43 in ipairs(section) do
      i2 = _f_42
      item = _f_43
      v21 = item[1]
      v25 = item[2]
      section = item[3]
      v23 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
        return function(p1)
          local v6, v10
          v10 = Atlas.State.Timers.toys
          v6 = _c1_1
          if not _c1_1 then
            v6 = string.sub(_c1_2, 6)
          end
          v10(v6, p1)
          if p1 and not _c1_3.enabled then
            Atlas.UI.Controls.ToggleSwitch(_c1_4.enabled, true)
            return
          else
            return
          end
        end
      end)(section, v21, toysCfg, toysUI)
      toysUI[v25] = Atlas.UI.AddToggle(v21, section2, v23, beesmasCfg, v25)
    end
    v23 = function()
      local toysFolder = workspace:FindFirstChild("Toys")
      local gbHouse = toysFolder and toysFolder:FindFirstChild("Gingerbread House")
      local cdObj = gbHouse and gbHouse:FindFirstChild("PlaytimeCooldown")
      if not gbHouse or not cdObj or type(cdObj.Value) ~= "number" or cdObj.Value <= 0 then
        Atlas.UI.Notify("Gingerbread House", "0")
        return
      end
      local okT, v2, v3 = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, gbHouse)
      if okT and v2 and v3 ~= "Red" then
        local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okS and type(stats) == "table" then
          local okP, totalPlay = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.GetTotalPlaytime, stats, true)
          totalPlay = (okP and type(totalPlay) == "number") and totalPlay or 0
          local gbPlay = (type(stats.SystemTimes) == "table" and tonumber(stats.SystemTimes.GingerbreadPlaytime)) or totalPlay
          local gbcRem = (type(stats.Totals) == "table" and tonumber(stats.Totals.GBCRem)) or 0
          local totalAmt = (totalPlay - gbPlay + 10) / cdObj.Value + gbcRem
          local count = math.floor(totalAmt)
          local nextMins = math.max(0, math.floor((1 - (totalAmt - count)) * cdObj.Value / 60))
          Atlas.UI.Notify("Gingerbread House", "Amount: " .. tostring(math.max(count, 1)) .. "\nTime For Next: " .. tostring(nextMins) .. "mins")
          return
        end
      end
      Atlas.UI.Notify("Gingerbread House", "0")
    end
    Atlas.UI.AddButton("Check Gingerbread House", section2, v23)
    if Atlas.State.IsBeesmas then
      v23 = (function(_c1_1)
        return function()
          local v6, v7, v9
          v9 = Atlas.TaskManager
          v7 = v9
          v6 = v9.Cancel
          v9 = _c1_1.gummybeacon
          if v9 then
            v9 = Atlas.State.Trackers.gummybeacon
          end
          v6(v7, "gummybeacon", v9, Atlas.TaskManager.task1, "cancelled", true)
          return
        end
      end)(beesmasCfg)

      -- Section: Gummy Beacon
      section2 = Atlas.UI.AddSection("Gummy Beacon", tab, v14)
      toysUI.gummybeacon = Atlas.UI.AddToggle("Auto Gummy Beacon", section2, v23, beesmasCfg, "gummybeacon")
      v27 = function(p1)
        Atlas.State.Timers.toys("Gummy Beacon", p1)
        return
      end
      toysUI.gummybeacon2 = Atlas.UI.AddToggle("Auto Activate", section2, v27, beesmasCfg, "gummybeacon2")
      toysUI.gummybeacon3 = Atlas.UI.AddDropdown("Allowed Fields", section2, Atlas.State.FieldTokens, true, v23, beesmasCfg, "gummybeacon3", { Field = true, Multiple = true, Blacklist = true })
    end
  end

  -- Section: Dispensers
  v13 = Atlas.UI.AddSection("Dispensers", tab)
  section = {}
  item2 = section
  item2[1] = {
    "Auto Blueberry Dispenser",
    "blueberry",
    { Group = true },
  }
  item2[2] = {
    "Auto Honey Dispenser",
    "honey",
    { Group = true },
  }
  item2[3] = {
    "Auto Strawberry Dispenser",
    "strawberry",
    { Group = true },
  }
  item2[4] = {
    "Auto Treat Dispenser",
    "treat",
    { Group = true },
  }
  item2[5] = { "Auto Coconut Dispenser", "coconut" }
  item2[6] = { "Auto Ant Pass Dispenser", "antpass" }
  item2[7] = { "Auto Robo Pass Dispenser", "robopass" }
  item2[8] = {
    "Auto Royal Jelly Dispenser",
    "royaljelly",
    { Cannon = true },
  }
  item2[9] = { "Auto Glue Dispenser", "glue" }
  for _f_45, _f_46 in ipairs(section) do
    i3 = _f_45
    item2 = _f_46
    v21 = item2[1]
    v25 = item2[2]
    v23 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
      return function(p1)
        local v1, v2, v9
        v1 = string.sub(_c1_1, 6)
        v9 = Atlas.State.Timers.toys
        if string.find(_c1_2, "pass", 1, true) or not (_c1_2 ~= "royaljelly") then
          v2 = "Free " .. v1
          if not v2 then
            v2 = v1
          end
        else
          v2 = v1
        end
        v9(v2, p1)
        if p1 and not _c1_3.enabled then
          Atlas.UI.Controls.ToggleSwitch(_c1_4.enabled, true)
          return
        else
          return
        end
      end
    end)(v21, v25, toysCfg, toysUI)
    toysUI[v25] = Atlas.UI.AddToggle(v21, v13, v23, dispensersCfg, v25, item2[3])
  end
  v23 = {
    Treat = "2028574353",
    ["Sunflower Seed"] = "1952682401",
    Strawberry = "1952740625",
    Pineapple = "1952796032",
    Blueberry = "2028453802",
    Coconut = "3012679515",
    Gumdrops = "1838129169",
    ["Field Dice"] = "2863468407",
    ["Jelly Beans"] = "3080740120",
    ["Moon Charm"] = "2306224708",
    ["Royal Jelly"] = "1471882621",
  }

  -- Section: Memory Match
  v13 = Atlas.UI.AddSection("Memory Match", tab)
  v25 = (function(_c1_1, _c1_2)
    return function(p1)
      if type(_c1_1) ~= "table" or type(_c1_1.blacklist) ~= "table" then
        return
      end
      local tbl = type(p1) == "table" and p1 or nil
      for k, v in pairs(_c1_2) do
        _c1_1.blacklist[v] = (tbl and tbl[k]) and true or nil
      end
    end
  end)(Atlas.Features.MemoryMatch, v23)
  toysUI.blacklist = Atlas.UI.AddDropdown("Blacklisted Items", v13, v23, true, v25, memorymatchCfg, "blacklist", { Multiple = true, Width = 250 })
  section = {}
  item3 = section
  item3[1] = { "Auto Memory Match", "basic" }
  item3[2] = { "Auto Mega Memory Match", "mega" }
  item3[3] = { "Auto Night Memory Match", "night" }
  item3[4] = { "Auto Extreme Memory Match", "extreme" }
  for _f_48, _f_49 in ipairs(section) do
    i4 = _f_48
    item3 = _f_49
    v25 = item3[1]
    _R[29] = item3[2]
    v27 = (function(_c1_1, _c1_2, _c1_3)
      return function(p1)
        Atlas.State.Timers.toys(string.sub(_c1_1, 6), p1)
        if p1 and not _c1_2.enabled then
          Atlas.UI.Controls.ToggleSwitch(_c1_3.enabled, true)
          return
        else
          return
        end
      end
    end)(v25, toysCfg, toysUI)
    toysUI[_R[29]] = Atlas.UI.AddToggle(v25, v13, v27, memorymatchCfg, _R[29])
  end
  if Atlas.State.IsBeesmas then
    v27 = (function(_c1_1, _c1_2)
      return function(p1)
        Atlas.State.Timers.toys("Winter Memory Match", p1)
        if p1 and not _c1_1.enabled then
          Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
          return
        else
          return
        end
      end
    end)(toysCfg, toysUI)
    toysUI.wintermm = Atlas.UI.AddToggle("Auto Winter Memory Match", v13, v27, beesmasCfg, "wintermm")
  end

  -- Section: Wind Shrine
  section = Atlas.UI.AddSection("Wind Shrine", tab)
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.windshrine()
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.windshrine = Atlas.UI.AddToggle("Auto Wind Shrine", section, v18, toysCfg, "windshrine")
  v18 = (function(_c1_1)
    return function()
      Atlas.TaskManager:Cancel("fieldwinds", _c1_1.farmwinds, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(toysCfg)
  toysUI.farmwinds = Atlas.UI.AddToggle("Farm Winds", section, v18, toysCfg, "farmwinds")
  toysUI.windsfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", section, Atlas.State.FieldTokens, true, v18, toysCfg, "windsfieldsbl", { Field = true, Multiple = true, Blacklist = true })
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
      if type(eggTypes) ~= "table" or type(p1) ~= "string" or p1 == "" then
        return
      end
      local exact = eggTypes[p1]
      if type(exact) == "table" and exact.DonatableToWindShrine then
        Atlas.State.Timers.windshrine()
        return
      end
      local query = string.lower(p1)
      local bestScore = -1
      local bestKey = nil
      for k, v in pairs(eggTypes) do
        if type(v) == "table" and v.DonatableToWindShrine then
          local kLower = string.lower(tostring(k))
          local dStr = tostring(v.DisplayName or k)
          local dLower = string.lower(dStr)
          local score = 0
          if kLower == query or dLower == query then
            score = 100
          elseif string.sub(kLower, 1, #query) == query or string.sub(dLower, 1, #query) == query then
            score = 50
          elseif string.find(kLower, query, 1, true) or string.find(dLower, query, 1, true) then
            score = 10
          end
          if score > 0 then
            score = score - math.min(#tostring(k), #dStr) / 100
            if score > bestScore then
              bestScore = score
              bestKey = k
            end
          end
        end
      end
      if bestKey then
        _c1_1.shrineitem = bestKey
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
        if _c1_2.shrineitem and _c1_2.shrineitem.Instance then
          _c1_2.shrineitem.Instance.Text = bestKey
        end
        Atlas.State.Timers.windshrine()
      end
    end
  end)(toysCfg, toysUI)
  toysUI.shrineitem = Atlas.UI.AddTextBox("Item Name", bit32.bxor(_R[1], 675964173), section, v24, toysCfg, "shrineitem", { Size = 200 })
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      local n = tonumber(p1)
      local clamped
      if not n or n ~= n or math.abs(n) == math.huge or n < 1 then
        clamped = 1
      elseif n > 500 then
        clamped = 500
      else
        clamped = math.floor(n)
      end
      if clamped ~= p1 then
        _c1_2.shrineamount = clamped
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
        Atlas.UI.Controls.SetTextBox(_c1_1.shrineamount, clamped)
        return
      end
      if _c1_2.shrineamount ~= clamped then
        _c1_2.shrineamount = clamped
      end
      Atlas.State.Timers.windshrine()
    end
  end)(toysUI, toysCfg)
  toysUI.shrineamount = Atlas.UI.AddTextBox("Amount", _toU32(0 --[[vm_key_Dp]] - 4148466745), section, v24, toysCfg, "shrineamount", { Size = 200, Number = true })
  v18 = function()
    local ok, favor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "WindShrine", "WindyFavor" })
    local formatted = (ok and type(favor) == "number") and (Atlas.Utils.FormatNumber(favor) or tostring(favor)) or "0"
    Atlas.UI.Notify("Wind Shrine Favour", "Favour: " .. tostring(formatted))
  end
  Atlas.UI.AddButton("Check Favour", section, v18)

  -- Section: Materials
  section = Atlas.UI.AddSection("Materials", tab)
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      local v1, v3
      v1 = Atlas.TaskManager.tasks
      if p1 then
        v3 = p1
      else
        v3 = nil
      end
      v1.materials = v3
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.materials = Atlas.UI.AddToggle("Auto Materials", section, v18, toysCfg, "materials")
  _R[65]("Configure Materials", "Materials", section, toysCfg, "materials2", bit32.bxor(_R[1], 996423755))

  -- Section: Stickers
  section = Atlas.UI.AddSection("Stickers", tab)
  _R[8] = nil
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.stacker()
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.stacker = Atlas.UI.AddToggle("Auto Sticker Stacker", section, v18, toysCfg, "stacker")
  toysUI.tickets = Atlas.UI.AddToggle("Use Tickets If No Sticker", section, Atlas.State.Timers.stacker, toysCfg, "tickets")
  _R[65]("Configure Stickers", "Stacker Stickers", section, toysCfg, "stickers1", 0 --[[vm_key_Dp]] + 363185805)
  toysUI.discard = Atlas.UI.AddToggle("Auto Discard Stickers", section, _R[111], toysCfg, "discard")
  _R[65]("Configure Stickers", "Discard Stickers", section, toysCfg, "stickers2", 0 --[[vm_key_m]] - 1057640739)
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.toys("Sticker Printer", p1)
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.printer = Atlas.UI.AddToggle("Auto Sticker Printer", section, v18, toysCfg, "printer")
  v31 = {}
  _R[40] = "Gifted Diamond Egg"
  v31[1] = "Basic Egg"
  v31[2] = "Silver Egg"
  v31[3] = "Gold Egg"
  v31[4] = "Diamond Egg"
  v31[5] = "Mythic Egg"
  v31[6] = "Star Egg"
  v31[7] = "Gifted Silver Egg"
  v31[8] = "Gifted Gold Egg"
  v31[9] = _R[40]
  v31[10] = "Gifted Mythic Egg"
  v25 = (function(_c1_1)
    return function()
      if _c1_1.printer then
        Atlas.State.Timers.toys("Sticker Printer", false)
        Atlas.State.Timers.toys("Sticker Printer", true)
        return
      else
        return
      end
    end
  end)(toysCfg)
  toysUI.printereggs = Atlas.UI.AddDropdown("Egg Types", section, v31, nil, v25, toysCfg, "printereggs", { Multiple = true })
  v18 = (function(_u1_1, _c1_2)
    return function(p1)
      if p1 and not (_u1_1[1][_u1_1[2]] and not (4 < os.clock() - _u1_1[1][_u1_1[2]])) then
        _u1_1[1][_u1_1[2]] = os.clock()
        Atlas.UI.Controls.ToggleSwitch(_c1_2.hiddenstickers, false, true)
        Atlas.UI.Notify("Hidden Stickers", "This cannot detect how many bees are\nneeded for the zones that stickers are in")
        return
      else
        Atlas.ConnectionManager.hiddenstickers(p1)
        Atlas.TaskManager:Cancel("hiddenstickers", p1, Atlas.TaskManager.task1, "cancelled", true)
        return
      end
    end
  end)(_openUpv(_uv, _R, 8), toysUI)
  toysUI.hiddenstickers = Atlas.UI.AddToggle("Auto Collect Hidden Stickers", section, v18, toysCfg, "hiddenstickers", { Tween = true })
  _closeUpv(_uv, _R, 8)

  -- Section: Dapper Bear Shop
  section2 = Atlas.UI.AddSection("Dapper Bear Shop", tab, v14)
  v23 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.dappershop()
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.bqbuy = Atlas.UI.AddToggle("Auto Buy Beequips", section2, v23, miscCfg, "bqbuy")
  toysUI.dapperslots = Atlas.UI.AddSlider("Allowed Slots", section2, Atlas.State.Timers.dappershop, 1, 5, miscCfg, "dapperslots", { Left = true })
  _R[65]("Beequips To Buy", "BQs To Buy", section2, miscCfg, "bqbuy2", bit32.bxor(_R[5], 316786316))
  v23 = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 then
        if Atlas.ThreadManager:Get("beequipsdel") then
          return
        end
        Atlas.ThreadManager:Add("beequipsdel", function()
          while Atlas.State and Atlas.State.SyncCounter ~= nil do
            if _c1_1.enabled and type(_c1_2.bqdel2) == "table" then
              local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
              if okS and type(stats) == "table" and type(stats.Beequips) == "table" then
                local bqTypes = (Atlas.Modules and Atlas.Modules.BeequipTypes) or {}
                for _, cat in ipairs({ "Storage", "Inbox" }) do
                  local bucket = stats.Beequips[cat]
                  if type(bucket) == "table" then
                    for _, item2 in ipairs(bucket) do
                      if type(item2) == "table" and not item2.W and type(item2.Q) == "number" then
                        local bqType = bqTypes[item2.T]
                        local cfgRow = bqType and _c1_2.bqdel2[bqType.DisplayName]
                        if type(cfgRow) == "table" and cfgRow[1] then
                          local pot = item2.Q * 5
                          local minPot = tonumber(cfgRow[2]) or 0
                          if cfgRow[3] or math.floor(pot) < minPot then
                            Atlas.UI.Console.log("Discarding", bqType.DisplayName, "with", math.round(pot * 10) / 10, "potential")
                            if Atlas.Events and Atlas.Events.BeequipEvent then
                              pcall(function() Atlas.Events.BeequipEvent:FireServer("Discard", { BeequipIDs = item2.IDs }) end)
                            end
                            task.wait(0.25)
                          end
                        end
                      end
                    end
                  end
                end
              end
              task.wait(30)
            else
              task.wait(5)
            end
          end
        end)
        return
      end
      Atlas.ThreadManager:Cancel("beequipsdel")
    end
  end)(toysCfg, miscCfg)
  toysUI.bqdel = Atlas.UI.AddToggle("Auto Delete Beequips", section2, v23, miscCfg, "bqdel")
  _R[65]("Configure Delete", "BQs To Delete", section2, miscCfg, "bqdel2", bit32.bxor(_R[1], 996423755))
  do
    local okBF, bfMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Beequips.BeequipFile) end)
    _R[8] = (okBF and type(bfMod) == "table") and bfMod.FromData or nil
  end
  v9 = {}
  v13 = {}
  _R[16] = nil
  v17 = { Soft = 1, Hard = 2, Caustic = 3, Debug = 5 }
  local function deepEqual(a, b)
    if type(a) ~= type(b) then
      return false
    elseif type(a) ~= "table" then
      return a == b
    end
    for k, v in pairs(a) do
      if not deepEqual(v, b[k]) then
        return false
      end
    end
    for k2, v2 in pairs(b) do
      if not deepEqual(v2, a[k2]) then
        return false
      end
    end
    return true
  end
  _R[40] = deepEqual
  v18 = (function(_c1_1, _u1_2, _c1_3, _c1_4, _c1_5, _c1_6, _c1_7, _c1_8, _c1_9, _c1_10)
    return function(p1, p2)
      if type(p1) ~= "table" or type(p2) ~= "table" then
        return
      end
      if _c1_1.realpot and p1.GeneralInfoGuiBox and p1.GeneralInfoGuiBox:FindFirstChild("BoxQuality") and type(p2.Q) == "number" then
        local v1 = p1.GeneralInfoGuiBox.BoxQuality
        v1.Text = " Potential: " .. tostring(math.round(p2.Q * 5 * 100) / 100)
        if v1:FindFirstChild("TextLabel") then
          v1.TextLabel.Text = ""
        end
        _u1_2[1][_u1_2[2]] = v1
      end
      if _c1_1.waxpredictor and not (type(p2.W) == "table" and #p2.W >= 5) then
        task.spawn(function()
          if type(setthreadidentity) == "function" then
            pcall(setthreadidentity, 8)
          end
          Atlas.Services.RunService.Heartbeat:Wait()
          if Atlas.UI.Templates.waxpredictor then
            pcall(function() Atlas.UI.Templates.waxpredictor:Destroy() end)
            Atlas.UI.Templates.waxpredictor = nil
          end
          local container = p1.Menu and p1.Menu:FindFirstChild("Canvas") or p1.Frame
          if not container then
            return
          end
          if p1.Menu then
            container.AutomaticCanvasSize = Enum.AutomaticSize.Y
          else
            container.AutomaticSize = Enum.AutomaticSize.Y
          end
          local origWaxRow = container:FindFirstChild("BeequipWaxRow")
          if not origWaxRow then
            return
          end
          local beequipWaxRow = origWaxRow:Clone()
          for _, child in ipairs(beequipWaxRow:GetChildren()) do
            if string.find(child.Name, "Wax", 1, true) then
              child:Destroy()
            end
          end
          local frame = Instance.new("Frame")
          frame.AutomaticSize = Enum.AutomaticSize.Y
          frame.BackgroundTransparency = 1
          frame.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
          frame.Position = UDim2.fromOffset(beequipWaxRow.Position.X.Offset, beequipWaxRow.Position.Y.Offset + beequipWaxRow.Size.Y.Offset + 4)
          frame.Parent = container
          Atlas.UI.Templates.waxpredictor = frame
          local flay = Instance.new("UIListLayout")
          flay.SortOrder = Enum.SortOrder.LayoutOrder
          flay.Padding = UDim.new(0, 4)
          flay.Parent = frame
          beequipWaxRow.AutomaticSize = Enum.AutomaticSize.Y
          beequipWaxRow.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
          beequipWaxRow.Position = UDim2.new(0, 0, 0, 0)
          if beequipWaxRow:FindFirstChild("TitleBar") then
            beequipWaxRow.TitleBar.Text = "Wax Predictor"
          end
          beequipWaxRow.Parent = frame
          local pad = Instance.new("UIPadding")
          pad.PaddingLeft = UDim.new(0, 15)
          pad.PaddingRight = UDim.new(0, 15)
          pad.PaddingTop = UDim.new(0, 6)
          pad.PaddingBottom = UDim.new(0, 20)
          pad.Parent = beequipWaxRow
          local rlay = Instance.new("UIListLayout")
          rlay.SortOrder = Enum.SortOrder.LayoutOrder
          rlay.Padding = UDim.new(0, 4)
          rlay.Parent = beequipWaxRow
          if p1.Menu then
            local optRow = container:FindFirstChild("BeequipOptionsRowCase")
            if optRow then
              frame.Position = UDim2.fromOffset(frame.Position.X.Offset, optRow.Position.Y.Offset)
              optRow.Size = UDim2.new(1, 0, 0, optRow.Size.Y.Offset)
              optRow.Position = UDim2.new(0, 0, 0, 0)
              optRow.Parent = frame
            end
          end
          local v8 = { Box = beequipWaxRow }
          local varSlider = nil
          local varLbl = nil
          local succLbl = nil
          local onWaxSelected = function(waxName)
            local waxId = _c1_4[waxName]
            if not waxId then
              return
            end
            local waxDef = Atlas.Modules and Atlas.Modules.WaxTypes and Atlas.Modules.WaxTypes[waxId]
            if succLbl and type(waxDef) == "table" and type(waxDef.SuccessRate) == "number" then
              succLbl.Text = "Wax success chance: " .. tostring(waxDef.SuccessRate * 100) .. "%"
            end
            table.clear(_c1_5)
            if type(_c1_6) ~= "function" then
              return
            end
            for rollIdx = 1, 16 do
              local sim = Atlas.Utils.DeepCopy(p2)
              local okF = pcall(Atlas.ClientStatCache, _c1_6, sim)
              if okF and type(sim) == "table" and type(sim.GenerateModifiers) == "function" then
                if type(sim.W) ~= "table" then
                  sim.W = {}
                end
                table.insert(sim.W, { waxId, true, rollIdx })
                local okG, m1, m2, m3 = pcall(Atlas.ClientStatCache, sim.GenerateModifiers, sim)
                if okG then
                  local matched = false
                  for _, existing in ipairs(_c1_5) do
                    if _c1_7(existing.data[1], m1) and _c1_7(existing.data[2], m2) and _c1_7(existing.data[3], m3) then
                      existing.count = existing.count + 1
                      matched = true
                      break
                    end
                  end
                  if not matched then
                    table.insert(_c1_5, {
                      data = { m1, m2, m3 },
                      waxes = sim.W,
                      count = 1,
                    })
                  end
                end
              end
            end
            if varSlider then
              varSlider.Max = math.max(1, #_c1_5)
              Atlas.UI.Controls.SetSlider(varSlider, 1)
            end
          end
          local waxDd = _c1_3("Wax", v8, { "Soft", "Hard", "Caustic", "Debug" }, nil, onWaxSelected, nil, nil, { Width = math.max(80, beequipWaxRow.Size.X.Offset - 30) })
          local onVariantChange = function(p1_3)
            for _, rowInst in ipairs(_c1_9) do
              pcall(function() rowInst:Destroy() end)
            end
            table.clear(_c1_9)
            local variant = _c1_5[p1_3]
            if not variant then
              if varLbl then
                varLbl.Text = "Variant chance: ?"
              end
              return
            end
            if varLbl then
              varLbl.Text = "Variant chance: " .. tostring(math.round(variant.count / 16 * 100 * 100) / 100) .. "%"
            end
            if not p1.StatsBox then
              return
            end
            local prevW = p2.W
            p2.W = variant.waxes
            local okSet = pcall(Atlas.ClientStatCache, p1.StatsBox.SetBeequipFile, p1.StatsBox, p2)
            local okUpd, statsGui = false, nil
            if okSet then
              okUpd, statsGui = pcall(Atlas.ClientStatCache, p1.StatsBox.UpdateGui, p1.StatsBox)
            end
            p2.W = prevW
            if okUpd and statsGui then
              for _, child in ipairs(statsGui:GetChildren()) do
                if string.find(child.Name, "Row", 1, true) then
                  table.insert(_c1_9, child)
                  child.Size = UDim2.new(1, 0, 0, child.Size.Y.Offset)
                  child.Parent = beequipWaxRow
                end
              end
            end
          end
          varSlider = _c1_8("Variant", v8, onVariantChange, 1, 1, nil, nil, { Left = true, Scale = true })
          succLbl = _c1_10("Wax success chance: 100%", v8)
          succLbl.TextColor3 = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
          varLbl = _c1_10("Variant chance: ?", v8)
          varLbl.TextColor3 = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
          waxDd.Button.TextColor3 = Color3.new(1, 1, 1)
          waxDd.Button.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          waxDd.Box.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          for _, v7 in pairs(waxDd.Items) do
            v7[1].TextColor3 = Color3.new(1, 1, 1)
          end
          varSlider.Instance.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          varSlider.Instance.TextLabel.TextColor3 = Color3.new(1, 1, 1)
          varSlider.Indicator.BackgroundColor3 = Color3.new(0.47058823704719543, 0.5098039507865906, 0.5490196347236633)
          varSlider.Value.TextColor3 = Color3.new(1, 1, 1)
          varSlider.Instance.Size = UDim2.new(1, 0, 0, 20)
          Atlas.UI.Controls.SetDropdown(waxDd, "Soft")
          Atlas.UI.Controls.SetSlider(varSlider, 1)
        end)
      end
    end
  end)(miscCfg, _openUpv(_uv, _R, 16), Atlas.UI.AddDropdown, v17, v13, _R[8], _R[40], Atlas.UI.AddSlider, v9, Atlas.UI.AddLabel)
  section = (function(_c1_1, _c1_2, _u1_3)
    return function()
      local function getInspectorFns()
        local fns = {}
        local ok1, m1 = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector) end)
        if ok1 and type(m1) == "table" and type(m1.SetBeequipFile) == "function" then
          table.insert(fns, m1.SetBeequipFile)
        end
        local ok2, m2 = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BQInspector) end)
        if ok2 and type(m2) == "table" and type(m2.SetBeequipFile) == "function" then
          table.insert(fns, m2.SetBeequipFile)
        end
        return fns
      end
      if _u1_3[1][_u1_3[2]] and not _c1_1.realpot then
        pcall(function() _u1_3[1][_u1_3[2]].Text = " Potential: " end)
        _u1_3[1][_u1_3[2]] = nil
      end
      if Atlas.UI.Templates.waxpredictor and not _c1_1.waxpredictor then
        pcall(function() Atlas.UI.Templates.waxpredictor:Destroy() end)
        Atlas.UI.Templates.waxpredictor = nil
      end
      local fns = getInspectorFns()
      if _c1_1.realpot or _c1_1.waxpredictor then
        for _, fn in ipairs(fns) do
          if not isfunctionhooked(fn) then
            local origRef = _newCell(nil)
            local wrapped = function(p1, p2)
              if origRef[3] then
                origRef[3](p1, p2)
              end
              _c1_2(p1, p2)
            end
            local okH, orig = pcall(hookfunction, fn, newcclosure(wrapped))
            if okH then
              origRef[3] = orig
              Atlas.State.Session[fn] = true
            end
          end
        end
      else
        for _, fn in ipairs(fns) do
          if isfunctionhooked(fn) then
            pcall(restorefunction, fn)
            Atlas.State.Session[fn] = nil
          end
        end
      end
    end
  end)(miscCfg, v18, _openUpv(_uv, _R, 16))
  v23 = (function(_c1_1)
    return function(p1)
      _c1_1()
      local okRow, rowMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipRow) end)
      local rowFn = (okRow and type(rowMod) == "table" and type(rowMod.UpdateAppearance) == "function") and rowMod.UpdateAppearance or nil
      local okBun, bunMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.ItemPackages.Bundle) end)
      local bunFn = (okBun and type(bunMod) == "table" and type(bunMod.Description) == "function") and bunMod.Description or nil
      if p1 then
        if rowFn and not isfunctionhooked(rowFn) then
          local origRef = _newCell(nil)
          local wrapped = function(self)
            if origRef[3] then
              origRef[3](self)
            end
            if type(self) == "table" and self.Gui and self.Gui.Parent and type(self.File) == "table" and type(self.File.Q) == "number" then
              local bqType = Atlas.Modules and Atlas.Modules.BeequipTypes and Atlas.Modules.BeequipTypes[self.File.T]
              local typeLbl = self.Gui:FindFirstChild("TypeName")
              if bqType and typeLbl then
                typeLbl.Text = tostring(bqType.DisplayName or self.File.T) .. " [⭐" .. tostring(math.round(self.File.Q * 5 * 100) / 100) .. "]"
              end
            end
          end
          local okH, orig = pcall(hookfunction, rowFn, newcclosure(wrapped))
          if okH then
            origRef[3] = orig
            Atlas.State.Session[rowFn] = true
          end
        end
        if bunFn and not isfunctionhooked(bunFn) then
          local origRef = _newCell(nil)
          local wrapped = function(self)
            local okB, bInfo = pcall(Atlas.ClientStatCache, Atlas.Modules.CyclingShopTools.GetBundleInfo, type(self) == "table" and self.Type or nil)
            local baseDesc = origRef[3] and origRef[3](self) or ""
            if okB and type(bInfo) == "table" and type(bInfo.Packs) == "table" and type(bInfo.Packs[1]) == "table" and type(bInfo.Packs[1].Quality) == "number" and type(baseDesc) == "string" then
              return string.gsub(baseDesc, "Potential:[^\n]*", "Potential: " .. tostring(math.round(bInfo.Packs[1].Quality * 5 * 100) / 100))
            end
            return baseDesc
          end
          local okH, orig = pcall(hookfunction, bunFn, newcclosure(wrapped))
          if okH then
            origRef[3] = orig
            Atlas.State.Session[bunFn] = true
          end
        end
      else
        if rowFn and isfunctionhooked(rowFn) then
          pcall(restorefunction, rowFn)
          Atlas.State.Session[rowFn] = nil
        end
        if bunFn and isfunctionhooked(bunFn) then
          pcall(restorefunction, bunFn)
          Atlas.State.Session[bunFn] = nil
        end
      end
    end
  end)(section)
  toysUI.realpot = Atlas.UI.AddToggle("Show Real Potential", section2, v23, miscCfg, "realpot")
  toysUI.waxpredictor = Atlas.UI.AddToggle("Show Wax Predictor", section2, section, miscCfg, "waxpredictor")
  _closeUpv(_uv, _R, 16)

  -- Section: Nectar Condenser
  section2 = Atlas.UI.AddSection("Nectar Condenser", tab, v14)
  v23 = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.nectarcondenser()
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(toysCfg, toysUI)
  toysUI.condenser = Atlas.UI.AddToggle("Auto Nectar Condenser", section2, v23, toysCfg, "condenser")
  toysUI.nectars = Atlas.UI.AddDropdown("Nectars", section2, {
    "Comforting",
    "Motivating",
    "Satisfying",
    "Refreshing",
    "Invigorating",
  }, nil, Atlas.State.Timers.nectarcondenser, toysCfg, "nectars", { Multiple = true })
  v23 = (function(_c1_1)
    return function()
      Atlas.State.Trackers.moonamuletnextwake = nil
      Atlas.State.Trackers.staramuletnextwake = nil
      local active = _c1_1.moonenabled or _c1_1.starenabled
      Atlas.TaskManager:Cancel("amulet", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end)(amuletCfg)

  -- Section: Auto Moon Amulet
  section2 = Atlas.UI.AddSection("Auto Moon Amulet", tab, v14)
  toysUI.moonamulet = Atlas.UI.AddToggle("Auto Moon Amulet", section2, v23, amuletCfg, "moonenabled", { Tween = true, Tooltip = "This will stop after finding an amulet\nto replace" })
  _R[65]("Configure Amulet", "Moon Amulet", section2, amuletCfg, "moon", _toU32(0 --[[vm_key_Dp]] + 2656906873))

  -- Section: Auto Star Amulet
  section2 = Atlas.UI.AddSection("Auto Star Amulet", tab, v14)
  toysUI.staramulet = Atlas.UI.AddToggle("Auto Star Amulet", section2, v23, amuletCfg, "starenabled", { Cannon = true, Tooltip = "This will stop after finding an amulet\nto replace" })
  toysUI.rolldouble = Atlas.UI.AddToggle("Roll Double Passive", section2, nil, amuletCfg, "rolldouble")
  _R[65]("Configure Amulet", "Star Amulet", section2, amuletCfg, "star", 0 --[[vm_key_m]] - 1057640739)
  Atlas.UI.AddDivider(section2, 5)
  toysUI.availablerolls = Atlas.UI.AddLabel("Available Rolls: 0?", section2)
  v23 = (function(_c1_1)
    return function()
      local starCfg = Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.star
      if type(starCfg) == "table" and type(starCfg.Type) == "string" then
        local toysFolder = workspace:FindFirstChild("Toys")
        local gen = toysFolder and toysFolder:FindFirstChild(starCfg.Type .. " Star Amulet Generator")
        local costObj = gen and gen:FindFirstChild("CostAmount")
        local coreStats = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
        local honeyObj = coreStats and coreStats:FindFirstChild("Honey")
        if costObj and type(costObj.Value) == "number" and costObj.Value > 0 and honeyObj and type(honeyObj.Value) == "number" then
          _c1_1.availablerolls.Text = "Available Rolls: " .. tostring(math.floor(honeyObj.Value / costObj.Value))
        end
      end
    end
  end)(toysUI)
  Atlas.UI.AddButton("Refresh Available Rolls", section2, v23)

  -- Section: Hive
  section2 = Atlas.UI.AddSection("Hive", tab, v14)
  _R[65]("Select Position", "Bee Position", section2, hiveCfg, "bee", bit32.bxor(_R[5], 316786316))
  v9 = {}
  for _f_51, _f_52 in pairs((Atlas.Modules and Atlas.Modules.BeeTypes) or {}) do
    k = _f_51
    v = _f_52
    if type(v) == "table" and v.Rarity ~= "Event" then
      table.insert(v9, k)
    end
  end
  section = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
  }
  tab = (function(_c1_1)
    return function(p1, p2)
      local bTypes = (Atlas.Modules and Atlas.Modules.BeeTypes) or {}
      local v1 = _c1_1[bTypes[p1] and bTypes[p1].Rarity] or 99
      local v2 = _c1_1[bTypes[p2] and bTypes[p2].Rarity] or 99
      if v1 ~= v2 then
        return v1 < v2
      end
      return p1 < p2
    end
  end)(section)
  table.sort(v9, tab)
  v23 = (function(_c1_1)
    return function()
      Atlas.State.Trackers.giftedbasicnextwake = nil
      Atlas.State.Trackers.mutationsnextwake = nil
      Atlas.State.Trackers.lvlupnextwake = nil
      Atlas.State.Trackers.rjnextwake = nil
      local active = _c1_1.giftedbasic or _c1_1.rj or _c1_1.mutations or _c1_1.lvlup
      Atlas.TaskManager:Cancel("hive", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end)(hiveCfg)
  toysUI.giftedbasic = Atlas.UI.AddToggle("Auto Gifted Basic Bee", section2, v23, hiveCfg, "giftedbasic", { Bee = true })
  toysUI.buyeggs = Atlas.UI.AddToggle("Purchase Basic Eggs", section2, v23, hiveCfg, "buyeggs")
  toysUI.eggsamount = Atlas.UI.AddSlider("Amount To Purchase", section2, nil, 5, 100, hiveCfg, "eggsamount", { Left = true, Res = 5 })
  toysUI.buyrj = Atlas.UI.AddToggle("Purchase Royal Jelly", section2, v23, hiveCfg, "buyrj")
  toysUI.rjamount = Atlas.UI.AddSlider("Amount To Purchase", section2, nil, 10, 100, hiveCfg, "rjamount", { Left = true, Res = 10 })
  toysUI.buyall = Atlas.UI.AddToggle("Buy All At Once", section2, nil, hiveCfg, "buyall")
  Atlas.UI.AddLabel("Warning: Buying all at once using custom amounts that aren't possible in the game (basic eggs >1) could be detected, use at your own risk", section2, true)
  Atlas.UI.AddDivider(section2, 10)
  _R[8] = nil
  memorymatchCfg = (function(_u1_1, _c1_2, _c1_3)
    return function(p1)
      if p1 then
        local okS, settingsTbl = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
        if okS and type(settingsTbl) == "table" then
          for _, item in ipairs({ "RollToLegendary", "RollToMythic", "RollToMutation", "RollToGifted" }) do
            if settingsTbl[item] then
              local ts = _u1_1[1][_u1_1[2]]
              if not (ts and (os.clock() - ts) <= 5) then
                _u1_1[1][_u1_1[2]] = os.clock()
                Atlas.UI.Controls.ToggleSwitch(_c1_2.rj, false, true)
                Atlas.UI.Notify("Auto Royal Jelly", "You have " .. item .. " enabled.\nAre you sure you want to continue?")
                return
              end
            end
          end
        end
      end
      _c1_3()
    end
  end)(_openUpv(_uv, _R, 8), toysUI, v23)
  toysUI.rj = Atlas.UI.AddToggle("Auto Royal Jelly", section2, memorymatchCfg, hiveCfg, "rj", { Bee = true })
  toysUI.rjstopgifted = Atlas.UI.AddToggle("Stop On Any Gifted", section2, v23, hiveCfg, "rjstopgifted")
  toysUI.rjbeetypes = Atlas.UI.AddDropdown("Bee Types", section2, v9, nil, v23, hiveCfg, "rjbeetypes", { Multiple = true })
  toysUI.rjrarity = Atlas.UI.AddDropdown("Stop On Bee Rarity", section2, {
    "Any Common",
    "Any Rare",
    "Any Epic",
    "Any Legendary",
    "Any Mythic",
  }, nil, v23, hiveCfg, "rjrarity", { Multiple = true })
  Atlas.UI.AddDivider(section2, 10)
  _R[29] = nil
  item = (function(_u1_1, _c1_2)
    return function()
      local okS, settingsTbl = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
      if okS and type(settingsTbl) == "table" then
        for _, settingName in ipairs({ "RollToLegendary", "RollToMythic", "RollToGifted" }) do
          if settingsTbl[settingName] then
            local ts = _u1_1[1][_u1_1[2]]
            if not (ts and (os.clock() - ts) <= 5) then
              _u1_1[1][_u1_1[2]] = os.clock()
              Atlas.UI.Controls.ToggleSwitch(_c1_2.mutations, false, true)
              Atlas.UI.Notify("Auto Mutations", "You have " .. settingName .. " enabled.\nAre you sure you want to continue?")
              return true
            end
          end
        end
      end
      return nil
    end
  end)(_openUpv(_uv, _R, 29), toysUI)
  memorymatchCfg = (function(_c1_1, _c1_2, _c1_3)
    return function(p1)
      if p1 then
        if _c1_1.feedtype ~= "Royal Jelly" then
          _c1_3()
          return
        elseif _c1_2() then
          return
        else
          _c1_3()
          return
        end
      else
        _c1_3()
        return
      end
    end
  end)(hiveCfg, item, v23)
  toysUI.mutations = Atlas.UI.AddToggle("Auto Mutations", section2, memorymatchCfg, hiveCfg, "mutations", { Bee = true })
  toysUI.neonberry = Atlas.UI.AddToggle("Use Neonberry", section2, v23, hiveCfg, "neonberry")
  onFeedType = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1)
      local v2
      v2 = p1 == "Royal Jelly"
      _c1_1.feedamount.Instance.Visible = not v2
      _c1_1.beetypes.Instance.Visible = v2
      Atlas.UI.Controls.RefreshFolder(_c1_2)
      if v2 then
        if _c1_3.mutations then
          if _c1_4() then
            return
          else
            _c1_5()
            return
          end
        else
          _c1_5()
          return
        end
      else
        _c1_5()
        return
      end
    end
  end)(toysUI, section2, hiveCfg, item, v23)
  toysUI.feedtype = Atlas.UI.AddDropdown("Feed Type", section2, { "Bitterberry", "Royal Jelly" }, nil, onFeedType, hiveCfg, "feedtype")
  toysUI.feedamount = Atlas.UI.AddSlider("Feed Amount", section2, nil, 1, 200, hiveCfg, "feedamount", { Left = true })
  toysUI.beetypes = Atlas.UI.AddDropdown("Bee Types", section2, v9, nil, v23, hiveCfg, "beetypes", { Multiple = true })
  _R[65]("Configure Mutations", "Mutations", section2, hiveCfg, "mutations2", bit32.bxor(_R[1], 996423755))
  Atlas.UI.AddDivider(section2, 10)
  toysUI.lvlup = Atlas.UI.AddToggle("Auto Level Up Hive", section2, v23, hiveCfg, "lvlup")
  toysUI.buytreats = Atlas.UI.AddToggle("Auto Buy Treats", section2, v23, hiveCfg, "buytreats")
  toysUI.buyall2 = Atlas.UI.AddToggle("Buy All At Once", section2, nil, hiveCfg, "buyall2")
  toysUI.targetlvl = Atlas.UI.AddSlider("Target Level", section2, v23, 2, 25, hiveCfg, "targetlvl", { Left = true })
  toysUI.honeyneeded = Atlas.UI.AddLabel("Honey Needed: 0?", section2)
  _R[16] = (function(_c1_1)
    return function()
      local ok, cost = false, 0
      if Atlas.Features and Atlas.Features.LevelUpHive then
        ok, cost = pcall(Atlas.Features.LevelUpHive, nil, true)
      end
      local num = (ok and type(cost) == "number") and cost or 0
      _c1_1.honeyneeded.Text = "Honey Needed: " .. tostring(Atlas.Utils.FormatNumber(num) or num)
    end
  end)(toysUI)
  Atlas.UI.AddButton("Refresh Honey", section2, _R[16])
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 29)
  return
end
