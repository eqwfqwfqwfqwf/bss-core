-- ============================================================================
-- Atlas BSS :: ui/tabs/planters.lua
-- UI Tab 6: Planters (Auto Planters, Timers, Manual/Nectar Presets, Cycles, Monthly Rewards)
-- ============================================================================

return function(Atlas)
  local plantersUI = {}
  Atlas.UI.Elements.planters = plantersUI

  local leftCol, _, rightCol = Atlas.UI.AddTab("Planters", 6, "rbxassetid://10747362748", true)
  local isDesktop = (rightCol ~= nil) or (Atlas._R and Atlas._R[82])
  local plantersCfg = Atlas.Config.planters

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local refreshPlanterTimers = nil

  local function onPlantersChanged()
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers.planters
    if type(fn) == "function" then
      fn()
    end
    if type(refreshPlanterTimers) == "function" then
      pcall(refreshPlanterTimers)
    end
  end

  local ALL_PLANTERS = {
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

  local CYCLE_PLANTERS = { "None" }
  for _, planterName in ipairs(ALL_PLANTERS) do
    table.insert(CYCLE_PLANTERS, planterName)
  end

  -- === Left Column: Planters ===
  local plantersSec = Atlas.UI.AddSection("Planters", leftCol)
  plantersUI.enabled = Atlas.UI.AddToggle("Auto Planters", plantersSec, onPlantersChanged, plantersCfg, "enabled")

  plantersUI.method = Atlas.UI.AddDropdown("Method", plantersSec, { "Manual", "Nectar", "Cycles" }, nil, function(methodName)
    local isManual = (methodName == "Manual")
    local isNectar = (methodName == "Nectar")
    local isCycles = (methodName == "Cycles")
    if isManual or isNectar or isCycles then
      if type(plantersUI.cycles) == "table" then
        for i = 1, 5 do
          if plantersUI.cycles[i] and plantersUI.cycles[i].Instance then
            plantersUI.cycles[i].Instance.Visible = isCycles
          end
        end
      end
      if type(plantersUI.manual) == "table" then
        for i = 1, 3 do
          if plantersUI.manual[i] and plantersUI.manual[i].Instance then
            plantersUI.manual[i].Instance.Visible = isManual
          end
        end
      end
      if type(plantersUI.nectar) == "table" and plantersUI.nectar.folder and plantersUI.nectar.folder.Instance then
        plantersUI.nectar.folder.Instance.Visible = isNectar
      end
    end
    onPlantersChanged()
  end, plantersCfg, "method", { Width = 250 })
  Atlas.UI.Controls.ToggleFolder(plantersSec, true)

  -- === Right Column: Planter Timers ===
  local timersSec = Atlas.UI.AddSection("Planter Timers", leftCol, rightCol)
  plantersUI.planter1 = Atlas.UI.AddLabel("Planter 1: --", timersSec)
  plantersUI.planter2 = Atlas.UI.AddLabel("Planter 2: --", timersSec)
  plantersUI.planter3 = Atlas.UI.AddLabel("Planter 3: --", timersSec)

  local function fetchActivePlanters()
    if Atlas.Features and Atlas.Features.GetActivePlanters then
      local okP, resP = pcall(Atlas.Features.GetActivePlanters)
      if okP and type(resP) == "table" then
        return resP
      end
    elseif Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.GameModules and Atlas.GameModules.CheckNearbyPlanters then
      local okU, resU = pcall(Atlas.Runtime.getUpvalue, Atlas.GameModules.CheckNearbyPlanters, 1)
      if okU and type(resU) == "table" then
        return resU
      end
    end
    return nil
  end

  local function collectMyActivePlanters(activeList)
    local mine = {}
    if type(activeList) ~= "table" then
      return mine
    end
    for k, entry in pairs(activeList) do
      if type(entry) == "table" and entry.IsMine and entry.Active ~= false and not entry.Collected then
        table.insert(mine, {
          key = tostring(entry.ActorID or entry.Type or k),
          entry = entry,
        })
      end
    end
    table.sort(mine, function(a, b)
      return a.key < b.key
    end)
    return mine
  end

  refreshPlanterTimers = function()
    local activeList = fetchActivePlanters()
    local mine = collectMyActivePlanters(activeList)
    local slot = 1
    for _, item in ipairs(mine) do
      if slot > 3 then
        break
      end
      local entry = item.entry
      local lbl = plantersUI["planter" .. slot]
      if lbl then
        local text = nil
        if Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.timer then
          local okT, resT = pcall(Atlas.State.PlanterData.timer, entry, true)
          if okT and type(resT) == "string" then
            text = resT
          end
        end
        local nextText = text or ("Planter " .. slot .. ": --")
        if lbl.Text ~= nextText then
          lbl.Text = nextText
        end
      end
      slot = slot + 1
    end
    for s = slot, 3 do
      local lbl = plantersUI["planter" .. s]
      local emptyText = "Planter " .. s .. ": --"
      if lbl and lbl.Text ~= emptyText then
        lbl.Text = emptyText
      end
    end
  end

  if Atlas.Features then
    Atlas.Features.RefreshPlanterTimers = refreshPlanterTimers
  end

  Atlas.ThreadManager:Add("planters", function()
    while Atlas.State and Atlas.State.SyncCounter ~= nil do
      pcall(refreshPlanterTimers)
      task.wait(1)
    end
  end)

  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(timersSec, true)
  end

  -- === Left Column: Manual Planter 1..3 ===
  local manualUI = {}
  plantersUI.manual = manualUI
  for idx = 1, 3 do
    local pSec = Atlas.UI.AddSection("Planter " .. idx, leftCol)
    local pCfg = plantersCfg.manual["planter" .. idx]
    manualUI[idx] = pSec
    manualUI["harvest" .. idx] = Atlas.UI.AddToggle("Auto Harvest", pSec, onPlantersChanged, pCfg, "harvest")
    manualUI["plant" .. idx] = Atlas.UI.AddToggle("Auto Plant", pSec, onPlantersChanged, pCfg, "plant")
    if idx == 1 then
      manualUI.farmfield = Atlas.UI.AddToggle("Farm In Field", pSec, onPlantersChanged, plantersCfg.manual, "farmfield")
    end
    manualUI["ignoresmoking" .. idx] = Atlas.UI.AddToggle("Don't Harvest Smoking", pSec, onPlantersChanged, pCfg, "ignoresmoking")
    manualUI["planter" .. idx] = Atlas.UI.AddDropdown("Planter", pSec, ALL_PLANTERS, nil, onPlantersChanged, pCfg, "planter", { Planter = true, Width = 250 })
    manualUI["field" .. idx .. "1"] = Atlas.UI.AddDropdown("Field 1", pSec, Atlas.State.FieldTokens, true, onPlantersChanged, pCfg, "field1", { Field = true, Width = 250 })
    for fIdx = 2, 4 do
      manualUI["field" .. idx .. fIdx] = Atlas.UI.AddDropdown("Field " .. fIdx, pSec, Atlas.State.FieldTokens, true, onPlantersChanged, pCfg, "field" .. fIdx, { Field = true, Start = "None", Width = 250 })
    end
    manualUI["harvestatpercentage" .. idx] = Atlas.UI.AddToggle("Harvest At Percentage", pSec, onPlantersChanged, pCfg, "harvestatpercentage")
    manualUI["harvestat" .. idx] = Atlas.UI.AddSlider("Harvest At", pSec, onPlantersChanged, 1, 100, pCfg, "harvestat", { Left = true })
    manualUI["harvestaftertime" .. idx] = Atlas.UI.AddToggle("Harvest After Time", pSec, onPlantersChanged, pCfg, "harvestaftertime")
    manualUI["timetoharvest" .. idx] = Atlas.UI.AddSlider("Time To Harvest (hours)", pSec, onPlantersChanged, 1, 16, pCfg, "timetoharvest", { Left = true })
  end

  -- === Left Column: Nectar ===
  local nectarUI = {}
  plantersUI.nectar = nectarUI
  local nectarSec = Atlas.UI.AddSection("Nectar", leftCol)
  local nectarCfg = plantersCfg.nectar
  nectarUI.folder = nectarSec

  nectarUI.farmfield = Atlas.UI.AddToggle("Farm In Field", nectarSec, onPlantersChanged, nectarCfg, "farmfield")
  nectarUI.ignoresmoking = Atlas.UI.AddToggle("Don't Harvest Smoking", nectarSec, onPlantersChanged, nectarCfg, "ignoresmoking")
  nectarUI.ignorefielddeg = Atlas.UI.AddToggle("Ignore Field Degradation", nectarSec, onPlantersChanged, nectarCfg, "ignorefielddeg")

  local NECTAR_PRESETS = {
    Blue = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" },
    Red = { "Invigorating", "Refreshing", "Motivating", "Satisfying", "Comforting" },
    White = { "Satisfying", "Motivating", "Refreshing", "Comforting", "Invigorating" },
  }

  nectarUI.preset = Atlas.UI.AddDropdown("Preset", nectarSec, { "Blue", "Red", "White", "Custom" }, nil, function(presetName)
    local order = NECTAR_PRESETS[presetName]
    if order then
      local prevSup = Atlas.State and Atlas.State.SuppressConfigSave
      if Atlas.State then Atlas.State.SuppressConfigSave = true end
      for idx, nName in ipairs(order) do
        local minHours = (idx < 4 and 18) or (idx == 4 and 15) or 10
        Atlas.UI.Controls.ToggleSwitch(nectarUI["farm" .. nName], true, true)
        Atlas.UI.Controls.SetSlider(nectarUI[nName .. "p"], idx, true)
        Atlas.UI.Controls.SetSlider(nectarUI[nName .. "min"], minHours, true)
      end
      if Atlas.State then Atlas.State.SuppressConfigSave = prevSup end
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
    end
    onPlantersChanged()
  end, nectarCfg, "preset", { Width = 250 })

  nectarUI.allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", nectarSec, ALL_PLANTERS, nil, onPlantersChanged, nectarCfg, "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
  nectarUI.blacklistedfields = Atlas.UI.AddDropdown("Allowed Fields", nectarSec, Atlas.State.FieldTokens, true, onPlantersChanged, nectarCfg, "blacklistedfields", { Field = true, Multiple = true, Blacklist = true, Width = 250 })
  nectarUI.harvestatpercentage = Atlas.UI.AddToggle("Harvest At Percentage", nectarSec, onPlantersChanged, nectarCfg, "harvestatpercentage")
  nectarUI.harvestat = Atlas.UI.AddSlider("Harvest At", nectarSec, onPlantersChanged, 1, 100, nectarCfg, "harvestat", { Left = true })
  nectarUI.harvestaftertime = Atlas.UI.AddToggle("Harvest After Time", nectarSec, onPlantersChanged, nectarCfg, "harvestaftertime")
  nectarUI.timetoharvest = Atlas.UI.AddSlider("Time To Harvest (hours)", nectarSec, onPlantersChanged, 1, 6, nectarCfg, "timetoharvest", { Left = true })

  local function onCustomNectarChanged()
    Atlas.UI.Controls.SetDropdown(nectarUI.preset, "Custom")
    onPlantersChanged()
  end

  local NECTAR_NAMES = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }
  for _, nName in ipairs(NECTAR_NAMES) do
    local lowerName = string.lower(nName)
    nectarUI["farm" .. nName] = Atlas.UI.AddToggle("Farm " .. nName .. " Nectar", nectarSec, onCustomNectarChanged, nectarCfg, lowerName)
    nectarUI[nName .. "p"] = Atlas.UI.AddSlider("Priority", nectarSec, onCustomNectarChanged, 1, 5, nectarCfg, lowerName .. "p", { Left = true })
    nectarUI[nName .. "min"] = Atlas.UI.AddSlider("Minimum (hours)", nectarSec, onCustomNectarChanged, 1, 24, nectarCfg, lowerName .. "min", { Left = true })
  end
  Atlas.UI.AddLabel("Priority 1 is more important", nectarSec)
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(nectarSec, true)
  end

  -- === Left Column: Cycles 1..5 ===
  local cyclesUI = {}
  plantersUI.cycles = cyclesUI
  for cIdx = 1, 5 do
    local cSec = Atlas.UI.AddSection("Cycle " .. cIdx, leftCol)
    local cCfg = plantersCfg.cycles["cycle" .. cIdx]
    cyclesUI[cIdx] = cSec
    cyclesUI["harvestatpercentage" .. cIdx] = Atlas.UI.AddToggle("Harvest At Percentage", cSec, onPlantersChanged, cCfg, "harvestatpercentage")
    cyclesUI["harvestat" .. cIdx] = Atlas.UI.AddSlider("Harvest At", cSec, onPlantersChanged, 1, 100, cCfg, "harvestat", { Left = true })
    cyclesUI["harvestaftertime" .. cIdx] = Atlas.UI.AddToggle("Harvest After Time", cSec, onPlantersChanged, cCfg, "harvestaftertime")
    cyclesUI["timetoharvest" .. cIdx] = Atlas.UI.AddSlider("Time To Harvest (hours)", cSec, onPlantersChanged, 1, 6, cCfg, "timetoharvest", { Left = true })
    cyclesUI["ignoresmoking" .. cIdx] = Atlas.UI.AddToggle("Don't Harvest Smoking", cSec, onPlantersChanged, cCfg, "ignoresmoking")
    for pIdx = 1, 3 do
      local slotCfg = cCfg["planter" .. pIdx]
      Atlas.UI.AddDivider(cSec, 5)
      Atlas.UI.AddLabel("Planter " .. pIdx, cSec)
      cyclesUI["planter" .. cIdx .. pIdx] = Atlas.UI.AddDropdown("Planter", cSec, CYCLE_PLANTERS, nil, onPlantersChanged, slotCfg, "planter", { Planter = true, Width = 250 })
      cyclesUI["field" .. cIdx .. pIdx] = Atlas.UI.AddDropdown("Field", cSec, Atlas.State.FieldTokens, true, onPlantersChanged, slotCfg, "field", { Field = true, Width = 250 })
    end
  end

  -- === Right Column: Monthly Rewards ===
  local rewardsUI = {}
  plantersUI.rewards = rewardsUI
  local rewardsCfg = plantersCfg.rewards
  local rewardsSec = Atlas.UI.AddSection("Monthly Rewards", leftCol, rightCol)
  Atlas.UI.AddLabel("This is not done yet", rewardsSec)
  rewardsUI.enabled = Atlas.UI.AddToggle("Auto Monthly Rewards", rewardsSec, onPlantersChanged, rewardsCfg, "enabled")
  rewardsUI.swirled = Atlas.UI.AddToggle("Farm Swirled Wax", rewardsSec, onPlantersChanged, rewardsCfg, "swirled")
  rewardsUI.swirledp = Atlas.UI.AddDropdown("Swirled Wax Planters", rewardsSec, {
    "Plastic Planter",
    "Candy Planter",
    "Red Clay Planter",
    "Blue Clay Planter",
    "Tacky Planter",
    "Pesticide Planter",
    "Heat-Treated Planter",
    "Hydroponic Planter",
    "Petal Planter",
  }, nil, onPlantersChanged, rewardsCfg, "swirledp", { Planter = true, Multiple = true })
  rewardsUI.caustic = Atlas.UI.AddToggle("Farm Caustic Wax", rewardsSec, onPlantersChanged, rewardsCfg, "caustic")
  rewardsUI.causticp = Atlas.UI.AddDropdown("Caustic Wax Planters", rewardsSec, {
    "Plastic Planter",
    "Candy Planter",
    "Red Clay Planter",
    "Blue Clay Planter",
    "Tacky Planter",
    "Heat-Treated Planter",
    "Hydroponic Planter",
    "Petal Planter",
  }, nil, onPlantersChanged, rewardsCfg, "causticp", { Planter = true, Multiple = true })
  openModalButton("Configure Rewards", "Monthly Rewards", rewardsSec, rewardsCfg, "rewards")

  Atlas.UI.AddButton("Print Timers", rewardsSec, function()
    local activeList = fetchActivePlanters()
    local mine = collectMyActivePlanters(activeList)
    local printed = 0
    if Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.timer then
      for _, item in ipairs(mine) do
        local okT, resT = pcall(Atlas.State.PlanterData.timer, item.entry, true)
        if okT and type(resT) == "string" then
          printed = printed + 1
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
            Atlas.UI.Console.log("[Planters]", resT)
          end
        end
      end
    end
    if printed == 0 and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
      Atlas.UI.Console.log("No planter timers found.")
    end
  end)
end
