-- ============================================================================
-- Atlas BSS :: ui/tabs/quests.lua
-- UI Tab 4: Quests (Auto Claim, Priority, Main & Repeatable Bear Toggles, Feed Settings)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  local section, section2, onAutoStickBug, onAutoClaimQuests, i, item, i2, item2
  onAutoClaimQuests = function(p1)
    local v3, v32, v33
    v3 = Atlas.TaskManager
    v33 = v3
    v32 = v3.Cancel
    if p1 then
      p1 = next(p1)
      if p1 then
        p1 = true
      end
    end
    v32(v33, "claimquests", p1, Atlas.TaskManager.task1, "cancelled", true)
    return
  end
  _R[40].claim = Atlas.UI.AddDropdown("Auto Claim Quests", _R[7], _R[20], nil, onAutoClaimQuests, _R[19], "claim", { Multiple = true })
  Atlas.UI.Controls.ToggleFolder(_R[7], true)

  -- Section: Quest Settings
  section2 = Atlas.UI.AddSection("Quest Settings", _R[12], _R[14])
  _R[40].bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", section2, Atlas.State.Trackers.bluefields, nil, nil, _R[19], "bestbluefield", { Field = true, Width = 250 })
  _R[40].bestredfield = Atlas.UI.AddDropdown("Best Red Field", section2, Atlas.State.Trackers.redfields, nil, nil, _R[19], "bestredfield", { Field = true, Width = 250 })
  _R[40].bestwhitefield = Atlas.UI.AddDropdown("Best White Field", section2, Atlas.State.Trackers.whitefields, nil, nil, _R[19], "bestwhitefield", { Field = true, Width = 250 })
  _R[40].goomethod = Atlas.UI.AddDropdown("Goo Method", section2, { "Passive", "Gumdrops" }, nil, nil, _R[19], "goomethod")
  if Atlas.State.IsBeesmas then
    _R[40].xmas = Atlas.UI.AddToggle("Do Xmas Quests", section2, Atlas.State.Timers.quests, _R[19], "xmas")
    _R[40].xmasprio = Atlas.UI.AddToggle("Prioritise Xmas Quests", section2, Atlas.State.Timers.quests, _R[19], "xmasprio")
  end
  _R[40].pollen = Atlas.UI.AddToggle("Farm Pollen", section2, Atlas.State.Timers.quests, _R[19], "pollen")
  _R[40].goo = Atlas.UI.AddToggle("Farm Goo", section2, Atlas.State.Timers.quests, _R[19], "goo")
  _R[40].mobs = Atlas.UI.AddToggle("Farm Mobs", section2, Atlas.State.Timers.quests, _R[19], "mobs")
  _R[40].ants = Atlas.UI.AddToggle("Farm Ants", section2, Atlas.State.Timers.quests, _R[19], "ants", { Tooltip = "This uses the settings in Combat > Ant Challenge" })
  _R[40].ragetokens = Atlas.UI.AddToggle("Farm Rage Tokens", section2, Atlas.State.Timers.quests, _R[19], "ragetokens")
  _R[40].puffshrooms = Atlas.UI.AddToggle("Farm Puffshrooms", section2, Atlas.State.Timers.quests, _R[19], "puffshrooms")
  _R[40].petals = Atlas.UI.AddToggle("Farm Petals", section2, Atlas.State.Timers.quests, _R[19], "petals")
  _R[40].nearblooms = Atlas.UI.AddToggle("Farm Near Blooms", section2, Atlas.ConnectionManager.blooms, _R[19], "nearblooms", { Icon = "rbxassetid://10709812485" })
  _R[40].dupedtokens = Atlas.UI.AddToggle("Do Duped Tokens", section2, Atlas.State.Timers.quests, _R[19], "dupedtokens")
  _R[40].windshrine = Atlas.UI.AddToggle("Do Wind Shrine", section2, Atlas.State.Timers.quests, _R[19], "windshrine")
  _R[40].memorymatch = Atlas.UI.AddToggle("Do Memory Match", section2, Atlas.State.Timers.quests, _R[19], "memorymatch")
  _R[40].sharebeans = Atlas.UI.AddToggle("Share Jelly Beans", section2, Atlas.State.Timers.quests, _R[19], "sharebeans")
  _R[40].craft = Atlas.UI.AddToggle("Craft Items", section2, Atlas.State.Timers.quests, _R[19], "craft")
  _R[40].items = Atlas.UI.AddToggle("Use Items", section2, Atlas.State.Timers.quests, _R[19], "items")
  _R[40].toys = Atlas.UI.AddToggle("Use Toys", section2, Atlas.State.Timers.quests, _R[19], "toys")
  _R[40].tools = Atlas.UI.AddToggle("Use Tools", section2, Atlas.State.Timers.quests, _R[19], "tools")
  _R[40].planters = Atlas.UI.AddToggle("Plant Planters", section2, Atlas.State.Timers.quests, _R[19], "planters")
  _R[40].allowedplanters = Atlas.UI.AddDropdown("Allowed Planters", section2, {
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
  }, nil, Atlas.State.Timers.quests, _R[19], "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
  _R[40].bearpriority = Atlas.UI.AddToggle("Prioritise Bears", section2, Atlas.State.Timers.quests, _R[19], "bearpriority")
  _R[65]("Configure Priority", "Bear Priority", section2, _R[19], "bearpriority2", bit32.bxor(0 --[[vm_key_m]], 480050223))
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end
  onAutoStickBug = (function(_c1_1, _c1_2)
    return function(p1)
      Atlas.State.Timers.quests()
      if p1 and not _c1_1.enabled then
        Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, true)
        return
      else
        return
      end
    end
  end)(_R[19], _R[40])

  -- Section: Main Quest Toggles
  section = Atlas.UI.AddSection("Main Quest Toggles", _R[12])
  if Atlas.State.IsBeesmas then
    _R[40].beebear = Atlas.UI.AddToggle("Auto Bee Bear", section, onAutoStickBug, _R[19], "beebear")
    _R[40].gummybear = Atlas.UI.AddToggle("Auto Gummy Bear", section, onAutoStickBug, _R[19], "gummybear")
    _R[40].stickbug = Atlas.UI.AddToggle("Auto Stick Bug", section, onAutoStickBug, _R[19], "stickbug", { Tween = true })
  end
  _R[7] = {}
  item = _R[7]
  item[1] = { "Auto Black Bear", "blackbear" }
  item[2] = { "Auto Mother Bear", "motherbear" }
  item[3] = { "Auto Panda Bear", "pandabear" }
  item[4] = { "Auto Science Bear", "sciencebear" }
  item[5] = { "Auto Dapper Bear", "dapperbear" }
  item[6] = { "Auto Onett", "onett" }
  item[7] = { "Auto Spirit Bear", "spiritbear" }
  for _f_27, _f_28 in ipairs(_R[7]) do
    i = _f_27
    item = _f_28
    _R[20] = item[2]
    _R[40][_R[20]] = Atlas.UI.AddToggle(item[1], section, onAutoStickBug, _R[19], _R[20])
  end
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Repeatable Quest Toggles
  section = Atlas.UI.AddSection("Repeatable Quest Toggles", _R[12])
  _R[7] = {}
  item2 = _R[7]
  item2[1] = { "Auto Black Bear", "blackbear2" }
  item2[2] = { "Auto Brown Bear", "brownbear" }
  item2[3] = { "Auto Bucko Bee", "buckobee" }
  item2[4] = { "Auto Riley Bee", "rileybee" }
  item2[5] = { "Auto Honey Bee", "honeybee" }
  item2[6] = { "Auto Polar Bear", "polarbear" }
  for _f_30, _f_31 in ipairs(_R[7]) do
    i2 = _f_30
    item2 = _f_31
    _R[20] = item2[2]
    _R[40][_R[20]] = Atlas.UI.AddToggle(item2[1], section, onAutoStickBug, _R[19], _R[20])
  end
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Feed Settings
  section2 = Atlas.UI.AddSection("Feed Settings", _R[12], _R[14])
  _R[40].feedbees = Atlas.UI.AddToggle("Feed Bees", section2, Atlas.State.Timers.quests, _R[19], "feedbees")
  _R[40].levelbees = Atlas.UI.AddToggle("Level Up Bees", section2, Atlas.State.Timers.quests, _R[19], "levelbees")
  _R[40].treats = Atlas.UI.AddToggle("Purchase Treats To Level Up", section2, Atlas.State.Timers.quests, _R[19], "treats")
  _R[40].rj = Atlas.UI.AddToggle("Use Royal Jelly", section2, Atlas.State.Timers.quests, _R[19], "rj")
  _R[40].rjbl = Atlas.UI.AddDropdown("Allowed Bees To RJ", section2, {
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
  }, nil, Atlas.State.Timers.quests, _R[19], "rjbl", { Multiple = true, Blacklist = true })
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
    return
  else
    return
  end
end
