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
    blenderClaimCooldown = 0,
    levelUpNextWake = 0,
    giftedBasicNextWake = 0,
    rjNextWake = 0,
    equipCooldowns = {},
    gearNextWake = 0,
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
      hasVicious = false,
      hasGummy = false,
      hasBuoyant = false,
      hasTadpole = false,
      hasPrecise = false,
      hasSpicy = false,
      hasVector = false,
      babyCount = 0,
      musicCount = 0,
      carpenterCount = 0,
      tickets = 0,
      stingers = 0,
      gumdrops = 0,
      antPasses = 0,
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
    tel.babyCount = tel.hiveCounts.Baby or 0
    tel.musicCount = tel.hiveCounts.Music or 0
    tel.carpenterCount = tel.hiveCounts.Carpenter or 0

    -- Check BSS group membership & Goo Badge
    if type(stats.Groups) == "table" then
      for _, gid in pairs(stats.Groups) do
        if gid == 3982592 then
          tel.inBssGroup = true
          break
        end
      end
    end
    tel.gooBadge = (type(stats.Badges) == "table" and tonumber(stats.Badges.Goo)) or 0

    -- Count Gifted Bee Types from stats.DiscoveredGifted / DiscoveredGiftedBees / GiftedBees / DiscoveredBees + Hive fallback
    local giftedMap = {}
    for _, keyName in ipairs({ "DiscoveredGifted", "DiscoveredGiftedBees", "GiftedBees" }) do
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
    local beeTypes = Atlas.Modules and Atlas.Modules.BeeTypes
    if type(beeTypes) == "table" and next(beeTypes) ~= nil then
      local allPresent = true
      local checkedAny = false
      for beeName, def in pairs(beeTypes) do
        if type(def) == "table" and (def.Rarity == "Common" or def.Rarity == "Rare" or def.Rarity == "Epic" or def.Rarity == "Legendary") then
          checkedAny = true
          if not tel.hiveGifted[beeName] then
            allPresent = false
            break
          end
        end
      end
      tel.allNonMythicGiftedInHive = checkedAny and allPresent
    end

    -- Eggs / Resources
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    tel.tickets = tonumber(eggs.Ticket) or 0
    tel.stingers = tonumber(eggs.Stinger) or 0
    tel.gumdrops = tonumber(eggs.Gumdrops) or 0
    tel.antPasses = tonumber(eggs.AntPass) or 0
    tel.starTreats = tonumber(eggs[tel.starTreatKey]) or tonumber(eggs.StarTreat) or 0
    tel.starEggs = tonumber(eggs.Star) or tonumber(eggs.StarEgg) or 0
    tel.diamondEggs = tonumber(eggs.Diamond) or 0
    tel.goldEggs = tonumber(eggs.Gold) or 0
    tel.spiritPetals = tonumber(eggs[resolveSpiritPetalKey()]) or tonumber(eggs.SpiritPetal) or 0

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
                local honeyCost = 0
                local canAfford = true
                local matsReady = true

                for _, cost in ipairs(costs) do
                  if type(cost) == "table" then
                    if cost.Category == "Honey" then
                      honeyCost = tonumber(cost.Amount) or 0
                      if tel.honey < honeyCost then
                        table.insert(reqLines, "<font color=\"#ff6040\">" .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
                        canAfford = false
                      else
                        table.insert(reqLines, "<font color=\"#5aff5a\">" .. Atlas.Utils.FormatNumber(honeyCost) .. " Honey</font>")
                      end
                    else
                      local display = h.getEggDisplayName(cost.Type, cost.Category)
                      local amt = tonumber(cost.Amount) or 1
                      local okHas, hasIt = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.PlayerHas, cost, stats)
                      if okHas and hasIt then
                        table.insert(reqLines, "<font color=\"#5aff5a\">" .. amt .. "x " .. display .. "</font>")
                      else
                        table.insert(reqLines, "<font color=\"#ff6040\">" .. amt .. "x " .. display .. "</font>")
                        canAfford = false
                        matsReady = false
                        if cfg.craft_gear_mats and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] then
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

                local entry = {
                  itemName = itemName,
                  shopName = shopName,
                  pkg = pkg,
                  stage = stageGroup.stage,
                  honeyCost = honeyCost,
                  canAfford = canAfford,
                  matsReady = matsReady,
                  reqText = "Requirements:\n" .. table.concat(reqLines, "\n"),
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

  function AutoProg.BuildDesiredConfig(tel, st, stats, cfg)
    local field1, bestBlue, bestRed, bestWhite = pickOptimalFields(tel, st.stage, cfg)
    local isRed = (cfg.hive_color == "Red")
    local gates = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}
    local moveMode = (cfg.movement_mode == "Tween") and "Tween" or "Walk"
    local hasPlanters = tel.ownedPlanterCount > 0
    local allowedPlanters = hasPlanters and buildAllowedPlantersMap(tel) or false

    if Atlas.State.AutoProgLocked and Atlas.Config and Atlas.Config.autoquest and type(Atlas.Config.autoquest.claim) == "table" then
      for bearName in pairs(session.appliedClaimBears) do
        if Atlas.Config.autoquest.claim[bearName] == nil then
          session.completedClaimBears[bearName] = true
        end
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
        fuzzbombs = isRed and (tel.hiveCounts.Fuzzy or 0) > 0,
        leaves = true,
        marks = (tel.carpenterCount > 0),
        precise = isRed and tel.hasPrecise,
        precisemark = isRed and tel.hasPrecise,
        precisemarkstand = false,
        showers = true,
        clouds = true,
        balloons = (not isRed) and (tel.hasBuoyant or st.stage >= 7),
        ignorehoney = true,
        farmposenabled = false,
        farmposition = false,
        priority = false,
        dupedtokens2 = false,
        guiding = false,
        guidingfieldsbl = false,
        badges = false,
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
        instant = (st.stage >= 5),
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
          ["Bee Bear"] = (cfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true),
        },
        bestbluefield = bestBlue,
        bestredfield = bestRed,
        bestwhitefield = bestWhite,
        goomethod = "Passive",
        xmas = (cfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true),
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
        memorymatch = (tel.beeCount >= 10),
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
        beebear = (cfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true),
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
        ant = (tel.beeCount >= 20 and tel.antPasses > 0),
        antpass = false,
        snail = (cfg.farm_snail == true and tel.beeCount >= 25),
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
          blacklistedfields = false,
          harvestatpercentage = true,
          harvestat = 100,
          harvestaftertime = true,
          timetoharvest = 2,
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
      toys = {
        enabled = true,
        interrupt = true,
        intwhitelist = false,
        honeystorm = (tel.beeCount >= 25),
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
        basic = (tel.beeCount >= 10),
        mega = (tel.beeCount >= 15 and gates.BadgeGuild == true),
        night = false,
        extreme = (tel.beeCount >= 35),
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
        bqbuy = false,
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
      boosters = { enabled = false },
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
      tostring(desired.autofarm.bubbles),
      tostring(desired.autofarm.flames),
      tostring(desired.autofarm.fuzzbombs),
      tostring(desired.autofarm.blooms),
      tostring(desired.autofarm.balloons),
      tostring(desired.autofarm.marks),
      tostring(desired.autofarm.precise),
      tostring(desired.autofarm.pop),
      tostring(desired.autofarm.scorching),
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
      tostring(desired.combat.crab),
      tostring(desired.combat.snail),
      tostring(desired.combat.ant),
      tostring(desired.combat.spider),
      tostring(desired.combat.mantis),
      tostring(desired.combat.scorpion),
      tostring(desired.combat.werewolf),
      tostring(desired.combat.babylove),
      tostring(desired.planters.enabled),
      tostring(desired.planters.nectar.preset),
      serializeMap(desired.planters.nectar.allowedplanters),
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
      tostring(desired.antilag.main),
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
        Atlas.Config[cfgSec][cfgKey] = valCopy
        return
      end
      if kind == "toggle" then
        pcall(Atlas.UI.Controls.ToggleSwitch, elem, valCopy, skipCb)
      elseif kind == "dropdown" then
        pcall(Atlas.UI.Controls.SetDropdown, elem, valCopy)
      elseif kind == "slider" then
        pcall(Atlas.UI.Controls.SetSlider, elem, valCopy)
      end
      if not elem.Value1 then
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
    syncCtrl("farming", "badgesclaim", "autofarm", "badgesclaim", "toggle")
    syncCtrl("farming", "honey", "convert", "honey", "toggle")
    syncCtrl("farming", "defaultmask", "convert", "defaultmask", "dropdown")
    syncCtrl("farming", "balloon", "convert", "balloon", "toggle")
    syncCtrl("farming", "precisestand", "convert", "precisestand", "toggle")
    syncCtrl("farming", "instant", "convert", "instant", "toggle")
    syncCtrl("farming", "instants", "convert", "instants", "dropdown")
    syncCtrl("farming", "sprouts", "sprouts", "enabled", "toggle")
    syncCtrl("farming", "collect", "sprouts", "collect", "toggle")
    syncCtrl("farming", "plant", "sprouts", "plant", "toggle")

    -- Quests
    syncCtrl("quests", "enabled", "autoquest", "enabled", "toggle")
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
        or (Atlas.Config.planters.nectar.preset ~= desired.planters.nectar.preset)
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
            pcall(Atlas.UI.Controls.SetDropdown, els.planters.nectar.preset, desired.planters.nectar.preset)
          end
          if els.planters.nectar.allowedplanters then
            local apCopy = (type(desired.planters.nectar.allowedplanters) == "table" and Atlas.Utils and Atlas.Utils.DeepCopy)
              and Atlas.Utils.DeepCopy(desired.planters.nectar.allowedplanters)
              or desired.planters.nectar.allowedplanters
            pcall(Atlas.UI.Controls.SetDropdown, els.planters.nectar.allowedplanters, apCopy)
          end
          -- Re-apply desired nectar fields after SetDropdown(preset) triggers onPreset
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

    -- Toys, Dispensers, Memory Match, Hive
    syncCtrl("toys", "enabled", "toys", "enabled", "toggle")
    syncCtrl("toys", "wealthclock", "toys", "wealthclock", "toggle")
    syncCtrl("toys", "honeystorm", "toys", "honeystorm", "toggle")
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
    syncCtrl("debug", "autorejoin", "misc", "autorejoin", "toggle", true)
    syncCtrl("debug", "main", "antilag", "main", "toggle")
    syncCtrl("debug", "tokens", "antilag", "tokens", "toggle")
    syncCtrl("debug", "honeytokens", "antilag", "honeytokens", "toggle")
    syncCtrl("debug", "particles", "antilag", "particles", "toggle")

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
      session.gearNextWake = 0
      session.eventNextWake = 0
      session.slotNextWake = 0
      session.gatesNextRefresh = 0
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
      logMsg("AutoProg", "Enabled (color=" .. tostring(cfg.hive_color) .. " bees=" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. " stage=" .. st.stageName .. ")")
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
      session.gearNextWake = 0
      session.eventNextWake = 0
      session.slotNextWake = 0
      session.gatesNextRefresh = 0
      session.completedClaimBears = {}
      session.appliedClaimBears = {}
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

    if switched then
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
    if not cfg.use_star_treats or tel.starTreats <= 0 then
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
          logMsg("AutoProg", "Fed Star Treat to " .. evName .. " Bee at x" .. slot.x .. ",y" .. slot.y)
          return "restart"
        elseif feedReason == "cancelled" then
          return "restart"
        end
      end
    end
    return nil
  end

  local function tryEquipBestOwned(ctx, tel, stats, cfg)
    local h = H()
    local itemsByCat = (Atlas.Data.ShopItems and Atlas.Data.ShopItems.items) or {}
    local equippedAcc = type(stats.EquippedAccessories) == "table" and stats.EquippedAccessories or {}
    local now = os.clock()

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
                  return c.cancelled and "cancelled" or "failed"
                end
                local equipCat = (cat == "tools" and "Collector") or (cat == "sprinklers" and "Sprinkler") or (cat == "gliders" and "Parachute") or "Accessory"
                task.wait(0.25)
                if Atlas.Events.ItemPackageEvent:InvokeServer("Equip", { Type = bestName, Category = equipCat }) then
                  task.wait(0.25)
                  Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                  return "equipped"
                end
                return "failed"
              end)
              if equipRes == "equipped" or equipRes == "cancelled" then
                return "restart"
              end
              session.equipCooldowns[bestName] = os.clock() + 30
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
    if os.clock() < (session.gearNextWake or 0) then
      return nil
    end
    local h = H()
    local needTween = (ng.shopName == "LavaShop") or (ng.shopName == "DiamondMaskShop" and not tel.hasGlider)
    Atlas.UI.Console.status(nil, "AutoProg: Buying gear", ng.itemName, "from", ng.shopName)
    local res = AutoProg.WithTempTween(ctx, needTween, function(c)
      if not h.travelToShop(c, ng.shopName) then
        return c.cancelled and "restart" or "fail"
      end
      task.wait(0.25)
      if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", ng.pkg) then
        task.wait(0.25)
        Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
        logMsg("AutoProg", "Purchased " .. ng.itemName .. " from " .. ng.shopName)
        return "restart"
      else
        Atlas.UI.Console.error("[AutoProg] Failed to buy", ng.itemName)
        return "fail"
      end
    end)
    if res == "restart" then
      return "restart"
    end
    session.gearNextWake = os.clock() + 15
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

    -- Ticket Tent Star Treat (1000t) if use_star_treats enabled and ungifted Event Bee waiting
    if cfg.buy_ticket_shop_items and cfg.use_star_treats == true and (next(tel.eventUngifted) ~= nil) and tel.starTreats == 0 and tel.beeCount >= 25 then
      local pkg = { Category = "Eggs", Type = tel.starTreatKey, Amount = 1 }
      local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
      local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
      local costTix = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or 1000
      return { kind = "TicketItem", label = "Star Treat", pkg = pkg, cost = costTix }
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
      local okRun, res = pcall(Atlas.Features.LevelUpHive, ctx)
      if okRun and honeyCost > 0 and res == true then
        session.levelUpNextWake = os.clock() + 1
        logMsg("AutoProg", "Purchased treats for hive toward Lv" .. st.stageLevelFloor)
        return "restart"
      elseif okRun and honeyCost == 0 and res == nil then
        session.levelUpNextWake = os.clock() + 15
        logMsg("AutoProg", "Leveled hive toward Lv" .. st.stageLevelFloor)
        return "restart"
      elseif okRun and res == true and ctx and ctx.cancelled then
        session.levelUpNextWake = os.clock() + 1
        return "restart"
      end
      session.levelUpNextWake = os.clock() + 30
      return nil
    end

    -- Incremental single lowest-level bee upgrade (+1 level within freeHoney)
    local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
    if type(lvlMap) == "table" and lvlMap[st.stageLevelFloor] and type(stats) == "table" and type(stats.Honeycomb) == "table" then
      local lowX, lowY, lowLvl = nil, nil, st.stageLevelFloor
      for xKey, col in pairs(stats.Honeycomb) do
        local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if x and type(col) == "table" then
          for yKey, cell in pairs(col) do
            local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
            if y and type(cell) == "table" and type(cell.Type) == "string" then
              local cLvl = tonumber(cell.Lvl) or 1
              if cLvl < lowLvl then
                lowX, lowY, lowLvl = x, y, cLvl
              end
            end
          end
        end
      end
      if lowX and lowY then
        local curBond = tonumber(lvlMap[lowLvl]) or 0
        local nextBond = tonumber(lvlMap[lowLvl + 1])
        if nextBond and nextBond > curBond then
          local multTbl = stats.ModifierCaches and stats.ModifierCaches.Value and stats.ModifierCaches.Value.TreatBondMultiplier
          local mult = (type(multTbl) == "table" and tonumber(multTbl._)) or 1
          if mult <= 0 then mult = 1 end
          local needTreats = math.max(1, math.ceil((nextBond - curBond) / (10 * mult)))
          local haveTreats = (stats.Eggs and tonumber(stats.Eggs.Treat)) or 0
          local buyTreats = math.max(0, needTreats - haveTreats)
          local buyCost = buyTreats * 10000
          if freeHoney >= buyCost then
            if buyTreats > 0 then
              if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.TreatShop, "Treat Shop") then
                Atlas.UI.Console.status(nil, "AutoProg: Buying", buyTreats .. "x Treats (Lv" .. lowLvl .. "->" .. (lowLvl + 1) .. ")")
                if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", { Category = "Eggs", Type = "Treat", Amount = buyTreats }) then
                  task.wait(0.25)
                  local fresh = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                  if type(fresh) == "table" and fresh.Eggs then
                    stats.Eggs = fresh.Eggs
                    haveTreats = tonumber(stats.Eggs.Treat) or haveTreats
                  end
                else
                  session.levelUpNextWake = os.clock() + 30
                  return nil
                end
              else
                session.levelUpNextWake = os.clock() + ((ctx and ctx.cancelled) and 1 or 15)
                return (ctx and ctx.cancelled) and "restart" or nil
              end
            end
            if (tonumber(haveTreats) or 0) >= needTreats then
              local hivePos = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.SpawnPos and Atlas.Player.LocalPlayer.SpawnPos.Value and Atlas.Player.LocalPlayer.SpawnPos.Value.Position
              if hivePos and Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
                local remT, okFeed, newHc, newDisc, newUses = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(lowX, lowY, "Treat", needTreats, false)
                if okFeed then
                  if stats.Eggs then stats.Eggs.Treat = remT end
                  if newHc then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if stats.Totals and newUses then stats.Totals.EggUses = newUses end
                  Atlas.ClientStatCache(Atlas.Modules.GateManager)
                  task.wait(0.3)
                  session.levelUpNextWake = os.clock() + 1
                  logMsg("AutoProg", "Leveled cell x" .. lowX .. ",y" .. lowY .. " Lv" .. lowLvl .. "->" .. (lowLvl + 1))
                  return "restart"
                end
              elseif ctx and ctx.cancelled then
                session.levelUpNextWake = os.clock() + 1
                return "restart"
              end
            end
          end
        end
      end
    end
    session.levelUpNextWake = os.clock() + 30
    return nil
  end

  local function tryRollAmuletSafe(ctx, tel, st, stats, cfg)
    if not cfg.auto_amulets or tel.beeCount < 15 then
      return nil
    end
    local prof = P()
    local rewardsPopUp = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
      and Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
      and Atlas.Player.LocalPlayer.PlayerGui.ScreenGui:FindFirstChild("RewardsPopUp")

    local function resolvePopup(filterCfg, titleMatch, amuletTypeName, forceAccept, fallbackPassive)
      if not (rewardsPopUp and rewardsPopUp.Visible) then
        return nil
      end
      local amuletFrame = rewardsPopUp:FindFirstChild("AmuletFrame")
      local titleObj = amuletFrame and amuletFrame:FindFirstChild("Title")
      if not (titleObj and string.find(titleObj.Text or "", titleMatch, 1, true)) then
        return nil
      end
      local want = false
      if forceAccept then
        want = true
      else
        local okS, res = false, nil
        if Atlas.Features.AmuletUtils and Atlas.Features.AmuletUtils.ShouldReplace then
          okS, res = pcall(Atlas.Features.AmuletUtils.ShouldReplace, filterCfg, amuletTypeName)
          want = (okS and res == true)
        end
        local missingDef = not (Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amuletTypeName])
        if (not okS or res == "disable" or missingDef) and fallbackPassive then
          local infoNew = amuletFrame:FindFirstChild("InfoNew")
          local txt = infoNew and infoNew.Text
          want = (type(txt) == "string" and string.find(txt, "+Passive: " .. fallbackPassive, 1, true) ~= nil) or false
        end
      end
      local btn = want and rewardsPopUp:FindFirstChild("YesButton") or rewardsPopUp:FindFirstChild("NoButton")
      if btn then
        local clickSig = btn.MouseButton1Click
        if clickSig then
          if Atlas.Runtime and Atlas.Runtime.fireSignal then
            Atlas.Runtime.fireSignal(clickSig)
          elseif type(firesignal) == "function" then
            pcall(firesignal, clickSig)
          end
          if rewardsPopUp.Visible then
            local conns = (Atlas.Runtime and Atlas.Runtime.getConnections) and Atlas.Runtime.getConnections(clickSig) or nil
            if type(conns) == "table" then
              for _, conn in ipairs(conns) do
                if type(conn) == "table" and conn.Connected ~= false and type(conn.Function) == "function" then
                  pcall(conn.Function)
                end
              end
            end
          end
        end
        task.wait(0.25)
      end
      return want and "accepted" or "rejected"
    end

    -- 1. Star Amulet / SSA (Check discoveredGiftedCount OR authoritative live ToyButtonText!)
    if os.clock() >= (session.starNextWake or 0) then
      local tierRank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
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
              local isStrictTierUpgrade = (targetTier.tier ~= "Supreme") and ((tierRank[targetTier.tier] or 0) > (tierRank[tel.currentStarAmuletTier] or 0))
              local fallbackPassive = (targetTier.tier == "Supreme") and ((tel.color == "Red") and "Scorching Star" or "Pop Star") or nil
              local needTween = (Atlas.Config.vars.movement ~= "Tween" and not Atlas.Config.vars.cannon)
              if needTween and cfg.movement_mode == "Walk" then
                session.starNextWake = os.clock() + 120
              else
                Atlas.UI.Console.status(nil, "AutoProg: Rolling", amuletTypeName)
                local rolledOk = false
                AutoProg.WithTempTween(ctx, needTween, function(c)
                  if Atlas.Movement.WalkTo(c, toy.Platform.Position, genName) then
                    Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
                    local t0 = os.clock()
                    while not c.cancelled and (os.clock() - t0) < 3 do
                      Atlas.Services.RunService.Heartbeat:Wait()
                      if rewardsPopUp and rewardsPopUp.Visible then break end
                    end
                    resolvePopup(filter, "Star Amulet", amuletTypeName, isStrictTierUpgrade, fallbackPassive)
                    pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                    rolledOk = true
                  end
                end)
                session.starNextWake = os.clock() + 30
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
              Atlas.UI.Console.status(nil, "AutoProg: Rolling Moon Amulet")
              local rolledOk = false
              AutoProg.WithTempTween(ctx, true, function(c)
                if Atlas.Movement.WalkTo(c, toy.Platform.Position, "Moon Amulet Generator") then
                  Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
                  local t0 = os.clock()
                  while not c.cancelled and (os.clock() - t0) < 3 do
                    Atlas.Services.RunService.Heartbeat:Wait()
                    if rewardsPopUp and rewardsPopUp.Visible then break end
                  end
                  resolvePopup(filter, "Moon Amulet", "Moon Amulet", false, nil)
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  rolledOk = true
                end
              end)
              session.moonNextWake = os.clock() + 180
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
        return "restart"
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
      return "cancelled"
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

  local function tryBlenderCraft(ctx, tel, st, stats, cfg)
    if not cfg.craft_gear_mats or not st.nextGear or not (Atlas.State.Gates and Atlas.State.Gates.gates and Atlas.State.Gates.gates.BadgeGuild) then
      return nil
    end
    local h = H()
    local bs, readyCount = h.computeBlenderReadyCount(stats)
    if bs then
      if readyCount >= (bs.Count or 1) and os.clock() >= (session.blenderClaimCooldown or 0) then
        if h.defaultBlenderClaim(ctx) then
          session.blenderClaimCooldown = os.clock() + 30
          task.wait(0.25)
          Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
          return "restart"
        end
      end
      return nil
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    for _, req in ipairs(st.nextGear.allMissingMats or st.nextGear.missingMats or {}) do
      local rName = req.Cost and req.Cost.Type
      local recipe = rName and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[rName]
      if type(recipe) == "table" then
        local needed = math.max(1, (req.Cost.Amount or 1) - (eggs[rName] or 0))
        local maxCraft = needed
        local ingredients = recipe.Ingredients or recipe.Costs
        if type(ingredients) == "table" then
          for k, v in pairs(ingredients) do
            local ingCat, ingType, ingAmt
            if type(v) == "table" then ingCat, ingType, ingAmt = v.Category, v.Type or k, v.Amount or 1
            elseif type(k) == "string" and type(v) == "number" then ingCat, ingType, ingAmt = "Eggs", k, v
            end
            if type(ingAmt) == "number" and ingAmt > 0 then
              if ingCat == "Honey" then maxCraft = math.min(maxCraft, math.floor(tel.honey / ingAmt))
              elseif ingType then maxCraft = math.min(maxCraft, math.floor((eggs[ingType] or 0) / ingAmt))
              end
            end
          end
        end
        if maxCraft > 0 then
          Atlas.UI.Console.status(nil, "AutoProg: Crafting", maxCraft .. "x", rName, "for", req.Item)
          if h.defaultBlenderStart(ctx, rName, maxCraft, false) then
            task.wait(0.25)
            Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
            return "restart"
          end
        end
      end
    end
    return nil
  end

  local function tryBuyCheapTicket(ctx, tel, eventGoal, stats, cfg)
    if not cfg.buy_cheap_tickets or not eventGoal or tel.tickets >= (eventGoal.cost or 9999) then
      return nil
    end
    if os.clock() < (session.ticketNextWake or 0) or tel.beeCount < 10 then
      return nil
    end
    local ticketPkg = { Category = "Eggs", Type = "Ticket", Amount = 1 }
    local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, ticketPkg, stats)
    local cEntry = (okCost and type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
    local price = (type(cEntry) == "table" and tonumber(cEntry.Amount)) or nil
    local maxSpend = tel.honey * ((tonumber(cfg.max_ticket_honey_pct) or 5) / 100)
    if price and price > 0 and tel.honey >= price and price <= maxSpend then
      local dest = Atlas.Data.Shops.EventShop or Vector3.new(-230, 16, 400)
      Atlas.UI.Console.status(nil, "AutoProg: Buying 1 Ticket (" .. Atlas.Utils.FormatNumber(price) .. ")")
      if Atlas.Movement.WalkTo(ctx, dest, "Ticket Shop") then
        task.wait(0.25)
        if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", ticketPkg) then
          task.wait(0.25)
          Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
          session.ticketNextWake = os.clock() + 1
          return "restart"
        end
      end
    end
    session.ticketNextWake = os.clock() + 30
    return nil
  end

  -- === Live UI Dashboard Updater ===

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
    cachedStatus.statusText = isOn and "Status: Active (Manual config backed up)" or "Status: Idle"
    if tel and st then
      local sprintTag = st.gearSprint and " [GEAR SPRINT]" or (st.goalReached and " [COMPLETE]" or "")
      cachedStatus.stageText = "Stage: " .. st.stageName .. sprintTag
      cachedStatus.hiveText = string.format("Hive: %d/%d Bees | Avg Lv %.1f | Gifted %d/40", tel.beeCount, tonumber(cfg.target_bees) or 50, tel.avgBeeLevel, tel.discoveredGiftedCount)
      if customSlotText then
        cachedStatus.slotText = customSlotText
      elseif tel.beeCount >= st.stageBeeCap then
        cachedStatus.slotText = (tel.beeCount >= (cfg.target_bees or 50)) and ("Next hive slot: Done (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")") or ("Next hive slot: Held until Stage 7 (" .. tel.beeCount .. "/" .. tostring(cfg.target_bees) .. ")")
      else
        local slotCostText = nil
        if type(stats) == "table" and Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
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
            local amt = type(cEntry) == "table" and tonumber(cEntry.Amount) or nil
            if amt then
              slotCostText = "Next hive slot: " .. Atlas.Utils.FormatNumber(amt) .. " Honey (" .. tel.beeCount .. "/" .. st.stageBeeCap .. ")"
            end
          end
        end
        cachedStatus.slotText = slotCostText or ("Next hive slot: Farming (" .. tel.beeCount .. "/" .. st.stageBeeCap .. ")")
      end
      if st.nextGear then
        cachedStatus.itemText = "Next item: " .. st.nextGear.itemName .. (st.nextGear.canAfford and " (Ready)" or "")
        cachedStatus.reqText = st.nextGear.reqText
      elseif not tel.hasTargetSsaPassive and cfg.auto_amulets then
        local pass = (tel.color == "Red") and "Scorching Star" or "Pop Star"
        cachedStatus.itemText = "Next item: Supreme Star Amulet (" .. pass .. ")"
        cachedStatus.reqText = "Requirements:\n" .. tel.discoveredGiftedCount .. "/40 Gifted Types, 10B Honey"
      else
        cachedStatus.itemText = "Next item: Target Hive & Levels"
        cachedStatus.reqText = "Requirements:\nLv " .. string.format("%.1f", tel.minBeeLevel) .. "/" .. tostring(cfg.target_level) .. " | Target " .. tel.color .. " Hive"
      end
      local d = customDesired or AutoProg.BuildDesiredConfig(tel, st, stats or {}, cfg)
      cachedStatus.subsystemsText = string.format(
        "Active: Field=%s | Mask=%s | Quests=%s | Planters=%s",
        tostring(d.autofarm.field1),
        tostring(d.convert.defaultmask),
        d.autoquest.enabled and "ON" or "Sprint Pause",
        d.planters.enabled and "Nectar" or "OFF"
      )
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

    -- 8.5. Auto Roll Gifted Basic Bee (Stage 5+ spare Honey)
    if tryRollGiftedBasic(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 9. Mixed Hygiene / Gifted Discovery / Target Hive RJ
    if tryHiveRoyalJelly(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 10. Blender craft for next gear materials
    if tryBlenderCraft(ctx, tel, st, stats, cfg) == "restart" then
      return true
    end

    -- 11. Optional cheap Tickets
    if tryBuyCheapTicket(ctx, tel, eventGoal, stats, cfg) == "restart" then
      return true
    end

    session.nextWake = os.clock() + 2
    return
  end
end
