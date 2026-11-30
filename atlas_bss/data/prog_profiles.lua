-- ============================================================================
-- Atlas BSS :: data/prog_profiles.lua
-- Stage profiles, Blue/Red gear ladders, hive targets, egg reserves & amulet templates
-- ============================================================================

return function(Atlas)
  Atlas.Data = Atlas.Data or {}

  Atlas.Data.AutoProgProfiles = {
    PromoCodes = {
      public = {
        "38217",
        "BeesBuzz123",
        "Bopmaster",
        "Connoisseur",
        "Crawlers",
        "Roof",
        "Wax",
        "FOURtunate",
      },
      group = {
        "ClubBean",
        "Nectar",
        "GumdropsForScience",
        "ThreeBeeVee",
        "15MMembers",
      },
    },

    StarAmuletTiers = {
      { tier = "Bronze", gifted = 5, cost = 25000000 },
      { tier = "Silver", gifted = 10, cost = 50000000 },
      { tier = "Gold", gifted = 20, cost = 250000000 },
      { tier = "Diamond", gifted = 30, cost = 1000000000 },
      { tier = "Supreme", gifted = 40, cost = 10000000000 },
    },

    -- Skips known trap items (Jar, Mega-Jug, Pulsar, Scissors, Electro-Magnet, Golden Rake, Spark Staff)
    GetGearLadder = function(color, firstPetal)
      local isRed = (color == "Red")
      local petalFirst = (firstPetal == "Petal Wand") and { "Petal Wand", "Petal Belt" } or { "Petal Belt", "Petal Wand" }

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
            "Beekeeper's Mask",
            "Beekeeper's Boots",
            "Mondo Belt Bag",
            isRed and "Red Port-O-Hive" or "Blue Port-O-Hive",
            "Silver Soakers",
            "Honeycomb Belt",
            isRed and "Elite Red Guard" or "Elite Blue Guard",
            isRed and "Elite Blue Guard" or "Elite Red Guard",
            isRed and "Fire Mask" or "Bubble Mask",
            "CandyPlanter",
            isRed and "Red ClayPlanter" or "Blue ClayPlanter",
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
          items = {
            petalFirst[1],
            "Diamond Drenchers",
            "PesticidePlanter",
            "Coconut Canister",
            "Coconut Clogs",
            isRed and "Demon Mask" or "Diamond Mask",
            petalFirst[2],
          },
        },
      }
    end,

    GetKeyGearMilestones = function(color)
      local isRed = (color == "Red")
      return {
        { minBees = 10, req = { "Port-O-Hive", "Honey Dipper" } },
        { minBees = 15, req = { isRed and "Scythe" or "Bubble Wand", "Basic Sprinkler" } },
        { minBees = 25, req = { "Porcelain Dipper", "Porcelain Port-O-Hive", "Beekeeper's Mask" } },
        { minBees = 35, req = { isRed and "Fire Mask" or "Bubble Mask", "Cobalt Guard", "Crimson Guard" } },
      }
    end,

    EventBees = {
      BlueTicket = { "Tabby", "Photon", "Cobalt", "Festive", "Crimson" },
      RedTicket = { "Tabby", "Photon", "Crimson", "Festive", "Cobalt" },
      Resource = { "Vicious", "Gummy" },
      BlueStarTreat = { "Tabby", "Vicious", "Gummy", "Photon", "Cobalt", "Festive", "Crimson", "Puppy" },
      RedStarTreat = { "Tabby", "Vicious", "Gummy", "Photon", "Crimson", "Festive", "Cobalt", "Puppy" },
    },

    MaskPreference = {
      Blue = { "Diamond Mask", "Bubble Mask", "Honey Mask", "Beekeeper's Mask", "Propeller Hat", "Helmet" },
      Red = { "Demon Mask", "Fire Mask", "Beekeeper's Mask", "Honey Mask", "Propeller Hat", "Helmet" },
    },

    PlanterPreference = {
      "PesticidePlanter",
      "Blue ClayPlanter",
      "Red ClayPlanter",
      "TackyPlanter",
      "CandyPlanter",
      "PlasticPlanter",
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

    BuildTargetHiveCounts = function(color, targetBees)
      local nBees = math.clamp(math.floor(tonumber(targetBees) or 50), 5, 50)
      local isRed = (color == "Red")

      if isRed then
        local mythicScale = nBees / 50
        local list = {}
        local function add(name, cnt)
          for _ = 1, cnt do
            table.insert(list, name)
          end
        end
        add("Precise", math.max(1, math.floor(8 * mythicScale + 0.5)))
        add("Spicy", math.max(1, math.floor(7 * mythicScale + 0.5)))
        add("Vector", math.max(1, math.floor(6 * mythicScale + 0.5)))
        local core = {
          "Tabby", "Crimson", "Festive", "Vicious", "Gummy",
          "Basic", "Brave", "Rad", "Rascal", "Stubborn", "Looker",
          "Commander", "Fire", "Rage", "Riley", "Baby", "Carpenter",
          "Demon", "Music", "Shy", "Fuzzy", "Photon",
        }
        for _, b in ipairs(core) do
          if #list >= nBees then break end
          table.insert(list, b)
        end
        while #list < nBees do
          table.insert(list, (#list % 2 == 0) and "Precise" or "Spicy")
        end
        local counts = {}
        for _, b in ipairs(list) do
          counts[b] = (counts[b] or 0) + 1
        end
        return list, counts
      else
        local mythicScale = nBees / 50
        local list = {}
        local function add(name, cnt)
          for _ = 1, cnt do
            table.insert(list, name)
          end
        end
        add("Tadpole", math.max(1, math.floor(10 * mythicScale + 0.5)))
        add("Buoyant", math.max(1, math.floor(10 * mythicScale + 0.5)))
        local core = {
          "Tabby", "Cobalt", "Festive", "Vicious", "Gummy",
          "Basic", "Bumble", "Cool", "Stubborn", "Looker",
          "Bubble", "Bucko", "Commander", "Frosty", "Shocked",
          "Baby", "Diamond", "Music", "Ninja", "Fuzzy", "Photon",
        }
        for _, b in ipairs(core) do
          if #list >= nBees then break end
          table.insert(list, b)
        end
        while #list < nBees do
          table.insert(list, (#list % 2 == 0) and "Buoyant" or "Tadpole")
        end
        local counts = {}
        for _, b in ipairs(list) do
          counts[b] = (counts[b] or 0) + 1
        end
        return list, counts
      end
    end,

    GetEggReserves = function(color, ownsEndgameMask, allowStarEgg, ownsHoneyMask)
      return {
        Diamond = (color == "Blue" and not ownsEndgameMask) and 5 or 0,
        Gold = (not ownsEndgameMask and not ownsHoneyMask) and 5 or 0,
        Star = allowStarEgg and 0 or 999999,
      }
    end,

    BuildAmuletFilter = function(kind, color, tierName, moonCap)
      local amuletUtils = Atlas.Features and Atlas.Features.AmuletUtils
      local amuletTypes = Atlas.Modules and Atlas.Modules.AmuletTypes
      if not (amuletUtils and type(amuletUtils.Modifier) == "function" and type(amuletTypes) == "table") then
        return nil
      end

      local function makeKey(item)
        if type(item) ~= "table" or type(item.Desc) ~= "string" then
          return nil
        end
        local tail = string.match(item.Desc, "%s(.+)")
        if not tail then
          return nil
        end
        return amuletUtils.Modifier(item.Desc, item.Op) .. " " .. tail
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
              if type(pool) == "table" and type(pool.Pool) == "table" then
                for _, modItem in ipairs(pool.Pool) do
                  if type(modItem.Desc) == "string" and string.find(modItem.Desc, targetPassive, 1, true) then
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
            cfg.P1["+Passive: " .. targetPassive] = { true, false, 0 }
          end
        else
          -- Lower Star Amulet tier upgrade: allow any mod from Pool 1 (>= 0) so tier upgrade always accepts
          local pool1 = type(def) == "table" and type(def.Mods) == "table" and def.Mods[1]
          if type(pool1) == "table" and type(pool1.Pool) == "table" then
            for _, modItem in ipairs(pool1.Pool) do
              local key = makeKey(modItem)
              if key then
                cfg.P1[key] = { true, false, 0 }
              end
            end
          end
          if next(cfg.P1) == nil then
            cfg.P1["+% Capacity"] = { true, false, 0 }
          end
        end
        return cfg
      elseif kind == "Moon" then
        local def = amuletTypes["Moon Amulet"]
        local cfg = { P1 = {}, P2 = {} }
        local minCap = math.min(250000, ((tonumber(moonCap) or 0) + 1000))
        local pool1 = type(def) == "table" and type(def.Mods) == "table" and def.Mods[1]
        if type(pool1) == "table" and type(pool1.Pool) == "table" and pool1.Pool[1] then
          local key = makeKey(pool1.Pool[1])
          if key then
            cfg.P1[key] = { true, true, (tonumber(moonCap) or 0) < 250000 and minCap or 250000 }
          end
        end
        if next(cfg.P1) == nil then
          cfg.P1["+ Capacity"] = { true, true, (tonumber(moonCap) or 0) < 250000 and minCap or 250000 }
        end
        if (tonumber(moonCap) or 0) >= 250000 and type(def) == "table" and type(def.Mods) == "table" and type(def.Mods[2]) == "table" then
          for _, modItem in ipairs(def.Mods[2].Pool or {}) do
            if type(modItem.Desc) == "string" and string.find(modItem.Desc, "Bond From Treats", 1, true) then
              local key = makeKey(modItem)
              if key then
                cfg.P2[key] = { true, false, 0 }
                break
              end
            end
          end
        end
        return cfg
      end

      return nil
    end,
  }
end
