-- ============================================================================
-- Atlas BSS :: ui/tabs/quests.lua
-- Hub 3 (Fight) -> Sub-View: Quests — Unified 2-Column Bento Quest Deck
-- ============================================================================

return function(Atlas)
  local questsUI = {}
  Atlas.UI.Elements.quests = questsUI

  local Icons = Atlas.UI.Icons
  local col1, _, col2 = Atlas.UI.AddTab("Quests", 5, Icons.Ids.quests, true, false)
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
    if type(fn) == "function" then fn() end
  end

  local function onBearToggle(enabled)
    onQuestsChanged()
    if enabled and not autoquestCfg.enabled and questsUI.enabled then
      Atlas.UI.Controls.ToggleSwitch(questsUI.enabled, true)
    end
  end

  local claimBears = {
    "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear", "Honey Bee",
    "Mother Bear", "Onett", "Panda Bear", "Polar Bear", "Riley Bee",
    "Science Bear", "Spirit Bear",
  }
  if Atlas.State.IsBeesmas then
    table.insert(claimBears, 1, "Bee Bear")
  end

  -- === Col 1: Master, Bears (2-Col Bento Chips!) & Feed/RJ ===
  local questsSec = Atlas.UI.AddSection("Auto Quests", col1, nil, { Icon = "quests" })
  questsUI.enabled = Atlas.UI.AddToggle("Auto Complete Quests", questsSec, onQuestsChanged, autoquestCfg, "enabled", { FullWidth = true })
  questsUI.claim = Atlas.UI.AddDropdown("Auto Claim NPCs", questsSec, claimBears, nil, function(selected)
    local active = (type(selected) == "table" and next(selected) ~= nil) and true or nil
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("claimquests", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, autoquestCfg, "claim", { Multiple = true })
  questsUI.bearpriority = Atlas.UI.AddToggle("Prioritise Bears", questsSec, onQuestsChanged, autoquestCfg, "bearpriority", { FullWidth = true })
  openModalButton("Configure Priority", "Bear Priority", questsSec, autoquestCfg, "bearpriority2")

  local mainQuestsSec = Atlas.UI.AddSection("Main Bears", col1, nil, { Icon = "award", ToggleGrid = true })
  if Atlas.State.IsBeesmas then
    questsUI.beebear = Atlas.UI.AddToggle("Bee Bear", mainQuestsSec, onBearToggle, autoquestCfg, "beebear")
    questsUI.gummybear = Atlas.UI.AddToggle("Gummy Bear", mainQuestsSec, onBearToggle, autoquestCfg, "gummybear")
    questsUI.stickbug = Atlas.UI.AddToggle("Stick Bug", mainQuestsSec, onBearToggle, autoquestCfg, "stickbug", { Tween = true })
  end
  for _, entry in ipairs({
    { "Black Bear", "blackbear" },
    { "Mother Bear", "motherbear" },
    { "Panda Bear", "pandabear" },
    { "Science Bear", "sciencebear" },
    { "Dapper Bear", "dapperbear" },
    { "Onett", "onett" },
    { "Spirit Bear", "spiritbear" },
  }) do
    questsUI[entry[2]] = Atlas.UI.AddToggle(entry[1], mainQuestsSec, onBearToggle, autoquestCfg, entry[2])
  end

  local repQuestsSec = Atlas.UI.AddSection("Repeatable Bears", col1, nil, { Icon = "refresh", ToggleGrid = true })
  for _, entry in ipairs({
    { "Black (Rep)", "blackbear2" },
    { "Brown Bear", "brownbear" },
    { "Bucko Bee", "buckobee" },
    { "Riley Bee", "rileybee" },
    { "Honey Bee", "honeybee" },
    { "Polar Bear", "polarbear" },
  }) do
    questsUI[entry[2]] = Atlas.UI.AddToggle(entry[1], repQuestsSec, onBearToggle, autoquestCfg, entry[2])
  end

  -- === Col 2: Best Fields, Compact Quest Actions Grid & Feed/RJ ===
  local settingsSec = Atlas.UI.AddSection("Quest Fields & Actions", col1, col2, { Icon = "sliders", ToggleGrid = true })
  questsUI.bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", settingsSec, Atlas.State.Trackers.bluefields, nil, onQuestsChanged, autoquestCfg, "bestbluefield", { Field = true, FieldColor = "blue" })
  questsUI.bestredfield = Atlas.UI.AddDropdown("Best Red Field", settingsSec, Atlas.State.Trackers.redfields, nil, onQuestsChanged, autoquestCfg, "bestredfield", { Field = true, FieldColor = "red" })
  questsUI.bestwhitefield = Atlas.UI.AddDropdown("Best White Field", settingsSec, Atlas.State.Trackers.whitefields, nil, onQuestsChanged, autoquestCfg, "bestwhitefield", { Field = true, FieldColor = "white" })
  questsUI.goomethod = Atlas.UI.AddDropdown("Goo Method", settingsSec, { "Passive", "Gumdrops" }, nil, onQuestsChanged, autoquestCfg, "goomethod")

  if Atlas.State.IsBeesmas then
    questsUI.xmas = Atlas.UI.AddToggle("Xmas Quests", settingsSec, onQuestsChanged, autoquestCfg, "xmas")
    questsUI.xmasprio = Atlas.UI.AddToggle("Prio Xmas", settingsSec, onQuestsChanged, autoquestCfg, "xmasprio")
  end
  questsUI.pollen = Atlas.UI.AddToggle("Pollen", settingsSec, onQuestsChanged, autoquestCfg, "pollen")
  questsUI.goo = Atlas.UI.AddToggle("Goo", settingsSec, onQuestsChanged, autoquestCfg, "goo")
  questsUI.mobs = Atlas.UI.AddToggle("Mobs", settingsSec, onQuestsChanged, autoquestCfg, "mobs")
  questsUI.ants = Atlas.UI.AddToggle("Ants", settingsSec, onQuestsChanged, autoquestCfg, "ants")
  questsUI.ragetokens = Atlas.UI.AddToggle("Rage Tokens", settingsSec, onQuestsChanged, autoquestCfg, "ragetokens")
  questsUI.puffshrooms = Atlas.UI.AddToggle("Puffshrooms", settingsSec, onQuestsChanged, autoquestCfg, "puffshrooms")
  questsUI.petals = Atlas.UI.AddToggle("Petals", settingsSec, onQuestsChanged, autoquestCfg, "petals")
  questsUI.nearblooms = Atlas.UI.AddToggle("Near Blooms", settingsSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.blooms then
      Atlas.ConnectionManager.blooms((autoquestCfg.enabled and enabled) or false)
    end
    onQuestsChanged()
  end, autoquestCfg, "nearblooms")
  questsUI.dupedtokens = Atlas.UI.AddToggle("Duped Tokens", settingsSec, onQuestsChanged, autoquestCfg, "dupedtokens")
  questsUI.windshrine = Atlas.UI.AddToggle("Wind Shrine", settingsSec, onQuestsChanged, autoquestCfg, "windshrine")
  questsUI.memorymatch = Atlas.UI.AddToggle("Memory Match", settingsSec, onQuestsChanged, autoquestCfg, "memorymatch")
  questsUI.sharebeans = Atlas.UI.AddToggle("Jelly Beans", settingsSec, onQuestsChanged, autoquestCfg, "sharebeans")
  questsUI.craft = Atlas.UI.AddToggle("Craft Items", settingsSec, onQuestsChanged, autoquestCfg, "craft")
  questsUI.items = Atlas.UI.AddToggle("Use Items", settingsSec, onQuestsChanged, autoquestCfg, "items")
  questsUI.toys = Atlas.UI.AddToggle("Use Toys", settingsSec, onQuestsChanged, autoquestCfg, "toys")
  questsUI.tools = Atlas.UI.AddToggle("Use Tools", settingsSec, onQuestsChanged, autoquestCfg, "tools")
  questsUI.planters = Atlas.UI.AddToggle("Plant Planters", settingsSec, onQuestsChanged, autoquestCfg, "planters")
  questsUI.allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", settingsSec, {
    "Paper Planter", "Plastic Planter", "Candy Planter", "Red Clay Planter", "Blue Clay Planter",
    "Tacky Planter", "Pesticide Planter", "Petal Planter", "Heat-Treated Planter",
    "Hydroponic Planter", "The Planter Of Plenty",
  }, nil, onQuestsChanged, autoquestCfg, "allowedplanters", { Planter = true, Multiple = true })

  local feedSec = Atlas.UI.AddSection("Feed & Royal Jelly", col1, col2, { Icon = "heart", ToggleGrid = true })
  questsUI.feedbees = Atlas.UI.AddToggle("Feed Bees", feedSec, onQuestsChanged, autoquestCfg, "feedbees")
  questsUI.levelbees = Atlas.UI.AddToggle("Level Bees", feedSec, onQuestsChanged, autoquestCfg, "levelbees")
  questsUI.treats = Atlas.UI.AddToggle("Buy Treats", feedSec, onQuestsChanged, autoquestCfg, "treats")
  questsUI.rj = Atlas.UI.AddToggle("Use RJ", feedSec, onQuestsChanged, autoquestCfg, "rj")
  questsUI.rjbl = Atlas.UI.AddDropdown("Allowed Bees To RJ", feedSec, {
    "BasicBee", "BomberBee", "BraveBee", "BumbleBee", "CoolBee",
    "HastyBee", "LookerBee", "RadBee", "RascalBee", "StubbornBee",
  }, nil, onQuestsChanged, autoquestCfg, "rjbl", { Multiple = true, Blacklist = true })
end
