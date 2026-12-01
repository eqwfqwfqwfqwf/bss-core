-- ============================================================================
-- Atlas BSS :: ui/tabs/progression.lua
-- Dedicated Progression Tab: Full Autonomous 0->50 Settings & Live Dashboard
-- ============================================================================

return function(Atlas)
  local progUI = {}
  Atlas.UI.Elements.progression = progUI

  local tab, _, rightCol = Atlas.UI.AddTab("Progression", 0, "rbxassetid://10747363465", true)
  local cfg = Atlas.Config.autoprog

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
    local prev = Atlas.State.AutoProgApplying
    local prevSuppress = Atlas.State.SuppressConfigSave
    Atlas.State.AutoProgApplying = true
    Atlas.State.SuppressConfigSave = true
    local ap = Atlas.Config.autoprog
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
    if progUI.buy_cheap_tickets then Atlas.UI.Controls.ToggleSwitch(progUI.buy_cheap_tickets, ap.buy_cheap_tickets, true) end
    if progUI.max_ticket_honey_pct then Atlas.UI.Controls.SetSlider(progUI.max_ticket_honey_pct, ap.max_ticket_honey_pct) end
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
  local coreSec = Atlas.UI.AddSection("Autonomous Progression", tab)
  Atlas.UI.AddLabel("Ignores manual tabs while enabled (backs up & restores manual preset).", coreSec, true)
  progUI.enabled = Atlas.UI.AddToggle("Enable Auto Progression", coreSec, function(val)
    if Atlas.State.AutoProgApplying then
      return
    end
    if val then
      Atlas.Features.AutoProg.Enable()
    else
      Atlas.Features.AutoProg.Disable()
    end
  end, cfg, "enabled")
  progUI.hive_color = Atlas.UI.AddDropdown("Target Hive Color", coreSec, { "Blue", "Red" }, nil, onOptionChanged, cfg, "hive_color", { Width = 200 })
  progUI.target_bees = Atlas.UI.AddSlider("Target Bees", coreSec, onOptionChanged, 5, 50, cfg, "target_bees", { Left = true })
  progUI.target_level = Atlas.UI.AddSlider("Target Bee Level", coreSec, onOptionChanged, 8, 18, cfg, "target_level", { Left = true })
  progUI.first_petal = Atlas.UI.AddDropdown("First Spirit Petal", coreSec, { "Petal Belt", "Petal Wand" }, nil, onOptionChanged, cfg, "first_petal", { Width = 200 })
  progUI.after_goal = Atlas.UI.AddDropdown("After Goal Reached", coreSec, { "Farm", "Stop" }, nil, onOptionChanged, cfg, "after_goal", { Width = 200 })
  Atlas.UI.Controls.ToggleFolder(coreSec, true)

  -- === Left Column: Movement & AFK ===
  local moveSec = Atlas.UI.AddSection("Movement & AFK", tab)
  progUI.movement_mode = Atlas.UI.AddDropdown("Movement Mode", moveSec, { "Hybrid", "Tween", "Walk" }, nil, onOptionChanged, cfg, "movement_mode", { Width = 200 })
  progUI.walkspeed = Atlas.UI.AddSlider("WalkSpeed", moveSec, onOptionChanged, 30, 70, cfg, "walkspeed", { Left = true })
  progUI.autorejoin = Atlas.UI.AddToggle("Auto Rejoin", moveSec, onOptionChanged, cfg, "autorejoin")
  progUI.antilag = Atlas.UI.AddToggle("Basic Anti-Lag", moveSec, onOptionChanged, cfg, "antilag")
  if Atlas._R[82] then
    Atlas.UI.Controls.ToggleFolder(moveSec, true)
  end

  -- === Right Column: Live Status Dashboard (6-Card Visual Layout) ===
  local statusSec = Atlas.UI.AddSection("Live Status", tab, rightCol)
  do
    local ICON_TROPHY   = "rbxassetid://10747363809"
    local ICON_ACTIVITY = "rbxassetid://10709752035"
    local ICON_TARGET   = "rbxassetid://10734977012"
    local ICON_HEXAGON  = "rbxassetid://10723407092"
    local ICON_COINS    = "rbxassetid://10709811110"
    local ICON_LAYERS   = "rbxassetid://10723424505"
    local ICON_GAUGE    = "rbxassetid://10723395708"

    local function makeCard(name, order, iconId, headerText, baseH, iconTint)
      local card = Instance.new("Frame")
      card.Name = name
      card.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
      card.BorderSizePixel = 0
      card.LayoutOrder = order
      card.Size = UDim2.new(1, -10, 0, baseH)
      card.AutomaticSize = Enum.AutomaticSize.Y
      card.Parent = statusSec.Box

      local corner = Instance.new("UICorner")
      corner.CornerRadius = UDim.new(0, 6)
      corner.Parent = card

      local stroke = Instance.new("UIStroke")
      stroke.Color = Color3.fromRGB(60, 68, 84)
      stroke.Thickness = 1
      stroke.Transparency = 0.55
      stroke.Parent = card

      local pad = Instance.new("UIPadding")
      pad.PaddingTop = UDim.new(0, 6)
      pad.PaddingBottom = UDim.new(0, 6)
      pad.PaddingLeft = UDim.new(0, 8)
      pad.PaddingRight = UDim.new(0, 8)
      pad.Parent = card

      local list = Instance.new("UIListLayout")
      list.SortOrder = Enum.SortOrder.LayoutOrder
      list.Padding = UDim.new(0, 4)
      list.Parent = card

      local hdr = Instance.new("Frame")
      hdr.Name = "HeaderRow"
      hdr.BackgroundTransparency = 1
      hdr.BorderSizePixel = 0
      hdr.LayoutOrder = 1
      hdr.Size = UDim2.new(1, 0, 0, 16)
      hdr.Parent = card

      local ico = Instance.new("ImageLabel")
      ico.Name = "Icon"
      ico.BackgroundTransparency = 1
      ico.Image = iconId
      ico.ImageColor3 = iconTint or Color3.fromRGB(130, 185, 255)
      ico.Position = UDim2.fromOffset(0, 1)
      ico.Size = UDim2.fromOffset(14, 14)
      ico.Parent = hdr

      local title = Instance.new("TextLabel")
      title.Name = "HeaderTitle"
      title.BackgroundTransparency = 1
      title.Font = Enum.Font.GothamBold
      title.Text = headerText
      title.TextColor3 = Color3.fromRGB(152, 172, 204)
      title.TextSize = 10.5
      title.TextXAlignment = Enum.TextXAlignment.Left
      title.Position = UDim2.fromOffset(19, 0)
      title.Size = UDim2.new(1, -112, 1, 0)
      title.Parent = hdr

      return card, hdr, ico
    end

    local function makeBadge(hdr, bgColor, txtColor, text, width)
      local w = width or 88
      local b = Instance.new("TextLabel")
      b.Name = "Badge"
      b.BackgroundColor3 = bgColor
      b.BorderSizePixel = 0
      b.Font = Enum.Font.GothamBold
      b.Text = text
      b.TextColor3 = txtColor
      b.TextSize = 9.5
      b.TextXAlignment = Enum.TextXAlignment.Center
      b.Position = UDim2.new(1, -w, 0, 0)
      b.Size = UDim2.fromOffset(w, 16)
      b.Parent = hdr
      local c = Instance.new("UICorner")
      c.CornerRadius = UDim.new(0, 4)
      c.Parent = b
      return b
    end

    local function makeBar(parent, order, fillColor, height)
      local h = height or 6
      local track = Instance.new("Frame")
      track.Name = "ProgressTrack"
      track.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
      track.BorderSizePixel = 0
      track.ClipsDescendants = true
      track.LayoutOrder = order
      track.Size = UDim2.new(1, 0, 0, h)
      track.Parent = parent
      local tc = Instance.new("UICorner")
      tc.CornerRadius = UDim.new(0, 3)
      tc.Parent = track

      local fill = Instance.new("Frame")
      fill.Name = "Fill"
      fill.BackgroundColor3 = fillColor
      fill.BorderSizePixel = 0
      fill.Size = UDim2.new(0, 0, 1, 0)
      fill.Parent = track
      local fc = Instance.new("UICorner")
      fc.CornerRadius = UDim.new(0, 3)
      fc.Parent = fill
      return track, fill
    end

    local function makeText(parent, order, text, textSize, font, color, rich)
      local lbl = Instance.new("TextLabel")
      lbl.BackgroundTransparency = 1
      lbl.BorderSizePixel = 0
      lbl.LayoutOrder = order
      lbl.Size = UDim2.new(1, 0, 0, 14)
      lbl.AutomaticSize = Enum.AutomaticSize.Y
      lbl.Font = font or Enum.Font.GothamSemibold
      lbl.TextSize = textSize or 11.5
      lbl.TextColor3 = color or Color3.fromRGB(235, 240, 248)
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.TextYAlignment = Enum.TextYAlignment.Top
      lbl.TextWrapped = true
      lbl.RichText = rich == true
      lbl.Text = text
      lbl.Parent = parent
      return lbl
    end

    -- 1. Header / Stage Card
    local c1, h1 = makeCard("CardStage", 1, ICON_TROPHY, "PROGRESSION STAGE", 56, Color3.fromRGB(245, 198, 76))
    progUI.mode_badge = makeBadge(h1, Color3.fromRGB(52, 58, 72), Color3.fromRGB(205, 214, 230), "IDLE", 86)
    progUI.stage = makeText(c1, 2, "Stage: Idle", 12.5, Enum.Font.GothamBold, Color3.fromRGB(242, 246, 255))
    progUI.status = makeText(c1, 3, "Status: Idle", 10.5, Enum.Font.Gotham, Color3.fromRGB(154, 168, 192))
    local _, stageFill = makeBar(c1, 4, Color3.fromRGB(74, 154, 255), 6)
    progUI.stage_fill = stageFill

    -- 2. Now & Why Card
    local c2 = makeCard("CardNow", 2, ICON_ACTIVITY, "NOW & WHY", 56, Color3.fromRGB(92, 214, 148))
    progUI.action_now = makeText(c2, 2, "Now: Idle", 12, Enum.Font.GothamBold, Color3.fromRGB(232, 242, 255), true)
    progUI.action_why = makeText(c2, 3, "Why: Enable Auto Progression to start", 11, Enum.Font.Gotham, Color3.fromRGB(184, 198, 222), true)
    progUI.action_last = makeText(c2, 4, "Last: —", 10, Enum.Font.Gotham, Color3.fromRGB(134, 148, 172), true)

    -- 3. Saving For / Next Goal Card
    local c3, h3, gIco = makeCard("CardGoal", 3, ICON_TARGET, "SAVING FOR", 72, Color3.fromRGB(255, 168, 76))
    progUI.goal_icon = gIco
    progUI.goal_badge = makeBadge(h3, Color3.fromRGB(42, 74, 126), Color3.fromRGB(224, 238, 255), "0%", 62)
    progUI.nextitem = makeText(c3, 2, "Next item: ?", 12.5, Enum.Font.GothamBold, Color3.fromRGB(242, 246, 255))
    local _, goalFill = makeBar(c3, 3, Color3.fromRGB(66, 206, 120), 6)
    progUI.goal_fill = goalFill
    progUI.goal_bar_lbl = makeText(c3, 4, "Honey: 0 / 0", 10.5, Enum.Font.Gotham, Color3.fromRGB(156, 200, 255))
    progUI.itemcosts = makeText(c3, 5, "Requirements: ?", 11.5, Enum.Font.GothamSemibold, Color3.fromRGB(220, 228, 242), true)

    -- 4. Hive, Slot & Tickets Card
    local c4 = makeCard("CardHive", 4, ICON_HEXAGON, "HIVE, SLOT & TICKETS", 68, Color3.fromRGB(246, 204, 82))
    progUI.hive = makeText(c4, 2, "Hive: ? Bees | Avg Lv ? | Gifted ?", 11.5, Enum.Font.GothamSemibold, Color3.fromRGB(238, 242, 252))
    local slotRow = Instance.new("Frame")
    slotRow.Name = "SlotRow"
    slotRow.BackgroundTransparency = 1
    slotRow.BorderSizePixel = 0
    slotRow.LayoutOrder = 3
    slotRow.Size = UDim2.new(1, 0, 0, 15)
    slotRow.AutomaticSize = Enum.AutomaticSize.Y
    slotRow.Parent = c4
    local coinIco = Instance.new("ImageLabel")
    coinIco.Name = "CoinIcon"
    coinIco.BackgroundTransparency = 1
    coinIco.Image = ICON_COINS
    coinIco.ImageColor3 = Color3.fromRGB(245, 198, 76)
    coinIco.Position = UDim2.fromOffset(0, 1)
    coinIco.Size = UDim2.fromOffset(12, 12)
    coinIco.Parent = slotRow
    local slotLbl = Instance.new("TextLabel")
    slotLbl.Name = "SlotLabel"
    slotLbl.BackgroundTransparency = 1
    slotLbl.Font = Enum.Font.GothamSemibold
    slotLbl.Text = "Next hive slot: ?"
    slotLbl.TextColor3 = Color3.fromRGB(247, 216, 130)
    slotLbl.TextSize = 11
    slotLbl.TextXAlignment = Enum.TextXAlignment.Left
    slotLbl.TextYAlignment = Enum.TextYAlignment.Top
    slotLbl.TextWrapped = true
    slotLbl.Position = UDim2.fromOffset(16, 0)
    slotLbl.Size = UDim2.new(1, -16, 0, 14)
    slotLbl.AutomaticSize = Enum.AutomaticSize.Y
    slotLbl.Parent = slotRow
    progUI.hiveslot = slotLbl
    local _, slotFill = makeBar(c4, 4, Color3.fromRGB(245, 194, 66), 5)
    progUI.slot_fill = slotFill
    progUI.ticket_goal = makeText(c4, 5, "Tickets: —", 10.5, Enum.Font.Gotham, Color3.fromRGB(168, 196, 236))

    -- 5. Active Loadout Card (Dynamic Real BSS Field Icon)
    local c5, _, fieldIco = makeCard("CardLoadout", 5, ICON_LAYERS, "ACTIVE LOADOUT", 42, Color3.fromRGB(130, 185, 255))
    fieldIco.Size = UDim2.fromOffset(16, 16)
    fieldIco.Position = UDim2.fromOffset(0, 0)
    local fiCorner = Instance.new("UICorner")
    fiCorner.CornerRadius = UDim.new(0, 3)
    fiCorner.Parent = fieldIco
    progUI.field_icon = fieldIco
    progUI.subsystems = makeText(c5, 2, "Active: Autofarm Off", 11.5, Enum.Font.GothamSemibold, Color3.fromRGB(220, 230, 245), true)

    -- 6. Farm Efficiency Card (3-Segment Bar)
    local c6, h6 = makeCard("CardEfficiency", 6, ICON_GAUGE, "FARM EFFICIENCY", 52, Color3.fromRGB(82, 206, 138))
    progUI.eff_badge = makeBadge(h6, Color3.fromRGB(32, 48, 66), Color3.fromRGB(165, 235, 195), "0/s", 74)
    local effTrack = Instance.new("Frame")
    effTrack.Name = "EffTrack"
    effTrack.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
    effTrack.BorderSizePixel = 0
    effTrack.ClipsDescendants = true
    effTrack.LayoutOrder = 2
    effTrack.Size = UDim2.new(1, 0, 0, 7)
    effTrack.Parent = c6
    local etCorner = Instance.new("UICorner")
    etCorner.CornerRadius = UDim.new(0, 3)
    etCorner.Parent = effTrack

    local effField = Instance.new("Frame")
    effField.Name = "EffField"
    effField.BackgroundColor3 = Color3.fromRGB(65, 207, 119)
    effField.BorderSizePixel = 0
    effField.Position = UDim2.new(0, 0, 0, 0)
    effField.Size = UDim2.new(0, 0, 1, 0)
    effField.Parent = effTrack

    local effTravel = Instance.new("Frame")
    effTravel.Name = "EffTravel"
    effTravel.BackgroundColor3 = Color3.fromRGB(242, 167, 64)
    effTravel.BorderSizePixel = 0
    effTravel.Position = UDim2.new(0, 0, 0, 0)
    effTravel.Size = UDim2.new(0, 0, 1, 0)
    effTravel.Parent = effTrack

    local effConv = Instance.new("Frame")
    effConv.Name = "EffConvert"
    effConv.BackgroundColor3 = Color3.fromRGB(77, 163, 255)
    effConv.BorderSizePixel = 0
    effConv.Position = UDim2.new(0, 0, 0, 0)
    effConv.Size = UDim2.new(0, 0, 1, 0)
    effConv.Parent = effTrack

    progUI.eff_field = effField
    progUI.eff_travel = effTravel
    progUI.eff_convert = effConv
    progUI.telemetry = makeText(c6, 3, "Farm: 0/s | Field 0% | Trav 0% | Conv 0% | Stuck 0", 10.5, Enum.Font.Gotham, Color3.fromRGB(196, 210, 230))
  end
  progUI.statusfolder = statusSec
  Atlas.UI.Controls.ToggleFolder(statusSec, true)
  task.defer(function()
    if Atlas.UI.Controls and Atlas.UI.Controls.RefreshFolder then
      pcall(Atlas.UI.Controls.RefreshFolder, statusSec)
    end
  end)

  -- === Right Column: Resources, Quests & Bosses ===
  local resSec = Atlas.UI.AddSection("Resources, Quests & Bosses", tab, rightCol)
  progUI.buy_cheap_tickets = Atlas.UI.AddToggle("Buy Cheap Tickets", resSec, onOptionChanged, cfg, "buy_cheap_tickets")
  progUI.max_ticket_honey_pct = Atlas.UI.AddSlider("Max Ticket Honey %", resSec, onOptionChanged, 1, 25, cfg, "max_ticket_honey_pct", { Left = true })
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
      buy_cheap_tickets = false,
      max_ticket_honey_pct = 5,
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
    Atlas.UI.Notify("Auto Progression", "Progression settings reset to defaults")
  end)
  if Atlas._R[82] then
    Atlas.UI.Controls.ToggleFolder(resSec, true)
  end
end
