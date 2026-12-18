-- ============================================================================
-- Atlas BSS :: features/combat.lua
-- Bosses (Coconut Crab, Tunnel Bear, King Beetle, Mondo Chick, Vicious Bee, Stump Snail), Mobs & Ant Challenge
-- ============================================================================

local M = {}

local bossFailStreak = {}
local bossMissingStreak = {}

local BOSS_NAME_PATTERNS = {
  cococrab = "Coconut Crab",
  tunnelbear = "Tunnel Bear",
  kingbeetle = "King Beetle",
  stumpsnail = "Stump Snail",
}

local BOSS_SPAWNER_BY_KEY = {
  crab = "CoconutCrab",
  tb = "TunnelBear",
  kb = "King Beetle Cave",
  snail = "StumpSnail",
}

local BOSS_SPAWNER_BY_BUCKET = {
  cococrab = "CoconutCrab",
  tunnelbear = "TunnelBear",
  kingbeetle = "King Beetle Cave",
  stumpsnail = "StumpSnail",
}

local function isPlayerDead(Atlas)
  return not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive())
end

local function bumpBossBackoff(bossKey)
  local n = (bossFailStreak[bossKey] or 0) + 1
  bossFailStreak[bossKey] = n
  if n == 1 then return 60 end
  if n == 2 then return 180 end
  return 600
end

local function resetBossBackoff(bossKey)
  bossFailStreak[bossKey] = 0
  bossMissingStreak[bossKey] = 0
end

local function bumpBossMissingBackoff(bossKey)
  local n = (bossMissingStreak[bossKey] or 0) + 1
  bossMissingStreak[bossKey] = n
  if n == 1 then return 180 end
  if n == 2 then return 600 end
  return 1800
end

local function getServerNow(Atlas)
  if Atlas and Atlas.Features and type(Atlas.Features.GetServerTimeNow) == "function" then
    local ok, t = pcall(Atlas.Features.GetServerTimeNow)
    if ok and type(t) == "number" and t == t and t > 1000000000 then
      return t
    end
  end
  if workspace and type(workspace.GetServerTimeNow) == "function" then
    local okT, srvT = pcall(workspace.GetServerTimeNow, workspace)
    if okT and type(srvT) == "number" and srvT == srvT and srvT > 1000000000 then
      return srvT
    end
  end
  return os.time()
end

local function clearBossMissingState(Atlas, bossKey, spawnerName)
  bossMissingStreak[bossKey] = 0
  if Atlas.State and Atlas.State.Trackers and spawnerName then
    if type(Atlas.State.Trackers.bossMissingUntil) == "table" then
      Atlas.State.Trackers.bossMissingUntil[spawnerName] = nil
    end
    if type(Atlas.State.Trackers.bossMissingFromServerCd) == "table" then
      Atlas.State.Trackers.bossMissingFromServerCd[spawnerName] = nil
    end
  end
end

local function refreshStatsForBoss(Atlas, minIntervalSec)
  if Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" then
    return Atlas.Features.RefreshClientStatCache(minIntervalSec or 0)
  end
  local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
  if csc and type(csc.Update) == "function" then
    local ok1, r1 = pcall(Atlas.ClientStatCache, csc.Update, csc)
    if ok1 and r1 ~= nil then
      return true
    end
    local ok2 = pcall(Atlas.ClientStatCache, csc.Update)
    return ok1 or ok2
  end
  return false
end

local function readStatsForBoss(Atlas)
  local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
  if not (csc and type(csc.Get) == "function") then
    return nil
  end
  local ok1, st1 = pcall(Atlas.ClientStatCache, csc.Get, csc)
  if ok1 and type(st1) == "table" then
    return st1
  end
  local ok2, st2 = pcall(Atlas.ClientStatCache, csc.Get)
  if ok2 and type(st2) == "table" then
    return st2
  end
  return nil
end

local function checkBossCooldownBeforeTravel(Atlas, spawnerName, stats)
  local getRem = Atlas.Features and Atlas.Features.GetBossCooldownRemaining
  if type(getRem) ~= "function" then
    return nil
  end
  local rem = getRem(spawnerName, stats)
  if type(rem) == "number" and rem > 0 then
    return rem
  end
  if refreshStatsForBoss(Atlas, 20) then
    local freshStats = readStatsForBoss(Atlas)
    rem = getRem(spawnerName, freshStats or stats)
    if type(rem) == "number" and rem > 0 then
      if Atlas.State and Atlas.State.Trackers then
        Atlas.State.Trackers.bossMissingUntil = Atlas.State.Trackers.bossMissingUntil or {}
        Atlas.State.Trackers.bossMissingFromServerCd = Atlas.State.Trackers.bossMissingFromServerCd or {}
        Atlas.State.Trackers.bossMissingUntil[spawnerName] = os.clock() + rem
        Atlas.State.Trackers.bossMissingFromServerCd[spawnerName] = true
      end
      return rem
    end
  end
  return nil
end

local bossDiagLastLog = {}

local function handleBossNotFound(Atlas, bossKey, spawnerName, displayName)
  -- Force-refresh ClientStatCache to catch stale MonsterTimes on server before deciding backoff
  refreshStatsForBoss(Atlas, 0)
  local rem = Atlas.Features and Atlas.Features.GetBossCooldownRemaining and Atlas.Features.GetBossCooldownRemaining(spawnerName) or nil
  local delay
  local fromServerCd = false
  local diagStr = nil
  if type(rem) == "number" and rem > 0 then
    delay = rem
    fromServerCd = true
    bossMissingStreak[bossKey] = 0
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
      Atlas.UI.Console.log("[Boss]", tostring(displayName) .. " is on cooldown (" .. tostring(math.ceil(rem / 60)) .. "m left); skipping")
    end
  else
    delay = bumpBossMissingBackoff(bossKey)
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
      Atlas.UI.Console.warn("[Boss]", tostring(displayName) .. " not found; backing off " .. tostring(math.floor(delay / 60)) .. "m")
      local nowClk = os.clock()
      if Atlas.Features and type(Atlas.Features.DebugBossCooldown) == "function" and (not bossDiagLastLog[spawnerName] or (nowClk - bossDiagLastLog[spawnerName]) >= 120) then
        bossDiagLastLog[spawnerName] = nowClk
        local okD, dStr = pcall(Atlas.Features.DebugBossCooldown, spawnerName)
        if okD and type(dStr) == "string" then
          diagStr = dStr
          Atlas.UI.Console.log("[BossDiag]", diagStr)
        end
      end
    end
  end
  if not diagStr and Atlas.Features and type(Atlas.Features.DebugBossCooldown) == "function" then
    local okD, dStr = pcall(Atlas.Features.DebugBossCooldown, spawnerName)
    if okD and type(dStr) == "string" then
      diagStr = dStr
    end
  end
  if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
    pcall(Atlas.Telemetry.Emit, "boss_missing", fromServerCd and "info" or "warn", {
      boss = tostring(displayName),
      spawner = tostring(spawnerName),
      fromServerCd = fromServerCd,
      delaySec = math.floor(delay),
      diag = diagStr,
    }, "boss_missing:" .. tostring(spawnerName))
  end
  local wakeAt = os.clock() + delay
  if Atlas.State and Atlas.State.Trackers then
    Atlas.State.Trackers.bossMissingUntil = Atlas.State.Trackers.bossMissingUntil or {}
    Atlas.State.Trackers.bossMissingFromServerCd = Atlas.State.Trackers.bossMissingFromServerCd or {}
    Atlas.State.Trackers.bossMissingUntil[spawnerName] = wakeAt
    Atlas.State.Trackers.bossMissingFromServerCd[spawnerName] = fromServerCd or nil
  end
  if fromServerCd then
    return os.clock() + math.min(delay, 300)
  end
  return wakeAt
end

local function computePostKillWake(Atlas, bossKey, spawnerName)
  resetBossBackoff(bossKey)
  clearBossMissingState(Atlas, bossKey, spawnerName)
  if Atlas.State and Atlas.State.Trackers and spawnerName then
    Atlas.State.Trackers.killtimes = Atlas.State.Trackers.killtimes or {}
    local srvNow = os.time()
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local okT, t = pcall(workspace.GetServerTimeNow, workspace)
      if okT and type(t) == "number" and t == t and t > 1000000000 then
        srvNow = t
      end
    end
    Atlas.State.Trackers.killtimes[spawnerName] = srvNow
  end
  refreshStatsForBoss(Atlas, 0)
  local rem = Atlas.Features and Atlas.Features.GetBossCooldownRemaining and Atlas.Features.GetBossCooldownRemaining(spawnerName) or nil
  local delay = (type(rem) == "number" and rem > 60) and rem or 300
  if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
    pcall(Atlas.Telemetry.Emit, "boss_kill", "info", {
      boss = tostring(bossKey),
      spawner = tostring(spawnerName),
      nextWakeSec = math.floor(delay),
    })
  end
  return os.clock() + delay
end

function M.registerBosses(Atlas)
  local crabWake = nil
  local tbWake = nil
  local kbWake = nil

  Atlas.Features.CombatClock = function(ctx, p2)
    local now = os.clock()
    local bucket = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers[p2]
    if type(bucket) ~= "table" then
      return
    end
    local lpName = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.Name
    local pattern = BOSS_NAME_PATTERNS[p2]
    local spName = BOSS_SPAWNER_BY_BUCKET[p2]
    while true do
      if ctx.cancelled or not (os.clock() - now < 6.5) or not Atlas.Services.RunService.Heartbeat:Wait() then
        return
      end
      for k in pairs(bucket) do
        if not k or not k.Parent then
          bucket[k] = nil
        else
          local targetVal = k:FindFirstChild("Target")
          local hrp = k:FindFirstChild("HumanoidRootPart")
          if hrp and targetVal and targetVal.Value and targetVal.Value.Name == lpName then
            if spName and Atlas.State and Atlas.State.Trackers then
              if type(Atlas.State.Trackers.bossMissingUntil) == "table" then
                Atlas.State.Trackers.bossMissingUntil[spName] = nil
              end
              if type(Atlas.State.Trackers.killtimes) == "table" then
                Atlas.State.Trackers.killtimes[spName] = nil
              end
            end
            return k, hrp
          end
        end
      end
      -- Fallback direct scan of workspace.Monsters in case boss existed pre-ChildAdded or level suffix changed
      if pattern then
        local mons = workspace and workspace:FindFirstChild("Monsters")
        if mons and type(mons.GetChildren) == "function" then
          local okCh, children = pcall(mons.GetChildren, mons)
          if okCh and type(children) == "table" then
            for _, m in ipairs(children) do
              if m and m.Parent and type(m.Name) == "string" and string.find(m.Name, pattern, 1, true) then
                local targetVal = m:FindFirstChild("Target")
                local hrp = m:FindFirstChild("HumanoidRootPart")
                if hrp and targetVal and targetVal.Value and targetVal.Value.Name == lpName then
                  bucket[m] = true
                  if spName and Atlas.State and Atlas.State.Trackers then
                    if type(Atlas.State.Trackers.bossMissingUntil) == "table" then
                      Atlas.State.Trackers.bossMissingUntil[spName] = nil
                    end
                    if type(Atlas.State.Trackers.killtimes) == "table" then
                      Atlas.State.Trackers.killtimes[spName] = nil
                    end
                  end
                  return m, hrp
                end
              end
            end
          end
        end
      end
    end
  end

  local function killCrab(ctx)
    local part = nil
    local crabModel = nil
    local function cleanupCrabPart()
      if part then
        pcall(function() part:Destroy() end)
        part = nil
      end
      if Atlas.State and Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
    end
    Atlas.UI.Console.status(nil, "Killing Coconut Crab")
    if Atlas.Features.CheckDemonMask(ctx, "Coconut Crab") then
      return true
    end
    Atlas.Movement.GetFieldAtPos("Coconut Field")
    if not (Atlas.State.CurrentFieldPos and Atlas.Player and Atlas.Player.HRP) then
      return true
    end
    local fieldAnchor = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, -10)
    if Atlas.Config.combat.crabmethod ~= "Tween" then
      if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        return true
      end
      if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
        local arrived = false
        if Atlas.Config.vars.movement == "Tween" then
          arrived = Atlas.Movement.TweenTo(ctx, fieldAnchor) == true
        else
          arrived = Atlas.Movement.FindPath(ctx, fieldAnchor, "Coconut Field") == true
        end
        if not arrived or not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
          if ctx and ctx.cancelled then
            return true
          end
          crabWake = os.clock() + 30
          return nil
        end
      end
      local crabHrp
      crabModel, crabHrp = Atlas.Features.CombatClock(ctx, "cococrab")
      local combatCfg = Atlas.Config.combat
      if not crabModel then
        if not ctx.cancelled then
          crabWake = handleBossNotFound(Atlas, "crab", "CoconutCrab", "Coconut Crab")
        end
        return true
      end
      clearBossMissingState(Atlas, "crab", "CoconutCrab")
      local centerPos = Vector3.new(-260, 68.47079467773438, 420)
      local atCenter = false
      local destVal = crabModel:FindFirstChild("Destination")
      if destVal and Atlas.ConnectionManager then
        Atlas.ConnectionManager:Add("crab", destVal:GetPropertyChangedSignal("Value"):Connect(function()
          atCenter = (destVal.Value == centerPos)
        end))
      end
      local fightOpts = {
        nowait = true,
        ignoremask = true,
        ignoremats = true,
        ignoreconvert = true,
        ignoresprinklers = true,
        ignoreavoidmobs = true,
        ignorestatus = true,
      }
      while crabModel.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled then
          if isPlayerDead(Atlas) then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          if Atlas.ConnectionManager then Atlas.ConnectionManager:Cancel("crab") end
          return true
        end
        if not (crabHrp and crabHrp.Parent) then
          break
        end
        local avoidMap = { [crabHrp] = 40 }
        for coco in pairs(Atlas.State.Trackers.crabcoconut) do
          avoidMap[coco] = 24
        end
        local cPos = crabHrp.Position
        for i = 1, 5 do
          avoidMap[cPos + Vector3.new(30 * i, 0, 0)] = 30
          avoidMap[cPos + Vector3.new(30 * -i, 0, 0)] = 30
        end
        if not atCenter then
          for i = 1, 4 do
            avoidMap[cPos + Vector3.new(0, 0, 40 * i)] = 40
            avoidMap[cPos + Vector3.new(0, 0, 40 * -i)] = 40
          end
        end
        local useStinger = combatCfg.stingers and combatCfg.stingers2 and combatCfg.stingers2["Coconut Crab"]
        local useStarSaw = combatCfg.starsaw and combatCfg.starsaw2 and combatCfg.starsaw2["Coconut Crab"]
        if useStinger or useStarSaw or combatCfg.craboil then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = useStinger, StarSaw = useStarSaw, Oil = combatCfg.craboil })
        end
        fightOpts.avoid = avoidMap
        Atlas.Features.SetTaskContext("crab", fightOpts)
      end
      if Atlas.ConnectionManager then Atlas.ConnectionManager:Cancel("crab") end
    else
      local cfPos = Atlas.State.CurrentFieldPos
      local cfSize = Atlas.State.CurrentFieldSize or Vector3.new(100, 0, 100)
      -- Proven safe standing HRP altitude (~109.5 = cfPos.Y + 38): 100% above Crab claws/body while keeping Crab aggroed & bees attacking non-stop
      local hoverPos = cfPos and Vector3.new(cfPos.X, cfPos.Y + 38, cfPos.Z) or Vector3.new(-258, 109.5, 466)
      if Atlas.State and Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      part = Instance.new("Part")
      part.Anchored = true
      part.CanCollide = true
      part.Transparency = 1
      local platW = math.max((cfSize.X or 100) + 24, 120)
      local platD = math.max((cfSize.Z or 100) + 24, 120)
      part.Size = Vector3.new(platW, 4, platD)
      -- Top surface at hoverPos.Y - 3 (~106.5) so standing character HRP rests squarely at hoverPos.Y (~109.5) directly over Coconut Field
      part.Position = Vector3.new(hoverPos.X, hoverPos.Y - 5, hoverPos.Z)
      part.Parent = workspace
      if Atlas.State then
        Atlas.State._crabPart = part
      end

      local function isNearHoverPos(hrpPos, maxHoriz, maxVert)
        if not hrpPos then
          return false
        end
        local dx = hrpPos.X - hoverPos.X
        local dz = hrpPos.Z - hoverPos.Z
        return (dx * dx + dz * dz) <= (maxHoriz * maxHoriz) and math.abs(hrpPos.Y - hoverPos.Y) <= maxVert
      end

      local function tweenAndSettleOnHover()
        if not Atlas.Movement.TweenTo(ctx, hoverPos) then
          return false
        end
        local settleStart = os.clock()
        while not ctx.cancelled and Atlas.Player and Atlas.Player.HRP and (os.clock() - settleStart) < 1.8 do
          local dt = os.clock() - settleStart
          local v = Atlas.Player.HRP.AssemblyLinearVelocity
          local vMag = v and v.Magnitude or 0
          if dt >= 0.25 and vMag < 0.5 and math.abs(Atlas.Player.HRP.Position.Y - hoverPos.Y) <= 10 then
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if Atlas.Movement and Atlas.Movement.SafeMove then
          Atlas.Movement.SafeMove(0, 0)
        end
        return Atlas.Player and Atlas.Player.HRP ~= nil and isNearHoverPos(Atlas.Player.HRP.Position, 18, 18)
      end

      local function dodgeFallingCoconutOnPlatform(hrpPos)
        local cocos = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.crabcoconut
        if type(cocos) ~= "table" or not hrpPos then
          return false
        end
        local nowClk = os.clock()
        local activeCocos = {}
        local threatened = false
        for cocoPos, info in pairs(cocos) do
          if type(info) ~= "table" or not info.End or info.End <= nowClk then
            cocos[cocoPos] = nil
          elseif cocoPos and cocoPos.X and cocoPos.Z then
            table.insert(activeCocos, cocoPos)
            local dx = hrpPos.X - cocoPos.X
            local dz = hrpPos.Z - cocoPos.Z
            if (dx * dx + dz * dz) <= 676 then -- 26 studs hazard radius
              threatened = true
            end
          end
        end
        if not threatened then
          return false
        end
        local maxOffX = math.max(20, platW * 0.5 - 16)
        local maxOffZ = math.max(20, platD * 0.5 - 16)
        local bestPos, bestMinDistSq = nil, -1
        for i = 0, 7 do
          local ang = i * (math.pi * 0.25)
          local candX = math.clamp(hoverPos.X + math.cos(ang) * 32, hoverPos.X - maxOffX, hoverPos.X + maxOffX)
          local candZ = math.clamp(hoverPos.Z + math.sin(ang) * 32, hoverPos.Z - maxOffZ, hoverPos.Z + maxOffZ)
          local minDSq = math.huge
          for _, cPos in ipairs(activeCocos) do
            local cx = candX - cPos.X
            local cz = candZ - cPos.Z
            local dSq = cx * cx + cz * cz
            if dSq < minDSq then
              minDSq = dSq
            end
          end
          if minDSq > bestMinDistSq then
            bestMinDistSq = minDSq
            bestPos = Vector3.new(candX, hoverPos.Y, candZ)
          end
        end
        if bestPos and Atlas.Movement and Atlas.Movement.MoveInField then
          Atlas.Movement.MoveInField(nil, ctx, bestPos, 3.0, nil, nil, nil, nil, nil, nil, { brake = true, earlyBrake = true })
          Atlas.Movement.SafeMove(0, 0)
          return true
        end
        return false
      end

      if Atlas.Player and Atlas.Player.HRP
        and ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500
        and not Atlas.Movement.TalkToNPC(ctx) then
        cleanupCrabPart()
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        crabWake = os.clock() + bumpBossBackoff("crab")
        cleanupCrabPart()
        return true
      end
      if not isNearHoverPos(Atlas.Player.HRP.Position, 12, 12) then
        if not tweenAndSettleOnHover() then
          if not ctx.cancelled or isPlayerDead(Atlas) then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          cleanupCrabPart()
          return true
        end
      end
      crabModel = Atlas.Features.CombatClock(ctx, "cococrab")
      local combatCfg = Atlas.Config.combat
      if not crabModel then
        if not ctx.cancelled then
          crabWake = handleBossNotFound(Atlas, "crab", "CoconutCrab", "Coconut Crab")
        end
        cleanupCrabPart()
        return true
      end
      clearBossMissingState(Atlas, "crab", "CoconutCrab")
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.setLiveAction then
        pcall(Atlas.UI.Console.setLiveAction, "Hovering over Coconut Crab", "combat")
      end
      -- Pure calm hover on the top platform: never wander off for field tokens/bubbles/clouds so bees stay 100% on Crab DPS;
      -- only sidestep incoming Falling Coconuts (Radius 20) on top of the platform so player takes ZERO damage.
      while crabModel.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled then
          if isPlayerDead(Atlas) then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          cleanupCrabPart()
          return true
        end
        local hrpNow = Atlas.Player and Atlas.Player.HRP
        if not hrpNow
          or (((not isNearHoverPos(hrpNow.Position, 45, 12)) or hrpNow.Position.Y < hoverPos.Y - 5) and not tweenAndSettleOnHover()) then
          if not ctx.cancelled or isPlayerDead(Atlas) then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          cleanupCrabPart()
          return true
        end
        local useStinger = combatCfg.stingers and combatCfg.stingers2 and combatCfg.stingers2["Coconut Crab"]
        local useStarSaw = combatCfg.starsaw and combatCfg.starsaw2 and combatCfg.starsaw2["Coconut Crab"]
        if useStinger or useStarSaw or combatCfg.craboil then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = useStinger, StarSaw = useStarSaw, Oil = combatCfg.craboil })
        end
        if not dodgeFallingCoconutOnPlatform(hrpNow.Position) then
          if Atlas.Movement and Atlas.Movement.SafeMove then
            Atlas.Movement.SafeMove(0, 0)
          end
        end
      end
      cleanupCrabPart()
      if not crabModel.Parent then
        -- Record post-kill cooldown immediately before returning to field / looting so cancellation cannot forget the kill
        crabWake = computePostKillWake(Atlas, "crab", "CoconutCrab")
      end
      local fieldLandPos = (Atlas.State.CurrentFieldPos and (Atlas.State.CurrentFieldPos + Vector3.new(0, 3, 0))) or hoverPos
      local backInField = false
      for _ = 1, 5 do
        if ctx.cancelled or isPlayerDead(Atlas) then
          if isPlayerDead(Atlas) and crabModel.Parent then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          return true
        end
        if Atlas.Player and Atlas.Player.HRP and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == "Coconut Field" then
          backInField = true
          break
        end
        if not Atlas.Movement.TweenTo(ctx, fieldLandPos) then
          if isPlayerDead(Atlas) and crabModel.Parent then
            crabWake = os.clock() + bumpBossBackoff("crab")
          end
          return true
        end
        local landT0 = os.clock()
        while not ctx.cancelled and Atlas.Player and Atlas.Player.HRP and (os.clock() - landT0) < 0.6 do
          if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == "Coconut Field" then
            backInField = true
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if backInField then
          break
        end
      end
      if not backInField then
        return true
      end
    end
    if ctx.cancelled then
      if isPlayerDead(Atlas) and crabModel and crabModel.Parent then
        crabWake = os.clock() + bumpBossBackoff("crab")
      end
      cleanupCrabPart()
      return true
    end
    resetBossBackoff("crab")
    cleanupCrabPart()
    if not crabWake then
      crabWake = computePostKillWake(Atlas, "crab", "CoconutCrab")
    end
    table.clear(ctx)
    local lootStart = os.clock()
    local prevTask1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local prevTask1Prio = prevTask1 and prevTask1.priority
    if prevTask1 then
      prevTask1.priority = 0
    end
    Atlas.UI.Console.status(nil, "Looting Coconut Crab")
    if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.setLiveAction then
      pcall(Atlas.UI.Console.setLiveAction, "Looting Coconut Crab drops", "farm")
    end
    local lootOpts = {
      loot = true,
      loot2 = true,
      ignoreprio = true,
      ignoreflower = true,
      ignoresprinklers = true,
      ignoreavoidmobs = true,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignorestatus = true,
    }
    local emptyLootSince = nil
    local function hasCrabFieldTokens()
      local fb = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field["Coconut Field"]
      if type(fb) ~= "table" then
        return false
      end
      for _, bName in ipairs({ "tokenlink", "priotokenloot", "priotoken", "treattoken", "token" }) do
        if type(fb[bName]) == "table" and next(fb[bName]) ~= nil then
          return true
        end
      end
      return false
    end
    while os.clock() - lootStart < 38 and Atlas.Services.RunService.Heartbeat:Wait() do
      if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health ~= 0 then
        if ctx.cancelled then
          break
        end
        Atlas.Features.SetTaskContext("crab", lootOpts)
        local elapsedLoot = os.clock() - lootStart
        if elapsedLoot >= 12 then
          if hasCrabFieldTokens() then
            emptyLootSince = nil
          else
            emptyLootSince = emptyLootSince or os.clock()
            if (os.clock() - emptyLootSince) >= 3.5 then
              break
            end
          end
        end
      else
        if not (Atlas.State and Atlas.State.IsRunning) or not (Atlas.TaskManager and Atlas.TaskManager.tasks and Atlas.TaskManager.tasks.crab) then
          break
        end
        ctx.cancelled = nil
      end
    end
    if prevTask1 and prevTask1Prio ~= nil then
      prevTask1.priority = prevTask1Prio
    end
    crabWake = computePostKillWake(Atlas, "crab", "CoconutCrab")
    return true
  end

  Atlas.State.Timers.crab = function()
    crabWake = nil
    clearBossMissingState(Atlas, "crab", "CoconutCrab")
    Atlas.TaskManager:Cancel("crab", Atlas.Config.combat.crab, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: crab ===
  local function task_Crab(ctx)
    if crabWake and os.clock() < crabWake then
      return
    elseif (tonumber(Atlas.Player.BeeCount) or 0) < 35 then
      crabWake = os.clock() + 300
      return
    end
    crabWake = nil
    local stats = readStatsForBoss(Atlas)
    local crabRem = checkBossCooldownBeforeTravel(Atlas, "CoconutCrab", stats)
    if type(crabRem) == "number" and crabRem > 0 then
      crabWake = os.clock() + math.min(crabRem, 300)
      return
    end
    local savedT1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local savedT1Prio = savedT1 and savedT1.priority
    local okBoss, resBoss = pcall(killCrab, ctx)
    if Atlas.ConnectionManager then
      Atlas.ConnectionManager:Cancel("crab")
    end
    if savedT1 and savedT1Prio ~= nil then
      savedT1.priority = savedT1Prio
    end
    if Atlas.State then
      if Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      if Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    if not okBoss then
      error(resBoss)
    end
    if not crabWake and isPlayerDead(Atlas) then
      crabWake = os.clock() + bumpBossBackoff("crab")
    end
    if resBoss then
      return true
    end
    if not crabWake then
      crabWake = os.clock() + 300
    end
  end
  Atlas.TaskManager:Add("crab", task_Crab, nil, "crab")

  local function killTunnelBear(ctx)
    local part = nil
    local function cleanupTbPart()
      if part then
        pcall(function() part:Destroy() end)
        part = nil
      end
      if Atlas.State and Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    Atlas.UI.Console.status(nil, "Killing Tunnel Bear")
    if Atlas.Features.CheckDemonMask(ctx, "Tunnel Bear") then
      return true
    end
    if Atlas.Config.vars.movement == "Walk" then
      cleanupTbPart()
      part = Instance.new("Part")
      part.Anchored = true
      part.CanCollide = true
      part.Transparency = 1
      part.Position = Vector3.new(284.25, 75, -61)
      part.Orientation = Vector3.new(135, 0, 0)
      part.Size = Vector3.new(10, 1, 30)
      part.Parent = workspace
      if Atlas.State then
        Atlas.State._tbPart = part
      end
    end
    local baseOrigin = Vector3.new(403, 7, -37)
    if not Atlas.Movement.WalkTo(ctx, baseOrigin, "Tunnel Bear") then
      cleanupTbPart()
      if ctx and ctx.cancelled then
        return true
      end
      tbWake = os.clock() + 30
      return nil
    end
    local tbModel, tbHrp = Atlas.Features.CombatClock(ctx, "tunnelbear")
    if not tbModel then
      if not ctx.cancelled then
        tbWake = handleBossNotFound(Atlas, "tb", "TunnelBear", "Tunnel Bear")
      end
      cleanupTbPart()
      return true
    end
    clearBossMissingState(Atlas, "tb", "TunnelBear")
    local combatCfg = Atlas.Config.combat
    local stepIdx = nil
    local lastTbPos = nil
    local tbSnags = 0
    local function tbMoveStep(targetPos)
      if not Atlas.Movement.MoveInField(nil, ctx, targetPos, 8) then
        tbSnags = 0
        return false
      end
      if ctx.cancelled or isPlayerDead(Atlas) or not tbModel.Parent then
        if isPlayerDead(Atlas) then
          tbWake = os.clock() + bumpBossBackoff("tb")
        end
        return true
      end
      tbSnags = tbSnags + 1
      if tbSnags >= 3 then
        tbWake = os.clock() + bumpBossBackoff("tb")
        return true
      end
      return false
    end
    while tbModel.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
      if ctx.cancelled then
        cleanupTbPart()
        return true
      end
      local useStinger = combatCfg.stingers and combatCfg.stingers2 and combatCfg.stingers2["Tunnel Bear"]
      if useStinger then
        Atlas.Features.UseBuffs({ Skip = true, Stingers = useStinger })
      end
      if not stepIdx or stepIdx == 8 then
        if tbMoveStep(baseOrigin) then
          cleanupTbPart()
          return true
        end
        stepIdx = 0
      elseif stepIdx == 1 then
        if tbMoveStep(baseOrigin + Vector3.new(50, 0, 0)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 2 then
        if tbMoveStep(baseOrigin + Vector3.new(100, 0, 0)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 3 then
        if tbMoveStep(baseOrigin + Vector3.new(150, 0, 0)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 4 then
        if tbMoveStep(baseOrigin + Vector3.new(150, 0, -22)) then
          cleanupTbPart()
          return true
        end
        if tbMoveStep(baseOrigin + Vector3.new(100, 0, -22)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 5 then
        if tbMoveStep(baseOrigin + Vector3.new(50, 0, -22)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 6 then
        if tbMoveStep(baseOrigin + Vector3.new(0, 0, -22)) then
          cleanupTbPart()
          return true
        end
      elseif stepIdx == 7 then
        if tbMoveStep(baseOrigin) then
          cleanupTbPart()
          return true
        end
        if tbMoveStep(baseOrigin + Vector3.new(50, 0, 0)) then
          cleanupTbPart()
          return true
        end
        stepIdx = 1
      end
      while tbModel.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled then
          if isPlayerDead(Atlas) then
            tbWake = os.clock() + bumpBossBackoff("tb")
          end
          cleanupTbPart()
          return true
        end
        if not (tbHrp and tbHrp.Parent and Atlas.Player and Atlas.Player.HRP) then
          break
        end
        lastTbPos = tbHrp.Position
        local dx = tbHrp.Position.X - Atlas.Player.HRP.Position.X
        local dz = tbHrp.Position.Z - Atlas.Player.HRP.Position.Z
        if dx * dx + dz * dz < 625 then
          break
        end
      end
      stepIdx = stepIdx + 1
    end
    cleanupTbPart()
    if ctx.cancelled then
      if isPlayerDead(Atlas) then
        tbWake = os.clock() + bumpBossBackoff("tb")
      end
      return true
    end
    resetBossBackoff("tb")
    tbWake = computePostKillWake(Atlas, "tb", "TunnelBear")
    table.clear(ctx)
    local lootStart = os.clock()
    local prevTask1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local prevTask1Prio = prevTask1 and prevTask1.priority
    if prevTask1 then
      prevTask1.priority = 0
    end
    local tbOrigin = lastTbPos or (Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position) or Vector3.new(478, 6, -42)
    local lootOpts = {
      origin = tbOrigin,
      range = 60,
      loot = true,
      loot2 = true,
      ignoreprio = true,
      ignoreflower = true,
      ignorefield = true,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignorestatus = true,
    }
    while os.clock() - lootStart < 10 and Atlas.Services.RunService.Heartbeat:Wait() do
      if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health > 0 then
        if ctx.cancelled then
          break
        end
        Atlas.Features.SetTaskContext("tunnelbear", lootOpts)
      else
        break
      end
    end
    if prevTask1 and prevTask1Prio ~= nil then
      prevTask1.priority = prevTask1Prio
    end
    tbWake = computePostKillWake(Atlas, "tb", "TunnelBear")
    return true
  end

  Atlas.State.Timers.tunnelbear = function()
    tbWake = nil
    clearBossMissingState(Atlas, "tb", "TunnelBear")
    Atlas.TaskManager:Cancel("tunnelbear", Atlas.Config.combat.tunnelbear, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: tunnelbear ===
  local function task_TunnelBear(ctx)
    if tbWake and os.clock() < tbWake then
      return
    elseif (tonumber(Atlas.Player.BeeCount) or 0) < 15 then
      tbWake = os.clock() + 300
      return
    end
    tbWake = nil
    local stats = readStatsForBoss(Atlas)
    local tbRem = checkBossCooldownBeforeTravel(Atlas, "TunnelBear", stats)
    if type(tbRem) == "number" and tbRem > 0 then
      tbWake = os.clock() + math.min(tbRem, 300)
      return
    end
    if Atlas.Config.combat.babylove then
      local blTs = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love")
      if not (blTs and not (20 < os.time() - blTs)) then
        if Atlas.Config.combat.babylovefarm then
          if "Pineapple Patch" ~= Atlas.State.CurrentField then
            Atlas.Movement.GetFieldAtPos("Pineapple Patch")
          end
          Atlas.UI.Console.status(true, "Farming Baby Love in", "Pineapple Patch", "for Tunnel Bear")
          ctx.combofield = true
          return "farm"
        else
          tbWake = os.clock() + 1
          return
        end
      end
    end
    local savedT1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local savedT1Prio = savedT1 and savedT1.priority
    local okBoss, resBoss = pcall(killTunnelBear, ctx)
    if savedT1 and savedT1Prio ~= nil then
      savedT1.priority = savedT1Prio
    end
    if Atlas.State then
      if Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      if Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    if not okBoss then
      error(resBoss)
    end
    if not tbWake and isPlayerDead(Atlas) then
      tbWake = os.clock() + bumpBossBackoff("tb")
    end
    if resBoss then
      return true
    end
    if not tbWake then
      tbWake = os.clock() + 300
    end
  end
  Atlas.TaskManager:Add("tunnelbear", task_TunnelBear, nil, "tunnelbear")

  local function killKingBeetle(ctx)
    Atlas.UI.Console.status(nil, "Killing King Beetle")
    if Atlas.Features.CheckDemonMask(ctx, "King Beetle") then
      return true
    elseif not Atlas.Movement.WalkTo(ctx, Vector3.new(182, 4, 150), "King Beetle") then
      if ctx and ctx.cancelled then
        return true
      end
      kbWake = os.clock() + 30
      return nil
    end
    local kbModel = Atlas.Features.CombatClock(ctx, "kingbeetle")
    local combatCfg = Atlas.Config.combat
    if not kbModel then
      if not ctx.cancelled then
        kbWake = handleBossNotFound(Atlas, "kb", "King Beetle Cave", "King Beetle")
      end
      return true
    end
    clearBossMissingState(Atlas, "kb", "King Beetle Cave")
    local dir = nil
    local kbSnags = 0
    local function kbMoveStep(targetPos)
      if not Atlas.Movement.MoveInField(nil, ctx, targetPos, 8) then
        kbSnags = 0
        return false
      end
      if ctx.cancelled or isPlayerDead(Atlas) or not kbModel.Parent then
        if isPlayerDead(Atlas) then
          kbWake = os.clock() + bumpBossBackoff("kb")
        end
        return true
      end
      kbSnags = kbSnags + 1
      if kbSnags >= 3 then
        kbWake = os.clock() + bumpBossBackoff("kb")
        return true
      end
      return false
    end
    while not (ctx.cancelled or not (kbModel.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
      local useStinger = combatCfg.stingers and combatCfg.stingers2 and combatCfg.stingers2["King Beetle"]
      if useStinger then
        Atlas.Features.UseBuffs({ Skip = true, Stingers = useStinger })
      end
      if dir == "down" then
        if kbMoveStep(Vector3.new(132, 4, 160)) then return true end
        dir = "right"
        if kbMoveStep(Vector3.new(122, 4, 180)) then return true end
      elseif dir == "right" then
        if kbMoveStep(Vector3.new(132, 4, 220)) then return true end
        dir = "up"
        if kbMoveStep(Vector3.new(182, 4, 240)) then return true end
      elseif dir == "up" then
        if kbMoveStep(Vector3.new(232, 4, 220)) then return true end
        dir = "left"
        if kbMoveStep(Vector3.new(242, 4, 180)) then return true end
      elseif dir == "left" then
        if kbMoveStep(Vector3.new(232, 4, 160)) then return true end
        dir = "down"
        if kbMoveStep(Vector3.new(182, 4, 150)) then return true end
      else
        dir = "down"
        if kbMoveStep(Vector3.new(182, 4, 150)) then return true end
      end
      task.wait(1)
    end
    if ctx.cancelled then
      if isPlayerDead(Atlas) then
        kbWake = os.clock() + bumpBossBackoff("kb")
      end
      return true
    end
    resetBossBackoff("kb")
    kbWake = computePostKillWake(Atlas, "kb", "King Beetle Cave")
    table.clear(ctx)
    local lootStart = os.clock()
    local prevTask1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local prevTask1Prio = prevTask1 and prevTask1.priority
    if prevTask1 then
      prevTask1.priority = 0
    end
    local lootOpts = {
      origin = Vector3.new(178, 5, 188),
      range = 50,
      loot = true,
      loot2 = true,
      ignoreprio = true,
      ignoreflower = true,
      ignorefield = true,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignorestatus = true,
    }
    while os.clock() - lootStart < 5 and Atlas.Services.RunService.Heartbeat:Wait() do
      if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health > 0 then
        if ctx.cancelled then
          break
        end
        Atlas.Features.SetTaskContext("kingbeetle", lootOpts)
      else
        break
      end
    end
    if prevTask1 and prevTask1Prio ~= nil then
      prevTask1.priority = prevTask1Prio
    end
    kbWake = computePostKillWake(Atlas, "kb", "King Beetle Cave")
    return true
  end

  Atlas.State.Timers.kingbeetle = function()
    kbWake = nil
    clearBossMissingState(Atlas, "kb", "King Beetle Cave")
    Atlas.TaskManager:Cancel("kingbeetle", Atlas.Config.combat.kingbeetle, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: kingbeetle ===
  local function task_KingBeetle(ctx)
    if kbWake and os.clock() < kbWake then
      return
    end
    kbWake = nil
    local stats = readStatsForBoss(Atlas)
    local kbRem = checkBossCooldownBeforeTravel(Atlas, "King Beetle Cave", stats)
    if type(kbRem) == "number" and kbRem > 0 then
      kbWake = os.clock() + math.min(kbRem, 300)
      return
    end
    if Atlas.Config.combat.babylove then
      local blTs = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love")
      if not (blTs and not (os.time() - blTs > 20)) then
        if Atlas.Config.combat.babylovefarm then
          if "Blue Flower Field" ~= Atlas.State.CurrentField then
            Atlas.Movement.GetFieldAtPos("Blue Flower Field")
          end
          Atlas.UI.Console.status(true, "Farming Baby Love in", "Blue Flower Field", "for King Beetle")
          ctx.combofield = true
          return "farm"
        else
          kbWake = os.clock() + 1
          return
        end
      end
    end
    local savedT1 = Atlas.TaskManager and Atlas.TaskManager.task1
    local savedT1Prio = savedT1 and savedT1.priority
    local okBoss, resBoss = pcall(killKingBeetle, ctx)
    if savedT1 and savedT1Prio ~= nil then
      savedT1.priority = savedT1Prio
    end
    if Atlas.State then
      if Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      if Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    if not okBoss then
      error(resBoss)
    end
    if not kbWake and isPlayerDead(Atlas) then
      kbWake = os.clock() + bumpBossBackoff("kb")
    end
    if resBoss then
      return true
    end
    if not kbWake then
      kbWake = os.clock() + 300
    end
  end
  Atlas.TaskManager:Add("kingbeetle", task_KingBeetle, nil, "kingbeetle")
end

function M.registerMondoAndVicious(Atlas)
  local function getMondoWake()
    return Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondonextwake or nil
  end
  local function setMondoWake(v)
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.mondonextwake = v
    end
  end

  local function killMondo(ctx, mondoModel)
    if not (mondoModel and mondoModel:FindFirstChild("HumanoidRootPart")) then
      setMondoWake(os.clock() + 5)
      return
    end
    local emote = mondoModel:FindFirstChild("Emote")
    if not emote then
      setMondoWake(os.clock() + 5)
      return
    end
    local combatCfg = Atlas.Config.combat
    if combatCfg.mondotime < 15 then
      local mHead = mondoModel:FindFirstChild("Head")
      local guiAttachment = mHead and mHead:FindFirstChild("GuiAttachment")
      local monsterGui = guiAttachment and guiAttachment:FindFirstChild("MonsterGui")
      if not monsterGui then
        setMondoWake(os.clock() + 5)
        return
      end
      local timeScale = nil
      for _, row in ipairs(monsterGui:GetChildren()) do
        if row.Name == "BarRow" then
          local bar = row:FindFirstChild("Bar")
          local numLbl = bar and bar:FindFirstChild("NumberLabel")
          if numLbl and type(numLbl.Text) == "string" and string.find(numLbl.Text, "Time", 1, true) then
            local fb = bar:FindFirstChild("FillBar")
            timeScale = fb and fb.Size.X.Scale or nil
            break
          end
        end
      end
      if not timeScale then
        setMondoWake(os.clock() + 5)
        return
      end
      if combatCfg.mondotime < timeScale * 15 then
        setMondoWake(os.clock() + (timeScale * 15 - combatCfg.mondotime) * 60)
        return
      end
    end
    Atlas.Movement.GetFieldAtPos("Mountain Top Field", true)
    Atlas.UI.Console.status(nil, "Killing Mondo Chick")
    if Atlas.Features.CheckDemonMask(ctx, "Mondo Chick") then
      return true
    end
    local fightOpts = {
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignoresprinklers = true,
      ignoreavoidmobs = true,
      ignorestatus = true,
    }
    while mondoModel.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
      if ctx.cancelled then
        if isPlayerDead(Atlas) then
          setMondoWake(os.clock() + bumpBossBackoff("mondo"))
        end
        return true
      end
      fightOpts.nowait = (emote.Value == "Hide")
      Atlas.Features.SetTaskContext("mondo", fightOpts)
    end
    if ctx.cancelled then
      if isPlayerDead(Atlas) then
        setMondoWake(os.clock() + bumpBossBackoff("mondo"))
      end
      return true
    end
    resetBossBackoff("mondo")
    if combatCfg.lootmondo then
      local lootStart = os.clock()
      local lootOpts = {
        loot = true,
        loot2 = true,
        ignoreflower = true,
        ignoremask = true,
        ignoremats = true,
        ignoreconvert = true,
        ignorestatus = true,
      }
      while not (ctx.cancelled or not (os.clock() - lootStart < 60) or not Atlas.Services.RunService.Heartbeat:Wait()) do
        Atlas.Features.SetTaskContext("mondo", lootOpts)
      end
    end
    return true
  end

  Atlas.State.Timers.mondo = function()
    setMondoWake(nil)
    Atlas.TaskManager:Cancel("mondo", Atlas.Config.combat.mondo, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: mondo ===
  local function task_Mondo(ctx)
    local mw = getMondoWake()
    if mw and os.clock() < mw then
      return
    elseif (tonumber(Atlas.Player.BeeCount) or 0) < 25 then
      setMondoWake(os.clock() + 300)
      return
    end
    setMondoWake(nil)
    local mondoBlessStart = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Mondo Chick Blessing")
    if type(mondoBlessStart) == "number" and (os.time() - mondoBlessStart) < 900 then
      setMondoWake(os.clock() + 300)
      return
    end
    local mondoModel = Atlas.State.Trackers.mondo
    if mondoModel and not mondoModel.Parent then
      Atlas.State.Trackers.mondo = nil
      mondoModel = nil
    end
    if not mondoModel then
      local prepTime = (Atlas.Config.combat.mondoprep and Atlas.Config.combat.mondopreptime) or 0
      local clk = workspace:FindFirstChild("Clock")
      local clkSg = clk and clk:FindFirstChild("SurfaceGui")
      local clkLbl = clkSg and clkSg:FindFirstChild("TextLabel")
      local clkTxt = clkLbl and clkLbl.Text or nil
      if type(clkTxt) ~= "string" then
        setMondoWake(os.clock() + 0.5)
        return
      end
      local mins, secs = string.match(clkTxt, "(%d+):(%d+)")
      local remSec = nil
      if mins and secs then
        remSec = tonumber(mins) * 60 + tonumber(secs)
      else
        local single = string.match(clkTxt, "%d+")
        remSec = single and tonumber(single) or nil
      end
      if not remSec or remSec == 0 then
        setMondoWake(os.clock() + 0.5)
        return
      end
      if prepTime < remSec then
        setMondoWake(os.clock() + remSec - prepTime)
        return
      end
      if Atlas.Config.combat.mondoprep then
        Atlas.Movement.GetFieldAtPos("Mountain Top Field", true)
        Atlas.UI.Console.status(nil, "Preparing to kill Mondo Chick")
        if Atlas.Features.CheckDemonMask(ctx, "Mondo Chick") then
          return true
        end
        local waitStart = os.clock()
        while not Atlas.State.Trackers.mondo and os.clock() - waitStart < 60 and Atlas.Services.RunService.Heartbeat:Wait() do
          if ctx.cancelled then
            return true
          end
          Atlas.Features.SetTaskContext("mondo")
        end
        mondoModel = Atlas.State.Trackers.mondo
        if not mondoModel then
          setMondoWake(os.clock() + 5)
          return
        end
      end
    end
    if mondoModel and killMondo(ctx, mondoModel) then
      return true
    end
  end
  Atlas.TaskManager:Add("mondo", task_Mondo, nil, "mondo")

  local function engageVicious(ctx, targetPair)
    local model = targetPair[1]
    local info = targetPair[2]
    local lvl = tonumber(info.lvl) or 1
    local suffix = info.gifted and " Gifted" or ""
    Atlas.UI.Console.status(nil, "Killing Lvl", lvl .. suffix, "Vicious Bee in", info.field)
    Atlas.Movement.GetFieldAtPos(info.field)
    local fieldPart = workspace and workspace:FindFirstChild("FlowerZones") and workspace.FlowerZones:FindFirstChild(info.field)
    local fieldCenter = fieldPart and fieldPart.Position or nil
    local fightOpts = {
      avoid = Atlas.State.Trackers.avoid,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignoresprinklers = true,
      ignoreavoidmobs = true,
      ignorestatus = true,
    }
    local lastKnownPos = (info.root and info.root.Position) or fieldCenter
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.avoidvicious = true
    end
    while not (ctx.cancelled or not (model and model.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
      local rootPos = (info.root and info.root.Parent and info.root.Position) or lastKnownPos
      if rootPos then
        lastKnownPos = rootPos
      end
      local spikes = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.viciousSpikes
      local useThorn = false
      if type(spikes) == "table" then
        local refPos = fieldCenter or rootPos
        for th, sInfo in pairs(spikes) do
          local tPart = sInfo and sInfo.part
          if not th or not th.Parent or not tPart or not tPart.Parent then
            spikes[th] = nil
          elseif (tonumber(tPart.Transparency) or 1) < 0.85 then
            local tPos = tPart.Position
            if not refPos or (tPos - refPos).Magnitude <= 95 then
              useThorn = true
              fightOpts.loot = true
              fightOpts.origin = tPos + Vector3.new(0, 0, 5)
              fightOpts.range = 18
              break
            end
          end
        end
      end
      fightOpts.avoid = Atlas.State.Trackers.avoid
      if not useThorn then
        fightOpts.loot = nil
        fightOpts.origin = rootPos
        fightOpts.range = 30
      end
      if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, fightOpts.avoid) then
        continue
      end
      Atlas.Features.SetTaskContext("vicious", fightOpts)
    end
    if not ctx.cancelled and (not model or not model.Parent) then
      local lootOrigin = lastKnownPos or (Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position)
      local lootStart = os.clock()
      local lootCtx = {
        loot = true,
        loot2 = true,
        ignoreflower = true,
        ignoremask = true,
        ignoremats = true,
        ignoreconvert = true,
        ignoresprinklers = true,
        ignoreavoidmobs = true,
        ignorestatus = true,
        avoid = Atlas.State.Trackers.avoid,
        origin = lootOrigin,
        range = 38,
      }
      while not ctx.cancelled and (os.clock() - lootStart < 5) and Atlas.Services.RunService.Heartbeat:Wait() do
        if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, lootCtx.avoid) then
          continue
        end
        Atlas.Features.SetTaskContext("vicious", lootCtx)
      end
    end
    return true
  end

  -- === Task: vicious ===
  local function task_Vicious(ctx)
    local vu = Atlas.Features and Atlas.Features.ViciousUtils
    local trk = Atlas.State and Atlas.State.Trackers
    local cfg = Atlas.Config and Atlas.Config.combat
    local forceVicious = ctx and ctx.forceVicious or nil
    if not trk then
      if not forceVicious then
        Atlas.TaskManager.tasks.vicious = nil
      end
      return
    end

    -- Resume already-engaged live Vicious Bee if still alive (ui/tabs/combat.lua clears viciousold when toggled OFF)
    local cached = trk.viciousold
    if cached then
      if cached[1] and cached[1].Parent and cached[2] then
        if (forceVicious or (cfg and cfg.vicious)) and (not vu or vu.MatchesLiveTarget(cached[1], cached[2], forceVicious)) then
          return engageVicious(ctx, cached)
        end
      end
      trk.viciousold = nil
    end

    if not forceVicious and not (cfg and cfg.vicious) then
      Atlas.TaskManager.tasks.vicious = nil
      return
    end

    local function pickBestLive()
      local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
      local bestPair, bestDist = nil, math.huge
      for _, tbl in ipairs({ trk.viciousgifted, trk.vicious }) do
        if type(tbl) == "table" then
          for model, info in pairs(tbl) do
            if ctx.cancelled then
              return "cancelled"
            end
            if not model or not model.Parent then
              tbl[model] = nil
            else
              local okMatch = vu and vu.MatchesLiveTarget(model, info, forceVicious)
              if not vu then
                if forceVicious == "gifted" then
                  okMatch = (info.gifted == true)
                elseif forceVicious then
                  okMatch = true
                else
                  local minL = tonumber(cfg.viciousmin) or 1
                  local maxL = tonumber(cfg.viciousmax) or 12
                  local lvl = tonumber(info.lvl) or 1
                  okMatch = (lvl >= minL and lvl <= maxL) and (not cfg.viciousgifted or info.gifted)
                end
              end
              if okMatch then
                local pos = info.root and info.root.Position
                local d2 = 0
                if pos and hrpPos then
                  local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
                  d2 = dx * dx + dz * dz
                end
                -- Prioritize Gifted Vicious over normal Vicious, then closest distance
                if not bestPair or (info.gifted and not bestPair[2].gifted) or (info.gifted == bestPair[2].gifted and d2 < bestDist) then
                  bestPair = { model, info }
                  bestDist = d2
                end
              end
            end
          end
        end
      end
      return bestPair
    end

    local function pickBestThorn()
      local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
      local bestThorn, bestInfo, bestDist = nil, nil, math.huge
      if type(trk.viciousSpikes) == "table" then
        for th, info in pairs(trk.viciousSpikes) do
          if ctx.cancelled then
            return "cancelled"
          end
          if not th or not th.Parent then
            trk.viciousSpikes[th] = nil
          elseif vu and vu.MatchesThornTarget(th, info, forceVicious) then
            local pos = info.pos or (info.part and info.part.Position)
            local d2 = 0
            if pos and hrpPos then
              local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
              d2 = dx * dx + dz * dz
            end
            if d2 < bestDist then
              bestThorn = th
              bestInfo = info
              bestDist = d2
            end
          end
        end
      end
      return bestThorn, bestInfo
    end

    -- Phase 1: Engage any live Vicious Bee / Gifted Vicious Bee matching filters
    local liveTarget = pickBestLive()
    if liveTarget == "cancelled" then
      return true
    elseif liveTarget then
      trk.viciousold = liveTarget
      return engageVicious(ctx, liveTarget)
    end

    -- Phase 2: Wake a globally detected WaitingThorn in workspace.Particles.WTs
    local thornModel, thornInfo = pickBestThorn()
    if thornModel == "cancelled" then
      return true
    elseif thornModel and thornInfo then
      local thornPos = (thornInfo.part and thornInfo.part.Parent and thornInfo.part.Position) or thornInfo.pos
      if thornPos then
        Atlas.UI.Console.status(nil, "Waking Vicious Bee spike in", tostring(thornInfo.field))
        Atlas.Movement.GetFieldAtPos(thornInfo.field)
        local targetPos = thornPos + Vector3.new(0, 2, 0)
        local walked = Atlas.Movement.WalkTo(ctx, targetPos, thornInfo.field)
        if ctx.cancelled then
          return true
        end
        if not walked then
          trk.viciousBackoff = trk.viciousBackoff or {}
          trk.viciousBackoff[thornModel] = os.clock() + 45
          return true
        end
        -- Nudge directly onto the spike + jump to guarantee Rogue Vicious Bee trigger
        if Atlas.Movement and Atlas.Movement.JumpHelper then
          pcall(Atlas.Movement.JumpHelper)
        end
        local wakeDeadline = os.clock() + 4.5
        while not ctx.cancelled and os.clock() < wakeDeadline do
          local spawned = pickBestLive()
          if spawned == "cancelled" then
            return true
          elseif spawned then
            trk.viciousold = spawned
            return engageVicious(ctx, spawned)
          end
          -- If a non-matching Vicious spawned right next to us (wrong level / non-gifted), stop waiting!
          local foundNonMatch = false
          for _, tbl in ipairs({ trk.viciousgifted, trk.vicious }) do
            for m, info in pairs(tbl or {}) do
              if m and m.Parent and info.field == thornInfo.field then
                foundNonMatch = true
                break
              end
            end
            if foundNonMatch then break end
          end
          if foundNonMatch then
            trk.viciousBackoff = trk.viciousBackoff or {}
            trk.viciousBackoff[thornModel] = os.clock() + 60
            break
          end
          if not thornModel.Parent then
            break
          end
          if thornInfo.part and thornInfo.part.Parent and Atlas.Player and Atlas.Player.HRP then
            local d = thornInfo.part.Position - Atlas.Player.HRP.Position
            if d.X * d.X + d.Z * d.Z > 4 and Atlas.Movement and Atlas.Movement.SafeMove then
              pcall(Atlas.Movement.SafeMove, d.X, d.Z)
            end
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if Atlas.Movement and Atlas.Movement.SafeMove then
          pcall(Atlas.Movement.SafeMove, 0, 0)
        end
        -- If still un-triggered after 4.5s, apply backoff so we never loop on a stale spike
        local afterSpawn = pickBestLive()
        if afterSpawn == "cancelled" then
          return true
        elseif afterSpawn then
          trk.viciousold = afterSpawn
          return engageVicious(ctx, afterSpawn)
        end
        trk.viciousBackoff = trk.viciousBackoff or {}
        trk.viciousBackoff[thornModel] = os.clock() + 45
        if vu and not vu.HasActionableTarget() then
          Atlas.TaskManager.tasks.vicious = nil
        end
        return true
      end
    end

    if not forceVicious then
      Atlas.TaskManager.tasks.vicious = nil
    end
  end
  Atlas.TaskManager:Add("vicious", task_Vicious, nil, "vicious")

  -- === Task: windy (Wild Windy Bee hunter for combat.windy & Spirit Bear / QuestDirector needWindy) ===
  local function findActionableWindy(allowQuestBypass)
    local trk = Atlas.State and Atlas.State.Trackers
    local cfg = Atlas.Config and Atlas.Config.combat
    if not trk then
      return nil, nil, nil, nil
    end
    local aqCfg = Atlas.Config and Atlas.Config.autoquest
    local qdNeeds = Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.needs
    local needWindyQuest = (aqCfg and aqCfg.enabled and qdNeeds and qdNeeds.needWindy == true) or (allowQuestBypass == true)
    local wantWindy = (cfg and cfg.windy == true) or needWindyQuest
    if not wantWindy then
      return nil, nil, nil, nil
    end
    local dayKey = math.floor((getServerNow(Atlas) or os.time()) / 86400)
    if trk.windyDailyDay ~= dayKey then
      trk.windyDailyDay = dayKey
      trk.windyDailyKills = 0
    end
    local maxKills = tonumber(cfg and cfg.windymaxkills) or 5
    if not needWindyQuest and maxKills > 0 and (trk.windyDailyKills or 0) >= maxKills then
      return nil, nil, nil, nil
    end
    local minL = tonumber(cfg and cfg.windymin) or 1
    local maxL = tonumber(cfg and cfg.windymax) or 25
    if minL > maxL then minL, maxL = maxL, minL end
    local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}
    local isMonsterReady = Atlas.Features and Atlas.Features.IsMonsterReady
    local function isFieldSafe(fName)
      if not fName or not fieldTokens[fName] then return false end
      if fName == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail") then return false end
      if fName == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab") then return false end
      local mObj = trk.mondo
      if fName == "Mountain Top Field" and mObj ~= nil and (mObj == true or mObj.Parent ~= nil) then return false end
      return true
    end
    trk.windymob = trk.windymob or {}
    for _, folderName in ipairs({ "Monsters", "NPCBees" }) do
      local folder = workspace and workspace:FindFirstChild(folderName)
      if folder then
        local okCh, ch = pcall(folder.GetChildren, folder)
        if okCh and type(ch) == "table" then
          for _, obj in ipairs(ch) do
            if obj and obj.Parent and type(obj.Name) == "string" and string.find(obj.Name, "Windy Bee", 1, true) then
              trk.windymob[obj] = true
            end
          end
        end
      end
    end
    local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
    local bestM, bestRoot, bestField, bestLvl, bestDistSq = nil, nil, nil, 1, math.huge
    for m in pairs(trk.windymob) do
      if not m or not m.Parent then
        trk.windymob[m] = nil
      else
        local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
        if root and root.Parent then
          local pos = root.Position
          local fName = Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(pos)
          local lvl = tonumber(string.match(tostring(m.Name or ""), "%d+")) or 1
          local lvlOk = needWindyQuest or (lvl >= minL and lvl <= maxL)
          if lvlOk and isFieldSafe(fName) then
            local d2 = 0
            if hrpPos then
              local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
              d2 = dx * dx + dz * dz
            end
            if d2 < bestDistSq then
              bestM, bestRoot, bestField, bestLvl, bestDistSq = m, root, fName, lvl, d2
            end
          end
        end
      end
    end
    return bestM, bestRoot, bestField, bestLvl
  end

  local function engageWindy(ctx, model, root, fieldName, lvl)
    if not (model and model.Parent and fieldName) then
      return false
    end
    local trk = Atlas.State and Atlas.State.Trackers
    local cfg = Atlas.Config and Atlas.Config.combat
    Atlas.UI.Console.status(nil, "Killing Lvl", tostring(lvl or 1), "Windy Bee in", fieldName)
    Atlas.Movement.GetFieldAtPos(fieldName)
    local fightOpts = {
      avoid = trk and trk.avoid or nil,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignoresprinklers = true,
      ignoreavoidmobs = true,
      ignorestatus = true,
    }
    local curField = fieldName
    local lastKnownPos = (root and root.Parent and root.Position) or Atlas.State.CurrentFieldPos
    local fightT0 = os.clock()
    local lastFieldMoveAt = fightT0
    while not (ctx and ctx.cancelled) and model and model.Parent and (os.clock() - fightT0) < 180 and Atlas.Services.RunService.Heartbeat:Wait() do
      if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        return true
      end
      local curRoot = (root and root.Parent and root) or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
      local rPos = (curRoot and curRoot.Position) or lastKnownPos
      if rPos then
        lastKnownPos = rPos
        local liveF = Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(rPos)
        if liveF and liveF ~= curField and Atlas.State.FieldTokens and Atlas.State.FieldTokens[liveF] then
          if cfg and cfg.windydegrade and (os.clock() - lastFieldMoveAt) > 3 then
            -- Windy Bee fled/levelled up; collect burst loot at old field briefly before following or exiting
            local quickLoot0 = os.clock()
            local qLootOpts = {
              loot = true, loot2 = true, ignoreflower = true, ignoremask = true, ignoremats = true,
              ignoreconvert = true, ignoresprinklers = true, ignoreavoidmobs = true, ignorestatus = true,
              origin = Atlas.State.CurrentFieldPos or lastKnownPos, range = 38,
            }
            while not (ctx and ctx.cancelled) and (os.clock() - quickLoot0) < 3.5 and Atlas.Services.RunService.Heartbeat:Wait() do
              Atlas.Features.SetTaskContext("windy", qLootOpts)
            end
          end
          curField = liveF
          lastFieldMoveAt = os.clock()
          Atlas.UI.Console.status(nil, "Chasing Windy Bee to", curField)
          Atlas.Movement.GetFieldAtPos(curField)
        end
      end
      fightOpts.avoid = trk and trk.avoid or nil
      fightOpts.origin = rPos
      fightOpts.range = 34
      if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, fightOpts.avoid) then
        continue
      end
      Atlas.Features.SetTaskContext("windy", fightOpts)
    end
    if not (ctx and ctx.cancelled) and (not model or not model.Parent) then
      if trk then
        trk.windymob[model] = nil
        trk.windyDailyKills = (trk.windyDailyKills or 0) + 1
      end
      if Atlas.State and Atlas.State.Quests then
        Atlas.State.Quests.lastcheck = 0
      end
      local lootOrigin = lastKnownPos or (Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position)
      local lootStart = os.clock()
      local lootCtx = {
        loot = true,
        loot2 = true,
        ignoreflower = true,
        ignoremask = true,
        ignoremats = true,
        ignoreconvert = true,
        ignoresprinklers = true,
        ignoreavoidmobs = true,
        ignorestatus = true,
        avoid = trk and trk.avoid or nil,
        origin = lootOrigin,
        range = 42,
      }
      while not (ctx and ctx.cancelled) and (os.clock() - lootStart < 4.5) and Atlas.Services.RunService.Heartbeat:Wait() do
        if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, lootCtx.avoid) then
          continue
        end
        Atlas.Features.SetTaskContext("windy", lootCtx)
      end
    end
    return true
  end

  local function task_Windy(ctx)
    local model, root, fieldName, lvl = findActionableWindy(ctx and ctx.forceWindy == true)
    if model and fieldName then
      return engageWindy(ctx, model, root, fieldName, lvl)
    end
    Atlas.TaskManager.tasks.windy = nil
  end
  Atlas.TaskManager:Add("windy", task_Windy, nil, "windy")

  Atlas.State.Timers.windy = function(forceAllow)
    local model = findActionableWindy(forceAllow == true)
    local active = (model ~= nil) or nil
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("windy", active, Atlas.TaskManager.task1, "cancelled", true)
    elseif Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.windy = active
    end
    return active == true
  end
end

function M.registerMobs(Atlas)
  local _R = Atlas._R
  local mobWake = nil
  local activeSpawners = {}
  local spawnerGroups = {
    ladybug = {
      MushroomBush = { 0, "Mushroom Field" },
      ["Ladybug Bush"] = { 0, "Clover Field" },
      ["Ladybug Bush 2"] = { 5, "Strawberry Field" },
      ["Ladybug Bush 3"] = { 5, "Strawberry Field" },
    },
    beetle = {
      ["Rhino Bush"] = { 0, "Clover Field" },
      ["Rhino Cave 1"] = { 0, "Blue Flower Field" },
      ["Rhino Cave 2"] = { 5, "Bamboo Field" },
      ["Rhino Cave 3"] = { 5, "Bamboo Field" },
      PineappleBeetle = { 10, "Pineapple Patch" },
    },
    spider = {
      ["Spider Cave"] = { 5, "Spider Field" },
    },
    mantis = {
      PineappleMantis1 = { 10, "Pineapple Patch" },
      ForestMantis1 = { 15, "Pine Tree Forest" },
      ForestMantis2 = { 15, "Pine Tree Forest" },
    },
    scorpion = {
      RoseBush = { 15, "Rose Field" },
      RoseBush2 = { 15, "Rose Field" },
    },
    werewolf = {
      WerewolfCave = { 15, "Cactus Field" },
    },
  }
  local spawnerExtraCd = {
    MushroomBush = 15,
    ["Ladybug Bush"] = 15,
    ["Ladybug Bush 2"] = 15,
    ["Ladybug Bush 3"] = 15,
    ["Rhino Bush"] = 15,
    ["Rhino Cave 1"] = 15,
    ["Rhino Cave 2"] = 15,
    ["Rhino Cave 3"] = 15,
    PineappleBeetle = 15,
    ["Spider Cave"] = 75,
    PineappleMantis1 = 50,
    ForestMantis1 = 50,
    ForestMantis2 = 50,
    RoseBush = 50,
    RoseBush2 = 50,
    WerewolfCave = 145,
  }
  local mobDiagLastLog = {}

  local function clampApproachPosToField(spPos, fieldName, fallbackPos)
    if not spPos then
      return fallbackPos
    end
    if Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(spPos) == fieldName then
      return spPos
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local zone = fz and fieldName and fz:FindFirstChild(fieldName)
    if zone and zone.Position and zone.Size then
      local halfX = math.max(1, zone.Size.X * 0.5 - 2.5)
      local halfZ = math.max(1, zone.Size.Z * 0.5 - 2.5)
      local cx = math.clamp(spPos.X, zone.Position.X - halfX, zone.Position.X + halfX)
      local cz = math.clamp(spPos.Z, zone.Position.Z - halfZ, zone.Position.Z + halfZ)
      local cy = (fallbackPos and fallbackPos.Y) or zone.Position.Y
      local clamped = Vector3.new(cx, cy, cz)
      if not (Atlas.Movement and Atlas.Movement.RawHelper) or Atlas.Movement.RawHelper(clamped) == fieldName then
        return clamped
      end
      if fallbackPos then
        local mid = clamped:Lerp(fallbackPos, 0.5)
        if Atlas.Movement.RawHelper(mid) == fieldName then
          return mid
        end
      end
    end
    return fallbackPos or spPos
  end

  local function collectApproachPoints(targetMap, fieldName, fallbackPos)
    local pts = {}
    local spFolder = workspace and workspace:FindFirstChild("MonsterSpawners")
    if spFolder and type(targetMap) == "table" then
      for spName in pairs(targetMap) do
        local spObj = spFolder:FindFirstChild(spName)
        local spPos = spObj and spObj.Position
        if spPos then
          table.insert(pts, {
            spawner = spName,
            rawPos = spPos,
            pos = clampApproachPosToField(spPos, fieldName, fallbackPos),
          })
        end
      end
    end
    if #pts > 1 and Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position then
      local hp = Atlas.Player.HRP.Position
      table.sort(pts, function(a, b)
        local dax, daz = a.pos.X - hp.X, a.pos.Z - hp.Z
        local dbx, dbz = b.pos.X - hp.X, b.pos.Z - hp.Z
        return (dax * dax + daz * daz) < (dbx * dbx + dbz * dbz)
      end)
    end
    if #pts == 0 and fallbackPos then
      table.insert(pts, { spawner = nil, rawPos = fallbackPos, pos = fallbackPos })
    end
    return pts
  end

  local function moveToApproachPoint(ctx, ap, fallbackPos, inFieldAvoid)
    if not (ap and ap.pos and Atlas.Player and Atlas.Player.HRP) then
      return false
    end
    local hrp = Atlas.Player.HRP
    local dx = ap.pos.X - hrp.Position.X
    local dz = ap.pos.Z - hrp.Position.Z
    local wasAborted = false
    if (dx * dx + dz * dz) > 100 then
      Atlas.Movement.MoveInField(nil, ctx, ap.pos, 8)
      if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) then
        return false
      end
      wasAborted = (Atlas.State and Atlas.State._lastMifAborted == true) or false
      if Atlas.Player and Atlas.Player.HRP then
        local rx = ap.pos.X - Atlas.Player.HRP.Position.X
        local rz = ap.pos.Z - Atlas.Player.HRP.Position.Z
        if wasAborted or (rx * rx + rz * rz) > 324 then
          if Atlas.Movement and type(Atlas.Movement.JumpHelper) == "function" then
            pcall(Atlas.Movement.JumpHelper)
          end
          local retryPos = fallbackPos and ap.pos:Lerp(fallbackPos, 0.25) or ap.pos
          Atlas.Movement.MoveInField(nil, ctx, retryPos, 8)
          if Atlas.State and Atlas.State._lastMifAborted == true then
            wasAborted = true
          end
        end
      end
    end
    return wasAborted
  end

  local function applyMobNoAggroBackoff(targetMap, fieldName, callerTag, approachPoints, aggroWaitSec, mifAborted)
    if Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" then
      pcall(Atlas.Features.RefreshClientStatCache, 0)
    end
    local freshStats = readStatsForBoss(Atlas)
    local nowClk = os.clock()
    if not (Atlas.State and Atlas.State.Trackers and type(targetMap) == "table") then
      return
    end
    Atlas.State.Trackers.mobNoAggroUntil = Atlas.State.Trackers.mobNoAggroUntil or {}
    Atlas.State.Trackers.mobNoAggroStreak = Atlas.State.Trackers.mobNoAggroStreak or {}
    local getRem = Atlas.Features and Atlas.Features.GetSpawnerCooldownRemaining
    local getBuf = Atlas.Features and Atlas.Features.GetSpawnerHuntBuffer
    local getDiag = Atlas.Features and (Atlas.Features.DebugSpawnerCooldown or Atlas.Features.DebugBossCooldown)
    local apBySpawner = {}
    if type(approachPoints) == "table" then
      for _, ap in ipairs(approachPoints) do
        if ap and ap.spawner then
          apBySpawner[ap.spawner] = ap
        end
      end
    end
    local spFolder = workspace and workspace:FindFirstChild("MonsterSpawners")
    local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position or nil
    for spName in pairs(targetMap) do
      local ap = apBySpawner[spName]
      local spPos = (ap and ap.rawPos) or nil
      if not spPos and spFolder then
        local spObj = spFolder:FindFirstChild(spName)
        spPos = spObj and spObj.Position or nil
      end
      local spDist = (hrpPos and spPos) and (hrpPos - spPos).Magnitude or nil
      local realRem, remSrc = nil, nil
      if type(getRem) == "function" then
        local okR, rVal, rSrc = pcall(getRem, spName, freshStats, nil)
        if okR and type(rVal) == "number" and rVal > 0 then
          realRem = rVal
          remSrc = rSrc
        end
      end
      local buf = (type(getBuf) == "function" and getBuf(spName)) or (spawnerExtraCd[spName] or 8)
      local delaySec
      local streakCount = 0
      if realRem and realRem > 0 then
        delaySec = math.max(realRem + buf, 60)
        Atlas.State.Trackers.mobNoAggroStreak[spName] = nil
      else
        local prevEntry = Atlas.State.Trackers.mobNoAggroStreak[spName]
        local prevCount = (type(prevEntry) == "table" and type(prevEntry.count) == "number" and (nowClk - (prevEntry.at or 0)) <= 900) and prevEntry.count or 0
        streakCount = prevCount + 1
        Atlas.State.Trackers.mobNoAggroStreak[spName] = { count = streakCount, at = nowClk }
        delaySec = (streakCount <= 1) and 60 or ((streakCount == 2) and 180 or 300)
      end
      Atlas.State.Trackers.mobNoAggroUntil[spName] = nowClk + delaySec
      local diagStr = nil
      if type(getDiag) == "function" then
        local okD, dStr = pcall(getDiag, spName)
        if okD and type(dStr) == "string" then
          diagStr = dStr
        end
      end
      if diagStr and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log
        and (not mobDiagLastLog[spName] or (nowClk - mobDiagLastLog[spName]) >= 60) then
        mobDiagLastLog[spName] = nowClk
        pcall(Atlas.UI.Console.log, "[MobDiag]", string.format("caller=%s field=%s wait=%.1fs dist=%.0f mifAbort=%s backoff=%ds src=%s | %s",
          tostring(callerTag), tostring(fieldName), tonumber(aggroWaitSec) or 0, tonumber(spDist) or -1, tostring(mifAborted == true), math.floor(delaySec), tostring(remSrc or ("miss#" .. tostring(streakCount))), diagStr))
      end
      if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
        pcall(Atlas.Telemetry.Emit, "mob_no_aggro", (realRem and realRem > 0) and "info" or "warn", {
          spawner = tostring(spName),
          field = tostring(fieldName),
          caller = tostring(callerTag),
          realRem = realRem and math.floor(realRem) or nil,
          remSrc = remSrc,
          streak = streakCount,
          backoffSec = math.floor(delaySec),
          dist = spDist and math.floor(spDist) or nil,
          hrpPos = hrpPos,
          spPos = spPos,
          approachPos = ap and ap.pos or nil,
          mifAborted = mifAborted == true,
          waitSec = aggroWaitSec and math.floor(aggroWaitSec * 10) / 10 or nil,
          diag = diagStr,
        }, "mob_no_aggro:" .. tostring(spName))
      end
    end
  end

  local function recordMobKillTimes(targetMap, seenMap, killedMap, callerTag, fieldName)
    if not (Atlas.State and Atlas.State.Trackers and type(targetMap) == "table") then
      return
    end
    Atlas.State.Trackers.killtimes = Atlas.State.Trackers.killtimes or {}
    local srvNow = getServerNow(Atlas)
    local recorded = {}
    for spName in pairs(targetMap) do
      local shouldMark = (type(killedMap) == "table" and killedMap[spName] == true)
        or (type(seenMap) == "table" and seenMap[spName] ~= nil)
        or (killedMap == nil and seenMap == nil)
      if shouldMark then
        local prevKt = tonumber(Atlas.State.Trackers.killtimes[spName]) or 0
        Atlas.State.Trackers.killtimes[spName] = math.max(prevKt, srvNow)
        if type(Atlas.State.Trackers.mobNoAggroUntil) == "table" then
          Atlas.State.Trackers.mobNoAggroUntil[spName] = nil
        end
        if type(Atlas.State.Trackers.mobNoAggroStreak) == "table" then
          Atlas.State.Trackers.mobNoAggroStreak[spName] = nil
        end
        table.insert(recorded, spName)
      end
    end
    if #recorded > 0 then
      if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
        pcall(Atlas.Telemetry.Emit, "mob_kill", "info", {
          field = tostring(fieldName),
          caller = tostring(callerTag),
          spawners = recorded,
        })
      end
      if Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" and type(task) == "table" and type(task.spawn) == "function" then
        task.spawn(function()
          pcall(Atlas.Features.RefreshClientStatCache, 0)
        end)
      end
    end
  end

  local function pickNearestMobField(ctx, fromPos, candidates, distMatrix, fromKey)
    local bestKey, bestPos, bestMobs, bestPath, bestDist = nil, nil, nil, nil, nil
    for k, entry in pairs(candidates) do
      if ctx.cancelled then
        return
      end
      local targetPos = entry.Position
      local dist, path = nil, nil
      if Atlas.Config.vars.movement == "Tween" then
        dist = (fromPos - targetPos).Magnitude
      elseif fromKey then
        dist = distMatrix and distMatrix[fromKey] and distMatrix[fromKey][k]
      else
        path = _R[114](ctx, fromPos, targetPos, Atlas.Config.vars.cannon)
        if ctx.cancelled then
          return
        end
        if path then
          dist = 0
          for idx, wp in ipairs(path) do
            local prevPos = (idx == 1) and fromPos or path[idx - 1].Position
            dist = dist + (wp.Position - prevPos).Magnitude
          end
        end
      end
      local better = false
      local isEntryWW = entry.Mobs.WerewolfCave ~= nil
      local isBestWW = bestMobs and bestMobs.WerewolfCave ~= nil
      local isEntryFM = (entry.Mobs.ForestMantis1 or entry.Mobs.ForestMantis2) ~= nil
      local isBestFM = bestMobs and (bestMobs.ForestMantis1 or bestMobs.ForestMantis2) ~= nil
      if not bestKey then
        better = true
      elseif isEntryWW and isBestFM then
        better = true
      elseif isBestWW and isEntryFM then
        better = false
      elseif dist ~= nil and (bestDist == nil or dist < bestDist) then
        better = true
      end
      if better then
        bestMobs = entry.Mobs
        bestDist = dist
        bestKey = k
        bestPos = targetPos
        bestPath = path
      end
    end
    return bestKey, bestPos, bestMobs, bestPath
  end

  local function buildMobRoute(ctx, candidates)
    if not (Atlas.Player and Atlas.Player.HRP) then
      return
    end
    local route = {}
    local pos = Atlas.Player.HRP.Position
    local distMatrix = nil
    if Atlas.Config.vars.movement == "Walk" and type(_R[117]) == "table" then
      local useCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
      if useCannon and Atlas.Config.vars.jumpshortcuts then
        distMatrix = _R[117].Both
      elseif useCannon then
        distMatrix = _R[117].Cannon
      elseif Atlas.Config.vars.jumpshortcuts then
        distMatrix = _R[117].Jump
      else
        distMatrix = _R[117].Default
      end
    end
    local prevKey = nil
    while next(candidates) do
      if ctx.cancelled then
        return
      end
      local fKey, fPos, fMobs, fPath = pickNearestMobField(ctx, pos, candidates, distMatrix, prevKey)
      if not fKey then
        return
      end
      candidates[fKey] = nil
      table.insert(route, { Field = fKey, Mobs = fMobs, Waypoints = fPath, Position = fPos })
      pos = fPos
      prevKey = fKey
    end
    return route
  end

  local function collectReadySpawners(stats, cdr)
    local readyByField = {}
    local minRem = nil
    local hasAny = nil
    local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
    local getHuntDelay = Atlas.Features and Atlas.Features.GetSpawnerHuntDelay
    local mTimes = type(stats) == "table" and type(stats.MonsterTimes) == "table" and stats.MonsterTimes or {}
    local killTimes = Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.killtimes) == "table" and Atlas.State.Trackers.killtimes or nil
    local noAggro = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mobNoAggroUntil
    local nowClk = os.clock()
    local srvNow = getServerNow(Atlas)
    local fz = workspace:FindFirstChild("FlowerZones")
    for spName, meta in pairs(activeSpawners) do
      if not (beeCount < meta[3]) then
        local ready = true
        if type(getHuntDelay) == "function" then
          local isReady, remSec = getHuntDelay(spName, stats, { readyBufferSec = spawnerExtraCd[spName] or 8 })
          if not isReady then
            ready = false
            if type(remSec) == "number" and remSec > 0 then
              minRem = minRem and math.min(minRem, remSec) or remSec
            end
          end
        else
          if noAggro and type(noAggro[spName]) == "number" and nowClk < noAggro[spName] then
            local rem = noAggro[spName] - nowClk
            minRem = minRem and math.min(minRem, rem) or rem
            ready = false
          end
          local mtVal = ready and tonumber(mTimes[spName]) or 0
          local ktVal = ready and tonumber(killTimes and killTimes[spName]) or 0
          local lastKill = math.max(mtVal, ktVal)
          if lastKill > 0 then
            local effCd = (cdr and (meta[2] * (1 - cdr))) or meta[2]
            effCd = effCd + math.max(spawnerExtraCd[spName] or 0, math.ceil(effCd * 0.048))
            local elapsed = srvNow - lastKill
            if elapsed < effCd then
              local rem = effCd - elapsed
              minRem = minRem and math.min(minRem, rem) or rem
              ready = false
            end
          end
        end
        if ready then
          local zone = fz and fz:FindFirstChild(meta[4])
          if zone then
            if not readyByField[meta[4]] then
              readyByField[meta[4]] = { Mobs = {} }
            end
            readyByField[meta[4]].Position = zone.Position
            readyByField[meta[4]].Mobs[spName] = meta[1]
            hasAny = true
          end
        end
      end
    end
    return hasAny, minRem, readyByField
  end

  Atlas.Features.KillMob = function(ctx, target, p3, p4, opts)
    if type(target) ~= "table" then
      return
    end
    local wantCollectRage = (type(opts) == "table" and opts.collectRage == true)
    local isQuestTrip = (type(opts) == "table" and opts.isQuestTrip == true)
    local inFieldAvoid = (p3 == true) and (not isQuestTrip)
    local callerTag = isQuestTrip and "questspriority" or (inFieldAvoid and "avoidmobs" or "mobs")
    local pos2, fieldName
    if p3 then
      pos2 = (type(opts) == "table" and opts.position) or Atlas.State.CurrentFieldPos or target.Position or (Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position)
      fieldName = (type(opts) == "table" and opts.field) or Atlas.State.CurrentField or target.Field
    else
      pos2 = target.Position
      fieldName = target.Field
      target = target.Mobs
    end
    if type(target) ~= "table" then
      return
    end
    if not pos2 and fieldName then
      local fzInit = workspace and workspace:FindFirstChild("FlowerZones")
      local zInit = fzInit and fzInit:FindFirstChild(fieldName)
      pos2 = zInit and zInit.Position or pos2
    end
    local expectedCount = 0
    for _ in pairs(target) do
      expectedCount = expectedCount + 1
    end
    local approachPoints = {}
    local visitedSpawners = {}
    local approachMifAborted = false
    if p4 or not inFieldAvoid then
      if not p3 and not isQuestTrip and fieldName and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
        Atlas.UI.Console.status(nil, "Killing mobs in", fieldName)
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        return true
      end
      if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) then
        return true
      end
      if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= fieldName then
        local arrivedMob = false
        if pos2 then
          if (Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, pos2))
            and (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, pos2, fieldName)) then
            arrivedMob = (Atlas.Player and Atlas.Player.HRP ~= nil and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == fieldName)
          end
        end
        if not arrivedMob then
          if ctx and ctx.cancelled then
            return true
          end
          if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
            local spNames = {}
            for spName in pairs(target) do table.insert(spNames, spName) end
            pcall(Atlas.Telemetry.Emit, "mob_travel_fail", "warn", {
              field = tostring(fieldName),
              caller = tostring(callerTag),
              spawners = spNames,
              moveMode = tostring(Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement or "?"),
              pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position or nil,
            }, "mob_travel:" .. tostring(fieldName))
          end
          if type(target) == "table" and Atlas.State and Atlas.State.Trackers then
            Atlas.State.Trackers.mobNoAggroUntil = Atlas.State.Trackers.mobNoAggroUntil or {}
            local untilClk = os.clock() + 30
            for spName in pairs(target) do
              Atlas.State.Trackers.mobNoAggroUntil[spName] = untilClk
            end
          end
          return nil
        end
      end
      -- Always approach the actual nearest spawner inside field bounds after arrival
      if Atlas.Player and Atlas.Player.HRP then
        approachPoints = collectApproachPoints(target, fieldName, pos2)
        local primaryAp = approachPoints[1]
        if primaryAp then
          if moveToApproachPoint(ctx, primaryAp, pos2, inFieldAvoid) then
            approachMifAborted = true
          end
          if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) then
            return true
          end
          if primaryAp.spawner then
            visitedSpawners[primaryAp.spawner] = true
          end
        end
      end
    end
    local initialMonsterTimes = {}
    do
      local initStats = readStatsForBoss(Atlas)
      if type(initStats) == "table" and type(initStats.MonsterTimes) == "table" then
        for spName in pairs(target) do
          initialMonsterTimes[spName] = initStats.MonsterTimes[spName]
        end
      end
    end
    local seenSpawners = {}
    local lastAliveMobAt = nil
    local function isMobAliveTargetingMe(m)
      if not m or m.Parent == nil then
        return false
      end
      local tVal = m:FindFirstChild("Target")
      return (tVal and tVal.Value and tVal.Value.Name == Atlas.Player.LocalPlayer.Name) == true
    end
    local function hasAliveTargetMob()
      local hasTracked = false
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mob then
        for m in pairs(Atlas.State.Trackers.mob) do
          if not m or m.Parent == nil then
            Atlas.State.Trackers.mob[m] = nil
          else
            hasTracked = true
            if isMobAliveTargetingMe(m) then
              local home = m:FindFirstChild("Home")
              local spName = home and home.Value and home.Value.Name
              if not spName or target[spName] then
                return true
              end
            end
          end
        end
      end
      if not hasTracked then
        local monstersFolder = workspace:FindFirstChild("Monsters")
        if monstersFolder then
          for _, m in ipairs(monstersFolder:GetChildren()) do
            if isMobAliveTargetingMe(m) then
              local home = m:FindFirstChild("Home")
              local spName = home and home.Value and home.Value.Name
              if spName and target[spName] then
                Atlas.State.Trackers.mob[m] = true
                return true
              end
            end
          end
        end
      end
      return false
    end
    local confirmedKill = false
    local killedSpawners = {}
    local aggroSeen = nil
    local fightStartEpoch = getServerNow(Atlas)
    local lastStatsCheckAt = 0
    local cachedMonsterTimes = nil
    local function isKillComplete()
      local aliveNow = hasAliveTargetMob()
      local nowClock = os.clock()
      if aliveNow then
        lastAliveMobAt = nowClock
      end
      if (nowClock - lastStatsCheckAt) >= 0.2 then
        lastStatsCheckAt = nowClock
        local curStats = readStatsForBoss(Atlas)
        if type(curStats) == "table" and type(curStats.MonsterTimes) == "table" then
          cachedMonsterTimes = curStats.MonsterTimes
        end
      end
      local curMonsterTimes = cachedMonsterTimes
      local killedCount = 0
      for spName in pairs(target) do
        local seenMob = seenSpawners[spName]
        local mobStillAlive = seenMob and isMobAliveTargetingMe(seenMob)
        local kt = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.killtimes and Atlas.State.Trackers.killtimes[spName]
        local killedByEvent = type(kt) == "number" and kt >= (fightStartEpoch - 1) and not mobStillAlive
        local curMt = curMonsterTimes and curMonsterTimes[spName]
        local initMt = initialMonsterTimes[spName]
        local killedByCache = type(curMt) == "number" and curMt >= (fightStartEpoch - 1) and (initMt == nil or curMt > initMt) and not mobStillAlive
        local killedByGone = seenMob ~= nil and seenMob.Parent == nil and not aliveNow
        if killedByEvent or killedByCache or killedByGone or killedSpawners[spName] then
          killedSpawners[spName] = true
          if (killedByCache or killedByGone) and Atlas.State and Atlas.State.Trackers then
            Atlas.State.Trackers.killtimes = Atlas.State.Trackers.killtimes or {}
            local prevKt = tonumber(Atlas.State.Trackers.killtimes[spName]) or 0
            Atlas.State.Trackers.killtimes[spName] = math.max(prevKt, getServerNow(Atlas))
          end
          killedCount = killedCount + 1
          confirmedKill = true
        end
      end
      if expectedCount <= killedCount then
        return true
      end
      local hasUnvisitedSpawner = false
      if not inFieldAvoid and expectedCount > 1 then
        for _, ap in ipairs(approachPoints) do
          if ap and ap.spawner and not killedSpawners[ap.spawner] and not seenSpawners[ap.spawner] and not visitedSpawners[ap.spawner] then
            hasUnvisitedSpawner = true
            break
          end
        end
      end
      local goneGrace = inFieldAvoid and 0.9 or 2.0
      if not hasUnvisitedSpawner and aggroSeen and not aliveNow and lastAliveMobAt and (os.clock() - lastAliveMobAt >= goneGrace) then
        for spName in pairs(seenSpawners) do
          killedSpawners[spName] = true
        end
        confirmedKill = true
        return true
      end
      return false
    end
    local function pickupNearbyRageToken()
      if not wantCollectRage or not fieldName then
        return false
      end
      local fb = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[fieldName]
      local tmap = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.tokensmap
      local hrp = Atlas.Player and Atlas.Player.HRP
      if not (fb and tmap and hrp) then
        return false
      end
      local bestPos, bestId, bestBucket, bestDistSq = nil, nil, nil, math.huge
      for _, bName in ipairs({ "bufftoken", "priotoken", "token" }) do
        local tbl = fb[bName]
        if type(tbl) == "table" then
          for tid, tval in pairs(tbl) do
            local meta = tmap[tid]
            local iconId = (type(tval) == "table" and tval.Icon) or (type(meta) == "table" and meta[6]) or nil
            if iconId == "1471849394" and not Atlas.Movement.IsRecentlyReached(tbl, tid) then
              local tpos = (type(tval) == "table" and tval.Pos) or tval
              if tpos and tpos.X then
                local dx, dz = tpos.X - hrp.Position.X, tpos.Z - hrp.Position.Z
                local d2 = dx * dx + dz * dz
                if d2 < bestDistSq and d2 <= 1600 then
                  bestDistSq = d2
                  bestPos = tpos
                  bestId = tid
                  bestBucket = tbl
                end
              end
            end
          end
        end
      end
      if bestPos and bestId then
        Atlas.Movement.MoveInField(nil, ctx, bestPos, 3.0, nil, nil, nil, nil, nil, "soft", { brake = true })
        if Atlas.Movement and type(Atlas.Movement.MarkRecentlyReached) == "function" then
          Atlas.Movement.MarkRecentlyReached(bestBucket, bestId, 3)
        end
        return true
      end
      return false
    end
    local function waitResponsive(dur)
      local t0 = os.clock()
      while os.clock() - t0 < dur do
        if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) or isKillComplete() then
          return
        end
        if wantCollectRage and pickupNearbyRageToken() then
          return
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end
    local mobLastPositions = {}
    Atlas.ThreadManager:Add("mobs", function()
      while not ctx.cancelled do
        if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mob) then
          break
        end
        if inFieldAvoid and ctx.cancelled2 then
          break
        end
        for mob in pairs(Atlas.State.Trackers.mob) do
          if not mob or mob.Parent == nil then
            Atlas.State.Trackers.mob[mob] = nil
          else
            local mobTarget = mob:FindFirstChild("Target")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hrp and mobTarget and mobTarget.Value and mobTarget.Value.Name == Atlas.Player.LocalPlayer.Name then
              mobLastPositions[mob] = hrp.Position
              local home = mob:FindFirstChild("Home")
              local spName = home and home.Value and home.Value.Name
              if spName and target[spName] then
                aggroSeen = true
                lastAliveMobAt = os.clock()
                seenSpawners[spName] = mob
              end
            end
          end
        end
        local monstersFolder = workspace:FindFirstChild("Monsters")
        if monstersFolder then
          for _, mob in ipairs(monstersFolder:GetChildren()) do
            local mobTarget = mob:FindFirstChild("Target")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            local home = mob:FindFirstChild("Home")
            local spName = home and home.Value and home.Value.Name
            if hrp and spName and target[spName] and mobTarget and mobTarget.Value and mobTarget.Value.Name == Atlas.Player.LocalPlayer.Name then
              Atlas.State.Trackers.mob[mob] = true
              mobLastPositions[mob] = hrp.Position
              aggroSeen = true
              lastAliveMobAt = os.clock()
              seenSpawners[spName] = mob
            end
          end
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end)
    local function findLiveSpawnerMobInWorkspace()
      local monstersFolder = workspace and workspace:FindFirstChild("Monsters")
      if not monstersFolder then
        return nil, nil
      end
      for _, mob in ipairs(monstersFolder:GetChildren()) do
        local home = mob:FindFirstChild("Home")
        local spName = home and home.Value and home.Value.Name
        if spName and target[spName] then
          local mHrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
          return mob, (mHrp and mHrp.Position) or nil
        end
      end
      return nil, nil
    end
    local fightStart = os.clock()
    local preAggroCap = inFieldAvoid and 1.5 or 4.0
    local liveMobExtApplied = false
    local nextApproachIdx = 2
    local nextApproachAt = fightStart + 1.5
    while not aggroSeen and not ctx.cancelled and not (inFieldAvoid and ctx.cancelled2) and os.clock() - fightStart < preAggroCap do
      if not inFieldAvoid and approachPoints[nextApproachIdx] and os.clock() >= nextApproachAt and Atlas.Player and Atlas.Player.HRP then
        local ap = approachPoints[nextApproachIdx]
        nextApproachIdx = nextApproachIdx + 1
        nextApproachAt = os.clock() + 1.4
        if ap and ap.pos then
          if moveToApproachPoint(ctx, ap, pos2, inFieldAvoid) then
            approachMifAborted = true
          end
          if ap.spawner then
            visitedSpawners[ap.spawner] = true
          end
        end
      end
      if not aggroSeen and not inFieldAvoid and not liveMobExtApplied and (os.clock() - fightStart) >= (preAggroCap - 0.15) then
        local liveMob, livePos = findLiveSpawnerMobInWorkspace()
        if liveMob then
          liveMobExtApplied = true
          preAggroCap = preAggroCap + 4.0
          if livePos and Atlas.Player and Atlas.Player.HRP then
            local chasePos = clampApproachPosToField(livePos, fieldName, pos2)
            if chasePos and (Atlas.Player.HRP.Position - chasePos).Magnitude > 14 and Atlas.Movement and Atlas.Movement.MoveInField then
              pcall(Atlas.Movement.MoveInField, nil, ctx, chasePos, 8)
            end
          end
        end
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) then
      Atlas.ThreadManager:Cancel("mobs")
      return true
    end
    if not aggroSeen then
      applyMobNoAggroBackoff(target, fieldName, callerTag, approachPoints, os.clock() - fightStart, approachMifAborted)
      Atlas.ThreadManager:Cancel("mobs")
      return nil
    end

    local kiteSide = nil
    local stepSig = Atlas.Services.RunService.PreRender or Atlas.Services.RunService.Heartbeat
    local okFight, fightAborted = pcall(function()
      while Atlas.Services.RunService.Heartbeat:Wait() do
        if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) or 60 < os.clock() - fightStart or not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= fieldName then
          return true
        end
        if isKillComplete() then
          return false
        end
        -- On multi-spawner fields (e.g. Rose Field), after mob #1 dies, walk over to aggro remaining unvisited spawner(s)
        if not inFieldAvoid and expectedCount > 1 and not hasAliveTargetMob() then
          for _, ap in ipairs(approachPoints) do
            if ap and ap.spawner and not killedSpawners[ap.spawner] and not seenSpawners[ap.spawner] and not visitedSpawners[ap.spawner] then
              visitedSpawners[ap.spawner] = true
              moveToApproachPoint(ctx, ap, pos2, inFieldAvoid)
              local sweepT0 = os.clock()
              while (os.clock() - sweepT0) < 2.5 and not ctx.cancelled and not hasAliveTargetMob() and not isKillComplete() do
                Atlas.Services.RunService.Heartbeat:Wait()
              end
              if hasAliveTargetMob() then
                lastAliveMobAt = os.clock()
              end
              break
            end
          end
          if isKillComplete() then
            return false
          end
        end
        local basePos = pos2 or Atlas.Player.HRP.Position
        local kiteZ = 15
        if fieldName ~= "Pine Tree Forest" then
          local fz = workspace and workspace:FindFirstChild("FlowerZones")
          local fZone = fz and fieldName and fz:FindFirstChild(fieldName)
          local fSizeZ = (fZone and fZone.Size and fZone.Size.Z) or (Atlas.State.CurrentFieldSize and Atlas.State.CurrentFieldSize.Z) or 40
          local halfZ = fSizeZ * 0.35
          kiteZ = math.clamp(10, 6, math.max(6, halfZ))
        end
        local kitePos
        if kiteSide == "left" or not kiteSide then
          kitePos = basePos - Vector3.new(0, 0, kiteZ)
          kiteSide = "right"
        else
          kitePos = basePos + Vector3.new(0, 0, kiteZ)
          kiteSide = "left"
        end
        local dx0 = kitePos.X - Atlas.Player.HRP.Position.X
        local dz0 = kitePos.Z - Atlas.Player.HRP.Position.Z
        if 9 < dx0 * dx0 + dz0 * dz0 then
          local moveStart = os.clock()
          local lastPos = Atlas.Player.HRP.Position
          local stuckDur = 0
          while true do
            if ctx.cancelled or not (Atlas.Player and Atlas.Player.HRP and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) or (os.clock() - moveStart) > 6 then
              return true
            elseif inFieldAvoid and ctx.cancelled2 then
              return true
            elseif isKillComplete() then
              break
            end
            local dx = kitePos.X - Atlas.Player.HRP.Position.X
            local dz = kitePos.Z - Atlas.Player.HRP.Position.Z
            if dx * dx + dz * dz < 9 then
              break
            end
            Atlas.Movement.SafeMove(dx, dz)
            local dt = math.min((stepSig and stepSig:Wait()) or 0.016, 0.1)
            if 0.2 < os.clock() - moveStart then
              if Atlas.Player.HRP and ((Atlas.Player.HRP.Position - lastPos)).magnitude < 0.1 then
                stuckDur = stuckDur + dt
                if 0.4 < stuckDur then
                  break
                end
              else
                lastPos = Atlas.Player.HRP and Atlas.Player.HRP.Position or lastPos
                stuckDur = 0
              end
            else
              lastPos = Atlas.Player.HRP and Atlas.Player.HRP.Position or lastPos
              stuckDur = 0
            end
          end
          Atlas.Movement.SafeMove(0, 0)
        end
        if isKillComplete() then
          return false
        end
        waitResponsive(0.35)
        if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) then
          return true
        end
        if isKillComplete() then
          return false
        end
        if hasAliveTargetMob() then
          Atlas.Movement.JumpHelper()
        end
        waitResponsive(0.55)
        if ctx.cancelled or (inFieldAvoid and ctx.cancelled2) then
          return true
        end
        if isKillComplete() then
          return false
        end
      end
      return false
    end)
    Atlas.Movement.SafeMove(0, 0)
    Atlas.ThreadManager:Cancel("mobs")
    if not okFight then
      error(fightAborted)
    end
    if fightAborted then
      if next(killedSpawners) ~= nil then
        recordMobKillTimes(target, seenSpawners, killedSpawners, callerTag, fieldName)
      end
      if not ctx.cancelled and not (inFieldAvoid and ctx.cancelled2) and Atlas.State and Atlas.State.Trackers and type(target) == "table" then
        Atlas.State.Trackers.mobNoAggroUntil = Atlas.State.Trackers.mobNoAggroUntil or {}
        local untilT = os.clock() + 30
        for spName in pairs(target) do
          if not killedSpawners[spName] then
            Atlas.State.Trackers.mobNoAggroUntil[spName] = untilT
          end
        end
      end
      return true
    end
    if inFieldAvoid and not confirmedKill then
      return
    end
    recordMobKillTimes(target, seenSpawners, next(killedSpawners) ~= nil and killedSpawners or nil, callerTag, fieldName)
    local lootPoints = {}
    for _, pt in pairs(mobLastPositions) do
      table.insert(lootPoints, pt)
    end
    local lootOpts = {
      range = 25,
      loot = true,
      loot2 = true,
      ignoreprio = true,
      ignoreflower = true,
      ignorefield = true,
      ignoremask = true,
      ignoremats = true,
      ignorestatus = true,
      ignoreavoidmobs = true,
    }
    local prevTask1 = Atlas.TaskManager.task1
    local prevTask1Prio = prevTask1 and prevTask1.priority
    local function restoreTask1()
      Atlas.TaskManager.task1 = prevTask1
      if prevTask1 and prevTask1Prio ~= nil then
        prevTask1.priority = prevTask1Prio
      end
    end
    if inFieldAvoid then
      Atlas.TaskManager.task1 = { name = "mobs", priority = 0 }
    end
    if Atlas.TaskManager.task1 then
      Atlas.TaskManager.task1.priority = 0
    end
    local cancelledDuringLoot = false
    local okLoot, lootErr = pcall(function()
      for i, pt in ipairs(lootPoints) do
        if ctx.cancelled then
          cancelledDuringLoot = true
          return
        end
        lootOpts.origin = pt
        local lootT0 = os.clock()
        local lastCollectAt = nil
        if i ~= 1 then
          while not ctx.cancelled and os.clock() - lootT0 < 4 do
            if Atlas.Features.SetTaskContext("mobs", lootOpts) then
              Atlas.Services.RunService.Heartbeat:Wait()
            else
              break
            end
          end
        else
          while not ctx.cancelled and os.clock() - lootT0 < 4 and Atlas.Services.RunService.Heartbeat:Wait() do
            if Atlas.Features.SetTaskContext("mobs", lootOpts) then
              lastCollectAt = os.clock()
              if 0.25 < os.clock() - lastCollectAt then
                break
              end
            elseif lastCollectAt then
              if 0.25 < os.clock() - lastCollectAt then
                break
              end
            elseif not (os.clock() - lootT0 < 0.45) then
              break
            end
          end
        end
      end
    end)
    restoreTask1()
    if not okLoot then
      error(lootErr)
    end
    if cancelledDuringLoot then
      return true
    end
    return "killed"
  end

  Atlas.State.Timers.mobs = function(p1, p2)
    local spawners = spawnerGroups[p1]
    if type(spawners) ~= "table" then
      return
    end
    if p2 then
      local stats = readStatsForBoss(Atlas)
      local cmt = Atlas.GameModules and Atlas.GameModules.ClientMonsterTools
      local okCdr, cdr = false, nil
      if cmt and type(cmt.GetMonsterCooldownReduction) == "function" then
        okCdr, cdr = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction)
        if not (okCdr and type(cdr) == "number") then
          okCdr, cdr = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction, cmt)
        end
        if not (okCdr and type(cdr) == "number") then
          cdr = nil
        end
      end
      local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
      local mTimes = type(stats) == "table" and type(stats.MonsterTimes) == "table" and stats.MonsterTimes or {}
      local killTimes = Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.killtimes) == "table" and Atlas.State.Trackers.killtimes or nil
      local srvNow = getServerNow(Atlas)
      local spFolder = workspace and workspace:FindFirstChild("MonsterSpawners")
      local isReadyHunt = Atlas.Features and Atlas.Features.IsSpawnerReadyForHunt
      for k, v in pairs(spawners) do
        local sp = nil
        if cmt and type(cmt.GetSpawner) == "function" then
          local okSp, spObj = pcall(Atlas.ClientStatCache, cmt.GetSpawner, k)
          if not (okSp and spObj) then
            okSp, spObj = pcall(Atlas.ClientStatCache, cmt.GetSpawner, cmt, k)
          end
          if okSp and spObj then
            sp = spObj
          end
        end
        if not sp and spFolder then
          sp = spFolder:FindFirstChild(k)
        end
        if sp and sp.MonsterType then
          local val = sp.MonsterType.Value
          local mDef = Atlas.Modules and Atlas.Modules.MonsterTypes and Atlas.Modules.MonsterTypes[val]
          local cd = mDef and mDef.Stats and mDef.Stats.RespawnCooldown
          if type(cd) == "number" then
            activeSpawners[k] = { val, cd, v[1], v[2] }
            Atlas.TaskManager.tasks.mobs = true
            if v[1] <= beeCount then
              local readyNow
              if type(isReadyHunt) == "function" then
                readyNow = isReadyHunt(k, stats, { readyBufferSec = spawnerExtraCd[k] or 8 })
              else
                local effCd = (cdr and (cd * (1 - cdr))) or cd
                effCd = effCd + math.max(spawnerExtraCd[k] or 0, math.ceil(effCd * 0.048))
                local lastKill = math.max(tonumber(mTimes[k]) or 0, tonumber(killTimes and killTimes[k]) or 0)
                readyNow = (lastKill <= 0 or (effCd < srvNow - lastKill))
              end
              if readyNow then
                mobWake = nil
                if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.mobs <= Atlas.TaskManager.task1.priority then
                  Atlas.TaskManager.context.cancelled = true
                end
              end
            end
          end
        end
      end
      return
    else
      for spName in pairs(spawners) do
        activeSpawners[spName] = nil
      end
      if not next(activeSpawners) then
        Atlas.TaskManager.tasks.mobs = nil
      end
      mobWake = nil
      if Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "mobs" then
        Atlas.TaskManager.context.cancelled = true
      end
    end
  end

  -- === Task: mobs ===
  local function task_Mobs(ctx)
    if ctx.nointerrupt then
      if not (Atlas.Config.toys.intwhitelist and Atlas.Config.toys.intwhitelist.Combat) then
        return
      end
    end
    if mobWake and os.clock() < mobWake then
      return
    end
    mobWake = nil
    local stats = readStatsForBoss(Atlas)
    local cmt = Atlas.GameModules and Atlas.GameModules.ClientMonsterTools
    local cdr = nil
    if cmt and type(cmt.GetMonsterCooldownReduction) == "function" then
      local okCdr, cdrVal = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction)
      if not (okCdr and type(cdrVal) == "number") then
        okCdr, cdrVal = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction, cmt)
      end
      if okCdr and type(cdrVal) == "number" then
        cdr = cdrVal
      end
    end
    local hasReady, nextCd, readyFields = collectReadySpawners(stats, cdr)
    if hasReady and Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" then
      local refreshed = Atlas.Features.RefreshClientStatCache(15)
      if refreshed then
        local freshStats = readStatsForBoss(Atlas)
        if freshStats then
          stats = freshStats
          hasReady, nextCd, readyFields = collectReadySpawners(stats, cdr)
        end
      end
    end
    if hasReady then
      -- Smart AutoProg mob gating & bug-run batching:
      -- 1. Never defer mobs on the current field.
      -- 2. Defer all off-field mobs during first 25s on a field (no 0.5s bounce).
      -- 3. Batch staggered low-tier bugs (Ladybug/Rhino Beetle/Mantis/Scorpion) while farming on-field
      --    until >= 3 fields are ready (or >= 2 & >= 90s for quest mobs, or Pit-Stop at Hive) so 5-min bug timers stay synced!
      if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled
        and Atlas.Features and Atlas.Features.GetFieldDwellInfo and type(readyFields) == "table" then
        local onFieldNow, dwellSec, bagPct, minDwell, curF = Atlas.Features.GetFieldDwellInfo()
        if onFieldNow and (bagPct or 0) < 85 then
          local hasLocalMob = (curF ~= nil and readyFields[curF] ~= nil)
          if not hasLocalMob then
            local grace = ((minDwell or 45) > 45) and 45 or 25
            if (dwellSec or 0) < grace then
              mobWake = os.clock() + 2
              return
            end
            local fieldCount = 0
            local hasHighValueMob = false
            local hasQuestMob = false
            local qdNeeds = Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.needs
            local needMobs = qdNeeds and qdNeeds.needMobs
            local MOB_CFG_KEY = {
              Ladybug = "ladybug",
              ["Rhino Beetle"] = "beetle",
              Spider = "spider",
              Mantis = "mantis",
              Scorpion = "scorpion",
              Werewolf = "werewolf",
            }
            for _, fEntry in pairs(readyFields) do
              fieldCount = fieldCount + 1
              if type(fEntry) == "table" and type(fEntry.Mobs) == "table" then
                for _, mType in pairs(fEntry.Mobs) do
                  if mType == "Spider" or mType == "Werewolf" then
                    hasHighValueMob = true
                  end
                  local mk = MOB_CFG_KEY[mType]
                  if mk and needMobs and needMobs[mk] == true then
                    hasQuestMob = true
                  end
                end
              end
            end
            if not hasHighValueMob then
              local batchReady = (fieldCount >= 3) or (hasQuestMob and (fieldCount >= 2 or (dwellSec or 0) >= 90))
              if not batchReady then
                mobWake = os.clock() + 2
                return
              end
            end
          end
        end
      end
      local route = buildMobRoute(ctx, readyFields)
      if route then
        for _, item in ipairs(route) do
          if ctx.cancelled then
            return true
          end
          local kr = Atlas.Features.KillMob(ctx, item)
          if kr == true or kr == "cancelled" then
            return true
          end
        end
        mobWake = os.clock() + 5
        return true
      end
      return
    else
      mobWake = os.clock() + (nextCd or 300)
      return
    end
  end
  Atlas.TaskManager:Add("mobs", task_Mobs, nil, "mobs", { "passive" })
end

function M.registerAntChallenge(Atlas)
  local antWake = nil
  local ANT_CHALLENGE_NAME = "Ant Challenge"
  local ANT_BACK_WALL_POINTS = {}
  for x = 8, 160, 8 do
    ANT_BACK_WALL_POINTS[#ANT_BACK_WALL_POINTS + 1] = Vector3.new(x, 39, 612)
  end
  local ANT_LANE_POINTS = { front = {}, middle = {}, back = {} }
  for x = 20, 160, 20 do
    ANT_LANE_POINTS.front[#ANT_LANE_POINTS.front + 1] = Vector3.new(x, 39, 574)
    ANT_LANE_POINTS.middle[#ANT_LANE_POINTS.middle + 1] = Vector3.new(x, 39, 593)
    ANT_LANE_POINTS.back[#ANT_LANE_POINTS.back + 1] = Vector3.new(x, 39, 612)
  end
  local function isInAntField(minB, maxB)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return false
    end
    local pos = hrp.Position
    if minB and maxB
      and pos.X >= minB.X and pos.X <= maxB.X
      and pos.Y >= minB.Y and pos.Y <= maxB.Y
      and pos.Z >= minB.Z and pos.Z <= maxB.Z then
      return true
    end
    if Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(pos) == "Ant Field" then
      return true
    end
    return false
  end

  Atlas.Features.DoAntChallenge = function(ctx, minB, maxB)
    if Atlas.TaskManager and Atlas.TaskManager.task1 then
      Atlas.TaskManager.task1.name = "antchallenge"
    end
    Atlas.UI.Console.status(nil, "Doing", "Ant Challenge")
    if Atlas.ConnectionManager and Atlas.ConnectionManager.flowers then
      Atlas.ConnectionManager.flowers(true)
    end
    Atlas.Movement.GetFieldAtPos("Ant Field")
    if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprinklers ~= "Ant Field" then
      Atlas.State.Trackers.sprinklers = nil
    end
    local lawnmowerLane = nil
    local combatCfg = Atlas.Config.combat
    local redBrick = BrickColor.new("Really red")
    local toysFolder = workspace:FindFirstChild("Toys")
    local antToy = toysFolder and toysFolder:FindFirstChild(ANT_CHALLENGE_NAME)
    if not antToy then
      return true
    end
    local activeLanes = {}
    local obsFolder = antToy:FindFirstChild("Obstacles")
    if obsFolder then
      Atlas.ConnectionManager:Add("antchallenge", obsFolder.ChildRemoved:Connect(function()
        local okCh, ch = pcall(obsFolder.GetChildren, obsFolder)
        if not okCh or type(ch) ~= "table" or #ch == 0 then
          table.clear(activeLanes)
          lawnmowerLane = nil
        end
      end))
    end
    local wallsFolder = antToy:FindFirstChild("Walls")
    local wallLeft = wallsFolder and wallsFolder:FindFirstChild("WallLeft")
    local wallRight = wallsFolder and wallsFolder:FindFirstChild("WallRight")
    for doorIdx = 1, 3 do
      local laneName = (doorIdx == 1 and "front") or (doorIdx == 2 and "middle") or "back"
      local leftDoor = wallLeft and wallLeft:FindFirstChild("Door" .. doorIdx)
      if leftDoor then
        Atlas.ConnectionManager:Add("left" .. doorIdx, leftDoor:GetPropertyChangedSignal("BrickColor"):Connect(function()
          if leftDoor.BrickColor == redBrick then
            activeLanes[laneName] = os.clock() + 6
            lawnmowerLane = laneName
          end
        end))
      end
      local rightDoor = wallRight and wallRight:FindFirstChild("Door" .. doorIdx)
      if rightDoor then
        Atlas.ConnectionManager:Add("right" .. doorIdx, rightDoor:GetPropertyChangedSignal("BrickColor"):Connect(function()
          if rightDoor.BrickColor == redBrick then
            activeLanes[laneName] = os.clock() + 6
            lawnmowerLane = laneName
          end
        end))
      end
    end

    local function cleanupAntConns()
      for doorIdx = 1, 3 do
        Atlas.ConnectionManager:Cancel("left" .. doorIdx)
        Atlas.ConnectionManager:Cancel("right" .. doorIdx)
      end
      Atlas.ConnectionManager:Cancel("antchallenge")
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprinklers == "Ant Field"
        and not isInAntField(minB, maxB) then
        Atlas.State.Trackers.sprinklers = nil
      end
    end

    local fightOpts = {
      origin = Atlas.State.CurrentFieldPos,
      range = 100,
      loot = true,
      ignoreprio = true,
      onesprinkler = true,
      ignorefield = true,
      nowait = true,
      ignoremask = true,
      ignoremats = true,
      ignoreconvert = true,
      ignoreavoidmobs = true,
      ignorestatus = true,
    }

    local okLoop, loopErr = pcall(function()
      while not ctx.cancelled and isInAntField(minB, maxB) and Atlas.Services.RunService.Heartbeat:Wait() do
        local useStinger = combatCfg.stingers and combatCfg.stingers2 and combatCfg.stingers2[ANT_CHALLENGE_NAME]
        local useStarSaw = combatCfg.starsaw and combatCfg.starsaw2 and combatCfg.starsaw2[ANT_CHALLENGE_NAME]
        if useStinger or useStarSaw then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = useStinger, StarSaw = useStarSaw })
        end
        local avoidMap = {}
        for firePart in pairs(Atlas.State.Trackers.antfire) do
          if firePart and firePart.Parent then
            avoidMap[firePart.Position] = 8
          else
            Atlas.State.Trackers.antfire[firePart] = nil
          end
        end
        for mob in pairs(Atlas.State.Trackers.mob) do
          if not mob or not mob.Parent then
            Atlas.State.Trackers.mob[mob] = nil
          else
            local avoidR = nil
            if string.find(mob.Name, "Giant Ant", 1, true) then
              avoidR = 25
            elseif string.find(mob.Name, "Ant", 1, true) then
              avoidR = 17
            end
            if avoidR then
              local hrp = mob:FindFirstChild("HumanoidRootPart")
              if hrp then
                avoidMap[hrp] = avoidR
              end
            end
          end
        end
        for _, pt in ipairs(ANT_BACK_WALL_POINTS) do
          avoidMap[pt] = 15
        end
        local nowLane = os.clock()
        for lName, expAt in pairs(activeLanes) do
          if expAt <= nowLane then
            activeLanes[lName] = nil
          else
            local lanePts = ANT_LANE_POINTS[lName] or ANT_LANE_POINTS.back
            for _, pt in ipairs(lanePts) do
              avoidMap[pt] = 20
            end
          end
        end
        fightOpts.avoid = avoidMap
        if not Atlas.Features.SetTaskContext("antchallenge", fightOpts) then
          Atlas.Movement.JumpHelper()
        end
      end
    end)
    cleanupAntConns()
    if not okLoop then
      error(loopErr)
    end
    if not (ctx and ctx.cancelled) and isInAntField(minB, maxB) then
      local exitWait = os.clock()
      while not (ctx and ctx.cancelled) and isInAntField(minB, maxB) and (os.clock() - exitWait) < 6.0 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end
    return true
  end

  Atlas.State.Timers.antchallenge = function()
    antWake = nil
    if Atlas.ConnectionManager and Atlas.ConnectionManager.flowers then
      Atlas.ConnectionManager.flowers(Atlas.Config.combat.ant)
    end
    Atlas.TaskManager:Cancel("antchallenge", Atlas.Config.combat.ant, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: antchallenge ===
  local function task_Antchallenge(ctx)
    if antWake and os.clock() < antWake then
      return
    elseif (tonumber(Atlas.Player.BeeCount) or 0) < 20 then
      antWake = os.clock() + 300
      return
    end
    antWake = nil
    local toysFolder = workspace:FindFirstChild("Toys")
    local antToy = toysFolder and toysFolder:FindFirstChild(ANT_CHALLENGE_NAME)
    local busyVal = antToy and antToy:FindFirstChild("Busy")
    local platObj = antToy and antToy:FindFirstChild("Platform")
    if not (antToy and busyVal and platObj) or busyVal.Value then
      antWake = os.clock() + 30
      return
    end
    local stats = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
    local eggsTbl = type(stats) == "table" and type(stats.Eggs) == "table" and stats.Eggs or {}
    local antPasses = eggsTbl.AntPass
    if antPasses and antPasses ~= 0 then
      Atlas.UI.Console.status(nil, "Doing", "Ant Challenge")
      if Atlas.Features.CheckDemonMask(ctx, "Ant Challenge") then
        return true
      elseif Atlas.Movement.WalkTo(ctx, platObj.Position, "Ant Challenge") then
        local waitStart = os.clock()
        local settleSec = (20 < Atlas.Config.vars.tweenspeed and 6) or (10 < Atlas.Config.vars.tweenspeed and 4) or 2
        while not (ctx.cancelled or not (os.clock() - waitStart < settleSec)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if ctx.cancelled then
          return true
        end
        if busyVal.Value then
          antWake = os.clock() + 30
          return
        end
        local triggered = false
        local toysFn = Atlas.Modules and Atlas.Modules.Toys
        if type(toysFn) == "function" then
          local okT = pcall(Atlas.ClientStatCache, toysFn, Atlas.Player.LocalPlayer, antToy)
          if okT then
            triggered = true
          end
        end
        if not triggered then
          local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
          if toyEv and type(toyEv.FireServer) == "function" then
            local okF = pcall(toyEv.FireServer, toyEv, ANT_CHALLENGE_NAME)
            if okF then
              triggered = true
            end
          end
        end
        if not triggered then
          antWake = os.clock() + 30
          return
        end
        local startWait = os.clock()
        while not ctx.cancelled and os.clock() - startWait < 6 and not busyVal.Value do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if not ctx.cancelled and not busyVal.Value then
          antWake = os.clock() + 30
          return
        end
        return true
      else
        if not ctx.cancelled then
          antWake = os.clock() + 30
          return
        end
        return true
      end
    else
      if Atlas.Config.combat.antpass then
        local tickets = eggsTbl.Ticket
        local apDisp = toysFolder:FindFirstChild("Ant Pass Dispenser")
        local apPlat = apDisp and apDisp:FindFirstChild("Platform")
        if tickets and 10 <= tickets and apPlat then
          local toyRes = Atlas.Features.DoToy(ctx, { Name = "Ant Pass Dispenser", Position = apPlat.Position })
          if toyRes == "skip" then
            antWake = os.clock() + 300
            return
          elseif toyRes == "failed" then
            antWake = os.clock() + 45
            return
          elseif toyRes then
            return true
          end
          local pollStart = os.clock()
          local gotPass = false
          while not ctx.cancelled and (os.clock() - pollStart < 4) do
            local updated = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "AntPass" })
            if updated and updated ~= 0 then
              gotPass = true
              break
            end
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          if not ctx.cancelled and not gotPass then
            antWake = os.clock() + 30
            return
          end
          return true
        end
      end
      antWake = os.clock() + 300
    end
  end
  Atlas.TaskManager:Add("antchallenge", task_Antchallenge, nil, "antchallenge")
end

function M.registerStumpSnail(Atlas)
  local snailWake = nil

  local function killStumpSnail(ctx)
    Atlas.UI.Console.status(true, "Killing Stump Snail")
    if Atlas.Features.CheckDemonMask(ctx, "Stump Snail") then
      return true
    end
    Atlas.Movement.GetFieldAtPos("Stump Field")
    if not (Atlas.Player and Atlas.Player.HRP and Atlas.State.CurrentFieldPos) then
      return true
    end
    if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
      return true
    end
    if not (Atlas.Player and Atlas.Player.HRP) then
      return true
    end
    if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Stump Field" then
      local arrived = false
      if Atlas.Config.vars.movement == "Tween" then
        arrived = Atlas.Movement.TweenTo(ctx, Atlas.State.CurrentFieldPos) == true
      else
        arrived = Atlas.Movement.FindPath(ctx, Atlas.State.CurrentFieldPos, "Stump Field") == true
      end
      if not arrived or not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Stump Field" then
        if not ctx.cancelled then
          snailWake = os.clock() + 30
          return
        end
        return true
      end
    end
    local snailModel = Atlas.Features.CombatClock(ctx, "stumpsnail")
    if snailModel then
      clearBossMissingState(Atlas, "snail", "StumpSnail")
      local sHrp = snailModel:FindFirstChild("HumanoidRootPart")
      if sHrp and Atlas.State and Atlas.State.Trackers then
        Atlas.State.Trackers.snailold = { snailModel, sHrp }
      end
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.avoidsnail = true
      end
      local fightOpts = { ignoremask = true, ignoremats = true, ignoreavoidmobs = true }
      while not (ctx.cancelled or not (snailModel.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
        Atlas.Features.SetTaskContext("stumpsnail", fightOpts)
      end
      if ctx.cancelled then
        if isPlayerDead(Atlas) then
          snailWake = os.clock() + bumpBossBackoff("snail")
        end
        return true
      end
      resetBossBackoff("snail")
      if not snailModel.Parent then
        snailWake = computePostKillWake(Atlas, "snail", "StumpSnail")
        table.clear(ctx)
        local lootStart = os.clock()
        local lastTokAt = nil
        local prevTask1 = Atlas.TaskManager and Atlas.TaskManager.task1
        local prevPrio = prevTask1 and prevTask1.priority
        if prevTask1 then
          prevTask1.priority = 0
        end
        local lootOpts = {
          loot = true,
          loot2 = true,
          ignoreflower = true,
          ignoreconvert = true,
          ignoremask = true,
          ignoremats = true,
          ignoreavoidmobs = true,
          ignorestatus = true,
        }
        while not ctx.cancelled and (os.clock() - lootStart) < 18 and Atlas.Services.RunService.Heartbeat:Wait() do
          if isPlayerDead(Atlas) then
            break
          end
          if Atlas.Features.SetTaskContext("stumpsnail", lootOpts) then
            lastTokAt = os.clock()
          end
          if (os.clock() - lootStart) >= 2.0 and lastTokAt and (os.clock() - lastTokAt) > 2.0 then
            break
          end
        end
        if prevTask1 and prevPrio ~= nil then
          prevTask1.priority = prevPrio
        end
        snailWake = computePostKillWake(Atlas, "snail", "StumpSnail")
      end
      return true
    elseif ctx.cancelled then
      return true
    else
      snailWake = handleBossNotFound(Atlas, "snail", "StumpSnail", "Stump Snail")
      return true
    end
  end

  Atlas.State.Timers.snail = function()
    snailWake = nil
    clearBossMissingState(Atlas, "snail", "StumpSnail")
    Atlas.TaskManager:Cancel("stumpsnail", Atlas.Config.combat.snail, Atlas.TaskManager.task1, "cancelled", true)
  end

  -- === Task: stumpsnail ===
  local function task_Stumpsnail(ctx)
    if snailWake and os.clock() < snailWake then
      return
    elseif (tonumber(Atlas.Player.BeeCount) or 0) < 10 then
      snailWake = os.clock() + 300
      return
    end
    snailWake = nil
    local stats = readStatsForBoss(Atlas)
    local snailRem = checkBossCooldownBeforeTravel(Atlas, "StumpSnail", stats)
    if type(snailRem) == "number" and snailRem > 0 then
      snailWake = os.clock() + snailRem
      return
    end
    local okBoss, resBoss = pcall(killStumpSnail, ctx)
    if Atlas.State then
      if Atlas.State._crabPart then
        pcall(function() Atlas.State._crabPart:Destroy() end)
        Atlas.State._crabPart = nil
      end
      if Atlas.State._tbPart then
        pcall(function() Atlas.State._tbPart:Destroy() end)
        Atlas.State._tbPart = nil
      end
    end
    if not okBoss then
      error(resBoss)
    end
    if not snailWake and isPlayerDead(Atlas) then
      snailWake = os.clock() + bumpBossBackoff("snail")
    end
    if resBoss then
      return true
    end
    if not snailWake then
      snailWake = os.clock() + 300
    end
  end
  Atlas.TaskManager:Add("stumpsnail", task_Stumpsnail, nil, "stumpsnail")
end

return M
