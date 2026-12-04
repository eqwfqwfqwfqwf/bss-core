-- ============================================================================
-- Atlas BSS :: ui/tabs/rbc.lua
-- UI Tab 7: RBC (Auto RBC, Quest/Upgrade/Equipment Settings, Cog Amulet)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv = _RT._toU32, _RT._openUpv, _RT._closeUpv

  local section, tab, tabBtn, v14, section2, onAutoRBC, rbcCfg, v20, v21, onMinimumRound, amuletCfg, rbcUI
  rbcUI = {}
  Atlas.UI.Elements.rbc = rbcUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("RBC", bit32.bxor(_R[5], 299419898), "http://www.roblox.com/asset/?id=113324128574355", true)
  amuletCfg = Atlas.Config.amulet
  rbcCfg = Atlas.Config.rbc
  tabBtn = (function(_c1_1)
    return function()
      if Atlas.ConnectionManager and Atlas.ConnectionManager.rbc then
        Atlas.ConnectionManager.rbc(_c1_1.enabled)
      end
      if Atlas.ConnectionManager and Atlas.ConnectionManager.rbcmobs then
        Atlas.ConnectionManager.rbcmobs(_c1_1.enabled)
      end
      if Atlas.TaskManager then
        Atlas.TaskManager:Cancel("rbc", _c1_1.enabled, Atlas.TaskManager.task1, "cancelled", true)
      end
    end
  end)(rbcCfg)
  onMinimumRound = (function(_c1_1)
    return function()
      _c1_1()
      Atlas.State.Timers.rbcstart()
      return
    end
  end)(tabBtn)

  -- Section: Robo Bear Challenge
  section = Atlas.UI.AddSection("Robo Bear Challenge", tab)
  _R[8] = nil
  onAutoRBC = (function(_u1_1, _c1_2, _c1_3)
    return function(p1)
      if p1 then
        local ts = _u1_1[1][_u1_1[2]]
        if not (ts and (os.clock() - ts) <= 4) then
          local hasDrive = false
          local mats2 = Atlas.Config and Atlas.Config.rbc and Atlas.Config.rbc.materials and Atlas.Config.rbc.materials2
          if type(mats2) == "table" then
            for _, group in pairs(mats2) do
              if type(group) == "table" then
                for k2, v2 in pairs(group) do
                  if type(k2) == "string" and string.find(k2, "Drive", 1, true) and type(v2) == "table" and v2[1] then
                    hasDrive = true
                    break
                  end
                end
              end
              if hasDrive then
                break
              end
            end
          end
          if not hasDrive then
            _u1_1[1][_u1_1[2]] = os.clock()
            Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, false)
            Atlas.UI.Notify("Auto RBC", "Warning: No drives enabled\nin auto materials")
            return
          end
        else
          _u1_1[1][_u1_1[2]] = nil
        end
      end
      _c1_3()
    end
  end)(_openUpv(_uv, _R, 8), rbcUI, onMinimumRound)
  rbcUI.enabled = Atlas.UI.AddToggle("Auto RBC", section, onAutoRBC, rbcCfg, "enabled")
  rbcUI.preset = Atlas.UI.AddDropdown("Preset", section, { "Blue", "Red", "White" }, nil, nil, rbcCfg, "preset")
  rbcUI.buydrives = Atlas.UI.AddDropdown("Drives To Buy", section, { "Blue", "Red", "White", "Glitched" }, nil, nil, rbcCfg, "buydrives", { Multiple = true, Drives = true })
  rbcUI.quitround = Atlas.UI.AddToggle("Quit When Reached Round", section, tabBtn, rbcCfg, "quitround")
  rbcUI.disableround = Atlas.UI.AddToggle("Disable RBC When Reached Round", section, onMinimumRound, rbcCfg, "disableround", { Tooltip = "This is useful for when you want to do\nthe next round manually" })
  _R[1] = _toU32(_R[1] + _toU32(_R[72]))
  rbcUI.minround = Atlas.UI.AddSlider("Minimum Round", section, onMinimumRound, 4, 25, rbcCfg, "minround", { Left = true })
  rbcUI.buypass = Atlas.UI.AddToggle("Auto Buy Robo Pass", section, onMinimumRound, rbcCfg, "buypass")
  rbcUI.passcooldown = Atlas.UI.AddSlider("Purchase Cooldown (mins)", section, onMinimumRound, 0, 120, rbcCfg, "passcooldown", { Left = true })
  rbcUI.precise = Atlas.UI.AddToggle("Maintain 10x Precision", section, onMinimumRound, rbcCfg, "precise", { Remote = true })
  rbcUI.precisemin = Atlas.UI.AddSlider("Minimum Round", section, onMinimumRound, 1, 15, rbcCfg, "precisemin", { Left = true })
  rbcUI.rerollbees = Atlas.UI.AddToggle("Reroll Bees For Digital", section, nil, rbcCfg, "rerollbees")
  rbcUI.rerollbeesmax = Atlas.UI.AddSlider("Maximum Rerolls", section, nil, 0, 5, rbcCfg, "rerollbeesmax", { Left = true })
  rbcUI.goldcog = Atlas.UI.AddToggle("Kill Gold Cogmowers", section, tabBtn, rbcCfg, "goldcog")
  rbcUI.goldcogmax = Atlas.UI.AddSlider("Maximum Round", section, tabBtn, 1, 22, rbcCfg, "goldcogmax", { Left = true })
  rbcUI.materials = Atlas.UI.AddToggle("Auto Use Materials", section, nil, rbcCfg, "materials")
  rbcUI.materials2 = _R[65]("Configure Materials", "RBC Materials", section, rbcCfg, "materials2", 0 --[[vm_key_Dp]] + 236962188)
  rbcUI.beepriority = _R[65]("Configure Bee Priority", "RBC Bee Priority", section, rbcCfg, "beepriority", 0 --[[vm_key_m]] + 480050223)
  Atlas.UI.Controls.ToggleFolder(section, true)
  _closeUpv(_uv, _R, 8)

  -- Section: Toys
  section = Atlas.UI.AddSection("Toys", tab)
  rbcUI.boosters = Atlas.UI.AddToggle("Auto Boosters", section, nil, rbcCfg, "boosters")
  rbcUI.boostersrbc = Atlas.UI.AddToggle("Only Use Boosters During RBC", section, nil, rbcCfg, "boostersrbc", { Icon = "rbxassetid://10709812485" })
  rbcUI.boostersround = Atlas.UI.AddSlider("Minimum Round", section, nil, 1, 25, rbcCfg, "boostersround", { Left = true })
  rbcUI.stacker = Atlas.UI.AddToggle("Auto Sticker Stacker", section, tabBtn, rbcCfg, "stacker")
  rbcUI.stackerrbc = Atlas.UI.AddToggle("Only Use Stacker During RBC", section, tabBtn, rbcCfg, "stackerrbc", { Icon = "rbxassetid://10709812485" })
  rbcUI.stackerround = Atlas.UI.AddSlider("Minimum Round", section, tabBtn, 1, 25, rbcCfg, "stackerround", { Left = true })
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Quest Settings
  section2 = Atlas.UI.AddSection("Quest Settings", tab, v14)
  rbcUI.bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", section2, Atlas.State.Trackers.bluefields, nil, tabBtn, rbcCfg, "bestbluefield", { Field = true, Width = 250 })
  rbcUI.bestredfield = Atlas.UI.AddDropdown("Best Red Field", section2, Atlas.State.Trackers.redfields, nil, tabBtn, rbcCfg, "bestredfield", { Field = true, Width = 250 })
  rbcUI.bestwhitefield = Atlas.UI.AddDropdown("Best White Field", section2, Atlas.State.Trackers.whitefields, nil, tabBtn, rbcCfg, "bestwhitefield", { Field = true, Width = 250 })
  rbcUI.goomethod = Atlas.UI.AddDropdown("Goo Method", section2, { "Passive", "Gumdrops" }, nil, nil, rbcCfg, "goomethod")
  rbcUI.homepage = Atlas.UI.AddToggle("Auto Homepage", section2, tabBtn, rbcCfg, "homepage")
  rbcUI.homepagemin = Atlas.UI.AddSlider("Minimum Level", section2, tabBtn, 1, 10, rbcCfg, "homepagemin", { Left = true })
  rbcUI.highestcog = Atlas.UI.AddToggle("Choose Highest Cog Quest", section2, nil, rbcCfg, "highestcog")
  rbcUI.cogconvert = Atlas.UI.AddToggle("Allow Convert Quests", section2, nil, rbcCfg, "cogconvert", { Icon = "rbxassetid://10709812485" })
  rbcUI.highestcogmax = Atlas.UI.AddSlider("Maximum Round For Cog Quest", section2, nil, 1, 15, rbcCfg, "highestcogmax", { Left = true })
  rbcUI.rerollquests = Atlas.UI.AddToggle("Reroll If Hive Color Not Met", section2, nil, rbcCfg, "rerollquests")
  rbcUI.rerollquestsmin = Atlas.UI.AddSlider("Minimum Round For Reroll", section2, nil, 4, 25, rbcCfg, "rerollquestsmin", { Left = true })
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Upgrade Settings
  section2 = Atlas.UI.AddSection("Upgrade Settings", tab, v14)
  rbcUI.cogupgrades = Atlas.UI.AddToggle("Buy Cog Upgrades", section2, nil, rbcCfg, "cogupgrades")
  rbcUI.rerollupgrades = Atlas.UI.AddToggle("Reroll After Buying", section2, nil, rbcCfg, "rerollupgrades")
  rbcUI.rerollupgradesmax = Atlas.UI.AddSlider("Maximum Rerolls", section2, nil, 0, 5, rbcCfg, "rerollupgradesmax", { Left = true })
  rbcUI.upgrades = Atlas.UI.AddToggle("Buy Custom Upgrades", section2, nil, rbcCfg, "upgrades")
  _R[65]("Configure Upgrades", "RBC Upgrades", section2, rbcCfg, "upgrades2", bit32.bxor(_R[5], 316786316))
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Equipment Settings
  section2 = Atlas.UI.AddSection("Equipment Settings", tab, v14)
  rbcUI.mask = Atlas.UI.AddToggle("Auto Equip Mask", section2, tabBtn, rbcCfg, "mask")
  rbcUI.maskmin = Atlas.UI.AddSlider("Minimum Round", section2, tabBtn, 4, 25, rbcCfg, "maskmin", { Left = true })
  v20 = {
    "Diamond Mask",
    "Bubble Mask",
    "Demon Mask",
    "Fire Mask",
    "Gummy Mask",
    "Honey Mask",
  }
  v21 = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }
  rbcUI.bluemask = Atlas.UI.AddDropdown("Best Blue Mask", section2, v20, nil, tabBtn, rbcCfg, "bluemask", { Width = 250 })
  rbcUI.redmask = Atlas.UI.AddDropdown("Best Red Mask", section2, v20, nil, tabBtn, rbcCfg, "redmask", { Width = 250 })
  rbcUI.whitemask = Atlas.UI.AddDropdown("Best White Mask", section2, v20, nil, tabBtn, rbcCfg, "whitemask", { Width = 250 })
  rbcUI.tool = Atlas.UI.AddToggle("Auto Equip Tool", section2, tabBtn, rbcCfg, "tool")
  rbcUI.toolmin = Atlas.UI.AddSlider("Minimum Round", section2, tabBtn, 4, 25, rbcCfg, "toolmin", { Left = true })
  rbcUI.bluetool = Atlas.UI.AddDropdown("Best Blue Tool", section2, v21, nil, tabBtn, rbcCfg, "bluetool", { Width = 250 })
  rbcUI.redtool = Atlas.UI.AddDropdown("Best Red Tool", section2, v21, nil, tabBtn, rbcCfg, "redtool", { Width = 250 })
  rbcUI.whitetool = Atlas.UI.AddDropdown("Best White Tool", section2, v21, nil, tabBtn, rbcCfg, "whitetool", { Width = 250 })
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Amulet Settings
  section2 = Atlas.UI.AddSection("Amulet Settings", tab, v14)
  rbcUI.amulet = Atlas.UI.AddToggle("Auto Cog Amulet", section2, nil, amuletCfg, "cog")
  rbcUI.amuletold = Atlas.UI.AddToggle("Auto Keep Old", section2, nil, amuletCfg, "cogold")
  _R[65]("Configure Amulet", "Cog Amulet", section2, amuletCfg, "cog2", bit32.bxor(_R[1], 2671570329))
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
    return
  else
    return
  end
end
