-- ============================================================================
-- Atlas BSS :: features/toys.lua
-- Rare tokens, field boosters, dispensers, memory matches, Dapper shop, nectar condenser, sticker stacker & Wind Shrine
-- ============================================================================

local M = {}

local NECTAR_NAMES = {
  "Comforting",
  "Motivating",
  "Satisfying",
  "Refreshing",
  "Invigorating",
}

local BOOSTER_FIELDS = {
  ["Field Booster"] = {
    ["Sunflower Field"] = true,
    ["Dandelion Field"] = true,
    ["Spider Field"] = true,
    ["Clover Field"] = true,
    ["Pineapple Patch"] = true,
    ["Pumpkin Patch"] = true,
    ["Cactus Field"] = true,
  },
  ["Blue Field Booster"] = {
    ["Blue Flower Field"] = true,
    ["Bamboo Field"] = true,
    ["Pine Tree Forest"] = true,
    ["Stump Field"] = true,
  },
  ["Red Field Booster"] = {
    ["Mushroom Field"] = true,
    ["Strawberry Field"] = true,
    ["Rose Field"] = true,
    ["Pepper Patch"] = true,
  },
}

local TOY_BEE_REQS = {
  Samovar = 10,
  ["Snow Machine"] = 10,
  ["Treat Dispenser"] = 10,
  ["Memory Match"] = 10,
  ["Sprout Summoner"] = 15,
  ["Mythic Meteor Shower"] = 15,
  ["Mega Memory Match"] = 15,
  ["Beesmas Feast"] = 15,
  ["Strawberry Dispenser"] = 15,
  ["Honeyday Candles"] = 15,
  ["Red Field Booster"] = 15,
  ["Free Royal Jelly Dispenser"] = 15,
  ["Glue Dispenser"] = 20,
  ["Free Ant Pass Dispenser"] = 20,
  ["Ant Pass Dispenser"] = 20,
  ["Gummy Beacon"] = 20,
  ["Sticker Printer"] = 25,
  ["Field Booster"] = 25,
  ["Robo Pass Dispenser"] = 25,
  ["Onett's Lid Art"] = 30,
  ["Night Memory Match"] = 30,
  ["Free Robo Pass Dispenser"] = 30,
  ["Extreme Memory Match"] = 35,
  ["Coconut Dispenser"] = 35,
}

local LOOT_DROP_TOYS = {
  ["Honey Wreath"] = true,
  ["Beesmas Feast"] = true,
  ["Honeyday Candles"] = true,
  Samovar = true,
  Stockings = true,
  ["Onett's Lid Art"] = true,
}

local function isInGummyLair(Atlas)
  local hrp = Atlas.Player and Atlas.Player.HRP
  local gPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.GummyBearShop
  if hrp and gPos then
    return (hrp.Position - gPos).Magnitude < 500
  end
  return false
end

local function isScreenGuiAlive(Atlas)
  return Atlas.UI ~= nil and Atlas.UI.ScreenGui ~= nil and Atlas.UI.ScreenGui.Parent ~= nil
end

local function getToyPlatformPos(toyName)
  local toys = workspace and workspace:FindFirstChild("Toys")
  local toy = toys and toys:FindFirstChild(toyName)
  local plat = toy and toy:FindFirstChild("Platform")
  return toy, plat and plat.Position or nil
end

local function safeStatCall(Atlas, fn, ...)
  if type(fn) ~= "function" then
    return false, nil
  end
  return pcall(Atlas.ClientStatCache, fn, ...)
end

function M.registerRare(Atlas)
  -- === Task: rare ===
  local task_Rare = function(ctx)
    if not (Atlas.Config and Atlas.Config.detected and Atlas.Config.detected.tprare) then
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.rare = nil
      end
      return
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp or isInGummyLair(Atlas) then
      return
    end
    local rareMap = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.rare
    if type(rareMap) ~= "table" then
      return
    end
    local bestPos, bestDistSq = nil, nil
    for _, pos in pairs(rareMap) do
      if ctx.cancelled then
        return true
      end
      if pos then
        local dx = pos.X - hrp.Position.X
        local dz = pos.Z - hrp.Position.Z
        local dSq = dx * dx + dz * dz
        if not bestPos or dSq < bestDistSq then
          bestPos = pos
          bestDistSq = dSq
        end
      end
    end
    if bestPos then
      hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
      hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
      hrp.CFrame = CFrame.new(bestPos + Vector3.new(0, 2, 0))
      local startClock = os.clock()
      while not ctx.cancelled and os.clock() - startClock < 1 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      return true
    end
    return
  end
  Atlas.TaskManager:Add("rare", task_Rare, nil, "rare")
end

function M.registerBoosters(Atlas)
  local _R = Atlas._R
  if not (Atlas.TaskManager and Atlas.TaskManager.priority and Atlas.TaskManager.priority.rare) then
    M.registerRare(Atlas)
  end

  local _nextBoostCheck = nil

  local function waitBoostChange(ctx, prevBoosts)
    local startClock = os.clock()
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    local getInfo = buffTile and buffTile.GetBuffInfo
    if type(getInfo) ~= "function" then
      return
    end
    while not (ctx and ctx.cancelled) and os.clock() - startClock < 5 and Atlas.Services.RunService.Heartbeat:Wait() do
      for fieldName in pairs(Atlas.State.FieldTokens or {}) do
        local prev = prevBoosts[fieldName]
        local ok, startTs, stacks = safeStatCall(Atlas, getInfo, fieldName .. " Boost")
        if ok and stacks then
          if not prev or (type(startTs) == "number" and type(prev.start) == "number" and prev.start < startTs) then
            return true
          end
        end
      end
    end
    return
  end

  local function hasItem(stats, displayName)
    local eggs = type(stats) == "table" and stats.Eggs
    if type(eggs) ~= "table" then
      return false
    end
    local count = eggs[string.gsub(displayName, " ", "")]
    return type(count) == "number" and count > 0
  end

  local function cooldownElapsed(timesTbl, key, minSec)
    if type(timesTbl) ~= "table" then
      return true
    end
    local lastTs = timesTbl[key]
    if type(lastTs) ~= "number" then
      return true
    end
    return os.time() - lastTs > minSec
  end

  local function getBoostBarScale(fieldName)
    if not fieldName then
      return 0
    end
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    if not (buffTile and type(buffTile.GetBuffTile) == "function") then
      return 0
    end
    local ok, tile = safeStatCall(Atlas, buffTile.GetBuffTile, fieldName .. " Boost")
    local bg = ok and tile and tile.Obj and tile.Obj:FindFirstChild("BG")
    local bar = bg and bg:FindFirstChild("Bar")
    if bar and bar.Size and bar.Size.Y and type(bar.Size.Y.Scale) == "number" then
      return bar.Size.Y.Scale
    end
    return 0
  end

  local function runBoosters(ctx, checkOnly, fromRbc, targetFieldOverride)
    local rbcCfg = Atlas.Config and Atlas.Config.rbc
    if not fromRbc then
      if rbcCfg and rbcCfg.enabled and Atlas.Features.CheckRBCStart and Atlas.Features.CheckRBCStart() then
        _nextBoostCheck = os.clock() + 1
        return
      end
      if rbcCfg and rbcCfg.enabled and rbcCfg.boosters and rbcCfg.boostersrbc then
        _nextBoostCheck = os.clock() + 2
        return
      end
    end

    local bCfg = Atlas.Config.boosters
    if type(bCfg) ~= "table" or type(bCfg.allowed) ~= "table" or (not fromRbc and not bCfg.enabled) then
      _nextBoostCheck = os.clock() + 1
      return
    end

    local activeCandidates = {}
    local allBoosts = {}
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    local getInfo = buffTile and buffTile.GetBuffInfo
    local fieldsBl = type(bCfg.fieldsbl) == "table" and bCfg.fieldsbl or nil

    if type(getInfo) == "function" then
      for fieldName in pairs(Atlas.State.FieldTokens or {}) do
        local ok, startTs, stacks = safeStatCall(Atlas, getInfo, fieldName .. " Boost")
        if ok and startTs then
          allBoosts[fieldName] = { combo = stacks, start = startTs }
          if not (fieldsBl and fieldsBl[fieldName]) then
            table.insert(activeCandidates, { field = fieldName, combo = stacks, start = startTs })
          end
        end
      end
    end

    if #activeCandidates > 1 and type(Atlas.Features.PickBestField) == "function" then
      table.sort(activeCandidates, Atlas.Features.PickBestField)
    end
    local overrideField = (type(targetFieldOverride) == "string" and targetFieldOverride ~= "") and targetFieldOverride or nil
    local best = activeCandidates[1]
    if overrideField then
      local ovBoost = allBoosts[overrideField]
      best = ovBoost and { field = overrideField, combo = ovBoost.combo, start = ovBoost.start } or nil
    end
    local wanted = tonumber(bCfg.wanted) or 1
    local needed = best and (wanted - (tonumber(best.combo) or 0)) or wanted

    local allowLoaded = bCfg.allowed["Loaded Dice"]
    local allowSmooth = bCfg.allowed["Smooth Dice"]
    local allowField = bCfg.allowed["Field Dice"]
    local allowGlitter = bCfg.allowed.Glitter

    -- Phase A: Free Field Boosters (Field Booster / Blue / Red)
    if needed > 0 and not (best and needed >= wanted) then
      local readyBoosters = {}
      local hasReadyBooster = false
      local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
      local gates = Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates
      for _, bName in ipairs({ "Field Booster", "Blue Field Booster", "Red Field Booster" }) do
        if bCfg.allowed[bName] then
          local meetsBees = true
          if bName == "Field Booster" and beeCount < 25 then
            meetsBees = false
          elseif bName == "Blue Field Booster" and not (gates and gates.BlueHQ) then
            meetsBees = false
          elseif bName == "Red Field Booster" and (beeCount < 15 or not (gates and gates.RedHQ)) then
            meetsBees = false
          end
          if meetsBees then
            local canUseField = false
            local matchField = overrideField or (best and best.field)
            if matchField then
              canUseField = (BOOSTER_FIELDS[bName][matchField] == true)
            else
              for fName in pairs(BOOSTER_FIELDS[bName]) do
                if not (fieldsBl and fieldsBl[fName]) then
                  canUseField = true
                  break
                end
              end
            end
            if canUseField then
              local toyObj, platPos = getToyPlatformPos(bName)
              if toyObj and platPos then
                local okBtn, text, color = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
                if okBtn and text and color ~= "Red" then
                  readyBoosters[bName] = platPos
                  hasReadyBooster = true
                end
              end
            end
          end
        end
      end

      if hasReadyBooster then
        if checkOnly then
          _nextBoostCheck = os.clock() + 30
          Atlas.TaskManager.tasks.boostersmaintain = true
          Atlas.TaskManager:Cancel("boostersmaintain", true, Atlas.TaskManager.task1, "cancelled")
          return
        end
        local hrp = Atlas.Player and Atlas.Player.HRP
        if not hrp then
          return
        end
        local closestName, closestDist = nil, nil
        for bName, pos in pairs(readyBoosters) do
          local dist = nil
          if Atlas.Config.vars.movement == "Tween" then
            dist = (hrp.Position - pos).Magnitude
          elseif type(_R[114]) == "function" then
            local wps = _R[114](ctx, hrp.Position, pos, Atlas.Config.vars.cannon)
            if type(wps) == "table" then
              dist = 0
              local prevPos = hrp.Position
              for _, wp in ipairs(wps) do
                dist = dist + (wp.Position - prevPos).Magnitude
                prevPos = wp.Position
              end
            end
          end
          if dist and (not closestDist or dist < closestDist) then
            closestDist = dist
            closestName = bName
          end
        end
        if closestName then
          local _, platPos = getToyPlatformPos(closestName)
          if platPos then
            local doRes = Atlas.Features.DoToy(ctx, { Name = closestName, Position = platPos })
            if doRes == true then
              return true
            elseif doRes == "failed" or doRes == "skip" then
              _nextBoostCheck = os.clock() + 30
              return
            end
            waitBoostChange(ctx, allBoosts)
            return true
          end
        end
        return true
      end
    end

    -- Phase B: Consumable Boosters (Loaded Dice / Smooth Dice / Field Dice / Glitter)
    local okStats, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okStats or type(stats) ~= "table" then
      _nextBoostCheck = os.clock() + 1
      return
    end
    local activeTimes = type(stats.PlayerActiveTimes) == "table" and stats.PlayerActiveTimes or {}
    local toyTimes = type(stats.ToyTimes) == "table" and stats.ToyTimes or {}
    local targetField = overrideField or (best and best.field) or (Atlas.Config.autofarm and Atlas.Config.autofarm.field1)

    local lastSource = nil
    if best then
      local bestTs = nil
      for _, src in ipairs({
        "Field Booster",
        "Blue Field Booster",
        "Red Field Booster",
        "Loaded Dice",
        "Smooth Dice",
        "Field Dice",
        "Glitter",
      }) do
        local isBooster = string.find(src, "Booster", 1, true) ~= nil
        local ts = isBooster and toyTimes[src] or activeTimes[src]
        if type(ts) == "number" and type(best.start) == "number" then
          local threshold = isBooster and 4 or 1
          if math.abs(best.start - ts) < threshold then
            if not bestTs or bestTs < ts then
              bestTs = ts
              lastSource = src
            end
          end
        end
      end
    end

    local isLastDice = (lastSource == "Field Dice" or lastSource == "Smooth Dice" or lastSource == "Loaded Dice")
    local chosenItem = nil

    if needed <= 0 and best and (allowField or allowGlitter) then
      local scale = getBoostBarScale(best.field)
      local minsLeft = scale * 15
      local secsLeft = minsLeft * 60
      local diceTime = tonumber(bCfg.dicetime) or 90
      if allowGlitter and isLastDice and cooldownElapsed(activeTimes, "Glitter", 905) and hasItem(stats, "Glitter") then
        if allowLoaded or allowSmooth then
          if minsLeft < 0.5 then
            chosenItem = "Glitter"
          end
        elseif secsLeft < diceTime then
          chosenItem = "Glitter"
        end
      else
        local canFieldDice = allowField and cooldownElapsed(activeTimes, "Field Dice", 1) and hasItem(stats, "Field Dice")
        local fieldDiceWindow = false
        if canFieldDice then
          if not allowLoaded and not allowSmooth and scale < 0.3 and secsLeft > diceTime then
            fieldDiceWindow = true
          elseif minsLeft < 2 and minsLeft > 0.5 then
            fieldDiceWindow = true
          end
        end
        if fieldDiceWindow and (not isLastDice or cooldownElapsed(activeTimes, "Field Dice", 720)) then
          chosenItem = "Field Dice"
        elseif allowGlitter and cooldownElapsed(activeTimes, "Glitter", 905) and hasItem(stats, "Glitter") and (allowSmooth or allowLoaded) and minsLeft < 0.5 then
          chosenItem = "Glitter"
        elseif allowField and canFieldDice and not allowLoaded and minsLeft < 0.5 and cooldownElapsed(activeTimes, "Field Dice", 720) then
          chosenItem = "Field Dice"
        end
      end
    elseif needed > 0 then
      local blockedByRequired = bCfg.required and needed >= wanted
      if not blockedByRequired then
        if allowLoaded and not allowSmooth and not allowField and not allowGlitter
          and wanted <= 3 and cooldownElapsed(activeTimes, "Loaded Dice", 2) and hasItem(stats, "Loaded Dice") then
          chosenItem = "Loaded Dice"
        elseif allowSmooth and not allowLoaded and not allowField and not allowGlitter
          and wanted <= 2 and cooldownElapsed(activeTimes, "Smooth Dice", 2) and hasItem(stats, "Smooth Dice") then
          chosenItem = "Smooth Dice"
        else
          local loadedReady = allowLoaded and needed >= 3 and cooldownElapsed(activeTimes, "Loaded Dice", 2) and hasItem(stats, "Loaded Dice")
            and (not isLastDice or (cooldownElapsed(activeTimes, "Field Dice", 720) and cooldownElapsed(activeTimes, "Smooth Dice", 780) and cooldownElapsed(activeTimes, "Loaded Dice", 780)))
          local smoothReady = allowSmooth and needed >= 2 and cooldownElapsed(activeTimes, "Smooth Dice", 2) and hasItem(stats, "Smooth Dice")
            and (not isLastDice or (cooldownElapsed(activeTimes, "Field Dice", 720) and cooldownElapsed(activeTimes, "Smooth Dice", 780) and cooldownElapsed(activeTimes, "Loaded Dice", 780)))
          local glitterReady = allowGlitter and cooldownElapsed(activeTimes, "Glitter", 905) and hasItem(stats, "Glitter")
            and cooldownElapsed(activeTimes, "Field Dice", 1)
            and cooldownElapsed(activeTimes, "Smooth Dice", 120)
            and cooldownElapsed(activeTimes, "Loaded Dice", 120)
          local fieldDiceReady = allowField and cooldownElapsed(activeTimes, "Field Dice", 1) and hasItem(stats, "Field Dice")
            and (not isLastDice or (cooldownElapsed(activeTimes, "Field Dice", 720) and cooldownElapsed(activeTimes, "Smooth Dice", 780) and cooldownElapsed(activeTimes, "Loaded Dice", 780)))

          if loadedReady then
            chosenItem = "Loaded Dice"
          elseif smoothReady then
            chosenItem = "Smooth Dice"
          elseif glitterReady then
            chosenItem = "Glitter"
          elseif fieldDiceReady then
            chosenItem = "Field Dice"
          elseif allowField and not allowSmooth and not allowGlitter and not allowLoaded
            and cooldownElapsed(activeTimes, "Field Dice", 1) and hasItem(stats, "Field Dice")
            and (wanted == 1 or (best and getBoostBarScale(best.field) < 0.3)) then
            chosenItem = "Field Dice"
          end
        end
      end
    end

    if chosenItem then
      if checkOnly then
        if chosenItem == "Glitter" or chosenItem == "Loaded Dice" then
          _nextBoostCheck = os.clock() + 30
          Atlas.TaskManager.tasks.boostersmaintain = true
          Atlas.TaskManager:Cancel("boostersmaintain", true, Atlas.TaskManager.task1, "cancelled")
          return
        end
        Atlas.Events.PlayerActivesCommand:FireServer({ Name = chosenItem })
        activeTimes[chosenItem] = os.time()
        waitBoostChange(nil, allBoosts)
        return true
      end

      if chosenItem == "Glitter" or chosenItem == "Loaded Dice" then
        if not targetField then
          _nextBoostCheck = os.clock() + 15
          return
        end
        Atlas.UI.Console.status(nil, "Using", chosenItem, "for", targetField, "boost")
        if Atlas.Movement.GetFieldAtPos then
          Atlas.Movement.GetFieldAtPos(targetField)
        end
        if isInGummyLair(Atlas) and not Atlas.Movement.TalkToNPC(ctx) then
          if ctx and ctx.cancelled then return true end
          _nextBoostCheck = os.clock() + 30
          return
        end
        local hrp = Atlas.Player and Atlas.Player.HRP
        local curF = hrp and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(hrp.Position)
        if curF ~= targetField then
          local arrived = false
          if Atlas.Config.vars.movement == "Tween" then
            arrived = Atlas.Movement.TweenTo(ctx, Atlas.State.CurrentFieldPos) == true
          elseif Atlas.Config.vars.movement == "Walk" then
            arrived = Atlas.Movement.FindPath(ctx, Atlas.State.CurrentFieldPos, targetField) == true
          end
          hrp = Atlas.Player and Atlas.Player.HRP
          if not arrived or not hrp or Atlas.Movement.RawHelper(hrp.Position) ~= targetField then
            if ctx and ctx.cancelled then return true end
            _nextBoostCheck = os.clock() + 30
            return
          end
        end
      else
        Atlas.UI.Console.status(nil, "Using", chosenItem)
      end

      Atlas.Events.PlayerActivesCommand:FireServer({ Name = chosenItem })
      activeTimes[chosenItem] = os.time()
      waitBoostChange(ctx, allBoosts)
      return true
    end

    _nextBoostCheck = os.clock() + 1
    return
  end

  Atlas.State.Timers.boosters = function()
    _nextBoostCheck = nil
    local enabled = (Atlas.Config and Atlas.Config.boosters and Atlas.Config.boosters.enabled) or false
    local rbcBoost = (Atlas.Config and Atlas.Config.rbc and Atlas.Config.rbc.enabled and Atlas.Config.rbc.boosters) or false
    Atlas.TaskManager:Cancel("boostersmaintain", enabled or rbcBoost, Atlas.TaskManager.task1, "cancelled", true)
    Atlas.TaskManager:Cancel("boostedfield", enabled, Atlas.TaskManager.task1, "cancelled", true)
    if enabled then
      if Atlas.ThreadManager:Get("boosters") then
        return
      end
      Atlas.ThreadManager:Add("boosters", function()
        local afCfg = Atlas.Config.autofarm
        local bCfg = Atlas.Config.boosters
        local tCfg = Atlas.Config.toys
        while isScreenGuiAlive(Atlas) and Atlas.Services.RunService.Heartbeat:Wait() do
          if not _nextBoostCheck or os.clock() > _nextBoostCheck then
            if afCfg.enabled
              and Atlas.State.IsRunning
              and tCfg.enabled
              and bCfg.enabled
              and bCfg.allowed
              and Atlas.TaskManager.task1
              and Atlas.TaskManager.priority.boostersmaintain < Atlas.TaskManager.task1.priority
              and not (Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25)) then
              runBoosters(nil, true, false)
            end
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("boosters")
    return
  end

  -- === Task: boostersmaintain ===
  local task_BoostersMaintain = function(ctx, fromRbc, targetFieldOverride)
    local allowRbc = (fromRbc == true and Atlas.Config.rbc and Atlas.Config.rbc.boosters == true)
    local allowNormal = (Atlas.Config.toys.enabled and Atlas.Config.boosters and Atlas.Config.boosters.enabled)
    if (allowNormal or allowRbc) and Atlas.Config.boosters and Atlas.Config.boosters.allowed then
      if runBoosters(ctx, false, fromRbc == true, targetFieldOverride) then
        return true
      end
      Atlas.TaskManager.tasks.boostersmaintain = nil
      _nextBoostCheck = nil
      return
    end
    Atlas.TaskManager.tasks.boostersmaintain = nil
    return
  end
  Atlas.TaskManager:Add("boostersmaintain", task_BoostersMaintain, nil, "boostersmaintain")
  return
end

function M.registerToysAndShrine(Atlas)
  local _R = Atlas._R

  local _enabledToys = {}
  local _savedToys = {}
  local _nextToysCheck = nil
  local _nextWealthClockCheck = nil
  local _toyFailCooldown = {}
  local _toyFailStreak = {}
  local TOY_FAIL_BACKOFF = { 60, 180, 300 }

  local function markToyFailed(toyName)
    if type(toyName) ~= "string" then
      return 60
    end
    local streak = (_toyFailStreak[toyName] or 0) + 1
    _toyFailStreak[toyName] = streak
    local waitSec = TOY_FAIL_BACKOFF[math.min(streak, #TOY_FAIL_BACKOFF)] or 300
    _toyFailCooldown[toyName] = os.clock() + waitSec
    return waitSec
  end

  local function markToySucceeded(toyName)
    if type(toyName) ~= "string" then
      return
    end
    _toyFailStreak[toyName] = nil
    _toyFailCooldown[toyName] = nil
  end

  local function canAccessToy(toyName)
    local beeReq = TOY_BEE_REQS[toyName]
    local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
    if beeReq and beeCount < beeReq then
      return false
    end
    if toyName == "Coconut Dispenser" and Atlas.Features.IsMonsterReady and Atlas.Features.IsMonsterReady("CoconutCrab") then
      return false
    end
    if toyName == "Night Memory Match" then
      local ct = Atlas.Services and Atlas.Services.Lighting and Atlas.Services.Lighting.ClockTime
      if type(ct) == "number" and ct > 5 and ct < 19 then
        return false
      end
    end
    if toyName == "Mythic Meteor Shower" or toyName == "Free Royal Jelly Dispenser" or toyName == "Gummy Beacon" then
      if Atlas.Config.vars.movement ~= "Tween" then
        if not (Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))) then
          return false
        end
      end
    end
    local gates = Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates
    if toyName == "Strawberry Dispenser" or toyName == "Honeyday Candles" or toyName == "Red Field Booster" then
      if not (gates and gates.RedHQ) then
        return false
      end
    end
    if toyName == "Blueberry Dispenser" or toyName == "Blue Field Booster" then
      if not (gates and gates.BlueHQ) then
        return false
      end
    end
    if toyName == "Mega Memory Match" then
      if not (gates and gates.BadgeGuild) then
        return false
      end
    end
    return true
  end

  local function findPrinterEgg(stats)
    local printerEggs = Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.printereggs
    if type(printerEggs) ~= "table" or type(stats) ~= "table" or type(stats.Eggs) ~= "table" then
      return nil
    end
    for eggName in pairs(printerEggs) do
      local key = string.gsub(string.gsub(tostring(eggName), " Egg", ""), " ", "")
      local amt = stats.Eggs[key]
      if type(amt) == "number" and amt > 0 then
        return eggName
      end
    end
    return nil
  end

  local function countActiveSprouts()
    local c = 0
    for _ in pairs((Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout) or {}) do
      c = c + 1
    end
    return c
  end

  local function getToyRemainingCooldown(stats, toyName, toyInfo)
    if type(stats) ~= "table" or type(toyInfo) ~= "table" then
      return nil
    end
    local cd = toyInfo[1]
    local playCd = toyInfo[2]
    if playCd then
      local lastPlay = (type(stats.ToyPlaytimes) == "table") and stats.ToyPlaytimes[toyName] or nil
      if lastPlay == nil and toyName == "Gingerbread House" and type(stats.SystemTimes) == "table" then
        lastPlay = stats.SystemTimes.GingerbreadPlaytime
      end
      if type(lastPlay) == "number" then
        local okP, totalPlay = safeStatCall(Atlas, Atlas.Modules.StatTools.GetTotalPlaytime, stats, true)
        local curPlay = (okP and type(totalPlay) == "number") and totalPlay or 0
        local elapsed = curPlay - lastPlay
        if elapsed < playCd then
          return playCd - elapsed
        end
      end
    elseif cd then
      local lastTs = nil
      if toyName == "Sticker Printer" then
        lastTs = type(stats.SystemTimes) == "table" and stats.SystemTimes.StickerPrinter or nil
      else
        lastTs = type(stats.ToyTimes) == "table" and stats.ToyTimes[toyName] or nil
      end
      if type(lastTs) == "number" then
        local elapsed = os.time() - lastTs
        if elapsed < cd then
          return cd - elapsed
        end
      end
    end
    return nil
  end

  local function pickNextRouteStop(ctx, fromPos, remainingMap, distMatrix, prevStopName)
    local bestName, bestPos, bestWps, bestDist = nil, nil, nil, nil
    for tName, tPos in pairs(remainingMap) do
      if ctx.cancelled then
        return nil
      end
      local targetPos = tPos
      if tName == "Glue Dispenser" then
        local _, gummyPos = getToyPlatformPos("Gummy Bee Claimer")
        if gummyPos then
          targetPos = gummyPos
        end
      end
      local dist, wps = nil, nil
      if Atlas.Config.vars.movement == "Tween" then
        dist = (fromPos - targetPos).Magnitude
      elseif prevStopName and type(distMatrix) == "table" and type(distMatrix[prevStopName]) == "table" and distMatrix[prevStopName][tName] then
        dist = distMatrix[prevStopName][tName]
      elseif type(_R[114]) == "function" then
        wps = _R[114](ctx, fromPos, targetPos, Atlas.Config.vars.cannon)
        if ctx.cancelled then
          return nil
        end
        if type(wps) == "table" then
          dist = 0
          local pPrev = fromPos
          for _, wp in ipairs(wps) do
            dist = dist + (wp.Position - pPrev).Magnitude
            pPrev = wp.Position
          end
        end
      end
      if dist and (not bestDist or dist < bestDist) then
        bestDist = dist
        bestName = tName
        bestPos = tPos
        bestWps = wps
      end
    end
    return bestName, bestPos, bestWps
  end

  local function buildToyRoute(ctx, readyMap)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return nil
    end
    local route = {}
    local curPos = hrp.Position
    local distMatrix = nil
    if Atlas.Config.vars.movement == "Walk" and type(_R[116]) == "table" then
      local useCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
      if useCannon and Atlas.Config.vars.jumpshortcuts then
        distMatrix = _R[116].Both
      elseif useCannon then
        distMatrix = _R[116].Cannon
      elseif Atlas.Config.vars.jumpshortcuts then
        distMatrix = _R[116].Jump
      else
        distMatrix = _R[116].Default
      end
    end

    local prevStop = nil
    if readyMap["Night Memory Match"] then
      local _, nmmPos = getToyPlatformPos("Night Memory Match")
      if nmmPos then
        curPos = nmmPos
        readyMap["Night Memory Match"] = nil
        table.insert(route, { Name = "Night Memory Match", Position = nmmPos })
        prevStop = "Night Memory Match"
      else
        readyMap["Night Memory Match"] = nil
      end
    end

    while next(readyMap) do
      if ctx.cancelled then
        return nil
      end
      local stopName, stopPos, wps = pickNextRouteStop(ctx, curPos, readyMap, distMatrix, prevStop)
      if not stopName then
        return #route > 0 and route or nil
      end
      if stopName == "Glue Dispenser" then
        local sp = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
        curPos = (sp and sp.Value and sp.Value.Position) or stopPos
      else
        curPos = stopPos
      end
      readyMap[stopName] = nil
      table.insert(route, { Name = stopName, Waypoints = wps, Position = stopPos })
      prevStop = stopName
    end
    return route
  end

  local function collectReadyToys(stats)
    local readyMap = {}
    local hasReady = false
    local minWait = nil
    local function pushWait(sec)
      if type(sec) == "number" and sec > 0 then
        minWait = minWait and math.min(minWait, sec) or sec
      end
    end

    local nowToy = os.clock()
    for tName, tInfo in pairs(_enabledToys) do
      local failUntil = _toyFailCooldown[tName]
      if failUntil and nowToy >= failUntil then
        _toyFailCooldown[tName] = nil
        failUntil = nil
      end
      local rem = (not failUntil) and getToyRemainingCooldown(stats, tName, tInfo) or nil
      if failUntil then
        pushWait(failUntil - nowToy)
      elseif rem then
        pushWait(rem)
      elseif tName == "Glue Dispenser" and (tonumber(stats.Eggs and stats.Eggs.Gumdrops) or 0) <= 0 then
        pushWait(30)
      elseif tName == "Sticker Printer" and not findPrinterEgg(stats) then
        pushWait(30)
      elseif not canAccessToy(tName) then
        pushWait(300)
      elseif tInfo[3] and not select(2, safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, tInfo[3])) then
        pushWait(300)
      else
        local toyObj, platPos = getToyPlatformPos(tName)
        if toyObj and platPos then
          local okBtn, text, color = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
          if okBtn and text and color ~= "Red" then
            readyMap[tName] = platPos
            hasReady = true
          else
            pushWait(30)
          end
        else
          pushWait(300)
        end
      end
    end

    return hasReady, minWait, readyMap
  end

  Atlas.Features.DoToy = function(ctx, toySpec)
    if type(toySpec) ~= "table" or type(toySpec.Name) ~= "string" then
      return "skip"
    end
    local name = toySpec.Name
    if name ~= "Glue Dispenser" and isInGummyLair(Atlas) and not Atlas.Movement.TalkToNPC(ctx) then
      if ctx and ctx.cancelled then
        return true
      end
      return "failed"
    end

    local selectedEgg = nil
    if name == "Sticker Printer" then
      local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
      selectedEgg = okS and findPrinterEgg(stats) or nil
      if not selectedEgg then
        return "skip"
      end
      Atlas.UI.Console.status(nil, "Doing", name, "(" .. selectedEgg .. ")")
    else
      Atlas.UI.Console.status(nil, "Doing", name)
      if name == "Glue Dispenser" then
        local glueAction = Atlas.Movement.SpecialActions and Atlas.Movement.SpecialActions["Glue Dispenser"]
        if type(glueAction) ~= "function" or not glueAction(ctx, toySpec.Position) then
          if ctx and ctx.cancelled then
            return true
          end
          return "failed"
        end
      end
    end

    if name ~= "Glue Dispenser" then
      if not Atlas.Movement.WalkTo(ctx, toySpec.Position, name, toySpec.Waypoints, true) then
        if ctx and ctx.cancelled then
          return true
        end
        return "failed"
      end
      if name == "Sticker Printer" then
        Atlas.Events.StickerPrinterActivate:FireServer(selectedEgg)
        local okMod, animMod = pcall(function()
          return require(Atlas.Services.ReplicatedStorage.Stickers.StickerPrinters.StickerPrinterAnimator)
        end)
        local animState = okMod and animMod and Atlas.Runtime.getUpvalue(animMod.RunTest, 1)
        if type(animState) ~= "table" then
          return
        end
        local waitStart = os.clock()
        while not animState.IsAnimating and os.clock() - waitStart < 5 do
          if ctx.cancelled then
            return true
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return
      end
    end

    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local toyObj = toysFolder and toysFolder:FindFirstChild(name)
    if not toyObj then
      return
    end
    local okBtn, btnText, btnColor = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
    if not (okBtn and btnText and btnColor ~= "Red") then
      return "skip"
    end

    local sproutsBefore = 0
    if name == "Sprout Summoner" and Atlas.Config.sprouts and Atlas.Config.sprouts.enabled then
      sproutsBefore = countActiveSprouts()
    end

    safeStatCall(Atlas, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toyObj)

    if name == "Ant Pass Dispenser" or name == "Free Ant Pass Dispenser" then
      if name == "Free Ant Pass Dispenser" and Atlas.State.Timers and Atlas.State.Timers.antchallenge then
        Atlas.State.Timers.antchallenge()
      end
      return
    elseif name == "Robo Pass Dispenser" or name == "Free Robo Pass Dispenser" then
      if name == "Free Robo Pass Dispenser" and Atlas.State.Timers and Atlas.State.Timers.rbcstart then
        Atlas.State.Timers.rbcstart()
      end
      return
    elseif name == "Blue Portal" or name == "Red Portal" or string.find(name, "Cannon", 1, true) then
      return
    end

    -- Wait up to 4s for toy button to transition to cooldown ("Red")
    local cdWaitStart = os.clock()
    while btnColor ~= "Red" and os.clock() - cdWaitStart < 4 do
      if ctx.cancelled then
        return true
      end
      local ok2, txt2, col2 = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
      btnColor = col2
      Atlas.Services.RunService.Heartbeat:Wait()
      if not ok2 or not txt2 then
        break
      end
    end

    local taskObj = Atlas.TaskManager and Atlas.TaskManager.task1
    local savedPriority = taskObj and taskObj.priority or nil
    local function restorePriority()
      if taskObj and savedPriority ~= nil then
        taskObj.priority = savedPriority
      end
    end

    if LOOT_DROP_TOYS[name] then
      if taskObj then
        taskObj.priority = 0
      end
      pcall(function()
        if name ~= "Stockings" then
          local hasUpv = (Atlas.Runtime and Atlas.Runtime.hasGetUpvalue and Atlas.Runtime.hasGetUpvalue()) == true
          if not hasUpv or not Atlas.Modules.CameraCutScenes then
            local waitFixed = os.clock()
            while not ctx.cancelled and os.clock() - waitFixed < 1.8 do
              Atlas.Services.RunService.Heartbeat:Wait()
            end
          else
            local csStart = os.clock()
            local csMaxWait = (name == "Beesmas Feast") and 10 or 5
            local activeCutscene = nil
            while not ctx.cancelled and os.clock() - csStart < csMaxWait and Atlas.Services.RunService.Heartbeat:Wait() do
              local csList = Atlas.Runtime.getUpvalue(Atlas.Modules.CameraCutScenes, 3)
              local cs = type(csList) == "table" and csList[1] or nil
              if cs and not cs.Completed and ((name ~= "Beesmas Feast" or cs.ShowDur == 0.41) and os.time() - (tonumber(cs.StartTick) or 0) < 5) then
                activeCutscene = cs
                break
              end
            end
            if activeCutscene then
              local waitDone = os.clock()
              while not ctx.cancelled and not activeCutscene.Completed and os.clock() - waitDone < 5 do
                Atlas.Services.RunService.Heartbeat:Wait()
              end
            end
          end
        end

        local hrp = Atlas.Player and Atlas.Player.HRP
        local lootOpts = {
          origin = hrp and hrp.Position or toySpec.Position,
          range = 25,
          loot = true,
          loot2 = true,
          ignoreflower = true,
          ignorefield = true,
          ignoremask = true,
          ignoremats = true,
          ignoreprio = true,
          ignorestatus = true,
        }
        if name ~= "Onett's Lid Art" then
          lootOpts.ignoreheight = true
        end
        local lootStart = os.clock()
        local lastToken = nil
        while not ctx.cancelled and os.clock() - lootStart < 5 and Atlas.Services.RunService.Heartbeat:Wait() do
          if Atlas.Features.SetTaskContext("toys", lootOpts) then
            if name == "Stockings" then
              task.wait(0.25)
            end
            lastToken = os.clock()
          end
          if lastToken and os.clock() - lastToken > 0.25 then
            break
          end
        end
      end)
      restorePriority()
      return ctx.cancelled and true or nil
    end

    if name == "Snow Machine" then
      if Atlas.Movement.GetFieldAtPos then
        Atlas.Movement.GetFieldAtPos("Blue Flower Field")
      end
      if taskObj and Atlas.TaskManager.priority and Atlas.TaskManager.priority.puffshrooms then
        taskObj.priority = Atlas.TaskManager.priority.puffshrooms
      end
      local sproutMap = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.sprout
      local prevSnowflake = sproutMap and sproutMap["6087969886"]
      if sproutMap then
        sproutMap["6087969886"] = true
      end
      pcall(function()
        local lootOpts = {
          loot = true,
          ignoremask = true,
          ignoremats = true,
          ignoreconvert = true,
          ignorestatus = true,
        }
        local startClock = os.clock()
        local lastToken = nil
        while not ctx.cancelled and os.clock() - startClock < 35 and Atlas.Services.RunService.Heartbeat:Wait() do
          if Atlas.Features.SetTaskContext("toys", lootOpts) then
            lastToken = os.clock()
          end
          if lastToken and os.clock() - lastToken > 4 then
            break
          end
        end
      end)
      if sproutMap then
        sproutMap["6087969886"] = prevSnowflake
      end
      restorePriority()
      return ctx.cancelled and true or nil
    elseif name == "Honeystorm" then
      if Atlas.Movement.GetFieldAtPos then
        Atlas.Movement.GetFieldAtPos("Clover Field")
      end
      if taskObj and Atlas.TaskManager.priority and Atlas.TaskManager.priority.puffshrooms then
        taskObj.priority = Atlas.TaskManager.priority.puffshrooms
      end
      pcall(function()
        local lootOpts = {
          loot = true,
          loot2 = true,
          ignoremask = true,
          ignoremats = true,
          ignoreconvert = true,
          ignorestatus = true,
        }
        local startClock = os.clock()
        local lastToken = nil
        while not ctx.cancelled and os.clock() - startClock < 35 and Atlas.Services.RunService.Heartbeat:Wait() do
          if Atlas.Features.SetTaskContext("toys", lootOpts) then
            lastToken = os.clock()
          end
          if lastToken and os.clock() - lastToken > 4 then
            break
          end
        end
      end)
      restorePriority()
      return ctx.cancelled and true or nil
    elseif string.find(name, "Memory Match", 1, true) then
      local startClock = os.clock()
      while not ctx.cancelled and os.clock() - startClock < 2 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      return ctx.cancelled and true or nil
    elseif name == "Sprout Summoner" and Atlas.Config.sprouts and Atlas.Config.sprouts.enabled then
      local startClock = os.clock()
      while not ctx.cancelled and countActiveSprouts() <= sproutsBefore and os.clock() - startClock < 2 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if ctx.cancelled or countActiveSprouts() > sproutsBefore then
        return true
      end
      return
    end
    return
  end

  local function cancelToyTasksIfActive()
    local t1 = Atlas.TaskManager and Atlas.TaskManager.task1
    if not t1 or not Atlas.TaskManager.context then
      return
    end
    local n = t1.name
    if n == "toys" or n == "stacker" or n == "dappershop" or n == "nectarcondenser" or n == "windshrine" then
      Atlas.TaskManager.context.cancelled = true
    end
  end

  Atlas.State.Timers.toys = function(toyName, enabled)
    if toyName == "toggle" then
      if enabled then
        _nextToysCheck = nil
        _enabledToys = _savedToys
        Atlas.TaskManager.tasks.toys = true
        if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.toys <= Atlas.TaskManager.task1.priority then
          Atlas.TaskManager.context.cancelled = true
        end
      else
        _nextToysCheck = nil
        _enabledToys = {}
        Atlas.TaskManager.tasks.toys = nil
        cancelToyTasksIfActive()
      end
      return
    end

    if not enabled then
      _enabledToys[toyName] = nil
      _savedToys[toyName] = nil
      _toyFailCooldown[toyName] = nil
      _toyFailStreak[toyName] = nil
      cancelToyTasksIfActive()
      return
    end

    local toyObj = workspace.Toys and workspace.Toys:FindFirstChild(toyName)
    if not toyObj then
      return
    end
    local reqInst = toyObj:FindFirstChild("Requirements")
    local reqData = nil
    if reqInst then
      local okReq, resReq = pcall(require, reqInst)
      if okReq then
        reqData = resReq
      end
    end
    local cdObj = (toyName == "Sticker Printer") and { Value = 3600 } or toyObj:FindFirstChild("Cooldown")
    local playCdObj = not cdObj and toyObj:FindFirstChild("PlaytimeCooldown") or nil
    if not cdObj and not playCdObj then
      return
    end

    local toyInfo = cdObj and { cdObj.Value, nil, reqData } or { nil, playCdObj.Value, reqData }
    _enabledToys[toyName] = toyInfo
    _savedToys[toyName] = toyInfo

    if not Atlas.TaskManager.tasks.toys or not _nextToysCheck then
      return
    end

    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      return
    end
    if (toyName == "Glue Dispenser" and (tonumber(stats.Eggs and stats.Eggs.Gumdrops) or 0) <= 0)
      or (toyName == "Sticker Printer" and not findPrinterEgg(stats)) then
      _nextToysCheck = math.min(_nextToysCheck, os.clock() + 30)
      return
    end
    if not canAccessToy(toyName) or (reqData and not select(2, safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, reqData))) then
      _nextToysCheck = math.min(_nextToysCheck, os.clock() + 300)
      return
    end
    local rem = getToyRemainingCooldown(stats, toyName, toyInfo)
    if rem and _nextToysCheck < os.clock() + rem then
      return
    end
    _nextToysCheck = nil
    if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.toys <= Atlas.TaskManager.task1.priority then
      Atlas.TaskManager.context.cancelled = true
    end
    return
  end

  local function tryWealthClock(ctx)
    if _nextWealthClockCheck and os.clock() < _nextWealthClockCheck then
      return
    end
    _nextWealthClockCheck = nil
    local wcInfo = _enabledToys["Wealth Clock"]
    if not wcInfo then
      return
    end
    local wcFailUntil = _toyFailCooldown["Wealth Clock"]
    if wcFailUntil then
      if os.clock() < wcFailUntil then
        _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wcFailUntil) or wcFailUntil
        return
      end
      _toyFailCooldown["Wealth Clock"] = nil
    end
    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      return
    end
    local rem = getToyRemainingCooldown(stats, "Wealth Clock", wcInfo)
    if rem then
      local wakeAt = os.clock() + rem
      _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wakeAt) or wakeAt
      return
    end
    if wcInfo[3] and not select(2, safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, wcInfo[3])) then
      local wakeAt = os.clock() + 300
      _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wakeAt) or wakeAt
      return
    end
    local wcObj, wcPos = getToyPlatformPos("Wealth Clock")
    if wcObj and wcPos then
      local okBtn, text, color = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, wcObj)
      if okBtn and text and color ~= "Red" then
        local wcRes = Atlas.Features.DoToy(ctx, { Name = "Wealth Clock", Position = wcPos })
        if wcRes == true then
          return true
        elseif wcRes == "failed" then
          local waitSec = markToyFailed("Wealth Clock")
          local wakeAt = os.clock() + waitSec
          _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wakeAt) or wakeAt
          return
        elseif wcRes == "skip" then
          local wakeAt = os.clock() + 45
          _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wakeAt) or wakeAt
          return
        end
        markToySucceeded("Wealth Clock")
        return
      end
    end
    local wakeAt = os.clock() + 30
    _nextWealthClockCheck = _nextWealthClockCheck and math.min(_nextWealthClockCheck, wakeAt) or wakeAt
    return
  end

  -- === Task: toys ===
  local task_Toys = function(ctx, wealthClockOnly)
    if not wealthClockOnly and Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
      return
    end
    if wealthClockOnly then
      return tryWealthClock(ctx)
    end
    if ctx.nointerrupt then
      local wl = Atlas.Config.toys and Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Toys) then
        return tryWealthClock(ctx)
      end
    end
    if _nextToysCheck and os.clock() < _nextToysCheck then
      return
    end
    _nextToysCheck = nil
    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      _nextToysCheck = os.clock() + 30
      return
    end
    local hasReady, minWait, readyMap = collectReadyToys(stats)
    if Atlas.State then
      local enCnt = 0
      for _ in pairs(_enabledToys) do enCnt = enCnt + 1 end
      local nowClkT = os.clock()
      Atlas.State.ToysDiag = {
        enabledCount = enCnt,
        hasReady = hasReady == true,
        minWaitSec = minWait and math.floor(minWait) or nil,
        nextWcSec = (_nextWealthClockCheck and _nextWealthClockCheck > nowClkT) and math.floor(_nextWealthClockCheck - nowClkT) or 0,
        lastCheckAt = math.floor(nowClkT),
      }
    end
    if hasReady then
      local route = buildToyRoute(ctx, readyMap)
      if route then
        local hadFailure = false
        for _, stop in ipairs(route) do
          if ctx.cancelled then
            return true
          end
          local res = Atlas.Features.DoToy(ctx, stop)
          if res == true then
            return true
          elseif res == "failed" then
            hadFailure = true
            markToyFailed(stop.Name)
          elseif res == nil then
            markToySucceeded(stop.Name)
          end
        end
        _nextToysCheck = os.clock() + (hadFailure and 20 or 10)
        return true
      end
      _nextToysCheck = os.clock() + 15
      return
    end
    _nextToysCheck = os.clock() + (minWait or 300)
    return
  end
  Atlas.TaskManager:Add("toys", task_Toys, nil, "toys", { "passive" })

  -- ==========================================================================
  -- Dapper Bear Shop
  -- ==========================================================================
  local _nextDapperCheck = nil

  Atlas.State.Timers.dappershop = function()
    _nextDapperCheck = nil
    Atlas.TaskManager:Cancel("dappershop", Atlas.Config.misc.bqbuy, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  -- === Task: dappershop ===
  local task_DapperShop = function(ctx)
    if not (Atlas.Config.toys.enabled and Atlas.Config.misc.bqbuy2) then
      return
    end
    if _nextDapperCheck and os.clock() < _nextDapperCheck then
      return
    end
    if ctx.nointerrupt then
      local wl = Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Toys) then
        return
      end
    end
    local gates = Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates
    if not (gates and gates.DapperShop) then
      _nextDapperCheck = os.clock() + 300
      return
    end

    _nextDapperCheck = nil
    local apReserved = (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and tonumber(Atlas.State.AutoProgReservedHoney)) or 0
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local honeyVal = lp and lp:FindFirstChild("CoreStats") and lp.CoreStats:FindFirstChild("Honey") and lp.CoreStats.Honey.Value or 0
    local availHoney = math.max(0, honeyVal - apReserved)

    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      _nextDapperCheck = os.clock() + 60
      return
    end
    if Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and type(stats.Beequips) == "table" then
      local storCount = type(stats.Beequips.Storage) == "table" and #stats.Beequips.Storage or 0
      local storCap = tonumber(stats.Beequips.StorageSize) or 10
      if storCount >= storCap then
        _nextDapperCheck = os.clock() + 300
        return
      end
    end

    local okCache, shopCache = safeStatCall(Atlas, Atlas.Modules.CyclingShopTools.GetCache)
    if not okCache or type(shopCache) ~= "table" then
      _nextDapperCheck = os.clock() + 300
      return
    end

    local buyMap = type(Atlas.Config.misc.bqbuy2) == "table" and Atlas.Config.misc.bqbuy2 or {}
    local maxSlot = tonumber(Atlas.Config.misc.dapperslots) or 5
    local nextResetAt = nil
    local hasPendingDesired = false
    for slotKey, offer in pairs(shopCache) do
      if type(offer) == "table" then
        local slotNum = tonumber(string.match(tostring(slotKey), "%d+"))
        if slotNum == 1 and type(offer.NextUpdate) == "number" then
          nextResetAt = os.clock() + math.max(10, (offer.NextUpdate - os.time()) + 2)
        end
        local rule = offer.DisplayName and buyMap[offer.DisplayName]
        local pack1 = type(offer.Packs) == "table" and offer.Packs[1]
        local quality = type(pack1) == "table" and tonumber(pack1.Quality) or nil
        if type(rule) == "table" and rule[1]
          and type(offer.CycleCount) == "number" and type(offer.CycleLimit) == "number" and offer.CycleCount < offer.CycleLimit
          and quality and (tonumber(rule[2]) or 0) <= quality * 5 + 1e-6
          and slotNum and slotNum <= maxSlot then
          local canAfford = true
          if type(offer.Cost) == "table" then
            for _, costEntry in ipairs(offer.Cost) do
              if type(costEntry) == "table" then
                if costEntry.Category == "Honey" then
                  if availHoney < (tonumber(costEntry.Amount) or 0) then
                    canAfford = false
                    break
                  end
                elseif not select(2, safeStatCall(Atlas, Atlas.Modules.ItemPackages.PlayerHas, costEntry, stats)) then
                  canAfford = false
                  break
                end
              end
            end
          end
          if canAfford and type(offer.Requirements) == "table" then
            for _, req in ipairs(offer.Requirements) do
              if not select(2, safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, req)) then
                canAfford = false
                break
              end
            end
          end
          if canAfford then
            local shopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.DapperBeequipShop
            if shopPos then
              Atlas.UI.Console.status(nil, "Buying", offer.DisplayName, "from Dapper Bear Shop")
              if not Atlas.Movement.WalkTo(ctx, shopPos, "Dapper Bear") then
                if ctx and ctx.cancelled then return true end
                _nextDapperCheck = os.clock() + 60
                return
              end
              task.wait(0.25)
              Atlas.UI.Console.status(true, "Purchasing", offer.DisplayName)
              local okBuy, resBuy = pcall(function()
                return Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", { Type = slotKey, Category = "Bundle", Amount = 1 })
              end)
              if okBuy and resBuy then
                Atlas.UI.Console.log("Purchased", offer.DisplayName, "with", math.round(quality * 5 * 100) / 100, "potential")
                task.wait(0.25)
                local okUp, updated = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Update)
                if okUp and type(updated) == "table" then
                  stats = updated
                end
                local freshHoney = lp and lp:FindFirstChild("CoreStats") and lp.CoreStats:FindFirstChild("Honey") and lp.CoreStats.Honey.Value or 0
                availHoney = math.max(0, freshHoney - apReserved)
                if (offer.CycleCount + 1) < offer.CycleLimit then
                  hasPendingDesired = true
                end
              else
                hasPendingDesired = true
                Atlas.UI.Console.error("Failed to buy", offer.DisplayName)
              end
            end
          else
            hasPendingDesired = true
          end
        end
      end
    end

    if hasPendingDesired then
      _nextDapperCheck = math.min(nextResetAt or math.huge, os.clock() + 300)
    else
      _nextDapperCheck = nextResetAt or (os.clock() + 300)
    end
    return
  end
  Atlas.TaskManager:Add("dappershop", task_DapperShop, nil, "dappershop", { "passive" })

  -- ==========================================================================
  -- Nectar Condenser
  -- ==========================================================================
  local _nextCondenserCheck = nil

  Atlas.State.Timers.nectarcondenser = function()
    _nextCondenserCheck = nil
    Atlas.TaskManager:Cancel("nectarcondenser", Atlas.Config.toys.condenser, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  -- === Task: nectarcondenser ===
  local task_NectarCondenser = function(ctx)
    if not (Atlas.Config.toys.enabled and Atlas.Config.toys.condenser) then
      return
    end
    if ctx.nointerrupt then
      local wl = Atlas.Config.toys and Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Toys) then
        return
      end
    end
    if _nextCondenserCheck and os.clock() < _nextCondenserCheck then
      return
    end
    local selNectars = Atlas.Config.toys.nectars
    if type(selNectars) ~= "table" or not next(selNectars) then
      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.condenser then
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.condenser, false)
      end
      return
    end
    if (tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0) < 35 then
      _nextCondenserCheck = os.clock() + 300
      return
    end
    local okLast, lastCondense = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get, nil, { "SystemTimes", "NectarCondenser" })
    if okLast and type(lastCondense) == "number" and os.time() - lastCondense < 5 then
      _nextCondenserCheck = os.clock() + (5 - (os.time() - lastCondense))
      return
    end

    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      _nextCondenserCheck = os.clock() + 60
      return
    end
    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local toCondense = {}
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    for _, nName in ipairs(NECTAR_NAMES) do
      local vialCount = tonumber(eggs[nName .. "Vial"]) or 0
      if vialCount < 10 and selNectars[nName] and buffTile and type(buffTile.GetBuffTile) == "function" then
        local okT, tile = safeStatCall(Atlas, buffTile.GetBuffTile, nName .. " Nectar")
        local bg = okT and tile and tile.Obj and tile.Obj:FindFirstChild("BG")
        local bar = bg and bg:FindFirstChild("Bar")
        if bar and bar.Size and bar.Size.Y and type(bar.Size.Y.Scale) == "number"
          and bar.Size.Y.Scale * 24 * 60 * 60 > 43320 then
          table.insert(toCondense, nName)
        end
      end
    end

    if #toCondense == 0 then
      _nextCondenserCheck = os.clock() + 120
      return
    end

    local _, condPos = getToyPlatformPos("Nectar Condenser")
    if not condPos then
      _nextCondenserCheck = os.clock() + 120
      return
    end
    Atlas.UI.Console.status(nil, "Condensing", string.lower(table.concat(toCondense, ", ")), "nectars")
    if not Atlas.Movement.WalkTo(ctx, condPos, "Nectar Condenser") then
      if ctx and ctx.cancelled then return true end
      _nextCondenserCheck = os.clock() + 60
      return
    end
    for _, nName in ipairs(toCondense) do
      if ctx.cancelled then
        return true
      end
      Atlas.Events.NectarCondenser:FireServer(nName)
      local waitStart = os.clock()
      while os.clock() - waitStart < 5 and Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled then
          return true
        end
      end
    end
    if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
      safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Update)
    end
    _nextCondenserCheck = os.clock() + 30
    return
  end
  Atlas.TaskManager:Add("nectarcondenser", task_NectarCondenser, nil, "nectarcondenser", { "passive" })

  -- ==========================================================================
  -- Sticker Stacker
  -- ==========================================================================
  local _nextStackerCheck = nil
  local _stackerReqs = nil

  local function getStickerStackRemaining(stats)
    local okM, mods = safeStatCall(Atlas, Atlas.Modules.StatModifiers.GetModsBySource, stats, "Sticker Stack")
    if okM and type(mods) == "table" and #mods > 0 then
      local first = mods[1]
      if type(first) == "table" and type(first.Dur) == "number" and type(first.Start) == "number" then
        return first.Dur - (os.time() - first.Start)
      end
    end
    return nil
  end

  Atlas.State.Timers.stacker = function()
    _nextStackerCheck = nil
    local enableStacker = (Atlas.Config.toys and Atlas.Config.toys.stacker)
      or (Atlas.Config.rbc and Atlas.Config.rbc.enabled and Atlas.Config.rbc.stacker)
    Atlas.TaskManager:Cancel("stacker", enableStacker, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  -- === Task: stacker ===
  local task_Stacker = function(ctx, fromRbc)
    local allowRbc = (fromRbc == true and Atlas.Config.rbc and Atlas.Config.rbc.stacker == true)
    local allowNormal = (Atlas.Config.toys.enabled and Atlas.Config.toys.stacker == true)
    if not (allowNormal or allowRbc) then
      return
    end
    if not fromRbc and ctx.nointerrupt then
      local wl = Atlas.Config.toys and Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Toys) then
        return
      end
    end
    if _nextStackerCheck and os.clock() < _nextStackerCheck then
      return
    end
    if not fromRbc and Atlas.Config.rbc and Atlas.Config.rbc.enabled and Atlas.Config.rbc.stacker and Atlas.Config.rbc.stackerrbc then
      return
    end

    _nextStackerCheck = nil
    local stackObj, stackPos = getToyPlatformPos("Sticker Stack")
    if not stackObj or not stackPos then
      _nextStackerCheck = os.clock() + 300
      return
    end
    if not _stackerReqs then
      local reqInst = stackObj:FindFirstChild("Requirements")
      if reqInst then
        local okR, req = pcall(require, reqInst)
        if okR then
          _stackerReqs = req
        end
      end
    end

    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      _nextStackerCheck = os.clock() + 60
      return
    end

    local selStickers = type(Atlas.Config.toys.stickers1) == "table" and Atlas.Config.toys.stickers1 or nil
    if _stackerReqs and not select(2, safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, _stackerReqs)) then
      _nextStackerCheck = os.clock() + 300
      return
    end
    if select(2, safeStatCall(Atlas, Atlas.Modules.StickerStackMachine.IsAnimating)) then
      _nextStackerCheck = os.clock() + 45
      return
    end

    local remStack = getStickerStackRemaining(stats)
    if remStack and remStack > 0 then
      _nextStackerCheck = os.clock() + remStack
      return
    end

    local chosenFile, chosenName = nil, nil
    if selStickers then
      local okD, donatable = safeStatCall(Atlas, Atlas.Modules.StickerStack.GetDonatableStickerFiles, stats)
      if okD and type(donatable) == "table" then
        for _, stFile in ipairs(donatable) do
          if type(stFile) == "table" and type(stFile.GetTypeName) == "function" then
            local okN, stName = safeStatCall(Atlas, stFile.GetTypeName, stFile)
            if okN and type(stName) == "string"
              and not string.find(stName, "Star Sign", 1, true)
              and not string.find(stName, "Cub Skin", 1, true)
              and not string.find(stName, "Hive Skin", 1, true)
              and selStickers[stName] then
              chosenFile = stFile
              chosenName = stName
              break
            end
          end
        end
      end
    end

    if not chosenFile then
      local ticketCount = type(stats.Eggs) == "table" and tonumber(stats.Eggs.Ticket) or 0
      if not Atlas.Config.toys.tickets or ticketCount < 25 then
        _nextStackerCheck = os.clock() + 300
        return
      end
    end

    local okBtn, text, color = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, stackObj)
    if not (okBtn and text and color ~= "Red") then
      _nextStackerCheck = os.clock() + 45
      return
    end
    if isInGummyLair(Atlas) and not Atlas.Movement.TalkToNPC(ctx) then
      if ctx and ctx.cancelled then return true end
      _nextStackerCheck = os.clock() + 60
      return
    end
    Atlas.UI.Console.status(nil, "Doing Sticker Stacker", "(" .. tostring(chosenName or "Tickets") .. ")")
    if not Atlas.Movement.WalkTo(ctx, stackPos, "Sticker Stack", nil, true) then
      if ctx and ctx.cancelled then return true end
      _nextStackerCheck = os.clock() + 60
      return
    end
    local okBtn2, text2, color2 = safeStatCall(Atlas, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, stackObj)
    if okBtn2 and text2 and color2 ~= "Red" then
      Atlas.Events.StickerStackActivate:FireServer(chosenFile or "Tickets")
      _nextStackerCheck = os.clock() + 45
      return true
    end
    _nextStackerCheck = os.clock() + 45
    return
  end
  Atlas.TaskManager:Add("stacker", task_Stacker, nil, "stacker", { "passive" })

  -- ==========================================================================
  -- Wind Shrine
  -- ==========================================================================
  local _nextShrineCheck = nil

  Atlas.State.Timers.windshrine = function()
    _nextShrineCheck = nil
    local enabled = Atlas.Config.toys.windshrine or Atlas.Config.combat.vialsdonate or Atlas.Config.combat.donatevials
    Atlas.TaskManager:Cancel("windshrine", enabled, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  Atlas.Features.DonateWindShrine = function(ctx, itemArg, amountArg)
    if (tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0) < 35 then
      _nextShrineCheck = os.clock() + 300
      return
    end
    local okTs, lastDonate = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get, nil, { "SystemTimes", "WindShrine" })
    if okTs and type(lastDonate) == "number" and os.time() - lastDonate < 3600 then
      _nextShrineCheck = os.clock() + (3600 - (os.time() - lastDonate))
      return
    end

    local donateItem = itemArg
    local donateAmt = amountArg
    if not donateItem then
      local wantVials = Atlas.Config.combat.vialsdonate or Atlas.Config.combat.donatevials
      local wantShrine = Atlas.Config.toys.enabled and Atlas.Config.toys.windshrine
      local eggs = nil
      if wantVials or Atlas.Config.toys.windshrine then
        local okE, resE = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get, nil, "Eggs")
        if okE and type(resE) == "table" then
          eggs = resE
        end
      end
      if type(eggs) == "table" then
        if wantVials then
          local vialCount = tonumber(eggs.CloudVial) or 0
          local minVials = tonumber(Atlas.Config.combat.vialsmin) or 3
          if vialCount >= minVials then
            donateItem = "CloudVial"
            donateAmt = vialCount
          end
        end
        if not donateItem and wantShrine then
          local cfgItem = Atlas.Config.toys.shrineitem
          local cfgAmt = tonumber(Atlas.Config.toys.shrineamount) or 1
          if type(cfgItem) == "string" and cfgItem ~= "" then
            local owned = tonumber(eggs[cfgItem]) or tonumber(eggs[string.gsub(cfgItem, " ", "")]) or 0
            if owned >= cfgAmt and cfgAmt > 0 then
              donateItem = eggs[cfgItem] and cfgItem or string.gsub(cfgItem, " ", "")
              donateAmt = cfgAmt
            end
          end
        end
      end
    end

    if not donateItem then
      _nextShrineCheck = os.clock() + 45
      return
    end

    local npcs = workspace and workspace:FindFirstChild("NPCs")
    local shrine = npcs and npcs:FindFirstChild("Wind Shrine")
    local shrinePlat = shrine and shrine:FindFirstChild("Platform")
    if not shrinePlat then
      _nextShrineCheck = os.clock() + 60
      return
    end
    local shrinePos = shrinePlat.Position
    Atlas.UI.Console.status(nil, "Donating", tostring(donateAmt) .. "x", donateItem, "to Wind Shrine")
    if not Atlas.Movement.WalkTo(ctx, shrinePos, "Wind Shrine") then
      if ctx and ctx.cancelled then return true end
      _nextShrineCheck = os.clock() + 60
      return
    end

    local taskObj = Atlas.TaskManager and Atlas.TaskManager.task1
    local savedPriority = taskObj and taskObj.priority or nil
    if taskObj then
      taskObj.priority = 0
    end
    local donateSucceeded = false
    pcall(function()
      local okDonate, donateRes = pcall(function()
        return Atlas.Events.WindShrineDonation:InvokeServer(donateItem, donateAmt)
      end)
      if not (okDonate and donateRes) then
        _nextShrineCheck = os.clock() + 300
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
          Atlas.UI.Console.warn("[Wind Shrine]", "Donation failed for", donateItem, "; backing off 300s")
        end
        return
      end
      donateSucceeded = true
      _nextShrineCheck = os.clock() + 3600
      if Atlas.State and Atlas.State.Quests then
        Atlas.State.Quests.lastcheck = 0
      end
      task.wait(0.5)
      pcall(function()
        Atlas.Events.WindShrineTrigger:FireServer()
      end)
      task.wait(0.5)
      if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
        pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
      end

      local lootOpts = {
        origin = shrinePos,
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
      local startClock = os.clock()
      local lastToken = nil
      while not ctx.cancelled and os.clock() - startClock < 8 and Atlas.Services.RunService.Heartbeat:Wait() do
        if Atlas.Features.SetTaskContext("windshrine", lootOpts) then
          lastToken = os.clock()
        end
        if lastToken and os.clock() - lastToken > 1 then
          break
        end
      end
    end)
    if taskObj then
      taskObj.priority = savedPriority or (Atlas.TaskManager.priority and Atlas.TaskManager.priority.windshrine) or taskObj.priority
    end
    return donateSucceeded
  end

  -- === Task: windshrine ===
  local task_WindShrine = function(ctx)
    if Atlas.Config.toys.enabled then
      if ctx.nointerrupt then
        local wl = Atlas.Config.toys and Atlas.Config.toys.intwhitelist
        if not (type(wl) == "table" and wl.Toys) then
          return
        end
      end
      if _nextShrineCheck and os.clock() < _nextShrineCheck then
        return
      end
      -- Yield 1h Wind Shrine cooldown when an active AutoQuest wants a specific Wind Shrine donation!
      local aqCfg = Atlas.Config and Atlas.Config.autoquest
      if aqCfg and aqCfg.enabled and aqCfg.windshrine and Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.priority) == "table" then
        for _, qIt in ipairs(Atlas.State.Quests.priority) do
          if type(qIt) == "table" and qIt.Type == "Donate" and (qIt.Item or qIt.Ingredient or qIt.Tag) then
            _nextShrineCheck = os.clock() + 60
            return
          end
        end
      end
      _nextShrineCheck = nil
      return Atlas.Features.DonateWindShrine(ctx)
    end
    return
  end
  Atlas.TaskManager:Add("windshrine", task_WindShrine, nil, "windshrine", { "passive" })
  return
end

return M
