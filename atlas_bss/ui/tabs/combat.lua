-- ============================================================================
-- Atlas BSS :: ui/tabs/combat.lua
-- UI Tab 3: Combat (Demon Mask, Stingers, Star Saw, Bosses, King Beetle Amulet, Vicious, Windy, Crab, Mondo, Mobs)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  local v8, v13, section, label, label2, label3, v21, i, item, amuletCfg, combatUI, v171
  combatUI = {}
  Atlas.UI.Elements.combat = combatUI
  _R[12], v13, _R[14] = Atlas.UI.AddTab("Combat", bit32.bxor(_R[5], 299419898), "rbxassetid://10734975692", true)
  v13 = Atlas.Config.combat
  amuletCfg = Atlas.Config.amulet
  section = {
    "Ant Challenge",
    "Coconut Crab",
    "Commando Chick",
    "King Beetle",
    "Mondo Chick",
    "Robo Party",
    "Snowbear",
    "Stick Bug",
    "Stump Snail",
    "Tunnel Bear",
  }

  -- Section: Combat
  _R[7] = Atlas.UI.AddSection("Combat", _R[12])
  combatUI.demonmask = Atlas.UI.AddToggle("Auto Demon Mask", _R[7], Atlas.State.Timers.mask, v13, "demonmask", { Tween = true, Tooltip = "Default mask is located in\nconvert settings" })
  combatUI.dmwhitelist = Atlas.UI.AddDropdown("Demon Mask Whitelist", _R[7], section, nil, nil, v13, "dmwhitelist", { Multiple = true })
  combatUI.stingers = Atlas.UI.AddToggle("Auto Stingers", _R[7], nil, v13, "stingers")
  combatUI.stingers2 = Atlas.UI.AddDropdown("Stingers Whitelist", _R[7], section, nil, nil, v13, "stingers2", { Multiple = true })
  table.remove(section, 2)
  table.remove(section, 3)
  table.remove(section, 8)
  combatUI.starsaw = Atlas.UI.AddToggle("Auto Star Saw", _R[7], nil, v13, "starsaw")
  combatUI.starsaw2 = Atlas.UI.AddDropdown("Star Saw Whitelist", _R[7], section, nil, nil, v13, "starsaw2", { Multiple = true })
  Atlas.UI.Controls.ToggleFolder(_R[7], true)

  -- Section: Boss Timers
  section = Atlas.UI.AddSection("Boss Timers", _R[12], _R[14])
  _R[7] = Atlas.UI.AddLabel("Commando Chick: 0?", section)
  label = Atlas.UI.AddLabel("Coconut Crab: 0?", section)
  label2 = Atlas.UI.AddLabel("Tunnel Bear: 0?", section)
  label3 = Atlas.UI.AddLabel("King Beetle: 0?", section)
  _R[19] = Atlas.UI.AddLabel("Stump Snail: 0?", section)
  v8 = function(p1, p2)
    local v1, v3, packed, packed2, v6, v7, v29
    v1 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawnerCooldown, p1)
    if v1 then
      v29 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, packed, { "MonsterTimes", p1 })
      if v29 and p2 - v29 <= v1 then
        v7 = v1 - (p2 - v29)
        if 60 <= v7 / 60 then
          v6 = string.format
          v3 = math.floor(v7 / 60 / 60)
          packed = math.floor(v7 / 60 % 60)
          packed2 = table.pack(math.floor(v7 % 60))
          return v6("%02i:%02i:%02i", v3, packed, table.unpack(packed2, 1, packed2.n))
        elseif 60 < v7 then
          packed2 = string.format
          v3 = math.floor(v7 / 60)
          packed = table.pack(math.floor(v7 % 60))
          return packed2("%02i:%02i", v3, table.unpack(packed, 1, packed.n))
        else
          v1 = math.floor(v7) .. "s"
          return v1
        end
      else
        return
      end
    else
      return
    end
  end
  v171 = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5, _c1_6)
    return function()
      local v2, now, v8
      while true do
        now = os.time()
        v8 = _c1_1
        v2 = _c1_2("Commando Chick", now)
        if not v2 then
          v2 = "✅"
        end
        v8.Text = "Commando Chick: " .. v2
        v8 = _c1_3
        v2 = _c1_2("CoconutCrab", now)
        if not v2 then
          v2 = "✅"
        end
        v8.Text = "Coconut Crab: " .. v2
        v8 = _c1_4
        v2 = _c1_2("TunnelBear", now)
        if not v2 then
          v2 = "✅"
        end
        v8.Text = "Tunnel Bear: " .. v2
        v8 = _c1_5
        v2 = _c1_2("King Beetle Cave", now)
        if not v2 then
          v2 = "✅"
        end
        v8.Text = "King Beetle: " .. v2
        v8 = _c1_6
        v2 = _c1_2("StumpSnail", now)
        if not v2 then
          v2 = "✅"
        end
        v8.Text = "Stump Snail: " .. v2
        task.wait(5)
      end
    end
  end)(_R[7], v8, label, label2, label3, _R[19])
  Atlas.ThreadManager:Add("mobtimers", v171)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Bosses
  _R[7] = Atlas.UI.AddSection("Bosses", _R[12])
  label3 = function()
    Atlas.State.Timers.tunnelbear()
    Atlas.State.Timers.kingbeetle()
    return
  end
  combatUI.babylove = Atlas.UI.AddToggle("Wait For Baby Love", _R[7], label3, v13, "babylove")
  combatUI.babylovefarm = Atlas.UI.AddToggle("Farm Baby Love", _R[7], label3, v13, "babylovefarm", { Icon = "rbxassetid://10709812485" })
  combatUI.tunnelbear = Atlas.UI.AddToggle("Auto Kill Tunnel Bear", _R[7], Atlas.State.Timers.tunnelbear, v13, "tunnelbear")
  combatUI.kingbeetle = Atlas.UI.AddToggle("Auto Kill King Beetle", _R[7], Atlas.State.Timers.kingbeetle, v13, "kingbeetle")
  combatUI.kbamulet = Atlas.UI.AddToggle("Auto King Beetle Amulet", _R[7], nil, amuletCfg, "kb")
  combatUI.kbamuletold = Atlas.UI.AddToggle("Auto Keep Old", _R[7], nil, amuletCfg, "kbold")
  _R[65]("Configure Amulet", "King Beetle Amulet", _R[7], amuletCfg, "kb2", bit32.bxor(_R[5], 316786316))

  -- Section: Monsters
  section = Atlas.UI.AddSection("Monsters", _R[12])
  combatUI.avoidmobs = Atlas.UI.AddToggle("Auto Avoid Mobs", section, nil, v13, "avoidmobs")
  combatUI.aphid = Atlas.UI.AddToggle("Auto Kill Aphid", section, nil, v13, "aphid")
  _R[7] = {}
  item = _R[7]
  item[1] = { "Auto Kill Ladybug", "ladybug" }
  item[2] = { "Auto Kill Rhino Beetle", "beetle" }
  item[3] = { "Auto Kill Spider", "spider" }
  item[4] = { "Auto Kill Mantis", "mantis" }
  item[5] = { "Auto Kill Scorpion", "scorpion" }
  item[6] = { "Auto Kill Werewolf", "werewolf" }
  for _f_24, _f_25 in ipairs(_R[7]) do
    i = _f_24
    item = _f_25
    v21 = item[2]
    _R[19] = (function(_c1_1)
      return function(p1)
        Atlas.State.Timers.mobs(_c1_1, p1)
        return
      end
    end)(v21)
    combatUI[v21] = Atlas.UI.AddToggle(item[1], section, _R[19], v13, v21)
  end
  label3 = (function(_c1_1)
    return function()
      local v6, v7, v9
      Atlas.State.Trackers.viciousold = nil
      if Atlas.State.Trackers.viciousIgnored then
        table.clear(Atlas.State.Trackers.viciousIgnored)
      end
      if Atlas.Features and Atlas.Features.ViciousUtils and Atlas.Features.ViciousUtils.SyncTask then
        Atlas.Features.ViciousUtils.SyncTask(true)
        return
      end
      v9 = Atlas.TaskManager
      v7 = v9
      v6 = v9.Cancel
      v9 = _c1_1.vicious
      if v9 then
        if next(Atlas.State.Trackers.vicious) or next(Atlas.State.Trackers.viciousgifted) or next(Atlas.State.Trackers.viciousSpikes or {}) then
          v9 = true
        else
          v9 = nil
        end
      end
      v6(v7, "vicious", v9, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(v13)

  -- Section: Vicious Bee
  _R[7] = Atlas.UI.AddSection("Vicious Bee", _R[12])
  combatUI.vicious = Atlas.UI.AddToggle("Auto Kill Vicious Bee", _R[7], label3, v13, "vicious")
  combatUI.viciousdaily = Atlas.UI.AddToggle("Daily Reward Only", _R[7], label3, v13, "viciousdaily", { Icon = "rbxassetid://10709812485" })
  combatUI.viciousgifted = Atlas.UI.AddToggle("Gifted Vicious Only", _R[7], label3, v13, "viciousgifted", { Icon = "rbxassetid://10709812485" })
  combatUI.viciousignore = Atlas.UI.AddToggle("Ignore Daily If Gifted", _R[7], label3, v13, "viciousignore", { Icon = "rbxassetid://10709812485" })
  combatUI.viciousmin = Atlas.UI.AddSlider("Min Level", _R[7], label3, 1, 12, v13, "viciousmin", { Left = true })
  combatUI.viciousmax = Atlas.UI.AddSlider("Max Level", _R[7], label3, 1, 12, v13, "viciousmax", { Left = true })

  -- Section: Windy Bee
  section = Atlas.UI.AddSection("Windy Bee", _R[12], _R[14])
  Atlas.UI.AddLabel("This is not done yet", section)
  combatUI.windy = Atlas.UI.AddToggle("Auto Kill Windy Bee", section, nil, v13, "windy")
  combatUI.windymin = Atlas.UI.AddSlider("Min Level", section, nil, 1, 25, v13, "windymin", { Left = true })
  combatUI.windymax = Atlas.UI.AddSlider("Max Level", section, nil, 1, 25, v13, "windymax", { Left = true })
  combatUI.windydegrade = Atlas.UI.AddToggle("Stop Farming Degraded Loot", section, nil, v13, "windydegrade")
  combatUI.windymaxkills = Atlas.UI.AddSlider("Max Daily Kills", section, nil, 1, 20, v13, "windymaxkills", { Left = true })
  combatUI.vialsdonate = Atlas.UI.AddToggle("Auto Donate Cloud Vials", section, Atlas.State.Timers.windshrine, v13, "vialsdonate", { Tooltip = "Auto toys also needs to be enabled" })
  combatUI.vialsmin = Atlas.UI.AddSlider("Min Amount To Donate", section, nil, 1, 10, v13, "vialsmin", { Left = true })

  -- Section: Coconut Crab
  _R[7] = Atlas.UI.AddSection("Coconut Crab", _R[12])
  combatUI.crab = Atlas.UI.AddToggle("Auto Kill Coconut Crab", _R[7], Atlas.State.Timers.crab, v13, "crab")
  combatUI.crabmethod = Atlas.UI.AddDropdown("Kill Method", _R[7], { "Walk", "Tween" }, nil, nil, v13, "crabmethod")
  combatUI.craboil = Atlas.UI.AddToggle("Auto Oil", _R[7], nil, v13, "craboil")

  -- Section: Mondo Chick
  _R[7] = Atlas.UI.AddSection("Mondo Chick", _R[12])
  combatUI.mondo = Atlas.UI.AddToggle("Auto Kill Mondo Chick", _R[7], Atlas.State.Timers.mondo, v13, "mondo")
  combatUI.lootmondo = Atlas.UI.AddToggle("Collect Mondo Chick Loot", _R[7], nil, v13, "lootmondo")
  combatUI.mondotime = Atlas.UI.AddSlider("Time To Kill Mondo Chick At (minutes)", _R[7], Atlas.State.Timers.mondo, 1, 15, v13, "mondotime", { Left = true })
  combatUI.mondoprep = Atlas.UI.AddToggle("Prepare To Kill Mondo Chick", _R[7], Atlas.State.Timers.mondo, v13, "mondoprep")
  combatUI.mondopreptime = Atlas.UI.AddSlider("Time Before Spawning (seconds)", _R[7], Atlas.State.Timers.mondo, 1, 60, v13, "mondopreptime", { Left = true })

  -- Section: Ant Challenge
  section = Atlas.UI.AddSection("Ant Challenge", _R[12], _R[14])
  combatUI.ant = Atlas.UI.AddToggle("Auto Ant Challenge", section, Atlas.State.Timers.antchallenge, v13, "ant")
  combatUI.antpass = Atlas.UI.AddToggle("Auto Buy Ant Pass", section, Atlas.State.Timers.antchallenge, v13, "antpass")
  combatUI.antamulet = Atlas.UI.AddToggle("Auto Ant Amulet", section, nil, amuletCfg, "ant")
  combatUI.antamuletold = Atlas.UI.AddToggle("Auto Keep Old", section, nil, amuletCfg, "antold")
  _R[65]("Configure Amulet", "Ant Amulet", section, amuletCfg, "ant2", bit32.bxor(_R[1], 996423755))

  -- Section: Stump Snail
  section = Atlas.UI.AddSection("Stump Snail", _R[12], _R[14])
  combatUI.snail = Atlas.UI.AddToggle("Train Stump Snail", section, Atlas.State.Timers.snail, v13, "snail")
  combatUI.snailamulet = Atlas.UI.AddToggle("Auto Shell Amulet", section, nil, amuletCfg, "snail")
  combatUI.snailold = Atlas.UI.AddToggle("Auto Keep Old", section, nil, amuletCfg, "snailold")
  _R[65]("Configure Amulet", "Shell Amulet", section, amuletCfg, "snail2", 0 --[[vm_key_Dp]] - 190564405)
  _R[40] = {}
  Atlas.UI.Elements.quests = _R[40]
  _R[12], v13, _R[14] = Atlas.UI.AddTab("Quests", bit32.bxor(_R[1], 945632829), "rbxassetid://10709781824", true)
  _R[19] = Atlas.Config.autoquest

  -- Section: Quests
  _R[7] = Atlas.UI.AddSection("Quests", _R[12])
  _R[40].enabled = Atlas.UI.AddToggle("Auto Complete Quests", _R[7], Atlas.State.Timers.quests, _R[19], "enabled")
  _R[20] = {
    "Bee Bear",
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
  if _R[74] then
    table.remove(_R[20], 1)
    return
  else
    return
  end
end
