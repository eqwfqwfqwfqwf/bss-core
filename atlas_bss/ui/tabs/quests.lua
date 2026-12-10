-- ============================================================================
-- Atlas BSS :: ui/tabs/quests.lua
-- UI Tab 5: Quests (Auto Complete, Auto Claim, Quest Settings, Bear Toggles, Feed Settings)
-- ============================================================================

return function(Atlas)
  local questsUI = {}
  Atlas.UI.Elements.quests = questsUI

  local Icons = Atlas.UI.Icons
  local leftCol, _, rightCol = Atlas.UI.AddTab("Quests", 5, Icons.Ids.quests, true)
  local isDesktop = (rightCol ~= nil) or (Atlas._R and Atlas._R[82])
  local autoquestCfg = Atlas.Config.autoquest

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function onQuestsChanged()
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers.quests
    if type(fn) == "function" then
      fn()
    end
  end

  local function onBearToggle(enabled)
    onQuestsChanged()
    if enabled and not autoquestCfg.enabled and questsUI.enabled then
      Atlas.UI.Controls.ToggleSwitch(questsUI.enabled, true)
    end
  end

  local claimBears = {
    "Black Bear",
    "Brown Bear",
    "Bucko Bee",
    "Dapper Bear",
    "Honey Bee",
    "Mother Bear",
    "Onett",
    "Panda Bear",
    "Polar Bear",
    "Riley Bee",
    "Science Bear",
    "Spirit Bear",
  }
  if Atlas.State.IsBeesmas then
    table.insert(claimBears, 1, "Bee Bear")
  end

  -- === Left Column: Quests ===
  local questsSec = Atlas.UI.AddSection("Quests", leftCol, nil, { Icon = "quests" })
  questsUI.enabled = Atlas.UI.AddToggle("Auto Complete Quests", questsSec, onQuestsChanged, autoquestCfg, "enabled")
  questsUI.claim = Atlas.UI.AddDropdown("Auto Claim Quests", questsSec, claimBears, nil, function(selected)
    local active = (type(selected) == "table" and next(selected) ~= nil) and true or nil
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("claimquests", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autoquestCfg, "claim", { Multiple = true })
  Atlas.UI.Controls.ToggleFolder(questsSec, true)

  -- === Left Column: Main Quest Toggles ===
  local mainQuestsSec = Atlas.UI.AddSection("Main Quest Toggles", leftCol, nil, { Icon = "award" })
  if Atlas.State.IsBeesmas then
    questsUI.beebear = Atlas.UI.AddToggle("Auto Bee Bear", mainQuestsSec, onBearToggle, autoquestCfg, "beebear")
    questsUI.gummybear = Atlas.UI.AddToggle("Auto Gummy Bear", mainQuestsSec, onBearToggle, autoquestCfg, "gummybear")
    questsUI.stickbug = Atlas.UI.AddToggle("Auto Stick Bug", mainQuestsSec, onBearToggle, autoquestCfg, "stickbug", { Tween = true })
  end

  local MAIN_BEARS = {
    { "Auto Black Bear", "blackbear" },
    { "Auto Mother Bear", "motherbear" },
    { "Auto Panda Bear", "pandabear" },
    { "Auto Science Bear", "sciencebear" },
    { "Auto Dapper Bear", "dapperbear" },
    { "Auto Onett", "onett" },
    { "Auto Spirit Bear", "spiritbear" },
  }
  for _, entry in ipairs(MAIN_BEARS) do
    local label, key = entry[1], entry[2]
    questsUI[key] = Atlas.UI.AddToggle(label, mainQuestsSec, onBearToggle, autoquestCfg, key)
  end
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(mainQuestsSec, true)
  end

  -- === Left Column: Repeatable Quest Toggles ===
  local repQuestsSec = Atlas.UI.AddSection("Repeatable Quest Toggles", leftCol, nil, { Icon = "refresh" })
  local REPEATABLE_BEARS = {
    { "Black Bear (Repeatable)", "blackbear2" },
    { "Auto Brown Bear", "brownbear" },
    { "Auto Bucko Bee", "buckobee" },
    { "Auto Riley Bee", "rileybee" },
    { "Auto Honey Bee", "honeybee" },
    { "Auto Polar Bear", "polarbear" },
  }
  for _, entry in ipairs(REPEATABLE_BEARS) do
    local label, key = entry[1], entry[2]
    questsUI[key] = Atlas.UI.AddToggle(label, repQuestsSec, onBearToggle, autoquestCfg, key)
  end
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(repQuestsSec, true)
  end

  -- === Right Column: Quest Settings ===
  local settingsSec = Atlas.UI.AddSection("Quest Settings", leftCol, rightCol, { Icon = "sliders" })
  questsUI.bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", settingsSec, Atlas.State.Trackers.bluefields, nil, onQuestsChanged, autoquestCfg, "bestbluefield", { Field = true, FieldColor = "blue", Width = 250 })
  questsUI.bestredfield = Atlas.UI.AddDropdown("Best Red Field", settingsSec, Atlas.State.Trackers.redfields, nil, onQuestsChanged, autoquestCfg, "bestredfield", { Field = true, FieldColor = "red", Width = 250 })
  questsUI.bestwhitefield = Atlas.UI.AddDropdown("Best White Field", settingsSec, Atlas.State.Trackers.whitefields, nil, onQuestsChanged, autoquestCfg, "bestwhitefield", { Field = true, FieldColor = "white", Width = 250 })
  questsUI.goomethod = Atlas.UI.AddDropdown("Goo Method", settingsSec, { "Passive", "Gumdrops" }, nil, onQuestsChanged, autoquestCfg, "goomethod")

  if Atlas.State.IsBeesmas then
    questsUI.xmas = Atlas.UI.AddToggle("Do Xmas Quests", settingsSec, onQuestsChanged, autoquestCfg, "xmas")
    questsUI.xmasprio = Atlas.UI.AddToggle("Prioritise Xmas Quests", settingsSec, onQuestsChanged, autoquestCfg, "xmasprio")
  end

  questsUI.pollen = Atlas.UI.AddToggle("Farm Pollen", settingsSec, onQuestsChanged, autoquestCfg, "pollen")
  questsUI.goo = Atlas.UI.AddToggle("Farm Goo", settingsSec, onQuestsChanged, autoquestCfg, "goo")
  questsUI.mobs = Atlas.UI.AddToggle("Farm Mobs", settingsSec, onQuestsChanged, autoquestCfg, "mobs")
  questsUI.ants = Atlas.UI.AddToggle("Farm Ants", settingsSec, onQuestsChanged, autoquestCfg, "ants", { Tooltip = "This uses the settings in Combat → Ant Challenge" })
  questsUI.ragetokens = Atlas.UI.AddToggle("Farm Rage Tokens", settingsSec, onQuestsChanged, autoquestCfg, "ragetokens")
  questsUI.puffshrooms = Atlas.UI.AddToggle("Farm Puffshrooms", settingsSec, onQuestsChanged, autoquestCfg, "puffshrooms")
  questsUI.petals = Atlas.UI.AddToggle("Farm Petals", settingsSec, onQuestsChanged, autoquestCfg, "petals")
  questsUI.nearblooms = Atlas.UI.AddToggle("Farm Near Blooms", settingsSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.blooms then
      Atlas.ConnectionManager.blooms((autoquestCfg.enabled and enabled) or false)
    end
    onQuestsChanged()
  end, autoquestCfg, "nearblooms", { Icon = Icons.Ids.subitem })
  questsUI.dupedtokens = Atlas.UI.AddToggle("Do Duped Tokens", settingsSec, onQuestsChanged, autoquestCfg, "dupedtokens")
  questsUI.windshrine = Atlas.UI.AddToggle("Do Wind Shrine", settingsSec, onQuestsChanged, autoquestCfg, "windshrine")
  questsUI.memorymatch = Atlas.UI.AddToggle("Do Memory Match", settingsSec, onQuestsChanged, autoquestCfg, "memorymatch")
  questsUI.sharebeans = Atlas.UI.AddToggle("Share Jelly Beans", settingsSec, onQuestsChanged, autoquestCfg, "sharebeans")
  questsUI.craft = Atlas.UI.AddToggle("Craft Items", settingsSec, onQuestsChanged, autoquestCfg, "craft")
  questsUI.items = Atlas.UI.AddToggle("Use Items", settingsSec, onQuestsChanged, autoquestCfg, "items")
  questsUI.toys = Atlas.UI.AddToggle("Use Toys", settingsSec, onQuestsChanged, autoquestCfg, "toys")
  questsUI.tools = Atlas.UI.AddToggle("Use Tools", settingsSec, onQuestsChanged, autoquestCfg, "tools")
  questsUI.planters = Atlas.UI.AddToggle("Plant Planters", settingsSec, onQuestsChanged, autoquestCfg, "planters")
  questsUI.allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", settingsSec, {
    "Paper Planter",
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
  }, nil, onQuestsChanged, autoquestCfg, "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
  questsUI.bearpriority = Atlas.UI.AddToggle("Prioritise Bears", settingsSec, onQuestsChanged, autoquestCfg, "bearpriority")
  openModalButton("Configure Priority", "Bear Priority", settingsSec, autoquestCfg, "bearpriority2")
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(settingsSec, true)
  end

  -- === Right Column: Feed Settings ===
  local feedSec = Atlas.UI.AddSection("Feed Settings", leftCol, rightCol, { Icon = "heart" })
  questsUI.feedbees = Atlas.UI.AddToggle("Feed Bees", feedSec, onQuestsChanged, autoquestCfg, "feedbees")
  questsUI.levelbees = Atlas.UI.AddToggle("Level Up Bees", feedSec, onQuestsChanged, autoquestCfg, "levelbees")
  questsUI.treats = Atlas.UI.AddToggle("Purchase Treats To Level Up", feedSec, onQuestsChanged, autoquestCfg, "treats")
  questsUI.rj = Atlas.UI.AddToggle("Use Royal Jelly", feedSec, onQuestsChanged, autoquestCfg, "rj")
  questsUI.rjbl = Atlas.UI.AddDropdown("Allowed Bees To RJ", feedSec, {
    "BasicBee",
    "BomberBee",
    "BraveBee",
    "BumbleBee",
    "CoolBee",
    "HastyBee",
    "LookerBee",
    "RadBee",
    "RascalBee",
    "StubbornBee",
  }, nil, onQuestsChanged, autoquestCfg, "rjbl", { Multiple = true, Blacklist = true })
end
