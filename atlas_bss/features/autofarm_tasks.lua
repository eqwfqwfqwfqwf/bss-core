-- ============================================================================
-- Atlas BSS :: features/autofarm_tasks.lua
-- In-field farming task pipeline (setfield, convert, combat-avoid, sprinklers,
-- x-flame, precise marks, showers, duped tokens, coconuts, tokens, flowers)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  local function hasInventoryItem(itemName)
    local ok, eggs = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Eggs")
    return ok and type(eggs) == "table" and (tonumber(eggs[itemName]) or 0) > 0
  end

  local MAX_BUFF_STACKS = {
    Focus = 10,
    ["Red Boost"] = 10,
    ["Blue Boost"] = 10,
    Haste = 10,
    Precision = 10,
    ["Dark Heat"] = 10,
    Melody = 1,
    ["Baby Love"] = 1,
    ["Flame Fuel"] = 1,
    ["Pollen Haze"] = 1,
    ["Inflate Balloon"] = 1,
    ["Target Practice"] = 1,
    ["Festive Gift"] = 1,
    ["Fuzz Bombs"] = 1,
  }

  local AVOID_MOB_TYPES = {
    Ladybug = true,
    ["Rhino Beetle"] = true,
    Spider = true,
    Mantis = true,
    Scorpion = true,
    Werewolf = true,
  }

  local SMILEY_BUFF_NAMES = {
    inspire = "Inspire",
    focus = "Focus",
    red = "Red Boost",
    blue = "Blue Boost",
  }

  local BEAR_MORPH_ICONS = {
    ["Brown Bear Morph"] = "rbxassetid://1472425802",
    ["Panda Bear Morph"] = "rbxassetid://1472580249",
    ["Polar Bear Morph"] = "rbxassetid://1472532912",
    ["Mother Bear Morph"] = "rbxassetid://2032949183",
    ["Black Bear Morph"] = "rbxassetid://1472491940",
    ["Science Bear Morph"] = "rbxassetid://1489734171",
    ["Gummy Bear Morph"] = "rbxassetid://1837410537",
  }

  local FLOWER_PATTERN = {
    { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 },
    { -1, 1 }, { -1, 0 }, { -1, -1 }, { 0, -1 }, { 1, -1 },
  }

  local function countMapKeys(tbl)
    local n = 0
    if type(tbl) == "table" then
      for _ in pairs(tbl) do
        n = n + 1
      end
    end
    return n
  end

  local function isOutsideCtxRange(ctx, pos)
    if not (ctx.range and ctx.origin) then
      return false
    end
    local dx = pos.X - ctx.origin.X
    local dz = pos.Z - ctx.origin.Z
    return (dx * dx + dz * dz) > (ctx.range * ctx.range)
  end

  local function isAvoided(ctx, pos)
    return ctx.avoid ~= nil and Atlas.Movement.MathHelper(pos, ctx.avoid) == true
  end

  local function setLiveAction(actionText, category)
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.setLiveAction then
      pcall(Atlas.UI.Console.setLiveAction, actionText, category)
    end
  end

  local function clearLiveAction(onlyIf)
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.clearLiveAction then
      pcall(Atlas.UI.Console.clearLiveAction, onlyIf)
    end
  end

  local function fieldTag()
    local f = Atlas.State and Atlas.State.CurrentField
    return (type(f) == "string" and f ~= "") and (" (" .. f .. ")") or ""
  end

  local function hasLiveQuestFlowerTarget()
    local isSparkleTask = (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "sparkles") == true
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled) == true
    local qTasks = aqOn and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks or nil
    local qSparkles = isSparkleTask or ((qTasks and qTasks.sparkles) == true)
    local qLeaves = (qTasks and qTasks.leaves) == true
    if not (qSparkles or qLeaves) then
      return false
    end
    local leavesTrk = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.leaves
    local curF = Atlas.State and Atlas.State.CurrentField
    if type(leavesTrk) ~= "table" or not curF then
      return false
    end
    for lk, lv in pairs(leavesTrk) do
      if lk and lk.Parent and type(lv) == "table"
        and (not lv.Particle or (lv.Particle.Parent and lv.Particle.Enabled ~= false))
        and not Atlas.Movement.IsRecentlyReached(leavesTrk, lk) then
        local lf = lv.Field or (lk.Position and Atlas.Movement.RawHelper(lk.Position))
        if lf == curF then
          if (qSparkles and lv.Kind == "Sparkles") or (qLeaves and lv.Kind == "LeafBurst") or (lv.Kind == nil) then
            return true
          end
        end
      end
    end
    return false
  end

  local function hasNearbyFieldToken(centerPos, radius)
    local curF = Atlas.State and Atlas.State.CurrentField
    local fb = curF and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[curF]
    if not (fb and centerPos) then
      return false
    end
    local rSq = (radius or 14) * (radius or 14)
    local cx, cz = centerPos.X, centerPos.Z
    for _, bName in ipairs({ "priotoken", "priotokenloot", "tokenlink", "token", "treattoken" }) do
      local tbl = fb[bName]
      if tbl then
        for _, pos in pairs(tbl) do
          if pos and pos.X then
            local dx, dz = pos.X - cx, pos.Z - cz
            if (dx * dx + dz * dz) <= rSq then
              return true
            end
          end
        end
      end
    end
    if fb.bufftoken then
      for _, entry in pairs(fb.bufftoken) do
        local pos = entry and entry.Position
        if pos and pos.X then
          local dx, dz = pos.X - cx, pos.Z - cz
          if (dx * dx + dz * dz) <= rSq then
            return true
          end
        end
      end
    end
    return false
  end

  local function isTokenHeightReachable(ctx, pos, hrpPos)
    if ctx and ctx.ignoreheight then
      return true
    end
    if not (pos and hrpPos) then
      return false
    end
    if math.abs(pos.Y - hrpPos.Y) < 12 then
      return true
    end
    local fPos = (not (ctx and ctx.ignorefield)) and Atlas.State and Atlas.State.CurrentFieldPos
    if fPos and math.abs(pos.Y - fPos.Y) < 12 then
      return true
    end
    return false
  end

  local function pruneIfTokenExpired(tokensMap, tbl, id, nowClock)
    local tm = tokensMap and tokensMap[id]
    if tm and tm[5] and tm[5] <= nowClock then
      if tbl then
        tbl[id] = nil
      end
      local fld = tm[1] and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[tm[1]]
      if fld then
        if tm[2] and fld[tm[2]] then fld[tm[2]][id] = nil end
        if tm[3] and fld[tm[3]] then fld[tm[3]][id] = nil end
      end
      if tm[4] and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers[tm[4]] then
        Atlas.State.Trackers[tm[4]][id] = nil
      end
      tokensMap[id] = nil
      return true
    end
    return false
  end

  local function getWalkSpeedForSmart(smartFlag)
    local vars = Atlas.Config.vars
    if vars.wsenabled and vars.smartws and vars[smartFlag] then
      return math.max(1, vars.walkspeed2 or 16)
    end
    return math.max(1, (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 16)
  end

  local function applySmartWalkSpeed(smartFlag)
    local vars = Atlas.Config.vars
    if vars.wsenabled and vars.smartws and vars[smartFlag] then
      local boostWs = tonumber(vars.walkspeed2)
      if boostWs and Atlas.State then
        Atlas.State._smartWsBoostUntil = os.clock() + 1.5
        Atlas.State._smartWsTarget = boostWs
      end
      if boostWs and Atlas.Player and Atlas.Player.Humanoid
        and Atlas.Player.Humanoid.WalkSpeed < boostWs then
        Atlas.Player.Humanoid.WalkSpeed = boostWs
      end
    end
  end

  local function walkAndChargeDuped(ctx, trackerMap, targetKey, targetInfo)
    if not (Atlas.Player and Atlas.Player.HRP and targetInfo and targetInfo.Position) then
      return true
    end
    if not targetInfo.ChargeStart then
      local mifRes = Atlas.Movement.MoveInField(nil, ctx, targetInfo.Position, 3.0, trackerMap, targetKey, nil, nil, nil, nil, { brake = true, earlyBrake = true })
      if ctx.cancelled or ctx.cancelled2 or not trackerMap[targetKey] then
        Atlas.Movement.SafeMove(0, 0)
        return true
      end
      if mifRes and Atlas.State and Atlas.State._lastMifAborted then
        Atlas.Movement.MarkRecentlyReached(trackerMap, targetKey, 4.0)
        return true
      end
    end
    Atlas.Movement.SafeMove(0, 0)
    local chargeWaitStart = os.clock()
    while not ctx.cancelled and not ctx.cancelled2 and trackerMap[targetKey] do
      if targetInfo.ChargeStart then
        if (os.clock() - targetInfo.ChargeStart) >= 1 then
          break
        end
      elseif (os.clock() - chargeWaitStart) >= 1.0 then
        Atlas.Movement.MarkRecentlyReached(trackerMap, targetKey, 4.0)
        break
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    return true
  end

  -- === Task: setfield ===
  do
    local afCfg = Atlas.Config.autofarm
    local field1Start, field2Start, field3Start = nil, nil, nil
    Atlas.TaskManager:Add("setfield", function()
      local chosenField
      if afCfg.multiplefields then
        local intervalSec = afCfg.fieldinterval * 60
        if not field1Start then
          field1Start = os.clock()
        end
        if (os.clock() - field1Start) < intervalSec then
          chosenField = afCfg.field1
        else
          if afCfg.field2 ~= "None" then
            if not field2Start then
              field2Start = os.clock()
            end
            if (os.clock() - field2Start) < intervalSec then
              chosenField = afCfg.field2
            end
          end
          if not chosenField and afCfg.field3 ~= "None" then
            if not field3Start then
              field3Start = os.clock()
            end
            if (os.clock() - field3Start) < intervalSec then
              chosenField = afCfg.field3
            else
              field1Start = os.clock()
              field2Start = nil
              field3Start = nil
              chosenField = afCfg.field1
            end
          end
          if not chosenField then
            field1Start = os.clock()
            field2Start = nil
            field3Start = nil
            chosenField = afCfg.field1
          end
        end
      else
        chosenField = afCfg.field1
      end

      if chosenField ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(chosenField, true)
      end
      Atlas.UI.Console.status(true, "Farming", chosenField)
      return "farm"
    end)
  end

  local function getPollenPct()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp then
      return 0
    end
    local ok, pol, cap = pcall(function()
      local cs = lp.CoreStats
      return cs and cs.Pollen and cs.Pollen.Value, cs and cs.Capacity and cs.Capacity.Value
    end)
    if not ok or type(cap) ~= "number" or cap <= 0 then
      return 0
    end
    return (tonumber(pol) or 0) / cap * 100
  end

  local function getSpawnPos()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp then
      return nil
    end
    local ok, pos = pcall(function()
      return lp.SpawnPos and lp.SpawnPos.Value and lp.SpawnPos.Value.Position
    end)
    return ok and pos or nil
  end

  local function refreshStatCacheSafe()
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if not (csc and type(csc.Update) == "function") then
      return false
    end
    local okU = pcall(Atlas.ClientStatCache, csc.Update, csc)
    if not okU then
      okU = pcall(Atlas.ClientStatCache, csc.Update)
    end
    return okU
  end

  local function isValidHiveObj(h)
    if not h then
      return false
    end
    if typeof and typeof(h) == "Instance" then
      local okP, par = pcall(function() return h.Parent end)
      return okP and par ~= nil
    end
    return type(h) == "table" and (h.Phase ~= nil or h.Platform ~= nil)
  end

  local function resolvePlayerHive(fallbackHive)
    local h = Atlas.Player and Atlas.Player.Hive
    if isValidHiveObj(h) then
      return h
    end
    local lpH = Atlas.Player and Atlas.Player.LocalPlayer
    local okHc, hcVal = pcall(function()
      local hcObj = lpH and lpH:FindFirstChild("Honeycomb")
      return hcObj and hcObj.Value or nil
    end)
    if okHc and isValidHiveObj(hcVal) then
      if Atlas.Player then
        Atlas.Player.Hive = hcVal
      end
      return hcVal
    end
    if isValidHiveObj(fallbackHive) then
      if Atlas.Player then
        Atlas.Player.Hive = fallbackHive
      end
      return fallbackHive
    end
    return nil
  end

  local function getHivePhase(hive)
    if not hive then
      return nil
    end
    local ok, val = pcall(function()
      local p = (type(hive.FindFirstChild) == "function" and hive:FindFirstChild("Phase")) or hive.Phase
      return p and p.Value or nil
    end)
    return ok and val or nil
  end

  local function getHivePlatformObj(hive)
    if not hive then
      return nil
    end
    local ok, val = pcall(function()
      local p = (type(hive.FindFirstChild) == "function" and hive:FindFirstChild("Platform")) or hive.Platform
      return p and p.Value or nil
    end)
    return ok and val or nil
  end

  -- Crash-proof Hive platform position extractor: in live BSS, hive.Platform.Value is a Model
  -- (workspace.HivePlatforms.Platform, NOT a BasePart), so indexing .Position directly throws!
  local function getHivePlatformPos(hive, fallbackPos)
    local platVal = getHivePlatformObj(hive)
    if platVal then
      local okP, pos = pcall(function()
        if typeof and typeof(platVal) == "Instance" then
          if platVal:IsA("BasePart") then
            return platVal.Position
          end
          for _, childName in ipairs({ "UpButton", "Circle", "Base" }) do
            local ch = platVal:FindFirstChild(childName)
            if ch and ch:IsA("BasePart") then
              return ch.Position
            end
          end
          if platVal:IsA("Model") then
            if platVal.PrimaryPart then
              return platVal.PrimaryPart.Position
            end
            if type(platVal.GetPivot) == "function" then
              return platVal:GetPivot().Position
            end
          end
          return nil
        end
        if type(platVal) == "table" then
          if type(platVal.IsA) == "function" then
            if platVal:IsA("BasePart") then
              return platVal.Position
            end
            if type(platVal.FindFirstChild) == "function" then
              for _, childName in ipairs({ "UpButton", "Circle", "Base" }) do
                local ch = platVal:FindFirstChild(childName)
                if ch and (type(ch.IsA) ~= "function" or ch:IsA("BasePart")) and ch.Position ~= nil then
                  return ch.Position
                end
              end
            end
            if platVal:IsA("Model") then
              if platVal.PrimaryPart and platVal.PrimaryPart.Position ~= nil then
                return platVal.PrimaryPart.Position
              end
              if type(platVal.GetPivot) == "function" then
                local piv = platVal:GetPivot()
                if piv and piv.Position ~= nil then
                  return piv.Position
                end
              end
              return nil
            end
          end
          if rawget(platVal, "Position") ~= nil then
            return rawget(platVal, "Position")
          end
          if type(platVal.FindFirstChild) == "function" then
            for _, childName in ipairs({ "UpButton", "Circle", "Base" }) do
              local ch = platVal:FindFirstChild(childName)
              if ch and ch.Position ~= nil then
                return ch.Position
              end
            end
          end
          if platVal.PrimaryPart and platVal.PrimaryPart.Position ~= nil then
            return platVal.PrimaryPart.Position
          end
          if type(platVal.GetPivot) == "function" then
            local piv = platVal:GetPivot()
            if piv and piv.Position ~= nil then
              return piv.Position
            end
          end
          return platVal.Position
        end
        return nil
      end)
      if okP and pos ~= nil then
        return pos
      end
    end
    if hive then
      local okA, aPos = pcall(function()
        local pa = (type(hive.FindFirstChild) == "function" and hive:FindFirstChild("patharrow")) or hive.patharrow
        local base = pa and ((type(pa.FindFirstChild) == "function" and pa:FindFirstChild("Base")) or pa.Base)
        return base and base.Position or nil
      end)
      if okA and aPos ~= nil then
        return aPos
      end
    end
    return fallbackPos
  end

  local function safeBuffInfo(buffName)
    local bt = Atlas.GameModules and Atlas.GameModules.BuffTile
    if not (bt and type(bt.GetBuffInfo) == "function") then
      return nil
    end
    local ok, v1, v2, v3 = pcall(Atlas.ClientStatCache, bt.GetBuffInfo, buffName)
    if not ok then
      return nil
    end
    return v1, v2, v3
  end

  local function readLiveHiveBalloonPollen()
    local ok, result = pcall(function()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local sp = lp and lp:FindFirstChild("SpawnPos")
      local spVal = sp and sp.Value
      local balloons = workspace and workspace:FindFirstChild("Balloons")
      local hiveBalloons = balloons and balloons:FindFirstChild("HiveBalloons")
      if spVal and spVal.Position and hiveBalloons then
        local spawnX = spVal.Position.X
        for _, b in ipairs(hiveBalloons:GetChildren()) do
          local root = b:FindFirstChild("BalloonRoot")
          local rootPos = root and root.Position
          if rootPos and math.abs(rootPos.X - spawnX) < 2.5 then
            local body = b:FindFirstChild("BalloonBody")
            local attach = body and body:FindFirstChild("GuiAttach")
            local gui = attach and attach:FindFirstChild("Gui")
            local bar = gui and gui:FindFirstChild("Bar")
            local lbl = bar and bar:FindFirstChild("TextLabel")
            if lbl and type(lbl.Text) == "string" then
              local raw = string.gsub(lbl.Text, "[,%s]", "")
              local num = tonumber(raw)
              if not num then
                local nPart, suf = string.match(raw, "^([%d%.]+)([KkMmBbTt])$")
                if nPart then
                  local mult = ({ K = 1e3, M = 1e6, B = 1e9, T = 1e12 })[string.upper(suf)]
                  if mult then
                    num = tonumber(nPart) and (tonumber(nPart) * mult) or nil
                  end
                end
              end
              if num then
                return num
              end
            end
          end
        end
      end
      return nil
    end)
    return ok and result or nil
  end

  local function getHiveBalloonStat()
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    local hb = nil
    if csc and type(csc.Get) == "function" then
      local ok1, v1 = pcall(Atlas.ClientStatCache, csc.Get, csc, "HiveBalloon")
      if ok1 and v1 ~= nil and v1 ~= false then
        hb = v1
      else
        local ok2, v2 = pcall(Atlas.ClientStatCache, csc.Get, nil, "HiveBalloon")
        if ok2 and v2 ~= nil and v2 ~= false then
          hb = v2
        end
      end
    end
    if hb ~= nil and hb ~= false then
      if type(hb) == "table" and hb.Pollen ~= nil and (tonumber(hb.Pollen) or 0) <= 0 then
        local livePol = readLiveHiveBalloonPollen()
        if not (livePol and livePol > 0) then
          return nil
        end
      end
      return hb
    end
    local livePol = readLiveHiveBalloonPollen()
    if livePol and livePol > 0 then
      return { Pollen = livePol }
    end
    return nil
  end

  local function clearHoneyMaskConvertLock()
    if Atlas.State then
      Atlas.State._honeyMaskConvertMode = nil
      Atlas.State._honeyMaskConvertUntil = nil
      Atlas.State._honeyMaskEquippedAt = nil
    end
  end

  -- === ConvertPollen helper ===
  do
    local convertWaitStart = nil

    local function checkPollenPctAndWaitTimer()
      local pct = getPollenPct()
      local cCfg = Atlas.Config.convert
      if cCfg.wait then
        local threshold = cCfg.honeyat >= 95 and 95 or cCfg.honeyat
        if not convertWaitStart then
          if pct >= threshold then
            convertWaitStart = os.clock()
            return pct
          end
        elseif pct < threshold then
          convertWaitStart = nil
          return pct
        end
      end
      return pct
    end

    local function resetIfFarFromHive()
      if not (Atlas.Player and Atlas.Player.HRP) then
        return nil
      end
      local spawnPos = getSpawnPos()
      if not spawnPos then
        return nil
      end
      local dx = spawnPos.X - Atlas.Player.HRP.Position.X
      local dz = spawnPos.Z - Atlas.Player.HRP.Position.Z
      if (dx * dx + dz * dz) > 81 then
        if Atlas.State then
          Atlas.State._intentionalReset = os.clock() + 18
        end
        pcall(Atlas.Player.ResetCharacter, 15)
        if Atlas.State then
          Atlas.State._intentionalReset = nil
        end
        return true
      end
      return nil
    end

    local function tryWhirligig(ctx, activeTimes)
      local spawnPos = getSpawnPos()
      if type(activeTimes) ~= "table" or not spawnPos or not (Atlas.Player and Atlas.Player.HRP) then
        return true
      end
      if (activeTimes.Whirligig and (os.time() - activeTimes.Whirligig) <= 180)
        or (spawnPos - Atlas.Player.HRP.Position).Magnitude <= 9
        or not hasInventoryItem("Whirligig") then
        return true
      end
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Whirligig" })
      activeTimes.Whirligig = os.time()
      local startClock = os.clock()
      while Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled or (os.clock() - startClock) > 4 or not (Atlas.Player and Atlas.Player.HRP) then
          return nil
        end
        local dx = spawnPos.X - Atlas.Player.HRP.Position.X
        local dz = spawnPos.Z - Atlas.Player.HRP.Position.Z
        if (dx * dx + dz * dz) < 81 then
          return true
        end
      end
      return true
    end

    local function isBubbleBloatFull()
      local bt = Atlas.GameModules and Atlas.GameModules.BuffTile
      if not (bt and type(bt.GetBuffTile) == "function") then
        return false
      end
      local ok, full = pcall(function()
        local tile = Atlas.ClientStatCache(bt.GetBuffTile, "Bubble Bloat")
        local bg = tile and tile.Obj and tile.Obj:FindFirstChild("BG")
        local bgBar = bg and bg:FindFirstChild("Bar")
        return bgBar ~= nil and bgBar.Size.Y.Scale > 0.8
      end)
      return ok and full == true
    end

    Atlas.Features.EnsureHoneyMaskForConvert = function(ctx, allowActions, convertMode)
      local cCfg = Atlas.Config and Atlas.Config.convert
      if not (allowActions and cCfg and cCfg.honeymask) then
        return false
      end
      if Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Honey Mask") then
        if Atlas.State then
          Atlas.State._honeyMaskConvertMode = convertMode or Atlas.State._honeyMaskConvertMode or "honey"
          Atlas.State._honeyMaskConvertUntil = os.clock() + 90
          Atlas.State._honeyMaskEquippedAt = os.clock()
        end
        return false
      end
      if Atlas.Features.OwnsGear and not Atlas.Features.OwnsGear("Honey Mask") then
        return false
      end
      if Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff("Honey Mask") then
        return false
      end
      if Atlas.State then
        local okEqH, eqAcc = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "EquippedAccessories")
        local curHat = (okEqH and type(eqAcc) == "table" and type(eqAcc.Hat) == "string") and eqAcc.Hat or nil
        if curHat and curHat ~= "" and curHat ~= "Honey Mask" then
          Atlas.State._preConvertMask = curHat
        end
      end
      if Atlas.TaskManager then Atlas.TaskManager.status = nil end
      setLiveAction("Equipping Honey Mask for Convert", "convert")
      local failed = Atlas.Features.EquipGear(ctx, "Honey Mask")
      clearLiveAction("Equipping Honey Mask for Convert")
      if failed and ctx and (ctx.cancelled or ctx.cancelled2) then
        return true
      end
      if not failed then
        if Atlas.State then
          Atlas.State._honeyMaskConvertMode = convertMode or Atlas.State._honeyMaskConvertMode or "honey"
          Atlas.State._honeyMaskConvertUntil = os.clock() + 90
          Atlas.State._honeyMaskEquippedAt = os.clock()
        end
        -- Clear transient task2 cancellations raised while walking to MasterRoomShop so convert proceeds directly to Hive
        if ctx and not ctx.cancelled and ctx.cancelled2 then
          ctx.cancelled2 = nil
        end
      end
      return false
    end

    local function prepareBalloonConvert(ctx, activeTimes, allowActions, isConvertingNow)
      local cCfg = Atlas.Config.convert
      if Atlas.Features.EnsureHoneyMaskForConvert(ctx, allowActions, "balloon") then
        return "restart"
      end
      if allowActions and cCfg.instant and cCfg.instants and cCfg.instants.Whirligig and not tryWhirligig(ctx, activeTimes) then
        return "restart"
      end
      if not isConvertingNow and (cCfg.resetconvert or cCfg.reset) and resetIfFarFromHive() then
        return "balloon"
      end
      return "balloon"
    end

    Atlas.Features.ConvertPollen = function(ctx, allowActions, isConvertingNow, forceConvert, allowBalloonContinue)
      if ctx.cancelled or ctx.cancelled2 then
        return
      end
      local pct = checkPollenPctAndWaitTimer()
      local cCfg = Atlas.Config.convert
      local activeTimes = nil
      local hiveBalloon = cCfg.balloon and getHiveBalloonStat() or nil

      -- Committed Honey Mask convert lock: once Honey Mask is equipped for a balloon/honey convert,
      -- NEVER drop the convert due to transient capacity spike (Micro-Converter/Coconut cooldown),
      -- Pop Star/Tidal Surge/Festive Blessing, convertfield, wait timer, or Bubble Bloat decay —
      -- otherwise Task:mask immediately sprints back to Diamond Mask causing an infinite ping-pong loop!
      local pendingMode = Atlas.State and Atlas.State._honeyMaskConvertMode
      local pendingUntil = Atlas.State and Atlas.State._honeyMaskConvertUntil or 0
      if pendingMode then
        local inHoneyGrace = Atlas.State and Atlas.State._honeyMaskEquippedAt
          and (os.clock() - Atlas.State._honeyMaskEquippedAt) <= 5
        local wearingHoney = (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Honey Mask")) or inHoneyGrace
        if pendingUntil <= os.clock() or not (cCfg and cCfg.honeymask) or not wearingHoney then
          clearHoneyMaskConvertLock()
          pendingMode = nil
        elseif pendingMode == "balloon" then
          if hiveBalloon then
            if allowActions and not isConvertingNow then
              activeTimes = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
              if type(activeTimes) ~= "table" then activeTimes = {} end
              if cCfg.instant and cCfg.instants and cCfg.instants.Whirligig and not tryWhirligig(ctx, activeTimes) then
                return "restart"
              end
              if (cCfg.resetconvert or cCfg.reset) and resetIfFarFromHive() then
                return "balloon"
              end
            end
            return "balloon"
          elseif cCfg.honey and pct > 0 then
            Atlas.State._honeyMaskConvertMode = "honey"
            return "honey"
          else
            clearHoneyMaskConvertLock()
            pendingMode = nil
          end
        elseif pendingMode == "honey" then
          if pct > 0 then
            if allowActions and not isConvertingNow then
              activeTimes = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
              if type(activeTimes) ~= "table" then activeTimes = {} end
              if cCfg.instant and cCfg.instants and cCfg.instants.Whirligig and not tryWhirligig(ctx, activeTimes) then
                return "restart"
              end
              if (cCfg.resetconvert or cCfg.reset) then
                resetIfFarFromHive()
              end
            end
            return "honey"
          elseif hiveBalloon and allowBalloonContinue then
            Atlas.State._honeyMaskConvertMode = "balloon"
            return "balloon"
          else
            clearHoneyMaskConvertLock()
            pendingMode = nil
          end
        end
      end

      if allowActions then
        activeTimes = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
        if type(activeTimes) ~= "table" then
          activeTimes = {}
        end
        if activeTimes.Coconut and (os.time() - activeTimes.Coconut) < 10 then
          return
        end
        if activeTimes["Micro-Converter"] and (os.time() - activeTimes["Micro-Converter"]) < 5 then
          return
        end

        local hasFestiveBlessing = safeBuffInfo("Festive Blessing")
        if not hasFestiveBlessing then
          local inCurField = Atlas.State.CurrentField and Atlas.Player and Atlas.Player.HRP
            and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField

          if cCfg.instant and cCfg.instants and pct >= cCfg.honeyat then
            if cCfg.instants["Micro Converter"] or cCfg.instants["Micro-Converter"] then
              local lastMc = activeTimes["Micro-Converter"]
              if not (lastMc and (os.time() - lastMc) < 5) and inCurField then
                local okMc, mcCount = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "Micro-Converter" })
                if okMc and type(mcCount) == "number" and mcCount > 0 then
                  Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Micro-Converter" })
                  activeTimes["Micro-Converter"] = os.time()
                  return
                end
              end
            end

            if cCfg.instants["Honey Wreath"] and Atlas.State.IsBeesmas
              and Atlas.Features.DoToy
              and (Atlas.State.Trackers._honeyWreathBackoff or 0) <= os.clock() then
              local toysFolder = workspace and workspace:FindFirstChild("Toys")
              local wreathObj = toysFolder and toysFolder:FindFirstChild("Honey Wreath")
              local wreathPlat = wreathObj and wreathObj:FindFirstChild("Platform")
              if wreathObj and wreathPlat then
                local okBtn, btnText, btnColor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, wreathObj)
                if okBtn and btnText and btnColor ~= "Red" then
                  if Atlas.Config.beesmas and Atlas.Config.beesmas.honeymaskwreath
                    and not (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Honey Mask"))
                    and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear("Honey Mask"))
                    and not (Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff("Honey Mask")) then
                    Atlas.Features.EquipGear(ctx, "Honey Mask")
                    if ctx.cancelled then return "restart" end
                  end
                  Atlas.State.Trackers._honeyWreathBackoff = os.clock() + 15
                  if Atlas.TaskManager then Atlas.TaskManager.status = nil end
                  local res = Atlas.Features.DoToy(ctx, { Name = "Honey Wreath", Position = wreathPlat.Position })
                  if res ~= "skip" and res ~= "failed" then
                    return "restart"
                  end
                end
              end
            end

            if cCfg.instants["Ticket Converters"]
              and Atlas.Features.DoToy
              and hasInventoryItem("Ticket")
              and (Atlas.State.Trackers._ticketConvBackoff or 0) <= os.clock() then
              local toysFolder = workspace and workspace:FindFirstChild("Toys")
              local hrpNow = Atlas.Player and Atlas.Player.HRP
              if toysFolder and hrpNow then
                local bestName, bestPos, bestDistSq = nil, nil, math.huge
                for _, toyObj in ipairs(toysFolder:GetChildren()) do
                  if toyObj and type(toyObj.Name) == "string" and string.find(toyObj.Name, "Instant Converter", 1, true) then
                    local plat = toyObj:FindFirstChild("Platform")
                    local beeCntNow = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
                    local zoneReq = (plat and Atlas.Movement and Atlas.Movement.GetZoneBeeRequirement)
                      and (Atlas.Movement.GetZoneBeeRequirement(plat.Position) or 0) or 0
                    if plat and zoneReq <= beeCntNow then
                      local okBtn, btnText, btnColor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
                      if okBtn and btnText and btnColor ~= "Red" then
                        local dx = plat.Position.X - hrpNow.Position.X
                        local dz = plat.Position.Z - hrpNow.Position.Z
                        local dSq = dx * dx + dz * dz
                        if dSq < bestDistSq then
                          bestDistSq = dSq
                          bestName = toyObj.Name
                          bestPos = plat.Position
                        end
                      end
                    end
                  end
                end
                if bestName and bestPos then
                  Atlas.State.Trackers._ticketConvBackoff = os.clock() + 15
                  if Atlas.TaskManager then Atlas.TaskManager.status = nil end
                  local res = Atlas.Features.DoToy(ctx, { Name = bestName, Position = bestPos })
                  if res ~= "skip" and res ~= "failed" then
                    return "restart"
                  end
                end
              end
            end
          end

          if Atlas.Config.beesmas and Atlas.Config.beesmas.snowflake and hasInventoryItem("Snowflake")
            and pct >= (Atlas.Config.beesmas.snowflakeat or 95)
            and (not activeTimes.Snowflake or (os.time() - activeTimes.Snowflake) > 3)
            and inCurField
            and not safeBuffInfo("Cool Breeze") then
            Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Snowflake" })
            activeTimes.Snowflake = os.time()
            return
          end

          if cCfg.coconut and pct >= (cCfg.coconutat or 85)
            and (not activeTimes.Coconut or (os.time() - activeTimes.Coconut) > 10)
            and hasInventoryItem("Coconut")
            and inCurField then
            Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Coconut" })
            activeTimes.Coconut = os.time()
            return
          end
        end

        local afCfg = Atlas.Config.autofarm
        if (afCfg.pop and (safeBuffInfo("Pop Star Aura")
          or safeBuffInfo("Tidal Surge")))
          or (afCfg.scorching and safeBuffInfo("Scorching Star Aura"))
          or (afCfg.gummy and safeBuffInfo("Gummy Star Aura"))
          or safeBuffInfo("Festive Blessing") then
          return
        end
      end

      if isConvertingNow and hiveBalloon and not forceConvert then
        local blessingStart = safeBuffInfo("Balloon Blessing")
        local needBalloonForBlessing = (not blessingStart) or ((3600 - (os.time() - blessingStart)) <= cCfg.balloonat * 60)
        if allowBalloonContinue or needBalloonForBlessing
          or (cCfg.balloonbag and (not cCfg.balloonbloat or isBubbleBloatFull()))
          or (not cCfg.balloonbag and cCfg.balloonbloat and isBubbleBloatFull()) then
          if Atlas.Features.EnsureHoneyMaskForConvert(ctx, allowActions, "balloon") then
            return "restart"
          end
          return "balloon"
        end
      end

      if isConvertingNow and (forceConvert or cCfg.honey or cCfg.balloon) and pct > 0 then
        if Atlas.Features.EnsureHoneyMaskForConvert(ctx, allowActions, "honey") then
          return "restart"
        end
        return "honey"
      end

      if hiveBalloon then
        local blessingStart = safeBuffInfo("Balloon Blessing")
        if not blessingStart or (3600 - (os.time() - blessingStart)) <= cCfg.balloonat * 60 then
          return prepareBalloonConvert(ctx, activeTimes, allowActions, isConvertingNow)
        end
      end

      if cCfg.wait then
        if not convertWaitStart then
          return
        end
        if (os.clock() - convertWaitStart) < cCfg.waittime then
          return
        end
      end

      if not hiveBalloon and not cCfg.honey then
        return
      end
      if pct < cCfg.honeyat then
        return
      end

      if cCfg.convertfield then
        local inCurField = Atlas.State.CurrentField and Atlas.Player and Atlas.Player.HRP
          and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField
        local nearMaster = Atlas.Player and Atlas.Player.HRP
          and (Atlas.Player.HRP.Position - Atlas.Data.Shops.MasterRoomShop).Magnitude < 20
        if not (inCurField or nearMaster) then
          return
        end
      end

      if hiveBalloon then
        if cCfg.balloonbag and (not cCfg.balloonbloat or isBubbleBloatFull()) then
          return prepareBalloonConvert(ctx, activeTimes, allowActions, isConvertingNow)
        end
        if not cCfg.balloonbag and cCfg.balloonbloat and isBubbleBloatFull() then
          return prepareBalloonConvert(ctx, activeTimes, allowActions, isConvertingNow)
        end
      end

      if cCfg.honey and not safeBuffInfo("Festive Blessing") then
        if Atlas.Features.EnsureHoneyMaskForConvert(ctx, allowActions, "honey") then
          return "restart"
        end
        if allowActions and cCfg.instant and cCfg.instants and cCfg.instants.Whirligig and not tryWhirligig(ctx, activeTimes) then
          return "restart"
        end
        if cCfg.resetconvert or cCfg.reset then
          resetIfFarFromHive()
        end
        return "honey"
      end
      return
    end
  end

  -- === Task: avoidmondo ===
  Atlas.TaskManager:Add("avoidmondo", function(ctx)
    if Atlas.State.CurrentField == "Mountain Top Field" and Atlas.State.Trackers.mondo then
      if not Atlas.State.Trackers.mondo.Parent then
        Atlas.State.Trackers.mondo = nil
        Atlas.TaskManager.tasks.avoidmondo = nil
        return
      end
      local hrp = Atlas.State.Trackers.mondo:FindFirstChild("HumanoidRootPart")
      if hrp then
        local cCfg = Atlas.Config.combat
        local useStingers = cCfg.stingers and cCfg.stingers2 and cCfg.stingers2["Mondo Chick"]
        local useStarSaw = cCfg.starsaw and cCfg.starsaw2 and cCfg.starsaw2["Mondo Chick"]
        local pHrp = Atlas.Player and Atlas.Player.HRP
        local inMondoField = pHrp and Atlas.Movement and Atlas.Movement.RawHelper
          and Atlas.Movement.RawHelper(pHrp.Position) == "Mountain Top Field"
        if inMondoField and (useStingers or useStarSaw) then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = useStingers, StarSaw = useStarSaw })
        end
        ctx.avoid = ctx.avoid or {}
        ctx.avoid[hrp] = 40
        ctx.range = nil
        ctx.ignoremask = true
        ctx.ignoremats = true
        ctx.ignoreconvert = true
        ctx.ignoresprinklers = true
        ctx.ignoreavoidmobs = true
        ctx.ignorestatus = true
      end
    end
  end, true, "avoidmondo", { "ignorefield" })

  -- === Task: avoidsnail ===
  Atlas.TaskManager:Add("avoidsnail", function(ctx)
    if Atlas.State.CurrentField ~= "Stump Field" then
      return
    end
    local prev = Atlas.State.Trackers.snailold
    if prev then
      if prev[1] and prev[1].Parent and prev[2] and prev[2].Parent then
        local cCfg = Atlas.Config.combat
        local useStingers = cCfg.stingers and cCfg.stingers2 and cCfg.stingers2["Stump Snail"]
        local useStarSaw = cCfg.starsaw and cCfg.starsaw2 and cCfg.starsaw2["Stump Snail"]
        local pHrp = Atlas.Player and Atlas.Player.HRP
        local inStumpField = pHrp and Atlas.Movement and Atlas.Movement.RawHelper
          and Atlas.Movement.RawHelper(pHrp.Position) == "Stump Field"
        if inStumpField and (useStingers or useStarSaw) then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = useStingers, StarSaw = useStarSaw })
        end
        ctx.avoid = ctx.avoid or {}
        ctx.avoid[prev[2]] = 25
        ctx.range = nil
        ctx.ignoremask = true
        ctx.ignoremats = true
        ctx.ignoreconvert = true
        ctx.ignoresprinklers = true
        ctx.ignoreavoidmobs = true
        ctx.ignorestatus = true
        return
      end
      Atlas.State.Trackers.snailold = nil
    end

    local pending = false
    for snail in pairs(Atlas.State.Trackers.stumpsnail) do
      if not snail or not snail.Parent then
        Atlas.State.Trackers.stumpsnail[snail] = nil
      else
        local target = snail:FindFirstChild("Target")
        local hrp = snail:FindFirstChild("HumanoidRootPart")
        if not (hrp and target and target.Value) then
          pending = true
        elseif target.Value.Name == Atlas.Player.LocalPlayer.Name then
          Atlas.State.Trackers.snailold = { snail, hrp }
          return true
        end
      end
    end
    if not pending then
      Atlas.TaskManager.tasks.avoidsnail = nil
    end
  end, true, "avoidsnail", { "ignorefield" })

  -- === Task: avoidvicious ===
  Atlas.TaskManager:Add("avoidvicious", function(ctx)
    local prev = Atlas.State.Trackers.viciousold
    if prev then
      if prev[1] and prev[1].Parent and prev[2] and prev[2].root and prev[2].root.Parent and prev[2].field == Atlas.State.CurrentField then
        ctx.avoid = ctx.avoid or {}
        ctx.origin = prev[2].root.Position
        ctx.range = 30
        for ak, av in pairs(Atlas.State.Trackers.avoid) do
          ctx.avoid[ak] = av
        end
        ctx.ignoremask = true
        ctx.ignoremats = true
        ctx.ignoreconvert = true
        ctx.ignoresprinklers = true
        ctx.ignoreavoidmobs = true
        ctx.ignorestatus = true
        if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, Atlas.State.Trackers.avoid) then
          return true
        end
        local spikes = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.viciousSpikes
        if type(spikes) == "table" then
          local refPos = prev[2].root and prev[2].root.Parent and prev[2].root.Position
          for th, info in pairs(spikes) do
            local tPart = info and info.part
            if not th or not th.Parent or not tPart or not tPart.Parent then
              spikes[th] = nil
            elseif (tonumber(tPart.Transparency) or 1) < 0.85 then
              local tPos = tPart.Position
              if not refPos or (tPos - refPos).Magnitude <= 95 then
                ctx.loot = true
                ctx.origin = tPos + Vector3.new(0, 0, 5)
                ctx.range = 18
                break
              end
            end
          end
        end
        return
      end
      Atlas.State.Trackers.viciousold = nil
    end

    local pools = { Atlas.State.Trackers.viciousgifted, Atlas.State.Trackers.vicious }
    for _, pool in ipairs(pools) do
      for obj, info in pairs(pool) do
        if ctx.cancelled then
          return true
        elseif not obj or not obj.Parent or not (info and info.root and info.root.Parent) then
          pool[obj] = nil
        elseif Atlas.State.CurrentField == info.field then
          Atlas.State.Trackers.viciousold = { obj, info }
          return true
        end
      end
    end
  end, true, "avoidvicious", { "ignorefield" })

  -- === Task: avoidaphid ===
  Atlas.TaskManager:Add("avoidaphid", function(ctx)
    local prev = Atlas.State.Trackers.aphidold
    if prev then
      if prev[1] and prev[1].Parent and prev[2] and prev[2].root and prev[2].root.Parent and prev[2].field == Atlas.State.CurrentField then
        local root = prev[2].root
        ctx.avoid = ctx.avoid or {}
        ctx.avoid[root] = 20
        ctx.origin = root.Position
        ctx.range = 60
        ctx.ignoremask = true
        ctx.ignoremats = true
        ctx.ignoreconvert = true
        ctx.ignoresprinklers = true
        ctx.ignoreavoidmobs = true
        ctx.ignorestatus = true
        return
      end
      Atlas.State.Trackers.aphidold = nil
    end
    for obj, info in pairs(Atlas.State.Trackers.aphid) do
      if not obj or not obj.Parent or not (info and info.root and info.root.Parent) then
        Atlas.State.Trackers.aphid[obj] = nil
      elseif Atlas.State.CurrentField == info.field then
        Atlas.State.Trackers.aphidold = { obj, info }
        return true
      end
    end
  end, true, "avoidaphid", { "ignorefield" })

  -- === Task: convert ===
  do
    local initialHive = Atlas.Player.Hive
    Atlas.TaskManager:Add("convert", function(ctx, forceConvert)
      local hive = resolvePlayerHive(initialHive)
      if not hive then
        return
      end
      if not forceConvert and Atlas.State and Atlas.State.Trackers and (Atlas.State.Trackers.convertBackoffUntil or 0) > os.clock() then
        return
      end
      if not (forceConvert or Atlas.Config.convert.honey or Atlas.Config.convert.balloon) then
        return
      end
      local curPhase0 = getHivePhase(hive)
      local isConvNow0 = (type(curPhase0) == "string" and curPhase0 ~= "" and curPhase0 ~= "Idle")
      local mode = Atlas.Features.ConvertPollen(ctx, true, isConvNow0, forceConvert, false)
      if not mode then
        if forceConvert then
          if Atlas.Features.EnsureHoneyMaskForConvert and Atlas.Features.EnsureHoneyMaskForConvert(ctx, true, "honey") then
            return true
          end
          mode = "honey"
        else
          return
        end
      end
      if mode == "restart" then
        return true
      end

      if Atlas.Features and Atlas.Features.RecordFieldExit then
        pcall(Atlas.Features.RecordFieldExit, "convert")
      end
      if Atlas.TaskManager then
        Atlas.TaskManager.status = "convert"
      end
      local convStartAt = os.clock()
      local convStartPct = getPollenPct()
      local reachedHive = false
      local function finishConvert(ret, clearLock)
        if clearLock then
          clearHoneyMaskConvertLock()
        end
        if Atlas.TaskManager and Atlas.TaskManager.status == "convert" then
          Atlas.TaskManager.status = nil
        end
        if Atlas.State then
          Atlas.State._statusNeedsFarmRefresh = true
        end
        if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
          local convEndPct = getPollenPct()
          local convDur = os.clock() - convStartAt
          local droppedPct = convStartPct - convEndPct
          local isCancelled = (ctx and (ctx.cancelled or ctx.cancelled2)) == true
          local isNoop = reachedHive and (convDur >= 5) and (convStartPct >= 25) and (droppedPct < 5) and (mode == "honey")
          local cancelBy = isCancelled and (Atlas.State and Atlas.State._lastCancelReason or "unknown") or nil
          local dedupK = isNoop and "convert_noop"
            or ((isCancelled and convDur < 0.5 and convStartPct <= 0.1 and convEndPct <= 0.1) and "convert_cancel_burst" or nil)
          pcall(Atlas.Telemetry.Emit, isNoop and "anomaly" or "convert_result", isNoop and "warn" or "info", {
            type = isNoop and "convert_noop" or nil,
            mode = tostring(mode),
            dur = math.floor(convDur * 10) / 10,
            startPct = math.floor(convStartPct * 10) / 10,
            endPct = math.floor(convEndPct * 10) / 10,
            reachedHive = reachedHive,
            cancelled = isCancelled,
            cancelBy = cancelBy,
          }, dedupK)
        end
        clearLiveAction()
        return ret
      end
      Atlas.UI.Console.status(true, "Converting", mode)
      setLiveAction("Walking to Hive (" .. tostring(math.floor(getPollenPct())) .. "% bag)", "convert")
      local failPresses = 0
      local lastConvPollen = nil
      local lastConvProgressAt = os.clock()
      local lastBalloonRefreshAt = 0
      local retriedNudge = false
      local allowBalloonCont = (mode == "balloon")
      while not (ctx.cancelled or ctx.cancelled2) do
        local contMode = Atlas.Features.ConvertPollen(ctx, nil, true, forceConvert, allowBalloonCont)
        if not contMode then
          break
        end
        if contMode == "balloon" then
          allowBalloonCont = true
        end
        if not Atlas.Services.RunService.Heartbeat:Wait() then
          break
        end
        hive = resolvePlayerHive(hive)
        local hiveSpawn = getSpawnPos()
        if not hive or not hiveSpawn or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
          local keepActive = Atlas.State and Atlas.State._honeyMaskConvertMode ~= nil
          return finishConvert(keepActive and true or nil)
        end
        -- Walk to hiveSpawn (proven standing coordinate on nav_graph); NEVER index .Position directly on hive.Platform.Value (Model)!
        if not Atlas.Movement.WalkTo(ctx, hiveSpawn, "Hive", nil, nil, true) then
          return finishConvert(true)
        end
        reachedHive = true
        -- Precision platform approach (<= 4.5 studs) with arrival braking so high WS never overshoots the hive pad
        local pPos = getHivePlatformPos(hive, hiveSpawn)
        if pPos and Atlas.Player and Atlas.Player.HRP then
          local hpdx = pPos.X - Atlas.Player.HRP.Position.X
          local hpdz = pPos.Z - Atlas.Player.HRP.Position.Z
          if (hpdx * hpdx + hpdz * hpdz) > 20.25 then
            Atlas.Movement.MoveInField(nil, ctx, Vector3.new(pPos.X, hiveSpawn.Y, pPos.Z), 4.0, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true })
            Atlas.Movement.SafeMove(0, 0)
          end
        end
        local convPct = math.floor(getPollenPct())
        if allowBalloonCont and convPct <= 0 then
          setLiveAction("Converting Hive Balloon", "convert")
        else
          setLiveAction("Converting Pollen at Hive (" .. tostring(convPct) .. "%)", "convert")
        end
        if Atlas.Webhooks and Atlas.Webhooks.hourstart and Atlas.Webhooks.laststatus ~= 2
          and Atlas.Webhooks.graph and Atlas.Webhooks.graph.status_changes
          and (Atlas.Config.webhook.graph or Atlas.Config.webhook.dashboard) then
          Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 2
          Atlas.Webhooks.laststatus = 2
        end
        if Atlas.Config.convert.balloon and Atlas.Config.convert.enzymes
          and getHiveBalloonStat() then
          Atlas.Features.UseBuffs({ Skip = true, Enzymes = true })
        end
        if Atlas.Config.beesmas.coolbreeze and not safeBuffInfo("Cool Breeze") then
          local activeTimes = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
          if type(activeTimes) ~= "table" then activeTimes = {} end
          local lastSf = activeTimes.Snowflake
          if hasInventoryItem("Snowflake") and (not lastSf or (os.time() - lastSf) > 3) then
            Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Snowflake" })
            activeTimes.Snowflake = os.time()
          end
        end

        if getHivePhase(hive) == "Idle" then
          lastConvProgressAt = os.clock()
          retriedNudge = false
          local platValNow = getHivePlatformObj(hive)
          if platValNow then
            pcall(Atlas.ClientStatCache, Atlas.Modules.Hives, Atlas.Player.LocalPlayer, platValNow)
          end
          local pressWait = os.clock()
          while not (ctx.cancelled or ctx.cancelled2) and getHivePhase(hive) == "Idle" and (os.clock() - pressWait) < 2 do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          if getHivePhase(hive) == "Idle" then
            failPresses = failPresses + 1
            if failPresses == 1 or failPresses == 3 then
              refreshStatCacheSafe()
              -- If HiveBalloon was stale/gone and bag is empty, finish immediately instead of stalling 6 attempts
              local polChk = getPollenPct()
              local hbChk = allowBalloonCont and Atlas.Config.convert.balloon and getHiveBalloonStat()
              if polChk <= 0 and not hbChk then
                break
              end
            end
            Atlas.UI.Console.error("Failed to press convert button (" .. tostring(failPresses) .. "/6)")
            if failPresses == 3 and Atlas.Player.HRP then
              local nudgePos = getHivePlatformPos(hive, hiveSpawn)
              if nudgePos then
                Atlas.Movement.MoveInField(nil, ctx, Vector3.new(nudgePos.X, hiveSpawn.Y, nudgePos.Z), 3.0, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true })
                Atlas.Movement.SafeMove(0, 0)
              end
            elseif failPresses >= 6 then
              if Atlas.State and Atlas.State.Trackers then
                Atlas.State.Trackers.convertBackoffUntil = os.clock() + 15
              end
              Atlas.UI.Console.warn("[Convert]", "Hive stuck Idle after 6 attempts; backing off 15s")
              return finishConvert(true, true)
            end
          else
            failPresses = 0
          end
        else
          failPresses = 0
          local csNow = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
          local polNowObj = csNow and csNow:FindFirstChild("Pollen")
          local polNow = polNowObj and tonumber(polNowObj.Value) or 0
          local hbNow = allowBalloonCont and Atlas.Config.convert.balloon and getHiveBalloonStat() or nil
          local liveHbPol = hbNow and readLiveHiveBalloonPollen() or nil
          local hbPol = liveHbPol or (type(hbNow) == "table" and tonumber(hbNow.Pollen)) or nil
          if polNow <= 0 and hbNow and hbPol == nil then
            -- Active Hive Balloon has no numeric pollen reading: keep converting without false 38s abort
            lastConvProgressAt = os.clock()
          else
            local totalConvVal = polNow + (hbPol or 0)
            if lastConvPollen == nil or totalConvVal < lastConvPollen - 1e-3 or totalConvVal > lastConvPollen + 1e-3 then
              lastConvPollen = totalConvVal
              lastConvProgressAt = os.clock()
              retriedNudge = false
            else
              local stallSec = os.clock() - lastConvProgressAt
              if stallSec >= 25 and not retriedNudge then
                retriedNudge = true
                refreshStatCacheSafe()
                if Atlas.Player.HRP then
                  local nudgePos = getHivePlatformPos(hive, hiveSpawn)
                  if nudgePos then
                    Atlas.Movement.MoveInField(nil, ctx, Vector3.new(nudgePos.X, hiveSpawn.Y, nudgePos.Z), 3.0, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true })
                    Atlas.Movement.SafeMove(0, 0)
                  end
                end
              elseif stallSec >= 38 then
                if Atlas.State and Atlas.State.Trackers then
                  Atlas.State.Trackers.convertBackoffUntil = os.clock() + 15
                end
                Atlas.UI.Console.warn("[Convert]", "Hive conversion stalled >38s with zero progress; backing off 15s")
                return finishConvert(true, true)
              end
            end
          end
        end

        local tickWait = os.clock()
        while not (ctx.cancelled or ctx.cancelled2) and (os.clock() - tickWait) < 1 do
          local csFast = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
          local polFast = csFast and csFast:FindFirstChild("Pollen") and tonumber(csFast.Pollen.Value) or nil
          if polFast ~= nil and polFast <= 0 and getHivePhase(hive) == "Idle" then
            if allowBalloonCont and Atlas.Config.convert.balloon and (os.clock() - lastBalloonRefreshAt) >= 1.5 then
              lastBalloonRefreshAt = os.clock()
              refreshStatCacheSafe()
            end
            local hbFast = allowBalloonCont and Atlas.Config.convert.balloon and getHiveBalloonStat()
            if not hbFast then
              break
            end
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
      end

      local settleStart = os.clock()
      while not (ctx.cancelled or ctx.cancelled2) and (os.clock() - settleStart) < 1.5 do
        hive = resolvePlayerHive(hive)
        local elapsed = os.clock() - settleStart
        if elapsed >= 0.2 and getHivePhase(hive) == "Idle" then
          local pollenVal = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.CoreStats
            and Atlas.Player.LocalPlayer.CoreStats.Pollen and Atlas.Player.LocalPlayer.CoreStats.Pollen.Value or 0
          local hasHiveBalloon = allowBalloonCont and Atlas.Config.convert.balloon and getHiveBalloonStat()
          if pollenVal <= 0 and not hasHiveBalloon then
            break
          end
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end

      local finishedCleanly = (not ctx.cancelled and not ctx.cancelled2)
      if finishedCleanly and reachedHive then
        refreshStatCacheSafe()
        if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.OnHiveVisit then
          pcall(Atlas.Features.AutoProg.OnHiveVisit)
        end
      end
      return finishConvert(true, finishedCleanly)
    end, true, nil, { "combofield", "ignorefield", "ignoreconvert" })
  end

  Atlas.State.Timers.mask = function()
    clearHoneyMaskConvertLock()
    local cCfg = Atlas.Config and Atlas.Config.convert or {}
    local bCfg = Atlas.Config and Atlas.Config.beesmas or {}
    local needHoney = cCfg.honeymask or bCfg.honeymaskwreath
    Atlas.TaskManager:Cancel("convert", needHoney, Atlas.TaskManager.task2, "cancelled2")
    local hasDefaultMask = type(cCfg.defaultmask) == "string" and cCfg.defaultmask ~= ""
    local hasRequestedMask = Atlas.State and type(Atlas.State.RequestedMask) == "string" and Atlas.State.RequestedMask ~= ""
    local needMask = (Atlas.Config.combat and Atlas.Config.combat.demonmask) or needHoney or hasDefaultMask or hasRequestedMask
    Atlas.TaskManager:Cancel("mask", needMask, Atlas.TaskManager.task2, "cancelled2", true)
  end

  -- === Task: mask ===
  Atlas.TaskManager:Add("mask", function(ctx)
    local reqMask = Atlas.State and Atlas.State.RequestedMask
    local defMask = Atlas.Config and Atlas.Config.convert and Atlas.Config.convert.defaultmask
    local targetMask = nil
    if type(reqMask) == "string" and reqMask ~= "" then
      targetMask = reqMask
    elseif type(defMask) == "string" and defMask ~= "" and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear(defMask)) then
      targetMask = defMask
    elseif Atlas.State and type(Atlas.State._preConvertMask) == "string" and Atlas.State._preConvertMask ~= ""
      and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear(Atlas.State._preConvertMask)) then
      targetMask = Atlas.State._preConvertMask
    else
      targetMask = defMask
    end
    if type(targetMask) ~= "string" or targetMask == "" then
      return
    end
    if Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped(targetMask) then
      if reqMask and Atlas.State._requestedMaskOneShot then
        Atlas.State.RequestedMask = nil
        Atlas.State._requestedMaskOneShot = nil
      end
      return
    end
    -- Protect active/committed Honey Mask convert from being preempted back to Default Mask (Diamond Mask)
    if (not reqMask or reqMask == "") and targetMask ~= "Honey Mask" then
      local cCfgM = Atlas.Config and Atlas.Config.convert
      local inHoneyGrace = Atlas.State and Atlas.State._honeyMaskEquippedAt
        and (os.clock() - Atlas.State._honeyMaskEquippedAt) <= 5
      local wearingHoney = (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Honey Mask")) or inHoneyGrace
      if cCfgM and cCfgM.honeymask and wearingHoney then
        local hiveNow = resolvePlayerHive()
        local hivePhase = getHivePhase(hiveNow)
        if type(hivePhase) == "string" and hivePhase ~= "" and hivePhase ~= "Idle" then
          return
        end
        local pMode = Atlas.State and Atlas.State._honeyMaskConvertMode
        local pUntil = Atlas.State and Atlas.State._honeyMaskConvertUntil or 0
        if pMode and pUntil > os.clock() then
          if pMode == "balloon" and cCfgM.balloon and getHiveBalloonStat() then
            return
          elseif pMode == "honey" and getPollenPct() > 0 then
            return
          end
          clearHoneyMaskConvertLock()
        end
      end
    end
    if Atlas.Features.OwnsGear and not Atlas.Features.OwnsGear(targetMask) then
      return
    end
    if Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff(targetMask) then
      return
    end
    local apCfg = Atlas.Config and Atlas.Config.autoprog
    local apWalkLock = (apCfg and apCfg.enabled == true and apCfg.movement_mode == "Walk")
    local char = Atlas.Player and Atlas.Player.Character
    local hasGlider = (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Glider"))
      or Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "EquippedParachute") == "Glider"
      or (char and char:FindFirstChild("Glider") ~= nil)
    if apWalkLock and ((targetMask == "Demon Mask") or (targetMask == "Diamond Mask" and not hasGlider)) then
      return
    end
    if Atlas.TaskManager then Atlas.TaskManager.status = nil end
    setLiveAction("Equipping " .. targetMask, "prog")
    local failed = Atlas.Features.EquipGear(ctx, targetMask)
    clearLiveAction("Equipping " .. targetMask)
    if not failed and reqMask and Atlas.State._requestedMaskOneShot then
      Atlas.State.RequestedMask = nil
      Atlas.State._requestedMaskOneShot = nil
    end
    if failed then
      return true
    end
    return nil
  end, true, "mask", { "combofield", "ignoremask" })

  -- === Task: movetofield ===
  Atlas.TaskManager:Add("movetofield", function(ctx)
    if not (Atlas.Player and Atlas.Player.HRP) then
      return true
    end
    if Atlas.State.CurrentField and Atlas.Features and Atlas.Features.EnsureFieldTracked then
      pcall(Atlas.Features.EnsureFieldTracked, Atlas.State.CurrentField)
    end
    local pos = Atlas.Player.HRP.Position
    for _, bound in ipairs(Atlas.Data.FieldBounds) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if bound.min.X <= pos.X and pos.X <= bound.max.X
        and bound.min.Y <= pos.Y and pos.Y <= bound.max.Y
        and bound.min.Z <= pos.Z and pos.Z <= bound.max.Z then
        if bound.name ~= Atlas.State.CurrentField then
          break
        end
        if Atlas.Features and Atlas.Features.MarkFieldEntered then
          Atlas.Features.MarkFieldEntered(Atlas.State.CurrentField)
        end
        return
      end
    end

    if Atlas.TaskManager then
      Atlas.TaskManager.status = nil
    end
    local moveFieldAction = "Traveling to " .. tostring(Atlas.State.CurrentField or "Field")
    setLiveAction(moveFieldAction, "move")
    if (Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop).Magnitude < 500
      and not Atlas.Movement.TalkToNPC(ctx) then
      clearLiveAction(moveFieldAction)
      return true
    end
    local fieldPos = Atlas.State.CurrentFieldPos
    if not fieldPos then
      return
    end
    if Atlas.State.CurrentField == "Coconut Field" then
      fieldPos = fieldPos + Vector3.new(0, 0, -10)
    end
    if Atlas.Config.vars.movement ~= "Tween" and Atlas.State.CurrentFieldSize and Atlas.Player and Atlas.Player.HRP then
      local hp = Atlas.Player.HRP.Position
      local halfX = (Atlas.State.CurrentFieldSize.X or 60) * 0.5 + 24
      local halfZ = (Atlas.State.CurrentFieldSize.Z or 60) * 0.5 + 24
      if math.abs(hp.X - fieldPos.X) <= halfX and math.abs(hp.Z - fieldPos.Z) <= halfZ and math.abs(hp.Y - fieldPos.Y) <= 12 then
        -- Raycast guard so short-range field re-entry never walks straight into a fence or cliff wall
        local wallBlocked = false
        if workspace and type(workspace.Raycast) == "function" and type(RaycastParams) == "table" or type(RaycastParams) == "userdata" then
          local okRp, rp = pcall(RaycastParams.new)
          if okRp and rp then
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local excl = {}
            if Atlas.Player.Character then table.insert(excl, Atlas.Player.Character) end
            for _, fN in ipairs({ "Monsters", "Particles", "Collectibles", "FlowerZones" }) do
              local fO = workspace:FindFirstChild(fN)
              if fO then table.insert(excl, fO) end
            end
            rp.FilterDescendantsInstances = excl
            pcall(function() rp.RespectCanCollide = true end)
            rp.IgnoreWater = true
            local dirVec = Vector3.new(fieldPos.X - hp.X, 0, fieldPos.Z - hp.Z)
            if dirVec.Magnitude > 2 then
              local okHit, hit = pcall(workspace.Raycast, workspace, hp + Vector3.new(0, 1, 0), dirVec, rp)
              if okHit and hit and hit.Instance then
                local okC, canC = pcall(function() return hit.Instance.CanCollide end)
                if okC and canC == true then
                  wallBlocked = true
                end
              end
            end
          end
        end
        if not wallBlocked then
          Atlas.Movement.MoveInField(nil, ctx, fieldPos, 6)
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
          local afterP = Atlas.Player.HRP and Atlas.Player.HRP.Position
          if afterP and Atlas.Movement.RawHelper(afterP) == Atlas.State.CurrentField then
            if Atlas.Features and Atlas.Features.MarkFieldEntered then
              Atlas.Features.MarkFieldEntered(Atlas.State.CurrentField)
            end
            return
          end
        end
      end
    end

    if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled
      and Atlas.Features and Atlas.Features.AutoProg
      and Atlas.Features.AutoProg.NeedsPitStopCheck and Atlas.Features.AutoProg.NeedsPitStopCheck() then
      if Atlas.Features.AutoProg.WakeNow then
        Atlas.Features.AutoProg.WakeNow()
      end
      return true
    end

    local arrived = (Atlas.Config.vars.movement == "Tween" and Atlas.Movement.TweenTo(ctx, fieldPos))
      or (Atlas.Config.vars.movement ~= "Tween" and Atlas.Movement.FindPath(ctx, fieldPos, Atlas.State.CurrentField))
    clearLiveAction(moveFieldAction)
    if not arrived or not (Atlas.Player and Atlas.Player.HRP) then
      return true
    end

    local afterPos = Atlas.Player.HRP.Position
    local fZones = workspace and workspace:FindFirstChild("FlowerZones")
    for _, bound in ipairs(Atlas.Data.FieldBounds) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if bound.min.X <= afterPos.X and afterPos.X <= bound.max.X
        and bound.min.Y <= afterPos.Y and afterPos.Y <= bound.max.Y
        and bound.min.Z <= afterPos.Z and afterPos.Z <= bound.max.Z then
        local realPart = fZones and fZones:FindFirstChild(bound.name)
        if realPart then
          Atlas.State.CurrentFieldPart = realPart
        end
        if bound.name ~= Atlas.State.CurrentField then
          return true
        end
        if Atlas.Features and Atlas.Features.MarkFieldEntered then
          Atlas.Features.MarkFieldEntered(Atlas.State.CurrentField)
        end
        return
      end
    end
    return true
  end, true, nil, { "ignorefield" })

  -- === Task: graphstatus2 ===
  Atlas.TaskManager:Add("graphstatus2", function()
    if Atlas.Webhooks and Atlas.Webhooks.hourstart and Atlas.Webhooks.graph then
      if Atlas.Webhooks.laststatus ~= 1 and Atlas.Webhooks.graph.status_changes then
        Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 1
        Atlas.Webhooks.laststatus = 1
      end
      if Atlas.State.CurrentField and Atlas.Webhooks.lastfield ~= Atlas.State.CurrentField and Atlas.Webhooks.graph.field then
        Atlas.Webhooks.graph.field[tostring(os.time() - Atlas.Webhooks.hourstart)] = Atlas.State.CurrentField
        Atlas.Webhooks.lastfield = Atlas.State.CurrentField
      end
    end
  end, true, "graphstatus2", { "ignorestatus" })

  -- === Task: combococonut ===
  Atlas.TaskManager:Add("combococonut", function(ctx, waitTight)
    if Atlas.Config.autofarm.comboamount < 100 then
      local startTime, stack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Coconut Combo")
      if startTime and (os.time() - startTime) < 10 and stack >= Atlas.Config.autofarm.comboamount then
        return
      end
    end

    local combos = Atlas.State.Trackers.combococonut
    local fastMode = Atlas.Config.detected.fastcombococonut
    local nowClock = os.clock()
    local anySeen = false
    local chosenPos = nil

    if fastMode then
      for posKey, info in pairs(combos) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          combos[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              combos[posKey] = nil
            end
          end
          if info.Field then
            anySeen = true
            local rem = info.End - nowClock
            if info.Field == Atlas.State.CurrentField and (info.Points >= 30 or rem <= 1.5) then
              if not isAvoided(ctx, posKey) then
                chosenPos = posKey
                break
              end
            end
          end
        end
      end
    else
      local hrp = Atlas.Player and Atlas.Player.HRP
      for posKey, info in pairs(combos) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          combos[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              combos[posKey] = nil
            end
          end
          if info.Field then
            anySeen = true
            local skipForTime = false
            if waitTight and hrp then
              local dx = posKey.X - hrp.Position.X
              local dz = posKey.Z - hrp.Position.Z
              local dist = math.sqrt(dx * dx + dz * dz)
              local ws = math.max(1, getWalkSpeedForSmart("smartcombo"))
              if (info.End - (nowClock + dist / ws)) > 1 then
                skipForTime = true
              end
            end
            if not skipForTime and info.Field == Atlas.State.CurrentField and not isAvoided(ctx, posKey) then
              chosenPos = posKey
              break
            end
          end
        end
      end
    end

    if not chosenPos then
      if not anySeen then
        Atlas.TaskManager.tasks.combococonut = nil
      end
      return
    end
    setLiveAction("Catching Combo Coconut" .. fieldTag(), "farm")

    local boostedTask2, prevTask2Prio = nil, nil
    local function restoreTask2Prio()
      if boostedTask2 then
        boostedTask2.priority = prevTask2Prio
        boostedTask2 = nil
      end
    end

    if fastMode then
      if Atlas.TaskManager and Atlas.TaskManager.task2 then
        boostedTask2 = Atlas.TaskManager.task2
        prevTask2Prio = boostedTask2.priority
        boostedTask2.priority = Atlas.TaskManager.priority.preciseavoid
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        restoreTask2Prio()
        return true
      end
      local dx = chosenPos.X - Atlas.Player.HRP.Position.X
      local dz = chosenPos.Z - Atlas.Player.HRP.Position.Z
      local distSq = dx * dx + dz * dz
      if distSq > 64 then
        local safeY = math.max(chosenPos.Y + 3, Atlas.Player.HRP.Position.Y)
        local tw = Atlas.Services.TweenService:Create(
          Atlas.Player.HRP,
          TweenInfo.new(math.sqrt(distSq) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
          { CFrame = CFrame.new(chosenPos.X, safeY, chosenPos.Z) * Atlas.Player.HRP.CFrame.Rotation }
        )
        tw:Play()
        tw.Completed:Wait()
      end
    else
      if not (Atlas.Player and Atlas.Player.HRP) then
        restoreTask2Prio()
        return true
      end
      applySmartWalkSpeed("smartcombo")
      Atlas.Movement.MoveInField(nil, ctx, chosenPos, 7.5, combos, chosenPos, nil, nil, nil, nil, { brake = true, earlyBrake = true })
      Atlas.Movement.SafeMove(0, 0)
      if ctx.cancelled or ctx.cancelled2 or not combos[chosenPos] or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        restoreTask2Prio()
        return true
      end
    end

    local waitStart = os.clock()
    local maxWait = waitTight and 3.0 or 2.5
    while true do
      local now = os.clock()
      local obj = combos[chosenPos]
      local expired = (not obj) or (type(obj) == "table" and obj.End and now > obj.End + 0.35) or (now - waitStart) > maxWait
      if ctx.cancelled or ctx.cancelled2 or expired or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        if expired then
          combos[chosenPos] = nil
        end
        restoreTask2Prio()
        return true
      end
      if waitTight then
        Atlas.Movement.SafeMove(0, 0)
        Atlas.Services.RunService.PreRender:Wait()
      else
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end
  end, true, "combococonut", { "loot", "nowait" })

  -- === Task: avoidmobs ===
  Atlas.TaskManager:Add("avoidmobs", function(ctx)
    local mobTargets = {}
    local foundAny = false
    for mob in pairs(Atlas.State.Trackers.mob) do
      if not mob or mob.Parent == nil then
        Atlas.State.Trackers.mob[mob] = nil
      else
        local mTypeObj = mob:FindFirstChild("MonsterType")
        local mType = mTypeObj and mTypeObj.Value
        local target = mob:FindFirstChild("Target")
        local home = mob:FindFirstChild("Home")
        if mType and AVOID_MOB_TYPES[mType] and home and home.Value and target and target.Value
          and target.Value.Name == Atlas.Player.LocalPlayer.Name then
          local mHrp = mob:FindFirstChild("HumanoidRootPart")
          local pHrp = Atlas.Player and Atlas.Player.HRP
          local tooFarAway = false
          if mHrp and pHrp then
            if (mHrp.Position - pHrp.Position).Magnitude > 55
              and Atlas.Movement.RawHelper(mHrp.Position) ~= Atlas.State.CurrentField then
              tooFarAway = true
            end
          end
          if not tooFarAway then
            mobTargets[home.Value.Name] = mType
            foundAny = true
          end
        end
      end
    end

    if not foundAny then
      Atlas.TaskManager.tasks.avoidmobs = nil
      return
    end

    setLiveAction("Killing Aggro Mobs" .. fieldTag(), "combat")
    local res = Atlas.Features.KillMob(ctx, mobTargets, true)
    local stillAlive = false
    local curField = Atlas.State and Atlas.State.CurrentField
    local pHrp = Atlas.Player and Atlas.Player.HRP
    for mob in pairs(Atlas.State.Trackers.mob) do
      if not mob or mob.Parent == nil then
        Atlas.State.Trackers.mob[mob] = nil
      else
        local tObj = mob:FindFirstChild("Target")
        if tObj and tObj.Value and tObj.Value.Name == Atlas.Player.LocalPlayer.Name then
          local mHrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
          local relevant = true
          if mHrp and mHrp.Position then
            local inCur = curField and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(mHrp.Position) == curField
            local closeBy = pHrp and pHrp.Position and ((mHrp.Position - pHrp.Position).Magnitude <= 55)
            relevant = (inCur == true) or (closeBy == true)
          end
          if relevant then
            stillAlive = true
            break
          end
        end
      end
    end
    if not stillAlive then
      Atlas.TaskManager.tasks.avoidmobs = nil
    end
    return res
  end, true, "avoidmobs", { "ignoreavoidmobs" })

  -- === Character death & respawn tracking ===
  local function onCharacterDied()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.sprinklers = nil
      Atlas.State.Trackers.sprinklerType = nil
    end
    if Atlas.State and Atlas.State._intentionalReset and os.clock() <= Atlas.State._intentionalReset then
      return
    end
    if Atlas.TaskManager and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled = true
    end
  end

  if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Died then
    Atlas.ConnectionManager:Add("died", Atlas.Player.Humanoid.Died:Connect(onCharacterDied))
  end

  Atlas.ConnectionManager:Add("character", Atlas.Player.LocalPlayer.CharacterAdded:Connect(function(char)
    if not char then return end
    if not (Atlas.State and Atlas.State.SyncCounter ~= nil and Atlas.ConnectionManager) then return end
    Atlas.Player.Character = char
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
    if not (Atlas.State and Atlas.State.SyncCounter ~= nil and Atlas.ConnectionManager) then return end
    if hum then
      Atlas.Player.Humanoid = hum
    end
    if hrp then
      Atlas.Player.HRP = hrp
    end
    if Atlas.Player.SyncCharacter then
      Atlas.Player.SyncCharacter(char)
    end
    Atlas.ConnectionManager:Cancel("died")
    if Atlas.Player.Humanoid then
      Atlas.ConnectionManager:Add("died", Atlas.Player.Humanoid.Died:Connect(onCharacterDied))
    end
  end))

  -- === Task: sprinklers ===
  local function findLivePlayerSprinklers(fieldName)
    local live = {}
    local gadgets = workspace and workspace:FindFirstChild("Gadgets")
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not (gadgets and lp) then
      return live
    end
    local okCh, children = pcall(gadgets.GetChildren, gadgets)
    if not (okCh and type(children) == "table") then
      return live
    end
    for _, g in ipairs(children) do
      if g and g.Parent then
        local owner = g:FindFirstChild("Owner") or g:FindFirstChild("Player")
        local isMine = (owner == nil) or (owner.Value == lp) or (owner.Value == lp.Name)
        local isSprinkler = (type(g.Name) == "string" and (string.find(g.Name, "Sprinkler", 1, true) ~= nil
          or string.find(g.Name, "Saturator", 1, true) ~= nil
          or string.find(g.Name, "Soaker", 1, true) ~= nil
          or string.find(g.Name, "Gusher", 1, true) ~= nil
          or string.find(g.Name, "Drencher", 1, true) ~= nil))
        if isMine and isSprinkler then
          local pos = nil
          if g.PrimaryPart and g.PrimaryPart.Position then
            pos = g.PrimaryPart.Position
          else
            local okP, gp = pcall(function() return g.Position end)
            if okP and gp then pos = gp end
          end
          if pos and (not fieldName or not Atlas.Movement.RawHelper or Atlas.Movement.RawHelper(pos) == fieldName) then
            table.insert(live, pos)
          end
        end
      end
    end
    return live
  end

  local function placeSprinklersAt(ctx, positions)
    local isAntFast = (ctx and ctx.onesprinkler == true and Atlas.State and Atlas.State.CurrentField == "Ant Field")
    local existingSprinklers = (not isAntFast) and findLivePlayerSprinklers(Atlas.State and Atlas.State.CurrentField) or {}
    for idx, spot in ipairs(positions) do
      if ctx.cancelled or (not isAntFast and ctx.cancelled2) then
        return true
      end
      local alreadyPlaced = false
      for _, exPos in ipairs(existingSprinklers) do
        local exDx, exDz = exPos.X - spot.X, exPos.Z - spot.Z
        if (exDx * exDx + exDz * exDz) <= 64 then
          alreadyPlaced = true
          break
        end
      end
      if alreadyPlaced then
        continue
      end
      local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
      local alreadyNear = hrpPos and spot and (((hrpPos.X - spot.X) ^ 2 + (hrpPos.Z - spot.Z) ^ 2) <= 20.25)
      if not alreadyNear and Atlas.Movement.MoveInField(nil, ctx, spot, 4, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true }) then
        local nowPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
        local inAnt = nowPos and ((Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(nowPos)) or (Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(nowPos) == "Ant Field"))
        if not (isAntFast and inAnt) then
          return true
        end
      end
      Atlas.Movement.SafeMove(0, 0)
      if idx > 1 then
        task.wait(0.1)
        Atlas.Movement.JumpHelper()
        task.wait(0.2)
      elseif isAntFast then
        task.wait(0.05)
      else
        task.wait(0.1)
      end
      if isAntFast then
        local landStart = os.clock()
        local hum = Atlas.Player and Atlas.Player.Humanoid
        while hum and hum.Health ~= 0 and not ctx.cancelled and (os.clock() - landStart) < 0.5 do
          local okSt, st = pcall(function() return hum:GetState() end)
          if (not okSt or st ~= Enum.HumanoidStateType.Freefall) and not hum.Jump then
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
      else
        Atlas.Movement.DeployGlider(ctx)
      end
      if ctx.cancelled or (not isAntFast and ctx.cancelled2) then
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        return true
      end
      if Atlas.State.CurrentField == "Ant Field" then
        local inAntNow = (Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(Atlas.Player.HRP.Position))
          or (Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == "Ant Field")
        if not inAntNow then
          return true
        end
      elseif Atlas.State.CurrentField and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= Atlas.State.CurrentField then
        return true
      end
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Sprinkler Builder" })
      if #positions > 1 and idx < #positions then
        task.wait(0.8)
      end
    end
    return nil
  end

  Atlas.TaskManager:Add("sprinklers", function(ctx)
    if ctx.loot and not ctx.onesprinkler then
      return
    end
    local sprinklerType = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "EquippedSprinkler")
    if not sprinklerType or sprinklerType == "" then
      return
    end
    local expectedSprKey = (ctx.onesprinkler and Atlas.State.CurrentField ~= "Ant Field")
      and (sprinklerType .. ":one") or sprinklerType
    if Atlas.State.Trackers.sprinklers == Atlas.State.CurrentField
      and (Atlas.State.Trackers.sprinklerType == expectedSprKey
        or (ctx.onesprinkler and Atlas.State.Trackers.sprinklerType == sprinklerType)) then
      return
    end
    local followTarget = Atlas.Config.misc and Atlas.Config.misc.follow
    if type(followTarget) == "string" and followTarget ~= "" and followTarget ~= "None"
      and Atlas.State.Gates.followfield ~= Atlas.State.CurrentField and Atlas.Config.misc.sprinkleronly then
      return
    end

    local spots = nil
    if ctx.onesprinkler then
      local placePos = ctx.origin
      if Atlas.State.CurrentField == "Ant Field" then
        local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
        local inAntNow = hrpPos and ((Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(hrpPos)) or (Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(hrpPos) == "Ant Field"))
        if inAntNow then
          placePos = hrpPos
        elseif Atlas.State.CurrentFieldPos then
          placePos = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, -9)
        end
      end
      spots = placePos and { placePos } or nil
      if not spots then
        return
      end
      setLiveAction("Placing " .. tostring(sprinklerType) .. fieldTag(), "farm")
      if placeSprinklersAt(ctx, spots) then
        return true
      end
      Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
      Atlas.State.Trackers.sprinklerType = expectedSprKey
      return
    end

    local fieldPos = Atlas.State.CurrentFieldPos
    if not fieldPos then
      return
    end

    local fSize = Atlas.State.CurrentFieldSize
    local limX = fSize and math.max(4, fSize.X * 0.5 - 3) or 16
    local limZ = fSize and math.max(4, fSize.Z * 0.5 - 3) or 16
    local function clampedSpot(ox, oz)
      return fieldPos + Vector3.new(math.clamp(ox, -limX, limX), 0, math.clamp(oz, -limZ, limZ))
    end

    if sprinklerType == "The Supreme Saturator" or sprinklerType == "Basic Sprinkler" then
      local fSizeZ = (fSize and fSize.Z) or 0
      local oz = 0
      if Atlas.Config.autofarm.sprinklerpos == "Top" then
        oz = -fSizeZ / 4
      elseif Atlas.Config.autofarm.sprinklerpos == "Bottom" then
        oz = fSizeZ / 4
      end
      spots = { clampedSpot(0, oz) }
    elseif sprinklerType == "Silver Soakers" then
      spots = { clampedSpot(-12, -12), clampedSpot(12, 12) }
    elseif sprinklerType == "Golden Gushers" then
      spots = { clampedSpot(12, -12), clampedSpot(-16, -12), clampedSpot(0, 12) }
    elseif sprinklerType == "Diamond Drenchers" then
      spots = {
        clampedSpot(-16, 0),
        clampedSpot(16, 0),
        clampedSpot(0, 16),
        clampedSpot(0, -16),
      }
    end

    if spots then
      setLiveAction("Placing " .. tostring(sprinklerType) .. fieldTag(), "farm")
      if placeSprinklersAt(ctx, spots) then
        return true
      end
      Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
      Atlas.State.Trackers.sprinklerType = sprinklerType
    end
  end, true, "sprinklers", { "combofield", "ignoresprinklers" })

  Atlas.TaskManager:Add("materials", Atlas.Features.UseBuffs, true, nil, { "ignoremats" })

  -- === Task: xflame ===
  Atlas.TaskManager:Add("xflame", function(ctx)
    local afCfg = Atlas.Config.autofarm
    local scorchStart, scorchScore = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
    if not scorchStart then
      return
    end
    if afCfg.scorchingscore ~= 0 and afCfg.scorchingscore < scorchScore then
      return
    end

    local precStart, precStack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
    if (afCfg.precise or afCfg.precisemark) and precStack == 10 and (os.time() - precStart) > 40 and Atlas.TaskManager.tasks.precise then
      local hrp = Atlas.Player and Atlas.Player.HRP
      local preciseMap = Atlas.State.Trackers.precise
      local anySeen = false
      local bestPos, bestDistSq, bestKey = nil, nil, nil
      local ws = math.max(1, (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 16)

      for key, info in pairs(preciseMap) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        anySeen = true
        if not info.Touched and info.Field == Atlas.State.CurrentField
          and not Atlas.State.Trackers.collected[key] and hrp then
          local pos = info.Position
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (info.End - os.clock() - 0.5) >= math.sqrt(distSq) / ws then
            if (not bestPos or distSq < bestDistSq) and not isAvoided(ctx, pos) then
              bestPos = pos
              bestDistSq = distSq
              bestKey = key
            end
          end
        end
      end

      if bestPos then
        if Atlas.Movement.MoveInField(nil, ctx, bestPos, 6, preciseMap, bestKey, nil, Atlas.State.Trackers.collected) then
          return true
        end
      end
      if not anySeen then
        Atlas.TaskManager.tasks.precise = nil
      end
    end

    if not (Atlas.State.CurrentFieldSize and Atlas.State.CurrentFieldPos) then
      return
    end
    local activeFlames = {}
    local minFX, maxFX, minFZ, maxFZ = math.huge, -math.huge, math.huge, -math.huge
    local flames = Atlas.State.Trackers.flame
    local nowFlameClock = os.clock()
    for fPos, info in pairs(flames) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if type(info) ~= "table" or not info.End or info.End <= nowFlameClock then
        flames[fPos] = nil
      elseif info.Active then
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(fPos)
          if not info.Field then
            flames[fPos] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField and not isOutsideCtxRange(ctx, fPos) then
          local fx, fz = fPos.X, fPos.Z
          activeFlames[#activeFlames + 1] = { x = fx, z = fz, dark = info.Dark == true }
        end
      end
    end
    local nFlames = #activeFlames
    if nFlames == 0 or not Atlas.State.CurrentFieldPos then
      if next(flames) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.flames = nil
      end
      return
    end

    -- O(nFlames^2) Dark-weighted cluster centroid (replaces dense 900-cell grid scan; ~20x faster on Mobile)
    local hrp = Atlas.Player and Atlas.Player.HRP
    local hrpY = (hrp and hrp.Position.Y) or Atlas.State.CurrentFieldPos.Y
    local bestWeight, bestSumSq, bestSpot = 0, math.huge, nil
    for i = 1, nFlames do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      local seed = activeFlames[i]
      local wSum, cx, cz, sumSq = 0, 0, 0, 0
      for j = 1, nFlames do
        local fl = activeFlames[j]
        local dx = fl.x - seed.x
        local dz = fl.z - seed.z
        local dSq = dx * dx + dz * dz
        if dSq <= 225 then
          local w = fl.dark and 1.5 or 1.0
          wSum = wSum + w
          cx = cx + fl.x * w
          cz = cz + fl.z * w
          sumSq = sumSq + dSq
        end
      end
      if wSum > 0 then
        local spotX, spotZ = cx / wSum, cz / wSum
        if (wSum > bestWeight or (wSum == bestWeight and sumSq < bestSumSq))
          and (not ctx.avoid or not Atlas.Movement.MathHelper(Vector3.new(spotX, hrpY, spotZ), ctx.avoid)) then
          bestSpot = Vector3.new(spotX, 0, spotZ)
          bestWeight = wSum
          bestSumSq = sumSq
        end
      end
    end
    if bestSpot then
      -- Yield to tokens/Precise/bubbles when already within 5 studs of bestSpot (eliminates task starvation!)
      if hrp then
        local hdx = bestSpot.X - hrp.Position.X
        local hdz = bestSpot.Z - hrp.Position.Z
        if (hdx * hdx + hdz * hdz) <= 25 then
          return nil
        end
      end
      setLiveAction("Farming X-Flame" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestSpot, 5)
    end
  end, true, "xflame", { "loot" })

  -- === Task: xflamelineup ===
  Atlas.TaskManager:Add("xflamelineup", function(ctx)
    if not (Atlas.State.Trackers.xflame and Atlas.State.Trackers.xflame >= 18
      and ((Atlas.State.Trackers.scorching and Atlas.State.Trackers.scorching >= Atlas.Config.autofarm.xflametokens)
        or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura"))) then
      return
    end
    ctx.origin = Atlas.State.CurrentFieldPos
    ctx.range = Atlas.State.Trackers.xflame >= 22 and 30 or 40
    ctx.xflame = true

    if Atlas.TaskManager.tasks.precise and ctx.origin and Atlas.Player and Atlas.Player.HRP then
      local preciseMap = Atlas.State.Trackers.precise
      local hrpPos = Atlas.Player.HRP.Position
      local ws = math.max(1, (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 16)
      local rangeSq = ctx.range * ctx.range
      local bestPos, bestOriginSq, bestKey = nil, nil, nil

      for key, info in pairs(preciseMap) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if info.Field == Atlas.State.CurrentField then
          local pos = info.Position
          local ox = pos.X - ctx.origin.X
          local oz = pos.Z - ctx.origin.Z
          local originSq = ox * ox + oz * oz
          local pdx = pos.X - hrpPos.X
          local pdz = pos.Z - hrpPos.Z
          if (info.End - os.clock() - 0.5) >= math.sqrt(pdx * pdx + pdz * pdz) / ws
            and originSq < rangeSq
            and (not bestPos or originSq < bestOriginSq)
            and not isAvoided(ctx, pos) then
            bestPos = pos
            bestOriginSq = originSq
            bestKey = key
          end
        end
      end

      if bestPos then
        setLiveAction("Lining Up X-Flame" .. fieldTag(), "farm")
        if Atlas.Movement.MoveInField(nil, ctx, bestPos, 6, preciseMap, bestKey, nil, Atlas.State.Trackers.collected) then
          return true
        end
        local waitStart = os.clock()
        while not ctx.cancelled and not ctx.cancelled2 and preciseMap[bestKey] and (os.clock() - waitStart) < 4 do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return true
      end
    end
  end, true, "xflamelineup", { "avoid", "loot", "range", "origin" })

  -- === Task: preciseavoid ===
  Atlas.TaskManager:Add("preciseavoid", function(ctx)
    local afCfg = Atlas.Config.autofarm
    local wantPrecise = afCfg.precise or afCfg.precisemark
    local wantStand = Atlas.Config.convert.precisestand and (getPollenPct() >= Atlas.Config.convert.precisestandat)
    if not (wantPrecise or wantStand) then
      return
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return
    end

    local precStart, precStack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
    local scorchMarkMode = afCfg.scorching and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
    if scorchMarkMode and countMapKeys(Atlas.State.Trackers.precisemark) < 3 then
      scorchMarkMode = false
    end

    local checkGroups = false
    if not scorchMarkMode then
      checkGroups = afCfg.precisemark and (precStack == 10) and ((os.time() - precStart) < 30)
    end

    local preciseMap = Atlas.State.Trackers.precise
    local groupMap = Atlas.State.Trackers.precisegroup
    local ws = math.max(1, (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 16)
    local totalSeen = 0
    local bestPos, bestDistSq, bestMode, bestKey = nil, nil, nil, nil
    local candidates = {}

    -- Pass 1: build complete ctx.avoid map across ALL marks BEFORE choosing Purple/Collect targets
    for key, info in pairs(preciseMap) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      totalSeen = totalSeen + 1
      if not info.Touched and info.Field == Atlas.State.CurrentField and not Atlas.State.Trackers.collected[key] then
        local mode = info.Purple and "Purple" or "Collect"
        if checkGroups and not info.Purple then
          local myGroup = groupMap[key]
          local groupCount = 0
          mode = nil
          for gKey, gId in pairs(groupMap) do
            if ctx.cancelled or ctx.cancelled2 then
              return true
            end
            if gId == myGroup then
              groupCount = groupCount + 1
              local member = preciseMap[gKey]
              if member and not member.Mark and member.Touched then
                mode = "Collect"
              end
            end
          end
          if not mode then
            if groupCount == 3 and info.Mark then
              mode = "Purple"
            else
              ctx.avoid = ctx.avoid or {}
              ctx.avoid[info.Position] = 8
            end
          end
        end
        if mode then
          candidates[#candidates + 1] = { key = key, info = info, mode = mode }
        end
      end
    end

    -- Pass 2: select best reachable target using the completed ctx.avoid map
    for _, cand in ipairs(candidates) do
      local info = cand.info
      local pos = info.Position
      local dx = pos.X - hrp.Position.X
      local dz = pos.Z - hrp.Position.Z
      local distSq = dx * dx + dz * dz
      local endpointAvoided = (cand.mode ~= "Purple") and isAvoided(ctx, pos)
      if (info.End - os.clock() - 0.5) >= math.sqrt(distSq) / ws
        and (not bestPos or distSq < bestDistSq)
        and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
        and not endpointAvoided then
        bestPos = pos
        bestDistSq = distSq
        bestMode = cand.mode
        bestKey = cand.key
      end
    end

    if bestPos then
      ctx.precise = { bestMode, bestKey, bestPos }
    elseif totalSeen == 0 then
      Atlas.TaskManager.tasks.precise = nil
    end
  end, true, "precise", { "loot" })

  -- === Task: precisemaintain ===
  Atlas.TaskManager:Add("precisemaintain", function(ctx)
    if not ctx.precise then
      return
    end
    local startTime, stack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
    if stack and stack >= 10 and (os.time() - startTime) <= 40 then
      return
    end
    for _, fbTask in ipairs(Atlas.TaskManager.fallback) do
      if fbTask.name == "precise" and type(fbTask.fn) == "function" then
        local prevTask2 = Atlas.TaskManager.task2
        local prevPrio = fbTask.priority
        Atlas.TaskManager.task2 = fbTask
        local okFb, resFb = pcall(fbTask.fn, ctx)
        fbTask.priority = prevPrio
        Atlas.TaskManager.task2 = prevTask2
        if not okFb then
          error(resFb)
        end
        return resFb
      end
    end
  end, true, "precise", { "loot" })

  -- === Task: showers ===
  Atlas.TaskManager:Add("showers", function(ctx, waitTight)
    local showers = Atlas.State.Trackers.shower
    local fastMode = Atlas.Config.detected.fastshower
    local nowClock = os.clock()
    local chosenPos, bestScore = nil, nil
    local hrp = Atlas.Player and Atlas.Player.HRP

    if fastMode then
      for posKey, info in pairs(showers) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          showers[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              showers[posKey] = nil
            end
          end
          if info.Field == Atlas.State.CurrentField
            and (info.End - nowClock) <= 1
            and (not chosenPos or info.Start < bestScore)
            and not (ctx.xflame and isOutsideCtxRange(ctx, posKey))
            and not isAvoided(ctx, posKey) then
            chosenPos = posKey
            bestScore = info.Start
          end
        end
      end
    elseif hrp then
      local ws = math.max(1, getWalkSpeedForSmart("smartshower"))
      for posKey, info in pairs(showers) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          showers[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              showers[posKey] = nil
            end
          end
          if info.Field == Atlas.State.CurrentField then
            local dx = posKey.X - hrp.Position.X
            local dz = posKey.Z - hrp.Position.Z
            local travelSec = math.sqrt(dx * dx + dz * dz) / ws
            local arriveAt = nowClock + travelSec
            if not (waitTight and (info.End - arriveAt) > 1) and arriveAt < (info.Start + 1.75) then
              local metric = info.Start + travelSec
              if (not chosenPos or metric < bestScore)
                and not (ctx.xflame and isOutsideCtxRange(ctx, posKey))
                and not isAvoided(ctx, posKey) then
                chosenPos = posKey
                bestScore = metric
              end
            end
          end
        end
      end
    end

    if not chosenPos then
      if next(showers) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.showers = nil
      end
      return
    end
    setLiveAction("Catching Star Shower" .. fieldTag(), "farm")

    local boostedTask2, prevTask2Prio = nil, nil
    local function restoreTask2Prio()
      if boostedTask2 then
        boostedTask2.priority = prevTask2Prio
        boostedTask2 = nil
      end
    end
    if Atlas.TaskManager and Atlas.TaskManager.task2 then
      boostedTask2 = Atlas.TaskManager.task2
      prevTask2Prio = boostedTask2.priority
      boostedTask2.priority = Atlas.TaskManager.priority.preciseavoid
    end
    if not (Atlas.Player and Atlas.Player.HRP) then
      restoreTask2Prio()
      return true
    end

    if fastMode then
      local dx = chosenPos.X - Atlas.Player.HRP.Position.X
      local dz = chosenPos.Z - Atlas.Player.HRP.Position.Z
      local distSq = dx * dx + dz * dz
      if distSq > 25 then
        local safeY = math.max(chosenPos.Y + 3, Atlas.Player.HRP.Position.Y)
        local tw = Atlas.Services.TweenService:Create(
          Atlas.Player.HRP,
          TweenInfo.new(math.sqrt(distSq) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
          { CFrame = CFrame.new(chosenPos.X, safeY, chosenPos.Z) * Atlas.Player.HRP.CFrame.Rotation }
        )
        tw:Play()
        tw.Completed:Wait()
      end
    else
      applySmartWalkSpeed("smartshower")
      Atlas.Movement.MoveInField(nil, ctx, chosenPos, 4.5, showers, chosenPos, nil, nil, nil, nil, { brake = true, earlyBrake = true })
      Atlas.Movement.SafeMove(0, 0)
      if ctx.cancelled or ctx.cancelled2 or not showers[chosenPos] or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        restoreTask2Prio()
        return true
      end
    end

    local waitStart = os.clock()
    local maxWait = waitTight and 3.0 or 2.5
    while true do
      local now = os.clock()
      local obj = showers[chosenPos]
      local expired = (not obj) or (type(obj) == "table" and obj.End and now > obj.End + 0.35) or (now - waitStart) > maxWait
      if ctx.cancelled or ctx.cancelled2 or expired or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        if expired then
          showers[chosenPos] = nil
        end
        restoreTask2Prio()
        return true
      end
      if waitTight then
        Atlas.Movement.SafeMove(0, 0)
        Atlas.Services.RunService.PreRender:Wait()
      else
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end
  end, true, "showers", { "loot", "nowait" })

  -- === Task: precise ===
  Atlas.TaskManager:Add("precise", function(ctx)
    local pInfo = ctx.precise
    if not pInfo then
      return
    end
    local standActive = Atlas.Config.convert.precisestand and (getPollenPct() >= Atlas.Config.convert.precisestandat)
    local mode, targetKey, targetPos = pInfo[1], pInfo[2], pInfo[3]
    setLiveAction("Precise Target (" .. tostring(mode) .. ")" .. fieldTag(), "farm")
    local preciseMap = Atlas.State.Trackers.precise

    local function waitForMark(markKey)
      local waitStart = os.clock()
      local boostedTask2 = Atlas.TaskManager and Atlas.TaskManager.task2
      local prevPrio = boostedTask2 and boostedTask2.priority
      if boostedTask2 then
        boostedTask2.priority = Atlas.TaskManager.priority.preciseavoid
      end
      while true do
        local obj = preciseMap and markKey and preciseMap[markKey]
        local now = os.clock()
        local expired = (not obj) or (type(obj) == "table" and obj.End and now > obj.End + 0.35) or (now - waitStart) >= 2.5
        if ctx.cancelled or ctx.cancelled2 or expired or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
          break
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if boostedTask2 then
        boostedTask2.priority = prevPrio
      end
    end

    if mode ~= "Purple" then
      if not standActive then
        if Atlas.Movement.MoveInField(true, ctx, targetPos, 6, preciseMap, targetKey, nil, Atlas.State.Trackers.collected, nil, nil, { brake = true, earlyBrake = true }) then
          return true
        end
        return
      end

      local standStart = os.clock()
      local groupMap = Atlas.State.Trackers.precisegroup or {}
      local targetGroup = targetKey and groupMap[targetKey] or nil
      while targetPos and not ctx.cancelled and not ctx.cancelled2
        and (Atlas.Player.IsAlive and Atlas.Player.IsAlive())
        and (os.clock() - standStart) < 2.5
        and Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if Atlas.Movement.MoveInField(nil, ctx, targetPos, 6, preciseMap, targetKey, nil, Atlas.State.Trackers.collected, nil, nil, { brake = true, earlyBrake = true }) then
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
        end

        local totalMarks, untouchedCount = 0, 0
        local nextPos, nextDistSq, nextKey = nil, nil, nil
        local hrp = Atlas.Player and Atlas.Player.HRP
        local ws = math.max(1, (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 16)
        for key, info in pairs(preciseMap) do
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
          local sameGroup = (targetGroup == nil) or (groupMap[key] == targetGroup)
          if sameGroup and info.Field == Atlas.State.CurrentField then
            totalMarks = totalMarks + 1
            if not info.Touched
              and not Atlas.State.Trackers.collected[key]
              and not isAvoided(ctx, info.Position) and hrp then
              local dx = info.Position.X - hrp.Position.X
              local dz = info.Position.Z - hrp.Position.Z
              local distSq = dx * dx + dz * dz
              if (info.End - os.clock() - 0.5) >= math.sqrt(distSq) / ws then
                untouchedCount = untouchedCount + 1
                if not nextPos or distSq < nextDistSq then
                  nextPos = info.Position
                  nextDistSq = distSq
                  nextKey = key
                end
              end
            end
          end
        end

        if totalMarks > 2 and untouchedCount == 0 then
          waitForMark(targetKey)
          return true
        end
        targetKey = nextKey
        targetPos = nextPos
      end
      return
    end

    if not (Atlas.Player and Atlas.Player.HRP) then
      return true
    end
    local nodes, grid = Atlas.Movement.PathGrid(ctx.avoid)
    local path = _R[114](ctx, Atlas.Player.HRP.Position, targetPos, nil, nodes, grid)
    if ctx.cancelled or ctx.cancelled2 then
      return true
    end
    if not path then
      Atlas.UI.Console.warn("No path to precise found")
      Atlas.State.Trackers.collected[targetKey] = true
      return true
    end
    for _, wp in ipairs(path) do
      if Atlas.Movement.MoveInField(nil, ctx, wp.Position, 4, preciseMap, targetKey) then
        return true
      end
    end
    Atlas.State.Trackers.collected[targetKey] = true
    local shouldStand = (Atlas.Config.convert.precisestand and getPollenPct() >= Atlas.Config.convert.precisestandat)
      or (Atlas.Config.autofarm.precisemarkstand and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura"))
    if shouldStand then
      waitForMark(targetKey)
    end
    return true
  end, true, "precise", { "loot" })

  -- === Task: dupedsmiley ===
  Atlas.TaskManager:Add("dupedsmiley", function(ctx)
    local isQuestDuped = (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.dupedtokens) == true
    if not (Atlas.Config.autofarm.dupedtokens or isQuestDuped) then
      return
    end
    if not isQuestDuped and Atlas.Config.autofarm.smileyboosts and Atlas.Config.autofarm.smileyboosts2 then
      for key, rule in pairs(Atlas.Config.autofarm.smileyboosts2) do
        if rule[1] then
          if key == "morph" then
            local hasMorph = false
            for _, morphName in ipairs(Atlas.State.WorldObjects.morphs) do
              if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, morphName) then
                hasMorph = true
                break
              end
            end
            if not hasMorph then
              return
            end
          elseif key == "love" then
            if not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love") then
              return
            end
          elseif SMILEY_BUFF_NAMES[key] then
            local startTime, stack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, SMILEY_BUFF_NAMES[key])
            if not startTime or stack < rule[2] then
              return
            end
          elseif key == "duped" then
            local totalDuped = countMapKeys(Atlas.State.Trackers.dupedbear)
              + countMapKeys(Atlas.State.Trackers.dupedsmiley)
              + countMapKeys(Atlas.State.Trackers.dupedtokens)
            if totalDuped < rule[2] then
              return
            end
          elseif key == "marks" then
            local totalMarks = countMapKeys(Atlas.State.Trackers.mark)
            if totalMarks < rule[2] then
              return
            end
          end
        end
      end
    end

    local tracker = Atlas.State.Trackers.dupedsmiley
    local hrp = Atlas.Player and Atlas.Player.HRP
    local bestInfo, bestDistSq, bestKey = nil, nil, nil
    for key, info in pairs(tracker) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      local pos = info.Position
      if not info.Field then
        info.Field = Atlas.Movement.RawHelper(pos)
        if not info.Field then
          tracker[key] = nil
        end
      end
      if info.Field then
        if info.Field == Atlas.State.CurrentField and hrp then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestInfo or distSq < bestDistSq)
            and not Atlas.Movement.IsRecentlyReached(tracker, key)
            and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
            and not isAvoided(ctx, pos) then
            bestInfo = info
            bestDistSq = distSq
            bestKey = key
          end
        end
      end
    end

    if bestInfo then
      setLiveAction("Charging Duped Smiley" .. fieldTag(), "farm")
      return walkAndChargeDuped(ctx, tracker, bestKey, bestInfo)
    end
    if next(tracker) == nil then
      Atlas.TaskManager.tasks.dupedsmiley = nil
    end
  end, true, "dupedsmiley", { "loot" })

  -- === Task: dupedbear ===
  Atlas.TaskManager:Add("dupedbear", function(ctx)
    local isQuestDuped = (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.dupedtokens) == true
    if not (Atlas.Config.autofarm.dupedtokens or isQuestDuped) then
      return
    end
    local activeMorphIcon = nil
    if not isQuestDuped then
      for _, morphName in ipairs(Atlas.State.WorldObjects.morphs) do
        if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, morphName) then
          activeMorphIcon = BEAR_MORPH_ICONS[morphName]
          break
        end
      end
    end

    local tracker = Atlas.State.Trackers.dupedbear
    local hrp = Atlas.Player and Atlas.Player.HRP
    local bestInfo, bestDistSq, bestKey = nil, nil, nil
    for key, info in pairs(tracker) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if activeMorphIcon ~= info.Icon then
        local pos = info.Position
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(pos)
          if not info.Field then
            tracker[key] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField and hrp then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestInfo or distSq < bestDistSq)
            and not Atlas.Movement.IsRecentlyReached(tracker, key)
            and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
            and not isAvoided(ctx, pos) then
            bestInfo = info
            bestDistSq = distSq
            bestKey = key
          end
        end
      end
    end

    if bestInfo then
      setLiveAction("Charging Duped Bear" .. fieldTag(), "farm")
      return walkAndChargeDuped(ctx, tracker, bestKey, bestInfo)
    end
    if next(tracker) == nil then
      Atlas.TaskManager.tasks.dupedbear = nil
    end
  end, true, "dupedbear", { "loot" })

  Atlas.State.Timers.petals = function()
    local aqCfg = Atlas.Config.autoquest
    if not (Atlas.Config.autofarm.petals or Atlas.Config.autofarm.blooms or (aqCfg and aqCfg.enabled and (aqCfg.petals or aqCfg.nearblooms))) then
      Atlas.TaskManager.tasks.petals = nil
    end
  end

  -- === Task: petals ===
  Atlas.TaskManager:Add("petals", function(ctx)
    if not (Atlas.Config.autofarm.petals or (Atlas.Config.autoquest.enabled and (Atlas.State.Quests.tasks.petals or Atlas.State.Quests.tasks.nearblooms))) then
      return
    end
    local fBucket = Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
    local petals = fBucket and fBucket.petal
    if not petals then
      return
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    local nowClock = os.clock()
    local bestPos, bestDistSq = nil, nil
    for posKey, expiry in pairs(petals) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if type(expiry) ~= "number" or expiry <= nowClock then
        petals[posKey] = nil
      elseif hrp and not Atlas.Movement.IsRecentlyReached(petals, posKey) then
        local dx = posKey.X - hrp.Position.X
        local dz = posKey.Z - hrp.Position.Z
        local distSq = dx * dx + dz * dz
        if (not bestPos or distSq < bestDistSq)
          and not (ctx.xflame and isOutsideCtxRange(ctx, posKey))
          and not isAvoided(ctx, posKey) then
          bestPos = posKey
          bestDistSq = distSq
        end
      end
    end
    if bestPos then
      setLiveAction("Collecting Petal" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestPos, 3.5, petals, bestPos, "soft")
    end
    local anyGlobalPetal = false
    if Atlas.State.Trackers.field then
      for _, fb in pairs(Atlas.State.Trackers.field) do
        if type(fb) == "table" and type(fb.petal) == "table" and next(fb.petal) ~= nil then
          anyGlobalPetal = true
          break
        end
      end
    end
    if not anyGlobalPetal then
      Atlas.TaskManager.tasks.petals = nil
    end
  end, true, "petals", { "loot" })

  -- === Task: dupedtokens ===
  Atlas.TaskManager:Add("dupedtokens", function(ctx)
    local isQuestDuped = (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.dupedtokens) == true
    if not (Atlas.Config.autofarm.dupedtokens or isQuestDuped) then
      return
    end
    local tracker = Atlas.State.Trackers.dupedtokens
    local hrp = Atlas.Player and Atlas.Player.HRP
    local bestInfo, bestDistSq, bestKey = nil, nil, nil
    for key, info in pairs(tracker) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if (os.clock() - info.Start) >= 2 then
        local iconId = info.Icon and string.match(info.Icon, "%d+")
        if not isQuestDuped and not (iconId and Atlas.State.WorldObjects.duped[iconId]) then
          tracker[key] = nil
        else
          local pos = info.Position
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(pos)
            if not info.Field then
              tracker[key] = nil
            end
          end
          if info.Field == Atlas.State.CurrentField and hrp then
            local dx = pos.X - hrp.Position.X
            local dz = pos.Z - hrp.Position.Z
            local distSq = dx * dx + dz * dz
            if (not bestInfo or distSq < bestDistSq)
              and not Atlas.Movement.IsRecentlyReached(tracker, key)
              and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
              and not isAvoided(ctx, pos) then
              bestInfo = info
              bestDistSq = distSq
              bestKey = key
            end
          end
        end
      end
    end

    if bestInfo then
      setLiveAction("Charging Duped Token" .. fieldTag(), "farm")
      return walkAndChargeDuped(ctx, tracker, bestKey, bestInfo)
    end
    if next(tracker) == nil then
      Atlas.TaskManager.tasks.dupedtokens = nil
    end
  end, true, "dupedtokens", { "loot" })

  -- === Task: coconuts ===
  Atlas.TaskManager:Add("coconuts", function(ctx)
    local convertActive = Atlas.Config.convert.coconut and (getPollenPct() >= Atlas.Config.convert.coconutat)
    if not (convertActive or Atlas.Config.autofarm.coconuts) then
      return
    end

    local coconuts = Atlas.State.Trackers.coconut
    local fastMode = Atlas.Config.detected.fastcoconut
    local nowClock = os.clock()
    local chosenPos, bestScore = nil, nil
    local hrp = Atlas.Player and Atlas.Player.HRP

    if fastMode then
      for posKey, info in pairs(coconuts) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          coconuts[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              coconuts[posKey] = nil
            end
          end
          if info.Field == Atlas.State.CurrentField
            and (info.End - nowClock) <= 1
            and (not chosenPos or info.Start < bestScore)
            and not (ctx.xflame and isOutsideCtxRange(ctx, posKey))
            and not isAvoided(ctx, posKey) then
            chosenPos = posKey
            bestScore = info.Start
          end
        end
      end
    elseif hrp then
      local ws = math.max(1, getWalkSpeedForSmart("smartcoconut"))
      for posKey, info in pairs(coconuts) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if type(info) ~= "table" or not info.End or info.End <= nowClock then
          coconuts[posKey] = nil
        else
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(posKey)
            if not info.Field then
              coconuts[posKey] = nil
            end
          end
          if info.Field == Atlas.State.CurrentField then
            local dx = posKey.X - hrp.Position.X
            local dz = posKey.Z - hrp.Position.Z
            local travelSec = math.sqrt(dx * dx + dz * dz) / ws
            local arriveAt = nowClock + travelSec
            if arriveAt < (info.Start + 2.5) then
              local metric = info.Start + travelSec
              if (not chosenPos or metric < bestScore)
                and not (ctx.xflame and isOutsideCtxRange(ctx, posKey))
                and not isAvoided(ctx, posKey) then
                chosenPos = posKey
                bestScore = metric
              end
            end
          end
        end
      end
    end

    if not chosenPos then
      if next(coconuts) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.coconuts = nil
      end
      return
    end
    setLiveAction("Catching Coconut" .. fieldTag(), "farm")

    local boostedTask2, prevTask2Prio = nil, nil
    local function restoreTask2Prio()
      if boostedTask2 then
        boostedTask2.priority = prevTask2Prio
        boostedTask2 = nil
      end
    end
    if (convertActive or fastMode) and Atlas.TaskManager and Atlas.TaskManager.task2 then
      boostedTask2 = Atlas.TaskManager.task2
      prevTask2Prio = boostedTask2.priority
      boostedTask2.priority = Atlas.TaskManager.priority.preciseavoid
    end
    if not (Atlas.Player and Atlas.Player.HRP) then
      restoreTask2Prio()
      return true
    end

    if fastMode then
      local dx = chosenPos.X - Atlas.Player.HRP.Position.X
      local dz = chosenPos.Z - Atlas.Player.HRP.Position.Z
      local distSq = dx * dx + dz * dz
      if distSq > 64 then
        local safeY = math.max(chosenPos.Y + 3, Atlas.Player.HRP.Position.Y)
        local tw = Atlas.Services.TweenService:Create(
          Atlas.Player.HRP,
          TweenInfo.new(math.sqrt(distSq) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
          { CFrame = CFrame.new(chosenPos.X, safeY, chosenPos.Z) * Atlas.Player.HRP.CFrame.Rotation }
        )
        tw:Play()
        tw.Completed:Wait()
      end
    else
      applySmartWalkSpeed("smartcoconut")
      Atlas.Movement.MoveInField(nil, ctx, chosenPos, 7.5, coconuts, chosenPos, nil, nil, nil, nil, { brake = true, earlyBrake = true })
      Atlas.Movement.SafeMove(0, 0)
      if ctx.cancelled or ctx.cancelled2 or not coconuts[chosenPos] or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        restoreTask2Prio()
        return true
      end
    end

    local waitStart = os.clock()
    while true do
      local now = os.clock()
      local obj = coconuts[chosenPos]
      local expired = (not obj) or (type(obj) == "table" and obj.End and now > obj.End + 0.35) or (now - waitStart) > 3.0
      if ctx.cancelled or ctx.cancelled2 or expired or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        if expired then
          coconuts[chosenPos] = nil
        end
        break
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    restoreTask2Prio()
    return true
  end, true, "coconuts", { "loot", "nowait" })

  local function getCruiseWalkSpeed()
    local humWs = (Atlas.Player and Atlas.Player.Humanoid and tonumber(Atlas.Player.Humanoid.WalkSpeed)) or 30
    local tgtWs = (Atlas.State and tonumber(Atlas.State._targetWalkSpeed)) or 0
    local cfgWs = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.wsenabled and tonumber(Atlas.Config.vars.walkspeed)) or 0
    return math.max(24, humWs, tgtWs, cfgWs)
  end

  local function getQuestTokenIcons()
    if Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
      and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks
      and type(Atlas.State.Quests.tasks.tokenIcons) == "table" then
      return Atlas.State.Quests.tasks.tokenIcons
    end
    return nil
  end

  local function getServerTimeSafe()
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local okS, st = pcall(workspace.GetServerTimeNow, workspace)
      if okS and type(st) == "number" and st > 0 then
        return st
      end
    end
    return os.time()
  end

  -- === Task: tokenlink ===
  Atlas.TaskManager:Add("tokenlink", function(ctx)
    local fBucket = Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not (fBucket and fBucket.tokenlink and hrp) then
      return
    end
    local tbl = fBucket.tokenlink
    local tokensMap = Atlas.State.Trackers and Atlas.State.Trackers.tokensmap
    local nowClock = os.clock()
    local cruiseWs = getCruiseWalkSpeed()
    local qIcons = getQuestTokenIcons()
    local wantQuestLink = (qIcons and qIcons["1629547638"] == true)

    -- Count other live tokens in this field so we never sprint 80 studs across the field for an empty Token Link
    local otherLiveCount = 0
    for _, bNm in ipairs({ "token", "priotoken", "priotokenloot", "bufftoken", "treattoken" }) do
      local bt = fBucket[bNm]
      if type(bt) == "table" then
        for oid, oVal in pairs(bt) do
          if oVal and not pruneIfTokenExpired(tokensMap, bt, oid, nowClock) and not Atlas.Movement.IsRecentlyReached(bt, oid) then
            otherLiveCount = otherLiveCount + 1
            if otherLiveCount >= 2 then break end
          end
        end
        if otherLiveCount >= 2 then break end
      end
    end

    local bestPos, bestScore, bestKey = nil, nil, nil
    for key, pos in pairs(tbl) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if not pruneIfTokenExpired(tokensMap, tbl, key, nowClock)
        and not Atlas.Movement.IsRecentlyReached(tbl, key)
        and isTokenHeightReachable(ctx, pos, hrp.Position) then
        local dx = pos.X - hrp.Position.X
        local dz = pos.Z - hrp.Position.Z
        local dist = math.sqrt(dx * dx + dz * dz)
        local tm = tokensMap and tokensMap[key]
        local rem = (tm and tm[5]) and (tm[5] - nowClock) or nil
        local reachable = (rem == nil) or ((math.max(0, dist - 4.0) / cruiseWs) <= (rem - 0.08))
        local worthwhile = wantQuestLink or (otherLiveCount >= 2) or (dist <= 22)
        if reachable and worthwhile then
          local score = dist
          if rem and rem > 0 and rem < 3.5 then
            score = score - (3.5 - rem) * 18
          end
          if (not bestPos or score < bestScore)
            and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
            and not isAvoided(ctx, pos) then
            bestPos = pos
            bestScore = score
            bestKey = key
          end
        end
      end
    end
    if bestPos then
      setLiveAction("Collecting Token Link" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestPos, 3.2, tbl, bestKey, "soft")
    end
  end, true, nil, { "ignoreprio" })

  -- === Task: prioritytoken ===
  Atlas.TaskManager:Add("prioritytoken", function(ctx, lootOnly)
    local fBucket = Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not (fBucket and hrp) then
      return
    end
    local tokensMap = Atlas.State.Trackers and Atlas.State.Trackers.tokensmap
    local nowClock = os.clock()
    local srvNow = getServerTimeSafe()
    local cruiseWs = getCruiseWalkSpeed()
    local qIcons = getQuestTokenIcons()
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled) == true
    local qTasks = aqOn and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks or nil
    local wantQuestHoney = (qTasks and (qTasks.honeytokens or qTasks.sparkles or qTasks.leaves or qTasks.generictokens)) == true

    local bestPrioPos, bestPrioScore, bestPrioBucket, bestPrioKey = nil, nil, nil, nil
    local bestBuffPos, bestBuffScore, bestBuffRatio, bestBuffKey = nil, nil, nil, nil

    local _tokWallRp = nil
    local function isOffFieldTokenWallBlocked(tokPos)
      if not (tokPos and hrp and Atlas.Movement and Atlas.Movement.RawHelper) then
        return false
      end
      if not (workspace and type(workspace.Raycast) == "function") then
        return false
      end
      local isOffField = (Atlas.Movement.RawHelper(tokPos) ~= Atlas.State.CurrentField)
      local dir = Vector3.new(tokPos.X - hrp.Position.X, 0, tokPos.Z - hrp.Position.Z)
      local dirDist = dir.Magnitude
      if dirDist < (isOffField and 2.0 or 3.5) then
        return false
      end
      if not _tokWallRp then
        local okRp, rp = pcall(RaycastParams.new)
        if not (okRp and rp) then
          return false
        end
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local excl = {}
        if Atlas.Player.Character then table.insert(excl, Atlas.Player.Character) end
        for _, fN in ipairs({ "Monsters", "Particles", "Collectibles", "FlowerZones", "Flowers" }) do
          local fO = workspace:FindFirstChild(fN)
          if fO then table.insert(excl, fO) end
        end
        if Atlas.Services and Atlas.Services.Players and type(Atlas.Services.Players.GetPlayers) == "function" then
          local okPl, plrs = pcall(Atlas.Services.Players.GetPlayers, Atlas.Services.Players)
          if okPl and type(plrs) == "table" then
            for _, pl in ipairs(plrs) do
              if pl and pl.Character and pl.Character ~= Atlas.Player.Character then
                table.insert(excl, pl.Character)
              end
            end
          end
        end
        rp.FilterDescendantsInstances = excl
        pcall(function() rp.RespectCanCollide = true end)
        rp.IgnoreWater = true
        _tokWallRp = rp
      end
      local okHit, hit = pcall(workspace.Raycast, workspace, hrp.Position + Vector3.new(0, 1.5, 0), dir, _tokWallRp)
      if not (okHit and hit ~= nil and hit.Instance ~= nil) then
        return false
      end
      if isOffField then
        return true
      end
      local okSz, instSize = pcall(function() return hit.Instance.Size end)
      local tallWall = okSz and instSize and (instSize.Y >= 3.5)
      return tallWall and (hit.Distance < (dirDist - 2.2))
    end

    if not lootOnly and fBucket.bufftoken then
      local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
      local buffEvalCache = {}
      for key, entry in pairs(fBucket.bufftoken) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        local pos = entry and entry.Position
        if not pos or pruneIfTokenExpired(tokensMap, fBucket.bufftoken, key, nowClock) then
          if not pos then fBucket.bufftoken[key] = nil end
        elseif isOffFieldTokenWallBlocked(pos) then
          Atlas.Movement.MarkRecentlyReached(fBucket.bufftoken, key, 8.0)
        elseif not Atlas.Movement.IsRecentlyReached(fBucket.bufftoken, key)
          and isTokenHeightReachable(ctx, pos, hrp.Position) then
          local buffName = entry.Buff
          local iconId = entry.Icon or (tokensMap and tokensMap[key] and tokensMap[key][6])
          local isTargetPractice = (iconId == "8173559749")
          local isQuestIcon = (iconId and qIcons and qIcons[iconId] == true) == true
          local eval = buffEvalCache[buffName]
          if eval == nil then
            local okT, tile = false, nil
            if buffTile and buffTile.GetBuffTile then
              okT, tile = pcall(Atlas.ClientStatCache, buffTile.GetBuffTile, buffName)
            end
            local remB = (okT and type(tile) == "table" and type(tile.TimerDur) == "number" and type(tile.TimerStart) == "number")
              and (tile.TimerDur - (srvNow - tile.TimerStart)) or 0
            local ratio = (okT and type(tile) == "table" and type(tile.TimerDur) == "number" and tile.TimerDur > 0)
              and (remB / tile.TimerDur) or 0
            local maxS = MAX_BUFF_STACKS[buffName] or 1
            local okI, _, curS = false, nil, 0
            if buffTile and buffTile.GetBuffInfo then
              okI, _, curS = pcall(Atlas.ClientStatCache, buffTile.GetBuffInfo, buffName)
            end
            local curStacks = okI and (tonumber(curS) or 0) or 0
            local needS = curStacks < maxS
            if remB <= 4 or needS then
              if needS then
                ratio = math.min(ratio, curStacks / math.max(maxS, 1) * 0.5)
              end
              eval = { urgent = true, critical = (remB <= 2.5 or curStacks == 0), ratio = math.clamp(ratio, 0, 1) }
            else
              eval = { urgent = false, critical = false, ratio = 1 }
            end
            buffEvalCache[buffName] = eval
          end
          if eval.urgent or isQuestIcon or isTargetPractice then
            local dx = pos.X - hrp.Position.X
            local dz = pos.Z - hrp.Position.Z
            local dist = math.sqrt(dx * dx + dz * dz)
            local tm = tokensMap and tokensMap[key]
            local tokRem = (tm and tm[5]) and (tm[5] - nowClock) or nil
            local reachable = (tokRem == nil) or ((math.max(0, dist - 4.0) / cruiseWs) <= (tokRem - 0.08))
            if reachable then
              -- Combine urgency with distance in studs (never sprint 90 studs past a 5-stud buff token!)
              local effRatio = (isQuestIcon or isTargetPractice) and math.min(eval.ratio, 0.15) or eval.ratio
              local urgencyBonus = (1 - effRatio) * 32 + (eval.critical and 15 or 0) + (isQuestIcon and 22 or 0) + (isTargetPractice and 20 or 0)
              local bScore = dist - urgencyBonus
              if tokRem and tokRem > 0 and tokRem < 3.0 then
                bScore = bScore - (3.0 - tokRem) * 16
              end
              if (not bestBuffPos or bScore < bestBuffScore)
                and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
                and not isAvoided(ctx, pos) then
                bestBuffPos = pos
                bestBuffScore = bScore
                bestBuffRatio = effRatio
                bestBuffKey = key
              end
            end
          end
        end
      end
    end

    local function scanPrioBucket(bucketName)
      local tbl = fBucket[bucketName]
      if not tbl then
        return false
      end
      for key, pos in pairs(tbl) do
        if ctx.cancelled or ctx.cancelled2 then
          return true
        end
        if not pos or pruneIfTokenExpired(tokensMap, tbl, key, nowClock) then
          if not pos then tbl[key] = nil end
        elseif isOffFieldTokenWallBlocked(pos) then
          Atlas.Movement.MarkRecentlyReached(tbl, key, 8.0)
        elseif not Atlas.Movement.IsRecentlyReached(tbl, key)
          and not (bucketName == "priotoken" and fBucket.priotokenloot and Atlas.Movement.IsRecentlyReached(fBucket.priotokenloot, key))
          and not (bucketName == "priotokenloot" and fBucket.priotoken and Atlas.Movement.IsRecentlyReached(fBucket.priotoken, key))
          and isTokenHeightReachable(ctx, pos, hrp.Position) then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local dist = math.sqrt(dx * dx + dz * dz)
          local tm = tokensMap and tokensMap[key]
          local rem = (tm and tm[5]) and (tm[5] - nowClock) or nil
          local reachable = (rem == nil) or ((math.max(0, dist - 4.0) / cruiseWs) <= (rem - 0.08))
          if reachable then
            local score = dist
            if rem and rem > 0 and rem < 3.5 then
              score = score - (3.5 - rem) * 18
            end
            if qIcons and tm and tm[6] and qIcons[tm[6]] then
              score = score - 25
            end
            if (not bestPrioPos or score < bestPrioScore)
              and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
              and not isAvoided(ctx, pos) then
              bestPrioBucket = bucketName
              bestPrioPos = pos
              bestPrioScore = score
              bestPrioKey = key
            end
          end
        end
      end
      return false
    end

    if scanPrioBucket("priotokenloot") then
      return true
    end
    if not lootOnly and scanPrioBucket("priotoken") then
      return true
    end

    local bestPos, bestBucketName, bestKey = bestPrioPos, bestPrioBucket, bestPrioKey
    if bestBuffPos then
      if not bestPos or (bestBuffRatio <= 0.15 and bestBuffScore < bestPrioScore) then
        bestPos = bestBuffPos
        bestBucketName = "bufftoken"
        bestKey = bestBuffKey
      end
    end

    if not bestPos and not lootOnly and not hasLiveQuestFlowerTarget() then
      -- Rescue expiring regular tokens (<= 3.0s remaining, reachable by cruise ETA) before yielding to clouds/bubbles/flames/blooms
      local afCfgP = Atlas.Config and Atlas.Config.autofarm
      local rescueRem, rescueDistSq, rescuePos, rescueTbl, rescueKey = 3.01, math.huge, nil, nil, nil
      local function scanExpiringBucket(tbl)
        if type(tbl) ~= "table" then
          return false
        end
        for key, pos in pairs(tbl) do
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
          if not pos or pruneIfTokenExpired(tokensMap, tbl, key, nowClock) then
            if not pos then tbl[key] = nil end
          elseif not Atlas.Movement.IsRecentlyReached(tbl, key)
            and isTokenHeightReachable(ctx, pos, hrp.Position) then
            local tm = tokensMap and tokensMap[key]
            local rem = (tm and tm[5]) and (tm[5] - nowClock) or nil
            if rem and rem > 0 and rem <= 3.0
              and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
              and not isAvoided(ctx, pos) then
              local dx = pos.X - hrp.Position.X
              local dz = pos.Z - hrp.Position.Z
              local dSq = dx * dx + dz * dz
              local eta = math.max(0, math.sqrt(dSq) - 4.0) / cruiseWs
              if eta <= rem - 0.08 and (rem < rescueRem - 0.15 or (math.abs(rem - rescueRem) <= 0.15 and dSq < rescueDistSq)) then
                rescueRem = rem
                rescueDistSq = dSq
                rescuePos = pos
                rescueTbl = tbl
                rescueKey = key
              end
            end
          end
        end
        return false
      end
      if scanExpiringBucket(fBucket.token) then
        return true
      end
      if (wantQuestHoney or not (afCfgP and afCfgP.ignorehoney)) and scanExpiringBucket(fBucket.treattoken) then
        return true
      end
      if rescuePos then
        setLiveAction("Rescuing Expiring Token" .. fieldTag(), "farm")
        local rTok = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.antiglide) and 2.2 or 3.5
        return Atlas.Movement.MoveInField(true, ctx, rescuePos, rTok, rescueTbl, rescueKey, "soft", nil, nil, nil, { chainKeepMoving = true })
      end
    end

    if bestPos then
      if bestBucketName == "bufftoken" then
        local bEntry = fBucket.bufftoken and fBucket.bufftoken[bestKey]
        local bName = (type(bEntry) == "table" and bEntry.Buff) or "Buff"
        setLiveAction("Collecting " .. tostring(bName) .. " Token" .. fieldTag(), "farm")
      else
        setLiveAction("Collecting Priority Token" .. fieldTag(), "farm")
      end
      local rTok = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.antiglide) and 2.2 or 3.5
      local moveRes = Atlas.Movement.MoveInField(true, ctx, bestPos, rTok, fBucket[bestBucketName], bestKey, "soft", nil, nil, nil, { chainKeepMoving = true })
      if bestBucketName == "priotokenloot" and fBucket.priotoken and fBucket.priotoken[bestKey] ~= nil and Atlas.Movement.IsRecentlyReached(fBucket.priotokenloot, bestKey) then
        Atlas.Movement.MarkRecentlyReached(fBucket.priotoken, bestKey, 1.5)
      elseif bestBucketName == "priotoken" and fBucket.priotokenloot and fBucket.priotokenloot[bestKey] ~= nil and Atlas.Movement.IsRecentlyReached(fBucket.priotoken, bestKey) then
        Atlas.Movement.MarkRecentlyReached(fBucket.priotokenloot, bestKey, 1.5)
      end
      return moveRes
    end
  end, true, nil, { "ignoreprio" })

  -- === Task: clouds ===
  Atlas.TaskManager:Add("clouds", function(ctx)
    if hasLiveQuestFlowerTarget() then
      return
    end
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    if buffTile and buffTile.GetBuffInfo then
      local srvNow = getServerTimeSafe()
      for _, buffName in ipairs({ "Cloud Boost", "Cloud Boost+" }) do
        local okC, startTime = pcall(Atlas.ClientStatCache, buffTile.GetBuffInfo, buffName)
        if okC and startTime and (srvNow - startTime) < 6 then
          return
        end
      end
    end
    local clouds = Atlas.State.Trackers.cloud
    local hrp = Atlas.Player and Atlas.Player.HRP
    local anySeen = false
    local bestPlane, bestDistSq, bestKey = nil, nil, nil
    for key, info in pairs(clouds) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if not (key and key.Parent and info and info.Plane and info.Plane.Parent) then
        clouds[key] = nil
      else
        anySeen = true
        local pos = info.Plane.Position
        local liveField = pos and Atlas.Movement.RawHelper(pos) or info.Field
        if liveField then
          info.Field = liveField
        end
        if liveField == Atlas.State.CurrentField and not Atlas.Movement.IsRecentlyReached(clouds, key) and hrp and pos then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestPlane or distSq < bestDistSq)
            and not isOutsideCtxRange(ctx, pos)
            and not isAvoided(ctx, pos) then
            bestPlane = info.Plane
            bestDistSq = distSq
            bestKey = key
          end
        end
      end
    end
    if bestPlane then
      setLiveAction("Catching Cloud Boost" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestPlane, 4.5, clouds, bestKey, nil, nil, true, true, { brake = true, earlyBrake = true })
    end
    if not anySeen then
      Atlas.TaskManager.tasks.clouds = nil
    end
  end, true, "clouds", { "loot" })

  -- === Task: blooms ===
  Atlas.TaskManager:Add("blooms", function(ctx)
    if not (Atlas.Config.autofarm.blooms or (Atlas.Config.autoquest.enabled and Atlas.State.Quests.tasks.blooms)) then
      return
    end
    local afCfg = Atlas.Config.autofarm
    if (afCfg.scorching and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura"))
      or (afCfg.pop and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura"))
      or (afCfg.gummy and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura")) then
      return
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return
    end
    local blooms = Atlas.State.Trackers.bloom
    local nowClock = os.clock()
    local bestPos, bestDistSq = nil, nil
    for key, info in pairs(blooms) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if type(info) ~= "table" or not info.Position or (info.AddedAt and (nowClock - info.AddedAt) > 180) then
        blooms[key] = nil
      else
        local pos = info.Position
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(pos)
          if not info.Field then
            blooms[key] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestPos or distSq < bestDistSq) and not isAvoided(ctx, pos) then
            bestPos = pos
            bestDistSq = distSq
          end
        end
      end
    end
    if bestPos then
      ctx.bloomOrigin = bestPos
      ctx.bloomRange = 25
    elseif next(blooms) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.blooms = nil
    end
  end, true, "blooms", { "avoid", "loot", "range", "origin" })

  -- === Task: fuzzbombs ===
  Atlas.TaskManager:Add("fuzzbombs", function(ctx)
    if not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.fuzzbombs) then
      Atlas.TaskManager.tasks.fuzzbombs = nil
      return
    end
    if hasLiveQuestFlowerTarget() then
      return
    end
    local bombs = Atlas.State.Trackers.fuzzbomb
    local hrp = Atlas.Player and Atlas.Player.HRP
    local anySeen = false
    local bestPlane, bestDistSq, bestKey = nil, nil, nil
    for key, info in pairs(bombs) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if not (key and key.Parent and info and info.Plane and info.Plane.Parent) then
        bombs[key] = nil
      else
        anySeen = true
        local pos = info.Plane.Position
        local liveField = pos and Atlas.Movement.RawHelper(pos) or info.Field
        if liveField then
          info.Field = liveField
        end
        if liveField == Atlas.State.CurrentField and not Atlas.Movement.IsRecentlyReached(bombs, key) and hrp and pos then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestPlane or distSq < bestDistSq)
            and not isOutsideCtxRange(ctx, pos)
            and not isAvoided(ctx, pos) then
            bestPlane = info.Plane
            bestDistSq = distSq
            bestKey = key
          end
        end
      end
    end
    if bestPlane then
      setLiveAction("Popping Fuzz Bomb" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestPlane, 2.5, bombs, bestKey, "soft", nil, true)
    end
    if not anySeen then
      Atlas.TaskManager.tasks.fuzzbombs = nil
    end
  end, true, "fuzzbombs", { "loot" })

  -- === Task: bubbles ===
  Atlas.TaskManager:Add("bubbles", function(ctx)
    local afCfg = Atlas.Config.autofarm
    local qBubbles = Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.bubbles
    if not qBubbles and hasLiveQuestFlowerTarget() then
      return
    end
    if not afCfg.bubbles and not qBubbles then
      if not (afCfg.pop and (Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura")
        or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Tidal Surge"))) then
        return
      end
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return
    end
    local bubbles = Atlas.State.Trackers.bubble
    local nowClock = os.clock()
    local bestPos, bestScore, bestKey = nil, nil, nil
    for key, info in pairs(bubbles) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if type(info) ~= "table" or not info.Position or (info.AddedAt and (nowClock - info.AddedAt) > 10) then
        bubbles[key] = nil
      elseif not Atlas.Movement.IsRecentlyReached(bubbles, key) then
        local pos = info.Position
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(pos)
          if not info.Field then
            bubbles[key] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField then
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local dist = math.sqrt(dx * dx + dz * dz)
          -- Prioritize Gold Bubbles (-25 studs), bubble clusters, and expiring bubbles
          local score = dist - (info.Gold and 25 or 0)
          if info.AddedAt then
            local age = nowClock - info.AddedAt
            if age > 5 then
              score = score - math.min(12, (age - 5) * 2.5)
            end
          end
          local nearB = 0
          for oKey, oInfo in pairs(bubbles) do
            if oKey ~= key and type(oInfo) == "table" and oInfo.Position and oInfo.Field == Atlas.State.CurrentField then
              local bdx, bdz = oInfo.Position.X - pos.X, oInfo.Position.Z - pos.Z
              if (bdx * bdx + bdz * bdz) <= 100 then
                nearB = nearB + 1
                if nearB >= 3 then break end
              end
            end
          end
          score = score - nearB * 4
          if (not bestPos or score < bestScore)
            and not isOutsideCtxRange(ctx, pos)
            and not isAvoided(ctx, pos) then
            bestPos = pos
            bestScore = score
            bestKey = key
          end
        end
      end
    end
    if bestPos then
      setLiveAction("Popping Bubble" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestPos, 5, bubbles, bestKey, "soft", nil, nil, nil, { brake = true, earlyBrake = true })
    end
    if next(bubbles) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.bubbles = nil
    end
  end, true, "bubbles", { "loot" })

  -- === Task: flames ===
  Atlas.TaskManager:Add("flames", function(ctx)
    local afCfg = Atlas.Config.autofarm
    local flameHeatStart = afCfg.flames and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Flame Heat") or nil
    local scorchStart, scorchScore = nil, nil
    if afCfg.scorching then
      scorchStart, scorchScore = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
    end
    local qFlames = Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.flames
    if not qFlames and hasLiveQuestFlowerTarget() then
      return
    end
    local wantFlameHeat = afCfg.flames and (not flameHeatStart or (os.time() - flameHeatStart) > 4)
    if not wantFlameHeat and not qFlames then
      if not scorchStart then
        return
      end
      if afCfg.scorchingscore ~= 0 and scorchScore >= afCfg.scorchingscore then
        return
      end
    end
    if not (Atlas.State.CurrentFieldSize and Atlas.State.CurrentFieldPos) then
      return
    end

    local activeFlames = {}
    local minFX, maxFX, minFZ, maxFZ = math.huge, -math.huge, math.huge, -math.huge
    local flames = Atlas.State.Trackers.flame
    local nowClock = os.clock()
    for fPos, info in pairs(flames) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      if type(info) ~= "table" or not info.End or info.End <= nowClock then
        flames[fPos] = nil
      elseif info.Active then
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(fPos)
          if not info.Field then
            flames[fPos] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField and not isOutsideCtxRange(ctx, fPos) then
          local fx, fz = fPos.X, fPos.Z
          activeFlames[#activeFlames + 1] = { x = fx, z = fz, dark = info.Dark == true }
        end
      end
    end
    local nFlames = #activeFlames
    if nFlames == 0 then
      if next(flames) == nil and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.flames = nil
      end
      return
    end

    -- O(nFlames^2) Dark-weighted cluster centroid (replaces dense 900-cell grid scan)
    local hrp = Atlas.Player and Atlas.Player.HRP
    local hrpY = (hrp and hrp.Position.Y) or Atlas.State.CurrentFieldPos.Y
    local bestWeight, bestSumSq, bestSpot = 0, math.huge, nil
    for i = 1, nFlames do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      local seed = activeFlames[i]
      local wSum, cx, cz, sumSq = 0, 0, 0, 0
      for j = 1, nFlames do
        local fl = activeFlames[j]
        local dx = fl.x - seed.x
        local dz = fl.z - seed.z
        local dSq = dx * dx + dz * dz
        if dSq <= 225 then
          local w = fl.dark and 1.5 or 1.0
          wSum = wSum + w
          cx = cx + fl.x * w
          cz = cz + fl.z * w
          sumSq = sumSq + dSq
        end
      end
      if wSum > 0 then
        local spotX, spotZ = cx / wSum, cz / wSum
        if (wSum > bestWeight or (wSum == bestWeight and sumSq < bestSumSq))
          and (not ctx.avoid or not Atlas.Movement.MathHelper(Vector3.new(spotX, hrpY, spotZ), ctx.avoid)) then
          bestSpot = Vector3.new(spotX, 0, spotZ)
          bestWeight = wSum
          bestSumSq = sumSq
        end
      end
    end
    if bestSpot then
      -- Yield to tokens/Precise/bubbles when already standing inside flame cluster (<= 5 studs)
      if hrp then
        local hdx = bestSpot.X - hrp.Position.X
        local hdz = bestSpot.Z - hrp.Position.Z
        if (hdx * hdx + hdz * hdz) <= 25 then
          return nil
        end
      end
      setLiveAction("Farming Flames" .. fieldTag(), "farm")
      return Atlas.Movement.MoveInField(true, ctx, bestSpot, 5)
    end
  end, true, "flames", { "loot" })

  -- === Balloon / Mark overlap tracker (_R[144] is read by ui/tabs/farming.lua) ===
  local function closestClusterDistSq(cluster)
    if not (Atlas.Player and Atlas.Player.HRP) then
      return math.huge
    end
    local hrpPos = Atlas.Player.HRP.Position
    local bestSq = math.huge
    for _, pt in ipairs(cluster) do
      local dx = pt.x - hrpPos.X
      local dz = pt.z - hrpPos.Z
      local dSq = dx * dx + dz * dz
      if dSq < bestSq then
        bestSq = dSq
      end
    end
    return bestSq
  end

  local overlapTracker = {
    check = function(self, pos)
      local items = self.items
      if not items then
        return true
      end
      local px, pz = pos.X, pos.Z
      for _, itm in ipairs(items) do
        local dx = px - itm.x
        local dz = pz - itm.z
        if (dx * dx + dz * dz) < itm.r then
          return true
        end
      end
      return nil
    end,
    task = function(self, enable)
      if enable then
        if Atlas.ThreadManager:Get("overlap") then
          return
        end
        Atlas.ThreadManager:Add("overlap", function()
          local function resolveEntryPosAndRadius(entry)
            local kind, key, obj = entry[1], entry[2], entry[3]
            local pos
            local nowClk = os.clock()
            if kind == "balloon" then
              if key and key.Parent and obj and obj.Body and obj.Body.Parent then
                pos = obj.Body.Position
              else
                if Atlas.State.Trackers and Atlas.State.Trackers[kind] then
                  Atlas.State.Trackers[kind][key] = nil
                end
                return nil, nil
              end
            else
              if type(obj) ~= "table" or (obj.Model and not obj.Model.Parent) then
                if Atlas.State.Trackers and Atlas.State.Trackers[kind] then
                  Atlas.State.Trackers[kind][key] = nil
                end
                if kind == "mark" and Atlas.State.Trackers and Atlas.State.Trackers.precisemark then
                  Atlas.State.Trackers.precisemark[key] = nil
                end
                return nil, nil
              end
              pos = obj.Position
            end
            if not pos then
              return nil, nil
            end
            local resolvedField = obj.Field
            if kind == "balloon" then
              local liveF = Atlas.Movement.RawHelper(pos)
              if not liveF and obj.Root and obj.Root.Parent and obj.Root.Position then
                liveF = Atlas.Movement.RawHelper(obj.Root.Position)
              end
              if liveF then
                obj.Field = liveF
                resolvedField = liveF
              elseif not resolvedField then
                if obj.AddedAt and (nowClk - obj.AddedAt) < 3.0 then
                  return nil, nil
                end
                if Atlas.State.Trackers and Atlas.State.Trackers[kind] then
                  Atlas.State.Trackers[kind][key] = nil
                end
                return nil, nil
              end
            elseif not resolvedField then
              obj.Field = Atlas.Movement.RawHelper(pos)
              resolvedField = obj.Field
              if not resolvedField then
                if Atlas.State.Trackers and Atlas.State.Trackers[kind] then
                  Atlas.State.Trackers[kind][key] = nil
                end
                return nil, nil
              end
            end
            if resolvedField ~= Atlas.State.CurrentField then
              return nil, nil
            end
            local radius = (kind == "balloon") and 12 or (obj.Radius or 0)
            return pos, radius
          end

          while task.wait(0.25) do
            if not (Atlas.TaskManager and Atlas.State and Atlas.Config and Atlas.Config.autofarm and Atlas.State.Trackers) then
              return
            end
            if Atlas.TaskManager.status ~= "farm" or not Atlas.State.CurrentField then
              self.items = nil
              continue
            end

            local allEntries = {}
            if Atlas.Config.autofarm.balloons then
              for k, v in pairs(Atlas.State.Trackers.balloon) do
                table.insert(allEntries, { "balloon", k, v })
              end
            end
            local aqMarksActive = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
              and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.marks) == true
            if Atlas.Config.autofarm.marks or aqMarksActive then
              for k, v in pairs(Atlas.State.Trackers.mark) do
                table.insert(allEntries, { "mark", k, v })
              end
            end

            local resolved = {}
            for _, entry in ipairs(allEntries) do
              local pos, rad = resolveEntryPosAndRadius(entry)
              if pos and rad then
                resolved[#resolved + 1] = { x = pos.X, z = pos.Z, rad = rad, r = rad * rad }
              end
            end

            local bestCluster = {}
            local bestDistSq = math.huge
            local nRes = #resolved
            for i = 1, nRes do
              local a = resolved[i]
              local cluster = { { x = a.x, z = a.z, r = a.r } }
              for j = 1, nRes do
                if i ~= j then
                  local b = resolved[j]
                  local dx = a.x - b.x
                  local dz = a.z - b.z
                  local sumR = a.rad + b.rad
                  if (dx * dx + dz * dz) < (sumR * sumR) then
                    cluster[#cluster + 1] = { x = b.x, z = b.z, r = b.r }
                  end
                end
              end
              if #cluster > #bestCluster then
                bestCluster = cluster
                bestDistSq = closestClusterDistSq(cluster)
              elseif #cluster == #bestCluster and #cluster > 0 then
                local cDistSq = closestClusterDistSq(cluster)
                if cDistSq < bestDistSq then
                  bestCluster = cluster
                  bestDistSq = cDistSq
                end
              end
            end

            self.items = (#bestCluster > 0) and bestCluster or nil
          end
        end)
        return
      end

      local aqMarksOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.pollen) == true
      if not (Atlas.Config.autofarm.balloons or Atlas.Config.autofarm.marks or aqMarksOn) then
        self.items = nil
        Atlas.ThreadManager:Cancel("overlap")
      end
    end,
  }
  _R[144] = overlapTracker

  -- === Task: token ===
  Atlas.TaskManager:Add("token", function(ctx)
    local trackers = Atlas.State and Atlas.State.Trackers
    local fieldMap = trackers and trackers.field
    if not fieldMap then
      return
    end
    local tokensMap = trackers.tokensmap
    local afCfg = Atlas.Config.autofarm
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled) == true
    local qTasks = aqOn and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks or nil
    local qIcons = getQuestTokenIcons()
    local wantQuestMarks = (qTasks and qTasks.marks) == true
    local wantQuestHoney = (qTasks and (qTasks.honeytokens or qTasks.sparkles or qTasks.leaves or qTasks.generictokens)) == true
    local useAreaFilter = (not ctx.avoid) and (not ctx.loot) and (afCfg.marks or afCfg.balloons or wantQuestMarks)
      and overlapTracker and type(overlapTracker.check) == "function"
    local rangeSq = (ctx.range and ctx.origin) and (ctx.range * ctx.range) or nil
    local bloomOrigin = ctx.bloomOrigin
    local bloomRangeSq = (bloomOrigin and ctx.bloomRange) and (ctx.bloomRange * ctx.bloomRange) or nil
    local maxDistSqForQuestFlower = ((not ctx.loot) and hasLiveQuestFlowerTarget()) and 256 or nil
    local antiGlideOn = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.antiglide == true)
    local tokStopR = antiGlideOn and 2.2 or 3.5

    local function pickNextToken(curOriginPos, headingX, headingZ, excludeId, maxChainDistSq)
      local nowClock = os.clock()
      local cruiseWs = getCruiseWalkSpeed()
      local sparkleLootPos = (Atlas.State and Atlas.State._sparkleLootUntil and Atlas.State._sparkleLootUntil >= nowClock) and Atlas.State._sparkleLootPos or nil
      local includeTreat = ctx.loot2 or (not afCfg.ignorehoney) or wantQuestHoney or (sparkleLootPos ~= nil)

      local bestAreaScore, bestAreaPos, bestAreaTbl, bestAreaId, bestAreaBucket
      local bestFallScore, bestFallPos, bestFallTbl, bestFallId, bestFallBucket
      local cancelledHit = false

      local function countNearAllBuckets(fTbl, pos, selfId)
        if not fTbl then return 0 end
        local near = 0
        for _, bNm in ipairs({ "token", "priotoken", "priotokenloot", "treattoken" }) do
          local bt = fTbl[bNm]
          if bt then
            for oid, opos in pairs(bt) do
              if oid ~= selfId and opos and opos.X then
                local ox, oz = opos.X - pos.X, opos.Z - pos.Z
                if (ox * ox + oz * oz) <= 100 then
                  near = near + 1
                  if near >= 4 then return near end
                end
              end
            end
          end
        end
        if fTbl.bufftoken then
          for oid, oent in pairs(fTbl.bufftoken) do
            local opos = oent and oent.Position
            if oid ~= selfId and opos and opos.X then
              local ox, oz = opos.X - pos.X, opos.Z - pos.Z
              if (ox * ox + oz * oz) <= 100 then
                near = near + 1
                if near >= 4 then return near end
              end
            end
          end
        end
        return near
      end

      local function scoreAndConsider(pos, tbl, id, parentFieldTbl, applyAreaFilter, bucketName)
        if ctx.cancelled or ctx.cancelled2 then
          cancelledHit = true
          return true
        end
        if id == excludeId then
          return false
        end
        if not pos or pruneIfTokenExpired(tokensMap, tbl, id, nowClock) then
          if not pos and tbl then tbl[id] = nil end
          return false
        end
        if Atlas.Movement.IsRecentlyReached(tbl, id) then
          return false
        end
        if ctx.ignoreprio and fieldMap and Atlas.State.CurrentField then
          local curB = fieldMap[Atlas.State.CurrentField]
          if curB then
            if bucketName == "priotoken" and curB.priotokenloot and Atlas.Movement.IsRecentlyReached(curB.priotokenloot, id) then
              return false
            elseif bucketName == "priotokenloot" and curB.priotoken and Atlas.Movement.IsRecentlyReached(curB.priotoken, id) then
              return false
            end
          end
        end
        if not isTokenHeightReachable(ctx, pos, curOriginPos) then
          return false
        end
        if rangeSq then
          local rx = pos.X - ctx.origin.X
          local rz = pos.Z - ctx.origin.Z
          if (rx * rx + rz * rz) > rangeSq then
            return false
          end
        end
        if ctx.avoid and Atlas.Movement.MathHelper(pos, ctx.avoid) then
          return false
        end

        local dx = pos.X - curOriginPos.X
        local dz = pos.Z - curOriginPos.Z
        local distSq = dx * dx + dz * dz
        if maxDistSqForQuestFlower and distSq > maxDistSqForQuestFlower then
          return false
        end
        if maxChainDistSq and distSq > maxChainDistSq then
          return false
        end
        local dist = math.sqrt(distSq)
        local score = dist

        -- Heading momentum bonus (reduces back-and-forth zigzags)
        if headingX and headingZ and dist > 1.0 then
          local dot = (dx * headingX + dz * headingZ) / dist
          if maxChainDistSq and dot < 0.35 then
            return false
          end
          if dot > 0.3 then
            score = score - dot * 4.5
          end
        end

        local tm = tokensMap and tokensMap[id]
        local rem = (tm and tm[5]) and (tm[5] - nowClock) or nil
        local eta = math.max(0, dist - 4.0) / cruiseWs
        local reachable = (rem == nil) or (eta <= rem - 0.08)
        if rem and rem > 0 then
          if not reachable then
            return false
          else
            local isHighVal = (tm[2] == "tokenlink" or tm[2] == "priotoken" or tm[2] == "priotokenloot" or tm[4] == "rare")
            if isHighVal and rem < 4.5 then
              score = score - (4.5 - rem) * 20
            elseif rem < 4.0 then
              score = score - (4.0 - rem) * 14
            end
          end
        end

        if ctx.loot2 then
          if bucketName == "tokenlink" or (tm and tm[2] == "tokenlink") then
            score = score - 45
          elseif bucketName == "priotokenloot" or (tm and (tm[2] == "priotokenloot" or tm[4] == "rare")) then
            score = score - 35
          elseif bucketName == "priotoken" or (tm and tm[2] == "priotoken") then
            score = score - 25
          end
        end

        if qIcons and tm and tm[6] and qIcons[tm[6]] then
          score = score - 28
        end

        local nearCount = countNearAllBuckets(parentFieldTbl, pos, id)
        score = score - nearCount * 5

        if bloomRangeSq then
          local bx = pos.X - bloomOrigin.X
          local bz = pos.Z - bloomOrigin.Z
          if (bx * bx + bz * bz) <= bloomRangeSq then
            score = score - 10
          end
        end

        if applyAreaFilter and useAreaFilter then
          if overlapTracker:check(pos) then
            if not bestAreaPos or score < bestAreaScore then
              bestAreaScore, bestAreaPos, bestAreaTbl, bestAreaId, bestAreaBucket = score, pos, tbl, id, bucketName
            end
          else
            local urgentBypass = reachable and (
              (rem ~= nil and rem > 0 and rem <= 3.5)
              or (nearCount >= 2 and (rem == nil or rem <= 6.0))
              or (qIcons and tm and tm[6] and qIcons[tm[6]])
            )
            if urgentBypass then
              local bypassScore = score + 8
              if not bestAreaPos or bypassScore < bestAreaScore then
                bestAreaScore, bestAreaPos, bestAreaTbl, bestAreaId, bestAreaBucket = bypassScore, pos, tbl, id, bucketName
              end
            elseif not bestFallPos or score < bestFallScore then
              bestFallScore, bestFallPos, bestFallTbl, bestFallId, bestFallBucket = score, pos, tbl, id, bucketName
            end
          end
        else
          if not bestAreaPos or score < bestAreaScore then
            bestAreaScore, bestAreaPos, bestAreaTbl, bestAreaId, bestAreaBucket = score, pos, tbl, id, bucketName
          end
        end
        return false
      end

      local function scanField(fieldTbl)
        if type(fieldTbl) ~= "table" then
          return false
        end
        if ctx.ignoreprio then
          for _, bucketName in ipairs({ "priotoken", "priotokenloot", "tokenlink" }) do
            local tbl = fieldTbl[bucketName]
            if tbl then
              for id, pos in pairs(tbl) do
                if scoreAndConsider(pos, tbl, id, fieldTbl, false, bucketName) then
                  return true
                end
              end
            end
          end
        end
        if includeTreat and fieldTbl.treattoken then
          local onlyNearSparkle = sparkleLootPos ~= nil and (not (ctx.loot2 or (not afCfg.ignorehoney) or wantQuestHoney))
          for id, pos in pairs(fieldTbl.treattoken) do
            local allowThisTreat = true
            if onlyNearSparkle and pos then
              local sdx, sdz = pos.X - sparkleLootPos.X, pos.Z - sparkleLootPos.Z
              allowThisTreat = (sdx * sdx + sdz * sdz) <= 196
            end
            if allowThisTreat and scoreAndConsider(pos, fieldTbl.treattoken, id, fieldTbl, true, "treattoken") then
              return true
            end
          end
        end
        if fieldTbl.token then
          for id, pos in pairs(fieldTbl.token) do
            if scoreAndConsider(pos, fieldTbl.token, id, fieldTbl, true, "token") then
              return true
            end
          end
        end
        if fieldTbl.bufftoken then
          for id, entry in pairs(fieldTbl.bufftoken) do
            local pos = entry and entry.Position
            if scoreAndConsider(pos, fieldTbl.bufftoken, id, fieldTbl, true, "bufftoken") then
              return true
            end
          end
        end
        return false
      end

      if ctx.ignorefield then
        for _, fieldTbl in pairs(fieldMap) do
          if scanField(fieldTbl) then
            break
          end
        end
      else
        local curTbl = fieldMap[Atlas.State.CurrentField]
        if curTbl then
          scanField(curTbl)
        end
      end

      if cancelledHit then
        return "cancelled"
      end
      local allowFall = (maxChainDistSq == nil)
      local chosenPos = bestAreaPos or (allowFall and bestFallPos) or nil
      local chosenTbl = bestAreaPos and bestAreaTbl or (allowFall and bestFallTbl) or nil
      local chosenId = bestAreaPos and bestAreaId or (allowFall and bestFallId) or nil
      local chosenBucket = bestAreaPos and bestAreaBucket or (allowFall and bestFallBucket) or nil
      return chosenPos, chosenTbl, chosenId, chosenBucket
    end

    local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
    if not hrpPos then
      return
    end
    local hDir = (Atlas.State and Atlas.State._desiredMoveDir)
      or (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.MoveDirection)
    local hx, hz = nil, nil
    if hDir and type(hDir.X) == "number" and type(hDir.Z) == "number" and (hDir.X * hDir.X + hDir.Z * hDir.Z) > 0.01 then
      local hm = math.sqrt(hDir.X * hDir.X + hDir.Z * hDir.Z)
      hx, hz = hDir.X / hm, hDir.Z / hm
    end

    local chosenPos, chosenTbl, chosenId, chosenBucket = pickNextToken(hrpPos, hx, hz, nil, nil)
    if chosenPos == "cancelled" then
      return true
    end
    if not chosenPos then
      return
    end

    setLiveAction("Collecting Tokens" .. fieldTag(), "farm")
    local curP = Atlas.Player.HRP.Position
    local segDx, segDz = chosenPos.X - curP.X, chosenPos.Z - curP.Z
    local segDist = math.sqrt(segDx * segDx + segDz * segDz)
    local nextPos = nil
    if segDist > 0.5 then
      local ndx, ndz = segDx / segDist, segDz / segDist
      local pPos = pickNextToken(chosenPos, ndx, ndz, chosenId, 784)
      if pPos and pPos ~= "cancelled" then
        nextPos = pPos
      end
    end
    local chainOpts = nextPos and { chainKeepMoving = true } or nil
    local moveRes = Atlas.Movement.MoveInField(true, ctx, chosenPos, tokStopR, chosenTbl, chosenId, "soft", nil, nil, nil, chainOpts)
    if ctx.ignoreprio and (chosenBucket == "priotoken" or chosenBucket == "priotokenloot") and Atlas.State.CurrentField then
      local curB = fieldMap[Atlas.State.CurrentField]
      if curB then
        if chosenBucket == "priotokenloot" and curB.priotoken and curB.priotoken[chosenId] ~= nil and Atlas.Movement.IsRecentlyReached(chosenTbl, chosenId) then
          Atlas.Movement.MarkRecentlyReached(curB.priotoken, chosenId, 1.5)
        elseif chosenBucket == "priotoken" and curB.priotokenloot and curB.priotokenloot[chosenId] ~= nil and Atlas.Movement.IsRecentlyReached(chosenTbl, chosenId) then
          Atlas.Movement.MarkRecentlyReached(curB.priotokenloot, chosenId, 1.5)
        end
      end
    end
    return moveRes
  end, true)

  -- === Task: leaves ===
  Atlas.TaskManager:Add("leaves", function(ctx)
    local afCfg = Atlas.Config and Atlas.Config.autofarm or {}
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled) == true
    local qTasks = aqOn and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks or nil
    local qSparkles = (qTasks and qTasks.sparkles) == true
    local qLeaves = (qTasks and qTasks.leaves) == true
    if aqOn and not (afCfg.leaves or qSparkles or qLeaves) then
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.leaves = nil
      end
      return
    end
    local leaves = Atlas.State.Trackers.leaves
    local hrp = Atlas.Player and Atlas.Player.HRP
    local nowClock = os.clock()
    local bestPos, bestDistSq, bestKey, bestInfo, bestPri = nil, nil, nil, nil, -1
    local needArea = (not ctx.avoid) and (not ctx.loot) and (not qSparkles) and (not qLeaves)
      and (afCfg.balloons or afCfg.marks)

    for key, info in pairs(leaves) do
      if ctx.cancelled or ctx.cancelled2 then
        return true
      end
      local leafTtl = (type(info) == "table" and info.Kind == "Sparkles") and 60 or 15
      local deadPart = (type(info) == "table" and info.Particle and (not info.Particle.Parent or info.Particle.Enabled == false))
      if not (key and key.Parent) or type(info) ~= "table" or deadPart or (info.AddedAt and (nowClock - info.AddedAt) > leafTtl) then
        leaves[key] = nil
      elseif not Atlas.Movement.IsRecentlyReached(leaves, key) and hrp and key.Position then
        local pos = key.Position
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(pos)
          if not info.Field then
            leaves[key] = nil
          end
        end
        if info.Field == Atlas.State.CurrentField then
          local isThisSparkle = (info.Kind == "Sparkles")
          local pri = 1
          if qSparkles then
            pri = isThisSparkle and 3 or 1
          elseif qLeaves then
            pri = (info.Kind == "LeafBurst") and 3 or 1
          elseif isThisSparkle then
            pri = 2
          end
          local dx = pos.X - hrp.Position.X
          local dz = pos.Z - hrp.Position.Z
          local distSq = dx * dx + dz * dz
          if (not bestPos or pri > bestPri or (pri == bestPri and distSq < bestDistSq))
            and not (ctx.xflame and isOutsideCtxRange(ctx, pos))
            and not isAvoided(ctx, pos)
            and (not needArea or isThisSparkle or overlapTracker:check(pos)) then
            bestPos = pos
            bestDistSq = distSq
            bestKey = key
            bestInfo = info
            bestPri = pri
          end
        end
      end
    end

    if not bestPos then
      if (qSparkles or qLeaves) and Atlas.Features and type(Atlas.Features.ScanFlowerEffects) == "function" then
        local lastQScan = Atlas.State and Atlas.State._lastQuestFlowerRescan or 0
        if (nowClock - lastQScan) >= 6 then
          if Atlas.State then Atlas.State._lastQuestFlowerRescan = nowClock end
          pcall(Atlas.Features.ScanFlowerEffects, false)
        end
      end
      if not next(leaves) and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.leaves = nil
      end
      return
    end
    local isSparkle = (bestInfo and bestInfo.Kind == "Sparkles")
    setLiveAction((isSparkle and "Digging Sparkles" or "Collecting Leaves") .. fieldTag(), isSparkle and "quest" or "farm")
    local approachR = isSparkle and 1.6 or 2.5
    if Atlas.Movement.MoveInField(nil, ctx, bestPos, approachR, leaves, bestKey, isSparkle and "soft" or nil) then
      if not (ctx.cancelled or ctx.cancelled2) then
        Atlas.Movement.MarkRecentlyReached(leaves, bestKey, 4.0)
      end
      return true
    end
    Atlas.Movement.SafeMove(0, 0)
    local maxHold = isSparkle and 3.2 or 0.45
    local waitStart = os.clock()
    local lastDigAt = 0
    local popped = false
    local appliedSparkleHoldBrake = false
    if isSparkle and Atlas.State then
      Atlas.State._tokenBrakeSpeed = 36
      appliedSparkleHoldBrake = true
    end
    while not ctx.cancelled and not ctx.cancelled2
      and (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) do
      local curEntry = leaves[bestKey]
      local partDead = curEntry and curEntry.Particle and (not curEntry.Particle.Parent or curEntry.Particle.Enabled == false)
      if not curEntry or not bestKey.Parent or partDead then
        popped = true
        break
      end
      local nowH = os.clock()
      if (nowH - waitStart) > maxHold then
        break
      end
      -- Stay dead-center on the sparkling flower tile while digging so short-range/directional collectors hit it
      if isSparkle and Atlas.Player and Atlas.Player.HRP then
        local hp = Atlas.Player.HRP.Position
        local sdx, sdz = bestPos.X - hp.X, bestPos.Z - hp.Z
        if (sdx * sdx + sdz * sdz) > 4.84 then
          Atlas.Movement.SafeMove(sdx, sdz)
        else
          Atlas.Movement.SafeMove(0, 0)
        end
      end
      -- Always dig Sparkles even if Face/Refresh temporarily paused regular dig
      if (isSparkle or not Atlas.State.DigPaused) and (nowH - lastDigAt) >= 0.15 then
        local collectFn = Atlas.Modules and Atlas.Modules.LocalCollect
        if collectFn then
          lastDigAt = nowH
          pcall(Atlas.ClientStatCache, collectFn)
        end
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    if appliedSparkleHoldBrake and Atlas.State then
      Atlas.State._tokenBrakeSpeed = nil
    end
    Atlas.Movement.SafeMove(0, 0)
    local stillAliveSparkle = isSparkle and (not popped) and bestKey and bestKey.Parent
      and bestInfo and bestInfo.Particle and bestInfo.Particle.Parent and bestInfo.Particle.Enabled ~= false
    if stillAliveSparkle then
      Atlas.Movement.MarkRecentlyReached(leaves, bestKey, 4.0)
    else
      leaves[bestKey] = nil
      Atlas.Movement.MarkRecentlyReached(leaves, bestKey, 4.0)
      if popped and not ctx.cancelled and not ctx.cancelled2 then
        if isSparkle and Atlas.State then
          Atlas.State._sparkleLootPos = bestPos
          Atlas.State._sparkleLootField = Atlas.State.CurrentField
          Atlas.State._sparkleLootUntil = os.clock() + 2.5
        end
        -- Wait briefly only for Sparkles drops (avoids 0.45s stall on empty LeafBurst!)
        if isSparkle then
          local lootWaitStart = os.clock()
          while not ctx.cancelled and not ctx.cancelled2 and (os.clock() - lootWaitStart) < 0.45 do
            if hasNearbyFieldToken(bestPos, 14) then
              break
            end
            Atlas.Services.RunService.Heartbeat:Wait()
          end
        end
      end
    end
    return true
  end, true, "leaves", { "loot" })

  -- === Task: flower ===
  do
    local cachedAvoidSnap = nil
    local cachedNodes = nil
    local cachedGrid = nil
    local lastAvoidField = nil
    local lastGridBuildAt = 0
    local flowerPatternStep = 0

    local function avoidHasChanged(avoidMap)
      if lastAvoidField ~= (Atlas.State and Atlas.State.CurrentField) then
        return true
      end
      if type(cachedAvoidSnap) ~= "table" or cachedAvoidSnap == avoidMap then
        return true
      end
      local countNew = 0
      local hasDynamic = false
      for k, v in pairs(avoidMap) do
        countNew = countNew + 1
        if type(k) ~= "vector" and not (typeof and typeof(k) == "Vector3") and not (type(k) == "table" and k.Position == nil and k.X ~= nil) then
          hasDynamic = true
          if cachedAvoidSnap[k] ~= v then
            return true
          end
        elseif cachedAvoidSnap[k] ~= v then
          return true
        end
      end
      if countNew ~= countMapKeys(cachedAvoidSnap) then
        return true
      end
      if hasDynamic then
        return (os.clock() - lastGridBuildAt) >= 0.15
      end
      return false
    end

    local function shortIdleWait(ctx)
      local waitStart = os.clock()
      while not ctx.cancelled and not ctx.cancelled2 and (os.clock() - waitStart) < 0.08 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      return true
    end

    Atlas.TaskManager:Add("flower", function(ctx)
      if not (Atlas.State.CurrentFieldSize and Atlas.State.CurrentFieldPos and Atlas.Player and Atlas.Player.HRP) then
        return
      end
      local sizeX = Atlas.State.CurrentFieldSize.X
      local sizeZ = Atlas.State.CurrentFieldSize.Z
      local fieldPos = Atlas.State.CurrentFieldPos

      if ctx.avoid then
        if not cachedAvoidSnap or avoidHasChanged(ctx.avoid) then
          local snap = {}
          if type(ctx.avoid) == "table" then
            for ak, av in pairs(ctx.avoid) do
              snap[ak] = av
            end
          end
          lastAvoidField = Atlas.State and Atlas.State.CurrentField
          lastGridBuildAt = os.clock()
          cachedAvoidSnap = snap
          cachedNodes, cachedGrid = Atlas.Movement.PathGrid(ctx.avoid)
        end

        if next(cachedNodes) then
          local nodeList = {}
          for _, n in pairs(cachedNodes) do
            table.insert(nodeList, n)
          end
          if #nodeList > 0 then
            for _ = 1, 5 do
              if ctx.cancelled or ctx.cancelled2 then
                return true
              end
              local hrp = Atlas.Player and Atlas.Player.HRP
              if not hrp then
                return true
              end
              local cand = nodeList[math.random(1, #nodeList)]
              local dx = cand.X - hrp.Position.X
              local dz = cand.Z - hrp.Position.Z
              if (dx * dx + dz * dz) >= 36 and not isOutsideCtxRange(ctx, cand) then
                local path = _R[114](ctx, hrp.Position, cand, nil, cachedNodes, cachedGrid, true)
                if ctx.cancelled or ctx.cancelled2 then
                  return true
                end
                if path then
                  for _, wp in ipairs(path) do
                    if Atlas.Movement.MoveInField(nil, ctx, wp.Position, 4) then
                      return true
                    end
                  end
                  return true
                end
              end
            end

            -- Fallback: if 5 random safe nodes failed pathfinding, move toward the nearest safe node
            if not (ctx.cancelled or ctx.cancelled2) and Atlas.Player and Atlas.Player.HRP then
              local hrpP = Atlas.Player.HRP.Position
              local bestSafe, bestDSq = nil, math.huge
              for _, np in ipairs(nodeList) do
                local dx, dz = np.X - hrpP.X, np.Z - hrpP.Z
                local dSq = dx * dx + dz * dz
                if dSq > 16 and dSq < bestDSq and not isOutsideCtxRange(ctx, np) then
                  bestDSq = dSq
                  bestSafe = np
                end
              end
              if bestSafe then
                return Atlas.Movement.MoveInField(nil, ctx, bestSafe, 4)
              end
            end
          end
        end
        return shortIdleWait(ctx)
      end

      local targetX, targetZ = nil, nil
      local wantQuestMarks = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
        and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.marks) == true
      local needOverlap = (not ctx.loot) and (Atlas.Config.autofarm.balloons or Atlas.Config.autofarm.marks or wantQuestMarks)

      local effOrigin = ctx.origin or ctx.bloomOrigin
      local effRange = ctx.range or ctx.bloomRange
      if effRange and effOrigin then
        local rangeSq = effRange * effRange
        for attempt = 1, 100 do
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
          local tx = fieldPos.X + math.random(-sizeX / 2, sizeX / 2)
          local tz = fieldPos.Z + math.random(-sizeZ / 2, sizeZ / 2)
          local ox = tx - effOrigin.X
          local oz = tz - effOrigin.Z
          local hrp = Atlas.Player and Atlas.Player.HRP
          if not hrp then
            return true
          end
          local hdx = tx - hrp.Position.X
          local hdz = tz - hrp.Position.Z
          local minSq = (attempt < 15) and 36 or 25
          if (ox * ox + oz * oz) < rangeSq and (hdx * hdx + hdz * hdz) > minSq then
            if not needOverlap or attempt >= 25 or overlapTracker:check(Vector3.new(tx, 0, tz)) then
              targetX, targetZ = tx, tz
              break
            end
          end
        end
      else
        local minX = fieldPos.X - math.max(sizeX / 2 - 1, 1)
        local maxX = fieldPos.X + math.max(sizeX / 2 - 1, 1)
        local minZ = fieldPos.Z - math.max(sizeZ / 2 - 1, 1)
        local maxZ = fieldPos.Z + math.max(sizeZ / 2 - 1, 1)
        local hx = math.min(math.max(sizeX / 2 - 2, 4), 20)
        local hz = math.min(math.max(sizeZ / 2 - 2, 4), 20)
        local cx, cz = fieldPos.X, fieldPos.Z
        if Atlas.Config.autofarm.sprinklers then
          local sprType = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprinklerType
          local isSingleSpr = (sprType == nil or sprType == "Basic Sprinkler" or sprType == "The Supreme Saturator")
          if isSingleSpr then
            if Atlas.Config.autofarm.sprinklerpos == "Top" then
              cz = cz - sizeZ / 4
            elseif Atlas.Config.autofarm.sprinklerpos == "Bottom" then
              cz = cz + sizeZ / 4
            end
          end
        end

        for attempt = 0, 99 do
          if ctx.cancelled or ctx.cancelled2 then
            return true
          end
          local hrp = Atlas.Player and Atlas.Player.HRP
          if not hrp then
            return true
          end
          local hrpP = hrp.Position
          local tx, tz = nil, nil
          local pickedX, pickedZ = nil, nil

          if attempt == 0 and needOverlap then
            if type(overlapTracker.items) == "table" and #overlapTracker.items > 0 then
              local sumX, sumZ = 0, 0
              for _, itm in ipairs(overlapTracker.items) do
                sumX = sumX + itm.x
                sumZ = sumZ + itm.z
              end
              local centX = sumX / #overlapTracker.items
              local centZ = sumZ / #overlapTracker.items
              local dx, dz = centX - hrpP.X, centZ - hrpP.Z
              if (dx * dx + dz * dz) > 36 then
                pickedX, pickedZ = centX, centZ
              end
            end
            local tr = Atlas.State and Atlas.State.Trackers
            local curFld = Atlas.State and Atlas.State.CurrentField
            if not pickedX and Atlas.Config.autofarm.balloons and tr and type(tr.balloon) == "table" then
              local bestBSq = math.huge
              for bKey, b in pairs(tr.balloon) do
                local keyIsInst = (type(bKey) == "userdata") or (type(bKey) == "table" and bKey.ClassName ~= nil)
                local keyAlive = (not keyIsInst) or (bKey.Parent ~= nil)
                local body = b and b.Body
                local bodyIsInst = (type(body) == "userdata") or (type(body) == "table" and body.ClassName ~= nil)
                local bodyAlive = body and ((not bodyIsInst) or body.Parent ~= nil)
                local bodyOk = keyAlive and b and ((bodyAlive and body.Position) or b.Position) or nil
                if bodyOk then
                  local bFld = b.Field
                  if not bFld and Atlas.Movement and Atlas.Movement.RawHelper then
                    bFld = Atlas.Movement.RawHelper(bodyOk)
                    if not bFld and b.Root and b.Root.Parent and b.Root.Position then
                      bFld = Atlas.Movement.RawHelper(b.Root.Position)
                    end
                    if bFld then b.Field = bFld end
                  end
                  if bFld == curFld then
                    local dx, dz = bodyOk.X - hrpP.X, bodyOk.Z - hrpP.Z
                    local dSq = dx * dx + dz * dz
                    if dSq > 36 and dSq < bestBSq then
                      bestBSq = dSq
                      pickedX, pickedZ = bodyOk.X, bodyOk.Z
                    end
                  end
                end
              end
            end
            local wantMarks = Atlas.Config.autofarm.marks
              or (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.marks)
            if not pickedX and wantMarks and tr and type(tr.mark) == "table" then
              local bestMSq = math.huge
              for _, m in pairs(tr.mark) do
                local aliveMark = (type(m) ~= "table") or (not m.Model or m.Model.Parent ~= nil)
                local mp = aliveMark and ((type(m) == "table" and (m.Position or (m.Part and m.Part.Position) or (m.X and m))) or (m and m.X and m)) or nil
                if mp then
                  local mField = (type(m) == "table" and m.Field) or (Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(mp))
                  if type(m) == "table" and m.Field == nil then
                    m.Field = mField
                  end
                  if mField == curFld then
                    local dx, dz = mp.X - hrpP.X, mp.Z - hrpP.Z
                    local dSq = dx * dx + dz * dz
                    if dSq > 36 and dSq < bestMSq then
                      bestMSq = dSq
                      pickedX, pickedZ = mp.X, mp.Z
                    end
                  end
                end
              end
            end
          end

          if pickedX then
            tx = math.clamp(pickedX, minX, maxX)
            tz = math.clamp(pickedZ, minZ, maxZ)
          elseif needOverlap and type(overlapTracker.items) == "table" and #overlapTracker.items > 0 and attempt < 22 then
            local itm = overlapTracker.items[(attempt % #overlapTracker.items) + 1]
            local rad = math.sqrt(math.max(itm.r or 64, 9))
            local ang = (attempt * 2.399963) + math.random() * 0.5
            local frac = 0.45 + 0.45 * ((attempt % 3) / 2)
            tx = math.clamp(itm.x + math.cos(ang) * rad * frac, minX, maxX)
            tz = math.clamp(itm.z + math.sin(ang) * rad * frac, minZ, maxZ)
          elseif attempt < 32 then
            flowerPatternStep = (flowerPatternStep % #FLOWER_PATTERN) + 1
            local pt = FLOWER_PATTERN[flowerPatternStep]
            tx = math.clamp(cx + pt[1] * hx, minX, maxX)
            tz = math.clamp(cz + pt[2] * hz, minZ, maxZ)
          else
            tx = math.clamp(cx + math.random(-sizeX / 2, sizeX / 2), minX, maxX)
            tz = math.clamp(cz + math.random(-sizeZ / 2, sizeZ / 2), minZ, maxZ)
          end

          local stepNum = attempt + 1
          local hdx = tx - hrpP.X
          local hdz = tz - hrpP.Z
          local minSq = (stepNum < 12) and 36 or 25
          if (hdx * hdx + hdz * hdz) > minSq then
            if not needOverlap or stepNum >= 25 or overlapTracker:check(Vector3.new(tx, 0, tz)) then
              targetX, targetZ = tx, tz
              break
            end
          end
        end
      end

      if targetX then
        if ctx.avoid then
          setLiveAction("Dodging Hazards" .. fieldTag(), "combat")
        elseif needOverlap and type(overlapTracker.items) == "table" and #overlapTracker.items > 0 then
          setLiveAction("Farming Under Balloon/Mark" .. fieldTag(), "farm")
        else
          setLiveAction("Farming Flowers" .. fieldTag(), "farm")
        end
        local moveRes = Atlas.Movement.MoveInField(true, ctx, Vector3.new(targetX, 0, targetZ), 4)
        if Atlas.State and Atlas.State._lastMifAborted then
          flowerPatternStep = ((flowerPatternStep + 1) % #FLOWER_PATTERN) + 1
        end
        return moveRes
      end
      return shortIdleWait(ctx)
    end, true, nil, { "ignoreflower" })
  end

  -- === Full Unload Cleanup on ScreenGui.Destroying ===
  if Atlas.State and Atlas.State._earlyUnloadConn then
    pcall(function() Atlas.State._earlyUnloadConn:Disconnect() end)
    Atlas.State._earlyUnloadConn = nil
  end
  local myGui = Atlas.UI.ScreenGui
  local myAtlas = Atlas
  myGui.Destroying:Connect(function()
    if Atlas.State then
      Atlas.State._fullUnloadRan = true
      Atlas.State.IsRunning = nil
    end
    if Atlas.TaskManager and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled = true
      Atlas.TaskManager.context.cancelled2 = true
    end
    if Atlas.Movement then
      if Atlas.Movement.ShiftLockHelper then pcall(Atlas.Movement.ShiftLockHelper, false) end
      if Atlas.Movement.SafeMove then pcall(Atlas.Movement.SafeMove, 0, 0) end
    end
    local camToolsUnload = Atlas.Modules and Atlas.Modules.CameraTools
    if camToolsUnload then
      if type(camToolsUnload.EnablePlayerMovement) == "function" then
        pcall(Atlas.ClientStatCache, camToolsUnload.EnablePlayerMovement)
      end
      pcall(function() camToolsUnload.PlayerFrozen = false end)
    end
    if Atlas.State then
      Atlas.State.SyncCounter = nil
      if Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      if Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.flushFileLog then
      pcall(Atlas.UI.Console.flushFileLog)
    end
    if Atlas.Net then
      pcall(Atlas.Net.ToggleDashboard, false)
      pcall(Atlas.Net.ToggleMain, false)
    end
    if Atlas.Player and Atlas.Player.Humanoid then
      pcall(function() Atlas.Player.Humanoid.AutoRotate = true end)
    end
    if Atlas.ConnectionManager and Atlas.ConnectionManager.list then
      for _, conn in pairs(Atlas.ConnectionManager.list) do
        pcall(function() conn:Disconnect() end)
      end
      table.clear(Atlas.ConnectionManager.list)
    end
    if Atlas.ThreadManager and Atlas.ThreadManager.list then
      for _, thr in pairs(Atlas.ThreadManager.list) do
        pcall(task.cancel, thr)
      end
      table.clear(Atlas.ThreadManager.list)
    end
    if Atlas.State and Atlas.State.Session then
      local fnsToRestore = {}
      for fn in pairs(Atlas.State.Session) do
        table.insert(fnsToRestore, fn)
      end
      for _, fn in ipairs(fnsToRestore) do
        if Atlas.Runtime and Atlas.Runtime.restoreFunction then
          Atlas.Runtime.restoreFunction(Atlas, fn)
        elseif type(restorefunction) == "function" then
          pcall(restorefunction, fn)
        end
      end
      table.clear(Atlas.State.Session)
    end
    if Atlas.Services and Atlas.Services.RunService and type(Atlas.Services.RunService.Set3dRenderingEnabled) == "function" then
      pcall(function() Atlas.Services.RunService:Set3dRenderingEnabled(true) end)
    end
    pcall(function()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      if sg then
        sg.Enabled = true
      end
    end)
    if Atlas.Telemetry and type(Atlas.Telemetry.Shutdown) == "function" then
      pcall(Atlas.Telemetry.Shutdown)
    end
    if Atlas.UI and type(Atlas.UI._cleanupWaxPredictor) == "function" then
      pcall(Atlas.UI._cleanupWaxPredictor)
    end
    if Atlas.UI and Atlas.UI.Templates then
      for _, tpl in pairs(Atlas.UI.Templates) do
        pcall(function() tpl:Destroy() end)
      end
    end
    if Atlas.State and Atlas.State.FarmHighlight then
      pcall(function() Atlas.State.FarmHighlight:Destroy() end)
      Atlas.State.FarmHighlight = nil
    end
    Atlas.State.GuiRefs = nil
    Atlas.Movement.PathGrid = nil
    Atlas.Modules = nil
    Atlas.ClientStatCache = nil
    Atlas.Config = nil
    Atlas.State.Gates = nil
    Atlas.ConnectionManager = nil
    Atlas.ThreadManager = nil
    Atlas.State.Timers = nil
    Atlas.UI.MainFrame = nil
    Atlas.UI.Notify = nil
    Atlas.Data.NavPositions = nil
    Atlas.Data.NavNodes = nil
    Atlas.Data.NavJumpNodes = nil
    Atlas.Data.NavPortals = nil
    _R[115] = nil
    _R[116] = nil
    _R[117] = nil
    Atlas.Movement.SpecialActions = nil
    _R[114] = nil
    Atlas.Data.Shops = nil
    Atlas.Data.TokenBlacklist = nil
    Atlas.ConfigApply = nil
    Atlas.Movement.TalkToNPC = nil
    Atlas.State.Quests = nil
    Atlas.Features.ConvertPollen = nil
    Atlas.Features.DoToy = nil
    Atlas.Features.DonateWindShrine = nil
    Atlas.Features.CombatClock = nil
    Atlas.Features.KillMob = nil
    Atlas.Features.DoAntChallenge = nil
    Atlas.Data.ShopItems = nil
    Atlas.Features.LevelUpHive = nil
    Atlas.Features.PickBestField = nil
    Atlas.Data.RBCData = nil
    Atlas.Features.CheckRBCStart = nil
    Atlas.Features.UseBuffs = nil
    Atlas.Webhooks = nil
    Atlas.Net.ToggleMain = nil
    Atlas.Net.ToggleDashboard = nil
    Atlas.UI.Elements = nil
    Atlas.State.FieldTokens = nil
    Atlas.Data.FieldBounds = nil
    Atlas.Features.RefreshFieldData = nil
    Atlas.State.PlanterData = nil
    Atlas.TaskManager = nil
    Atlas.State.Trackers = nil
    Atlas.State.WorldObjects = nil
    Atlas.State.SyncCounter = nil
    Atlas.Net.MainSocket = nil
    Atlas.Net.DashboardSocket = nil
    if _G.atlas == myGui then
      _G.atlas = nil
    end
    if _G.__ATLAS == myAtlas then
      _G.__ATLAS = nil
    end
  end)

  -- === UI Bootstrap (shared _R[75..82], _R[10], Atlas.UI.MainFrame consumed by ui/*.lua) ===
  local baseSize = Vector2.new(450, 280)
  _R[75] = Vector2.new(450, 280)
  _R[76] = Vector2.new(450, 280)
  _R[10] = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
  _R[77] = nil
  _R[78] = nil
  _R[79] = nil
  _R[80] = {}
  local mainFrame = Instance.new("ImageLabel")
  mainFrame.Active = true
  mainFrame.Visible = false
  mainFrame.BackgroundColor3 = Color3.new(0.08235294371843338, 0.08627451211214066, 0.09019608050584793)
  mainFrame.BorderSizePixel = 0
  mainFrame.ClipsDescendants = true
  mainFrame.Position = UDim2.new(0, 5, 0, 100)
  mainFrame.Size = UDim2.fromOffset(baseSize.X, baseSize.Y)
  mainFrame.Parent = Atlas.UI.ScreenGui
  Atlas.UI.MainFrame = mainFrame
  _R[6] = mainFrame
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0, 5)
  corner.Parent = mainFrame
  Atlas.UI.Elements.fields = {}

  local screenW = (Atlas.UI.ScreenGui.AbsoluteSize and Atlas.UI.ScreenGui.AbsoluteSize.X) or 0
  local screenH = (Atlas.UI.ScreenGui.AbsoluteSize and Atlas.UI.ScreenGui.AbsoluteSize.Y) or 0
  if screenW <= 0 or screenH <= 0 then
    local okVp, vp = pcall(function()
      local cam = workspace and workspace.CurrentCamera
      return cam and cam.ViewportSize
    end)
    if okVp and vp and vp.X > 0 and vp.Y > 0 then
      screenW, screenH = vp.X, vp.Y
    end
  end
  local isDesktop = (screenW >= 850) and (screenH >= 500)
  _R[81] = Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
  _R[82] = _G.desktop or isDesktop
  if not _R[82] and screenW > 0 and screenH > 0 then
    local mw = math.min(baseSize.X, math.max(300, math.floor(screenW * 0.92)))
    local mh = math.min(baseSize.Y, math.max(200, math.floor(screenH * 0.72)))
    local mx = math.clamp(5, 4, math.max(4, math.floor(screenW - mw - 4)))
    local my = math.clamp(100, 36, math.max(36, math.floor(screenH - mh - 8)))
    mainFrame.Size = UDim2.fromOffset(mw, mh)
    mainFrame.Position = UDim2.fromOffset(mx, my)
  end
end
