-- ============================================================================
-- Atlas BSS :: features/misc.lua
-- Auto progression / shop buyer, hidden stickers & auto badges
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.registerProgression(Atlas)
  local task_Progression, task_Hiddenstickers
  local nextWake = nil
  local sessionState = {
    presentDone = {},
    codesTried = {},
    warnedOnce = {},
    autoJellyDisabled = false,
    blenderClaimCooldown = 0,
  }

  Atlas.Data.ShopItems = {}

  -- Live-verified BSS descriptors & hooks for Auto Progression:
  -- - HiveSlotPackage: verified from workspace.Shops.Mountaintop.Items["Hive Slot"]
  -- - BlenderStartFn / BlenderClaimFn: verified from ReplicatedStorage.Gui.BlenderGui
  --   (BlenderCommand:InvokeServer("PlaceOrder", { Recipe = ..., Count = ... }) / "SpeedUpOrder"
  --    + Workspace.Toys.Blender at Badge Bearer's Guild)
  Atlas.Data.ShopItems.ProgressionConfig = {
    HiveSlotPackage = {
      Category = "HiveSlot",
      Type = "Hive Slot",
      Amount = 1,
      Shop = "Mountaintop",
    },
    BlenderStartFn = nil,
    BlenderClaimFn = nil,
    MaxJellyPerTick = 1,
    RoyalJellyBuyBatch = 10,
  }

  local defaultBlueGroup = {
    required_bees = 15,
    blocking = false,
    group = {
      { config = "farming.field1", data = "Pine Tree Forest", required_bees = 15, blocking = true },
      {
        event_bee = { "Tabby", "Cobalt", "Festive" },
        required_bees = 0,
        blocking = true,
      },
      { discover_bees = 40, required_bees = 0, blocking = true },
      {
        target_hive = {
          "Tadpole",
          "Tadpole",
          "Tadpole",
          "Tadpole",
          "Buoyant",
          "Buoyant",
          "Buoyant",
          "Buoyant",
        },
        required_bees = 0,
        blocking = true,
      },
    },
  }

  local defaultPurchases = {
    craft = true,
    blender_tickets = false,
    required_bees = 0,
    blocking = false,
    purchase = {
      "Backpack",
      "Magnet",
      "Canister",
      "Vacuum",
      "Belt Pocket",
      "Basic Boots",
      "Compressor",
      "Super-Scooper",
      "Helmet",
      "Port-O-Hive",
      "Electro-Magnet",
      "Honey Dipper",
      "Propeller Hat",
      "Looker Guard",
      "Brave Guard",
      "Hiking Boots",
      "Belt Bag",
      "Bubble Wand",
      "Basic Sprinkler",
      "PlasticPlanter",
      "Beekeeper's Mask",
      "Beekeeper's Boots",
      "Mondo Belt Bag",
      "Blue Port-O-Hive",
      "Silver Soakers",
      "Elite Blue Guard",
      "Elite Red Guard",
      "CandyPlanter",
      "Glider",
      "Porcelain Dipper",
      "Porcelain Port-O-Hive",
      "Blue ClayPlanter",
      "Red ClayPlanter",
      "Bubble Mask",
      "Cobalt Guard",
      "Golden Gushers",
      "TackyPlanter",
      "Diamond Mask",
      "Crimson Guard",
      "Diamond Drenchers",
      "Coconut Canister",
      "PesticidePlanter",
      "Coconut Clogs",
      "The Supreme Saturator",
      "Tide Popper",
      "HydroponicPlanter",
      "PetalPlanter",
      "Heat-TreatedPlanter",
      "Gummy Boots",
      "Coconut Belt",
      "PlentyPlanter",
    },
  }

  Atlas.Data.ShopItems.default = {
    {
      eggs_whitelist = { "Silver", "GiftedSilver" },
      required_bees = 0,
      blocking = false,
    },
    {
      code = {
        "38217",
        "BeesBuzz123",
        "BopMaster",
        "Connoisseur",
        "Crawlers",
        "Nectar",
        "Roof",
        "Wax",
      },
      group = false,
      required_bees = 0,
      blocking = false,
    },
    { code = "777", group = true, required_bees = 0, blocking = false },
    { code = "ClubBean", group = true, required_bees = 15, blocking = false },
    {
      present = {
        "Black Bear",
        "Robo Bear",
        "Bucko Bee",
        "Science Bear",
        "Spirit Bear",
      },
      required_bees = 0,
      blocking = false,
    },
    { config = "farming.field1", data = "Dandelion Field", required_bees = 0, blocking = false },
    { config = "farming.field1", data = "Bamboo Field", required_bees = 5, blocking = false },
    { config = "farming.field1", data = "Pineapple Patch", required_bees = 10, blocking = false },
    defaultBlueGroup,
    { bee_target = 50, required_bees = 0, blocking = false },
    defaultPurchases,
    {
      craft = true,
      blender_tickets = false,
      purchase = "Petal Belt",
      required_bees = 35,
      blocking = true,
    },
    {
      craft = true,
      blender_tickets = false,
      purchase = "Petal Wand",
      required_bees = 35,
      blocking = false,
    },
  }

  Atlas.Data.ShopItems.event = {
    Cobalt = true,
    Crimson = true,
    Festive = true,
    Gummy = true,
    Photon = true,
    Puppy = true,
    Tabby = true,
    Vicious = true,
  }

  Atlas.Data.ShopItems.items = {
    Container = {
      "Pouch",
      "Jar",
      "Backpack",
      "Canister",
      "Mega-Jug",
      "Compressor",
      "Elite Barrel",
      "Port-O-Hive",
      "Blue Port-O-Hive",
      "Red Port-O-Hive",
      "Porcelain Port-O-Hive",
      "Coconut Canister",
    },
    Hat = {
      "Helmet",
      "Propeller Hat",
      "Beekeeper's Mask",
      "Honey Mask",
      "Fire Mask",
      "Bubble Mask",
      "Gummy Mask",
      "Demon Mask",
      "Diamond Mask",
    },
    ["Left Shoulder"] = {
      "Bomber Guard",
      "Looker Guard",
      "Red Guard",
      "Elite Red Guard",
      "Riley Guard",
      "Crimson Guard",
    },
    ["Right Shoulder"] = {
      "Brave Guard",
      "Hasty Guard",
      "Blue Guard",
      "Elite Blue Guard",
      "Bucko Guard",
      "Cobalt Guard",
    },
    Boots = {
      "Basic Boots",
      "Hiking Boots",
      "Beekeeper's Boots",
      "Coconut Clogs",
      "Gummy Boots",
    },
    Belt = {
      "Belt Pocket",
      "Belt Bag",
      "Mondo Belt Bag",
      "Honeycomb Belt",
      "Petal Belt",
      "Coconut Belt",
    },
    tools = {
      "Scooper",
      "Rake",
      "Clippers",
      "Magnet",
      "Vacuum",
      "Super-Scooper",
      "Pulsar",
      "Electro-Magnet",
      "Scissors",
      "Honey Dipper",
      "Bubble Wand",
      "Scythe",
      "Golden Rake",
      "Spark Staff",
      "Porcelain Dipper",
      "Petal Wand",
      "Tide Popper",
      "Dark Scythe",
      "Gummyballer",
    },
    sprinklers = {
      "Basic Sprinkler",
      "Silver Soakers",
      "Golden Gushers",
      "Diamond Drenchers",
      "The Supreme Saturator",
    },
    gliders = { "Parachute", "Glider" },
    planters = {
      "PlasticPlanter",
      "CandyPlanter",
      "TackyPlanter",
      "PesticidePlanter",
      "Blue ClayPlanter",
      "Red ClayPlanter",
      "Heat-TreatedPlanter",
      "HydroponicPlanter",
      "PetalPlanter",
      "PlentyPlanter",
    },
  }

  Atlas.Data.ShopItems.menuwhitelist = {
    farming = {
      field1 = true,
      field2 = true,
      field3 = true,
      fieldinterval = true,
      autofarm = true,
      sprinklers = true,
      autodig = true,
    },
  }

  local RARITY_RANK = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
    Event = 6,
  }

  local AUTO_JELLY_SETTINGS = {
    "RollToLegendary",
    "RollToMythic",
    "RollToMutation",
    "RollToGifted",
  }

  local function warnOnce(key, ...)
    if sessionState.warnedOnce[key] then
      return
    end
    sessionState.warnedOnce[key] = true
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
      Atlas.UI.Console.warn(...)
    elseif Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
      Atlas.UI.Console.log(...)
    end
  end

  local function toList(value)
    if type(value) == "table" then
      return value
    elseif value ~= nil then
      return { value }
    end
    return {}
  end

  local function normalizeBeeName(name)
    if name == "Buyoant" then
      return "Buoyant"
    end
    return name
  end

  local function countHiveBees(honeycomb)
    if type(honeycomb) ~= "table" then
      return 0
    end
    local count = 0
    for _, col in pairs(honeycomb) do
      if type(col) == "table" then
        for _, cell in pairs(col) do
          if type(cell) == "table" and cell.Type then
            count = count + 1
          end
        end
      end
    end
    return count
  end

  local function getBeeCount(stats)
    if type(Atlas.Player.BeeCount) == "number" then
      return Atlas.Player.BeeCount
    end
    if stats and type(stats.Honeycomb) == "table" then
      return countHiveBees(stats.Honeycomb)
    end
    return 0
  end

  local function getHoney()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local coreStats = lp and lp:FindFirstChild("CoreStats")
    local honeyVal = coreStats and coreStats:FindFirstChild("Honey")
    if honeyVal and type(honeyVal.Value) == "number" then
      return honeyVal.Value
    end
    local okH, fallbackVal = pcall(function()
      return lp and lp.CoreStats and lp.CoreStats.Honey and lp.CoreStats.Honey.Value
    end)
    if okH and type(fallbackVal) == "number" then
      return fallbackVal
    end
    return 0
  end

  local function isCellGifted(cell)
    if type(cell) ~= "table" or type(cell.Traits) ~= "table" then
      return false
    end
    for _, trait in ipairs(cell.Traits) do
      if trait == "Gifted" then
        return true
      end
    end
    return false
  end

  local function getBeeRarity(beeType)
    if Atlas.Data.ShopItems.event[beeType] then
      return "Event"
    end
    local def = Atlas.Modules and Atlas.Modules.BeeTypes and Atlas.Modules.BeeTypes[beeType]
    if type(def) == "table" and def.Rarity then
      return def.Rarity
    end
    return nil
  end

  local function hasBeeInHive(honeycomb, beeType)
    if type(honeycomb) ~= "table" then
      return false
    end
    for _, col in pairs(honeycomb) do
      if type(col) == "table" then
        for _, cell in pairs(col) do
          if type(cell) == "table" and cell.Type == beeType then
            return true
          end
        end
      end
    end
    return false
  end

  local function countDiscoveredBees(discovered)
    if type(discovered) ~= "table" then
      return 0
    end
    local seen = {}
    local count = 0
    for k, v in pairs(discovered) do
      local beeKey = nil
      if type(k) == "string" and v then
        beeKey = k
      elseif type(k) == "number" and type(v) == "string" then
        beeKey = v
      end
      if beeKey and not seen[beeKey] then
        seen[beeKey] = true
        count = count + 1
      end
    end
    return count
  end

  local function isHiveCellLocked(x, y)
    local hive = Atlas.Player and Atlas.Player.Hive
    if not hive then
      return false
    end
    local okCells, cellsFolder = pcall(function()
      return hive:FindFirstChild("Cells")
    end)
    if not (okCells and cellsFolder) then
      return false
    end
    local okModel, cellModel = pcall(function()
      return cellsFolder:FindFirstChild("C" .. tostring(x) .. "," .. tostring(y))
    end)
    if not (okModel and cellModel) then
      return false
    end
    local okLock, lockVal = pcall(function()
      return cellModel:FindFirstChild("CellLocked")
    end)
    return okLock and lockVal ~= nil and lockVal.Value == true
  end

  local function getUnlockedHiveSlots(stats)
    local unlocked = 25
    local seenLockFlag = 0
    local hive = Atlas.Player and Atlas.Player.Hive
    if hive then
      local okCells, cellsFolder = pcall(function()
        return hive:FindFirstChild("Cells")
      end)
      if okCells and cellsFolder then
        local okChildren, children = pcall(function()
          return cellsFolder:GetChildren()
        end)
        if okChildren and type(children) == "table" and #children > 0 then
          local unlockedFromCells = 0
          for _, cellObj in ipairs(children) do
            if cellObj then
              local okL, lockVal = pcall(function()
                return cellObj:FindFirstChild("CellLocked")
              end)
              if okL and lockVal ~= nil then
                seenLockFlag = seenLockFlag + 1
                if lockVal.Value == false then
                  unlockedFromCells = unlockedFromCells + 1
                end
              end
            end
          end
          if seenLockFlag > 0 then
            unlocked = math.max(unlocked, math.min(unlockedFromCells, 50))
          elseif #children >= 25 and #children < 50 then
            unlocked = math.max(unlocked, math.min(#children, 50))
          end
        end
      end
    end
    if seenLockFlag == 0 then
      local statUnlocked = stats and tonumber(stats.UnlockedCells)
      if statUnlocked and statUnlocked >= 25 and statUnlocked <= 50 then
        unlocked = math.max(unlocked, math.floor(statUnlocked))
      end
    end
    local purchasedSlots = stats and stats.Totals and stats.Totals.Purchases and tonumber(stats.Totals.Purchases.HiveSlot)
    if purchasedSlots and purchasedSlots > 0 then
      unlocked = math.max(unlocked, math.min(25 + math.floor(purchasedSlots), 50))
    end
    if stats and type(stats.Honeycomb) == "table" then
      local occupiedCount = 0
      for xKey, col in pairs(stats.Honeycomb) do
        local xNum = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
        if type(col) == "table" then
          for yKey, cell in pairs(col) do
            if type(cell) == "table" and cell.Type then
              occupiedCount = occupiedCount + 1
              local yNum = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
              if xNum and yNum then
                local slotIdx = (yNum - 1) * 5 + xNum
                if slotIdx > unlocked then
                  unlocked = math.min(slotIdx, 50)
                end
              end
            end
          end
        end
      end
      if occupiedCount > unlocked then
        unlocked = math.min(occupiedCount, 50)
      end
    end
    return math.clamp(unlocked, 25, 50)
  end

  local function findEmptyHiveCell(honeycomb, unlockedSlots)
    local maxRows = math.clamp(math.ceil(unlockedSlots / 5), 1, 10)
    local slotIdx = 0
    for y = 1, maxRows do
      for x = 1, 5 do
        slotIdx = slotIdx + 1
        if slotIdx > unlockedSlots then
          return nil, nil
        end
        local col = type(honeycomb) == "table" and honeycomb["x" .. x]
        local cell = type(col) == "table" and col["y" .. y]
        if not (type(cell) == "table" and cell.Type) and not isHiveCellLocked(x, y) then
          return x, y
        end
      end
    end
    return nil, nil
  end

  local function getEggDisplayName(eggType, fallbackCategory)
    local defs = Atlas.Modules and Atlas.Modules.EggTypes
    local def = defs and eggType and defs[eggType]
    if type(def) == "table" and type(def.DisplayName) == "string" and #def.DisplayName > 0 then
      return def.DisplayName
    end
    if eggType ~= nil then
      return tostring(eggType)
    end
    return tostring(fallbackCategory or "Unknown")
  end

  local function setProgressLabels(uiState, nextText, reqText)
    if uiState.nextText == "Next item: ?" then
      uiState.nextText = nextText
      uiState.reqText = reqText
    end
  end

  local function syncProgressUI(uiState)
    local toysUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys
    if not toysUI then
      return
    end
    local changed = false
    if toysUI.nextitem and toysUI.nextitem.Text ~= uiState.nextText then
      toysUI.nextitem.Text = uiState.nextText
      changed = true
    end
    if toysUI.itemcosts and toysUI.itemcosts.Text ~= uiState.reqText then
      toysUI.itemcosts.Text = uiState.reqText
      changed = true
    end
    if uiState.hiveSlotText and toysUI.hiveslot and toysUI.hiveslot.Text ~= uiState.hiveSlotText then
      toysUI.hiveslot.Text = uiState.hiveSlotText
      changed = true
    end
    if changed and toysUI.progfolder and Atlas.UI.Controls and Atlas.UI.Controls.RefreshFolder then
      Atlas.UI.Controls.RefreshFolder(toysUI.progfolder)
    end
  end

  Atlas.State.Timers.progression = function()
    nextWake = nil
    table.clear(sessionState.presentDone)
    table.clear(sessionState.codesTried)
    table.clear(sessionState.warnedOnce)
    sessionState.autoJellyDisabled = false
    sessionState.blenderClaimCooldown = 0
    if Atlas.State then
      Atlas.State._suppressBlenderGui = nil
    end
    local hasLegacyToggle = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.prog ~= nil
    local active = (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true)
      or (hasLegacyToggle and Atlas.Config.toys and Atlas.Config.toys.prog == true)
    if not active and not hasLegacyToggle and type(Atlas.Config.toys) == "table" then
      Atlas.Config.toys.prog = false
    end
    Atlas.TaskManager:Cancel("progression", active or nil, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  local function refreshGates(stats)
    if not (Atlas.State and Atlas.State.Gates) then
      return
    end
    Atlas.State.Gates.gates = Atlas.State.Gates.gates or {}
    local toys = workspace and workspace:FindFirstChild("Toys")
    if not (toys and Atlas.Modules and Atlas.Modules.StatReqs) then
      return
    end
    local gateNames = { "Red HQ", "Blue HQ", "Dapper Shop", "Badge Guild", "Ace Room" }
    for _, gName in ipairs(gateNames) do
      local toy = toys:FindFirstChild(gName)
      local reqMod = toy and toy:FindFirstChild("HideRequirements")
      if reqMod then
        local okReq, reqTbl = pcall(require, reqMod)
        if okReq and reqTbl ~= nil then
          local okCheck, passed = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, reqTbl)
          if okCheck and type(passed) == "boolean" then
            Atlas.State.Gates.gates[string.gsub(gName, " ", "")] = passed and true or nil
          end
        end
      end
    end
  end

  local function canAccessShop(shopName, stats)
    local beeCount = getBeeCount(stats)
    local gates = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}

    if shopName == "BasicShop" or shopName == "EventShop" or shopName == "BasicEggShop" or shopName == "TreatShop" then
      return true
    elseif shopName == "RoyalJellyShop" then
      return beeCount >= 15
    elseif shopName == "ProShop" then
      return beeCount >= 10
    elseif shopName == "DiamondMaskShop" then
      return beeCount >= 15
    elseif shopName == "Mountaintop" then
      return beeCount >= 25
    elseif shopName == "Petal Shop" then
      return beeCount >= 35
    elseif shopName == "BlueHQ" then
      return gates.BlueHQ == true
    elseif shopName == "RedHQ" then
      return beeCount >= 15 and gates.RedHQ == true
    elseif shopName == "GummyBearShop" then
      local gooBadge = (stats and type(stats.Badges) == "table" and tonumber(stats.Badges.Goo)) or 0
      if Atlas.Modules and Atlas.Modules.Badges and type(Atlas.Modules.Badges.GetSetData) == "function" then
        local okGoo, gooData = pcall(Atlas.ClientStatCache, Atlas.Modules.Badges.GetSetData, "Goo", stats)
        if okGoo and type(gooData) == "table" and tonumber(gooData.LastTier) then
          gooBadge = math.max(gooBadge, tonumber(gooData.LastTier))
        end
      end
      return beeCount >= 20 and gooBadge >= 2
    elseif shopName == "LavaShop" then
      return beeCount >= 15 and gates.RedHQ == true and Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement == "Tween"
    elseif shopName == "CoconutShop" then
      local crabReady = Atlas.Features
        and type(Atlas.Features.IsMonsterReady) == "function"
        and Atlas.Features.IsMonsterReady("CoconutCrab")
      return beeCount >= 35 and not crabReady
    elseif shopName == "DapperPlanterShop" then
      return beeCount >= 10 and gates.DapperShop == true
    elseif shopName == "BadgeBearersGuild" then
      return beeCount >= 15 and gates.BadgeGuild == true
    elseif shopName == "MasterRoomShop" then
      return beeCount >= 15 and gates.AceRoom == true
    end
    return false
  end

  local function canAccessNpc(npcName, stats)
    local beeCount = getBeeCount(stats)
    local gates = (Atlas.State.Gates and Atlas.State.Gates.gates) or {}

    if npcName == "Black Bear" or npcName == "Brown Bear" or npcName == "Mother Bear" then
      return true
    elseif npcName == "Panda Bear" then
      return beeCount >= 5
    elseif npcName == "Science Bear" then
      return beeCount >= 10
    elseif npcName == "Bucko Bee" then
      return gates.BlueHQ == true
    elseif npcName == "Dapper Bear" then
      return beeCount >= 10 and gates.DapperShop == true
    elseif npcName == "Polar Bear" or npcName == "Honey Bee" then
      return beeCount >= 15
    elseif npcName == "Riley Bee" then
      return beeCount >= 15 and gates.RedHQ == true
    elseif npcName == "Gummy Bear" then
      return canAccessShop("GummyBearShop", stats)
    elseif npcName == "Robo Bear" then
      return beeCount >= 25
    elseif npcName == "Onett" then
      return beeCount >= 30
    elseif npcName == "Spirit Bear" then
      return beeCount >= 35
    end
    return true
  end

  local function travelToShop(ctx, shopName)
    local shops = Atlas.Data and Atlas.Data.Shops
    if shopName == "GummyBearShop" then
      local special = Atlas.Movement and Atlas.Movement.SpecialActions and Atlas.Movement.SpecialActions["Glue Dispenser"]
      if type(special) ~= "function" or not (shops and shops.GummyBearShop) then
        return false
      end
      return special(ctx, shops.GummyBearShop)
    end
    local dest = shops and shops[shopName]
    if not dest then
      Atlas.UI.Console.error("Auto Progression: unknown shop coordinates for", shopName)
      return false
    end
    return Atlas.Movement.WalkTo(ctx, dest, shopName, nil, nil)
  end

  local function ensureShopItemIndex()
    if type(Atlas.Data.ShopItems.shopitems) == "table" and next(Atlas.Data.ShopItems.shopitems) ~= nil then
      return
    end
    Atlas.Data.ShopItems.shopitems = {}
    local shopsFolder = workspace and (workspace:FindFirstChild("Shops") or workspace.Shops)
    if not shopsFolder then
      return
    end
    local okShops, shopChildren = pcall(function()
      return shopsFolder:GetChildren()
    end)
    if not okShops or type(shopChildren) ~= "table" then
      return
    end
    local function indexShopEntry(key, shopName)
      if type(key) ~= "string" or #key == 0 then
        return
      end
      Atlas.Data.ShopItems.shopitems[key] = shopName
      local compactPlanter = string.gsub(key, " Planter$", "Planter")
      if compactPlanter ~= key then
        Atlas.Data.ShopItems.shopitems[compactPlanter] = shopName
      end
      if key == "The Planter Of Plenty" then
        Atlas.Data.ShopItems.shopitems["PlentyPlanter"] = shopName
      end
    end
    for _, shop in ipairs(shopChildren) do
      local itemsFolder = shop:FindFirstChild("Items")
      if itemsFolder then
        local okItems, itemChildren = pcall(function()
          return itemsFolder:GetChildren()
        end)
        if okItems and type(itemChildren) == "table" then
          for _, itemObj in ipairs(itemChildren) do
            -- Live BSS shops (e.g. LavaShop -> Part[ItemType="Demon Mask"], Petal Shop -> Petal Planter[ItemType="PetalPlanter"])
            -- store canonical package names in an ItemType StringValue child.
            local okType, itemTypeVal = pcall(function()
              local child = itemObj:FindFirstChild("ItemType")
              return child and child.Value
            end)
            if okType and type(itemTypeVal) == "string" and #itemTypeVal > 0 then
              indexShopEntry(itemTypeVal, shop.Name)
            end
            local rawName = itemObj.Name
            if rawName ~= "Part" or not (okType and type(itemTypeVal) == "string" and #itemTypeVal > 0) then
              indexShopEntry(rawName, shop.Name)
            end
          end
        end
      end
    end
  end

  local function findItemSpec(itemName)
    for category, list in pairs(Atlas.Data.ShopItems.items) do
      for idx, entry in ipairs(list) do
        if entry == itemName then
          local pkgCategory
          if category == "tools" then
            pkgCategory = "Collector"
          elseif category == "sprinklers" then
            pkgCategory = "Sprinkler"
          elseif category == "gliders" then
            pkgCategory = "Parachute"
          elseif category == "planters" then
            pkgCategory = "Eggs"
          else
            pkgCategory = "Accessory"
          end
          return category, idx, list, pkgCategory
        end
      end
    end
    return nil, nil, nil, nil
  end

  local function isPlanterOwned(stats, planterName)
    local totals = stats and stats.Totals
    if totals and totals.Purchases and totals.Purchases.Eggs and totals.Purchases.Eggs[planterName] then
      return true
    end
    if totals and totals.EggsReceived and totals.EggsReceived[planterName] then
      return true
    end
    if stats and stats.Eggs and type(stats.Eggs[planterName]) == "number" and stats.Eggs[planterName] > 0 then
      return true
    end
    return false
  end

  local function getBestOwnedIndex(stats, category, pkgCategory, catList, bestOwned)
    if bestOwned[category] ~= nil then
      return bestOwned[category]
    end
    local statKey = (pkgCategory == "Accessory") and "Accessories" or (pkgCategory .. "s")
    local ownedList = stats and stats[statKey]
    local best = nil
    if type(ownedList) == "table" then
      for _, ownedName in ipairs(ownedList) do
        local idx = table.find(catList, ownedName)
        if idx and (not best or idx > best) then
          best = idx
        end
      end
    end
    bestOwned[category] = best or 0
    return bestOwned[category]
  end

  local function setAutoJellySettings(stats, desired)
    if type(stats) ~= "table" then
      return
    end
    desired = type(desired) == "table" and desired or {}
    if not stats.Settings then
      stats.Settings = {}
    end
    local allFalse = (next(desired) == nil)
    if allFalse and sessionState.autoJellyDisabled then
      local synced = true
      for _, settingName in ipairs(AUTO_JELLY_SETTINGS) do
        if stats.Settings[settingName] ~= false then
          synced = false
          break
        end
      end
      if synced then
        return
      end
    end
    local settingsEv = Atlas.Events and Atlas.Events.PlayerSettingsEvent
    for _, settingName in ipairs(AUTO_JELLY_SETTINGS) do
      local targetBool = desired[settingName] == true
      if stats.Settings[settingName] ~= targetBool then
        if settingsEv and settingsEv.FireServer then
          pcall(settingsEv.FireServer, settingsEv, settingName, targetBool)
        end
        stats.Settings[settingName] = targetBool
      end
    end
    sessionState.autoJellyDisabled = allFalse
  end

  local function disableAutoJellySettings(stats)
    setAutoJellySettings(stats, {})
  end

  local _lastHiveEggAt = 0

  local function applyHiveEgg(ctx, stats, x, y, eggType, label, opts)
    if isHiveCellLocked(x, y) then
      Atlas.UI.Console.warn("Auto Progression: Skipped locked hive cell x" .. tostring(x) .. " y" .. tostring(y))
      return false, "cell_locked"
    end
    local spawnPosVal = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
    local hivePos = spawnPosVal and spawnPosVal.Value and spawnPosVal.Value.Position
    if not hivePos then
      Atlas.UI.Console.error("Auto Progression: Hive SpawnPos unavailable")
      return false, "no_hive"
    end
    local isBatch = type(opts) == "table" and opts.batch == true
    local skipWalkIfNear = type(opts) == "table" and opts.skipWalkIfNear == true
    Atlas.UI.Console.status(nil, "Auto Progression: Using", label or eggType, "on cell x" .. x .. " y" .. y)
    local hrp = Atlas.Player and Atlas.Player.HRP
    local alreadyAtHive = skipWalkIfNear and hrp and hrp.Position and ((hrp.Position - hivePos).Magnitude <= 14)
    if not alreadyAtHive then
      if not Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
        return false, (ctx and ctx.cancelled) and "cancelled" or "walk_failed"
      end
      if Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
      task.wait(0.15)
    end
    -- Respect BSS server-side ConstructHiveCellFromEgg cooldown (~0.3-0.35s) across consecutive/batch rolls
    local sinceLast = os.clock() - _lastHiveEggAt
    if sinceLast >= 0 and sinceLast < 0.35 then
      task.wait(0.35 - sinceLast)
      if ctx and ctx.cancelled then
        return false, "cancelled"
      end
    end
    local constructEv = Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg
    if not (constructEv and constructEv.InvokeServer) then
      Atlas.UI.Console.error("Auto Progression: ConstructHiveCellFromEgg remote unavailable")
      return false, "no_remote"
    end
    local okCall, remCount, ok, newHoneycomb, newDiscovered, newEggUses =
      pcall(constructEv.InvokeServer, constructEv, x, y, eggType, 1, false)
    -- If server returned 0 remaining without success (e.g. Auto-Jelly exhausted stock), sync cleanly without fake Error
    if okCall and not ok and type(remCount) == "number" and remCount <= 0 then
      if stats.Eggs then
        stats.Eggs[eggType] = 0
      end
      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      return false, "out_of_egg"
    end
    -- Single automatic retry after 0.45s for transient BSS server debounce on rapid consecutive/batch rolls
    local isRapidRoll = skipWalkIfNear or (_lastHiveEggAt > 0 and (os.clock() - _lastHiveEggAt) < 2.0)
    if isRapidRoll and (not okCall or not ok) and not (ctx and ctx.cancelled) and not isHiveCellLocked(x, y) then
      task.wait(0.45)
      if ctx and ctx.cancelled then
        return false, "cancelled"
      end
      okCall, remCount, ok, newHoneycomb, newDiscovered, newEggUses =
        pcall(constructEv.InvokeServer, constructEv, x, y, eggType, 1, false)
      if okCall and not ok and type(remCount) == "number" and remCount <= 0 then
        if stats.Eggs then
          stats.Eggs[eggType] = 0
        end
        pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        return false, "out_of_egg"
      end
    end
    if okCall and ok then
      _lastHiveEggAt = os.clock()
      if stats.Eggs and remCount ~= nil then
        stats.Eggs[eggType] = remCount
      end
      if type(newHoneycomb) == "table" then
        stats.Honeycomb = newHoneycomb
      end
      if newDiscovered then
        stats.DiscoveredBees = newDiscovered
      end
      if stats.Totals and newEggUses then
        stats.Totals.EggUses = newEggUses
      end
      if not isBatch then
        pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      end
      if Atlas.Modules and Atlas.Modules.GateManager then
        pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
      end
      if Atlas.Features and type(Atlas.Features.SyncBeeCountAndFields) == "function" then
        pcall(Atlas.Features.SyncBeeCountAndFields, stats)
      else
        if Atlas.Modules and Atlas.Modules.StatTools and Atlas.Modules.StatTools.CountBees then
          local okCnt, updatedCount = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.CountBees, stats)
          if okCnt and type(updatedCount) == "number" then
            Atlas.Player.BeeCount = updatedCount
          end
        end
        if Atlas.Features and type(Atlas.Features.RefreshFieldData) == "function" then
          pcall(Atlas.Features.RefreshFieldData)
        end
      end
      refreshGates(stats)
      if isBatch then
        task.wait(0.35)
      else
        task.wait(0.35)
        if eggType ~= "Treat" and Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
          pcall(Atlas.Features.DismissBeePopUp, 0.35)
        end
      end
      return true
    end
    pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
    Atlas.UI.Console.error("Auto Progression: Failed to use", eggType, "on cell x" .. x .. " y" .. y .. " (rem=" .. tostring(remCount) .. ", ok=" .. tostring(ok) .. ")")
    return false, "invoke_failed"
  end

  local function invokeItemPackage(action, pkg)
    local ev = Atlas.Events and Atlas.Events.ItemPackageEvent
    if not (ev and ev.InvokeServer) then
      return false
    end
    local ok, res = pcall(ev.InvokeServer, ev, action, pkg)
    return ok and res
  end

  local function ensureRoyalJelly(ctx, stats)
    local ownedRJ = (stats.Eggs and stats.Eggs.RoyalJelly) or 0
    if ownedRJ > 0 then
      return true
    end
    local honey = getHoney()
    if honey < 1000000 then
      return false
    end
    local shopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.RoyalJellyShop
    if not shopPos then
      return false
    end
    local cfg = Atlas.Data.ShopItems.ProgressionConfig
    local desired = cfg.RoyalJellyBuyBatch or 10
    local maxAffordable = math.floor(honey / 1000000)
    local buyAmount = math.clamp(math.min(desired, maxAffordable), 1, 100)
    if buyAmount >= 100 then
      buyAmount = 100
    elseif buyAmount >= 10 then
      buyAmount = 10
    else
      buyAmount = 1
    end
    local pkg = { Category = "Eggs", Type = "RoyalJelly", Amount = buyAmount }
    Atlas.UI.Console.status(nil, "Auto Progression: Buying", buyAmount .. "x Royal Jelly")
    if not Atlas.Movement.WalkTo(ctx, shopPos, "Royal Jelly Shop") then
      return "cancelled"
    end
    task.wait(0.25)
    if invokeItemPackage("Purchase", pkg) then
      task.wait(0.25)
      local okFresh, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      if okFresh and type(fresh) == "table" and fresh.Eggs then
        stats.Eggs = fresh.Eggs
      end
      return ((stats.Eggs and stats.Eggs.RoyalJelly) or 0) > 0
    end
    Atlas.UI.Console.error("Auto Progression: Failed to buy Royal Jelly")
    return false
  end

  local function pickSlotForDiscover(stats)
    local honeycomb = stats and stats.Honeycomb
    if type(honeycomb) ~= "table" then
      return nil, nil
    end
    local typeCounts = {}
    local cells = {}
    for xKey, col in pairs(honeycomb) do
      local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
      if x and type(col) == "table" then
        for yKey, cell in pairs(col) do
          local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
          if y and type(cell) == "table" and type(cell.Type) == "string" then
            typeCounts[cell.Type] = (typeCounts[cell.Type] or 0) + 1
            table.insert(cells, { x = x, y = y, cell = cell })
          end
        end
      end
    end

    local bestSlot = nil
    local bestScore = math.huge
    for _, entry in ipairs(cells) do
      local beeType = entry.cell.Type
      local rarity = getBeeRarity(beeType)
      if rarity and rarity ~= "Event" and rarity ~= "Mythic" then
        local gifted = isCellGifted(entry.cell)
        local dup = (typeCounts[beeType] or 0) > 1
        local rank = RARITY_RANK[rarity] or 4
        local score = rank
        if not dup then
          score = score + 20
        end
        if gifted then
          if not dup then
            score = score + 200
          else
            score = score + 80
          end
        end
        if score < bestScore then
          bestScore = score
          bestSlot = entry
        end
      end
    end

    if bestSlot and bestScore >= 200 then
      return nil, nil
    end
    if bestSlot then
      return bestSlot.x, bestSlot.y
    end
    return nil, nil
  end

  local function pickSlotForTargetHive(stats, neededCounts, currentCounts)
    local honeycomb = stats and stats.Honeycomb
    if type(honeycomb) ~= "table" then
      return nil, nil
    end
    local bestSlot = nil
    local bestScore = math.huge
    for xKey, col in pairs(honeycomb) do
      local x = tonumber(string.match(tostring(xKey), "^x(%d+)$"))
      if x and type(col) == "table" then
        for yKey, cell in pairs(col) do
          local y = tonumber(string.match(tostring(yKey), "^y(%d+)$"))
          if y and type(cell) == "table" and type(cell.Type) == "string" then
            local beeType = cell.Type
            local rarity = getBeeRarity(beeType)
            local required = neededCounts[beeType] or 0
            local owned = currentCounts[beeType] or 0
            local protectedTarget = required > 0 and owned <= required
            if rarity and rarity ~= "Event" and not protectedTarget then
              local gifted = isCellGifted(cell)
              local rank = RARITY_RANK[rarity] or 4
              local score = rank + (gifted and 100 or 0)
              if score < bestScore then
                bestScore = score
                bestSlot = { x = x, y = y }
              end
            end
          end
        end
      end
    end
    if bestSlot then
      return bestSlot.x, bestSlot.y
    end
    return nil, nil
  end

  local function collectRedeemedCodes(codesTable, outMap)
    if type(codesTable) ~= "table" then
      return
    end
    for k, v in pairs(codesTable) do
      if type(v) == "string" then
        outMap[string.lower(v)] = true
      elseif type(k) == "string" and v then
        outMap[string.lower(k)] = true
      end
    end
  end

  local function handleCodeStep(ctx, step, stats)
    local codes = toList(step.code)
    local redeemed = {}
    collectRedeemedCodes(stats.Codes, redeemed)
    for _, code in ipairs(codes) do
      if ctx.cancelled then
        return "restart"
      end
      local lowerCode = type(code) == "string" and string.lower(code) or nil
      if lowerCode and code ~= "777" and not redeemed[lowerCode] and not sessionState.codesTried[lowerCode] then
        if step.group == true then
          if not Atlas.State.Gates.group then
            local okGroup, inGroup = pcall(function()
              return Atlas.Player.LocalPlayer:IsInGroup(3982592)
            end)
            Atlas.State.Gates.group = okGroup and inGroup == true
          end
          if not Atlas.State.Gates.group then
            if step.blocking then
              return true
            end
            continue
          end
        end
        sessionState.codesTried[lowerCode] = true
        Atlas.UI.Console.status(nil, "Redeeming code:", code)
        local promoEv = Atlas.Events and Atlas.Events.PromoCodeEvent
        if promoEv and promoEv.FireServer then
          pcall(promoEv.FireServer, promoEv, code)
        end
        task.wait(0.5)
        local okFresh, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        if okFresh and type(fresh) == "table" and type(fresh.Codes) == "table" then
          stats.Codes = fresh.Codes
          collectRedeemedCodes(fresh.Codes, redeemed)
        else
          redeemed[lowerCode] = true
        end
      end
    end
    return nil
  end

  local function handleEventBeeStep(ctx, step, stats, uiState)
    local bees = toList(step.event_bee)
    local purchasesEggs = (stats.Totals and stats.Totals.Purchases and stats.Totals.Purchases.Eggs) or {}
    local receivedEggs = (stats.Totals and stats.Totals.EggsReceived) or {}

    for _, rawBee in ipairs(bees) do
      if ctx.cancelled then
        return "restart"
      end
      local beeName = normalizeBeeName(rawBee)
      local eggKey = beeName .. "Bee"
      local alreadyHas = purchasesEggs[eggKey] or receivedEggs[eggKey] or hasBeeInHive(stats.Honeycomb, beeName)
      if not alreadyHas and Atlas.Data.ShopItems.event[beeName] then
        if beeName == "Gummy" or beeName == "Vicious" then
          local resKey = (beeName == "Gummy") and "Gumdrops" or "Stinger"
          local resReq = (beeName == "Gummy") and 2500 or 250
          local resHave = (stats.Eggs and stats.Eggs[resKey]) or 0
          if resHave < resReq then
            setProgressLabels(
              uiState,
              "Next item: " .. beeName .. " Bee",
              "Requirements:\n<font color=\"#ff6040\">" .. resHave .. "/" .. resReq .. " " .. getEggDisplayName(resKey) .. "</font>"
            )
            if step.blocking then
              return true
            end
            continue
          end
          local toyName = beeName .. " Bee Claimer"
          local toysFolder = workspace and workspace:FindFirstChild("Toys")
          local toy = toysFolder and toysFolder:FindFirstChild(toyName)
          local platform = toy and toy:FindFirstChild("Platform")
          if toy and platform and Atlas.GameModules and Atlas.GameModules.ToyButtonText then
            local okBtn, btnText, btnColor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
            if okBtn and btnText and btnColor ~= "Red" then
              Atlas.UI.Console.status(nil, "Claiming", beeName, "Bee")
              if not Atlas.Movement.WalkTo(ctx, platform.Position, toyName) then
                return "restart"
              end
              okBtn, btnText, btnColor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
              if okBtn and btnText and btnColor ~= "Red" then
                if Atlas.Modules and Atlas.Modules.Toys then
                  pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toy)
                end
                local startedAt = os.clock()
                while not ctx.cancelled and (os.clock() - startedAt) < 5 do
                  Atlas.Services.RunService.Heartbeat:Wait()
                  okBtn, btnText, btnColor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toy)
                  if not okBtn or not btnText or btnColor == "Red" then
                    break
                  end
                end
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                return "restart"
              end
            end
          end
          if step.blocking then
            return true
          end
        else
          local pkg = { Category = "Eggs", Type = eggKey, Amount = 1 }
          local okCan, canBuy = pcall(function()
            return Atlas.Modules and Atlas.Modules.CanPurchase and Atlas.Modules:CanPurchase(pkg, stats)
          end)
          local eventShopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.EventShop
          if okCan and canBuy and eventShopPos then
            Atlas.UI.Console.status(nil, "Buying", beeName, "Bee Egg")
            if not Atlas.Movement.WalkTo(ctx, eventShopPos, "Event Egg Shop") then
              return "restart"
            end
            task.wait(0.25)
            if invokeItemPackage("Purchase", pkg) then
              task.wait(0.25)
              pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              return "restart"
            else
              Atlas.UI.Console.error("Failed to buy", beeName, "Bee Egg")
              return true
            end
          else
            local okCost, cost = false, nil
            if Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
              okCost, cost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
            end
            local reqLine = "<font color=\"#ff6040\">500x Ticket</font>"
            if okCost and type(cost) == "table" then
              local cEntry = cost[1] or cost
              if type(cEntry) == "table" and cEntry.Amount then
                reqLine = "<font color=\"#ff6040\">" .. tostring(cEntry.Amount) .. "x " .. getEggDisplayName(cEntry.Type, cEntry.Category) .. "</font>"
              end
            end
            setProgressLabels(uiState, "Next item: " .. beeName .. " Bee Egg", "Requirements:\n" .. reqLine)
            if step.blocking then
              return true
            end
            continue
          end
        end
      end
    end
    return nil
  end

  local function handlePresentStep(ctx, step, stats)
    if not Atlas.State.IsBeesmas then
      return nil
    end
    local presentCount = (stats.Eggs and stats.Eggs.Present) or 0
    if presentCount <= 0 then
      return nil
    end
    local npcs = toList(step.present)
    local npcTypes = Atlas.Modules and Atlas.Modules.NPCTypes
    local dialog = Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
    if not (npcTypes and dialog) then
      return nil
    end
    for _, npcName in ipairs(npcs) do
      if ctx.cancelled then
        return "restart"
      end
      if not sessionState.presentDone[npcName] and canAccessNpc(npcName, stats) then
        local npcDef = npcTypes[npcName]
        local npcModel = npcDef and npcDef.Model
        local platform = npcModel and npcModel:FindFirstChild("Platform")
        if npcModel and platform then
          Atlas.UI.Console.status(nil, "Auto Progression: Checking Present for", npcName)
          if not Atlas.Movement.WalkTo(ctx, platform.Position, npcName) then
            return "restart"
          end
          if Atlas.Modules and Atlas.Modules.NPCsButton then
            pcall(Atlas.ClientStatCache, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, npcModel)
          end
          local waitStart = os.clock()
          while not ctx.cancelled and not dialog.Visible and (os.clock() - waitStart) < 2 do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          if ctx.cancelled then
            return "restart"
          end
          if dialog.Visible then
            local optionFrame = dialog:FindFirstChild("OptionFrame")
            local incOk, incCtrl = pcall(function()
              return Atlas.Player.LocalPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
            end)
            local gavePresent = false
            local dialogStart = os.clock()
            local steps = 0
            while not ctx.cancelled and dialog.Visible and steps < 60 and (os.clock() - dialogStart) < 8 do
              steps = steps + 1
              if optionFrame and optionFrame.Visible then
                local presentBtn = nil
                local cancelBtn = nil
                for _, child in ipairs(optionFrame:GetChildren()) do
                  if child:IsA("TextButton") and child.Visible and type(child.Text) == "string" then
                    if string.find(child.Text, "Present", 1, true) then
                      presentBtn = child
                    elseif string.find(child.Text, "Cancel", 1, true) or string.find(child.Text, "Nevermind", 1, true) then
                      cancelBtn = child
                    end
                  end
                end
                if presentBtn then
                  Atlas.UI.Console.status(nil, "Auto Progression: Giving Present to", npcName)
                  if Atlas.Runtime.clickButton then
                    pcall(Atlas.Runtime.clickButton, presentBtn, optionFrame, 0.15)
                  elseif Atlas.Runtime.fireSignal then
                    pcall(Atlas.ClientStatCache, Atlas.Runtime.fireSignal, presentBtn.MouseButton1Click)
                  end
                  gavePresent = true
                elseif cancelBtn then
                  if Atlas.Runtime.clickButton then
                    pcall(Atlas.Runtime.clickButton, cancelBtn, optionFrame, 0.15)
                  elseif Atlas.Runtime.fireSignal then
                    pcall(Atlas.ClientStatCache, Atlas.Runtime.fireSignal, cancelBtn.MouseButton1Click)
                  end
                  break
                else
                  break
                end
              elseif incOk and incCtrl and incCtrl.Invoke then
                if Atlas.Runtime and Atlas.Runtime.invokeAsClient then
                  Atlas.Runtime.invokeAsClient(incCtrl.Invoke, incCtrl)
                else
                  pcall(incCtrl.Invoke, incCtrl)
                end
              else
                break
              end
              Atlas.Services.RunService.Heartbeat:Wait()
            end
            sessionState.presentDone[npcName] = true
            if gavePresent then
              task.wait(0.3)
              pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              return "restart"
            end
          end
        end
      end
    end
    return nil
  end

  local function handleBeeTargetStep(ctx, step, stats, eggWhitelist, uiState)
    local targetBees = step.bee_target
    if type(targetBees) ~= "number" or targetBees <= 0 then
      return nil
    end
    local beeCount = getBeeCount(stats)
    if beeCount >= targetBees then
      uiState.hiveSlotText = "Next hive slot: Done (" .. beeCount .. "/" .. targetBees .. ")"
      return nil
    end

    local unlockedSlots = getUnlockedHiveSlots(stats)
    if beeCount < unlockedSlots then
      local emptyX, emptyY = findEmptyHiveCell(stats.Honeycomb, unlockedSlots)
      if emptyX and emptyY then
        local chosenEgg = nil
        local eggs = stats.Eggs or {}
        for evName in pairs(Atlas.Data.ShopItems.event) do
          local evKey = evName .. "Bee"
          if type(eggs[evKey]) == "number" and eggs[evKey] > 0 then
            chosenEgg = evKey
            break
          end
        end
        if not chosenEgg then
          for _, wlEgg in ipairs(eggWhitelist) do
            if type(eggs[wlEgg]) == "number" and eggs[wlEgg] > 0 then
              chosenEgg = wlEgg
              break
            end
          end
        end
        if not chosenEgg and type(eggs.Basic) == "number" and eggs.Basic > 0 then
          chosenEgg = "Basic"
        end

        if chosenEgg then
          uiState.hiveSlotText = "Next hive slot: Hatching " .. getEggDisplayName(chosenEgg)
          local okEgg, eggReason = applyHiveEgg(ctx, stats, emptyX, emptyY, chosenEgg, getEggDisplayName(chosenEgg))
          if okEgg or eggReason == "cancelled" then
            return "restart"
          end
          return step.blocking and true or nil
        end

        local basicPkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
        local okRaw, rawCost = false, nil
        if Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
          okRaw, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, basicPkg, stats)
        end
        local costEntry = okRaw and (type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
        local eggCost = (type(costEntry) == "table" and type(costEntry.Amount) == "number") and costEntry.Amount or nil
        if eggCost then
          uiState.hiveSlotText = "Next hive slot: " .. Atlas.Utils.FormatNumber(eggCost) .. " Honey"
          local basicShopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.BasicEggShop
          if basicShopPos and getHoney() >= eggCost then
            Atlas.UI.Console.status(nil, "Auto Progression: Buying Basic Egg (" .. Atlas.Utils.FormatNumber(eggCost) .. " honey)")
            if not Atlas.Movement.WalkTo(ctx, basicShopPos, "Basic Egg Shop") then
              return "restart"
            end
            task.wait(0.25)
            if invokeItemPackage("Purchase", basicPkg) then
              task.wait(0.25)
              pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              return "restart"
            else
              Atlas.UI.Console.error("Auto Progression: Failed to buy Basic Egg")
            end
          end
        else
          uiState.hiveSlotText = "Next hive slot: ?"
        end
        return step.blocking and true or nil
      end
    end

    local slotCfg = Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage
    if type(slotCfg) == "table" and slotCfg.Category and slotCfg.Type then
      local shopName = slotCfg.Shop or "Mountaintop"
      local slotPkg = { Category = slotCfg.Category, Type = slotCfg.Type, Amount = slotCfg.Amount or 1 }
      local okSlotCost, rawCost = false, nil
      if Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
        okSlotCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, slotPkg, stats)
      end
      local costEntry = okSlotCost and (type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
      if type(costEntry) == "table" and type(costEntry.Amount) == "number" then
        uiState.hiveSlotText = "Next hive slot: " .. Atlas.Utils.FormatNumber(costEntry.Amount) .. " Honey"
      end
      local okCanSlot, canBuySlot = pcall(function()
        return Atlas.Modules and Atlas.Modules.CanPurchase and Atlas.Modules:CanPurchase(slotPkg, stats)
      end)
      if canAccessShop(shopName, stats) and okCanSlot and canBuySlot then
        Atlas.UI.Console.status(nil, "Auto Progression: Buying Hive Slot", beeCount + 1)
        if not travelToShop(ctx, shopName) then
          return "restart"
        end
        task.wait(0.25)
        if invokeItemPackage("Purchase", slotPkg) then
          task.wait(0.25)
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          return "restart"
        else
          Atlas.UI.Console.error("Auto Progression: Failed to buy Hive Slot")
        end
      end
    else
      uiState.hiveSlotText = "Next hive slot: Slot " .. (beeCount + 1) .. " (HiveSlotPackage unset)"
      warnOnce("hive_slot_unset", "Auto Progression: set Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage to auto-buy slots > 25")
    end
    return step.blocking and true or nil
  end

  local function handleDiscoverBeesStep(ctx, step, stats, uiState)
    local goal = step.discover_bees
    if type(goal) ~= "number" or goal <= 0 then
      return nil
    end
    local discovered = countDiscoveredBees(stats.DiscoveredBees)
    if discovered >= goal then
      return nil
    end

    local slotX, slotY = pickSlotForDiscover(stats)
    if not slotX then
      setProgressLabels(
        uiState,
        "Next item: Discover Bees (" .. discovered .. "/" .. goal .. ")",
        "Requirements:\n<font color=\"#ff6040\">No safe non-mythic/event bee slot to reroll</font>"
      )
      return step.blocking and true or nil
    end

    local rjReady = ensureRoyalJelly(ctx, stats)
    if rjReady == "cancelled" then
      return "restart"
    elseif not rjReady then
      setProgressLabels(
        uiState,
        "Next item: Discover Bees (" .. discovered .. "/" .. goal .. ")",
        "Requirements:\n<font color=\"#ff6040\">1x Royal Jelly (1M Honey)</font>"
      )
      return step.blocking and true or nil
    end

    disableAutoJellySettings(stats)
    local rolled, rollReason = applyHiveEgg(ctx, stats, slotX, slotY, "RoyalJelly", "Royal Jelly (Discover)")
    if rolled or rollReason == "cancelled" then
      return "restart"
    end
    return step.blocking and true or nil
  end

  local function handleTargetHiveStep(ctx, step, stats, uiState)
    local targetList = toList(step.target_hive)
    if #targetList == 0 then
      return nil
    end
    local neededCounts = {}
    for _, rawBee in ipairs(targetList) do
      if type(rawBee) == "string" then
        local beeName = normalizeBeeName(rawBee)
        neededCounts[beeName] = (neededCounts[beeName] or 0) + 1
      end
    end

    local currentCounts = {}
    if type(stats.Honeycomb) == "table" then
      for _, col in pairs(stats.Honeycomb) do
        if type(col) == "table" then
          for _, cell in pairs(col) do
            if type(cell) == "table" and type(cell.Type) == "string" then
              currentCounts[cell.Type] = (currentCounts[cell.Type] or 0) + 1
            end
          end
        end
      end
    end

    local missingLines = {}
    for beeName, req in pairs(neededCounts) do
      local have = currentCounts[beeName] or 0
      if have < req then
        table.insert(missingLines, "<font color=\"#ff6040\">" .. have .. "/" .. req .. " " .. beeName .. " Bee</font>")
      end
    end
    table.sort(missingLines)
    if #missingLines == 0 then
      return nil
    end

    local slotX, slotY = pickSlotForTargetHive(stats, neededCounts, currentCounts)
    if not slotX then
      setProgressLabels(uiState, "Next item: Target Hive", "Requirements:\n" .. table.concat(missingLines, "\n"))
      return step.blocking and true or nil
    end

    local rjReady = ensureRoyalJelly(ctx, stats)
    if rjReady == "cancelled" then
      return "restart"
    elseif not rjReady then
      table.insert(missingLines, "<font color=\"#ff6040\">1x Royal Jelly (1M Honey)</font>")
      setProgressLabels(uiState, "Next item: Target Hive", "Requirements:\n" .. table.concat(missingLines, "\n"))
      return step.blocking and true or nil
    end

    disableAutoJellySettings(stats)
    local rolled, rollReason = applyHiveEgg(ctx, stats, slotX, slotY, "RoyalJelly", "Royal Jelly (Target Hive)")
    if rolled or rollReason == "cancelled" then
      return "restart"
    end
    return step.blocking and true or nil
  end

  local function handlePurchaseStep(ctx, step, stats, bestOwned, toBuyByShop, craftQueue, uiState)
    if next(toBuyByShop) ~= nil then
      return nil
    end
    local items = toList(step.purchase)
    for _, itemName in ipairs(items) do
      if ctx.cancelled then
        return "restart"
      end
      local category, itemIdx, catList, pkgCategory = findItemSpec(itemName)
      if category then
        local shopName = Atlas.Data.ShopItems.shopitems and Atlas.Data.ShopItems.shopitems[itemName]
        if shopName then
          if not canAccessShop(shopName, stats) then
            if step.blocking then
              return true
            end
            continue
          end

          local owned = false
          if category == "planters" then
            owned = isPlanterOwned(stats, itemName)
          else
            local bestIdx = getBestOwnedIndex(stats, category, pkgCategory, catList, bestOwned)
            owned = bestIdx >= itemIdx
          end

          if not owned then
            local pkg = { Type = itemName, Category = pkgCategory }
            if category == "planters" then
              pkg.Amount = 1
            end
            local okCosts, rawCosts = false, nil
            if Atlas.Modules and Atlas.Modules.ItemPackages and Atlas.Modules.ItemPackages.GetCost then
              okCosts, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
            end
            if okCosts and type(rawCosts) == "table" then
              local costs = rawCosts[1] and rawCosts or { rawCosts }
              local honey = getHoney()
              local reqLines = {}
              local canAfford = true

              for _, cost in ipairs(costs) do
                if type(cost) == "table" then
                  if cost.Category == "Honey" then
                    local amt = cost.Amount or 0
                    if honey < amt then
                      table.insert(reqLines, "<font color=\"#ff6040\">" .. Atlas.Utils.FormatNumber(amt) .. " Honey</font>")
                      canAfford = false
                    else
                      table.insert(reqLines, "<font color=\"#5aff5a\">" .. Atlas.Utils.FormatNumber(amt) .. " Honey</font>")
                    end
                  else
                    local display = getEggDisplayName(cost.Type, cost.Category)
                    local amt = cost.Amount or 1
                    local okHas, hasIt = false, false
                    if Atlas.Modules.ItemPackages.PlayerHas then
                      okHas, hasIt = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.PlayerHas, cost, stats)
                    end
                    if okHas and hasIt then
                      table.insert(reqLines, "<font color=\"#5aff5a\">" .. tostring(amt) .. "x " .. display .. "</font>")
                    else
                      table.insert(reqLines, "<font color=\"#ff6040\">" .. tostring(amt) .. "x " .. display .. "</font>")
                      canAfford = false
                      if step.craft and cost.Type and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[cost.Type] then
                        table.insert(craftQueue, {
                          Cost = cost,
                          Item = itemName,
                          Tickets = step.blender_tickets == true,
                        })
                      end
                    end
                  end
                end
              end

              if canAfford then
                setProgressLabels(uiState, "Next item: " .. itemName .. " (Ready to buy)", "Requirements:\n" .. table.concat(reqLines, "\n"))
                if not toBuyByShop[shopName] then
                  toBuyByShop[shopName] = {}
                end
                table.insert(toBuyByShop[shopName], pkg)
                return nil
              else
                setProgressLabels(uiState, "Next item: " .. itemName, "Requirements:\n" .. table.concat(reqLines, "\n"))
                return step.blocking and true or nil
              end
            end
          end
        end
      end
    end
    return nil
  end

  local _cachedOsTimeFn = nil
  local _osTimeProbed = false
  local function getServerOsTime()
    if not _osTimeProbed then
      _osTimeProbed = true
      pcall(function()
        local rs = Atlas.Services and Atlas.Services.ReplicatedStorage
        local otMod = rs and rs:FindFirstChild("OsTime")
        if otMod then
          local fn = require(otMod)
          if type(fn) == "function" then
            _cachedOsTimeFn = fn
          end
        end
      end)
    end
    if type(_cachedOsTimeFn) == "function" then
      local okT, val = pcall(_cachedOsTimeFn)
      if okT and type(val) == "number" and val > 0 then
        return val
      end
    end
    return os.time()
  end

  local function computeBlenderReadyCount(stats)
    local bs = stats and stats.BlenderState
    if type(bs) ~= "table" or not bs.Recipe or not bs.Count or bs.Count <= 0 then
      return nil, 0, nil, 0, false
    end
    local readyCount = 0
    local elapsed = nil
    local totalTime = 0
    local btnSaysClaim = false
    local recipe = Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[bs.Recipe]
    if type(recipe) == "table" and type(recipe.Time) == "number" and recipe.Time > 0 then
      totalTime = bs.Count * recipe.Time
      local startT = tonumber(bs.StartTime) or 0
      local nowServer = getServerOsTime()
      if startT > 1000000000 then
        -- Epoch-based StartTime
        elapsed = nowServer - startT
      end
      -- Primary: official BSS StatTools.GetTotalPlaytime(stats, true) (confirmed in live Activatables.Toys decompile)
      if elapsed == nil and Atlas.Modules and Atlas.Modules.StatTools and type(Atlas.Modules.StatTools.GetTotalPlaytime) == "function" then
        local okPt, totalPt = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.GetTotalPlaytime, stats, true)
        if okPt and type(totalPt) == "number" and totalPt > 0 then
          elapsed = totalPt - startT
        end
      end
      if elapsed == nil then
        -- Match live BlenderGui.SpeedUpOrder formula: PlaytimeAtLoad + (OsTime() - LoadTime) + (OfflineProgressTime or 0)
        -- NEVER use stats.OfflineTime (lifetime/logout stat, not OfflineProgressTime).
        local offlineProgress = tonumber(stats.OfflineProgressTime) or 0
        if type(stats.PlaytimeAtLoad) == "number" then
          local loadTime = tonumber(stats.LoadTime) or nowServer
          elapsed = stats.PlaytimeAtLoad + offlineProgress + (nowServer - loadTime) - startT
        elseif type(stats.PlayTime) == "number" then
          elapsed = stats.PlayTime - startT
        elseif type(stats.Totals) == "table" and type(stats.Totals.Playtime) == "number" then
          elapsed = stats.Totals.Playtime + offlineProgress - startT
        else
          local loadTime = tonumber(stats.LoadTime) or nowServer
          elapsed = offlineProgress + (nowServer - loadTime) - startT
        end
      end
      local ratio = math.clamp(elapsed / totalTime, 0, 1)
      readyCount = math.floor(ratio * bs.Count)
    end
    -- Authoritative live check: if BSS's own ToyButtonText already says Claim/Collect, mark ready!
    if readyCount < bs.Count and Atlas.GameModules and Atlas.GameModules.ToyButtonText and Atlas.Player and Atlas.Player.LocalPlayer then
      local toysFolder = workspace and workspace:FindFirstChild("Toys")
      local blenderToy = toysFolder and toysFolder:FindFirstChild("Blender")
      if blenderToy then
        local okBtn, bTxt = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, blenderToy)
        if okBtn and type(bTxt) == "string" then
          local low = string.lower(bTxt)
          if string.find(low, "claim", 1, true) or string.find(low, "collect", 1, true) then
            readyCount = bs.Count
            btnSaysClaim = true
          end
        end
      end
    end
    return bs, readyCount, elapsed, totalTime, btnSaysClaim
  end

  local function closeBlenderGuiSafely()
    if Atlas.State then
      Atlas.State._suppressBlenderGui = nil
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local blGui = sg and sg:FindFirstChild("Blender")
    local wasVis = false
    if blGui then
      local okV, v = pcall(function() return blGui.Visible == true end)
      wasVis = (okV and v == true)
    end
    if wasVis then
      local bgMod = Atlas.Modules and Atlas.Modules.BlenderGui
      if not bgMod then
        pcall(function()
          bgMod = require(Atlas.Services.ReplicatedStorage.Gui.BlenderGui)
        end)
      end
      if type(bgMod) == "table" and type(bgMod.Close) == "function" then
        pcall(bgMod.Close)
      end
      local okV2, stillVis = pcall(function() return blGui.Visible == true end)
      if okV2 and stillVis then
        local closeBtn = blGui:FindFirstChild("CloseButton", true)
        if closeBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
          pcall(Atlas.Runtime.clickButton, closeBtn, blGui, 0.2)
        end
        pcall(function() blGui.Visible = false end)
      end
      if Atlas.Modules and Atlas.Modules.CameraTools and type(Atlas.Modules.CameraTools.EnablePlayerMovement) == "function" then
        pcall(Atlas.Modules.CameraTools.EnablePlayerMovement)
      end
    end
  end

  local function defaultBlenderStart(ctx, recipeName, count, useTickets)
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local blenderToy = toysFolder and toysFolder:FindFirstChild("Blender")
    local blenderPlat = blenderToy and blenderToy:FindFirstChild("Platform")
    local guildPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.BadgeBearersGuild
    local targetPos = (blenderPlat and (blenderPlat.Position + Vector3.new(0, 3, 0))) or guildPos
    if not targetPos then
      return false
    end
    if not Atlas.Movement.WalkTo(ctx, targetPos, "Blender") then
      return false
    end
    task.wait(0.25)
    local blenderCmd = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("BlenderCommand")) or (not Atlas.Events.FindFirstChild and Atlas.Events.BlenderCommand))
    if not (blenderCmd and blenderCmd.InvokeServer) then
      Atlas.UI.Console.error("Auto Progression: BlenderCommand remote unavailable")
      return false
    end
    local okOrder, newState = pcall(blenderCmd.InvokeServer, blenderCmd, "PlaceOrder", {
      Recipe = recipeName,
      Count = count,
    })
    if not okOrder or not newState then
      Atlas.UI.Console.error("Auto Progression: Blender PlaceOrder failed for", recipeName)
      return false
    end
    if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Set) == "function" then
      pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Set, Atlas.GameModules.ClientStatCache, "BlenderState", newState)
    end
    if useTickets == true then
      task.wait(0.25)
      pcall(blenderCmd.InvokeServer, blenderCmd, "SpeedUpOrder")
    end
    return true
  end

  local function defaultBlenderSpeedUp(ctx)
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local blenderToy = toysFolder and toysFolder:FindFirstChild("Blender")
    local blenderPlat = blenderToy and blenderToy:FindFirstChild("Platform")
    local targetPos = (blenderPlat and (blenderPlat.Position + Vector3.new(0, 3, 0))) or Atlas.Data.Shops.BadgeBearersGuild
    if not targetPos then
      return false
    end
    if not Atlas.Movement.WalkTo(ctx, targetPos, "Blender") then
      return false
    end
    if Atlas.Movement and Atlas.Movement.SafeMove then
      pcall(Atlas.Movement.SafeMove, 0, 0)
    end
    task.wait(0.25)
    local blenderCmd = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("BlenderCommand")) or (not Atlas.Events.FindFirstChild and Atlas.Events.BlenderCommand))
    if not (blenderCmd and type(blenderCmd.InvokeServer) == "function") then
      return false
    end
    local okInv, res = pcall(blenderCmd.InvokeServer, blenderCmd, "SpeedUpOrder")
    if okInv and res ~= false then
      task.wait(0.3)
      local freshSt = nil
      if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
        local okU, stU = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        if okU and type(stU) == "table" then
          freshSt = stU
        end
      end
      closeBlenderGuiSafely()
      if res then
        return true
      end
      -- If server returned nil, only treat as success when fresh stats confirm BlenderState cleared or 100% done
      if type(freshSt) == "table" then
        local bsNow, readyNow = computeBlenderReadyCount(freshSt)
        if bsNow == nil or readyNow >= (bsNow.Count or 1) then
          return true
        end
      end
    end
    return false
  end

  local function defaultBlenderClaim(ctx, opts)
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local blenderToy = toysFolder and toysFolder:FindFirstChild("Blender")
    local blenderPlat = blenderToy and blenderToy:FindFirstChild("Platform")
    if not (blenderToy and blenderPlat) then
      return false
    end
    local forceClaim = (opts == true) or (type(opts) == "table" and opts.force == true)
    Atlas.UI.Console.status(nil, "Auto Progression: Claiming Blender")
    -- Stand squarely inside live Activatables.Toys.Search cylinder (Platform.Y <= Y < Platform.Y + 10, dist2D <= 12)
    local targetPos = blenderPlat.Position + Vector3.new(0, 3, 0)
    if not Atlas.Movement.WalkTo(ctx, targetPos, "Blender") then
      if not (ctx and ctx.cancelled) and Atlas.UI and Atlas.UI.Console then
        local hrpFail = Atlas.Player and Atlas.Player.HRP
        local dFail = (hrpFail and hrpFail.Position) and (hrpFail.Position - blenderPlat.Position).Magnitude or -1
        local msg = string.format("WalkTo Blender failed (dist=%.1f)", dFail)
        if Atlas.UI.Console.warn then pcall(Atlas.UI.Console.warn, "[Blender]", msg) end
        if Atlas.UI.Console.fileLog then pcall(Atlas.UI.Console.fileLog, "Blender", msg) end
      end
      return false
    end
    if Atlas.Movement and Atlas.Movement.SafeMove then
      pcall(Atlas.Movement.SafeMove, 0, 0)
    end
    task.wait(0.25)

    local hrp = Atlas.Player and Atlas.Player.HRP
    local dist = (hrp and hrp.Position) and (hrp.Position - blenderPlat.Position).Magnitude or 0
    if dist > 11 and dist < 35 and not (ctx and ctx.cancelled) then
      Atlas.Movement.WalkTo(ctx, targetPos, "Blender")
      if Atlas.Movement and Atlas.Movement.SafeMove then
        pcall(Atlas.Movement.SafeMove, 0, 0)
      end
      task.wait(0.25)
      hrp = Atlas.Player and Atlas.Player.HRP
      dist = (hrp and hrp.Position) and (hrp.Position - blenderPlat.Position).Magnitude or 0
    end

    local function readStats(doUpdate)
      local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
      if not csc then return nil end
      if doUpdate and type(csc.Update) == "function" then
        local okU, stU = pcall(Atlas.ClientStatCache, csc.Update)
        if okU and type(stU) == "table" then
          return stU
        end
      end
      if type(csc.Get) == "function" then
        local okG, stG = pcall(Atlas.ClientStatCache, csc.Get)
        if okG and type(stG) == "table" then
          return stG
        end
      end
      return nil
    end

    local function readBlenderState(doUpdate)
      local st = readStats(doUpdate)
      if type(st) == "table" and type(st.BlenderState) == "table" and st.BlenderState.Recipe then
        return st.BlenderState, st
      end
      return nil, st
    end

    local prevBs, prevStats = readBlenderState(true)
    if prevBs == nil then
      closeBlenderGuiSafely()
      return true
    end
    local prevRecipe = prevBs.Recipe
    local prevCount = tonumber(prevBs.Count) or 0

    local _, _, elapsedNow, totalTimeNow, btnSaysClaim = computeBlenderReadyCount(prevStats)
    -- Safety buffer (+5s past 100%) before invoking StopOrder so clock skew can NEVER cancel an unfinished craft early!
    local isSafeForStopOrder = forceClaim
      or btnSaysClaim
      or (totalTimeNow > 0 and elapsedNow ~= nil and elapsedNow >= totalTimeNow + 5)

    local function didClaimChange()
      if prevBs == nil then return true end
      local cur = readBlenderState(true)
      if cur == nil then return true end
      if cur.Recipe ~= prevRecipe then return true end
      if (tonumber(cur.Count) or 0) < prevCount then return true end
      return false
    end

    local methodsTried = {}
    local claimed = false

    -- 1. Headless Primary A: fire ToyEvent("Blender") directly -> runs ServerEffect WITHOUT ClientEffect (0 BlenderGui, 0 Freeze!)
    local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
    if toyEv and type(toyEv.FireServer) == "function" then
      table.insert(methodsTried, "ToyEvent")
      pcall(toyEv.FireServer, toyEv, "Blender")
      task.wait(0.45)
      claimed = didClaimChange()
    end

    -- 2. Headless Primary B (Official BSS Blender Collect RPC from live BlenderGui.StopOrder):
    -- In live BSS, Blender only has 3 RPCs (PlaceOrder / SpeedUpOrder / StopOrder). When 100% done,
    -- the green Collect/End Crafting button invokes BlenderCommand:InvokeServer("StopOrder"), which awards
    -- all finished items and clears BlenderState = nil on the server! Guarded by +5s completion buffer.
    if not claimed and isSafeForStopOrder and not (ctx and ctx.cancelled) then
      local blenderCmd = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("BlenderCommand")) or (not Atlas.Events.FindFirstChild and Atlas.Events.BlenderCommand))
      if blenderCmd and type(blenderCmd.InvokeServer) == "function" then
        table.insert(methodsTried, "BlenderCommand:StopOrder")
        local okStop = pcall(blenderCmd.InvokeServer, blenderCmd, "StopOrder")
        task.wait(0.35)
        claimed = didClaimChange()
        if not claimed and okStop and not (ctx and ctx.cancelled) then
          task.wait(0.45)
          claimed = didClaimChange()
        end
      end
    end

    -- 3. Headless Fallback A: Activatables.Toys.ButtonEffect with BlenderGui.Open() suppressed + immediate closeBlenderGuiSafely()
    if not claimed and not (ctx and ctx.cancelled) then
      table.insert(methodsTried, "Toys(headless)")
      if Atlas.State then Atlas.State._suppressBlenderGui = true end
      pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, blenderToy)
      task.wait(0.45)
      if Atlas.State then Atlas.State._suppressBlenderGui = nil end
      closeBlenderGuiSafely()
      claimed = didClaimChange()
    end

    -- 4. Fallback B: visible ActivateButton (ONLY if text says Claim/Collect — NEVER Cancel/Stop/End/Open)
    if not claimed and not (ctx and ctx.cancelled) then
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      if sg then
        local cands = {}
        local dBtn = sg:FindFirstChild("ActivateButton")
        if dBtn then table.insert(cands, dBtn) end
        local bBox = sg:FindFirstChild("ActivateButtonBox")
        if bBox then
          local inner = bBox:FindFirstChild("ActivateButton")
          if inner then table.insert(cands, inner) end
        end
        for _, btn in ipairs(cands) do
          local vis = (btn.Visible == true) and (not btn.Parent or btn.Parent == sg or btn.Parent.Visible ~= false)
          if vis then
            local txt = ""
            pcall(function()
              local tb = btn:FindFirstChild("TextBox") or btn:FindFirstChildOfClass("TextLabel")
              if tb and type(tb.Text) == "string" and #tb.Text > 0 then txt = tb.Text
              elseif type(btn.Text) == "string" then txt = btn.Text end
            end)
            local low = string.lower(txt)
            if not string.find(low, "cancel", 1, true) and not string.find(low, "stop", 1, true)
               and not string.find(low, "end", 1, true)
               and (string.find(low, "claim", 1, true) or string.find(low, "collect", 1, true)) then
              table.insert(methodsTried, "ActivateButton(" .. txt .. ")")
              if Atlas.State then Atlas.State._suppressBlenderGui = true end
              if Atlas.Runtime and Atlas.Runtime.clickButton then
                pcall(Atlas.Runtime.clickButton, btn, nil, 0.25)
              end
              task.wait(0.4)
              if Atlas.State then Atlas.State._suppressBlenderGui = nil end
              closeBlenderGuiSafely()
              claimed = didClaimChange()
              break
            end
          end
        end
      end
    end

    closeBlenderGuiSafely()
    sessionState.blenderClaimCooldown = os.clock() + 30
    if not claimed and not (ctx and ctx.cancelled) and Atlas.UI and Atlas.UI.Console then
      local liveBtn = ""
      pcall(function()
        if Atlas.GameModules and Atlas.GameModules.ToyButtonText then
          local t = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, blenderToy)
          if type(t) == "string" then liveBtn = t end
        end
      end)
      local dyVal = (hrp and hrp.Position) and (hrp.Position.Y - blenderPlat.Position.Y) or 0
      local msg = string.format(
        "Claim failed (recipe=%s x%d dist=%.1f dy=%.1f elapsed=%s/%ds safeStop=%s liveBtn=%q tried=%s)",
        tostring(prevRecipe), prevCount, dist, dyVal,
        elapsedNow and string.format("%.0f", elapsedNow) or "nil",
        math.floor(totalTimeNow or 0), tostring(isSafeForStopOrder), liveBtn, table.concat(methodsTried, ",")
      )
      if Atlas.UI.Console.warn then pcall(Atlas.UI.Console.warn, "[Blender]", msg) end
      if Atlas.UI.Console.fileLog then pcall(Atlas.UI.Console.fileLog, "Blender", msg) end
    end
    return claimed
  end

  Atlas.Data.ShopItems.ProgressionConfig.BlenderStartFn = defaultBlenderStart
  Atlas.Data.ShopItems.ProgressionConfig.BlenderClaimFn = defaultBlenderClaim

  local function processCraftQueue(ctx, stats, craftQueue)
    if #craftQueue == 0 then
      return false
    end
    if not canAccessShop("BadgeBearersGuild", stats) then
      return false
    end
    local cfg = Atlas.Data.ShopItems.ProgressionConfig
    local bs, readyCount, elapsed, totalTime, btnSaysClaim = computeBlenderReadyCount(stats)
    if bs then
      local claimBufferReady = btnSaysClaim or (totalTime == nil or totalTime <= 0) or (elapsed == nil) or (elapsed >= totalTime + 5)
      if readyCount >= (bs.Count or 1) and claimBufferReady and os.clock() >= (sessionState.blenderClaimCooldown or 0) then
        local claimFn = (type(cfg.BlenderClaimFn) == "function") and cfg.BlenderClaimFn or defaultBlenderClaim
        local okClaim = claimFn(ctx)
        if okClaim then
          task.wait(0.25)
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          return true
        end
      end
      return false
    end

    local eggs = stats.Eggs or {}
    for _, req in ipairs(craftQueue) do
      if ctx.cancelled then
        return true
      end
      local recipeName = req.Cost and req.Cost.Type
      local recipe = recipeName and Atlas.Modules.BlenderRecipes and Atlas.Modules.BlenderRecipes[recipeName]
      if type(recipe) == "table" then
        local reqsOk = true
        if type(recipe.Requirements) == "table" and #recipe.Requirements > 0 and Atlas.Modules and Atlas.Modules.StatReqs then
          local okReq, met = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, recipe.Requirements)
          if okReq and not met then
            reqsOk = false
          end
        end
        if not reqsOk then
          continue
        end
        local needed = math.max(1, (req.Cost.Amount or 1) - (eggs[recipeName] or 0))
        local maxCraftable = needed
        local ingredients = recipe.Ingredients or recipe.Costs
        if type(ingredients) == "table" then
          local honey = getHoney()
          for k, v in pairs(ingredients) do
            local ingCat, ingType, ingAmt
            if type(v) == "table" then
              ingCat = v.Category
              ingType = v.Type or k
              ingAmt = v.Amount or 1
            elseif type(k) == "string" and type(v) == "number" then
              ingCat = "Eggs"
              ingType = k
              ingAmt = v
            end
            if type(ingAmt) == "number" and ingAmt > 0 then
              if ingCat == "Honey" then
                maxCraftable = math.min(maxCraftable, math.floor(honey / ingAmt))
              elseif ingType then
                local have = eggs[ingType] or 0
                maxCraftable = math.min(maxCraftable, math.floor(have / ingAmt))
              end
            end
          end
        end
        if maxCraftable > 0 then
          local startFn = (type(cfg.BlenderStartFn) == "function") and cfg.BlenderStartFn or defaultBlenderStart
          Atlas.UI.Console.status(nil, "Auto Progression: Crafting", maxCraftable .. "x", recipeName, "for", req.Item)
          local okCraft = startFn(ctx, recipeName, maxCraftable, req.Tickets)
          if okCraft then
            task.wait(0.25)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            return true
          end
        end
      end
    end
    return false
  end

  local function applyConfigUpdates(configUpdates)
    for pathStr, targetVal in pairs(configUpdates) do
      local elem = Atlas.UI.Elements
      local allowed = Atlas.Data.ShopItems.menuwhitelist
      for segment in string.gmatch(pathStr, "[^.]+") do
        if type(allowed) ~= "table" or type(elem) ~= "table" then
          allowed = nil
          break
        end
        allowed = allowed[segment]
        elem = elem[segment]
      end
      if allowed and type(elem) == "table" then
        local alreadySet = elem.Value1 and elem.Value2 and elem.Value1[elem.Value2] == targetVal
        if not alreadySet then
          if elem.Items then
            Atlas.UI.Controls.SetDropdown(elem, targetVal)
          elseif type(elem.Toggled) == "boolean" then
            Atlas.UI.Controls.ToggleSwitch(elem, targetVal)
          elseif elem.Max ~= nil then
            Atlas.UI.Controls.SetSlider(elem, targetVal)
          end
        end
      end
    end
  end

  local function processStep(ctx, step, stats, bestOwned, toBuyByShop, configUpdates, craftQueue, eggWhitelist, uiState)
    if type(step) ~= "table" then
      return nil
    end
    if step.required_bees and getBeeCount(stats) < step.required_bees then
      return step.blocking and true or nil
    end
    if step.eggs_whitelist then
      for _, egg in ipairs(toList(step.eggs_whitelist)) do
        if type(egg) == "string" and not table.find(eggWhitelist, egg) then
          table.insert(eggWhitelist, egg)
        end
      end
      return nil
    end
    if step.config then
      if type(step.config) == "string" then
        configUpdates[step.config] = step.data
      end
      return nil
    end
    if step.code then
      return handleCodeStep(ctx, step, stats)
    end
    if step.event_bee then
      return handleEventBeeStep(ctx, step, stats, uiState)
    end
    if step.present then
      return handlePresentStep(ctx, step, stats)
    end
    if step.bee_target then
      return handleBeeTargetStep(ctx, step, stats, eggWhitelist, uiState)
    end
    if step.discover_bees then
      return handleDiscoverBeesStep(ctx, step, stats, uiState)
    end
    if step.target_hive then
      return handleTargetHiveStep(ctx, step, stats, uiState)
    end
    if step.purchase then
      return handlePurchaseStep(ctx, step, stats, bestOwned, toBuyByShop, craftQueue, uiState)
    end
    return nil
  end

  -- Shared helpers for Auto Progression & legacy compatibility
  Atlas.Features.ProgHelpers = {
    toList = toList,
    normalizeBeeName = normalizeBeeName,
    countHiveBees = countHiveBees,
    getBeeCount = getBeeCount,
    getHoney = getHoney,
    isCellGifted = isCellGifted,
    getBeeRarity = getBeeRarity,
    hasBeeInHive = hasBeeInHive,
    countDiscoveredBees = countDiscoveredBees,
    getUnlockedHiveSlots = getUnlockedHiveSlots,
    isHiveCellLocked = isHiveCellLocked,
    findEmptyHiveCell = findEmptyHiveCell,
    getEggDisplayName = getEggDisplayName,
    refreshGates = refreshGates,
    canAccessShop = canAccessShop,
    canAccessNpc = canAccessNpc,
    travelToShop = travelToShop,
    ensureShopItemIndex = ensureShopItemIndex,
    findItemSpec = findItemSpec,
    isPlanterOwned = isPlanterOwned,
    getBestOwnedIndex = getBestOwnedIndex,
    disableAutoJellySettings = disableAutoJellySettings,
    setAutoJellySettings = setAutoJellySettings,
    applyHiveEgg = applyHiveEgg,
    collectRedeemedCodes = collectRedeemedCodes,
    computeBlenderReadyCount = computeBlenderReadyCount,
    defaultBlenderStart = defaultBlenderStart,
    defaultBlenderSpeedUp = defaultBlenderSpeedUp,
    defaultBlenderClaim = defaultBlenderClaim,
  }

  -- Read-only route preview so Progression UI labels populate immediately on import/toggle/load
  Atlas.Features.RefreshProgressionUI = function()
    if Atlas.Features.AutoProg and Atlas.Features.AutoProg.RefreshUI then
      Atlas.Features.AutoProg.RefreshUI()
    end
    local toysUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys
    if not (toysUI and toysUI.nextitem) then
      return
    end
    local okStats, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okStats or type(stats) ~= "table" then
      return
    end
    ensureShopItemIndex()

    local bestOwned = {}
    local eggWhitelist = {}
    local uiState = {
      nextText = "Next item: ?",
      reqText = "Requirements: ?",
      hiveSlotText = nil,
    }
    local beeCount = getBeeCount(stats)
    local honey = getHoney()
    local route = Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.route
    if type(route) ~= "table" then
      route = Atlas.Data.ShopItems.default
    end

    local function previewStep(step)
      if type(step) ~= "table" then
        return false
      end
      if step.required_bees and beeCount < step.required_bees then
        return step.blocking == true
      end
      if step.eggs_whitelist then
        for _, egg in ipairs(toList(step.eggs_whitelist)) do
          if type(egg) == "string" and not table.find(eggWhitelist, egg) then
            table.insert(eggWhitelist, egg)
          end
        end
        return false
      end
      if step.bee_target and type(step.bee_target) == "number" and step.bee_target > 0 then
        if beeCount >= step.bee_target then
          if not uiState.hiveSlotText then
            uiState.hiveSlotText = "Next hive slot: Done (" .. beeCount .. "/" .. step.bee_target .. ")"
          end
          return false
        end
        if not uiState.hiveSlotText or string.find(uiState.hiveSlotText, "Done (", 1, true) then
          local unlockedSlots = getUnlockedHiveSlots(stats)
          if beeCount < unlockedSlots then
            local basicPkg = { Category = "Eggs", Type = "Basic", Amount = 1 }
            local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, basicPkg, stats)
            local costEntry = okCost and (type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
            if type(costEntry) == "table" and type(costEntry.Amount) == "number" then
              uiState.hiveSlotText = "Next hive slot: " .. Atlas.Utils.FormatNumber(costEntry.Amount) .. " Honey (" .. beeCount .. "/" .. step.bee_target .. ")"
            else
              uiState.hiveSlotText = "Next hive slot: " .. beeCount .. "/" .. step.bee_target .. " Bees"
            end
          else
            local slotCfg = Atlas.Data.ShopItems.ProgressionConfig.HiveSlotPackage
            if type(slotCfg) == "table" and slotCfg.Category and slotCfg.Type then
              local slotPkg = { Category = slotCfg.Category, Type = slotCfg.Type, Amount = slotCfg.Amount or 1 }
              local okCost, rawCost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, slotPkg, stats)
              local costEntry = okCost and (type(rawCost) == "table") and (rawCost[1] or rawCost) or nil
              if type(costEntry) == "table" and type(costEntry.Amount) == "number" then
                uiState.hiveSlotText = "Next hive slot: " .. Atlas.Utils.FormatNumber(costEntry.Amount) .. " Honey (" .. beeCount .. "/" .. step.bee_target .. ")"
              end
            end
          end
        end
        return step.blocking == true
      end
      if step.purchase and uiState.nextText == "Next item: ?" then
        for _, itemName in ipairs(toList(step.purchase)) do
          local category, itemIdx, catList, pkgCategory = findItemSpec(itemName)
          local shopName = category and Atlas.Data.ShopItems.shopitems and Atlas.Data.ShopItems.shopitems[itemName]
          if category and shopName and canAccessShop(shopName, stats) then
            local owned = (category == "planters") and isPlanterOwned(stats, itemName) or (getBestOwnedIndex(stats, category, pkgCategory, catList, bestOwned) >= itemIdx)
            if not owned then
              local pkg = { Type = itemName, Category = pkgCategory }
              if category == "planters" then
                pkg.Amount = 1
              end
              local okCost, rawCosts = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
              if okCost and type(rawCosts) == "table" then
                local costs = rawCosts[1] and rawCosts or { rawCosts }
                local reqLines = {}
                local canAfford = true
                for _, cost in ipairs(costs) do
                  if type(cost) == "table" then
                    if cost.Category == "Honey" then
                      local amt = cost.Amount or 0
                      if honey < amt then
                        table.insert(reqLines, "<font color=\"#ff6040\">" .. Atlas.Utils.FormatNumber(amt) .. " Honey</font>")
                        canAfford = false
                      else
                        table.insert(reqLines, "<font color=\"#5aff5a\">" .. Atlas.Utils.FormatNumber(amt) .. " Honey</font>")
                      end
                    else
                      local display = getEggDisplayName(cost.Type, cost.Category)
                      local amt = cost.Amount or 1
                      local okHas, hasIt = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.PlayerHas, cost, stats)
                      if okHas and hasIt then
                        table.insert(reqLines, "<font color=\"#5aff5a\">" .. tostring(amt) .. "x " .. display .. "</font>")
                      else
                        table.insert(reqLines, "<font color=\"#ff6040\">" .. tostring(amt) .. "x " .. display .. "</font>")
                        canAfford = false
                      end
                    end
                  end
                end
                local label = canAfford and ("Next item: " .. itemName .. " (Ready to buy)") or ("Next item: " .. itemName)
                setProgressLabels(uiState, label, "Requirements:\n" .. table.concat(reqLines, "\n"))
                break
              end
            end
          end
        end
        return step.blocking == true
      end
      if step.event_bee and uiState.nextText == "Next item: ?" then
        local purchasesEggs = (stats.Totals and stats.Totals.Purchases and stats.Totals.Purchases.Eggs) or {}
        local receivedEggs = (stats.Totals and stats.Totals.EggsReceived) or {}
        for _, rawBee in ipairs(toList(step.event_bee)) do
          local beeName = normalizeBeeName(rawBee)
          local eggKey = beeName .. "Bee"
          local alreadyHas = purchasesEggs[eggKey] or receivedEggs[eggKey] or hasBeeInHive(stats.Honeycomb, beeName)
          if not alreadyHas and Atlas.Data.ShopItems.event[beeName] then
            if beeName == "Gummy" or beeName == "Vicious" then
              local resKey = (beeName == "Gummy") and "Gumdrops" or "Stinger"
              local resReq = (beeName == "Gummy") and 2500 or 250
              local resHave = (stats.Eggs and stats.Eggs[resKey]) or 0
              local col = (resHave >= resReq) and "#5aff5a" or "#ff6040"
              setProgressLabels(uiState, "Next item: " .. beeName .. " Bee", "Requirements:\n<font color=\"" .. col .. "\">" .. resHave .. "/" .. resReq .. " " .. getEggDisplayName(resKey) .. "</font>")
            else
              local pkg = { Category = "Eggs", Type = eggKey, Amount = 1 }
              local okCost, cost = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
              local reqLine = "<font color=\"#ff6040\">500x Ticket</font>"
              if okCost and type(cost) == "table" then
                local cEntry = cost[1] or cost
                if type(cEntry) == "table" and cEntry.Amount then
                  reqLine = "<font color=\"#ff6040\">" .. tostring(cEntry.Amount) .. "x " .. getEggDisplayName(cEntry.Type, cEntry.Category) .. "</font>"
                end
              end
              setProgressLabels(uiState, "Next item: " .. beeName .. " Bee Egg", "Requirements:\n" .. reqLine)
            end
            break
          end
        end
        return step.blocking == true
      end
      return false
    end

    for _, step in ipairs(route) do
      if type(step) == "table" and type(step.group) == "table" then
        if step.required_bees and beeCount < step.required_bees then
          if step.blocking then
            break
          end
        else
          for _, subStep in ipairs(step.group) do
            if previewStep(subStep) then
              break
            end
          end
        end
      else
        if previewStep(step) then
          break
        end
      end
    end

    syncProgressUI(uiState)
  end

  -- === Task: progression ===
  task_Progression = function(ctx)
    if Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Features.AutoProg and Atlas.Features.AutoProg.Tick then
      return Atlas.Features.AutoProg.Tick(ctx)
    end
    if not Atlas.Config.toys.prog then
      return
    end
    if nextWake and os.clock() < nextWake then
      return
    end
    nextWake = nil

    local okStats, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okStats or type(stats) ~= "table" then
      nextWake = os.clock() + 1
      return
    end

    ensureShopItemIndex()

    local bestOwned = {}
    local toBuyByShop = {}
    local configUpdates = {}
    local craftQueue = {}
    local eggWhitelist = {}
    local uiState = {
      nextText = "Next item: ?",
      reqText = "Requirements: ?",
      hiveSlotText = nil,
    }

    local route = Atlas.Config.toys.route
    if type(route) ~= "table" then
      route = Atlas.Data.ShopItems.default
    end

    for _, step in ipairs(route) do
      if ctx.cancelled then
        syncProgressUI(uiState)
        return true
      end
      if type(step) == "table" and type(step.group) == "table" then
        if step.required_bees and getBeeCount(stats) < step.required_bees then
          if step.blocking then
            break
          end
        else
          for _, subStep in ipairs(step.group) do
            if ctx.cancelled then
              syncProgressUI(uiState)
              return true
            end
            local res = processStep(ctx, subStep, stats, bestOwned, toBuyByShop, configUpdates, craftQueue, eggWhitelist, uiState)
            if res == "restart" then
              syncProgressUI(uiState)
              return true
            elseif res then
              break
            end
          end
        end
      else
        local res = processStep(ctx, step, stats, bestOwned, toBuyByShop, configUpdates, craftQueue, eggWhitelist, uiState)
        if res == "restart" then
          syncProgressUI(uiState)
          return true
        elseif res then
          break
        end
      end
    end

    syncProgressUI(uiState)

    for shopName, pkgList in pairs(toBuyByShop) do
      local pkg = pkgList[1]
      if pkg then
        Atlas.UI.Console.status(nil, "Buying", pkg.Type, "from", shopName)
        if travelToShop(ctx, shopName) then
          task.wait(0.25)
          if invokeItemPackage("Purchase", pkg) then
            task.wait(0.25)
            pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
            return true
          else
            Atlas.UI.Console.error("Failed to buy", pkg.Type, "from", shopName)
            nextWake = os.clock() + 3
            return
          end
        else
          if not (ctx and ctx.cancelled) then
            nextWake = os.clock() + 15
            return
          end
          return true
        end
      end
    end

    local equippedAcc = stats.EquippedAccessories or {}
    local aqToolsOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled == true and Atlas.Config.autoquest.tools == true)
    local hasActiveQuestTool = false
    if aqToolsOn and Atlas.State and Atlas.State.Quests then
      if type(Atlas.State.Quests.PrevCollector) == "string" and Atlas.State.Quests.PrevCollector ~= "" then
        hasActiveQuestTool = true
      elseif type(Atlas.State.Quests.list) == "table" then
        for _, qe in ipairs(Atlas.State.Quests.list) do
          if type(qe) == "table" and type(qe.Tool) == "string" and qe.Tool ~= "" then
            hasActiveQuestTool = true
            break
          end
        end
      end
    end
    local reqMaskActive = Atlas.State and type(Atlas.State.RequestedMask) == "string" and Atlas.State.RequestedMask ~= ""
    local defMaskCfg = Atlas.Config and Atlas.Config.convert and Atlas.Config.convert.defaultmask
    local honeyMaskActive = (Atlas.Config and Atlas.Config.convert and Atlas.Config.convert.honeymask == true and equippedAcc.Hat == "Honey Mask")
      or reqMaskActive
      or (type(defMaskCfg) == "string" and defMaskCfg ~= "" and equippedAcc.Hat == defMaskCfg)
    for category, bestIdx in pairs(bestOwned) do
      if bestIdx and bestIdx > 0 and category ~= "planters"
        and not (category == "tools" and hasActiveQuestTool)
        and not (category == "Hat" and honeyMaskActive) then
        local bestName = Atlas.Data.ShopItems.items[category] and Atlas.Data.ShopItems.items[category][bestIdx]
        if bestName then
          local alreadyEquipped = false
          if category == "tools" then
            alreadyEquipped = (stats.EquippedCollector == bestName)
          elseif category == "sprinklers" then
            alreadyEquipped = (stats.EquippedSprinkler == bestName)
          elseif category == "gliders" then
            alreadyEquipped = (stats.EquippedParachute == bestName)
          else
            alreadyEquipped = (equippedAcc[category] == bestName)
          end

          if not alreadyEquipped then
            local shopName = Atlas.Data.ShopItems.shopitems and Atlas.Data.ShopItems.shopitems[bestName]
            if shopName and canAccessShop(shopName, stats) then
              Atlas.UI.Console.status(nil, "Equiping", bestName)
              if not travelToShop(ctx, shopName) then
                if not (ctx and ctx.cancelled) then
                  nextWake = os.clock() + 15
                  return
                end
                return true
              end
              local equipCat
              if category == "tools" then
                equipCat = "Collector"
              elseif category == "sprinklers" then
                equipCat = "Sprinkler"
              elseif category == "gliders" then
                equipCat = "Parachute"
              else
                equipCat = "Accessory"
              end
              task.wait(0.25)
              if invokeItemPackage("Equip", { Type = bestName, Category = equipCat }) then
                task.wait(0.25)
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                return true
              else
                Atlas.UI.Console.error("Failed to equip", bestName)
                nextWake = os.clock() + 3
                return
              end
            end
          end
        end
      end
    end

    applyConfigUpdates(configUpdates)

    if processCraftQueue(ctx, stats, craftQueue) then
      return true
    end

    nextWake = os.clock() + 1
    return
  end
  Atlas.TaskManager:Add("progression", task_Progression, nil, "progression", { "passive" })

  -- === Task: hiddenstickers ===
  task_Hiddenstickers = function(ctx)
    if not (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement == "Tween") then
      local toggleEl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.hiddenstickers
      if toggleEl and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
        Atlas.UI.Controls.ToggleSwitch(toggleEl, false)
      end
      return
    end

    if type(fireclickdetector) ~= "function" then
      if not Atlas.State._noFireClickNotified then
        Atlas.State._noFireClickNotified = true
        if Atlas.UI and type(Atlas.UI.Notify) == "function" then
          pcall(Atlas.UI.Notify, "Hidden Stickers", "Auto Hidden Stickers requires fireclickdetector (unavailable on this executor)")
        end
      end
      Atlas.TaskManager.tasks.hiddenstickers = nil
      return
    end

    if Atlas.State and Atlas.State._nextHiddenStickerScan and os.clock() < Atlas.State._nextHiddenStickerScan then
      return
    end

    local hiddenList = Atlas.Modules and Atlas.Modules.HiddenStickers
    if type(hiddenList) ~= "table" then
      hiddenList = {}
    end
    if #hiddenList == 0 then
      local wsStickers = workspace and workspace:FindFirstChild("HiddenStickers")
      if wsStickers then
        local okCh, ch = pcall(wsStickers.GetChildren, wsStickers)
        if okCh and type(ch) == "table" then
          local fallbackList = {}
          for _, obj in ipairs(ch) do
            if obj and obj.Parent then
              local cd = obj:FindFirstChild("ClickDetector") or obj:FindFirstChildOfClass("ClickDetector")
              local posOk = pcall(function() return obj.Position ~= nil end)
              if cd and posOk then
                table.insert(fallbackList, { Part = obj, Type = obj.Name })
              end
            end
          end
          hiddenList = fallbackList
        end
      end
    end

    local hrp = Atlas.Player and Atlas.Player.HRP
    local char = Atlas.Player and Atlas.Player.Character
    if not (hrp and hrp.Position) then
      return
    end
    local hasSeeker = char ~= nil and char:FindFirstChild("Sticker-Seeker") ~= nil

    local stickerCooldown = Atlas.State._hiddenStickerCooldown
    if not stickerCooldown then
      stickerCooldown = setmetatable({}, { __mode = "k" })
      Atlas.State._hiddenStickerCooldown = stickerCooldown
    end

    local nowSticker = os.clock()
    local bestSticker = nil
    local bestDistSq = math.huge
    local skippedAny = false

    for _, sticker in ipairs(hiddenList) do
      if ctx and ctx.cancelled then
        return true
      end
      if type(sticker) == "table" then
        local cdKey = sticker.Part or sticker
        if stickerCooldown[cdKey] and nowSticker < stickerCooldown[cdKey] then
          skippedAny = true
        elseif sticker.Type == "Seeker" and not hasSeeker then
          skippedAny = true
        elseif sticker.Part and sticker.Part.Position and (typeof(sticker.Part) ~= "Instance" or sticker.Part.Parent ~= nil) then
          local pos = sticker.Part.Position
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if distSq < bestDistSq then
            bestSticker = sticker
            bestDistSq = distSq
          end
        end
      end
    end

    if bestSticker then
      Atlas.UI.Console.log("Found hidden sticker:", bestSticker.Type)
      local part = bestSticker.Part
      if not (part and part.Position and (typeof(part) ~= "Instance" or part.Parent ~= nil)) then
        return true
      end
      if Atlas.Movement.WalkTo(ctx, part.Position) then
        local clickStart = os.clock()
        local curHrp = Atlas.Player and Atlas.Player.HRP
        local cd = nil
        if part then
          local okCd, foundCd = pcall(function()
            if type(part.FindFirstChild) == "function" then
              return part:FindFirstChild("ClickDetector")
            end
            return part.ClickDetector
          end)
          if okCd then
            cd = foundCd
          end
        end
        if type(fireclickdetector) == "function" and cd and curHrp and curHrp.Position then
          pcall(Atlas.ClientStatCache, fireclickdetector, cd, (curHrp.Position - part.Position).Magnitude)
        end
        while not (ctx and ctx.cancelled) and part and part.Parent and (os.clock() - clickStart) < 1 do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if not (ctx and ctx.cancelled) and part and part.Parent then
          stickerCooldown[part or bestSticker] = os.clock() + 300
          return
        end
        return true
      else
        if not (ctx and ctx.cancelled) then
          stickerCooldown[part or bestSticker] = os.clock() + 300
          return
        end
        return true
      end
    elseif skippedAny then
      if Atlas.State then
        Atlas.State._nextHiddenStickerScan = os.clock() + 3
      end
      return
    else
      if Atlas.State then
        Atlas.State._nextHiddenStickerScan = nil
      end
      Atlas.TaskManager.tasks.hiddenstickers = nil
      return
    end
  end
  Atlas.TaskManager:Add("hiddenstickers", task_Hiddenstickers, nil, "hiddenstickers")
  return
end

function M.registerBadges(Atlas)
  local activeBadge = nil

  local TIER_NAMES = {
    "Cadet",
    "Hotshot",
    "Ace",
    "Master",
    "Grandmaster",
  }

  local function formatTierName(tier)
    local idx = (tonumber(tier) or 0) + 1
    return TIER_NAMES[idx] or ("Tier " .. tostring(idx))
  end

  local function claimReadyBadges()
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    local badgesMod = Atlas.Modules and Atlas.Modules.Badges
    local badgeEv = Atlas.Events and Atlas.Events.BadgeEvent
    if not (csc and csc.Get and badgesMod and badgesMod.GetSets and badgesMod.GetSetData and badgeEv and badgeEv.FireServer) then
      return
    end
    local okStats, stats = pcall(Atlas.ClientStatCache, csc.Get)
    if not okStats or type(stats) ~= "table" then
      return
    end
    local okSets, sets = pcall(Atlas.ClientStatCache, badgesMod.GetSets)
    if not okSets or type(sets) ~= "table" then
      return
    end
    for badgeKey in pairs(sets) do
      local okData, data = pcall(Atlas.ClientStatCache, badgesMod.GetSetData, badgeKey, stats)
      if okData and type(data) == "table" and data.NextTier and data.PercentProgress == 1 then
        Atlas.UI.Console.log("Claiming", data.TierName or badgeKey)
        pcall(badgeEv.FireServer, badgeEv, "Collect", badgeKey)
        task.wait(0.5)
      end
    end
  end

  Atlas.State.Timers.badgesclaim = function(enabled)
    if enabled == nil then
      enabled = Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.badgesclaim
    end
    if enabled then
      if Atlas.ThreadManager:Get("badges") then
        return
      end
      Atlas.ThreadManager:Add("badges", function()
        local cfg = Atlas.Config.autofarm
        local nextClaimAt = 0
        while Atlas.Services.RunService.Heartbeat:Wait() do
          if Atlas.UI and Atlas.UI.ScreenGui and not Atlas.UI.ScreenGui.Parent then
            break
          end
          local now = os.clock()
          if now >= nextClaimAt then
            local task1 = Atlas.TaskManager and Atlas.TaskManager.task1
            local rarePrio = Atlas.TaskManager and Atlas.TaskManager.priority and Atlas.TaskManager.priority.rare
            if cfg and cfg.enabled and Atlas.State.IsRunning and task1 and rarePrio and rarePrio < task1.priority then
              nextClaimAt = now + 20
              claimReadyBadges()
            end
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("badges")
  end

  Atlas.State.Timers.badges = function()
    activeBadge = nil
    Atlas.TaskManager:Cancel("badges", Atlas.Config.autofarm.badges, Atlas.TaskManager.task1, "cancelled", true)
  end

  local function isBadgeFieldBlockedByBoss(fieldName)
    if fieldName == "Coconut Field" and Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" and Atlas.Features.IsMonsterReady("CoconutCrab") then
      return true
    end
    if fieldName == "Stump Field" and Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" and Atlas.Features.IsMonsterReady("StumpSnail") then
      return true
    end
    if fieldName == "Mountain Top Field" and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo then
      return true
    end
    return false
  end

  local function fieldToBadgeName(fieldName)
    return (string.gsub(string.gsub(string.gsub(fieldName, " Field", ""), " Patch", ""), " Forest", ""))
  end

  local function pickBadgeField(ctx, stats)
    local badgesMod = Atlas.Modules and Atlas.Modules.Badges
    if not (badgesMod and badgesMod.GetSetData) then
      return
    end
    if type(stats) ~= "table" then
      local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
      if not (csc and csc.Get) then
        return
      end
      local okS, fetched = pcall(Atlas.ClientStatCache, csc.Get)
      if not okS or type(fetched) ~= "table" then
        return
      end
      stats = fetched
    end

    local fieldTokens = Atlas.State and Atlas.State.FieldTokens
    if type(fieldTokens) ~= "table" then
      return
    end

    local cfg = Atlas.Config.autofarm or {}
    local blacklist = cfg.badgesbl
    local priorityMode = cfg.badgesp

    local best = nil
    local bestGoal = 0
    local bestCurrent = 0
    local skippedByBoss = false

    for fieldName in pairs(fieldTokens) do
      if ctx and ctx.cancelled then
        return true
      end
      if not (blacklist and blacklist[fieldName]) then
        local badgeName = fieldToBadgeName(fieldName)
        if isBadgeFieldBlockedByBoss(fieldName) then
          local okB, bData = pcall(Atlas.ClientStatCache, badgesMod.GetSetData, badgeName, stats)
          if not okB or type(bData) ~= "table" or ((bData.PercentProgress or 0) < 1 and (bData.LastTier or 0) < 5) then
            skippedByBoss = true
          end
        else
          local okData, data = pcall(Atlas.ClientStatCache, badgesMod.GetSetData, badgeName, stats)
          if okData and type(data) == "table" and type(data.PercentProgress) == "number" and data.PercentProgress < 1 then
            local tier = tonumber(data.LastTier) or 0
            local goal = tonumber(data.GoalAmount) or 0
            local current = tonumber(data.CurrentAmount) or 0
            local take = false
            if not best then
              take = true
            elseif priorityMode == "Highest Level" then
              take = tier > best.tier
            elseif priorityMode == "Lowest Level" then
              take = tier < best.tier
            elseif priorityMode == "Lowest Pollen Needed" then
              take = (goal - current) < (bestGoal - bestCurrent)
            end
            if take then
              best = {
                tier = tier,
                progress = data.PercentProgress,
                field = fieldName,
                name = badgeName,
              }
              bestGoal = goal
              bestCurrent = current
            end
          end
        end
      end
    end

    if best then
      activeBadge = best
      if activeBadge.field ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(activeBadge.field, true)
      end
      Atlas.UI.Console.status(
        true,
        "Farming",
        formatTierName(activeBadge.tier),
        activeBadge.name,
        "Badge",
        "(" .. math.floor((activeBadge.progress or 0) * 1000) / 10 .. "%)"
      )
      activeBadge.time = os.clock()
      return "farm"
    end

    if not skippedByBoss and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.badges then
      Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.farming.badges, false)
    end
    return
  end

  -- === Task: badges ===
  local function task_Badges(ctx)
    local cachedStats = nil
    if activeBadge and isBadgeFieldBlockedByBoss(activeBadge.field) then
      activeBadge = nil
    end
    if activeBadge and (os.clock() - (activeBadge.time or 0)) > 0.25 then
      local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
      local badgesMod = Atlas.Modules and Atlas.Modules.Badges
      if csc and csc.Get and badgesMod and badgesMod.GetSetData then
        local okS, st = pcall(Atlas.ClientStatCache, csc.Get)
        if okS and type(st) == "table" then
          cachedStats = st
          local okD, data = pcall(Atlas.ClientStatCache, badgesMod.GetSetData, activeBadge.name, cachedStats)
          if okD and type(data) == "table" and type(data.PercentProgress) == "number" and data.PercentProgress < 1 then
            local curTier = tonumber(data.LastTier) or 0
            if curTier ~= activeBadge.tier then
              activeBadge = nil
            else
              activeBadge.time = os.clock()
              activeBadge.progress = data.PercentProgress
            end
          else
            activeBadge = nil
          end
        end
      else
        activeBadge = nil
      end
    end

    if activeBadge then
      if activeBadge.field ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(activeBadge.field, true)
      end
      Atlas.UI.Console.status(
        true,
        "Farming",
        formatTierName(activeBadge.tier),
        activeBadge.name,
        "Badge",
        "(" .. math.floor((activeBadge.progress or 0) * 1000) / 10 .. "%)"
      )
      return "farm"
    end
    return pickBadgeField(ctx, cachedStats)
  end

  Atlas.TaskManager:Add("badges", task_Badges, nil, "badges")
  return
end

return M
