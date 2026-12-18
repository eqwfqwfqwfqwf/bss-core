-- ============================================================================
-- Atlas BSS :: ui/tabs/rbc.lua
-- Hub 3 (Fight) -> Sub-View: RBC — Unified Robo Bear Challenge Bento Deck
-- ============================================================================

return function(Atlas)
  local rbcUI = {}
  Atlas.UI.Elements.rbc = rbcUI

  local Icons = Atlas.UI.Icons
  local col1, _, col2 = Atlas.UI.AddTab("RBC", 8, Icons.Ids.rbc, true, false)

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

  -- === Col 1: Core RBC, Toys & Cog Amulet ===
  local rbcSec = Atlas.UI.AddSection("Robo Bear Challenge", col1, nil, { Icon = "rbc", ToggleGrid = true })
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
            if hasDrive then break end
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
  end, rbcCfg, "enabled", { FullWidth = true })

  rbcUI.preset = Atlas.UI.AddDropdown("Preset", rbcSec, { "Blue", "Red", "White" }, nil, nil, rbcCfg, "preset")
  rbcUI.buydrives = Atlas.UI.AddDropdown("Buy Drives", rbcSec, { "Blue", "Red", "White", "Glitched" }, nil, nil, rbcCfg, "buydrives", { Multiple = true, Drives = true })
  rbcUI.quitround = Atlas.UI.AddToggle("Quit At Round", rbcSec, syncRbcState, rbcCfg, "quitround")
  rbcUI.disableround = Atlas.UI.AddToggle("Disable At Round", rbcSec, syncRbcAndTimers, rbcCfg, "disableround")
  rbcUI.minround = Atlas.UI.AddSlider("Stop/Quit Round", rbcSec, syncRbcAndTimers, 4, 25, rbcCfg, "minround", { Left = true })
  rbcUI.buypass = Atlas.UI.AddToggle("Buy Robo Pass", rbcSec, syncRbcAndTimers, rbcCfg, "buypass")
  rbcUI.precise = Atlas.UI.AddToggle("10x Precision", rbcSec, syncRbcAndTimers, rbcCfg, "precise")
  rbcUI.passcooldown = Atlas.UI.AddSlider("Pass CD (mins)", rbcSec, syncRbcAndTimers, 0, 120, rbcCfg, "passcooldown", { Left = true })
  rbcUI.precisemin = Atlas.UI.AddSlider("Precision Min Rnd", rbcSec, syncRbcAndTimers, 1, 15, rbcCfg, "precisemin", { Left = true })
  rbcUI.rerollbees = Atlas.UI.AddToggle("Reroll Digital", rbcSec, nil, rbcCfg, "rerollbees")
  rbcUI.goldcog = Atlas.UI.AddToggle("Gold Cogmowers", rbcSec, syncRbcState, rbcCfg, "goldcog")
  rbcUI.rerollbeesmax = Atlas.UI.AddSlider("Bee Rerolls Max", rbcSec, nil, 0, 5, rbcCfg, "rerollbeesmax", { Left = true })
  rbcUI.goldcogmax = Atlas.UI.AddSlider("Gold Cog Max Rnd", rbcSec, syncRbcState, 1, 22, rbcCfg, "goldcogmax", { Left = true })
  rbcUI.materials = Atlas.UI.AddToggle("Auto Materials", rbcSec, nil, rbcCfg, "materials", { FullWidth = true })
  rbcUI.materials2 = openModalButton("Configure Materials", "RBC Materials", rbcSec, rbcCfg, "materials2")
  rbcUI.beepriority = openModalButton("Configure Bee Priority", "RBC Bee Priority", rbcSec, rbcCfg, "beepriority")

  local toysSec = Atlas.UI.AddSection("RBC Toys & Amulet", col1, nil, { Icon = "toys", ToggleGrid = true })
  local function syncRbcBoosters()
    syncRbcState()
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.boosters then Atlas.State.Timers.boosters() end
  end
  local function syncRbcStacker()
    syncRbcState()
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.stacker then Atlas.State.Timers.stacker() end
  end
  rbcUI.boosters = Atlas.UI.AddToggle("Auto Boosters", toysSec, syncRbcBoosters, rbcCfg, "boosters")
  rbcUI.boostersrbc = Atlas.UI.AddToggle("Boosters RBC Only", toysSec, syncRbcBoosters, rbcCfg, "boostersrbc")
  rbcUI.boostersround = Atlas.UI.AddSlider("Boosters Min Rnd", toysSec, syncRbcBoosters, 1, 25, rbcCfg, "boostersround", { Left = true })
  rbcUI.stacker = Atlas.UI.AddToggle("Sticker Stacker", toysSec, syncRbcStacker, rbcCfg, "stacker")
  rbcUI.stackerrbc = Atlas.UI.AddToggle("Stacker RBC Only", toysSec, syncRbcStacker, rbcCfg, "stackerrbc")
  rbcUI.stackerround = Atlas.UI.AddSlider("Stacker Min Rnd", toysSec, syncRbcStacker, 1, 25, rbcCfg, "stackerround", { Left = true })
  rbcUI.amulet = Atlas.UI.AddToggle("Auto Cog Amulet", toysSec, nil, amuletCfg, "cog")
  rbcUI.amuletold = Atlas.UI.AddToggle("Keep Old Amulet", toysSec, nil, amuletCfg, "cogold")
  openModalButton("Configure Amulet", "Cog Amulet", toysSec, amuletCfg, "cog2")

  -- === Col 2: Quests, Upgrades & Equipment ===
  local questSec = Atlas.UI.AddSection("RBC Quests & Upgrades", col1, col2, { Icon = "quests", ToggleGrid = true })
  rbcUI.bestbluefield = Atlas.UI.AddDropdown("Best Blue Field", questSec, Atlas.State.Trackers.bluefields, nil, syncRbcState, rbcCfg, "bestbluefield", { Field = true, FieldColor = "blue" })
  rbcUI.bestredfield = Atlas.UI.AddDropdown("Best Red Field", questSec, Atlas.State.Trackers.redfields, nil, syncRbcState, rbcCfg, "bestredfield", { Field = true, FieldColor = "red" })
  rbcUI.bestwhitefield = Atlas.UI.AddDropdown("Best White Field", questSec, Atlas.State.Trackers.whitefields, nil, syncRbcState, rbcCfg, "bestwhitefield", { Field = true, FieldColor = "white" })
  rbcUI.goomethod = Atlas.UI.AddDropdown("Goo Method", questSec, { "Passive", "Gumdrops" }, nil, nil, rbcCfg, "goomethod")
  rbcUI.homepage = Atlas.UI.AddToggle("Auto Homepage", questSec, syncRbcState, rbcCfg, "homepage")
  rbcUI.highestcog = Atlas.UI.AddToggle("Highest Cog Quest", questSec, nil, rbcCfg, "highestcog")
  rbcUI.cogconvert = Atlas.UI.AddToggle("Allow Convert Q", questSec, nil, rbcCfg, "cogconvert")
  rbcUI.rerollquests = Atlas.UI.AddToggle("Reroll Wrong Color", questSec, nil, rbcCfg, "rerollquests")
  rbcUI.homepagemin = Atlas.UI.AddSlider("Homepage Min Lv", questSec, syncRbcState, 1, 10, rbcCfg, "homepagemin", { Left = true })
  rbcUI.highestcogmax = Atlas.UI.AddSlider("Max Cog Q Rnd", questSec, nil, 1, 15, rbcCfg, "highestcogmax", { Left = true })
  rbcUI.rerollquestsmin = Atlas.UI.AddSlider("Min Rnd Reroll", questSec, nil, 4, 25, rbcCfg, "rerollquestsmin", { Left = true })
  rbcUI.cogupgrades = Atlas.UI.AddToggle("Cog Upgrades", questSec, nil, rbcCfg, "cogupgrades")
  rbcUI.rerollupgrades = Atlas.UI.AddToggle("Reroll After Buy", questSec, nil, rbcCfg, "rerollupgrades")
  rbcUI.upgrades = Atlas.UI.AddToggle("Custom Upgrades", questSec, nil, rbcCfg, "upgrades", { FullWidth = true })
  rbcUI.rerollupgradesmax = Atlas.UI.AddSlider("Upgrade Rerolls", questSec, nil, 0, 5, rbcCfg, "rerollupgradesmax", { Left = true })
  openModalButton("Configure Upgrades", "RBC Upgrades", questSec, rbcCfg, "upgrades2")

  local equipSec = Atlas.UI.AddSection("RBC Equipment", col1, col2, { Icon = "shield", ToggleGrid = true })
  local RBC_MASKS = { "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" }
  local RBC_TOOLS = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }

  rbcUI.mask = Atlas.UI.AddToggle("Auto Mask", equipSec, syncRbcState, rbcCfg, "mask")
  rbcUI.tool = Atlas.UI.AddToggle("Auto Tool", equipSec, syncRbcState, rbcCfg, "tool")
  rbcUI.maskmin = Atlas.UI.AddSlider("Mask Min Round", equipSec, syncRbcState, 4, 25, rbcCfg, "maskmin", { Left = true })
  rbcUI.bluemask = Atlas.UI.AddDropdown("Blue Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "bluemask")
  rbcUI.redmask = Atlas.UI.AddDropdown("Red Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "redmask")
  rbcUI.whitemask = Atlas.UI.AddDropdown("White Mask", equipSec, RBC_MASKS, nil, syncRbcState, rbcCfg, "whitemask")
  rbcUI.toolmin = Atlas.UI.AddSlider("Tool Min Round", equipSec, syncRbcState, 4, 25, rbcCfg, "toolmin", { Left = true })
  rbcUI.bluetool = Atlas.UI.AddDropdown("Blue Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "bluetool")
  rbcUI.redtool = Atlas.UI.AddDropdown("Red Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "redtool")
  rbcUI.whitetool = Atlas.UI.AddDropdown("White Tool", equipSec, RBC_TOOLS, nil, syncRbcState, rbcCfg, "whitetool")
end
