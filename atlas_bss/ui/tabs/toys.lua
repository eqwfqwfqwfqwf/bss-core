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
      local v2, v3, v5, v7, v8, v9
      v5 = workspace.Toys["Gingerbread House"]
      v2, v3 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v5)
      if v2 then
        if v3 ~= "Red" then
          v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          v7 = Atlas.ClientStatCache(Atlas.Modules.StatTools.GetTotalPlaytime, v9, true)
          if not v7 then
            v7 = 0
          end
          v2 = v9.SystemTimes.GingerbreadPlaytime
          if not v2 then
            v2 = v7
          end
          v2 = v7 - v2
          v3 = v9.Totals.GBCRem
          if not v3 then
            v3 = 0
          end
          v8 = (v2 + 10) / v5.PlaytimeCooldown.Value + v3
          v3 = math.floor(v8)
          Atlas.UI.Notify("Gingerbread House", "Amount: " .. math.max(v3, 1) .. "\nTime For Next: " .. math.floor((1 - (v8 - v3)) * v5.PlaytimeCooldown.Value / 60) .. "mins")
          return
        else
          Atlas.UI.Notify("Gingerbread House", 0)
          return
        end
      else
        Atlas.UI.Notify("Gingerbread House", 0)
        return
      end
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
      local k, v, v8, v12
      v12 = _c1_1.blacklist
      for k, v in pairs(_c1_2) do
        if p1 then
          v8 = p1[k]
          if v8 then
            v8 = true
            if not v8 then
              v8 = nil
            end
          else
            v8 = nil
          end
        else
          v8 = p1
          if v8 then
            v8 = true
            if not v8 then
              v8 = nil
            end
          else
            v8 = nil
          end
        end
        v12[v] = v8
      end
      return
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
      local k, v, v3, v5, v6, v8, v9, v10, v11
      local _forStack = {}
      local _pc = 6
      while _pc do
        if _pc <= 119 then
          if _pc <= 57 then
            if _pc <= 36 then
              if _pc <= 12 then
                if _pc <= 6 then
                  k = Atlas.Modules.EggTypes[p1]
                  if k and k.DonatableToWindShrine then
                    _pc = 12
                  else
                    _pc = 234
                  end
                else
                  Atlas.State.Timers.windshrine()
                  return
                end
              else
                if string.sub(v5, 1, #v8) ~= v8 then
                  _pc = 108
                else
                  _pc = 44
                end
              end
            else
              if _pc <= 48 then
                if _pc <= 44 then
                  v11 = 50
                  if 0 < v11 then
                    _pc = 125
                  else
                    _pc = 123
                  end
                else
                  v11 = 100
                  if 0 < v11 then
                    _pc = 125
                  else
                    _pc = 123
                  end
                end
              else
                if string.find(v5, v8, 1, true) then
                  _pc = 68
                else
                  _pc = 77
                end
              end
            end
          else
            if _pc <= 85 then
              if _pc <= 77 then
                if _pc <= 68 then
                  v11 = 10
                  if 0 < v11 then
                    _pc = 125
                  else
                    _pc = 123
                  end
                else
                  v11 = 0
                  if string.find(v6, v8, 1, true) then
                    _pc = 85
                  else
                    _pc = 123
                  end
                end
              else
                v11 = 10
                if 0 < v11 then
                  _pc = 125
                else
                  _pc = 123
                end
              end
            else
              if _pc <= 108 then
                if _pc <= 98 then
                  v11 = 50
                  if 0 < v11 then
                    _pc = 125
                  else
                    _pc = 123
                  end
                else
                  if string.sub(v6, 1, #v8) ~= v8 then
                    _pc = 57
                  else
                    _pc = 98
                  end
                end
              else
                if v6 ~= v8 then
                  _pc = 36
                else
                  _pc = 48
                end
              end
            end
          end
        else
          if _pc <= 176 then
            if _pc <= 137 then
              if _pc <= 125 then
                if _pc <= 123 then
                  if v9 < v11 then
                    _pc = 137
                  else
                    _pc = 204
                  end
                else
                  v11 = v11 - math.min(#k, #v.DisplayName) / 100
                  if v9 < v11 then
                    _pc = 137
                  else
                    _pc = 204
                  end
                end
              else
                v9 = v11
                v10 = k
                _pc = 204
              end
            else
              if _pc <= 168 then
                if _pc <= 144 then
                  v5 = string.lower(k)
                  v6 = string.lower(v.DisplayName)
                  v8 = string.lower(p1)
                  if v5 ~= v8 then
                    _pc = 119
                  else
                    _pc = 168
                  end
                else
                  v11 = 100
                  if 0 < v11 then
                    _pc = 125
                  else
                    _pc = 123
                  end
                end
              else
                _c1_1.shrineitem = v10
                Atlas.Utils.SaveConfig()
                _c1_2.shrineitem.Instance.Text = v10
                Atlas.State.Timers.windshrine()
                return
              end
            end
          else
            if _pc <= 201 then
              if _pc <= 191 then
                if _pc <= 190 then
                  return
                else
                  if v.DonatableToWindShrine then
                    _pc = 144
                  else
                    _pc = 204
                  end
                end
              else
                table.remove(_forStack)
                if v10 then
                  _pc = 176
                else
                  _pc = 190
                end
              end
            else
              if _pc <= 204 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 191
                else
                  _pc = 201
                end
              else
                k, v, v3 = pairs(Atlas.Modules.EggTypes)
                v9 = -1
                v10 = nil
                table.insert(_forStack, _prepGenIter(k, v, v3))
                _pc = 204
              end
            end
          end
        end
      end
    end
  end)(toysCfg, toysUI)
  toysUI.shrineitem = Atlas.UI.AddTextBox("Item Name", bit32.bxor(_R[1], 675964173), section, v24, toysCfg, "shrineitem", { Size = 200 })
  v24 = (function(_c1_1)
    return function(p1)
      if 500 < p1 then
        Atlas.UI.Controls.SetTextBox(_c1_1.shrineamount, 500)
        return
      else
        Atlas.State.Timers.windshrine()
        return
      end
    end
  end)(toysUI)
  toysUI.shrineamount = Atlas.UI.AddTextBox("Amount", _toU32(0 --[[vm_key_Dp]] - 4148466745), section, v24, toysCfg, "shrineamount", { Size = 200, Number = true })
  v18 = function()
    local v2, v3
    v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "WindShrine", "WindyFavor" })
    v3 = Atlas.UI.Notify
    if "Favour: " .. v2 then
      v2 = Atlas.Utils.FormatNumber(v2)
      if not v2 then
        v2 = 0
      end
    else
      v2 = 0
    end
    v3("Wind Shrine Favour", v2)
    return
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
      local v17
      if p1 then
        if Atlas.ThreadManager:Get("beequipsdel") then
          if p1 then
            return
          end
        else
          v17 = function()
            local i, item, i2, item2, v10, v11, v12, v13, v15
            while true do
              i = _c1_1.enabled
              if i and _c1_2.bqdel2 then
                v15 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
                item2 = {}
                item = item2
                item[1] = "Storage"
                item[2] = "Inbox"
                for i, item in ipairs(item2) do
                  for i2, item2 in ipairs(v15.Beequips[item]) do
                    if not item2.W then
                      v10 = Atlas.Modules.BeequipTypes[item2.T]
                      v11 = _c1_2.bqdel2[v10.DisplayName]
                      v12 = item2.Q * 5
                      if v11 then
                        v13 = v11[1]
                        if not v13 then
                          continue
                        end
                      else
                        v13 = v11
                        if not v13 then
                          continue
                        end
                      end
                      v13 = v11[3]
                      if v13 or math.floor(v12) < v11[2] then
                        Atlas.UI.Console.log("Discarding", v10.DisplayName, "with", math.round(v12 * 10) / 10, "potential")
                        Atlas.Events.BeequipEvent:FireServer("Discard", { BeequipIDs = item2.IDs })
                        task.wait(0.25)
                      end
                    end
                  end
                end
                task.wait(30)
              else
                task.wait(5)
              end
            end
          end
          Atlas.ThreadManager:Add("beequipsdel", v17)
          return
        end
      end
      Atlas.ThreadManager:Cancel("beequipsdel")
      return
    end
  end)(toysCfg, miscCfg)
  toysUI.bqdel = Atlas.UI.AddToggle("Auto Delete Beequips", section2, v23, miscCfg, "bqdel")
  _R[65]("Configure Delete", "BQs To Delete", section2, miscCfg, "bqdel2", bit32.bxor(_R[1], 996423755))
  _R[8] = require(Atlas.Services.ReplicatedStorage.Beequips.BeequipFile).FromData
  v9 = {}
  v13 = {}
  _R[16] = nil
  v17 = { Soft = 1, Hard = 2, Caustic = 3, Debug = 5 }
  _R[40] = (function(_u1_1)
    return function(p1, p2)
      local k, v, k2, v2
      if type(p1) ~= type(p2) then
        return false
      elseif type(p1) ~= "table" then
        return p1 == p2
      else
        for k, v in pairs(p1) do
          if not _u1_1[1][_u1_1[2]](v, p2[k]) then
            return false
          end
        end
        for k2, v2 in pairs(p2) do
          if not _u1_1[1][_u1_1[2]](v2, p1[k2]) then
            return false
          end
        end
        return true
      end
    end
  end)(_openUpv(_uv, _R, 40))
  v18 = (function(_c1_1, _u1_2, _c1_3, _c1_4, _c1_5, _c1_6, _c1_7, _c1_8, _c1_9, _c1_10)
    return function(p1, p2)
      local v1, v2
      if _c1_1.realpot then
        v1 = p1.GeneralInfoGuiBox.BoxQuality
        v1.Text = " Potential: " .. math.round(p2.Q * 5 * 100) / 100
        v1.TextLabel.Text = ""
        _u1_2[1][_u1_2[2]] = v1
      end
      if _c1_1.waxpredictor and not (p2.W and not (#p2.W < 5)) then
        v2 = function()
          local v3, item, k, v7, v8, frame, v10, v11, v12, v16, v18, beequipWaxRow
          local v22, v23
          setthreadidentity(8)
          Atlas.Services.RunService.Heartbeat:Wait()
          v12 = p1.Frame
          if p1.Menu then
            v12 = p1.Menu.Canvas
            v12.AutomaticCanvasSize = Enum.AutomaticSize.Y
          else
            v12.AutomaticSize = Enum.AutomaticSize.Y
          end
          beequipWaxRow = v12.BeequipWaxRow:Clone()
          v7 = table.pack(beequipWaxRow:GetChildren())
          for _f_3, _f_4 in ipairs(table.unpack(v7, 1, v7.n)) do
            v3 = _f_3
            item = _f_4
            if string.find(item.Name, "Wax", 1, true) then
              item:Destroy()
            end
          end
          frame = Instance.new("Frame")
          frame.AutomaticSize = Enum.AutomaticSize.Y
          frame.BackgroundTransparency = 1
          frame.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
          frame.Position = UDim2.fromOffset(beequipWaxRow.Position.X.Offset, beequipWaxRow.Position.Y.Offset + beequipWaxRow.Size.Y.Offset + 4)
          frame.Parent = v12
          Atlas.UI.Templates.waxpredictor = frame
          v3 = Instance.new("UIListLayout")
          v3.SortOrder = Enum.SortOrder.LayoutOrder
          v3.Padding = UDim.new(0, 4)
          v3.Parent = frame
          beequipWaxRow.AutomaticSize = Enum.AutomaticSize.Y
          beequipWaxRow.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
          beequipWaxRow.Position = UDim2.new(0, 0, 0, 0)
          beequipWaxRow.TitleBar.Text = "Wax Predictor"
          beequipWaxRow.Parent = frame
          v3 = Instance.new("UIPadding")
          v3.PaddingLeft = UDim.new(0, 15)
          v3.PaddingRight = UDim.new(0, 15)
          v3.PaddingTop = UDim.new(0, 6)
          v3.PaddingBottom = UDim.new(0, 20)
          v3.Parent = beequipWaxRow
          v3 = Instance.new("UIListLayout")
          v3.SortOrder = Enum.SortOrder.LayoutOrder
          v3.Padding = UDim.new(0, 4)
          v3.Parent = beequipWaxRow
          if p1.Menu then
            v10 = v12.BeequipOptionsRowCase
            frame.Position = UDim2.fromOffset(frame.Position.X.Offset, v10.Position.Y.Offset)
            v10.Size = UDim2.new(1, 0, 0, v10.Size.Y.Offset)
            v10.Position = UDim2.new(0, 0, 0, 0)
            v10.Parent = frame
          end
          v8 = { Box = beequipWaxRow }
          item = nil
          v18 = nil
          v16 = nil
          v11 = function(p1)
            local v, v3, i, v6, v7, v9, v11, v12, v19
            local _forStack = {}
            local _pc = 31
            while _pc do
              if _pc <= 94 then
                if _pc <= 63 then
                  if _pc <= 53 then
                    if _pc <= 31 then
                      v6 = _c1_4[p1]
                      v16.Text = "Wax success chance: " .. Atlas.Modules.WaxTypes[v6].SuccessRate * 100 .. "%"
                      table.clear(_c1_5)
                      table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 16, step = 1 })
                      _pc = 53
                    else
                      local _lf = _forStack[#_forStack]
                      _lf.cur = _lf.cur + _lf.step
                      if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                        i = _lf.cur
                        _pc = 54
                      else
                        _pc = 63
                      end
                    end
                  else
                    if _pc <= 54 then
                      v11 = Atlas.Utils.DeepCopy(p2)
                      Atlas.ClientStatCache(_c1_6, v11)
                      if v11.W then
                        _pc = 72
                      else
                        _pc = 90
                      end
                    else
                      item.Max = #_c1_5
                      Atlas.UI.Controls.SetSlider(item, 1)
                      return
                    end
                  end
                else
                  if _pc <= 90 then
                    if _pc <= 72 then
                      table.insert(v11.W, { v6, true, i })
                      p1, v, v3 = Atlas.ClientStatCache(v11.GenerateModifiers, v11)
                      i = p1
                      v7 = v
                      v9 = v3
                      do local _i, _s, _c = ipairs(_c1_5); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 103
                    else
                      v = {}
                      v11.W = v
                      _pc = 72
                    end
                  else
                    v12 = _c1_7(v.data[2], v7)
                    if v12 and _c1_7(v.data[3], v9) then
                      _pc = 129
                    else
                      _pc = 103
                    end
                  end
                end
              else
                if _pc <= 105 then
                  if _pc <= 104 then
                    if _pc <= 103 then
                      v19 = nil
                      _pc = 104
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        p1 = _gv0
                        v = _gv1
                        _pc = 108
                      else
                        _pc = 105
                      end
                    end
                  else
                    table.remove(_forStack)
                    if v19 then
                      _pc = 53
                    else
                      _pc = 135
                    end
                  end
                else
                  if _pc <= 129 then
                    if _pc <= 108 then
                      v12 = _c1_7(v.data[1], i)
                      if v12 then
                        _pc = 94
                      else
                        _pc = 103
                      end
                    else
                      v.count = v.count + 1
                      v19 = true
                      _pc = 105
                    end
                  else
                    table.insert(_c1_5, {
                      data = { i, v7, v9 },
                      waxes = v11.W,
                      count = 1,
                    })
                    _pc = 53
                  end
                end
              end
            end
          end
          v3 = _c1_3("Wax", v8, { "Soft", "Hard", "Caustic", "Debug" }, nil, v11, nil, nil, { Width = beequipWaxRow.Size.X.Offset - 30 })
          frame = function(p1_3)
            local v1, item, i, item2
            for v1, item in ipairs(_c1_9) do
              item:Destroy()
            end
            table.clear(_c1_9)
            v1 = _c1_5[p1_3]
            v18.Text = "Variant chance: " .. math.round(v1.count / 16 * 100 * 100) / 100 .. "%"
            item2 = p2.W
            p2.W = v1.waxes
            Atlas.ClientStatCache(p1.StatsBox.SetBeequipFile, p1.StatsBox, p2)
            v1 = Atlas.ClientStatCache(p1.StatsBox.UpdateGui, p1.StatsBox)
            p2.W = item2
            v1 = table.pack(v1:GetChildren())
            for i, item2 in ipairs(table.unpack(v1, 1, v1.n)) do
              if string.find(item2.Name, "Row", 1, true) then
                table.insert(_c1_9, item2)
                item2.Size = UDim2.new(1, 0, 0, item2.Size.Y.Offset)
                item2.Parent = beequipWaxRow
              end
            end
            return
          end
          item = _c1_8("Variant", v8, frame, 1, 1, nil, nil, { Left = true, Scale = true })
          v16 = _c1_10("Wax success chance: 100%", v8)
          v16.TextColor3 = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
          v18 = _c1_10("Variant chance: ?", v8)
          v18.TextColor3 = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
          v3.Button.TextColor3 = Color3.new(1, 1, 1)
          v3.Button.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          v3.Box.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          for k, v7 in pairs(v3.Items) do
            v7[1].TextColor3 = Color3.new(1, 1, 1)
          end
          item.Instance.BackgroundColor3 = Color3.new(0.5882353186607361, 0.6470588445663452, 0.6784313917160034)
          item.Instance.TextLabel.TextColor3 = Color3.new(1, 1, 1)
          item.Indicator.BackgroundColor3 = Color3.new(0.47058823704719543, 0.5098039507865906, 0.5490196347236633)
          item.Value.TextColor3 = Color3.new(1, 1, 1)
          item.Instance.Size = UDim2.new(1, 0, 0, 20)
          Atlas.UI.Controls.SetDropdown(v3, "Soft")
          Atlas.UI.Controls.SetSlider(item, 1)
          return
        end
        task.spawn(v2)
        return
      else
        return
      end
    end
  end)(miscCfg, _openUpv(_uv, _R, 16), Atlas.UI.AddDropdown, v17, v13, _R[8], _R[40], Atlas.UI.AddSlider, v9, Atlas.UI.AddLabel)
  section = (function(_c1_1, _c1_2, _u1_3)
    return function()
      local _cv9 = _newCell(nil)
      local v2, item, v4, v5, v6, v7, v13
      if _c1_1.realpot or _c1_1.waxpredictor then
        v6 = {}
        v4 = require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile
        v2 = require(Atlas.Services.ReplicatedStorage.Gui.BQInspector)
        item = v6
        item[1] = v4
        item[2] = v2.SetBeequipFile
        for v2, item in ipairs(v6) do
          if not isfunctionhooked(item) then
            _cv9[3] = nil
            v6 = (function(_u2_1)
              return function(p1, p2)
                _u2_1[3](p1, p2)
                _c1_2(p1, p2)
                return
              end
            end)(_cv9)
            _cv9[3] = hookfunction(item, newcclosure(v6))
            Atlas.State.Session[item] = true
            _cv9 = _newCell(_cv9[3])
          end
        end
        return
      else
        v2 = require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile
        if isfunctionhooked(v2) then
          pcall(restorefunction, v2)
          Atlas.State.Session[v2] = nil
        end
        v2 = require(Atlas.Services.ReplicatedStorage.Gui.BQInspector).SetBeequipFile
        if isfunctionhooked(v2) then
          pcall(restorefunction, v2)
          Atlas.State.Session[v2] = v5
        end
        if _u1_3[1][_u1_3[2]] and not _c1_1.realpot then
          _u1_3[1][_u1_3[2]].Text = " Potential: "
          _u1_3[1][_u1_3[2]] = v7
        end
        if Atlas.UI.Templates.waxpredictor and not _c1_1.waxpredictor then
          Atlas.UI.Templates.waxpredictor:Destroy()
          Atlas.UI.Templates.waxpredictor = nil
          return
        else
          return
        end
      end
    end
  end)(miscCfg, v18, _openUpv(_uv, _R, 16))
  v23 = (function(_c1_1)
    return function(p1)
      local _cv6 = _newCell(nil)
      local v2, v3, v7, v9
      _c1_1()
      if p1 then
        v3 = require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance
        if not isfunctionhooked(v3) then
          _cv6[3] = nil
          p1 = (function(_u2_1)
            return function(p1)
              _u2_1[3](p1)
              if p1.Gui and (p1.Gui.Parent and p1.File) then
                p1.Gui.TypeName.Text = Atlas.Modules.BeequipTypes[p1.File.T].DisplayName .. " [⭐" .. math.round(p1.File.Q * 5 * 100) / 100 .. "]"
                return
              else
                return
              end
            end
          end)(_cv6)
          _cv6[3] = hookfunction(v3, newcclosure(p1))
          Atlas.State.Session[v3] = true
          _cv6 = _newCell(_cv6[3])
        end
        v3 = require(Atlas.Services.ReplicatedStorage.ItemPackages.Bundle).Description
        if not isfunctionhooked(v3) then
          _cv6[3] = nil
          p1 = (function(_u2_1)
            return function(p1)
              local v1, v5
              v1 = Atlas.ClientStatCache(Atlas.Modules.CyclingShopTools.GetBundleInfo, p1.Type)
              v5 = _u2_1[3](p1)
              if v1 then
                v1 = string.gsub(_u2_1[3](p1), "Potential:[^\n]*", "Potential: " .. math.round(v1.Packs[1].Quality * 5 * 100) / 100)
                return v1
              else
                return v5
              end
            end
          end)(_cv6)
          _cv6[3] = hookfunction(v3, newcclosure(p1))
          Atlas.State.Session[v3] = true
          _cv6 = _newCell(_cv6[3])
        end
        return
      else
        v2 = require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance
        if isfunctionhooked(v2) then
          pcall(restorefunction, v2)
          Atlas.State.Session[v2] = v7
        end
        v2 = require(Atlas.Services.ReplicatedStorage.ItemPackages.Bundle).Description
        if isfunctionhooked(v2) then
          pcall(restorefunction, v2)
          Atlas.State.Session[v2] = nil
          return
        else
          return
        end
      end
    end
  end)(section)
  toysUI.realpot = Atlas.UI.AddToggle("Show Real Potential", section2, v23, miscCfg, "realpot")
  toysUI.waxpredictor = Atlas.UI.AddToggle("Show Wax Predictor", section2, section, miscCfg, "waxpredictor")
  _closeUpv(_uv, _R, 16)
  _closeUpv(_uv, _R, 40)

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
      local v6, v7, v8, v9, v10, v12
      v8 = Atlas.State.Trackers
      Atlas.State.Trackers.moonamuletnextwake = v10
      v8.staramuletnextwake = v12
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = _c1_1.moonenabled
      if not v9 then
        v9 = _c1_1.starenabled
      end
      v6(v7, "amulet", v9, Atlas.TaskManager.task1, "cancelled", true)
      return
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
      if Atlas.Config.amulet.star and Atlas.Config.amulet.star.Type then
        local gen = workspace.Toys and workspace.Toys:FindFirstChild(Atlas.Config.amulet.star.Type .. " Star Amulet Generator")
        local costObj = gen and gen:FindFirstChild("CostAmount")
        if costObj and costObj.Value and costObj.Value > 0 then
          _c1_1.availablerolls.Text = "Available Rolls: " .. math.floor(Atlas.Player.LocalPlayer.CoreStats.Honey.Value / costObj.Value)
        end
        return
      else
        return
      end
    end
  end)(toysUI)
  Atlas.UI.AddButton("Refresh Available Rolls", section2, v23)

  -- Section: Hive
  section2 = Atlas.UI.AddSection("Hive", tab, v14)
  _R[65]("Select Position", "Bee Position", section2, hiveCfg, "bee", bit32.bxor(_R[5], 316786316))
  v9 = {}
  for _f_51, _f_52 in pairs(Atlas.Modules.BeeTypes) do
    k = _f_51
    v = _f_52
    if v.Rarity ~= "Event" then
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
      local v1, v2
      v1 = _c1_1[Atlas.Modules.BeeTypes[p1].Rarity]
      v2 = _c1_1[Atlas.Modules.BeeTypes[p2].Rarity]
      if v1 ~= v2 then
        return v1 < v2
      else
        return p1 < p2
      end
    end
  end)(section)
  table.sort(v9, tab)
  v23 = (function(_c1_1)
    return function()
      local v6, v7, v9, v10
      Atlas.State.Trackers.giftedbasicnextwake = nil
      Atlas.State.Trackers.mutationsnextwake = nil
      Atlas.State.Trackers.lvlupnextwake = nil
      Atlas.State.Trackers.rjnextwake = v10
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = _c1_1.giftedbasic
      if not v9 then
        v9 = _c1_1.rj
        if not v9 then
          v9 = _c1_1.mutations
          if not v9 then
            v9 = _c1_1.lvlup
          end
        end
      end
      v6(v7, "hive", v9, Atlas.TaskManager.task1, "cancelled", true)
      return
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
      local i, item, v10, v14
      if p1 then
        v14 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
        v10 = {}
        item = v10
        item[1] = "RollToLegendary"
        item[2] = "RollToMythic"
        item[3] = "RollToMutation"
        item[4] = "RollToGifted"
        for i, item in ipairs(v10) do
          p1 = v14[item]
          if p1 and not (_u1_1[1][_u1_1[2]] and not (os.clock() - _u1_1[1][_u1_1[2]] > 5)) then
            _u1_1[1][_u1_1[2]] = os.clock()
            Atlas.UI.Controls.ToggleSwitch(_c1_2.rj, false, true)
            Atlas.UI.Notify("Auto Royal Jelly", "You have " .. item .. " enabled.\nAre you sure you want to continue?")
            return
          end
        end
      end
      _c1_3()
      return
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
      local i, item, v5, v7, v13
      v13 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, v13, "Settings")
      v7 = {}
      item = v7
      item[1] = "RollToLegendary"
      item[2] = "RollToMythic"
      item[3] = "RollToGifted"
      for i, item in ipairs(v7) do
        v5 = v13[item]
        if v5 and not (_u1_1[1][_u1_1[2]] and not (os.clock() - _u1_1[1][_u1_1[2]] > 5)) then
          _u1_1[1][_u1_1[2]] = os.clock()
          Atlas.UI.Controls.ToggleSwitch(_c1_2.mutations, false, true)
          Atlas.UI.Notify("Auto Mutations", "You have " .. item .. " enabled.\nAre you sure you want to continue?")
          return true
        end
      end
      return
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
      _c1_1.honeyneeded.Text = "Honey Needed: " .. Atlas.Utils.FormatNumber(Atlas.Features.LevelUpHive(nil, true))
      return
    end
  end)(toysUI)
  Atlas.UI.AddButton("Refresh Honey", section2, _R[16])
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 29)
  return
end
