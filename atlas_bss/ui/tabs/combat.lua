-- ============================================================================
-- Atlas BSS :: ui/tabs/combat.lua
-- UI Tab 4: Combat — Atlas Glass UI v4 (Sub-Tabs: Timers & Core, Bosses & Mobs, Vicious & Windy, Arenas)
-- ============================================================================

return function(Atlas)
  local combatUI = {}
  Atlas.UI.Elements.combat = combatUI

  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local C = Atlas.UI.Components
  local _, tabRec = Atlas.UI.AddTab("Combat", 4, Icons.Ids.combat, true)
  local coreCol1, coreCol2 = tabRec.AddSubTab("Timers & Core", "clock", true)
  local bossCol1, bossCol2 = tabRec.AddSubTab("Bosses & Mobs", "skull", false)
  local vwCol1, vwCol2 = tabRec.AddSubTab("Vicious & Windy", "wind", false)
  local arenaCol1, arenaCol2 = tabRec.AddSubTab("Arenas", "shield", false)
  local isDesktop = (Atlas._R and Atlas._R[82] == true)

  local combatCfg = Atlas.Config.combat
  local amuletCfg = Atlas.Config.amulet

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function callTimer(name, ...)
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers[name]
    if type(fn) == "function" then
      return fn(...)
    end
  end

  local COMBAT_WHITELIST = {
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

  local STARSAW_WHITELIST = {
    "Ant Challenge",
    "Coconut Crab",
    "Commando Chick",
    "Mondo Chick",
    "Robo Party",
    "Snowbear",
    "Stick Bug",
    "Stump Snail",
  }

  -- === Sub-Tab 1 (Timers & Core, Col 1): Combat ===
  local combatSec = Atlas.UI.AddSection("Combat", coreCol1, nil, { Icon = "combat" })
  combatUI.demonmask = Atlas.UI.AddToggle("Auto Demon Mask", combatSec, function()
    callTimer("mask")
  end, combatCfg, "demonmask", { Tween = true, Tooltip = "Default mask is located in\nconvert settings" })
  combatUI.dmwhitelist = Atlas.UI.AddDropdown("Demon Mask Whitelist", combatSec, COMBAT_WHITELIST, nil, nil, combatCfg, "dmwhitelist", { Multiple = true })
  combatUI.stingers = Atlas.UI.AddToggle("Auto Stingers", combatSec, nil, combatCfg, "stingers")
  combatUI.stingers2 = Atlas.UI.AddDropdown("Stingers Whitelist", combatSec, COMBAT_WHITELIST, nil, nil, combatCfg, "stingers2", { Multiple = true })
  combatUI.starsaw = Atlas.UI.AddToggle("Auto Star Saw", combatSec, nil, combatCfg, "starsaw")
  combatUI.starsaw2 = Atlas.UI.AddDropdown("Star Saw Whitelist", combatSec, STARSAW_WHITELIST, nil, nil, combatCfg, "starsaw2", { Multiple = true })
  Atlas.UI.Controls.ToggleFolder(combatSec, true)

  -- === Sub-Tab 1 (Timers & Core, Col 2): Boss Timers (Liquid Glass Status Rows) ===
  local timersSec = Atlas.UI.AddSection("Boss Timers", coreCol1, coreCol2, { Icon = "clock" })
  local function createBossTimerRow(order, bossName, iconKey, iconTint)
    local row = Instance.new("Frame")
    row.Name = "BossTimer_" .. (bossName:gsub("%s+", ""))
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 36)
    T.ApplyCardStyle(row, {
      Bg = T.BgSubCard,
      Border = T.Border,
      Radius = 8,
      Gradient = true,
    })
    row.Parent = timersSec.Box

    local icoPill = Instance.new("Frame")
    icoPill.Name = "IconPill"
    icoPill.BackgroundColor3 = T.BgSurface
    icoPill.BorderSizePixel = 0
    icoPill.AnchorPoint = Vector2.new(0, 0.5)
    icoPill.Position = UDim2.new(0, 8, 0.5, 0)
    icoPill.Size = UDim2.fromOffset(22, 22)
    T.ApplyCorner(icoPill, 6)
    T.BindRole(icoPill, "BackgroundColor3", "BgSurface")
    icoPill.Parent = row

    local bossIco = Icons.Create(icoPill, iconKey or "skull", 13, iconTint or T.Accent, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
    })
    if (not iconTint or iconTint == T.Accent) and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { bossIco, T.Accent, prop = "ImageColor3" })
    end

    local pillW = isDesktop and 86 or 72
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "BossName"
    nameLbl.BackgroundTransparency = 1
    T.ApplyFont(nameLbl, "Medium")
    nameLbl.Text = bossName
    nameLbl.TextColor3 = T.TextPrimary
    nameLbl.TextSize = 13
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Position = UDim2.fromOffset(36, 0)
    nameLbl.Size = UDim2.new(1, -(pillW + 48), 1, 0)
    nameLbl.Parent = row

    local pill = C.CreateBadge(row, { Text = "--", Variant = "neutral", Width = pillW, FontRole = "Mono" })
    pill.Name = "TimerBadge"
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -8, 0.5, 0)
    local pillStroke = T.FindChild and T.FindChild(pill, nil, "UIStroke") or nil

    return {
      row = row,
      pill = pill,
      stroke = pillStroke,
      setCooldown = function(remText)
        if remText then
          pcall(function() pill:SetAttribute("CustomColor", nil) end)
          if pillStroke then pcall(function() pillStroke:SetAttribute("CustomColor", nil) end) end
          pill.Text = tostring(remText)
          pill.BackgroundColor3 = T.BgSurface
          pill.TextColor3 = T.TextSecondary
          if pillStroke then pillStroke.Color = T.Border end
        else
          pcall(function() pill:SetAttribute("CustomColor", true) end)
          if pillStroke then pcall(function() pillStroke:SetAttribute("CustomColor", true) end) end
          pill.Text = "READY"
          pill.BackgroundColor3 = T.SuccessSoft
          pill.TextColor3 = T.Success
          if pillStroke then pillStroke.Color = T.Success end
        end
      end,
    }
  end

  local rowCommando = createBossTimerRow(1, "Commando Chick", "target", T.Warning)
  local rowCrab     = createBossTimerRow(2, "Coconut Crab",   "skull",  T.Danger)
  local rowTunnel   = createBossTimerRow(3, "Tunnel Bear",    "shield", T.Accent)
  local rowKing     = createBossTimerRow(4, "King Beetle",    "crown",  T.Cyan)
  local rowSnail    = createBossTimerRow(5, "Stump Snail",    "clock",  T.Success)
  combatUI.boss_timers = {
    commando = rowCommando.pill,
    crab = rowCrab.pill,
    tunnel = rowTunnel.pill,
    king = rowKing.pill,
    snail = rowSnail.pill,
  }

  local function formatDurationLabel(rem)
    if rem >= 3600 then
      return string.format("%02i:%02i:%02i", math.floor(rem / 3600), math.floor(rem / 60 % 60), math.floor(rem % 60))
    elseif rem > 60 then
      return string.format("%02i:%02i", math.floor(rem / 60), math.floor(rem % 60))
    else
      return tostring(math.floor(rem)) .. "s"
    end
  end

  local function formatBossCooldown(spawnerName, nowTs)
    local rem = nil
    if Atlas.Features and type(Atlas.Features.GetBossCooldownRemaining) == "function" then
      local okRem, r = pcall(Atlas.Features.GetBossCooldownRemaining, spawnerName)
      if okRem and type(r) == "number" and r > 0 then
        rem = r
      end
    end
    if not rem then
      local bmu = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.bossMissingUntil
      local missUntil = type(bmu) == "table" and bmu[spawnerName] or nil
      if type(missUntil) == "number" and os.clock() < missUntil then
        return "~" .. formatDurationLabel(math.max(1, missUntil - os.clock()))
      end
    end
    if not rem then
      local gm = Atlas.GameModules
      if not (gm and gm.ClientMonsterTools and gm.ClientStatCache) then
        return nil
      end
      local ok1, cd = pcall(Atlas.ClientStatCache, gm.ClientMonsterTools.GetSpawnerCooldown, spawnerName)
      if not ok1 or type(cd) ~= "number" then
        return nil
      end
      local ok2, lastTime = pcall(Atlas.ClientStatCache, gm.ClientStatCache.Get, gm.ClientStatCache, { "MonsterTimes", spawnerName })
      if not (ok2 and type(lastTime) == "number") then
        ok2, lastTime = pcall(Atlas.ClientStatCache, gm.ClientStatCache.Get, nil, { "MonsterTimes", spawnerName })
      end
      if not ok2 or type(lastTime) ~= "number" then
        return nil
      end
      local elapsed = nowTs - lastTime
      if elapsed <= cd then
        rem = math.max(0, cd - elapsed)
      end
    end
    if rem and rem > 0 then
      return formatDurationLabel(rem)
    end
    return nil
  end

  Atlas.Features.FormatBossCooldownLabel = formatBossCooldown

  Atlas.ThreadManager:Add("mobtimers", function()
    local startedAt = os.clock()
    local lastAutoRefresh = startedAt
    while Atlas.State and Atlas.State.SyncCounter ~= nil do
      local nowClk = os.clock()
      if (nowClk - lastAutoRefresh) >= 60 and Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" then
        lastAutoRefresh = nowClk
        pcall(Atlas.Features.RefreshClientStatCache, 60)
      end
      local now = (Atlas.Features and type(Atlas.Features.GetServerTimeNow) == "function" and Atlas.Features.GetServerTimeNow()) or os.time()
      rowCommando.setCooldown(formatBossCooldown("Commando Chick", now))
      rowCrab.setCooldown(formatBossCooldown("CoconutCrab", now))
      rowTunnel.setCooldown(formatBossCooldown("TunnelBear", now))
      rowKing.setCooldown(formatBossCooldown("King Beetle Cave", now))
      rowSnail.setCooldown(formatBossCooldown("StumpSnail", now))
      task.wait(5)
    end
  end)

  -- === Sub-Tab 2 (Bosses & Mobs, Col 1): Bosses ===
  local bossesSec = Atlas.UI.AddSection("Bosses", bossCol1, nil, { Icon = "skull" })
  local function onBossBabyLoveChanged()
    callTimer("tunnelbear")
    callTimer("kingbeetle")
  end

  combatUI.babylove = Atlas.UI.AddToggle("Wait For Baby Love", bossesSec, onBossBabyLoveChanged, combatCfg, "babylove")
  combatUI.babylovefarm = Atlas.UI.AddToggle("Farm Baby Love", bossesSec, onBossBabyLoveChanged, combatCfg, "babylovefarm", { Icon = Icons.Ids.subitem })
  combatUI.tunnelbear = Atlas.UI.AddToggle("Auto Kill Tunnel Bear", bossesSec, function()
    callTimer("tunnelbear")
  end, combatCfg, "tunnelbear")
  combatUI.kingbeetle = Atlas.UI.AddToggle("Auto Kill King Beetle", bossesSec, function()
    callTimer("kingbeetle")
  end, combatCfg, "kingbeetle")
  combatUI.kbamulet = Atlas.UI.AddToggle("Auto King Beetle Amulet", bossesSec, nil, amuletCfg, "kb")
  combatUI.kbamuletold = Atlas.UI.AddToggle("Auto Keep Old", bossesSec, nil, amuletCfg, "kbold")
  openModalButton("Configure Amulet", "King Beetle Amulet", bossesSec, amuletCfg, "kb2")

  -- === Sub-Tab 2 (Bosses & Mobs, Col 2): Monsters ===
  local monstersSec = Atlas.UI.AddSection("Monsters", bossCol1, bossCol2, { Icon = "combat" })
  combatUI.avoidmobs = Atlas.UI.AddToggle("Auto Avoid Mobs", monstersSec, nil, combatCfg, "avoidmobs")
  combatUI.aphid = Atlas.UI.AddToggle("Auto Kill Aphid", monstersSec, nil, combatCfg, "aphid")

  local REGULAR_MOBS = {
    { "Auto Kill Ladybug", "ladybug" },
    { "Auto Kill Rhino Beetle", "beetle" },
    { "Auto Kill Spider", "spider" },
    { "Auto Kill Mantis", "mantis" },
    { "Auto Kill Scorpion", "scorpion" },
    { "Auto Kill Werewolf", "werewolf" },
  }
  for _, entry in ipairs(REGULAR_MOBS) do
    local label, key = entry[1], entry[2]
    combatUI[key] = Atlas.UI.AddToggle(label, monstersSec, function(enabled)
      callTimer("mobs", key, enabled)
    end, combatCfg, key)
  end

  -- === Sub-Tab 3 (Vicious & Windy, Col 1): Vicious Bee ===
  local viciousSec = Atlas.UI.AddSection("Vicious Bee", vwCol1, nil, { Icon = "target" })
  local function onViciousChanged()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.viciousold = nil
      if Atlas.State.Trackers.viciousIgnored then
        table.clear(Atlas.State.Trackers.viciousIgnored)
      end
    end
    if Atlas.Features and Atlas.Features.ViciousUtils and Atlas.Features.ViciousUtils.SyncTask then
      Atlas.Features.ViciousUtils.SyncTask(true)
      return
    end
    local active = nil
    if combatCfg.vicious then
      local tr = Atlas.State and Atlas.State.Trackers
      if tr and (next(tr.vicious or {}) or next(tr.viciousgifted or {}) or next(tr.viciousSpikes or {})) then
        active = true
      end
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("vicious", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end

  combatUI.vicious = Atlas.UI.AddToggle("Auto Kill Vicious Bee", viciousSec, onViciousChanged, combatCfg, "vicious")
  combatUI.viciousdaily = Atlas.UI.AddToggle("Daily Reward Only", viciousSec, onViciousChanged, combatCfg, "viciousdaily", { Icon = Icons.Ids.subitem })
  combatUI.viciousgifted = Atlas.UI.AddToggle("Gifted Vicious Only", viciousSec, onViciousChanged, combatCfg, "viciousgifted", { Icon = Icons.Ids.subitem })
  combatUI.viciousignore = Atlas.UI.AddToggle("Ignore Daily If Gifted", viciousSec, onViciousChanged, combatCfg, "viciousignore", { Icon = Icons.Ids.subitem })
  combatUI.viciousmin = Atlas.UI.AddSlider("Min Level", viciousSec, onViciousChanged, 1, 12, combatCfg, "viciousmin", { Left = true })
  combatUI.viciousmax = Atlas.UI.AddSlider("Max Level", viciousSec, onViciousChanged, 1, 12, combatCfg, "viciousmax", { Left = true })

  -- === Sub-Tab 4 (Arenas, Col 1): Coconut Crab ===
  local crabSec = Atlas.UI.AddSection("Coconut Crab", arenaCol1, nil, { Icon = "skull" })
  combatUI.crab = Atlas.UI.AddToggle("Auto Kill Coconut Crab", crabSec, function()
    callTimer("crab")
  end, combatCfg, "crab")
  combatUI.crabmethod = Atlas.UI.AddDropdown("Kill Method", crabSec, { "Walk", "Tween" }, nil, nil, combatCfg, "crabmethod")
  combatUI.craboil = Atlas.UI.AddToggle("Auto Oil", crabSec, nil, combatCfg, "craboil")

  -- === Sub-Tab 4 (Arenas, Col 2): Mondo Chick ===
  local mondoSec = Atlas.UI.AddSection("Mondo Chick", arenaCol1, arenaCol2, { Icon = "crown" })
  local function onMondoChanged()
    callTimer("mondo")
  end

  combatUI.mondo = Atlas.UI.AddToggle("Auto Kill Mondo Chick", mondoSec, onMondoChanged, combatCfg, "mondo")
  combatUI.lootmondo = Atlas.UI.AddToggle("Collect Mondo Chick Loot", mondoSec, nil, combatCfg, "lootmondo")
  combatUI.mondotime = Atlas.UI.AddSlider("Mondo Kill Time (min)", mondoSec, onMondoChanged, 1, 15, combatCfg, "mondotime", { Left = true })
  combatUI.mondoprep = Atlas.UI.AddToggle("Prepare To Kill Mondo Chick", mondoSec, onMondoChanged, combatCfg, "mondoprep")
  combatUI.mondopreptime = Atlas.UI.AddSlider("Prep Before Spawn (sec)", mondoSec, onMondoChanged, 1, 60, combatCfg, "mondopreptime", { Left = true })

  -- === Sub-Tab 4 (Arenas, Col 2): Ant Challenge ===
  local antSec = Atlas.UI.AddSection("Ant Challenge", arenaCol1, arenaCol2, { Icon = "shield" })
  local function onAntChanged()
    callTimer("antchallenge")
  end

  combatUI.ant = Atlas.UI.AddToggle("Auto Ant Challenge", antSec, onAntChanged, combatCfg, "ant")
  combatUI.antpass = Atlas.UI.AddToggle("Auto Buy Ant Pass", antSec, onAntChanged, combatCfg, "antpass")
  combatUI.antamulet = Atlas.UI.AddToggle("Auto Ant Amulet", antSec, nil, amuletCfg, "ant")
  combatUI.antamuletold = Atlas.UI.AddToggle("Auto Keep Old", antSec, nil, amuletCfg, "antold")
  openModalButton("Configure Amulet", "Ant Amulet", antSec, amuletCfg, "ant2")

  -- === Sub-Tab 4 (Arenas, Col 1): Stump Snail ===
  local snailSec = Atlas.UI.AddSection("Stump Snail", arenaCol1, nil, { Icon = "clock" })
  combatUI.snail = Atlas.UI.AddToggle("Train Stump Snail", snailSec, function()
    callTimer("snail")
  end, combatCfg, "snail")
  combatUI.snailamulet = Atlas.UI.AddToggle("Auto Shell Amulet", snailSec, nil, amuletCfg, "snail")
  combatUI.snailold = Atlas.UI.AddToggle("Auto Keep Old", snailSec, nil, amuletCfg, "snailold")
  openModalButton("Configure Amulet", "Shell Amulet", snailSec, amuletCfg, "snail2")

  -- === Sub-Tab 3 (Vicious & Windy, Col 2): Windy Bee ===
  local windySec = Atlas.UI.AddSection("Windy Bee", vwCol1, vwCol2, { Icon = "wind" })
  Atlas.UI.AddLabel("Auto hunts Wild Windy Bee", windySec, true, { Muted = true })
  local function onWindyChanged()
    callTimer("windy")
  end
  combatUI.windy = Atlas.UI.AddToggle("Auto Kill Windy Bee", windySec, onWindyChanged, combatCfg, "windy")
  combatUI.windymin = Atlas.UI.AddSlider("Min Level", windySec, onWindyChanged, 1, 25, combatCfg, "windymin", { Left = true })
  combatUI.windymax = Atlas.UI.AddSlider("Max Level", windySec, onWindyChanged, 1, 25, combatCfg, "windymax", { Left = true })
  combatUI.windydegrade = Atlas.UI.AddToggle("Stop Farming Degraded Loot", windySec, onWindyChanged, combatCfg, "windydegrade")
  combatUI.windymaxkills = Atlas.UI.AddSlider("Max Daily Kills", windySec, onWindyChanged, 1, 20, combatCfg, "windymaxkills", { Left = true })
  combatUI.vialsdonate = Atlas.UI.AddToggle("Auto Donate Cloud Vials", windySec, function()
    callTimer("windshrine")
  end, combatCfg, "vialsdonate", { Tooltip = "Auto toys also needs to be enabled" })
  combatUI.vialsmin = Atlas.UI.AddSlider("Min Amount To Donate", windySec, nil, 1, 10, combatCfg, "vialsmin", { Left = true })
end
