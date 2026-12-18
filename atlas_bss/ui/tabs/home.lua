-- ============================================================================
-- Atlas BSS :: ui/tabs/home.lua
-- Hub 1 (Play) -> Sub-View: Dashboard — Compact Bento Command Center
-- ============================================================================

return function(Atlas)
  local homeUI = {}
  Atlas.UI.Elements.home = homeUI

  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local C = Atlas.UI.Components

  local leftCol, _, rightCol = Atlas.UI.AddTab("Home", 1, Icons.Ids.home, true, true)

  -- === Left Column: Compact 2x2 Bento KPI Grid + Efficiency Breakdown ===
  local telemetrySec = Atlas.UI.AddSection("Live Telemetry", leftCol, nil, { Icon = "activity" })

  local function makeKpiRow(parentBox, name, order, h)
    local row = Instance.new("Frame")
    row.Name = name
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, h)
    row.Parent = parentBox
    return row
  end

  local kpiRow1 = makeKpiRow(telemetrySec.Box, "KpiRow1", 1, 58)
  local honeyTile, honeyVal = C.CreateKpiTile(kpiRow1, {
    Name = "CardSessionHoney",
    Title = "SESSION HONEY",
    Icon = Icons.Ids.coins,
    IconTint = T.Accent,
    InitialValue = "0",
    ValueColor = T.TextPrimary,
    ValueSize = 18,
    FontRole = "Display",
    Size = UDim2.new(0.5, -3, 0, 58),
  })
  honeyTile.Position = UDim2.new(0, 0, 0, 0)
  homeUI.session_honey = honeyVal

  local hphTile, hphVal = C.CreateKpiTile(kpiRow1, {
    Name = "CardHoneyRate",
    Title = "HONEY / HOUR",
    Icon = Icons.Ids.trophy,
    IconTint = T.AccentSoft,
    InitialValue = "0",
    ValueColor = T.AccentSoft,
    ValueSize = 18,
    FontRole = "Display",
    Size = UDim2.new(0.5, -3, 0, 58),
  })
  hphTile.Position = UDim2.new(0.5, 3, 0, 0)
  homeUI.honey_per_hour = hphVal

  local kpiRow2 = makeKpiRow(telemetrySec.Box, "KpiRow2", 2, 68)
  local pollenTile, pollenVal = C.CreateKpiTile(kpiRow2, {
    Name = "CardPollenRate",
    Title = "POLLEN / SEC",
    Icon = Icons.Ids.gauge,
    IconTint = T.Cyan,
    InitialValue = "0/s",
    ValueColor = T.Cyan,
    ValueSize = 17,
    Mono = true,
    Size = UDim2.new(0.5, -3, 0, 68),
  })
  pollenTile.Position = UDim2.new(0, 0, 0, 0)
  homeUI.pollen_per_sec = pollenVal

  local uptimeTile, uptimeVal, srvVal = C.CreateKpiTile(kpiRow2, {
    Name = "CardUptime",
    Title = "UPTIME",
    Icon = Icons.Ids.activity,
    IconTint = T.Success,
    InitialValue = "00:00:00",
    SubInitial = "Srv 00:00:00",
    ValueColor = T.TextPrimary,
    ValueSize = 16,
    Mono = true,
    Size = UDim2.new(0.5, -3, 0, 68),
  })
  uptimeTile.Position = UDim2.new(0.5, 3, 0, 0)
  homeUI.uptime = uptimeVal
  homeUI.server_uptime = srvVal

  local effCard, _, _, stuckBadge = C.CreateCard(telemetrySec.Box, {
    Name = "CardEfficiency",
    Order = 3,
    Title = "EFFICIENCY",
    Icon = Icons.Ids.gauge,
    IconTint = T.Success,
    Height = 78,
    BadgeText = "0 STUCK",
    BadgeVariant = "neutral",
    BadgeWidth = 68,
    BadgeFontRole = "Mono",
  })

  local _, segs = C.CreateSegmentedBar(effCard, {
    { key = "field",   name = "FieldSeg",   label = "Field",   color = T.Success },
    { key = "travel",  name = "TravelSeg",  label = "Travel",  color = T.Accent, useAccent = true },
    { key = "convert", name = "ConvertSeg", label = "Convert", color = T.Cyan },
  }, { Order = 2, Height = 7, ShowLegend = true })

  homeUI.farm_efficiency = C.CreateText(effCard, {
    Name = "EfficiencyReadout",
    Order = 4,
    Text = "Field 0% | Travel 0% | Conv 0% | Stuck 0",
    Size = 10,
    FontRole = "Mono",
    Color = T.TextSecondary,
    Height = 14,
  })

  if segs.travel and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
    table.insert(Atlas.UI.Elements.uicolor, { segs.travel, T.Accent })
  end

  local function applyEfficiencyBars(fNum, tNum, cNum, stuckNum)
    if segs.field then segs.field.Size = UDim2.new(fNum / 100, 0, 1, 0) end
    if segs.travel then
      segs.travel.Position = UDim2.new(fNum / 100, 0, 0, 0)
      segs.travel.Size = UDim2.new(tNum / 100, 0, 1, 0)
    end
    if segs.convert then
      segs.convert.Position = UDim2.new((fNum + tNum) / 100, 0, 0, 0)
      segs.convert.Size = UDim2.new(cNum / 100, 0, 1, 0)
    end
    if stuckBadge then
      stuckBadge.Text = tostring(stuckNum) .. " STUCK"
      local stStroke = T.FindChild and T.FindChild(stuckBadge, nil, "UIStroke") or stuckBadge:FindFirstChildOfClass("UIStroke")
      if stuckNum > 0 then
        pcall(function() stuckBadge:SetAttribute("CustomColor", true) end)
        if stStroke then pcall(function() stStroke:SetAttribute("CustomColor", true) end) end
        stuckBadge.BackgroundColor3 = T.DangerSoft
        stuckBadge.TextColor3 = T.Danger
        if stStroke then stStroke.Color = T.Danger end
      else
        pcall(function() stuckBadge:SetAttribute("CustomColor", nil) end)
        if stStroke then pcall(function() stStroke:SetAttribute("CustomColor", nil) end) end
        stuckBadge.BackgroundColor3 = T.BgSurface
        stuckBadge.TextColor3 = T.TextSecondary
        if stStroke then stStroke.Color = T.Border end
      end
    end
  end

  local function syncEfficiencyVisuals()
    local txt = tostring((homeUI.farm_efficiency and homeUI.farm_efficiency.Text) or "")
    local fP, tP, cP, sC = string.match(txt, "Field%s+(%d+)%%%s*|%s*Travel%s+(%d+)%%%s*|%s*Conv%s+(%d+)%%%s*|%s*Stuck%s+(%d+)")
    local fNum = math.clamp(tonumber(fP) or 0, 0, 100)
    local tNum = math.clamp(tonumber(tP) or 0, 0, 100 - fNum)
    local cNum = math.clamp(tonumber(cP) or 0, 0, 100 - fNum - tNum)
    local stuckNum = tonumber(sC) or 0
    applyEfficiencyBars(fNum, tNum, cNum, stuckNum)
  end

  homeUI.updateTelemetry = function(data)
    if type(data) ~= "table" then return end
    local fNum = math.clamp(math.floor((tonumber(data.fieldPct) or 0) + 0.5), 0, 100)
    local tNum = math.clamp(math.floor((tonumber(data.travelPct) or 0) + 0.5), 0, 100 - fNum)
    local cNum = math.clamp(math.floor((tonumber(data.convertPct or data.convPct) or 0) + 0.5), 0, 100 - fNum - tNum)
    local stuckNum = math.max(0, math.floor(tonumber(data.stuckCount or data.stuckAborts) or 0))
    applyEfficiencyBars(fNum, tNum, cNum, stuckNum)
  end

  if homeUI.farm_efficiency then
    local okSig, sig = pcall(function()
      if type(homeUI.farm_efficiency.GetPropertyChangedSignal) == "function" then
        return homeUI.farm_efficiency:GetPropertyChangedSignal("Text")
      end
      return homeUI.farm_efficiency.Changed
    end)
    if okSig and sig then
      local okC, conn = pcall(function()
        return sig:Connect(function(prop)
          if prop == nil or prop == "Text" then syncEfficiencyVisuals() end
        end)
      end)
      if okC and conn and Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
        Atlas.ConnectionManager:Add("home_eff_sync", conn)
      end
    end
  end

  -- === Right Column: Engine Control & Quick Deck ===
  local masterSec = Atlas.UI.AddSection("Engine Control", leftCol, rightCol, { Icon = "shield" })

  local engineCard, _, _, statusPill = C.CreateCard(masterSec.Box, {
    Name = "CardEngineStatus",
    Order = -10,
    Title = "ENGINE STATUS",
    Icon = Icons.Ids.shield,
    IconTint = T.Accent,
    Height = 56,
    BadgeText = "RUNNING",
    BadgeVariant = "success",
    BadgeWidth = 76,
  })
  local statusDesc = C.CreateText(engineCard, {
    Name = "StatusDesc",
    Order = 2,
    Text = "Engine armed. Emergency stop cancels all tasks instantly.",
    Size = 11,
    FontRole = "Body",
    Color = T.TextSecondary,
    Height = 20,
  })

  local function updateMasterStatus(isStopped)
    if isStopped then
      if statusPill then
        statusPill.Text = "STOPPED"
        statusPill.BackgroundColor3 = T.DangerSoft
        statusPill.TextColor3 = T.Danger
        local pStroke = (T.FindChild and T.FindChild(statusPill, nil, "UIStroke")) or statusPill:FindFirstChildOfClass("UIStroke")
        if pStroke then pStroke.Color = T.Danger end
      end
      statusDesc.Text = "All automation paused. Turn Stop Everything OFF to resume."
    else
      if statusPill then
        statusPill.Text = "RUNNING"
        statusPill.BackgroundColor3 = T.SuccessSoft
        statusPill.TextColor3 = T.Success
        local pStroke = (T.FindChild and T.FindChild(statusPill, nil, "UIStroke")) or statusPill:FindFirstChildOfClass("UIStroke")
        if pStroke then pStroke.Color = T.Success end
      end
      statusDesc.Text = "Engine armed. Emergency stop cancels all tasks instantly."
    end
  end
  homeUI.updateMasterStatus = updateMasterStatus

  local function onStopEverything(stopped)
    Atlas.State.IsRunning = (not stopped) and true or nil
    if stopped and Atlas.TaskManager and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled = true
      Atlas.TaskManager.context.cancelled2 = true
    end
    if stopped and Atlas.Movement and Atlas.Movement.SafeMove then
      pcall(Atlas.Movement.SafeMove, 0, 0)
    end
    updateMasterStatus(stopped == true)
  end

  homeUI.stop_everything = Atlas.UI.AddToggle("Stop Everything", masterSec, onStopEverything, nil, nil, {
    Danger = true,
    FullWidth = true,
    Desc = "Immediately pauses farming, movement & quests",
  })

  Atlas.UI.AddButton("Reset Session Stats", masterSec, function()
    Atlas.State.SessionStartTime = os.clock()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and (type(lp.FindFirstChild) == "function" and lp:FindFirstChild("CoreStats") or (type(lp) == "table" and lp.CoreStats or nil))
    local honeyObj = cs and (type(cs.FindFirstChild) == "function" and cs:FindFirstChild("Honey") or (type(cs) == "table" and cs.Honey or nil))
    Atlas.State.SessionStartHoney = (honeyObj and type(honeyObj.Value) == "number") and honeyObj.Value or 0
    if type(Atlas.State.FarmTelemetry) == "table" then
      Atlas.State.FarmTelemetry.startTime = os.clock()
      Atlas.State.FarmTelemetry.fieldTime = 0
      Atlas.State.FarmTelemetry.travelTime = 0
      Atlas.State.FarmTelemetry.convertTime = 0
      Atlas.State.FarmTelemetry.stuckAborts = 0
      Atlas.State.FarmTelemetry.pollenRate = 0
      Atlas.State.FarmTelemetry.pollenPrev = nil
    end
    if homeUI.session_honey then homeUI.session_honey.Text = "0" end
    if homeUI.honey_per_hour then homeUI.honey_per_hour.Text = "0" end
    if homeUI.pollen_per_sec then homeUI.pollen_per_sec.Text = "0/s" end
    if homeUI.farm_efficiency then homeUI.farm_efficiency.Text = "Field 0% | Travel 0% | Conv 0% | Stuck 0" end
    syncEfficiencyVisuals()
    if Atlas.UI and Atlas.UI.Notify then
      Atlas.UI.Notify("Session Stats", "Session honey, rate and efficiency reset")
    end
  end, { Variant = "danger", Icon = "refresh" })

  Atlas.UI.AddButton("Toggle Logs Console", masterSec, function()
    local consoleMain = Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.main
    if not consoleMain then return end
    local nextVis = not consoleMain.Visible
    consoleMain.Visible = nextVis
    if Atlas.Config and Atlas.Config.misc then Atlas.Config.misc.console = nextVis end
    local dbgConsole = Atlas.UI.Elements and Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console
    if dbgConsole and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, dbgConsole, nextVis, true)
    end
    if Atlas.UI._syncConsoleButton then pcall(Atlas.UI._syncConsoleButton) end
  end, { Variant = "secondary", Icon = "terminal" })

  local shortcutsCard = C.CreateCard(masterSec.Box, {
    Name = "CardShortcuts",
    Order = 999,
    Title = "QUICK JUMP",
    Icon = Icons.Ids.compass,
    IconTint = T.Cyan,
    Height = 100,
  })
  local menuKeyName = (Atlas.Config and Atlas.Config.vars and type(Atlas.Config.vars.menukey) == "string" and Atlas.Config.vars.menukey ~= "")
    and Atlas.Config.vars.menukey or "RightControl"
  local _, menuKeyCap = C.CreateShortcutRow(shortcutsCard, 2, menuKeyName, T.Accent, T.AccentDim, "Toggle Menu")
  homeUI.menukey_badge = menuKeyCap
  homeUI.shortcut_progression = C.CreateShortcutRow(shortcutsCard, 3, "Auto-Prog", T.Cyan, T.InfoSoft, "0 → 50 Director", function()
    if Atlas.UI and type(Atlas.UI.SelectTab) == "function" then
      Atlas.UI.SelectTab("Progression")
    end
  end)
  homeUI.shortcut_config = C.CreateShortcutRow(shortcutsCard, 4, "Style", T.Success, T.SuccessSoft, "Themes & Fonts", function()
    if Atlas.UI and type(Atlas.UI.SelectTab) == "function" then
      Atlas.UI.SelectTab("Config", "Style")
    end
  end)

  if type(task) == "table" and type(task.defer) == "function" then
    task.defer(function()
      updateMasterStatus(not Atlas.State.IsRunning)
      syncEfficiencyVisuals()
    end)
  end
end
