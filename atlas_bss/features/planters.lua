-- ============================================================================
-- Atlas BSS :: features/planters.lua
-- Planter & nectar data tables, timer parser, growth checker & auto planter scheduler
-- ============================================================================

local M = {}

local NECTAR_NAMES = {
  "Comforting",
  "Motivating",
  "Satisfying",
  "Refreshing",
  "Invigorating",
}

local NECTAR_LOWER = {
  "comforting",
  "motivating",
  "satisfying",
  "refreshing",
  "invigorating",
}

local CONSUMABLE_DISPLAY = {
  ["Paper Planter"] = true,
  ["Ticket Planter"] = true,
  ["Sticker Planter"] = true,
  ["Festive Planter"] = true,
}

local CONSUMABLE_KEYS = {
  PaperPlanter = true,
  TicketPlanter = true,
  StickerPlanter = true,
  FestivePlanter = true,
}

local NON_PLANTABLE_FIELDS = {
  ["Ant Field"] = true,
  ["Hub Field"] = true,
}

local function normalizePlanterKey(name)
  if type(name) ~= "string" then
    return ""
  end
  if name == "The Planter Of Plenty" or name == "Plenty" or name == "Plenty Planter" then
    return "PlentyPlanter"
  end
  if string.find(name, "Planter", 1, true) then
    return (string.gsub(name, "%s+Planter$", "Planter"))
  end
  return name .. "Planter"
end

-- Resolves live BSS PlanterTypes defs keyed by short name ("Petal", "Red Clay", "Plenty")
-- as well as egg/display keys ("PetalPlanter", "Red ClayPlanter", "The Planter Of Plenty").
local function lookupPlanterDef(pt, pType)
  if type(pt) ~= "table" or pType == nil then
    return nil
  end
  local def = pt[pType]
  if type(def) == "table" then
    return def
  end
  if type(pType) == "string" then
    if pType == "The Planter Of Plenty" then
      return (type(pt.Plenty) == "table" and pt.Plenty)
        or (type(pt.PlentyPlanter) == "table" and pt.PlentyPlanter)
        or nil
    end
    local stripped = string.gsub(pType, "%s*Planter$", "")
    if stripped ~= pType and type(pt[stripped]) == "table" then
      return pt[stripped]
    end
    local norm = normalizePlanterKey(pType)
    if norm ~= pType and type(pt[norm]) == "table" then
      return pt[norm]
    end
  end
  return nil
end

local function getPlanterMaxGrowth(Atlas, pType)
  local pt = Atlas.Modules and Atlas.Modules.PlanterTypes
  local def = lookupPlanterDef(pt, pType)
  if type(def) == "table" and type(def.MaxGrowth) == "number" and def.MaxGrowth > 0 then
    return def.MaxGrowth
  end
  return 7200
end

function M.initData(Atlas)
  Atlas.State.PlanterData = {
    comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
    invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
    refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
    satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
    motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
    planters = {
      PaperPlanter = {
        DisplayName = "Paper Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 0.75,
          comforting = 0.75,
          invigorating = 0.75,
          refreshing = 0.75,
          motivating = 0.75,
        },
      },
      PlasticPlanter = {
        DisplayName = "Plastic Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 1,
          comforting = 1,
          invigorating = 1,
          refreshing = 1,
          motivating = 1,
        },
      },
      TicketPlanter = {
        DisplayName = "Ticket Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 2,
          comforting = 2,
          invigorating = 2,
          refreshing = 2,
          motivating = 2,
        },
      },
      StickerPlanter = {
        DisplayName = "Sticker Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 2,
          comforting = 2,
          invigorating = 2,
          refreshing = 2,
          motivating = 2,
        },
      },
      FestivePlanter = {
        DisplayName = "Festive Planter",
        GrowthFields = {},
        NectarTypes = {
          satisfying = 3,
          comforting = 3,
          invigorating = 3,
          refreshing = 3,
          motivating = 3,
        },
      },
      CandyPlanter = {
        DisplayName = "Candy Planter",
        GrowthFields = { ["Coconut Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Pineapple Patch"] = 1.25 },
        NectarTypes = { motivating = 1.2 },
      },
      ["Red ClayPlanter"] = {
        DisplayName = "Red Clay Planter",
        GrowthFields = { ["Pepper Patch"] = 1.25, ["Rose Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Mushroom Field"] = 1.25 },
        NectarTypes = { invigorating = 1.2, satisfying = 1.2 },
      },
      ["Blue ClayPlanter"] = {
        DisplayName = "Blue Clay Planter",
        GrowthFields = { ["Blue Flower Field"] = 1.25, ["Pine Tree Forest"] = 1.25, ["Stump Field"] = 1.25, ["Bamboo Field"] = 1.25 },
        NectarTypes = { refreshing = 1.2, comforting = 1.2 },
      },
      TackyPlanter = {
        DisplayName = "Tacky Planter",
        GrowthFields = {
          ["Sunflower Field"] = 1.25,
          ["Mushroom Field"] = 1.25,
          ["Dandelion Field"] = 1.25,
          ["Clover Field"] = 1.25,
          ["Blue Flower Field"] = 1.25,
        },
        NectarTypes = { satisfying = 1.25, comforting = 1.25 },
      },
      PesticidePlanter = {
        DisplayName = "Pesticide Planter",
        GrowthFields = { ["Strawberry Field"] = 1.3, ["Spider Field"] = 1.3, ["Bamboo Field"] = 1.3 },
        NectarTypes = { motivating = 1.3, satisfying = 1.3 },
      },
      HydroponicPlanter = {
        DisplayName = "Hydroponic Planter",
        GrowthFields = { ["Blue Flower Field"] = 1.5, ["Pine Tree Forest"] = 1.5, ["Stump Field"] = 1.5, ["Bamboo Field"] = 1.5 },
        NectarTypes = { refreshing = 1.4, comforting = 1.4 },
      },
      ["Heat-TreatedPlanter"] = {
        DisplayName = "Heat-Treated Planter",
        GrowthFields = { ["Pepper Patch"] = 1.5, ["Rose Field"] = 1.5, ["Strawberry Field"] = 1.5, ["Mushroom Field"] = 1.5 },
        NectarTypes = { invigorating = 1.4, motivating = 1.4 },
      },
      PetalPlanter = {
        DisplayName = "Petal Planter",
        GrowthFields = {
          ["Sunflower Field"] = 1.5,
          ["Dandelion Field"] = 1.5,
          ["Spider Field"] = 1.5,
          ["Pineapple Patch"] = 1.5,
          ["Coconut Field"] = 1.5,
        },
        NectarTypes = { satisfying = 1.5, comforting = 1.5 },
      },
      PlentyPlanter = {
        DisplayName = "The Planter Of Plenty",
        GrowthFields = { ["Mountain Top Field"] = 1.5, ["Coconut Field"] = 1.5, ["Pepper Patch"] = 1.5, ["Stump Field"] = 1.5 },
        NectarTypes = {
          satisfying = 1.5,
          comforting = 1.5,
          invigorating = 1.5,
          refreshing = 1.5,
          motivating = 1.5,
        },
      },
    },
  }

  Atlas.State.PlanterData.items = {
    Gumdrops = {
      {
        Name = "CandyPlanter",
        DisplayName = "Candy Planter",
        Fields = { "Blue Flower Field", "Strawberry Field", "Pineapple Patch" },
      },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Fields = { "Stump Field" } },
    },
    Blueberry = {
      { Fields = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" } },
    },
    Strawberry = {
      { Fields = { "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" } },
    },
    Pineapple = {
      { Fields = { "Pineapple Patch" } },
    },
    SunflowerSeed = {
      { Name = "TackyPlanter", DisplayName = "Tacky Planter" },
      { Fields = { "Sunflower Field" } },
    },
    Honeysuckle = {
      { Name = "Blue ClayPlanter", DisplayName = "Blue Clay Planter" },
      { Fields = { "Sunflower Field", "Blue Flower Field", "Rose Field" } },
    },
    Stinger = {
      {
        Name = "Heat-TreatedPlanter",
        DisplayName = "Heat-Treated Planter",
        Fields = { "Cactus Field" },
      },
      { Fields = { "Cactus Field", "Rose Field" } },
    },
    Whirligig = {
      { Fields = { "Pine Tree Forest" } },
    },
    ["Micro-Converter"] = {
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      {
        Name = "Blue ClayPlanter",
        DisplayName = "Blue Clay Planter",
        Fields = { "Spider Field" },
      },
    },
    JellyBeans = {
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Name = "PetalPlanter", DisplayName = "Petal Planter" },
      { Name = "CandyPlanter", DisplayName = "Candy Planter" },
    },
    BlueExtract = {
      { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
    },
    RedExtract = {
      { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" },
      { Name = "Red ClayPlanter", DisplayName = "Red Clay Planter" },
    },
    Glue = {
      {
        Name = "CandyPlanter",
        DisplayName = "Candy Planter",
        Fields = { "Stump Field" },
      },
    },
    Oil = {
      {
        Name = "HydroponicPlanter",
        DisplayName = "Hydroponic Planter",
        Fields = { "Sunflower Field" },
      },
      { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
      { Fields = { "Sunflower Field" } },
    },
    Enzymes = {
      {
        Name = "Heat-TreatedPlanter",
        DisplayName = "Heat-Treated Planter",
        Fields = { "Pineapple Patch" },
      },
      { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" },
      { Fields = { "Pineapple Patch" } },
    },
    Neonberry = {
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Name = "PesticidePlanter", DisplayName = "Pesticide Planter" },
    },
    SoftWax = {
      { Name = "TackyPlanter", DisplayName = "Tacky Planter" },
      { Name = "Red ClayPlanter", DisplayName = "Red Clay Planter" },
      { Name = "Blue ClayPlanter", DisplayName = "Blue Clay Planter" },
      { Fields = { "Sunflower Field", "Dandelion Field", "Rose Field", "Strawberry Field" } },
    },
    HardWax = {
      { Name = "Red ClayPlanter", DisplayName = "Red Clay Planter" },
      { Name = "Blue ClayPlanter", DisplayName = "Blue Clay Planter" },
      { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" },
      { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
      { Fields = { "Rose Field", "Pine Tree Forest", "Pepper Patch", "Mountain Top Field" } },
    },
    SwirledWax = {
      { Name = "PetalPlanter", DisplayName = "Petal Planter" },
      { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Fields = { "Blue Flower Field", "Pumpkin Patch", "Coconut Field" } },
    },
    CausticWax = {
      { Name = "Heat-TreatedPlanter", DisplayName = "Heat-Treated Planter" },
      { Name = "Red ClayPlanter", DisplayName = "Red Clay Planter" },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Fields = { "Rose Field", "Clover Field", "Pepper Patch", "Mountain Top Field" } },
    },
    Glitter = {
      { Name = "PetalPlanter", DisplayName = "Petal Planter" },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Name = "TackyPlanter", DisplayName = "Tacky Planter" },
      { Fields = { "Sunflower Field", "Dandelion Field", "Pineapple Patch" } },
    },
    MoonCharm = {
      { Name = "PetalPlanter", DisplayName = "Petal Planter" },
      { Name = "CandyPlanter", DisplayName = "Candy Planter" },
      { Fields = { "Pineapple Patch", "Pumpkin Patch", "Dandelion Field" } },
    },
    FieldDice = {
      { Name = "TackyPlanter", DisplayName = "Tacky Planter" },
      { Name = "PlasticPlanter", DisplayName = "Plastic Planter" },
      { Fields = { "Clover Field", "Spider Field", "Cactus Field" } },
    },
    Bitterberry = {
      { Name = "PesticidePlanter", DisplayName = "Pesticide Planter" },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Fields = { "Spider Field", "Bamboo Field", "Strawberry Field" } },
    },
    TropicalDrink = {
      { Name = "PetalPlanter", DisplayName = "Petal Planter" },
      { Name = "HydroponicPlanter", DisplayName = "Hydroponic Planter" },
      { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
      { Fields = { "Coconut Field" } },
    },
  }

  -- Matches both live PlanterTypes names ("Candy", "Blue Clay") and EggTypes keys ("CandyPlanter", "Blue ClayPlanter")
  Atlas.State.PlanterData.itemsquest = function(p1, p2, p3)
    local pKey = normalizePlanterKey(p1)
    if p3 == "Gumdrops" then
      return pKey == "PlentyPlanter" or pKey == "CandyPlanter" or p2 == "Stump Field"
    elseif p3 == "Blueberry" then
      return p2 == "Blue Flower Field" or p2 == "Bamboo Field" or p2 == "Stump Field" or p2 == "Pine Tree Forest"
    elseif p3 == "Strawberry" then
      return p2 == "Mushroom Field" or p2 == "Strawberry Field" or p2 == "Rose Field" or p2 == "Pepper Patch"
    elseif p3 == "Pineapple" then
      return p2 == "Pineapple Patch"
    elseif p3 == "SunflowerSeed" then
      return pKey == "TackyPlanter" or p2 == "Sunflower Field"
    elseif p3 == "Honeysuckle" then
      return pKey == "Blue ClayPlanter" or p2 == "Sunflower Field" or p2 == "Blue Flower Field" or p2 == "Rose Field"
    elseif p3 == "Stinger" then
      if pKey == "Heat-TreatedPlanter" and p2 == "Cactus Field" then
        return true
      end
      return p2 == "Cactus Field" or p2 == "Rose Field"
    elseif p3 == "Whirligig" then
      return p2 == "Pine Tree Forest"
    elseif p3 == "Micro-Converter" then
      return pKey == "PlentyPlanter" or (pKey == "Blue ClayPlanter" and p2 == "Spider Field")
    elseif p3 == "JellyBeans" then
      return pKey == "PlentyPlanter" or pKey == "PetalPlanter" or pKey == "CandyPlanter"
    elseif p3 == "BlueExtract" then
      return pKey == "HydroponicPlanter"
    elseif p3 == "RedExtract" then
      return pKey == "Heat-TreatedPlanter" or pKey == "Red ClayPlanter"
    elseif p3 == "Glue" then
      return pKey == "CandyPlanter" and p2 == "Stump Field"
    elseif p3 == "Oil" then
      return pKey == "HydroponicPlanter" or p2 == "Sunflower Field"
    elseif p3 == "Enzymes" then
      return pKey == "Heat-TreatedPlanter" or p2 == "Pineapple Patch"
    elseif p3 == "Neonberry" then
      return pKey == "PlentyPlanter" or pKey == "PesticidePlanter"
    elseif p3 == "SoftWax" then
      return pKey == "TackyPlanter" or pKey == "Red ClayPlanter" or pKey == "Blue ClayPlanter" or p2 == "Sunflower Field" or p2 == "Dandelion Field" or p2 == "Rose Field" or p2 == "Strawberry Field"
    elseif p3 == "HardWax" then
      return pKey == "Red ClayPlanter" or pKey == "Blue ClayPlanter" or pKey == "Heat-TreatedPlanter" or pKey == "HydroponicPlanter" or p2 == "Rose Field" or p2 == "Pine Tree Forest" or p2 == "Pepper Patch" or p2 == "Mountain Top Field"
    elseif p3 == "SwirledWax" then
      return pKey == "PetalPlanter" or pKey == "HydroponicPlanter" or pKey == "PlentyPlanter" or p2 == "Blue Flower Field" or p2 == "Pumpkin Patch" or p2 == "Coconut Field"
    elseif p3 == "CausticWax" then
      return pKey == "Heat-TreatedPlanter" or pKey == "Red ClayPlanter" or pKey == "PlentyPlanter" or p2 == "Rose Field" or p2 == "Clover Field" or p2 == "Pepper Patch" or p2 == "Mountain Top Field"
    elseif p3 == "Glitter" then
      return pKey == "PetalPlanter" or pKey == "PlentyPlanter" or pKey == "TackyPlanter" or p2 == "Sunflower Field" or p2 == "Dandelion Field" or p2 == "Pineapple Patch"
    elseif p3 == "MoonCharm" then
      return pKey == "PetalPlanter" or pKey == "CandyPlanter" or p2 == "Pineapple Patch" or p2 == "Pumpkin Patch" or p2 == "Dandelion Field"
    elseif p3 == "FieldDice" then
      return pKey == "TackyPlanter" or pKey == "PlasticPlanter" or p2 == "Clover Field" or p2 == "Spider Field" or p2 == "Cactus Field"
    elseif p3 == "Bitterberry" then
      return pKey == "PesticidePlanter" or pKey == "PlentyPlanter" or p2 == "Spider Field" or p2 == "Bamboo Field" or p2 == "Strawberry Field"
    elseif p3 == "TropicalDrink" then
      return pKey == "PetalPlanter" or pKey == "HydroponicPlanter" or pKey == "PlentyPlanter" or p2 == "Coconut Field"
    elseif type(p3) == "string" and p3 ~= "" and Atlas.State.PlanterData.items[p3] == nil then
      return true
    end
    return false
  end

  local _timerGrowthSnap = {}

  Atlas.State.PlanterData.clearTimerSnap = function(pl)
    if type(pl) ~= "table" then
      return
    end
    if pl.ActorID ~= nil then
      _timerGrowthSnap[tostring(pl.ActorID)] = nil
    end
    local fName = (pl.Pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(pl.Pos) or nil
    _timerGrowthSnap[tostring(pl.Type or "?") .. "@" .. tostring(fName or "?")] = nil
  end

  Atlas.State.PlanterData.timer = function(p1, p2, p3)
    if type(p1) ~= "table" or not Atlas.Config then
      return
    end
    local rawPct = type(p1.GrowthPercent) == "number" and p1.GrowthPercent or 0
    local growthPct = rawPct
    local fieldName = (p1.Pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(p1.Pos) or nil

    local pDefFallback = type(p1.Type) == "string" and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
      and Atlas.State.PlanterData.planters[normalizePlanterKey(p1.Type)] or nil
    local potName = (p1.PotModel and p1.PotModel.Name) or (pDefFallback and pDefFallback.DisplayName) or tostring(p1.Type or "Planter")
    local maxG = getPlanterMaxGrowth(Atlas, p1.Type)
    local growthMult = (pDefFallback and type(pDefFallback.GrowthFields) == "table" and fieldName and tonumber(pDefFallback.GrowthFields[fieldName])) or 1
    if growthMult <= 0 then
      growthMult = 1
    end

    -- Smooth 1s UI interpolation for both PC (LocalPlanters updates only every ~15-60s) and Mobile fallback
    if p2 and not p3 and maxG > 0 then
      local snapKey = tostring(p1.ActorID or (tostring(p1.Type or "?") .. "@" .. tostring(fieldName or "?")))
      if rawPct >= 1 then
        _timerGrowthSnap[snapKey] = nil
      elseif not p1._interpolated and rawPct >= 0 then
        local nowClk = os.clock()
        local snap = _timerGrowthSnap[snapKey]
        if not snap or math.abs(snap.raw - rawPct) > 1e-6 then
          snap = { raw = rawPct, at = nowClk }
          _timerGrowthSnap[snapKey] = snap
        end
        local dt = math.max(0, nowClk - snap.at)
        if dt > 0 then
          growthPct = math.clamp(rawPct + (dt * growthMult / maxG), 0, 0.9999)
        end
      end
    end

    local isQuestPlanter = false
    if Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.planters
      and Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.planters) == "table" then
      for _, q in ipairs(Atlas.State.Quests.planters) do
        if type(q) == "table" then
          if q.Type == "Planter Items" and Atlas.State.PlanterData.itemsquest(p1.Type, fieldName, q.Item) then
            isQuestPlanter = true
          elseif q.Type == "Planter Tokens" and (not q.Field or q.Field == fieldName) and (not q.Planter or potName == q.Planter) then
            isQuestPlanter = true
          elseif q.Type == "Planter Nectar" and type(q.NectarType) == "string" then
            local nf = Atlas.State.PlanterData[string.lower(q.NectarType)]
            if type(nf) == "table" and fieldName and table.find(nf, fieldName) then
              isQuestPlanter = true
            end
          end
        end
      end
    end

    local remainingSec = nil
    local pCfg = Atlas.Config.planters
    local isConsumable = (CONSUMABLE_DISPLAY[potName] == true)
    local effMaxG = maxG / growthMult
    local growthRemSec = math.max(0, 1 - growthPct) * effMaxG
    if not isQuestPlanter and not isConsumable and type(pCfg) == "table" then
      if pCfg.method == "Nectar" and type(pCfg.nectar) == "table" and pCfg.nectar.harvestaftertime then
        local remHours = (tonumber(pCfg.nectar.timetoharvest) or 0) - (growthPct * effMaxG / 3600)
        remainingSec = math.min(growthRemSec, remHours < 0 and 0 or (remHours * 3600))
      elseif pCfg.method == "Cycles" and type(pCfg.cycles) == "table" and pCfg.cycles.lastcycle then
        local cyc = pCfg.cycles["cycle" .. tostring(pCfg.cycles.lastcycle)]
        if type(cyc) == "table" and cyc.harvestaftertime and type(pCfg.cycles.started) == "number" then
          local rem = (tonumber(cyc.timetoharvest) or 0) * 3600 - (os.time() - pCfg.cycles.started)
          remainingSec = math.min(growthRemSec, rem < 0 and 0 or rem)
        end
      elseif pCfg.method == "Manual" and type(pCfg.manual) == "table" then
        for slotIdx = 1, 3 do
          local slot = pCfg.manual["planter" .. slotIdx]
          if type(slot) == "table" and slot.planter == potName and slot.harvestaftertime then
            local remHours = (tonumber(slot.timetoharvest) or 0) - (growthPct * effMaxG / 3600)
            remainingSec = math.min(growthRemSec, remHours < 0 and 0 or (remHours * 3600))
            break
          end
        end
      end
    end

    if p3 then
      if remainingSec ~= nil then
        return math.floor(remainingSec + 1e-4)
      end
      return math.floor(growthRemSec + 1e-4)
    end

    local function formatPlanterDuration(sec)
      local s = math.max(0, math.floor(sec + 1e-4))
      if s >= 3600 then
        return string.format("%02i:%02i:%02i", math.floor(s / 3600), math.floor(s / 60 % 60), math.floor(s % 60))
      elseif s >= 60 then
        return string.format("%02i:%02i", math.floor(s / 60), math.floor(s % 60))
      else
        return tostring(s) .. "s"
      end
    end

    local fieldSuffix = fieldName and (" (" .. fieldName .. ")") or ""

    if remainingSec ~= nil then
      local timeStr = formatPlanterDuration(remainingSec)
      if p2 then
        return potName .. ": " .. timeStr .. " left" .. fieldSuffix
      end
      return timeStr .. " left"
    end

    if p2 then
      local targetPct = 1
      if not isQuestPlanter and not isConsumable and type(pCfg) == "table" then
        if pCfg.method == "Nectar" and type(pCfg.nectar) == "table" and pCfg.nectar.harvestatpercentage then
          targetPct = math.clamp((tonumber(pCfg.nectar.harvestat) or 100) / 100, 0.01, 1)
        elseif pCfg.method == "Cycles" and type(pCfg.cycles) == "table" and pCfg.cycles.lastcycle then
          local cyc = pCfg.cycles["cycle" .. tostring(pCfg.cycles.lastcycle)]
          if type(cyc) == "table" and cyc.harvestatpercentage then
            targetPct = math.clamp((tonumber(cyc.harvestat) or 100) / 100, 0.01, 1)
          end
        elseif pCfg.method == "Manual" and type(pCfg.manual) == "table" then
          for slotIdx = 1, 3 do
            local slot = pCfg.manual["planter" .. slotIdx]
            if type(slot) == "table" and slot.planter == potName and slot.harvestatpercentage then
              targetPct = math.clamp((tonumber(slot.harvestat) or 100) / 100, 0.01, 1)
              break
            end
          end
        end
      end
      local pctDisp = math.floor(growthPct * 100 + 1e-4)
      local gui = p1.Gui
      local bar = gui and gui:FindFirstChild("Bar")
      local lbl = bar and bar:FindFirstChild("TextLabel")
      local rawText = (lbl and type(lbl.Text) == "string" and #lbl.Text > 0) and lbl.Text or (potName .. " (" .. pctDisp .. "%)")
      local guiPct = tonumber(string.match(rawText, "(%d+)%%"))
      if guiPct and pctDisp > guiPct and rawPct < 1 then
        rawText = string.gsub(rawText, "(%d+)%%", tostring(pctDisp) .. "%%", 1)
      end
      local baseStr = string.gsub(string.gsub(rawText, " %(", ": "), "%)", "")
      local etaSec = math.max(0, targetPct - growthPct) * effMaxG
      if etaSec > 0 then
        return baseStr .. " | " .. formatPlanterDuration(etaSec) .. fieldSuffix
      end
      return baseStr .. fieldSuffix
    end
    return math.floor(growthPct * 100) .. "%"
  end
  return
end

function M.registerTasks(Atlas)
  local _nextCheckTime = nil
  local _plantFailCooldown = {}
  local _harvestFailCooldown = {}
  local _noUpvalNotified = false

  local _fallbackGrowthSnap = {}
  local _lastPlanterCacheRefreshAt = os.clock()

  Atlas.Features.GetActivePlanters = function()
    if not (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue) or Atlas.Runtime.hasGetUpvalue() then
      local list = Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.Runtime.getUpvalue(Atlas.GameModules and Atlas.GameModules.CheckNearbyPlanters, 1)
      if type(list) == "table" then
        -- Live LocalPlanters upvalue is authoritative on PC even when empty (0 active planters):
        -- never fall through to stale ClientStatCache and resurrect a just-harvested ghost planter.
        return list
      end
    end
    -- Fallback for mobile/executors without debug.getupvalue: reconstruct from ClientStatCache.Planters + workspace.Planters
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if not (csc and type(csc.Get) == "function") then
      return nil
    end
    local nowRefreshClk = os.clock()
    if (nowRefreshClk - _lastPlanterCacheRefreshAt) >= 15 and type(csc.Update) == "function" then
      _lastPlanterCacheRefreshAt = nowRefreshClk
      local okU, resU = pcall(Atlas.ClientStatCache, csc.Update, csc)
      if not (okU and resU ~= nil) then
        pcall(Atlas.ClientStatCache, csc.Update)
      end
    end
    local okS, stats = pcall(Atlas.ClientStatCache, csc.Get, csc)
    if not (okS and type(stats) == "table") then
      okS, stats = pcall(Atlas.ClientStatCache, csc.Get)
    end
    if not (okS and type(stats) == "table") then
      return nil
    end
    local rawPlanters = stats.Planters or stats.ActivePlanters
    if type(rawPlanters) ~= "table" then
      table.clear(_fallbackGrowthSnap)
      return nil
    end
    local wsPlanters = workspace and workspace:FindFirstChild("Planters")
    local wsModels = {}
    if wsPlanters then
      local okCh, ch = pcall(wsPlanters.GetChildren, wsPlanters)
      if okCh and type(ch) == "table" then
        for _, m in ipairs(ch) do
          table.insert(wsModels, m)
        end
      end
    end
    local out = {}
    local seenActor = {}
    local nowEpoch = os.time()
    local nowClk = os.clock()
    for k, entry in pairs(rawPlanters) do
      if type(entry) == "table" then
        local pType = entry.Type or entry.PlanterType or entry.Name
        local actorId = entry.ActorID or entry.Id or entry.ID or k
        local pos = entry.Pos or entry.Position
        if type(pos) == "table" then
          local px = tonumber(pos.X or pos.x or pos[1])
          local py = tonumber(pos.Y or pos.y or pos[2])
          local pz = tonumber(pos.Z or pos.z or pos[3])
          if px and py and pz then
            pos = Vector3.new(px, py, pz)
          else
            pos = nil
          end
        elseif not (typeof and typeof(pos) == "Vector3") then
          pos = nil
        end
        local maxG = getPlanterMaxGrowth(Atlas, pType)
        local pDefFb = type(pType) == "string" and Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
          and Atlas.State.PlanterData.planters[normalizePlanterKey(pType)] or nil
        local fNameFb = (pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(pos) or nil
        local gMultFb = (pDefFb and type(pDefFb.GrowthFields) == "table" and fNameFb and tonumber(pDefFb.GrowthFields[fNameFb])) or 1
        if gMultFb <= 0 then
          gMultFb = 1
        end
        local rawGrowth = tonumber(entry.GrowthPercent or entry.Growth or entry.Percent)
        local growth = rawGrowth
        local interpolated = false
        if rawGrowth ~= nil then
          seenActor[actorId] = true
          local snap = _fallbackGrowthSnap[actorId]
          if not snap or math.abs(snap.raw - rawGrowth) > 1e-6 then
            snap = { raw = rawGrowth, at = nowClk }
            _fallbackGrowthSnap[actorId] = snap
          end
          if rawGrowth >= 0 and rawGrowth < 1 and maxG > 0 then
            local dt = math.max(0, nowClk - snap.at)
            growth = math.clamp(rawGrowth + (dt * gMultFb / maxG), 0, 0.9999)
            interpolated = true
          end
        else
          local st = tonumber(entry.StartTime or entry.PlantedTime or entry.Time)
          if st and st > 1000000000 and maxG > 0 then
            growth = math.clamp((nowEpoch - st) * gMultFb / maxG, 0, 1)
            interpolated = true
          else
            growth = 0
          end
        end
        local potModel = nil
        local potGui = nil
        if pos then
          for _, m in ipairs(wsModels) do
            local okPos, mPos = pcall(function()
              local pp = m.PrimaryPart or m:FindFirstChild("PlanterBulb") or m:FindFirstChildWhichIsA("BasePart")
              return pp and pp.Position or m:GetPivot().Position
            end)
            if okPos and mPos then
              local okD, dMag = pcall(function() return (mPos - pos).Magnitude end)
              if okD and type(dMag) == "number" and dMag < 12 then
                potModel = m
                if type(m.GetChildren) == "function" then
                  local okGc, mCh = pcall(m.GetChildren, m)
                  if okGc and type(mCh) == "table" then
                    for _, mc in ipairs(mCh) do
                      local okMn, mNm = pcall(function() return mc.Name end)
                      if okMn and mNm == "Gui" then
                        potGui = mc
                        break
                      end
                    end
                  end
                end
                break
              end
            end
          end
        end
        if pType and pos then
          table.insert(out, {
            ActorID = actorId,
            Type = pType,
            Pos = pos,
            GrowthPercent = growth,
            IsMine = true,
            Active = true,
            PotModel = potModel,
            Gui = potGui,
            _fallback = true,
            _interpolated = interpolated,
          })
        end
      end
    end
    for aid in pairs(_fallbackGrowthSnap) do
      if not seenActor[aid] then
        _fallbackGrowthSnap[aid] = nil
      end
    end
    if #out == 0 then
      -- Explicit empty stats.Planters = {} means 0 active planters (allow Mobile to plant from 0);
      -- non-empty unparseable rawPlanters returns nil so unknown schemas don't spam-plant.
      if next(rawPlanters) == nil then
        return out
      end
      return nil
    end
    return out
  end

  local function getPlanterNectarHours(pType, nectarTitle)
    local pt = Atlas.Modules and Atlas.Modules.PlanterTypes
    local def = lookupPlanterDef(pt, pType)
    if type(def) == "table" and type(def.MaxGrowth) == "number" and def.MaxGrowth > 0 then
      local mult = 1
      if type(def.NectarMultipliers) == "table" and type(def.NectarMultipliers[nectarTitle]) == "number" then
        mult = def.NectarMultipliers[nectarTitle]
      end
      return (def.MaxGrowth / 3600) * mult
    end
    return 2
  end

  local function safeNotify(title, msg)
    if Atlas.UI and type(Atlas.UI.Notify) == "function" then
      pcall(Atlas.UI.Notify, title, msg)
    end
  end

  local function safeToggle(elem, val)
    if elem and Atlas.UI and Atlas.UI.Controls and type(Atlas.UI.Controls.ToggleSwitch) == "function" then
      pcall(Atlas.UI.Controls.ToggleSwitch, elem, val)
    end
  end

  local function getPlanterPotName(pl)
    if type(pl) ~= "table" then
      return nil
    end
    if pl.PotModel and pl.PotModel.Name then
      return pl.PotModel.Name
    end
    if type(pl.Type) == "string" then
      local pDef = Atlas.State.PlanterData and Atlas.State.PlanterData.planters and Atlas.State.PlanterData.planters[normalizePlanterKey(pl.Type)]
      if pDef and pDef.DisplayName then
        return pDef.DisplayName
      end
    end
    return nil
  end

  local function collectActiveMinePlanters(activeList)
    local mine = {}
    if type(activeList) ~= "table" then
      return mine
    end
    for _, pl in pairs(activeList) do
      if type(pl) == "table" and pl.IsMine and pl.Active ~= false and not pl.Collected then
        table.insert(mine, pl)
      end
    end
    return mine
  end
  Atlas.Features.CollectActiveMinePlanters = collectActiveMinePlanters

  local function isFieldOccupied(activeList, fieldName)
    for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
      if pl.Pos and Atlas.Movement.RawHelper(pl.Pos) == fieldName then
        return true
      end
    end
    return false
  end

  local function findActivePlanter(activeList, displayName)
    for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
      if getPlanterPotName(pl) == displayName then
        return pl
      end
    end
    return nil
  end

  local function getActiveIfUnder3()
    local list = Atlas.Features.GetActivePlanters()
    if type(list) ~= "table" then
      return nil
    end
    if #collectActiveMinePlanters(list) < 3 then
      return list
    end
    return nil
  end

  local function displayNameToEggKey(displayName)
    if type(displayName) ~= "string" or displayName == "" then
      return nil
    end
    local plantersMap = Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
    if type(plantersMap) ~= "table" then
      return nil
    end
    if plantersMap[displayName] ~= nil then
      return displayName
    end
    for k, v in pairs(plantersMap) do
      if type(v) == "table" and v.DisplayName == displayName then
        return k
      end
    end
    local norm = normalizePlanterKey(displayName)
    if norm ~= "" and plantersMap[norm] ~= nil then
      return norm
    end
    local lowTarget = string.lower(string.gsub(displayName, "%s+", ""))
    for k, v in pairs(plantersMap) do
      if string.lower(string.gsub(k, "%s+", "")) == lowTarget
        or (type(v) == "table" and type(v.DisplayName) == "string" and string.lower(string.gsub(v.DisplayName, "%s+", "")) == lowTarget) then
        return k
      end
    end
    return nil
  end
  if Atlas.State and Atlas.State.PlanterData then
    Atlas.State.PlanterData.displayNameToEggKey = displayNameToEggKey
  end

  local function isPlanterReadyForNectarQuest(pl, q, potName)
    if type(pl) ~= "table" or type(q) ~= "table" then
      return false
    end
    local growthPct = tonumber(pl.GrowthPercent) or 0
    if growthPct >= 1 then
      return true
    end
    if potName and CONSUMABLE_DISPLAY[potName] then
      return false
    end
    if growthPct < 0.10 then
      return false
    end
    local remSec = tonumber(q.Remaining)
    if (not remSec or remSec <= 0) and type(q.Progress) == "table" then
      local need = tonumber(q.Progress[3]) or 0
      local cur = tonumber(q.Progress[2]) or 0
      if need > 0 then
        remSec = math.max(0, need - cur)
      end
    end
    if not remSec or remSec <= 0 then
      return false
    end
    local maxNectarSec = getPlanterNectarHours(pl.Type, q.NectarType) * 3600
    if maxNectarSec <= 0 then
      maxNectarSec = 7200
    end
    return (growthPct * maxNectarSec) >= (remSec * 1.15)
  end
  if Atlas.State and Atlas.State.PlanterData then
    Atlas.State.PlanterData.isNectarQuestReady = isPlanterReadyForNectarQuest
  end

  local function getOwnedPlanters()
    local owned = {}
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    local okCur, curEggs = false, nil
    local okPur, purEggs = false, nil
    if csc and type(csc.Get) == "function" then
      okCur, curEggs = pcall(Atlas.ClientStatCache, csc.Get, nil, "Eggs")
      okPur, purEggs = pcall(Atlas.ClientStatCache, csc.Get, nil, { "Totals", "Purchases", "Eggs" })
    end
    local hasCurTable = okCur and type(curEggs) == "table"
    if hasCurTable then
      for k, v in pairs(curEggs) do
        if type(k) == "string" and string.find(k, "Planter", 1, true) and type(v) == "number" and v > 0 then
          owned[k] = true
        end
      end
    end
    if okPur and type(purEggs) == "table" then
      for k, v in pairs(purEggs) do
        if type(k) == "string" and string.find(k, "Planter", 1, true) and v and (type(v) ~= "number" or v > 0) then
          if CONSUMABLE_KEYS[k] and hasCurTable and (tonumber(curEggs[k]) or 0) <= 0 then
            -- Consumable planter explicitly depleted (0 or absent) in current inventory; skip to avoid infinite failed-plant loop
          else
            owned[k] = true
          end
        end
      end
    end
    return owned
  end

  local function isFieldBlockedByBoss(fieldName)
    if type(fieldName) ~= "string" then
      return false
    end
    local isMon = Atlas.Features and Atlas.Features.IsMonsterReady
    if fieldName == "Coconut Field" and isMon and isMon("CoconutCrab") then
      return true
    end
    if fieldName == "Stump Field" and isMon and isMon("StumpSnail") then
      return true
    end
    if fieldName == "Mountain Top Field" then
      local m = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo
      if m ~= nil and (m == true or m.Parent ~= nil) then
        return true
      end
    end
    return false
  end

  local function harvestPlanter(ctx, pl, displayName, fieldName)
    if type(pl) ~= "table" or pl.Collected or not pl.Active then
      return true
    end
    if isFieldBlockedByBoss(fieldName) then
      return false
    end
    local hKey = tostring(pl.ActorID or displayName or "")
    if _harvestFailCooldown[hKey] and os.clock() < _harvestFailCooldown[hKey] then
      return false
    end
    Atlas.UI.Console.status(nil, "Harvesting", displayName, "in", fieldName)
    if not Atlas.Movement.WalkTo(ctx, pl.Pos, displayName) then
      if ctx and ctx.cancelled then
        return true
      end
      _harvestFailCooldown[hKey] = os.clock() + 60
      return false
    end

    local taskObj = Atlas.TaskManager and Atlas.TaskManager.task1
    local restorePriority = (Atlas.TaskManager and Atlas.TaskManager.priority and Atlas.TaskManager.priority.planters) or (taskObj and taskObj.priority)
    if taskObj then
      taskObj.priority = 0
    end

    local function finish(ret)
      if taskObj and restorePriority ~= nil then
        taskObj.priority = restorePriority
      end
      return ret
    end

    local okHarvest = pcall(function()
      local startWait = os.clock()
      local lastPollAt = startWait
      pl.Collected = true
      Atlas.Events.PlanterModelCollect:FireServer(pl.ActorID)
      while pl.Active and os.clock() - startWait < 10 do
        Atlas.Services.RunService.Heartbeat:Wait()
        local hum = Atlas.Player and Atlas.Player.Humanoid
        if hum and hum.Health == 0 then
          ctx.cancelled = nil
        elseif ctx.cancelled then
          if pl.Active then
            pl.Collected = nil
          end
          return
        elseif pl._fallback then
          if pl.PotModel and not pl.PotModel.Parent then
            pl.Active = false
            break
          end
          if (os.clock() - lastPollAt) >= 0.5 then
            lastPollAt = os.clock()
            local okU, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            local rawP = okU and type(fresh) == "table" and (fresh.Planters or fresh.ActivePlanters) or nil
            if type(rawP) == "table" then
              local stillThere = false
              for k, e in pairs(rawP) do
                if type(e) == "table" and (e.ActorID == pl.ActorID or e.Id == pl.ActorID or e.ID == pl.ActorID or k == pl.ActorID) then
                  stillThere = true
                  break
                end
              end
              if not stillThere then
                pl.Active = false
                break
              end
            end
          end
        end
      end

      if pl.Active then
        pl.Collected = nil
        _harvestFailCooldown[hKey] = os.clock() + 60
        Atlas.UI.Console.warn("Failed to harvest", displayName, "in", fieldName)
        return
      end

      _harvestFailCooldown[hKey] = nil
      if Atlas.State and Atlas.State.Quests then
        Atlas.State.Quests.lastcheck = 0
      end
      if Atlas.State and Atlas.State.PlanterData and type(Atlas.State.PlanterData.clearTimerSnap) == "function" then
        Atlas.State.PlanterData.clearTimerSnap(pl)
      end
      if pl.ActorID ~= nil then
        _fallbackGrowthSnap[pl.ActorID] = nil
      end
      if Atlas.Webhooks and Atlas.Webhooks.stats then
        Atlas.Webhooks.stats["Total Planters"] = (Atlas.Webhooks.stats["Total Planters"] or 0) + 1
      end
      if fieldName and Atlas.Movement.GetFieldAtPos then
        Atlas.Movement.GetFieldAtPos(fieldName)
      end

      local lootStart = os.clock()
      local lastTokenClock = nil
      local lootOpts = {
        loot = true,
        loot2 = true,
        ignoreflower = true,
        ignoremats = true,
        ignoremask = true,
        ignoresprinklers = true,
        ignoreavoidmobs = true,
        ignoreconvert = true,
        ignorestatus = true,
      }
      local setTaskCtx = Atlas.Features.SetTaskContext
      while os.clock() - lootStart < 8 and Atlas.Services.RunService.Heartbeat:Wait() do
        local hum = Atlas.Player and Atlas.Player.Humanoid
        if hum and hum.Health == 0 then
          ctx.cancelled = nil
          lastTokenClock = os.clock() + 300
          lootStart = os.clock() - 12
        elseif ctx.cancelled then
          return
        else
          if setTaskCtx and setTaskCtx("planters", lootOpts) then
            lastTokenClock = os.clock()
          end
          if (os.clock() - lootStart) >= 1.8 and lastTokenClock and (os.clock() - lastTokenClock > 1.2) then
            break
          end
        end
      end
    end)
    if not okHarvest and pl.Active then
      pl.Collected = nil
    end
    if Atlas.Features and type(Atlas.Features.RefreshPlanterTimers) == "function" then
      pcall(Atlas.Features.RefreshPlanterTimers)
    end

    return finish((not pl.Active) or (ctx and ctx.cancelled == true))
  end

  local function plantPlanter(ctx, displayName, fieldName, reasonLabel)
    if type(displayName) ~= "string" or type(fieldName) ~= "string" or NON_PLANTABLE_FIELDS[fieldName] then
      return nil
    end
    if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge" then
      return nil
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local targetZone = fz and fz:FindFirstChild(fieldName)
    if not targetZone then
      return nil
    end
    local failKey = displayName .. "|" .. fieldName
    if _plantFailCooldown[failKey] and os.clock() < _plantFailCooldown[failKey] then
      return nil
    end
    local suffix = reasonLabel and ("(" .. tostring(reasonLabel) .. ")") or ""
    Atlas.UI.Console.status(nil, "Planting", displayName, "in", fieldName, suffix)
    if not Atlas.Movement.WalkTo(ctx, targetZone.Position, fieldName) then
      if not ctx.cancelled then
        _plantFailCooldown[failKey] = os.clock() + 60
      end
      return nil
    end
    if Atlas.Movement.DeployGlider then
      Atlas.Movement.DeployGlider(ctx)
    end
    if ctx.cancelled then
      return nil
    end
    local curFieldNow = Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper
      and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
    if curFieldNow ~= fieldName or NON_PLANTABLE_FIELDS[curFieldNow] then
      _plantFailCooldown[failKey] = os.clock() + 30
      return nil
    end
    Atlas.Events.PlayerActivesCommand:FireServer({ Name = displayName })
    local waitStart = os.clock()
    local lastPlantPoll = waitStart
    local noUpv = (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and not Atlas.Runtime.hasGetUpvalue()) == true
    while true do
      if ctx.cancelled then
        return nil
      end
      if os.clock() - waitStart >= 10 or not Atlas.Services.RunService.Heartbeat:Wait() then
        _plantFailCooldown[failKey] = os.clock() + 120
        return nil
      end
      if noUpv and (os.clock() - lastPlantPoll) >= 0.5 then
        lastPlantPoll = os.clock()
        if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        end
      end
      local activeList = Atlas.Features.GetActivePlanters()
      if type(activeList) ~= "table" then
        if noUpv then
          continue
        end
        return nil
      end
      for _, pl in pairs(activeList) do
        if type(pl) == "table" and pl.IsMine and pl.Active ~= false and not pl.Collected and getPlanterPotName(pl) == displayName then
          _plantFailCooldown[failKey] = nil
          if Atlas.Features and type(Atlas.Features.RefreshPlanterTimers) == "function" then
            pcall(Atlas.Features.RefreshPlanterTimers)
          end
          return true
        end
      end
    end
  end

  local function isPlantOnCooldown(displayName, fieldName)
    if type(displayName) ~= "string" or type(fieldName) ~= "string" then
      return false
    end
    local fk = displayName .. "|" .. fieldName
    local untilClk = _plantFailCooldown[fk]
    if untilClk then
      if os.clock() < untilClk then
        return true
      end
      _plantFailCooldown[fk] = nil
    end
    return false
  end

  local function pickBestPlanterForFields(activeList, candidateFields, forcedEggKey, allowedMap, ownedMap)
    local fieldSet = {}
    if type(candidateFields) == "table" then
      for _, fName in ipairs(candidateFields) do
        if Atlas.State.FieldTokens and Atlas.State.FieldTokens[fName] and not NON_PLANTABLE_FIELDS[fName] then
          fieldSet[fName] = true
        end
      end
    elseif type(Atlas.State.FieldTokens) == "table" then
      for fName in pairs(Atlas.State.FieldTokens) do
        if not NON_PLANTABLE_FIELDS[fName] then
          fieldSet[fName] = true
        end
      end
    end

    local bestScore = -1
    local bestPlanter = nil
    local bestField = nil
    for fName in pairs(fieldSet) do
      if not NON_PLANTABLE_FIELDS[fName] and not isFieldBlockedByBoss(fName) and not isFieldOccupied(activeList, fName) then
        if forcedEggKey then
          local pDef = Atlas.State.PlanterData.planters[forcedEggKey]
          if type(pDef) == "table" and not isPlantOnCooldown(pDef.DisplayName, fName) then
            local gScore = (type(pDef.GrowthFields) == "table" and pDef.GrowthFields[fName]) or 0
            if gScore > bestScore then
              bestScore = gScore
              bestPlanter = pDef.DisplayName
              bestField = fName
            end
          end
        else
          local localBestScore = nil
          local localBestName = nil
          for eggKey, pDef in pairs(Atlas.State.PlanterData.planters) do
            local dName = pDef.DisplayName
            if allowedMap[dName] and ownedMap[eggKey] and not findActivePlanter(activeList, dName) and not isPlantOnCooldown(dName, fName) then
              local gScore = (type(pDef.GrowthFields) == "table" and pDef.GrowthFields[fName]) or 0
              if localBestScore == nil or gScore > localBestScore then
                localBestScore = gScore
                localBestName = dName
              end
            end
          end
          if localBestScore ~= nil and localBestScore > bestScore then
            bestScore = localBestScore
            bestPlanter = localBestName
            bestField = fName
          end
        end
      end
    end
    return bestPlanter, bestField
  end

  local function shouldHarvestByCondition(pl, displayName, cfgObj, isCycles, cyclesStarted)
    local growthPct = type(pl.GrowthPercent) == "number" and pl.GrowthPercent or 0
    if CONSUMABLE_DISPLAY[displayName] then
      return growthPct == 1
    end
    if growthPct == 1 then
      return true
    end
    if cfgObj.harvestatpercentage and growthPct * 100 >= (tonumber(cfgObj.harvestat) or 100) then
      return true
    end
    if cfgObj.harvestaftertime then
      if isCycles then
        if type(cyclesStarted) == "number" and (os.time() - cyclesStarted) > (tonumber(cfgObj.timetoharvest) or 0) * 3600 then
          return true
        end
      else
        local maxG = getPlanterMaxGrowth(Atlas, pl.Type)
        local fName = (pl.Pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(pl.Pos) or nil
        local pDef = type(pl.Type) == "string" and Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
          and Atlas.State.PlanterData.planters[normalizePlanterKey(pl.Type)] or nil
        local growthMult = (pDef and type(pDef.GrowthFields) == "table" and fName and tonumber(pDef.GrowthFields[fName])) or 1
        if growthMult <= 0 then
          growthMult = 1
        end
        local effMaxG = maxG / growthMult
        if growthPct * effMaxG / 3600 >= (tonumber(cfgObj.timetoharvest) or 0) then
          return true
        end
      end
    end
    return false
  end

  local function runPlanterScheduler(ctx, activeList)
    local schedStart = os.clock()
    local function exceededPlantBudget()
      if (os.clock() - schedStart) >= 18 then
        _nextCheckTime = os.clock() + 20
        return true
      end
      return false
    end
    local questProtected = {}
    local pCfg = Atlas.Config.planters
    local rewardsCfg = pCfg.rewards

    -- Validate Monthly Rewards configuration
    if type(rewardsCfg) == "table" and rewardsCfg.enabled then
      local hasRewards = false
      if type(rewardsCfg.rewards) == "table" then
        for _, v in pairs(rewardsCfg.rewards) do
          if v == true then
            hasRewards = true
            break
          end
        end
      end
      local hasSwirled = rewardsCfg.swirled == true and type(rewardsCfg.swirledp) == "table" and next(rewardsCfg.swirledp) ~= nil
      local hasCaustic = rewardsCfg.caustic == true and type(rewardsCfg.causticp) == "table" and next(rewardsCfg.causticp) ~= nil
      if not (hasRewards or hasSwirled or hasCaustic) then
        local rewardsToggle = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters
          and Atlas.UI.Elements.planters.rewards and Atlas.UI.Elements.planters.rewards.enabled
        if rewardsToggle then
          safeToggle(rewardsToggle, false)
        end
        rewardsCfg.enabled = false
        safeNotify("Auto Monthly Rewards", "You must select at least one reward or planter")
      end
    end

    -- Precompute quest-protected active planters so Cycle validation ignores them
    local mineList = collectActiveMinePlanters(activeList)
    if Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.planters
      and Atlas.State.Quests and type(Atlas.State.Quests.planters) == "table" then
      for _, q in ipairs(Atlas.State.Quests.planters) do
        if type(q) == "table" then
          for _, pl in ipairs(mineList) do
            if pl.Pos and pl.GrowthPercent ~= 1 then
              local fName = Atlas.Movement.RawHelper(pl.Pos)
              local potName = getPlanterPotName(pl)
              if potName then
                if q.Type == "Planter Items" and Atlas.State.PlanterData.itemsquest(pl.Type, fName, q.Item) then
                  questProtected[potName] = true
                elseif q.Type == "Planter Tokens" and (not q.Field or q.Field == fName) and (not q.Planter or potName == q.Planter) then
                  questProtected[potName] = true
                elseif q.Type == "Planter Nectar" and type(q.NectarType) == "string" then
                  local nf = Atlas.State.PlanterData[string.lower(q.NectarType)]
                  if type(nf) == "table" and fName and table.find(nf, fName) then
                    questProtected[potName] = true
                  end
                end
              end
            end
          end
        end
      end
    end

    local nextCycle = nil
    local hasPendingCycleHarvest = false
    if pCfg.enabled then
      if pCfg.method == "Nectar" then
        local nCfg = pCfg.nectar
        if not (type(nCfg.allowedplanters) == "table" and next(nCfg.allowedplanters) ~= nil) then
          safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
          safeNotify("Auto Planters", "You must select at least one planter")
        elseif not (nCfg.comforting or nCfg.motivating or nCfg.satisfying or nCfg.refreshing or nCfg.invigorating) then
          safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
          safeNotify("Auto Planters", "You must select at least one nectar type")
        elseif not (nCfg.harvestatpercentage or nCfg.harvestaftertime) then
          safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
          safeNotify("Auto Planters", "You must select a harvest condition")
        end
      elseif pCfg.method == "Cycles" then
        local cCfg = pCfg.cycles
        local function countCyclePlanters(cycObj)
          if type(cycObj) ~= "table" then return 0 end
          local n = 0
          for idx = 1, 3 do
            local slot = cycObj["planter" .. idx]
            if type(slot) == "table" and slot.planter and slot.planter ~= "None" then
              n = n + 1
            end
          end
          return n
        end
        local myCurPlanters = #mineList
        if myCurPlanters >= 3 and type(cCfg.started) ~= "number" then
          cCfg.started = os.time()
          if not cCfg.lastcycle then
            cCfg.lastcycle = 1
          end
          Atlas.Utils.SaveConfig()
        end
        local wantAdvance = false
        if not cCfg.lastcycle or not cCfg.started then
          wantAdvance = true
        else
          local curCycleObj = cCfg["cycle" .. tostring(cCfg.lastcycle)]
          if type(curCycleObj) ~= "table" then
            wantAdvance = true
          elseif not (curCycleObj.harvestatpercentage or curCycleObj.harvestaftertime) then
            safeNotify("Auto Planters", "You must select a harvest condition")
            safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
          else
            if curCycleObj.harvestaftertime and type(cCfg.started) == "number"
              and (os.time() - cCfg.started) > (tonumber(curCycleObj.timetoharvest) or 0) * 3600 then
              wantAdvance = true
            elseif curCycleObj.harvestatpercentage then
              local anyBelow = false
              local checkedAny = false
              local hasAnyMine = false
              local thresh = tonumber(curCycleObj.harvestat) or 100
              for _, pl in ipairs(mineList) do
                hasAnyMine = true
                local potName = getPlanterPotName(pl)
                if not (potName and questProtected[potName]) and not (curCycleObj.ignoresmoking and pl.Puffshroom) then
                  checkedAny = true
                  local growthPct = tonumber(pl.GrowthPercent) or 0
                  local effThresh = (potName and CONSUMABLE_DISPLAY[potName]) and 100 or thresh
                  if growthPct * 100 < effThresh then
                    anyBelow = true
                    break
                  end
                end
              end
              if not anyBelow and (checkedAny or not hasAnyMine) then
                wantAdvance = true
              end
            end
          end
        end

        if wantAdvance then
          local startIdx = (type(cCfg.lastcycle) == "number" and cCfg.started) and ((cCfg.lastcycle % 5) + 1) or 1
          for step = 0, 4 do
            local candIdx = ((startIdx - 1 + step) % 5) + 1
            local candObj = cCfg["cycle" .. tostring(candIdx)]
            if countCyclePlanters(candObj) > 0 then
              if not (candObj.harvestatpercentage or candObj.harvestaftertime) then
                safeNotify("Auto Planters", "You must select a harvest condition")
                safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
              else
                nextCycle = candIdx
              end
              break
            end
          end
          if not nextCycle and pCfg.enabled then
            safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
            safeNotify("Auto Planters", "You must select at least one planter\nfor cycle 1")
          end
        end
      elseif pCfg.method == "Manual" then
        local anyPlant = false
        local anyHarvest = false
        for idx = 1, 3 do
          local slot = pCfg.manual["planter" .. idx]
          if type(slot) == "table" then
            if slot.plant then
              anyPlant = true
            end
            if slot.harvest then
              if slot.harvestatpercentage or slot.harvestaftertime then
                anyHarvest = true
              else
                safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.manual and Atlas.UI.Elements.planters.manual["harvest" .. idx], false)
                safeNotify("Auto Planters", "You must select a harvest condition")
              end
            end
          end
        end
        if not (anyHarvest or anyPlant) then
          safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.planters and Atlas.UI.Elements.planters.enabled, false)
          safeNotify("Auto Planters", "You must enable at least one planter to harvest or plant")
          return
        end
      end
    end

    -- Validate AutoQuest Planters
    local aq = Atlas.Config.autoquest
    if aq and aq.enabled and aq.planters then
      if not (type(aq.allowedplanters) == "table" and next(aq.allowedplanters) ~= nil) then
        safeToggle(Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.quests and Atlas.UI.Elements.quests.planters, false)
        safeNotify("Auto Quest Planters", "You must select at least one planter")
        return
      end
      if Atlas.State.Quests and type(Atlas.State.Quests.Refresh) == "function"
        and os.clock() - (tonumber(Atlas.State.Quests.lastcheck) or 0) > 0.25 then
        Atlas.State.Quests:Refresh()
      end
    end

    -- Phase 1: Harvest quest planters & mark active quest planters as protected
    local questPlanters = (aq and aq.enabled and aq.planters and Atlas.State.Quests and type(Atlas.State.Quests.planters) == "table")
      and Atlas.State.Quests.planters
      or nil
    if questPlanters and questPlanters[1] then
      for _, q in ipairs(questPlanters) do
        if type(q) == "table" then
          if q.Type == "Planter Items" then
            for _, pl in ipairs(mineList) do
              if pl.Pos then
                local fName = Atlas.Movement.RawHelper(pl.Pos)
                if Atlas.State.PlanterData.itemsquest(pl.Type, fName, q.Item) then
                  local potName = getPlanterPotName(pl)
                  if potName then
                    if pl.GrowthPercent == 1 then
                      if harvestPlanter(ctx, pl, potName, fName) then
                        return true
                      end
                    else
                      questProtected[potName] = true
                    end
                  end
                end
              end
            end
          elseif q.Type == "Planter Tokens" then
            for _, pl in ipairs(mineList) do
              if pl.Pos then
                local potName = getPlanterPotName(pl)
                local fName = Atlas.Movement.RawHelper(pl.Pos)
                if potName and (not q.Field or q.Field == fName) and (not q.Planter or potName == q.Planter) then
                  if pl.GrowthPercent == 1 then
                    if harvestPlanter(ctx, pl, potName, fName) then
                      return true
                    end
                  else
                    questProtected[potName] = true
                  end
                end
              end
            end
          elseif q.Type == "Planter Nectar" and type(q.NectarType) == "string" then
            local nFields = Atlas.State.PlanterData[string.lower(q.NectarType)]
            if type(nFields) == "table" then
              for _, pl in ipairs(mineList) do
                if pl.Pos then
                  local fName = Atlas.Movement.RawHelper(pl.Pos)
                  if fName and table.find(nFields, fName) then
                    local potName = getPlanterPotName(pl)
                    if potName then
                      if isPlanterReadyForNectarQuest(pl, q, potName) then
                        if harvestPlanter(ctx, pl, potName, fName) then
                          return true
                        end
                      else
                        questProtected[potName] = true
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

    -- Phase 2: Harvest planters for active planter mode (Nectar / Cycles / Manual)
    if pCfg.enabled then
      if pCfg.method == "Nectar" then
        local nCfg = pCfg.nectar
        for idx = #mineList, 1, -1 do
          local pl = mineList[idx]
          if pl.Pos then
            local potName = getPlanterPotName(pl)
            if potName and not questProtected[potName] and not (nCfg.ignoresmoking and pl.Puffshroom) then
              if shouldHarvestByCondition(pl, potName, nCfg, false) then
                local fName = Atlas.Movement.RawHelper(pl.Pos)
                if harvestPlanter(ctx, pl, potName, fName) then
                  if not pl.Active then
                    if fName then
                      for _, nKey in ipairs(NECTAR_LOWER) do
                        if table.find(Atlas.State.PlanterData[nKey], fName) then
                          nCfg[nKey .. "lastfield"] = fName
                          Atlas.Utils.SaveConfig()
                          break
                        end
                      end
                    end
                  end
                  return true
                end
              end
            end
          end
        end
      elseif pCfg.method == "Cycles" and nextCycle then
        local cCfg = pCfg.cycles
        local activeCycleIdx = cCfg.lastcycle or nextCycle
        local cycleObj = cCfg["cycle" .. tostring(activeCycleIdx)] or cCfg["cycle" .. tostring(nextCycle)]
        if type(cycleObj) == "table" then
          for idx = #mineList, 1, -1 do
            local pl = mineList[idx]
            if pl.Pos then
              local potName = getPlanterPotName(pl)
              if potName and not questProtected[potName] and not (cycleObj.ignoresmoking and pl.Puffshroom) then
                if shouldHarvestByCondition(pl, potName, cycleObj, true, cCfg.started) then
                  local fName = Atlas.Movement.RawHelper(pl.Pos)
                  if harvestPlanter(ctx, pl, potName, fName) then
                    return true
                  else
                    hasPendingCycleHarvest = true
                  end
                end
              end
            end
          end
        end
      elseif pCfg.method == "Manual" then
        for idx = 1, 3 do
          local slot = pCfg.manual["planter" .. idx]
          if type(slot) == "table" and slot.harvest then
            local targetName = slot.planter
            local pl = findActivePlanter(activeList, targetName)
            if pl and not questProtected[targetName] and not (slot.ignoresmoking and pl.Puffshroom) then
              if shouldHarvestByCondition(pl, targetName, slot, false) then
                local fName = Atlas.Movement.RawHelper(pl.Pos)
                if harvestPlanter(ctx, pl, targetName, fName) then
                  if not pl.Active then
                    slot.lastfield = fName
                    Atlas.Utils.SaveConfig()
                  end
                  return true
                end
              end
            end
          end
        end
      end
    end

    -- Phase 3: Plant new planters if fewer than 3 are currently active
    local myCount = #mineList

    if myCount < 3 then
      local ownedPlanters = getOwnedPlanters()

      -- 3a: Quest planters
      if questPlanters and questPlanters[1] then
        local qAllowed = type(aq.allowedplanters) == "table" and aq.allowedplanters or {}
        for _, q in ipairs(questPlanters) do
          if type(q) == "table" then
            if q.Type == "Planter Items" then
              local alreadyActive = false
              for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
                if pl.Pos then
                  local fName = Atlas.Movement.RawHelper(pl.Pos)
                  if Atlas.State.PlanterData.itemsquest(pl.Type, fName, q.Item) then
                    alreadyActive = true
                    break
                  end
                end
              end
              local rules = (not alreadyActive) and (Atlas.State.PlanterData.items[q.Item] or {
                { Name = "PlentyPlanter", DisplayName = "The Planter Of Plenty" },
                {},
              }) or nil
              if type(rules) == "table" then
                local chosenPlanter, chosenField = nil, nil
                for _, rule in ipairs(rules) do
                  local canTry = true
                  if rule.DisplayName then
                    canTry = qAllowed[rule.DisplayName] and ownedPlanters[rule.Name] and not findActivePlanter(activeList, rule.DisplayName)
                  end
                  if canTry then
                    local pName, fName = pickBestPlanterForFields(activeList, rule.Fields, rule.Name, qAllowed, ownedPlanters)
                    if pName and fName then
                      chosenPlanter, chosenField = pName, fName
                      break
                    end
                  end
                end
                if chosenPlanter and chosenField then
                  local planted = plantPlanter(ctx, chosenPlanter, chosenField, tostring(q.Title or "Quest") .. ": " .. tostring(q.Item or ""))
                  if ctx.cancelled then
                    return true
                  end
                  if planted then
                    activeList = getActiveIfUnder3()
                    if not activeList then
                      _nextCheckTime = os.clock() + 5
                      return
                    end
                  elseif exceededPlantBudget() then
                    return
                  end
                end
              end
            elseif q.Type == "Planter Tokens" then
              local forcedName = q.Planter
              local forcedKey = forcedName and displayNameToEggKey(forcedName) or nil
              local maxTokenSlots = (forcedName ~= nil or q.Field ~= nil) and 1 or 3
              local placedTokenPasses = 0
              while placedTokenPasses < maxTokenSlots do
                placedTokenPasses = placedTokenPasses + 1
                local okForced = true
                if forcedName ~= nil then
                  local canonicalDisp = (forcedKey and Atlas.State.PlanterData.planters[forcedKey] and Atlas.State.PlanterData.planters[forcedKey].DisplayName) or forcedName
                  okForced = forcedKey ~= nil and (qAllowed[forcedName] or qAllowed[canonicalDisp]) and ownedPlanters[forcedKey] and not findActivePlanter(activeList, canonicalDisp)
                elseif q.Field == nil then
                  if #collectActiveMinePlanters(activeList) >= 3 then
                    okForced = false
                  end
                end
                if not okForced then
                  break
                end
                local candFields = q.Field and { q.Field } or nil
                local pName, fName = pickBestPlanterForFields(activeList, candFields, forcedKey, qAllowed, ownedPlanters)
                if not (pName and fName) then
                  break
                end
                local planted = plantPlanter(ctx, pName, fName, tostring(q.Title or "Quest") .. ": Tokens")
                if ctx.cancelled then
                  return true
                end
                if not planted then
                  if exceededPlantBudget() then
                    return
                  end
                  break
                end
                activeList = getActiveIfUnder3()
                if not activeList then
                  _nextCheckTime = os.clock() + 5
                  return
                end
              end
            elseif q.Type == "Planter Nectar" and type(q.NectarType) == "string" then
              local nKey = string.lower(q.NectarType)
              local nFields = Atlas.State.PlanterData[nKey]
              local prog = type(q.Progress) == "table" and q.Progress or nil
              local neededSec = prog and ((tonumber(prog[3]) or 0) - (tonumber(prog[2]) or 0)) or 0
              if type(nFields) == "table" and neededSec > 0 then
                local projectedHours = 0
                for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
                  if pl.Pos then
                    local fName = Atlas.Movement.RawHelper(pl.Pos)
                    if fName and table.find(nFields, fName) then
                      projectedHours = projectedHours + getPlanterNectarHours(pl.Type, q.NectarType)
                    end
                  end
                end
                local nPasses = 0
                while projectedHours * 3600 < neededSec and nPasses < 3 do
                  nPasses = nPasses + 1
                  local bestScore = -1
                  local bestPName, bestFName = nil, nil
                  for _, fName in ipairs(nFields) do
                    if Atlas.State.FieldTokens and Atlas.State.FieldTokens[fName] and not NON_PLANTABLE_FIELDS[fName]
                      and not isFieldBlockedByBoss(fName)
                      and not isFieldOccupied(activeList, fName) then
                      for eggKey, pDef in pairs(Atlas.State.PlanterData.planters) do
                        local dName = pDef.DisplayName
                        if qAllowed[dName] and ownedPlanters[eggKey] and not findActivePlanter(activeList, dName) and not isPlantOnCooldown(dName, fName) then
                          local nScore = (type(pDef.NectarTypes) == "table" and pDef.NectarTypes[nKey]) or 0
                          local gScore = (type(pDef.GrowthFields) == "table" and pDef.GrowthFields[fName]) or 0
                          if nScore + gScore > bestScore then
                            bestScore = nScore + gScore
                            bestPName = dName
                            bestFName = fName
                          end
                        end
                      end
                    end
                  end
                  if not (bestPName and bestFName) then
                    break
                  end
                  local planted = plantPlanter(ctx, bestPName, bestFName, tostring(q.Title or "Quest") .. ": " .. q.NectarType)
                  if ctx.cancelled then
                    return true
                  end
                  if not planted then
                    if exceededPlantBudget() then
                      return
                    end
                    break
                  end
                  projectedHours = projectedHours + getPlanterNectarHours(displayNameToEggKey(bestPName), q.NectarType)
                  activeList = getActiveIfUnder3()
                  if not activeList then
                    _nextCheckTime = os.clock() + 5
                    return
                  end
                end
              end
            end
          end
        end
      end

      -- 3b: Main Auto Planters mode (Nectar / Cycles / Manual)
      if pCfg.enabled then
        if pCfg.method == "Nectar" then
          local nCfg = pCfg.nectar
          local allowedMap = type(nCfg.allowedplanters) == "table" and nCfg.allowedplanters or {}
          local blacklisted = type(nCfg.blacklistedfields) == "table" and nCfg.blacklistedfields or nil
          for _pass = 1, 6 do
            local queue = {}
            for _, nectarTitle in ipairs(NECTAR_NAMES) do
              local nKey = string.lower(nectarTitle)
              if nCfg[nKey] then
                local activeForNectar = 0
                for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
                  if pl.Pos and table.find(Atlas.State.PlanterData[nKey], Atlas.Movement.RawHelper(pl.Pos)) then
                    activeForNectar = activeForNectar + 1
                  end
                end
                local curHours = 0
                local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
                if buffTile and type(buffTile.GetBuffTile) == "function" then
                  local okT, tile = pcall(Atlas.ClientStatCache, buffTile.GetBuffTile, nectarTitle .. " Nectar")
                  if okT and tile and tile.Obj then
                    local bg = tile.Obj:FindFirstChild("BG")
                    local bar = bg and bg:FindFirstChild("Bar")
                    if bar and bar.Size and bar.Size.Y and type(bar.Size.Y.Scale) == "number" then
                      curHours = bar.Size.Y.Scale * 24
                    end
                  end
                end
                local minHours = tonumber(nCfg[nKey .. "min"]) or 0
                local prio = tonumber(nCfg[nKey .. "p"]) or 5
                if activeForNectar == 0 then
                  table.insert(queue, { name = nKey, nectar = curHours, p = prio })
                  if curHours < minHours then
                    table.insert(queue, { name = nKey, nectar = curHours, p = prio })
                  end
                elseif activeForNectar == 1 and curHours < minHours then
                  table.insert(queue, { name = nKey, nectar = curHours, p = prio })
                end
              end
            end

            -- Strict weak ordering: below-min nectars first, then lower priority number, then lower nectar hours
            table.sort(queue, function(a, b)
              local aLow = a.nectar < (tonumber(nCfg[a.name .. "min"]) or 0)
              local bLow = b.nectar < (tonumber(nCfg[b.name .. "min"]) or 0)
              if aLow ~= bLow then
                return aLow
              end
              if aLow and a.p ~= b.p then
                return a.p < b.p
              end
              return a.nectar < b.nectar
            end)

            local plantedAny = false
            for _, entry in ipairs(queue) do
              local nKey = entry.name
              local bestScore = -1
              local bestPName, bestFName = nil, nil
              local function scanNectarFields(ignoreDeg)
                for _, fName in ipairs(Atlas.State.PlanterData[nKey]) do
                  if Atlas.State.FieldTokens and Atlas.State.FieldTokens[fName] and not NON_PLANTABLE_FIELDS[fName]
                    and not isFieldBlockedByBoss(fName)
                    and not isFieldOccupied(activeList, fName)
                    and (ignoreDeg or nCfg[nKey .. "lastfield"] ~= fName)
                    and not (blacklisted and blacklisted[fName]) then
                    for eggKey, pDef in pairs(Atlas.State.PlanterData.planters) do
                      local dName = pDef.DisplayName
                      if allowedMap[dName] and ownedPlanters[eggKey] and not findActivePlanter(activeList, dName) and not isPlantOnCooldown(dName, fName) then
                        local nScore = (type(pDef.NectarTypes) == "table" and pDef.NectarTypes[nKey]) or 0
                        local gScore = (type(pDef.GrowthFields) == "table" and pDef.GrowthFields[fName]) or 0
                        if nScore + gScore > bestScore then
                          bestScore = nScore + gScore
                          bestPName = dName
                          bestFName = fName
                        end
                      end
                    end
                  end
                end
              end
              scanNectarFields(nCfg.ignorefielddeg == true)
              if not bestPName and not nCfg.ignorefielddeg then
                scanNectarFields(true)
              end
              if bestPName and bestFName then
                local planted = plantPlanter(ctx, bestPName, bestFName, nKey)
                if ctx.cancelled then
                  return true
                end
                if planted then
                  plantedAny = true
                  activeList = getActiveIfUnder3()
                  if not activeList then
                    _nextCheckTime = os.clock() + 5
                    return
                  end
                  break
                elseif exceededPlantBudget() then
                  return
                end
              end
            end
            if not plantedAny then
              break
            end
          end
        elseif pCfg.method == "Cycles" then
          local cCfg = pCfg.cycles
          local myNowCount = #collectActiveMinePlanters(activeList)
          if (nextCycle and not hasPendingCycleHarvest) or (not nextCycle and myNowCount < 3) then
            local targetIdx = (nextCycle and not hasPendingCycleHarvest) and nextCycle or cCfg.lastcycle or 1
            local cycObj = cCfg["cycle" .. tostring(targetIdx)]
            local desiredCycleSlots = 0
            local placedCycleSlots = 0
            local cycleStampReset = false
            if type(cycObj) == "table" then
              for slotIdx = 1, 3 do
                local slot = cycObj["planter" .. slotIdx]
                if type(slot) == "table" and slot.planter ~= "None" then
                  desiredCycleSlots = desiredCycleSlots + 1
                  if findActivePlanter(activeList, slot.planter) then
                    placedCycleSlots = placedCycleSlots + 1
                  else
                    local eggKey = displayNameToEggKey(slot.planter)
                    if eggKey and ownedPlanters[eggKey]
                      and type(slot.field) == "string" and Atlas.State.FieldTokens and Atlas.State.FieldTokens[slot.field]
                      and not NON_PLANTABLE_FIELDS[slot.field]
                      and not isFieldBlockedByBoss(slot.field)
                      and not isFieldOccupied(activeList, slot.field) then
                      local planted = plantPlanter(ctx, slot.planter, slot.field)
                      if ctx.cancelled then
                        return true
                      end
                      if planted then
                        placedCycleSlots = placedCycleSlots + 1
                        if nextCycle and not cycleStampReset then
                          cycleStampReset = true
                          cCfg.lastcycle = nextCycle
                          cCfg.started = os.time()
                        elseif not cCfg.started or cCfg.started == 0 then
                          cCfg.started = os.time()
                        end
                        Atlas.Utils.SaveConfig()
                        activeList = getActiveIfUnder3()
                        if not activeList then
                          _nextCheckTime = os.clock() + 5
                          return
                        end
                      elseif exceededPlantBudget() then
                        return
                      end
                    end
                  end
                end
              end
              if desiredCycleSlots > placedCycleSlots then
                _nextCheckTime = os.clock() + 25
                return
              end
            end
          end
        elseif pCfg.method == "Manual" then
          for slotIdx = 1, 3 do
            local slot = pCfg.manual["planter" .. slotIdx]
            if type(slot) == "table" and slot.plant then
              local eggKey = displayNameToEggKey(slot.planter)
              if eggKey and ownedPlanters[eggKey] and not findActivePlanter(activeList, slot.planter) then
                local fieldsRot = {}
                for _, fk in ipairs({ "field1", "field2", "field3", "field4" }) do
                  local fv = slot[fk]
                  if type(fv) == "string" and fv ~= "" and fv ~= "None" then
                    table.insert(fieldsRot, fv)
                  end
                end
                local startRotIdx = 1
                for i, fv in ipairs(fieldsRot) do
                  if fv == slot.lastfield then
                    startRotIdx = (i % #fieldsRot) + 1
                    break
                  end
                end
                local targetField = nil
                for offset = 0, #fieldsRot - 1 do
                  local cand = fieldsRot[((startRotIdx - 1 + offset) % #fieldsRot) + 1]
                  if not NON_PLANTABLE_FIELDS[cand]
                    and not isFieldBlockedByBoss(cand)
                    and Atlas.State.FieldTokens and Atlas.State.FieldTokens[cand]
                    and not isFieldOccupied(activeList, cand)
                    and not isPlantOnCooldown(slot.planter, cand) then
                    targetField = cand
                    break
                  end
                end
                if targetField then
                  local planted = plantPlanter(ctx, slot.planter, targetField)
                  if ctx.cancelled then
                    return true
                  end
                  if not planted and exceededPlantBudget() then
                    return
                  end
                  activeList = getActiveIfUnder3()
                  if not activeList then
                    _nextCheckTime = os.clock() + 5
                    return
                  end
                end
              end
            end
          end
        end
      end
    end

    local soonestEta = nil
    for _, pl in ipairs(collectActiveMinePlanters(activeList)) do
      local eta = Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.timer
        and Atlas.State.PlanterData.timer(pl, nil, true) or nil
      if type(eta) == "number" and eta >= 0 then
        -- Also honor percentage harvest thresholds when shorter than full 100% ETA
        local potName = getPlanterPotName(pl)
        local gPct = tonumber(pl.GrowthPercent) or 0
        if potName and not questProtected[potName] and not CONSUMABLE_DISPLAY[potName] and type(pCfg) == "table" and pCfg.enabled then
          local targetPct = nil
          if pCfg.method == "Nectar" and type(pCfg.nectar) == "table" and pCfg.nectar.harvestatpercentage then
            targetPct = math.clamp((tonumber(pCfg.nectar.harvestat) or 100) / 100, 0.01, 1)
          elseif pCfg.method == "Cycles" and type(pCfg.cycles) == "table" and pCfg.cycles.lastcycle then
            local cyc = pCfg.cycles["cycle" .. tostring(pCfg.cycles.lastcycle)]
            if type(cyc) == "table" and cyc.harvestatpercentage then
              targetPct = math.clamp((tonumber(cyc.harvestat) or 100) / 100, 0.01, 1)
            end
          elseif pCfg.method == "Manual" and type(pCfg.manual) == "table" then
            for sIdx = 1, 3 do
              local sObj = pCfg.manual["planter" .. sIdx]
              if type(sObj) == "table" and sObj.planter == potName and sObj.harvest and sObj.harvestatpercentage then
                targetPct = math.clamp((tonumber(sObj.harvestat) or 100) / 100, 0.01, 1)
                break
              end
            end
          end
          if targetPct and targetPct < 1 then
            local fN = (pl.Pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(pl.Pos) or nil
            local pDef = type(pl.Type) == "string" and Atlas.State.PlanterData.planters[normalizePlanterKey(pl.Type)] or nil
            local gM = (pDef and type(pDef.GrowthFields) == "table" and fN and tonumber(pDef.GrowthFields[fN])) or 1
            if gM <= 0 then gM = 1 end
            local pctEta = math.max(0, targetPct - gPct) * (getPlanterMaxGrowth(Atlas, pl.Type) / gM)
            if pctEta < eta then
              eta = pctEta
            end
          end
        end
        if potName and questProtected[potName] and questPlanters then
          local fN = (pl.Pos and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(pl.Pos) or nil
          for _, q in ipairs(questPlanters) do
            if type(q) == "table" and q.Type == "Planter Nectar" and type(q.NectarType) == "string" then
              local nf = Atlas.State.PlanterData[string.lower(q.NectarType)]
              if type(nf) == "table" and fN and table.find(nf, fN) then
                local remSec = tonumber(q.Remaining)
                if (not remSec or remSec <= 0) and type(q.Progress) == "table" then
                  remSec = math.max(0, (tonumber(q.Progress[3]) or 0) - (tonumber(q.Progress[2]) or 0))
                end
                local maxNSec = getPlanterNectarHours(pl.Type, q.NectarType) * 3600
                if remSec and remSec > 0 and maxNSec > 0 and not CONSUMABLE_DISPLAY[potName] then
                  local needPct = math.clamp(math.max(0.10, (remSec * 1.15) / maxNSec), 0.10, 1)
                  local pDef = type(pl.Type) == "string" and Atlas.State.PlanterData.planters[normalizePlanterKey(pl.Type)] or nil
                  local gM = (pDef and type(pDef.GrowthFields) == "table" and tonumber(pDef.GrowthFields[fN])) or 1
                  if gM <= 0 then gM = 1 end
                  local earlyEta = math.max(0, needPct - gPct) * (getPlanterMaxGrowth(Atlas, pl.Type) / gM)
                  if earlyEta < eta then
                    eta = earlyEta
                  end
                end
              end
            end
          end
        end
        if not soonestEta or eta < soonestEta then
          soonestEta = eta
        end
      end
    end
    local sleepSec = soonestEta and math.clamp(soonestEta + 1, 5, 300) or 300
    _nextCheckTime = os.clock() + sleepSec
    return
  end

  Atlas.Features.WakePlanters = function()
    _nextCheckTime = 0
  end
  if Atlas.State and Atlas.State.PlanterData then
    Atlas.State.PlanterData.getNextCheckTime = function()
      return _nextCheckTime
    end
  end

  Atlas.State.Timers.planters = function()
    _nextCheckTime = nil
    local pCfg = Atlas.Config and Atlas.Config.planters
    local aq = Atlas.Config and Atlas.Config.autoquest
    local rCfg = pCfg and pCfg.rewards
    local enablePlanters = (pCfg and pCfg.enabled) or (rCfg and rCfg.enabled) or (aq and aq.enabled and aq.planters) or false
    if Atlas.TaskManager and type(Atlas.TaskManager.Cancel) == "function" then
      Atlas.TaskManager:Cancel("planters", enablePlanters, Atlas.TaskManager.task1, "cancelled", true)
      local enableFarmField = false
      if pCfg and pCfg.enabled then
        if pCfg.method == "Nectar" then
          enableFarmField = pCfg.nectar and pCfg.nectar.farmfield or false
        elseif pCfg.method == "Manual" then
          enableFarmField = pCfg.manual and pCfg.manual.farmfield or false
        end
      end
      Atlas.TaskManager:Cancel("planterfield", enableFarmField, Atlas.TaskManager.task1, "cancelled", true)
    end
    return
  end

  -- === Task: planters ===
  local task_Planters = function(p1)
    local curPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
    local curF = curPos and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(curPos)
    local inAntNow = curPos and Atlas.Movement and Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(curPos)
    if inAntNow or NON_PLANTABLE_FIELDS[curF] or (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge") then
      return
    end
    if p1.nointerrupt then
      if not (Atlas.Config.toys and Atlas.Config.toys.intwhitelist and Atlas.Config.toys.intwhitelist.Planters) then
        return
      end
    end
    if _nextCheckTime and os.clock() < _nextCheckTime then
      return
    end
    if Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
      return
    end
    _nextCheckTime = nil
    local activePlanters = Atlas.Features.GetActivePlanters()
    if Atlas.State then
      local hasUpv = (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and Atlas.Runtime.hasGetUpvalue()) == true
      local pCnt = 0
      if type(activePlanters) == "table" then
        for _ in pairs(activePlanters) do pCnt = pCnt + 1 end
      end
      Atlas.State.PlantersDiag = {
        activeCount = pCnt,
        hasUpv = hasUpv,
        tableOk = type(activePlanters) == "table",
        lastCheckAt = math.floor(os.clock()),
      }
    end
    if type(activePlanters) ~= "table" then
      if Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and not Atlas.Runtime.hasGetUpvalue() then
        if not _noUpvalNotified then
          _noUpvalNotified = true
          safeNotify("Auto Planters", "Planter tracking requires debug.getupvalue (not available on this executor)")
        end
        _nextCheckTime = os.clock() + 300
      end
      return
    end
    if runPlanterScheduler(p1, activePlanters) then
      return true
    end
    return
  end
  Atlas.TaskManager:Add("planters", task_Planters, nil, "planters", { "passive" })
  return
end

return M
