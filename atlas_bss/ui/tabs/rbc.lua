-- ============================================================================
-- Atlas BSS :: ui/tabs/rbc.lua
-- UI Tab 8: RBC — Atlas Glass UI v4 (Sub-Tabs: Core & Toys, Quests & Upgrades, Equipment & Amulet)
-- ============================================================================

return function(Atlas)
  local rbcUI = {}
  Atlas.UI.Elements.rbc = rbcUI

  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("RBC", 8, Icons.Ids.rbc, true)
  local coreCol1, coreCol2 = tabRec.AddSubTab("Core & Toys", "rbc", true)
  local quCol1, quCol2 = tabRec.AddSubTab("Quests & Upgrades", "sparkles", false)
  local eqCol1, eqCol2 = tabRec.AddSubTab("Equipment & Amulet", "shield", false)

  local amuletCfg = Atlas.Config.amulet
  local rbcCfg = Atlas.Config.rbc

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function syncRbcState()
    if Atlas.ConnectionManager and Atlas.ConnectionManager.rbc then
      Atlas.ConnectionManager.rbc(rbcCfg.enabled)
    end
    if Atlas.ConnectionManager and Atlas.ConnectionManager.rbcmobs then
      Atlas.ConnectionManager.rbcmobs(rbcCfg.enabled)
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("rbc", rbcCfg.enabled, Atlas.TaskManager.task1, "cancelled", true)
    end
  end

  local function syncRbcAndTimers()
    syncRbcState()
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.rbcstart then
      Atlas.State.Timers.rbcstart()
    end
  end

  -- === Sub-Tab 1 (Core & Toys, Col 1): Robo Bear Challenge ===
  local rbcSec = Atlas.UI.AddSection("Robo Bear Challenge", coreCol1, nil, { Icon = "rbc" })
  local driveWarnTs = nil

  rbcUI.enabled = Atlas.UI.AddToggle("Auto RBC", rbcSec, function(enabled)
    if enabled then
      if not (driveWarnTs and (os.clock() - driveWarnTs) <= 4) then
        local hasDrive = false
        local mats2 = rbcCfg.materials and rbcCfg.materials2
        if type(mats2) == "table" then
          for _, group in pairs(mats2) do
            if type(group) == "table" then
              for matName, matEntry in pairs(group) do
                if type(matName) == "string" and string.find(matName, "Drive", 1, true) and type(matEntry) == "table" and matEntry[1] then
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
          driveWarnTs = os.clock()
          Atlas.UI.Controls.ToggleSwitch(rbcUI.enabled, false)
          Atlas.UI.Notify("Auto RBC", "Warning: No drives enabled\nin auto materials")
          return
        end
      else
        driveWarnTs = nil
      end
    end
    syncRbcAndTimers()
  end, rbcCfg, "enabled")

  rbcUI.preset = Atlas.UI.AddDropdown("Preset", rbcSec, { "Blue", "Red", "White" }, nil, nil, rbcCfg, "preset")
  rbcUI.buydrives = Atlas.UI.AddDropdown("Drives To Buy", rbcSec, { "Blue", "Red", "White", "Glitched" }, nil, nil, rbcCfg, "buydrives", { Multiple = true, Drives = true })
  rbcUI.quitround = Atlas.UI.AddToggle("Quit When Reached Round", rbcSec, syncRbcState, rbcCfg, "quitround")
  rbcUI.disableround = Atlas.UI.AddToggle("Disable RBC At Round", rbcSec, syncRbcAndTimers, rbcCfg, "disableround", { Tooltip = "This is useful for when you want to do\nthe next round manually" })
  rbcUI.minround = Atlas.UI.AddSlider("Stop / Quit Min Round", rbcSec, syncRbcAndTimers, 4, 25, rbcCfg, "minround", { Left = true })
  rbcUI.buypass = Atlas.UI.AddToggle("Auto Buy Robo Pass", rbcSec, syncRbcAndTimers, rbcCfg, "buypass")
  rbcUI.passcooldown = Atlas.UI.AddSlider("Purchase Cooldown (mins)", rbcSec, syncRbcAndTimers, 0, 120, rbcCfg, "passcooldown", { Left = true })
  rbcUI.precise = Atlas.UI.AddToggle("Maintain 10x Precision", rbcSec, syncRbcAndTimers, rbcCfg, "precise", { Remote = true })
  rbcUI.precisemin = Atlas.UI.AddSlider("Precision Min Round", rbcSec, syncRbcAndTimers, 1, 15, rbcCfg, "precisemin", { Left = true })
  rbcUI.rerollbees = Atlas.UI.AddToggle("Reroll Bees For Digital", rbcSec, nil, rbcCfg, "rerollbees")
  rbcUI.rerollbeesmax = Atlas.UI.AddSlider("Bee Rerolls Max", rbcSec, nil, 0, 5, rbcCfg, "rerollbeesmax", { Left = true })
  rbcUI.goldcog = Atlas.UI.AddToggle("Kill Gold Cogmowers", rbcSec, syncRbcState, rbcCfg, "goldcog")
  rbcUI.goldcogmax = Atlas.UI.AddSlider("Gold Cogmower Max Round", rbcSec, syncRbcState, 1, 22, rbcCfg, "goldcogmax", { Left = true })
  rbcUI.materials = Atlas.UI.AddToggle("Auto Use Materials", rbcSec, nil, rbcCfg, "materials")
  rbcUI.materials2 = openModalButton("Configure Materials", "RBC Materials", rbcSec, rbcCfg, "materials2")
  rbcUI.beepriority = openModalButton("Configure Bee Priority", "RBC Bee Priority", rbcSec, rbcCfg, "beepriority")
  Atlas.UI.Controls.ToggleFolder(rbcSec, true)

  -- === Sub-Tab 1 (Core & Toys, Col 2): Toys ===
  local toysSec = Atlas.UI.AddSection("Toys", coreCol1, coreCol2, { Icon = "toys" })
  local function syncRbcBoosters()
    syncRbcState()
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.boosters then
      Atlas.State.Timers.boosters()
    end
  end
  local function syncRbcStacker()
    syncRbcState()
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.stacker then
      Atlas.State.Timers.stacker()
    end
  end
  rbcUI.boosters = Atlas.UI.AddToggle("Auto Boosters", toysSec, syncRbcBoosters, rbcCfg, "boosters")
  rbcUI.boostersrbc = Atlas.UI.AddToggle("Boosters Only In RBC", toysSec, syncRbcBoosters, rbcCfg, "boostersrbc", { Icon = Icons.Ids.subitem })
  rbcUI.boostersround = Atlas.UI.AddSlider("Boosters Min Round", toysSec, syncRbcBoosters, 1, 25, rbcCfg, "boostersround", { Left = true })
  rbcUI.stacker = Atlas.UI.AddToggle("Auto Sticker Stacker", toysSec, syncRbcStacker, rbcCfg, "stacker")
  rbcUI.stackerrbc = Atlas.UI.AddToggle("Stacker Only In RBC", toysSec, syncRbcStacker, rbcCfg, "stackerrbc", { Icon = Icons.Ids.subitem })
  rbcUI.stackerround = Atlas.UI.AddSlider("Stacker Min Round", toysSec, syncRbcStacker, 1, 25, rbcCfg, "stackerround", { Left = true })

  -- === Sub-Tab 3 (Equipment & Amulet, Col 2): Amulet Settings ===
  local amuletSec = Atlas.UI.AddSection("Amulet Settings", eqCol1, eqCol2, { Icon = "award" })
  rbcUI.amulet = Atlas.UI.AddToggle("Auto Cog Amulet", amuletSec, nil, amuletCfg, "cog")
  rbcUI.amuletold = Atlas.UI.AddToggle("Auto Keep Old", amuletSec, nil, amuletCfg, "cogold")
  openModalButton("Configure Amulet", "Cog Amulet", amuletSec, amuletCfg, "cog2")

  -- === Sub-Tab 2 (Quests & Upgrades, Col 1): Quest Settings ===
  local questSec = Atlas.UI.AddSection("Quest Settings", quCol1, nil, { Icon = "quests" })
  rbcUI.bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", questSec, Atlas.State.Trackers.bluefields, nil, syncRbcState, rbcCfg, "bestbluefield", { Field = true, FieldColor = "blue" })
  rbcUI.bestredfield = Atlas.UI.AddDropdown("Best Red Field", questSec, Atlas.State.Trackers.redfields, nil, syncRbcState, rbcCfg, "bestredfield", { Field = true, FieldColor = "red" })
  rbcUI.bestwhitefield = Atlas.UI.AddDropdown("Best White Field", questSec, Atlas.State.Trackers.whitefields, nil, syncRbcState, rbcCfg, "bestwhitefield", { Field = true, FieldColor = "white" })
  rbcUI.goomethod = Atlas.UI.AddDropdown("Goo Method", questSec, { "Passive", "Gumdrops" }, nil, nil, rbcCfg, "goomethod")
  rbcUI.homepage = Atlas.UI.AddToggle("Auto Homepage", questSec, syncRbcState, rbcCfg, "homepage")
  rbcUI.homepagemin = Atlas.UI.AddSlider("Homepage Min Level", questSec, syncRbcState, 1, 10, rbcCfg, "homepagemin", { Left = true })
  rbcUI.highestcog = Atlas.UI.AddToggle("Choose Highest Cog Quest", questSec, nil, rbcCfg, "highestcog")
  rbcUI.cogconvert = Atlas.UI.AddToggle("Allow Convert Quests", questSec, nil, rbcCfg, "cogconvert", { Icon = Icons.Ids.subitem })
  rbcUI.highestcogmax = Atlas.UI.AddSlider("Max Round For Cog Quest", questSec, nil, 1, 15, rbcCfg, "highestcogmax", { Left = true })
  rbcUI.rerollquests = Atlas.UI.AddToggle("Reroll If Hive Color Not Met", questSec, nil, rbcCfg, "rerollquests")
  rbcUI.rerollquestsmin = Atlas.UI.AddSlider("Min Round For Reroll", questSec, nil, 4, 25, rbcCfg, "rerollquestsmin", { Left = true })
  -- === Sub-Tab 2 (Quests & Upgrades, Col 2): Upgrade Settings ===
  local upgradeSec = Atlas.UI.AddSection("Upgrade Settings", quCol1, quCol2, { Icon = "sparkles" })
  rbcUI.cogupgrades = Atlas.UI.AddToggle("Buy Cog Upgrades", upgradeSec, nil, rbcCfg, "cogupgrades")
  rbcUI.rerollupgrades = Atlas.UI.AddToggle("Reroll After Buying", upgradeSec, nil, rbcCfg, "rerollupgrades")
  rbcUI.rerollupgradesmax = Atlas.UI.AddSlider("Upgrade Rerolls Max", upgradeSec, nil, 0, 5, rbcCfg, "rerollupgradesmax", { Left = true })
  rbcUI.upgrades = Atlas.UI.AddToggle("Buy Custom Upgrades", upgradeSec, nil, rbcCfg, "upgrades")
  openModalButton("Configure Upgrades", "RBC Upgrades", upgradeSec, rbcCfg, "upgrades2")

  -- === Sub-Tab 3 (Equipment & Amulet, Col 1): Equipment Settings ===
  local equipSec = Atlas.UI.AddSection("Equipment Settings", eqCol1, nil, { Icon = "shield" })
  local RBC_MASKS = {
    "Diamond Mask",
    "Bubble Mask",
    "Demon Mask",
    "Fire Mask",
    "Gummy Mask",
    "Honey Mask",
  }
  local RBC_TOOLS = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }

  rbcUI.mask = Atlas.UI.AddToggle("Auto Equip Mask", equipSec, syncRbcState, rbcCfg, "mask")
  rbcUI.maskmin = Atlas.UI.AddSlider("Mask Equip Min Round", equipSec, syncRbcState, 4, 25, rbcCfg, "maskmin", { Left = true })
  rbcUI.bluemask = Atlas.UI.AddDropdown("Best Blue Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "bluemask")
  rbcUI.redmask = Atlas.UI.AddDropdown("Best Red Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "redmask")
  rbcUI.whitemask = Atlas.UI.AddDropdown("Best White Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "whitemask")
  rbcUI.tool = Atlas.UI.AddToggle("Auto Equip Tool", equipSec, syncRbcState, rbcCfg, "tool")
  rbcUI.toolmin = Atlas.UI.AddSlider("Tool Equip Min Round", equipSec, syncRbcState, 4, 25, rbcCfg, "toolmin", { Left = true })
  rbcUI.bluetool = Atlas.UI.AddDropdown("Best Blue Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "bluetool")
  rbcUI.redtool = Atlas.UI.AddDropdown("Best Red Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "redtool")
  rbcUI.whitetool = Atlas.UI.AddDropdown("Best White Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "whitetool")
end
