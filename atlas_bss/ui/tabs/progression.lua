-- ============================================================================
-- Atlas BSS :: ui/tabs/progression.lua
-- UI Tab 2: Progression — Autonomous 0->50 Settings & Obsidian Honey Studio Dashboard
-- ============================================================================

return function(Atlas)
  local progUI = {}
  Atlas.UI.Elements.progression = progUI

  local leftCol, _, rightCol = Atlas.UI.AddTab("Progression", 2, "rbxassetid://10747363465", true)
  local isDesktop = (rightCol ~= nil) or (Atlas._R and Atlas._R[82])
  local cfg = Atlas.Config.autoprog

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
  local C_TEXT_PRI   = th("TextPrimary",   Color3.fromRGB(243, 245, 249), "TextPrimary")
  local C_TEXT_SEC   = th("TextSecondary", Color3.fromRGB(139, 149, 167), "TextSecondary")
  local C_TEXT_MUTED = th("TextMuted",     Color3.fromRGB(92, 102, 122),  "TextMuted")

  local function onOptionChanged()
    if Atlas.State.AutoProgApplying then
      return
    end
    if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
      Atlas.Utils.SaveAutoProgConfig()
    end
    if Atlas.Features and Atlas.Features.AutoProg then
      Atlas.Features.AutoProg.InvalidateDiff()
      Atlas.Features.AutoProg.RefreshUI()
    end
  end

  local function syncProgressionControls(skipEnabled)
    local ap = Atlas.Config and Atlas.Config.autoprog
    if type(ap) ~= "table" then
      return
    end
    local prev = Atlas.State.AutoProgApplying
    local prevSuppress = Atlas.State.SuppressConfigSave
    Atlas.State.AutoProgApplying = true
    Atlas.State.SuppressConfigSave = true
    if not skipEnabled and progUI.enabled then
      Atlas.UI.Controls.ToggleSwitch(progUI.enabled, ap.enabled == true, true)
    end
    if progUI.hive_color then Atlas.UI.Controls.SetDropdown(progUI.hive_color, ap.hive_color) end
    if progUI.target_bees then Atlas.UI.Controls.SetSlider(progUI.target_bees, ap.target_bees) end
    if progUI.target_level then Atlas.UI.Controls.SetSlider(progUI.target_level, ap.target_level) end
    if progUI.first_petal then Atlas.UI.Controls.SetDropdown(progUI.first_petal, ap.first_petal) end
    if progUI.after_goal then Atlas.UI.Controls.SetDropdown(progUI.after_goal, ap.after_goal) end
    if progUI.movement_mode then Atlas.UI.Controls.SetDropdown(progUI.movement_mode, ap.movement_mode) end
    if progUI.walkspeed then Atlas.UI.Controls.SetSlider(progUI.walkspeed, ap.walkspeed) end
    if progUI.autorejoin then Atlas.UI.Controls.ToggleSwitch(progUI.autorejoin, ap.autorejoin, true) end
    if progUI.antilag then Atlas.UI.Controls.ToggleSwitch(progUI.antilag, ap.antilag, true) end
    if progUI.buy_ticket_shop_items then Atlas.UI.Controls.ToggleSwitch(progUI.buy_ticket_shop_items, ap.buy_ticket_shop_items, true) end
    if progUI.use_star_treats then Atlas.UI.Controls.ToggleSwitch(progUI.use_star_treats, ap.use_star_treats, true) end
    if progUI.auto_star_egg then Atlas.UI.Controls.ToggleSwitch(progUI.auto_star_egg, ap.auto_star_egg, true) end
    if progUI.roll_gifted_basic then Atlas.UI.Controls.ToggleSwitch(progUI.roll_gifted_basic, ap.roll_gifted_basic, true) end
    if progUI.craft_gear_mats then Atlas.UI.Controls.ToggleSwitch(progUI.craft_gear_mats, ap.craft_gear_mats, true) end
    if progUI.auto_amulets then Atlas.UI.Controls.ToggleSwitch(progUI.auto_amulets, ap.auto_amulets, true) end
    if progUI.auto_beequips then Atlas.UI.Controls.ToggleSwitch(progUI.auto_beequips, ap.auto_beequips, true) end
    if progUI.farm_crab then Atlas.UI.Controls.ToggleSwitch(progUI.farm_crab, ap.farm_crab, true) end
    if progUI.farm_snail then Atlas.UI.Controls.ToggleSwitch(progUI.farm_snail, ap.farm_snail, true) end
    if progUI.do_beesmas then Atlas.UI.Controls.ToggleSwitch(progUI.do_beesmas, ap.do_beesmas, true) end
    Atlas.State.SuppressConfigSave = prevSuppress
    Atlas.State.AutoProgApplying = prev
  end
  Atlas.Features.SyncProgressionTabControls = syncProgressionControls

  -- === Left Column: Core Progression Settings ===
  local coreSec = Atlas.UI.AddSection("Autonomous Progression", leftCol)
  Atlas.UI.AddLabel("Ignores manual tabs while enabled (backs up & restores manual preset).", coreSec, true)
  progUI.enabled = Atlas.UI.AddToggle("Enable Auto Progression", coreSec, function(val)
    if Atlas.State.AutoProgApplying then
      return
    end
    if not (Atlas.Features and Atlas.Features.AutoProg) then
      return
    end
    if val then
      if Atlas.Features.AutoProg.Enable then
        Atlas.Features.AutoProg.Enable()
      end
    else
      if Atlas.Features.AutoProg.Disable then
        Atlas.Features.AutoProg.Disable()
      end
    end
  end, cfg, "enabled")
  progUI.hive_color = Atlas.UI.AddDropdown("Target Hive Color", coreSec, { "Blue", "Red" }, nil, onOptionChanged, cfg, "hive_color", { Width = 200 })
  progUI.target_bees = Atlas.UI.AddSlider("Target Bees", coreSec, onOptionChanged, 5, 50, cfg, "target_bees", { Left = true })
  progUI.target_level = Atlas.UI.AddSlider("Target Bee Level", coreSec, onOptionChanged, 8, 18, cfg, "target_level", { Left = true })
  progUI.first_petal = Atlas.UI.AddDropdown("First Spirit Petal", coreSec, { "Petal Belt", "Petal Wand" }, nil, onOptionChanged, cfg, "first_petal", { Width = 200 })
  progUI.after_goal = Atlas.UI.AddDropdown("After Goal Reached", coreSec, { "Farm", "Stop" }, nil, onOptionChanged, cfg, "after_goal", { Width = 200 })
  Atlas.UI.Controls.ToggleFolder(coreSec, true)

  -- === Left Column: Movement & AFK ===
  local moveSec = Atlas.UI.AddSection("Movement & AFK", leftCol)
  progUI.movement_mode = Atlas.UI.AddDropdown("Movement Mode", moveSec, { "Hybrid", "Tween", "Walk" }, nil, onOptionChanged, cfg, "movement_mode", { Width = 200 })
  progUI.walkspeed = Atlas.UI.AddSlider("WalkSpeed", moveSec, onOptionChanged, 30, 70, cfg, "walkspeed", { Left = true })
  progUI.autorejoin = Atlas.UI.AddToggle("Auto Rejoin", moveSec, onOptionChanged, cfg, "autorejoin")
  progUI.antilag = Atlas.UI.AddToggle("Basic Anti-Lag", moveSec, onOptionChanged, cfg, "antilag")
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(moveSec, true)
  end

  -- === Left Column: Resources, Quests & Bosses ===
  local resSec = Atlas.UI.AddSection("Resources, Quests & Bosses", leftCol)
  progUI.buy_ticket_shop_items = Atlas.UI.AddToggle("Buy Ticket Diamond Eggs / Star Treats", resSec, onOptionChanged, cfg, "buy_ticket_shop_items")
  progUI.use_star_treats = Atlas.UI.AddToggle("Auto Feed Star Treats", resSec, onOptionChanged, cfg, "use_star_treats")
  progUI.auto_star_egg = Atlas.UI.AddToggle("Auto Hatch Star Egg (Safe Only)", resSec, onOptionChanged, cfg, "auto_star_egg", { Tooltip = "Only hatches Star Egg when all non-mythic Gifted bees are in hive" })
  progUI.roll_gifted_basic = Atlas.UI.AddToggle("Auto Roll Gifted Basic Bee", resSec, onOptionChanged, cfg, "roll_gifted_basic")
  progUI.craft_gear_mats = Atlas.UI.AddToggle("Auto Craft Gear Mats", resSec, onOptionChanged, cfg, "craft_gear_mats")
  progUI.auto_amulets = Atlas.UI.AddToggle("Auto Roll Amulets (to SSA)", resSec, onOptionChanged, cfg, "auto_amulets")
  progUI.auto_beequips = Atlas.UI.AddToggle("Auto Equip Beequips", resSec, onOptionChanged, cfg, "auto_beequips")
  progUI.farm_crab = Atlas.UI.AddToggle("Farm Coconut Crab", resSec, onOptionChanged, cfg, "farm_crab")
  progUI.farm_snail = Atlas.UI.AddToggle("Farm Stump Snail", resSec, onOptionChanged, cfg, "farm_snail")
  progUI.do_beesmas = Atlas.UI.AddToggle("Do Beesmas Quests", resSec, onOptionChanged, cfg, "do_beesmas")
  Atlas.UI.AddDivider(resSec, 6)
  Atlas.UI.AddButton("Reset Progression Defaults", resSec, function()
    if not (Atlas.Config and Atlas.Config.autoprog) then
      return
    end
    local wasEnabled = Atlas.Config.autoprog.enabled
    local defaults = {
      enabled = wasEnabled,
      hive_color = "Blue",
      target_bees = 50,
      target_level = 12,
      first_petal = "Petal Belt",
      after_goal = "Farm",
      movement_mode = "Hybrid",
      walkspeed = 45,
      autorejoin = true,
      antilag = true,
      buy_ticket_shop_items = true,
      use_star_treats = true,
      auto_star_egg = false,
      roll_gifted_basic = true,
      craft_gear_mats = true,
      auto_amulets = true,
      auto_beequips = true,
      farm_crab = true,
      farm_snail = false,
      do_beesmas = false,
    }
    for k, v in pairs(defaults) do
      Atlas.Config.autoprog[k] = v
    end
    syncProgressionControls(true)
    onOptionChanged()
    if Atlas.UI and Atlas.UI.Notify then
      Atlas.UI.Notify("Auto Progression", "Progression settings reset to defaults")
    end
  end)

  -- === Right Column: Live Status Dashboard (6-Card Obsidian Honey Studio Layout) ===
  local statusSec = Atlas.UI.AddSection("Live Status", leftCol, rightCol)
  do
    local ICON_TROPHY   = "rbxassetid://10747363809"
    local ICON_ACTIVITY = "rbxassetid://10709752035"
    local ICON_TARGET   = "rbxassetid://10734977012"
    local ICON_HEXAGON  = "rbxassetid://10723407092"
    local ICON_COINS    = "rbxassetid://10709811110"
    local ICON_LAYERS   = "rbxassetid://10723424505"
    local ICON_GAUGE    = "rbxassetid://10723395708"

    local rightInset = -10
    if statusSec.Box then
      local okP, off = pcall(function()
        local pad = statusSec.Box:FindFirstChildOfClass("UIPadding")
        return pad and pad.PaddingRight and pad.PaddingRight.Offset
      end)
      if okP and type(off) == "number" and off > 0 then
        rightInset = 0
      end
    end

    local function makeCard(name, order, iconId, headerText, baseH, iconTint, badgeWidth)
      local card = Instance.new("Frame")
      card.Name = name
      card.BackgroundColor3 = C_CARD
      card.BorderSizePixel = 0
      card.LayoutOrder = order
      card.Size = UDim2.new(1, rightInset, 0, baseH)
      card.AutomaticSize = Enum.AutomaticSize.Y
      card.Parent = statusSec.Box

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
      ico.ImageColor3 = iconTint or C_CYAN
      ico.Position = UDim2.fromOffset(3, 3)
      ico.Size = UDim2.fromOffset(14, 14)
      ico.Parent = icoPill

      local reservedRight = (badgeWidth and badgeWidth > 0) and (badgeWidth + 6) or 0
      local title = Instance.new("TextLabel")
      title.Name = "HeaderTitle"
      title.BackgroundTransparency = 1
      title.Font = Enum.Font.GothamBold
      title.Text = headerText
      title.TextColor3 = C_TEXT_SEC
      title.TextSize = 10
      title.TextXAlignment = Enum.TextXAlignment.Left
      title.Position = UDim2.fromOffset(26, 0)
      title.Size = UDim2.new(1, -(26 + reservedRight), 1, 0)
      title.Parent = hdr

      return card, hdr, ico
    end

    local function makeBadge(hdr, bgColor, txtColor, text, width, font)
      local w = width or 84
      local b = Instance.new("TextLabel")
      b.Name = "Badge"
      b.BackgroundColor3 = bgColor
      b.BorderSizePixel = 0
      b.Font = font or Enum.Font.GothamBold
      b.Text = text
      b.TextColor3 = txtColor
      b.TextSize = 9.5
      b.TextXAlignment = Enum.TextXAlignment.Center
      b.Position = UDim2.new(1, -w, 0, 1)
      b.Size = UDim2.fromOffset(w, 18)
      b.Parent = hdr
      local c = Instance.new("UICorner")
      c.CornerRadius = UDim.new(0, 5)
      c.Parent = b
      return b
    end

    local function makeBar(parent, order, fillColor, height)
      local h = height or 7
      local track = Instance.new("Frame")
      track.Name = "ProgressTrack"
      track.BackgroundColor3 = C_INPUT
      track.BorderSizePixel = 0
      track.ClipsDescendants = true
      track.LayoutOrder = order
      track.Size = UDim2.new(1, 0, 0, h)
      track.Parent = parent
      local tc = Instance.new("UICorner")
      tc.CornerRadius = UDim.new(0, 4)
      tc.Parent = track

      local fill = Instance.new("Frame")
      fill.Name = "Fill"
      fill.BackgroundColor3 = fillColor
      fill.BorderSizePixel = 0
      fill.Size = UDim2.new(0, 0, 1, 0)
      fill.Parent = track
      local fc = Instance.new("UICorner")
      fc.CornerRadius = UDim.new(0, 4)
      fc.Parent = fill
      return track, fill
    end

    local function makeText(parent, order, text, textSize, font, color, rich, minH)
      local lbl = Instance.new("TextLabel")
      lbl.BackgroundTransparency = 1
      lbl.BorderSizePixel = 0
      lbl.LayoutOrder = order
      lbl.Size = UDim2.new(1, 0, 0, minH or 15)
      lbl.AutomaticSize = Enum.AutomaticSize.Y
      lbl.Font = font or Enum.Font.GothamMedium
      lbl.TextSize = textSize or 11.5
      lbl.TextColor3 = color or C_TEXT_PRI
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.TextYAlignment = Enum.TextYAlignment.Top
      lbl.TextWrapped = true
      lbl.RichText = rich == true
      lbl.Text = text
      lbl.Parent = parent
      return lbl
    end

    -- 1. Progression Stage Card (6-Mode Director badge)
    local c1, h1 = makeCard("CardStage", 1, ICON_TROPHY, "PROGRESSION STAGE", 76, C_ACCENT, 96)
    progUI.mode_badge = makeBadge(h1, C_SURFACE, C_TEXT_SEC, "IDLE", 96)
    progUI.stage = makeText(c1, 2, "Stage: Idle", 13, Enum.Font.GothamBold, C_TEXT_PRI, false, 17)
    progUI.status = makeText(c1, 3, "Status: Idle", 11, Enum.Font.Gotham, C_TEXT_SEC, false, 15)
    local _, stageFill = makeBar(c1, 4, C_ACCENT, 7)
    progUI.stage_fill = stageFill

    -- 2. Now & Why Card
    local c2 = makeCard("CardNow", 2, ICON_ACTIVITY, "NOW & WHY", 76, C_SUCCESS)
    progUI.action_now = makeText(c2, 2, "Now: Idle", 12, Enum.Font.GothamBold, C_TEXT_PRI, true, 16)
    progUI.action_why = makeText(c2, 3, "Why: Enable Auto Progression to start", 11, Enum.Font.Gotham, C_TEXT_SEC, true, 15)
    progUI.action_last = makeText(c2, 4, "Last: —", 10.5, Enum.Font.RobotoMono, C_TEXT_MUTED, true, 14)

    -- 3. Saving For / Next Goal Card
    local c3, h3, gIco = makeCard("CardGoal", 3, ICON_TARGET, "SAVING FOR", 92, C_ACCENT_SFT, 58)
    progUI.goal_icon = gIco
    progUI.goal_badge = makeBadge(h3, C_SURFACE, C_CYAN, "0%", 58, Enum.Font.RobotoMono)
    progUI.nextitem = makeText(c3, 2, "Next item: ?", 13, Enum.Font.GothamBold, C_TEXT_PRI, false, 17)
    local _, goalFill = makeBar(c3, 3, C_SUCCESS, 7)
    progUI.goal_fill = goalFill
    progUI.goal_bar_lbl = makeText(c3, 4, "Honey: 0 / 0", 11, Enum.Font.RobotoMono, C_CYAN, false, 15)
    progUI.itemcosts = makeText(c3, 5, "Requirements: ?", 11, Enum.Font.GothamMedium, C_TEXT_SEC, true, 15)

    -- 4. Hive, Slot & Tickets Card
    local c4 = makeCard("CardHive", 4, ICON_HEXAGON, "HIVE, SLOT & TICKETS", 88, C_ACCENT)
    progUI.hive = makeText(c4, 2, "Hive: ? Bees | Avg Lv ? | Gifted ?", 11.5, Enum.Font.RobotoMono, C_TEXT_PRI, false, 15)
    local slotRow = Instance.new("Frame")
    slotRow.Name = "SlotRow"
    slotRow.BackgroundTransparency = 1
    slotRow.BorderSizePixel = 0
    slotRow.LayoutOrder = 3
    slotRow.Size = UDim2.new(1, 0, 0, 16)
    slotRow.AutomaticSize = Enum.AutomaticSize.Y
    slotRow.Parent = c4

    local coinIco = Instance.new("ImageLabel")
    coinIco.Name = "CoinIcon"
    coinIco.BackgroundTransparency = 1
    coinIco.Image = ICON_COINS
    coinIco.ImageColor3 = C_ACCENT
    coinIco.Position = UDim2.fromOffset(0, 2)
    coinIco.Size = UDim2.fromOffset(12, 12)
    coinIco.Parent = slotRow

    local slotLbl = Instance.new("TextLabel")
    slotLbl.Name = "SlotLabel"
    slotLbl.BackgroundTransparency = 1
    slotLbl.Font = Enum.Font.RobotoMono
    slotLbl.Text = "Next hive slot: ?"
    slotLbl.TextColor3 = C_ACCENT_SFT
    slotLbl.TextSize = 11
    slotLbl.TextXAlignment = Enum.TextXAlignment.Left
    slotLbl.TextYAlignment = Enum.TextYAlignment.Top
    slotLbl.TextWrapped = true
    slotLbl.Position = UDim2.fromOffset(17, 0)
    slotLbl.Size = UDim2.new(1, -17, 0, 15)
    slotLbl.AutomaticSize = Enum.AutomaticSize.Y
    slotLbl.Parent = slotRow
    progUI.hiveslot = slotLbl

    local _, slotFill = makeBar(c4, 4, C_ACCENT, 6)
    progUI.slot_fill = slotFill
    progUI.ticket_goal = makeText(c4, 5, "Tickets: —", 10.5, Enum.Font.RobotoMono, C_CYAN, false, 14)

    -- 5. Active Loadout Card (Dynamic Real BSS Field Icon)
    local c5, _, fieldIco = makeCard("CardLoadout", 5, ICON_LAYERS, "ACTIVE LOADOUT", 54, C_CYAN)
    fieldIco.Size = UDim2.fromOffset(16, 16)
    fieldIco.Position = UDim2.fromOffset(2, 2)
    local fiCorner = Instance.new("UICorner")
    fiCorner.CornerRadius = UDim.new(0, 4)
    fiCorner.Parent = fieldIco
    progUI.field_icon = fieldIco
    progUI.subsystems = makeText(c5, 2, "Active: Autofarm Off", 11.5, Enum.Font.GothamMedium, C_TEXT_PRI, true, 16)

    -- 6. Farm Efficiency Card (3-Segment Bar + Rolling HPH)
    local c6, h6 = makeCard("CardEfficiency", 6, ICON_GAUGE, "FARM EFFICIENCY", 68, C_SUCCESS, 84)
    progUI.eff_badge = makeBadge(h6, Color3.fromRGB(20, 52, 42), C_SUCCESS, "0/s", 84, Enum.Font.RobotoMono)
    local effTrack = Instance.new("Frame")
    effTrack.Name = "EffTrack"
    effTrack.BackgroundColor3 = C_INPUT
    effTrack.BorderSizePixel = 0
    effTrack.ClipsDescendants = true
    effTrack.LayoutOrder = 2
    effTrack.Size = UDim2.new(1, 0, 0, 7)
    effTrack.Parent = c6
    local etCorner = Instance.new("UICorner")
    etCorner.CornerRadius = UDim.new(0, 4)
    etCorner.Parent = effTrack

    local effField = Instance.new("Frame")
    effField.Name = "EffField"
    effField.BackgroundColor3 = C_SUCCESS
    effField.BorderSizePixel = 0
    effField.Position = UDim2.new(0, 0, 0, 0)
    effField.Size = UDim2.new(0, 0, 1, 0)
    effField.Parent = effTrack

    local effTravel = Instance.new("Frame")
    effTravel.Name = "EffTravel"
    effTravel.BackgroundColor3 = C_ACCENT
    effTravel.BorderSizePixel = 0
    effTravel.Position = UDim2.new(0, 0, 0, 0)
    effTravel.Size = UDim2.new(0, 0, 1, 0)
    effTravel.Parent = effTrack

    local effConv = Instance.new("Frame")
    effConv.Name = "EffConvert"
    effConv.BackgroundColor3 = C_CYAN
    effConv.BorderSizePixel = 0
    effConv.Position = UDim2.new(0, 0, 0, 0)
    effConv.Size = UDim2.new(0, 0, 1, 0)
    effConv.Parent = effTrack

    progUI.eff_field = effField
    progUI.eff_travel = effTravel
    progUI.eff_convert = effConv
    progUI.telemetry = makeText(c6, 3, "Farm: 0/s | Field 0% | Trav 0% | Conv 0% | Stuck 0", 10.5, Enum.Font.RobotoMono, C_TEXT_SEC, false, 15)
  end
  progUI.statusfolder = statusSec
  Atlas.UI.Controls.ToggleFolder(statusSec, true)
  if type(task) == "table" and type(task.defer) == "function" then
    task.defer(function()
      if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshFolder then
        pcall(Atlas.UI.Controls.RefreshFolder, statusSec, true)
      end
    end)
  end
end
