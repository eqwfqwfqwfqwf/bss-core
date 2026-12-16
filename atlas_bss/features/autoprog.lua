-- ============================================================================
-- Atlas BSS :: features/autoprog.lua
-- Autonomous 0->50 Progression Director (Blue / Red) with runtime isolation
-- ============================================================================

return function(Atlas)
  Atlas.Features = Atlas.Features or {}

  local AutoProg = {}
  Atlas.Features.AutoProg = AutoProg

  local session = {
    codesTried = {},
    presentDone = {},
    starNextWake = 0,
    moonNextWake = 0,
    ticketNextWake = 0,
    ticketBudget = nil,
    ticketLastFreeHoney = nil,
    blenderClaimCooldown = 0,
    blenderClaimFails = 0,
    blenderStartCooldown = 0,
    blenderSpeedUpCooldown = 0,
    blenderRecipeCooldowns = {},
    starTreatNextWake = 0,
    questShrineNextWake = 0,
    questFeedNextWake = 0,
    favFruitNextWake = 0,
    starJellyNextWake = 0,
    groupChecked = false,
    androidWarned = false,
    levelUpNextWake = 0,
    giftedBasicNextWake = 0,
    rjNextWake = 0,
    rjFailCount = 0,
    rjFailedCells = {},
    equipCooldowns = {},
    equipFailCounts = {},
    equipFailBeeCount = 0,
    gearNextWake = 0,
    gearFailCount = 0,
    gearFailBeeCount = 0,
    telemetryNextLog = 0,
    telemetryPrevHoney = nil,
    telemetryPrevTime = nil,
    hphSamples = {},
    hphLastHoney = nil,
    rollingHph = 0,
    eventNextWake = 0,
    slotNextWake = 0,
    slotFailStreak = 0,
    gatesNextRefresh = 0,
    prevIsRunning = nil,
    nextWake = nil,
    lastAppliedSig = nil,
    lastStageLog = nil,
    goalStopDone = false,
    completedClaimBears = {},
    appliedClaimBears = {},
    beequipNextWake = 0,
    beequipFailCounts = {},
    beequipCooldowns = {},
    pendingBeequipVerify = nil,
    lastAction = nil,
    pitStopClean = false,
    lastActiveQuestSig = nil,
    translatorNextWake = 0,
  }

  local function resetSession()
    session.starNextWake = 0
    session.moonNextWake = 0
    session.ticketNextWake = 0
    session.ticketBudget = nil
    session.ticketLastFreeHoney = nil
    session.blenderClaimCooldown = 0
    session.blenderClaimFails = 0
    session.blenderStartCooldown = 0
    session.blenderSpeedUpCooldown = 0
    session.blenderRecipeCooldowns = {}
    session.starTreatNextWake = 0
    session.questShrineNextWake = 0
    session.questFeedNextWake = 0
    session.favFruitNextWake = 0
    session.starJellyNextWake = 0
    session.groupChecked = false
    session.androidWarned = false
    session.levelUpNextWake = 0
    session.giftedBasicNextWake = 0
    session.rjNextWake = 0
    session.rjFailCount = 0
    session.rjFailedCells = {}
    session.equipCooldowns = {}
    session.equipFailCounts = {}
    session.equipFailBeeCount = 0
    session.gearNextWake = 0
    session.gearFailCount = 0
    session.gearFailBeeCount = 0
    session.telemetryNextLog = 0
    session.telemetryPrevHoney = nil
    session.telemetryPrevTime = nil
    session.hphSamples = {}
    session.hphLastHoney = nil
    session.rollingHph = 0
    session.eventNextWake = 0
    session.slotNextWake = 0
    session.slotFailStreak = 0
    session.gatesNextRefresh = 0
    session.completedClaimBears = {}
    session.appliedClaimBears = {}
    session.beequipNextWake = 0
    session.beequipFailCounts = {}
    session.beequipCooldowns = {}
    session.pendingBeequipVerify = nil
    session.lastAction = nil
    session.pitStopClean = false
    session.translatorNextWake = 0
    session.lastActiveQuestSig = nil
    if Atlas.Features and Atlas.Features.QuestDirector and Atlas.Features.QuestDirector.Reset then
      Atlas.Features.QuestDirector.Reset()
    end
  end

  local function updateRollingHph(honeyNow, nowClock)
    local hNow = math.max(0, tonumber(honeyNow) or 0)
    local tNow = tonumber(nowClock) or os.clock()
    if session.hphLastHoney ~= nil then
      local delta = hNow - session.hphLastHoney
      if delta > 0 then
        table.insert(session.hphSamples, { t = tNow, d = delta })
      end
    end
    session.hphLastHoney = hNow
    local cutoff = tNow - 900
    while #session.hphSamples > 0 and (session.hphSamples[1].t < cutoff or #session.hphSamples > 600) do
      table.remove(session.hphSamples, 1)
    end
    local sumGain = 0
    local earliest = tNow
    for _, s in ipairs(session.hphSamples) do
      sumGain = sumGain + s.d
      if s.t < earliest then earliest = s.t end
    end
    local span = math.max(60, tNow - earliest)
    if sumGain > 0 then
      session.rollingHph = (sumGain / span) * 3600
    else
      local ft = Atlas.State and Atlas.State.FarmTelemetry
      local pr = ft and tonumber(ft.pollenRate) or 0
      if pr > 0 then
        session.rollingHph = pr * 3600
      end
    end
    return session.rollingHph or 0
  end

  local cachedStatus = {
    statusText = "Status: Idle",
    stageText = "Stage: Idle",
    hiveText = "Hive: ? Bees | Avg Lv ? | Gifted ?",
    slotText = "Next hive slot: ?",
    itemText = "Next item: ?",
    reqText = "Requirements: ?",
    subsystemsText = "Active: Autofarm Off",
  }

  local function H()
    return Atlas.Features.ProgHelpers
  end

  local function P()
    return Atlas.Data.AutoProgProfiles
  end

  local function getCfg()
    return Atlas.Config and Atlas.Config.autoprog or {}
  end

  local function escRT(s)
    return (string.gsub(tostring(s or ""), "[&<>]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }))
  end

  local function isNearHive(maxDist)
    local hrp = Atlas.Player and Atlas.Player.HRP
    local curPos = hrp and hrp.Position
    local spawnPosVal = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
    local hivePos = spawnPosVal and spawnPosVal.Value and spawnPosVal.Value.Position
    if not (curPos and hivePos) then
      return false
    end
    local okD, dist = pcall(function() return (curPos - hivePos).Magnitude end)
    return okD and type(dist) == "number" and dist <= (maxDist or 35)
  end

  local function logMsg(tag, ...)
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
      Atlas.UI.Console.fileLog(tag, ...)
    end
    local parts = {}
    for i = 1, select("#", ...) do
      parts[i] = tostring(select(i, ...))
    end
    local msg = table.concat(parts, " ")
    if #msg > 0
      and not string.find(msg, "^Stage=")
      and not string.find(msg, "^Telemetry:")
      and not string.find(msg, "^Goal reached") then
      session.lastAction = msg
      if Atlas.State then
        Atlas.State.LastAutoProgAction = msg
      end
    end
  end

  -- Forward declaration for RefreshUI
  local refreshUI

  -- === Runtime Isolation: Backup & Restore Manual Config ===

  local function safeReadJsonFile(path)
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
      return nil
    end
    local okEx, exists = pcall(isfile, path)
    if not (okEx and exists) then
      return nil
    end
    local okR, raw = pcall(readfile, path)
    if not (okR and type(raw) == "string" and #raw > 0) then
      return nil
    end
    local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, raw)
    if okDec and type(decoded) == "table" then
      return decoded
    end
    return nil
  end

  function AutoProg.CaptureManualBackup()
    if Atlas.State.ManualConfigBackup then
      return
    end
    local decoded = safeReadJsonFile("atlas1/manual_backup.json")
    if type(decoded) == "table" then
      Atlas.State.ManualConfigBackup = decoded
      return
    end
    local backup = {}
    for k, v in pairs(Atlas.Config) do
      if k ~= "autoprog" and k ~= "webhook" then
        if type(v) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy then
          backup[k] = Atlas.Utils.DeepCopy(v)
        else
          backup[k] = v
        end
      end
    end
    if type(backup.toys) == "table" then
      backup.toys.prog = false
    end
    Atlas.State.ManualConfigBackup = backup
    pcall(function()
      if type(writefile) == "function" then
        writefile("atlas1/manual_backup.json", Atlas.Services.HttpService:JSONEncode(backup))
      end
    end)
  end

  local function restoreTableInPlace(dst, src)
    if type(dst) ~= "table" or type(src) ~= "table" then
      return
    end
    for k in pairs(dst) do
      if src[k] == nil then
        dst[k] = nil
      end
    end
    for k, v in pairs(src) do
      if type(v) == "table" and type(dst[k]) == "table" then
        restoreTableInPlace(dst[k], v)
      elseif type(v) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy then
        dst[k] = Atlas.Utils.DeepCopy(v)
      else
        dst[k] = v
      end
    end
  end

  function AutoProg.RestoreManualBackup()
    local backup = Atlas.State.ManualConfigBackup
    if type(backup) ~= "table" then
      backup = safeReadJsonFile("atlas1/manual_backup.json")
    end
    if type(backup) == "table" then
      for k, v in pairs(backup) do
        if k ~= "autoprog" and k ~= "webhook" and Atlas.Config[k] ~= nil then
          if type(v) == "table" and type(Atlas.Config[k]) == "table" then
            restoreTableInPlace(Atlas.Config[k], v)
          else
            Atlas.Config[k] = v
          end
        end
      end
    end
    if type(Atlas.Config.toys) == "table" then
      Atlas.Config.toys.prog = false
    end
    Atlas.State.ManualConfigBackup = nil
    pcall(function()
      if type(delfile) == "function" and type(isfile) == "function" and isfile("atlas1/manual_backup.json") then
        delfile("atlas1/manual_backup.json")
      end
    end)
  end

  -- === Telemetry Collection (State-Driven, Zero Hardcoded Assumptions) ===

  local cachedStarTreatKey = nil
  local cachedSpiritPetalKey = nil

  local function resolveStarTreatEggKey()
    if cachedStarTreatKey then
      return cachedStarTreatKey
    end
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) == "table" then
      for k, def in pairs(eggTypes) do
        if type(def) == "table" and def.DisplayName == "Star Treat" then
          cachedStarTreatKey = k
          return k
        end
      end
    end
    return "StarTreat"
  end

  local function resolveSpiritPetalKey()
    if cachedSpiritPetalKey then
      return cachedSpiritPetalKey
    end
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) == "table" then
      for k, def in pairs(eggTypes) do
        if type(def) == "table" and def.DisplayName == "Spirit Petal" then
          cachedSpiritPetalKey = k
          return k
        end
      end
    end
    return "SpiritPetal"
  end

  -- Secondary shop index by ItemType.Value so live BSS shops whose Part.Name ~= ItemType (e.g. LavaShop.Items.Part -> "Demon Mask") resolve reliably
  local lastIndexedShopMap = nil
  local function resolveShopName(h, itemName)
    if not itemName then
      return nil
    end
    if h and type(h.ensureShopItemIndex) == "function" then
      h.ensureShopItemIndex()
    end
    local shopMap = Atlas.Data and Atlas.Data.ShopItems and Atlas.Data.ShopItems.shopitems
    if type(shopMap) == "table" and shopMap[itemName] then
      return shopMap[itemName]
    end
    if lastIndexedShopMap ~= shopMap and workspace then
      local shopsFolder = workspace:FindFirstChild("Shops")
      if shopsFolder then
        local okS, shops = pcall(shopsFolder.GetChildren, shopsFolder)
        if okS and type(shops) == "table" then
          Atlas.Data.ShopItems = Atlas.Data.ShopItems or {}
          Atlas.Data.ShopItems.shopitems = Atlas.Data.ShopItems.shopitems or {}
          shopMap = Atlas.Data.ShopItems.shopitems
          lastIndexedShopMap = shopMap
          for _, shop in ipairs(shops) do
            local itemsFolder = shop:FindFirstChild("Items")
            if itemsFolder then
              local okI, items = pcall(itemsFolder.GetChildren, itemsFolder)
              if okI and type(items) == "table" then
                for _, itemObj in ipairs(items) do
                  local itVal = itemObj:FindFirstChild("ItemType")
                  local itName = itVal and itVal.Value
                  if type(itName) == "string" and #itName > 0 and not shopMap[itName] then
                    shopMap[itName] = shop.Name
                  end
                end
              end
            end
          end
        end
      end
    end
    if type(shopMap) == "table" and shopMap[itemName] then
      return shopMap[itemName]
    end
    if itemName == "Demon Mask" and workspace and workspace:FindFirstChild("Shops") and workspace.Shops:FindFirstChild("LavaShop") then
      return "LavaShop"
    end
    return nil
  end

  function AutoProg.CollectTelemetry(stats)
    local h = H()
    local prof = P()
    local cfg = getCfg()
    local color = (cfg.hive_color == "Red") and "Red" or "Blue"

    local tel = {
      color = color,
      honey = h and h.getHoney() or 0,
      beeCount = 0,
      avgBeeLevel = 1,
      minBeeLevel = 1,
      unlockedSlots = 25,
      hiveCounts = {},
      hiveGifted = {},
      eventUngifted = {},
      basicUngiftedSlots = {},
      discoveredCount = 0,
      discoveredGiftedCount = 0,
      discoveredNormalGiftedCount = 0,
      totalNormalBeeTypes = 29,
      discoveredLegendaryCount = 0,
      discoveredMythicCount = 0,
      beeTypesLoaded = false,
      allNonMythicGiftedInHive = false,
      bestOwned = {},
      ownedByName = {},
      ownedPlanters = {},
      ownedPlanterCount = 0,
      bestOwnedMask = nil,
      bestDefaultMask = (color == "Red") and "Fire Mask" or "Bubble Mask",
      inBssGroup = (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.group == true) or false,
      gooBadge = 0,
      hasHoneyMask = false,
      hasPorcelainOrBetter = false,
      hasPorcelainPackOrBetter = false,
      hasSprinkler = false,
      hasGlider = false,
      hasPetalWand = false,
      hasCoconutCanister = false,
      hasCobaltGuard = false,
      hasCrimsonGuard = false,
      hasEndgameMask = false,
      hasAntAmulet = false,
      hasVicious = false,
      viciousLevel = 0,
      viciousSlot = nil,
      hasGummy = false,
      hasBuoyant = false,
      hasTadpole = false,
      hasPrecise = false,
      hasSpicy = false,
      hasVector = false,
      hasMythic = false,
      mythicCount = 0,
      ownedEventBees = {},
      protectedExtraEvents = {},
      babyCount = 0,
      musicCount = 0,
      carpenterCount = 0,
      tickets = 0,
      stingers = 0,
      gumdrops = 0,
      antPasses = 0,
      microConverters = 0,
      starTreats = 0,
      starJellies = 0,
      starTreatKey = resolveStarTreatEggKey(),
      starEggs = 0,
      diamondEggs = 0,
      goldEggs = 0,
      spiritPetals = 0,
      unlimitedGumdropsActive = false,
      duplicateSafeStickers = {},
      currentStarAmuletTier = nil,
      hasTargetSsaPassive = false,
      moonCapacity = 0,
      moonHasGoodStat = false,
      moonMaxed = false,
    }

    if type(stats) ~= "table" then
      return tel
    end

    local honeycombCount = h and h.countHiveBees(stats.Honeycomb) or 0
    local playerCount = (type(Atlas.Player.BeeCount) == "number") and Atlas.Player.BeeCount or 0
    tel.beeCount = math.max(honeycombCount, playerCount)
    tel.unlockedSlots = h and h.getUnlockedHiveSlots(stats) or 25
    tel.discoveredCount = h and h.countDiscoveredBees(stats.DiscoveredBees) or 0

    -- Scan Honeycomb: levels, counts, gifted, event bees, Basic slots
    local lvlSum = 0
    local minLvl = nil
    local cellCount = 0
    if type(stats.Honeycomb) == "table" then
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if type(cell) == "table" and type(cell.Type) == "string" then
              cellCount = cellCount + 1
              local lvl = tonumber(cell.Lvl) or 1
              lvlSum = lvlSum + lvl
              if not minLvl or lvl < minLvl then
                minLvl = lvl
              end
              local bt = cell.Type
              tel.hiveCounts[bt] = (tel.hiveCounts[bt] or 0) + 1
              if bt == "Vicious" then
                tel.viciousLevel = math.max(tel.viciousLevel or 0, lvl)
                if x and y then
                  tel.viciousSlot = { x = x, y = y, lvl = lvl, bond = tonumber(cell.Bond) or 0 }
                end
              end
              local isEv = (Atlas.Data.ShopItems and Atlas.Data.ShopItems.event and Atlas.Data.ShopItems.event[bt] == true)
                or (h and type(h.getBeeRarity) == "function" and h.getBeeRarity(bt) == "Event")
                or (bt == "Bear" or bt == "Windy" or bt == "Digital")
              if isEv then
                tel.ownedEventBees[bt] = true
              end
              local gifted = h and h.isCellGifted(cell)
              if gifted then
                tel.hiveGifted[bt] = true
              elseif x and y then
                if isEv then
                  tel.eventUngifted[bt] = { x = x, y = y }
                elseif bt == "Basic" then
                  table.insert(tel.basicUngiftedSlots, { x = x, y = y })
                end
              end
            end
          end
        end
      end
    end

    if cellCount > 0 then
      tel.beeCount = math.max(tel.beeCount, cellCount)
      tel.avgBeeLevel = lvlSum / cellCount
      tel.minBeeLevel = minLvl or 1
    end

    tel.hasVicious = (tel.hiveCounts.Vicious or 0) > 0
    tel.hasGummy = (tel.hiveCounts.Gummy or 0) > 0
    tel.hasBuoyant = (tel.hiveCounts.Buoyant or 0) > 0
    tel.hasTadpole = (tel.hiveCounts.Tadpole or 0) > 0
    tel.hasPrecise = (tel.hiveCounts.Precise or 0) > 0
    tel.hasSpicy = (tel.hiveCounts.Spicy or 0) > 0
    tel.hasVector = (tel.hiveCounts.Vector or 0) > 0
    tel.hasMythic = tel.hasBuoyant or tel.hasTadpole or tel.hasPrecise or tel.hasSpicy or tel.hasVector or ((tel.hiveCounts.Fuzzy or 0) > 0)
    tel.mythicCount = (tel.hiveCounts.Buoyant or 0) + (tel.hiveCounts.Tadpole or 0) + (tel.hiveCounts.Precise or 0)
      + (tel.hiveCounts.Spicy or 0) + (tel.hiveCounts.Vector or 0) + (tel.hiveCounts.Fuzzy or 0)
    tel.discoveredMythicCount = (tel.hasBuoyant and 1 or 0) + (tel.hasTadpole and 1 or 0) + (tel.hasPrecise and 1 or 0)
      + (tel.hasSpicy and 1 or 0) + (tel.hasVector and 1 or 0) + (((tel.hiveCounts.Fuzzy or 0) > 0) and 1 or 0)
    -- Protected extra Event bees not included in the base target hive for cfg.target_bees and not replaceable in Stage 7 (prevents C2/D-02 deadlock)
    do
      local baseTargetCounts = {}
      if prof and type(prof.BuildTargetHiveCounts) == "function" then
        local _, baseCounts = prof.BuildTargetHiveCounts(color, cfg.target_bees, {})
        if type(baseCounts) == "table" then
          baseTargetCounts = baseCounts
        end
      end
      local repEv = (prof and prof.GetStage7ReplaceableEvents) and prof.GetStage7ReplaceableEvents(color, cfg.target_level) or {}
      for evName in pairs(tel.ownedEventBees) do
        if (baseTargetCounts[evName] or 0) <= 0 and not repEv[evName] then
          tel.protectedExtraEvents[evName] = true
        end
      end
    end
    tel.babyCount = tel.hiveCounts.Baby or 0
    tel.musicCount = tel.hiveCounts.Music or 0
    tel.carpenterCount = tel.hiveCounts.Carpenter or 0

    -- Check BSS group membership (array values, dict keys, or cached IsInGroup fallback) & Goo Badge
    if type(stats.Groups) == "table" then
      for gk, gid in pairs(stats.Groups) do
        if gid == 3982592 or tostring(gid) == "3982592" or ((gk == 3982592 or tostring(gk) == "3982592") and gid) then
          tel.inBssGroup = true
          break
        end
      end
    end
    if not tel.inBssGroup then
      if Atlas.State and Atlas.State.Gates and Atlas.State.Gates.group ~= nil then
        tel.inBssGroup = (Atlas.State.Gates.group == true)
      elseif not session.groupChecked and Atlas.Player and Atlas.Player.LocalPlayer and type(Atlas.Player.LocalPlayer.IsInGroup) == "function" then
        session.groupChecked = true
        local okGrp, inGrp = pcall(function() return Atlas.Player.LocalPlayer:IsInGroup(3982592) end)
        if okGrp and type(inGrp) == "boolean" then
          if Atlas.State and Atlas.State.Gates then
            Atlas.State.Gates.group = inGrp
          end
          tel.inBssGroup = inGrp
        end
      end
    end
    tel.gooBadge = (type(stats.Badges) == "table" and tonumber(stats.Badges.Goo)) or 0
    if Atlas.Modules and Atlas.Modules.Badges and type(Atlas.Modules.Badges.GetSetData) == "function" then
      local okGoo, gooData = pcall(Atlas.ClientStatCache, Atlas.Modules.Badges.GetSetData, "Goo", stats)
      if okGoo and type(gooData) == "table" and tonumber(gooData.LastTier) then
        tel.gooBadge = math.max(tel.gooBadge, tonumber(gooData.LastTier))
      end
    end

    -- Count Gifted Bee Types from live stats.DiscGiftTypes (+ legacy fallbacks & Hive fallback)
    local giftedMap = {}
    for _, keyName in ipairs({ "DiscGiftTypes", "DiscoveredGifted", "DiscoveredGiftedBees", "GiftedBees" }) do
      local tbl = stats[keyName]
      if type(tbl) == "table" then
        for k, v in pairs(tbl) do
          local name = (type(k) == "string" and v) and k or ((type(k) == "number" and type(v) == "string") and v or nil)
          if name then giftedMap[name] = true end
        end
      end
    end
    if type(stats.DiscoveredBees) == "table" then
      for k, v in pairs(stats.DiscoveredBees) do
        if type(k) == "string" and type(v) == "table" and (v.Gifted == true or v.gifted == true) then
          giftedMap[k] = true
        end
      end
    end
    for bt in pairs(tel.hiveGifted) do
      giftedMap[bt] = true
    end
    local gCount = 0
    for _ in pairs(giftedMap) do
      gCount = gCount + 1
    end
    tel.discoveredGiftedCount = gCount
    tel.discoveredGifted = giftedMap

    -- Count total discovered bee types from live stats.DiscoveredBees (for Red/Blue/Yellow Cannon & Slingshot reqs!)
    local totalDiscMap = {}
    local hasDiscBeesTable = (type(stats.DiscoveredBees) == "table" and next(stats.DiscoveredBees) ~= nil)
    if type(stats.DiscoveredBees) == "table" then
      for dk, dv in pairs(stats.DiscoveredBees) do
        if type(dk) == "string" and dv then
          totalDiscMap[dk] = true
        elseif type(dk) == "number" and type(dv) == "string" then
          totalDiscMap[dv] = true
        end
      end
    end
    for bt in pairs(tel.hiveCounts) do
      totalDiscMap[bt] = true
    end
    local totalDiscCount = 0
    for _ in pairs(totalDiscMap) do
      totalDiscCount = totalDiscCount + 1
    end
    tel.discoveredBeeCount = totalDiscCount
    tel.hasDiscoveredBeesData = hasDiscBeesTable

    -- Check whether all Common/Rare/Epic/Legendary bee types are currently Gifted in hive (Star Egg safety)
    -- and count discovered Legendary bee types (Honeystorm eligibility)
    local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
    if type(beeTypes) == "table" and next(beeTypes) ~= nil then
      tel.beeTypesLoaded = true
      local allPresent = true
      local checkedAny = false
      local normTotal = 0
      local normGifted = 0
      local rollableNormTotal = 0
      local rollableNormGifted = 0
      local discLegend = {}
      local discMythic = {}
      local undiscGiftedMythics = 0
      local discMap = {}
      if type(stats.DiscoveredBees) == "table" then
        for dk, dv in pairs(stats.DiscoveredBees) do
          if type(dk) == "string" and dv then
            discMap[dk] = true
          elseif type(dk) == "number" and type(dv) == "string" then
            discMap[dv] = true
          end
        end
      end
      for beeName, def in pairs(beeTypes) do
        if type(def) == "table" then
          if def.Rarity == "Common" or def.Rarity == "Rare" or def.Rarity == "Epic" or def.Rarity == "Legendary" then
            checkedAny = true
            normTotal = normTotal + 1
            if giftedMap[beeName] then
              normGifted = normGifted + 1
            end
            if not tel.hiveGifted[beeName] then
              allPresent = false
            end
            if def.Rarity ~= "Common" and beeName ~= "Basic" then
              rollableNormTotal = rollableNormTotal + 1
              if giftedMap[beeName] then
                rollableNormGifted = rollableNormGifted + 1
              end
            end
          end
          if def.Rarity == "Legendary" and (discMap[beeName] or (tel.hiveCounts[beeName] or 0) > 0) then
            discLegend[beeName] = true
          end
          if def.Rarity == "Mythic" then
            if (tel.hiveCounts[beeName] or 0) > 0 then
              tel.hasMythic = true
            end
            if discMap[beeName] or (tel.hiveCounts[beeName] or 0) > 0 then
              discMythic[beeName] = true
            end
            if not giftedMap[beeName] then
              undiscGiftedMythics = undiscGiftedMythics + 1
            end
          end
        end
      end
      tel.allNonMythicGiftedInHive = checkedAny and allPresent
      tel.discoveredNormalGiftedCount = normGifted
      if normTotal > 0 then
        tel.totalNormalBeeTypes = normTotal
      end
      tel.discoveredRollableNormalGiftedCount = rollableNormGifted
      if rollableNormTotal > 0 then
        tel.totalRollableNormalBeeTypes = rollableNormTotal
      end
      local legCnt = 0
      for _ in pairs(discLegend) do
        legCnt = legCnt + 1
      end
      tel.discoveredLegendaryCount = legCnt
      local mythDiscCnt = 0
      for _ in pairs(discMythic) do
        mythDiscCnt = mythDiscCnt + 1
      end
      tel.discoveredMythicCount = mythDiscCnt
      tel.undiscoveredGiftedMythics = undiscGiftedMythics
    end

    -- Eggs / Resources
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    tel.eggs = eggs
    tel.tickets = tonumber(eggs.Ticket) or 0
    tel.stingers = tonumber(eggs.Stinger) or 0
    tel.gumdrops = tonumber(eggs.Gumdrops) or 0
    tel.antPasses = tonumber(eggs.AntPass) or 0
    tel.microConverters = tonumber(eggs["Micro-Converter"] or eggs.MicroConverter) or 0
    tel.starTreats = tonumber(eggs[tel.starTreatKey]) or tonumber(eggs.StarTreat) or 0
    tel.starJellies = tonumber(eggs.StarJelly) or 0
    tel.starEggs = tonumber(eggs.Star) or tonumber(eggs.StarEgg) or 0
    tel.diamondEggs = tonumber(eggs.Diamond) or 0
    tel.goldEggs = tonumber(eggs.Gold) or 0
    tel.spiritPetals = tonumber(eggs[resolveSpiritPetalKey()]) or tonumber(eggs.SpiritPetal) or 0
    tel.hasAntAmulet = (type(stats.Amulets) == "table" and type(stats.Amulets.Ant) == "table")

    -- Detect free 3-minute Unlimited Gumdrops buff from Glue Dispenser
    if Atlas.GameModules and Atlas.GameModules.BuffTile and type(Atlas.GameModules.BuffTile.GetBuffInfo) == "function" then
      local okUg, ugVal, ugStacks = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, "Unlimited Gumdrops")
      if okUg and (ugVal ~= nil or (type(ugStacks) == "number" and ugStacks > 0)) then
        tel.unlimitedGumdropsActive = true
      end
    end

    -- Safe common-duplicate Sticker Stack allowlist (count >= 2 ONLY; never unique / Star Sign / Skins / Vouchers)
    if prof and type(prof.SafeStickerAllowlist) == "table" and type(stats.Stickers) == "table" then
      local allow = prof.SafeStickerAllowlist
      local counts = {}
      local function countFrom(tbl)
        if type(tbl) ~= "table" then return end
        for k, v in pairs(tbl) do
          if type(k) == "string" and type(v) == "number" then
            counts[k] = (counts[k] or 0) + v
          elseif type(v) == "table" then
            local nm = nil
            if type(v.GetTypeName) == "function" then
              local okN, resN = pcall(Atlas.ClientStatCache, v.GetTypeName, v)
              if okN and type(resN) == "string" then
                nm = resN
              end
            end
            if not nm then
              nm = v.Name or v.Type or v.DisplayName
            end
            if type(nm) == "string" then
              counts[nm] = (counts[nm] or 0) + (tonumber(v.Amount) or 1)
            end
          elseif type(v) == "string" then
            counts[v] = (counts[v] or 0) + 1
          end
        end
      end
      countFrom(stats.Stickers.Inbox)
      countFrom(stats.Stickers.Inventory)
      countFrom(stats.Stickers.Book)
      if next(counts) == nil then
        countFrom(stats.Stickers)
      end
      for sName, cnt in pairs(counts) do
        if allow[sName] == true and cnt >= 2
          and not string.find(sName, "Star Sign", 1, true)
          and not string.find(sName, "Cub Skin", 1, true)
          and not string.find(sName, "Hive Skin", 1, true)
          and not string.find(sName, "Voucher", 1, true) then
          tel.duplicateSafeStickers[sName] = true
        end
      end
    end

    -- Gear & Planter Ownership
    local itemsByCat = (Atlas.Data.ShopItems and Atlas.Data.ShopItems.items) or {}
    if h then
      for cat, list in pairs(itemsByCat) do
        if cat == "planters" then
          for _, pname in ipairs(list) do
            if h.isPlanterOwned(stats, pname) then
              tel.ownedPlanters[pname] = true
              tel.ownedPlanterCount = tel.ownedPlanterCount + 1
              tel.ownedByName[pname] = true
            end
          end
        else
          local pkgCat = (cat == "tools" and "Collector") or (cat == "sprinklers" and "Sprinkler") or (cat == "gliders" and "Parachute") or "Accessory"
          local statKey = (pkgCat == "Accessory") and "Accessories" or (pkgCat .. "s")
          local ownedList = stats[statKey]
          if type(ownedList) == "table" then
            for _, ownedName in ipairs(ownedList) do
              tel.ownedByName[ownedName] = true
            end
          end
          local bestIdx = h.getBestOwnedIndex(stats, cat, pkgCat, list, {})
          tel.bestOwned[cat] = bestIdx
        end
      end
    end

    -- Best Mask actually owned (by color preference) + single-source-of-truth Convert defaultmask
    local maskList = prof and prof.MaskPreference and prof.MaskPreference[color] or {}
    local CONVERT_VALID_MASKS = {
      ["Demon Mask"] = true, ["Diamond Mask"] = true, ["Gummy Mask"] = true,
      ["Fire Mask"] = true, ["Bubble Mask"] = true, ["Honey Mask"] = true,
      ["Beekeeper's Mask"] = true,
    }
    local chosenDefaultMask = nil
    for _, maskName in ipairs(maskList) do
      if tel.ownedByName[maskName] then
        if not tel.bestOwnedMask then
          tel.bestOwnedMask = maskName
        end
        if not chosenDefaultMask and CONVERT_VALID_MASKS[maskName] then
          chosenDefaultMask = maskName
        end
      end
    end
    if not chosenDefaultMask and tel.ownedByName["Gummy Mask"] then
      chosenDefaultMask = "Gummy Mask"
    end
    tel.bestDefaultMask = chosenDefaultMask or ((color == "Red") and "Fire Mask" or "Bubble Mask")
    tel.hasHoneyMask = tel.ownedByName["Honey Mask"] == true
    tel.hasPorcelainOrBetter = (tel.ownedByName["Porcelain Dipper"] == true)
      or (tel.ownedByName["Petal Wand"] == true)
      or (tel.ownedByName["Tide Popper"] == true)
      or (tel.ownedByName["Dark Scythe"] == true)
      or (tel.ownedByName["Gummyballer"] == true)
    tel.hasPorcelainPackOrBetter = (tel.ownedByName["Porcelain Port-O-Hive"] == true)
      or (tel.ownedByName["Coconut Canister"] == true)
    tel.hasSprinkler = (tel.bestOwned.sprinklers or 0) > 0
    tel.hasGlider = tel.ownedByName["Glider"] == true
    tel.hasPetalWand = tel.ownedByName["Petal Wand"] == true
    tel.hasCoconutCanister = tel.ownedByName["Coconut Canister"] == true
    tel.hasCobaltGuard = tel.ownedByName["Cobalt Guard"] == true
    tel.hasCrimsonGuard = tel.ownedByName["Crimson Guard"] == true
    tel.hasEndgameMask = tel.ownedByName[color == "Red" and "Demon Mask" or "Diamond Mask"] == true

    -- Star Amulet & Moon Amulet inspection (supports live Amulets.ModsDescription + Passives/Mods fallback)
    local amulets = type(stats.Amulets) == "table" and stats.Amulets or {}
    local starAm = amulets.Star
    if type(starAm) == "table" then
      local rawStarType = starAm.Type or starAm.Tier
      tel.currentStarAmuletTier = (type(rawStarType) == "string") and (rawStarType:gsub("%s*Star Amulet$", "")) or rawStarType
      local targetPassive = (color == "Red") and "Scorching Star" or "Pop Star"
      if Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
        local okDesc, descStr = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, starAm)
        if okDesc and type(descStr) == "string" and string.find(descStr, targetPassive, 1, true) then
          tel.hasTargetSsaPassive = true
        end
      end
      if type(starAm.Passives) == "table" then
        for _, pName in pairs(starAm.Passives) do
          if tostring(pName) == targetPassive or string.find(tostring(pName), targetPassive, 1, true) then
            tel.hasTargetSsaPassive = true
          end
        end
      end
      if type(starAm.Mods) == "table" then
        for _, m in pairs(starAm.Mods) do
          local desc = type(m) == "table" and (m.Desc or m.Passive or m[1]) or m
          if (not desc or desc == m) and type(m) == "table" and Atlas.Modules and Atlas.Modules.StatModifiers and type(Atlas.Modules.StatModifiers.Description) == "function" then
            local okM, modDesc = pcall(Atlas.ClientStatCache, Atlas.Modules.StatModifiers.Description, m)
            if okM and type(modDesc) == "string" then
              desc = modDesc
            end
          end
          if desc and string.find(tostring(desc), targetPassive, 1, true) then
            tel.hasTargetSsaPassive = true
          end
        end
      end
    end
    local moonAm = amulets.Moon
    if type(moonAm) == "table" then
      local isGoodMoonDesc = (prof and type(prof.IsGoodMoonDesc) == "function") and prof.IsGoodMoonDesc or function(s)
        if type(s) ~= "string" then return false end
        return string.find(s, "Bond From Treats", 1, true) ~= nil
          or string.find(s, "Honey Per Pollen", 1, true) ~= nil
          or string.find(s, "Instant Conversion", 1, true) ~= nil
      end
      if Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
        local okDesc, descStr = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, moonAm)
        if okDesc and type(descStr) == "string" then
          if isGoodMoonDesc(descStr) then
            tel.moonHasGoodStat = true
          end
          for line in string.gmatch(descStr, "[^\r\n]+") do
            local clean = string.gsub(line, ",", "")
            local capNum = string.match(clean, "%+(%d+)%s+Capacity")
            if capNum then
              tel.moonCapacity = math.max(tel.moonCapacity, tonumber(capNum) or 0)
            end
          end
        end
      end
      if type(moonAm.Mods) == "table" then
        for _, m in pairs(moonAm.Mods) do
          if type(m) == "table" and (m.Type == "Capacity" or (type(m.Desc) == "string" and string.find(m.Desc, "Capacity", 1, true))) then
            tel.moonCapacity = math.max(tel.moonCapacity, tonumber(m.Value) or tonumber(m.Amount) or 0)
          end
          local md = type(m) == "table" and (m.Desc or m.Type or m[1]) or m
          if isGoodMoonDesc(tostring(md or "")) then
            tel.moonHasGoodStat = true
          end
        end
      end
      tel.moonMaxed = (tel.moonCapacity >= 250000 and tel.moonHasGoodStat == true)
    end

    return tel
  end

  -- === Next Gear Finder & 8-Stage + Gear-Gap Sprint Classifier ===

  local function buildMaskRankMap(prof, color)
    local maskPref = (prof.MaskPreference and prof.MaskPreference[color]) or {}
    local maskRank = {}
    for rank, mName in ipairs(maskPref) do
      maskRank[mName] = rank
    end
    return maskPref, maskRank
  end

  local function hasGearOrBetter(h, tel, stats, itemName, bestIdxCache, maskPref, maskRank)
    local cat, idx, list, pkgCat = h.findItemSpec(itemName)
    local ownedMap = (type(tel) == "table" and (tel.ownedByName or tel.ownedGear or tel.owned)) or {}
    if ownedMap[itemName] == true then
      return true, cat, idx, list, pkgCat
    end
    if not cat or cat == "planters" then
      return false, cat, idx, list, pkgCat
    end
    if cat == "Hat" then
      local targetRank = maskRank and maskRank[itemName]
      if targetRank then
        for r = 1, targetRank - 1 do
          if ownedMap[maskPref[r]] == true then
            return true, cat, idx, list, pkgCat
          end
        end
      end
      return false, cat, idx, list, pkgCat
    end
    local curBest = bestIdxCache[cat]
    if not curBest then
      curBest = h.getBestOwnedIndex(stats, cat, pkgCat, list, bestIdxCache)
    end
    if curBest < idx and type(list) == "table" then
      for i = idx + 1, #list do
        if ownedMap[list[i]] == true then
          curBest = i
          break
        end
      end
    end
    return (curBest >= idx), cat, idx, list, pkgCat
  end

  local function getPetalMissingSJ(h, tel, stats, bestIdxCache, maskPref, maskRank)
    if not h or not tel then
      return 0, true, true
    end
    local cache = bestIdxCache or {}
    local hasBelt = hasGearOrBetter(h, tel, stats, "Petal Belt", cache, maskPref, maskRank)
    local hasWand = hasGearOrBetter(h, tel, stats, "Petal Wand", cache, maskPref, maskRank)
    return (not hasBelt and 25 or 0) + (not hasWand and 10 or 0), hasBelt, hasWand
  end
  AutoProg.GetPetalMissingSJ = function(tel, stats)
    local hLoc, profLoc = H(), P()
    local mp, mr
    if profLoc and tel then mp, mr = buildMaskRankMap(profLoc, tel.color) end
    return getPetalMissingSJ(hLoc, tel, stats, {}, mp, mr)
  end

  local function findNextGearTarget(tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    local h = H()
    local prof = P()
    if not (h and prof) then
      return nil, nil, false, {}
    end
    h.ensureShopItemIndex()

    local ladder = prof.GetGearLadder(tel.color, cfg.first_petal)
    bestIdxCache = bestIdxCache or {}
    if not maskPref then
      maskPref, maskRank = buildMaskRankMap(prof, tel.color)
    end

    local primaryTarget = nil
    local firstAffordable = nil
    local allMissingMats = {}
    local seenMissingMat = {}
    local wantedFruits = {}
    local MAT_TO_FRUIT = {
      BlueExtract = "Blueberry",
      RedExtract = "Strawberry",
      Oil = "SunflowerSeed",
      Enzymes = "Pineapple",
      TropicalDrink = "Coconut",
      Blueberry = "Blueberry",
      Strawberry = "Strawberry",
      SunflowerSeed = "SunflowerSeed",
      Pineapple = "Pineapple",
      Coconut = "Coconut",
    }

    local function evalItemEntry(stageNum, itemName, exactOnly)
      local owned, cat, _, _, pkgCat = hasGearOrBetter(h, tel, stats, itemName, bestIdxCache, maskPref, maskRank)
      if exactOnly and owned then
        owned = (tel.ownedByName[itemName] == true)
      end
      if owned or not cat then
        return nil
      end
      local shopName = resolveShopName(h, itemName)
      local canReachShop = false
      local shopBlocked = false
      if shopName == "LavaShop" then
        -- C4 fix: allow one-shot safe WithTempTween to LavaShop (Demon Mask) even in Walk mode
        canReachShop = h.canAccessShop("RedHQ", stats) and (tel.beeCount >= 15)
      elseif shopName == "DiamondMaskShop" then
        canReachShop = (tel.beeCount >= 15) and (cfg.movement_mode ~= "Walk" or tel.hasGlider)
      elseif shopName == "CoconutShop" then
        local requireCoconut = (not cfg or cfg.farm_crab ~= false) and ((tonumber(cfg and cfg.target_level) or 12) >= 11)
        local canAccessCoco = h.canAccessShop("CoconutShop", stats)
        if not requireCoconut and not canAccessCoco then
          return nil
        end
        -- Keep CoconutShop targets planned/reserved at 35+ bees when Coconut gear is required (or crab already dead)
        canReachShop = (tel.beeCount >= 35)
        shopBlocked = not canAccessCoco
      elseif shopName then
        canReachShop = h.canAccessShop(shopName, stats)
      end
      if not canReachShop then
        return nil
      end
      local pkg = { Type = itemName, Category = pkgCat }
      if cat == "planters" then pkg.Amount = 1 end
      local okCost, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
      if not (okCost and type(rawCosts) == "table") then
        return nil
      end
      local costs = rawCosts[1] and rawCosts or { rawCosts }
      local reqLines = {}
      local missingMats = {}
      local missingSummary = {}
      local reqMatTypes = {}
      local honeyCost = 0
      local canAfford = true
      local matsReady = true
      local totalParts = 0
      local doneRatioSum = 0
      local matParts = 0
      local matDoneSum = 0

      for _, cost in ipairs(costs) do
        if type(cost) == "table" then
          if cost.Category == "Honey" then
            honeyCost = tonumber(cost.Amount) or 0
            local haveH = math.max(0, math.floor(tel.honey or 0))
            local frac = (honeyCost > 0) and math.min(1, haveH / honeyCost) or 1
            totalParts = totalParts + 1
            doneRatioSum = doneRatioSum + frac
            if haveH < honeyCost then
              table.insert(reqLines, "<font color=\"#FB7185\">[-] " .. Atlas.Utils.FormatNumber(haveH) .. " / " .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
              table.insert(missingSummary, Atlas.Utils.FormatNumber(honeyCost - haveH) .. " Honey")
              canAfford = false
            else
              table.insert(reqLines, "<font color=\"#34D399\">[+] " .. Atlas.Utils.FormatNumber(math.min(haveH, honeyCost)) .. " / " .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
            end
          else
            local display = h.getEggDisplayName(cost.Type, cost.Category)
            local amt = tonumber(cost.Amount) or 1
            if cost.Type then
              reqMatTypes[cost.Type] = math.max(reqMatTypes[cost.Type] or 0, amt)
            end
            local okHas, hasIt = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.PlayerHas, cost, stats)
            local haveAmt = 0
            if cost.Type == "Ticket" or cost.Category == "Tickets" then
              haveAmt = tel.tickets or 0
            elseif type(stats.Eggs) == "table" and cost.Type and stats.Eggs[cost.Type] ~= nil then
              haveAmt = tonumber(stats.Eggs[cost.Type]) or 0
            elseif okHas and hasIt then
              haveAmt = amt
            end
            local frac = (amt > 0) and math.min(1, ((okHas and hasIt) and amt or haveAmt) / amt) or 1
            totalParts = totalParts + 1
            doneRatioSum = doneRatioSum + frac
            matParts = matParts + 1
            matDoneSum = matDoneSum + frac
            local isCraftable = (cfg.craft_gear_mats and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] ~= nil) == true
            if okHas and hasIt then
              table.insert(reqLines, "<font color=\"#34D399\">[+] " .. math.max(haveAmt, amt) .. " / " .. amt .. " " .. escRT(display) .. "</font>")
            else
              local craftTag = isCraftable and " <font color=\"#FBBF24\">[Craft]</font>" or ""
              table.insert(reqLines, "<font color=\"#FB7185\">[-] " .. haveAmt .. " / " .. amt .. " " .. escRT(display) .. craftTag .. "</font>")
              table.insert(missingSummary, math.max(1, amt - haveAmt) .. "x " .. display)
              canAfford = false
              matsReady = false
              if cost.Type and MAT_TO_FRUIT[cost.Type] then
                wantedFruits[MAT_TO_FRUIT[cost.Type]] = true
              end
              if isCraftable then
                local matReq = { Cost = cost, Item = itemName }
                table.insert(missingMats, matReq)
                if not seenMissingMat[cost.Type] then
                  seenMissingMat[cost.Type] = true
                  table.insert(allMissingMats, matReq)
                end
              end
            end
          end
        end
      end

      if shopBlocked then
        canAfford = false
      end
      local goalPct = (totalParts > 0) and math.floor((doneRatioSum / totalParts) * 100 + 0.5) or (canAfford and 100 or 0)
      local matsProgress = (matParts > 0) and (matDoneSum / matParts) or 1.0
      return {
        itemName = itemName,
        shopName = shopName,
        shopBlocked = shopBlocked,
        pkg = pkg,
        stage = stageNum,
        honeyCost = honeyCost,
        canAfford = canAfford,
        matsReady = matsReady,
        matsProgress = matsProgress,
        reqMatTypes = reqMatTypes,
        goalPct = goalPct,
        missingSummary = missingSummary,
        reqText = table.concat(reqLines, "\n"),
        missingMats = missingMats,
      }
    end

    local function conflictsWithPrimary(entry, prim)
      if not prim then return false end
      if entry.itemName == prim.itemName then return false end
      local eggsNow = type(stats.Eggs) == "table" and stats.Eggs or {}
      local primIsPetal = (prim.itemName == "Petal Belt" or prim.itemName == "Petal Wand")
      local entryIsPetal = (entry.itemName == "Petal Belt" or entry.itemName == "Petal Wand")
      local primBlockedOnPetal = primIsPetal and ((tel.spiritPetals or 0) <= 0)
      -- H8 + Audit 39 fix: check TRUE material surplus instead of binary key overlap,
      -- and let non-Petal items proceed when primary Petal is blocked on 0 Spirit Petals if surplus mats exist!
      local entryUsesMats = (type(entry.reqMatTypes) == "table" and next(entry.reqMatTypes) ~= nil)
      if entry.stage ~= prim.stage and (prim.matsReady or entryUsesMats) then
        return true
      end
      -- Joint Petal protection: with only 1 Spirit Petal, never let the 2nd Petal item jump ahead of the 1st
      if primIsPetal and entryIsPetal and (tel.spiritPetals or 0) < 2 then
        return true
      end
      if type(prim.reqMatTypes) == "table" and type(entry.reqMatTypes) == "table" then
        for mType, entryAmt in pairs(entry.reqMatTypes) do
          local primAmt = tonumber(prim.reqMatTypes[mType]) or 0
          if primAmt > 0 then
            local eAmt = tonumber(entryAmt) or 0
            local haveM = (mType == "SpiritPetal" or mType == resolveSpiritPetalKey())
              and (tonumber(eggsNow[mType]) or (tel.spiritPetals or 0))
              or (tonumber(eggsNow[mType]) or 0)
            if haveM < (primAmt + eAmt) then
              return true
            end
          end
        end
      end
      if prim.matsReady and (not primBlockedOnPetal) and (prim.honeyCost or 0) > 0 and ((tel.honey or 0) - (entry.honeyCost or 0)) < prim.honeyCost then
        return true
      end
      return false
    end

    local petalEntries = {}
    for _, stageGroup in ipairs(ladder) do
      if tel.beeCount >= stageGroup.minBees then
        for _, itemName in ipairs(stageGroup.items) do
          local entry = evalItemEntry(stageGroup.stage, itemName)
          if entry then
            if itemName == "Petal Belt" or itemName == "Petal Wand" then
              petalEntries[itemName] = entry
            end
            if not primaryTarget then
              primaryTarget = entry
            end
            if entry.canAfford and not firstAffordable and not conflictsWithPrimary(entry, primaryTarget) then
              firstAffordable = entry
            end
          end
        end
      end
    end

    -- Joint Petal Belt + Petal Wand cumulative Honey reservation when >= 2 Spirit Petals & combined mats ready
    if primaryTarget and petalEntries["Petal Belt"] and petalEntries["Petal Wand"] and (tel.spiritPetals or 0) >= 2 then
      local pBelt, pWand = petalEntries["Petal Belt"], petalEntries["Petal Wand"]
      local eggsNow = type(stats.Eggs) == "table" and stats.Eggs or {}
      local combinedMats = {}
      for _, pe in ipairs({ pBelt, pWand }) do
        for mType, amt in pairs(pe.reqMatTypes or {}) do
          combinedMats[mType] = (combinedMats[mType] or 0) + (tonumber(amt) or 0)
        end
      end
      local bothMatsReady = true
      for mType, totAmt in pairs(combinedMats) do
        local haveM = (mType == "SpiritPetal" or mType == resolveSpiritPetalKey())
          and (tel.spiritPetals or 0)
          or (tonumber(eggsNow[mType]) or 0)
        if haveM < totAmt then
          bothMatsReady = false
          break
        end
      end
      if bothMatsReady then
        primaryTarget.jointPetalMatsReady = true
        primaryTarget.jointPetalHoneyCost = (pBelt.honeyCost or 0) + (pWand.honeyCost or 0)
      end
    end

    -- Opportunistic Honey Mask (User Q2): default Blue path is Bubble -> Diamond without locking Gold Eggs;
    -- ONLY grab Honey Mask if >=5 Gold Eggs already owned + surplus Oil/Enzymes + Guards owned (never steals mats from primaryTarget)
    if tel.color == "Blue" and not tel.hasHoneyMask and not tel.hasEndgameMask
      and tel.beeCount >= 15 and tel.goldEggs >= 5
      and tel.ownedByName["Bubble Mask"] and tel.hasCobaltGuard and tel.hasCrimsonGuard then
      local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
      local needOil = (primaryTarget and primaryTarget.reqMatTypes and primaryTarget.reqMatTypes.Oil) or 0
      local needEnz = (primaryTarget and primaryTarget.reqMatTypes and primaryTarget.reqMatTypes.Enzymes) or 0
      if (tonumber(eggs.Oil) or 0) >= (50 + needOil) and (tonumber(eggs.Enzymes) or 0) >= (25 + needEnz) then
        local hmEntry = evalItemEntry(4, "Honey Mask", true)
        if hmEntry and hmEntry.canAfford and not firstAffordable then
          if not (primaryTarget and primaryTarget.matsReady and (tel.honey - hmEntry.honeyCost) < (primaryTarget.honeyCost or 0)) then
            hmEntry.opportunistic = true
            firstAffordable = hmEntry
          end
        end
      end
    end

    local chosen = firstAffordable or primaryTarget
    if chosen then
      chosen.allMissingMats = allMissingMats
      chosen.wantedFruits = wantedFruits
      chosen.primaryTarget = primaryTarget
    end
    return chosen
  end

  local function isStage5GearComplete(h, tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    if not tel.hasEndgameMask then return false end
    -- M1 fix: deterministic requireCoconut (no oscillation on crabAlive when farm_crab == false)
    local requireCoconut = (not cfg or cfg.farm_crab ~= false) and ((tonumber(cfg and cfg.target_level) or 12) >= 11)
    if requireCoconut then
      if not tel.hasCoconutCanister then return false end
      if not hasGearOrBetter(h, tel, stats, "Coconut Clogs", bestIdxCache, maskPref, maskRank) then return false end
    end
    if not hasGearOrBetter(h, tel, stats, "Petal Belt", bestIdxCache, maskPref, maskRank) then return false end
    if not hasGearOrBetter(h, tel, stats, "Petal Wand", bestIdxCache, maskPref, maskRank) then return false end
    return true
  end

  local function isTargetHiveReady(tel, cfg)
    local prof = P()
    local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
    for beeName, req in pairs(neededCounts) do
      if beeName == "Basic" and cfg.roll_gifted_basic ~= true and (tel.hiveCounts.Basic or 0) == 0 then
        continue
      end
      if (tel.hiveCounts[beeName] or 0) < req then
        return false, beeName, tel.hiveCounts[beeName] or 0, req
      end
    end
    return true
  end

  -- Forward declaration for slot cost helper used inside EvaluateState & Honey Ledger
  local getNextHiveSlotCost

  function AutoProg.EvaluateState(tel, stats, cfg)
    local h = H()
    local prof = P()
    local bestIdxCache = {}
    local maskPref, maskRank = buildMaskRankMap(prof, tel.color)
    local nextGear = findNextGearTarget(tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    local primaryGear = (nextGear and nextGear.primaryTarget) or nextGear

    -- Check lagging behind key gear milestone (owning superior gear satisfies earlier tiers)
    local laggingGear = false
    for _, ms in ipairs(prof.GetKeyGearMilestones(tel.color)) do
      if tel.beeCount >= ms.minBees then
        for _, reqItem in ipairs(ms.req) do
          if not hasGearOrBetter(h, tel, stats, reqItem, bestIdxCache, maskPref, maskRank) then
            laggingGear = true
            break
          end
        end
      end
      if laggingGear then break end
    end

    local targetBees = tonumber(cfg.target_bees) or 50
    local matsOnlyWait = (primaryGear ~= nil and primaryGear.matsReady and not primaryGear.canAfford and (primaryGear.honeyCost or 0) > 0)
    local matsBlocked = (primaryGear ~= nil and not primaryGear.matsReady)
    local stage5Done = (targetBees < 35) or isStage5GearComplete(h, tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    local ssaDone = (targetBees < 40) or (not cfg.auto_amulets) or tel.hasTargetSsaPassive
    local hiveTargetDone = (targetBees < 15) or isTargetHiveReady(tel, cfg)
    local beesDone = tel.beeCount >= targetBees
    local levelDone = tel.minBeeLevel >= (cfg.target_level or 12)

    local floors = prof.StageLevelFloors or { 3, 5, 7, 8, 10, 12, 12 }
    local stage = 1
    local stageName = "1. Fresh Start"
    local stageBeeCap = 5
    local stageLevelFloor = floors[1] or 3

    if tel.beeCount < math.min(5, targetBees) then
      stage = 1
      stageName = "1. Fresh Start"
      stageBeeCap = 5
      stageLevelFloor = floors[1] or 3
    elseif tel.beeCount < math.min(15, targetBees) then
      stage = 2
      stageName = "2. Early Zones"
      stageBeeCap = 15
      stageLevelFloor = floors[2] or 5
    elseif tel.beeCount < math.min(25, targetBees) then
      stage = 3
      stageName = "3. Mid-Early"
      stageBeeCap = 25
      stageLevelFloor = floors[3] or 7
    elseif tel.beeCount < math.min(35, targetBees) then
      stage = 4
      stageName = "4. Mountain Top"
      stageBeeCap = 35
      stageLevelFloor = floors[4] or 8
    elseif tel.beeCount < math.min(45, targetBees) or not stage5Done then
      stage = 5
      stageName = "5. Spirit & Coconut"
      stageBeeCap = 45
      stageLevelFloor = math.min(cfg.target_level or 12, floors[5] or 10)
    elseif not ssaDone then
      stage = 6
      stageName = "6. 40 Gifted & SSA"
      stageBeeCap = 45 -- Do NOT waste Honey on 46-50 before SSA!
      stageLevelFloor = math.min(cfg.target_level or 12, floors[6] or 12)
    elseif not (beesDone and levelDone and hiveTargetDone) then
      stage = 7
      stageName = "7. Target Hive & Levels"
      stageBeeCap = cfg.target_bees or 50
      stageLevelFloor = cfg.target_level or 12
    else
      stage = 8
      stageName = "8. Goal Reached"
      stageBeeCap = cfg.target_bees or 50
      stageLevelFloor = cfg.target_level or 12
    end

    -- 6-Mode Continuous Progression Director (replaces broken binary gearSprint)
    local hph = updateRollingHph(tel.honey, os.clock())
    local slotCost = (getNextHiveSlotCost and tel.beeCount < math.min(stageBeeCap, cfg.target_bees or 50))
      and getNextHiveSlotCost(tel, stats) or nil
    local nextZoneGate = (tel.beeCount < 5 and 5) or (tel.beeCount < 10 and 10) or (tel.beeCount < 15 and 15)
      or (tel.beeCount < 25 and 25) or (tel.beeCount < 35 and 35) or nil
    local nearZoneGate = nextZoneGate and ((nextZoneGate - tel.beeCount) <= 3) and (not laggingGear)
    local slotFastEta = slotCost and (slotCost <= math.max((tel.honey or 0) * 2.5, (hph / 60) * 45, 250000))

    local directorMode = "QUEST_SYNERGY"
    if stage == 8 then
      directorMode = (cfg.after_goal == "Stop") and "GOAL_STOP" or "GOAL_FARM"
    elseif stage == 7 then
      directorMode = "HIVE_BUILD"
    elseif stage == 6 then
      directorMode = "GIFTED_SSA"
    elseif nearZoneGate and slotFastEta and not (primaryGear and primaryGear.canAfford) then
      directorMode = "ZONE_RUSH"
    elseif matsOnlyWait or (laggingGear and not matsBlocked) then
      directorMode = "HONEY_SPRINT"
    elseif matsBlocked then
      directorMode = "MAT_HARVEST"
    else
      directorMode = "QUEST_SYNERGY"
    end

    local etaSec = nil
    local needHoney = 0
    if directorMode == "ZONE_RUSH" and slotCost then
      needHoney = math.max(0, slotCost - (tel.honey or 0))
    elseif primaryGear and (primaryGear.honeyCost or 0) > (tel.honey or 0) then
      needHoney = primaryGear.honeyCost - (tel.honey or 0)
    elseif stage == 6 and tel.discoveredGiftedCount >= 40 and not tel.hasTargetSsaPassive then
      needHoney = math.max(0, 10000000000 - (tel.honey or 0))
    end
    if needHoney > 0 and hph > 0 then
      etaSec = (needHoney / hph) * 3600
    end

    -- Backwards-compat flag: true ONLY in honey-saving modes (NEVER pauses quests/badges!)
    local gearSprint = (directorMode == "HONEY_SPRINT" or directorMode == "ZONE_RUSH")

    return {
      stage = stage,
      stageName = stageName,
      directorMode = directorMode,
      gearSprint = gearSprint,
      laggingGear = laggingGear,
      matsBlocked = matsBlocked,
      rollingHph = hph,
      etaSec = etaSec,
      slotCost = slotCost,
      stageBeeCap = math.min(stageBeeCap, cfg.target_bees or 50),
      stageLevelFloor = math.min(stageLevelFloor, cfg.target_level or 12),
      nextGear = nextGear,
      primaryGear = primaryGear,
      goalReached = (stage == 8),
    }
  end

  -- === Full Subsystem Orchestrator (Ignores Manual Tab Settings Completely) ===

  local function pickOptimalFields(tel, stage, cfg)
    local isRed = (cfg.hive_color == "Red")

    local bestBlue = "Blue Flower Field"
    if tel.beeCount >= 15 then
      bestBlue = "Pine Tree Forest"
    elseif tel.beeCount >= 5 then
      bestBlue = "Bamboo Field"
    end

    local bestRed = "Mushroom Field"
    if tel.beeCount >= 35 then
      bestRed = "Pepper Patch"
    elseif tel.beeCount >= 15 then
      bestRed = "Rose Field"
    elseif tel.beeCount >= 5 then
      bestRed = "Strawberry Field"
    end

    local bestWhite = "Dandelion Field"
    local crabAlive = (Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" and Atlas.Features.IsMonsterReady("CoconutCrab") == true) or false
    if tel.beeCount >= 35 and not crabAlive then
      bestWhite = "Coconut Field"
    elseif tel.beeCount >= 15 then
      bestWhite = "Pumpkin Patch"
    elseif tel.beeCount >= 10 then
      bestWhite = "Pineapple Patch"
    elseif tel.beeCount >= 5 then
      bestWhite = "Spider Field"
    end

    local field1 = isRed and bestRed or bestBlue
    return field1, bestBlue, bestRed, bestWhite
  end

  local function buildAllowedPlantersMap(tel)
    local map = {}
    local pDefs = Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
    for _, pname in ipairs(P().PlanterPreference) do
      local def = type(pDefs) == "table" and pDefs[pname] or nil
      local disp = (type(def) == "table" and type(def.DisplayName) == "string" and def.DisplayName)
        or string.gsub(pname, "Planter$", " Planter")
      if tel.ownedPlanters[pname] or tel.ownedPlanters[disp] then
        map[disp] = true
      end
    end
    return map
  end

  getNextHiveSlotCost = function(tel, stats)
    if not (Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost) then
      return nil
    end
    local pkg = nil
    if (tonumber(tel and tel.beeCount) or 0) < (tonumber(tel and tel.unlockedSlots) or 0) then
      pkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
    else
      local slotCfg = Atlas.Data.ShopItems and Atlas.Data.ShopItems.ProgressionConfig and Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage
      if type(slotCfg) == "table" and slotCfg.Category and slotCfg.Type then
        pkg = { Category = slotCfg.Category, Type = slotCfg.Type, Amount = slotCfg.Amount or 1 }
      end
    end
    if not pkg then
      return nil
    end
    local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
    local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
    return (type(cEntry) == "table" and tonumber(cEntry.Amount)) or nil
  end

  local function computeEconomyPlan(tel, st, stats, cfg, questNeeds, eventGoal)
    local prof = P()
    local honey = tonumber(tel and tel.honey) or 0
    local hph = (st and tonumber(st.rollingHph)) or (session.rollingHph or 0)
    local slotReserve = 0
    local gearReserve = 0
    local amuletReserve = 0

    -- Tier 1A: Primary Gear — reserve 100% ONLY when materials are actually ready (or no mats missing)!
    -- Never freeze honey indefinitely while blocked on missing Stingers/Extracts/Glitter!
    local pg = st and (st.primaryGear or st.nextGear)
    local pgCost = (pg and tonumber(pg.honeyCost)) or 0
    if pg and pgCost > 0 then
      local matsDone = (pg.matsReady == true)
      if matsDone then
        gearReserve = pgCost
      end
    end
    if pg and pg.jointPetalMatsReady and (tonumber(pg.jointPetalHoneyCost) or 0) > gearReserve then
      gearReserve = tonumber(pg.jointPetalHoneyCost) or gearReserve
    end

    -- Tier 1B: Next Hive Slot — reserve when on Zone Rush / cheap early slot / already >= 50% saved toward it
    local slotCost = nil
    if st and (tel.beeCount or 0) < (st.stageBeeCap or 50) then
      slotCost = st.slotCost or getNextHiveSlotCost(tel, stats)
      if slotCost and slotCost > 0 then
        local gearBlocksSlot = (gearReserve > 0 and gearReserve <= slotCost and pg and pg.matsReady)
        local isZoneRush = (st.directorMode == "ZONE_RUSH") or ((tel.beeCount or 0) < 15)
        local halfwayToSlot = (honey >= slotCost * 0.50)
        if not gearBlocksSlot and (isZoneRush or halfwayToSlot or st.stage == 7) then
          slotReserve = slotCost
        end
      end
    end

    -- Tier 1C: Supreme Star Amulet (10B) once >= 40 Gifted types are actually discovered
    local nextStarTierCost = 0
    if cfg and cfg.auto_amulets and prof and type(prof.StarAmuletTiers) == "table" then
      local tierRank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
      local curRank = tierRank[tel.currentStarAmuletTier] or 0
      for i = #prof.StarAmuletTiers, 1, -1 do
        local info = prof.StarAmuletTiers[i]
        if (tel.discoveredGiftedCount or 0) >= info.gifted then
          if info.tier == "Supreme" and not tel.hasTargetSsaPassive and st and st.stage >= 6 then
            amuletReserve = math.max(amuletReserve, info.cost)
            break
          elseif (tierRank[info.tier] or 0) > curRank and not tel.hasTargetSsaPassive then
            nextStarTierCost = info.cost
            break
          end
        end
      end
    end

    local tier1Reserve = math.max(slotReserve, gearReserve, amuletReserve)
    local availableT2 = math.max(0, honey - tier1Reserve)

    -- Tier 2 pending cost estimate (Mother Bear Treats + Mother Level + Vicious Lv12 + Stage Level Floor + Star Amulet Tier)
    local tier2PendingCost = 0
    local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
    local multTbl = type(stats) == "table" and stats.ModifierCaches and stats.ModifierCaches.Value and stats.ModifierCaches.Value.TreatBondMultiplier
    local bondMult = (type(multTbl) == "table" and tonumber(multTbl._)) or 1
    if bondMult <= 0 then bondMult = 1 end
    local haveTreats = (type(stats) == "table" and stats.Eggs and tonumber(stats.Eggs.Treat)) or 0
    local treatDemand = 0

    if type(questNeeds) == "table" and type(questNeeds.feed) == "table" then
      for _, need in ipairs(questNeeds.feed) do
        if need.item == "Treat" then
          treatDemand = treatDemand + math.max(0, tonumber(need.amount) or 0)
        end
      end
    end

    local qdSnap = Atlas.State and Atlas.State.QuestDirector
    local motherReqs = qdSnap and qdSnap.needs and qdSnap.needs.motherLevelReqs
    if type(motherReqs) == "table" and #motherReqs > 0 and type(lvlMap) == "table" and type(stats) == "table" and type(stats.Honeycomb) == "table" then
      local cells = {}
      for _, col in pairs(stats.Honeycomb) do
        if type(col) == "table" then
          for _, cell in pairs(col) do
            if type(cell) == "table" and type(cell.Type) == "string" then
              local cl = tonumber(cell.Lvl) or 1
              local cb = math.max(tonumber(lvlMap[cl]) or 0, tonumber(cell.Bond) or 0)
              table.insert(cells, { lvl = cl, bond = cb })
            end
          end
        end
      end
      table.sort(cells, function(a, b)
        if a.lvl ~= b.lvl then return a.lvl > b.lvl end
        return a.bond > b.bond
      end)
      local lvlTreats = 0
      for _, req in ipairs(motherReqs) do
        local reqLvl = tonumber(req.level) or 0
        local reqCnt = tonumber(req.count) or 1
        local goalBond = lvlMap[reqLvl]
        if reqLvl > 0 and goalBond then
          local haveAt = 0
          local toPush = {}
          for _, c in ipairs(cells) do
            if c.lvl >= reqLvl then
              haveAt = haveAt + 1
            else
              table.insert(toPush, c)
            end
          end
          local miss = math.max(0, reqCnt - haveAt)
          for idx = 1, math.min(miss, #toPush) do
            local needB = math.max(0, goalBond - toPush[idx].bond)
            lvlTreats = lvlTreats + math.ceil(needB / (10 * bondMult))
          end
        end
      end
      treatDemand = math.max(treatDemand, lvlTreats)
    end

    if (cfg and cfg.farm_crab ~= false) and (tel.beeCount or 0) >= 35 and tel.hasVicious and (tel.viciousLevel or 1) < 12 and tel.viciousSlot and type(lvlMap) == "table" and lvlMap[12] then
      local vs = tel.viciousSlot
      local baseB = tonumber(lvlMap[vs.lvl]) or 0
      local curB = math.max(baseB, tonumber(vs.bond) or 0)
      local needB = math.max(0, (tonumber(lvlMap[12]) or 0) - curB)
      treatDemand = treatDemand + math.ceil(needB / (10 * bondMult))
    end

    if treatDemand > haveTreats then
      tier2PendingCost = tier2PendingCost + (treatDemand - haveTreats) * 10000
    end
    if nextStarTierCost > 0 then
      tier2PendingCost = tier2PendingCost + nextStarTierCost
    end

    local availableT3 = math.max(0, availableT2 - tier2PendingCost)
    local scaleCost = math.max(slotCost or 0, pgCost, hph * 0.5, 500000)

    if Atlas.State and cfg and cfg.enabled == true then
      Atlas.State.AutoProgReservedHoney = tier1Reserve
    end
    return {
      honey = honey,
      reserved = tier1Reserve,
      tier1Reserve = tier1Reserve,
      freeHoney = availableT2,
      availableT2 = availableT2,
      availableT3 = availableT3,
      tier2PendingCost = tier2PendingCost,
      slotReserve = slotReserve,
      gearReserve = gearReserve,
      amuletReserve = amuletReserve,
      nextStarTierCost = nextStarTierCost,
      slotCost = slotCost,
      scaleCost = scaleCost,
      hph = hph,
    }
  end
  AutoProg.ComputeEconomyPlan = computeEconomyPlan

  local function computeHoneyLedger(tel, st, stats, cfg, questNeeds, eventGoal)
    return computeEconomyPlan(tel, st, stats, cfg, questNeeds, eventGoal)
  end
  AutoProg.ComputeHoneyLedger = computeHoneyLedger

  local function isStorylineBearDone(bearName, stats)
    if session.completedClaimBears[bearName] then
      return true
    end
    if type(stats) == "table" and bearName == "Black Bear" then
      local completed = stats.Quests and stats.Quests.Completed
      if type(completed) == "table" then
        if completed["Mythic In The Making"] then
          return true
        end
        for _, v in ipairs(completed) do
          if v == "Mythic In The Making" then
            return true
          end
        end
      end
      local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
      local active = stats.Quests and stats.Quests.Active
      if type(qTypes) == "table" and type(active) == "table" then
        for _, q in ipairs(active) do
          local def = q and q.Name and qTypes[q.Name]
          if type(def) == "table" and def.NPC == "Black Bear" and def.Repeatable == true then
            return true
          end
        end
      end
    end
    local npcs = Atlas.Modules and Atlas.Modules.NPCs
    if type(npcs) == "table" and type(npcs.GetNextEventPhase) == "function" and type(stats) == "table" then
      local okP, phase = pcall(Atlas.ClientStatCache, npcs.GetNextEventPhase, bearName, stats)
      if okP and bearName == "Black Bear" and type(phase) == "number" then
        local bbDef = Atlas.Modules and Atlas.Modules.NPCTypes and Atlas.Modules.NPCTypes["Black Bear"]
        local evTbl = type(bbDef) == "table" and type(bbDef.Events) == "table" and bbDef.Events[phase] or nil
        if type(evTbl) == "table" and evTbl.Type == "Repeat Quest" then
          return true
        end
      end
      if okP and phase == nil then
        -- Only treat GetNextEventPhase == nil as finished if this bear has NO active quest AND >= 1 completed quest of its own
        local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
        local active = stats.Quests and stats.Quests.Active
        local completed = stats.Quests and stats.Quests.Completed
        if type(qTypes) == "table" and type(completed) == "table" then
          local hasActive = false
          if type(active) == "table" then
            for _, q in ipairs(active) do
              local def = q and q.Name and qTypes[q.Name]
              if type(def) == "table" and def.NPC == bearName then
                hasActive = true
                break
              end
            end
          end
          if not hasActive then
            for k, v in pairs(completed) do
              local qn = (type(k) == "string" and v) and k or (type(v) == "string" and v or nil)
              local def = qn and qTypes[qn]
              if type(def) == "table" and def.NPC == bearName then
                return true
              end
            end
          end
        end
      end
    end
    return false
  end

  function AutoProg.BuildDesiredConfig(tel, st, stats, cfg)
    local field1, bestBlue, bestRed, bestWhite = pickOptimalFields(tel, st.stage, cfg)
    local isRed = (cfg.hive_color == "Red")
    local prof = P()
    local gates = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}
    local moveMode = (cfg.movement_mode == "Tween") and "Tween" or "Walk"
    local hasUpv = (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue) and Atlas.Runtime.hasGetUpvalue()
      or (type(debug) == "table" and type(debug.getupvalue) == "function")
    local canTrackPlanters = true
    local canTrackMM = hasUpv or (type(firesignal) == "function")
      or (Atlas.Runtime and type(Atlas.Runtime.clickButton) == "function")
    local rawAllowedPlanters = (tel.ownedPlanterCount > 0 and canTrackPlanters) and buildAllowedPlantersMap(tel) or nil
    local hasPlanters = (type(rawAllowedPlanters) == "table" and next(rawAllowedPlanters) ~= nil)
    local allowedPlanters = hasPlanters and rawAllowedPlanters or false
    local ledger = computeHoneyLedger(tel, st, stats, cfg)
    local reservedHoney = ledger.reserved
    local freeHoney = ledger.freeHoney
    local mode = st.directorMode or "QUEST_SYNERGY"
    local isHoneySavingMode = (st.gearSprint == true)
    -- H1 fix: NEVER suppress needGateBadges or quests during gearSprint!
    local needGateBadges = (tel.beeCount >= 15)
      and ((gates.BadgeGuild ~= true) or (tel.beeCount >= 20 and gates.AceRoom ~= true))
    -- Track completed finite storyline bears if claimquests removed them from claim map
    if Atlas.State.AutoProgLocked and Atlas.Config and Atlas.Config.autoquest and type(Atlas.Config.autoquest.claim) == "table" then
      local finiteBears = {
        ["Black Bear"] = true, ["Mother Bear"] = true, ["Panda Bear"] = true,
        ["Science Bear"] = true, ["Dapper Bear"] = true, ["Onett"] = true, ["Spirit Bear"] = true,
      }
      for bearName in pairs(session.appliedClaimBears) do
        if finiteBears[bearName] and Atlas.Config.autoquest.claim[bearName] == nil then
          session.completedClaimBears[bearName] = true
        end
      end
    end
    local hasActivePlanterQuest = (Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.planters) == "table" and #Atlas.State.Quests.planters > 0) == true
    local doBeesmas = (cfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true)
    local wantedFruits = (st.nextGear and st.nextGear.wantedFruits) or {}

    -- C1 fix: insert ONLY enabled bears into claim (disabled bears MUST be nil, never false!)
    local blackDone = isStorylineBearDone("Black Bear", stats)
    local motherDone = isStorylineBearDone("Mother Bear", stats)
    local pandaDone = isStorylineBearDone("Panda Bear", stats)
    local scienceDone = isStorylineBearDone("Science Bear", stats)
    local dapperDone = isStorylineBearDone("Dapper Bear", stats)
    local onettDone = isStorylineBearDone("Onett", stats)
    local spiritDone = isStorylineBearDone("Spirit Bear", stats)

    local claimMap = {}
    if st.stage <= 7 then
      if not blackDone then claimMap["Black Bear"] = true end
      if not motherDone then claimMap["Mother Bear"] = true end
      if tel.beeCount >= 5 and not pandaDone then claimMap["Panda Bear"] = true end
      if tel.beeCount >= 5 and st.stage <= 5 then claimMap["Brown Bear"] = true end
      if tel.beeCount >= 10 and not scienceDone then claimMap["Science Bear"] = true end
      if tel.beeCount >= 10 and hasPlanters and (gates.DapperShop == true) and not dapperDone then claimMap["Dapper Bear"] = true end
      if tel.beeCount >= 15 then claimMap["Polar Bear"] = true end
      if tel.beeCount >= 30 and (tel.hasPorcelainOrBetter == true) and not onettDone then claimMap["Onett"] = true end
      if tel.beeCount >= 35 and not spiritDone then claimMap["Spirit Bear"] = true end
      if (not isRed) and (gates.BlueHQ == true) then claimMap["Bucko Bee"] = true end
      if isRed and (gates.RedHQ == true) then claimMap["Riley Bee"] = true end
      if doBeesmas then claimMap["Bee Bear"] = true end
    end

    -- Multi-Quest Synergy Director scan & field scoring (skip in Stage 8 Farm mode; restrict to enabled bears)
    local qdSnap = nil
    local qNeeds = {
      needHoneyTokens = false, needGoo = false, needBubbles = false,
      needFlames = false, needMarks = false, needMobs = {},
      needMotherLevel = nil, activeBearCount = 0,
    }
    local QD = Atlas.Features and Atlas.Features.QuestDirector
    if st.stage <= 7 and QD and type(QD.Scan) == "function" and type(QD.ScoreFields) == "function" then
      local scanOpts = { do_beesmas = doBeesmas, allowedNpcs = claimMap }
      local scan = QD.Scan(stats, scanOpts)
      local snailAlive = (Atlas.Features and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("StumpSnail")) == true
      local crabAlive = (Atlas.Features and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("CoconutCrab")) == true
      local translatorsOwned = 0
      if type(stats) == "table" then
        if type(stats.Eggs) == "table" and tonumber(stats.Eggs.Translator) then
          translatorsOwned = tonumber(stats.Eggs.Translator) or 0
        end
        if type(stats.NPCs) == "table" then
          for _, nKey in ipairs({ "Bucko Bee", "Riley Bee", "Stick Bug" }) do
            if stats.NPCs[nKey] then
              translatorsOwned = translatorsOwned + 1
            end
          end
        end
      end
      qdSnap = QD.ScoreFields(scan, {
        beeCount = tel.beeCount,
        color = tel.color,
        stage = st.stage,
        mode = mode,
        wantedFruits = wantedFruits,
        translators = translatorsOwned,
        snailAlive = snailAlive,
        crabAlive = crabAlive,
        farmSnail = cfg.farm_snail == true,
        do_beesmas = doBeesmas,
        stats = stats,
        noPublish = not (cfg and cfg.enabled == true),
      })
      if qdSnap and type(qdSnap.needs) == "table" then
        qNeeds = qdSnap.needs
      end
      if type(QD.ResolveBestColorFields) == "function" then
        bestBlue, bestRed, bestWhite = QD.ResolveBestColorFields(qdSnap, tel.beeCount, tel.color)
      end
    end

    -- Publish live Director snapshot for QuestDirector (H4) & Live Status v2 UI
    local activeMults = {}
    if hasPlanters then table.insert(activeMults, "Planters") end
    if tel.beeCount >= 15 then table.insert(activeMults, "Sprout") end
    if (tel.discoveredMythicCount or 0) >= 3 then table.insert(activeMults, "Meteor") end
    if next(tel.duplicateSafeStickers or {}) ~= nil then table.insert(activeMults, "Stack") end
    if tel.beeCount >= 35 and hasPlanters then table.insert(activeMults, "Condenser") end
    if tel.unlimitedGumdropsActive then table.insert(activeMults, "FreeGoo") end

    -- PlanterDropMatrix hint in MAT_HARVEST so planters.lua biases drops toward missing gear materials
    local planterDropHint = nil
    if mode == "MAT_HARVEST" and hasPlanters and prof and type(prof.PlanterDropMatrix) == "table" then
      local primReq = (st.primaryGear and st.primaryGear.reqMatTypes) or (st.nextGear and st.nextGear.reqMatTypes) or {}
      local eggsNow = type(stats.Eggs) == "table" and stats.Eggs or {}
      local needGlue = (tonumber(primReq.Glue) or 0) > (tonumber(eggsNow.Glue) or 0)
      local needOilEnzGlit = ((tonumber(primReq.Oil) or 0) > (tonumber(eggsNow.Oil) or 0))
        or ((tonumber(primReq.Enzymes) or 0) > (tonumber(eggsNow.Enzymes) or 0))
        or ((tonumber(primReq.Glitter) or 0) > (tonumber(eggsNow.Glitter) or 0))
      local needBlueExt = (tonumber(primReq.BlueExtract) or 0) > (tonumber(eggsNow.BlueExtract) or 0)
      local needRedExt = (tonumber(primReq.RedExtract) or 0) > (tonumber(eggsNow.RedExtract) or 0)
      for _, row in ipairs(prof.PlanterDropMatrix) do
        if tel.ownedPlanters[row.planter] then
          if (row.planter == "CandyPlanter" and needGlue)
            or (row.planter == "TackyPlanter" and needOilEnzGlit)
            or (row.planter == "Blue ClayPlanter" and needBlueExt)
            or (row.planter == "Red ClayPlanter" and needRedExt)
            or (row.planter == "PesticidePlanter" and st.stage >= 5) then
            planterDropHint = row
            break
          end
        end
      end
    end

    if Atlas.State and cfg and cfg.enabled == true then
      Atlas.State.ProgDirector = {
        mode = mode,
        stage = st.stage,
        stageName = st.stageName,
        needGateBadges = needGateBadges,
        rollingHph = st.rollingHph or 0,
        etaSec = st.etaSec,
        reservedHoney = reservedHoney,
        freeHoney = freeHoney,
        slotReserve = ledger.slotReserve,
        gearReserve = ledger.gearReserve,
        wantedFruits = wantedFruits,
        planterDropHint = planterDropHint,
        stackedBears = qdSnap and qdSnap.stackedBears or {},
        stackedCount = qdSnap and qdSnap.stackedCount or 0,
        synergyField = qdSnap and qdSnap.bestField or nil,
        synergyReason = qdSnap and qdSnap.reason or nil,
        activeMultipliers = activeMults,
      }
    end

    local prioTokens = {
      Focus = true,
      Haste = true,
      Melody = true,
      ["Baby Love"] = true,
    }
    if isRed then
      prioTokens["Red Boost"] = true
      if tel.hasPrecise then prioTokens["Target Practice"] = true end
      if tel.hasSpicy then
        prioTokens.Inferno = true
        prioTokens["Flame Fuel"] = true
      end
    else
      prioTokens["Blue Boost"] = true
      if tel.hasBuoyant then
        prioTokens["Inflate Balloon"] = true
        prioTokens["Surprise Party"] = true
      end
      if tel.hasTadpole then
        prioTokens["Summon Frog"] = true
      end
    end
    if (tel.hiveCounts.Fuzzy or 0) > 0 then
      prioTokens["Fuzz Bombs"] = true
      prioTokens["Pollen Haze"] = true
    end
    if (tel.hiveCounts.Windy or 0) > 0 then
      prioTokens.Tornado = true
    end
    if (tel.hiveCounts.Festive or 0) > 0 then
      prioTokens["Festive Gift"] = true
    end

    local allowedBoosters = {}
    if (not isRed) and (gates.BlueHQ == true) then
      allowedBoosters["Blue Field Booster"] = true
    end
    if isRed and (tel.beeCount >= 15) and (gates.RedHQ == true) then
      allowedBoosters["Red Field Booster"] = true
    end
    if (tel.beeCount >= 25) and (st.stage < 7) then
      allowedBoosters["Field Booster"] = true
    end

    local boosterFieldsBl = {}
    if tel.beeCount < 35 then
      boosterFieldsBl["Coconut Field"] = true
      boosterFieldsBl["Pepper Patch"] = true
    end
    if tel.beeCount < 25 then
      boosterFieldsBl["Mountain Top Field"] = true
    end
    if tel.beeCount < 15 then
      boosterFieldsBl["Cactus Field"] = true
      boosterFieldsBl["Pumpkin Patch"] = true
      boosterFieldsBl["Pine Tree Forest"] = true
      boosterFieldsBl["Rose Field"] = true
    end
    if tel.beeCount < 10 or (Atlas.Features and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("StumpSnail")) then
      boosterFieldsBl["Stump Field"] = true
    end
    if tel.beeCount < 10 then
      boosterFieldsBl["Pineapple Patch"] = true
    end
    if tel.beeCount < 5 then
      boosterFieldsBl["Spider Field"] = true
      boosterFieldsBl["Strawberry Field"] = true
      boosterFieldsBl["Bamboo Field"] = true
    end

    local planterFieldsBl = { ["Ant Field"] = true }
    for fName, blocked in pairs(boosterFieldsBl) do
      if blocked then
        planterFieldsBl[fName] = true
      end
    end
    -- Candy Planter in Stump Field (3x = guaranteed 10+ Glue) works while Stump Snail is alive ONLY in full Tween mode!
    if tel.beeCount >= 10 and tel.ownedPlanters.CandyPlanter and cfg.movement_mode == "Tween" and mode == "MAT_HARVEST" then
      planterFieldsBl["Stump Field"] = nil
    end
    if Atlas.Features and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("CoconutCrab") then
      planterFieldsBl["Coconut Field"] = true
    end

    -- H7 fix: check storage space + use strictly valid Dapper Shop beequips (zero Pan Lid / Beesmas items)
    local bqStorageFull = false
    if type(stats) == "table" and type(stats.Beequips) == "table" then
      local sLen = type(stats.Beequips.Storage) == "table" and #stats.Beequips.Storage or 0
      local sCap = tonumber(stats.Beequips.StorageSize) or 10
      bqStorageFull = (sLen >= sCap)
    end
    local enableBqBuy = (tel.beeCount >= 15) and (gates.DapperShop == true) and (not isHoneySavingMode)
      and (not bqStorageFull) and ((ledger.availableT3 or 0) >= 10000000)
    local bqBuyMap = false
    if enableBqBuy and prof and type(prof.DapperShopBeequips) == "table" then
      local src = prof.DapperShopBeequips[isRed and "Red" or "Blue"]
      if type(src) == "table" then
        bqBuyMap = {}
        for bqName, spec in pairs(src) do
          bqBuyMap[bqName] = { spec[1], spec[2] }
        end
      end
    end

    -- H6 + User Q4 + Audit 39 fix: compute remaining missing Glue deficit instead of gross Glue cost
    local reqGlue = (st.nextGear and st.nextGear.reqMatTypes and tonumber(st.nextGear.reqMatTypes.Glue)) or 0
    local haveGlue = (type(stats.Eggs) == "table" and tonumber(stats.Eggs.Glue)) or 0
    local glueGumdropRsv = math.max(0, reqGlue - haveGlue) * 50
    local gumdropFloor = (not tel.hasGummy and 2500 or 100) + glueGumdropRsv
    local hasExcessGumdrops = (tel.gumdrops or 0) >= (gumdropFloor + 50)
    local allowGooQuests = tel.hasGummy or tel.unlimitedGumdropsActive or hasExcessGumdrops
    local gooMethod = (tel.unlimitedGumdropsActive or hasExcessGumdrops) and "Gumdrops" or "Passive"

    -- Safe common-duplicate Sticker Stacker (User Q4: count >= 2 from SafeStickerAllowlist only; NEVER spends tickets)
    local hasSafeDupStickers = (type(tel.duplicateSafeStickers) == "table" and next(tel.duplicateSafeStickers) ~= nil)

    -- Selective Mob Spawning (eliminates 35-50% wasted walk time from constant 5-min bug runs)
    local wantLadybug = (qNeeds.needMobs.ladybug == true)
      or (tel.beeCount < 10)
      or (mode == "MAT_HARVEST" and wantedFruits.Strawberry == true)
    local wantBeetle = (qNeeds.needMobs.beetle == true)
      or (tel.beeCount < 10)
      or (mode == "MAT_HARVEST" and wantedFruits.Blueberry == true)
    local wantSpider = (tel.beeCount >= 5 and tel.avgBeeLevel >= 3)
      and ((qNeeds.needMobs.spider == true) or (mode == "MAT_HARVEST") or (st.stage >= 3))
    local wantMantis = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5)
      and ((qNeeds.needMobs.mantis == true) or (mode == "MAT_HARVEST" and wantedFruits.Pineapple == true))
    local wantScorpion = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5)
      and ((qNeeds.needMobs.scorpion == true) or (mode == "MAT_HARVEST" and wantedFruits.Strawberry == true))
    local wantWerewolf = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5)
      and ((qNeeds.needMobs.werewolf == true) or (mode == "MAT_HARVEST") or (st.stage >= 3))

    -- Vicious Stinger fix: Blue still needs 200 Stingers for Cobalt + Crimson Guards even after claiming Vicious Bee!
    local needMoreStingers = (not tel.hasVicious)
      or (isRed and not tel.hasEndgameMask)
      or ((not isRed) and not (tel.hasCobaltGuard and tel.hasCrimsonGuard) and (tel.stingers or 0) < 200)
    local viciousDailyOnly = tel.hasVicious and (not needMoreStingers)

    -- Memory Match Night + smart junk blacklist
    local mmBlacklist = {
      ["Treat"] = true,
      ["Sunflower Seed"] = true,
      ["Strawberry"] = true,
      ["Pineapple"] = true,
      ["Blueberry"] = true,
    }
    local allowMM = canTrackMM and (not isHoneySavingMode)

    -- Planter 100% harvest in Stages 1-6 (full drops/wax/puffshrooms) + Planter Rewards
    local planterHarvestByTime = (st.stage >= 7) and (not hasActivePlanterQuest)

    -- Red Cannon requires 25 DISCOVERED Bee Types (NOT 25 hive bees!) — verify live req / DiscoveredBees!
    local canRedCannon = false
    if Atlas.Movement and type(Atlas.Movement.CanUseCannon) == "function" then
      canRedCannon = (Atlas.Movement.CanUseCannon("Red Cannon", stats, true) == true)
    else
      canRedCannon = (((tel.hasDiscoveredBeesData and tel.discoveredBeeCount) or tel.beeCount or 0) >= 25)
    end

    -- Mondo Chick is Lvl 8 with 300k HP & 15m despawn: bees < Lvl 8 miss 50-75% of hits!
    -- Only hunt Mondo once the hive can actually kill it fast:
    --   (a) 35+ bees at avg Lvl 9+, OR
    --   (b) 30+ bees at avg Lvl 8+ with Vicious Bee Lvl 8+ (Impale shreds 300k HP)
    local canKillMondo = ((tel.beeCount or 0) >= 35 and (tel.avgBeeLevel or 0) >= 9)
      or ((tel.beeCount or 0) >= 30 and tel.hasVicious and (tel.viciousLevel or 0) >= 8 and (tel.avgBeeLevel or 0) >= 8)

    local apWalkSpeed = math.clamp(tonumber(cfg.walkspeed) or 45, 30, 200)
    local desired = {
      vars = {
        movement = moveMode,
        cannon = (moveMode == "Walk" and canRedCannon),
        jumpshortcuts = false,
        tweenspeed = 6,
        wsenabled = true,
        antiglide = (cfg.antiglide == true),
        walkspeed = apWalkSpeed,
        smartws = false,
        walkspeed2 = math.max(90, apWalkSpeed),
        outsidefield = false,
        smartcombo = true,
        smartcoconut = true,
        smartshower = true,
      },
      autofarm = {
        field1 = field1,
        field2 = "None",
        field3 = "None",
        fieldinterval = 15,
        multiplefields = false,
        enabled = true,
        sprinklers = tel.hasSprinkler,
        sprinklerpos = "Center",
        autodig = true,
        scorching = (isRed and tel.hasTargetSsaPassive),
        scorchingscore = 0,
        xflame = isRed and (tel.beeCount >= 35),
        xflametokens = 25,
        pop = (not isRed and tel.hasTargetSsaPassive),
        gummy = false,
        blooms = true,
        petals = tel.hasPetalWand,
        bubbles = ((not isRed) and ((tel.hiveCounts.Bubble or 0) > 0 or tel.hasTadpole or st.stage >= 3)) or (qNeeds.needBubbles == true),
        coconuts = tel.hasCoconutCanister,
        combococonuts = tel.hasCoconutCanister,
        combofield = false,
        comboamount = 50,
        dupedtokens = true,
        smileyboosts = false,
        smileyboosts2 = false,
        flames = (isRed and ((tel.hiveCounts.Fire or 0) > 0 or (tel.hiveCounts.Demon or 0) > 0 or tel.hasSpicy or st.stage >= 3)) or (qNeeds.needFlames == true),
        fuzzbombs = (tel.hiveCounts.Fuzzy or 0) > 0,
        leaves = true,
        marks = (((tel.carpenterCount or 0) + (tel.hiveCounts.Vector or 0)) >= 3) or (qNeeds.needMarks == true),
        precise = isRed and tel.hasPrecise,
        precisemark = isRed and tel.hasPrecise,
        precisemarkstand = false,
        showers = true,
        clouds = true,
        balloons = (not isRed) and (tel.hasBuoyant or st.stage >= 7),
        ignorehoney = (tel.beeCount >= 15) and (not qNeeds.needHoneyTokens),
        farmposenabled = false,
        farmposition = false,
        priority = prioTokens,
        dupedtokens2 = false,
        guiding = false,
        guidingfieldsbl = false,
        badges = needGateBadges,
        badgesbl = false,
        badgesp = "Lowest Pollen Needed",
        badgesclaim = true,
        sparklesany = true,
      },
      convert = {
        honey = true,
        honeyat = 100,
        balloon = (not isRed) and tel.hasBuoyant,
        balloonat = 30,
        wait = false,
        waittime = 15,
        precisestand = isRed and tel.hasPrecise,
        precisestandat = 75,
        coconut = false,
        coconutat = 85,
        instant = (tel.microConverters >= 12),
        instants = (tel.microConverters >= 12) and { ["Micro Converter"] = true } or false,
        honeymask = tel.hasHoneyMask and (not tel.hasEndgameMask),
        defaultmask = tel.bestDefaultMask,
        balloonbag = false,
        balloonbloat = false,
        festivegift = false,
        convertfield = false,
        enzymes = false,
        resetconvert = false,
      },
      autoquest = {
        enabled = (st.stage <= 7),
        claim = next(claimMap) and claimMap or false,
        bestbluefield = bestBlue,
        bestredfield = bestRed,
        bestwhitefield = bestWhite,
        goomethod = gooMethod,
        xmas = doBeesmas,
        xmasprio = false,
        pollen = true,
        goo = allowGooQuests,
        mobs = true,
        ants = (tel.beeCount >= 20 and tel.antPasses > 0),
        ragetokens = true,
        puffshrooms = (tel.beeCount >= 20),
        petals = tel.hasPetalWand,
        nearblooms = true,
        dupedtokens = false,
        windshrine = false,
        memorymatch = canTrackMM and (tel.beeCount >= 10),
        sharebeans = (tel.beeCount >= 35) or (qNeeds.needShareBeans == true),
        craft = false,
        items = (st.stage <= 7),
        toys = true,
        tools = true,
        planters = hasPlanters,
        allowedplanters = allowedPlanters,
        bearpriority = false,
        bearpriority2 = false,
        feedbees = false,
        levelbees = false,
        treats = false,
        rj = false,
        rjbl = false,
        beebear = doBeesmas,
        gummybear = false,
        stickbug = false,
        blackbear = not blackDone,
        motherbear = not motherDone,
        pandabear = (tel.beeCount >= 5 and tel.avgBeeLevel >= 4) and (not pandaDone),
        sciencebear = (tel.beeCount >= 10) and (not scienceDone),
        dapperbear = (tel.beeCount >= 10 and hasPlanters and gates.DapperShop == true) and (not dapperDone),
        onett = (tel.beeCount >= 30 and (tel.hasPorcelainOrBetter == true)) and (not onettDone),
        spiritbear = (tel.beeCount >= 35) and (not spiritDone),
        blackbear2 = false,
        brownbear = (tel.beeCount >= 5) and (st.stage <= 5),
        buckobee = (not isRed) and (gates.BlueHQ == true) and (st.stage <= 7),
        rileybee = isRed and (gates.RedHQ == true) and (st.stage <= 7),
        honeybee = false,
        polarbear = (tel.beeCount >= 15),
      },
      combat = {
        demonmask = false,
        dmwhitelist = false,
        stingers = false,
        stingers2 = false,
        starsaw = false,
        starsaw2 = false,
        babylove = (tel.babyCount >= 2),
        babylovefarm = (tel.babyCount >= 2),
        tunnelbear = (tel.beeCount >= 15 and tel.avgBeeLevel >= 7) or (qNeeds.needMobs.tunnelbear == true and tel.beeCount >= 15),
        kingbeetle = (tel.beeCount >= 10 and tel.avgBeeLevel >= 6) or (qNeeds.needMobs.kingbeetle == true and tel.beeCount >= 10),
        avoidmobs = true,
        aphid = true,
        ladybug = wantLadybug,
        beetle = wantBeetle,
        spider = wantSpider,
        mantis = wantMantis,
        scorpion = wantScorpion,
        werewolf = wantWerewolf,
        vicious = ((tel.beeCount >= 5 and tel.avgBeeLevel >= 3) or (qNeeds.needMobs.vicious == true)),
        viciousdaily = viciousDailyOnly,
        viciousgifted = false,
        viciousignore = true,
        viciousmax = math.clamp(math.floor(tel.avgBeeLevel or 1) + 3, 4, 12),
        viciousmin = 1,
        windy = (qNeeds.needWindy == true) or (tel.beeCount >= 35 and (not spiritDone) and (tel.avgBeeLevel or 1) >= 8),
        windymin = 1,
        windymax = 25,
        windydegrade = false,
        windymaxkills = 5,
        vialsdonate = false,
        vialsmin = 5,
        crab = (cfg.farm_crab == true and tel.beeCount >= 35 and (tel.avgBeeLevel >= 11 or (tel.viciousLevel or 0) >= 12) and tel.hasVicious),
        crabmethod = (cfg.movement_mode == "Walk") and "Walk" or "Tween",
        craboil = false,
        mondo = canKillMondo,
        lootmondo = canKillMondo,
        mondotime = 12,
        mondoprep = false,
        mondopreptime = 20,
        ant = (tel.beeCount >= 20 and tel.antPasses > 0 and (not tel.hasAntAmulet or tel.antPasses >= 8)),
        antpass = false,
        snail = (cfg.farm_snail == true and tel.beeCount >= 35 and (tel.avgBeeLevel >= 11 or (tel.viciousLevel or 0) >= 12) and tel.hasVicious),
      },
      planters = {
        enabled = hasPlanters,
        method = "Nectar",
        nectar = {
          farmfield = false,
          ignoresmoking = false,
          ignorefielddeg = true,
          preset = cfg.hive_color,
          allowedplanters = allowedPlanters,
          blacklistedfields = next(planterFieldsBl) and planterFieldsBl or false,
          harvestatpercentage = true,
          harvestat = 100,
          harvestaftertime = planterHarvestByTime,
          timetoharvest = 4,
          comforting = not isRed,
          motivating = true,
          satisfying = true,
          refreshing = true,
          invigorating = isRed,
          comfortingp = isRed and 5 or 1,
          motivatingp = 2,
          satisfyingp = 3,
          refreshingp = isRed and 2 or 4,
          invigoratingp = isRed and 1 or 5,
          comfortingmin = 18,
          motivatingmin = 18,
          satisfyingmin = 18,
          refreshingmin = 15,
          invigoratingmin = 15,
        },
        rewards = {
          enabled = false,
          rewards = false,
          swirled = false,
          swirledp = false,
          caustic = false,
          causticp = false,
        },
      },
      puffshrooms = {
        enabled = (tel.beeCount >= 20) and (mode ~= "ZONE_RUSH"),
        highlvlpriority = (tel.beeCount >= 35),
        maintain = false,
        min = 1,
        max = 15,
        mintime = 30,
        rarity = "Common",
        fieldsbl = next(boosterFieldsBl) and boosterFieldsBl or false,
        priorityfields = false,
      },
      face = {
        balloons = false,
        gballoons = false,
        bubbles = false,
        gbubbles = false,
        blooms = false,
        center = false,
        fires = false,
        refresh = false,
        shiftlock = false,
        direction = "South",
        method = "BodyGyro",
      },
      beesmas = {
        beesmasfeast = doBeesmas and (tel.beeCount >= 15),
        candles = doBeesmas and (tel.beeCount >= 15) and (gates.RedHQ == true),
        gingerbreadhouse = doBeesmas,
        onettlidart = doBeesmas and (tel.beeCount >= 30),
        samovar = doBeesmas and (tel.beeCount >= 10),
        stockings = doBeesmas,
        snowmachine = doBeesmas and (tel.beeCount >= 10),
        wintermm = doBeesmas and canTrackMM and (tel.beeCount >= 15),
        gummybeacon = false,
        gummybeacon2 = false,
        gummybeacon3 = false,
        snowbear = false,
        roboparty = false,
        partyspawn = false,
        partymobsbl2 = false,
        coolbreeze = false,
        honeymaskwreath = false,
        snowflake = false,
        snowflakeat = 95,
      },
      toys = {
        enabled = true,
        interrupt = true,
        intwhitelist = false,
        honeystorm = (tel.beeTypesLoaded and tel.discoveredLegendaryCount >= 4) or (not tel.beeTypesLoaded and tel.beeCount >= 25),
        wealthclock = true,
        sproutsummoner = (tel.beeCount >= 15),
        meteor = ((tel.discoveredMythicCount or 0) >= 3) and (moveMode == "Tween" or canRedCannon),
        windshrine = false,
        farmwinds = false,
        windsfieldsbl = false,
        materials = false,
        materials2 = false,
        stacker = hasSafeDupStickers,
        tickets = false,
        stickers1 = hasSafeDupStickers and tel.duplicateSafeStickers or false,
        discard = false,
        stickers2 = false,
        printer = false,
        printereggs = false,
        hiddenstickers = false,
        prog = true,
        condenser = (tel.beeCount >= 35) and hasPlanters,
        nectars = (tel.beeCount >= 35 and hasPlanters) and {
          [isRed and "Invigorating" or "Comforting"] = true,
          Motivating = true,
        } or false,
      },
      dispensers = {
        blueberry = tel.inBssGroup and (gates.BlueHQ == true),
        strawberry = tel.inBssGroup and (gates.RedHQ == true) and (tel.beeCount >= 15),
        treat = tel.inBssGroup and (tel.beeCount >= 10),
        honey = tel.inBssGroup,
        coconut = tel.inBssGroup and (tel.beeCount >= 35),
        antpass = (tel.beeCount >= 20),
        robopass = (tel.beeCount >= 30),
        royaljelly = (moveMode == "Tween" and tel.beeCount >= 15) or (moveMode == "Walk" and canRedCannon),
        glue = (tel.beeCount >= 20) and (tel.gooBadge >= 2),
      },
      memorymatch = {
        blacklist = mmBlacklist,
        basic = allowMM and (tel.beeCount >= 10) and ((ledger.availableT3 or 0) >= 25000),
        mega = allowMM and (tel.beeCount >= 15 and gates.BadgeGuild == true) and ((ledger.availableT3 or 0) >= 500000),
        night = allowMM and (tel.beeCount >= 30) and ((ledger.availableT3 or 0) >= 5000000),
        extreme = allowMM and (tel.beeCount >= 35) and ((ledger.availableT3 or 0) >= 25000000),
      },
      sprouts = {
        enabled = true,
        fieldsbl = false,
        raritybl = false,
        plant = false,
        plantday = false,
        plantnight = false,
        collect = true,
        amount = false,
        left = 0,
      },
      hive = {
        bee = false,
        buyeggs = false,
        buyrj = false,
        giftedbasic = false,
        rj = false,
        mutations = false,
        lvlup = false,
        buytreats = true,
        buyall2 = false,
        targetlvl = st.stageLevelFloor,
      },
      amulet = {
        ant = false,
        ant2 = false,
        antold = false,
        cog = false,
        cog2 = false,
        cogold = false,
        kb = false,
        kb2 = false,
        kbold = false,
        snail = false,
        snail2 = false,
        snailold = false,
        moonenabled = false,
        starenabled = false,
        rolldouble = false,
      },
      misc = {
        autorejoin = (cfg.autorejoin ~= false),
        follow = false,
        followfieldsbl = false,
        sprinkleronly = false,
        bqbuy = enableBqBuy,
        bqbuy2 = bqBuyMap,
        bqdel = false,
      },
      antilag = {
        tokens = (cfg.antilag ~= false),
        honeytokens = (cfg.antilag ~= false),
        particles = (cfg.antilag ~= false),
        main = (cfg.antilag ~= false),
        dupedtokens = false,
        blooms = false,
        marks = false,
        bees = false,
        flowers = false,
        balloons = false,
        textures = false,
        decorations = false,
        norender = false,
        players = false,
        bssui = false,
      },
      rbc = { enabled = false },
      assist = { enabled = false },
      boosters = {
        enabled = (next(allowedBoosters) ~= nil),
        allowed = next(allowedBoosters) and allowedBoosters or false,
        fieldsbl = next(boosterFieldsBl) and boosterFieldsBl or false,
        required = false,
        wanted = 1,
        min = 1,
        dicetime = 90,
      },
    }

    return desired
  end

  local function serializeMap(tbl)
    if type(tbl) ~= "table" then
      return tostring(tbl)
    end
    local keys = {}
    for k, v in pairs(tbl) do
      if v then
        table.insert(keys, tostring(k))
      end
    end
    table.sort(keys)
    return table.concat(keys, ",")
  end

  local function computeDesiredSignature(desired, st)
    return table.concat({
      tostring(st.stage),
      tostring(st.directorMode),
      tostring(st.gearSprint),
      tostring(desired.vars.movement),
      tostring(desired.vars.cannon),
      tostring(desired.vars.walkspeed),
      tostring(desired.vars.antiglide),
      tostring(desired.autofarm.field1),
      tostring(desired.autofarm.sprinklers),
      tostring(desired.autofarm.petals),
      tostring(desired.autofarm.coconuts),
      tostring(desired.autofarm.combococonuts),
      tostring(desired.autofarm.bubbles),
      tostring(desired.autofarm.flames),
      tostring(desired.autofarm.xflame),
      tostring(desired.autofarm.fuzzbombs),
      tostring(desired.autofarm.blooms),
      tostring(desired.autofarm.balloons),
      tostring(desired.autofarm.marks),
      tostring(desired.autofarm.precise),
      tostring(desired.autofarm.precisemark),
      tostring(desired.autofarm.pop),
      tostring(desired.autofarm.scorching),
      tostring(desired.autofarm.ignorehoney),
      tostring(desired.autofarm.badges),
      tostring(desired.autofarm.badgesp),
      tostring(desired.autofarm.badgesclaim),
      tostring(desired.autofarm.sparklesany),
      serializeMap(desired.autofarm.priority),
      tostring(desired.boosters and desired.boosters.enabled),
      tostring(desired.boosters and desired.boosters.dicetime),
      serializeMap(desired.boosters and desired.boosters.allowed),
      serializeMap(desired.boosters and desired.boosters.fieldsbl),
      tostring(desired.convert.defaultmask),
      tostring(desired.convert.honeymask),
      tostring(desired.convert.instant),
      serializeMap(desired.convert.instants),
      tostring(desired.convert.balloon),
      tostring(desired.convert.precisestand),
      tostring(desired.autoquest.enabled),
      serializeMap(desired.autoquest.claim),
      tostring(desired.autoquest.goo),
      tostring(desired.autoquest.goomethod),
      tostring(desired.autoquest.ants),
      tostring(desired.autoquest.planters),
      serializeMap(desired.autoquest.allowedplanters),
      tostring(desired.autoquest.puffshrooms),
      tostring(desired.autoquest.memorymatch),
      tostring(desired.autoquest.sharebeans),
      tostring(desired.autoquest.items),
      tostring(desired.autoquest.windshrine),
      tostring(desired.autoquest.craft),
      tostring(desired.autoquest.feedbees),
      tostring(desired.autoquest.levelbees),
      tostring(desired.autoquest.treats),
      tostring(desired.autoquest.rj),
      tostring(desired.autoquest.dupedtokens),
      tostring(desired.autoquest.honeybee),
      tostring(desired.autoquest.blackbear2),
      tostring(desired.autoquest.petals),
      tostring(desired.autoquest.blackbear),
      tostring(desired.autoquest.motherbear),
      tostring(desired.autoquest.pandabear),
      tostring(desired.autoquest.sciencebear),
      tostring(desired.autoquest.polarbear),
      tostring(desired.autoquest.brownbear),
      tostring(desired.autoquest.buckobee),
      tostring(desired.autoquest.rileybee),
      tostring(desired.autoquest.spiritbear),
      tostring(desired.autoquest.onett),
      tostring(desired.autoquest.dapperbear),
      tostring(desired.autoquest.xmas),
      tostring(desired.autoquest.beebear),
      tostring(desired.autoquest.bestbluefield),
      tostring(desired.autoquest.bestredfield),
      tostring(desired.autoquest.bestwhitefield),
      tostring(desired.combat.kingbeetle),
      tostring(desired.combat.tunnelbear),
      tostring(desired.combat.ladybug),
      tostring(desired.combat.beetle),
      tostring(desired.combat.vicious),
      tostring(desired.combat.viciousdaily),
      tostring(desired.combat.viciousgifted),
      tostring(desired.combat.viciousignore),
      tostring(desired.combat.viciousmin),
      tostring(desired.combat.viciousmax),
      tostring(desired.combat.windy),
      tostring(desired.combat.mondo),
      tostring(desired.combat.lootmondo),
      tostring(desired.combat.crab),
      tostring(desired.combat.crabmethod),
      tostring(desired.combat.snail),
      tostring(desired.combat.ant),
      tostring(desired.combat.spider),
      tostring(desired.combat.mantis),
      tostring(desired.combat.scorpion),
      tostring(desired.combat.werewolf),
      tostring(desired.combat.babylove),
      tostring(desired.combat.babylovefarm),
      tostring(desired.planters.enabled),
      tostring(desired.planters.nectar.preset),
      serializeMap(desired.planters.nectar.allowedplanters),
      serializeMap(desired.planters.nectar.blacklistedfields),
      tostring(desired.planters.nectar.harvestaftertime),
      tostring(desired.planters.nectar.timetoharvest),
      tostring(desired.planters.rewards and desired.planters.rewards.enabled),
      tostring(desired.puffshrooms.enabled),
      tostring(desired.face.shiftlock),
      tostring(desired.beesmas.stockings),
      tostring(desired.beesmas.samovar),
      tostring(desired.beesmas.beesmasfeast),
      tostring(desired.beesmas.candles),
      tostring(desired.beesmas.gingerbreadhouse),
      tostring(desired.beesmas.onettlidart),
      tostring(desired.beesmas.snowmachine),
      tostring(desired.beesmas.wintermm),
      tostring(desired.toys.honeystorm),
      tostring(desired.toys.sproutsummoner),
      tostring(desired.toys.meteor),
      tostring(desired.toys.condenser),
      tostring(desired.toys.stacker),
      serializeMap(desired.toys.stickers1),
      tostring(desired.dispensers.blueberry),
      tostring(desired.dispensers.strawberry),
      tostring(desired.dispensers.treat),
      tostring(desired.dispensers.honey),
      tostring(desired.dispensers.antpass),
      tostring(desired.dispensers.royaljelly),
      tostring(desired.dispensers.coconut),
      tostring(desired.dispensers.glue),
      tostring(desired.dispensers.robopass),
      tostring(desired.hive.targetlvl),
      tostring(desired.memorymatch.basic),
      tostring(desired.memorymatch.mega),
      tostring(desired.memorymatch.night),
      tostring(desired.memorymatch.extreme),
      tostring(desired.misc.autorejoin),
      tostring(desired.misc.bqbuy),
      serializeMap(desired.misc.bqbuy2),
      tostring(desired.antilag.main),
      tostring(desired.antilag.tokens),
      tostring(desired.antilag.honeytokens),
      tostring(desired.antilag.particles),
    }, "|")
  end

  local function shallowTableEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k, v in pairs(b) do if a[k] ~= v then return false end end
    return true
  end

  local function deepTableEqual(a, b, depth)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    local d = (depth or 0) + 1
    if d > 8 then return false end
    for k, v in pairs(a) do
      if not deepTableEqual(v, b[k], d) then return false end
    end
    for k in pairs(b) do
      if a[k] == nil then return false end
    end
    return true
  end

  local function mergeDesiredIntoConfig(desired)
    for secName, secTbl in pairs(desired) do
      if type(secTbl) == "table" then
        Atlas.Config[secName] = Atlas.Config[secName] or {}
        for k, v in pairs(secTbl) do
          if type(v) == "table" and type(Atlas.Config[secName][k]) == "table" and (k == "nectar" or k == "rewards") then
            for nk, nv in pairs(v) do
              Atlas.Config[secName][k][nk] = nv
            end
          elseif type(v) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy then
            Atlas.Config[secName][k] = Atlas.Utils.DeepCopy(v)
          else
            Atlas.Config[secName][k] = v
          end
        end
      end
    end
  end

  -- Apply only changed fields to UI controls and Timers (zero disk writes, zero session reset)
  function AutoProg.ApplyDiff(desired)
    local els = Atlas.UI and Atlas.UI.Elements
    local prevSuppress = Atlas.State.SuppressConfigSave
    local prevSupCancel = Atlas.State.AutoProgSuppressCancel
    Atlas.State.SuppressConfigSave = true
    Atlas.State.AutoProgSuppressCancel = true
    local okDiff, diffErr = pcall(function()

    local function syncCtrl(tabKey, uiKey, cfgSec, cfgKey, kind, skipCb)
      local newVal = desired[cfgSec] and desired[cfgSec][cfgKey]
      if newVal == nil then return end
      local curVal = Atlas.Config[cfgSec] and Atlas.Config[cfgSec][cfgKey]
      local same = (type(newVal) == "table") and shallowTableEqual(curVal, newVal) or (curVal == newVal)
      if same then return end
      local valCopy = (type(newVal) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(newVal) or newVal
      local elem = els and els[tabKey] and els[tabKey][uiKey]
      if not elem then
        Atlas.Config[cfgSec] = Atlas.Config[cfgSec] or {}
        Atlas.Config[cfgSec][cfgKey] = valCopy
        return
      end
      if kind == "toggle" then
        pcall(Atlas.UI.Controls.ToggleSwitch, elem, valCopy, skipCb)
      elseif kind == "dropdown" then
        if skipCb ~= nil then
          pcall(Atlas.UI.Controls.SetDropdown, elem, valCopy, skipCb)
        else
          pcall(Atlas.UI.Controls.SetDropdown, elem, valCopy)
        end
      elseif kind == "slider" then
        if skipCb ~= nil then
          pcall(Atlas.UI.Controls.SetSlider, elem, valCopy, skipCb)
        else
          pcall(Atlas.UI.Controls.SetSlider, elem, valCopy)
        end
      end
      if not elem.Value1 or Atlas.Config[cfgSec] ~= elem.Value1 then
        Atlas.Config[cfgSec] = Atlas.Config[cfgSec] or {}
        Atlas.Config[cfgSec][cfgKey] = valCopy
      end
    end

    -- Config / Movement
    syncCtrl("config", "movement", "vars", "movement", "dropdown")
    syncCtrl("config", "cannon", "vars", "cannon", "toggle")
    syncCtrl("config", "jumpshortcuts", "vars", "jumpshortcuts", "toggle")
    syncCtrl("config", "wsenabled", "vars", "wsenabled", "toggle")
    syncCtrl("config", "antiglide", "vars", "antiglide", "toggle")
    syncCtrl("config", "walkspeed", "vars", "walkspeed", "slider")
    syncCtrl("config", "walkspeed2", "vars", "walkspeed2", "slider")

    -- Farming & Convert
    syncCtrl("farming", "field1", "autofarm", "field1", "dropdown")
    syncCtrl("farming", "field2", "autofarm", "field2", "dropdown")
    syncCtrl("farming", "field3", "autofarm", "field3", "dropdown")
    syncCtrl("farming", "autofarm", "autofarm", "enabled", "toggle")
    syncCtrl("farming", "sprinklers", "autofarm", "sprinklers", "toggle")
    syncCtrl("farming", "autodig", "autofarm", "autodig", "toggle")
    syncCtrl("farming", "bubbles", "autofarm", "bubbles", "toggle")
    syncCtrl("farming", "flames", "autofarm", "flames", "toggle")
    syncCtrl("farming", "fuzzbombs", "autofarm", "fuzzbombs", "toggle")
    syncCtrl("farming", "blooms", "autofarm", "blooms", "toggle")
    syncCtrl("farming", "pop", "autofarm", "pop", "toggle")
    syncCtrl("farming", "scorching", "autofarm", "scorching", "toggle")
    syncCtrl("farming", "xflame", "autofarm", "xflame", "toggle")
    syncCtrl("farming", "petals", "autofarm", "petals", "toggle")
    syncCtrl("farming", "coconuts", "autofarm", "coconuts", "toggle")
    syncCtrl("farming", "combococonuts", "autofarm", "combococonuts", "toggle")
    syncCtrl("farming", "balloons", "autofarm", "balloons", "toggle")
    syncCtrl("farming", "marks", "autofarm", "marks", "toggle")
    syncCtrl("farming", "precise", "autofarm", "precise", "toggle")
    syncCtrl("farming", "precisemark", "autofarm", "precisemark", "toggle")
    syncCtrl("farming", "clouds", "autofarm", "clouds", "toggle")
    syncCtrl("farming", "showers", "autofarm", "showers", "toggle")
    syncCtrl("farming", "leaves", "autofarm", "leaves", "toggle")
    syncCtrl("farming", "dupedtokens", "autofarm", "dupedtokens", "toggle")
    syncCtrl("farming", "ignorehoney", "autofarm", "ignorehoney", "toggle")
    syncCtrl("farming", "badges", "autofarm", "badges", "toggle")
    syncCtrl("farming", "badgesp", "autofarm", "badgesp", "dropdown")
    syncCtrl("farming", "badgesclaim", "autofarm", "badgesclaim", "toggle")
    syncCtrl("farming", "sparklesany", "autofarm", "sparklesany", "toggle")
    syncCtrl("farming", "priority", "autofarm", "priority", "dropdown")
    syncCtrl("farming", "honey", "convert", "honey", "toggle")
    syncCtrl("farming", "honeymask", "convert", "honeymask", "toggle")
    syncCtrl("farming", "defaultmask", "convert", "defaultmask", "dropdown")
    syncCtrl("farming", "balloon", "convert", "balloon", "toggle")
    syncCtrl("farming", "precisestand", "convert", "precisestand", "toggle")
    syncCtrl("farming", "instant", "convert", "instant", "toggle")
    syncCtrl("farming", "instants", "convert", "instants", "dropdown")
    syncCtrl("farming", "sprouts", "sprouts", "enabled", "toggle")
    syncCtrl("farming", "collect", "sprouts", "collect", "toggle")
    syncCtrl("farming", "plant", "sprouts", "plant", "toggle")

    -- Puffshrooms & Face & Follow isolation (Farming tab)
    syncCtrl("farming", "puffshrooms", "puffshrooms", "enabled", "toggle")
    syncCtrl("farming", "highlvlpriority", "puffshrooms", "highlvlpriority", "toggle")
    syncCtrl("farming", "maintain", "puffshrooms", "maintain", "toggle")
    syncCtrl("farming", "min", "puffshrooms", "min", "slider")
    syncCtrl("farming", "max", "puffshrooms", "max", "slider")
    syncCtrl("farming", "mintime", "puffshrooms", "mintime", "slider")
    syncCtrl("farming", "rarity", "puffshrooms", "rarity", "dropdown")
    syncCtrl("farming", "fieldsbl", "puffshrooms", "fieldsbl", "dropdown")
    syncCtrl("farming", "priorityfields", "puffshrooms", "priorityfields", "dropdown")
    syncCtrl("farming", "balloons2", "face", "balloons", "toggle")
    syncCtrl("farming", "gballoons", "face", "gballoons", "toggle")
    syncCtrl("farming", "bubbles2", "face", "bubbles", "toggle")
    syncCtrl("farming", "gbubbles", "face", "gbubbles", "toggle")
    syncCtrl("farming", "blooms2", "face", "blooms", "toggle")
    syncCtrl("farming", "center", "face", "center", "toggle")
    syncCtrl("farming", "fires", "face", "fires", "toggle")
    syncCtrl("farming", "refresh", "face", "refresh", "toggle")
    syncCtrl("farming", "shiftlock", "face", "shiftlock", "toggle")
    syncCtrl("farming", "method", "face", "method", "dropdown")
    syncCtrl("farming", "direction", "face", "direction", "dropdown")
    syncCtrl("farming", "follow", "misc", "follow", "dropdown")
    syncCtrl("farming", "followfieldsbl", "misc", "followfieldsbl", "dropdown")
    syncCtrl("farming", "sprinkleronly", "misc", "sprinkleronly", "toggle")

    -- Quests (temporarily keep autoquest.enabled = true while syncing bear toggles so onAutoStickBug never forces quests back on)
    Atlas.Config.autoquest = Atlas.Config.autoquest or {}
    local prevAqEnabled = Atlas.Config.autoquest.enabled
    Atlas.Config.autoquest.enabled = true
    syncCtrl("quests", "claim", "autoquest", "claim", "dropdown")
    session.appliedClaimBears = {}
    if type(desired.autoquest.claim) == "table" then
      for bearName, isOn in pairs(desired.autoquest.claim) do
        if isOn then
          session.appliedClaimBears[bearName] = true
        end
      end
    end
    syncCtrl("quests", "bestbluefield", "autoquest", "bestbluefield", "dropdown")
    syncCtrl("quests", "bestredfield", "autoquest", "bestredfield", "dropdown")
    syncCtrl("quests", "bestwhitefield", "autoquest", "bestwhitefield", "dropdown")
    syncCtrl("quests", "goomethod", "autoquest", "goomethod", "dropdown")
    syncCtrl("quests", "pollen", "autoquest", "pollen", "toggle")
    syncCtrl("quests", "goo", "autoquest", "goo", "toggle")
    syncCtrl("quests", "mobs", "autoquest", "mobs", "toggle")
    syncCtrl("quests", "ants", "autoquest", "ants", "toggle")
    syncCtrl("quests", "ragetokens", "autoquest", "ragetokens", "toggle")
    syncCtrl("quests", "planters", "autoquest", "planters", "toggle")
    syncCtrl("quests", "allowedplanters", "autoquest", "allowedplanters", "dropdown")
    syncCtrl("quests", "memorymatch", "autoquest", "memorymatch", "toggle")
    syncCtrl("quests", "windshrine", "autoquest", "windshrine", "toggle")
    syncCtrl("quests", "sharebeans", "autoquest", "sharebeans", "toggle")
    syncCtrl("quests", "craft", "autoquest", "craft", "toggle")
    syncCtrl("quests", "items", "autoquest", "items", "toggle")
    syncCtrl("quests", "feedbees", "autoquest", "feedbees", "toggle")
    syncCtrl("quests", "levelbees", "autoquest", "levelbees", "toggle")
    syncCtrl("quests", "treats", "autoquest", "treats", "toggle")
    syncCtrl("quests", "rj", "autoquest", "rj", "toggle")
    syncCtrl("quests", "dupedtokens", "autoquest", "dupedtokens", "toggle")
    syncCtrl("quests", "honeybee", "autoquest", "honeybee", "toggle")
    syncCtrl("quests", "blackbear2", "autoquest", "blackbear2", "toggle")
    syncCtrl("quests", "puffshrooms", "autoquest", "puffshrooms", "toggle")
    syncCtrl("quests", "petals", "autoquest", "petals", "toggle")
    syncCtrl("quests", "nearblooms", "autoquest", "nearblooms", "toggle")
    syncCtrl("quests", "toys", "autoquest", "toys", "toggle")
    syncCtrl("quests", "tools", "autoquest", "tools", "toggle")
    if Atlas.State.IsBeesmas then
      syncCtrl("quests", "xmas", "autoquest", "xmas", "toggle")
      syncCtrl("quests", "beebear", "autoquest", "beebear", "toggle")
      syncCtrl("quests", "gummybear", "autoquest", "gummybear", "toggle")
      syncCtrl("quests", "stickbug", "autoquest", "stickbug", "toggle")
    end
    syncCtrl("quests", "blackbear", "autoquest", "blackbear", "toggle")
    syncCtrl("quests", "motherbear", "autoquest", "motherbear", "toggle")
    syncCtrl("quests", "pandabear", "autoquest", "pandabear", "toggle")
    syncCtrl("quests", "sciencebear", "autoquest", "sciencebear", "toggle")
    syncCtrl("quests", "dapperbear", "autoquest", "dapperbear", "toggle")
    syncCtrl("quests", "onett", "autoquest", "onett", "toggle")
    syncCtrl("quests", "spiritbear", "autoquest", "spiritbear", "toggle")
    syncCtrl("quests", "buckobee", "autoquest", "buckobee", "toggle")
    syncCtrl("quests", "rileybee", "autoquest", "rileybee", "toggle")
    syncCtrl("quests", "polarbear", "autoquest", "polarbear", "toggle")
    syncCtrl("quests", "brownbear", "autoquest", "brownbear", "toggle")
    Atlas.Config.autoquest.enabled = prevAqEnabled
    syncCtrl("quests", "enabled", "autoquest", "enabled", "toggle")
    if els and els.quests and els.quests.enabled and els.quests.enabled.Toggled ~= desired.autoquest.enabled then
      pcall(Atlas.UI.Controls.ToggleSwitch, els.quests.enabled, desired.autoquest.enabled)
    end
    Atlas.Config.autoquest.enabled = desired.autoquest.enabled

    -- Combat
    for _, k in ipairs({
      "avoidmobs", "aphid", "ladybug", "beetle", "spider", "mantis", "scorpion", "werewolf",
      "vicious", "viciousdaily", "viciousgifted", "viciousignore", "windy", "tunnelbear", "kingbeetle", "mondo", "lootmondo", "crab", "snail",
      "ant", "babylove", "babylovefarm",
    }) do
      syncCtrl("combat", k, "combat", k, "toggle")
    end
    syncCtrl("combat", "viciousmin", "combat", "viciousmin", "slider")
    syncCtrl("combat", "viciousmax", "combat", "viciousmax", "slider")
    syncCtrl("combat", "crabmethod", "combat", "crabmethod", "dropdown")
    if Atlas.Features and Atlas.Features.ViciousUtils and Atlas.Features.ViciousUtils.SyncTask then
      pcall(Atlas.Features.ViciousUtils.SyncTask, false)
    end

    -- Planters (Nectar)
    if desired.planters and desired.planters.nectar then
      local changedPlanters = (Atlas.Config.planters.enabled ~= desired.planters.enabled)
        or (Atlas.Config.planters.method ~= desired.planters.method)
        or not shallowTableEqual(Atlas.Config.planters.nectar.allowedplanters, desired.planters.nectar.allowedplanters)
        or not shallowTableEqual(Atlas.Config.planters.nectar.blacklistedfields, desired.planters.nectar.blacklistedfields)
        or (Atlas.Config.planters.nectar.preset ~= desired.planters.nectar.preset)
        or (Atlas.Config.planters.nectar.harvestatpercentage ~= desired.planters.nectar.harvestatpercentage)
        or (Atlas.Config.planters.nectar.harvestat ~= desired.planters.nectar.harvestat)
        or (Atlas.Config.planters.nectar.harvestaftertime ~= desired.planters.nectar.harvestaftertime)
        or (Atlas.Config.planters.nectar.timetoharvest ~= desired.planters.nectar.timetoharvest)
        or (Atlas.Config.planters.nectar.farmfield ~= desired.planters.nectar.farmfield)
        or (desired.planters.rewards and type(Atlas.Config.planters.rewards) == "table" and Atlas.Config.planters.rewards.enabled ~= desired.planters.rewards.enabled)
      local NECTAR_SYNC_NAMES = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }
      if not changedPlanters then
        for _, nName in ipairs(NECTAR_SYNC_NAMES) do
          local lk = string.lower(nName)
          if Atlas.Config.planters.nectar[lk] ~= desired.planters.nectar[lk]
            or Atlas.Config.planters.nectar[lk .. "p"] ~= desired.planters.nectar[lk .. "p"]
            or Atlas.Config.planters.nectar[lk .. "min"] ~= desired.planters.nectar[lk .. "min"] then
            changedPlanters = true
            break
          end
        end
      end
      Atlas.Config.planters.enabled = desired.planters.enabled
      Atlas.Config.planters.method = desired.planters.method
      for nk, nv in pairs(desired.planters.nectar) do
        Atlas.Config.planters.nectar[nk] = (type(nv) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(nv) or nv
      end
      if desired.planters.rewards and type(Atlas.Config.planters.rewards) == "table" then
        for rk, rv in pairs(desired.planters.rewards) do
          Atlas.Config.planters.rewards[rk] = (type(rv) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(rv) or rv
        end
      end
      if changedPlanters then
        if els and els.planters and els.planters.method then
          pcall(Atlas.UI.Controls.SetDropdown, els.planters.method, desired.planters.method)
        end
        if els and els.planters and els.planters.nectar then
          if els.planters.nectar.farmfield and desired.planters.nectar.farmfield ~= nil then
            pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.nectar.farmfield, desired.planters.nectar.farmfield, true)
          end
          if els.planters.nectar.preset then
            pcall(Atlas.UI.Controls.SetDropdown, els.planters.nectar.preset, desired.planters.nectar.preset, true)
          end
          if els.planters.nectar.allowedplanters then
            local apCopy = (type(desired.planters.nectar.allowedplanters) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
              and Atlas.Utils.DeepCopy(desired.planters.nectar.allowedplanters)
              or desired.planters.nectar.allowedplanters
            pcall(Atlas.UI.Controls.SetDropdown, els.planters.nectar.allowedplanters, apCopy, true)
          end
          if els.planters.nectar.blacklistedfields then
            local blCopy = (type(desired.planters.nectar.blacklistedfields) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
              and Atlas.Utils.DeepCopy(desired.planters.nectar.blacklistedfields)
              or desired.planters.nectar.blacklistedfields
            pcall(Atlas.UI.Controls.SetDropdown, els.planters.nectar.blacklistedfields, blCopy, true)
          end
          if els.planters.nectar.harvestatpercentage then
            pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.nectar.harvestatpercentage, desired.planters.nectar.harvestatpercentage, true)
          end
          if els.planters.nectar.harvestat then
            pcall(Atlas.UI.Controls.SetSlider, els.planters.nectar.harvestat, desired.planters.nectar.harvestat, true)
          end
          if els.planters.nectar.harvestaftertime then
            pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.nectar.harvestaftertime, desired.planters.nectar.harvestaftertime, true)
          end
          if els.planters.nectar.timetoharvest then
            pcall(Atlas.UI.Controls.SetSlider, els.planters.nectar.timetoharvest, desired.planters.nectar.timetoharvest, true)
          end
          for _, nName in ipairs(NECTAR_SYNC_NAMES) do
            local lk = string.lower(nName)
            if els.planters.nectar["farm" .. nName] and desired.planters.nectar[lk] ~= nil then
              pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.nectar["farm" .. nName], desired.planters.nectar[lk], true)
            end
            if els.planters.nectar[nName .. "p"] and desired.planters.nectar[lk .. "p"] ~= nil then
              pcall(Atlas.UI.Controls.SetSlider, els.planters.nectar[nName .. "p"], desired.planters.nectar[lk .. "p"], true)
            end
            if els.planters.nectar[nName .. "min"] and desired.planters.nectar[lk .. "min"] ~= nil then
              pcall(Atlas.UI.Controls.SetSlider, els.planters.nectar[nName .. "min"], desired.planters.nectar[lk .. "min"], true)
            end
          end
          -- Re-apply desired nectar fields in case a UI mock ignores skipCallback
          for nk, nv in pairs(desired.planters.nectar) do
            Atlas.Config.planters.nectar[nk] = (type(nv) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(nv) or nv
          end
        end
        if desired.planters.rewards and els and els.planters and els.planters.rewards and els.planters.rewards.enabled then
          pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.rewards.enabled, desired.planters.rewards.enabled, true)
        end
        if els and els.planters and els.planters.enabled then
          pcall(Atlas.UI.Controls.ToggleSwitch, els.planters.enabled, desired.planters.enabled)
        end
        if Atlas.State.Timers and Atlas.State.Timers.planters then
          pcall(Atlas.State.Timers.planters)
        end
      end
    end

    -- Toys, Beesmas, Dispensers, Memory Match, Hive
    syncCtrl("toys", "enabled", "toys", "enabled", "toggle")
    syncCtrl("toys", "wealthclock", "toys", "wealthclock", "toggle")
    syncCtrl("toys", "honeystorm", "toys", "honeystorm", "toggle")
    syncCtrl("toys", "sproutsummoner", "toys", "sproutsummoner", "toggle")
    syncCtrl("toys", "meteor", "toys", "meteor", "toggle")
    local newStickers1 = (type(desired.toys.stickers1) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
      and Atlas.Utils.DeepCopy(desired.toys.stickers1)
      or (desired.toys.stickers1 or false)
    local stickers1Changed = not shallowTableEqual(Atlas.Config.toys.stickers1, newStickers1)
    Atlas.Config.toys.stickers1 = newStickers1
    if stickers1Changed and Atlas.State.Timers and Atlas.State.Timers.stacker then
      pcall(Atlas.State.Timers.stacker)
    end
    syncCtrl("toys", "tickets", "toys", "tickets", "toggle")
    syncCtrl("toys", "stacker", "toys", "stacker", "toggle")
    syncCtrl("toys", "nectars", "toys", "nectars", "dropdown")
    syncCtrl("toys", "condenser", "toys", "condenser", "toggle")
    if Atlas.State.IsBeesmas then
      for _, bk in ipairs({
        "beesmasfeast", "candles", "gingerbreadhouse", "onettlidart",
        "samovar", "stockings", "snowmachine", "wintermm", "gummybeacon", "gummybeacon2",
      }) do
        syncCtrl("toys", bk, "beesmas", bk, "toggle")
      end
      syncCtrl("toys", "gummybeacon3", "beesmas", "gummybeacon3", "dropdown")
      syncCtrl("farming", "snowflake", "beesmas", "snowflake", "toggle")
      syncCtrl("farming", "snowflakeat", "beesmas", "snowflakeat", "slider")
      syncCtrl("farming", "honeymaskwreath", "beesmas", "honeymaskwreath", "toggle")
      syncCtrl("farming", "coolbreeze", "beesmas", "coolbreeze", "toggle")
      for _, ck in ipairs({ "snowbear", "roboparty", "partyspawn", "partymobsbl2" }) do
        syncCtrl("_none", ck, "beesmas", ck, "toggle")
      end
    else
      for bk in pairs(desired.beesmas or {}) do
        syncCtrl("_none", bk, "beesmas", bk, "toggle")
      end
    end
    syncCtrl("toys", "targetlvl", "hive", "targetlvl", "slider")
    for dk in pairs(desired.dispensers or {}) do
      syncCtrl("toys", dk, "dispensers", dk, "toggle")
    end
    for mk in pairs(desired.memorymatch or {}) do
      if mk == "blacklist" then
        syncCtrl("toys", "blacklist", "memorymatch", "blacklist", "dropdown")
      else
        syncCtrl("toys", mk, "memorymatch", mk, "toggle")
      end
    end

    -- Debug / Misc / Antilag
    local newBqBuy2 = (type(desired.misc.bqbuy2) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
      and Atlas.Utils.DeepCopy(desired.misc.bqbuy2)
      or (desired.misc.bqbuy2 or false)
    local bqBuy2Changed = not deepTableEqual(Atlas.Config.misc.bqbuy2, newBqBuy2)
    Atlas.Config.misc.bqbuy2 = newBqBuy2
    if bqBuy2Changed and Atlas.State.Timers and Atlas.State.Timers.dappershop then
      pcall(Atlas.State.Timers.dappershop)
    end
    syncCtrl("toys", "bqbuy", "misc", "bqbuy", "toggle")
    syncCtrl("debug", "autorejoin", "misc", "autorejoin", "toggle", true)
    syncCtrl("debug", "main", "antilag", "main", "toggle")
    syncCtrl("debug", "tokens", "antilag", "tokens", "toggle")
    syncCtrl("debug", "honeytokens", "antilag", "honeytokens", "toggle")
    syncCtrl("debug", "particles", "antilag", "particles", "toggle")

    syncCtrl("toys", "required", "boosters", "required", "toggle")
    syncCtrl("toys", "min", "boosters", "min", "slider")
    syncCtrl("toys", "wanted", "boosters", "wanted", "slider")
    syncCtrl("toys", "dicetime", "boosters", "dicetime", "slider")
    syncCtrl("toys", "fieldsbl", "boosters", "fieldsbl", "dropdown")
    syncCtrl("toys", "allowed", "boosters", "allowed", "dropdown")
    syncCtrl("toys", "boosters", "boosters", "enabled", "toggle")
    end)

    Atlas.State.SuppressConfigSave = prevSuppress
    Atlas.State.AutoProgSuppressCancel = prevSupCancel
    if not okDiff then
      error(diffErr)
    end
  end

  -- === Enable / Disable Autonomous Mode ===

  function AutoProg.Enable(fromStartup)
    if Atlas.State.AutoProgApplying then
      return
    end
    Atlas.State.AutoProgApplying = true
    local ok, err = pcall(function()
      if not Atlas.State.AutoProgLocked then
        session.prevIsRunning = (Atlas.State.IsRunning ~= nil and Atlas.State.IsRunning ~= false)
      end
      resetSession()
      AutoProg.CaptureManualBackup()
      Atlas.State.AutoProgLocked = true
      Atlas.Config.autoprog.enabled = true
      if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
        Atlas.Utils.SaveAutoProgConfig()
      end

      local okStats, stObj = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if not okStats or type(stObj) ~= "table" then stObj = {} end

      local cfg = getCfg()
      local tel = AutoProg.CollectTelemetry(stObj)
      if tel.beeCount > (Atlas.Player.BeeCount or 0) and Atlas.Features and Atlas.Features.SyncBeeCountAndFields then
        pcall(Atlas.Features.SyncBeeCountAndFields, stObj)
      end
      local st = AutoProg.EvaluateState(tel, stObj, cfg)
      local desired = AutoProg.BuildDesiredConfig(tel, st, stObj, cfg)

      -- Preserve user's Webhook & UI visual preferences, override gameplay completely
      local prevSupCancel = Atlas.State.AutoProgSuppressCancel
      Atlas.State.AutoProgSuppressCancel = true
      local okApply, applyErr = pcall(function()
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.config and Atlas.UI.Elements.config.movement and Atlas.Config.vars and Atlas.Config.vars.movement ~= desired.vars.movement then
          local prevSup = Atlas.State.SuppressConfigSave
          Atlas.State.SuppressConfigSave = true
          pcall(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements.config.movement, desired.vars.movement)
          Atlas.State.SuppressConfigSave = prevSup
        end
        mergeDesiredIntoConfig(desired)
        if type(desired.autoquest.claim) == "table" then
          for bearName, isOn in pairs(desired.autoquest.claim) do
            if isOn then
              session.appliedClaimBears[bearName] = true
            end
          end
        end
        Atlas.Config.toys.prog = true

        if Atlas.ConfigApply and Atlas.UI and Atlas.UI.Elements then
          Atlas.ConfigApply(Atlas.UI.Elements, true, true)
        else
          AutoProg.ApplyDiff(desired)
        end
      end)
      Atlas.State.AutoProgSuppressCancel = prevSupCancel
      if not okApply then
        error(applyErr)
      end

      session.lastAppliedSig = computeDesiredSignature(desired, st)
      session.nextWake = nil
      session.goalStopDone = false
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("progression", true, Atlas.TaskManager.task1, "cancelled", true)
      end
      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything then
        local prevSup = Atlas.State.SuppressConfigSave
        Atlas.State.SuppressConfigSave = true
        pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.home.stop_everything, false, true)
        Atlas.State.SuppressConfigSave = prevSup
      end
      Atlas.State.IsRunning = true
      if Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and not Atlas.Runtime.hasGetUpvalue() and not session.androidWarned then
        session.androidWarned = true
        logMsg("AutoProg", "Android/limited executor detected (no debug.getupvalue): Planters & Memory Match auto-disabled")
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
          Atlas.UI.Console.status(nil, "AutoProg: Planters & Memory Match disabled (no getupvalue support)")
        end
      end
      logMsg("AutoProg", "Enabled (color=" .. tostring(cfg.hive_color) .. " bees=" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. " stage=" .. st.stageName .. ")")
      if Atlas.ThreadManager and Atlas.ThreadManager.Add then
        Atlas.ThreadManager:Add("autoprog_ui", function()
          while Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled do
            task.wait(1.5)
            if Atlas.UI and Atlas.UI.MainFrame and Atlas.UI.MainFrame.Visible then
              pcall(refreshUI)
            end
          end
        end)
      end
    end)
    Atlas.State.AutoProgApplying = nil
    if not ok then
      warn("[Atlas.AutoProg.Enable]", err)
      logMsg("AutoProgErr", tostring(err))
      Atlas.State.AutoProgLocked = nil
      if Atlas.Config and Atlas.Config.autoprog then
        Atlas.Config.autoprog.enabled = false
      end
      if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
        pcall(Atlas.Utils.SaveAutoProgConfig)
      end
      pcall(AutoProg.RestoreManualBackup)
      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.progression and Atlas.UI.Elements.progression.enabled then
        local prevSup = Atlas.State.SuppressConfigSave
        Atlas.State.SuppressConfigSave = true
        pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.progression.enabled, false, true)
        Atlas.State.SuppressConfigSave = prevSup
      end
    end
    AutoProg.RefreshUI()
  end

  function AutoProg.Disable(skipRestore)
    if Atlas.State.AutoProgApplying then
      return
    end
    Atlas.State.AutoProgApplying = true
    local ok, err = pcall(function()
      Atlas.Config.autoprog.enabled = false
      if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
        Atlas.Utils.SaveAutoProgConfig()
      end
      Atlas.State.AutoProgLocked = nil
      session.lastAppliedSig = nil
      session.nextWake = nil
      session.goalStopDone = false

      -- M5 fix: always reset live BSS Auto-Jelly toggles (RollToGifted/RollToMythic) on Disable
      local h = H()
      if h and type(h.disableAutoJellySettings) == "function" then
        local okSt, curStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okSt and type(curStats) == "table" then
          pcall(h.disableAutoJellySettings, curStats)
        end
      end

      if skipRestore then
        Atlas.State.ManualConfigBackup = nil
        pcall(function()
          if type(delfile) == "function" and type(isfile) == "function" and isfile("atlas1/manual_backup.json") then
            delfile("atlas1/manual_backup.json")
          end
        end)
      else
        AutoProg.RestoreManualBackup()
      end
      if type(Atlas.Config.toys) == "table" then
        Atlas.Config.toys.prog = false
      end
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("progression", nil, Atlas.TaskManager.task1, "cancelled", true)
      end
      local restoreRun
      if session.prevIsRunning ~= nil then
        restoreRun = session.prevIsRunning
      else
        restoreRun = (Atlas.State.IsRunning ~= nil and Atlas.State.IsRunning ~= false)
      end
      session.prevIsRunning = nil
      resetSession()
      if Atlas.State then
        Atlas.State.LastAutoProgAction = nil
        Atlas.State.AutoProgReservedHoney = 0
        Atlas.State.ProgDirector = nil
      end
      if Atlas.Features and Atlas.Features.QuestDirector and type(Atlas.Features.QuestDirector.Reset) == "function" then
        pcall(Atlas.Features.QuestDirector.Reset)
      elseif Atlas.State then
        Atlas.State.QuestDirector = nil
      end
      if Atlas.ThreadManager and Atlas.ThreadManager.Cancel then
        Atlas.ThreadManager:Cancel("autoprog_ui")
      end
      if not skipRestore and Atlas.ConfigApply and Atlas.UI and Atlas.UI.Elements then
        Atlas.ConfigApply(Atlas.UI.Elements, restoreRun, true)
      end
      logMsg("AutoProg", skipRestore and "Disabled (new config load)" or "Disabled (manual config restored)")
    end)
    Atlas.State.AutoProgApplying = nil
    if not ok then
      warn("[Atlas.AutoProg.Disable]", err)
      logMsg("AutoProgErr", tostring(err))
    end
    AutoProg.RefreshUI()
  end

  -- === Hybrid Movement Wrapper (C4: allowInWalk permits one-shot safe Tween strictly for LavaShop) ===

  function AutoProg.WithTempTween(ctx, needed, fn, allowInWalk)
    local cfg = getCfg()
    local wasLocked = (Atlas.State.AutoProgLocked == true)
    local wasEnabled = (cfg.enabled == true)
    local switched = false
    local canTempTween = (cfg.movement_mode == "Hybrid") or (allowInWalk == true and cfg.movement_mode == "Walk")
    if needed and canTempTween and Atlas.Config.vars.movement ~= "Tween" then
      switched = true
      local prevSup = Atlas.State.SuppressConfigSave
      local prevSupCancel = Atlas.State.AutoProgSuppressCancel
      Atlas.State.SuppressConfigSave = true
      Atlas.State.AutoProgSuppressCancel = true
      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.config and Atlas.UI.Elements.config.movement then
        pcall(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements.config.movement, "Tween")
      else
        Atlas.Config.vars.movement = "Tween"
      end
      Atlas.State.AutoProgSuppressCancel = prevSupCancel
      Atlas.State.SuppressConfigSave = prevSup
    end

    local ok, res = pcall(fn, ctx)

    -- Unified safe Tween descent BEFORE switching back to Walk (protects Moon Amulet, Star Amulets, LavaShop, GummyBearShop & 0-edge NavNodes)
    if switched and Atlas.Config.vars.movement == "Tween" then
      local hrp = Atlas.Player and Atlas.Player.HRP
      local curPos = hrp and hrp.Position
      local needReturn = false
      if curPos then
        local navPos = Atlas.Data and Atlas.Data.NavPositions
        local navNodes = Atlas.Data and Atlas.Data.NavNodes
        local bestId, bestDist = nil, math.huge
        if type(navPos) == "table" then
          for id, p in pairs(navPos) do
            local okD, d = pcall(function() return (p - curPos).Magnitude end)
            if okD and type(d) == "number" and d < bestDist then
              bestDist = d
              bestId = id
            end
          end
        end
        local onDeadEnd = (bestId ~= nil and type(navNodes) == "table" and (type(navNodes[bestId]) ~= "table" or next(navNodes[bestId]) == nil))
        local offGraph = (bestDist < math.huge and bestDist > 25)
        local highSky = (curPos.Y > 65)
        needReturn = onDeadEnd or offGraph or highSky
      end
      if needReturn then
        local groundPos = nil
        pcall(function()
          local hSp = Atlas.Player.Hive and Atlas.Player.Hive:FindFirstChild("SpawnPos")
          if hSp and hSp.Value then
            groundPos = hSp.Value.Position
          end
        end)
        if not groundPos then
          pcall(function()
            local lpSp = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
            if lpSp and lpSp.Value then
              groundPos = lpSp.Value.Position
            end
          end)
        end
        groundPos = groundPos or (Atlas.State and Atlas.State.CurrentFieldPos) or Vector3.new(-115, 5, 332)
        pcall(Atlas.Movement.WalkTo, { cancelled = false }, groundPos + Vector3.new(0, 3, 0), "GroundReturn")
        if Atlas.Movement and Atlas.Movement.SafeMove then
          pcall(Atlas.Movement.SafeMove, 0, 0)
        end
      end
    end

    if switched then
      local curCfg = getCfg()
      local disabledMidTrip = (wasLocked and not Atlas.State.AutoProgLocked) or (wasEnabled and not (curCfg and curCfg.enabled))
      if not disabledMidTrip and (curCfg.movement_mode == "Hybrid" or (allowInWalk == true and curCfg.movement_mode == "Walk")) then
        local prevSup = Atlas.State.SuppressConfigSave
        local prevSupCancel = Atlas.State.AutoProgSuppressCancel
        Atlas.State.SuppressConfigSave = true
        Atlas.State.AutoProgSuppressCancel = true
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.config and Atlas.UI.Elements.config.movement then
          pcall(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements.config.movement, "Walk")
        else
          Atlas.Config.vars.movement = "Walk"
        end
        Atlas.State.AutoProgSuppressCancel = prevSupCancel
        Atlas.State.SuppressConfigSave = prevSup
      end
    end

    if not ok then
      return false, res
    end
    return res
  end

  -- === Action Helpers ===

  local function pickBestEmptyCellForBee(beeName, emptyX, emptyY, stats, unlockedSlots)
    local h = H()
    if beeName == "Tabby" and type(stats.Honeycomb) == "table" then
      -- Prefer bottom-center slot (row y=1, cols x=3,2,4,1,5) for shortest Tabby convert flight!
      for _, tryX in ipairs({ 3, 2, 4, 1, 5 }) do
        local col = stats.Honeycomb["x" .. tryX]
        local cell = type(col) == "table" and col.y1
        if not (type(cell) == "table" and cell.Type) and not (h and h.isHiveCellLocked and h.isHiveCellLocked(tryX, 1)) then
          return tryX, 1
        end
      end
    end
    return emptyX, emptyY
  end

  local function pickSafeEggToHatch(tel, stats, cfg, st)
    local prof = P()
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local allowStar = (cfg.auto_star_egg == true) and tel.allNonMythicGiftedInHive
    local reserves = prof.GetEggReserves(tel.color, tel.hasEndgameMask, allowStar, tel.hasHoneyMask)
    local isStage7 = (type(st) == "table" and (tonumber(st.stage) or 0) >= 7)

    -- 1. Free Event bee eggs or required Event Bee Jellies in inventory
    local _, targetHiveCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
    for evName in pairs((Atlas.Data.ShopItems and Atlas.Data.ShopItems.event) or {}) do
      local kEgg = evName .. "Bee"
      if (tonumber(eggs[kEgg]) or 0) > 0 then
        return kEgg, evName
      end
      local kJelly = evName .. "BeeJelly"
      if (tonumber(eggs[kJelly]) or 0) > 0 and (tel.hiveCounts[evName] or 0) == 0
        and ((targetHiveCounts and (targetHiveCounts[evName] or 0) > 0) or (not isStage7 and tel.beeCount < 40)) then
        return kJelly, evName
      end
    end

    -- 2. Star Egg ONLY when safe (all Common/Rare/Epic/Legendary Gifted already in hive)
    if allowStar then
      for _, k in ipairs({ "Star", "StarEgg" }) do
        if (tonumber(eggs[k]) or 0) > (reserves.Star or 0) then
          return k, "Star"
        end
      end
    end

    -- 3. Safe high-value eggs (M7: includes GiftedMythic; Diamond=5 reserved on Blue, Gold=0)
    for _, k in ipairs({ "GiftedMythic", "Mythic", "GiftedDiamond", "GiftedGold", "GiftedSilver", "Silver" }) do
      if (tonumber(eggs[k]) or 0) > 0 then
        return k, k
      end
    end
    if (tonumber(eggs.Diamond) or 0) > (reserves.Diamond or 0) then
      return "Diamond", "Diamond"
    end
    if (tonumber(eggs.Gold) or 0) > (reserves.Gold or 0) then
      return "Gold", "Gold"
    end
    if (tonumber(eggs.Basic) or 0) > 0 then
      return "Basic", "Basic"
    end
    return nil
  end

  local function tryRedeemCodes(ctx, stats)
    local h = H()
    local prof = P()
    local redeemed = {}
    h.collectRedeemedCodes(stats.Codes, redeemed)

    local function fireList(list, requireGroup)
      for _, code in ipairs(list) do
        if ctx.cancelled then return "restart" end
        local low = string.lower(code)
        if not redeemed[low] and not session.codesTried[low] then
          if requireGroup then
            if not Atlas.State.Gates.group then
              local okGrp, inGrp = pcall(function() return Atlas.Player.LocalPlayer:IsInGroup(3982592) end)
              Atlas.State.Gates.group = okGrp and inGrp == true
            end
            if not Atlas.State.Gates.group then
              continue
            end
          end
          session.codesTried[low] = true
          Atlas.UI.Console.status(nil, "AutoProg: Redeeming code", code)
          pcall(Atlas.Events.PromoCodeEvent.FireServer, Atlas.Events.PromoCodeEvent, code)
          task.wait(0.35)
          local okFr, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          if okFr and type(fresh) == "table" and type(fresh.Codes) == "table" then
            stats.Codes = fresh.Codes
            h.collectRedeemedCodes(fresh.Codes, redeemed)
          end
        end
      end
      return nil
    end

    if fireList(prof.PromoCodes.public, false) == "restart" then return "restart" end
    if fireList(prof.PromoCodes.group, true) == "restart" then return "restart" end
    return nil
  end

  local function findUngiftedUndiscoveredMythicSlot(tel, stats)
    if type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
      return nil
    end
    local h = H()
    for xKey, col in pairs(stats.Honeycomb) do
      local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
      if x and type(col) == "table" then
        for yKey, cell in pairs(col) do
          local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
          if y and type(cell) == "table" and type(cell.Type) == "string" then
            if h.getBeeRarity(cell.Type) == "Mythic" and not h.isCellGifted(cell)
              and not (tel.discoveredGifted and tel.discoveredGifted[cell.Type])
              and not tel.hiveGifted[cell.Type] then
              return { x = x, y = y, bee = cell.Type }
            end
          end
        end
      end
    end
    return nil
  end

  local function tryFeedStarTreat(ctx, tel, stats, cfg, st)
    if not cfg.use_star_treats or tel.starTreats <= 0 or os.clock() < (session.starTreatNextWake or 0) then
      return nil
    end
    local prof = P()
    local order = (tel.color == "Red") and prof.EventBees.RedStarTreat or prof.EventBees.BlueStarTreat
    for _, evName in ipairs(order) do
      local slot = tel.eventUngifted[evName]
      if slot and not tel.hiveGifted[evName] then
        local h = H()
        local okFeed, feedReason = h.applyHiveEgg(ctx, stats, slot.x, slot.y, tel.starTreatKey, "Star Treat (" .. evName .. ")")
        if okFeed then
          session.starTreatNextWake = 0
          logMsg("AutoProg", "Fed Star Treat to " .. evName .. " Bee at x" .. slot.x .. ",y" .. slot.y)
          return "restart"
        elseif feedReason == "cancelled" then
          return "restart"
        end
        session.starTreatNextWake = os.clock() + 60
        return nil
      end
    end
    -- Stage 6 SSA fallback: once priority Event bees are Gifted, feed Star Treat to an undiscovered-gifted Mythic
    if st and st.stage == 6 and (tel.discoveredGiftedCount or 0) < 40 and not tel.hasTargetSsaPassive then
      local mSlot = findUngiftedUndiscoveredMythicSlot(tel, stats)
      if mSlot then
        local h = H()
        local okFeed, feedReason = h.applyHiveEgg(ctx, stats, mSlot.x, mSlot.y, tel.starTreatKey, "Star Treat (" .. mSlot.bee .. ")")
        if okFeed then
          session.starTreatNextWake = 0
          logMsg("AutoProg", "Fed Star Treat to Mythic " .. mSlot.bee .. " Bee (SSA 40 Gifted) at x" .. mSlot.x .. ",y" .. mSlot.y)
          return "restart"
        elseif feedReason == "cancelled" then
          return "restart"
        end
        session.starTreatNextWake = os.clock() + 60
      end
    end
    return nil
  end

  local function tryEquipBestOwned(ctx, tel, stats, cfg)
    local h = H()
    local itemsByCat = (Atlas.Data.ShopItems and Atlas.Data.ShopItems.items) or {}
    local equippedAcc = type(stats.EquippedAccessories) == "table" and stats.EquippedAccessories or {}
    local now = os.clock()

    if tel.beeCount > (session.equipFailBeeCount or 0) then
      session.equipFailCounts = {}
      session.equipCooldowns = {}
      session.equipFailBeeCount = tel.beeCount
    end

    local aqToolsOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled == true and Atlas.Config.autoquest.tools == true)
    local hasActiveQuestTool = false
    if aqToolsOn and Atlas.State and Atlas.State.Quests then
      if type(Atlas.State.Quests.PrevCollector) == "string" and Atlas.State.Quests.PrevCollector ~= "" then
        hasActiveQuestTool = true
      elseif type(Atlas.State.Quests.list) == "table" then
        for _, qe in ipairs(Atlas.State.Quests.list) do
          if type(qe) == "table" and type(qe.Tool) == "string" and qe.Tool ~= "" and tel.ownedByName[qe.Tool] then
            hasActiveQuestTool = true
            break
          end
        end
      end
    end
    local convCfg = Atlas.Config and Atlas.Config.convert
    local reqMaskActive = Atlas.State and type(Atlas.State.RequestedMask) == "string" and Atlas.State.RequestedMask ~= ""
    local honeyMaskPreserved = (convCfg and convCfg.honeymask == true and equippedAcc.Hat == "Honey Mask") or reqMaskActive

    for cat, bestIdx in pairs(tel.bestOwned) do
      if bestIdx and bestIdx > 0 and cat ~= "planters" then
        local bestName = itemsByCat[cat] and itemsByCat[cat][bestIdx]
        if cat == "Hat" and tel.bestOwnedMask then
          bestName = tel.bestOwnedMask
        end
        if bestName == "Sticker-Seeker" then
          bestName = nil
        end
        if cat == "tools" and hasActiveQuestTool then
          bestName = nil
        elseif cat == "Hat" and (reqMaskActive or (honeyMaskPreserved and bestName == (convCfg and convCfg.defaultmask))) then
          bestName = nil
        end
        if bestName and tel.ownedByName[bestName] and now >= (session.equipCooldowns[bestName] or 0) then
          local eq = false
          if cat == "tools" then eq = (stats.EquippedCollector == bestName)
          elseif cat == "sprinklers" then eq = (stats.EquippedSprinkler == bestName)
          elseif cat == "gliders" then eq = (stats.EquippedParachute == bestName)
          else eq = (equippedAcc[cat] == bestName)
          end
          if not eq then
            local shopName = resolveShopName(h, bestName)
            local canReach = false
            if shopName == "LavaShop" then
              canReach = h.canAccessShop("RedHQ", stats) and (tel.beeCount >= 15)
            elseif shopName == "DiamondMaskShop" then
              canReach = (tel.beeCount >= 15) and ((cfg == nil or cfg.movement_mode ~= "Walk") or tel.hasGlider)
            elseif shopName then
              canReach = h.canAccessShop(shopName, stats)
            end
            if canReach then
              local needTween = (shopName == "LavaShop") or (shopName == "DiamondMaskShop" and not tel.hasGlider)
              Atlas.UI.Console.status(nil, "AutoProg: Equipping", bestName)
              local equipRes = AutoProg.WithTempTween(ctx, needTween, function(c)
                if not h.travelToShop(c, shopName) then
                  return c.cancelled and "cancelled" or "travel_fail"
                end
                local equipCat = (cat == "tools" and "Collector") or (cat == "sprinklers" and "Sprinkler") or (cat == "gliders" and "Parachute") or "Accessory"
                task.wait(0.25)
                local okEq, eqRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Equip", { Type = bestName, Category = equipCat })
                if okEq and eqRes then
                  task.wait(0.25)
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  return "equipped"
                end
                return "equip_fail"
              end, shopName == "LavaShop")
              if equipRes == "equipped" or equipRes == "cancelled" then
                if equipRes == "equipped" then
                  session.equipFailCounts[bestName] = 0
                end
                return "restart"
              end
              local cnt = (session.equipFailCounts[bestName] or 0) + 1
              session.equipFailCounts[bestName] = cnt
              session.equipFailBeeCount = tel.beeCount
              local backoff = (cnt == 1 and 30) or (cnt == 2 and 60) or 150
              if equipRes == "travel_fail" then
                logMsg("AutoProg", "travelToShop failed for " .. tostring(shopName) .. " (equip " .. bestName .. "), retry in " .. backoff .. "s")
              else
                Atlas.UI.Console.error("[AutoProg] Failed to equip", bestName, "(retry in " .. backoff .. "s)")
              end
              session.lastFailReason = "equip:" .. tostring(bestName) .. ":" .. tostring(equipRes)
              if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                pcall(Atlas.Telemetry.Emit, "autoprog_fail", "warn", {
                  action = "equip",
                  item = tostring(bestName),
                  shop = tostring(shopName),
                  reason = tostring(equipRes),
                  backoffSec = backoff,
                  failCount = cnt,
                }, "ap_equip:" .. tostring(bestName))
              end
              session.equipCooldowns[bestName] = os.clock() + backoff
            end
          end
        end
      end
    end
    return nil
  end

  local function tryBuyNextGear(ctx, tel, st, stats, cfg)
    local ng = st.nextGear
    if not (ng and ng.canAfford and not ng.shopBlocked) then
      return nil
    end
    if tel.beeCount > (session.gearFailBeeCount or 0) then
      session.gearFailCount = 0
      session.gearNextWake = 0
      session.gearFailBeeCount = tel.beeCount
    end
    if os.clock() < (session.gearNextWake or 0) then
      return nil
    end
    local h = H()
    local needTween = (ng.shopName == "LavaShop") or (ng.shopName == "DiamondMaskShop" and not tel.hasGlider)
    Atlas.UI.Console.status(nil, "AutoProg: Buying gear", ng.itemName, "from", ng.shopName)
    local res = AutoProg.WithTempTween(ctx, needTween, function(c)
      if not h.travelToShop(c, ng.shopName) then
        return c.cancelled and "restart" or "travel_fail"
      end
      task.wait(0.25)
      local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", ng.pkg)
      if okBuy and buyRes then
        task.wait(0.25)
        pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        logMsg("AutoProg", "Purchased " .. ng.itemName .. " from " .. ng.shopName)
        return "restart"
      else
        Atlas.UI.Console.error("[AutoProg] Purchase failed for", ng.itemName, "at", ng.shopName)
        session.lastFailReason = "buy:" .. tostring(ng.itemName) .. "@" .. tostring(ng.shopName)
        if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
          pcall(Atlas.Telemetry.Emit, "autoprog_fail", "warn", {
            action = "purchase",
            item = tostring(ng.itemName),
            shop = tostring(ng.shopName),
            okBuy = okBuy == true,
            buyRes = tostring(buyRes),
          }, "ap_buy:" .. tostring(ng.itemName))
        end
        return "buy_fail"
      end
    end, ng.shopName == "LavaShop")
    if res == "restart" then
      session.gearFailCount = 0
      return "restart"
    end
    local cnt = (session.gearFailCount or 0) + 1
    session.gearFailCount = cnt
    session.gearFailBeeCount = tel.beeCount
    local backoff = (cnt == 1 and 15) or (cnt == 2 and 45) or 120
    if res == "travel_fail" then
      logMsg("AutoProg", "travelToShop failed for " .. tostring(ng.shopName) .. " (" .. ng.itemName .. "), retry in " .. backoff .. "s")
    end
    session.gearNextWake = os.clock() + backoff
    return nil
  end

  local function getNextEventGoal(tel, stats, cfg, st)
    local prof = P()
    local purchasesEggs = (stats.Totals and stats.Totals.Purchases and stats.Totals.Purchases.Eggs) or {}
    local receivedEggs = (stats.Totals and stats.Totals.EggsReceived) or {}

    local function hasEvent(bee)
      local k = bee .. "Bee"
      local j = k .. "Jelly"
      return (tel.hiveCounts[bee] or 0) > 0
        or purchasesEggs[k]
        or receivedEggs[k]
        or ((stats.Eggs and tonumber(stats.Eggs[k])) or 0) > 0
        or ((stats.Eggs and tonumber(stats.Eggs[j])) or 0) > 0
    end

    -- Resource event bees first when ready (Vicious / Gummy)
    for _, evName in ipairs(prof.EventBees.Resource) do
      if not hasEvent(evName) then
        if evName == "Vicious" and tel.beeCount >= 15 and tel.stingers >= 250 then
          return { kind = "Claimer", bee = "Vicious", reqTickets = 0 }
        elseif evName == "Gummy" and tel.beeCount >= 20 and tel.gumdrops >= 2500 then
          return { kind = "Claimer", bee = "Gummy", reqTickets = 0 }
        end
      end
    end

    -- Ticket Tent Event Bees (Stages 1-5: own-color core; Stage 6 SSA hunt: also off-color + Puppy for fast 40 Gifted SSA; Stage 7+: don't waste tickets on replaceable bees)
    local stageNum = (type(st) == "table" and st.stage) or 1
    local wantSsaTicketBees = (stageNum == 6)
      and ((tonumber(cfg.target_bees) or 50) >= 40)
      and (cfg.auto_amulets ~= false)
      and not tel.hasTargetSsaPassive
    local tOrder = (prof.GetTicketEventOrder and prof.GetTicketEventOrder(tel.color, wantSsaTicketBees and 6 or 1))
      or ((tel.color == "Red") and prof.EventBees.RedTicket or prof.EventBees.BlueTicket)
    for _, evName in ipairs(tOrder) do
      if not hasEvent(evName) then
        local pkg = { Category = "Eggs", Type = evName .. "Bee", Amount = 1 }
        local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
        local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
        local costTix = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or ((evName == "Cobalt" or evName == "Crimson") and 250 or 500)
        return { kind = "TicketBee", bee = evName, pkg = pkg, cost = costTix }
      end
    end

    -- Ticket Tent Diamond Egg (400t) if Blue missing Diamond Eggs for Diamond Mask (before 1000t Star Treat)
    if cfg.buy_ticket_shop_items and tel.color == "Blue" and not tel.hasEndgameMask and tel.beeCount >= 25 and tel.diamondEggs < 5 then
      local pkg = { Category = "Eggs", Type = "Diamond", Amount = 1 }
      local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
      local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
      local costTix = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or 400
      return { kind = "TicketItem", label = "Diamond Egg", pkg = pkg, cost = costTix }
    end

    -- Ticket Tent Star Treat (1000t) if use_star_treats enabled and feedable ungifted Event Bee waiting
    if cfg.buy_ticket_shop_items and cfg.use_star_treats == true and tel.starTreats == 0 and tel.beeCount >= 25 then
      local hasFeedableEventUngifted = false
      local starOrder = (tel.color == "Red") and prof.EventBees.RedStarTreat or prof.EventBees.BlueStarTreat
      for _, evName in ipairs(starOrder) do
        if tel.eventUngifted[evName] ~= nil and not tel.hiveGifted[evName] then
          hasFeedableEventUngifted = true
          break
        end
      end
      if not hasFeedableEventUngifted and stageNum == 6 and (tel.discoveredGiftedCount or 0) < 40 and not tel.hasTargetSsaPassive then
        hasFeedableEventUngifted = (findUngiftedUndiscoveredMythicSlot(tel, stats) ~= nil)
      end
      if hasFeedableEventUngifted then
        local pkg = { Category = "Eggs", Type = tel.starTreatKey, Amount = 1 }
        local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
        local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
        local costTix = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or 1000
        return { kind = "TicketItem", label = "Star Treat", pkg = pkg, cost = costTix }
      end
    end

    return nil
  end

  local function tryEventOrTicketPurchase(ctx, tel, stats, cfg, st)
    local h = H()
    local goal = getNextEventGoal(tel, stats, cfg, st)
    if not goal then
      return nil, nil
    end
    if os.clock() < (session.eventNextWake or 0) then
      return nil, goal
    end

    if goal.kind == "Claimer" then
      local toyName = goal.bee .. " Bee Claimer"
      local toysFolder = workspace and workspace:FindFirstChild("Toys")
      local toy = toysFolder and toysFolder:FindFirstChild(toyName)
      if toy and toy:FindFirstChild("Platform") then
        local okBtn, btnText, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
        if okBtn and btnText and btnCol ~= "Red" then
          local preEggs = type(stats.Eggs) == "table" and stats.Eggs or {}
          local preBeeEgg = (tonumber(preEggs[goal.bee]) or 0) + (tonumber(preEggs[goal.bee .. "Bee"]) or 0)
          Atlas.UI.Console.status(nil, "AutoProg: Claiming", goal.bee, "Bee")
          if Atlas.Movement.WalkTo(ctx, toy.Platform.Position, toyName) then
            local invoked = false
            local toysFn = Atlas.Modules and Atlas.Modules.Toys
            if type(toysFn) == "function" then
              invoked = pcall(Atlas.ClientStatCache, toysFn, Atlas.Player.LocalPlayer, toy) == true
            end
            if not invoked then
              local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
              if toyEv and type(toyEv.FireServer) == "function" then
                invoked = pcall(toyEv.FireServer, toyEv, toyName) == true
              end
            end
            task.wait(0.5)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            if Atlas.Features and Atlas.Features.SyncBeeCountAndFields then
              pcall(Atlas.Features.SyncBeeCountAndFields)
            end
            local okPostS, postStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
            local postEggs = (okPostS and type(postStats) == "table" and type(postStats.Eggs) == "table") and postStats.Eggs or {}
            local postBeeEgg = (tonumber(postEggs[goal.bee]) or 0) + (tonumber(postEggs[goal.bee .. "Bee"]) or 0)
            local okBtn2, _, btnCol2 = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
            local claimedOk = (postBeeEgg > preBeeEgg) or (okBtn2 and btnCol2 == "Red")
            if claimedOk then
              session.eventNextWake = os.clock() + 10
              logMsg("AutoProg", "Claimed " .. goal.bee .. " Bee")
              return "restart", goal
            end
            session.eventNextWake = os.clock() + 60
            logMsg("AutoProg", "Failed to verify " .. goal.bee .. " Bee claim; backing off 60s")
            return nil, goal
          end
          if ctx and ctx.cancelled then
            return "restart", goal
          end
          session.eventNextWake = os.clock() + 15
          return nil, goal
        end
      end
    elseif tel.tickets >= goal.cost and Atlas.Modules:CanPurchase(goal.pkg, stats) then
      local dest = Atlas.Data.Shops.EventShop or Vector3.new(-230, 16, 400)
      Atlas.UI.Console.status(nil, "AutoProg: Buying", goal.bee or goal.label, "(" .. goal.cost .. " Tickets)")
      if Atlas.Movement.WalkTo(ctx, dest, "Event Egg Shop") then
        task.wait(0.25)
        local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", goal.pkg)
        if okBuy and buyRes then
          task.wait(0.25)
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          logMsg("AutoProg", "Purchased " .. tostring(goal.bee or goal.label) .. " for " .. goal.cost .. " Tickets")
          return "restart", goal
        end
      elseif ctx and ctx.cancelled then
        return "restart", goal
      end
      session.eventNextWake = os.clock() + 15
      return nil, goal
    end
    return nil, goal
  end

  local function tryHatchOrBuySlot(ctx, tel, st, stats, cfg, onlyUrgent)
    local h = H()
    local prof = P()
    local slotInfo = { text = "Next hive slot: Done (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")" }

    -- Even when hive is full / at cap, hatch unplaced Event Bee eggs or required Event Bee Jellies onto an empty or surplus non-Event slot
    if type(stats.Eggs) == "table" and os.clock() >= (session.slotNextWake or 0) then
      local isStage7 = (type(st) == "table" and (tonumber(st.stage) or 0) >= 7)
      local _, reqEventTargets = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
      for evName in pairs((Atlas.Data.ShopItems and Atlas.Data.ShopItems.event) or {}) do
        local evEggKey = evName .. "Bee"
        local evJellyKey = evName .. "BeeJelly"
        local evKey = nil
        if (tonumber(stats.Eggs[evEggKey]) or 0) > 0 then
          evKey = evEggKey
        elseif (tonumber(stats.Eggs[evJellyKey]) or 0) > 0 and ((reqEventTargets and (reqEventTargets[evName] or 0) > 0) or (not isStage7 and tel.beeCount < 40)) then
          evKey = evJellyKey
        end
        if evKey and (tel.hiveCounts[evName] or 0) == 0 then
          local tx, ty = nil, nil
          if tel.beeCount < tel.unlockedSlots then
            local emptyX, emptyY = h.findEmptyHiveCell(stats.Honeycomb, tel.unlockedSlots)
            if emptyX and emptyY then
              tx, ty = pickBestEmptyCellForBee(evName, emptyX, emptyY, stats, tel.unlockedSlots)
            end
          end
          if not (tx and ty) and type(stats.Honeycomb) == "table" then
            local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
            local bestScore = math.huge
            for xKey, col in pairs(stats.Honeycomb) do
              local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
              if x and type(col) == "table" then
                for yKey, cell in pairs(col) do
                  local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                  if y and type(cell) == "table" and type(cell.Type) == "string" then
                    local rar = h.getBeeRarity(cell.Type)
                    if rar ~= "Event" then
                      local req = neededCounts[cell.Type] or 0
                      local have = tel.hiveCounts[cell.Type] or 0
                      local surplus = (req == 0 or have > req)
                      local gifted = h.isCellGifted(cell)
                      local dup = have > 1
                      local score = (surplus and 0 or 500) + (gifted and 100 or 0) + (rar == "Mythic" and 200 or 0) + (dup and 0 or 20)
                      if score < bestScore then
                        bestScore = score
                        tx, ty = x, y
                      end
                    end
                  end
                end
              end
            end
          end
          if tx and ty then
            slotInfo.text = "Next hive slot: Hatching " .. evName .. " Bee"
            local okEv, evReason = h.applyHiveEgg(ctx, stats, tx, ty, evKey, evName)
            if okEv or evReason == "cancelled" then
              session.slotFailStreak = 0
              return "restart", slotInfo
            end
            session.slotFailStreak = (session.slotFailStreak or 0) + 1
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            session.slotNextWake = os.clock() + math.min(300, 15 * (2 ^ math.min(session.slotFailStreak - 1, 4)))
            return nil, slotInfo
          end
        end
      end
    end

    -- Full-hive / stage-cap safe Star Egg hatch once all non-Mythic non-Event bees are already Gifted in hive
    if cfg.auto_star_egg == true and tel.allNonMythicGiftedInHive and tel.starEggs > 0 and os.clock() >= (session.slotNextWake or 0) then
      local starKey = ((tonumber(stats.Eggs and stats.Eggs.Star) or 0) > 0) and "Star" or "StarEgg"
      local tx, ty = nil, nil
      if tel.beeCount < tel.unlockedSlots then
        local emptyX, emptyY = h.findEmptyHiveCell(stats.Honeycomb, tel.unlockedSlots)
        if emptyX and emptyY then
          tx, ty = pickBestEmptyCellForBee("StarEgg", emptyX, emptyY, stats, tel.unlockedSlots)
        end
      end
      if not (tx and ty) and type(stats.Honeycomb) == "table" then
        local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
        local bestScore = math.huge
        for xKey, col in pairs(stats.Honeycomb) do
          local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
          if x and type(col) == "table" then
            for yKey, cell in pairs(col) do
              local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if y and type(cell) == "table" and type(cell.Type) == "string" then
                local rar = h.getBeeRarity(cell.Type)
                local gifted = h.isCellGifted(cell)
                if rar and rar ~= "Event" and rar ~= "Mythic" and not gifted then
                  local req = neededCounts[cell.Type] or 0
                  local have = tel.hiveCounts[cell.Type] or 0
                  local surplus = (req == 0 or have > req)
                  local dup = have > 1
                  local score = (surplus and 0 or 500) + (dup and 0 or 20)
                  if score < bestScore then
                    bestScore = score
                    tx, ty = x, y
                  end
                end
              end
            end
          end
        end
        -- Fallback when all 29 normal bees in hive are unique Gifted: hatch Star Egg on duplicate Gifted normal or duplicate ungifted Mythic
        if not (tx and ty) then
          local fbScore = math.huge
          for xKey, col in pairs(stats.Honeycomb) do
            local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
            if x and type(col) == "table" then
              for yKey, cell in pairs(col) do
                local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                if y and type(cell) == "table" and type(cell.Type) == "string" then
                  local rar = h.getBeeRarity(cell.Type)
                  local gifted = h.isCellGifted(cell)
                  local dup = (tel.hiveCounts[cell.Type] or 0) > 1
                  if dup and ((rar and rar ~= "Event" and rar ~= "Mythic") or (rar == "Mythic" and not gifted)) then
                    local sc = (rar == "Mythic" and 50 or 0) + (gifted and 10 or 0)
                    if sc < fbScore then
                      fbScore = sc
                      tx, ty = x, y
                    end
                  end
                end
              end
            end
          end
        end
      end
      if tx and ty then
        slotInfo.text = "Next hive slot: Hatching Star Egg"
        local okStar, starReason = h.applyHiveEgg(ctx, stats, tx, ty, starKey, "Star Egg")
        if okStar or starReason == "cancelled" then
          session.slotFailStreak = 0
          return "restart", slotInfo
        end
        session.slotFailStreak = (session.slotFailStreak or 0) + 1
        pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        session.slotNextWake = os.clock() + math.min(300, 15 * (2 ^ math.min(session.slotFailStreak - 1, 4)))
        return nil, slotInfo
      end
    end

    if tel.beeCount >= st.stageBeeCap then
      if st.stageBeeCap < (cfg.target_bees or 50) then
        slotInfo.text = "Next hive slot: Held until Stage 7 (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")"
      end
      return nil, slotInfo
    end

    if tel.beeCount < tel.unlockedSlots then
      local emptyX, emptyY = h.findEmptyHiveCell(stats.Honeycomb, tel.unlockedSlots)
      if emptyX and emptyY then
        local chosenKey, label = pickSafeEggToHatch(tel, stats, cfg, st)
        if chosenKey and os.clock() >= (session.slotNextWake or 0) then
          local tx, ty = pickBestEmptyCellForBee(label, emptyX, emptyY, stats, tel.unlockedSlots)
          slotInfo.text = "Next hive slot: Hatching " .. label
          local okHatch, hatchReason = h.applyHiveEgg(ctx, stats, tx, ty, chosenKey, label)
          if okHatch or hatchReason == "cancelled" then
            session.slotFailStreak = 0
            return "restart", slotInfo
          end
          session.slotFailStreak = (session.slotFailStreak or 0) + 1
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          session.slotNextWake = os.clock() + math.min(300, 15 * (2 ^ math.min(session.slotFailStreak - 1, 4)))
          return nil, slotInfo
        end

        local basicPkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
        local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, basicPkg, stats)
        local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
        local eggCost = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or nil
        if eggCost then
          slotInfo.text = "Next hive slot: " .. Atlas.Utils.FormatNumber(eggCost) .. " Honey (" .. tel.beeCount .. "/" .. st.stageBeeCap .. ")"
          -- Priority check: if a cheaper/ready gear item can already be bought, do not starve it
          local buyBlockedByGear = st.nextGear and st.nextGear.matsReady and (st.nextGear.honeyCost <= eggCost)
          if not buyBlockedByGear and tel.honey >= eggCost and os.clock() >= (session.slotNextWake or 0) then
            Atlas.UI.Console.status(nil, "AutoProg: Buying Basic Egg (" .. Atlas.Utils.FormatNumber(eggCost) .. ")")
            if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.BasicEggShop, "Basic Egg Shop") then
              task.wait(0.25)
              local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", basicPkg)
              if okBuy and buyRes then
                task.wait(0.25)
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                logMsg("AutoProg", "Bought Basic Egg (" .. Atlas.Utils.FormatNumber(eggCost) .. ")")
                return "restart", slotInfo
              end
            elseif ctx and ctx.cancelled then
              return "restart", slotInfo
            end
            session.slotNextWake = os.clock() + 15
            return nil, slotInfo
          end
        end
      end
      return nil, slotInfo
    end

    -- Slots 26..50 via Mountaintop Hive Slot
    local slotCfg = Atlas.Data.ShopItems.ProgressionConfig and Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage
    if type(slotCfg) == "table" and slotCfg.Category and slotCfg.Type then
      local slotPkg = { Category = slotCfg.Category, Type = slotCfg.Type, Amount = slotCfg.Amount or 1 }
      local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, slotPkg, stats)
      local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
      local slotCost = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or nil
      if slotCost then
        slotInfo.text = "Next hive slot: " .. Atlas.Utils.FormatNumber(slotCost) .. " Honey (" .. tel.beeCount .. "/" .. st.stageBeeCap .. ")"
      else
        slotInfo.text = "Next hive slot: Slot " .. (tel.beeCount + 1)
      end
      local shopName = slotCfg.Shop or "Mountaintop"
      local econSlot = computeEconomyPlan(tel, st, stats, cfg)
      local isZoneGateSlot = (tel.beeCount or 0) < 35
      local buyBlockedByGear = (st.nextGear and st.nextGear.matsReady and slotCost and (st.nextGear.honeyCost <= slotCost))
        or ((not isZoneGateSlot) and econSlot and (econSlot.gearReserve or 0) > 0 and slotCost and ((tel.honey or 0) - slotCost) < econSlot.gearReserve)
      if (not onlyUrgent or isZoneGateSlot) and not buyBlockedByGear and h.canAccessShop(shopName, stats) and Atlas.Modules:CanPurchase(slotPkg, stats) and os.clock() >= (session.slotNextWake or 0) then
        Atlas.UI.Console.status(nil, "AutoProg: Buying Hive Slot", tel.beeCount + 1)
        if h.travelToShop(ctx, shopName) then
          task.wait(0.25)
          local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", slotPkg)
          if okBuy and buyRes then
            task.wait(0.25)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            logMsg("AutoProg", "Bought Hive Slot " .. (tel.beeCount + 1))
            return "restart", slotInfo
          end
        elseif ctx and ctx.cancelled then
          return "restart", slotInfo
        end
        session.slotNextWake = os.clock() + 15
        return nil, slotInfo
      end
    end
    return nil, slotInfo
  end

  -- H9 + Audit 39 fix: split Treat purchases up to 1B packs and RoyalJelly in legit 1000/100/10/1 batches
  local function splitPow10(total, eggType)
    local rem = math.max(0, math.floor(tonumber(total) or 0))
    local out = {}
    local steps = (eggType == "Treat")
      and { 1000000000, 100000000, 10000000, 1000000, 100000, 10000, 1000, 100, 10, 1 }
      or { 1000, 100, 10, 1 }
    for _, step in ipairs(steps) do
      while rem >= step do
        table.insert(out, step)
        rem = rem - step
      end
    end
    return out
  end
  AutoProg.SplitPow10 = splitPow10

  local function purchaseEggPow10(ctx, eggType, totalAmount, shopPos, shopLabel, stats)
    local batches = splitPow10(totalAmount, eggType)
    if #batches == 0 then
      return true, 0
    end
    if not Atlas.Movement.WalkTo(ctx, shopPos, shopLabel) then
      return (ctx and ctx.cancelled) and "cancelled" or false, 0
    end
    local bought = 0
    for _, amt in ipairs(batches) do
      if ctx and ctx.cancelled then
        return "cancelled", bought
      end
      task.wait(0.15)
      local okCall, okBuy = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", { Category = "Eggs", Type = eggType, Amount = amt })
      if okCall and okBuy then
        bought = bought + amt
      else
        break
      end
    end
    if bought > 0 then
      task.wait(0.25)
      local okFr, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      if okFr and type(fresh) == "table" and fresh.Eggs and type(stats) == "table" then
        stats.Eggs = fresh.Eggs
      end
      return true, bought
    end
    return false, 0
  end

  local function tryLevelUpHive(ctx, tel, st, stats, cfg, questNeeds)
    if os.clock() < (session.levelUpNextWake or 0) then
      return nil
    end
    local qdSnap = Atlas.State and Atlas.State.QuestDirector
    local motherReqs = qdSnap and qdSnap.needs and qdSnap.needs.motherLevelReqs
    local motherNeed = qdSnap and qdSnap.needs and qdSnap.needs.needMotherLevel or nil
    if (type(motherReqs) ~= "table" or #motherReqs == 0) and motherNeed then
      motherReqs = { motherNeed }
    end
    local hasMotherLvl = type(motherReqs) == "table" and #motherReqs > 0
    local needViciousCrab = (cfg.farm_crab ~= false) and tel.beeCount >= 35 and tel.hasVicious and (tel.viciousLevel or 1) < 12 and (tel.viciousSlot ~= nil)
    if tel.minBeeLevel >= st.stageLevelFloor and not needViciousCrab and not hasMotherLvl then
      return nil
    end

    local ledger = computeEconomyPlan(tel, st, stats or {}, cfg or getCfg(), questNeeds)
    local availableT2 = ledger.availableT2

    local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
    local multTbl = type(stats) == "table" and stats.ModifierCaches and stats.ModifierCaches.Value and stats.ModifierCaches.Value.TreatBondMultiplier
    local mult = (type(multTbl) == "table" and tonumber(multTbl._)) or 1
    if mult <= 0 then mult = 1 end
    local haveTreats = (type(stats) == "table" and stats.Eggs and tonumber(stats.Eggs.Treat)) or 0

    local function walkToHiveIfNeeded(c)
      local spObj = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
      local hivePos = spObj and spObj.Value and spObj.Value.Position
      if not hivePos then return false end
      if isNearHive(14) then return true end
      if not Atlas.Movement.WalkTo(c, hivePos, "Hive") then return false end
      if Atlas.Movement and Atlas.Movement.SafeMove then pcall(Atlas.Movement.SafeMove, 0, 0) end
      task.wait(0.12)
      return true
    end

    -- Priority A: Fast-track Vicious Bee -> Lv 12 at 35+ bees so Coconut Crab dies with 0 misses (100% of availableT2, no % cap!)
    if needViciousCrab and type(lvlMap) == "table" and lvlMap[12] and tel.viciousSlot then
      local vs = tel.viciousSlot
      local baseBond = tonumber(lvlMap[vs.lvl]) or 0
      local curBond = math.max(baseBond, tonumber(vs.bond) or 0)
      local needBond = math.max(0, (tonumber(lvlMap[12]) or 0) - curBond)
      local needTreats = math.ceil(needBond / (10 * mult))
      local maxTreatsV = haveTreats + math.floor(availableT2 / 10000)
      local planTreats = math.min(needTreats, maxTreatsV)
      if planTreats > 0 then
        local buyT = math.max(0, planTreats - haveTreats)
        if buyT > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Buying", buyT .. "x Treats (Vicious Lv12 fast-track)")
          local pRes, bought = purchaseEggPow10(ctx, "Treat", buyT, Atlas.Data.Shops.TreatShop, "Treat Shop", stats)
          if pRes == "cancelled" then
            session.levelUpNextWake = 0
            return "restart"
          elseif not pRes then
            session.levelUpNextWake = os.clock() + 30
            return nil
          end
          haveTreats = (stats.Eggs and tonumber(stats.Eggs.Treat)) or (haveTreats + bought)
        end
        local feedRem = math.min(planTreats, haveTreats)
        if feedRem > 0 and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg and walkToHiveIfNeeded(ctx) then
          local fedAny = false
          while feedRem > 0 and not (ctx and ctx.cancelled) do
            local chunk = math.min(feedRem, 1000000)
            local sinceFeed = os.clock() - (session._lastDirectFeedAt or 0)
            if sinceFeed < 0.36 then
              task.wait(0.36 - sinceFeed)
            end
            if ctx and ctx.cancelled then break end
            local okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
              Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
              Atlas.Events.ConstructHiveCellFromEgg,
              vs.x, vs.y, "Treat", chunk, false
            )
            session._lastDirectFeedAt = os.clock()
            if not (okCall and okFeed) and not (ctx and ctx.cancelled) then
              task.wait(0.45)
              if ctx and ctx.cancelled then break end
              okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
                Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                Atlas.Events.ConstructHiveCellFromEgg,
                vs.x, vs.y, "Treat", chunk, false
              )
              session._lastDirectFeedAt = os.clock()
            end
            if okCall and okFeed then
              fedAny = true
              feedRem = feedRem - chunk
              haveTreats = tonumber(remT) or math.max(0, haveTreats - chunk)
              if stats.Eggs then stats.Eggs.Treat = haveTreats end
              if type(newHc) == "table" then stats.Honeycomb = newHc end
              if newDisc then stats.DiscoveredBees = newDisc end
              if stats.Totals and newUses then stats.Totals.EggUses = newUses end
            else
              break
            end
          end
          if fedAny then
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
            session.levelUpNextWake = os.clock() + 30
            logMsg("AutoProg", "Fed Treats to Vicious Bee toward Lv12")
            return "restart"
          elseif ctx and ctx.cancelled then
            session.levelUpNextWake = 0
            return "restart"
          end
        elseif ctx and ctx.cancelled then
          session.levelUpNextWake = 0
          return "restart"
        end
      end
    end

    -- Priority B: Exact targeted leveling for Mother Bear "Have Bees" Level quests (buy exact needed Treats & feed all targets in 1 visit!)
    if hasMotherLvl and type(lvlMap) == "table" and type(stats) == "table" and type(stats.Honeycomb) == "table" then
      local hiveCells = {}
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              local cl = tonumber(cell.Lvl) or 1
              local cb = math.max(tonumber(lvlMap[cl]) or 0, tonumber(cell.Bond) or 0)
              table.insert(hiveCells, { x = x, y = y, lvl = cl, bond = cb, planTreats = 0 })
            end
          end
        end
      end
      table.sort(hiveCells, function(a, b)
        if a.lvl ~= b.lvl then return a.lvl > b.lvl end
        return a.bond > b.bond
      end)

      local maxTreatsM = haveTreats + math.floor(availableT2 / 10000)
      local plannedMother = 0
      local highestReqLvl = 0
      for _, req in ipairs(motherReqs) do
        local reqLvl = math.min(tonumber(req.level) or 0, tonumber(cfg.target_level) or 12)
        local reqCnt = tonumber(req.count) or 1
        local goalBond = lvlMap[reqLvl]
        if reqLvl > 0 and goalBond then
          local haveAt = 0
          local below = {}
          for _, c in ipairs(hiveCells) do
            if c.lvl >= reqLvl then
              haveAt = haveAt + 1
            else
              table.insert(below, c)
            end
          end
          local miss = math.max(0, reqCnt - haveAt)
          for idx = 1, math.min(miss, #below) do
            local c = below[idx]
            local needBond = math.max(0, goalBond - c.bond)
            local deltaT = math.max(1, math.ceil(needBond / (10 * mult)))
            if plannedMother + deltaT <= maxTreatsM then
              plannedMother = plannedMother + deltaT
              c.planTreats = c.planTreats + deltaT
              c.lvl = reqLvl
              c.bond = goalBond
              if reqLvl > highestReqLvl then highestReqLvl = reqLvl end
            elseif plannedMother == 0 and maxTreatsM > 0 then
              -- Even if we can't finish the full level in one go, feed all currently affordable treats if >= 10 (avoid 1-treat ping-pong!)
              if maxTreatsM >= 10 or isNearHive(35) then
                plannedMother = maxTreatsM
                c.planTreats = maxTreatsM
                if reqLvl > highestReqLvl then highestReqLvl = reqLvl end
              end
              break
            else
              break
            end
          end
        end
      end

      if plannedMother > 0 then
        local buyM = math.max(0, plannedMother - haveTreats)
        if buyM > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Buying", buyM .. "x Treats (Mother Bear Lv" .. tostring(highestReqLvl) .. ")")
          local pRes, bought = purchaseEggPow10(ctx, "Treat", buyM, Atlas.Data.Shops.TreatShop, "Treat Shop", stats)
          if pRes == "cancelled" then
            session.levelUpNextWake = 0
            return "restart"
          elseif not pRes then
            session.levelUpNextWake = os.clock() + 30
            return nil
          end
          haveTreats = (stats.Eggs and tonumber(stats.Eggs.Treat)) or (haveTreats + bought)
        end
        if (tonumber(haveTreats) or 0) > 0 and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg and walkToHiveIfNeeded(ctx) then
          local fedBees = 0
          for _, c in ipairs(hiveCells) do
            local remForCell = math.min(c.planTreats or 0, tonumber(haveTreats) or 0)
            while remForCell > 0 and not (ctx and ctx.cancelled) do
              local chunk = math.min(remForCell, 1000000)
              local sinceFeed = os.clock() - (session._lastDirectFeedAt or 0)
              if sinceFeed < 0.36 then
                task.wait(0.36 - sinceFeed)
              end
              if ctx and ctx.cancelled then break end
              local okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
                Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                Atlas.Events.ConstructHiveCellFromEgg,
                c.x, c.y, "Treat", chunk, false
              )
              session._lastDirectFeedAt = os.clock()
              if not (okCall and okFeed) and not (ctx and ctx.cancelled) then
                task.wait(0.45)
                if ctx and ctx.cancelled then break end
                okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
                  Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                  Atlas.Events.ConstructHiveCellFromEgg,
                  c.x, c.y, "Treat", chunk, false
                )
                session._lastDirectFeedAt = os.clock()
              end
              if okCall and okFeed then
                fedBees = fedBees + 1
                remForCell = remForCell - chunk
                haveTreats = tonumber(remT) or math.max(0, (tonumber(haveTreats) or 0) - chunk)
                if stats.Eggs then stats.Eggs.Treat = haveTreats end
                if type(newHc) == "table" then stats.Honeycomb = newHc end
                if newDisc then stats.DiscoveredBees = newDisc end
                if stats.Totals and newUses then stats.Totals.EggUses = newUses end
              else
                break
              end
            end
          end
          if fedBees > 0 then
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
            session.levelUpNextWake = os.clock() + 30
            logMsg("AutoProg", "Fed Mother Bear level batch toward Lv" .. tostring(highestReqLvl))
            return "restart"
          end
        elseif ctx and ctx.cancelled then
          session.levelUpNextWake = 0
          return "restart"
        end
      end
    end

    -- Priority C: Full hive level-up up to stageLevelFloor using 100% of availableT2 (immediate buy -> feed in same visit!)
    if type(Atlas.Features.LevelUpHive) == "function" and tel.minBeeLevel < st.stageLevelFloor then
      Atlas.Config.hive.targetlvl = st.stageLevelFloor
      Atlas.Config.hive.buytreats = true
      local okCost, honeyCost = pcall(Atlas.Features.LevelUpHive, nil, true)
      if okCost and type(honeyCost) == "number" and honeyCost >= 0 and (honeyCost == 0 or availableT2 >= honeyCost) then
        local okRun, res, status = pcall(Atlas.Features.LevelUpHive, ctx)
        if okRun and (status == "cancelled" or (res == true and ctx and ctx.cancelled)) then
          session.levelUpNextWake = 0
          return "restart"
        elseif okRun and (status == "purchased" or (status == nil and honeyCost > 0 and res == true)) then
          -- Immediately feed the newly bought Treats in the SAME tick so we never bounce to a field first!
          logMsg("AutoProg", "Purchased treats for hive toward Lv" .. st.stageLevelFloor .. " — feeding immediately")
          local okFeed2, res2, status2 = pcall(Atlas.Features.LevelUpHive, ctx)
          if okFeed2 and (status2 == "cancelled" or (res2 == true and ctx and ctx.cancelled)) then
            session.levelUpNextWake = 0
            return "restart"
          end
          session.levelUpNextWake = os.clock() + 30
          return "restart"
        elseif okRun and (status == "fed" or status == "done" or (status == nil and honeyCost == 0 and res == nil)) then
          session.levelUpNextWake = os.clock() + 30
          logMsg("AutoProg", "Leveled hive toward Lv" .. st.stageLevelFloor)
          return "restart"
        end
        local trackerWake = (Atlas.State and Atlas.State.Trackers and tonumber(Atlas.State.Trackers.lvlupnextwake)) or 0
        session.levelUpNextWake = math.max(os.clock() + 30, trackerWake)
        return nil
      end
    end

    -- Priority D: Batched incremental hive leveling toward stageLevelFloor using 100% of availableT2 (zero % cap!)
    if tel.minBeeLevel < st.stageLevelFloor and type(lvlMap) == "table" and lvlMap[st.stageLevelFloor] and type(stats) == "table" and type(stats.Honeycomb) == "table" then
      local candidates = {}
      local targetFloor = st.stageLevelFloor
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              local cLvl = tonumber(cell.Lvl) or 1
              if cLvl < targetFloor then
                local startBond = math.max(tonumber(lvlMap[cLvl]) or 0, tonumber(cell.Bond) or 0)
                table.insert(candidates, { x = x, y = y, startLvl = cLvl, lvl = cLvl, startBond = startBond, treats = 0 })
              end
            end
          end
        end
      end
      table.sort(candidates, function(a, b)
        if a.startLvl ~= b.startLvl then return a.startLvl < b.startLvl end
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
      end)

      local maxTreats = haveTreats + math.floor(availableT2 / 10000)
      local plannedTotal = 0

      if #candidates > 0 and maxTreats > 0 then
        local maxSteps = math.max(1, #candidates * 25)
        for _ = 1, maxSteps do
          local bestCand = nil
          for _, c in ipairs(candidates) do
            if c.lvl < targetFloor then
              local nb = tonumber(lvlMap[c.lvl + 1])
              if nb and nb > c.startBond then
                if not bestCand or c.lvl < bestCand.lvl then
                  bestCand = c
                end
              end
            end
          end
          if not bestCand then break end
          local nextBond = tonumber(lvlMap[bestCand.lvl + 1])
          local newCellTreats = math.max(1, math.ceil(math.max(0, nextBond - bestCand.startBond) / (10 * mult)))
          local delta = newCellTreats - bestCand.treats
          if delta <= 0 then
            delta = 1
            newCellTreats = bestCand.treats + 1
          end
          if plannedTotal + delta > maxTreats then
            break
          end
          plannedTotal = plannedTotal + delta
          bestCand.treats = newCellTreats
          bestCand.lvl = bestCand.lvl + 1
        end
      end

      if plannedTotal > 0 then
        local buyTreats = math.max(0, plannedTotal - haveTreats)
        if buyTreats > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Buying", buyTreats .. "x Treats (incremental)")
          local pRes, bought = purchaseEggPow10(ctx, "Treat", buyTreats, Atlas.Data.Shops.TreatShop, "Treat Shop", stats)
          if pRes == "cancelled" then
            session.levelUpNextWake = 0
            return "restart"
          elseif not pRes then
            session.levelUpNextWake = os.clock() + 30
            return nil
          end
          haveTreats = (stats.Eggs and tonumber(stats.Eggs.Treat)) or (haveTreats + bought)
        end

        if (tonumber(haveTreats) or 0) > 0 and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg and walkToHiveIfNeeded(ctx) then
          local fedBees = 0
          for _, c in ipairs(candidates) do
            if c.treats > 0 then
              if ctx and ctx.cancelled then
                session.levelUpNextWake = 0
                return "restart"
              end
              local remForCell = math.min(c.treats, tonumber(haveTreats) or 0)
              while remForCell > 0 and not (ctx and ctx.cancelled) do
                local chunk = math.min(remForCell, 1000000)
                local sinceFeed = os.clock() - (session._lastDirectFeedAt or 0)
                if sinceFeed < 0.36 then
                  task.wait(0.36 - sinceFeed)
                end
                if ctx and ctx.cancelled then break end
                local okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
                  Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                  Atlas.Events.ConstructHiveCellFromEgg,
                  c.x, c.y, "Treat", chunk, false
                )
                session._lastDirectFeedAt = os.clock()
                if not (okCall and okFeed) and not (ctx and ctx.cancelled) then
                  task.wait(0.45)
                  if ctx and ctx.cancelled then break end
                  okCall, remT, okFeed, newHc, newDisc, newUses = pcall(
                    Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                    Atlas.Events.ConstructHiveCellFromEgg,
                    c.x, c.y, "Treat", chunk, false
                  )
                  session._lastDirectFeedAt = os.clock()
                end
                if okCall and okFeed then
                  fedBees = fedBees + 1
                  remForCell = remForCell - chunk
                  haveTreats = tonumber(remT) or math.max(0, (tonumber(haveTreats) or 0) - chunk)
                  if stats.Eggs then stats.Eggs.Treat = haveTreats end
                  if type(newHc) == "table" then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if stats.Totals and newUses then stats.Totals.EggUses = newUses end
                else
                  break
                end
              end
            end
          end
          if fedBees > 0 then
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
            session.levelUpNextWake = os.clock() + 30
            logMsg("AutoProg", "Leveled " .. fedBees .. " bee(s) incrementally toward Lv" .. targetFloor)
            return "restart"
          end
        elseif ctx and ctx.cancelled then
          session.levelUpNextWake = 0
          return "restart"
        end
      end
    end
    session.levelUpNextWake = os.clock() + 30
    return nil
  end

  local function tryRollAmuletSafe(ctx, tel, st, stats, cfg, onlyUrgent)
    if not cfg.auto_amulets then
      return nil
    end
    local prof = P()
    local tierRank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
    local function getRewardsPopUpLive()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      return sg and sg:FindFirstChild("RewardsPopUp") or nil
    end
    local rewardsPopUp = getRewardsPopUpLive()

    local function stripRichAndTrim(s)
      if type(s) ~= "string" then return "" end
      return string.match(string.gsub(s, "<[^>]+>", ""), "^%s*(.-)%s*$") or ""
    end

    local function resolvePopup(filterCfg, titleMatch, amuletTypeName, forceAccept, fallbackPassive, freshRewardData, moonCurrentCap)
      local okRpP, rpHasPar = false, false
      if rewardsPopUp then
        okRpP, rpHasPar = pcall(function() return rewardsPopUp.Parent ~= nil end)
      end
      if not (okRpP and rpHasPar) then
        rewardsPopUp = getRewardsPopUpLive()
      end
      local visOk, isVis = false, false
      if rewardsPopUp then
        visOk, isVis = pcall(function()
          return rewardsPopUp.Visible == true
        end)
      end
      local popupMatches = false
      local amuletFrame = nil
      if visOk and isVis then
        amuletFrame = rewardsPopUp:FindFirstChild("AmuletFrame")
        local titleObj = (amuletFrame and amuletFrame:FindFirstChild("Title")) or rewardsPopUp:FindFirstChild("Title", true)
        if titleObj and type(titleObj.Text) == "string" and string.find(string.lower(titleObj.Text), string.lower(titleMatch), 1, true) then
          popupMatches = true
        end
      end
      local payloadMatches = (type(freshRewardData) == "table" and type(freshRewardData[1]) == "table"
        and type(freshRewardData[1].Type) == "string" and string.find(string.lower(freshRewardData[1].Type), string.lower(titleMatch), 1, true) ~= nil)
      if not popupMatches and not payloadMatches then
        return nil
      end

      local want = false
      if forceAccept then
        want = true
      else
        local okS, res = false, nil
        local missingDef = not (Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amuletTypeName])
        if not missingDef and filterCfg and Atlas.Features.AmuletUtils and Atlas.Features.AmuletUtils.ShouldReplace then
          okS, res = pcall(Atlas.Features.AmuletUtils.ShouldReplace, filterCfg, amuletTypeName, freshRewardData)
          want = (okS and res == true)
        end
        local infoNew = (amuletFrame and amuletFrame:FindFirstChild("InfoNew")) or (rewardsPopUp and rewardsPopUp:FindFirstChild("InfoNew", true))
        local txt = infoNew and stripRichAndTrim(infoNew.Text) or ""
        if #txt == 0 and type(freshRewardData) == "table" and type(freshRewardData[1]) == "table"
          and Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
          local okD, d = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, freshRewardData[1])
          if okD and type(d) == "string" then
            txt = stripRichAndTrim(d)
          end
        end
        if #txt == 0 and type(freshRewardData) == "table" and type(freshRewardData[1]) == "table" and type(freshRewardData[1].Mods) == "table"
          and Atlas.Modules and Atlas.Modules.StatModifiers and type(Atlas.Modules.StatModifiers.Description) == "function" then
          local parts = {}
          for _, m in ipairs(freshRewardData[1].Mods) do
            local okM, md = pcall(Atlas.ClientStatCache, Atlas.Modules.StatModifiers.Description, m)
            if okM and type(md) == "string" and #md > 0 then
              table.insert(parts, stripRichAndTrim(md))
            end
          end
          txt = table.concat(parts, "\n")
        end
        if titleMatch == "Moon Amulet" and type(moonCurrentCap) == "number" then
          local clean = string.gsub(txt, ",", "")
          local capNum = tonumber(string.match(clean, "%+(%d+)%s+Capacity"))
          local rawGood = false
          if type(freshRewardData) == "table" and type(freshRewardData[1]) == "table" and type(freshRewardData[1].Mods) == "table" then
            for _, m in pairs(freshRewardData[1].Mods) do
              if type(m) == "table" and (m.Type == "Capacity" or (type(m.Desc) == "string" and string.find(m.Desc, "Capacity", 1, true))) then
                local v = tonumber(m.Value) or tonumber(m.Amount)
                if v and (not capNum or v > capNum) then capNum = v end
              end
              local md = type(m) == "table" and (m.Desc or m.Type or m[1]) or m
              if prof.IsGoodMoonDesc and prof.IsGoodMoonDesc(tostring(md or "")) == true then
                rawGood = true
              end
            end
          end
          if moonCurrentCap < 250000 then
            if capNum and capNum > moonCurrentCap then
              want = true
            end
          else
            -- C3 fix: at 250k+ cap, strictly require >= 250k Capacity AND an OR-match on good stat (never overwrite good rolls with garbage!)
            want = (capNum ~= nil and capNum >= 250000) and (rawGood or (prof.IsGoodMoonDesc and prof.IsGoodMoonDesc(txt) == true))
          end
        end
        if not want and (not filterCfg or not okS or res == "disable" or missingDef) and fallbackPassive and #txt > 0 then
          want = (string.find(txt, "+Passive: " .. fallbackPassive, 1, true) ~= nil)
            or (string.find(txt, fallbackPassive, 1, true) ~= nil)
        end
      end

      local resolvedOk = false
      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        resolvedOk = Atlas.Features.AmuletUtils.ResolvePopupChoice(want, freshRewardData, rewardsPopUp) == true
      elseif popupMatches then
        local btnName = want and "YesButton" or "NoButton"
        local btn = rewardsPopUp:FindFirstChild(btnName) or rewardsPopUp:FindFirstChild(btnName, true)
        if btn then
          if Atlas.Runtime and Atlas.Runtime.clickButton then
            resolvedOk = Atlas.Runtime.clickButton(btn, rewardsPopUp, 0.25) == true
          elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
            Atlas.Runtime.fireSignal(btn.MouseButton1Click)
            task.wait(0.25)
            resolvedOk = not (rewardsPopUp.Visible == true)
          end
        end
      end
      if not resolvedOk then
        return nil
      end
      return want and "accepted" or "rejected"
    end

    local function sweepStuckAmuletPopup()
      local okSwP, swHasPar = false, false
      if rewardsPopUp then
        okSwP, swHasPar = pcall(function() return rewardsPopUp.Parent ~= nil end)
      end
      if not (okSwP and swHasPar) then
        rewardsPopUp = getRewardsPopUpLive()
      end
      local titleTxt = nil
      local rewardData = nil
      local isVis = false
      local fromIncomingKey = nil
      if rewardsPopUp then
        local visOk, vNow = pcall(function() return rewardsPopUp.Visible == true end)
        isVis = (visOk and vNow == true)
        if isVis then
          local amuletFrame = rewardsPopUp:FindFirstChild("AmuletFrame")
          local titleObj = (amuletFrame and amuletFrame:FindFirstChild("Title")) or rewardsPopUp:FindFirstChild("Title", true)
          if titleObj and type(titleObj.Text) == "string" and #titleObj.Text > 0 then
            titleTxt = stripRichAndTrim(titleObj.Text)
          end
        end
      end
      if not titleTxt and type(stats.IncomingAmulets) == "table" then
        session._sweptIncomingKeys = session._sweptIncomingKeys or {}
        for kInc, incAm in pairs(stats.IncomingAmulets) do
          if type(incAm) == "table" and type(incAm.Type) == "string" and #incAm.Type > 0 then
            local incKey = tostring(kInc) .. "|" .. tostring(incAm.Type) .. "|" .. tostring(incAm.Desc or "")
            if not session._sweptIncomingKeys[incKey] then
              titleTxt = incAm.Type
              rewardData = { incAm }
              fromIncomingKey = incKey
              break
            end
          end
        end
      end
      if type(titleTxt) ~= "string" or titleTxt == "" then
        return false
      end

      if not rewardData then
        local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
        rewardData = (type(lastOff) == "table" and lastOff._consumed ~= true and (os.clock() - (lastOff.time or 0)) < 15
          and type(lastOff.type) == "string" and string.find(string.lower(titleTxt), string.lower(lastOff.type), 1, true)) and lastOff.data or nil
      end

      local lowTitle = string.lower(titleTxt)
      local ams = type(stats.Amulets) == "table" and stats.Amulets or {}
      if string.find(lowTitle, "ant amulet", 1, true)
        or string.find(lowTitle, "king beetle amulet", 1, true)
        or string.find(lowTitle, "shell amulet", 1, true)
        or string.find(lowTitle, "stick bug amulet", 1, true)
        or string.find(lowTitle, "cog amulet", 1, true) then
        local want = false
        local function isTierUpgrade(curEntry, pat)
          if curEntry == nil then return true end
          local newTier = string.match(titleTxt, pat) or string.match(titleTxt, "^(%w+)")
          local oldType = type(curEntry) == "table" and (curEntry.Type or curEntry.Tier) or nil
          local oldTier = type(oldType) == "string" and (string.match(oldType, "^(%w+)") or oldType) or nil
          return (tierRank[newTier] or 0) > (tierRank[oldTier] or 0)
        end
        if string.find(lowTitle, "ant amulet", 1, true) then
          want = isTierUpgrade(ams.Ant, "^(%w+)%s+Ant Amulet")
        elseif string.find(lowTitle, "king beetle amulet", 1, true) then
          want = (ams.KingBeetle == nil)
        elseif string.find(lowTitle, "shell amulet", 1, true) then
          want = isTierUpgrade(ams.Shell, "^(%w+)%s+Shell Amulet")
        elseif string.find(lowTitle, "stick bug amulet", 1, true) then
          want = isTierUpgrade(ams.StickBug, "^(%w+)%s+Stick Bug Amulet")
        elseif string.find(lowTitle, "cog amulet", 1, true) then
          want = isTierUpgrade(ams.Cog, "^(%w+)%s+Cog Amulet")
        end
        if fromIncomingKey and not want then
          session._sweptIncomingKeys[fromIncomingKey] = true
        end
        if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
          local closed = Atlas.Features.AmuletUtils.ResolvePopupChoice(want, rewardData, rewardsPopUp)
          if fromIncomingKey and closed then
            session._sweptIncomingKeys[fromIncomingKey] = true
          end
          return closed == true or (not rewardsPopUp or not rewardsPopUp.Visible)
        end
      elseif string.find(lowTitle, "moon amulet", 1, true) then
        local isFirstMoon = (tel.moonCapacity == 0) or (ams.Moon == nil)
        local filter = prof.BuildAmuletFilter("Moon", tel.color, "Moon", tel.moonCapacity)
        local outcome = resolvePopup(filter, "Moon Amulet", "Moon Amulet", isFirstMoon, nil, rewardData, tel.moonCapacity)
        if fromIncomingKey then
          session._sweptIncomingKeys[fromIncomingKey] = true
        end
        return outcome ~= nil and (not rewardsPopUp or not rewardsPopUp.Visible)
      elseif string.find(lowTitle, "star amulet", 1, true) then
        local offeredTier = string.match(titleTxt, "^(%w+)%s+Star Amulet")
        local fullName = (offeredTier or "Bronze") .. " Star Amulet"
        local isUpgrade = (tel.currentStarAmuletTier == nil)
          or (offeredTier ~= nil and offeredTier ~= "Supreme" and (tierRank[offeredTier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0))
        local fallbackPassive = (offeredTier == "Supreme") and ((tel.color == "Red") and "Scorching Star" or "Pop Star") or nil
        local filter = prof.BuildAmuletFilter("Star", tel.color, offeredTier or "Bronze", tel.moonCapacity)
        local outcome = resolvePopup(filter, "Star Amulet", fullName, isUpgrade, fallbackPassive, rewardData, tel.moonCapacity)
        if fromIncomingKey then
          session._sweptIncomingKeys[fromIncomingKey] = true
        end
        return outcome ~= nil and (not rewardsPopUp or not rewardsPopUp.Visible)
      end
      return false
    end

    if sweepStuckAmuletPopup() then
      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      logMsg("AutoProg", "Resolved pending amulet popup")
      return "restart"
    end

    if tel.beeCount < 15 then
      return nil
    end

    local function findVisibleActivateButton(allowPatterns)
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      if not sg then return nil, nil end
      local candidates = {}
      local direct = sg:FindFirstChild("ActivateButton")
      if direct then table.insert(candidates, direct) end
      local box = sg:FindFirstChild("ActivateButtonBox")
      if box then
        local inner = box:FindFirstChild("ActivateButton")
        if inner then table.insert(candidates, inner) end
      end
      for _, btn in ipairs(candidates) do
        local isVis = (btn.Visible == true)
        if isVis and btn.Parent and btn.Parent ~= sg and btn.Parent.Visible == false then
          isVis = false
        end
        if isVis then
          local txt = ""
          pcall(function()
            local tb = btn:FindFirstChild("TextBox") or btn:FindFirstChildOfClass("TextLabel")
            if tb and type(tb.Text) == "string" and #tb.Text > 0 then
              txt = tb.Text
            elseif type(btn.Text) == "string" then
              txt = btn.Text
            end
          end)
          local low = string.lower(txt)
          if not string.find(low, "cancel", 1, true) and not string.find(low, "stop", 1, true) then
            for _, pat in ipairs(allowPatterns) do
              if string.find(low, pat, 1, true) then
                return btn, txt
              end
            end
          end
        end
      end
      return nil, nil
    end

    local function activateAmuletGenerator(c, toy, genName)
      local platTop = toy.Platform.Position + Vector3.new(0, 3, 0)
      if not Atlas.Movement.WalkTo(c, platTop, genName) then
        return false, nil
      end
      if Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
      task.wait(0.3)
      local hrp = Atlas.Player and Atlas.Player.HRP
      local dist = (hrp and hrp.Position) and (hrp.Position - toy.Platform.Position).Magnitude or 0
      if dist > 12 and dist < 40 and not c.cancelled then
        Atlas.Movement.WalkTo(c, platTop, genName)
        if Atlas.Movement and Atlas.Movement.SafeMove then
          pcall(Atlas.Movement.SafeMove, 0, 0)
        end
        task.wait(0.25)
        hrp = Atlas.Player and Atlas.Player.HRP
        dist = (hrp and hrp.Position) and (hrp.Position - toy.Platform.Position).Magnitude or 0
      end

      local preOfferTime = (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward and Atlas.State.Trackers.lastOfferedReward.time) or 0
      local function dismissDoublePassiveQuestionBox()
        local lpQ = Atlas.Player and Atlas.Player.LocalPlayer
        local pgQ = lpQ and lpQ:FindFirstChild("PlayerGui")
        local sgQ = pgQ and pgQ:FindFirstChild("ScreenGui")
        local qb = sgQ and sgQ:FindFirstChild("QuestionBox")
        if qb and qb.Visible then
          local lbl = qb:FindFirstChild("TextLabel", true) or qb:FindFirstChild("QuestionLabel", true) or qb:FindFirstChild("Prompt", true)
          local txt = (lbl and type(lbl.Text) == "string") and lbl.Text or ""
          if string.find(txt, "500 billion", 1, true) or string.find(txt, "2 passive", 1, true) then
            local noBtn = qb:FindFirstChild("NoButton", true)
            if noBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
              pcall(Atlas.Runtime.clickButton, noBtn, qb, 0.15)
            end
          end
        end
      end
      local function waitForOffer(maxSec)
        local t0 = os.clock()
        while not c.cancelled and (os.clock() - t0) < maxSec do
          dismissDoublePassiveQuestionBox()
          local offNow = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
          local hasFreshPayload = (type(offNow) == "table" and (offNow.time or 0) > preOfferTime)
          if hasFreshPayload then
            return true
          end
          if rewardsPopUp and rewardsPopUp.Visible then
            -- Give ServerOfferReward listener up to 0.15s to populate lastOfferedReward if Visible flipped first
            local tGrace = os.clock()
            while not c.cancelled and (os.clock() - tGrace) < 0.15 do
              local offG = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
              if type(offG) == "table" and (offG.time or 0) > preOfferTime then
                break
              end
              Atlas.Services.RunService.Heartbeat:Wait()
            end
            return true
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        local offNow = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
        return (rewardsPopUp and rewardsPopUp.Visible) or (type(offNow) == "table" and (offNow.time or 0) > preOfferTime)
      end

      -- Only suppress client RewardsPopUp animation when BOTH accept and reject remotes exist;
      -- in live BSS where ClientRejectAmulet is absent, letting RewardsPopUp open ensures NoButton/YesButton fallback always works.
      local function isValidRemoteEv(ev)
        if ev == nil or type(ev.FireServer) ~= "function" then
          return false
        end
        if type(ev.IsA) == "function" then
          local okIs, isRe = pcall(ev.IsA, ev, "RemoteEvent")
          if okIs and isRe ~= true then
            return false
          end
        end
        return true
      end
      local function findEventStrict(evName)
        if not Atlas.Events then return nil end
        if type(Atlas.Events.FindFirstChild) == "function" then
          local okF, found = pcall(Atlas.Events.FindFirstChild, Atlas.Events, evName)
          if okF and isValidRemoteEv(found) then
            return found
          end
          if type(Atlas.Events) == "table" then
            local directTbl = rawget(Atlas.Events, evName)
            if isValidRemoteEv(directTbl) then return directTbl end
            local propsTbl = rawget(Atlas.Events, "_props")
            local propEv = type(propsTbl) == "table" and propsTbl[evName] or nil
            if isValidRemoteEv(propEv) then return propEv end
          end
          return nil
        end
        local okD, direct = pcall(function() return Atlas.Events[evName] end)
        return (okD and isValidRemoteEv(direct)) and direct or nil
      end
      local hasHeadlessRemotes = (findEventStrict("ClientAcceptAmulet") ~= nil) and (findEventStrict("ClientRejectAmulet") ~= nil)
      if Atlas.State then
        Atlas.State._headlessAmuletUntil = hasHeadlessRemotes and (os.clock() + 6) or nil
      end

      -- 1. Primary: official BSS Activatables.Toys.ButtonEffect (async on mobile without hookfunction so QuestionBox never hangs 15s!)
      local hasHook = (Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction()) == true
      if hasHook or genName ~= "Supreme Star Amulet Generator" then
        pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
      else
        task.spawn(pcall, Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
      end
      local offered = waitForOffer(hasHook and 2.2 or 2.8)

      -- 2. Fallback A: ReplicatedStorage.Events.ToyEvent remote (100% headless, zero UI)
      if not offered and not c.cancelled then
        local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
        if toyEv and type(toyEv.FireServer) == "function" then
          logMsg("AutoProg", genName .. " fallback: firing ToyEvent(" .. tostring(toy.Name) .. ")")
          pcall(toyEv.FireServer, toyEv, toy.Name)
          offered = waitForOffer(1.8)
        end
      end

      -- 3. Fallback B: live visible ActivateButton click (PC + Mobile)
      if not offered and not c.cancelled then
        local actBtn, actTxt = findVisibleActivateButton({ "amulet", "generate", "moon", "star" })
        if actBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
          logMsg("AutoProg", genName .. " fallback: clicking ActivateButton (" .. tostring(actTxt) .. ")")
          pcall(Atlas.Runtime.clickButton, actBtn, nil, 0.25)
          offered = waitForOffer(1.2)
        end
      end

      local offRes = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
      local freshReward = (type(offRes) == "table" and (offRes.time or 0) > preOfferTime) and offRes.data or nil
      local gotOffer = offered or (rewardsPopUp and rewardsPopUp.Visible) or (freshReward ~= nil)
      if not gotOffer then
        logMsg("AutoProg", string.format("%s activation did not open popup (dist=%.1f)", tostring(genName), dist))
      end
      return gotOffer, freshReward
    end

    -- 1. Star Amulet / SSA (Check discoveredGiftedCount OR authoritative live ToyButtonText!)
    if os.clock() >= (session.starNextWake or 0) then
      local toysFolder = workspace and workspace:FindFirstChild("Toys")
      local targetTier = nil
      for i = #prof.StarAmuletTiers, 1, -1 do
        local info = prof.StarAmuletTiers[i]
        if tel.honey >= info.cost then
          local unlocked = (tel.discoveredGiftedCount >= info.gifted)
          if not unlocked and toysFolder then
            local genObj = toysFolder:FindFirstChild(info.tier .. " Star Amulet Generator")
            if genObj and genObj:FindFirstChild("Platform") then
              local okBtn, bTxt, bCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, genObj)
              if okBtn and type(bTxt) == "string" and #bTxt > 0 and bCol ~= "Red" then
                unlocked = true
                tel.discoveredGiftedCount = math.max(tel.discoveredGiftedCount, info.gifted)
              end
            end
          end
          if unlocked then
            if info.tier == "Supreme" and not tel.hasTargetSsaPassive then
              targetTier = info
              break
            elseif tel.currentStarAmuletTier ~= info.tier and not tel.hasTargetSsaPassive then
              -- Avoid downgrading from higher tier
              if (tierRank[info.tier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0) then
                targetTier = info
                break
              end
            end
          end
        end
      end

      local econ = computeEconomyPlan(tel, st, stats, cfg)
      local isUrgentStar = targetTier and ((tel.currentStarAmuletTier == nil) or (targetTier.tier == "Supreme" and not tel.hasTargetSsaPassive))
      local canSpendStar = targetTier and (not onlyUrgent or isUrgentStar)
        and ((targetTier.tier == "Supreme" and st.stage >= 6) or (econ.availableT2 >= targetTier.cost))
      if canSpendStar then
        local amuletTypeName = targetTier.tier .. " Star Amulet"
        local genName = amuletTypeName .. " Generator"
        local toy = toysFolder and toysFolder:FindFirstChild(genName)
        if toy and toy:FindFirstChild("Platform") then
          local okBtn, btnText, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
          if okBtn and btnText and btnCol ~= "Red" then
            local filter = prof.BuildAmuletFilter("Star", tel.color, targetTier.tier, tel.moonCapacity)
            if filter then
              local isStrictTierUpgrade = (tel.currentStarAmuletTier == nil)
                or ((targetTier.tier ~= "Supreme") and ((tierRank[targetTier.tier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0)))
              local fallbackPassive = (targetTier.tier == "Supreme") and ((tel.color == "Red") and "Scorching Star" or "Pop Star") or nil
              local _canRedCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon", stats, true))
              local needTween = (Atlas.Config.vars.movement ~= "Tween" and not _canRedCannon)
              if needTween and cfg.movement_mode == "Walk" then
                session.starNextWake = os.clock() + 120
              else
                Atlas.UI.Console.status(nil, "AutoProg: Rolling", amuletTypeName)
                local rolledOk = false
                local rollsCount = 0
                local popupStuck = false
                local maxVisitRolls = (targetTier.tier == "Supreme" and not tel.hasTargetSsaPassive and st.stage >= 6) and 5 or 1
                AutoProg.WithTempTween(ctx, needTween, function(c)
                  if Atlas.State then Atlas.State._autoProgRollingAmulet = true end
                  for rVisit = 1, maxVisitRolls do
                    if c and c.cancelled then break end
                    if rVisit > 1 then
                      local okFr, frSt = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
                      local curH = (okFr and type(frSt) == "table" and frSt.CoreStats and tonumber(frSt.CoreStats.Honey)) or 0
                      if curH < (targetTier.cost or 10000000000) then break end
                      local frTel = (okFr and type(frSt) == "table") and AutoProg.CollectTelemetry(frSt) or nil
                      if frTel and frTel.hasTargetSsaPassive then break end
                      task.wait(0.25)
                    end
                    local gotOffer, freshReward = activateAmuletGenerator(c, toy, genName)
                    if gotOffer then
                      local outcome = resolvePopup(filter, "Star Amulet", amuletTypeName, isStrictTierUpgrade, fallbackPassive, freshReward, tel.moonCapacity)
                      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                      if outcome ~= nil then
                        rolledOk = true
                        rollsCount = rollsCount + 1
                        if outcome == true and targetTier.tier == "Supreme" then
                          -- Keep hit target passive or upgraded SSA -> verify on next iteration / exit if passive acquired
                          local okFr2, frSt2 = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
                          local frTel2 = (okFr2 and type(frSt2) == "table") and AutoProg.CollectTelemetry(frSt2) or nil
                          if frTel2 and frTel2.hasTargetSsaPassive then break end
                        end
                      else
                        popupStuck = true
                        logMsg("AutoProg", amuletTypeName .. " popup remained open; will retry sweep")
                        break
                      end
                    else
                      break
                    end
                  end
                  if Atlas.State then
                    Atlas.State._autoProgRollingAmulet = nil
                    Atlas.State._headlessAmuletUntil = nil
                  end
                end)
                session.starNextWake = os.clock() + (rolledOk and 30 or (popupStuck and 15 or ((ctx and ctx.cancelled) and 1 or 60)))
                if rolledOk then
                  logMsg("AutoProg", "Rolled " .. amuletTypeName .. (rollsCount > 1 and (" x" .. rollsCount) or ""))
                  return "restart"
                elseif ctx and ctx.cancelled then
                  return "restart"
                end
              end
            end
          else
            session.starNextWake = os.clock() + 120
          end
        end
      end
    end

    -- 2. Moon Amulet (ramping to 250k Capacity + good stat via Hybrid Temp Tween; stop once maxed)
    if (not onlyUrgent) and os.clock() >= (session.moonNextWake or 0) and tel.beeCount >= 15 and not tel.moonMaxed then
      local moonCharms = (stats.Eggs and tonumber(stats.Eggs.MoonCharm)) or 0
      -- M9 fix: 100 Moon Charms is the exact roll cost even at 250k cap
      local reqCharms = 100
      if moonCharms >= reqCharms and (cfg.movement_mode ~= "Walk") then
        local toysFolder = workspace and workspace:FindFirstChild("Toys")
        local toy = toysFolder and toysFolder:FindFirstChild("Moon Amulet Generator")
        if toy and toy:FindFirstChild("Platform") then
          local okBtn, btnText, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
          if okBtn and btnText and btnCol ~= "Red" then
            local filter = prof.BuildAmuletFilter("Moon", tel.color, "Moon", tel.moonCapacity)
            if filter then
              local isFirstMoon = (tel.moonCapacity == 0) or (type(stats.Amulets) ~= "table" or stats.Amulets.Moon == nil)
              Atlas.UI.Console.status(nil, "AutoProg: Rolling Moon Amulet")
              local rolledOk = false
              local popupStuck = false
              AutoProg.WithTempTween(ctx, true, function(c)
                if Atlas.State then Atlas.State._autoProgRollingAmulet = true end
                local gotOffer, freshReward = activateAmuletGenerator(c, toy, "Moon Amulet Generator")
                if gotOffer then
                  local outcome = resolvePopup(filter, "Moon Amulet", "Moon Amulet", isFirstMoon, nil, freshReward, tel.moonCapacity)
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  if outcome ~= nil then
                    rolledOk = true
                  else
                    popupStuck = true
                    logMsg("AutoProg", "Moon Amulet popup remained open; will retry sweep")
                  end
                end
                if Atlas.State then
                  Atlas.State._autoProgRollingAmulet = nil
                  Atlas.State._headlessAmuletUntil = nil
                end
              end)
              session.moonNextWake = os.clock() + (rolledOk and 180 or (popupStuck and 15 or ((ctx and ctx.cancelled) and 1 or 60)))
              if rolledOk then
                logMsg("AutoProg", "Rolled Moon Amulet")
                return "restart"
              elseif ctx and ctx.cancelled then
                return "restart"
              end
            end
          end
        end
      else
        session.moonNextWake = os.clock() + 180
      end
    end

    return nil
  end

  local function tryRollGiftedBasic(ctx, tel, st, stats, cfg, questNeeds)
    if cfg.roll_gifted_basic ~= true or tel.hiveGifted.Basic or st.stage < 5 or st.gearSprint then
      return nil
    end
    if os.clock() < (session.giftedBasicNextWake or 0) then
      return nil
    end
    local econ = computeEconomyPlan(tel, st, stats, cfg, questNeeds)
    local availT3 = econ.availableT3
    local ownedBasic = (stats.Eggs and tonumber(stats.Eggs.Basic)) or 0
    local ownedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
    local unitPkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
    local okCostU, rawCostU = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, unitPkg, stats)
    local cEntryU = (okCostU and type(rawCostU) == "table") and (rawCostU[1] or rawCostU) or nil
    local unitPrice = (type(cEntryU) == "table" and tonumber(cEntryU.Amount)) or 10000000
    if unitPrice <= 0 then unitPrice = 10000000 end
    local pairCost = unitPrice + 1000000
    if ownedBasic <= 0 and availT3 < (pairCost * 5) then
      return nil
    end

    local h = H()
    local prof = P()
    local targetX, targetY, targetBt = nil, nil, nil
    if #tel.basicUngiftedSlots > 0 then
      targetX = tel.basicUngiftedSlots[1].x
      targetY = tel.basicUngiftedSlots[1].y
      targetBt = "Basic"
    elseif st.stage >= 6 and type(stats.Honeycomb) == "table" then
      local bestScore = math.huge
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              local rar = h.getBeeRarity(cell.Type)
              if rar and rar ~= "Event" and rar ~= "Mythic" then
                local dup = (tel.hiveCounts[cell.Type] or 0) > 1
                local gifted = h.isCellGifted(cell)
                if not (gifted and not dup) then
                  local score = (gifted and 80 or 0) + (dup and 0 or 20)
                  if score < bestScore then
                    bestScore = score
                    targetX, targetY, targetBt = x, y, cell.Type
                  end
                end
              end
            end
          end
        end
      end
      -- Stage 7 fallback: allow a surplus non-Event bee (preferring non-Mythic) if all normal bees are unique Gifted
      if not (targetX and targetY) and st.stage >= 7 then
        local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
        local bestFb = math.huge
        for xKey, col in pairs(stats.Honeycomb) do
          local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
          if x and type(col) == "table" then
            for yKey, cell in pairs(col) do
              local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if y and type(cell) == "table" and type(cell.Type) == "string" and cell.Type ~= "Basic" then
                local rar = h.getBeeRarity(cell.Type)
                local req = neededCounts[cell.Type] or 0
                local have = tel.hiveCounts[cell.Type] or 0
                if rar and rar ~= "Event" and (req == 0 or have > req) then
                  local score = (rar == "Mythic" and 200 or 0) + (h.isCellGifted(cell) and 80 or 0)
                  if score < bestFb then
                    bestFb = score
                    targetX, targetY, targetBt = x, y, cell.Type
                  end
                end
              end
            end
          end
        end
      end
    end
    if not (targetX and targetY) then
      return nil
    end

    -- Dynamic Gifted Basic batch rolling: spend availableT3 on exact paired (BasicEgg + RJ) rolls in 1 Hive visit!
    local spendLeft = availT3

    if ownedBasic <= 0 then
      local maxAfford = math.floor(spendLeft / pairCost)
      local batchBasic = math.clamp(maxAfford, 1, 50)
      if spendLeft < unitPrice then
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
      Atlas.UI.Console.status(nil, "AutoProg: Buying", batchBasic .. "x Basic Egg (Gifted Basic batch)")
      if not Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.BasicEggShop, "Basic Egg Shop") then
        if ctx and ctx.cancelled then return "restart" end
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
      local boughtBasic = 0
      local pkgEv = Atlas.Events and Atlas.Events.ItemPackageEvent
      for _ = 1, batchBasic do
        if ctx and ctx.cancelled then break end
        if not pkgEv or not pkgEv.InvokeServer then break end
        local okLive, rawLive = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, unitPkg, stats)
        local cLive = (okLive and type(rawLive) == "table") and (rawLive[1] or rawLive) or nil
        local livePrice = (type(cLive) == "table" and tonumber(cLive.Amount)) or unitPrice
        if livePrice <= 0 then livePrice = unitPrice end
        if spendLeft < livePrice then break end
        task.wait(0.12)
        local okBuy, buyRes = pcall(pkgEv.InvokeServer, pkgEv, "Purchase", unitPkg)
        if okBuy and buyRes then
          boughtBasic = boughtBasic + 1
          spendLeft = math.max(0, spendLeft - livePrice)
        else
          break
        end
      end
      if boughtBasic > 0 then
        task.wait(0.25)
        local okFr, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        if okFr and type(fresh) == "table" and fresh.Eggs then stats.Eggs = fresh.Eggs end
        ownedBasic = (stats.Eggs and tonumber(stats.Eggs.Basic)) or boughtBasic
      end
      if ownedBasic <= 0 then
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
    end

    if ownedRJ < ownedBasic and tel.beeCount >= 15 then
      local wantRJ = math.min(50, ownedBasic - ownedRJ)
      local affordRJ = math.floor(spendLeft / 1000000)
      local batchRJ = math.min(wantRJ, affordRJ)
      if batchRJ >= 1 then
        Atlas.UI.Console.status(nil, "AutoProg: Buying", batchRJ .. "x Royal Jelly (Gifted Basic)")
        local pRes = purchaseEggPow10(ctx, "RoyalJelly", batchRJ, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop", stats)
        if pRes == "cancelled" then return "restart" end
        ownedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or ownedRJ
      end
    end

    h.disableAutoJellySettings(stats)
    local rollsDone = 0
    local curBt = targetBt
    local maxRolls = math.min(100, math.max(1, ownedBasic + ownedRJ))
    local hitGifted = false
    for rollStep = 1, maxRolls do
      if ctx and ctx.cancelled then
        return "restart"
      end
      local eggName = (curBt == "Basic") and "RoyalJelly" or "Basic"
      local haveCnt = (stats.Eggs and tonumber(stats.Eggs[eggName])) or 0
      if haveCnt <= 0 then
        break
      end
      local okRoll, rollReason = h.applyHiveEgg(ctx, stats, targetX, targetY, eggName, "Gifted Basic Roll (" .. eggName .. ")", { batch = true, skipWalkIfNear = (rollStep > 1) })
      if rollReason == "cancelled" then
        return "restart"
      elseif not okRoll then
        break
      end
      rollsDone = rollsDone + 1
      local col = type(stats.Honeycomb) == "table" and stats.Honeycomb["x" .. targetX]
      local cell = type(col) == "table" and col["y" .. targetY]
      if type(cell) == "table" and type(cell.Type) == "string" then
        curBt = cell.Type
        if curBt == "Basic" and h.isCellGifted(cell) then
          hitGifted = true
          break
        end
      else
        break
      end
    end
    if rollsDone > 0 then
      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
        pcall(Atlas.Features.DismissBeePopUp, 0.25)
      end
      session.giftedBasicNextWake = os.clock() + 30
      if hitGifted then
        logMsg("AutoProg", "Hit Gifted Basic Bee at x" .. targetX .. ",y" .. targetY .. " after " .. rollsDone .. " roll(s)!")
      else
        logMsg("AutoProg", "Completed " .. rollsDone .. " Gifted Basic roll(s) at x" .. targetX .. ",y" .. targetY)
      end
      return "restart"
    end
    session.giftedBasicNextWake = os.clock() + 30
    return nil
  end

  local function ensureRoyalJellyLocal(ctx, stats, allowPurchase, tel, st, availHoney, minNeeded, exactGoalBuy)
    local ownedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
    local minReq = math.max(1, tonumber(minNeeded) or 1)
    if ownedRJ >= minReq then
      return true
    end
    local avail = math.max(0, tonumber(availHoney) or 0)
    -- Stage 6 SSA reserve: when close to 40/40 Gifted (>= 38) and without SSA yet, protect 10B Honey for the SSA roll
    if st and st.stage == 6 and not (exactGoalBuy and exactGoalBuy > 0)
      and tel and (tonumber(tel.discoveredGiftedCount) or 0) >= 38 and not tel.hasTargetSsaPassive then
      avail = math.max(0, avail - 10000000000)
    end
    if not allowPurchase or avail < 1000000 then
      return ownedRJ > 0 and minReq == 1
    end
    local maxAfford = math.floor(avail / 1000000)
    if (ownedRJ + maxAfford) < minReq then
      return false
    end
    local wantBuy
    if exactGoalBuy and exactGoalBuy > 0 then
      wantBuy = math.min(exactGoalBuy, maxAfford)
    else
      local maxSingleBuy = (st and st.stage == 6) and 2000 or 10000
      wantBuy = math.clamp(maxAfford, 1, maxSingleBuy)
    end
    if wantBuy <= 0 then
      return ownedRJ >= minReq
    end
    -- H9 fix: purchase Royal Jelly strictly in power-of-10 batches
    Atlas.UI.Console.status(nil, "AutoProg: Buying", wantBuy .. "x Royal Jelly")
    local pRes = purchaseEggPow10(ctx, "RoyalJelly", wantBuy, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop", stats)
    if pRes == "cancelled" then
      return "cancelled"
    elseif pRes then
      return ((stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0) >= minReq
    end
    return false
  end

  local function tryHiveRoyalJelly(ctx, tel, st, stats, cfg, questNeeds)
    if os.clock() < (session.rjNextWake or 0) or tel.beeCount < 5 then
      return nil
    end
    local questRjRem = 0
    if type(questNeeds) == "table" and type(questNeeds.rj) == "table" then
      for _, qr in ipairs(questNeeds.rj) do
        questRjRem = math.max(questRjRem, tonumber(qr.amount) or 0)
      end
    end
    if st.stage == 6 and tel.discoveredGiftedCount >= 40 and questRjRem <= 0 then
      return nil
    end
    local h = H()
    local prof = P()
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local ownedRJ = tonumber(eggs.RoyalJelly) or 0
    local econ = computeEconomyPlan(tel, st, stats, cfg, questNeeds)
    local availT2 = econ.availableT2
    local availT3 = econ.availableT3

    -- Stage 6 accelerators (batched in ONE single Hive visit, no +1s/+10s ping-pong!)
    local maskPrefRJ, maskRankRJ = buildMaskRankMap(prof, tel.color)
    local needPetalSJ = getPetalMissingSJ(h, tel, stats, {}, maskPrefRJ, maskRankRJ)
    local missingPetalSJ = math.max(0, needPetalSJ - (tonumber(eggs.StarJelly) or (tel.starJellies or 0)))
    local petalRjReserve = (st.stage == 5 and missingPetalSJ > 0) and (missingPetalSJ * 100) or 0
    if st.stage == 6 and tel.discoveredGiftedCount < 40 and type(stats.Honeycomb) == "table" then
      -- 1) Batch ALL spare Star Jellies (strictly above exact Petal Belt+Wand reserve: 35/25/10/0) in 1 visit
      local curSJ = (stats.Eggs and tonumber(stats.Eggs.StarJelly)) or (tel.starJellies or 0)
      if curSJ > needPetalSJ and os.clock() >= (session.starJellyNextWake or 0) then
        h.disableAutoJellySettings(stats)
        local sjUsed = 0
        local maxSjBatch = math.min(25, curSJ - needPetalSJ)
        for sjStep = 1, maxSjBatch do
          if ctx and ctx.cancelled then
            return "restart"
          end
          local remSJ = (stats.Eggs and tonumber(stats.Eggs.StarJelly)) or 0
          if remSJ <= needPetalSJ then break end
          local curCounts = {}
          for _, col in pairs(stats.Honeycomb) do
            if type(col) == "table" then
              for _, cell in pairs(col) do
                if type(cell) == "table" and type(cell.Type) == "string" then
                  curCounts[cell.Type] = (curCounts[cell.Type] or 0) + 1
                end
              end
            end
          end
          local sjX, sjY, sjScore = nil, nil, math.huge
          for xKey, col in pairs(stats.Honeycomb) do
            local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
            if x and type(col) == "table" then
              for yKey, cell in pairs(col) do
                local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                if y and type(cell) == "table" and type(cell.Type) == "string" then
                  local rar = h.getBeeRarity(cell.Type)
                  if rar and rar ~= "Event" and rar ~= "Mythic" then
                    local dup = (curCounts[cell.Type] or 0) > 1
                    local gifted = h.isCellGifted(cell)
                    if not (gifted and not dup) then
                      local score = (gifted and 80 or 0) + (dup and 0 or 20)
                      if score < sjScore then
                        sjScore = score
                        sjX, sjY = x, y
                      end
                    end
                  end
                end
              end
            end
          end
          if not (sjX and sjY) and not (cfg.auto_star_egg and (tel.starEggs or 0) > 0) then
            local NON_ESSENTIAL_RARES = {
              Brave = true, Bomber = true, Rascal = true, Stubborn = true,
              Rad = true, Cool = true, Hasty = true, Looker = true, Bumble = true,
            }
            for xKey, col in pairs(stats.Honeycomb) do
              local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
              if x and type(col) == "table" then
                for yKey, cell in pairs(col) do
                  local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                  if y and type(cell) == "table" and type(cell.Type) == "string" then
                    local rar = h.getBeeRarity(cell.Type)
                    if rar == "Rare" and NON_ESSENTIAL_RARES[cell.Type] and (tel.discoveredGifted and tel.discoveredGifted[cell.Type]) then
                      sjX, sjY = x, y
                      break
                    end
                  end
                end
              end
              if sjX then break end
            end
          end
          if not (sjX and sjY) then break end
          local okSJ, sjReason = h.applyHiveEgg(ctx, stats, sjX, sjY, "StarJelly", "Star Jelly (Gifted 40)", { batch = true, skipWalkIfNear = (sjStep > 1) })
          if okSJ then
            sjUsed = sjUsed + 1
          elseif sjReason == "cancelled" then
            return "restart"
          else
            break
          end
        end
        if sjUsed > 0 then
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
            pcall(Atlas.Features.DismissBeePopUp, 0.25)
          end
          session.starJellyNextWake = os.clock() + 30
          logMsg("AutoProg", "Used " .. sjUsed .. "x Star Jelly for Gifted 40")
          return "restart"
        end
        session.starJellyNextWake = os.clock() + 30
      end

      -- 2) Batch ALL eligible Favorite Fruit feeds on ungifted Mythic/Legendary/Epic bees in 1 Hive visit
      if os.clock() >= (session.favFruitNextWake or 0) then
        local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
        local reqMats = (st.primaryGear and st.primaryGear.reqMatTypes) or {}
        local FRUIT_TO_MAT = {
          Blueberry = "BlueExtract",
          Strawberry = "RedExtract",
          SunflowerSeed = "Oil",
          Pineapple = "Enzymes",
        }
        if type(beeTypes) == "table" then
          local fruitFeeds = {}
          local usedFruit = {}
          local seenSpecies = {}
          for xKey, col in pairs(stats.Honeycomb) do
            local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
            if x and type(col) == "table" then
              for yKey, cell in pairs(col) do
                local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                if y and type(cell) == "table" and type(cell.Type) == "string" and not h.isCellGifted(cell) and not seenSpecies[cell.Type] then
                  local def = beeTypes[cell.Type]
                  local fav = type(def) == "table" and def.FavoriteTreat
                  if fav and FRUIT_TO_MAT[fav] and not (tel.discoveredGifted and tel.discoveredGifted[cell.Type]) and not tel.hiveGifted[cell.Type] then
                    local rar = def.Rarity
                    if rar == "Mythic" or rar == "Legendary" or rar == "Epic" then
                      local matKey = FRUIT_TO_MAT[fav]
                      local missMat = math.max(0, (tonumber(reqMats[matKey]) or 0) - (tonumber(eggs[matKey]) or 0))
                      local matNeed = missMat * 50 + (tonumber(reqMats[fav]) or 0)
                      local rsv = math.max(1000, matNeed)
                      local availF = math.max(0, (tonumber(eggs[fav]) or 0) - rsv - (usedFruit[fav] or 0))
                      if availF >= 500 then
                        local batch = math.min(availF, 500)
                        usedFruit[fav] = (usedFruit[fav] or 0) + batch
                        seenSpecies[cell.Type] = true
                        local prio = (rar == "Mythic" and 3) or (rar == "Legendary" and 2) or 1
                        table.insert(fruitFeeds, { x = x, y = y, fruit = fav, batch = batch, prio = prio })
                      end
                    end
                  end
                end
              end
            end
          end
          if #fruitFeeds > 0 then
            table.sort(fruitFeeds, function(a, b) return a.prio > b.prio end)
            local spObjF = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
            local hivePos = spObjF and spObjF.Value and spObjF.Value.Position
            local atHive = hivePos and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg and (isNearHive(14) or Atlas.Movement.WalkTo(ctx, hivePos, "Hive"))
            if atHive then
              if Atlas.Movement and Atlas.Movement.SafeMove then pcall(Atlas.Movement.SafeMove, 0, 0) end
              local fedTotal = 0
              for _, ff in ipairs(fruitFeeds) do
                if ctx and ctx.cancelled then return "restart" end
                local sinceFeed = os.clock() - (session._lastDirectFeedAt or 0)
                if sinceFeed < 0.36 then
                  task.wait(0.36 - sinceFeed)
                end
                if ctx and ctx.cancelled then return "restart" end
                Atlas.UI.Console.status(nil, "AutoProg: Feeding", ff.batch .. "x", ff.fruit, "(Gifted 40)")
                local okCall, remF, okF, newHc = pcall(
                  Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                  Atlas.Events.ConstructHiveCellFromEgg,
                  ff.x, ff.y, ff.fruit, ff.batch, false
                )
                session._lastDirectFeedAt = os.clock()
                if not (okCall and okF) and not (ctx and ctx.cancelled) then
                  task.wait(0.45)
                  if ctx and ctx.cancelled then return "restart" end
                  okCall, remF, okF, newHc = pcall(
                    Atlas.Events.ConstructHiveCellFromEgg.InvokeServer,
                    Atlas.Events.ConstructHiveCellFromEgg,
                    ff.x, ff.y, ff.fruit, ff.batch, false
                  )
                  session._lastDirectFeedAt = os.clock()
                end
                if okCall and okF then
                  fedTotal = fedTotal + 1
                  if stats.Eggs and remF ~= nil then stats.Eggs[ff.fruit] = remF end
                  if type(newHc) == "table" then stats.Honeycomb = newHc end
                end
              end
              session.favFruitNextWake = os.clock() + 30
              if fedTotal > 0 then
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                logMsg("AutoProg", "Fed " .. fedTotal .. " Favorite Fruit batch(es) for Gifted 40")
                return "restart"
              end
            elseif ctx and ctx.cancelled then
              return "restart"
            end
          end
        end
      end
    end

    -- Dynamic RJ buying policy (zero hardcoded 100M/50M/25B caps!):
    -- Stages 1-5: free RJ by default, OR exact buy for active RJ quest (e.g. Eight To Eight) from availableT2 if RJ Shop accessible
    -- Stage 6: buy from availableT3 while rollable normal Gifted < 28 (excludes Common Basic!), OR RollToMythic if < 40 Gifted & >= 1B surplus
    -- Stage 7: buy from availableT3 once stageBeeCap met and RJ Shop accessible (15+ bees)
    local rollableTotal = tel.totalRollableNormalBeeTypes or 28
    local rollableGifted = tel.discoveredRollableNormalGiftedCount or 0
    local allNormalGiftedDone = (rollableGifted >= rollableTotal)
    local stage6NeedMythics = (st.stage == 6) and allNormalGiftedDone and ((tel.discoveredGiftedCount or 0) < 40)
      and (not tel.hasTargetSsaPassive) and ((tel.undiscoveredGiftedMythics or 6) > 0)
    local allowBuyRJ = false
    local buyBudget = availT3
    local exactQuestBuy = nil
    if questRjRem > ownedRJ and availT2 >= (questRjRem - ownedRJ) * 1000000 and tel.beeCount >= 15 then
      allowBuyRJ = true
      buyBudget = availT2
      exactQuestBuy = questRjRem - ownedRJ
    elseif st.stage == 6 and tel.beeCount >= 15 then
      if not allNormalGiftedDone then
        allowBuyRJ = (availT3 >= 10000000)
      elseif stage6NeedMythics then
        allowBuyRJ = (availT3 >= 1000000000)
      end
      buyBudget = availT3
    elseif st.stage == 7 and tel.beeCount >= 15 then
      allowBuyRJ = (tel.beeCount >= st.stageBeeCap) and (availT3 >= 1000000)
      buyBudget = availT3
    end
    if ownedRJ <= 0 and not allowBuyRJ then
      return nil
    end
    -- Protect 100 * missingPetalSJ Royal Jelly in Stage 5 from Mixed Hygiene spending (Quest RJ still allowed)
    if st.stage == 5 and questRjRem <= 0 and petalRjReserve > 0 and ownedRJ <= petalRjReserve then
      return nil
    end

    -- Anti-ping-pong guard (Stages 1-5): do NOT abandon a field for 1-4 stray RJs UNLESS:
    -- already near Hive, OR we have >= 5 RJs, OR we can finish an active RJ quest right now!
    local nearHive = isNearHive(35)
    local canFinishRjQuest = (questRjRem > 0) and (ownedRJ >= questRjRem or allowBuyRJ)
    if st.stage <= 5 and not nearHive and ownedRJ < 5 and not canFinishRjQuest then
      return nil
    end

    local nowClk = os.clock()
    local function isCellOnFailCooldown(x, y)
      local key = tostring(x) .. "," .. tostring(y)
      return (session.rjFailedCells and (session.rjFailedCells[key] or 0) > nowClk) == true
    end

    local function pickSlotFromHoneycomb(curHc, needQuestFallback)
      local sX, sY, rsn = nil, nil, nil
      local jSet = {}
      local mRj = 1
      if type(curHc) ~= "table" then
        return nil
      end

      -- Recompute live counts from curHc so in-hive batching sees every roll immediately
      local curCounts = {}
      local curBasics = {}
      for xKey, col in pairs(curHc) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              curCounts[cell.Type] = (curCounts[cell.Type] or 0) + 1
              if cell.Type == "Basic" and not h.isCellGifted(cell) and not isCellOnFailCooldown(x, y) then
                table.insert(curBasics, { x = x, y = y })
              end
            end
          end
        end
      end

      if st.stage <= 5 then
        local targets = prof.MixedHiveTargets[tel.color] or {}
        local missingCore = false
        for reqBee, reqCnt in pairs(targets) do
          if (curCounts[reqBee] or 0) < reqCnt then
            missingCore = true
            break
          end
        end
        if missingCore then
          if #curBasics > 0 then
            sX, sY = curBasics[1].x, curBasics[1].y
            rsn = "Mixed Hygiene (Basic)"
          else
            for xKey, col in pairs(curHc) do
              local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
              if x and type(col) == "table" then
                for yKey, cell in pairs(col) do
                  local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                  if y and type(cell) == "table" and type(cell.Type) == "string" and not isCellOnFailCooldown(x, y) then
                    local rar = h.getBeeRarity(cell.Type)
                    local req = targets[cell.Type] or 0
                    local have = curCounts[cell.Type] or 0
                    if (rar == "Common" or rar == "Rare") and not h.isCellGifted(cell) and have > math.max(1, req) then
                      sX, sY = x, y
                      rsn = "Mixed Hygiene (Dup " .. cell.Type .. ")"
                      break
                    end
                  end
                end
              end
              if sX then break end
            end
          end
        end
        -- Active RJ Quest fallback (e.g. The Gist Of Jellies / Eight To Eight):
        -- pick the safest disposable non-Event/non-Mythic/non-unique-Gifted bee!
        if not sX and needQuestFallback then
          if #curBasics > 0 then
            sX, sY = curBasics[1].x, curBasics[1].y
            rsn = "Quest RJ (Basic)"
          else
            local bestQScore = math.huge
            for xKey, col in pairs(curHc) do
              local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
              if x and type(col) == "table" then
                for yKey, cell in pairs(col) do
                  local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                  if y and type(cell) == "table" and type(cell.Type) == "string" and not isCellOnFailCooldown(x, y) then
                    local rar = h.getBeeRarity(cell.Type)
                    local gifted = h.isCellGifted(cell)
                    local dup = (curCounts[cell.Type] or 0) > 1
                    if rar and rar ~= "Event" and rar ~= "Mythic" and not (gifted and not dup) then
                      local sc = (gifted and 100 or 0)
                        + ((rar == "Common" and 10) or (rar == "Rare" and 20) or (rar == "Epic" and 40) or 70)
                        + (dup and 0 or 15)
                      if sc < bestQScore then
                        bestQScore = sc
                        sX, sY = x, y
                        rsn = "Quest RJ (" .. cell.Type .. ")"
                      end
                    end
                  end
                end
              end
            end
          end
        end
      elseif st.stage == 6 then
        if allNormalGiftedDone and not stage6NeedMythics and not needQuestFallback then
          return nil
        end
        if allNormalGiftedDone and stage6NeedMythics and not (ownedRJ >= 100 or allowBuyRJ) and not needQuestFallback then
          return nil
        end
        local bestScore = math.huge
        for xKey, col in pairs(curHc) do
          local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
          if x and type(col) == "table" then
            for yKey, cell in pairs(col) do
              local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if y and type(cell) == "table" and type(cell.Type) == "string" and not isCellOnFailCooldown(x, y) then
                local rar = h.getBeeRarity(cell.Type)
                if rar and rar ~= "Event" and rar ~= "Mythic" then
                  local dup = (curCounts[cell.Type] or 0) > 1
                  local gifted = h.isCellGifted(cell)
                  if not (gifted and not dup) then
                    local score = (gifted and 80 or 0) + (dup and 0 or 20)
                    if score < bestScore then
                      bestScore = score
                      sX, sY = x, y
                    end
                  end
                end
              end
            end
          end
        end
        if not (sX and sY) and not (cfg.auto_star_egg and (tel.starEggs or 0) > 0) then
          -- Stage 6 unique-Gifted deadlock fallback: SSA counts permanent DiscGiftTypes, so an already-discovered non-essential Rare can be rolled safely
          local NON_ESSENTIAL_RARES = {
            Brave = true, Bomber = true, Rascal = true, Stubborn = true,
            Rad = true, Cool = true, Hasty = true, Looker = true, Bumble = true,
          }
          local fbScore = math.huge
          for xKey, col in pairs(curHc) do
            local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
            if x and type(col) == "table" then
              for yKey, cell in pairs(col) do
                local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                if y and type(cell) == "table" and type(cell.Type) == "string" and not isCellOnFailCooldown(x, y) then
                  local rar = h.getBeeRarity(cell.Type)
                  local gifted = h.isCellGifted(cell)
                  local dup = (curCounts[cell.Type] or 0) > 1
                  if rar == "Rare" and NON_ESSENTIAL_RARES[cell.Type] and (tel.discoveredGifted and tel.discoveredGifted[cell.Type]) then
                    if 10 < fbScore then
                      fbScore = 10
                      sX, sY = x, y
                    end
                  elseif rar == "Mythic" and not gifted and dup then
                    if 50 < fbScore then
                      fbScore = 50
                      sX, sY = x, y
                    end
                  end
                end
              end
            end
          end
        end
        if not allNormalGiftedDone and (ownedRJ >= 100 or allowBuyRJ) then
          jSet = { RollToGifted = true }
          mRj = allowBuyRJ and 100 or 1
        elseif stage6NeedMythics and (ownedRJ >= 100 or allowBuyRJ) then
          jSet = { RollToMythic = true }
          mRj = 100
        end
        rsn = (not allNormalGiftedDone) and ("Gifted Discovery (" .. tostring(rollableGifted) .. "/" .. tostring(rollableTotal) .. ")")
          or (stage6NeedMythics and ("SSA Mythic Roll (" .. tostring(tel.discoveredGiftedCount or 0) .. "/40)") or "Quest RJ")
      elseif st.stage == 7 then
        local allowEventReplace = (tel.hasTargetSsaPassive == true) or (cfg.auto_amulets == false) or ((tonumber(cfg.target_bees) or 50) < 40)
        local replaceableEvents = (allowEventReplace and prof.GetStage7ReplaceableEvents)
          and prof.GetStage7ReplaceableEvents(tel.color, cfg.target_level) or {}
        -- Dynamic budget vs mythic phase: only use budget phase when target hive actually requires Mythics
        -- and surplus < 1B / mythicCount < 6. NEVER overwrite freshly rolled Mythics when falling back to budget phase!
        local _, targetCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
        local targetNeedsMythics = false
        for beeName, req in pairs(targetCounts) do
          if req > 0 and h.getBeeRarity(beeName) == "Mythic" then
            targetNeedsMythics = true
            break
          end
        end
        local useBudgetPhase = targetNeedsMythics and (availT3 < 1000000000) and ((tel.mythicCount or 0) < 6)
        local neededCounts
        if useBudgetPhase and prof.BuildBudgetHiveCounts then
          neededCounts = prof.BuildBudgetHiveCounts(tel.color, cfg.target_bees, tel.protectedExtraEvents)
          local keptMythics = 0
          for beeName, cnt in pairs(curCounts) do
            if h.getBeeRarity(beeName) == "Mythic" and cnt > 0 then
              keptMythics = keptMythics + cnt
            end
          end
          if keptMythics > 0 then
            local fillers = (tel.color == "Red") and { "Shy", "Carpenter", "Riley" } or { "Bubble", "Frosty" }
            local remSub = keptMythics
            for _, fBee in ipairs(fillers) do
              if remSub <= 0 then break end
              local curReq = neededCounts[fBee] or 0
              local take = math.min(curReq, remSub)
              if take > 0 then
                neededCounts[fBee] = curReq - take
                remSub = remSub - take
              end
            end
          end
        else
          neededCounts = targetCounts
        end
        local hasRollableNeed = false
        local allNeedMythic = true
        for beeName, req in pairs(neededCounts) do
          local rar = h.getBeeRarity(beeName)
          if beeName ~= "Basic" and rar ~= "Event" and (curCounts[beeName] or 0) < req then
            hasRollableNeed = true
            if rar ~= "Mythic" then
              allNeedMythic = false
            end
          end
        end
        if not hasRollableNeed and not needQuestFallback then
          return nil
        end
        local liveOwnedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
        local liveHoney = (stats.CoreStats and tonumber(stats.CoreStats.Honey)) or (tel.honey or 0)
        local liveAvailT3 = math.max(0, liveHoney - (econ.tier1Reserve or 0) - (econ.tier2PendingCost or 0))
        local totalRjBank = liveOwnedRJ + (allowBuyRJ and math.floor(liveAvailT3 / 1000000) or 0)
        local isRollToMythic = false
        if hasRollableNeed and allNeedMythic then
          if totalRjBank >= 500 then
            jSet = { RollToMythic = true }
            mRj = math.min(1000, totalRjBank)
            isRollToMythic = true
          elseif not needQuestFallback then
            return nil
          end
        end
        local bestScore = math.huge
        for xKey, col in pairs(curHc) do
          local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
          if x and type(col) == "table" then
            for yKey, cell in pairs(col) do
              local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if y and type(cell) == "table" and type(cell.Type) == "string" and not isCellOnFailCooldown(x, y) then
                local rar = h.getBeeRarity(cell.Type)
                local req = neededCounts[cell.Type] or 0
                local have = curCounts[cell.Type] or 0
                local isGiftedCell = h.isCellGifted(cell)
                local canReplaceEvent = (rar == "Event" and replaceableEvents[cell.Type] == true and allowEventReplace)
                local protectedBudgetMythic = (useBudgetPhase and rar == "Mythic")
                local isUniqueGifted = isGiftedCell and (have <= 1)
                local protectedHighValRoll = isRollToMythic and (rar == "Mythic" or isUniqueGifted) and totalRjBank < 25000
                if rar and not protectedBudgetMythic and not protectedHighValRoll and (rar ~= "Event" or canReplaceEvent) and (not (req > 0 and have <= req) or (needQuestFallback and rar ~= "Mythic")) then
                  local score = (canReplaceEvent and -10 or 0) + (isGiftedCell and 100 or 0) + (rar == "Mythic" and 50 or 0)
                  if score < bestScore then
                    bestScore = score
                    sX, sY = x, y
                  end
                end
              end
            end
          end
        end
        rsn = useBudgetPhase and ("Budget " .. tel.color .. " Core") or ("Target " .. tel.color .. " Hive")
      end

      return sX, sY, rsn, jSet, mRj
    end

    local slotX, slotY, reason, jellySettings, minRjNeeded = pickSlotFromHoneycomb(stats.Honeycomb, questRjRem > 0)
    if not (slotX and slotY) then
      return nil
    end

    local reqMin = math.max(minRjNeeded or 1, (questRjRem > 0 and exactQuestBuy) and questRjRem or 1)
    local ready = ensureRoyalJellyLocal(ctx, stats, allowBuyRJ, tel, st, buyBudget, reqMin, exactQuestBuy)
    if ready == "cancelled" then
      return "restart"
    elseif not ready then
      session.rjNextWake = os.clock() + 30
      return nil
    end

    local autoJellyUsed = (type(jellySettings) == "table" and next(jellySettings) ~= nil)
    if h.setAutoJellySettings then
      h.setAutoJellySettings(stats, jellySettings)
    else
      h.disableAutoJellySettings(stats)
    end

    -- Single-visit batch rolling across ALL stages (up to 50 in S1-5, up to 20 auto-jelly stops in S6-7) — ZERO Hive <-> Field ping-pong!
    local maxBatchRolls = (st.stage <= 5) and 50 or 20
    local rollsDone = 0
    local cancelled = false
    local failedAny = false
    local questRjLeft = questRjRem

    local function countLiveDiscoveredGifted(curStats)
      if type(curStats) ~= "table" then
        return 0
      end
      local seen = {}
      local n = 0
      local dgt = curStats.DiscGiftTypes or curStats.DiscoveredGiftedTypes
      if type(dgt) == "table" then
        for k, v in pairs(dgt) do
          local bName = (type(k) == "string" and v) and k or (type(v) == "string" and v) or nil
          if bName and not seen[bName] then
            seen[bName] = true
            n = n + 1
          end
        end
      end
      if type(curStats.Honeycomb) == "table" then
        for _, col in pairs(curStats.Honeycomb) do
          if type(col) == "table" then
            for _, cell in pairs(col) do
              if type(cell) == "table" and type(cell.Type) == "string" and h.isCellGifted(cell) and not seen[cell.Type] then
                seen[cell.Type] = true
                n = n + 1
              end
            end
          end
        end
      end
      return n
    end

    for rIdx = 1, maxBatchRolls do
      if ctx and ctx.cancelled then
        cancelled = true
        break
      end
      if st.stage == 6 and questRjLeft <= 0 then
        if rollsDone > 0 and (rollsDone % 5 == 0) then
          local okUpd, updSt = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          if okUpd and type(updSt) == "table" then
            stats = updSt
          end
        end
        if countLiveDiscoveredGifted(stats) >= 40 then
          break
        end
      end
      local curRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
      if curRJ <= 0 or (st.stage >= 6 and curRJ < (minRjNeeded or 1) and questRjLeft <= 0)
        or (st.stage == 5 and questRjLeft <= 0 and petalRjReserve > 0 and curRJ <= petalRjReserve) then
        break
      end
      if rIdx > 1 then
        local nextJSet, nextMinRj
        slotX, slotY, reason, nextJSet, nextMinRj = pickSlotFromHoneycomb(stats.Honeycomb, questRjLeft > 0)
        if not (slotX and slotY) then
          break
        end
        minRjNeeded = nextMinRj or minRjNeeded
        if st.stage >= 6 and curRJ < (minRjNeeded or 1) and questRjLeft <= 0 then
          break
        end
        if type(nextJSet) == "table" and next(nextJSet) ~= nil then
          autoJellyUsed = true
        end
        if h.setAutoJellySettings then
          h.setAutoJellySettings(stats, nextJSet)
        end
      end
      local okRJ, rjReason = h.applyHiveEgg(ctx, stats, slotX, slotY, "RoyalJelly", "Royal Jelly (" .. tostring(reason) .. ")", { batch = true, skipWalkIfNear = (rIdx > 1) })
      if okRJ then
        rollsDone = rollsDone + 1
        if questRjLeft > 0 then questRjLeft = questRjLeft - 1 end
        session.rjFailCount = 0
      elseif rjReason == "cancelled" then
        cancelled = true
        break
      elseif rjReason == "out_of_egg" then
        break
      else
        failedAny = true
        session.rjFailedCells = session.rjFailedCells or {}
        if rjReason ~= "walk_failed" then
          session.rjFailedCells[tostring(slotX) .. "," .. tostring(slotY)] = os.clock() + 300
        end
        break
      end
    end

    if autoJellyUsed and h.disableAutoJellySettings then
      pcall(h.disableAutoJellySettings, stats)
    end
    if rollsDone > 0 then
      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
        pcall(Atlas.Features.DismissBeePopUp, 0.25)
      end
    end
    if cancelled then
      session.rjNextWake = 0
      return "restart"
    end
    if rollsDone > 0 then
      -- Always +30s after finishing the full in-hive batch so we return cleanly to farming (NEVER ping-pong!)
      session.rjNextWake = os.clock() + 30
      logMsg("AutoProg", "Rolled " .. rollsDone .. "x Royal Jelly (" .. tostring(reason) .. ")")
      return "restart"
    end
    if failedAny then
      session.rjFailCount = (session.rjFailCount or 0) + 1
      local backoff = (session.rjFailCount == 1 and 60) or (session.rjFailCount == 2 and 180) or 600
      session.rjNextWake = os.clock() + backoff
      logMsg("AutoProg", "Royal Jelly failed on x" .. tostring(slotX) .. ",y" .. tostring(slotY) .. " (backoff " .. backoff .. "s)")
      return nil
    end
    session.rjNextWake = os.clock() + 30
    return nil
  end

  local HARD_FORBIDDEN_DONATE_ITEMS = {
    Ticket = true, StarTreat = true, SpiritPetal = true,
    Diamond = true, DiamondEgg = true, Gold = true, GoldEgg = true,
    Silver = true, SilverEgg = true, Star = true, StarEgg = true,
    Mythic = true, MythicEgg = true, Basic = true,
    GiftedSilver = true, GiftedSilverEgg = true, GiftedGold = true, GiftedGoldEgg = true,
    GiftedDiamond = true, GiftedDiamondEgg = true, GiftedMythic = true, GiftedMythicEgg = true,
    Turpentine = true, AtomicTreat = true, FestiveBean = true,
  }

  local QUEST_EXPLICIT_DONATE_ALLOW = {
    CloudVial = true,
    MagicBean = true,
    StarJelly = true,
  }

  local FORBIDDEN_DONATE_ITEMS = {
    Ticket = true, StarTreat = true, SpiritPetal = true,
    Diamond = true, DiamondEgg = true, Gold = true, GoldEgg = true,
    Silver = true, SilverEgg = true, Star = true, StarEgg = true,
    Mythic = true, MythicEgg = true, Basic = true,
    GiftedSilver = true, GiftedSilverEgg = true, GiftedGold = true, GiftedGoldEgg = true,
    GiftedDiamond = true, GiftedDiamondEgg = true, GiftedMythic = true, GiftedMythicEgg = true,
    Turpentine = true, SuperSmoothie = true, AtomicTreat = true,
    LoadedDice = true, SmoothDice = true, CausticWax = true, SwirledWax = true,
    StarJelly = true, MagicBean = true, FestiveBean = true, MarshmallowBee = true,
  }

  local SAFE_FEED_ITEMS = {
    Treat = true,
    SunflowerSeed = true,
    Strawberry = true,
    Pineapple = true,
    Blueberry = true,
    Bitterberry = true,
    Neonberry = true,
    MoonCharm = true,
    Coconut = true,
  }

  local SAFE_GENERIC_DONATE = {
    "Treat", "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry",
    "FieldDice", "CloudVial", "AntPass", "Gumdrops",
  }

  local KNOWN_BLENDER_RECIPES = {
    "RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue",
    "TropicalDrink", "Gumdrops", "MoonCharm", "Glitter", "StarJelly",
    "PurplePotion", "SoftWax", "HardWax", "SwirledWax", "CausticWax",
    "FieldDice", "SmoothDice", "LoadedDice", "SuperSmoothie", "Turpentine",
  }

  local MAT_FRUIT_INPUT = {
    BlueExtract = { fruit = "Blueberry", per = 50 },
    RedExtract = { fruit = "Strawberry", per = 50 },
    Oil = { fruit = "SunflowerSeed", per = 50 },
    Enzymes = { fruit = "Pineapple", per = 50 },
    Glue = { fruit = "Gumdrops", per = 50 },
  }

  local function getIngredientReserve(ingType, tel, st, forCraft, cfgOverride, statsOverride)
    if not ingType then return 0 end
    local cfgNow = cfgOverride or getCfg()
    -- Support 2-arg convenience call AutoProg.GetIngredientReserve(ingType, stats) from quests.lua
    if type(tel) == "table" and tel.beeCount == nil and tel.ownedByName == nil and tel.Eggs ~= nil and st == nil then
      statsOverride = tel
      tel = AutoProg.CollectTelemetry(statsOverride)
      st = AutoProg.EvaluateState(tel, statsOverride, cfgNow)
    end
    if ingType == "Ticket" or ingType == "StarTreat" or ingType == "SpiritPetal"
      or (tel and ingType == tel.starTreatKey) or ingType == resolveSpiritPetalKey()
      or ((not forCraft) and FORBIDDEN_DONATE_ITEMS[ingType]) then
      return math.huge
    end
    local eggsNow = (type(statsOverride) == "table" and type(statsOverride.Eggs) == "table" and statsOverride.Eggs)
      or (type(tel) == "table" and type(tel.eggs) == "table" and tel.eggs)
      or {}
    local rsv = 0
    if ingType == "Gumdrops" then
      rsv = (not (tel and tel.hasGummy)) and 2500 or 50
    elseif ingType == "MoonCharm" then
      -- Release 100 MoonCharm reserve in Walk mode where Moon Amulet is never rolled
      rsv = (not (tel and tel.moonMaxed) and (not cfgNow or cfgNow.movement_mode ~= "Walk")) and 100 or 0
    elseif ingType == "RoyalJelly" then
      rsv = 10
    elseif ingType == "Stinger" then
      local needGuards = tel and (not (tel.hasCobaltGuard and tel.hasCrimsonGuard))
      if not (tel and tel.hasVicious) then
        rsv = 250
      elseif needGuards then
        rsv = 200
      end
    end
    -- Cumulative Stage 5 Petal Belt + Petal Wand material pool protection (Glitter, Enzymes, StarJelly, RJ)
    if st and (tonumber(st.stage) or 0) == 5 and tel then
      local hLoc = H()
      local profLoc = P()
      if hLoc and profLoc then
        local mp, mr = buildMaskRankMap(profLoc, tel.color)
        local needSJ, hasBelt, hasWand = getPetalMissingSJ(hLoc, tel, statsOverride or { Eggs = eggsNow }, {}, mp, mr)
        local missSJ = math.max(0, needSJ - (tonumber(eggsNow.StarJelly) or (tel.starJellies or 0)))
        local fp = cfgNow and cfgNow.first_petal
        local jointPetal = (fp == "Both (Belt -> Wand)" or fp == "Both (Wand -> Belt)" or fp == nil)
        if ingType == "RoyalJelly" and not forCraft and missSJ > 0 then
          rsv = math.max(rsv, missSJ * 100)
        elseif ingType == "StarJelly" and needSJ > 0 then
          rsv = math.max(rsv, needSJ)
        elseif ingType == "Glitter" and (not hasBelt or not hasWand) then
          local directGlit = 0
          if jointPetal then
            directGlit = (not hasBelt and 50 or 0) + (not hasWand and 25 or 0)
          else
            local wandFirst = (fp == "Petal Wand")
            if wandFirst and not hasWand then directGlit = 25
            elseif not hasBelt then directGlit = 50
            elseif not hasWand then directGlit = 25 end
          end
          local sjGlit = (not forCraft) and (missSJ * 3) or 0
          rsv = math.max(rsv, directGlit + sjGlit)
        elseif ingType == "Enzymes" and (not hasBelt or not hasWand) then
          local directEnz = 0
          if jointPetal then
            directEnz = (not hasBelt and 50 or 0) + (not hasWand and 75 or 0)
          else
            local wandFirst = (fp == "Petal Wand")
            if wandFirst and not hasWand then directEnz = 75
            elseif not hasBelt then directEnz = 50
            elseif not hasWand then directEnz = 75 end
          end
          rsv = math.max(rsv, directEnz)
        end
      end
    end
    -- H6 + Audit 39 fix: protect remaining missing primary/next gear required materials & their direct fruit inputs!
    local pg = st and (st.primaryGear or st.nextGear)
    if pg and type(pg.reqMatTypes) == "table" then
      local direct = tonumber(pg.reqMatTypes[ingType]) or 0
      if direct > rsv then
        rsv = direct
      end
      for matKey, amt in pairs(pg.reqMatTypes) do
        local fin = MAT_FRUIT_INPUT[matKey]
        if fin and fin.fruit == ingType then
          local haveMat = tonumber(eggsNow[matKey]) or 0
          local missMat = math.max(0, (tonumber(amt) or 0) - haveMat)
          local needIn = missMat * fin.per
          if needIn > rsv then
            rsv = needIn
          end
        end
      end
    end
    return rsv
  end
  AutoProg.GetIngredientReserve = getIngredientReserve

  local function collectActiveQuestNeeds(stats, cfg, tel, st)
    local needs = { donate = {}, feed = {}, craft = {}, rj = {} }
    local active = stats and stats.Quests and stats.Quests.Active
    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local qMods = Atlas.Modules and Atlas.Modules.Quests
    if type(active) ~= "table" or type(qTypes) ~= "table" or type(qMods) ~= "table" or type(qMods.Progress) ~= "function" then
      return needs
    end
    local bRecipes = Atlas.Modules and Atlas.Modules.BlenderRecipes
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes

    local function evalTaskAmount(rawAmt)
      if type(rawAmt) == "number" then
        return rawAmt
      elseif type(rawAmt) == "function" then
        local okA, resA = pcall(Atlas.ClientStatCache, rawAmt, stats)
        if okA and type(resA) == "number" then
          return resA
        end
      end
      return 1
    end

    -- M8 fix: iterate static KNOWN_BLENDER_RECIPES list so proxy-mode executors without debug.getupvalue still match!
    local function resolveCraftRecipe(tDef)
      local explicit = tDef.Item or tDef.Ingredient or tDef.Recipe
      if explicit and type(bRecipes) == "table" and bRecipes[explicit] then
        return explicit
      end
      local descStr = tDef.Description
      if type(descStr) == "function" then
        local okD, resD = pcall(Atlas.ClientStatCache, descStr, stats)
        descStr = (okD and type(resD) == "string") and resD or nil
      end
      if type(descStr) == "string" and type(bRecipes) == "table" then
        for _, rName in ipairs(KNOWN_BLENDER_RECIPES) do
          if bRecipes[rName] ~= nil then
            local disp = (type(eggTypes) == "table" and type(eggTypes[rName]) == "table" and eggTypes[rName].DisplayName) or rName
            if string.find(descStr, disp, 1, true) or string.find(descStr, rName, 1, true) then
              return rName
            end
          end
        end
        for rName in pairs(bRecipes) do
          local disp = (type(eggTypes) == "table" and type(eggTypes[rName]) == "table" and eggTypes[rName].DisplayName) or rName
          if string.find(descStr, disp, 1, true) or string.find(descStr, rName, 1, true) then
            return rName
          end
        end
      end
      return nil
    end

    for _, qEntry in ipairs(active) do
      local qName = type(qEntry) == "table" and qEntry.Name or nil
      local qDef = qName and qTypes[qName]
      if type(qDef) == "table" and type(qDef.Tasks) == "table" and (not qDef.Hidden)
        and not (qDef.NPC == "Black Bear" and qDef.Repeatable == true and not (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.blackbear2))
        and (qDef.Theme ~= "Xmas" or (cfg and cfg.do_beesmas == true and Atlas.State.IsBeesmas == true)) then
        local okProg, prog = pcall(Atlas.ClientStatCache, qMods.Progress, nil, qDef.Name or qName, stats)
        if okProg and type(prog) == "table" then
          for tIdx, p in pairs(prog) do
            local tDef = qDef.Tasks[tIdx]
            if type(tDef) == "table" and type(p) == "table" and (tonumber(p[1]) or 1) < 1 then
              local goalAmt = tonumber(p[3]) or evalTaskAmount(tDef.Amount)
              local curAmt = tonumber(p[2]) or 0
              local rem = math.max(1, math.ceil(goalAmt - curAmt))
              if tDef.Type == "Donate To Wind Shrine" then
                table.insert(needs.donate, {
                  npc = qDef.NPC,
                  quest = qDef.Name or qName,
                  item = tDef.Item or tDef.Ingredient or nil,
                  tag = (type(tDef.Tag) == "string") and tDef.Tag or nil,
                  amount = rem,
                  desc = tDef.Description,
                })
              elseif tDef.Type == "Use Items" then
                if tDef.Item == "RoyalJelly" then
                  table.insert(needs.rj, {
                    npc = qDef.NPC,
                    quest = qDef.Name or qName,
                    amount = rem,
                    desc = tDef.Description,
                  })
                elseif tDef.Item then
                  table.insert(needs.feed, {
                    npc = qDef.NPC,
                    quest = qDef.Name or qName,
                    item = tDef.Item,
                    amount = rem,
                    desc = tDef.Description,
                  })
                elseif type(tDef.Tag) == "string" then
                  local resolvedItem = nil
                  if tDef.Tag == "Treat" or tDef.Tag == "Treats" then
                    resolvedItem = "Treat"
                  elseif tDef.Tag == "Fruit" or tDef.Tag == "Fruits" then
                    local bestF, bestSurplus = nil, -math.huge
                    local fbF, fbCnt = nil, -1
                    local eggsNow = type(stats.Eggs) == "table" and stats.Eggs or {}
                    for _, fk in ipairs({ "Blueberry", "Strawberry", "SunflowerSeed", "Pineapple" }) do
                      local cnt = tonumber(eggsNow[fk]) or 0
                      local rsv = (tel and getIngredientReserve(fk, tel, st)) or 0
                      local surplus = cnt - rsv
                      if cnt > 0 and surplus > bestSurplus then
                        bestSurplus = surplus
                        bestF = fk
                      end
                      if cnt > fbCnt then
                        fbCnt = cnt
                        fbF = fk
                      end
                    end
                    resolvedItem = (bestSurplus > 0 and bestF) or fbF
                  end
                  if resolvedItem then
                    table.insert(needs.feed, {
                      npc = qDef.NPC,
                      quest = qDef.Name or qName,
                      item = resolvedItem,
                      amount = rem,
                      desc = tDef.Description,
                    })
                  end
                end
              elseif tDef.Type == "Craft Ingredients" then
                local rName = resolveCraftRecipe(tDef)
                if rName then
                  table.insert(needs.craft, {
                    npc = qDef.NPC,
                    quest = qDef.Name or qName,
                    recipe = rName,
                    amount = rem,
                  })
                else
                  -- Real BSS "Craft Ingredients" tasks often specify no recipe name ("Craft N Ingredients with the Blender.")
                  table.insert(needs.craft, {
                    npc = qDef.NPC,
                    quest = qDef.Name or qName,
                    recipe = nil,
                    generic = true,
                    amount = rem,
                  })
                end
              end
            end
          end
        end
      end
    end
    return needs
  end

  local function shouldAutoSpeedUpBlender(bs, readyCount, tel, st, eventGoal)
    if type(bs) ~= "table" or not bs.Recipe or not bs.Count or readyCount >= bs.Count then
      return false, 0
    end
    local recipe = Atlas.Modules and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[bs.Recipe]
    local perTicket = math.max(1, (type(recipe) == "table" and tonumber(recipe.AutoCompletePerTicket)) or 1)
    local rem = math.max(1, (tonumber(bs.Count) or 1) - (tonumber(readyCount) or 0))
    local ticketCost = math.ceil(rem / perTicket)
    local haveTix = tonumber(tel and tel.tickets) or 0
    if haveTix < ticketCost then
      return false, ticketCost
    end
    if not eventGoal then
      return (ticketCost <= 15 and haveTix >= ticketCost + 25), ticketCost
    end
    -- H10 fix: NEVER burn tickets during gearSprint when an active eventGoal needs tickets!
    local goalCost = tonumber(eventGoal.cost) or 0
    if goalCost > 0 and haveTix >= goalCost + ticketCost and ticketCost <= 10 then
      return true, ticketCost
    end
    return false, ticketCost
  end
  AutoProg.ShouldAutoSpeedUpBlender = shouldAutoSpeedUpBlender

  local function tryBlenderCraft(ctx, tel, st, stats, cfg, questNeeds, eventGoal)
    if tel.beeCount < 15 or not (Atlas.State.Gates and Atlas.State.Gates.gates and Atlas.State.Gates.gates.BadgeGuild) then
      return nil
    end
    local h = H()
    local bs, readyCount, elapsed, totalTime, btnSaysClaim = h.computeBlenderReadyCount(stats)
    if bs then
      local claimBufferReady = btnSaysClaim or (totalTime == nil or totalTime <= 0) or (elapsed == nil) or (elapsed >= totalTime + 5)
      if readyCount >= (bs.Count or 1) and claimBufferReady and os.clock() >= (session.blenderClaimCooldown or 0) then
        local okClaim = h.defaultBlenderClaim(ctx)
        if ctx and ctx.cancelled then
          return "restart"
        end
        if okClaim then
          session.blenderClaimFails = 0
          session.blenderClaimCooldown = os.clock() + 10
          logMsg("AutoProg", "Claimed Blender (" .. tostring(bs.Recipe) .. " x" .. tostring(bs.Count) .. ")")
          task.wait(0.25)
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          return "restart"
        else
          session.blenderClaimFails = (session.blenderClaimFails or 0) + 1
          local backoff = math.min(240, 30 * (2 ^ math.min(3, session.blenderClaimFails - 1)))
          session.blenderClaimCooldown = os.clock() + backoff
        end
      elseif readyCount < (bs.Count or 1) and os.clock() >= (session.blenderSpeedUpCooldown or 0) and type(h.defaultBlenderSpeedUp) == "function" then
        local doSpeed, tCost = shouldAutoSpeedUpBlender(bs, readyCount, tel, st, eventGoal)
        if doSpeed then
          session.blenderSpeedUpCooldown = os.clock() + 60
          Atlas.UI.Console.status(nil, "AutoProg: Speeding up Blender (" .. tostring(tCost) .. "t)")
          local okSpd = h.defaultBlenderSpeedUp(ctx)
          if ctx and ctx.cancelled then
            return "restart"
          end
          if okSpd then
            logMsg("AutoProg", "Sped up Blender (" .. tostring(bs.Recipe) .. " x" .. tostring(bs.Count) .. " for " .. tostring(tCost) .. "t)")
            pcall(h.defaultBlenderClaim, ctx, { force = true })
            task.wait(0.25)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            return "restart"
          end
        end
      end
      return nil
    end

    if os.clock() < (session.blenderStartCooldown or 0) then
      return nil
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local rawCandidates = {}
    local genericQuestCraft = 0
    local primaryGearName = st.primaryGear and st.primaryGear.itemName or nil
    local isPetalItem = { ["Petal Belt"] = true, ["Petal Wand"] = true }
    local requireCoconut = (not cfg or cfg.farm_crab ~= false) and ((tonumber(cfg and cfg.target_level) or 12) >= 11)
    local canAccessCoco = h.canAccessShop("CoconutShop", stats)
    local petalDirectTotals = {}

    if cfg.craft_gear_mats and st.stage >= 5 and Atlas.Modules.ItemPackages and type(Atlas.Modules.ItemPackages.GetCost) == "function" then
      local prof = P()
      if prof and type(prof.GetGearLadder) == "function" then
        h.ensureShopItemIndex()
        local bestIdxCache = {}
        local maskPref, maskRank = buildMaskRankMap(prof, tel.color)
        -- Cumulative demand across BOTH unowned Petal Belt + Petal Wand (35 SJ, 75 Glitter, 125 Enzymes)
        local petalOrder = {}
        local seenPetalMat = {}
        for _, pName in ipairs({ "Petal Belt", "Petal Wand" }) do
          local ownedP, catP, _, _, pkgCatP = hasGearOrBetter(h, tel, stats, pName, bestIdxCache, maskPref, maskRank)
          if not ownedP and catP then
            local okCost, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, { Type = pName, Category = pkgCatP }, stats)
            if okCost and type(rawCosts) == "table" then
              local costs = rawCosts[1] and rawCosts or { rawCosts }
              for _, cost in ipairs(costs) do
                if type(cost) == "table" and cost.Category ~= "Honey" and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] then
                  local amt = tonumber(cost.Amount) or 1
                  petalDirectTotals[cost.Type] = (petalDirectTotals[cost.Type] or 0) + amt
                  if not seenPetalMat[cost.Type] then
                    seenPetalMat[cost.Type] = true
                    table.insert(petalOrder, cost.Type)
                  end
                end
              end
            end
          end
        end
        for _, mType in ipairs(petalOrder) do
          local totNeed = petalDirectTotals[mType] or 0
          local miss = totNeed - (tonumber(eggs[mType]) or 0)
          if miss > 0 then
            table.insert(rawCandidates, {
              recipe = mType,
              needed = miss,
              label = "Petal Belt + Wand",
              forGear = true,
              forPrimaryGear = true,
            })
          end
        end
      end
    end

    if cfg.craft_gear_mats and st.nextGear then
      for _, req in ipairs(st.nextGear.allMissingMats or st.nextGear.missingMats or {}) do
        local rName = req.Cost and req.Cost.Type
        if rName and not (isPetalItem[req.Item] and petalDirectTotals[rName]) then
          local shopNm = resolveShopName(h, req.Item)
          if not (shopNm == "CoconutShop" and not requireCoconut and not canAccessCoco) then
            table.insert(rawCandidates, {
              recipe = rName,
              needed = math.max(1, (req.Cost.Amount or 1) - (eggs[rName] or 0)),
              label = req.Item,
              forGear = true,
              forPrimaryGear = (primaryGearName == nil or req.Item == primaryGearName or isPetalItem[req.Item] == true),
            })
          end
        end
      end
    end
    if questNeeds and type(questNeeds.craft) == "table" then
      for _, qc in ipairs(questNeeds.craft) do
        if qc.recipe then
          table.insert(rawCandidates, {
            recipe = qc.recipe,
            needed = math.max(1, qc.amount or 1),
            label = qc.quest or "Quest",
            forGear = false,
          })
        elseif qc.generic then
          genericQuestCraft = math.max(genericQuestCraft, math.max(1, tonumber(qc.amount) or 1))
        end
      end
    end
    if cfg.craft_gear_mats and st.stage >= 5 and Atlas.Modules.ItemPackages and type(Atlas.Modules.ItemPackages.GetCost) == "function" then
      local prof = P()
      if prof and type(prof.GetGearLadder) == "function" then
        h.ensureShopItemIndex()
        local bestIdxCache = {}
        local maskPref, maskRank = buildMaskRankMap(prof, tel.color)
        for _, stageGroup in ipairs(prof.GetGearLadder(tel.color, cfg.first_petal)) do
          if (stageGroup.stage or 0) >= 5 then
            for _, itemName in ipairs(stageGroup.items or {}) do
              if not isPetalItem[itemName] then
                local shopNm = resolveShopName(h, itemName)
                if not (shopNm == "CoconutShop" and not requireCoconut and not canAccessCoco) then
                  local owned, cat, _, _, pkgCat = hasGearOrBetter(h, tel, stats, itemName, bestIdxCache, maskPref, maskRank)
                  if not owned and cat then
                    local pkg = { Type = itemName, Category = pkgCat }
                    if cat == "planters" then pkg.Amount = 1 end
                    local okCost, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
                    if okCost and type(rawCosts) == "table" then
                      local costs = rawCosts[1] and rawCosts or { rawCosts }
                      for _, cost in ipairs(costs) do
                        if type(cost) == "table" and cost.Category ~= "Honey" and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] then
                          local needAmt = tonumber(cost.Amount) or 1
                          if (eggs[cost.Type] or 0) < needAmt then
                            table.insert(rawCandidates, {
                              recipe = cost.Type,
                              needed = math.max(1, needAmt - (eggs[cost.Type] or 0)),
                              label = itemName,
                              forGear = true,
                              forPrimaryGear = (itemName == primaryGearName),
                            })
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
    if genericQuestCraft > 0 then
      local ownExt = (tel.color == "Red") and "RedExtract" or "BlueExtract"
      local offExt = (tel.color == "Red") and "BlueExtract" or "RedExtract"
      local safeGeneric = { "Gumdrops", ownExt, "Oil", "Enzymes", offExt, "SoftWax" }
      for _, rName in ipairs(safeGeneric) do
        table.insert(rawCandidates, {
          recipe = rName,
          needed = math.min(genericQuestCraft, 50),
          label = "Quest (Craft Ingredients)",
          forGear = false,
        })
      end
    end

    local candidates = {}
    local seenRecipe = {}
    local function pushCand(rName, neededAmt, lbl, forGear, forPrimaryGear, additive)
      if not rName then return end
      local existing = seenRecipe[rName]
      if existing then
        if additive then
          existing.needed = (existing.needed or 0) + (neededAmt or 0)
        else
          existing.needed = math.max(existing.needed or 0, neededAmt or 0)
        end
        if forGear then existing.forGear = true end
        if forPrimaryGear then existing.forPrimaryGear = true end
        return
      end
      local entry = {
        recipe = rName,
        needed = neededAmt,
        label = lbl,
        forGear = (forGear == true),
        forPrimaryGear = (forPrimaryGear == true),
      }
      seenRecipe[rName] = entry
      table.insert(candidates, entry)
    end
    local function reserveForBlenderIng(ingType, cand)
      local exemptPrimary = (cand.forPrimaryGear == true)
      local directRsv = 0
      if st and st.primaryGear and type(st.primaryGear.reqMatTypes) == "table" then
        directRsv = tonumber(st.primaryGear.reqMatTypes[ingType]) or 0
      end
      if (petalDirectTotals[ingType] or 0) > directRsv then
        directRsv = petalDirectTotals[ingType]
      end
      if exemptPrimary and directRsv > 0 and cand.recipe ~= ingType then
        -- Protect cumulative direct Petal/primary materials (e.g. 75 Glitter) before burning them into StarJelly
        return math.max(directRsv, getIngredientReserve(ingType, tel, st, true, cfg, stats))
      end
      return getIngredientReserve(ingType, tel, exemptPrimary and nil or st, true, cfg, stats)
    end
    for _, cand in ipairs(rawCandidates) do
      pushCand(cand.recipe, cand.needed, cand.label, cand.forGear, cand.forPrimaryGear, false)
      local parentRec = cand.recipe and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cand.recipe]
      local pIng = type(parentRec) == "table" and (parentRec.Ingredients or parentRec.Costs)
      if type(pIng) == "table" then
        for k, v in pairs(pIng) do
          local ingCat, ingType, ingAmt
          if type(v) == "table" then ingCat, ingType, ingAmt = v.Category, v.Type or k, v.Amount or 1
          elseif type(k) == "string" and type(v) == "number" then ingCat, ingType, ingAmt = "Eggs", k, v
          end
          if ingCat ~= "Honey" and ingType and type(ingAmt) == "number" and ingAmt > 0 and Atlas.Modules.BlenderRecipes[ingType] then
            local rsv = reserveForBlenderIng(ingType, cand)
            if rsv ~= math.huge then
              local needSub = ingAmt * cand.needed
              local availSub = math.max(0, (eggs[ingType] or 0) - rsv)
              if availSub < needSub then
                -- Additive merge so sub-ingredient demand (e.g. 3*missingSJ Glitter) adds to direct Glitter demand!
                pushCand(ingType, math.max(1, needSub - availSub), tostring(cand.label) .. " -> " .. tostring(cand.recipe), cand.forGear, cand.forPrimaryGear, true)
              end
            end
          end
        end
      end
    end

    -- Stage 5+ StarJelly RJ auto-buy: when Glitter is ready above direct Petal Glitter reserve for missing StarJelly,
    -- buy 100-packs of Royal Jelly from availableT3 so StarJelly crafting doesn't stall on RJ!
    local sjCand = seenRecipe["StarJelly"]
    if sjCand and st.stage >= 5 and tel.beeCount >= 15 and (sjCand.needed or 0) > 0 then
      local glRsv = reserveForBlenderIng("Glitter", sjCand)
      local availGl = (glRsv == math.huge) and 0 or math.max(0, (tonumber(eggs.Glitter) or 0) - glRsv)
      local craftableByGl = math.min(sjCand.needed, math.floor(availGl / 3))
      local curRj = tonumber(eggs.RoyalJelly) or 0
      if craftableByGl >= 1 and curRj < (craftableByGl * 100) then
        local econBl = computeEconomyPlan(tel, st, stats, cfg, questNeeds, eventGoal)
        local needRjPacks = math.ceil((craftableByGl * 100 - curRj) / 100)
        local affordPacks = math.floor((econBl.availableT3 or 0) / 100000000)
        local buyPacks = math.min(needRjPacks, affordPacks, 5)
        if buyPacks >= 1 then
          Atlas.UI.Console.status(nil, "AutoProg: Buying", (buyPacks * 100) .. "x Royal Jelly (Star Jelly craft)")
          local pRes = purchaseEggPow10(ctx, "RoyalJelly", buyPacks * 100, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop", stats)
          if pRes == "cancelled" then
            return "restart"
          elseif pRes then
            eggs = type(stats.Eggs) == "table" and stats.Eggs or eggs
          end
        end
      end
    end

    local nowClk = os.clock()
    for _, cand in ipairs(candidates) do
      local rName = cand.recipe
      if nowClk < (session.blenderRecipeCooldowns[rName] or 0) then
        continue
      end
      local recipe = rName and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[rName]
      if type(recipe) == "table" then
        -- C5 fix: check badge requirements via StatReqs before attempting to start craft!
        if type(recipe.Requirements) == "table" and #recipe.Requirements > 0 and Atlas.Modules and Atlas.Modules.StatReqs then
          local okReq, met = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, recipe.Requirements)
          if okReq and not met then
            continue
          end
        end
        local maxCraft = cand.needed
        local ingredients = recipe.Ingredients or recipe.Costs
        if type(ingredients) == "table" then
          for k, v in pairs(ingredients) do
            local ingCat, ingType, ingAmt
            if type(v) == "table" then ingCat, ingType, ingAmt = v.Category, v.Type or k, v.Amount or 1
            elseif type(k) == "string" and type(v) == "number" then ingCat, ingType, ingAmt = "Eggs", k, v
            end
            if type(ingAmt) == "number" and ingAmt > 0 then
              if ingCat == "Honey" then
                maxCraft = math.min(maxCraft, math.floor(tel.honey / ingAmt))
              elseif ingType then
                local rsv = reserveForBlenderIng(ingType, cand)
                local avail = (rsv == math.huge) and 0 or math.max(0, (eggs[ingType] or 0) - rsv)
                maxCraft = math.min(maxCraft, math.floor(avail / ingAmt))
              end
            end
          end
        end
        if maxCraft > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Crafting", maxCraft .. "x", rName, "for", cand.label)
          if h.defaultBlenderStart(ctx, rName, maxCraft, false) then
            session.blenderRecipeCooldowns[rName] = nil
            task.wait(0.25)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            return "restart"
          elseif ctx and ctx.cancelled then
            return "restart"
          end
          -- C5 fix: per-recipe backoff instead of global return so subsequent unlocked recipes are still attempted
          session.blenderRecipeCooldowns[rName] = os.clock() + 120
        end
      end
    end
    return nil
  end

  local function tryQuestSpecialSteps(ctx, tel, st, stats, cfg, questNeeds)
    if type(questNeeds) ~= "table" then
      return nil
    end
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes

    -- 1. Active Quest: Donate To Wind Shrine
    if #(questNeeds.donate or {}) > 0 and tel.beeCount >= 35 and os.clock() >= (session.questShrineNextWake or 0) then
      local lastShrine = stats.SystemTimes and tonumber(stats.SystemTimes.WindShrine)
      if not (lastShrine and (os.time() - lastShrine) < 3600) then
        local npcsFolder = workspace and workspace:FindFirstChild("NPCs")
        local shrineObj = npcsFolder and npcsFolder:FindFirstChild("Wind Shrine")
        local shrinePlat = shrineObj and shrineObj:FindFirstChild("Platform")
        if shrinePlat and Atlas.Events and Atlas.Events.WindShrineDonation and Atlas.Events.WindShrineTrigger then
          for _, need in ipairs(questNeeds.donate) do
            local dItem, dAmt = nil, 0
            local function isSafeDonateItem(k, isExplicitQuest)
              if not k or HARD_FORBIDDEN_DONATE_ITEMS[k] or k == tel.starTreatKey or k == resolveSpiritPetalKey() then
                return false
              end
              if (not isExplicitQuest or not QUEST_EXPLICIT_DONATE_ALLOW[k]) and FORBIDDEN_DONATE_ITEMS[k] then
                return false
              end
              if type(eggTypes) == "table" and type(eggTypes[k]) == "table" and eggTypes[k].DonatableToWindShrine == false then
                return false
              end
              return true
            end
            if need.item then
              local rawKey = tostring(need.item)
              local normKey = (eggs[rawKey] ~= nil) and rawKey or (rawKey:gsub("%s+", ""))
              if isSafeDonateItem(normKey, true) then
                local rsv
                if normKey == "StarJelly" then
                  local hD, profD = H(), P()
                  local mpD, mrD
                  if profD then mpD, mrD = buildMaskRankMap(profD, tel.color) end
                  rsv = (hD and getPetalMissingSJ(hD, tel, stats, {}, mpD, mrD)) or 35
                elseif QUEST_EXPLICIT_DONATE_ALLOW[normKey] then
                  rsv = 0
                else
                  rsv = getIngredientReserve(normKey, tel, st, false, cfg, stats)
                end
                local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[normKey]) or 0) - rsv)
                if avail >= 1 then
                  dItem = normKey
                  dAmt = math.min(avail, math.max(1, tonumber(need.amount) or 1))
                end
              end
            elseif need.tag then
              -- H6 fix: resolve Tag-based Wind Shrine tasks (e.g. "Fruit", "Treat") to real safe inventory items
              local tagPool = (need.tag == "Fruit" or need.tag == "Fruits")
                and { "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry" }
                or SAFE_GENERIC_DONATE
              for _, candKey in ipairs(tagPool) do
                if isSafeDonateItem(candKey) then
                  local def = type(eggTypes) == "table" and eggTypes[candKey]
                  local tagMatch = (type(def) ~= "table" or type(def.Tags) ~= "table") or (def.Tags[need.tag] == true)
                  if tagMatch then
                    local rsv = getIngredientReserve(candKey, tel, st)
                    local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[candKey]) or 0) - rsv)
                    if avail >= 1 then
                      dItem = candKey
                      local cap = (candKey == "Treat") and 100 or 50
                      dAmt = math.min(avail, math.max(1, tonumber(need.amount) or 1), cap)
                      break
                    end
                  end
                end
              end
            else
              for _, candKey in ipairs(SAFE_GENERIC_DONATE) do
                if isSafeDonateItem(candKey) then
                  local rsv = getIngredientReserve(candKey, tel, st)
                  local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[candKey]) or 0) - rsv)
                  if avail >= 1 then
                    dItem = candKey
                    local cap = (candKey == "Treat") and 100 or 50
                    dAmt = math.min(avail, math.max(1, tonumber(need.amount) or 1), cap)
                    break
                  end
                end
              end
            end
            if dItem and dAmt > 0 then
              Atlas.UI.Console.status(nil, "AutoProg: Donating", dAmt .. "x", dItem, "to Wind Shrine for", need.npc or "Quest")
              if Atlas.Movement.WalkTo(ctx, shrinePlat.Position, "Wind Shrine") then
                local okDon, donRes = pcall(Atlas.Events.WindShrineDonation.InvokeServer, Atlas.Events.WindShrineDonation, dItem, dAmt)
                if okDon and donRes then
                  task.wait(0.5)
                  pcall(Atlas.Events.WindShrineTrigger.FireServer, Atlas.Events.WindShrineTrigger)
                  task.wait(0.5)
                  local lootOpts = {
                    origin = shrinePlat.Position,
                    range = 50,
                    loot = true,
                    loot2 = true,
                    ignoreprio = true,
                    ignoreflower = true,
                    ignorefield = true,
                    ignoremask = true,
                    ignoremats = true,
                    ignoreconvert = true,
                    ignoresprinklers = true,
                    ignoreavoidmobs = true,
                    ignorestatus = true,
                  }
                  local lootStart = os.clock()
                  local lastTok = nil
                  while not (ctx and ctx.cancelled) and (os.clock() - lootStart) < 8 and Atlas.Services.RunService.Heartbeat:Wait() do
                    if Atlas.Features and Atlas.Features.SetTaskContext and Atlas.Features.SetTaskContext("windshrine", lootOpts) then
                      lastTok = os.clock()
                    end
                    if lastTok and (os.clock() - lastTok) > 1 then
                      break
                    end
                  end
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  session.questShrineNextWake = os.clock() + 3600
                  logMsg("AutoProg", "Donated " .. dAmt .. "x " .. dItem .. " to Wind Shrine for " .. tostring(need.quest))
                  return "restart"
                end
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                session.questShrineNextWake = os.clock() + 60
                return nil
              elseif ctx and ctx.cancelled then
                return "restart"
              end
              session.questShrineNextWake = os.clock() + 30
              return nil
            end
          end
        end
      end
    end

    -- 2. Active Quest: Use Items (Feed Bees — auto-buy exact needed Treats from Tier 2, bypass fruit gear-reserve for Mother Bear, 2x Bond FavoriteTreat targeting, full-batch single Hive visit!)
    if #(questNeeds.feed or {}) > 0 and os.clock() >= (session.questFeedNextWake or 0) and type(stats.Honeycomb) == "table" then
      local MOTHER_SAFE_FRUITS = {
        Treat = true,
        SunflowerSeed = true,
        Strawberry = true,
        Pineapple = true,
        Blueberry = true,
      }
      local econ = computeEconomyPlan(tel, st, stats, cfg, questNeeds)
      local availT2 = econ.availableT2

      -- Auto-buy missing Treats for Mother Bear / Feed quests from availableT2 (zero arbitrary % or flat cap!)
      local totalTreatNeed = 0
      for _, need in ipairs(questNeeds.feed) do
        if need.item == "Treat" then
          totalTreatNeed = totalTreatNeed + math.max(1, tonumber(need.amount) or 1)
        end
      end
      local ownedTreats = tonumber(eggs.Treat) or 0
      if totalTreatNeed > ownedTreats and availT2 >= 10000 then
        local missingTreats = totalTreatNeed - ownedTreats
        local affordTreats = math.floor(availT2 / 10000)
        local buyT = math.min(missingTreats, affordTreats)
        -- Buy immediately if we can finish the Treat task OR buy a real batch (>= 10)
        if buyT > 0 and ((ownedTreats + buyT) >= totalTreatNeed or buyT >= 10) then
          Atlas.UI.Console.status(nil, "AutoProg: Buying", buyT .. "x Treats (Mother Bear quest)")
          local pRes, bought = purchaseEggPow10(ctx, "Treat", buyT, Atlas.Data.Shops.TreatShop, "Treat Shop", stats)
          if pRes == "cancelled" then
            session.questFeedNextWake = 0
            return "restart"
          elseif pRes then
            eggs = type(stats.Eggs) == "table" and stats.Eggs or eggs
            ownedTreats = tonumber(eggs.Treat) or (ownedTreats + bought)
          end
        end
      end

      local nearHive = isNearHive(35)
      local readyFeeds = {}
      local reservedUsed = {}
      for _, need in ipairs(questNeeds.feed) do
        local fItem = need.item
        if fItem and SAFE_FEED_ITEMS[fItem] then
          -- Mother Bear quests (Star Egg + Star Treat!) are NEVER deadlocked by gear fruit hoards
          local rsv
          if need.npc == "Mother Bear" and MOTHER_SAFE_FRUITS[fItem] then
            rsv = 0
          else
            rsv = getIngredientReserve(fItem, tel, st)
          end
          local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[fItem]) or 0) - rsv - (reservedUsed[fItem] or 0))
          local reqNeed = math.max(1, tonumber(need.amount) or 1)
          local feedAmt = math.min(avail, reqNeed)
          -- Anti-ping-pong: only leave a flower field to feed if we can FINISH the task OR have >= 15 items OR are already at Hive!
          local worthTrip = nearHive or (avail >= reqNeed) or (feedAmt >= 15)
          if feedAmt >= 1 and worthTrip then
            reservedUsed[fItem] = (reservedUsed[fItem] or 0) + feedAmt
            table.insert(readyFeeds, { need = need, item = fItem, amt = feedAmt })
          end
        end
      end

      if #readyFeeds > 0 then
        local qdSnap = Atlas.State and Atlas.State.QuestDirector
        local motherReqs = qdSnap and qdSnap.needs and qdSnap.needs.motherLevelReqs
        local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
        local h = H()

        local function pickBestFeedCell(curHc, fItem)
          local targetLvl = nil
          if type(motherReqs) == "table" and #motherReqs > 0 then
            for _, req in ipairs(motherReqs) do
              local rLvl = tonumber(req.level) or 0
              local rCnt = tonumber(req.count) or 1
              if rLvl > 0 then
                local haveAt = 0
                for _, col in pairs(curHc) do
                  if type(col) == "table" then
                    for _, cell in pairs(col) do
                      if type(cell) == "table" and type(cell.Type) == "string" and (tonumber(cell.Lvl) or 1) >= rLvl then
                        haveAt = haveAt + 1
                      end
                    end
                  end
                end
                if haveAt < rCnt then
                  targetLvl = rLvl
                  break
                end
              end
            end
          end

          local isFruit = (fItem == "Strawberry" or fItem == "Blueberry" or fItem == "SunflowerSeed" or fItem == "Pineapple")
          local bestX, bestY, bestScore = nil, nil, -math.huge
          for xKey, col in pairs(curHc) do
            local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
            if x and type(col) == "table" then
              for yKey, cell in pairs(col) do
                local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                if y and type(cell) == "table" and type(cell.Type) == "string" then
                  local lvl = tonumber(cell.Lvl) or 1
                  local bond = tonumber(cell.Bond) or 0
                  local score = 0
                  if isFruit and type(beeTypes) == "table" then
                    local def = beeTypes[cell.Type]
                    if type(def) == "table" and def.FavoriteTreat == fItem then
                      score = score + 10000 -- 2x Bond + free Gifted chance!
                      if h and type(h.isCellGifted) == "function" and not h.isCellGifted(cell) then
                        score = score + 500
                      end
                    end
                  end
                  if targetLvl and lvl < targetLvl then
                    -- Push the bee closest to targetLvl (2-birds-1-stone for Mother Bear!)
                    score = score + 2000 + lvl * 100 + math.min(99, bond / 100000)
                  else
                    -- Otherwise prefer lowest-level bee
                    score = score + (50 - lvl) * 10
                  end
                  if score > bestScore then
                    bestScore = score
                    bestX, bestY = x, y
                  end
                end
              end
            end
          end
          return bestX, bestY
        end

        local spawnPosVal = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
        local hivePos = spawnPosVal and spawnPosVal.Value and spawnPosVal.Value.Position
        local testX, testY = pickBestFeedCell(stats.Honeycomb, readyFeeds[1].item)
        if testX and testY and hivePos and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg then
          local atHive = isNearHive(14) or Atlas.Movement.WalkTo(ctx, hivePos, "Hive")
          if atHive then
            if Atlas.Movement and Atlas.Movement.SafeMove then
              pcall(Atlas.Movement.SafeMove, 0, 0)
            end
            task.wait(0.15)
            local fedCount = 0
            for _, rf in ipairs(readyFeeds) do
              local remAmt = rf.amt
              while remAmt > 0 do
                if ctx and ctx.cancelled then
                  return "restart"
                end
                local fx, fy = pickBestFeedCell(stats.Honeycomb, rf.item)
                if not (fx and fy) then break end
                local chunk = math.min(remAmt, 1000)
                local sinceFeed = os.clock() - (session._lastDirectFeedAt or 0)
                if sinceFeed < 0.36 then
                  task.wait(0.36 - sinceFeed)
                end
                if ctx and ctx.cancelled then
                  return "restart"
                end
                Atlas.UI.Console.status(nil, "AutoProg: Feeding", chunk .. "x", rf.item, "for", rf.need.npc or "Quest")
                local okCall, remCount, okFeed, newHc, newDisc, newUses =
                  pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, fx, fy, rf.item, chunk, false)
                session._lastDirectFeedAt = os.clock()
                if not (okCall and okFeed) and not (ctx and ctx.cancelled) then
                  task.wait(0.45)
                  if ctx and ctx.cancelled then return "restart" end
                  okCall, remCount, okFeed, newHc, newDisc, newUses =
                    pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, fx, fy, rf.item, chunk, false)
                  session._lastDirectFeedAt = os.clock()
                end
                if okCall and okFeed then
                  fedCount = fedCount + 1
                  remAmt = remAmt - chunk
                  if stats.Eggs and remCount ~= nil then stats.Eggs[rf.item] = remCount end
                  if type(newHc) == "table" then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if stats.Totals and newUses then stats.Totals.EggUses = newUses end
                  logMsg("AutoProg", "Fed " .. chunk .. "x " .. rf.item .. " for " .. tostring(rf.need.quest))
                else
                  break
                end
              end
            end
            if fedCount > 0 then
              pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              session.questFeedNextWake = os.clock() + 30
              return "restart"
            end
            session.questFeedNextWake = os.clock() + 60
            return nil
          elseif ctx and ctx.cancelled then
            return "restart"
          end
          session.questFeedNextWake = os.clock() + 30
          return nil
        end
      end
    end

    return nil
  end

  local function computeAutoTicketPolicy(tel, st, eventGoal, stats, cfg)
    if cfg and cfg.buy_cheap_tickets == false then
      return nil
    end
    if not eventGoal or eventGoal.kind == "Claimer" or (tel.tickets or 0) >= (eventGoal.cost or 9999) then
      return nil
    end
    if (tel.beeCount or 0) < 10 or (st and st.gearSprint == true) then
      return nil
    end
    if eventGoal.kind == "TicketItem" and (tel.beeCount or 0) < 25 then
      return nil
    end
    local econ = computeEconomyPlan(tel, st, stats or {}, cfg or getCfg(), nil, eventGoal)
    local availT3 = econ.availableT3
    if availT3 <= 0 then
      return nil
    end

    -- Dynamic marginal ROI valuation: compare live Ticket price against account's real economic scale (next slot / gear / income)
    local remTickets = math.max(1, (eventGoal.cost or 500) - (tel.tickets or 0))
    local urgencyMult = 0.08
    if eventGoal.kind == "TicketBee" and (eventGoal.bee == "Tabby" or eventGoal.bee == "Photon") then
      urgencyMult = 0.25
    elseif eventGoal.kind == "TicketBee" then
      urgencyMult = 0.14
    elseif eventGoal.kind == "TicketItem" then
      urgencyMult = 0.12
    end
    local scaleCost = math.max(econ.scaleCost or 500000, availT3)
    local maxSinglePrice = math.min(availT3, (scaleCost * urgencyMult) / math.max(1, math.min(remTickets, 25)))
    if econ.slotCost and econ.slotCost > 0 then
      maxSinglePrice = math.min(maxSinglePrice, econ.slotCost * urgencyMult)
    end
    if maxSinglePrice <= 0 then
      return nil
    end

    return {
      freeHoney = availT3,
      budgetPct = 1.0,
      maxSinglePrice = maxSinglePrice,
      slotCost = econ.slotCost,
    }
  end
  AutoProg.ComputeAutoTicketPolicy = computeAutoTicketPolicy

  local function tryBuyCheapTicket(ctx, tel, st, eventGoal, stats, cfg)
    if os.clock() < (session.ticketNextWake or 0) then
      return nil
    end
    local policy = computeAutoTicketPolicy(tel, st, eventGoal, stats, cfg)
    if not policy then
      return nil
    end
    local freeHoney = policy.freeHoney
    local pct = policy.budgetPct
    local maxSinglePrice = policy.maxSinglePrice
    if session.ticketLastFreeHoney == nil then
      session.ticketLastFreeHoney = freeHoney
      session.ticketBudget = freeHoney * pct
    elseif freeHoney > session.ticketLastFreeHoney then
      session.ticketBudget = math.min(freeHoney * pct, (session.ticketBudget or 0) + (freeHoney - session.ticketLastFreeHoney) * pct)
      session.ticketLastFreeHoney = freeHoney
    elseif freeHoney < session.ticketLastFreeHoney then
      session.ticketLastFreeHoney = freeHoney
      session.ticketBudget = math.min(session.ticketBudget or 0, freeHoney * pct)
    end
    if freeHoney <= 0 or (session.ticketBudget or 0) <= 0 then
      session.ticketNextWake = os.clock() + 30
      return nil
    end

    local ticketPkg = { Category = "Eggs", Type = "Ticket", Amount = 1 }
    local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, ticketPkg, stats)
    local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
    local price = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or nil
    if price and price > 0 and freeHoney >= price and price <= maxSinglePrice and price <= (session.ticketBudget or 0) then
      local dest = Atlas.Data.Shops.EventShop or Vector3.new(-230, 16, 400)
      Atlas.UI.Console.status(nil, "AutoProg: Buying cheap Tickets (" .. Atlas.Utils.FormatNumber(price) .. "+)")
      if Atlas.Movement.WalkTo(ctx, dest, "Ticket Shop") then
        local maxIter = math.min(math.max(1, (eventGoal.cost or 0) - tel.tickets), 50)
        local bought = 0
        local spent = 0
        for _ = 1, maxIter do
          if ctx and ctx.cancelled then
            break
          end
          local okCur, curRaw = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, ticketPkg, stats)
          local curEntry = (okCur and type(curRaw) == "table") and (curRaw[1] or curRaw) or nil
          local curPrice = (type(curEntry) == "table" and tonumber(curEntry.Amount)) or nil
          if not curPrice or curPrice <= 0 or curPrice > maxSinglePrice or (spent + curPrice) > (session.ticketBudget or 0) or (spent + curPrice) > freeHoney then
            break
          end
          task.wait(0.15)
          local pkgEv = Atlas.Events and Atlas.Events.ItemPackageEvent
          local okBuy, buyRes = pkgEv and pkgEv.InvokeServer and pcall(pkgEv.InvokeServer, pkgEv, "Purchase", ticketPkg)
          if okBuy and buyRes then
            bought = bought + 1
            spent = spent + curPrice
            task.wait(0.15)
            local okFr, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            if okFr and type(fresh) == "table" then
              stats = fresh
            end
          else
            break
          end
        end
        session.ticketBudget = math.max(0, (session.ticketBudget or 0) - spent)
        session.ticketLastFreeHoney = math.max(0, freeHoney - spent)
        if bought > 0 then
          session.ticketNextWake = os.clock() + 30
          logMsg("AutoProg", "Bought " .. bought .. " Ticket(s) (" .. Atlas.Utils.FormatNumber(spent) .. ")")
          return "restart"
        elseif ctx and ctx.cancelled then
          session.ticketNextWake = os.clock() + 1
          return "restart"
        end
      elseif ctx and ctx.cancelled then
        session.ticketNextWake = os.clock() + 1
        return "restart"
      end
    end
    session.ticketNextWake = os.clock() + 30
    return nil
  end

  -- === Beequip Auto-Management (protocol observed live: BeequipEvent via Events.ClientCall) ===
  -- Payloads: Keep/MoveToCase/Unequip/Store/Discard = { BeequipIDs = IDs }, Equip = { BeequipIDs = IDs, X = x, Y = y }
  local tryManageBeequips
  do
    local RARITY_BASE = { Mythic = 50, Legendary = 38, Epic = 28, Rare = 20, Common = 12 }
    local BEE_RARITY_RANK = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5, Event = 6 }
    -- H7 fix: aligned strictly with live BeequipTypes (modals.lua:614-656)
    local BLUE_META = {
      Pinecone = 45, ["Festive Wreath"] = 38, ["Reindeer Antlers"] = 36, Beret = 35, ["Candy Ring"] = 35,
      ["Camphor Lip Balm"] = 32, ["Elf Cap"] = 30, ["Bubble Light"] = 30, Whistle = 28, ["Snow Tiara"] = 28,
      ["Beesmas Tree Hat"] = 26, Kazoo = 25, ["Charm Bracelet"] = 24, ["Toy Horn"] = 24,
      ["Paper Angel"] = 20, Icicles = 18, ["Bead Lizard"] = 16, ["Smiley Sticker"] = 16, Paperclip = 15,
      Sweatband = 15, Snowglobe = 15, Lei = 14, Thimble = 10, Bandage = 10, ["Bottle Cap"] = 10,
    }
    local RED_META = {
      ["Demon Talisman"] = 42, Poinsettia = 40, ["Toy Horn"] = 38, ["Festive Wreath"] = 38,
      ["Electric Candle"] = 35, ["Rose Headband"] = 35, ["Pink Shades"] = 34, ["Toy Drum"] = 32,
      ["Pink Eraser"] = 30, ["Autumn Sunhat"] = 28, Whistle = 28, Kazoo = 25, Thumbtack = 24,
      ["Charm Bracelet"] = 24, ["Lump Of Coal"] = 24, ["Warm Scarf"] = 22, ["Beesmas Top"] = 20,
      ["Camo Bandana"] = 18, ["Bang Snap"] = 16, ["Smiley Sticker"] = 16, Sweatband = 15,
      Thimble = 10, Bandage = 10,
    }

    local function idsKey(ids)
      if type(ids) ~= "table" or #ids < 1 then
        return nil
      end
      local parts = {}
      for i, v in ipairs(ids) do
        parts[i] = tostring(v)
      end
      return table.concat(parts, "_")
    end

    local function typeDefOf(name)
      local defs = Atlas.Modules and Atlas.Modules.BeequipTypes
      local def = type(defs) == "table" and defs[name] or nil
      return type(def) == "table" and def or nil
    end

    local function maxPerBee()
      local m = Atlas.GameModules and Atlas.GameModules.BeequipsMod
      return (type(m) == "table" and tonumber(m.MAX_PER_BEE)) or 1
    end

    local function forEachBee(stats, fn)
      if type(stats.Honeycomb) ~= "table" then
        return
      end
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              fn(x, y, cell)
            end
          end
        end
      end
    end

    local function beeIsGifted(cell)
      local h = H()
      if h and type(h.isCellGifted) == "function" then
        local ok, res = pcall(h.isCellGifted, cell)
        if ok then
          return res == true
        end
      end
      local tr = cell.Traits
      if type(tr) == "table" then
        if tr.Gifted == true then
          return true
        end
        for _, v in ipairs(tr) do
          if v == "Gifted" then
            return true
          end
        end
      end
      return false
    end

    local function listHas(list, value)
      if type(list) ~= "table" then
        return false
      end
      for _, v in ipairs(list) do
        if v == value then
          return true
        end
      end
      return false
    end

    local function resolveCaseEntryFile(entry, stats)
      if type(entry) ~= "table" or not idsKey(entry.IDs) then
        return nil
      end
      if type(entry.File) == "table" then
        return entry.File
      end
      local bx, by = tonumber(entry.BX), tonumber(entry.BY)
      if bx and by and type(stats.Honeycomb) == "table" then
        local col = stats.Honeycomb["x" .. bx]
        local cell = type(col) == "table" and col["y" .. by] or nil
        if type(cell) == "table" and type(cell.Equips) == "table" then
          local want = idsKey(entry.IDs)
          for _, eq in ipairs(cell.Equips) do
            if type(eq) == "table" and idsKey(eq.IDs) == want then
              return eq
            end
          end
        end
      end
      local ce = Atlas.GameModules and Atlas.GameModules.BeequipCaseEntry
      if type(ce) == "table" and type(ce.FromData) == "function" then
        local ok, obj = pcall(ce.FromData, entry)
        if ok and type(obj) == "table" and type(obj.FetchBeequip) == "function" then
          local ok2, f = pcall(obj.FetchBeequip, obj, stats, false)
          if ok2 and type(f) == "table" then
            return f
          end
        end
      end
      return nil
    end

    function AutoProg.ScoreBeequip(bqFile, typeDef, hiveColor)
      if type(bqFile) ~= "table" or type(typeDef) ~= "table" or typeDef.Unready == true or not idsKey(bqFile.IDs) then
        return -1
      end
      local score = RARITY_BASE[typeDef.Rarity] or 12
      score = score + (tonumber(bqFile.Q) or 0) * 20
      score = score + (type(bqFile.W) == "table" and #bqFile.W or 0) * 2
      if type(typeDef.HiveBonuses) == "table" and next(typeDef.HiveBonuses) ~= nil then
        score = score + 12
      end
      local meta = (hiveColor == "Red") and RED_META or BLUE_META
      score = score + (meta[bqFile.T] or (type(typeDef.DisplayName) == "string" and meta[typeDef.DisplayName]) or 0)
      return score
    end

    -- Native check order: typeDef:CheckReqs(beeCell) (used by HoneycombTools.BuildBeequipEquipEditor),
    -- then BeequipFile:BeeFileMeetsReqs(beeCell), then a conservative pure fallback.
    function AutoProg.BeeMeetsBeequipReqs(typeName, typeDef, beeCell, bqFile)
      if type(beeCell) ~= "table" or type(beeCell.Type) ~= "string" or type(typeDef) ~= "table" then
        return false
      end
      if type(typeDef.CheckReqs) == "function" then
        local okR, res = pcall(typeDef.CheckReqs, typeDef, beeCell)
        if okR and type(res) == "boolean" then
          return res
        end
      end
      local btm = Atlas.GameModules and Atlas.GameModules.BeequipTypesMod
      if type(btm) == "table" and type(btm.Get) == "function" then
        local okG, def2 = pcall(btm.Get, typeName)
        if okG and type(def2) == "table" and type(def2.CheckReqs) == "function" then
          local okR, res = pcall(def2.CheckReqs, def2, beeCell)
          if okR and type(res) == "boolean" then
            return res
          end
        end
      end
      local bf = Atlas.GameModules and Atlas.GameModules.BeequipFile
      if type(bqFile) == "table" and type(bf) == "table" and type(bf.FromData) == "function" then
        local okF, obj = pcall(bf.FromData, bqFile)
        if okF and type(obj) == "table" and type(obj.BeeFileMeetsReqs) == "function" then
          local okR, res = pcall(obj.BeeFileMeetsReqs, obj, beeCell)
          if okR and type(res) == "boolean" then
            return res
          end
        end
      end
      local reqs = typeDef.Requirements
      if type(reqs) ~= "table" then
        return true
      end
      if reqs.Lvl ~= nil and (tonumber(beeCell.Lvl) or 1) < (tonumber(reqs.Lvl) or 0) then
        return false
      end
      if reqs.Types ~= nil and not listHas(reqs.Types, beeCell.Type) then
        return false
      end
      local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
      local bt = type(beeTypes) == "table" and beeTypes[beeCell.Type] or nil
      if reqs.Color ~= nil and not (type(bt) == "table" and bt.ColorType == reqs.Color) then
        return false
      end
      if reqs.Rarities ~= nil and not (type(bt) == "table" and listHas(reqs.Rarities, bt.Rarity)) then
        return false
      end
      if reqs.Gifted == true and not beeIsGifted(beeCell) then
        return false
      end
      if reqs.Mutation ~= nil then
        if reqs.Mutation == true then
          if type(beeCell.Mutas) ~= "table" or next(beeCell.Mutas) == nil then
            return false
          end
        else
          return false
        end
      end
      if reqs.MutationGroup ~= nil or reqs.AbilityTags ~= nil then
        return false
      end
      return true
    end

    local function findBestBee(stats, typeName, typeDef, bqFile, allowKey)
      local reqs = type(typeDef.Requirements) == "table" and typeDef.Requirements or {}
      local restricted = reqs.Types ~= nil or reqs.Gifted ~= nil or reqs.Mutation ~= nil
      local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
      local limit = maxPerBee()
      local bestKey, bx, by, bType = nil, nil, nil, nil
      forEachBee(stats, function(x, y, cell)
        local k = x .. "," .. y
        local equips = cell.Equips
        local free = (k == allowKey) or type(equips) ~= "table" or #equips < limit
        if free and AutoProg.BeeMeetsBeequipReqs(typeName, typeDef, cell, bqFile) then
          local lvl = tonumber(cell.Lvl) or 1
          local key
          if restricted then
            key = -lvl * 1000 + x * 10 + y
          else
            local bt = type(beeTypes) == "table" and beeTypes[cell.Type] or nil
            local rank = BEE_RARITY_RANK[type(bt) == "table" and bt.Rarity or ""] or 3
            key = rank * 1000000 + (beeIsGifted(cell) and 100000 or 0) - lvl * 1000 + x * 10 + y
          end
          if bestKey == nil or key < bestKey then
            bestKey, bx, by, bType = key, x, y, cell.Type
          end
        end
      end)
      if bx then
        return bx, by, bType
      end
      return nil
    end

    local function describeBeequipLocation(stats, key)
      local bq = type(stats) == "table" and stats.Beequips or nil
      if type(bq) ~= "table" or not key then
        return "unknown"
      end
      for _, section in ipairs({ "Inbox", "Storage", "Permanents" }) do
        if type(bq[section]) == "table" then
          for _, f in ipairs(bq[section]) do
            if type(f) == "table" and idsKey(f.IDs) == key then
              return section
            end
          end
        end
      end
      if type(bq.Case) == "table" then
        for _, e in ipairs(bq.Case) do
          if type(e) == "table" and idsKey(e.IDs) == key then
            if e.BX ~= nil and e.BY ~= nil then
              return "Case:" .. tostring(e.BX) .. "," .. tostring(e.BY)
            end
            return "Case:unequipped"
          end
        end
      end
      return "missing"
    end

    function AutoProg.PlanBeequipAction(stats, hiveColor, nowClock, cooldowns)
      if type(stats) ~= "table" or type(stats.Beequips) ~= "table" then
        return nil
      end
      cooldowns = cooldowns or {}
      local bq = stats.Beequips
      local inbox = type(bq.Inbox) == "table" and bq.Inbox or {}
      local storage = type(bq.Storage) == "table" and bq.Storage or {}
      local permanents = type(bq.Permanents) == "table" and bq.Permanents or {}
      local storageSize = tonumber(bq.StorageSize) or 10
      local storageHasSpace = #storage < storageSize

      local function info(file, source)
        if type(file) ~= "table" or type(file.T) ~= "string" then
          return nil
        end
        local key = idsKey(file.IDs)
        local def = typeDefOf(file.T)
        if not key or not def then
          return nil
        end
        return {
          file = file, def = def, T = file.T, key = key, ids = file.IDs, source = source,
          name = def.DisplayName or file.T,
          score = AutoProg.ScoreBeequip(file, def, hiveColor),
        }
      end
      local function cooled(i)
        return (tonumber(cooldowns[i.key]) or 0) > nowClock
      end
      local function plan(action, i, extra)
        local p = { action = action, ids = i.ids, idKey = i.key, name = i.name, typeName = i.T }
        if extra then
          for k, v in pairs(extra) do
            p[k] = v
          end
        end
        return p
      end

      -- P0: compute best Inbox candidate (defer taking the very last free Storage slot until Case Store checks run, preventing Inbox shredding!)
      local worstNonPermStorage = nil
      if not storageHasSpace then
        for _, f in ipairs(storage) do
          local i = info(f, "Storage")
          if i and not cooled(i) and i.def.Permanent ~= true then
            if not worstNonPermStorage or i.score < worstNonPermStorage.score then
              worstNonPermStorage = i
            end
          end
        end
      end
      local bestInbox = nil
      if #inbox > 0 then
        for _, f in ipairs(inbox) do
          local i = info(f, "Inbox")
          if i and i.score >= 0 and not cooled(i) and (not bestInbox or i.score > bestInbox.score) then
            bestInbox = i
          end
        end
      end

      local caseSize = tonumber(bq.CaseSize) or 0
      if caseSize <= 0 then
        if bestInbox then
          if storageHasSpace then
            return plan("Keep", bestInbox)
          elseif worstNonPermStorage and bestInbox.score >= worstNonPermStorage.score + 15 then
            return plan("Discard", worstNonPermStorage)
          end
        end
        return nil
      end

      if bestInbox and storageHasSpace and (#storage < storageSize - 1) then
        return plan("Keep", bestInbox)
      end

      local caseInfos, occupied = {}, 0
      local equippedByType, inCaseByType = {}, {}
      if type(bq.Case) == "table" then
        for _, entry in ipairs(bq.Case) do
          if type(entry) == "table" and idsKey(entry.IDs) then
            occupied = occupied + 1
            local file = resolveCaseEntryFile(entry, stats)
            local i = file and info(file, "Case") or nil
            if i then
              i.ids = entry.IDs
              i.key = idsKey(entry.IDs)
              i.equipped = entry.BX ~= nil and entry.BY ~= nil
              i.cellKey = i.equipped and (tostring(entry.BX) .. "," .. tostring(entry.BY)) or nil
              table.insert(caseInfos, i)
              inCaseByType[i.T] = (inCaseByType[i.T] or 0) + 1
              if i.equipped then
                equippedByType[i.T] = (equippedByType[i.T] or 0) + 1
              end
            end
          end
        end
      end

      local candidates = {}
      for _, pair in ipairs({ { storage, "Storage" }, { permanents, "Permanents" } }) do
        for _, f in ipairs(pair[1]) do
          local i = info(f, pair[2])
          if i and i.score >= 0 and not cooled(i) then
            table.insert(candidates, i)
          end
        end
      end
      table.sort(candidates, function(a, b)
        if a.score ~= b.score then
          return a.score > b.score
        end
        return a.key < b.key
      end)

      local function limitOf(i)
        return tonumber(i.def.EquipLimit) or 1
      end
      -- can candidate be moved to Case and equipped, given that `removed` (a Case entry) is leaving the Case
      local function feasible(c, removed, allowKey)
        local inCase = (inCaseByType[c.T] or 0) - ((removed and removed.T == c.T) and 1 or 0)
        if inCase >= limitOf(c) then
          return false
        end
        return findBestBee(stats, c.T, c.def, c.file, allowKey) ~= nil
      end
      -- check whether another already-unequipped Case entry can equip right now with score > c.score - 15 (avoid discarding Storage for nothing)
      local function hasStrongerUnequippedInCase(excludeKey, candScore)
        for _, u in ipairs(caseInfos) do
          if not u.equipped and not cooled(u) and u.key ~= excludeKey and u.score >= 0
            and u.score > candScore - 15
            and (equippedByType[u.T] or 0) < limitOf(u)
            and findBestBee(stats, u.T, u.def, u.file, nil) ~= nil then
            return true
          end
        end
        return false
      end

      -- Dead-Store: store dead unequipped entries (when Case is full OR that type is at EquipLimit) to immediately open a slot
      for _, i in ipairs(caseInfos) do
        if not i.equipped and not cooled(i)
          and (occupied >= caseSize or (inCaseByType[i.T] or 0) >= limitOf(i))
          and (storageHasSpace or i.def.Permanent == true) then
          local dead = (equippedByType[i.T] or 0) >= limitOf(i)
            or findBestBee(stats, i.T, i.def, i.file, nil) == nil
          if dead then
            for _, c in ipairs(candidates) do
              if feasible(c, i, nil) then
                return plan("Store", i)
              end
            end
          end
        end
      end

      -- P2b: same-type upgrade swap (both full & partial Case, BEFORE global worst swap and P1)
      -- Only triggers when candidate c is actually blocked (full Case, EquipLimit reached, or no free eligible bee)
      -- Never discards Storage before Unequip, and never discards when Store is unnecessary (partial Case + under EquipLimit)
      for _, c in ipairs(candidates) do
        local canDirectMove = (occupied < caseSize) and feasible(c, nil, nil)
        if not canDirectMove then
          local weakestSame = nil
          for _, ex in ipairs(caseInfos) do
            if ex.T == c.T and not cooled(ex) and ex.score >= 0
              and c.score >= ex.score + 15
              and feasible(c, ex, ex.cellKey) then
              if not weakestSame or ex.score < weakestSame.score or (ex.score == weakestSame.score and not ex.equipped and weakestSame.equipped) then
                weakestSame = ex
              end
            end
          end
          if weakestSame then
            local needStore = (occupied >= caseSize) or ((inCaseByType[c.T] or 0) >= limitOf(c))
            local canStoreNow = storageHasSpace or weakestSame.def.Permanent == true
            local canFreeForStore = (not canStoreNow) and (worstNonPermStorage ~= nil)
              and (worstNonPermStorage.key ~= c.key)
              and (c.score >= worstNonPermStorage.score + 15)
            if weakestSame.equipped then
              if (not needStore) or canStoreNow or canFreeForStore then
                return plan("Unequip", weakestSame)
              end
            elseif needStore then
              if canStoreNow then
                return plan("Store", weakestSame)
              elseif canFreeForStore and not hasStrongerUnequippedInCase(weakestSame.key, c.score) then
                return plan("Discard", worstNonPermStorage)
              end
            end
          end
        end
      end

      if occupied >= caseSize then
        -- Full Case: swap globally weakest entry for a clearly stronger cross-type candidate (Unequip before Discard)
        local worst = nil
        for _, i in ipairs(caseInfos) do
          if not cooled(i) and i.score >= 0 then
            if not worst or i.score < worst.score or (i.score == worst.score and not i.equipped and worst.equipped) then
              worst = i
            end
          end
        end
        if worst then
          for _, c in ipairs(candidates) do
            if c.score >= worst.score + 15 then
              if feasible(c, worst, worst.cellKey) then
                local canStoreNow = storageHasSpace or worst.def.Permanent == true
                local canFreeForStore = (not canStoreNow) and (worstNonPermStorage ~= nil)
                  and (worstNonPermStorage.key ~= c.key)
                  and (c.score >= worstNonPermStorage.score + 15)
                if worst.equipped then
                  if canStoreNow or canFreeForStore then
                    return plan("Unequip", worst)
                  end
                else
                  if canStoreNow then
                    return plan("Store", worst)
                  elseif canFreeForStore and not hasStrongerUnequippedInCase(worst.key, c.score) then
                    -- H7 fix: free 1 Storage slot right before Store so the stronger upgrade can move into Case
                    return plan("Discard", worstNonPermStorage)
                  end
                end
              end
            else
              break
            end
          end
        end
      end

      -- Deferred P0: no pending Case Store needed the last Storage slot -> claim Inbox item now
      if bestInbox then
        if storageHasSpace then
          return plan("Keep", bestInbox)
        elseif worstNonPermStorage and bestInbox.score >= worstNonPermStorage.score + 15 then
          return plan("Discard", worstNonPermStorage)
        end
      end

      -- P1: equip unequipped Case entries (if Case has open slots and a strictly stronger candidate can move in directly, move it first to prevent Unequip<->Equip livelock)
      local unequipped = {}
      for _, i in ipairs(caseInfos) do
        if not i.equipped and i.score >= 0 and not cooled(i) then
          table.insert(unequipped, i)
        end
      end
      table.sort(unequipped, function(a, b)
        if a.score ~= b.score then
          return a.score > b.score
        end
        return a.key < b.key
      end)
      for _, i in ipairs(unequipped) do
        if (equippedByType[i.T] or 0) < limitOf(i) then
          local bx, by, beeType = findBestBee(stats, i.T, i.def, i.file, nil)
          if bx then
            if occupied < caseSize then
              for _, c in ipairs(candidates) do
                if c.score >= i.score + 15 then
                  if feasible(c, nil, nil) then
                    return plan("MoveToCase", c)
                  end
                else
                  break
                end
              end
            end
            return plan("Equip", i, { x = bx, y = by, beeType = beeType })
          end
        end
      end

      -- P2: fill an open Case slot
      if occupied < caseSize then
        for _, c in ipairs(candidates) do
          if feasible(c, nil, nil) then
            return plan("MoveToCase", c)
          end
        end
      end
      return nil
    end

    tryManageBeequips = function(ctx, tel, stats, cfg)
      if cfg.auto_beequips ~= true or os.clock() < (session.beequipNextWake or 0) then
        return nil
      end
      if (ctx and ctx.cancelled) or type(stats) ~= "table" or type(stats.Beequips) ~= "table" then
        return nil
      end
      if session.pendingBeequipVerify then
        local pv = session.pendingBeequipVerify
        session.pendingBeequipVerify = nil
        local pvAfter = describeBeequipLocation(stats, pv.idKey)
        if pvAfter ~= pv.before then
          session.beequipFailCounts[pv.idKey] = nil
          session.beequipCooldowns[pv.idKey] = nil
          session.beequipNextWake = os.clock() + 1.5
          logMsg("AutoProg", "Beequip " .. pv.action .. " " .. tostring(pv.name) .. ": " .. pv.before .. " -> " .. pvAfter)
          return "restart"
        end
        local fails = (session.beequipFailCounts[pv.idKey] or 0) + 1
        session.beequipFailCounts[pv.idKey] = fails
        local backoff = (fails == 1 and 30) or (fails == 2 and 120) or 600
        session.beequipCooldowns[pv.idKey] = (pv.at or os.clock()) + backoff
        session.beequipNextWake = os.clock() + 2
        logMsg("AutoProg", "Beequip " .. pv.action .. " " .. tostring(pv.name) .. " had no effect (backoff " .. backoff .. "s)")
        return nil
      end
      local ev = Atlas.Events and Atlas.Events.BeequipEvent
      if not ev then
        session.beequipNextWake = os.clock() + 30
        return nil
      end
      local plan = AutoProg.PlanBeequipAction(stats, tel.color, os.clock(), session.beequipCooldowns)
      if not plan then
        session.beequipNextWake = os.clock() + 15
        return nil
      end
      local before = describeBeequipLocation(stats, plan.idKey)
      local payload = { BeequipIDs = plan.ids }
      if plan.action == "Equip" then
        payload.X = plan.x
        payload.Y = plan.y
      end
      Atlas.UI.Console.status(nil, "AutoProg: Beequip", plan.action, tostring(plan.name))
      pcall(ev.FireServer, ev, plan.action, payload)

      task.wait(0.2)
      local okG, got = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      local fresh = (okG and type(got) == "table") and got or stats
      local after = describeBeequipLocation(fresh, plan.idKey)

      if after ~= before then
        session.pendingBeequipVerify = nil
        session.beequipFailCounts[plan.idKey] = nil
        session.beequipCooldowns[plan.idKey] = nil
        session.beequipNextWake = os.clock() + 1.5
        logMsg("AutoProg", "Beequip " .. plan.action .. " " .. tostring(plan.name) .. ": " .. before .. " -> " .. after)
        return "restart"
      end
      session.pendingBeequipVerify = {
        idKey = plan.idKey,
        before = before,
        action = plan.action,
        name = plan.name,
        at = os.clock(),
      }
      session.beequipNextWake = os.clock() + 2
      return nil
    end

    function AutoProg.TryManageBeequips(ctx, tel, stats, cfg)
      return tryManageBeequips(ctx, tel, stats, cfg)
    end
  end

  -- === Live UI Dashboard Updater ===

  local function fmtNum(n)
    if Atlas.Utils and Atlas.Utils.FormatNumber then
      return Atlas.Utils.FormatNumber(math.max(0, math.floor(tonumber(n) or 0)))
    end
    return tostring(math.max(0, math.floor(tonumber(n) or 0)))
  end

  local function fmtEta(sec)
    if type(sec) ~= "number" or sec <= 0 or sec ~= sec or sec == math.huge then
      return nil
    end
    if sec < 60 then
      return "<1m"
    elseif sec < 3600 then
      return tostring(math.floor(sec / 60 + 0.5)) .. "m"
    elseif sec < 86400 then
      local h = math.floor(sec / 3600)
      local m = math.floor((sec % 3600) / 60)
      return string.format("%dh %dm", h, m)
    else
      return string.format("%.1fd", sec / 86400)
    end
  end

  local DIRECTOR_BADGES = {
    ZONE_RUSH     = { text = "ZONE RUSH",     bg = Color3.fromRGB(16, 46, 70),  fg = Color3.fromRGB(56, 189, 248) },
    HONEY_SPRINT  = { text = "HONEY SPRINT",  bg = Color3.fromRGB(54, 38, 16),  fg = Color3.fromRGB(251, 191, 36) },
    MAT_HARVEST   = { text = "MAT HARVEST",   bg = Color3.fromRGB(40, 26, 68),  fg = Color3.fromRGB(192, 132, 252) },
    QUEST_SYNERGY = { text = "QUEST SYNERGY", bg = Color3.fromRGB(16, 48, 38),  fg = Color3.fromRGB(52, 211, 153) },
    GIFTED_SSA    = { text = "GIFTED SSA",    bg = Color3.fromRGB(54, 42, 16),  fg = Color3.fromRGB(255, 206, 92) },
    HIVE_BUILD    = { text = "HIVE BUILD",    bg = Color3.fromRGB(22, 42, 74),  fg = Color3.fromRGB(96, 165, 250) },
    GOAL_FARM     = { text = "COMPLETE",      bg = Color3.fromRGB(16, 48, 38),  fg = Color3.fromRGB(52, 211, 153) },
    GOAL_STOP     = { text = "COMPLETE",      bg = Color3.fromRGB(16, 48, 38),  fg = Color3.fromRGB(52, 211, 153) },
  }

  local function buildLivePurpose(tel, st, cfg, desired, reservedHoney, slotCostNum, eventGoal)
    local isOn = (cfg.enabled == true)
    local lastAct = session.lastAction or (Atlas.State and Atlas.State.LastAutoProgAction) or "—"
    if not isOn then
      return {
        now = "Idle (Auto Progression OFF)",
        why = "Enable Auto Progression to automate 0→50",
        last = lastAct,
      }
    end
    if Atlas.State and Atlas.State.IsRunning ~= true then
      return {
        now = "Paused (Stop Everything ON)",
        why = "Uncheck Stop Everything on Home tab to resume",
        last = lastAct,
      }
    end

    local dir = Atlas.State and Atlas.State.ProgDirector
    local qd = Atlas.State and Atlas.State.QuestDirector
    local nowTxt = Atlas.State and Atlas.State.LastStatusText
    if type(nowTxt) ~= "string" or nowTxt == "" or nowTxt == "Started" then
      local t1 = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
      if t1 == "convert" then
        nowTxt = "Converting honey at Hive"
      elseif t1 == "sprouts" then
        nowTxt = "Farming Sprout"
      elseif t1 == "mobs" then
        nowTxt = "Clearing Mobs"
      elseif t1 == "autoquest" or t1 == "quests" then
        if qd and qd.bestField and (qd.stackedCount or 0) >= 2 then
          nowTxt = string.format("Multi-Questing %s (%d bears)", tostring(qd.bestField), qd.stackedCount)
        else
          nowTxt = "Working on Bear Quest"
        end
      elseif t1 == "progression" then
        nowTxt = "Running Progression Step"
      elseif desired and desired.autofarm and desired.autofarm.field1 then
        nowTxt = "Farming " .. tostring(desired.autofarm.field1)
      else
        nowTxt = "Active"
      end
    end

    local whyTxt = "Advancing progression"
    if st and tel then
      local ng = st.primaryGear or st.nextGear
      local mode = st.directorMode or "QUEST_SYNERGY"
      local etaStr = fmtEta(st.etaSec)
      local etaTag = etaStr and (" (ETA ~" .. etaStr .. ")") or ""
      if st.goalReached then
        whyTxt = "Goal reached (" .. tostring(cfg.after_goal or "Farm") .. " mode)"
      elseif mode == "ZONE_RUSH" and slotCostNum then
        whyTxt = string.format("Zone Rush — slot #%d (%s Honey)%s", tel.beeCount + 1, fmtNum(slotCostNum), etaTag)
      elseif mode == "HONEY_SPRINT" and ng then
        if ng.canAfford then
          whyTxt = "Honey Sprint — ready to buy " .. ng.itemName
        else
          whyTxt = "Honey Sprint — saving " .. fmtNum(ng.honeyCost) .. " for " .. ng.itemName .. etaTag
        end
      elseif mode == "MAT_HARVEST" and ng then
        local miss = (type(ng.missingSummary) == "table" and #ng.missingSummary > 0) and table.concat(ng.missingSummary, ", ") or "materials"
        whyTxt = "Mat Harvest — need " .. miss .. " for " .. ng.itemName
      elseif mode == "GIFTED_SSA" then
        if tel.discoveredGiftedCount < 40 then
          whyTxt = string.format("Gifted SSA — %d/40 total (%d/%d normal) + Event/Star Jellies", tel.discoveredGiftedCount, tel.discoveredNormalGiftedCount or 0, tel.totalNormalBeeTypes or 29)
        else
          local pass = (tel.color == "Red") and "Scorching Star" or "Pop Star"
          whyTxt = "Gifted SSA — rolling " .. pass .. " (10B)" .. etaTag
        end
      elseif mode == "HIVE_BUILD" then
        whyTxt = string.format("Hive Build — %d/%d bees, Min Lv %.1f/%d (%s)", tel.beeCount, tonumber(cfg.target_bees) or 50, tel.minBeeLevel or 1, tonumber(cfg.target_level) or 12, tostring(tel.color))
      elseif qd and (qd.stackedCount or 0) >= 2 and qd.bestField then
        whyTxt = string.format("Quest Synergy — %s (%s)", tostring(qd.bestField), tostring(qd.reason or ""))
      elseif ng then
        local miss = (type(ng.missingSummary) == "table" and #ng.missingSummary > 0) and table.concat(ng.missingSummary, ", ") or ng.itemName
        whyTxt = "Working toward " .. ng.itemName .. " (" .. miss .. ")" .. etaTag
      elseif desired and desired.autofarm and desired.autofarm.field1 then
        whyTxt = "Farming " .. tostring(desired.autofarm.field1) .. " for Stage " .. tostring(st.stage)
      end
      if dir and (dir.freeHoney or 0) >= 0 and reservedHoney and reservedHoney > 0 then
        whyTxt = whyTxt .. " • Free " .. fmtNum(dir.freeHoney) .. " / Rsv " .. fmtNum(reservedHoney)
      end
    end

    return {
      now = nowTxt,
      why = whyTxt,
      last = lastAct,
    }
  end

  refreshUI = function(customTel, customSt, customSlotText, customDesired, customStats, customEventGoal)
    local cfg = getCfg()
    local tel = customTel
    local st = customSt
    local stats = customStats
    if not tel then
      local okS, fetchedStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okS and type(fetchedStats) == "table" then
        stats = fetchedStats
        local h = H()
        if h and type(h.refreshGates) == "function" and Atlas.State and Atlas.State.Gates and (not Atlas.State.Gates.gates or next(Atlas.State.Gates.gates) == nil) then
          pcall(h.refreshGates, stats)
        end
        tel = AutoProg.CollectTelemetry(stats)
        st = AutoProg.EvaluateState(tel, stats, cfg)
      end
    end

    local isOn = (cfg.enabled == true)
    cachedStatus.statusText = isOn and "Active • Manual config backed up" or "Idle • Manual controls active"

    local uiTheme = Atlas.UI and Atlas.UI.Theme
    local stageRatio = 0
    local badgeTxt = isOn and "ACTIVE" or "IDLE"
    local badgeBg = isOn and (uiTheme and uiTheme.SuccessSoft or Color3.fromRGB(16, 46, 38)) or (uiTheme and uiTheme.BgSurface or Color3.fromRGB(26, 33, 49))
    local badgeFg = isOn and (uiTheme and uiTheme.Success or Color3.fromRGB(52, 211, 153)) or (uiTheme and uiTheme.TextSecondary or Color3.fromRGB(168, 179, 200))

    local goalIconId = (Atlas.UI and Atlas.UI.Icons and Atlas.UI.Icons.Ids and Atlas.UI.Icons.Ids.target) or "rbxassetid://10734977012"
    local goalIconTint = (uiTheme and uiTheme.AccentSoft) or Color3.fromRGB(255, 189, 89)
    local goalBadgeTxt = "0%"
    local goalBadgeBg = (uiTheme and uiTheme.InfoSoft) or Color3.fromRGB(16, 38, 56)
    local goalBadgeFg = (uiTheme and uiTheme.Cyan) or Color3.fromRGB(56, 189, 248)
    local goalFillRatio = 0
    local goalBarLbl = "Honey: 0 / 0"

    local slotFillRatio = 0
    local slotCostNum = nil
    local ticketGoalTxt = "Tickets: —"
    local fieldName = nil
    local desired = customDesired

    if tel and st then
      stageRatio = math.clamp((tonumber(st.stage) or 0) / 8, 0, 1)
      local cleanStage = tostring(st.stageName or "Idle"):gsub("^%d+%.%s*", "")
      cachedStatus.stageText = string.format("Stage %d/8 • %s", tonumber(st.stage) or 0, cleanStage)
      if isOn then
        local bSpec = DIRECTOR_BADGES[st.directorMode or "QUEST_SYNERGY"]
        if bSpec then
          badgeTxt = bSpec.text
          badgeBg = bSpec.bg
          badgeFg = bSpec.fg
        end
      end

      local vicTag = tel.hasVicious and (" • Vic Lv" .. tostring(tel.viciousLevel or 1)) or ""
      cachedStatus.hiveText = string.format("%d/%d Bees • Avg Lv %.1f%s • Gifted %d/40", tel.beeCount, tonumber(cfg.target_bees) or 50, tel.avgBeeLevel, vicTag, tel.discoveredGiftedCount)

      local ledger = computeHoneyLedger(tel, st, stats or {}, cfg)
      local reservedHoney = ledger.reserved

      if type(st.slotCost) == "number" and st.slotCost > 0 then
        slotCostNum = st.slotCost
      elseif type(stats) == "table" and tel.beeCount < st.stageBeeCap and Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
        local pkg = nil
        if tel.beeCount < tel.unlockedSlots then
          pkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
        else
          local slotCfg = Atlas.Data.ShopItems and Atlas.Data.ShopItems.ProgressionConfig and Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage
          if type(slotCfg) == "table" and slotCfg.Category and slotCfg.Type then
            pkg = { Category = slotCfg.Category, Type = slotCfg.Type, Amount = slotCfg.Amount or 1 }
          end
        end
        if pkg then
          local okC, rawC = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
          local cEntry = (okC and type(rawC) == "table") and (rawC[1] or rawC) or nil
          slotCostNum = type(cEntry) == "table" and tonumber(cEntry.Amount) or nil
        end
      end

      if customSlotText then
        cachedStatus.slotText = customSlotText
        slotFillRatio = (slotCostNum and slotCostNum > 0) and math.clamp((tel.honey or 0) / slotCostNum, 0, 1) or 0
      elseif tel.beeCount >= st.stageBeeCap then
        slotFillRatio = 1
        cachedStatus.slotText = (tel.beeCount >= (cfg.target_bees or 50))
          and ("Hive Slots: Complete (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")")
          or ("Hive Slots: Held until Stage 7 (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")")
      elseif slotCostNum then
        slotFillRatio = (slotCostNum > 0) and math.clamp((tel.honey or 0) / slotCostNum, 0, 1) or 1
        local pctS = math.floor(slotFillRatio * 100 + 0.5)
        cachedStatus.slotText = string.format("Slot #%d: %s / %s Honey (%d%%)", tel.beeCount + 1, fmtNum(tel.honey), fmtNum(slotCostNum), pctS)
      else
        cachedStatus.slotText = "Next hive slot: Farming (" .. tel.beeCount .. "/" .. st.stageBeeCap .. ")"
      end

      local evGoal = customEventGoal
      if evGoal == nil and type(stats) == "table" then
        local okEv, resEv = pcall(getNextEventGoal, tel, stats, cfg, st)
        if okEv then evGoal = resEv end
      end
      if evGoal then
        if evGoal.kind == "Claimer" then
          ticketGoalTxt = "Event Goal: Claim " .. tostring(evGoal.bee) .. " Bee (Ready!)"
        else
          local evName = evGoal.bee and (evGoal.bee .. " Bee") or tostring(evGoal.label or "Ticket Item")
          ticketGoalTxt = string.format("Tickets Goal: %s (%d / %dt)", evName, tonumber(tel.tickets) or 0, tonumber(evGoal.cost) or 0)
        end
      else
        ticketGoalTxt = string.format("Tickets: %d (All Event Goals Done)", tonumber(tel.tickets) or 0)
      end

      local goalIconCustom = false
      if st.nextGear then
        local ng = st.nextGear
        goalIconId = "rbxassetid://10734977012"
        goalIconTint = (uiTheme and uiTheme.AccentSoft) or Color3.fromRGB(255, 189, 89)
        cachedStatus.itemText = ng.itemName .. (ng.canAfford and " (Ready)" or "")
        cachedStatus.reqText = ng.reqText
        if ng.canAfford then
          goalBadgeTxt = "READY"
          goalBadgeBg = (uiTheme and uiTheme.SuccessSoft) or Color3.fromRGB(16, 46, 38)
          goalBadgeFg = (uiTheme and uiTheme.Success) or Color3.fromRGB(52, 211, 153)
        else
          goalBadgeTxt = tostring(ng.goalPct or 0) .. "%"
        end
        local hCost = tonumber(ng.honeyCost) or 0
        goalFillRatio = (hCost > 0) and math.clamp((tel.honey or 0) / hCost, 0, 1) or (ng.canAfford and 1 or 0)
        local resTag = (reservedHoney > 0) and (" • Rsv: " .. fmtNum(reservedHoney)) or ""
        local etaS = fmtEta(st.etaSec)
        local etaTag = etaS and (" • ETA " .. etaS) or ""
        goalBarLbl = "Honey: " .. fmtNum(tel.honey) .. " / " .. fmtNum(hCost) .. resTag .. etaTag
      elseif not tel.hasTargetSsaPassive and cfg.auto_amulets then
        local pass = (tel.color == "Red") and "Scorching Star" or "Pop Star"
        goalIconId = "rbxassetid://10709818626"
        goalIconTint = (uiTheme and uiTheme.Warning) or Color3.fromRGB(251, 191, 36)
        goalIconCustom = true
        cachedStatus.itemText = "Supreme Star Amulet (" .. pass .. ")"
        cachedStatus.reqText = string.format("%d/40 Gifted Types • 10B Honey", tel.discoveredGiftedCount)
        local gPct = math.floor(math.clamp(tel.discoveredGiftedCount / 40, 0, 1) * 100 + 0.5)
        goalBadgeTxt = gPct .. "%"
        goalFillRatio = math.clamp((tel.honey or 0) / 10000000000, 0, 1)
        goalBarLbl = "Honey: " .. fmtNum(tel.honey) .. " / 10B" .. (reservedHoney > 0 and (" • Reserved: " .. fmtNum(reservedHoney)) or "")
      else
        goalIconId = "rbxassetid://10709818626"
        goalIconTint = (uiTheme and uiTheme.Cyan) or Color3.fromRGB(56, 189, 248)
        goalIconCustom = true
        cachedStatus.itemText = "Target " .. tostring(tel.color) .. " Hive & Levels"
        cachedStatus.reqText = "Min Lv " .. string.format("%.1f", tel.minBeeLevel) .. "/" .. tostring(cfg.target_level) .. " • Target " .. tostring(tel.color) .. " Hive"
        local lvRatio = math.clamp((tel.minBeeLevel or 0) / math.max(1, tonumber(cfg.target_level) or 12), 0, 1)
        goalFillRatio = lvRatio
        if st.goalReached then
          goalBadgeTxt = "DONE"
          goalBadgeBg = (uiTheme and uiTheme.SuccessSoft) or Color3.fromRGB(16, 46, 38)
          goalBadgeFg = (uiTheme and uiTheme.Success) or Color3.fromRGB(52, 211, 153)
        else
          goalBadgeTxt = math.floor(lvRatio * 100 + 0.5) .. "%"
        end
        goalBarLbl = string.format("Min Level: %.1f / %d", tel.minBeeLevel or 0, tonumber(cfg.target_level) or 12)
      end

      local d = desired or AutoProg.BuildDesiredConfig(tel, st, stats or {}, cfg)
      desired = d
      if Atlas.State then
        Atlas.State.AutoProgDiag = {
          tier = tonumber(st.stage) or 0,
          stageName = tostring(st.stageName or ""),
          directorMode = tostring(st.directorMode or ""),
          nextGoal = (st.nextGear and st.nextGear.itemName) or cachedStatus.itemText,
          canAfford = (st.nextGear and st.nextGear.canAfford == true) or false,
          shopBlocked = (st.nextGear and st.nextGear.shopBlocked == true) or false,
          tickets = tonumber(tel.tickets) or 0,
          honey = tonumber(tel.honey) or 0,
          lastFail = session.lastFailReason,
        }
      end
      local qdNow = Atlas.State and Atlas.State.QuestDirector
      local dirNow = Atlas.State and Atlas.State.ProgDirector
      fieldName = (qdNow and qdNow.bestField) or (d and d.autofarm and d.autofarm.field1)
      -- L3 fix: display real owned mask (tel.bestOwnedMask or "None") instead of unowned default mask
      local ownedMaskTxt = tostring(tel.bestOwnedMask or "None")
      local questBadge
      if d.autoquest.enabled then
        local nStack = qdNow and qdNow.stackedCount or 0
        questBadge = (nStack >= 2)
          and ("<font color=\"#34D399\">" .. tostring(nStack) .. "x Stack</font>")
          or "<font color=\"#34D399\">ON</font>"
      else
        questBadge = "<font color=\"#FBBF24\">OFF</font>"
      end
      local planterBadge = d.planters.enabled and "<font color=\"#34D399\">Active</font>" or "OFF"
      local multStr = (dirNow and type(dirNow.activeMultipliers) == "table" and #dirNow.activeMultipliers > 0)
        and table.concat(dirNow.activeMultipliers, ", ") or "Base"
      cachedStatus.subsystemsText = string.format(
        "<b>%s</b> • Mask: %s\nQuests: %s • Planters: %s\nBoosts: <font color=\"#38BDF8\">%s</font>",
        escRT(fieldName or "None"),
        escRT(ownedMaskTxt),
        questBadge,
        planterBadge,
        escRT(multStr)
      )

      local purpose = buildLivePurpose(tel, st, cfg, d, reservedHoney, slotCostNum, evGoal)
      cachedStatus.nowText = "Now: <font color=\"#38BDF8\">" .. escRT(purpose.now) .. "</font>"
      cachedStatus.whyText = "Why: " .. tostring(purpose.why)
      cachedStatus.lastText = "Last: " .. tostring(purpose.last)
    else
      local purpose = buildLivePurpose(nil, nil, cfg, nil, 0, nil, nil)
      cachedStatus.nowText = "Now: <font color=\"#38BDF8\">" .. escRT(purpose.now) .. "</font>"
      cachedStatus.whyText = "Why: " .. tostring(purpose.why)
      cachedStatus.lastText = "Last: " .. tostring(purpose.last)
    end

    local telemetryText = "Farm: 0/s | Field 0% | Trav 0% | Conv 0% | Stuck 0"
    local effRateStr = "0/s"
    local fPct, tPct, cPct = 0, 0, 0
    do
      local ft = Atlas.State and Atlas.State.FarmTelemetry
      if ft then
        local rate = math.max(0, math.floor((ft.pollenRate or 0) + 0.5))
        local tot = (ft.fieldTime or 0) + (ft.travelTime or 0) + (ft.convertTime or 0)
        if tot > 0 then
          fPct = math.clamp(math.floor((ft.fieldTime or 0) / tot * 100 + 0.5), 0, 100)
          tPct = math.clamp(math.floor((ft.travelTime or 0) / tot * 100 + 0.5), 0, 100 - fPct)
          cPct = math.max(0, 100 - fPct - tPct)
        end
        local aborts = ft.stuckAborts or 0
        local rateStr = (Atlas.Utils and Atlas.Utils.FormatNumber) and Atlas.Utils.FormatNumber(rate) or tostring(rate)
        local hphVal = (st and st.rollingHph) or (session.rollingHph or 0)
        effRateStr = (hphVal and hphVal > 0) and (fmtNum(hphVal) .. "/hr") or (tostring(rateStr) .. "/s")
        telemetryText = string.format("Farm: %s/s | Field %d%% | Trav %d%% | Conv %d%% | Stuck %d", tostring(rateStr), fPct, tPct, cPct, aborts)
      end
      cachedStatus.telemetryText = telemetryText
    end

    local progUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.progression
    if progUI then
      local changed = false
      local function setL(lbl, txt)
        if lbl and lbl.Text ~= txt then
          lbl.Text = txt
          changed = true
        end
      end
      setL(progUI.status, cachedStatus.statusText)
      setL(progUI.stage, cachedStatus.stageText)
      setL(progUI.hive, cachedStatus.hiveText)
      setL(progUI.hiveslot, cachedStatus.slotText)
      setL(progUI.nextitem, cachedStatus.itemText)
      setL(progUI.itemcosts, cachedStatus.reqText)
      setL(progUI.subsystems, cachedStatus.subsystemsText)
      setL(progUI.telemetry, cachedStatus.telemetryText)
      setL(progUI.action_now, cachedStatus.nowText)
      setL(progUI.action_why, cachedStatus.whyText)
      setL(progUI.action_last, cachedStatus.lastText)
      setL(progUI.goal_bar_lbl, goalBarLbl)
      setL(progUI.ticket_goal, ticketGoalTxt)

      if progUI.mode_badge then
        progUI.mode_badge.Text = badgeTxt
        progUI.mode_badge.BackgroundColor3 = badgeBg
        progUI.mode_badge.TextColor3 = badgeFg
        local mbSt = (uiTheme and uiTheme.FindChild) and uiTheme.FindChild(progUI.mode_badge, nil, "UIStroke") or nil
        if isOn then
          pcall(function() progUI.mode_badge:SetAttribute("CustomColor", true) end)
          if mbSt then
            pcall(function() mbSt:SetAttribute("CustomColor", true) end)
            mbSt.Color = badgeFg
          end
        else
          pcall(function() progUI.mode_badge:SetAttribute("CustomColor", nil) end)
          if mbSt then
            pcall(function() mbSt:SetAttribute("CustomColor", nil) end)
            mbSt.Color = (uiTheme and uiTheme.Border) or badgeFg
          end
        end
      end
      if progUI.stage_fill then
        progUI.stage_fill.Size = UDim2.new(stageRatio, 0, 1, 0)
      end
      if progUI.goal_icon then
        progUI.goal_icon.Image = goalIconId
        progUI.goal_icon.ImageColor3 = goalIconTint
        pcall(function() progUI.goal_icon:SetAttribute("CustomColor", goalIconCustom and true or nil) end)
      end
      if progUI.goal_badge then
        progUI.goal_badge.Text = goalBadgeTxt
        progUI.goal_badge.BackgroundColor3 = goalBadgeBg
        progUI.goal_badge.TextColor3 = goalBadgeFg
        local gbSt = (uiTheme and uiTheme.FindChild) and uiTheme.FindChild(progUI.goal_badge, nil, "UIStroke") or nil
        if gbSt then gbSt.Color = goalBadgeFg end
      end
      if progUI.goal_fill then
        progUI.goal_fill.Size = UDim2.new(goalFillRatio, 0, 1, 0)
      end
      if progUI.slot_fill then
        progUI.slot_fill.Size = UDim2.new(slotFillRatio, 0, 1, 0)
      end
      if progUI.field_icon then
        local fieldMap = Atlas._R and Atlas._R[84]
        local realImg = (type(fieldMap) == "table" and fieldName and fieldName ~= "None") and fieldMap[fieldName] or nil
        if realImg then
          progUI.field_icon.Image = realImg
          progUI.field_icon.ImageColor3 = Color3.new(1, 1, 1)
        else
          progUI.field_icon.Image = "rbxassetid://10723424505"
          progUI.field_icon.ImageColor3 = (uiTheme and uiTheme.Cyan) or Color3.fromRGB(56, 189, 248)
        end
      end
      if progUI.eff_badge then
        progUI.eff_badge.Text = effRateStr
      end
      if progUI.eff_field and progUI.eff_travel and progUI.eff_convert then
        progUI.eff_field.Size = UDim2.new(fPct / 100, 0, 1, 0)
        progUI.eff_travel.Position = UDim2.new(fPct / 100, 0, 0, 0)
        progUI.eff_travel.Size = UDim2.new(tPct / 100, 0, 1, 0)
        progUI.eff_convert.Position = UDim2.new((fPct + tPct) / 100, 0, 0, 0)
        progUI.eff_convert.Size = UDim2.new(cPct / 100, 0, 1, 0)
      end

      if changed and progUI.statusfolder and Atlas.UI.Controls and Atlas.UI.Controls.RefreshFolder then
        pcall(Atlas.UI.Controls.RefreshFolder, progUI.statusfolder)
      end
    end
  end

  function AutoProg.RefreshUI()
    pcall(refreshUI)
  end

  function AutoProg.InvalidateDiff()
    session.lastAppliedSig = nil
    session.nextWake = nil
    session.pitStopClean = false
  end

  function AutoProg.WakeNow()
    session.nextWake = nil
  end

  function AutoProg.NeedsPitStopCheck()
    local cfg = getCfg()
    if not cfg.enabled then
      return false
    end
    if session.pitStopClean == true then
      return false
    end
    return (session.nextWake ~= nil and os.clock() < session.nextWake)
  end

  function AutoProg.OnQuestStateChanged()
    session.nextWake = nil
    session.pitStopClean = false
    session.lastAppliedSig = nil
    session.questFeedNextWake = 0
    session.levelUpNextWake = 0
    session.rjNextWake = 0
    session.questShrineNextWake = 0
    if Atlas.State and Atlas.State.Quests then
      Atlas.State.Quests.lastcheck = 0
    end
  end

  function AutoProg.OnHiveVisit()
    session.nextWake = nil
    session.pitStopClean = false
    session.questFeedNextWake = 0
    session.levelUpNextWake = 0
    if (session.rjFailCount or 0) == 0 then
      session.rjNextWake = 0
    end
    session.slotNextWake = 0
    session.ticketNextWake = 0
  end

  local function computeActiveQuestSig(stats)
    local active = stats and stats.Quests and stats.Quests.Active
    if type(active) ~= "table" then
      return ""
    end
    local names = {}
    for _, q in ipairs(active) do
      if type(q) == "table" and q.Name then
        table.insert(names, tostring(q.Name))
      end
    end
    table.sort(names)
    return table.concat(names, "|")
  end

  -- === Main Autonomous Tick (Called by TaskManager "progression") ===

  function AutoProg.Tick(ctx)
    local cfg = getCfg()
    if not cfg.enabled then
      return
    end
    if session.nextWake and os.clock() < session.nextWake then
      return
    end
    session.nextWake = nil

    local okStats, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okStats or type(stats) ~= "table" then
      session.nextWake = os.clock() + 1
      return
    end

    -- Safety net: if active quests changed since last tick, immediately clear stale quest/hive cooldowns
    do
      local qSig = computeActiveQuestSig(stats)
      if session.lastActiveQuestSig ~= nil and qSig ~= session.lastActiveQuestSig then
        session.questFeedNextWake = 0
        session.levelUpNextWake = 0
        session.rjNextWake = 0
        session.questShrineNextWake = 0
        session.pitStopClean = false
      end
      session.lastActiveQuestSig = qSig
    end

    local h = H()
    if h and type(h.refreshGates) == "function" and os.clock() >= (session.gatesNextRefresh or 0) then
      h.refreshGates(stats)
      session.gatesNextRefresh = os.clock() + 30
    end

    local tel = AutoProg.CollectTelemetry(stats)
    if tel.beeCount > (Atlas.Player.BeeCount or 0) and Atlas.Features and Atlas.Features.SyncBeeCountAndFields then
      pcall(Atlas.Features.SyncBeeCountAndFields, stats)
    end
    local st = AutoProg.EvaluateState(tel, stats, cfg)
    local desired = AutoProg.BuildDesiredConfig(tel, st, stats, cfg)
    local sig = computeDesiredSignature(desired, st)

    if sig ~= session.lastAppliedSig then
      AutoProg.ApplyDiff(desired)
      session.lastAppliedSig = sig
    end

    local stageLogKey = tostring(st.stageName) .. "|" .. tostring(st.directorMode)
    if session.lastStageLog ~= stageLogKey then
      session.lastStageLog = stageLogKey
      logMsg("AutoProg", "Stage=" .. st.stageName .. " mode=" .. tostring(st.directorMode) .. " bees=" .. tel.beeCount .. " field=" .. tostring(desired.autofarm.field1) .. " mask=" .. tostring(tel.bestOwnedMask or "None"))
    end

    do
      local nowClock = os.clock()
      if session.telemetryPrevTime == nil then
        session.telemetryPrevTime = nowClock
        session.telemetryPrevHoney = tel.honey or 0
        session.telemetryNextLog = nowClock + 120
      elseif nowClock >= (session.telemetryNextLog or 0) then
        local dtMin = math.max((nowClock - session.telemetryPrevTime) / 60, 0.01)
        local dHoney = (tel.honey or 0) - (session.telemetryPrevHoney or (tel.honey or 0))
        local ft = Atlas.State and Atlas.State.FarmTelemetry
        local fPct, tPct, cPct, aborts = 0, 0, 0, 0
        if ft then
          local tot = (ft.fieldTime or 0) + (ft.travelTime or 0) + (ft.convertTime or 0)
          if tot > 0 then
            fPct = math.floor((ft.fieldTime or 0) / tot * 100 + 0.5)
            tPct = math.floor((ft.travelTime or 0) / tot * 100 + 0.5)
            cPct = math.max(0, 100 - fPct - tPct)
          end
          aborts = ft.stuckAborts or 0
        end
        logMsg("AutoProg", string.format("Telemetry: +%s/min field=%d%% travel=%d%% convert=%d%% aborts=%d",
          tostring(Atlas.Utils and Atlas.Utils.FormatNumber and Atlas.Utils.FormatNumber(math.max(0, math.floor(dHoney / dtMin))) or math.floor(dHoney / dtMin)),
          fPct, tPct, cPct, aborts))
        session.telemetryPrevTime = nowClock
        session.telemetryPrevHoney = tel.honey or 0
        session.telemetryNextLog = nowClock + 120
      end
    end

    if st.goalReached then
      if cfg.after_goal == "Stop" and not session.goalStopDone then
        session.goalStopDone = true
        logMsg("AutoProg", "Goal reached -> stopping automation as configured")
        local hStop = H()
        if hStop and type(hStop.disableAutoJellySettings) == "function" then
          pcall(hStop.disableAutoJellySettings, stats)
        end
        local prevApplying = Atlas.State.AutoProgApplying
        local prevSuppress = Atlas.State.SuppressConfigSave
        Atlas.State.AutoProgApplying = true
        Atlas.State.SuppressConfigSave = true
        AutoProg.RestoreManualBackup()
        Atlas.Config.autoprog.enabled = false
        if type(Atlas.Config.toys) == "table" then
          Atlas.Config.toys.prog = false
        end
        if Atlas.TaskManager and Atlas.TaskManager.Cancel then
          Atlas.TaskManager:Cancel("progression", nil, Atlas.TaskManager.task1, "cancelled", true)
        end
        if Atlas.Utils and Atlas.Utils.SaveAutoProgConfig then
          Atlas.Utils.SaveAutoProgConfig()
        end
        Atlas.State.AutoProgLocked = nil
        session.prevIsRunning = nil
        if Atlas.ConfigApply and Atlas.UI and Atlas.UI.Elements then
          Atlas.ConfigApply(Atlas.UI.Elements, false, true)
        end
        Atlas.Config.autoprog.enabled = false
        Atlas.State.AutoProgLocked = nil
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.progression and Atlas.UI.Elements.progression.enabled then
          pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.progression.enabled, false, true)
        end
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything then
          pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.home.stop_everything, true)
        end
        Atlas.State.IsRunning = nil
        resetSession()
        session.goalStopDone = true
        if Atlas.State then
          Atlas.State.LastAutoProgAction = nil
          Atlas.State.AutoProgReservedHoney = 0
          Atlas.State.ProgDirector = nil
          Atlas.State.QuestDirector = nil
        end
        -- M3 fix: explicitly cancel progression task & UI thread on Goal Reached -> Stop
        if Atlas.TaskManager and Atlas.TaskManager.Cancel then
          Atlas.TaskManager:Cancel("progression", false, Atlas.TaskManager.task1, "cancelled", true)
        end
        if Atlas.ThreadManager and Atlas.ThreadManager.Cancel then
          Atlas.ThreadManager:Cancel("autoprog_ui")
        end
        if ctx then ctx.cancelled = true end
        Atlas.State.SuppressConfigSave = prevSuppress
        Atlas.State.AutoProgApplying = prevApplying
        refreshUI(tel, st, nil, desired, stats)
        return true
      end
      session.pitStopClean = true
      refreshUI(tel, st, nil, desired, stats)
      session.nextWake = os.clock() + 5
      return
    end

    if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
      pcall(Atlas.Features.DismissBeePopUp, 0)
    end

    local onFieldNow, fieldDwellSec, bagPct, minDwell = false, 0, 0, 45
    if Atlas.Features and type(Atlas.Features.GetFieldDwellInfo) == "function" then
      local okDw, dOn, dSec, dBag, dMin = pcall(Atlas.Features.GetFieldDwellInfo)
      if okDw then
        onFieldNow = (dOn == true)
        fieldDwellSec = tonumber(dSec) or 0
        bagPct = tonumber(dBag) or 0
        minDwell = tonumber(dMin) or 45
      end
    end
    local deferRoutineHiveTrips = onFieldNow and (fieldDwellSec < minDwell) and (bagPct < 85)

    -- === Tier A (Zero-Travel Remote) & Tier B (Urgent Progression Interrupts) ===
    -- 1. Free promo codes (zero travel)
    if tryRedeemCodes(ctx, stats) == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 2. Feed Star Treat to priority Event Bee (or Stage 6 undiscovered Mythic for 40 Gifted SSA)
    if tryFeedStarTreat(ctx, tel, stats, cfg, st) == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 3. Auto-equip best already owned item (urgent upgrade)
    if tryEquipBestOwned(ctx, tel, stats, cfg) == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 3.5. Auto-manage and equip Beequips (zero travel remote)
    if tryManageBeequips(ctx, tel, stats, cfg) == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 4. Next Gear item purchase (urgent Tier 1 upgrade)
    if tryBuyNextGear(ctx, tel, st, stats, cfg) == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 5. Event Bee / Diamond Egg (400t) / Star Treat (1000t) (urgent)
    local evRes, eventGoal = tryEventOrTicketPurchase(ctx, tel, stats, cfg, st)
    if evRes == "restart" then
      session.pitStopClean = false
      refreshUI(tel, st, nil, desired, stats, eventGoal)
      return true
    end

    -- 6. Safe Egg hatch or Hive Slot up to stage cap (Event/Star/Zone-Gate = Tier B; non-gate slot = Tier C)
    local slotRes, slotInfo = tryHatchOrBuySlot(ctx, tel, st, stats, cfg, deferRoutineHiveTrips)
    refreshUI(tel, st, slotInfo and slotInfo.text, desired, stats, eventGoal)
    if slotRes == "restart" then
      session.pitStopClean = false
      return true
    end

    -- 6.5. Auto-deliver Science Bear Translators (Bucko/Riley/Stick Bug by hive color)
    if os.clock() >= (session.translatorNextWake or 0) and type(stats.Eggs) == "table" and (tonumber(stats.Eggs.Translator) or 0) >= 1 then
      local isRedH = (tel.color == "Red")
      local tOrder = isRedH and { "Riley Bee", "Stick Bug", "Bucko Bee" } or { "Bucko Bee", "Stick Bug", "Riley Bee" }
      local npcStats = type(stats.NPCs) == "table" and stats.NPCs or {}
      local gatesNow = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}
      local targetNpc = nil
      for _, nName in ipairs(tOrder) do
        local alreadyGiven = (npcStats[nName] ~= nil)
        local canReach = (nName == "Bucko Bee" and gatesNow.BlueHQ == true)
          or (nName == "Riley Bee" and gatesNow.RedHQ == true)
          or (nName == "Stick Bug" and (tel.beeCount or 0) >= 10)
        if not alreadyGiven and canReach then
          targetNpc = nName
          break
        end
      end
      if targetNpc then
        local npcsFolder = workspace and workspace:FindFirstChild("NPCs")
        local npcObj = npcsFolder and npcsFolder:FindFirstChild(targetNpc)
        local plat = npcObj and npcObj:FindFirstChild("Platform")
        if plat and Atlas.Movement and Atlas.Movement.WalkTo then
          Atlas.UI.Console.status(nil, "AutoProg: Delivering Translator to", targetNpc)
          if Atlas.Movement.WalkTo(ctx, plat.Position, targetNpc) then
            if Atlas.Modules and type(Atlas.Modules.NPCsButton) == "function" then
              pcall(Atlas.ClientStatCache, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, npcObj)
            end
            local dlgRef = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
            local waitDlg0 = os.clock()
            while not (ctx and ctx.cancelled) and (not dlgRef or not dlgRef.Visible) and (os.clock() - waitDlg0) < 2.0 do
              Atlas.Services.RunService.Heartbeat:Wait()
              dlgRef = (Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog)
                or (Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
                  and Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
                  and Atlas.Player.LocalPlayer.PlayerGui.ScreenGui:FindFirstChild("NPC"))
            end
            local prevTrans = tonumber(stats.Eggs.Translator) or 0
            local dlgOpened = (dlgRef ~= nil and dlgRef.Visible == true)
            if dlgOpened and Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.Dialog) == "function" then
              pcall(Atlas.State.Quests.Dialog, ctx, dlgRef, { allowGiveTranslator = true })
            end
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            local okPost, postStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
            local postTrans = (okPost and type(postStats) == "table" and type(postStats.Eggs) == "table" and tonumber(postStats.Eggs.Translator)) or prevTrans
            local npcUnlocked = (okPost and type(postStats) == "table" and type(postStats.NPCs) == "table" and postStats.NPCs[targetNpc] ~= nil)
            if dlgOpened and (postTrans < prevTrans or npcUnlocked) then
              logMsg("AutoProg", "Delivered Translator to " .. targetNpc)
              session.translatorNextWake = os.clock() + 30
            else
              logMsg("AutoProg", "Translator dialog did not complete for " .. targetNpc .. "; retrying in 60s")
              session.translatorNextWake = os.clock() + 60
            end
            session.pitStopClean = false
            return true
          elseif ctx and ctx.cancelled then
            session.pitStopClean = false
            return true
          end
        end
        session.translatorNextWake = os.clock() + 60
      else
        session.translatorNextWake = os.clock() + 120
      end
    end

    local questNeeds = collectActiveQuestNeeds(stats, cfg, tel, st)

    -- 8. Star / Moon Amulet roll (First Star / SSA = Tier B; routine Star/Moon = Tier C)
    if tryRollAmuletSafe(ctx, tel, st, stats, cfg, deferRoutineHiveTrips) == "restart" then
      session.pitStopClean = false
      return true
    end

    -- === Tier C (Routine Hive / Shop / Blender Maintenance — runs immediately at Pit-Stop/off-field, or after Field Dwell) ===
    if not deferRoutineHiveTrips then
      -- 8.2. Blender claim / craft (walks to Badge Bearer's Guild -> Tier C so it never yanks player off-field mid-dwell)
      if tryBlenderCraft(ctx, tel, st, stats, cfg, questNeeds, eventGoal) == "restart" then
        session.pitStopClean = false
        return true
      end

      -- 7. Hive leveling up to stage floor & Mother Bear Have Bees targets
      if tryLevelUpHive(ctx, tel, st, stats, cfg, questNeeds) == "restart" then
        session.pitStopClean = false
        return true
      end

      -- 8.3. Active Quest special tasks (Donate To Wind Shrine, Use Items / Feed Bees + auto-buy Treats)
      if tryQuestSpecialSteps(ctx, tel, st, stats, cfg, questNeeds) == "restart" then
        session.pitStopClean = false
        return true
      end

      -- 8.5. Auto Roll Gifted Basic Bee (Stage 5+ dynamic Tier 3 surplus)
      if tryRollGiftedBasic(ctx, tel, st, stats, cfg, questNeeds) == "restart" then
        session.pitStopClean = false
        return true
      end

      -- 9. Mixed Hygiene / Quest RJ / Gifted Discovery / Target Hive RJ
      if tryHiveRoyalJelly(ctx, tel, st, stats, cfg, questNeeds) == "restart" then
        session.pitStopClean = false
        return true
      end

      -- 10. Optional cheap Tickets
      if tryBuyCheapTicket(ctx, tel, st, eventGoal, stats, cfg) == "restart" then
        session.pitStopClean = false
        return true
      end
    end

    session.pitStopClean = not deferRoutineHiveTrips
    session.nextWake = os.clock() + 2
    return
  end
end
