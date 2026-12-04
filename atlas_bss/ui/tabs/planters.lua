-- ============================================================================
-- Atlas BSS :: ui/tabs/planters.lua
-- UI Tab 5: Planters (Auto Planters, Manual/Nectar Presets, Cycles, Monthly Rewards)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local section, i, tab, v13, v14, section2, onPrintTimers, i2, plantersCfg, v20, v24, v25
  local v31, onPreset, i3, v34, i4, item, v39, plantersUI, v171
  plantersUI = {}
  Atlas.UI.Elements.planters = plantersUI
  tab, v13, v14 = Atlas.UI.AddTab("Planters", 0 --[[vm_key_Dp]] + 524354530, "rbxassetid://10747362748", true)
  plantersCfg = Atlas.Config.planters

  -- Section: Planters
  section = Atlas.UI.AddSection("Planters", tab)
  plantersUI.enabled = Atlas.UI.AddToggle("Auto Planters", section, Atlas.State.Timers.planters, plantersCfg, "enabled")
  v25 = (function(_c1_1)
    return function(p1)
      local isManual = (p1 == "Manual")
      local isNectar = (p1 == "Nectar")
      local isCycles = (p1 == "Cycles")
      if isManual or isNectar or isCycles then
        if type(_c1_1.cycles) == "table" then
          for i = 1, 5 do
            if _c1_1.cycles[i] and _c1_1.cycles[i].Instance then
              _c1_1.cycles[i].Instance.Visible = isCycles
            end
          end
        end
        if type(_c1_1.manual) == "table" then
          for i = 1, 3 do
            if _c1_1.manual[i] and _c1_1.manual[i].Instance then
              _c1_1.manual[i].Instance.Visible = isManual
            end
          end
        end
        if type(_c1_1.nectar) == "table" and _c1_1.nectar.folder and _c1_1.nectar.folder.Instance then
          _c1_1.nectar.folder.Instance.Visible = isNectar
        end
      end
      if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.planters then
        Atlas.State.Timers.planters()
      end
    end
  end)(plantersUI)
  plantersUI.method = Atlas.UI.AddDropdown("Method", section, { "Manual", "Nectar", "Cycles" }, nil, v25, plantersCfg, "method", { Width = 250 })
  Atlas.UI.Controls.ToggleFolder(section, true)

  -- Section: Planter Timers
  section2 = Atlas.UI.AddSection("Planter Timers", tab, v14)
  plantersUI.planter1 = Atlas.UI.AddLabel("Planter 1: 0?", section2)
  plantersUI.planter2 = Atlas.UI.AddLabel("Planter 2: 0?", section2)
  plantersUI.planter3 = Atlas.UI.AddLabel("Planter 3: 0?", section2)
  v171 = (function(_c1_1)
    return function()
      while Atlas.State and Atlas.State.SyncCounter ~= nil do
        local pl = nil
        if Atlas.Features and Atlas.Features.GetActivePlanters then
          local okP, resP = pcall(Atlas.Features.GetActivePlanters)
          if okP and type(resP) == "table" then
            pl = resP
          end
        elseif Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.GameModules and Atlas.GameModules.CheckNearbyPlanters then
          local okU, resU = pcall(Atlas.Runtime.getUpvalue, Atlas.GameModules.CheckNearbyPlanters, 1)
          if okU and type(resU) == "table" then
            pl = resU
          end
        end
        local slot = 1
        if type(pl) == "table" then
          for _, entry in ipairs(pl) do
            if slot > 3 then
              break
            end
            if type(entry) == "table" and entry.IsMine then
              local lbl = _c1_1["planter" .. slot]
              if lbl then
                local text = nil
                if Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.timer then
                  local okT, resT = pcall(Atlas.State.PlanterData.timer, entry, true)
                  if okT and type(resT) == "string" then
                    text = resT
                  end
                end
                lbl.Text = text or ("Planter " .. slot .. ": 0?")
              end
              slot = slot + 1
            end
          end
        end
        for s = slot, 3 do
          local lbl = _c1_1["planter" .. s]
          if lbl then
            lbl.Text = "Planter " .. s .. ": 0?"
          end
        end
        task.wait(5)
      end
    end
  end)(plantersUI)
  Atlas.ThreadManager:Add("planters", v171)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end
  v20 = {
    "Paper Planter",
    "Ticket Planter",
    "Sticker Planter",
    "Festive Planter",
    "Plastic Planter",
    "Candy Planter",
    "Red Clay Planter",
    "Blue Clay Planter",
    "Tacky Planter",
    "Pesticide Planter",
    "Petal Planter",
    "Heat-Treated Planter",
    "Hydroponic Planter",
    "The Planter Of Plenty",
  }
  v13 = {}
  plantersUI.manual = v13
  for _i_18 = 1, 3 do
    i2 = _i_18
    section = Atlas.UI.AddSection("Planter " .. i2, tab)
    v25 = plantersCfg.manual["planter" .. i2]
    v13[i2] = section
    v13["harvest" .. i2] = Atlas.UI.AddToggle("Auto Harvest", section, Atlas.State.Timers.planters, v25, "harvest")
    v13["plant" .. i2] = Atlas.UI.AddToggle("Auto Plant", section, Atlas.State.Timers.planters, v25, "plant")
    if i2 == 1 then
      v13.farmfield = Atlas.UI.AddToggle("Farm In Field", section, Atlas.State.Timers.planters, plantersCfg.manual, "farmfield")
    end
    v13["ignoresmoking" .. i2] = Atlas.UI.AddToggle("Don't Harvest Smoking", section, Atlas.State.Timers.planters, v25, "ignoresmoking")
    v13["planter" .. i2] = Atlas.UI.AddDropdown("Planter", section, v20, nil, Atlas.State.Timers.planters, v25, "planter", { Planter = true, Width = 250 })
    v13["field" .. i2 .. 1] = Atlas.UI.AddDropdown("Field 1", section, Atlas.State.FieldTokens, true, Atlas.State.Timers.planters, v25, "field1", { Field = true, Width = 250 })
    for _i_8 = 2, 4 do
      i = _i_8
      v13["field" .. i2 .. i] = Atlas.UI.AddDropdown("Field " .. i, section, Atlas.State.FieldTokens, true, Atlas.State.Timers.planters, v25, "field" .. i, { Field = true, Start = "None", Width = 250 })
    end
    v13["harvestatpercentage" .. i2] = Atlas.UI.AddToggle("Harvest At Percentage", section, Atlas.State.Timers.planters, v25, "harvestatpercentage")
    v13["harvestat" .. i2] = Atlas.UI.AddSlider("Harvest At", section, Atlas.State.Timers.planters, 1, 100, v25, "harvestat", { Left = true })
    v13["harvestaftertime" .. i2] = Atlas.UI.AddToggle("Harvest After Time", section, Atlas.State.Timers.planters, v25, "harvestaftertime")
    v13["timetoharvest" .. i2] = Atlas.UI.AddSlider("Time To Harvest (hours)", section, Atlas.State.Timers.planters, 1, 16, v25, "timetoharvest", { Left = true })
  end
  section2 = {}
  plantersUI.nectar = section2

  -- Section: Nectar
  v13 = Atlas.UI.AddSection("Nectar", tab)
  v25 = plantersCfg.nectar
  section2.folder = v13
  section2.farmfield = Atlas.UI.AddToggle("Farm In Field", v13, Atlas.State.Timers.planters, v25, "farmfield")
  section2.ignoresmoking = Atlas.UI.AddToggle("Don't Harvest Smoking", v13, Atlas.State.Timers.planters, v25, "ignoresmoking")
  section2.ignorefielddeg = Atlas.UI.AddToggle("Ignore Field Degradation", v13, Atlas.State.Timers.planters, v25, "ignorefielddeg")
  onPreset = (function(_c1_1)
    local NECTAR_PRESETS = {
      Blue = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" },
      Red = { "Invigorating", "Refreshing", "Motivating", "Satisfying", "Comforting" },
      White = { "Satisfying", "Motivating", "Refreshing", "Comforting", "Invigorating" },
    }
    return function(p1)
      local order = NECTAR_PRESETS[p1]
      if order then
        for idx, nName in ipairs(order) do
          local minHours = (idx < 4 and 18) or (idx == 4 and 15) or 10
          Atlas.UI.Controls.ToggleSwitch(_c1_1["farm" .. nName], true, true)
          Atlas.UI.Controls.SetSlider(_c1_1[nName .. "p"], idx, true)
          Atlas.UI.Controls.SetSlider(_c1_1[nName .. "min"], minHours, true)
        end
      end
      if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.planters then
        Atlas.State.Timers.planters()
      end
    end
  end)(section2)
  section2.preset = Atlas.UI.AddDropdown("Preset", v13, { "Blue", "Red", "White", "Custom" }, nil, onPreset, v25, "preset", { Width = 250 })
  section2.allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", v13, v20, nil, Atlas.State.Timers.planters, v25, "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
  section2.blacklistedfields = Atlas.UI.AddDropdown("Allowed Fields", v13, Atlas.State.FieldTokens, true, Atlas.State.Timers.planters, v25, "blacklistedfields", { Field = true, Multiple = true, Blacklist = true, Width = 250 })
  section2.harvestatpercentage = Atlas.UI.AddToggle("Harvest At Percentage", v13, Atlas.State.Timers.planters, v25, "harvestatpercentage")
  section2.harvestat = Atlas.UI.AddSlider("Harvest At", v13, Atlas.State.Timers.planters, 1, 100, v25, "harvestat", { Left = true })
  section2.harvestaftertime = Atlas.UI.AddToggle("Harvest After Time", v13, Atlas.State.Timers.planters, v25, "harvestaftertime")
  section2.timetoharvest = Atlas.UI.AddSlider("Time To Harvest (hours)", v13, Atlas.State.Timers.planters, 1, 6, v25, "timetoharvest", { Left = true })
  section = {}
  v34 = section
  v34[1] = "Comforting"
  v34[2] = "Motivating"
  v34[3] = "Satisfying"
  v34[4] = "Refreshing"
  v34[5] = "Invigorating"
  for _f_33, _f_34 in ipairs(section) do
    i3 = _f_33
    v34 = _f_34
    v24 = (function(_c1_1)
      return function()
        Atlas.UI.Controls.SetDropdown(_c1_1.preset, "Custom")
        Atlas.State.Timers.planters()
        return
      end
    end)(section2)
    section2["farm" .. v34] = Atlas.UI.AddToggle("Farm " .. v34 .. " Nectar", v13, v24, v25, string.lower(v34))
    v39 = (function(_c1_1)
      return function()
        Atlas.UI.Controls.SetDropdown(_c1_1.preset, "Custom")
        Atlas.State.Timers.planters()
        return
      end
    end)(section2)
    section2[v34 .. "p"] = Atlas.UI.AddSlider("Priority", v13, v39, 1, 5, v25, string.lower(v34) .. "p", { Left = true })
    v39 = (function(_c1_1)
      return function()
        Atlas.UI.Controls.SetDropdown(_c1_1.preset, "Custom")
        Atlas.State.Timers.planters()
        return
      end
    end)(section2)
    section2[v34 .. "min"] = Atlas.UI.AddSlider("Minimum (hours)", v13, v39, 1, 24, v25, string.lower(v34) .. "min", { Left = true })
  end
  Atlas.UI.AddLabel("Priority 1 is more important", v13)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(v13, true)
  end
  i2 = {}
  plantersUI.cycles = i2
  v13 = {}
  table.insert(v13, "None")
  for _f_36, _f_37 in ipairs(v20) do
    i4 = _f_36
    item = _f_37
    table.insert(v13, item)
  end
  for _i_34 = 1, 5 do
    v34 = _i_34
    section = Atlas.UI.AddSection("Cycle " .. v34, tab)
    v24 = plantersCfg.cycles["cycle" .. v34]
    i2[v34] = section
    i2["harvestatpercentage" .. v34] = Atlas.UI.AddToggle("Harvest At Percentage", section, Atlas.State.Timers.planters, v24, "harvestatpercentage")
    i2["harvestat" .. v34] = Atlas.UI.AddSlider("Harvest At", section, Atlas.State.Timers.planters, 1, 100, v24, "harvestat", { Left = true })
    i2["harvestaftertime" .. v34] = Atlas.UI.AddToggle("Harvest After Time", section, Atlas.State.Timers.planters, v24, "harvestaftertime")
    i2["timetoharvest" .. v34] = Atlas.UI.AddSlider("Time To Harvest (hours)", section, Atlas.State.Timers.planters, 1, 6, v24, "timetoharvest", { Left = true })
    i2["ignoresmoking" .. v34] = Atlas.UI.AddToggle("Don't Harvest Smoking", section, Atlas.State.Timers.planters, v24, "ignoresmoking")
    for _i_8_1 = 1, 3 do
      i = _i_8_1
      v31 = v24["planter" .. i]
      Atlas.UI.AddDivider(section, 5)
      Atlas.UI.AddLabel("Planter " .. i, section)
      i2["planter" .. v34 .. i] = Atlas.UI.AddDropdown("Planter", section, v13, nil, Atlas.State.Timers.planters, v31, "planter", { Planter = true, Width = 250 })
      i2["field" .. v34 .. i] = Atlas.UI.AddDropdown("Field", section, Atlas.State.FieldTokens, true, Atlas.State.Timers.planters, v31, "field", { Field = true, Width = 250 })
    end
  end
  i = {}
  plantersUI.rewards = i
  section = Atlas.Config.planters.rewards

  -- Section: Monthly Rewards
  section2 = Atlas.UI.AddSection("Monthly Rewards", tab, v14)
  Atlas.UI.AddLabel("This is not done yet", section2)
  i.enabled = Atlas.UI.AddToggle("Auto Monthly Rewards", section2, Atlas.State.Timers.planters, section, "enabled")
  i.swirled = Atlas.UI.AddToggle("Farm Swirled Wax", section2, Atlas.State.Timers.planters, section, "swirled")
  i.swirledp = Atlas.UI.AddDropdown("Swirled Wax Planters", section2, {
    "Plastic Planter",
    "Candy Planter",
    "Red Clay Planter",
    "Blue Clay Planter",
    "Tacky Planter",
    "Pesticide Planter",
    "Heat-Treated Planter",
    "Hydroponic Planter",
    "Petal Planter",
  }, nil, Atlas.State.Timers.planters, section, "swirledp", { Planter = true, Multiple = true })
  i.caustic = Atlas.UI.AddToggle("Farm Caustic Wax", section2, Atlas.State.Timers.planters, section, "caustic")
  i.causticp = Atlas.UI.AddDropdown("Caustic Wax Planters", section2, {
    "Plastic Planter",
    "Candy Planter",
    "Red Clay Planter",
    "Blue Clay Planter",
    "Tacky Planter",
    "Heat-Treated Planter",
    "Hydroponic Planter",
    "Petal Planter",
  }, nil, Atlas.State.Timers.planters, section, "causticp", { Planter = true, Multiple = true })
  _R[65]("Configure Rewards", "Monthly Rewards", section2, section, "rewards", bit32.bxor(_R[5], 316786316))
  onPrintTimers = function()
    Atlas.UI.Console.log("No planter timers found.")
    return
  end
  Atlas.UI.AddButton("Print Timers", section2, onPrintTimers)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
    return
  else
    return
  end
end
