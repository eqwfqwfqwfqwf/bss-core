-- ============================================================================
-- Atlas BSS :: ui/tabs/progression.lua
-- Dedicated Progression Tab: Full Autonomous 0->50 Settings & Live Dashboard
-- ============================================================================

return function(Atlas)
  local progUI = {}
  Atlas.UI.Elements.progression = progUI

  local tab, _, rightCol = Atlas.UI.AddTab("Progression", 0, "rbxassetid://10747361919", true)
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

  -- === Right Column: Live Status Dashboard ===
  local statusSec = Atlas.UI.AddSection("Live Status", tab, rightCol)
  progUI.status = Atlas.UI.AddLabel("Status: Idle", statusSec, true)
  progUI.stage = Atlas.UI.AddLabel("Stage: Idle", statusSec, true)
  progUI.hive = Atlas.UI.AddLabel("Hive: ? Bees | Avg Lv ? | Gifted ?", statusSec, true)
  Atlas.UI.AddDivider(statusSec, 6)
  progUI.hiveslot = Atlas.UI.AddLabel("Next hive slot: ?", statusSec, true)
  progUI.nextitem = Atlas.UI.AddLabel("Next item: ?", statusSec, true)
  progUI.itemcosts = Atlas.UI.AddLabel("Requirements: ?", statusSec, true)
  progUI.itemcosts.RichText = true
  Atlas.UI.AddDivider(statusSec, 6)
  progUI.subsystems = Atlas.UI.AddLabel("Active: Autofarm Off", statusSec, true)
  progUI.telemetry = Atlas.UI.AddLabel("Farm: 0/s | Field 0% | Trav 0% | Conv 0% | Stuck 0", statusSec, true)
  progUI.statusfolder = statusSec
  Atlas.UI.Controls.ToggleFolder(statusSec, true)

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
