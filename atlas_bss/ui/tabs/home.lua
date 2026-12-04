-- ============================================================================
-- Atlas BSS :: ui/tabs/home.lua
-- UI Tab 1: Home — Obsidian Honey Studio Command Center Dashboard
-- ============================================================================

return function(Atlas)
  local homeUI = {}
  Atlas.UI.Elements.home = homeUI

  local leftCol, _, rightCol = Atlas.UI.AddTab("Home", 1, "rbxassetid://10723415903", true, true)

  local T = (Atlas.UI and Atlas.UI.Theme) or {}
  local TC = (type(T.Colors) == "table") and T.Colors or {}
  local function th(flatKey, fallback, colorsKey)
    return T[flatKey] or (colorsKey and TC[colorsKey]) or fallback
  end

  local C_CARD       = th("BgCard",        Color3.fromRGB(19, 22, 32),    "CardBg")
  local C_SURFACE    = th("BgSurface",     Color3.fromRGB(26, 31, 46),    "SurfaceBg")
  local C_INPUT      = th("BgInput",       Color3.fromRGB(11, 13, 19),    "InputBg")
  local C_BORDER     = th("Border",        Color3.fromRGB(38, 45, 66),    "Border")
  local C_ACCENT     = th("Accent",        Color3.fromRGB(245, 166, 35),  "Accent")
  local C_ACCENT_SFT = th("AccentSoft",    Color3.fromRGB(255, 184, 77),  "AccentBright")
  local C_CYAN       = th("Cyan",          Color3.fromRGB(56, 189, 248),  "Info")
  local C_SUCCESS    = th("Success",       Color3.fromRGB(52, 211, 153),  "Success")
  local C_DANGER     = th("Danger",        Color3.fromRGB(251, 113, 133), "Danger")
  local C_TEXT_PRI   = th("TextPrimary",   Color3.fromRGB(243, 245, 249), "TextPrimary")
  local C_TEXT_SEC   = th("TextSecondary", Color3.fromRGB(139, 149, 167), "TextSecondary")
  local C_TEXT_MUTED = th("TextMuted",     Color3.fromRGB(92, 102, 122),  "TextMuted")

  local ICON_COINS    = "rbxassetid://10709811110"
  local ICON_TROPHY   = "rbxassetid://10747363809"
  local ICON_GAUGE    = "rbxassetid://10723395708"
  local ICON_ACTIVITY = "rbxassetid://10709752035"
  local ICON_SHIELD   = "rbxassetid://10734950309"
  local ICON_COMPASS  = "rbxassetid://10723415903"

  local function getCardWidthInset(box)
    if box then
      local okP, off = pcall(function()
        local pad = box:FindFirstChildOfClass("UIPadding")
        return pad and pad.PaddingRight and pad.PaddingRight.Offset
      end)
      if okP and type(off) == "number" and off > 0 then
        return 0
      end
    end
    return -10
  end

  local function makeStudioCard(parentBox, name, order, iconId, kickerText, baseH, accentTint, badgeWidth)
    local inset = getCardWidthInset(parentBox)
    local card = Instance.new("Frame")
    card.Name = name
    card.BackgroundColor3 = C_CARD
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    card.Size = UDim2.new(1, inset, 0, baseH)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Parent = parentBox

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = C_BORDER
    stroke.Thickness = 1
    stroke.Transparency = 0.15
    stroke.Parent = card

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = card

    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 5)
    list.Parent = card

    local hdr = Instance.new("Frame")
    hdr.Name = "HeaderRow"
    hdr.BackgroundTransparency = 1
    hdr.BorderSizePixel = 0
    hdr.LayoutOrder = 1
    hdr.Size = UDim2.new(1, 0, 0, 20)
    hdr.Parent = card

    local icoPill = Instance.new("Frame")
    icoPill.Name = "IconPill"
    icoPill.BackgroundColor3 = C_SURFACE
    icoPill.BorderSizePixel = 0
    icoPill.Position = UDim2.fromOffset(0, 0)
    icoPill.Size = UDim2.fromOffset(20, 20)
    icoPill.Parent = hdr
    local ipCorner = Instance.new("UICorner")
    ipCorner.CornerRadius = UDim.new(0, 5)
    ipCorner.Parent = icoPill

    local ico = Instance.new("ImageLabel")
    ico.Name = "Icon"
    ico.BackgroundTransparency = 1
    ico.Image = iconId
    ico.ImageColor3 = accentTint or C_ACCENT
    ico.Position = UDim2.fromOffset(3, 3)
    ico.Size = UDim2.fromOffset(14, 14)
    ico.Parent = icoPill

    local reservedRight = (badgeWidth and badgeWidth > 0) and (badgeWidth + 6) or 0
    local title = Instance.new("TextLabel")
    title.Name = "HeaderTitle"
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = kickerText
    title.TextColor3 = C_TEXT_SEC
    title.TextSize = 10
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Position = UDim2.fromOffset(26, 0)
    title.Size = UDim2.new(1, -(26 + reservedRight), 1, 0)
    title.Parent = hdr

    return card, hdr
  end

  local function makePillBadge(hdr, bgColor, txtColor, text, width, font)
    local w = width or 72
    local badge = Instance.new("TextLabel")
    badge.Name = "Badge"
    badge.BackgroundColor3 = bgColor
    badge.BorderSizePixel = 0
    badge.Font = font or Enum.Font.GothamBold
    badge.Text = text
    badge.TextColor3 = txtColor
    badge.TextSize = 9.5
    badge.TextXAlignment = Enum.TextXAlignment.Center
    badge.Position = UDim2.new(1, -w, 0, 1)
    badge.Size = UDim2.fromOffset(w, 18)
    badge.Parent = hdr
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = badge
    return badge
  end

  local function makeCardText(parent, order, text, textSize, font, color, rich, minH)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.BorderSizePixel = 0
    lbl.LayoutOrder = order
    lbl.Size = UDim2.new(1, 0, 0, minH or 16)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.Font = font or Enum.Font.RobotoMono
    lbl.TextSize = textSize or 12.5
    lbl.TextColor3 = color or C_TEXT_PRI
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.TextWrapped = true
    lbl.RichText = rich == true
    lbl.Text = text
    lbl.Parent = parent
    return lbl
  end

  -- === Left Column: Live Telemetry KPI Cards & Efficiency Breakdown ===
  local telemetrySec = Atlas.UI.AddSection("Live Telemetry", leftCol)

  -- KPI Card 1: Session Honey
  local honeyCard = makeStudioCard(telemetrySec.Box, "CardSessionHoney", 1, ICON_COINS, "SESSION HONEY", 54, C_ACCENT)
  homeUI.session_honey = makeCardText(honeyCard, 2, "Session Honey: 0", 13, Enum.Font.RobotoMono, C_TEXT_PRI, false, 18)

  -- KPI Card 2: Honey Per Hour
  local hphCard = makeStudioCard(telemetrySec.Box, "CardHoneyRate", 2, ICON_TROPHY, "HONEY / HOUR", 54, C_ACCENT_SFT)
  homeUI.honey_per_hour = makeCardText(hphCard, 2, "Honey Per Hour: 0", 13, Enum.Font.RobotoMono, C_ACCENT_SFT, false, 18)

  -- KPI Card 3: Pollen Per Second
  local pollenCard = makeStudioCard(telemetrySec.Box, "CardPollenRate", 3, ICON_GAUGE, "POLLEN / SEC", 54, C_CYAN)
  homeUI.pollen_per_sec = makeCardText(pollenCard, 2, "Pollen/s: 0/s", 13, Enum.Font.RobotoMono, C_CYAN, false, 18)

  -- KPI Card 4: Session & Server Uptime
  local uptimeCard = makeStudioCard(telemetrySec.Box, "CardUptime", 4, ICON_ACTIVITY, "UPTIME & SERVER", 72, C_SUCCESS)
  homeUI.uptime = makeCardText(uptimeCard, 2, "Uptime: 00:00:00", 12.5, Enum.Font.RobotoMono, C_TEXT_PRI, false, 16)
  homeUI.server_uptime = makeCardText(uptimeCard, 3, "Server Uptime: 00:00:00", 11.5, Enum.Font.RobotoMono, C_TEXT_SEC, false, 15)

  -- KPI Card 5: Efficiency Breakdown (Segmented Visual Bar + Live Readout)
  local effCard, effHdr = makeStudioCard(telemetrySec.Box, "CardEfficiency", 5, ICON_GAUGE, "EFFICIENCY BREAKDOWN", 86, C_SUCCESS, 68)
  local stuckBadge = makePillBadge(effHdr, C_SURFACE, C_TEXT_SEC, "0 STUCK", 68, Enum.Font.RobotoMono)

  local effTrack = Instance.new("Frame")
  effTrack.Name = "EffTrack"
  effTrack.BackgroundColor3 = C_INPUT
  effTrack.BorderSizePixel = 0
  effTrack.ClipsDescendants = true
  effTrack.LayoutOrder = 2
  effTrack.Size = UDim2.new(1, 0, 0, 7)
  effTrack.Parent = effCard
  local etCorner = Instance.new("UICorner")
  etCorner.CornerRadius = UDim.new(0, 4)
  etCorner.Parent = effTrack

  local effFieldSeg = Instance.new("Frame")
  effFieldSeg.Name = "FieldSeg"
  effFieldSeg.BackgroundColor3 = C_SUCCESS
  effFieldSeg.BorderSizePixel = 0
  effFieldSeg.Position = UDim2.new(0, 0, 0, 0)
  effFieldSeg.Size = UDim2.new(0, 0, 1, 0)
  effFieldSeg.Parent = effTrack

  local effTravelSeg = Instance.new("Frame")
  effTravelSeg.Name = "TravelSeg"
  effTravelSeg.BackgroundColor3 = C_ACCENT
  effTravelSeg.BorderSizePixel = 0
  effTravelSeg.Position = UDim2.new(0, 0, 0, 0)
  effTravelSeg.Size = UDim2.new(0, 0, 1, 0)
  effTravelSeg.Parent = effTrack

  local effConvSeg = Instance.new("Frame")
  effConvSeg.Name = "ConvertSeg"
  effConvSeg.BackgroundColor3 = C_CYAN
  effConvSeg.BorderSizePixel = 0
  effConvSeg.Position = UDim2.new(0, 0, 0, 0)
  effConvSeg.Size = UDim2.new(0, 0, 1, 0)
  effConvSeg.Parent = effTrack

  makeCardText(
    effCard,
    3,
    "<font color=\"#34D399\">■ Field</font>   <font color=\"#F5A623\">■ Travel</font>   <font color=\"#38BDF8\">■ Convert</font>",
    10,
    Enum.Font.GothamBold,
    C_TEXT_SEC,
    true,
    14
  )
  homeUI.farm_efficiency = makeCardText(effCard, 4, "Field 0% | Travel 0% | Conv 0% | Stuck 0", 11, Enum.Font.RobotoMono, C_TEXT_SEC, false, 15)

  local function syncEfficiencyVisuals()
    local txt = tostring((homeUI.farm_efficiency and homeUI.farm_efficiency.Text) or "")
    local fP, tP, cP, sC = string.match(txt, "Field%s+(%d+)%%%s*|%s*Travel%s+(%d+)%%%s*|%s*Conv%s+(%d+)%%%s*|%s*Stuck%s+(%d+)")
    local fNum = math.clamp(tonumber(fP) or 0, 0, 100)
    local tNum = math.clamp(tonumber(tP) or 0, 0, 100 - fNum)
    local cNum = math.clamp(tonumber(cP) or 0, 0, 100 - fNum - tNum)
    local stuckNum = tonumber(sC) or 0
    effFieldSeg.Size = UDim2.new(fNum / 100, 0, 1, 0)
    effTravelSeg.Position = UDim2.new(fNum / 100, 0, 0, 0)
    effTravelSeg.Size = UDim2.new(tNum / 100, 0, 1, 0)
    effConvSeg.Position = UDim2.new((fNum + tNum) / 100, 0, 0, 0)
    effConvSeg.Size = UDim2.new(cNum / 100, 0, 1, 0)
    stuckBadge.Text = tostring(stuckNum) .. " STUCK"
    if stuckNum > 0 then
      stuckBadge.BackgroundColor3 = Color3.fromRGB(58, 24, 34)
      stuckBadge.TextColor3 = C_DANGER
    else
      stuckBadge.BackgroundColor3 = C_SURFACE
      stuckBadge.TextColor3 = C_TEXT_SEC
    end
  end

  if homeUI.farm_efficiency then
    local okSig, sig = pcall(function()
      if type(homeUI.farm_efficiency.GetPropertyChangedSignal) == "function" then
        return homeUI.farm_efficiency:GetPropertyChangedSignal("Text")
      end
      return homeUI.farm_efficiency.Changed
    end)
    if okSig and sig and type(sig.Connect) == "function" then
      local conn = sig:Connect(function(prop)
        if prop == nil or prop == "Text" then
          syncEfficiencyVisuals()
        end
      end)
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
        Atlas.ConnectionManager:Add("home_eff_sync", conn)
      end
    end
  end

  Atlas.UI.Controls.ToggleFolder(telemetrySec, true)

  -- === Right Column: Master Control Center ===
  local masterSec = Atlas.UI.AddSection("Master Control", leftCol, rightCol)

  local engineCard, engineHdr = makeStudioCard(masterSec.Box, "CardEngineStatus", 0, ICON_SHIELD, "AUTOMATION ENGINE", 72, C_ACCENT, 76)
  local statusPill = makePillBadge(engineHdr, Color3.fromRGB(20, 52, 42), C_SUCCESS, "RUNNING", 76, Enum.Font.GothamBold)
  local statusDesc = makeCardText(
    engineCard,
    2,
    "Emergency stop immediately cancels active tasks and suspends automation loops.",
    11,
    Enum.Font.Gotham,
    C_TEXT_SEC,
    false,
    28
  )

  local function updateMasterStatus(isStopped)
    if isStopped then
      statusPill.Text = "STOPPED"
      statusPill.BackgroundColor3 = Color3.fromRGB(58, 24, 34)
      statusPill.TextColor3 = C_DANGER
      statusDesc.Text = "All automation paused. Disable Stop Everything below to resume."
    else
      statusPill.Text = "RUNNING"
      statusPill.BackgroundColor3 = Color3.fromRGB(20, 52, 42)
      statusPill.TextColor3 = C_SUCCESS
      statusDesc.Text = "Engine armed. Emergency stop immediately cancels active tasks and loops."
    end
  end

  local function onStopEverything(stopped)
    Atlas.State.IsRunning = (not stopped) and true or nil
    if stopped and Atlas.TaskManager and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled = true
    end
    updateMasterStatus(stopped == true)
  end

  homeUI.stop_everything = Atlas.UI.AddToggle("Stop Everything", masterSec, onStopEverything)

  Atlas.UI.AddDivider(masterSec, 6)

  Atlas.UI.AddButton("Reset Session Stats", masterSec, function()
    Atlas.State.SessionStartTime = os.clock()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and (lp:FindFirstChild("CoreStats") or lp.CoreStats)
    local honeyObj = cs and (cs:FindFirstChild("Honey") or cs.Honey)
    Atlas.State.SessionStartHoney = (honeyObj and type(honeyObj.Value) == "number") and honeyObj.Value or 0
    if type(Atlas.State.FarmTelemetry) == "table" then
      Atlas.State.FarmTelemetry.startTime = os.clock()
      Atlas.State.FarmTelemetry.fieldTime = 0
      Atlas.State.FarmTelemetry.travelTime = 0
      Atlas.State.FarmTelemetry.convertTime = 0
      Atlas.State.FarmTelemetry.stuckAborts = 0
      Atlas.State.FarmTelemetry.pollenRate = 0
    end
    if homeUI.session_honey then homeUI.session_honey.Text = "Session Honey: 0" end
    if homeUI.honey_per_hour then homeUI.honey_per_hour.Text = "Honey Per Hour: 0" end
    if homeUI.pollen_per_sec then homeUI.pollen_per_sec.Text = "Pollen/s: 0/s" end
    if homeUI.farm_efficiency then homeUI.farm_efficiency.Text = "Field 0% | Travel 0% | Conv 0% | Stuck 0" end
    syncEfficiencyVisuals()
    if Atlas.UI and Atlas.UI.Notify then
      Atlas.UI.Notify("Session Stats", "Session honey, rate and efficiency reset")
    end
  end)

  Atlas.UI.AddButton("Toggle Console", masterSec, function()
    local consoleMain = Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.main
    if not consoleMain then
      return
    end
    local nextVis = not consoleMain.Visible
    consoleMain.Visible = nextVis
    if Atlas.Config and Atlas.Config.misc then
      Atlas.Config.misc.console = nextVis
    end
    local dbgConsole = Atlas.UI.Elements and Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console
    if dbgConsole and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, dbgConsole, nextVis, true)
    end
  end)

  Atlas.UI.AddDivider(masterSec, 6)

  local shortcutsCard = makeStudioCard(masterSec.Box, "CardShortcuts", 0, ICON_COMPASS, "QUICK SHORTCUTS", 88, C_CYAN)
  local menuKeyName = (Atlas.Config and Atlas.Config.vars and type(Atlas.Config.vars.menukey) == "string" and Atlas.Config.vars.menukey ~= "")
    and Atlas.Config.vars.menukey
    or "RightControl"
  makeCardText(
    shortcutsCard,
    2,
    "<font color=\"#F5A623\"><b>[" .. menuKeyName .. "]</b></font>  Toggle Menu Visibility",
    11,
    Enum.Font.Gotham,
    C_TEXT_PRI,
    true,
    15
  )
  makeCardText(
    shortcutsCard,
    3,
    "<font color=\"#38BDF8\"><b>Progression</b></font>  Autonomous 0 -> 50 Hive Director",
    11,
    Enum.Font.Gotham,
    C_TEXT_SEC,
    true,
    15
  )
  makeCardText(
    shortcutsCard,
    4,
    "<font color=\"#34D399\"><b>Config</b></font>  Presets, Movement & Studio Accent",
    11,
    Enum.Font.Gotham,
    C_TEXT_MUTED,
    true,
    15
  )

  Atlas.UI.Controls.ToggleFolder(masterSec, true)

  if type(task) == "table" and type(task.defer) == "function" then
    task.defer(function()
      updateMasterStatus(not Atlas.State.IsRunning)
      syncEfficiencyVisuals()
      if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshFolder then
        pcall(Atlas.UI.Controls.RefreshFolder, telemetrySec, true)
        pcall(Atlas.UI.Controls.RefreshFolder, masterSec, true)
      end
    end)
  end
end
