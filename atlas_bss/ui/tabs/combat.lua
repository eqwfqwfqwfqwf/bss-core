-- ============================================================================
-- Atlas BSS :: ui/tabs/combat.lua
-- Hub 3 (Fight) -> Sub-Views: Combat, Timers (paired with Quests & RBC)
-- ============================================================================

return function(Atlas)
  local combatUI = {}
  Atlas.UI.Elements.combat = combatUI

  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local C = Atlas.UI.Components
  local _, tabRec = Atlas.UI.AddTab("Combat", 4, Icons.Ids.combat, true)
  local cCol1, cCol2 = tabRec.AddSubTab("Combat", "combat", true)
  local tCol1, tCol2 = tabRec.AddSubTab("Timers", "clock", false)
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
    if type(fn) == "function" then return fn(...) end
  end

  local COMBAT_WHITELIST = {
    "Ant Challenge", "Coconut Crab", "Commando Chick", "King Beetle",
    "Mondo Chick", "Robo Party", "Snowbear", "Stick Bug", "Stump Snail", "Tunnel Bear",
  }
  local STARSAW_WHITELIST = {
    "Ant Challenge", "Coconut Crab", "Commando Chick", "Mondo Chick",
    "Robo Party", "Snowbear", "Stick Bug", "Stump Snail",
  }

  -- === Sub-View 1 (Combat, Col 1): Boosts, Bosses & Regular Mobs ===
  local combatSec = Atlas.UI.AddSection("Combat Boosts", cCol1, nil, { Icon = "combat", ToggleGrid = true })
  combatUI.demonmask = Atlas.UI.AddToggle("Demon Mask", combatSec, function() callTimer("mask") end, combatCfg, "demonmask", { Tween = true })
  combatUI.stingers = Atlas.UI.AddToggle("Auto Stingers", combatSec, nil, combatCfg, "stingers")
  combatUI.starsaw = Atlas.UI.AddToggle("Auto Star Saw", combatSec, nil, combatCfg, "starsaw")
  combatUI.avoidmobs = Atlas.UI.AddToggle("Avoid Mobs", combatSec, nil, combatCfg, "avoidmobs")
  combatUI.dmwhitelist = Atlas.UI.AddDropdown("Demon Mask For", combatSec, COMBAT_WHITELIST, nil, nil, combatCfg, "dmwhitelist", { Multiple = true })
  combatUI.stingers2 = Atlas.UI.AddDropdown("Stingers For", combatSec, COMBAT_WHITELIST, nil, nil, combatCfg, "stingers2", { Multiple = true })
  combatUI.starsaw2 = Atlas.UI.AddDropdown("Star Saw For", combatSec, STARSAW_WHITELIST, nil, nil, combatCfg, "starsaw2", { Multiple = true })

  local bossesSec = Atlas.UI.AddSection("Bosses & Monsters", cCol1, nil, { Icon = "skull", ToggleGrid = true })
  local function onBossBabyLoveChanged()
    callTimer("tunnelbear")
    callTimer("kingbeetle")
  end
  combatUI.babylove = Atlas.UI.AddToggle("Wait Baby Love", bossesSec, onBossBabyLoveChanged, combatCfg, "babylove")
  combatUI.babylovefarm = Atlas.UI.AddToggle("Farm Baby Love", bossesSec, onBossBabyLoveChanged, combatCfg, "babylovefarm")
  combatUI.tunnelbear = Atlas.UI.AddToggle("Tunnel Bear", bossesSec, function() callTimer("tunnelbear") end, combatCfg, "tunnelbear")
  combatUI.kingbeetle = Atlas.UI.AddToggle("King Beetle", bossesSec, function() callTimer("kingbeetle") end, combatCfg, "kingbeetle")
  combatUI.kbamulet = Atlas.UI.AddToggle("KB Amulet", bossesSec, nil, amuletCfg, "kb")
  combatUI.kbamuletold = Atlas.UI.AddToggle("KB Keep Old", bossesSec, nil, amuletCfg, "kbold")
  combatUI.aphid = Atlas.UI.AddToggle("Aphid", bossesSec, nil, combatCfg, "aphid")
  for _, entry in ipairs({
    { "Ladybug", "ladybug" },
    { "Rhino Beetle", "beetle" },
    { "Spider", "spider" },
    { "Mantis", "mantis" },
    { "Scorpion", "scorpion" },
    { "Werewolf", "werewolf" },
  }) do
    local label, key = entry[1], entry[2]
    combatUI[key] = Atlas.UI.AddToggle(label, bossesSec, function(enabled)
      callTimer("mobs", key, enabled)
    end, combatCfg, key)
  end
  openModalButton("Configure Amulet", "King Beetle Amulet", bossesSec, amuletCfg, "kb2")

  local viciousSec = Atlas.UI.AddSection("Vicious & Windy Bee", cCol1, nil, { Icon = "target", ToggleGrid = true })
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
  local function onWindyChanged() callTimer("windy") end

  combatUI.vicious = Atlas.UI.AddToggle("Kill Vicious", viciousSec, onViciousChanged, combatCfg, "vicious")
  combatUI.viciousdaily = Atlas.UI.AddToggle("Daily Only", viciousSec, onViciousChanged, combatCfg, "viciousdaily")
  combatUI.viciousgifted = Atlas.UI.AddToggle("Gifted Only", viciousSec, onViciousChanged, combatCfg, "viciousgifted")
  combatUI.viciousignore = Atlas.UI.AddToggle("Skip Daily Gifted", viciousSec, onViciousChanged, combatCfg, "viciousignore")
  combatUI.viciousmin = Atlas.UI.AddSlider("Vicious Min Lv", viciousSec, onViciousChanged, 1, 12, combatCfg, "viciousmin", { Left = true })
  combatUI.viciousmax = Atlas.UI.AddSlider("Vicious Max Lv", viciousSec, onViciousChanged, 1, 12, combatCfg, "viciousmax", { Left = true })
  Atlas.UI.AddDivider(viciousSec, 8, { Title = "Wild Windy Bee" })
  combatUI.windy = Atlas.UI.AddToggle("Kill Windy", viciousSec, onWindyChanged, combatCfg, "windy")
  combatUI.windydegrade = Atlas.UI.AddToggle("Stop Degraded", viciousSec, onWindyChanged, combatCfg, "windydegrade")
  combatUI.vialsdonate = Atlas.UI.AddToggle("Donate Vials", viciousSec, function() callTimer("windshrine") end, combatCfg, "vialsdonate", { FullWidth = true })
  combatUI.windymin = Atlas.UI.AddSlider("Windy Min Lv", viciousSec, onWindyChanged, 1, 25, combatCfg, "windymin", { Left = true })
  combatUI.windymax = Atlas.UI.AddSlider("Windy Max Lv", viciousSec, onWindyChanged, 1, 25, combatCfg, "windymax", { Left = true })
  combatUI.windymaxkills = Atlas.UI.AddSlider("Windy Max Daily", viciousSec, onWindyChanged, 1, 20, combatCfg, "windymaxkills", { Left = true })
  combatUI.vialsmin = Atlas.UI.AddSlider("Min Vials Donate", viciousSec, nil, 1, 10, combatCfg, "vialsmin", { Left = true })

  -- === Sub-View 1 (Combat, Col 2): Arenas (Crab, Mondo, Ant, Snail) ===
  local crabSec = Atlas.UI.AddSection("Coconut Crab & Snail", cCol1, cCol2, { Icon = "skull", ToggleGrid = true })
  combatUI.crab = Atlas.UI.AddToggle("Coconut Crab", crabSec, function() callTimer("crab") end, combatCfg, "crab")
  combatUI.craboil = Atlas.UI.AddToggle("Crab Auto Oil", crabSec, nil, combatCfg, "craboil")
  combatUI.crabmethod = Atlas.UI.AddDropdown("Crab Method", crabSec, { "Walk", "Tween" }, nil, nil, combatCfg, "crabmethod")
  Atlas.UI.AddDivider(crabSec, 8, { Title = "Stump Snail" })
  combatUI.snail = Atlas.UI.AddToggle("Train Snail", crabSec, function() callTimer("snail") end, combatCfg, "snail")
  combatUI.snailamulet = Atlas.UI.AddToggle("Shell Amulet", crabSec, nil, amuletCfg, "snail")
  combatUI.snailold = Atlas.UI.AddToggle("Shell Keep Old", crabSec, nil, amuletCfg, "snailold")
  openModalButton("Configure Amulet", "Shell Amulet", crabSec, amuletCfg, "snail2")

  local mondoSec = Atlas.UI.AddSection("Mondo Chick", cCol1, cCol2, { Icon = "crown", ToggleGrid = true })
  local function onMondoChanged() callTimer("mondo") end
  combatUI.mondo = Atlas.UI.AddToggle("Kill Mondo", mondoSec, onMondoChanged, combatCfg, "mondo")
  combatUI.lootmondo = Atlas.UI.AddToggle("Collect Loot", mondoSec, nil, combatCfg, "lootmondo")
  combatUI.mondoprep = Atlas.UI.AddToggle("Prep Before Spawn", mondoSec, onMondoChanged, combatCfg, "mondoprep", { FullWidth = true })
  combatUI.mondotime = Atlas.UI.AddSlider("Kill Time (min)", mondoSec, onMondoChanged, 1, 15, combatCfg, "mondotime", { Left = true })
  combatUI.mondopreptime = Atlas.UI.AddSlider("Prep Lead (sec)", mondoSec, onMondoChanged, 1, 60, combatCfg, "mondopreptime", { Left = true })

  local antSec = Atlas.UI.AddSection("Ant Challenge", cCol1, cCol2, { Icon = "shield", ToggleGrid = true })
  local function onAntChanged() callTimer("antchallenge") end
  combatUI.ant = Atlas.UI.AddToggle("Auto Ant", antSec, onAntChanged, combatCfg, "ant")
  combatUI.antpass = Atlas.UI.AddToggle("Buy Ant Pass", antSec, onAntChanged, combatCfg, "antpass")
  combatUI.antamulet = Atlas.UI.AddToggle("Ant Amulet", antSec, nil, amuletCfg, "ant")
  combatUI.antamuletold = Atlas.UI.AddToggle("Ant Keep Old", antSec, nil, amuletCfg, "antold")
  openModalButton("Configure Amulet", "Ant Amulet", antSec, amuletCfg, "ant2")

  -- === Sub-View 2 (Timers): Live Boss Respawn Timers ===
  local timersSec = Atlas.UI.AddSection("Live Boss Timers", tCol1, nil, { Icon = "clock" })
  local function createBossTimerRow(order, bossName, iconKey, iconTint)
    local row = Instance.new("Frame")
    row.Name = "BossTimer_" .. (bossName:gsub("%s+", ""))
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 34)
    T.ApplySurface(row, "subcard", { Radius = 8 })
    row.Parent = timersSec.Box

    local icoPill = Instance.new("Frame")
    icoPill.Name = "IconPill"
    icoPill.BackgroundColor3 = T.BgSurface
    icoPill.BorderSizePixel = 0
    icoPill.AnchorPoint = Vector2.new(0, 0.5)
    icoPill.Position = UDim2.new(0, 7, 0.5, 0)
    icoPill.Size = UDim2.fromOffset(22, 22)
    T.ApplyCorner(icoPill, 6)
    T.BindRole(icoPill, "BackgroundColor3", "BgSurface")
    icoPill.Parent = row

    local bossIco = Icons.Create(icoPill, iconKey or "skull", 12, iconTint or T.Accent, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
    })
    if (not iconTint or iconTint == T.Accent) and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { bossIco, T.Accent, prop = "ImageColor3" })
    end

    local pillW = isDesktop and 84 or 72
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "BossName"
    nameLbl.BackgroundTransparency = 1
    T.ApplyFont(nameLbl, "Title")
    nameLbl.Text = bossName
    nameLbl.TextColor3 = T.TextPrimary
    nameLbl.TextSize = 12
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Position = UDim2.fromOffset(35, 0)
    nameLbl.Size = UDim2.new(1, -(pillW + 46), 1, 0)
    nameLbl.Parent = row

    local pill = C.CreateBadge(row, { Text = "--", Variant = "neutral", Width = pillW, FontRole = "Mono" })
    pill.Name = "TimerBadge"
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -7, 0.5, 0)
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
      if okRem and type(r) == "number" and r > 0 then rem = r end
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
      if not (gm and gm.ClientMonsterTools and gm.ClientStatCache) then return nil end
      local ok1, cd = pcall(Atlas.ClientStatCache, gm.ClientMonsterTools.GetSpawnerCooldown, spawnerName)
      if not ok1 or type(cd) ~= "number" then return nil end
      local ok2, lastTime = pcall(Atlas.ClientStatCache, gm.ClientStatCache.Get, gm.ClientStatCache, { "MonsterTimes", spawnerName })
      if not (ok2 and type(lastTime) == "number") then
        ok2, lastTime = pcall(Atlas.ClientStatCache, gm.ClientStatCache.Get, nil, { "MonsterTimes", spawnerName })
      end
      if not ok2 or type(lastTime) ~= "number" then return nil end
      local elapsed = nowTs - lastTime
      if elapsed <= cd then rem = math.max(0, cd - elapsed) end
    end
    if rem and rem > 0 then return formatDurationLabel(rem) end
    return nil
  end
  Atlas.Features.FormatBossCooldownLabel = formatBossCooldown

  Atlas.ThreadManager:Add("mobtimers", function()
    local lastAutoRefresh = os.clock()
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
end
