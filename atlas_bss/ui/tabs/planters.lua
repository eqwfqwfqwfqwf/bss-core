-- ============================================================================
-- Atlas BSS :: ui/tabs/planters.lua
-- UI Tab 6: Planters — Atlas Glass UI v4 (Sub-Tabs: Timers & Core, Nectar & Slots, Cycles & Rewards)
-- ============================================================================

return function(Atlas)
  local plantersUI = {}
  Atlas.UI.Elements.planters = plantersUI

  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local C = Atlas.UI.Components
  local _, tabRec = Atlas.UI.AddTab("Planters", 6, Icons.Ids.planters, true)
  local coreCol1, coreCol2 = tabRec.AddSubTab("Timers & Core", "clock", true)
  local slotCol1, slotCol2 = tabRec.AddSubTab("Nectar & Slots", "droplet", false)
  local cycCol1, cycCol2 = tabRec.AddSubTab("Cycles & Rewards", "gift", false)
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

  -- === Sub-Tab 1 (Timers & Core, Col 1): Planters ===
  local plantersSec = Atlas.UI.AddSection("Planters", coreCol1, nil, { Icon = "planters" })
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
  end, plantersCfg, "method")

  -- === Sub-Tab 1 (Timers & Core, Col 2): Planter Timers (Liquid Glass Live Slot Cards) ===
  local timersSec = Atlas.UI.AddSection("Planter Timers", coreCol1, coreCol2, { Icon = "clock" })
  local planterSlots = {}
  local parsePlanterDisplay
  local updateSlotVisual

  local function setCustomColorAttr(inst, flag)
    if not inst then return end
    pcall(function()
      if type(inst.SetAttribute) == "function" then
        inst:SetAttribute("CustomColor", flag and true or nil)
      end
    end)
  end

  local function createPlanterSlotCard(slotIdx)
    local card = Instance.new("Frame")
    card.Name = "PlanterSlotCard_" .. tostring(slotIdx)
    card.LayoutOrder = slotIdx
    card.Size = UDim2.new(1, 0, 0, 70)
    T.ApplyCardStyle(card, {
      Bg = T.BgSubCard,
      Border = T.Border,
      Radius = 8,
      Padding = 8,
      LayoutPadding = 4,
      Gradient = true,
    })
    card.Parent = timersSec.Box

    local topRow = Instance.new("Frame")
    topRow.Name = "TopRow"
    topRow.BackgroundTransparency = 1
    topRow.BorderSizePixel = 0
    topRow.LayoutOrder = 1
    topRow.Size = UDim2.new(1, 0, 0, 26)
    topRow.Parent = card

    local artTile = Instance.new("Frame")
    artTile.Name = "PlanterArtTile"
    artTile.BackgroundColor3 = T.BgSurface
    artTile.BorderSizePixel = 0
    artTile.Size = UDim2.fromOffset(26, 26)
    T.ApplyCorner(artTile, 6)
    local artStroke = T.ApplyStroke(artTile, T.Border, 1, 0.4)
    T.BindRole(artTile, "BackgroundColor3", "BgSurface")
    if artStroke then T.BindRole(artStroke, "Color", "Border") end
    artTile.Parent = topRow

    local artImg = Instance.new("ImageLabel")
    artImg.Name = "PlanterIcon"
    artImg.BackgroundTransparency = 1
    artImg.Image = Icons.Ids.planters
    artImg.ImageColor3 = T.TextMuted
    artImg.ScaleType = Enum.ScaleType.Fit
    artImg.AnchorPoint = Vector2.new(0.5, 0.5)
    artImg.Position = UDim2.fromScale(0.5, 0.5)
    artImg.Size = UDim2.fromOffset(22, 22)
    artImg.Parent = artTile

    local statusPill = C.CreateBadge(topRow, { Text = "EMPTY", Variant = "neutral", Width = 64, FontRole = "Mono" })
    statusPill.Name = "StatusPill"
    statusPill.AnchorPoint = Vector2.new(1, 0.5)
    statusPill.Position = UDim2.new(1, 0, 0.5, 0)
    local statusStroke = T.FindChild and T.FindChild(statusPill, nil, "UIStroke") or nil

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "PlanterTitle" .. tostring(slotIdx)
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Heading")
    titleLbl.Text = "Planter " .. tostring(slotIdx)
    titleLbl.TextColor3 = T.TextMuted
    titleLbl.TextSize = 12
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(34, 0)
    titleLbl.Size = UDim2.new(1, -102, 1, 0)
    titleLbl.Parent = topRow

    local metaLbl = Instance.new("TextLabel")
    metaLbl.Name = "PlanterMeta" .. tostring(slotIdx)
    metaLbl.BackgroundTransparency = 1
    metaLbl.BorderSizePixel = 0
    metaLbl.LayoutOrder = 2
    T.ApplyFont(metaLbl, "MonoReg")
    metaLbl.Text = "No planter active"
    metaLbl.TextColor3 = T.TextMuted
    metaLbl.TextSize = 11
    metaLbl.TextXAlignment = Enum.TextXAlignment.Left
    metaLbl.TextTruncate = Enum.TextTruncate.AtEnd
    metaLbl.Size = UDim2.new(1, 0, 0, 14)
    metaLbl.Parent = card

    -- Backing canonical label preserving exact plantersUI.planter1..3.Text contract
    local textLbl = Instance.new("TextLabel")
    textLbl.Name = "PlanterLabel" .. tostring(slotIdx)
    textLbl.BackgroundTransparency = 1
    textLbl.Visible = false
    textLbl.TextSize = 11
    textLbl.Text = "Planter " .. tostring(slotIdx) .. ": --"
    textLbl.Size = UDim2.fromOffset(0, 0)
    textLbl.Parent = topRow

    local _, barFill = C.CreateProgressBar(card, { Order = 3, Height = 5 })

    local slotRec = {
      card = card,
      artImg = artImg,
      statusPill = statusPill,
      statusStroke = statusStroke,
      titleLbl = titleLbl,
      metaLbl = metaLbl,
      textLbl = textLbl,
      barFill = barFill,
      _syncing = false,
    }
    planterSlots[slotIdx] = slotRec

    local okSig, sig = pcall(function()
      if type(textLbl.GetPropertyChangedSignal) == "function" then
        return textLbl:GetPropertyChangedSignal("Text")
      end
      return textLbl.Changed
    end)
    if okSig and sig then
      pcall(function()
        local conn = sig:Connect(function(prop)
          if (prop == nil or prop == "Text") and not slotRec._syncing and type(updateSlotVisual) == "function" then
            local raw = tostring(textLbl.Text or "")
            local isEmpty = (raw == "" or string.find(raw, ": %-%-$") ~= nil or raw == "--")
            if isEmpty then
              updateSlotVisual(slotIdx, nil, raw)
            else
              local pName = string.match(raw, "^([^:]+):")
              updateSlotVisual(slotIdx, { Name = pName, Type = pName }, raw)
            end
          end
        end)
        if conn and Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
          Atlas.ConnectionManager:Add("planter_slot_sync_" .. tostring(slotIdx), conn)
        end
      end)
    end
    return textLbl
  end

  plantersUI.planter1 = createPlanterSlotCard(1)
  plantersUI.planter2 = createPlanterSlotCard(2)
  plantersUI.planter3 = createPlanterSlotCard(3)
  plantersUI.slot_cards = planterSlots

  local function resolvePlanterArt(potType)
    if type(potType) ~= "string" or potType == "" then
      return nil
    end
    local pMap = Icons.Ids and Icons.Ids.Planters
    if type(pMap) ~= "table" then return nil end
    if pMap[potType] then return pMap[potType] end
    if pMap[potType .. " Planter"] then return pMap[potType .. " Planter"] end
    local spaced = potType:gsub("(%l)(%u)", "%1 %2")
    if pMap[spaced] then return pMap[spaced] end
    if pMap[spaced .. " Planter"] then return pMap[spaced .. " Planter"] end
    local lo = string.lower(potType:gsub("[Pp]lanter", ""):gsub("[%s%-]", ""))
    if lo ~= "" then
      for k, url in pairs(pMap) do
        if type(k) == "string" and k ~= "None" then
          local kl = string.lower(k:gsub("[Pp]lanter", ""):gsub("[%s%-]", ""))
          if kl == lo or string.find(kl, lo, 1, true) then
            return url
          end
        end
      end
    end
    return nil
  end

  parsePlanterDisplay = function(slotIdx, entry, nextText, isReady)
    local raw = tostring(nextText or "")
    local fallbackTitle = "Planter " .. tostring(slotIdx)
    if not entry then
      return fallbackTitle, "No planter active"
    end
    local titleStr, rest = string.match(raw, "^%s*([^:]+):%s*(.-)%s*$")
    if not titleStr or titleStr == "" then
      titleStr = tostring(entry.Name or entry.Type or fallbackTitle)
      rest = raw
    end
    local fieldStr = string.match(rest, "%(([^%(%)]+)%)%s*$")
    local core = fieldStr and string.gsub(rest, "%s*%([^%(%)]+%)%s*$", "") or rest
    local etaPart = string.match(core, "|%s*(.-)%s*$")
    if not etaPart then
      local strippedPct = string.gsub(core, "^%s*%d+%%%s*", "")
      if strippedPct ~= "" then
        etaPart = strippedPct
      end
    end
    if isReady and (not etaPart or etaPart == "") then
      etaPart = "Ready to harvest"
    end
    local metaStr
    if fieldStr and etaPart and etaPart ~= "" then
      metaStr = fieldStr .. " • " .. etaPart
    elseif fieldStr then
      metaStr = fieldStr
    elseif etaPart and etaPart ~= "" then
      metaStr = etaPart
    else
      metaStr = isReady and "Ready to harvest" or "Growing..."
    end
    return titleStr, metaStr
  end

  updateSlotVisual = function(slotIdx, entry, nextText)
    local sc = planterSlots[slotIdx]
    if not sc then return end
    sc._syncing = true
    if sc.textLbl.Text ~= nextText then
      sc.textLbl.Text = nextText
    end
    sc._syncing = false
    if not entry then
      sc.titleLbl.Text = "Planter " .. tostring(slotIdx)
      sc.titleLbl.TextColor3 = T.TextMuted
      sc.metaLbl.Text = "No planter active"
      sc.metaLbl.TextColor3 = T.TextMuted
      sc.artImg.Image = Icons.Ids.planters
      sc.artImg.ImageColor3 = T.TextMuted
      sc.barFill.Size = UDim2.new(0, 0, 1, 0)
      setCustomColorAttr(sc.barFill, false)
      sc.barFill.BackgroundColor3 = T.Accent
      setCustomColorAttr(sc.statusPill, false)
      setCustomColorAttr(sc.statusStroke, false)
      sc.statusPill.Text = "EMPTY"
      sc.statusPill.BackgroundColor3 = T.BgSurface
      sc.statusPill.TextColor3 = T.TextSecondary
      if sc.statusStroke then sc.statusStroke.Color = T.Border end
      return
    end
    local pctNum = tonumber(entry.GrowthPercent)
    if not pctNum and type(nextText) == "string" then
      local parsedPct = string.match(nextText, "(%d+)%%")
      if parsedPct then pctNum = (tonumber(parsedPct) or 0) / 100 end
    end
    pctNum = math.clamp(pctNum or 0, 0, 1)
    local isReady = (pctNum >= 0.999) or (type(nextText) == "string" and string.find(string.lower(nextText), "ready", 1, true) ~= nil)
    if isReady then pctNum = 1 end

    local titleStr, metaStr = parsePlanterDisplay(slotIdx, entry, nextText, isReady)
    sc.titleLbl.Text = titleStr
    sc.titleLbl.TextColor3 = T.TextPrimary
    sc.metaLbl.Text = metaStr
    sc.metaLbl.TextColor3 = isReady and T.Success or T.TextSecondary

    local artUrl = resolvePlanterArt(entry.Type or entry.Name or titleStr)
    if artUrl then
      sc.artImg.Image = artUrl
      sc.artImg.ImageColor3 = Color3.new(1, 1, 1)
    else
      sc.artImg.Image = Icons.Ids.planters
      sc.artImg.ImageColor3 = T.Success
    end
    sc.barFill.Size = UDim2.new(pctNum, 0, 1, 0)
    if isReady then
      setCustomColorAttr(sc.barFill, true)
      sc.barFill.BackgroundColor3 = T.Success
      setCustomColorAttr(sc.statusPill, true)
      setCustomColorAttr(sc.statusStroke, true)
      sc.statusPill.Text = "READY"
      sc.statusPill.BackgroundColor3 = T.SuccessSoft
      sc.statusPill.TextColor3 = T.Success
      if sc.statusStroke then sc.statusStroke.Color = T.Success end
    else
      setCustomColorAttr(sc.barFill, false)
      sc.barFill.BackgroundColor3 = T.Accent
      setCustomColorAttr(sc.statusPill, true)
      setCustomColorAttr(sc.statusStroke, true)
      sc.statusPill.Text = tostring(math.floor(pctNum * 100 + 0.5)) .. "%"
      sc.statusPill.BackgroundColor3 = T.InfoSoft
      sc.statusPill.TextColor3 = T.Cyan
      if sc.statusStroke then sc.statusStroke.Color = T.Cyan end
    end
  end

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
        updateSlotVisual(slot, entry, nextText)
      end
      slot = slot + 1
    end
    for s = slot, 3 do
      updateSlotVisual(s, nil, "Planter " .. s .. ": --")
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

  -- === Sub-Tab 2 (Nectar & Slots, Col 2): Manual Planter 1..3 ===
  local manualUI = {}
  plantersUI.manual = manualUI
  for idx = 1, 3 do
    local pSec = Atlas.UI.AddSection("Planter " .. idx, slotCol1, slotCol2, { Icon = "planters" })
    local pCfg = plantersCfg.manual["planter" .. idx]
    manualUI[idx] = pSec
    manualUI["harvest" .. idx] = Atlas.UI.AddToggle("Auto Harvest", pSec, onPlantersChanged, pCfg, "harvest")
    manualUI["plant" .. idx] = Atlas.UI.AddToggle("Auto Plant", pSec, onPlantersChanged, pCfg, "plant")
    if idx == 1 then
      manualUI.farmfield = Atlas.UI.AddToggle("Farm In Field", pSec, onPlantersChanged, plantersCfg.manual, "farmfield")
    end
    manualUI["ignoresmoking" .. idx] = Atlas.UI.AddToggle("Don't Harvest Smoking", pSec, onPlantersChanged, pCfg, "ignoresmoking")
    manualUI["planter" .. idx] = Atlas.UI.AddDropdown("Planter", pSec, ALL_PLANTERS, nil, onPlantersChanged, pCfg, "planter", { Planter = true })
    manualUI["field" .. idx .. "1"] = Atlas.UI.AddDropdown("Field 1", pSec, Atlas.State.FieldTokens, true, onPlantersChanged, pCfg, "field1", { Field = true })
    for fIdx = 2, 4 do
      manualUI["field" .. idx .. fIdx] = Atlas.UI.AddDropdown("Field " .. fIdx, pSec, Atlas.State.FieldTokens, true, onPlantersChanged, pCfg, "field" .. fIdx, { Field = true, Start = "None" })
    end
    manualUI["harvestatpercentage" .. idx] = Atlas.UI.AddToggle("Harvest At Percentage", pSec, onPlantersChanged, pCfg, "harvestatpercentage")
    manualUI["harvestat" .. idx] = Atlas.UI.AddSlider("Harvest At", pSec, onPlantersChanged, 1, 100, pCfg, "harvestat", { Left = true })
    manualUI["harvestaftertime" .. idx] = Atlas.UI.AddToggle("Harvest After Time", pSec, onPlantersChanged, pCfg, "harvestaftertime")
    manualUI["timetoharvest" .. idx] = Atlas.UI.AddSlider("Time To Harvest (hours)", pSec, onPlantersChanged, 1, 16, pCfg, "timetoharvest", { Left = true })
  end

  -- === Sub-Tab 2 (Nectar & Slots, Col 1): Nectar ===
  local nectarUI = {}
  plantersUI.nectar = nectarUI
  local nectarSec = Atlas.UI.AddSection("Nectar", slotCol1, nil, { Icon = "droplet" })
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
  end, nectarCfg, "preset")

  nectarUI.allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", nectarSec, ALL_PLANTERS, nil, onPlantersChanged, nectarCfg, "allowedplanters", { Planter = true, Multiple = true })
  nectarUI.blacklistedfields = Atlas.UI.AddDropdown("Allowed Fields", nectarSec, Atlas.State.FieldTokens, true, onPlantersChanged, nectarCfg, "blacklistedfields", { Field = true, Multiple = true, Blacklist = true })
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
    Atlas.UI.AddDivider(nectarSec, 22, { Title = nName .. " Nectar" })
    nectarUI["farm" .. nName] = Atlas.UI.AddToggle("Farm " .. nName .. " Nectar", nectarSec, onCustomNectarChanged, nectarCfg, lowerName)
    nectarUI[nName .. "p"] = Atlas.UI.AddSlider("Priority", nectarSec, onCustomNectarChanged, 1, 5, nectarCfg, lowerName .. "p", { Left = true })
    nectarUI[nName .. "min"] = Atlas.UI.AddSlider("Minimum (hours)", nectarSec, onCustomNectarChanged, 1, 24, nectarCfg, lowerName .. "min", { Left = true })
  end
  Atlas.UI.AddLabel("Priority 1 is more important", nectarSec, true, { Muted = true })

  -- === Sub-Tab 3 (Cycles & Rewards, Col 1): Cycles 1..5 ===
  local cyclesUI = {}
  plantersUI.cycles = cyclesUI
  for cIdx = 1, 5 do
    local cSec = Atlas.UI.AddSection("Cycle " .. cIdx, cycCol1, nil, { Icon = "refresh" })
    local cCfg = plantersCfg.cycles["cycle" .. cIdx]
    cyclesUI[cIdx] = cSec
    cyclesUI["harvestatpercentage" .. cIdx] = Atlas.UI.AddToggle("Harvest At Percentage", cSec, onPlantersChanged, cCfg, "harvestatpercentage")
    cyclesUI["harvestat" .. cIdx] = Atlas.UI.AddSlider("Harvest At", cSec, onPlantersChanged, 1, 100, cCfg, "harvestat", { Left = true })
    cyclesUI["harvestaftertime" .. cIdx] = Atlas.UI.AddToggle("Harvest After Time", cSec, onPlantersChanged, cCfg, "harvestaftertime")
    cyclesUI["timetoharvest" .. cIdx] = Atlas.UI.AddSlider("Time To Harvest (hours)", cSec, onPlantersChanged, 1, 6, cCfg, "timetoharvest", { Left = true })
    cyclesUI["ignoresmoking" .. cIdx] = Atlas.UI.AddToggle("Don't Harvest Smoking", cSec, onPlantersChanged, cCfg, "ignoresmoking")
    for pIdx = 1, 3 do
      local slotCfg = cCfg["planter" .. pIdx]
      Atlas.UI.AddDivider(cSec, 22, { Title = "Planter " .. pIdx })
      cyclesUI["planter" .. cIdx .. pIdx] = Atlas.UI.AddDropdown("Planter", cSec, CYCLE_PLANTERS, nil, onPlantersChanged, slotCfg, "planter", { Planter = true })
      cyclesUI["field" .. cIdx .. pIdx] = Atlas.UI.AddDropdown("Field", cSec, Atlas.State.FieldTokens, true, onPlantersChanged, slotCfg, "field", { Field = true })
    end
  end

  -- === Sub-Tab 3 (Cycles & Rewards, Col 2): Monthly Rewards ===
  local rewardsUI = {}
  plantersUI.rewards = rewardsUI
  local rewardsCfg = plantersCfg.rewards
  local rewardsSec = Atlas.UI.AddSection("Monthly Rewards", cycCol1, cycCol2, { Icon = "gift", Badge = "BETA", BadgeVariant = "warning", BadgeWidth = 52 })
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
  end, { Variant = "ghost", Icon = "terminal" })
end
