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
    blenderStartCooldown = 0,
    blenderSpeedUpCooldown = 0,
    starTreatNextWake = 0,
    questShrineNextWake = 0,
    questFeedNextWake = 0,
    groupChecked = false,
    androidWarned = false,
    levelUpNextWake = 0,
    giftedBasicNextWake = 0,
    rjNextWake = 0,
    equipCooldowns = {},
    equipFailCounts = {},
    equipFailBeeCount = 0,
    gearNextWake = 0,
    gearFailCount = 0,
    gearFailBeeCount = 0,
    telemetryNextLog = 0,
    telemetryPrevHoney = nil,
    telemetryPrevTime = nil,
    eventNextWake = 0,
    slotNextWake = 0,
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
  }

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

  local function logMsg(tag, ...)
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
      Atlas.UI.Console.fileLog(tag, ...)
    end
  end

  -- Forward declaration for RefreshUI
  local refreshUI

  -- === Runtime Isolation: Backup & Restore Manual Config ===

  function AutoProg.CaptureManualBackup()
    if Atlas.State.ManualConfigBackup then
      return
    end
    if type(isfile) == "function" and isfile("atlas1/manual_backup.json") and type(readfile) == "function" then
      local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, readfile("atlas1/manual_backup.json"))
      if okDec and type(decoded) == "table" then
        Atlas.State.ManualConfigBackup = decoded
        return
      end
    end
    local backup = {}
    for k, v in pairs(Atlas.Config) do
      if k ~= "autoprog" then
        if type(v) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy then
          backup[k] = Atlas.Utils.DeepCopy(v)
        else
          backup[k] = v
        end
      end
    end
    Atlas.State.ManualConfigBackup = backup
    pcall(function()
      if type(writefile) == "function" then
        writefile("atlas1/manual_backup.json", Atlas.Services.HttpService:JSONEncode(backup))
      end
    end)
  end

  local function restoreTableInPlace(dst, src)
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
    if type(backup) ~= "table" and type(isfile) == "function" and isfile("atlas1/manual_backup.json") and type(readfile) == "function" then
      local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, readfile("atlas1/manual_backup.json"))
      if okDec and type(decoded) == "table" then
        backup = decoded
      end
    end
    if type(backup) == "table" then
      for k, v in pairs(backup) do
        if k ~= "autoprog" and Atlas.Config[k] ~= nil then
          if type(v) == "table" and type(Atlas.Config[k]) == "table" then
            restoreTableInPlace(Atlas.Config[k], v)
          else
            Atlas.Config[k] = v
          end
        end
      end
    end
    Atlas.State.ManualConfigBackup = nil
    pcall(function()
      if type(delfile) == "function" and type(isfile) == "function" and isfile("atlas1/manual_backup.json") then
        delfile("atlas1/manual_backup.json")
      end
    end)
  end

  -- === Telemetry Collection (State-Driven, Zero Hardcoded Assumptions) ===

  local function resolveStarTreatEggKey()
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) == "table" then
      for k, def in pairs(eggTypes) do
        if type(def) == "table" and def.DisplayName == "Star Treat" then
          return k
        end
      end
    end
    return "StarTreat"
  end

  local function resolveSpiritPetalKey()
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) == "table" then
      for k, def in pairs(eggTypes) do
        if type(def) == "table" and def.DisplayName == "Spirit Petal" then
          return k
        end
      end
    end
    return "SpiritPetal"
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
      discoveredLegendaryCount = 0,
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
      hasEndgameMask = false,
      hasAntAmulet = false,
      hasVicious = false,
      hasGummy = false,
      hasBuoyant = false,
      hasTadpole = false,
      hasPrecise = false,
      hasSpicy = false,
      hasVector = false,
      hasMythic = false,
      babyCount = 0,
      musicCount = 0,
      carpenterCount = 0,
      tickets = 0,
      stingers = 0,
      gumdrops = 0,
      antPasses = 0,
      microConverters = 0,
      starTreats = 0,
      starTreatKey = resolveStarTreatEggKey(),
      starEggs = 0,
      diamondEggs = 0,
      goldEggs = 0,
      spiritPetals = 0,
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
              local gifted = h and h.isCellGifted(cell)
              if gifted then
                tel.hiveGifted[bt] = true
              elseif x and y then
                if Atlas.Data.ShopItems and Atlas.Data.ShopItems.event and Atlas.Data.ShopItems.event[bt] then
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

    -- Check whether all Common/Rare/Epic/Legendary bee types are currently Gifted in hive (Star Egg safety)
    -- and count discovered Legendary bee types (Honeystorm eligibility)
    local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
    if type(beeTypes) == "table" and next(beeTypes) ~= nil then
      tel.beeTypesLoaded = true
      local allPresent = true
      local checkedAny = false
      local discLegend = {}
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
            if not tel.hiveGifted[beeName] then
              allPresent = false
            end
          end
          if def.Rarity == "Legendary" and (discMap[beeName] or (tel.hiveCounts[beeName] or 0) > 0) then
            discLegend[beeName] = true
          end
          if def.Rarity == "Mythic" and (tel.hiveCounts[beeName] or 0) > 0 then
            tel.hasMythic = true
          end
        end
      end
      tel.allNonMythicGiftedInHive = checkedAny and allPresent
      local legCnt = 0
      for _ in pairs(discLegend) do
        legCnt = legCnt + 1
      end
      tel.discoveredLegendaryCount = legCnt
    end

    -- Eggs / Resources
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    tel.tickets = tonumber(eggs.Ticket) or 0
    tel.stingers = tonumber(eggs.Stinger) or 0
    tel.gumdrops = tonumber(eggs.Gumdrops) or 0
    tel.antPasses = tonumber(eggs.AntPass) or 0
    tel.microConverters = tonumber(eggs["Micro-Converter"]) or 0
    tel.starTreats = tonumber(eggs[tel.starTreatKey]) or tonumber(eggs.StarTreat) or 0
    tel.starEggs = tonumber(eggs.Star) or tonumber(eggs.StarEgg) or 0
    tel.diamondEggs = tonumber(eggs.Diamond) or 0
    tel.goldEggs = tonumber(eggs.Gold) or 0
    tel.spiritPetals = tonumber(eggs[resolveSpiritPetalKey()]) or tonumber(eggs.SpiritPetal) or 0
    tel.hasAntAmulet = (type(stats.Amulets) == "table" and type(stats.Amulets.Ant) == "table")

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

    -- Best Mask actually owned (by color preference) + supported Convert defaultmask
    local maskList = prof and prof.MaskPreference and prof.MaskPreference[color] or {}
    for _, maskName in ipairs(maskList) do
      if tel.ownedByName[maskName] then
        tel.bestOwnedMask = maskName
        break
      end
    end
    local supportedMasks = (color == "Red") and { "Demon Mask", "Fire Mask", "Gummy Mask" } or { "Diamond Mask", "Bubble Mask", "Gummy Mask" }
    for _, maskName in ipairs(supportedMasks) do
      if tel.ownedByName[maskName] then
        tel.bestDefaultMask = maskName
        break
      end
    end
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
      local function isGoodMoonDesc(s)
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
    if tel.ownedByName[itemName] == true then
      return true, cat, idx, list, pkgCat
    end
    if not cat or cat == "planters" then
      return false, cat, idx, list, pkgCat
    end
    if cat == "Hat" then
      local targetRank = maskRank and maskRank[itemName]
      if targetRank then
        for r = 1, targetRank - 1 do
          if tel.ownedByName[maskPref[r]] == true then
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
    return (curBest >= idx), cat, idx, list, pkgCat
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

    for _, stageGroup in ipairs(ladder) do
      for _, itemName in ipairs(stageGroup.items) do
        local owned, cat, _, _, pkgCat = hasGearOrBetter(h, tel, stats, itemName, bestIdxCache, maskPref, maskRank)

        if not owned and tel.beeCount >= stageGroup.minBees then
          local shopName = Atlas.Data.ShopItems.shopitems and Atlas.Data.ShopItems.shopitems[itemName]
          local canReachShop = false
          if shopName == "LavaShop" then
            canReachShop = (cfg.movement_mode ~= "Walk") and h.canAccessShop("RedHQ", stats) and (tel.beeCount >= 15)
          elseif shopName == "DiamondMaskShop" then
            canReachShop = (tel.beeCount >= 15) and (cfg.movement_mode ~= "Walk" or tel.hasGlider)
          elseif shopName then
            canReachShop = h.canAccessShop(shopName, stats)
          end
          if canReachShop then
            if cat then
              local pkg = { Type = itemName, Category = pkgCat }
              if cat == "planters" then pkg.Amount = 1 end
              local okCost, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
              if okCost and type(rawCosts) == "table" then
                local costs = rawCosts[1] and rawCosts or { rawCosts }
                local reqLines = {}
                local missingMats = {}
                local missingSummary = {}
                local honeyCost = 0
                local canAfford = true
                local matsReady = true
                local totalParts = 0
                local doneRatioSum = 0

                for _, cost in ipairs(costs) do
                  if type(cost) == "table" then
                    if cost.Category == "Honey" then
                      honeyCost = tonumber(cost.Amount) or 0
                      local haveH = math.max(0, math.floor(tel.honey or 0))
                      local frac = (honeyCost > 0) and math.min(1, haveH / honeyCost) or 1
                      totalParts = totalParts + 1
                      doneRatioSum = doneRatioSum + frac
                      if haveH < honeyCost then
                        table.insert(reqLines, "<font color=\"#ff6b52\">✗ " .. Atlas.Utils.FormatNumber(haveH) .. " / " .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
                        table.insert(missingSummary, Atlas.Utils.FormatNumber(honeyCost - haveH) .. " Honey")
                        canAfford = false
                      else
                        table.insert(reqLines, "<font color=\"#5aff78\">✓ " .. Atlas.Utils.FormatNumber(math.min(haveH, honeyCost)) .. " / " .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
                      end
                    else
                      local display = h.getEggDisplayName(cost.Type, cost.Category)
                      local amt = tonumber(cost.Amount) or 1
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
                      local isCraftable = (cfg.craft_gear_mats and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] ~= nil) == true
                      if okHas and hasIt then
                        table.insert(reqLines, "<font color=\"#5aff78\">✓ " .. math.max(haveAmt, amt) .. " / " .. amt .. " " .. display .. "</font>")
                      else
                        local craftTag = isCraftable and " <font color=\"#f5c242\">[Craft]</font>" or ""
                        table.insert(reqLines, "<font color=\"#ff6b52\">✗ " .. haveAmt .. " / " .. amt .. " " .. display .. craftTag .. "</font>")
                        table.insert(missingSummary, math.max(1, amt - haveAmt) .. "x " .. display)
                        canAfford = false
                        matsReady = false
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

                local goalPct = (totalParts > 0) and math.floor((doneRatioSum / totalParts) * 100 + 0.5) or (canAfford and 100 or 0)
                local entry = {
                  itemName = itemName,
                  shopName = shopName,
                  pkg = pkg,
                  stage = stageGroup.stage,
                  honeyCost = honeyCost,
                  canAfford = canAfford,
                  matsReady = matsReady,
                  goalPct = goalPct,
                  missingSummary = missingSummary,
                  reqText = table.concat(reqLines, "\n"),
                  missingMats = missingMats,
                }
                if not primaryTarget then
                  primaryTarget = entry
                end
                if canAfford and not firstAffordable then
                  firstAffordable = entry
                end
              end
            end
          end
        end
      end
    end
    local chosen = firstAffordable or primaryTarget
    if chosen then
      chosen.allMissingMats = allMissingMats
    end
    return chosen
  end

  local function isStage5GearComplete(h, tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    if not tel.hasEndgameMask then return false end
    local crabAlive = false
    if Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" then
      local okCrab, ready = pcall(Atlas.Features.IsMonsterReady, "CoconutCrab")
      crabAlive = (okCrab and ready == true)
    end
    local requireCoconut = ((not cfg or cfg.farm_crab ~= false) and ((tonumber(cfg and cfg.target_level) or 12) >= 11)) or (not crabAlive)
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
    local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees)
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

  function AutoProg.EvaluateState(tel, stats, cfg)
    local h = H()
    local prof = P()
    local bestIdxCache = {}
    local maskPref, maskRank = buildMaskRankMap(prof, tel.color)
    local nextGear = findNextGearTarget(tel, stats, cfg, bestIdxCache, maskPref, maskRank)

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

    local matsOnlyWait = (nextGear ~= nil and nextGear.matsReady and not nextGear.canAfford and nextGear.honeyCost > 0)
    local stage5Done = isStage5GearComplete(h, tel, stats, cfg, bestIdxCache, maskPref, maskRank)
    local ssaDone = (not cfg.auto_amulets) or tel.hasTargetSsaPassive
    local hiveTargetDone = isTargetHiveReady(tel, cfg)
    local beesDone = tel.beeCount >= (cfg.target_bees or 50)
    local levelDone = tel.minBeeLevel >= (cfg.target_level or 12)

    local stage = 1
    local stageName = "1. Fresh Start"
    local stageBeeCap = 5
    local stageLevelFloor = 3

    if tel.beeCount < 5 then
      stage = 1
      stageName = "1. Fresh Start"
      stageBeeCap = 5
      stageLevelFloor = 3
    elseif tel.beeCount < 15 then
      stage = 2
      stageName = "2. Early Zones"
      stageBeeCap = 15
      stageLevelFloor = 7
    elseif tel.beeCount < 25 then
      stage = 3
      stageName = "3. Mid-Early"
      stageBeeCap = 25
      stageLevelFloor = 9
    elseif tel.beeCount < 35 then
      stage = 4
      stageName = "4. Mountain Top"
      stageBeeCap = 35
      stageLevelFloor = 10
    elseif tel.beeCount < 45 or not stage5Done then
      stage = 5
      stageName = "5. Spirit & Coconut"
      stageBeeCap = 45
      stageLevelFloor = math.min(cfg.target_level or 12, 12)
    elseif not ssaDone then
      stage = 6
      stageName = "6. 40 Gifted & SSA"
      stageBeeCap = 45 -- Do NOT waste Honey on 46-50 before SSA!
      stageLevelFloor = math.min(cfg.target_level or 12, 12)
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

    local gearSprint = (stage <= 5) and (laggingGear or matsOnlyWait)
    if stage == 5 and (tel.hasPorcelainOrBetter and tel.hasPorcelainPackOrBetter) and laggingGear then
      gearSprint = true
    end

    return {
      stage = stage,
      stageName = stageName,
      gearSprint = gearSprint,
      laggingGear = laggingGear,
      stageBeeCap = math.min(stageBeeCap, cfg.target_bees or 50),
      stageLevelFloor = math.min(stageLevelFloor, cfg.target_level or 12),
      nextGear = nextGear,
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
    if tel.beeCount >= 35 then
      bestWhite = "Coconut Field"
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
    for _, pname in ipairs(P().PlanterPreference) do
      local disp = string.gsub(pname, "Planter$", " Planter")
      if tel.ownedPlanters[pname] or tel.ownedPlanters[disp] then
        map[disp] = true
      end
    end
    return map
  end

  local function getNextHiveSlotCost(tel, stats)
    if not (Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost) then
      return nil
    end
    local pkg = nil
    if tel.beeCount < tel.unlockedSlots then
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

  local function computeReservedHoney(tel, st, stats, cfg)
    local reserved = 0
    local ng = st and st.nextGear
    if ng and ng.matsReady and (ng.honeyCost or 0) > 0 then
      reserved = math.max(reserved, ng.honeyCost)
    end
    if st and st.stage == 6 and cfg.auto_amulets and tel.discoveredGiftedCount >= 40 and not tel.hasTargetSsaPassive then
      reserved = math.max(reserved, 10000000000)
    end
    if st and st.stage == 7 and tel.beeCount < (st.stageBeeCap or 50) then
      local slotCost = getNextHiveSlotCost(tel, stats)
      if slotCost and slotCost > 0 then
        reserved = math.max(reserved, slotCost)
      end
    end
    return reserved
  end

  function AutoProg.BuildDesiredConfig(tel, st, stats, cfg)
    local field1, bestBlue, bestRed, bestWhite = pickOptimalFields(tel, st.stage, cfg)
    local isRed = (cfg.hive_color == "Red")
    local gates = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}
    local moveMode = (cfg.movement_mode == "Tween") and "Tween" or "Walk"
    local hasUpv = (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue) and Atlas.Runtime.hasGetUpvalue()
      or (type(debug) == "table" and type(debug.getupvalue) == "function")
    local canTrackPlanters = hasUpv
    local canTrackMM = hasUpv or (type(firesignal) == "function")
    local hasPlanters = (tel.ownedPlanterCount > 0) and canTrackPlanters
    local allowedPlanters = hasPlanters and buildAllowedPlantersMap(tel) or false
    local reservedHoney = computeReservedHoney(tel, st, stats, cfg)
    local freeHoney = math.max(0, tel.honey - reservedHoney)
    local needGateBadges = (tel.beeCount >= 15) and (not st.gearSprint)
      and ((gates.BadgeGuild ~= true) or (tel.beeCount >= 20 and gates.AceRoom ~= true))
    local hasActivePlanterQuest = (Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.planters) == "table" and #Atlas.State.Quests.planters > 0) == true
    local hasLongPlanter = (tel.ownedPlanters.TackyPlanter or tel.ownedPlanters.PesticidePlanter
      or tel.ownedPlanters["Blue ClayPlanter"] or tel.ownedPlanters["Red ClayPlanter"]
      or tel.ownedPlanters.PetalPlanter) == true
    local doBeesmas = (cfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true)

    if Atlas.State.AutoProgLocked and Atlas.Config and Atlas.Config.autoquest and type(Atlas.Config.autoquest.claim) == "table" then
      for bearName in pairs(session.appliedClaimBears) do
        if Atlas.Config.autoquest.claim[bearName] == nil then
          session.completedClaimBears[bearName] = true
        end
      end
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
    if Atlas.Features and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("CoconutCrab") then
      planterFieldsBl["Coconut Field"] = true
    end
    local enableBqBuy = (tel.beeCount >= 15) and (gates.DapperShop == true) and (not st.gearSprint) and (freeHoney >= 25000000)
    local bqBuyMap = false
    if enableBqBuy then
      bqBuyMap = {
        Bandage = { true, 2 },
        Thimble = { true, 2 },
        Sweatband = { true, 2 },
        Paperclip = { true, 2 },
        Whistle = { true, 2 },
        Kazoo = { true, 2 },
        ["Candy Ring"] = { true, 2 },
        ["Charm Bracelet"] = { true, 2 },
        ["Camphor Lip Balm"] = { true, 2 },
        ["Autumn Sunhat"] = { true, 2 },
        ["Smiley Sticker"] = { true, 2 },
      }
      local colorPicks = isRed
        and { "Thumbtack", "Rose Headband", "Camo Bandana", "Bang Snap", "Pan Lid" }
        or { "Beret", "Pinecone", "Bubble Light", "Bead Lizard", "Bottle Cap" }
      for _, bqName in ipairs(colorPicks) do
        bqBuyMap[bqName] = { true, 2 }
      end
    end

    local desired = {
      vars = {
        movement = moveMode,
        cannon = (moveMode == "Walk" and tel.beeCount >= 25),
        jumpshortcuts = false,
        tweenspeed = 6,
        wsenabled = true,
        walkspeed = math.clamp(tonumber(cfg.walkspeed) or 45, 30, 90),
        smartws = false,
        walkspeed2 = 90,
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
        bubbles = (not isRed) and ((tel.hiveCounts.Bubble or 0) > 0 or tel.hasTadpole or st.stage >= 3),
        coconuts = tel.hasCoconutCanister,
        combococonuts = tel.hasCoconutCanister,
        combofield = false,
        comboamount = 50,
        dupedtokens = true,
        smileyboosts = false,
        smileyboosts2 = false,
        flames = isRed and ((tel.hiveCounts.Fire or 0) > 0 or (tel.hiveCounts.Demon or 0) > 0 or tel.hasSpicy or st.stage >= 3),
        fuzzbombs = (tel.hiveCounts.Fuzzy or 0) > 0,
        leaves = true,
        marks = (((tel.carpenterCount or 0) + (tel.hiveCounts.Vector or 0)) >= 3),
        precise = isRed and tel.hasPrecise,
        precisemark = isRed and tel.hasPrecise,
        precisemarkstand = false,
        showers = true,
        clouds = true,
        balloons = (not isRed) and (tel.hasBuoyant or st.stage >= 7),
        ignorehoney = (tel.beeCount >= 15),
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
        instant = (st.stage >= 5) and (tel.microConverters >= 12),
        instants = (st.stage >= 5) and { ["Micro Converter"] = true } or false,
        honeymask = false,
        defaultmask = tel.bestDefaultMask,
        balloonbag = false,
        balloonbloat = false,
        festivegift = false,
        convertfield = false,
        enzymes = false,
        resetconvert = false,
      },
      autoquest = {
        enabled = not (st.gearSprint and (st.stage >= 2) and ((st.stage <= 4) or st.laggingGear)),
        claim = {
          ["Black Bear"] = not session.completedClaimBears["Black Bear"],
          ["Mother Bear"] = not session.completedClaimBears["Mother Bear"],
          ["Panda Bear"] = tel.beeCount >= 5 and not session.completedClaimBears["Panda Bear"],
          ["Science Bear"] = tel.beeCount >= 10 and not session.completedClaimBears["Science Bear"],
          ["Dapper Bear"] = tel.beeCount >= 10 and hasPlanters and (gates.DapperShop == true) and not session.completedClaimBears["Dapper Bear"],
          ["Polar Bear"] = tel.beeCount >= 15,
          ["Onett"] = tel.beeCount >= 30 and (tel.hasPorcelainOrBetter == true) and not session.completedClaimBears["Onett"],
          ["Spirit Bear"] = tel.beeCount >= 35 and not session.completedClaimBears["Spirit Bear"],
          ["Bucko Bee"] = (not isRed) and (gates.BlueHQ == true),
          ["Riley Bee"] = isRed and (gates.RedHQ == true),
          ["Brown Bear"] = false,
          ["Bee Bear"] = doBeesmas,
        },
        bestbluefield = bestBlue,
        bestredfield = bestRed,
        bestwhitefield = bestWhite,
        goomethod = "Passive",
        xmas = doBeesmas,
        xmasprio = false,
        pollen = true,
        goo = tel.hasGummy,
        mobs = true,
        ants = (tel.beeCount >= 20 and tel.antPasses > 0),
        ragetokens = true,
        puffshrooms = (st.stage >= 4),
        petals = tel.hasPetalWand,
        nearblooms = true,
        dupedtokens = false,
        windshrine = false,
        memorymatch = canTrackMM and (tel.beeCount >= 10),
        sharebeans = false,
        craft = false,
        items = false,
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
        blackbear = not session.completedClaimBears["Black Bear"],
        motherbear = not session.completedClaimBears["Mother Bear"],
        pandabear = (tel.beeCount >= 5 and tel.avgBeeLevel >= 5) and not session.completedClaimBears["Panda Bear"],
        sciencebear = (tel.beeCount >= 10) and not session.completedClaimBears["Science Bear"],
        dapperbear = (tel.beeCount >= 10 and hasPlanters and gates.DapperShop == true) and not session.completedClaimBears["Dapper Bear"],
        onett = (tel.beeCount >= 30 and (tel.hasPorcelainOrBetter == true)) and not session.completedClaimBears["Onett"],
        spiritbear = (tel.beeCount >= 35) and not session.completedClaimBears["Spirit Bear"],
        blackbear2 = false,
        brownbear = false,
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
        tunnelbear = (tel.beeCount >= 15 and tel.avgBeeLevel >= 8),
        kingbeetle = (tel.beeCount >= 10 and tel.avgBeeLevel >= 7),
        avoidmobs = true,
        aphid = true,
        ladybug = true,
        beetle = true,
        spider = (tel.beeCount >= 5 and tel.avgBeeLevel >= 3),
        mantis = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5),
        scorpion = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5),
        werewolf = (tel.beeCount >= 15 and tel.avgBeeLevel >= 5),
        vicious = (tel.beeCount >= 15 and tel.avgBeeLevel >= 7),
        viciousdaily = tel.hasVicious and ((not isRed) or tel.hasEndgameMask),
        viciousgifted = false,
        viciousignore = false,
        viciousmax = 12,
        viciousmin = 1,
        windy = false,
        windymin = 1,
        windymax = 25,
        windydegrade = false,
        windymaxkills = 5,
        vialsdonate = false,
        vialsmin = 5,
        crab = (cfg.farm_crab == true and tel.beeCount >= 35 and tel.avgBeeLevel >= 11 and tel.hasVicious),
        crabmethod = "Walk",
        craboil = false,
        mondo = (tel.beeCount >= 25),
        lootmondo = (tel.beeCount >= 25),
        mondotime = 12,
        mondoprep = false,
        mondopreptime = 20,
        ant = (tel.beeCount >= 20 and tel.antPasses > 0 and (not tel.hasAntAmulet or tel.antPasses >= 8)),
        antpass = false,
        snail = (cfg.farm_snail == true and tel.beeCount >= 35 and tel.avgBeeLevel >= 11 and tel.hasVicious),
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
          harvestaftertime = not hasActivePlanterQuest,
          timetoharvest = (hasActivePlanterQuest or hasLongPlanter) and 4 or 2,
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
      },
      puffshrooms = {
        enabled = false,
        highlvlpriority = false,
        maintain = false,
        min = 1,
        max = 15,
        mintime = 30,
        rarity = "Common",
        fieldsbl = false,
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
        wintermm = false,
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
        sproutsummoner = false,
        meteor = false,
        windshrine = false,
        farmwinds = false,
        windsfieldsbl = false,
        materials = false,
        materials2 = false,
        stacker = false,
        tickets = false,
        stickers1 = false,
        discard = false,
        stickers2 = false,
        printer = false,
        printereggs = false,
        hiddenstickers = false,
        prog = true,
        condenser = false,
        nectars = false,
      },
      dispensers = {
        blueberry = tel.inBssGroup and (gates.BlueHQ == true),
        strawberry = tel.inBssGroup and (gates.RedHQ == true) and (tel.beeCount >= 15),
        treat = tel.inBssGroup and (tel.beeCount >= 10),
        honey = tel.inBssGroup,
        coconut = (tel.beeCount >= 35),
        antpass = (tel.beeCount >= 20),
        robopass = (tel.beeCount >= 30),
        royaljelly = (moveMode == "Tween" and tel.beeCount >= 15) or (moveMode == "Walk" and tel.beeCount >= 25),
        glue = (tel.beeCount >= 20) and (tel.gooBadge >= 2),
      },
      memorymatch = {
        blacklist = false,
        basic = canTrackMM and (tel.beeCount >= 10) and (not st.gearSprint) and (freeHoney >= 50000),
        mega = canTrackMM and (tel.beeCount >= 15 and gates.BadgeGuild == true) and (not st.gearSprint) and (freeHoney >= 1000000),
        night = false,
        extreme = canTrackMM and (tel.beeCount >= 35) and (not st.gearSprint) and (freeHoney >= 50000000),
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
      tostring(st.gearSprint),
      tostring(desired.vars.movement),
      tostring(desired.vars.cannon),
      tostring(desired.vars.walkspeed),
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
      serializeMap(desired.autofarm.priority),
      tostring(desired.boosters and desired.boosters.enabled),
      serializeMap(desired.boosters and desired.boosters.allowed),
      serializeMap(desired.boosters and desired.boosters.fieldsbl),
      tostring(desired.convert.defaultmask),
      tostring(desired.convert.instant),
      serializeMap(desired.convert.instants),
      tostring(desired.convert.balloon),
      tostring(desired.convert.precisestand),
      tostring(desired.autoquest.enabled),
      serializeMap(desired.autoquest.claim),
      tostring(desired.autoquest.goo),
      tostring(desired.autoquest.ants),
      tostring(desired.autoquest.planters),
      serializeMap(desired.autoquest.allowedplanters),
      tostring(desired.autoquest.puffshrooms),
      tostring(desired.autoquest.memorymatch),
      tostring(desired.autoquest.petals),
      tostring(desired.autoquest.blackbear),
      tostring(desired.autoquest.motherbear),
      tostring(desired.autoquest.pandabear),
      tostring(desired.autoquest.sciencebear),
      tostring(desired.autoquest.polarbear),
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
      tostring(desired.autoquest.claim["Spirit Bear"]),
      tostring(desired.autoquest.claim["Onett"]),
      tostring(desired.autoquest.claim["Dapper Bear"]),
      tostring(desired.combat.kingbeetle),
      tostring(desired.combat.tunnelbear),
      tostring(desired.combat.vicious),
      tostring(desired.combat.viciousdaily),
      tostring(desired.combat.mondo),
      tostring(desired.combat.lootmondo),
      tostring(desired.combat.crab),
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
      tostring(desired.puffshrooms.enabled),
      tostring(desired.face.shiftlock),
      tostring(desired.beesmas.stockings),
      tostring(desired.beesmas.samovar),
      tostring(desired.beesmas.beesmasfeast),
      tostring(desired.beesmas.candles),
      tostring(desired.beesmas.gingerbreadhouse),
      tostring(desired.beesmas.onettlidart),
      tostring(desired.beesmas.snowmachine),
      tostring(desired.toys.honeystorm),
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
      tostring(desired.memorymatch.extreme),
      tostring(desired.misc.autorejoin),
      tostring(desired.misc.bqbuy),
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

  local function mergeDesiredIntoConfig(desired)
    for secName, secTbl in pairs(desired) do
      if type(secTbl) == "table" then
        Atlas.Config[secName] = Atlas.Config[secName] or {}
        for k, v in pairs(secTbl) do
          if type(v) == "table" and type(Atlas.Config[secName][k]) == "table" and k == "nectar" then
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
    syncCtrl("config", "walkspeed", "vars", "walkspeed", "slider")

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
    syncCtrl("farming", "priority", "autofarm", "priority", "dropdown")
    syncCtrl("farming", "honey", "convert", "honey", "toggle")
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
    syncCtrl("quests", "goo", "autoquest", "goo", "toggle")
    syncCtrl("quests", "ants", "autoquest", "ants", "toggle")
    syncCtrl("quests", "planters", "autoquest", "planters", "toggle")
    syncCtrl("quests", "allowedplanters", "autoquest", "allowedplanters", "dropdown")
    syncCtrl("quests", "memorymatch", "autoquest", "memorymatch", "toggle")
    syncCtrl("quests", "puffshrooms", "autoquest", "puffshrooms", "toggle")
    syncCtrl("quests", "petals", "autoquest", "petals", "toggle")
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
      "vicious", "viciousdaily", "tunnelbear", "kingbeetle", "mondo", "lootmondo", "crab", "snail",
      "ant", "babylove", "babylovefarm",
    }) do
      syncCtrl("combat", k, "combat", k, "toggle")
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
      Atlas.Config.planters.enabled = desired.planters.enabled
      Atlas.Config.planters.method = desired.planters.method
      for nk, nv in pairs(desired.planters.nectar) do
        Atlas.Config.planters.nectar[nk] = (type(nv) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(nv) or nv
      end
      if changedPlanters then
        if els and els.planters and els.planters.method then
          pcall(Atlas.UI.Controls.SetDropdown, els.planters.method, desired.planters.method)
        end
        if els and els.planters and els.planters.nectar then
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
          -- Re-apply desired nectar fields in case a UI mock ignores skipCallback
          for nk, nv in pairs(desired.planters.nectar) do
            Atlas.Config.planters.nectar[nk] = (type(nv) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(nv) or nv
          end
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
      if mk ~= "blacklist" then
        syncCtrl("toys", mk, "memorymatch", mk, "toggle")
      end
    end

    -- Debug / Misc / Antilag
    Atlas.Config.misc.bqbuy2 = (type(desired.misc.bqbuy2) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
      and Atlas.Utils.DeepCopy(desired.misc.bqbuy2)
      or (desired.misc.bqbuy2 or false)
    syncCtrl("toys", "bqbuy", "misc", "bqbuy", "toggle")
    syncCtrl("debug", "autorejoin", "misc", "autorejoin", "toggle", true)
    syncCtrl("debug", "main", "antilag", "main", "toggle")
    syncCtrl("debug", "tokens", "antilag", "tokens", "toggle")
    syncCtrl("debug", "honeytokens", "antilag", "honeytokens", "toggle")
    syncCtrl("debug", "particles", "antilag", "particles", "toggle")

    syncCtrl("toys", "required", "boosters", "required", "toggle")
    syncCtrl("toys", "min", "boosters", "min", "slider")
    syncCtrl("toys", "wanted", "boosters", "wanted", "slider")
    syncCtrl("toys", "fieldsbl", "boosters", "fieldsbl", "dropdown")
    syncCtrl("toys", "allowed", "boosters", "allowed", "dropdown")
    syncCtrl("toys", "boosters", "boosters", "enabled", "toggle")

    Atlas.State.SuppressConfigSave = prevSuppress
    Atlas.State.AutoProgSuppressCancel = prevSupCancel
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
      session.equipCooldowns = {}
      session.equipFailCounts = {}
      session.equipFailBeeCount = 0
      session.beequipNextWake = 0
      session.beequipFailCounts = {}
      session.beequipCooldowns = {}
      session.gearNextWake = 0
      session.gearFailCount = 0
      session.gearFailBeeCount = 0
      session.telemetryNextLog = 0
      session.telemetryPrevHoney = nil
      session.telemetryPrevTime = nil
      session.eventNextWake = 0
      session.slotNextWake = 0
      session.gatesNextRefresh = 0
      session.blenderClaimCooldown = 0
      session.blenderStartCooldown = 0
      session.blenderSpeedUpCooldown = 0
      session.starTreatNextWake = 0
      session.questShrineNextWake = 0
      session.questFeedNextWake = 0
      session.groupChecked = false
      session.androidWarned = false
      session.ticketBudget = nil
      session.ticketLastFreeHoney = nil
      session.completedClaimBears = {}
      session.appliedClaimBears = {}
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
      Atlas.State.AutoProgSuppressCancel = prevSupCancel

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
    end
    AutoProg.RefreshUI()
  end

  function AutoProg.Disable()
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

      AutoProg.RestoreManualBackup()
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("progression", Atlas.Config.toys and Atlas.Config.toys.prog, Atlas.TaskManager.task1, "cancelled", true)
      end
      local restoreRun
      if session.prevIsRunning ~= nil then
        restoreRun = session.prevIsRunning
      else
        restoreRun = (Atlas.State.IsRunning ~= nil and Atlas.State.IsRunning ~= false)
      end
      session.prevIsRunning = nil
      session.equipCooldowns = {}
      session.equipFailCounts = {}
      session.equipFailBeeCount = 0
      session.beequipNextWake = 0
      session.beequipFailCounts = {}
      session.beequipCooldowns = {}
      session.gearNextWake = 0
      session.gearFailCount = 0
      session.gearFailBeeCount = 0
      session.telemetryNextLog = 0
      session.telemetryPrevHoney = nil
      session.telemetryPrevTime = nil
      session.eventNextWake = 0
      session.slotNextWake = 0
      session.gatesNextRefresh = 0
      session.blenderClaimCooldown = 0
      session.blenderStartCooldown = 0
      session.blenderSpeedUpCooldown = 0
      session.starTreatNextWake = 0
      session.questShrineNextWake = 0
      session.questFeedNextWake = 0
      session.groupChecked = false
      session.androidWarned = false
      session.ticketBudget = nil
      session.ticketLastFreeHoney = nil
      session.completedClaimBears = {}
      session.appliedClaimBears = {}
      session.lastAction = nil
      if Atlas.State then
        Atlas.State.LastAutoProgAction = nil
      end
      if Atlas.ThreadManager and Atlas.ThreadManager.Cancel then
        Atlas.ThreadManager:Cancel("autoprog_ui")
      end
      if Atlas.ConfigApply and Atlas.UI and Atlas.UI.Elements then
        Atlas.ConfigApply(Atlas.UI.Elements, restoreRun, true)
      end
      logMsg("AutoProg", "Disabled (manual config restored)")
    end)
    Atlas.State.AutoProgApplying = nil
    if not ok then
      warn("[Atlas.AutoProg.Disable]", err)
      logMsg("AutoProgErr", tostring(err))
    end
    AutoProg.RefreshUI()
  end

  -- === Hybrid Movement Wrapper ===

  function AutoProg.WithTempTween(ctx, needed, fn)
    local cfg = getCfg()
    local wasLocked = (Atlas.State.AutoProgLocked == true)
    local wasEnabled = (cfg.enabled == true)
    local switched = false
    if needed and cfg.movement_mode == "Hybrid" and Atlas.Config.vars.movement ~= "Tween" then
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
            local d = (p - curPos).Magnitude
            if d < bestDist then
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
          if Atlas.Player.Hive and Atlas.Player.Hive.SpawnPos and Atlas.Player.Hive.SpawnPos.Value then
            groundPos = Atlas.Player.Hive.SpawnPos.Value.Position
          end
        end)
        if not groundPos then
          pcall(function()
            if Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.SpawnPos and Atlas.Player.LocalPlayer.SpawnPos.Value then
              groundPos = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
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
      if not disabledMidTrip and curCfg.movement_mode == "Hybrid" then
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
        if not (type(cell) == "table" and cell.Type) then
          return tryX, 1
        end
      end
    end
    return emptyX, emptyY
  end

  local function pickSafeEggToHatch(tel, stats, cfg)
    local prof = P()
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local allowStar = (cfg.auto_star_egg == true) and tel.allNonMythicGiftedInHive
    local reserves = prof.GetEggReserves(tel.color, tel.hasEndgameMask, allowStar, tel.hasHoneyMask)

    -- 1. Free Event bee eggs in inventory
    for evName in pairs((Atlas.Data.ShopItems and Atlas.Data.ShopItems.event) or {}) do
      local k = evName .. "Bee"
      if (tonumber(eggs[k]) or 0) > 0 then
        return k, evName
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

    -- 3. Safe high-value eggs strictly preserving Diamond=5 (Blue), Gold=5
    for _, k in ipairs({ "Mythic", "GiftedDiamond", "GiftedGold", "GiftedSilver", "Silver" }) do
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
          Atlas.Events.PromoCodeEvent:FireServer(code)
          task.wait(0.35)
          local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
          if type(fresh) == "table" and type(fresh.Codes) == "table" then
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

  local function tryFeedStarTreat(ctx, tel, stats, cfg)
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
          session.starTreatNextWake = os.clock() + 1
          logMsg("AutoProg", "Fed Star Treat to " .. evName .. " Bee at x" .. slot.x .. ",y" .. slot.y)
          return "restart"
        elseif feedReason == "cancelled" then
          return "restart"
        end
        session.starTreatNextWake = os.clock() + 30
        return nil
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

    for cat, bestIdx in pairs(tel.bestOwned) do
      if bestIdx and bestIdx > 0 and cat ~= "planters" then
        local bestName = itemsByCat[cat] and itemsByCat[cat][bestIdx]
        if cat == "Hat" and tel.bestOwnedMask then
          bestName = tel.bestOwnedMask
        end
        if bestName and tel.ownedByName[bestName] and now >= (session.equipCooldowns[bestName] or 0) then
          local eq = false
          if cat == "tools" then eq = (stats.EquippedCollector == bestName)
          elseif cat == "sprinklers" then eq = (stats.EquippedSprinkler == bestName)
          elseif cat == "gliders" then eq = (stats.EquippedParachute == bestName)
          else eq = (equippedAcc[cat] == bestName)
          end
          if not eq then
            h.ensureShopItemIndex()
            local shopName = Atlas.Data.ShopItems.shopitems and Atlas.Data.ShopItems.shopitems[bestName]
            local canReach = false
            if shopName == "LavaShop" then
              canReach = (cfg == nil or cfg.movement_mode ~= "Walk") and h.canAccessShop("RedHQ", stats) and (tel.beeCount >= 15)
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
                if Atlas.Events.ItemPackageEvent:InvokeServer("Equip", { Type = bestName, Category = equipCat }) then
                  task.wait(0.25)
                  Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                  return "equipped"
                end
                return "equip_fail"
              end)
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
    if not (ng and ng.canAfford) then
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
      if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", ng.pkg) then
        task.wait(0.25)
        Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
        logMsg("AutoProg", "Purchased " .. ng.itemName .. " from " .. ng.shopName)
        return "restart"
      else
        Atlas.UI.Console.error("[AutoProg] Purchase failed for", ng.itemName, "at", ng.shopName)
        return "buy_fail"
      end
    end)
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

  local function getNextEventGoal(tel, stats, cfg)
    local prof = P()
    local purchasesEggs = (stats.Totals and stats.Totals.Purchases and stats.Totals.Purchases.Eggs) or {}
    local receivedEggs = (stats.Totals and stats.Totals.EggsReceived) or {}

    local function hasEvent(bee)
      local k = bee .. "Bee"
      return (tel.hiveCounts[bee] or 0) > 0 or purchasesEggs[k] or receivedEggs[k] or ((stats.Eggs and stats.Eggs[k]) or 0) > 0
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

    -- Ticket Tent Event Bees (when accessible)
    local tOrder = (tel.color == "Red") and prof.EventBees.RedTicket or prof.EventBees.BlueTicket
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

  local function tryEventOrTicketPurchase(ctx, tel, stats, cfg)
    local h = H()
    local goal = getNextEventGoal(tel, stats, cfg)
    if not goal then
      return nil, nil
    end
    if os.clock() < (session.eventNextWake or 0) then
      return nil, goal
    end

    if goal.kind == "Claimer" then
      local toyName = goal.bee .. " Bee Claimer"
      local toysFolder = workspace:FindFirstChild("Toys") or workspace.Toys
      local toy = toysFolder and toysFolder:FindFirstChild(toyName)
      if toy and toy:FindFirstChild("Platform") then
        local btnText, btnCol = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
        if btnText and btnCol ~= "Red" then
          Atlas.UI.Console.status(nil, "AutoProg: Claiming", goal.bee, "Bee")
          if Atlas.Movement.WalkTo(ctx, toy.Platform.Position, toyName) then
            Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
            task.wait(0.5)
            Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
            if Atlas.Features and Atlas.Features.SyncBeeCountAndFields then
              pcall(Atlas.Features.SyncBeeCountAndFields)
            end
            logMsg("AutoProg", "Claimed " .. goal.bee .. " Bee")
            return "restart", goal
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
        if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", goal.pkg) then
          task.wait(0.25)
          Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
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

  local function tryHatchOrBuySlot(ctx, tel, st, stats, cfg)
    local h = H()
    local prof = P()
    local slotInfo = { text = "Next hive slot: Done (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")" }

    -- Even when hive is full / at cap, hatch unplaced Event Bee eggs onto an empty or surplus non-Event slot
    if type(stats.Eggs) == "table" then
      for evName in pairs((Atlas.Data.ShopItems and Atlas.Data.ShopItems.event) or {}) do
        local evKey = evName .. "Bee"
        if (tonumber(stats.Eggs[evKey]) or 0) > 0 and (tel.hiveCounts[evName] or 0) == 0 then
          local tx, ty = nil, nil
          if tel.beeCount < tel.unlockedSlots then
            local emptyX, emptyY = h.findEmptyHiveCell(stats.Honeycomb, tel.unlockedSlots)
            if emptyX and emptyY then
              tx, ty = pickBestEmptyCellForBee(evName, emptyX, emptyY, stats, tel.unlockedSlots)
            end
          end
          if not (tx and ty) and type(stats.Honeycomb) == "table" then
            local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees)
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
              return "restart", slotInfo
            end
            session.slotNextWake = os.clock() + 15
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
        local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees)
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
      end
      if tx and ty then
        slotInfo.text = "Next hive slot: Hatching Star Egg"
        local okStar, starReason = h.applyHiveEgg(ctx, stats, tx, ty, starKey, "Star Egg")
        if okStar or starReason == "cancelled" then
          return "restart", slotInfo
        end
        session.slotNextWake = os.clock() + 15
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
        local chosenKey, label = pickSafeEggToHatch(tel, stats, cfg)
        if chosenKey then
          local tx, ty = pickBestEmptyCellForBee(label, emptyX, emptyY, stats, tel.unlockedSlots)
          slotInfo.text = "Next hive slot: Hatching " .. label
          local okHatch, hatchReason = h.applyHiveEgg(ctx, stats, tx, ty, chosenKey, label)
          if okHatch or hatchReason == "cancelled" then
            return "restart", slotInfo
          end
          session.slotNextWake = os.clock() + 15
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
              if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", basicPkg) then
                task.wait(0.25)
                Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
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
      local buyBlockedByGear = st.nextGear and st.nextGear.matsReady and slotCost and (st.nextGear.honeyCost <= slotCost)
      if not buyBlockedByGear and h.canAccessShop(shopName, stats) and Atlas.Modules:CanPurchase(slotPkg, stats) and os.clock() >= (session.slotNextWake or 0) then
        Atlas.UI.Console.status(nil, "AutoProg: Buying Hive Slot", tel.beeCount + 1)
        if h.travelToShop(ctx, shopName) then
          task.wait(0.25)
          if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", slotPkg) then
            task.wait(0.25)
            Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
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

  local function tryLevelUpHive(ctx, tel, st, stats, cfg)
    if os.clock() < (session.levelUpNextWake or 0) then
      return nil
    end
    if tel.minBeeLevel >= st.stageLevelFloor then
      return nil
    end
    if type(Atlas.Features.LevelUpHive) ~= "function" then
      return nil
    end
    Atlas.Config.hive.targetlvl = st.stageLevelFloor
    Atlas.Config.hive.buytreats = true
    local okCost, honeyCost = pcall(Atlas.Features.LevelUpHive, nil, true)
    if not okCost or type(honeyCost) ~= "number" or honeyCost < 0 then
      return nil
    end
    local reserved = computeReservedHoney(tel, st, stats or {}, cfg or getCfg())
    local freeHoney = math.max(0, tel.honey - reserved)
    if honeyCost == 0 or freeHoney >= honeyCost then
      local okRun, res, status = pcall(Atlas.Features.LevelUpHive, ctx)
      if okRun and (status == "cancelled" or (res == true and ctx and ctx.cancelled)) then
        session.levelUpNextWake = os.clock() + 1
        return "restart"
      elseif okRun and (status == "purchased" or (status == nil and honeyCost > 0 and res == true)) then
        session.levelUpNextWake = os.clock() + 1
        logMsg("AutoProg", "Purchased treats for hive toward Lv" .. st.stageLevelFloor)
        return "restart"
      elseif okRun and (status == "fed" or status == "done" or (status == nil and honeyCost == 0 and res == nil)) then
        session.levelUpNextWake = os.clock() + 15
        logMsg("AutoProg", "Leveled hive toward Lv" .. st.stageLevelFloor)
        return "restart"
      end
      local trackerWake = (Atlas.State and Atlas.State.Trackers and tonumber(Atlas.State.Trackers.lvlupnextwake)) or 0
      session.levelUpNextWake = math.max(os.clock() + 30, trackerWake)
      return nil
    end

    -- Batched incremental leveling of lowest-level bees within haveTreats + freeHoney
    local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
    if type(lvlMap) == "table" and lvlMap[st.stageLevelFloor] and type(stats) == "table" and type(stats.Honeycomb) == "table" then
      local candidates = {}
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              local cLvl = tonumber(cell.Lvl) or 1
              if cLvl < st.stageLevelFloor then
                table.insert(candidates, { x = x, y = y, startLvl = cLvl, lvl = cLvl, treats = 0 })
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

      local multTbl = stats.ModifierCaches and stats.ModifierCaches.Value and stats.ModifierCaches.Value.TreatBondMultiplier
      local mult = (type(multTbl) == "table" and tonumber(multTbl._)) or 1
      if mult <= 0 then mult = 1 end
      local haveTreats = (stats.Eggs and tonumber(stats.Eggs.Treat)) or 0
      local maxTreats = haveTreats + math.floor(freeHoney / 10000)
      local plannedTotal = 0

      if #candidates > 0 and maxTreats > 0 then
        local maxSteps = math.max(1, #candidates * 25)
        for _ = 1, maxSteps do
          local bestCand = nil
          for _, c in ipairs(candidates) do
            if c.lvl < st.stageLevelFloor then
              local nb = tonumber(lvlMap[c.lvl + 1])
              local bb = tonumber(lvlMap[c.startLvl]) or 0
              if nb and nb > bb then
                if not bestCand or c.lvl < bestCand.lvl or (c.lvl == bestCand.lvl and (c.x < bestCand.x or (c.x == bestCand.x and c.y < bestCand.y))) then
                  bestCand = c
                end
              end
            end
          end
          if not bestCand then break end
          local nextBond = tonumber(lvlMap[bestCand.lvl + 1])
          local baseBond = tonumber(lvlMap[bestCand.startLvl]) or 0
          local newCellTreats = math.max(1, math.ceil((nextBond - baseBond) / (10 * mult)))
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
          if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.TreatShop, "Treat Shop") then
            Atlas.UI.Console.status(nil, "AutoProg: Buying", buyTreats .. "x Treats (incremental)")
            if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", { Category = "Eggs", Type = "Treat", Amount = buyTreats }) then
              task.wait(0.25)
              local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
              if type(fresh) == "table" and fresh.Eggs then
                stats.Eggs = fresh.Eggs
                haveTreats = tonumber(stats.Eggs.Treat) or haveTreats
              else
                haveTreats = haveTreats + buyTreats
              end
            else
              session.levelUpNextWake = os.clock() + 30
              return nil
            end
          else
            if ctx and ctx.cancelled then
              session.levelUpNextWake = os.clock() + 1
              return "restart"
            end
            session.levelUpNextWake = os.clock() + 30
            return nil
          end
        end

        if (tonumber(haveTreats) or 0) > 0 then
          local hivePos = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.SpawnPos and Atlas.Player.LocalPlayer.SpawnPos.Value and Atlas.Player.LocalPlayer.SpawnPos.Value.Position
          if hivePos and Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
            local fedBees = 0
            local feedFailed = false
            for _, c in ipairs(candidates) do
              if c.treats > 0 then
                if ctx and ctx.cancelled then
                  session.levelUpNextWake = os.clock() + 1
                  return "restart"
                end
                local avail = tonumber(haveTreats) or 0
                local feedAmt = math.min(c.treats, avail)
                if feedAmt <= 0 then break end
                local remT, okFeed, newHc, newDisc, newUses = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(c.x, c.y, "Treat", feedAmt, false)
                if okFeed then
                  fedBees = fedBees + 1
                  haveTreats = tonumber(remT) or math.max(0, avail - feedAmt)
                  if stats.Eggs then stats.Eggs.Treat = haveTreats end
                  if newHc then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if stats.Totals and newUses then stats.Totals.EggUses = newUses end
                  Atlas.ClientStatCache(Atlas.Modules.GateManager)
                  task.wait(0.3)
                else
                  feedFailed = true
                  break
                end
              end
            end
            if fedBees > 0 then
              session.levelUpNextWake = os.clock() + (feedFailed and 30 or 1)
              logMsg("AutoProg", "Leveled " .. fedBees .. " bee(s) incrementally toward Lv" .. st.stageLevelFloor)
              return "restart"
            end
          elseif ctx and ctx.cancelled then
            session.levelUpNextWake = os.clock() + 1
            return "restart"
          end
        end
      end
    end
    session.levelUpNextWake = os.clock() + 30
    return nil
  end

  local function tryRollAmuletSafe(ctx, tel, st, stats, cfg)
    if not cfg.auto_amulets then
      return nil
    end
    local prof = P()
    local tierRank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
    local rewardsPopUp = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
      and Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
      and Atlas.Player.LocalPlayer.PlayerGui.ScreenGui:FindFirstChild("RewardsPopUp")

    local function resolvePopup(filterCfg, titleMatch, amuletTypeName, forceAccept, fallbackPassive, freshRewardData, moonCurrentCap)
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
        local titleObj = amuletFrame and amuletFrame:FindFirstChild("Title")
        if titleObj and type(titleObj.Text) == "string" and string.find(titleObj.Text, titleMatch, 1, true) then
          popupMatches = true
        end
      end
      local payloadMatches = (type(freshRewardData) == "table" and type(freshRewardData[1]) == "table"
        and type(freshRewardData[1].Type) == "string" and string.find(freshRewardData[1].Type, titleMatch, 1, true) ~= nil)
      if not popupMatches and not payloadMatches then
        return nil
      end

      local want = false
      if forceAccept then
        want = true
      else
        local okS, res = false, nil
        if filterCfg and Atlas.Features.AmuletUtils and Atlas.Features.AmuletUtils.ShouldReplace then
          okS, res = pcall(Atlas.Features.AmuletUtils.ShouldReplace, filterCfg, amuletTypeName, freshRewardData)
          want = (okS and res == true)
        end
        local infoNew = amuletFrame and amuletFrame:FindFirstChild("InfoNew")
        local txt = infoNew and infoNew.Text
        if (type(txt) ~= "string" or txt == "") and type(freshRewardData) == "table" and type(freshRewardData[1]) == "table"
          and Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
          local okD, d = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, freshRewardData[1])
          if okD and type(d) == "string" then
            txt = d
          end
        end
        if not want and titleMatch == "Moon Amulet" and type(moonCurrentCap) == "number" and moonCurrentCap < 250000 and type(txt) == "string" then
          local clean = string.gsub(txt, ",", "")
          local capNum = tonumber(string.match(clean, "%+(%d+)%s+Capacity"))
          if capNum and capNum > moonCurrentCap then
            want = true
          end
        end
        local missingDef = not (Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amuletTypeName])
        if not want and (not filterCfg or not okS or res == "disable" or missingDef) and fallbackPassive and type(txt) == "string" then
          want = (string.find(txt, "+Passive: " .. fallbackPassive, 1, true) ~= nil)
            or (string.find(txt, fallbackPassive, 1, true) ~= nil)
        end
      end

      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        Atlas.Features.AmuletUtils.ResolvePopupChoice(want, freshRewardData, rewardsPopUp)
      elseif popupMatches then
        local btn = want and rewardsPopUp:FindFirstChild("YesButton") or rewardsPopUp:FindFirstChild("NoButton")
        if btn then
          if Atlas.Runtime and Atlas.Runtime.clickButton then
            Atlas.Runtime.clickButton(btn, rewardsPopUp, 0.25)
          elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
            Atlas.Runtime.fireSignal(btn.MouseButton1Click)
          end
          task.wait(0.25)
        end
      end
      return want and "accepted" or "rejected"
    end

    local function sweepStuckAmuletPopup()
      local titleTxt = nil
      local rewardData = nil
      local isVis = false
      if rewardsPopUp then
        local visOk, vNow = pcall(function() return rewardsPopUp.Visible == true end)
        isVis = (visOk and vNow == true)
        if isVis then
          local amuletFrame = rewardsPopUp:FindFirstChild("AmuletFrame")
          local titleObj = amuletFrame and amuletFrame:FindFirstChild("Title")
          if titleObj and type(titleObj.Text) == "string" and #titleObj.Text > 0 then
            titleTxt = titleObj.Text
          end
        end
      end
      if not titleTxt and type(stats.IncomingAmulets) == "table" then
        for _, incAm in pairs(stats.IncomingAmulets) do
          if type(incAm) == "table" and type(incAm.Type) == "string" and #incAm.Type > 0 then
            titleTxt = incAm.Type
            rewardData = { incAm }
            break
          end
        end
      end
      if type(titleTxt) ~= "string" or titleTxt == "" then
        return false
      end

      if not rewardData then
        local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
        rewardData = (type(lastOff) == "table" and (os.clock() - (lastOff.time or 0)) < 15
          and type(lastOff.type) == "string" and string.find(titleTxt, lastOff.type, 1, true)) and lastOff.data or nil
      end

      local ams = type(stats.Amulets) == "table" and stats.Amulets or {}
      if string.find(titleTxt, "Ant Amulet", 1, true)
        or string.find(titleTxt, "King Beetle Amulet", 1, true)
        or string.find(titleTxt, "Shell Amulet", 1, true)
        or string.find(titleTxt, "Stick Bug Amulet", 1, true) then
        local want = false
        if string.find(titleTxt, "Ant Amulet", 1, true) then
          local newTier = string.match(titleTxt, "^(%w+)%s+Ant Amulet")
          local oldType = type(ams.Ant) == "table" and (ams.Ant.Type or ams.Ant.Tier) or nil
          local oldTier = type(oldType) == "string" and (string.match(oldType, "^(%w+)") or oldType) or nil
          want = (ams.Ant == nil) or ((tierRank[newTier] or 0) > (tierRank[oldTier] or 0))
        elseif string.find(titleTxt, "King Beetle Amulet", 1, true) then
          want = (ams.KingBeetle == nil)
        elseif string.find(titleTxt, "Shell Amulet", 1, true) then
          want = (ams.Shell == nil)
        elseif string.find(titleTxt, "Stick Bug Amulet", 1, true) then
          want = (ams.StickBug == nil)
        end
        if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
          local closed = Atlas.Features.AmuletUtils.ResolvePopupChoice(want, rewardData, rewardsPopUp)
          return closed == true or not rewardsPopUp.Visible
        end
      elseif string.find(titleTxt, "Moon Amulet", 1, true) then
        local isFirstMoon = (tel.moonCapacity == 0) or (ams.Moon == nil)
        local filter = prof.BuildAmuletFilter("Moon", tel.color, "Moon", tel.moonCapacity)
        local outcome = resolvePopup(filter, "Moon Amulet", "Moon Amulet", isFirstMoon, nil, rewardData, tel.moonCapacity)
        return outcome ~= nil and not rewardsPopUp.Visible
      elseif string.find(titleTxt, "Star Amulet", 1, true) then
        local offeredTier = string.match(titleTxt, "^(%w+)%s+Star Amulet")
        local fullName = (offeredTier or "Bronze") .. " Star Amulet"
        local isUpgrade = (tel.currentStarAmuletTier == nil)
          or (offeredTier ~= nil and offeredTier ~= "Supreme" and (tierRank[offeredTier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0))
        local fallbackPassive = (offeredTier == "Supreme") and ((tel.color == "Red") and "Scorching Star" or "Pop Star") or nil
        local filter = prof.BuildAmuletFilter("Star", tel.color, offeredTier or "Bronze", tel.moonCapacity)
        local outcome = resolvePopup(filter, "Star Amulet", fullName, isUpgrade, fallbackPassive, rewardData, tel.moonCapacity)
        return outcome ~= nil and not rewardsPopUp.Visible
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

    local function nearestNavNodeDist(pos)
      local navPos = Atlas.Data and Atlas.Data.NavPositions
      if not (pos and type(navPos) == "table") then return 0 end
      local best = math.huge
      for _, p in pairs(navPos) do
        local d = (p - pos).Magnitude
        if d < best then best = d end
      end
      return best
    end

    local function safeReturnToGround(toyName)
      if Atlas.Config.vars.movement ~= "Tween" then return end
      local hrp = Atlas.Player and Atlas.Player.HRP
      local curPos = hrp and hrp.Position
      local needReturn = (toyName == "Moon Amulet Generator")
        or (curPos and curPos.Y > 65)
        or (curPos and nearestNavNodeDist(curPos) > 25)
      if not needReturn then return end
      local groundPos = nil
      pcall(function()
        if Atlas.Player.Hive and Atlas.Player.Hive.SpawnPos and Atlas.Player.Hive.SpawnPos.Value then
          groundPos = Atlas.Player.Hive.SpawnPos.Value.Position
        end
      end)
      if not groundPos then
        pcall(function()
          if Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.SpawnPos and Atlas.Player.LocalPlayer.SpawnPos.Value then
            groundPos = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
          end
        end)
      end
      groundPos = groundPos or (Atlas.State and Atlas.State.CurrentFieldPos) or Vector3.new(-115, 5, 332)
      local retCtx = { cancelled = false }
      pcall(Atlas.Movement.WalkTo, retCtx, groundPos + Vector3.new(0, 3, 0), "GroundReturn")
      if Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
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
      local function waitForOffer(maxSec)
        local t0 = os.clock()
        while not c.cancelled and (os.clock() - t0) < maxSec do
          local offNow = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
          if (rewardsPopUp and rewardsPopUp.Visible) or (type(offNow) == "table" and (offNow.time or 0) > preOfferTime) then
            return true
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        local offNow = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
        return (rewardsPopUp and rewardsPopUp.Visible) or (type(offNow) == "table" and (offNow.time or 0) > preOfferTime)
      end

      -- Suppress client RewardsPopUp animation while rolling headlessly (ServerOfferReward still delivers payload)
      if Atlas.State then
        Atlas.State._headlessAmuletUntil = os.clock() + 6
      end

      -- 1. Primary: official BSS Activatables.Toys.ButtonEffect
      pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
      local offered = waitForOffer(1.2)

      -- 2. Fallback A: ReplicatedStorage.Events.ToyEvent remote (100% headless, zero UI)
      if not offered and not c.cancelled then
        local toyEv = Atlas.Events and (Atlas.Events:FindFirstChild("ToyEvent") or Atlas.Events.ToyEvent)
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
      local toysFolder = workspace:FindFirstChild("Toys") or workspace.Toys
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

      local reserved = computeReservedHoney(tel, st, stats, cfg)
      local canSpendStar = targetTier and ((targetTier.tier == "Supreme")
        or (st.gearSprint == false and tel.honey >= targetTier.cost * 2 and (tel.honey - targetTier.cost) >= reserved))
      if canSpendStar then
        local amuletTypeName = targetTier.tier .. " Star Amulet"
        local genName = amuletTypeName .. " Generator"
        local toy = toysFolder and toysFolder:FindFirstChild(genName)
        if toy and toy:FindFirstChild("Platform") then
          local btnText, btnCol = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
          if btnText and btnCol ~= "Red" then
            local filter = prof.BuildAmuletFilter("Star", tel.color, targetTier.tier, tel.moonCapacity)
            if filter then
              local isStrictTierUpgrade = (tel.currentStarAmuletTier == nil)
                or ((targetTier.tier ~= "Supreme") and ((tierRank[targetTier.tier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0)))
              local fallbackPassive = (targetTier.tier == "Supreme") and ((tel.color == "Red") and "Scorching Star" or "Pop Star") or nil
              local needTween = (Atlas.Config.vars.movement ~= "Tween" and not Atlas.Config.vars.cannon)
              if needTween and cfg.movement_mode == "Walk" then
                session.starNextWake = os.clock() + 120
              else
                Atlas.UI.Console.status(nil, "AutoProg: Rolling", amuletTypeName)
                local rolledOk = false
                AutoProg.WithTempTween(ctx, needTween, function(c)
                  local gotOffer, freshReward = activateAmuletGenerator(c, toy, genName)
                  if gotOffer then
                    resolvePopup(filter, "Star Amulet", amuletTypeName, isStrictTierUpgrade, fallbackPassive, freshReward, tel.moonCapacity)
                    pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                    rolledOk = true
                  end
                  if Atlas.State then Atlas.State._headlessAmuletUntil = nil end
                end)
                session.starNextWake = os.clock() + (rolledOk and 30 or 60)
                if rolledOk then
                  logMsg("AutoProg", "Rolled " .. amuletTypeName)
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
    if os.clock() >= (session.moonNextWake or 0) and tel.beeCount >= 15 and not tel.moonMaxed then
      local moonCharms = (stats.Eggs and tonumber(stats.Eggs.MoonCharm)) or 0
      local reqCharms = (tel.moonCapacity >= 250000) and 200 or 100
      if moonCharms >= reqCharms and (cfg.movement_mode ~= "Walk") then
        local toysFolder = workspace:FindFirstChild("Toys") or workspace.Toys
        local toy = toysFolder and toysFolder:FindFirstChild("Moon Amulet Generator")
        if toy and toy:FindFirstChild("Platform") then
          local btnText, btnCol = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
          if btnText and btnCol ~= "Red" then
            local filter = prof.BuildAmuletFilter("Moon", tel.color, "Moon", tel.moonCapacity)
            if filter then
              local isFirstMoon = (tel.moonCapacity == 0) or (type(stats.Amulets) ~= "table" or stats.Amulets.Moon == nil)
              Atlas.UI.Console.status(nil, "AutoProg: Rolling Moon Amulet")
              local rolledOk = false
              AutoProg.WithTempTween(ctx, true, function(c)
                local gotOffer, freshReward = activateAmuletGenerator(c, toy, "Moon Amulet Generator")
                if gotOffer then
                  resolvePopup(filter, "Moon Amulet", "Moon Amulet", isFirstMoon, nil, freshReward, tel.moonCapacity)
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  rolledOk = true
                end
                if Atlas.State then Atlas.State._headlessAmuletUntil = nil end
              end)
              session.moonNextWake = os.clock() + (rolledOk and 180 or 60)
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

  local function tryRollGiftedBasic(ctx, tel, st, stats, cfg)
    if cfg.roll_gifted_basic ~= true or tel.hiveGifted.Basic or st.stage < 5 or st.gearSprint then
      return nil
    end
    if os.clock() < (session.giftedBasicNextWake or 0) or tel.honey < 500000000 then
      return nil
    end
    local reserved = computeReservedHoney(tel, st, stats, cfg)
    if (tel.honey - 20000000) < reserved then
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
        local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees)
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

    local eggName = (targetBt == "Basic") and "RoyalJelly" or "Basic"
    local owned = (stats.Eggs and tonumber(stats.Eggs[eggName])) or 0
    if owned <= 0 then
      local buyAmt = (eggName == "RoyalJelly") and 10 or 1
      local shopPos = (eggName == "RoyalJelly") and Atlas.Data.Shops.RoyalJellyShop or Atlas.Data.Shops.BasicEggShop
      local shopLabel = (eggName == "RoyalJelly") and "Royal Jelly Shop" or "Basic Egg Shop"
      local pkg = { Category = "Eggs", Type = eggName, Amount = buyAmt }
      local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
      local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
      local price = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or 10000000
      if (tel.honey - reserved) < price then
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
      Atlas.UI.Console.status(nil, "AutoProg: Buying", buyAmt .. "x " .. eggName .. " (Gifted Basic)")
      if not Atlas.Movement.WalkTo(ctx, shopPos, shopLabel) then
        if ctx and ctx.cancelled then
          return "restart"
        end
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
      task.wait(0.25)
      if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", pkg) then
        task.wait(0.25)
        local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
        if type(fresh) == "table" and fresh.Eggs then stats.Eggs = fresh.Eggs end
      end
      if ((stats.Eggs and tonumber(stats.Eggs[eggName])) or 0) <= 0 then
        session.giftedBasicNextWake = os.clock() + 30
        return nil
      end
    end

    h.disableAutoJellySettings(stats)
    local okRoll, rollReason = h.applyHiveEgg(ctx, stats, targetX, targetY, eggName, "Gifted Basic Roll (" .. eggName .. ")")
    if okRoll then
      session.giftedBasicNextWake = os.clock() + 1
      logMsg("AutoProg", "Rolled " .. eggName .. " for Gifted Basic at x" .. targetX .. ",y" .. targetY)
      return "restart"
    elseif rollReason == "cancelled" then
      return "restart"
    end
    session.giftedBasicNextWake = os.clock() + 30
    return nil
  end

  local function ensureRoyalJellyLocal(ctx, stats, allowPurchase, tel, st, freeHoney)
    local ownedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
    if ownedRJ > 0 then
      return true
    end
    local avail = (type(freeHoney) == "number") and freeHoney or tel.honey
    if not allowPurchase or avail < 2000000 then
      return false
    end
    local maxBatch = (st and st.stage >= 7) and 1000 or ((st and st.stage == 6) and 100 or 10)
    local buyAmount = math.clamp(math.floor(avail / 1000000), 1, maxBatch)
    local pkg = { Category = "Eggs", Type = "RoyalJelly", Amount = buyAmount }
    Atlas.UI.Console.status(nil, "AutoProg: Buying", buyAmount .. "x Royal Jelly")
    if not Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop") then
      return (ctx and ctx.cancelled) and "cancelled" or false
    end
    task.wait(0.25)
    if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", pkg) then
      task.wait(0.25)
      local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
      if type(fresh) == "table" and fresh.Eggs then stats.Eggs = fresh.Eggs end
      return ((stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0) > 0
    end
    return false
  end

  local function tryHiveRoyalJelly(ctx, tel, st, stats, cfg)
    if os.clock() < (session.rjNextWake or 0) or tel.beeCount < 5 then
      return nil
    end
    if st.stage == 6 and tel.discoveredGiftedCount >= 40 then
      return nil
    end
    local h = H()
    local prof = P()
    local ownedRJ = (stats.Eggs and tonumber(stats.Eggs.RoyalJelly)) or 0
    local ng = st.nextGear
    local reserved = computeReservedHoney(tel, st, stats, cfg)
    local freeHoney = math.max(0, tel.honey - reserved)
    local allowBuyRJ = (freeHoney >= 2000000) and ((st.stage >= 6) or (not st.gearSprint and freeHoney >= 50000000 and (not ng or ng.honeyCost > 100000000 or not ng.matsReady)))
    if st.stage == 7 and tel.beeCount < st.stageBeeCap then
      allowBuyRJ = false
    end
    if ownedRJ <= 0 and not allowBuyRJ then
      return nil
    end

    -- Pick safe slot based on stage
    local slotX, slotY, reason = nil, nil, nil
    local jellySettings = {}
    if st.stage <= 5 then
      -- Early/Mid Mixed Hive Hygiene: replace non-gifted Basic bees toward Music/Baby/Carpenter
      local targets = prof.MixedHiveTargets[tel.color] or {}
      local missingCore = false
      for reqBee, reqCnt in pairs(targets) do
        if (tel.hiveCounts[reqBee] or 0) < reqCnt then
          missingCore = true
          break
        end
      end
      if missingCore and #tel.basicUngiftedSlots > 0 then
        slotX = tel.basicUngiftedSlots[1].x
        slotY = tel.basicUngiftedSlots[1].y
        reason = "Mixed Hygiene"
      end
    elseif st.stage == 6 then
      -- Safe Gifted Discovery (non-Mythic, non-Event, non-unique Gifted)
      local bestScore = math.huge
      if type(stats.Honeycomb) == "table" then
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
                      slotX, slotY = x, y
                    end
                  end
                end
              end
            end
          end
        end
      end
      if ownedRJ >= 5 or allowBuyRJ then
        jellySettings = { RollToGifted = true }
      end
      reason = "Gifted Discovery"
    elseif st.stage == 7 then
      -- Target Colored Hive (ONLY AFTER SSA & Stage 5 gear; never burn RJ when only Basic or Event bees remain)
      local _, neededCounts = prof.BuildTargetHiveCounts(tel.color, cfg.target_bees)
      local hasRollableNeed = false
      local allNeedMythic = true
      for beeName, req in pairs(neededCounts) do
        local rar = h.getBeeRarity(beeName)
        if beeName ~= "Basic" and rar ~= "Event" and (tel.hiveCounts[beeName] or 0) < req then
          hasRollableNeed = true
          if rar ~= "Mythic" then
            allNeedMythic = false
          end
        end
      end
      if not hasRollableNeed then
        return nil
      end
      if allNeedMythic and (ownedRJ >= 10 or allowBuyRJ) then
        jellySettings = { RollToMythic = true }
      end
      local bestScore = math.huge
      if type(stats.Honeycomb) == "table" then
        for xKey, col in pairs(stats.Honeycomb) do
          local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
          if x and type(col) == "table" then
            for yKey, cell in pairs(col) do
              local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if y and type(cell) == "table" and type(cell.Type) == "string" then
                local rar = h.getBeeRarity(cell.Type)
                local req = neededCounts[cell.Type] or 0
                local have = tel.hiveCounts[cell.Type] or 0
                if rar and rar ~= "Event" and not (req > 0 and have <= req) then
                  local score = (h.isCellGifted(cell) and 100 or 0) + (rar == "Mythic" and 50 or 0)
                  if score < bestScore then
                    bestScore = score
                    slotX, slotY = x, y
                  end
                end
              end
            end
          end
        end
      end
      reason = "Target " .. tel.color .. " Hive"
    end

    if not (slotX and slotY) then
      return nil
    end

    local ready = ensureRoyalJellyLocal(ctx, stats, allowBuyRJ, tel, st, freeHoney)
    if ready == "cancelled" then
      return "restart"
    elseif not ready then
      session.rjNextWake = os.clock() + 15
      return nil
    end

    if h.setAutoJellySettings then
      h.setAutoJellySettings(stats, jellySettings)
    else
      h.disableAutoJellySettings(stats)
    end
    local okRJ, rjReason = h.applyHiveEgg(ctx, stats, slotX, slotY, "RoyalJelly", "Royal Jelly (" .. tostring(reason) .. ")")
    if okRJ then
      session.rjNextWake = os.clock() + 1
      return "restart"
    elseif rjReason == "cancelled" then
      return "restart"
    end
    session.rjNextWake = os.clock() + 15
    return nil
  end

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

  local function getIngredientReserve(ingType, tel)
    if not ingType then return 0 end
    if ingType == "Gumdrops" then
      return (not (tel and tel.hasGummy)) and 2500 or 50
    elseif ingType == "MoonCharm" then
      return (not (tel and tel.moonMaxed)) and 200 or 0
    elseif ingType == "RoyalJelly" then
      return 10
    elseif ingType == "Stinger" then
      return (not (tel and tel.hasVicious)) and 250 or 0
    elseif ingType == "Ticket" or ingType == "StarTreat" or ingType == "SpiritPetal"
      or (tel and ingType == tel.starTreatKey) or ingType == resolveSpiritPetalKey()
      or FORBIDDEN_DONATE_ITEMS[ingType] then
      return math.huge
    end
    return 0
  end

  local function collectActiveQuestNeeds(stats, cfg)
    local needs = { donate = {}, feed = {}, craft = {} }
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

    local function resolveCraftRecipe(tDef)
      local explicit = tDef.Item or tDef.Ingredient or tDef.Recipe
      if explicit and type(bRecipes) == "table" and bRecipes[explicit] then
        return explicit
      end
      if type(tDef.Description) == "string" and type(bRecipes) == "table" then
        for rName in pairs(bRecipes) do
          local disp = (type(eggTypes) == "table" and type(eggTypes[rName]) == "table" and eggTypes[rName].DisplayName) or rName
          if string.find(tDef.Description, disp, 1, true) or string.find(tDef.Description, rName, 1, true) then
            return rName
          end
        end
      end
      return nil
    end

    for _, qEntry in ipairs(active) do
      local qName = type(qEntry) == "table" and qEntry.Name or nil
      local qDef = qName and qTypes[qName]
      if type(qDef) == "table" and type(qDef.Tasks) == "table" and (not qDef.Hidden) and (qDef.Theme ~= "Xmas" or (cfg and cfg.do_beesmas == true and Atlas.State.IsBeesmas == true)) then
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
                  item = tDef.Item or tDef.Ingredient or (type(tDef.Tag) == "string" and tDef.Tag or nil),
                  amount = rem,
                  desc = tDef.Description,
                })
              elseif tDef.Type == "Use Items" and tDef.Item ~= "RoyalJelly" then
                table.insert(needs.feed, {
                  npc = qDef.NPC,
                  quest = qDef.Name or qName,
                  item = tDef.Item,
                  amount = rem,
                  desc = tDef.Description,
                })
              elseif tDef.Type == "Craft Ingredients" then
                local rName = resolveCraftRecipe(tDef)
                if rName then
                  table.insert(needs.craft, {
                    npc = qDef.NPC,
                    quest = qDef.Name or qName,
                    recipe = rName,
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
    local goalCost = tonumber(eventGoal.cost) or 0
    if goalCost > 0 and haveTix >= goalCost + ticketCost and ticketCost <= 10 then
      return true, ticketCost
    end
    if st and st.gearSprint == true and ticketCost <= 3 and haveTix >= 30 then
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
    local bs, readyCount = h.computeBlenderReadyCount(stats)
    if bs then
      if readyCount >= (bs.Count or 1) and os.clock() >= (session.blenderClaimCooldown or 0) then
        local okClaim = h.defaultBlenderClaim(ctx)
        if ctx and ctx.cancelled then
          return "restart"
        end
        session.blenderClaimCooldown = os.clock() + 30
        if okClaim then
          logMsg("AutoProg", "Claimed Blender (" .. tostring(bs.Recipe) .. " x" .. tostring(bs.Count) .. ")")
          task.wait(0.25)
          Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
          return "restart"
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
            pcall(h.defaultBlenderClaim, ctx)
            task.wait(0.25)
            Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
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
    if cfg.craft_gear_mats and st.nextGear then
      for _, req in ipairs(st.nextGear.allMissingMats or st.nextGear.missingMats or {}) do
        local rName = req.Cost and req.Cost.Type
        if rName then
          table.insert(rawCandidates, {
            recipe = rName,
            needed = math.max(1, (req.Cost.Amount or 1) - (eggs[rName] or 0)),
            label = req.Item,
          })
        end
      end
    end
    if questNeeds and type(questNeeds.craft) == "table" then
      for _, qc in ipairs(questNeeds.craft) do
        table.insert(rawCandidates, {
          recipe = qc.recipe,
          needed = math.max(1, qc.amount or 1),
          label = qc.quest or "Quest",
        })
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

    local candidates = {}
    local seenRecipe = {}
    local function pushCand(rName, neededAmt, lbl)
      if not rName or seenRecipe[rName] then return end
      seenRecipe[rName] = true
      table.insert(candidates, { recipe = rName, needed = neededAmt, label = lbl })
    end
    for _, cand in ipairs(rawCandidates) do
      pushCand(cand.recipe, cand.needed, cand.label)
      local parentRec = cand.recipe and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cand.recipe]
      local pIng = type(parentRec) == "table" and (parentRec.Ingredients or parentRec.Costs)
      if type(pIng) == "table" then
        for k, v in pairs(pIng) do
          local ingCat, ingType, ingAmt
          if type(v) == "table" then ingCat, ingType, ingAmt = v.Category, v.Type or k, v.Amount or 1
          elseif type(k) == "string" and type(v) == "number" then ingCat, ingType, ingAmt = "Eggs", k, v
          end
          if ingCat ~= "Honey" and ingType and type(ingAmt) == "number" and ingAmt > 0 and Atlas.Modules.BlenderRecipes[ingType] then
            local rsv = getIngredientReserve(ingType, tel)
            if rsv ~= math.huge then
              local needSub = ingAmt * cand.needed
              local availSub = math.max(0, (eggs[ingType] or 0) - rsv)
              if availSub < needSub then
                pushCand(ingType, math.max(1, needSub - availSub), tostring(cand.label) .. " -> " .. tostring(cand.recipe))
              end
            end
          end
        end
      end
    end

    for _, cand in ipairs(candidates) do
      local rName = cand.recipe
      local recipe = rName and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[rName]
      if type(recipe) == "table" then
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
                local rsv = getIngredientReserve(ingType, tel)
                local avail = (rsv == math.huge) and 0 or math.max(0, (eggs[ingType] or 0) - rsv)
                maxCraft = math.min(maxCraft, math.floor(avail / ingAmt))
              end
            end
          end
        end
        if maxCraft > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Crafting", maxCraft .. "x", rName, "for", cand.label)
          if h.defaultBlenderStart(ctx, rName, maxCraft, false) then
            task.wait(0.25)
            Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
            return "restart"
          elseif ctx and ctx.cancelled then
            return "restart"
          end
          session.blenderStartCooldown = os.clock() + 30
          return nil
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
        local npcsFolder = workspace and (workspace:FindFirstChild("NPCs") or workspace.NPCs)
        local shrineObj = npcsFolder and npcsFolder:FindFirstChild("Wind Shrine")
        local shrinePlat = shrineObj and shrineObj:FindFirstChild("Platform")
        if shrinePlat and Atlas.Events and Atlas.Events.WindShrineDonation and Atlas.Events.WindShrineTrigger then
          for _, need in ipairs(questNeeds.donate) do
            local dItem, dAmt = nil, 0
            local function isSafeDonateItem(k)
              if not k or FORBIDDEN_DONATE_ITEMS[k] or k == tel.starTreatKey or k == resolveSpiritPetalKey() then
                return false
              end
              if type(eggTypes) == "table" and type(eggTypes[k]) == "table" and eggTypes[k].DonatableToWindShrine == false then
                return false
              end
              return true
            end
            if need.item then
              if isSafeDonateItem(need.item) then
                local rsv = getIngredientReserve(need.item, tel)
                local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[need.item]) or 0) - rsv)
                if avail >= 1 then
                  dItem = need.item
                  dAmt = math.min(avail, math.max(1, tonumber(need.amount) or 1))
                end
              end
            else
              for _, candKey in ipairs(SAFE_GENERIC_DONATE) do
                if isSafeDonateItem(candKey) then
                  local rsv = getIngredientReserve(candKey, tel)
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
                local okDon = pcall(Atlas.Events.WindShrineDonation.InvokeServer, Atlas.Events.WindShrineDonation, dItem, dAmt)
                task.wait(0.5)
                pcall(Atlas.Events.WindShrineTrigger.FireServer, Atlas.Events.WindShrineTrigger)
                task.wait(0.5)
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                session.questShrineNextWake = os.clock() + 30
                if okDon then
                  logMsg("AutoProg", "Donated " .. dAmt .. "x " .. dItem .. " to Wind Shrine for " .. tostring(need.quest))
                  return "restart"
                end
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

    -- 2. Active Quest: Use Items (Feed Bees safe treats/fruits)
    if #(questNeeds.feed or {}) > 0 and os.clock() >= (session.questFeedNextWake or 0) then
      for _, need in ipairs(questNeeds.feed) do
        local fItem = need.item
        if fItem and SAFE_FEED_ITEMS[fItem] then
          local rsv = getIngredientReserve(fItem, tel)
          local avail = (rsv == math.huge) and 0 or math.max(0, (tonumber(eggs[fItem]) or 0) - rsv)
          local feedAmt = math.min(avail, math.max(1, tonumber(need.amount) or 1), 1000)
          if feedAmt >= 1 and type(stats.Honeycomb) == "table" then
            local fx, fy, bestLvl = nil, nil, math.huge
            for xKey, col in pairs(stats.Honeycomb) do
              local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
              if x and type(col) == "table" then
                for yKey, cell in pairs(col) do
                  local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
                  if y and type(cell) == "table" and type(cell.Type) == "string" then
                    local lvl = tonumber(cell.Lvl) or 1
                    if lvl < bestLvl then
                      bestLvl = lvl
                      fx, fy = x, y
                    end
                  end
                end
              end
            end
            local spawnPosVal = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.SpawnPos
            local hivePos = spawnPosVal and spawnPosVal.Value and spawnPosVal.Value.Position
            if fx and fy and hivePos and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg then
              Atlas.UI.Console.status(nil, "AutoProg: Feeding", feedAmt .. "x", fItem, "for", need.npc or "Quest")
              if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
                local remCount, okFeed, newHc, newDisc, newUses =
                  Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(fx, fy, fItem, feedAmt, false)
                if okFeed then
                  if stats.Eggs and remCount ~= nil then stats.Eggs[fItem] = remCount end
                  if newHc then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if stats.Totals and newUses then stats.Totals.EggUses = newUses end
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  session.questFeedNextWake = os.clock() + 5
                  logMsg("AutoProg", "Fed " .. feedAmt .. "x " .. fItem .. " for " .. tostring(need.quest))
                  return "restart"
                elseif ctx and ctx.cancelled then
                  return "restart"
                end
                session.questFeedNextWake = os.clock() + 30
                return nil
              elseif ctx and ctx.cancelled then
                return "restart"
              end
              session.questFeedNextWake = os.clock() + 30
              return nil
            end
          end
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
    local reserved = computeReservedHoney(tel, st, stats or {}, cfg or getCfg())
    local slotCost = nil
    if (tel.beeCount or 0) < (st and st.stageBeeCap or 50) then
      slotCost = getNextHiveSlotCost(tel, stats or {})
      if slotCost and slotCost > 0 then
        reserved = math.max(reserved, slotCost)
      end
    end
    local freeHoney = math.max(0, (tel.honey or 0) - reserved)
    if freeHoney <= 0 then
      return nil
    end

    local budgetPct, maxSinglePct = 0.08, 0.03
    if eventGoal.kind == "TicketBee" and (eventGoal.bee == "Tabby" or eventGoal.bee == "Photon") then
      budgetPct, maxSinglePct = 0.15, 0.05
    elseif eventGoal.kind == "TicketItem" then
      if (tel.beeCount or 0) < 25 then
        return nil
      end
      budgetPct, maxSinglePct = 0.10, 0.04
    end

    local maxSinglePrice = freeHoney * maxSinglePct
    if slotCost and slotCost > 0 then
      maxSinglePrice = math.min(maxSinglePrice, slotCost * 0.20)
    end
    if maxSinglePrice <= 0 then
      return nil
    end

    return {
      freeHoney = freeHoney,
      budgetPct = budgetPct,
      maxSinglePrice = maxSinglePrice,
      slotCost = slotCost,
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
          if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", ticketPkg) then
            bought = bought + 1
            spent = spent + curPrice
            task.wait(0.15)
            local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
            if type(fresh) == "table" then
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
    local BLUE_META = {
      Pinecone = 45, ["Festive Wreath"] = 38, ["Reindeer Antlers"] = 36, Beret = 35, ["Candy Ring"] = 35,
      ["Camphor Lip Balm"] = 32, ["Elf Cap"] = 30, ["Bubble Light"] = 30, Whistle = 28, ["Snow Tiara"] = 28,
      ["Beesmas Tree Hat"] = 26, Kazoo = 25, ["Charm Bracelet"] = 24, ["Beekeeper's Medal"] = 24,
      ["Paper Angel"] = 20, Icicles = 18, ["Bead Lizard"] = 16, Paperclip = 15, Sweatband = 15,
      Snowglobe = 15, Thimble = 10, Bandage = 10, ["Bottle Cap"] = 10,
    }
    local RED_META = {
      ["Demon Talisman"] = 42, Poinsettia = 40, ["Horn Ornament"] = 38, ["Festive Wreath"] = 38,
      ["Electric Candle"] = 35, ["Rose Headband"] = 35, ["Pink Shades"] = 34, ["Toy Drum"] = 32,
      ["Heroic Helm"] = 30, ["Autumn Sunhat"] = 28, Whistle = 28, Kazoo = 25, Thumbtack = 24,
      ["Charm Bracelet"] = 24, ["Beekeeper's Medal"] = 24, ["Warm Scarf"] = 22, ["Beesmas Top"] = 20,
      ["Camo Bandana"] = 18, ["Bang Snap"] = 16, Sweatband = 15, Thimble = 10, Bandage = 10,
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
      score = score + (meta[bqFile.T] or 0)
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

      -- P0: claim Inbox items into Storage before they expire
      if #inbox > 0 and storageHasSpace then
        local best = nil
        for _, f in ipairs(inbox) do
          local i = info(f, "Inbox")
          if i and not cooled(i) and (not best or i.score > best.score) then
            best = i
          end
        end
        if best then
          return plan("Keep", best)
        end
      end

      local caseSize = tonumber(bq.CaseSize) or 0
      if caseSize <= 0 then
        return nil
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

      if occupied >= caseSize then
        -- Full Case: store dead unequipped entries, then swap clearly weaker entries for better ones
        local canStore = storageHasSpace
        for _, i in ipairs(caseInfos) do
          if not i.equipped and not cooled(i) and (canStore or i.def.Permanent == true) then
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
        local worst = nil
        for _, i in ipairs(caseInfos) do
          if not cooled(i) and i.score >= 0 then
            if not worst or i.score < worst.score or (i.score == worst.score and not i.equipped and worst.equipped) then
              worst = i
            end
          end
        end
        if worst and (canStore or worst.def.Permanent == true) then
          for _, c in ipairs(candidates) do
            if c.score >= worst.score + 15 then
              if feasible(c, worst, worst.cellKey) then
                if worst.equipped then
                  return plan("Unequip", worst)
                end
                return plan("Store", worst)
              end
            else
              break
            end
          end
        end
      end

      -- P1: equip unequipped Case entries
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

    local nowTxt = Atlas.State and Atlas.State.LastStatusText
    if type(nowTxt) ~= "string" or nowTxt == "" or nowTxt == "Started" then
      local t1 = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
      if t1 == "convert" then
        nowTxt = "Converting honey at Hive"
      elseif t1 == "sprouts" then
        nowTxt = "Farming Sprout"
      elseif t1 == "mobs" then
        nowTxt = "Clearing Mobs"
      elseif t1 == "autoquest" then
        nowTxt = "Working on Bear Quest"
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
      local ng = st.nextGear
      local questsPaused = desired and desired.autoquest and (desired.autoquest.enabled ~= true)
      if st.goalReached then
        whyTxt = "Goal reached (" .. tostring(cfg.after_goal or "Farm") .. " mode)"
      elseif st.gearSprint and ng then
        if ng.canAfford then
          whyTxt = "Gear Sprint — ready to buy " .. ng.itemName
        elseif ng.matsReady and (ng.honeyCost or 0) > 0 then
          whyTxt = "Gear Sprint — saving " .. fmtNum(ng.honeyCost) .. " Honey for " .. ng.itemName .. (questsPaused and " (quests paused)" or "")
        else
          local miss = (type(ng.missingSummary) == "table" and #ng.missingSummary > 0) and table.concat(ng.missingSummary, ", ") or "materials"
          whyTxt = "Gear Sprint — need " .. miss .. " for " .. ng.itemName .. (questsPaused and " (quests paused)" or "")
        end
      elseif ng and ng.matsReady and not ng.canAfford and (ng.honeyCost or 0) > 0 then
        whyTxt = "Saving " .. fmtNum(ng.honeyCost) .. " Honey for " .. ng.itemName
      elseif st.stage == 6 and not tel.hasTargetSsaPassive then
        if tel.discoveredGiftedCount < 40 then
          whyTxt = string.format("Discovering Gifted Bees (%d/40) for SSA", tel.discoveredGiftedCount)
        else
          local pass = (tel.color == "Red") and "Scorching Star" or "Pop Star"
          whyTxt = "Saving 10B Honey to roll " .. pass .. " SSA"
        end
      elseif slotCostNum and tel.beeCount < (st.stageBeeCap or 50) then
        whyTxt = string.format("Growing hive to %d bees (next slot: %s Honey)", st.stageBeeCap or 50, fmtNum(slotCostNum))
      elseif ng then
        local miss = (type(ng.missingSummary) == "table" and #ng.missingSummary > 0) and table.concat(ng.missingSummary, ", ") or ng.itemName
        whyTxt = "Working toward " .. ng.itemName .. " (" .. miss .. ")"
      elseif desired and desired.autoquest and desired.autoquest.enabled then
        whyTxt = "Completing Stage " .. tostring(st.stage) .. " quests & farming " .. tostring(desired.autofarm.field1)
      elseif desired and desired.autofarm and desired.autofarm.field1 then
        whyTxt = "Farming " .. tostring(desired.autofarm.field1) .. " for Stage " .. tostring(st.stage)
      end
      if reservedHoney and reservedHoney > 0 and not string.find(whyTxt, "Reserved", 1, true) and not string.find(whyTxt, "saving", 1, true) and not string.find(whyTxt, "Saving", 1, true) then
        whyTxt = whyTxt .. " • Reserved: " .. fmtNum(reservedHoney)
      end
    end

    return {
      now = nowTxt,
      why = whyTxt,
      last = lastAct,
    }
  end

  refreshUI = function(customTel, customSt, customSlotText, customDesired, customStats)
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

    local stageRatio = 0
    local badgeTxt = isOn and "ACTIVE" or "IDLE"
    local badgeBg = isOn and Color3.fromRGB(30, 118, 72) or Color3.fromRGB(52, 58, 72)
    local badgeFg = isOn and Color3.fromRGB(218, 255, 232) or Color3.fromRGB(205, 214, 230)

    local goalIconId = "rbxassetid://10734977012"
    local goalIconTint = Color3.fromRGB(255, 168, 76)
    local goalBadgeTxt = "0%"
    local goalBadgeBg = Color3.fromRGB(42, 74, 126)
    local goalBadgeFg = Color3.fromRGB(224, 238, 255)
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
        if st.goalReached then
          badgeTxt = "COMPLETE"
          badgeBg = Color3.fromRGB(34, 112, 172)
          badgeFg = Color3.fromRGB(224, 245, 255)
        elseif st.gearSprint then
          badgeTxt = "GEAR SPRINT"
          badgeBg = Color3.fromRGB(168, 108, 24)
          badgeFg = Color3.fromRGB(255, 244, 214)
        end
      end

      cachedStatus.hiveText = string.format("%d/%d Bees • Avg Lv %.1f • Gifted %d/40", tel.beeCount, tonumber(cfg.target_bees) or 50, tel.avgBeeLevel, tel.discoveredGiftedCount)

      local reservedHoney = computeReservedHoney(tel, st, stats or {}, cfg)

      if type(stats) == "table" and tel.beeCount < st.stageBeeCap and Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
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

      local evGoal = nil
      if type(stats) == "table" then
        local okEv, resEv = pcall(getNextEventGoal, tel, stats, cfg)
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

      if st.nextGear then
        local ng = st.nextGear
        goalIconId = "rbxassetid://10734977012"
        goalIconTint = Color3.fromRGB(255, 168, 76)
        cachedStatus.itemText = ng.itemName .. (ng.canAfford and " (Ready)" or "")
        cachedStatus.reqText = ng.reqText
        if ng.canAfford then
          goalBadgeTxt = "READY"
          goalBadgeBg = Color3.fromRGB(30, 128, 72)
          goalBadgeFg = Color3.fromRGB(220, 255, 232)
        else
          goalBadgeTxt = tostring(ng.goalPct or 0) .. "%"
        end
        local hCost = tonumber(ng.honeyCost) or 0
        goalFillRatio = (hCost > 0) and math.clamp((tel.honey or 0) / hCost, 0, 1) or (ng.canAfford and 1 or 0)
        local resTag = (reservedHoney > 0) and (" • Reserved: " .. fmtNum(reservedHoney)) or ""
        goalBarLbl = "Honey: " .. fmtNum(tel.honey) .. " / " .. fmtNum(hCost) .. resTag
      elseif not tel.hasTargetSsaPassive and cfg.auto_amulets then
        local pass = (tel.color == "Red") and "Scorching Star" or "Pop Star"
        goalIconId = "rbxassetid://10709818626"
        goalIconTint = Color3.fromRGB(250, 208, 78)
        cachedStatus.itemText = "Supreme Star Amulet (" .. pass .. ")"
        cachedStatus.reqText = string.format("%d/40 Gifted Types • 10B Honey", tel.discoveredGiftedCount)
        local gPct = math.floor(math.clamp(tel.discoveredGiftedCount / 40, 0, 1) * 100 + 0.5)
        goalBadgeTxt = gPct .. "%"
        goalFillRatio = math.clamp((tel.honey or 0) / 10000000000, 0, 1)
        goalBarLbl = "Honey: " .. fmtNum(tel.honey) .. " / 10B" .. (reservedHoney > 0 and (" • Reserved: " .. fmtNum(reservedHoney)) or "")
      else
        goalIconId = "rbxassetid://10709818626"
        goalIconTint = Color3.fromRGB(110, 210, 255)
        cachedStatus.itemText = "Target " .. tostring(tel.color) .. " Hive & Levels"
        cachedStatus.reqText = "Min Lv " .. string.format("%.1f", tel.minBeeLevel) .. "/" .. tostring(cfg.target_level) .. " • Target " .. tostring(tel.color) .. " Hive"
        local lvRatio = math.clamp((tel.minBeeLevel or 0) / math.max(1, tonumber(cfg.target_level) or 12), 0, 1)
        goalFillRatio = lvRatio
        if st.goalReached then
          goalBadgeTxt = "DONE"
          goalBadgeBg = Color3.fromRGB(34, 112, 172)
          goalBadgeFg = Color3.fromRGB(224, 245, 255)
        else
          goalBadgeTxt = math.floor(lvRatio * 100 + 0.5) .. "%"
        end
        goalBarLbl = string.format("Min Level: %.1f / %d", tel.minBeeLevel or 0, tonumber(cfg.target_level) or 12)
      end

      local d = desired or AutoProg.BuildDesiredConfig(tel, st, stats or {}, cfg)
      desired = d
      fieldName = d and d.autofarm and d.autofarm.field1
      local questBadge = d.autoquest.enabled and "<font color=\"#5aff78\">ON</font>" or "<font color=\"#f5c242\">Sprint Pause</font>"
      local planterBadge = d.planters.enabled and "<font color=\"#5aff78\">Nectar</font>" or "OFF"
      local beequipBadge = (cfg.auto_beequips ~= false) and "<font color=\"#5aff78\">ON</font>" or "OFF"
      cachedStatus.subsystemsText = string.format(
        "<b>%s</b> • %s\nQuests: %s • Planters: %s • Beequips: %s",
        tostring(fieldName or "None"),
        tostring(d.convert.defaultmask or "None"),
        questBadge,
        planterBadge,
        beequipBadge
      )

      local purpose = buildLivePurpose(tel, st, cfg, d, reservedHoney, slotCostNum, evGoal)
      cachedStatus.nowText = "Now: <font color=\"#8ad4ff\">" .. tostring(purpose.now) .. "</font>"
      cachedStatus.whyText = "Why: " .. tostring(purpose.why)
      cachedStatus.lastText = "Last: " .. tostring(purpose.last)
    else
      local purpose = buildLivePurpose(nil, nil, cfg, nil, 0, nil, nil)
      cachedStatus.nowText = "Now: <font color=\"#8ad4ff\">" .. tostring(purpose.now) .. "</font>"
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
          fPct = math.floor((ft.fieldTime or 0) / tot * 100 + 0.5)
          tPct = math.floor((ft.travelTime or 0) / tot * 100 + 0.5)
          cPct = math.max(0, 100 - fPct - tPct)
        end
        local aborts = ft.stuckAborts or 0
        local rateStr = (Atlas.Utils and Atlas.Utils.FormatNumber) and Atlas.Utils.FormatNumber(rate) or tostring(rate)
        effRateStr = tostring(rateStr) .. "/s"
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
      end
      if progUI.stage_fill then
        progUI.stage_fill.Size = UDim2.new(stageRatio, 0, 1, 0)
      end
      if progUI.goal_icon then
        progUI.goal_icon.Image = goalIconId
        progUI.goal_icon.ImageColor3 = goalIconTint
      end
      if progUI.goal_badge then
        progUI.goal_badge.Text = goalBadgeTxt
        progUI.goal_badge.BackgroundColor3 = goalBadgeBg
        progUI.goal_badge.TextColor3 = goalBadgeFg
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
          progUI.field_icon.ImageColor3 = Color3.fromRGB(130, 185, 255)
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

    if session.lastStageLog ~= st.stageName .. tostring(st.gearSprint) then
      session.lastStageLog = st.stageName .. tostring(st.gearSprint)
      logMsg("AutoProg", "Stage=" .. st.stageName .. " sprint=" .. tostring(st.gearSprint) .. " bees=" .. tel.beeCount .. " field=" .. tostring(desired.autofarm.field1) .. " mask=" .. tostring(desired.convert.defaultmask))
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
        local prevApplying = Atlas.State.AutoProgApplying
        local prevSuppress = Atlas.State.SuppressConfigSave
        Atlas.State.AutoProgApplying = true
        Atlas.State.SuppressConfigSave = true
        AutoProg.RestoreManualBackup()
        Atlas.Config.autoprog.enabled = false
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
        if ctx then ctx.cancelled = true end
        Atlas.State.SuppressConfigSave = prevSuppress
        Atlas.State.AutoProgApplying = prevApplying
        refreshUI(tel, st, nil, desired, stats)
        return true
      end
      refreshUI(tel, st, nil, desired, stats)
      session.nextWake = os.clock() + 5
      return
    end

    if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
      pcall(Atlas.Features.DismissBeePopUp, 0)
    end

    -- 1. Free promo codes
    if tryRedeemCodes(ctx, stats) == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 2. Feed Star Treat to priority Event Bee
    if tryFeedStarTreat(ctx, tel, stats, cfg) == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 3. Auto-equip best already owned item
    if tryEquipBestOwned(ctx, tel, stats, cfg) == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 3.5. Auto-manage and equip Beequips (BeequipEvent protocol observed in live dump)
    if tryManageBeequips(ctx, tel, stats, cfg) == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 4. Next Gear item purchase
    if tryBuyNextGear(ctx, tel, st, stats, cfg) == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 5. Event Bee / Diamond Egg (400t) / Star Treat (1000t)
    local evRes, eventGoal = tryEventOrTicketPurchase(ctx, tel, stats, cfg)
    if evRes == "restart" then
      refreshUI(tel, st, nil, desired, stats)
      return true
    end

    -- 6. Safe Egg hatch or Hive Slot up to stage cap
    local slotRes, slotInfo = tryHatchOrBuySlot(ctx, tel, st, stats, cfg)
    refreshUI(tel, st, slotInfo and slotInfo.text, desired, stats)
    if slotRes == "restart" then
      return true
    end

    -- 7. Hive leveling up to stage floor
    if tryLevelUpHive(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 8. Star / Moon Amulet roll
    if tryRollAmuletSafe(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    local questNeeds = collectActiveQuestNeeds(stats, cfg)

    -- 8.2. Blender craft for next gear materials or active Craft quest tasks
    if tryBlenderCraft(ctx, tel, st, stats, cfg, questNeeds, eventGoal) == "restart" then
      return true
    end

    -- 8.3. Active Quest special tasks (Donate To Wind Shrine, Use Items / Feed Bees)
    if tryQuestSpecialSteps(ctx, tel, st, stats, cfg, questNeeds) == "restart" then
      return true
    end

    -- 8.5. Auto Roll Gifted Basic Bee (Stage 5+ spare Honey)
    if tryRollGiftedBasic(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 9. Mixed Hygiene / Gifted Discovery / Target Hive RJ
    if tryHiveRoyalJelly(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 10. Optional cheap Tickets
    if tryBuyCheapTicket(ctx, tel, st, eventGoal, stats, cfg) == "restart" then
      return true
    end

    session.nextWake = os.clock() + 2
    return
  end
end
