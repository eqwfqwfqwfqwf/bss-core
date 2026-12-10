-- ============================================================================
-- Atlas BSS :: data/prog_profiles.lua
-- Stage profiles, Blue/Red gear ladders, hive targets, egg reserves,
-- planter drop matrix, safe sticker allowlist & amulet templates
-- ============================================================================

return function(Atlas)
  Atlas.Data = Atlas.Data or {}

  -- Helper: render raw AmuletTypes.Mods item description using StatModifiers.Description
  local function renderModDesc(modItem)
    if type(modItem) ~= "table" then
      return nil
    end
    if type(modItem.Desc) == "string" and #modItem.Desc > 0 then
      return modItem.Desc
    end
    if modItem.RandomizedParams and type(modItem.Params) == "table" and modItem.Params.Color and modItem.Type == "BeeAttack" and modItem.Op == "Add" then
      return "+1 Bee Attack"
    end
    local statMods = Atlas.Modules and Atlas.Modules.StatModifiers
    if type(statMods) == "table" and type(statMods.Description) == "function" then
      local clone = {}
      for k, v in pairs(modItem) do
        clone[k] = v
      end
      if type(clone.Value) == "table" then
        clone.Value = clone.Value[1] or 0
      end
      local ok, desc = pcall(Atlas.ClientStatCache, statMods.Description, clone)
      if ok and type(desc) == "string" and #desc > 0 then
        return desc
      end
    end
    return nil
  end

  local function isGoodMoonDesc(txt)
    if type(txt) ~= "string" then
      return false
    end
    return string.find(txt, "Bond From Treats", 1, true) ~= nil
      or string.find(txt, "Honey Per Pollen", 1, true) ~= nil
      or string.find(txt, "Instant Conversion", 1, true) ~= nil
  end

  Atlas.Data.AutoProgProfiles = {
    -- Evergreen non-expired promo codes (expired codes pruned to avoid rejoin spam)
    PromoCodes = {
      public = {
        "38217",
        "BeesBuzz123",
        "Bopmaster",
        "Connoisseur",
        "Crawlers",
        "Roof",
        "Wax",
      },
      group = {
        "ClubBean",
        "Nectar",
        "GumdropsForScience",
      },
    },

    StarAmuletTiers = {
      { tier = "Bronze", gifted = 5, cost = 25000000 },
      { tier = "Silver", gifted = 10, cost = 50000000 },
      { tier = "Gold", gifted = 20, cost = 250000000 },
      { tier = "Diamond", gifted = 30, cost = 1000000000 },
      { tier = "Supreme", gifted = 40, cost = 10000000000 },
    },

    -- Calibrated level floors (prevents draining all honey into treats at 5-25 bees)
    StageLevelFloors = {
      [1] = 3,
      [2] = 5,
      [3] = 7,
      [4] = 8,
      [5] = 10,
      [6] = 12,
      [7] = 12,
    },

    -- Skips known trap items (Jar, Mega-Jug, Pulsar, Scissors, Electro-Magnet, Golden Rake, Spark Staff)
    -- M6 fix: 25-bee Mountaintop items live in Stage 4 with Glider & Porcelain Dipper before Beekeeper's Boots.
    -- Both Clay Planters included in Stage 3 for optimal planter rotation & Swirled Wax drops.
    GetGearLadder = function(color, firstPetal)
      local isRed = (color == "Red")
      local isBoth = (firstPetal == "Both (Belt -> Wand)" or firstPetal == "Both (Wand -> Belt)")
      local wandFirst = (firstPetal == "Petal Wand" or firstPetal == "Both (Wand -> Belt)")
      local petalFirst = wandFirst and { "Petal Wand", "Petal Belt" } or { "Petal Belt", "Petal Wand" }
      local stage5Items = isBoth and {
        petalFirst[1],
        petalFirst[2],
        "Diamond Drenchers",
        "PesticidePlanter",
        "Coconut Canister",
        "Coconut Clogs",
        isRed and "Demon Mask" or "Diamond Mask",
      } or {
        petalFirst[1],
        "Diamond Drenchers",
        "PesticidePlanter",
        "Coconut Canister",
        "Coconut Clogs",
        isRed and "Demon Mask" or "Diamond Mask",
        petalFirst[2],
      }

      return {
        {
          stage = 1,
          minBees = 0,
          craft = false,
          items = {
            "Backpack",
            "Magnet",
            "Canister",
            "Vacuum",
            "Basic Boots",
            "Belt Pocket",
            "Helmet",
            "Super-Scooper",
            "Port-O-Hive",
            "Honey Dipper",
          },
        },
        {
          stage = 2,
          minBees = 5,
          craft = false,
          items = {
            "Propeller Hat",
            "Looker Guard",
            "Brave Guard",
            "Hiking Boots",
            "Belt Bag",
            isRed and "Scythe" or "Bubble Wand",
            "Basic Sprinkler",
            "PlasticPlanter",
          },
        },
        {
          stage = 3,
          minBees = 15,
          craft = true,
          items = {
            isRed and "Red Port-O-Hive" or "Blue Port-O-Hive",
            "Silver Soakers",
            "CandyPlanter",
            isRed and "Elite Red Guard" or "Elite Blue Guard",
            isRed and "Elite Blue Guard" or "Elite Red Guard",
            isRed and "Fire Mask" or "Bubble Mask",
            isRed and "Red ClayPlanter" or "Blue ClayPlanter",
            isRed and "Blue ClayPlanter" or "Red ClayPlanter",
            "Honeycomb Belt",
          },
        },
        {
          stage = 4,
          minBees = 25,
          craft = true,
          items = {
            "Glider",
            "Porcelain Dipper",
            "Porcelain Port-O-Hive",
            "Beekeeper's Mask",
            "Mondo Belt Bag",
            "Beekeeper's Boots",
            "Golden Gushers",
            "Cobalt Guard",
            "Crimson Guard",
            "TackyPlanter",
          },
        },
        {
          stage = 5,
          minBees = 35,
          craft = true,
          items = stage5Items,
        },
      }
    end,

    GetKeyGearMilestones = function(color)
      local isRed = (color == "Red")
      return {
        { minBees = 10, req = { "Port-O-Hive", "Honey Dipper" } },
        { minBees = 15, req = { isRed and "Scythe" or "Bubble Wand", "Basic Sprinkler" } },
        { minBees = 25, req = { "Glider", "Porcelain Dipper", "Porcelain Port-O-Hive" } },
        { minBees = 35, req = { isRed and "Fire Mask" or "Bubble Mask", "Cobalt Guard", "Crimson Guard" } },
      }
    end,

    -- Event Bees: Early (Stages 1-5) only buys own-color high-value bees;
    -- Stage 6 (SSA hunt) adds off-color + Puppy for fast 40 Gifted SSA;
    -- Stage 7 replaces off-color (and Puppy when target_level < 14) via RJ (free Event Jelly preserved).
    EventBees = {
      BlueTicket = { "Tabby", "Photon", "Cobalt", "Festive" },
      RedTicket = { "Tabby", "Photon", "Crimson", "Festive" },
      BlueSSATicket = { "Tabby", "Photon", "Cobalt", "Festive", "Crimson", "Puppy" },
      RedSSATicket = { "Tabby", "Photon", "Crimson", "Festive", "Cobalt", "Puppy" },
      Resource = { "Vicious", "Gummy" },
      BlueStarTreat = { "Tabby", "Vicious", "Gummy", "Photon", "Cobalt", "Festive", "Crimson", "Puppy", "Bear", "Windy", "Digital" },
      RedStarTreat = { "Tabby", "Vicious", "Gummy", "Photon", "Crimson", "Festive", "Cobalt", "Puppy", "Bear", "Windy", "Digital" },
    },

    GetTicketEventOrder = function(color, stage)
      local isRed = (color == "Red")
      if (tonumber(stage) or 1) >= 6 then
        return isRed and Atlas.Data.AutoProgProfiles.EventBees.RedSSATicket or Atlas.Data.AutoProgProfiles.EventBees.BlueSSATicket
      end
      return isRed and Atlas.Data.AutoProgProfiles.EventBees.RedTicket or Atlas.Data.AutoProgProfiles.EventBees.BlueTicket
    end,

    GetStage7ReplaceableEvents = function(color, targetLevel)
      local isRed = (color == "Red")
      local rep = {}
      if isRed then
        rep.Cobalt = true
      else
        rep.Crimson = true
      end
      if (tonumber(targetLevel) or 12) < 14 then
        rep.Puppy = true
      end
      return rep
    end,

    MaskPreference = {
      Blue = { "Diamond Mask", "Bubble Mask", "Honey Mask", "Beekeeper's Mask", "Propeller Hat", "Helmet" },
      Red = { "Demon Mask", "Fire Mask", "Honey Mask", "Beekeeper's Mask", "Propeller Hat", "Helmet" },
    },

    PlanterPreference = {
      "PlentyPlanter",
      "HydroponicPlanter",
      "Heat-TreatedPlanter",
      "PetalPlanter",
      "PesticidePlanter",
      "Blue ClayPlanter",
      "Red ClayPlanter",
      "TackyPlanter",
      "CandyPlanter",
      "PlasticPlanter",
    },

    -- Guaranteed / high-value planter drop pairings for MAT_HARVEST & QUEST_SYNERGY
    PlanterDropMatrix = {
      { planter = "CandyPlanter", fields = { "Stump Field", "Coconut Field", "Strawberry Field" }, reason = "Guaranteed Glue (3x Stump)" },
      { planter = "TackyPlanter", fields = { "Sunflower Field", "Dandelion Field", "Pineapple Patch" }, reason = "Oil / Enzymes / Glitter" },
      { planter = "Blue ClayPlanter", fields = { "Pine Tree Forest", "Blue Flower Field", "Bamboo Field" }, reason = "Blue Extracts / Swirled Wax" },
      { planter = "Red ClayPlanter", fields = { "Rose Field", "Pepper Patch", "Strawberry Field" }, reason = "Red Extracts / Swirled Wax" },
      { planter = "PesticidePlanter", fields = { "Spider Field", "Strawberry Field", "Bamboo Field" }, reason = "Neonberries / Caustic Wax" },
      { planter = "PlasticPlanter", fields = { "Pine Tree Forest", "Rose Field", "Pumpkin Patch" }, reason = "Super Smoothie / Nectar" },
    },

    -- Strict allowlist of common/uncommon low-value stickers safe to feed to Sticker Stack
    -- ONLY when owned duplicate count >= 2 (never Star Signs, Cub/Hive Skins, Vouchers, or rare/quest stickers)
    SafeStickerAllowlist = {
      ["Simple Sun"] = true,
      ["Simple Cloud"] = true,
      ["Simple Mountain"] = true,
      ["Simple Skyscraper"] = true,
      ["Green Check Mark"] = true,
      ["Green Plus Sign"] = true,
      ["Red X"] = true,
      ["Yellow Sticky Hand"] = true,
      ["Yellow Hi"] = true,
      ["Rubber Duck"] = true,
      ["Baseball Swing"] = true,
      ["Yellow Coffee Mug"] = true,
      ["Launching Rocket"] = true,
      ["Thumbs Up Hand"] = true,
      ["Peace Sign Hand"] = true,
      ["Traffic Light"] = true,
      ["Alert Icon"] = true,
      ["Small White Daisy"] = true,
      ["Small Dandelion"] = true,
      ["Small Blue Delphinium"] = true,
      ["Small Pink Tulip"] = true,
      ["Small Tickseed"] = true,
      ["Spore Covered Puffshroom"] = true,
      ["White Button Mushroom"] = true,
      ["Fly Agaric Mushroom"] = true,
      ["Porcini Mushroom"] = true,
      ["Oiler Mushroom"] = true,
      ["Morel Mushroom"] = true,
      ["Chanterelle Mushroom"] = true,
      ["Shiitake Mushroom"] = true,
      ["Black Truffle Mushroom"] = true,
      ["Cordyceps Mushroom"] = true,
      ["Prismatic Mushroom"] = true,
      ["Blowing Leaf"] = true,
      ["Cordate Leaf"] = true,
      ["Cunate Leaf"] = true,
      ["Elliptic Leaf"] = true,
      ["Hastate Leaf"] = true,
      ["Lanceolate Leaf"] = true,
      ["Lyrate Leaf"] = true,
      ["Oblique Leaf"] = true,
      ["Rhomboid Leaf"] = true,
      ["Reniform Leaf"] = true,
      ["Spatulate Leaf"] = true,
      ["Scooper"] = true,
      ["Rake"] = true,
      ["Clippers"] = true,
      ["Magnet"] = true,
      ["Vacuum"] = true,
      ["Super-Scooper"] = true,
      ["Pulsar"] = true,
      ["Electro-Magnet"] = true,
      ["Scissors"] = true,
      ["Honey Dipper"] = true,
      ["Bubble Wand"] = true,
      ["Scythe"] = true,
      ["Golden Rake"] = true,
      ["Spark Staff"] = true,
      ["Porcelain Dipper"] = true,
      ["Sitting Green Shirt Bear"] = true,
      ["Shy Brown Bear"] = true,
      ["Sitting Mother Bear"] = true,
      ["Squashed Head Bear"] = true,
      ["Stretched Head Bear"] = true,
      ["Panicked Science Bear"] = true,
      ["Uplooking Bear"] = true,
      ["Sideways Spirit Bear"] = true,
      ["Cool Backpack Icon"] = true,
      ["Standing Beekeeper"] = true,
      ["Silly Tongue"] = true,
      ["Wink"] = true,
      ["Happy"] = true,
      ["Smug"] = true,
      ["Shocked Hive Slot"] = true,
      ["Basic Bee"] = true,
      ["Bomber Bee"] = true,
      ["Brave Bee"] = true,
      ["Bumble Bee"] = true,
      ["Cool Bee"] = true,
      ["Hasty Bee"] = true,
      ["Looker Bee"] = true,
      ["Rad Bee"] = true,
      ["Rascal Bee"] = true,
      ["Stubborn Bee"] = true,
      ["Bubble Bee"] = true,
      ["Bucko Bee"] = true,
      ["Commander Bee"] = true,
      ["Demo Bee"] = true,
      ["Exhausted Bee"] = true,
      ["Fire Bee"] = true,
      ["Frosty Bee"] = true,
      ["Honey Bee"] = true,
      ["Rage Bee"] = true,
      ["Riley Bee"] = true,
      ["Shocked Bee"] = true,
    },

    -- Valid Dapper Bear Shop beequips (matches modals.lua:537-558)
    DapperShopBeequips = {
      Blue = {
        ["Camphor Lip Balm"] = { true, 3 },
        ["Candy Ring"] = { true, 3 },
        ["Whistle"] = { true, 3 },
        ["Kazoo"] = { true, 3 },
        ["Charm Bracelet"] = { true, 3 },
        ["Smiley Sticker"] = { true, 3 },
        ["Beret"] = { true, 3 },
        ["Bottle Cap"] = { true, 3 },
        ["Thimble"] = { true, 3 },
        ["Bandage"] = { true, 2 },
        ["Bead Lizard"] = { true, 3 },
      },
      Red = {
        ["Demon Talisman"] = { true, 3 },
        ["Rose Headband"] = { true, 3 },
        ["Whistle"] = { true, 3 },
        ["Kazoo"] = { true, 3 },
        ["Pink Eraser"] = { true, 3 },
        ["Smiley Sticker"] = { true, 3 },
        ["Sweatband"] = { true, 3 },
        ["Thumbtack"] = { true, 3 },
        ["Autumn Sunhat"] = { true, 3 },
        ["Candy Ring"] = { true, 3 },
        ["Bandage"] = { true, 2 },
        ["Camo Bandana"] = { true, 3 },
      },
    },

    MixedHiveTargets = {
      Blue = {
        Music = 3,
        Baby = 3,
        Carpenter = 3,
        Frosty = 2,
        Bubble = 2,
        Hasty = 1,
        Shocked = 1,
        Commander = 1,
        Looker = 1,
      },
      Red = {
        Music = 3,
        Baby = 3,
        Carpenter = 3,
        Shy = 2,
        Riley = 2,
        Hasty = 1,
        Shocked = 1,
        Commander = 1,
        Looker = 1,
      },
    },

    -- Stage 7 Phase 1 Budget Core before heavy Mythic rolling
    BuildBudgetHiveCounts = function(color, targetBees, protectedExtras)
      local nBees = math.clamp(math.floor(tonumber(targetBees) or 50), 5, 50)
      local isRed = (color == "Red")
      local counts = {}
      local total = 0
      local function add(name, cnt)
        for _ = 1, cnt do
          if total >= nBees then break end
          counts[name] = (counts[name] or 0) + 1
          total = total + 1
        end
      end
      if type(protectedExtras) == "table" then
        local extraNames = {}
        for k, v in pairs(protectedExtras) do
          local bName = (type(k) == "string" and v) and k or (type(v) == "string" and v or nil)
          if bName then
            table.insert(extraNames, bName)
          end
        end
        table.sort(extraNames)
        for _, bName in ipairs(extraNames) do
          if not counts[bName] then
            add(bName, 1)
          end
        end
      end
      local core = isRed and {
        "Tabby", "Crimson", "Festive", "Photon", "Vicious", "Gummy",
        "Basic", "Brave", "Rad", "Rascal", "Stubborn", "Looker",
        "Commander", "Fire", "Rage", "Riley", "Baby", "Demon",
      } or {
        "Tabby", "Cobalt", "Festive", "Photon", "Vicious", "Gummy",
        "Basic", "Bumble", "Cool", "Stubborn", "Looker",
        "Bucko", "Commander", "Shocked", "Baby", "Diamond", "Ninja",
      }
      for _, b in ipairs(core) do
        if total >= nBees then break end
        if (b == "Vicious" and nBees < 15) or (b == "Gummy" and nBees < 20) then
          continue
        end
        if not counts[b] then
          add(b, 1)
        end
      end
      add("Music", 3)
      if isRed then
        add("Carpenter", 4)
        add("Shy", 6)
        add("Riley", 4)
        while total < nBees do
          add((total % 2 == 0) and "Shy" or "Carpenter", 1)
        end
      else
        add("Bubble", 8)
        add("Frosty", 8)
        while total < nBees do
          add((total % 2 == 0) and "Bubble" or "Frosty", 1)
        end
      end
      return counts
    end,

    -- C2 fix: protectedExtras (extra permanent Event bees like Bear/Windy/Digital/Puppy>=14)
    -- are budgeted first so total slots NEVER exceed nBees and Stage 7 can never deadlock.
    BuildTargetHiveCounts = function(color, targetBees, protectedExtras)
      local nBees = math.clamp(math.floor(tonumber(targetBees) or 50), 5, 50)
      local isRed = (color == "Red")
      local list = {}
      local seenCore = {}

      local function push(name)
        if #list < nBees then
          table.insert(list, name)
          return true
        end
        return false
      end

      -- 1. Account for extra protected permanent Event bees first (never deadlocks)
      if type(protectedExtras) == "table" then
        local extraNames = {}
        for k, v in pairs(protectedExtras) do
          local bName = (type(k) == "string" and v) and k or (type(v) == "string" and v or nil)
          if bName then
            table.insert(extraNames, bName)
          end
        end
        table.sort(extraNames)
        for _, bName in ipairs(extraNames) do
          if not seenCore[bName] then
            if push(bName) then
              seenCore[bName] = true
            end
          end
        end
      end

      -- 2. Core gifted support + own-color event bees (gate Vicious >= 15 and Gummy >= 20 to avoid low-target deadlock)
      local core = isRed and {
        "Tabby", "Crimson", "Festive", "Photon", "Vicious", "Gummy",
        "Basic", "Brave", "Rad", "Rascal", "Stubborn", "Looker",
        "Commander", "Fire", "Rage", "Riley", "Baby", "Carpenter",
        "Demon", "Music", "Shy", "Fuzzy",
      } or {
        "Tabby", "Cobalt", "Festive", "Photon", "Vicious", "Gummy",
        "Basic", "Bumble", "Cool", "Stubborn", "Looker",
        "Bubble", "Bucko", "Commander", "Frosty", "Shocked",
        "Baby", "Diamond", "Music", "Ninja", "Fuzzy",
      }
      for _, b in ipairs(core) do
        if #list >= nBees then break end
        if (b == "Vicious" and nBees < 15) or (b == "Gummy" and nBees < 20) then
          continue
        end
        if not seenCore[b] then
          push(b)
          seenCore[b] = true
        end
      end

      -- 3. Remaining slots filled with color Mythics (automatically absorbs extraCount)
      local rem = math.max(0, nBees - #list)
      if isRed then
        local pCnt = math.floor(rem * 0.40 + 0.5)
        local sCnt = math.floor(rem * 0.35 + 0.5)
        local vCnt = math.max(0, rem - pCnt - sCnt)
        for _ = 1, pCnt do push("Precise") end
        for _ = 1, sCnt do push("Spicy") end
        for _ = 1, vCnt do push("Vector") end
        while #list < nBees do
          push((#list % 2 == 0) and "Precise" or "Spicy")
        end
      else
        local tCnt = math.floor(rem * 0.42 + 0.5)
        local bCnt = math.max(0, rem - tCnt)
        for _ = 1, tCnt do push("Tadpole") end
        for _ = 1, bCnt do push("Buoyant") end
        while #list < nBees do
          push((#list % 2 == 0) and "Buoyant" or "Tadpole")
        end
      end

      local counts = {}
      for _, b in ipairs(list) do
        counts[b] = (counts[b] or 0) + 1
      end
      return list, counts
    end,

    -- User Q2: Bubble -> Diamond default (NO permanent Gold Egg lock; Diamond locked at 5 until Diamond Mask)
    GetEggReserves = function(color, ownsEndgameMask, allowStarEgg, _ownsHoneyMask)
      return {
        Diamond = (color == "Blue" and not ownsEndgameMask) and 5 or 0,
        Gold = 0,
        Star = allowStarEgg and 0 or 999999,
      }
    end,

    IsGoodMoonDesc = isGoodMoonDesc,
    RenderModDesc = renderModDesc,

    -- C3 fix: compute mod descriptions via StatModifiers.Description instead of non-existent item.Desc
    BuildAmuletFilter = function(kind, color, tierName, moonCap)
      local amuletUtils = Atlas.Features and Atlas.Features.AmuletUtils
      local amuletTypes = Atlas.Modules and Atlas.Modules.AmuletTypes
      if not (amuletUtils and type(amuletUtils.Modifier) == "function" and type(amuletTypes) == "table") then
        return nil
      end

      local function makeKey(item)
        local desc = renderModDesc(item)
        if type(desc) ~= "string" then
          return nil
        end
        local tail = string.match(desc, "%s(.+)")
        if not tail then
          return nil
        end
        return amuletUtils.Modifier(desc, item.Op) .. " " .. tail
      end

      if kind == "Star" then
        local t = tierName or "Bronze"
        local fullName = t .. " Star Amulet"
        local def = amuletTypes[fullName]
        local cfg = { Type = t, P1 = {} }
        if t == "Supreme" then
          local targetPassive = (color == "Red") and "Scorching Star" or "Pop Star"
          local matched = false
          if type(def) == "table" and type(def.Mods) == "table" then
            for idx, pool in ipairs(def.Mods) do
              local list = (type(pool) == "table" and type(pool.Pool) == "table") and pool.Pool or ((type(pool) == "table" and pool.Type) and { pool } or nil)
              if list then
                for _, modItem in ipairs(list) do
                  local desc = renderModDesc(modItem)
                  if type(desc) == "string" and string.find(desc, targetPassive, 1, true) then
                    local key = makeKey(modItem)
                    if key then
                      local pKey = "P" .. tostring(idx)
                      cfg[pKey] = cfg[pKey] or {}
                      cfg[pKey][key] = { true, false, 0 }
                      matched = true
                    end
                  end
                end
              end
            end
          end
          if not matched then
            cfg.P6 = cfg.P6 or {}
            cfg.P6["+Passive: " .. targetPassive] = { true, false, 0 }
          end
        else
          -- Lower Star Amulet tier upgrade: allow Pool 1 AND the first guaranteed non-passive Pool (P2+)
          -- because ShouldReplace skips P1 for Star Amulets (requires >=1 enabled mod in P2+).
          local modsTbl = type(def) == "table" and type(def.Mods) == "table" and def.Mods or nil
          local pool1 = modsTbl and modsTbl[1]
          local list1 = (type(pool1) == "table" and type(pool1.Pool) == "table") and pool1.Pool or ((type(pool1) == "table" and pool1.Type) and { pool1 } or nil)
          if list1 then
            for _, modItem in ipairs(list1) do
              local key = makeKey(modItem)
              if key then
                cfg.P1[key] = { true, false, 0 }
              end
            end
          end
          if next(cfg.P1) == nil then
            cfg.P1["x Capacity"] = { true, false, 0 }
          end
          local addedGuaranteedPool = false
          if modsTbl then
            for idx = 2, #modsTbl do
              local pool = modsTbl[idx]
              if type(pool) == "table" and type(pool.Select) ~= "function" then
                local plist = (type(pool.Pool) == "table") and pool.Pool or (pool.Type and { pool } or nil)
                if plist then
                  local pKey = "P" .. tostring(idx)
                  local pMap = {}
                  for _, modItem in ipairs(plist) do
                    local key = makeKey(modItem)
                    if key then
                      pMap[key] = { true, false, 0 }
                    end
                  end
                  if next(pMap) ~= nil then
                    cfg[pKey] = pMap
                    addedGuaranteedPool = true
                    break
                  end
                end
              end
            end
          end
          if not addedGuaranteedPool then
            cfg.P2 = {
              ["x Convert Rate"] = { true, false, 0 },
              ["+% Pollen"] = { true, false, 0 },
              ["+% Bee Gather Pollen"] = { true, false, 0 },
            }
          end
        end
        return cfg
      elseif kind == "Moon" then
        local def = amuletTypes["Moon Amulet"]
        local cfg = { P1 = {}, P2 = {} }
        local curCap = tonumber(moonCap) or 0
        local minCap = math.min(250000, curCap + 1000)
        local pool1 = type(def) == "table" and type(def.Mods) == "table" and def.Mods[1]
        local mod1 = (type(pool1) == "table" and type(pool1.Pool) == "table" and pool1.Pool[1]) or (type(pool1) == "table" and pool1.Type and pool1) or nil
        if mod1 then
          local key = makeKey(mod1)
          if key then
            cfg.P1[key] = { true, true, curCap < 250000 and minCap or 250000 }
          end
        end
        if next(cfg.P1) == nil then
          cfg.P1["+ Capacity"] = { true, true, curCap < 250000 and minCap or 250000 }
        end
        if curCap >= 250000 and type(def) == "table" and type(def.Mods) == "table" and type(def.Mods[2]) == "table" then
          local pool2 = type(def.Mods[2].Pool) == "table" and def.Mods[2].Pool or {}
          for _, modItem in ipairs(pool2) do
            local desc = renderModDesc(modItem)
            if type(desc) == "string" and string.find(desc, "Bond From Treats", 1, true) then
              local key = makeKey(modItem)
              if key then
                cfg.P2[key] = { true, false, 0 }
                break
              end
            end
          end
          if next(cfg.P2) == nil then
            cfg.P2["+% Bond From Treats"] = { true, false, 0 }
          end
        end
        return cfg
      end

      return nil
    end,
  }
end
