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
    if progUI.target_bees then Atlas.UI.Controls.SetSlider(progUI.target_bees, ap.target_bees, nil, true) end
    if progUI.target_level then Atlas.UI.Controls.SetSlider(progUI.target_level, ap.target_level, nil, true) end
    if progUI.first_petal then Atlas.UI.Controls.SetDropdown(progUI.first_petal, ap.first_petal) end
    if progUI.after_goal then Atlas.UI.Controls.SetDropdown(progUI.after_goal, ap.after_goal) end
    if progUI.movement_mode then Atlas.UI.Controls.SetDropdown(progUI.movement_mode, ap.movement_mode) end
    if progUI.walkspeed then Atlas.UI.Controls.SetSlider(progUI.walkspeed, ap.walkspeed, nil, true) end
    if progUI.antiglide then Atlas.UI.Controls.ToggleSwitch(progUI.antiglide, ap.antiglide == true, true) end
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
  progUI.hive_color = Atlas.UI.AddDropdown("Target Hive Color", coreSec, { "Blue", "Red" }, nil, onOptionChanged, cfg, "hive_color", { Width = 250 })
  progUI.target_bees = Atlas.UI.AddSlider("Target Bees", coreSec, onOptionChanged, 5, 50, cfg, "target_bees", { Left = true })
  progUI.target_level = Atlas.UI.AddSlider("Target Bee Level", coreSec, onOptionChanged, 8, 18, cfg, "target_level", { Left = true })
  progUI.first_petal = Atlas.UI.AddDropdown("First Spirit Petal", coreSec, { "Both (Belt -> Wand)", "Both (Wand -> Belt)", "Petal Belt", "Petal Wand" }, nil, onOptionChanged, cfg, "first_petal", { Width = 250 })
  progUI.after_goal = Atlas.UI.AddDropdown("After Goal Reached", coreSec, { "Farm", "Stop" }, nil, onOptionChanged, cfg, "after_goal", { Width = 250 })
  Atlas.UI.Controls.ToggleFolder(coreSec, true)

  -- === Left Column: Movement & AFK ===
  local moveSec = Atlas.UI.AddSection("Movement & AFK", leftCol)
  progUI.movement_mode = Atlas.UI.AddDropdown("Movement Mode", moveSec, { "Hybrid", "Tween", "Walk" }, nil, onOptionChanged, cfg, "movement_mode", { Width = 250 })
  progUI.walkspeed = Atlas.UI.AddSlider("WalkSpeed", moveSec, onOptionChanged, 30, 200, cfg, "walkspeed", { Left = true })
  progUI.antiglide = Atlas.UI.AddToggle("Anti Glide", moveSec, onOptionChanged, cfg, "antiglide", { Tooltip = "Eliminates ground sliding/overshoot at high WalkSpeed (up to 200)" })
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
      first_petal = "Both (Belt -> Wand)",
      after_goal = "Farm",
      movement_mode = "Hybrid",
      walkspeed = 45,
      antiglide = false,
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

  -- === Right Column: Live Status Dashboard (6-Card Obsidian Honey Studio v2 Layout) ===
  local statusSec = Atlas.UI.AddSection("Live Status", leftCol, rightCol)
  do
    local T = Atlas.UI.Theme
    local Icons = Atlas.UI.Icons
    local C = Atlas.UI.Components

    -- 1. Progression Stage Card (6-Mode Director badge)
    local c1, _, _, modeBadge = C.CreateCard(statusSec.Box, {
      Name = "CardStage",
      Order = 1,
      Title = "PROGRESSION STAGE",
      Icon = Icons.Ids.trophy,
      IconTint = T.Accent,
      Height = 88,
      BadgeText = "IDLE",
      BadgeVariant = "neutral",
      BadgeWidth = 98,
    })
    progUI.mode_badge = modeBadge
    progUI.stage = C.CreateText(c1, { Order = 2, Text = "Stage: Idle", Size = 14, FontRole = "Heading", Color = T.TextPrimary, Height = 19 })
    progUI.status = C.CreateText(c1, { Order = 3, Text = "Status: Idle", Size = 12, FontRole = "Body", Color = T.TextSecondary, Height = 17 })
    local _, stageFill = C.CreateProgressBar(c1, { Order = 4, Color = T.Accent, Height = 8 })
    progUI.stage_fill = stageFill

    -- 2. Now & Why Card
    local c2 = C.CreateCard(statusSec.Box, {
      Name = "CardNow",
      Order = 2,
      Title = "NOW & WHY",
      Icon = Icons.Ids.activity,
      IconTint = T.Success,
      Height = 88,
    })
    progUI.action_now = C.CreateText(c2, { Order = 2, Text = "Now: Idle", Size = 13, FontRole = "Heading", Color = T.TextPrimary, RichText = true, Height = 18 })
    progUI.action_why = C.CreateText(c2, { Order = 3, Text = "Why: Enable Auto Progression to start", Size = 12, FontRole = "Body", Color = T.TextSecondary, RichText = false, Height = 17 })
    progUI.action_last = C.CreateText(c2, { Order = 4, Text = "Last: -", Size = 11, FontRole = "MonoReg", Color = T.TextMuted, RichText = false, Height = 16 })

    -- 3. Saving For / Next Goal Card
    local c3, _, gIco, goalBadge = C.CreateCard(statusSec.Box, {
      Name = "CardGoal",
      Order = 3,
      Title = "SAVING FOR",
      Icon = Icons.Ids.target,
      IconTint = T.AccentSoft,
      Height = 104,
      BadgeText = "0%",
      BadgeVariant = "info",
      BadgeWidth = 60,
      BadgeFontRole = "Mono",
    })
    progUI.goal_icon = gIco
    progUI.goal_badge = goalBadge
    progUI.nextitem = C.CreateText(c3, { Order = 2, Text = "Next item: ?", Size = 14, FontRole = "Heading", Color = T.TextPrimary, Height = 19 })
    local _, goalFill = C.CreateProgressBar(c3, { Order = 3, Color = T.Success, Height = 8 })
    progUI.goal_fill = goalFill
    progUI.goal_bar_lbl = C.CreateText(c3, { Order = 4, Text = "Honey: 0 / 0", Size = 12, FontRole = "Mono", Color = T.Cyan, Height = 17 })
    progUI.itemcosts = C.CreateText(c3, { Order = 5, Text = "Requirements: ?", Size = 12, FontRole = "Body", Color = T.TextSecondary, RichText = true, Height = 17 })

    -- 4. Hive, Slot & Tickets Card
    local c4 = C.CreateCard(statusSec.Box, {
      Name = "CardHive",
      Order = 4,
      Title = "HIVE, SLOT & TICKETS",
      Icon = Icons.Ids.hexagon,
      IconTint = T.Accent,
      Height = 100,
    })
    progUI.hive = C.CreateText(c4, { Order = 2, Text = "Hive: ? Bees | Avg Lv ? | Gifted ?", Size = 12, FontRole = "Mono", Color = T.TextPrimary, Height = 17 })

    local slotRow = Instance.new("Frame")
    slotRow.Name = "SlotRow"
    slotRow.BackgroundTransparency = 1
    slotRow.BorderSizePixel = 0
    slotRow.LayoutOrder = 3
    slotRow.Size = UDim2.new(1, 0, 0, 18)
    slotRow.AutomaticSize = Enum.AutomaticSize.Y
    slotRow.Parent = c4

    Icons.Create(slotRow, Icons.Ids.coins, 13, T.Accent, {
      Name = "CoinIcon",
      Position = UDim2.fromOffset(0, 2),
    })

    local slotLbl = Instance.new("TextLabel")
    slotLbl.Name = "SlotLabel"
    slotLbl.BackgroundTransparency = 1
    T.ApplyFont(slotLbl, "Mono")
    slotLbl.Text = "Next hive slot: ?"
    slotLbl.TextColor3 = T.AccentSoft
    slotLbl.TextSize = 12
    slotLbl.TextXAlignment = Enum.TextXAlignment.Left
    slotLbl.TextYAlignment = Enum.TextYAlignment.Top
    slotLbl.TextWrapped = true
    slotLbl.Position = UDim2.fromOffset(18, 0)
    slotLbl.Size = UDim2.new(1, -18, 0, 17)
    slotLbl.AutomaticSize = Enum.AutomaticSize.Y
    slotLbl.Parent = slotRow
    progUI.hiveslot = slotLbl

    local _, slotFill = C.CreateProgressBar(c4, { Order = 4, Color = T.Accent, Height = 7 })
    progUI.slot_fill = slotFill
    progUI.ticket_goal = C.CreateText(c4, { Order = 5, Text = "Tickets: -", Size = 11, FontRole = "MonoReg", Color = T.Cyan, Height = 16 })

    -- 5. Active Loadout Card (Dynamic Real BSS Field Icon)
    local c5, _, fieldIco = C.CreateCard(statusSec.Box, {
      Name = "CardLoadout",
      Order = 5,
      Title = "ACTIVE LOADOUT",
      Icon = Icons.Ids.layers,
      IconTint = T.Cyan,
      Height = 64,
    })
    fieldIco.Size = UDim2.fromOffset(16, 16)
    T.ApplyCorner(fieldIco, 4)
    progUI.field_icon = fieldIco
    progUI.subsystems = C.CreateText(c5, { Order = 2, Text = "Active: Autofarm Off", Size = 12, FontRole = "Medium", Color = T.TextPrimary, RichText = true, Height = 18 })

    -- 6. Farm Efficiency Card (3-Segment Bar + Rolling HPH)
    local c6, _, _, effBadge = C.CreateCard(statusSec.Box, {
      Name = "CardEfficiency",
      Order = 6,
      Title = "FARM EFFICIENCY",
      Icon = Icons.Ids.gauge,
      IconTint = T.Success,
      Height = 82,
      BadgeText = "0/s",
      BadgeVariant = "success",
      BadgeWidth = 84,
      BadgeFontRole = "Mono",
    })
    progUI.eff_badge = effBadge
    local _, pSegs = C.CreateSegmentedBar(c6, {
      { key = "field",   name = "EffField",   color = T.Success },
      { key = "travel",  name = "EffTravel",  color = T.Accent },
      { key = "convert", name = "EffConvert", color = T.Cyan },
    }, { Order = 2, Height = 8, ShowLegend = false })
    progUI.eff_field = pSegs.field
    progUI.eff_travel = pSegs.travel
    progUI.eff_convert = pSegs.convert
    progUI.telemetry = C.CreateText(c6, { Order = 3, Text = "Farm: 0/s | Field 0% | Trav 0% | Conv 0% | Stuck 0", Size = 11, FontRole = "MonoReg", Color = T.TextSecondary, Height = 16 })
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
