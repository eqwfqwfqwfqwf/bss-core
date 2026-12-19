-- ============================================================================
-- Atlas BSS :: core/movement.lua
-- Atlas pathfinding, walking, tweening, glider, jump, cannon, portal, shift-lock & NPC interaction engine
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _toU32 = _RT._toU32
  local _typeof = typeof

  Atlas.State.ConfigName = _R[10]
  Atlas.Data.TokenBlacklist = {
    [3049989742] = true,
    [2011594783] = true,
    [5643986803] = true,
    [4875308344] = true,
    [829528265] = true,
    [795072652] = true,
    [864245956] = true,
    [868450011] = true,
    [7885903578] = true,
    [1514703948] = true,
    [1372471304] = true,
    [9323006085] = false,
    [4236684798] = false,
    [3170736063] = false,
    [6139334907] = false,
    [8990334419] = false,
    [5061301137] = false,
    [1594706926] = false,
    [910593999] = false,
    [5219716515] = true,
    [7275384853] = false,
    [7275387965] = false,
    [1302138298] = false,
    [9994685635] = false,
    [9303608690] = false,
    [2882988685] = false,
    [1488718473] = false,
    [10232524096] = false,
    [8083296460] = false,
    [9626638375] = false,
    [9611135191] = false,
    [1517347550] = false,
    [666001566] = false,
    [529700322] = false,
    [2976803432] = false,
    [5002120900] = true,
    [1602565636] = true,
    [9534071363] = false,
    [5657510298] = false,
    [2411460273] = false,
    [2988382293] = false,
    [1115351441] = false,
    [1553660877] = true,
    [2429240845] = true,
    [2560057194] = true,
    [844665753] = true,
    [8358076996] = true,
    [1101749476] = true,
    [1286119322] = true,
    [9071846031] = true,
    [994324675] = true,
    [674518263] = true,
    [8509392094] = true,
    [10492045434] = true,
    [1980878381] = true,
    [9235524827] = true,
    [10186801292] = true,
    [8264524040] = true,
    [2001801246] = true,
    [3482767494] = true,
    [3329421453] = true,
    [3912670263] = true,
    [10467057934] = true,
    [581077999] = true,
    [9567573721] = true,
    [115729619] = true,
    [1047362715] = true,
    [2529360366] = true,
    [10475314436] = false,
    [8241544048] = false,
    [8549774025] = false,
  }
  _R[247] = 93590827
  _R[1] = _toU32(_R[1] + _R[247])
  Atlas.State.CurrentFieldPart = nil
  Atlas.State.CurrentFieldPos = nil
  Atlas.State.CurrentField = nil
  Atlas.State.CurrentFieldSize = nil
  Atlas.State.FieldTokens = {}
  Atlas.Data.FieldBounds = {}

  local function getRenderStepSignal()
    local rs = Atlas.Services and Atlas.Services.RunService
    if not rs then
      return nil
    end
    return rs.PreRender or rs.Heartbeat
  end

  local function waitRenderStep()
    local sig = getRenderStepSignal()
    if sig and sig.Wait then
      return sig:Wait()
    end
    task.wait(0.016)
    return 0.016
  end

  local function waitHeartbeat()
    local rs = Atlas.Services and Atlas.Services.RunService
    if rs and rs.Heartbeat and rs.Heartbeat.Wait then
      return rs.Heartbeat:Wait()
    end
    task.wait(0.016)
    return 0.016
  end

  -- Safely extracts a Vector3/position from a Vector3, plain coordinate table, or live Roblox Instance.
  local function resolvePosSafe(obj, requireAlive)
    if obj == nil then
      return nil
    end
    local t = type(obj)
    if t == "vector" then
      return obj
    end
    if _typeof and _typeof(obj) == "Vector3" then
      return obj
    end
    if t == "table" then
      if requireAlive and rawget(obj, "_destroyed") == true then
        return nil
      end
      local pos = obj.Position
      if pos ~= nil then
        return pos
      end
      if obj.X ~= nil and obj.Z ~= nil then
        return obj
      end
      return nil
    end
    if t == "userdata" then
      local ok, pos = pcall(function()
        if obj.Parent == nil then
          return nil
        end
        return obj.Position
      end)
      if ok then
        return pos
      end
    end
    return nil
  end

  local ZERO_VEC = Vector3.new(0, 0, 0)
  local _cachedStateHum, _cachedStateFn = nil, nil
  local _cachedMoveHum, _cachedMoveFn = nil, nil

  local function getHumanoidStateSafe(hum)
    if not hum then
      return nil
    end
    local fn
    if type(hum) ~= "table" and hum == _cachedStateHum then
      fn = _cachedStateFn
    else
      local okFn, resFn = pcall(function()
        return hum.GetState
      end)
      fn = (okFn and type(resFn) == "function") and resFn or nil
      if type(hum) ~= "table" then
        _cachedStateHum = hum
        _cachedStateFn = fn
      end
    end
    if fn then
      local okSt, st = pcall(fn, hum)
      if okSt then
        return st
      end
    end
    return nil
  end

  local _antiGlideRayParams = nil
  local _antiGlideRayChar = nil
  local _antiGlideRayBuiltAt = 0
  local _lastGroundedAt = 0

  local function isAntiGlideSafeOnGround(char, hrp, hum)
    if not (char and hrp and hum and hum.Parent and hrp.Parent) then
      return false
    end
    if hum.Health <= 0 or hum.Sit or hum.PlatformStand or hum.Jump then
      return false
    end
    if Atlas.State and (Atlas.State.InTween or (Atlas.State._antiGlideSuspendUntil and os.clock() < Atlas.State._antiGlideSuspendUntil)) then
      return false
    end
    local okAnc, anchored = pcall(function() return hrp.Anchored end)
    if okAnc and anchored == true then
      return false
    end
    if char:FindFirstChild("Glider") ~= nil
      or hrp:FindFirstChild("AlignPosition") ~= nil
      or hrp:FindFirstChildOfClass("BodyVelocity") ~= nil
      or hrp:FindFirstChildOfClass("LinearVelocity") ~= nil then
      return false
    end
    local st = getHumanoidStateSafe(hum)
    if st ~= nil and Enum and Enum.HumanoidStateType then
      local okStMatch = (st == Enum.HumanoidStateType.Running)
        or (st == Enum.HumanoidStateType.RunningNoPhysics)
        or (st == Enum.HumanoidStateType.Landed)
        or (type(st) == "table" and (st.Name == "Running" or st.Name == "RunningNoPhysics" or st.Name == "Landed"))
      if not okStMatch then
        return false
      end
    end
    local okFm, floorMat = pcall(function() return hum.FloorMaterial end)
    local isAir = false
    if okFm and Enum and Enum.Material then
      if floorMat == Enum.Material.Air or (type(floorMat) == "table" and floorMat.Name == "Air") then
        isAir = true
      end
    end
    local now = os.clock()
    if isAir then
      -- 0.12s micro-hop grace for 1-frame flower-seam FloorMaterial flicker (never triggers on real jumps/cannons where |vel.Y| >= 8!)
      local okV, vel = pcall(function() return hrp.AssemblyLinearVelocity end)
      local vy = (okV and vel and tonumber(vel.Y)) or 999
      if (now - _lastGroundedAt) <= 0.12 and math.abs(vy) < 8 then
        return true
      end
      return false
    end
    _lastGroundedAt = now
    return true
  end

  -- Pure horizontal anti-glide velocity solver (preserves Y; kills stop skid, turn drift & wall bounce at high WalkSpeed up to 200)
  Atlas.Movement.ComputeAntiGlideVelocity = function(vel, moveDir, walkSpeed, wallHitDist)
    if not (vel and moveDir) then
      return nil
    end
    local vx, vy, vz = vel.X, vel.Y, vel.Z
    if vx ~= vx or vy ~= vy or vz ~= vz or vx == math.huge or vz == math.huge then
      return nil
    end
    local mx, mz = moveDir.X, moveDir.Z
    if mx ~= mx or mz ~= mz then
      return nil
    end
    local mMagSq = mx * mx + mz * mz
    if mMagSq < 0.0025 then
      if (vx * vx + vz * vz) > 0.01 then
        return Vector3.new(0, vy, 0)
      end
      return nil
    end
    local ws = tonumber(walkSpeed) or 16
    if ws ~= ws or ws < 0 then
      return nil
    end
    local invM = 1 / math.sqrt(mMagSq)
    local dx, dz = mx * invM, mz * invM
    local targetSpeed = ws
    if type(wallHitDist) == "number" and wallHitDist == wallHitDist and wallHitDist >= 0 then
      targetSpeed = math.min(ws, math.max(12, (wallHitDist - 1.5) * 20))
    end
    local tx, tz = dx * targetSpeed, dz * targetSpeed
    local errX, errZ = tx - vx, tz - vz
    if (errX * errX + errZ * errZ) < 0.04 then
      return nil
    end
    return Vector3.new(tx, vy, tz)
  end

  -- Pure arrival-braking speed curve for token & entity pickups at high WalkSpeed (>60).
  -- Keeps full cruise speed across the field and decelerates smoothly in the final approach zone
  -- so high WalkSpeed (up to 200) does not tunnel past the ~3.5-stud pickup hitbox on a 20Hz server tick.
  Atlas.Movement.ComputeTokenApproachSpeed = function(dist, walkSpeed, opts)
    local ws = tonumber(walkSpeed)
    local d = tonumber(dist)
    if not ws or not d or ws ~= ws or d ~= d or ws <= 60 or d < 0 then
      return nil
    end
    local early = type(opts) == "table" and opts.earlyBrake == true
    local brakeDist = early and math.clamp(ws * 0.11, 7.0, 20.0) or math.clamp(ws * 0.085, 5.5, 14.0)
    if d >= brakeDist then
      return nil
    end
    if early and d < 4.5 then
      return math.clamp(d * 8.5, 24, ws)
    end
    return math.clamp(d * 9.5, early and 24 or 28, ws)
  end

  local _tokenBrakeSpeed = nil

  Atlas.Movement.SetHazardCanTouch = function(canTouch)
    pcall(function()
      local decos = workspace:FindFirstChild("Decorations")
      local hall = decos and decos:FindFirstChild("Diamond Mask Hall")
      if hall then
        for _, item in ipairs(hall:GetChildren()) do
          if item:FindFirstChild("TouchInterest") then
            item.CanTouch = canTouch
          end
        end
      end
      local retro = workspace:FindFirstChild("RetroEvent")
      local portal = retro and retro:FindFirstChild("RetroChallengePortal")
      local trig = portal and portal:FindFirstChild("Trigger")
      if trig then
        trig.CanTouch = canTouch
      end
      local zone30 = decos and decos:FindFirstChild("30BeeZone")
      local pit = zone30 and zone30:FindFirstChild("Pit")
      if pit then
        pit.CanTouch = canTouch
      end
    end)
  end

  local function buildAntiGlideRayParams(char)
    local okRp, rp = pcall(RaycastParams.new)
    if not (okRp and rp) then
      return nil
    end
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local excl = {}
    if char then
      table.insert(excl, char)
    end
    if workspace and type(workspace.FindFirstChild) == "function" then
      for _, fName in ipairs({ "Monsters", "Particles", "Collectibles" }) do
        local fObj = workspace:FindFirstChild(fName)
        if fObj then
          table.insert(excl, fObj)
        end
      end
    end
    if Atlas.Services and Atlas.Services.Players and type(Atlas.Services.Players.GetPlayers) == "function" then
      local okPl, plrs = pcall(Atlas.Services.Players.GetPlayers, Atlas.Services.Players)
      if okPl and type(plrs) == "table" then
        for _, pl in ipairs(plrs) do
          if pl and pl.Character and pl.Character ~= char then
            table.insert(excl, pl.Character)
          end
        end
      end
    end
    rp.FilterDescendantsInstances = excl
    pcall(function() rp.RespectCanCollide = true end)
    rp.IgnoreWater = true
    _antiGlideRayParams = rp
    _antiGlideRayChar = char
    _antiGlideRayBuiltAt = os.clock()
    if Atlas.State then
      Atlas.State._antiGlideRayParams = rp
    end
    return rp
  end

  local function stepAntiGlide()
    local varsCfg = Atlas.Config and Atlas.Config.vars
    if not (varsCfg and varsCfg.antiglide) then
      return
    end
    if not (Atlas.State and Atlas.State.IsRunning) then
      return
    end
    local char = Atlas.Player and Atlas.Player.Character
    local hrp = Atlas.Player and Atlas.Player.HRP
    local hum = Atlas.Player and Atlas.Player.Humanoid
    if not isAntiGlideSafeOnGround(char, hrp, hum) then
      return
    end
    local okV, vel = pcall(function() return hrp.AssemblyLinearVelocity end)
    if not okV or not vel or (vel.Y and vel.Y > 25) then
      return
    end
    -- Synchronous desired MoveDirection from SafeMove (<0.08s) eliminates 1-frame stale Humanoid.MoveDirection relaunch
    local moveDir = nil
    if Atlas.State and Atlas.State._desiredMoveDir ~= nil and (os.clock() - (Atlas.State._desiredMoveDirAt or 0)) < 0.08 then
      moveDir = Atlas.State._desiredMoveDir
    else
      local okM, humDir = pcall(function() return hum.MoveDirection end)
      if okM and humDir then
        moveDir = humDir
      end
    end
    if not moveDir then
      return
    end
    local ws = tonumber(hum.WalkSpeed) or 16
    local effWs = ws
    local brakeCap = (Atlas.State and Atlas.State._tokenBrakeSpeed) or _tokenBrakeSpeed
    if type(brakeCap) == "number" and brakeCap > 0 and brakeCap < effWs then
      effWs = brakeCap
    end
    local wallDist = nil
    local mx, mz = moveDir.X, moveDir.Z
    local mMagSq = mx * mx + mz * mz
    if mMagSq >= 0.0025 and effWs > 55 and workspace and type(workspace.Raycast) == "function" then
      local invM = 1 / math.sqrt(mMagSq)
      local lookDist = math.clamp(effWs * 0.045, 2.5, 7.5)
      if _antiGlideRayChar ~= char or not _antiGlideRayParams or (os.clock() - _antiGlideRayBuiltAt) > 5 then
        buildAntiGlideRayParams(char)
      end
      if _antiGlideRayParams then
        local okRay, hit = pcall(workspace.Raycast, workspace, hrp.Position, Vector3.new(mx * invM * lookDist, 0, mz * invM * lookDist), _antiGlideRayParams)
        if okRay and hit and hit.Instance then
          local okCol, canCol = pcall(function() return hit.Instance.CanCollide end)
          if okCol and canCol == true then
            wallDist = hit.Distance
          end
        end
      end
    end
    local newVel = Atlas.Movement.ComputeAntiGlideVelocity(vel, moveDir, effWs, wallDist)
    if newVel then
      pcall(function()
        hrp.AssemblyLinearVelocity = newVel
      end)
    end
  end

  Atlas.Movement.SetAntiGlide = function(enabled)
    if not (Atlas.ConnectionManager and Atlas.Services and Atlas.Services.RunService) then
      return
    end
    local rs = Atlas.Services.RunService
    if enabled then
      if not Atlas.ConnectionManager:Get("antiglide") then
        -- Per Roblox Engine API docs: PreSimulation fires BEFORE physics solver (zero 1-frame skid!)
        local primarySig = (rs.PreSimulation and type(rs.PreSimulation.Connect) == "function") and rs.PreSimulation or rs.Heartbeat
        Atlas.ConnectionManager:Add("antiglide", primarySig:Connect(stepAntiGlide))
      end
      if rs.PreSimulation and rs.Heartbeat and rs.PreSimulation ~= rs.Heartbeat and not Atlas.ConnectionManager:Get("antiglide_hb") then
        Atlas.ConnectionManager:Add("antiglide_hb", rs.Heartbeat:Connect(stepAntiGlide))
      end
    else
      Atlas.ConnectionManager:Cancel("antiglide")
      Atlas.ConnectionManager:Cancel("antiglide_hb")
      if Atlas.State then
        Atlas.State._desiredMoveDir = nil
        Atlas.State._desiredMoveDirAt = nil
      end
    end
  end

  Atlas.Movement.SafeUnit = function(vec)
    if not vec then
      return ZERO_VEC
    end
    local mag = vec.Magnitude
    if mag ~= mag or mag == math.huge or mag < 1e-4 then
      return ZERO_VEC
    end
    return vec / mag
  end

  Atlas.Movement.SafeMove = function(dx, dz)
    local hum = Atlas.Player and Atlas.Player.Humanoid
    if not hum or not hum.Parent or hum.Health <= 0 then
      return false
    end
    local moveFn
    if type(hum) ~= "table" and hum == _cachedMoveHum then
      moveFn = _cachedMoveFn
    else
      local okFn, resFn = pcall(function()
        return hum.Move
      end)
      moveFn = (okFn and type(resFn) == "function") and resFn or nil
      if type(hum) ~= "table" then
        _cachedMoveHum = hum
        _cachedMoveFn = moveFn
      end
    end
    if not moveFn then
      return false
    end
    local function dampStopVelocity()
      if Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.antiglide then
        local ch = Atlas.Player and Atlas.Player.Character
        local hrpNow = Atlas.Player and Atlas.Player.HRP
        if isAntiGlideSafeOnGround(ch, hrpNow, hum) then
          local okV, curV = pcall(function() return hrpNow.AssemblyLinearVelocity end)
          if okV and curV and type(curV.X) == "number" and type(curV.Y) == "number" and type(curV.Z) == "number" and curV.Y <= 25 and (curV.X * curV.X + curV.Z * curV.Z) > 0.01 then
            pcall(function() hrpNow.AssemblyLinearVelocity = Vector3.new(0, curV.Y, 0) end)
          end
        end
      end
    end
    if type(dx) ~= "number" or type(dz) ~= "number" then
      if Atlas.State then
        Atlas.State._desiredMoveDir = ZERO_VEC
        Atlas.State._desiredMoveDirAt = os.clock()
      end
      pcall(moveFn, hum, ZERO_VEC, false)
      dampStopVelocity()
      return true
    end
    local dSq = dx * dx + dz * dz
    if dSq ~= dSq or dSq == math.huge or dSq < 1e-4 then
      if Atlas.State then
        Atlas.State._desiredMoveDir = ZERO_VEC
        Atlas.State._desiredMoveDirAt = os.clock()
      end
      pcall(moveFn, hum, ZERO_VEC, false)
      dampStopVelocity()
      return true
    end
    local inv = 1 / math.sqrt(dSq)
    local dirVec = Vector3.new(dx * inv, 0, dz * inv)
    if Atlas.State then
      Atlas.State._desiredMoveDir = dirVec
      Atlas.State._desiredMoveDirAt = os.clock()
    end
    pcall(moveFn, hum, dirVec, false)
    return true
  end

  Atlas.Movement.MathHelper = function(p1, p2)
    if not (Atlas.Player and Atlas.Player.HRP and p1 and type(p2) == "table") then
      return
    end
    local pos = Atlas.Player.HRP.Position
    local sx, sy, sz = pos.X, pos.Y, pos.Z
    local tx, tz = p1.X, p1.Z
    local vx, vz = tx - sx, tz - sz
    local segLenSq = vx * vx + vz * vz
    local hasSeg = (segLenSq == segLenSq and segLenSq ~= math.huge and segLenSq >= 1e-4)
    for k, v in pairs(p2) do
      if type(v) == "number" and v > 0 and v == v then
        local pos2 = resolvePosSafe(k, false)
        if pos2 and math.abs(sy - pos2.Y) < 28 then
          local ox, oz = pos2.X, pos2.Z
          local rSq = v * v
          -- Endpoint check (2D XZ so jumping above a vertical spike never fools the check)
          local edx, edz = tx - ox, tz - oz
          if edx * edx + edz * edz < rSq then
            return true
          end
          if hasSeg then
            local t = math.clamp(((ox - sx) * vx + (oz - sz) * vz) / segLenSq, 0, 1)
            local cx, cz = sx + vx * t, sz + vz * t
            local cdx, cdz = cx - ox, cz - oz
            if cdx * cdx + cdz * cdz < rSq then
              local sdx, sdz = sx - ox, sz - oz
              local startDistSq = sdx * sdx + sdz * sdz
              -- Block if starting outside, OR if starting inside and moving deeper/across (t > 0.05) instead of straight out
              if startDistSq >= rSq or t > 0.05 then
                return true
              end
            end
          end
        end
      end
    end
    return
  end

  local _evadeAngles = {}
  for _ai = 0, 15 do
    local _a = (_ai / 16) * (math.pi * 2)
    _evadeAngles[_ai + 1] = { math.cos(_a), math.sin(_a) }
  end
  local _evadeRadii = { 10, 14, 19 }

  Atlas.Movement.EvadeAvoidZones = function(ctx, avoidMap)
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive() and Atlas.Player.HRP) then
      return false
    end
    local aMap = avoidMap or (ctx and ctx.avoid) or (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.avoid)
    if type(aMap) ~= "table" or next(aMap) == nil then
      return false
    end

    local function collectHazards(hrpPos)
      local list = {}
      local inDanger = false
      local hx, hy, hz = hrpPos.X, hrpPos.Y, hrpPos.Z
      for k, v in pairs(aMap) do
        if type(v) == "number" and v > 0 and v == v then
          local p = resolvePosSafe(k, false)
          if p and math.abs(hy - p.Y) < 28 then
            local dx, dz = hx - p.X, hz - p.Z
            local dSq = dx * dx + dz * dz
            local triggerR = v + 1.0
            if dSq < triggerR * triggerR then
              inDanger = true
            end
            table.insert(list, { x = p.X, z = p.Z, r = v })
          end
        end
      end
      return list, inDanger
    end

    local hrp0 = Atlas.Player.HRP.Position
    local hazards, inDanger = collectHazards(hrp0)
    if not inDanger or #hazards == 0 then
      return false
    end

    -- Only clamp escape targets to CurrentField bounds if the player is actually in/near CurrentField
    local fPos = Atlas.State and Atlas.State.CurrentFieldPos
    local fSize = Atlas.State and Atlas.State.CurrentFieldSize
    local minX, maxX, minZ, maxZ
    if fPos and fSize then
      local hx = math.max((fSize.X or 20) * 0.5 - 2, 2)
      local hz = math.max((fSize.Z or 20) * 0.5 - 2, 2)
      if math.abs(hrp0.Y - fPos.Y) < 35
        and math.abs(hrp0.X - fPos.X) <= hx + 15
        and math.abs(hrp0.Z - fPos.Z) <= hz + 15 then
        minX, maxX = fPos.X - hx, fPos.X + hx
        minZ, maxZ = fPos.Z - hz, fPos.Z + hz
      end
    end

    local function clampField(x, z)
      if minX then
        return math.clamp(x, minX, maxX), math.clamp(z, minZ, maxZ)
      end
      return x, z
    end

    local function minClearance(tx, tz, hzList)
      local mc = math.huge
      for _, h in ipairs(hzList) do
        local dx, dz = tx - h.x, tz - h.z
        local d = math.sqrt(dx * dx + dz * dz) - h.r
        if d < mc then mc = d end
      end
      return mc
    end

    local function segHitsHazard(sx, sz, tx, tz, hzList)
      local vx, vz = tx - sx, tz - sz
      local lenSq = vx * vx + vz * vz
      if lenSq < 1e-4 then return false end
      for _, h in ipairs(hzList) do
        local t = math.clamp(((h.x - sx) * vx + (h.z - sz) * vz) / lenSq, 0, 1)
        local cx, cz = sx + vx * t, sz + vz * t
        local cdx, cdz = cx - h.x, cz - h.z
        local rSq = h.r * h.r
        if cdx * cdx + cdz * cdz < rSq then
          local sdx, sdz = sx - h.x, sz - h.z
          if sdx * sdx + sdz * sdz >= rSq or t > 0.1 then
            return true
          end
        end
      end
      return false
    end

    local function pickEscape(curPos, hzList)
      local sx, sz = curPos.X, curPos.Z
      local orig = ctx and ctx.origin
      local bestX, bestZ, bestScore = nil, nil, -math.huge

      local function evalCand(cx, cz)
        cx, cz = clampField(cx, cz)
        local mdx, mdz = cx - sx, cz - sz
        local moveD = math.sqrt(mdx * mdx + mdz * mdz)
        if moveD < 2.0 then return end
        local clear = minClearance(cx, cz, hzList)
        local segBad = segHitsHazard(sx, sz, cx, cz, hzList)
        local origPen = 0
        if orig then
          local odx, odz = cx - orig.X, cz - orig.Z
          origPen = math.sqrt(odx * odx + odz * odz) * 0.08
        end
        local score
        if clear >= 1.5 and not segBad then
          score = 10000 - moveD * 2.0 - origPen + math.min(clear, 6) * 0.5
        elseif clear >= 0.5 then
          score = 5000 + math.min(clear, 6) * 20 - moveD - (segBad and 200 or 0) - origPen
        else
          score = clear * 100 - moveD * 0.2 - (segBad and 50 or 0)
        end
        if score > bestScore then
          bestScore = score
          bestX, bestZ = cx, cz
        end
      end

      -- Repulsion vector directly away from all nearby hazards
      local rx, rz = 0, 0
      for _, h in ipairs(hzList) do
        local dx, dz = sx - h.x, sz - h.z
        local d = math.sqrt(dx * dx + dz * dz)
        if d < h.r + 10 then
          if d < 0.1 then dx, dz, d = 1, 0, 1 end
          local w = (h.r + 10 - d) / d
          rx = rx + dx * w
          rz = rz + dz * w
        end
      end
      local rMag = math.sqrt(rx * rx + rz * rz)
      if rMag > 0.01 then
        rx, rz = rx / rMag, rz / rMag
        evalCand(sx + rx * 12, sz + rz * 12)
        evalCand(sx + rx * 16, sz + rz * 16)
      end

      for _, rad in ipairs(_evadeRadii) do
        for _, dir in ipairs(_evadeAngles) do
          evalCand(sx + dir[1] * rad, sz + dir[2] * rad)
        end
      end
      return bestX, bestZ
    end

    local tx, tz = pickEscape(hrp0, hazards)
    if not tx then
      return false
    end

    local startT = os.clock()
    local prevEv = ctx and ctx._evadingAvoid
    if ctx then ctx._evadingAvoid = true end
    while os.clock() - startT < 1.1 do
      if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive() and Atlas.Player.HRP) then
        break
      end
      if ctx and ctx.cancelled then
        break
      end
      local cur = Atlas.Player.HRP.Position
      local liveHz, stillDanger = collectHazards(cur)
      if not stillDanger then
        break
      end
      -- If a new spike landed on our escape target mid-sprint, immediately re-pick
      if minClearance(tx, tz, liveHz) < 0.5 then
        local ntx, ntz = pickEscape(cur, liveHz)
        if ntx then tx, tz = ntx, ntz end
      end
      local dx, dz = tx - cur.X, tz - cur.Z
      if dx * dx + dz * dz <= 4.0 and minClearance(cur.X, cur.Z, liveHz) >= 0.5 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    if ctx and ctx.cancelled then
      Atlas.Movement.SafeMove(0, 0)
    end
    if ctx then ctx._evadingAvoid = prevEv end
    return true
  end

  local FIELD_SIZE_PAD = {
    ["Ant Field"] = { 6, 14 },
    ["Bamboo Field"] = { -6, -8 },
    ["Stump Field"] = { -20, -20 },
    ["Clover Field"] = { -5, -5 },
    ["Coconut Field"] = { -5, -5 },
    ["Dandelion Field"] = { -5, -5 },
    ["Mountain Top Field"] = { -5, -5 },
    ["Mushroom Field"] = { -5, -5 },
    ["Pine Tree Forest"] = { -5, -5 },
    ["Pineapple Patch"] = { -5, -5 },
    ["Pumpkin Patch"] = { -5, -5 },
    ["Rose Field"] = { -5, -5 },
    ["Spider Field"] = { -5, -5 },
    ["Strawberry Field"] = { -5, -5 },
    ["Sunflower Field"] = { -5, -5 },
  }

  Atlas.Movement.GetFieldAtPos = function(p1, p2)
    if type(p1) ~= "string" then
      return
    end
    local fz = workspace and (workspace:FindFirstChild("FlowerZones") or (type(workspace) == "table" and workspace.FlowerZones or nil))
    local part = fz and fz:FindFirstChild(p1)
    if not part then
      return
    end
    Atlas.State.CurrentFieldPart = part
    Atlas.State.CurrentFieldPos = part.Position
    Atlas.State.CurrentField = p1
    if Atlas.Features and Atlas.Features.EnsureFieldTracked then
      pcall(Atlas.Features.EnsureFieldTracked, p1)
    end
    local sx = part.Size.X
    local sz = part.Size.Z
    local pad = FIELD_SIZE_PAD[p1]
    if pad then
      sx = sx + pad[1]
      sz = sz + pad[2]
    end
    Atlas.State.CurrentFieldSize = Vector3.new(math.max(1, sx - 5), 0, math.max(1, sz - 5))
    if p2 and Atlas.Net and Atlas.Net.MainSocket and Atlas.State.Gates and Atlas.State.Gates.followed then
      Atlas.State.SyncCounter = (Atlas.State.SyncCounter or 0) + 1
      local fieldName = p1
      Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
        local sock = Atlas.Net and Atlas.Net.MainSocket
        if sock and sock.Send then
          pcall(function()
            sock:Send(Atlas.Services.HttpService:JSONEncode({ type = "farm_field", field = fieldName }))
          end)
        end
      end)
    end
  end

  Atlas.Movement.RawHelper = function(pos)
    if not pos or type(Atlas.Data.FieldBounds) ~= "table" then
      return nil
    end
    local px, py, pz = pos.X, pos.Y, pos.Z
    for _, b in ipairs(Atlas.Data.FieldBounds) do
      if px >= b.min.X and px <= b.max.X
        and py >= b.min.Y and py <= b.max.Y
        and pz >= b.min.Z and pz <= b.max.Z then
        return b.name
      end
    end
    return nil
  end

  Atlas.Movement.DeployGlider = function(ctx)
    local startT = os.clock()
    while os.clock() - startT < 4 do
      if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        return
      end
      if ctx and ctx.cancelled then
        return
      end
      local hum = Atlas.Player.Humanoid
      local char = Atlas.Player.Character
      local airborne = hum.Jump
      if not airborne then
        local st = getHumanoidStateSafe(hum)
        airborne = (st == Enum.HumanoidStateType.Freefall)
          or (char and char:FindFirstChild("Glider") ~= nil)
      end
      if not airborne then
        return
      end
      waitHeartbeat()
    end
  end

  Atlas.Movement.JumpHelper = function()
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    local uis = Atlas.Services and Atlas.Services.UserInputService
    local disabled = {}
    if uis and uis.JumpRequest then
      for _, conn in ipairs(Atlas.Runtime.getConnections(uis.JumpRequest)) do
        local okEn, isEn = pcall(function() return conn.Enabled end)
        if not (okEn and isEn == false) then
          local okDis = pcall(function() conn:Disable() end)
          if okDis then
            table.insert(disabled, conn)
          end
        end
      end
    end
    if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Parent then
      Atlas.Player.Humanoid.Jump = true
    end
    for _, conn in ipairs(disabled) do
      pcall(function() conn:Enable() end)
    end
  end

  Atlas.Movement.ShiftLockHelper = function(p1, ctx)
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if not uis or (uis.TouchEnabled and not uis.KeyboardEnabled) then
      return
    end
    if p1 == (uis.MouseBehavior == Enum.MouseBehavior.LockCenter) then
      return
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
    if not pg then
      return
    end
    local function fireLockButton(ctrlGui, slBtn)
      local lbl = nil
      if ctrlGui then
        local blc = ctrlGui:FindFirstChild("BottomLeftControl")
        lbl = blc and blc:FindFirstChild("MouseLockLabel")
      end
      if not lbl and slBtn then
        lbl = slBtn:FindFirstChild("MouseLockLabel")
      end
      if lbl then
        local okSig, sig = pcall(function() return lbl.MouseButton1Click end)
        if okSig and sig then
          pcall(Atlas.ClientStatCache, Atlas.Runtime.fireSignal, sig)
        end
      end
    end
    local shiftLockButton = pg:FindFirstChild("ShiftLockButton")
    local controlGui = pg:FindFirstChild("ControlGui")
    if not controlGui and not shiftLockButton then
      pcall(function()
        UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
      end)
      local startT = os.clock()
      while not controlGui and not shiftLockButton and (os.clock() - startT) < 1 do
        if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
          return true
        end
        if ctx and ctx.cancelled then
          return true
        end
        controlGui = pg:FindFirstChild("ControlGui")
        shiftLockButton = pg:FindFirstChild("ShiftLockButton")
        waitHeartbeat()
      end
    end
    fireLockButton(controlGui, shiftLockButton)
  end

  Atlas.Data.NavPositions = nil
  Atlas.Data.NavNodes = nil
  Atlas.Data.NavJumpNodes = nil
  Atlas.Movement.SpecialActions = {}
  Atlas.Data.Locations = {
    ["20BeeGate"] = { 0.6, 5 },
    ["Badge Guild"] = { 0.95, 4.7 },
    ["Bamboo Field"] = { 1.25, 2 },
    ["Blue Flower Field"] = { 0.7, 3.3 },
    ["Blue HQ"] = { 0.4, 4.4 },
    ["Brown Bear"] = { 1.4, 6 },
    ["Cactus Field"] = { 0.95, 2.7 },
    ["Clover Field"] = { 0.5, 4 },
    ["Honey Bee"] = { 1.15, 6 },
    ["Spider Field"] = { 0.9, 0.3 },
    ["Star Hall"] = { 0.75, 4.15 },
    ["Strawberry Field"] = { 0.7, 1.8 },
    ["Stump Field"] = { 1.85, 5.4 },
    ["Pineapple Patch"] = { 1.85, 3 },
    ["Pine Tree Forest"] = { 0.925, 5 },
    ["Polar Bear"] = { 1.2, 1.4 },
    ["Pumpkin Patch"] = { 0.95, 3.5 },
    ["Rose Field"] = { 0.55, 3 },
    ["Treat Dispenser"] = { 1.6, 2.3 },
    ["Mythic Meteor Shower"] = { 0.95, 6 },
  }
  Atlas.Data.Shops = {
    BlueHQ = Vector3.new(282, 5, 83),
    RedHQ = Vector3.new(-325, 21, 197),
    GummyBearShop = Vector3.new(273, 25270, -785),
    DiamondMaskShop = Vector3.new(-337, 132, -390),
    LavaShop = Vector3.new(298, 26, 272),
    ["Petal Shop"] = Vector3.new(-500, 50, 450),
    EventShop = Vector3.new(-230, 16, 400),
    BasicShop = Vector3.new(77, 5, 293),
    ProShop = Vector3.new(165, 69, -155),
    Mountaintop = Vector3.new(-19, 177, -160),
    CoconutShop = Vector3.new(-140, 72, 500),
    DapperBeequipShop = Vector3.new(504, 139, -366),
    DapperPlanterShop = Vector3.new(540, 139, -325),
    BadgeBearersGuild = Vector3.new(-390, 69, -25),
    MasterRoomShop = Vector3.new(-487, 70, 1),
    DigitalBeeShop = Vector3.new(-473, 61, 111),
    RoyalJellyShop = Vector3.new(-298, 52, 68),
    BasicEggShop = Vector3.new(-140, 2, 240),
    TreatShop = Vector3.new(-230, 5, 89),
  }

  Atlas.Movement.DistHelper = function(p1, p2, p3, p4)
    if p1[p2] then
      p1[p2][p3] = ""
    end
    if p4 and p1[p3] then
      p1[p3][p2] = ""
    end
  end

  Atlas.Movement.PathGrid = function(avoidMap)
    local fPos = Atlas.State and Atlas.State.CurrentFieldPos
    local fSize = Atlas.State and Atlas.State.CurrentFieldSize
    if not fPos or not fSize then
      return {}, {}
    end

    local positions = {}
    local edges = {}
    local borderNodes = {}

    local xInset = (fSize.X > 3) and 1.5 or 0
    local zInset = (fSize.Z > 3) and 1.5 or 0
    local minX = fPos.X - fSize.X / 2 + xInset
    local maxX = fPos.X + fSize.X / 2 - xInset
    local minZ = fPos.Z - fSize.Z / 2 + zInset
    local maxZ = fPos.Z + fSize.Z / 2 - zInset

    local y = math.floor(fPos.Y - fSize.Y / 2 + 1)
    local cols = math.max(0, math.floor((maxX - minX) / 3))
    local rows = math.max(0, math.floor((maxZ - minZ) / 3))
    local startX = fPos.X - cols * 3 / 2
    local startZ = fPos.Z - rows * 3 / 2

    local grid = {}
    local nextId = 1
    for ix = 0, cols do
      local gx = math.floor(startX + 3 * ix)
      local rowTbl = {}
      local onEdgeX = (ix == 0 or ix == cols)
      for iz = 0, rows do
        local id = nextId
        nextId = nextId + 1
        positions[id] = Vector3.new(gx, y, math.floor(startZ + 3 * iz))
        edges[id] = {}
        if onEdgeX or iz == 0 or iz == rows then
          table.insert(borderNodes, id)
        end
        rowTbl[iz + 1] = id
      end
      grid[ix + 1] = rowTbl
    end

    local distHelper = Atlas.Movement.DistHelper
    for i, rowTbl in ipairs(grid) do
      local nextRow = grid[i + 1]
      local prevRow = grid[i - 1]
      for j, nodeId in ipairs(rowTbl) do
        local east = nextRow and nextRow[j]
        local south = rowTbl[j + 1]
        local southEast = nextRow and nextRow[j + 1]
        local southWest = prevRow and prevRow[j + 1]
        if east then distHelper(edges, nodeId, east, true) end
        if south then distHelper(edges, nodeId, south, true) end
        if southEast then distHelper(edges, nodeId, southEast, true) end
        if southWest then distHelper(edges, nodeId, southWest, true) end
      end
    end

    -- Prune isolated nodes (e.g. 1x1 degenerate grid)
    for _, rowTbl in ipairs(grid) do
      for _, nodeId in ipairs(rowTbl) do
        if next(edges[nodeId]) == nil then
          positions[nodeId] = nil
          edges[nodeId] = nil
          local bIdx = table.find(borderNodes, nodeId)
          if bIdx then
            table.remove(borderNodes, bIdx)
          end
        end
      end
    end

    -- Connect nearby border nodes within 6 studs (squared distance < 36)
    for _, a in ipairs(borderNodes) do
      local pa = positions[a]
      local ea = edges[a]
      if pa and ea then
        for _, b in ipairs(borderNodes) do
          if b ~= a and not ea[b] then
            local pb = positions[b]
            if pb then
              local dx, dy, dz = pb.X - pa.X, pb.Y - pa.Y, pb.Z - pa.Z
              if dx * dx + dy * dy + dz * dz < 36 then
                distHelper(edges, a, b, true)
              end
            end
          end
        end
      end
    end

    -- Remove nodes covered by active avoid hazards (2D XZ with 28-stud vertical band so elevated spikes still prune ground nodes)
    if type(avoidMap) == "table" then
      for k, radius in pairs(avoidMap) do
        if type(radius) == "number" and radius > 0 and radius == radius then
          local hPos = resolvePosSafe(k, false)
          if hPos then
            local hx, hy, hz = hPos.X, hPos.Y, hPos.Z
            local rSq = radius * radius
            local toRemove = nil
            for nodeId, nPos in pairs(positions) do
              if math.abs(hy - nPos.Y) < 28 then
                local dx, dz = hx - nPos.X, hz - nPos.Z
                if dx * dx + dz * dz < rSq then
                  if not toRemove then toRemove = {} end
                  table.insert(toRemove, nodeId)
                end
              end
            end
            if toRemove then
              for _, nodeId in ipairs(toRemove) do
                local nbrs = edges[nodeId]
                if nbrs then
                  for nbr in pairs(nbrs) do
                    if edges[nbr] then
                      edges[nbr][nodeId] = nil
                    end
                  end
                end
                positions[nodeId] = nil
                edges[nodeId] = nil
              end
            end
          end
        end
      end
    end

    return positions, edges
  end

  local CANNON_DISCOVER_REQ = {
    ["Slingshot"] = 8,
    ["Yellow Cannon"] = 12,
    ["Blue Cannon"] = 16,
    ["Red Cannon"] = 25,
  }
  local PORTAL_TOYS = {
    ["Blue Portal"] = true,
    ["Red Portal"] = true,
  }
  local CANNON_EDGE_TO_TOY = {
    Slingshot = "Slingshot",
    YellowCannon = "Yellow Cannon",
    BlueCannon = "Blue Cannon",
    ["Mountain Top Field"] = "Red Cannon",
    BluePortal = "Blue Portal",
    RedPortal = "Red Portal",
  }
  local _lockedCannons = {}
  local _unlockedCannons = {}
  Atlas.Movement.ClearCannonLocks = function()
    _lockedCannons = {}
    _unlockedCannons = {}
  end
  Atlas.Movement.CanUseCannon = function(toyName, statsOpt, bypassCache)
    if type(toyName) ~= "string" then
      return true
    end
    local reqAmt = CANNON_DISCOVER_REQ[toyName]
    local isPortal = PORTAL_TOYS[toyName]
    if not reqAmt and not isPortal then
      return true
    end
    local nowT = os.clock()
    local skipCache = (bypassCache == true)
    if not skipCache then
      local lockUntil = _lockedCannons[toyName]
      if lockUntil and nowT < lockUntil then
        return false
      end
      local unlockUntil = _unlockedCannons[toyName]
      if unlockUntil and nowT < unlockUntil then
        return true
      end
    end
    local stats = statsOpt
    if type(stats) ~= "table" and Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Get) == "function" then
      local okS, resS = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okS and type(resS) == "table" then
        stats = resS
      end
    end
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local toyObj = toysFolder and toysFolder:FindFirstChild(toyName)
    if toyObj then
      local reqMod = toyObj:FindFirstChild("Requirements")
      if reqMod and type(stats) == "table" and Atlas.Modules and type(Atlas.Modules.StatReqs) == "function" then
        local okReq, reqTbl = pcall(require, reqMod)
        if okReq and type(reqTbl) == "table" and type(reqTbl[1]) == "table" and type(reqTbl[1].Type) == "string" then
          local okChk, met = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, reqTbl)
          if okChk and type(met) == "boolean" then
            if not skipCache then
              if met then
                _unlockedCannons[toyName] = os.clock() + 30
              else
                _lockedCannons[toyName] = os.clock() + 10
              end
            end
            return met
          end
        end
      end
      if Atlas.GameModules and type(Atlas.GameModules.ToyButtonText) == "function" and Atlas.Player and Atlas.Player.LocalPlayer then
        local okT, bTxt, bCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
        if okT and bCol == "Red" and type(bTxt) == "string" then
          local low = string.lower(bTxt)
          if string.find(low, "discover", 1, true) or string.find(low, "require", 1, true) or string.find(low, "unlock", 1, true) then
            if not skipCache then
              _lockedCannons[toyName] = os.clock() + 30
              _unlockedCannons[toyName] = nil
            end
            return false
          end
        end
      end
    end
    if reqAmt then
      if type(stats) == "table" and type(stats.DiscoveredBees) == "table" and next(stats.DiscoveredBees) ~= nil then
        local discSet = {}
        for dk, dv in pairs(stats.DiscoveredBees) do
          if type(dk) == "string" and dv then
            discSet[dk] = true
          elseif type(dk) == "number" and type(dv) == "string" then
            discSet[dv] = true
          end
        end
        if type(stats.Honeycomb) == "table" then
          for _, col in pairs(stats.Honeycomb) do
            if type(col) == "table" then
              for _, cell in pairs(col) do
                if type(cell) == "table" and type(cell.Type) == "string" then
                  discSet[cell.Type] = true
                end
              end
            end
          end
        end
        local cnt = 0
        for _ in pairs(discSet) do cnt = cnt + 1 end
        local allowed = cnt >= reqAmt
        if allowed and not skipCache then
          _unlockedCannons[toyName] = os.clock() + 30
        end
        return allowed
      end
      local allowed = ((Atlas.Player and Atlas.Player.BeeCount) or 0) >= reqAmt
      if allowed and not skipCache then
        _unlockedCannons[toyName] = os.clock() + 30
      end
      return allowed
    end
    if not skipCache then
      _unlockedCannons[toyName] = os.clock() + 30
    end
    return true
  end

  local function handleCannonBlocked(toyName, btnText)
    local low = type(btnText) == "string" and string.lower(btnText) or ""
    local isLockedText = (string.find(low, "discover", 1, true) ~= nil)
      or (string.find(low, "require", 1, true) ~= nil)
      or (string.find(low, "unlock", 1, true) ~= nil)
    local isLocked = isLockedText or (not Atlas.Movement.CanUseCannon(toyName, nil, true))
    if isLocked then
      _lockedCannons[toyName] = os.clock() + 30
      _unlockedCannons[toyName] = nil
      if toyName == "Red Cannon" then
        if Atlas.Config and Atlas.Config.vars then
          Atlas.Config.vars.cannon = false
        end
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.config and Atlas.UI.Elements.config.cannon then
          pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.config.cannon, false)
        end
      end
    end
  end

  Atlas.Movement.MoveStep = function(ctx, p2)
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    if (CANNON_DISCOVER_REQ[p2] or PORTAL_TOYS[p2]) and not Atlas.Movement.CanUseCannon(p2) then
      handleCannonBlocked(p2, nil)
      return
    end
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local toyObj = toysFolder and toysFolder:FindFirstChild(p2)
    local plat = toyObj and toyObj:FindFirstChild("Platform")
    if not plat then
      return
    end
    local function activateToy()
      local okTxt, bTxt, bCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
      if okTxt and bTxt and bCol ~= "Red" then
        if CANNON_DISCOVER_REQ[p2] and Atlas.State then
          Atlas.State._antiGlideSuspendUntil = os.clock() + 1.2
        end
        local okAct = pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, toyObj)
        if not okAct then
          return nil
        end
        task.wait((p2 == "Red Cannon") and 0.1 or 1)
        return true
      end
      handleCannonBlocked(p2, okTxt and bTxt or nil)
      return nil
    end

    local pos = plat.Position
    if (Atlas.Player.HRP.Position - pos).Magnitude > 12 then
      local startT = os.clock()
      local lastPos = Atlas.Player.HRP.Position
      local stuckDur = 0
      local stuckFrames = 0
      local jumped = false
      while true do
        if not Atlas.Player.IsAlive() then
          Atlas.Movement.SafeMove(0, 0)
          return
        end
        if ctx and ctx.cancelled then
          Atlas.Movement.SafeMove(0, 0)
          return
        end
        if os.clock() - startT > 15 then
          Atlas.Movement.SafeMove(0, 0)
          Atlas.Movement.RecordStuckAbort(ctx, pos - Atlas.Player.HRP.Position)
          return
        end
        if (Atlas.Player.HRP.Position - pos).Magnitude < 8 then
          Atlas.Movement.SafeMove(0, 0)
          return activateToy()
        end
        local curPos = Atlas.Player.HRP.Position
        Atlas.Movement.SafeMove(pos.X - curPos.X, pos.Z - curPos.Z)
        local dt = math.min((waitRenderStep()) or 0.016, 0.1)
        local hrpNow = Atlas.Player.HRP
        local curP = hrpNow and hrpNow.Position
        local hdx = curP and (curP.X - lastPos.X) or 0
        local hdz = curP and (curP.Z - lastPos.Z) or 0
        if os.clock() - startT > 0.2 and curP and (hdx * hdx + hdz * hdz) < 0.01 then
          stuckDur = stuckDur + dt
          stuckFrames = stuckFrames + 1
          if stuckDur > 0.35 and stuckFrames >= 2 and not jumped then
            jumped = true
            Atlas.Movement.JumpHelper()
          end
          if stuckDur > 0.9 and stuckFrames >= 4 then
            Atlas.Movement.SafeMove(0, 0)
            Atlas.Movement.RecordStuckAbort(ctx, pos - curP)
            return
          end
        else
          lastPos = curP or lastPos
          stuckDur = 0
          stuckFrames = 0
          jumped = false
        end
      end
    end
    return activateToy()
  end

  local _rayInclude = {}
  do
    local lb = workspace and workspace:FindFirstChild("Leaderboards")
    if lb then
      table.insert(_rayInclude, lb)
    end
    local decos = workspace and workspace:FindFirstChild("Decorations")
    if decos and type(decos.GetDescendants) == "function" then
      local okDec, desc = pcall(decos.GetDescendants, decos)
      if okDec and type(desc) == "table" then
        for _, inst in ipairs(desc) do
          if inst:IsA("Model") then
            table.insert(_rayInclude, inst)
          end
        end
      end
    end
    local mapFolder = workspace and workspace:FindFirstChild("Map")
    if mapFolder then table.insert(_rayInclude, mapFolder) end
    local gatesFolder = workspace and workspace:FindFirstChild("Gates")
    if gatesFolder then table.insert(_rayInclude, gatesFolder) end
  end
  local _navRayParams = RaycastParams.new()
  _navRayParams.FilterDescendantsInstances = _rayInclude
  _navRayParams.FilterType = Enum.RaycastFilterType.Include
  _R[10] = _navRayParams

  local _recentReached = setmetatable({}, { __mode = "k" })
  local _recentHits = setmetatable({}, { __mode = "k" })
  local _recentCounts = setmetatable({}, { __mode = "k" })
  Atlas.Movement.MarkRecentlyReached = function(tbl, key, ttl, isSoft)
    if type(tbl) ~= "table" or key == nil then
      return
    end
    local now = os.clock()
    local bucket = _recentReached[tbl]
    if not bucket then
      bucket = setmetatable({}, { __mode = "k" })
      _recentReached[tbl] = bucket
      _recentCounts[tbl] = 0
    end
    local effTtl = ttl or 0.6
    if isSoft then
      local hb = _recentHits[tbl]
      if not hb then
        hb = setmetatable({}, { __mode = "k" })
        _recentHits[tbl] = hb
      end
      local rec = hb[key]
      local count = 1
      if rec and (now - rec.ts) <= 15 then
        count = (rec.count or 0) + 1
      end
      hb[key] = { count = count, ts = now }
      if count == 1 then
        effTtl = ttl or 0.6
      elseif count == 2 then
        effTtl = math.max(ttl or 0.6, 2.5)
      else
        effTtl = math.max(ttl or 0.6, 8.0)
      end
    end
    if bucket[key] == nil then
      local cnt = (_recentCounts[tbl] or 0) + 1
      _recentCounts[tbl] = cnt
      if cnt > 64 then
        local live = 0
        for rk, exp in pairs(bucket) do
          if now >= exp then
            bucket[rk] = nil
          else
            live = live + 1
          end
        end
        _recentCounts[tbl] = live
        local hb = _recentHits[tbl]
        if hb then
          for hk, rec in pairs(hb) do
            if not rec or (now - (rec.ts or 0)) > 15 then
              hb[hk] = nil
            end
          end
        end
      end
    end
    bucket[key] = now + effTtl
  end

  Atlas.Movement.IsRecentlyReached = function(tbl, key)
    if type(tbl) ~= "table" or key == nil then
      return false
    end
    local bucket = _recentReached[tbl]
    if not bucket then
      return false
    end
    local exp = bucket[key]
    if not exp then
      return false
    end
    if os.clock() >= exp then
      bucket[key] = nil
      return false
    end
    return true
  end

  -- Centralized adaptive stuck tracking: sidestep+jump (T1), character reset at 4+/90s (T2), SoftRejoin on chronic resets (T3).
  Atlas.Movement.RecordStuckAbort = function(ctx, moveDir)
    if not Atlas.State then
      return "strafe"
    end
    local now = os.clock()
    local ft = Atlas.State.FarmTelemetry
    if not ft then
      ft = {
        startTime = now,
        lastTick = now,
        fieldTime = 0,
        travelTime = 0,
        convertTime = 0,
        stuckAborts = 0,
      }
      Atlas.State.FarmTelemetry = ft
    end
    ft.stuckAborts = (ft.stuckAborts or 0) + 1
    local recent = ft.recentStucks
    if type(recent) ~= "table" then
      recent = {}
      ft.recentStucks = recent
    end
    local pruned = {}
    for _, ts in ipairs(recent) do
      if (now - ts) <= 90 then
        table.insert(pruned, ts)
      end
    end
    table.insert(pruned, now)
    ft.recentStucks = pruned
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      local fCur = Atlas.State and Atlas.State.CurrentField or "nil"
      pcall(Atlas.Telemetry.Emit, "move_stuck", "warn", {
        field = tostring(fCur),
        pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position or nil,
        recentIn90s = #pruned,
        totalAborts = ft.stuckAborts,
        task1 = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name or nil,
        task2 = Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name or nil,
      }, "stuck:" .. tostring(fCur))
    end

    local hum = Atlas.Player and Atlas.Player.Humanoid
    if #pruned >= 4 and Atlas.State.IsRunning and (now - (ft.lastUnstuckReset or 0)) >= 45 then
      ft.recentStucks = {}
      ft.lastUnstuckReset = now
      if not ft.resetWindowStart or (now - ft.resetWindowStart) > 300 then
        ft.resetWindowStart = now
        ft.unstuckResets = 0
      end
      ft.unstuckResets = (ft.unstuckResets or 0) + 1

      if ft.unstuckResets >= 3
        and Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.autorejoin == true
        and (now - (ft.lastSoftRejoin or 0)) >= 120
        and Atlas.Features and type(Atlas.Features.SoftRejoin) == "function" then
        ft.lastSoftRejoin = now
        if type(ctx) == "table" then
          ctx.cancelled = true
        end
        if Atlas.TaskManager and Atlas.TaskManager.context then
          Atlas.TaskManager.context.cancelled = true
        end
        pcall(Atlas.Features.SoftRejoin, "Chronic stuck loop (" .. tostring(ft.unstuckResets) .. " resets)")
        return "rejoin"
      end

      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
        pcall(Atlas.UI.Console.warn, "[Movement] Adaptive unstuck: 4+ stucks in 90s -> resetting character")
      end
      if type(ctx) == "table" then
        ctx.cancelled = true
      end
      if hum and hum.Parent and hum.Health and hum.Health > 0 then
        pcall(function() hum.Health = 0 end)
      end
      return "reset"
    end

    if hum and hum.Parent and hum.Health and hum.Health > 0 then
      local side = (#pruned % 2 == 1) and 1 or -1
      local perp = Vector3.new(side, 0, 0)
      if moveDir and (moveDir.X * moveDir.X + moveDir.Z * moveDir.Z) > 0.01 then
        local horiz = Vector3.new(-moveDir.Z * side, 0, moveDir.X * side)
        if horiz.Magnitude > 0.001 then
          perp = horiz.Unit
        end
      end
      pcall(Atlas.Movement.JumpHelper)
      local strafeEnd = os.clock() + 0.22
      local stepSig = getRenderStepSignal()
      if stepSig and stepSig.Wait then
        for _ = 1, 16 do
          if (type(ctx) == "table" and ctx.cancelled) or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
            break
          end
          Atlas.Movement.SafeMove(perp.X, perp.Z)
          stepSig:Wait()
          if os.clock() >= strafeEnd then
            break
          end
        end
      else
        pcall(function() hum:Move(perp, false) end)
      end
    end
    return "strafe"
  end

  -- Classify fixed map regions by minimum Bee Gate requirement so A* never routes through locked gates.
  Atlas.Movement.GetZoneBeeRequirement = function(p)
    if not p then
      return 0
    end
    local x, y, z = p.X, p.Y, p.Z
    if y >= 38 and ((x <= -175 and z >= 355) or (x <= -100 and z >= 440)) then
      return 35
    end
    if y >= 200 or (z <= -290 and x < 250) then
      return 30
    end
    if y >= 135 and x > -100 and x < 235 and z > -265 and z < -45 then
      return 25
    end
    if x >= -10 and x <= 230 and z >= 400 then
      return 20
    end
    if y >= 14 and x <= -245 and z >= 45 and z <= 255 then
      return 15
    end
    if y >= 50 and x <= -125 and z <= 125 then
      return 15
    end
    if y >= 55 and x >= 75 and z <= -35 then
      return 10
    end
    if y >= 17 and z <= 82 and x >= -245 and x <= 215 then
      return 5
    end
    return 0
  end

  local _lockedGateCache = { beeCount = nil, ref = nil, at = 0, parts = {} }
  local function getLockedGateParts(beeCount)
    local now = os.clock()
    local gatesFolder = workspace and workspace:FindFirstChild("Gates")
    if _lockedGateCache.beeCount == beeCount and _lockedGateCache.ref == gatesFolder and (now - _lockedGateCache.at) < 5 then
      return _lockedGateCache.parts
    end
    local parts = {}
    if gatesFolder and type(gatesFolder.GetDescendants) == "function" then
      local ok, desc = pcall(gatesFolder.GetDescendants, gatesFolder)
      if ok and type(desc) == "table" then
        for _, inst in ipairs(desc) do
          local okCheck, isPart = pcall(function()
            return inst:IsA("BasePart") or inst.ClassName == "Part" or inst.ClassName == "MeshPart"
          end)
          if okCheck and isPart and inst.CFrame and inst.Size then
            local req = tonumber(string.match(inst.Name or "", "(%d+)%s*[Bb]ee"))
            if not req and inst.Parent then
              req = tonumber(string.match(inst.Parent.Name or "", "(%d+)%s*[Bb]ee"))
            end
            if req and beeCount < req then
              local cf = inst.CFrame
              local sz = inst.Size
              local hx = (sz.X or 0) * 0.5 + 1.5
              local hy = (sz.Y or 0) * 0.5 + 1.5
              local hz = (sz.Z or 0) * 0.5 + 1.5
              local pos = cf.Position
              local boundR = math.sqrt(hx * hx + hy * hy + hz * hz)
              table.insert(parts, {
                part = inst,
                req = req,
                cf = cf,
                hx = hx,
                hy = hy,
                hz = hz,
                minX = pos.X - boundR,
                maxX = pos.X + boundR,
                minY = pos.Y - boundR,
                maxY = pos.Y + boundR,
                minZ = pos.Z - boundR,
                maxZ = pos.Z + boundR,
              })
            end
          end
        end
      end
    end
    _lockedGateCache.beeCount = beeCount
    _lockedGateCache.ref = gatesFolder
    _lockedGateCache.at = now
    _lockedGateCache.parts = parts
    return parts
  end

  local function slabAxis(a0, a1, h, tmin, tmax)
    local d = a1 - a0
    if d > -1e-6 and d < 1e-6 then
      if a0 < -h or a0 > h then
        return nil, nil
      end
      return tmin, tmax
    end
    local invD = 1 / d
    local t1 = (-h - a0) * invD
    local t2 = (h - a0) * invD
    if t1 > t2 then t1, t2 = t2, t1 end
    if t1 > tmin then tmin = t1 end
    if t2 < tmax then tmax = t2 end
    if tmin > tmax then
      return nil, nil
    end
    return tmin, tmax
  end

  local function segmentHitsGateEntry(fromPos, toPos, entry)
    -- Fast world bounding-box reject before invoking PointToObjectSpace
    local fx, fy, fz = fromPos.X, fromPos.Y, fromPos.Z
    local tx, ty, tz = toPos.X, toPos.Y, toPos.Z
    if (fx < entry.minX and tx < entry.minX) or (fx > entry.maxX and tx > entry.maxX) then return false end
    if (fz < entry.minZ and tz < entry.minZ) or (fz > entry.maxZ and tz > entry.maxZ) then return false end
    if (fy < entry.minY and ty < entry.minY) or (fy > entry.maxY and ty > entry.maxY) then return false end
    local cf = entry.cf
    local ok0, p0 = pcall(cf.PointToObjectSpace, cf, fromPos)
    if not ok0 or not p0 then
      return false
    end
    local ok1, p1 = pcall(cf.PointToObjectSpace, cf, toPos)
    if not ok1 or not p1 then
      return false
    end
    local tmin, tmax = slabAxis(p0.X, p1.X, entry.hx, 0, 1)
    if not tmin then return false end
    tmin, tmax = slabAxis(p0.Y, p1.Y, entry.hy, tmin, tmax)
    if not tmin then return false end
    tmin, tmax = slabAxis(p0.Z, p1.Z, entry.hz, tmin, tmax)
    return tmin ~= nil
  end

  Atlas.Movement.IsEdgeGateBlocked = function(fromPos, toPos, beeCount)
    if not fromPos or not toPos then
      return false
    end
    beeCount = tonumber(beeCount) or 0
    local fromZone = Atlas.Movement.GetZoneBeeRequirement(fromPos)
    local toZone = Atlas.Movement.GetZoneBeeRequirement(toPos)
    if toZone > beeCount and toZone > fromZone then
      return true
    end
    local lockedParts = getLockedGateParts(beeCount)
    for i = 1, #lockedParts do
      local entry = lockedParts[i]
      if entry.part.Parent and entry.req > fromZone and segmentHitsGateEntry(fromPos, toPos, entry) then
        return true
      end
    end
    return false
  end

  local NORMAL_EDGE_LABELS = {
    [""] = true,
    Jump = true,
    Jump1 = true,
    CoconutJump = true,
    MultiJump = true,
    Drop = true,
    Wait = true,
  }
  local _lastJumpNodes35 = nil
  local _failedJumpZones = {}
  local FAILED_JUMP_EDGE_TTL = 120
  local FAILED_JUMP_EDGE_PENALTY = 420
  local FAILED_JUMP_RADIUS_SQ = 2025 -- 45 studs XZ along the same cliff face

  local function markFailedJumpEdge(fromId, toId)
    local positions = Atlas.Data and Atlas.Data.NavPositions
    local toPos = (positions and toId) and positions[toId] or nil
    if not toPos then
      return
    end
    local nowClk = os.clock()
    local exp = nowClk + FAILED_JUMP_EDGE_TTL
    -- Prune expired or duplicate close zones
    local writeIdx = 0
    for i = 1, #_failedJumpZones do
      local z = _failedJumpZones[i]
      if z.exp > nowClk then
        local dx, dy, dz = z.x - toPos.X, z.y - toPos.Y, z.z - toPos.Z
        if (dx * dx + dz * dz) <= 225 and math.abs(dy) <= 8 then
          z.exp = exp
          return
        end
        writeIdx = writeIdx + 1
        _failedJumpZones[writeIdx] = z
      end
    end
    for i = writeIdx + 1, #_failedJumpZones do
      _failedJumpZones[i] = nil
    end
    if #_failedJumpZones >= 12 then
      table.remove(_failedJumpZones, 1)
    end
    _failedJumpZones[#_failedJumpZones + 1] = {
      x = toPos.X,
      y = toPos.Y,
      z = toPos.Z,
      fromId = fromId,
      toId = toId,
      exp = exp,
    }
  end

  -- Binary min-heap A* pathfinder stored in _R[114] (shared across core/movement, autofarm_tasks, combat, toys).
  _R[114] = function(ctx, startPos, goalPos, useCannon, customPositions, customNodes, skipRaycast, penalizeAllJump1)
    if not startPos or not goalPos then
      return nil
    end
    if ctx and ctx.cancelled then
      return nil
    end

    local positions = customPositions or Atlas.Data.NavPositions
    local nodes = customNodes or Atlas.Data.NavNodes
    if type(positions) ~= "table" or type(nodes) ~= "table" then
      return nil
    end

    local isNavGraph = (customPositions == nil or customPositions == Atlas.Data.NavPositions)
    local beeCount = (Atlas.Player and Atlas.Player.BeeCount) or 0

    -- Sync 35-bee NavJumpNodes edges when using the global nav graph
    if not customNodes and type(Atlas.Data.NavJumpNodes) == "table" then
      local allow35 = (beeCount >= 35)
      if _lastJumpNodes35 ~= allow35 then
        _lastJumpNodes35 = allow35
        for fromId, targets in pairs(Atlas.Data.NavJumpNodes) do
          local edgeTbl = nodes[fromId]
          if edgeTbl then
            for toId, lbl in pairs(targets) do
              edgeTbl[toId] = (allow35 and lbl) or nil
            end
          end
        end
      end
    end

    local canCannon = nil
    if isNavGraph then
      local statsSnap = nil
      if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Get) == "function" then
        local okS, resS = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okS and type(resS) == "table" then
          statsSnap = resS
        end
      end
      canCannon = {
        ["Red Cannon"] = Atlas.Movement.CanUseCannon("Red Cannon", statsSnap),
        ["Blue Cannon"] = Atlas.Movement.CanUseCannon("Blue Cannon", statsSnap),
        ["Yellow Cannon"] = Atlas.Movement.CanUseCannon("Yellow Cannon", statsSnap),
        ["Slingshot"] = Atlas.Movement.CanUseCannon("Slingshot", statsSnap),
        ["Blue Portal"] = Atlas.Movement.CanUseCannon("Blue Portal", statsSnap),
        ["Red Portal"] = Atlas.Movement.CanUseCannon("Red Portal", statsSnap),
      }
      if useCannon and not canCannon["Red Cannon"] then
        useCannon = false
      end
    end

    -- Locate closest reachable startNode and closest goalNode (scalar squared distances -> 0 Vector3 allocs)
    local nearNode, bestNearSq = nil, math.huge
    local rayNode, bestRaySq = nil, math.huge
    local goalNode, bestGoalSq = nil, math.huge
    local fbNode, fbSq = nil, math.huge
    local deadFbNode, deadFbSq = nil, math.huge
    local rayOff = Vector3.new(0, 2, 0)
    local sx, sy, sz = startPos.X, startPos.Y, startPos.Z
    local gx, gy, gz = goalPos.X, goalPos.Y, goalPos.Z
    local nodeCount = 0

    for nodeId, nPos in pairs(positions) do
      nodeCount = nodeCount + 1
      if ctx and ctx.cancelled then
        return nil
      end
      local nx, ny, nz = nPos.X, nPos.Y, nPos.Z
      local dsx, dsy, dsz = sx - nx, sy - ny, sz - nz
      local dStartSq = dsx * dsx + dsy * dsy + dsz * dsz
      local isDeadEnd = isNavGraph and (type(nodes[nodeId]) ~= "table" or next(nodes[nodeId]) == nil)
      if isDeadEnd then
        if dStartSq < 10000 and math.abs(ny - sy) <= 25 and dStartSq < deadFbSq then
          deadFbSq = dStartSq
          deadFbNode = nodeId
        end
      elseif skipRaycast then
        if dStartSq < bestRaySq then
          bestRaySq = dStartSq
          rayNode = nodeId
        end
      else
        if dStartSq < 10000 and math.abs(ny - sy) <= 25 and dStartSq < fbSq then
          fbSq = dStartSq
          fbNode = nodeId
        end
        if dStartSq < 10000 then
          local dyAbs = math.abs(ny - sy)
          local wantNear = (dyAbs <= 12 and dStartSq < bestNearSq)
          local wantRay = (dStartSq < bestRaySq)
          if wantNear or wantRay then
            local delta = nPos - startPos
            if not workspace:Raycast(startPos, delta, _navRayParams)
              or not workspace:Raycast(startPos + rayOff, delta, _navRayParams) then
              if wantNear then
                bestNearSq = dStartSq
                nearNode = nodeId
              end
              if wantRay then
                bestRaySq = dStartSq
                rayNode = nodeId
              end
            end
          end
        end
      end
      local dgx, dgy, dgz = gx - nx, gy - ny, gz - nz
      local dGoalSq = dgx * dgx + dgy * dgy + dgz * dgz
      if dGoalSq < bestGoalSq then
        bestGoalSq = dGoalSq
        goalNode = nodeId
      end
    end

    local startNode = nearNode or rayNode or fbNode or deadFbNode
    if not startNode or not goalNode then
      return nil
    end

    local goalNodePos = positions[goalNode]
    if not goalNodePos then
      return nil
    end
    local tripDist = (goalPos - startPos).Magnitude
    local allowCannonDiscount = (useCannon == true and tripDist >= 300)
    local locations = Atlas.Data and Atlas.Data.Locations
    local getZoneReq = Atlas.Movement.GetZoneBeeRequirement
    local lockedParts = isNavGraph and getLockedGateParts(beeCount) or nil
    local lockedPartCount = lockedParts and #lockedParts or 0
    local needGateCheck = isNavGraph and (beeCount < 35 or lockedPartCount > 0)
    local gnx, gny, gnz = goalNodePos.X, goalNodePos.Y, goalNodePos.Z

    -- Binary min-heap (parallel arrays -> zero per-node table allocations)
    local heapNodes = { startNode }
    local heapF = { tripDist }
    local heapLen = 1

    local function heapPush(id, fVal)
      heapLen = heapLen + 1
      local i = heapLen
      heapNodes[i] = id
      heapF[i] = fVal
      while i > 1 do
        local p = bit32.rshift(i, 1)
        if heapF[p] <= fVal then
          break
        end
        heapNodes[i] = heapNodes[p]
        heapF[i] = heapF[p]
        heapNodes[p] = id
        heapF[p] = fVal
        i = p
      end
    end

    local function heapPop()
      local topId = heapNodes[1]
      local lastId = heapNodes[heapLen]
      local lastF = heapF[heapLen]
      heapNodes[heapLen] = nil
      heapF[heapLen] = nil
      heapLen = heapLen - 1
      if heapLen > 0 then
        heapNodes[1] = lastId
        heapF[1] = lastF
        local i = 1
        while true do
          local left = i * 2
          if left > heapLen then
            break
          end
          local smallest = left
          local right = left + 1
          if right <= heapLen and heapF[right] < heapF[left] then
            smallest = right
          end
          if lastF <= heapF[smallest] then
            break
          end
          heapNodes[i] = heapNodes[smallest]
          heapF[i] = heapF[smallest]
          heapNodes[smallest] = lastId
          heapF[smallest] = lastF
          i = smallest
        end
      end
      return topId
    end

    local gScore = { [startNode] = 0 }
    local closed = {}
    local cameFromNode = {}
    local cameFromLabel = {}

    while heapLen > 0 do
      if ctx and ctx.cancelled then
        return nil
      end
      local cur = heapPop()
      if not closed[cur] then
        closed[cur] = true
        if cur == goalNode then
          local revPath = {}
          local revLen = 0
          local step = goalNode
          local guardSteps = 0
          local maxSteps = nodeCount + 2
          while true do
            if ctx and ctx.cancelled then
              return nil
            end
            local parentId = cameFromNode[step]
            if not parentId then
              break
            end
            guardSteps = guardSteps + 1
            if guardSteps > maxSteps then
              return nil
            end
            revLen = revLen + 1
            revPath[revLen] = { Position = positions[step], Label = cameFromLabel[step], FromNode = parentId, ToNode = step }
            step = parentId
          end
          local path = table.create(revLen + 1)
          for k = 1, revLen do
            path[k] = revPath[revLen - k + 1]
          end
          path[revLen + 1] = { Position = goalPos, Label = "" }
          return path
        end

        local curPos = positions[cur]
        local nbrs = nodes[cur]
        if curPos and type(nbrs) == "table" then
          local curG = gScore[cur]
          local cx, cy, cz = curPos.X, curPos.Y, curPos.Z
          local curZone = needGateCheck and getZoneReq(curPos) or 0
          local startCurDist = nil
          for nbrId, edgeLabel in pairs(nbrs) do
            if not closed[nbrId] then
              local nbrPos = positions[nbrId]
              if nbrPos then
                local blocked = false
                if isNavGraph then
                  local edgeToy = CANNON_EDGE_TO_TOY[edgeLabel] or (locations and locations[edgeLabel] and "Red Cannon") or nil
                  if edgeToy and canCannon and not canCannon[edgeToy] then
                    blocked = true
                  elseif needGateCheck then
                    local toZone = getZoneReq(nbrPos)
                    if toZone > beeCount and toZone > curZone then
                      blocked = true
                    elseif lockedPartCount > 0 then
                      for gi = 1, lockedPartCount do
                        local entry = lockedParts[gi]
                        if entry.part.Parent and entry.req > curZone and segmentHitsGateEntry(curPos, nbrPos, entry) then
                          blocked = true
                          break
                        end
                      end
                    end
                  end
                end
                if not blocked then
                  local tentG
                  if allowCannonDiscount and not NORMAL_EDGE_LABELS[edgeLabel] then
                    if not startCurDist then
                      local dscx, dscy, dscz = sx - cx, sy - cy, sz - cz
                      startCurDist = math.sqrt(dscx * dscx + dscy * dscy + dscz * dscz) * 0.7
                    end
                    tentG = curG + startCurDist
                  else
                    local enx, eny, enz = nbrPos.X - cx, nbrPos.Y - cy, nbrPos.Z - cz
                    tentG = curG + math.sqrt(enx * enx + eny * eny + enz * enz)
                  end
                  if isNavGraph and (edgeLabel == "Jump1" or edgeLabel == "Jump") then
                    if penalizeAllJump1 and edgeLabel == "Jump1" then
                      tentG = tentG + 2500
                    elseif #_failedJumpZones > 0 then
                      local nowPen = os.clock()
                      for zi = 1, #_failedJumpZones do
                        local z = _failedJumpZones[zi]
                        if z.exp > nowPen then
                          if (z.fromId == cur and z.toId == nbrId)
                            or (math.abs(nbrPos.Y - z.y) <= 10 and ((nbrPos.X - z.x) * (nbrPos.X - z.x) + (nbrPos.Z - z.z) * (nbrPos.Z - z.z)) <= FAILED_JUMP_RADIUS_SQ) then
                            tentG = tentG + FAILED_JUMP_EDGE_PENALTY
                            break
                          end
                        end
                      end
                    end
                  end
                  local prevG = gScore[nbrId]
                  if not prevG or tentG < prevG then
                    gScore[nbrId] = tentG
                    cameFromNode[nbrId] = cur
                    cameFromLabel[nbrId] = edgeLabel
                    local h = 0
                    if not useCannon then
                      local hdx, hdy, hdz = nbrPos.X - gnx, nbrPos.Y - gny, nbrPos.Z - gnz
                      h = math.sqrt(hdx * hdx + hdy * hdy + hdz * hdz)
                    end
                    heapPush(nbrId, tentG + h)
                  end
                end
              end
            end
          end
        end
      end
    end

    return nil
  end

  Atlas.Movement.TweenTo = function(ctx, p2, p3, p4)
    if not p2 or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    if not (p4 or not Atlas.Player.BeeCount) then
      local cave = workspace and workspace:FindFirstChild("Cave")
      if cave then
        local caveRay = RaycastParams.new()
        caveRay.FilterDescendantsInstances = { cave }
        caveRay.FilterType = Enum.RaycastFilterType.Include
        local diff = p2 - Atlas.Player.HRP.Position
        if diff.Magnitude > 1e-4 and workspace:Raycast(Atlas.Player.HRP.Position, diff, caveRay) then
          local fz = workspace and workspace:FindFirstChild("FlowerZones")
          local viaName = (Atlas.Player.BeeCount >= 25) and "Mountain Top Field" or "Spider Field"
          local viaPart = fz and fz:FindFirstChild(viaName)
          if viaPart then
            local yOff = (Atlas.Player.BeeCount >= 25) and -30 or 60
            if not Atlas.Movement.TweenTo(ctx, viaPart.Position + Vector3.new(0, yOff, 0), nil, true) then
              return
            end
          end
        end
      end
    end
    if not Atlas.Player.IsAlive() then
      return
    end
    local hrp = Atlas.Player.HRP
    local hum = Atlas.Player.Humanoid
    local rootAtt = hrp:FindFirstChild("RootAttachment")
    if not rootAtt then
      return
    end
    -- Destroy any leftover tween constraints before creating fresh ones
    local staleAp = hrp:FindFirstChild("AlignPosition")
    if staleAp then pcall(function() staleAp:Destroy() end) end
    local staleAo = hrp:FindFirstChild("AlignOrientation")
    if staleAo then pcall(function() staleAo:Destroy() end) end

    if hrp.Position.Y < p2.Y then
      p2 = p2 + Vector3.new(0, 6, 0)
    end
    local target = p2 + Vector3.new(0, 4, 0)
    local speed = math.max((Atlas.Config.vars.tweenspeed or 6) * 10, 10)
    local estTime = (hrp.Position - target).Magnitude / speed
    local savedCollide = {}
    local cachedChar = nil
    local cachedParts = {}
    local alignPosition = nil
    local alignOrient = nil

    local cleaned = false
    local function cleanupTween()
      if cleaned then
        return
      end
      cleaned = true
      if Atlas.State then
        Atlas.State.InTween = nil
      end
      if Atlas.ConnectionManager then
        pcall(Atlas.ConnectionManager.Cancel, Atlas.ConnectionManager, "tween")
      end
      if alignPosition then
        pcall(function() alignPosition:Destroy() end)
        alignPosition = nil
      end
      if alignOrient then
        pcall(function() alignOrient:Destroy() end)
        alignOrient = nil
      end
      if hrp and hrp.Parent then
        pcall(function()
          hrp.AssemblyLinearVelocity = Vector3.zero
          hrp.AssemblyAngularVelocity = Vector3.zero
        end)
      end
      for part, origCol in pairs(savedCollide) do
        if part and part.Parent then
          pcall(function() part.CanCollide = origCol end)
        end
      end
      if hum and hum.Parent and hum.Health > 0 then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
      end
    end

    if Atlas.State then
      Atlas.State.InTween = true
    end
    local okRun, runErr = pcall(function()
      alignPosition = Instance.new("AlignPosition")
      alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
      alignPosition.Attachment0 = rootAtt
      alignPosition.Responsiveness = p3 and 10 or 20
      alignPosition.MaxForce = math.huge
      alignPosition.MaxVelocity = speed
      alignPosition.Position = target
      alignPosition.Parent = hrp
      alignOrient = Instance.new("AlignOrientation")
      alignOrient.Attachment0 = rootAtt
      alignOrient.Mode = Enum.OrientationAlignmentMode.OneAttachment
      alignOrient.RigidityEnabled = true
      alignOrient.CFrame = hrp.CFrame
      alignOrient.Parent = hrp
      local startT = os.clock()
      hum:ChangeState(Enum.HumanoidStateType.Physics)
      local function disableCollideStep()
        local ch = Atlas.Player and Atlas.Player.Character
        if not ch or not ch.Parent then
          return
        end
        if ch ~= cachedChar then
          cachedChar = ch
          cachedParts = {}
          for _, desc in ipairs(ch:GetDescendants()) do
            if desc:IsA("BasePart") then
              table.insert(cachedParts, desc)
              if savedCollide[desc] == nil then
                savedCollide[desc] = desc.CanCollide
              end
            end
          end
        end
        for i = 1, #cachedParts do
          local part = cachedParts[i]
          if part.Parent and part.CanCollide then
            part.CanCollide = false
          end
        end
      end
      local preSimConn = Atlas.Services.RunService.PreSimulation:Connect(disableCollideStep)
      Atlas.ConnectionManager:Add("tween", {
        Disconnect = function()
          if preSimConn then
            pcall(preSimConn.Disconnect, preSimConn)
            preSimConn = nil
          end
          cleanupTween()
        end,
      })
      while Atlas.Player.IsAlive()
        and Atlas.Player.HRP == hrp
        and not (ctx and ctx.cancelled)
        and (os.clock() - startT) < estTime + 2
        and (os.clock() - startT) < 30
        and (hrp.Position - target).Magnitude > 4 do
        waitHeartbeat()
      end
    end)
    cleanupTween()
    if not okRun then
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
        pcall(Atlas.UI.Console.warn, "[TweenTo]", tostring(runErr))
      end
      return
    end
    if Atlas.Player.IsAlive() and Atlas.Player.HRP == hrp and (not ctx or not ctx.cancelled) and (hrp.Position - target).Magnitude <= 12 then
      return true
    end
    return nil
  end

  Atlas.Movement.FindPath = function(ctx, p2, p3, p4, _jumpRetryDepth)
    if not p2 or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end

    -- Wait up to 4s for landing/glider close before computing path
    Atlas.Movement.DeployGlider(ctx)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end

    local path = p4
    if not path then
      path = _R[114](ctx, Atlas.Player.HRP.Position, p2, Atlas.Config.vars.cannon == true, nil, nil, nil, (_jumpRetryDepth or 0) >= 1)
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
    end

    if not path then
      local tag = p3 and ("(" .. tostring(p3) .. ")") or nil
      if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.error) == "function" then
        pcall(Atlas.UI.Console.error, "No path found", tag)
      end
      if Atlas.State then
        local dirNP = Atlas.Player.HRP and (p2 - Atlas.Player.HRP.Position) or nil
        local stuckAct = Atlas.Movement.RecordStuckAbort(ctx, dirNP)
        if stuckAct ~= "strafe" then
          return
        end
        Atlas.State._noPathRetry = (Atlas.State._noPathRetry or 0) + 1
        if Atlas.State._noPathRetry == 1 and Atlas.Player.IsAlive() then
          Atlas.Movement.JumpHelper()
          Atlas.Player.Humanoid:Move(Vector3.new(1, 0, 1).Unit, false)
          task.wait(0.3)
          return
        end
        Atlas.State._noPathRetry = 0
      end
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local spObj = lp and lp:FindFirstChild("SpawnPos")
      local spVal = spObj and spObj.Value
      if spVal and Atlas.Player.HRP then
        local spPos = spVal.Position
        local dx = spPos.X - Atlas.Player.HRP.Position.X
        local dz = spPos.Z - Atlas.Player.HRP.Position.Z
        if dx * dx + dz * dz > 81 then
          Atlas.Player.ResetCharacter(15)
        end
      end
      task.wait(1)
      return
    end

    if Atlas.State then
      Atlas.State._noPathRetry = 0
    end

    for idx, wp in ipairs(path) do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
      local lbl = wp.Label
      if lbl ~= "" and lbl ~= "Jump" and lbl ~= "Jump1" then
        local locData = Atlas.Data.Locations and Atlas.Data.Locations[lbl]
        if locData then
          if not Atlas.Movement.SpecialActions.Cannon(ctx, wp.Position, locData) then
            return
          end
        else
          local saFn = Atlas.Movement.SpecialActions and Atlas.Movement.SpecialActions[lbl]
          if not (type(saFn) == "function" and saFn(ctx, wp.Position)) then
            return
          end
        end
      else
        local startY = Atlas.Player.HRP.Position.Y
        local deferredJump = false
        if lbl == "Jump1" and Atlas.Player.Humanoid.WalkSpeed > 55 then
          Atlas.Movement.SafeMove(0, 0)
          task.wait(0.06)
          if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
            return
          end
        end
        if lbl == "Jump" or lbl == "Jump1" then
          local preDx = wp.Position.X - Atlas.Player.HRP.Position.X
          local preDz = wp.Position.Z - Atlas.Player.HRP.Position.Z
          if (preDx * preDx + preDz * preDz) > 144 then
            deferredJump = true
          else
            local waitStart = os.clock()
            while Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) do
              local dx = wp.Position.X - Atlas.Player.HRP.Position.X
              local dz = wp.Position.Z - Atlas.Player.HRP.Position.Z
              local distSq = dx * dx + dz * dz
              if distSq <= 16 then
                if math.abs(startY - wp.Position.Y) > 2 then
                  Atlas.Movement.JumpHelper()
                end
                break
              end
              local hum = Atlas.Player.Humanoid
              local char = Atlas.Player.Character
              local airborne = hum.Jump
              if not airborne then
                local st = getHumanoidStateSafe(hum)
                airborne = (st == Enum.HumanoidStateType.Freefall)
                  or (char and char:FindFirstChild("Glider") ~= nil)
              end
              if not airborne or (os.clock() - waitStart) >= 4 then
                Atlas.Movement.JumpHelper()
                break
              end
              waitHeartbeat()
            end
          end
        end

        if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
          return
        end

        local wpStart = os.clock()
        local lastPos = Atlas.Player.HRP.Position
        local wpAnchorX, wpAnchorZ, wpAnchorAt = lastPos.X, lastPos.Z, wpStart
        local wpInitDx, wpInitDz = wp.Position.X - lastPos.X, wp.Position.Z - lastPos.Z
        local wpInitDist = math.sqrt(wpInitDx * wpInitDx + wpInitDz * wpInitDz)
        local prevPosX, prevPosZ = nil, nil
        local lastDt = 0.033
        local stuckDur = 0
        local stuckFrames = 0
        local jumped = false
        local jumpAttempts = 0
        local pathBraked = false
        local pathBaseWs = nil
        local pathAppliedWs = nil
        local nextWp = path[idx + 1]
        local isJumpBrakeWp = (lbl == "Jump" or lbl == "Jump1")
          or (nextWp ~= nil and (
            nextWp.Label == "Jump" or nextWp.Label == "Jump1"
            or (Enum and Enum.PathWaypointAction and nextWp.Action == Enum.PathWaypointAction.Jump)
          ))
        local isBrakeWp = (nextWp == nil)
          or isJumpBrakeWp
          or (lbl == "Drop")
          or (nextWp ~= nil and (
            nextWp.Label == "Drop"
            or (type(nextWp.Label) == "string" and string.find(nextWp.Label, "Cannon", 1, true) ~= nil)
          ))
        if not isBrakeWp and idx > 1 then
          local prevWp = path[idx - 1]
          if prevWp then
            local ax, az = wp.Position.X - prevWp.Position.X, wp.Position.Z - prevWp.Position.Z
            local bx, bz = nextWp.Position.X - wp.Position.X, nextWp.Position.Z - wp.Position.Z
            local aSq, bSq = ax * ax + az * az, bx * bx + bz * bz
            if aSq > 1e-4 and bSq > 1e-4 then
              local turnDot = (ax * bx + az * bz) / math.sqrt(aSq * bSq)
              if turnDot < 0.75 then
                isBrakeWp = true
              end
            end
          end
        end
        local function clearPathBrake()
          if pathBraked then
            pathBraked = false
            _tokenBrakeSpeed = nil
            if Atlas.State then
              Atlas.State._tokenBrakeSpeed = nil
            end
            if pathAppliedWs ~= nil and pathBaseWs ~= nil then
              local humB = Atlas.Player and Atlas.Player.Humanoid
              if humB and humB.Parent then
                local curHumWs = tonumber(humB.WalkSpeed)
                if curHumWs and (math.abs(curHumWs - pathAppliedWs) < 0.25 or curHumWs < pathBaseWs) then
                  pcall(function() humB.WalkSpeed = pathBaseWs end)
                end
              end
              pathAppliedWs = nil
              pathBaseWs = nil
            end
          end
        end
        while true do
          if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
            clearPathBrake()
            Atlas.Movement.SafeMove(0, 0)
            return
          end
          local curPos = Atlas.Player.HRP.Position
          local dx = wp.Position.X - curPos.X
          local dz = wp.Position.Z - curPos.Z
          local distSq = dx * dx + dz * dz
          local humWs = (Atlas.Player.Humanoid and tonumber(Atlas.Player.Humanoid.WalkSpeed)) or 16
          local cfgWs = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.wsenabled and tonumber(Atlas.Config.vars.walkspeed)) or 16
          local effWs = math.max(humWs, cfgWs)
          local wpReach = math.clamp(math.max(4, effWs * lastDt * 0.7), 4, 7.5)
          local wpReachSq = wpReach * wpReach
          local segOvershot = false
          if prevPosX ~= nil then
            local vx = curPos.X - prevPosX
            local vz = curPos.Z - prevPosZ
            local segLenSq = vx * vx + vz * vz
            if segLenSq > 1e-6 and segLenSq <= 400 then
              local t = math.clamp(((wp.Position.X - prevPosX) * vx + (wp.Position.Z - prevPosZ) * vz) / segLenSq, 0, 1)
              local cx = prevPosX + t * vx
              local cz = prevPosZ + t * vz
              local sdx = wp.Position.X - cx
              local sdz = wp.Position.Z - cz
              if (sdx * sdx + sdz * sdz) <= 20.25 then
                segOvershot = true
              end
            end
          end
          prevPosX, prevPosZ = curPos.X, curPos.Z
          local climbNeedY = wp.Position.Y - curPos.Y
          local needClimbHeight = (lbl == "Jump" or lbl == "Jump1" or climbNeedY > 4.5) and (climbNeedY > 3.5)
          if (distSq < wpReachSq or segOvershot) and not needClimbHeight then
            clearPathBrake()
            break
          end
          if curPos.Y + 2 < startY and not needClimbHeight then
            if nextWp and (nextWp.Position.Y - curPos.Y) <= 3.5 then
              local ndx = nextWp.Position.X - curPos.X
              local ndz = nextWp.Position.Z - curPos.Z
              if ndx * ndx + ndz * ndz < distSq then
                clearPathBrake()
                break
              end
            end
          end
          local wpTimeout = math.clamp(wpInitDist / math.max(effWs * 0.45, 10) + 4.0, 7.5, 14.0)
          if (os.clock() - wpStart) > wpTimeout then
            clearPathBrake()
            Atlas.Movement.SafeMove(0, 0)
            local canRerouteJump = (lbl == "Jump1" or lbl == "Jump" or needClimbHeight)
              and (_jumpRetryDepth or 0) < 1
              and wp.FromNode ~= nil and wp.ToNode ~= nil
            if canRerouteJump and Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) then
              markFailedJumpEdge(wp.FromNode, wp.ToNode)
              local bLen = math.sqrt(distSq)
              if bLen > 0.05 then
                local bEnd = os.clock() + 0.16
                while os.clock() < bEnd and Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) do
                  Atlas.Movement.SafeMove(-dx / bLen, -dz / bLen)
                  waitRenderStep()
                end
                Atlas.Movement.SafeMove(0, 0)
              end
              return Atlas.Movement.FindPath(ctx, p2, p3, nil, (_jumpRetryDepth or 0) + 1)
            end
            Atlas.Movement.RecordStuckAbort(ctx, wp.Position - curPos)
            return
          end
          if isJumpBrakeWp and effWs > 58 and distSq < 196 then
            local bSpd = math.clamp(math.sqrt(distSq) * 5.0, 28, math.min(effWs, 52))
            _tokenBrakeSpeed = bSpd
            if Atlas.State then
              Atlas.State._tokenBrakeSpeed = bSpd
            end
            local humB = Atlas.Player and Atlas.Player.Humanoid
            if humB and humB.Parent then
              if pathBaseWs == nil then
                pathBaseWs = tonumber(humB.WalkSpeed) or effWs
              end
              pcall(function() humB.WalkSpeed = bSpd end)
              pathAppliedWs = bSpd
            end
            pathBraked = true
          elseif isBrakeWp and effWs > 90 and distSq < 196 then
            local bSpd = math.clamp(math.sqrt(distSq) * 9.0, 36, effWs)
            _tokenBrakeSpeed = bSpd
            if Atlas.State then
              Atlas.State._tokenBrakeSpeed = bSpd
            end
            local humB = Atlas.Player and Atlas.Player.Humanoid
            if humB and humB.Parent then
              if pathBaseWs == nil then
                pathBaseWs = tonumber(humB.WalkSpeed) or effWs
              end
              pcall(function() humB.WalkSpeed = bSpd end)
              pathAppliedWs = bSpd
            end
            pathBraked = true
          elseif pathBraked then
            clearPathBrake()
          end
          if deferredJump and distSq <= 144 then
            deferredJump = false
            Atlas.Movement.JumpHelper()
          end
          Atlas.Movement.SafeMove(dx, dz)
          local dt = math.min((waitRenderStep()) or 0.016, 0.1)
          lastDt = dt
          local hrpNow = Atlas.Player.HRP
          local curP = hrpNow and hrpNow.Position
          local hdx = curP and (curP.X - lastPos.X) or 0
          local hdz = curP and (curP.Z - lastPos.Z) or 0
          local safeDt = math.max(dt, 0.004)
          local moveSpdSq = (hdx * hdx + hdz * hdz) / (safeDt * safeDt)
          local isClimbWp = (lbl == "Jump" or lbl == "Jump1" or (curP ~= nil and (wp.Position.Y - curP.Y) > 1.5))
          local nowWp = os.clock()
          local anchorMovedSq = curP and ((curP.X - wpAnchorX) * (curP.X - wpAnchorX) + (curP.Z - wpAnchorZ) * (curP.Z - wpAnchorZ)) or 0
          if curP and anchorMovedSq >= 1.96 then
            wpAnchorX, wpAnchorZ, wpAnchorAt = curP.X, curP.Z, nowWp
          end
          local anchorStuck = curP and ((nowWp - wpAnchorAt) > 0.42) and (anchorMovedSq < 1.96)
          local isLowSpeed = (moveSpdSq < 2.25) or anchorStuck
          local isRisingInJump = false
          if curP and isLowSpeed then
            local humNow = Atlas.Player and Atlas.Player.Humanoid
            if humNow then
              local stNow = getHumanoidStateSafe(humNow)
              if stNow == Enum.HumanoidStateType.Jumping or stNow == Enum.HumanoidStateType.Climbing then
                isRisingInJump = true
              end
            end
            if not isRisingInJump and hrpNow then
              local okV, velNow = pcall(function() return hrpNow.AssemblyLinearVelocity end)
              if okV and velNow and velNow.Y > 2.0 then
                isRisingInJump = true
              end
            end
            if not isRisingInJump and math.abs(curP.Y - lastPos.Y) > 0.35 then
              isRisingInJump = true
            end
          end
          if (nowWp - wpStart) > 0.2 and curP and isLowSpeed then
            if not isRisingInJump then
              stuckDur = math.max(stuckDur + dt, anchorStuck and (nowWp - wpAnchorAt) or 0)
              stuckFrames = stuckFrames + 1
              if stuckDur > 0.30 and stuckFrames >= 2 and not jumped then
                jumped = true
                jumpAttempts = jumpAttempts + 1
                Atlas.Movement.JumpHelper()
              elseif isClimbWp and stuckDur > 0.72 and jumpAttempts < 3 then
                jumpAttempts = jumpAttempts + 1
                local backLen = math.sqrt(dx * dx + dz * dz)
                if backLen > 0.05 then
                  local sideSign = (jumpAttempts % 2 == 0) and 0.45 or -0.45
                  local bx = (-dx - dz * sideSign) / backLen
                  local bz = (-dz + dx * sideSign) / backLen
                  local stepEnd = os.clock() + 0.22
                  while os.clock() < stepEnd and Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) do
                    Atlas.Movement.SafeMove(bx, bz)
                    waitRenderStep()
                  end
                end
                if Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) then
                  Atlas.Movement.SafeMove(0, 0)
                  waitRenderStep()
                  Atlas.Movement.JumpHelper()
                  local hrpRetry = Atlas.Player.HRP
                  local retryPos = hrpRetry and hrpRetry.Position
                  if retryPos then
                    Atlas.Movement.SafeMove(wp.Position.X - retryPos.X, wp.Position.Z - retryPos.Z)
                    lastPos = retryPos
                    wpAnchorX, wpAnchorZ, wpAnchorAt = retryPos.X, retryPos.Z, os.clock()
                  else
                    Atlas.Movement.SafeMove(dx, dz)
                    wpAnchorAt = os.clock()
                  end
                  stuckDur = 0
                  stuckFrames = 0
                end
              end
              local abortThresh = isClimbWp and 1.55 or 1.15
              if stuckDur > abortThresh and stuckFrames >= 4 then
                clearPathBrake()
                Atlas.Movement.SafeMove(0, 0)
                local canRerouteJump = (lbl == "Jump1" or lbl == "Jump" or isClimbWp)
                  and (_jumpRetryDepth or 0) < 1
                  and wp.FromNode ~= nil and wp.ToNode ~= nil
                if canRerouteJump and Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) then
                  markFailedJumpEdge(wp.FromNode, wp.ToNode)
                  local bLen = math.sqrt(dx * dx + dz * dz)
                  if bLen > 0.05 then
                    local bEnd = os.clock() + 0.16
                    while os.clock() < bEnd and Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) do
                      Atlas.Movement.SafeMove(-dx / bLen, -dz / bLen)
                      waitRenderStep()
                    end
                    Atlas.Movement.SafeMove(0, 0)
                  end
                  return Atlas.Movement.FindPath(ctx, p2, p3, nil, (_jumpRetryDepth or 0) + 1)
                end
                Atlas.Movement.RecordStuckAbort(ctx, wp.Position - curP)
                return
              end
            end
          else
            lastPos = curP or lastPos
            stuckDur = 0
            stuckFrames = 0
            jumped = false
            jumpAttempts = 0
          end
        end
      end
    end
    return true
  end

  Atlas.Movement.WalkTo = function(ctx, targetPos, label, precomputedPath, skipGummyCheck, isHive, forceTween)
    if not targetPos or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    local moveMode = (forceTween == true or (Atlas.State and Atlas.State._forceTweenOnce == true))
      and "Tween"
      or (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement)
    local tweenTarget = targetPos
    if isHive and moveMode == "Tween" then
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local spObj = lp and lp:FindFirstChild("SpawnPos")
      local spVal = spObj and spObj.Value
      if spVal then
        local spDiff = Atlas.Player.HRP.Position - spVal.Position
        if spDiff.Magnitude > 1e-4 and spVal.LookVector:Dot(spDiff.Unit) > 0 then
          tweenTarget = targetPos + Vector3.new(0, 0, 8)
        else
          tweenTarget = targetPos + Vector3.new(0, 0, 6)
        end
      else
        tweenTarget = targetPos + Vector3.new(0, 0, 6)
      end
    end
    if (Atlas.Player.HRP.Position - targetPos).Magnitude <= 9
      or (isHive and moveMode == "Tween" and (Atlas.Player.HRP.Position - tweenTarget).Magnitude <= 9) then
      return true
    end
    if not skipGummyCheck then
      local gummyShop = Atlas.Data.Shops and Atlas.Data.Shops.GummyBearShop
      if gummyShop and (Atlas.Player.HRP.Position - gummyShop).Magnitude < 500 and (targetPos - gummyShop).Magnitude >= 500 then
        if not Atlas.Movement.TalkToNPC(ctx) then
          return
        end
      end
    end

    do
      local curHrpAnt = Atlas.Player and Atlas.Player.HRP
      local function posInAnt(pt)
        if not pt then
          return false
        end
        return (Atlas.Movement.IsInAntField and Atlas.Movement.IsInAntField(pt) == true)
          or (Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(pt) == "Ant Field")
      end
      if curHrpAnt and posInAnt(curHrpAnt.Position) and label ~= "Ant Field" and not posInAnt(targetPos) then
        local antWaitStart = os.clock()
        while Atlas.Player.IsAlive() and not (ctx and ctx.cancelled) and (os.clock() - antWaitStart) < 5.5 do
          local pAnt = Atlas.Player.HRP and Atlas.Player.HRP.Position
          if not posInAnt(pAnt) then
            break
          end
          waitHeartbeat()
        end
        local pAntAfter = Atlas.Player.HRP and Atlas.Player.HRP.Position
        if posInAnt(pAntAfter) and not (ctx and ctx.cancelled) then
          local toysF = workspace and workspace:FindFirstChild("Toys")
          local antToyObj = toysF and toysF:FindFirstChild("Ant Challenge")
          local antBusy = antToyObj and antToyObj:FindFirstChild("Busy")
          if not (antBusy and antBusy.Value == true) then
            if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
              pcall(Atlas.UI.Console.warn, "[Movement] Trapped inside Ant Field after challenge; resetting character cleanly")
            end
            if Atlas.Player.ResetCharacter then
              Atlas.Player.ResetCharacter(15)
            end
            if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
              return
            end
          end
        end
      end
    end

    local travelAction = nil
    if type(label) == "string" and label ~= "" and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.setLiveAction then
      travelAction = "Traveling to " .. label
      pcall(Atlas.UI.Console.setLiveAction, travelAction, "move")
    end
    local arrivedMove = false
    if moveMode == "Tween" then
      arrivedMove = Atlas.Movement.TweenTo(ctx, tweenTarget) and true or false
    else
      arrivedMove = Atlas.Movement.FindPath(ctx, targetPos, label, precomputedPath) and true or false
    end
    if travelAction and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.clearLiveAction then
      pcall(Atlas.UI.Console.clearLiveAction, travelAction)
    end
    if not arrivedMove then
      return
    end

    Atlas.Movement.SafeMove(0, 0)
    local settleStart = os.clock()
    while Atlas.Player.IsAlive()
      and not (ctx and ctx.cancelled)
      and Atlas.Player.HRP
      and (os.clock() - settleStart) < 0.35 do
      local v = Atlas.Player.HRP.AssemblyLinearVelocity
      if not v or (v.X * v.X + v.Z * v.Z) <= 1.0 then
        break
      end
      waitHeartbeat()
    end

    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end
    local wTarget = (moveMode == "Tween") and tweenTarget or targetPos
    local wDiff = Atlas.Player.HRP.Position - wTarget
    local wHorizSq = wDiff.X * wDiff.X + wDiff.Z * wDiff.Z
    if (wHorizSq <= 100 and math.abs(wDiff.Y) <= 18) or wDiff.Magnitude <= 12 then
      return true
    end
    return nil
  end

  Atlas.Movement.TalkToNPC = function(ctx)
    local okAcc, accs = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Accessories")
    if okAcc and Atlas.Utils.WaitUntil(accs, "Gummy Mask") then
      local npcsFolder = workspace and workspace:FindFirstChild("NPCs")
      local gummyNpc = npcsFolder and npcsFolder:FindFirstChild("Gummy Bear")
      local plat = gummyNpc and gummyNpc:FindFirstChild("Platform")
      local gummyShopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.GummyBearShop
      local function resetOutOfGummyLair()
        if ctx and ctx.cancelled then
          return false
        end
        local refPos = gummyShopPos or (plat and plat.Position)
        if refPos and Atlas.Player and Atlas.Player.HRP and (Atlas.Player.HRP.Position - refPos).Magnitude < 500 then
          Atlas.Player.ResetCharacter(15)
          return not (ctx and ctx.cancelled) and Atlas.Player.HRP ~= nil and (Atlas.Player.HRP.Position - refPos).Magnitude >= 500
        end
        return false
      end
      if not plat then
        return resetOutOfGummyLair()
      end
      if Atlas.Movement.WalkTo(ctx, plat.Position, "Gummy Bear", nil, true) then
        local prevSuppress = Atlas.State and Atlas.State._suppressDialogCancel
        if Atlas.State then
          Atlas.State._suppressDialogCancel = true
        end
        local okTalk, talkRes = pcall(function()
          pcall(Atlas.ClientStatCache, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, gummyNpc)
          local dlg = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
          local optFrame = dlg and dlg:FindFirstChild("OptionFrame")
          if not (dlg and optFrame) then
            return nil
          end
          local waitStart = os.clock()
          while not dlg.Visible and not (ctx and ctx.cancelled) and (os.clock() - waitStart) < 2 do
            waitHeartbeat()
          end
          if dlg.Visible then
            local dlgStart = os.clock()
            while dlg.Visible and not (ctx and ctx.cancelled) and (os.clock() - dlgStart) < 20 do
              if optFrame.Visible then
                local pick = nil
                for _, optName in ipairs({ "Option1", "Option2", "Option3", "Option4" }) do
                  local optBtn = optFrame:FindFirstChild(optName)
                  if optBtn and optBtn.Visible then
                    local lbl = optBtn:FindFirstChild("TextLabel") or optBtn
                    local okT, txt = pcall(function() return lbl.Text end)
                    local low = (okT and type(txt) == "string") and string.lower(txt) or ""
                    if string.find(low, "leave", 1, true) or string.find(low, "exit", 1, true) or string.find(low, "back", 1, true) or string.find(low, "return", 1, true) then
                      pick = optBtn
                      break
                    end
                  end
                end
                if not pick then
                  local opt3 = optFrame:FindFirstChild("Option3")
                  local opt2 = optFrame:FindFirstChild("Option2")
                  local opt1 = optFrame:FindFirstChild("Option1")
                  pick = (opt3 and opt3.Visible and opt3)
                    or (opt2 and opt2.Visible and opt2)
                    or opt1
                end
                if pick then
                  if Atlas.Runtime.clickButton then
                    Atlas.Runtime.clickButton(pick, optFrame, 0.15)
                  else
                    local okSig, sig = pcall(function() return pick.MouseButton1Click end)
                    if okSig and sig then
                      pcall(Atlas.ClientStatCache, Atlas.Runtime.fireSignal, sig)
                    end
                  end
                end
                waitHeartbeat()
              else
                local pg = Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
                local cam = pg and pg:FindFirstChild("Camera")
                local ctrls = cam and cam:FindFirstChild("Controllers")
                local npcCtrl = ctrls and ctrls:FindFirstChild("NPC")
                local incDlg = npcCtrl and npcCtrl:FindFirstChild("IncrementDialogue")
                if incDlg then
                  if Atlas.Runtime and Atlas.Runtime.invokeAsClient then
                    Atlas.Runtime.invokeAsClient(incDlg.Invoke, incDlg)
                  else
                    pcall(incDlg.Invoke, incDlg)
                  end
                else
                  break
                end
                waitHeartbeat()
              end
            end
            local exitStart = os.clock()
            while Atlas.Player.HRP and (Atlas.Player.HRP.Position - plat.Position).Magnitude < 500 and (os.clock() - exitStart) < 2 do
              waitHeartbeat()
            end
            if ctx and ctx.cancelled then
              return false
            end
            if Atlas.Player.HRP and (Atlas.Player.HRP.Position - plat.Position).Magnitude >= 500 then
              return true
            end
          end
          return nil
        end)
        if Atlas.State then
          Atlas.State._suppressDialogCancel = prevSuppress
        end
        if okTalk and talkRes ~= nil then
          return talkRes
        end
      end
      return resetOutOfGummyLair()
    else
      Atlas.Player.ResetCharacter(15)
      return not (ctx and ctx.cancelled)
    end
  end

  local CLOUD_BUFFS = { "Cloud Boost", "Cloud Boost+" }

  Atlas.Movement.MoveInField = function(p1, ctx, p3, p4, p5, p6, p7, p8, p9, p10, opts)
    if Atlas.State then
      Atlas.State._lastMifAborted = nil
    end
    if not p3 or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return true
    end

    local mifStart = os.clock()
    local mifMaxDur = p10 and 15 or 12
    local ws = (Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 30
    local antiGlideOn = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.antiglide == true)
    local baseR = p4 or 4
    local isSoftToken = (p5 ~= nil and p7 == "soft" and baseR <= 4)
    local optsTbl = (type(opts) == "table") and opts or nil
    local shouldBrake = (not p9) and (isSoftToken or (optsTbl and optsTbl.brake == true) or (p10 ~= nil))
    local chainKeepMoving = (optsTbl ~= nil and optsTbl.chainKeepMoving == true)
    local function computeEffR(curSpeed)
      if not antiGlideOn and (p5 ~= nil or baseR >= 3) then
        if p5 ~= nil and baseR < 3 then
          return math.max(baseR, math.min(3.0, curSpeed * 0.045))
        elseif p5 ~= nil and baseR <= 5 then
          return math.max(baseR, math.min(baseR + 0.5, curSpeed * 0.045))
        else
          return math.max(baseR, math.min(baseR + 1.5, curSpeed * 0.055))
        end
      end
      return baseR
    end
    local effR = computeEffR(ws)
    local stopRSq = effR * effR
    local segNearSq = (effR + 8) * (effR + 8)
    local closeStopSq = math.min(stopRSq, 4.84)
    local spawnedInsideR = nil

    local lastPos = Atlas.Player.HRP.Position
    local mifAnchorX, mifAnchorZ, mifAnchorAt = lastPos.X, lastPos.Z, mifStart
    local movedFlag = nil
    local stuckTime = 0
    local stuckFrames = 0
    local jumpedInField = false
    local progJumped = false
    local cloudWaitStart = nil
    local lastCloudCheckAt = nil
    local prevDx, prevDz, prevDistSq = nil, nil, math.huge
    local prevPosX, prevPosZ = nil, nil
    local bestDistSq = math.huge
    local lastProgAt = mifStart
    local flipCount = 0
    local flipWindowStart = mifStart
    local baseWalkSpeed = ws
    local appliedBrakeWs = nil
    local curWs = ws

    local function restoreBrakedWalkSpeed()
      _tokenBrakeSpeed = nil
      if Atlas.State then
        Atlas.State._tokenBrakeSpeed = nil
      end
      if appliedBrakeWs ~= nil then
        local hum = Atlas.Player and Atlas.Player.Humanoid
        if hum and hum.Parent and baseWalkSpeed then
          local liveWs = tonumber(hum.WalkSpeed)
          if liveWs and (math.abs(liveWs - appliedBrakeWs) < 0.25 or liveWs < baseWalkSpeed) then
            pcall(function()
              hum.WalkSpeed = baseWalkSpeed
            end)
          end
        end
        appliedBrakeWs = nil
      end
    end

    local function exitMif(ret)
      restoreBrakedWalkSpeed()
      return ret
    end

    local function finishReach(wasOvershot)
      -- For non-soft precision stops (sprinklers, exact tiles), stop cleanly.
      -- For soft tokens (isSoftToken), NEVER slam velocity to 0 via SafeMove(0,0):
      -- approach braking already slowed to pickup speed; only clamp excess velocity (>34)
      -- so collecting tokens feels smooth without visible dead-stops at antiglide=true.
      if not chainKeepMoving and shouldBrake and baseWalkSpeed > 65 and (not isSoftToken or (p5 and p6 ~= nil and p5[p6])) then
        if not isSoftToken then
          Atlas.Movement.SafeMove(0, 0)
        end
        local char = Atlas.Player and Atlas.Player.Character
        local hrp = Atlas.Player and Atlas.Player.HRP
        local hum = Atlas.Player and Atlas.Player.Humanoid
        if isAntiGlideSafeOnGround(char, hrp, hum) then
          local okV, vel = pcall(function() return hrp.AssemblyLinearVelocity end)
          if okV and vel then
            local maxExitSpd = isSoftToken and 34 or 28
            local hSq = vel.X * vel.X + vel.Z * vel.Z
            if hSq > (maxExitSpd * maxExitSpd) then
              local scale = maxExitSpd / math.sqrt(hSq)
              pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.new(vel.X * scale, vel.Y, vel.Z * scale)
              end)
            end
          end
        end
      end
      restoreBrakedWalkSpeed()
      if p8 and p6 ~= nil then
        p8[p6] = true
        return p1
      end
      if p7 and p5 and p6 ~= nil then
        if p7 == "soft" then
          Atlas.Movement.MarkRecentlyReached(p5, p6, wasOvershot and 0.35 or 0.6, true)
        else
          p5[p6] = nil
        end
      end
      return p1
    end

    while true do
      local now = os.clock()
      local timedOut = (now - mifStart) > mifMaxDur
      if not Atlas.Player.IsAlive() or timedOut then
        if timedOut and p5 and p6 ~= nil then
          Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
        end
        return exitMif(true)
      end

      local liveHumWs = (Atlas.Player.Humanoid and tonumber(Atlas.Player.Humanoid.WalkSpeed)) or baseWalkSpeed
      if appliedBrakeWs == nil then
        baseWalkSpeed = liveHumWs
      elseif liveHumWs > baseWalkSpeed + 1.0 then
        baseWalkSpeed = liveHumWs
      end
      curWs = baseWalkSpeed
      if not antiGlideOn then
        effR = computeEffR(curWs)
        stopRSq = effR * effR
        segNearSq = (effR + 8) * (effR + 8)
        closeStopSq = math.min(stopRSq, 4.84)
      end

      local targetPos
      if p9 then
        targetPos = resolvePosSafe(p3, true)
      else
        targetPos = p3
      end
      if not targetPos then
        return exitMif(true)
      end

      if ctx then
        if ctx.cancelled or ctx.cancelled2 then
          Atlas.Movement.SafeMove(0, 0)
          return exitMif(true)
        end
        if ctx.avoid and next(ctx.avoid) ~= nil and not ctx._evadingAvoid then
          if Atlas.Movement.MathHelper(targetPos, ctx.avoid) then
            return exitMif(true)
          end
        end
      end

      if p5 and (p6 == nil or not p5[p6]) then
        return exitMif(true)
      end

      local curPos = Atlas.Player.HRP.Position
      local dx = targetPos.X - curPos.X
      local dz = targetPos.Z - curPos.Z
      local distSq = dx * dx + dz * dz
      if spawnedInsideR == nil then
        spawnedInsideR = (isSoftToken and distSq < stopRSq)
      end
      local curStopSq
      if spawnedInsideR then
        curStopSq = closeStopSq
      else
        curStopSq = (movedFlag == true or p5 == nil) and stopRSq or math.min(stopRSq, 6.25)
      end
      local overshot = false
      if movedFlag == true and prevPosX ~= nil and prevDistSq <= segNearSq and distSq <= segNearSq then
        local vx = curPos.X - prevPosX
        local vz = curPos.Z - prevPosZ
        local segLenSq = vx * vx + vz * vz
        if segLenSq > 1e-6 and segLenSq <= 225 then
          local t = math.clamp(((targetPos.X - prevPosX) * vx + (targetPos.Z - prevPosZ) * vz) / segLenSq, 0, 1)
          local cx = prevPosX + t * vx
          local cz = prevPosZ + t * vz
          local sdx = targetPos.X - cx
          local sdz = targetPos.Z - cz
          if (sdx * sdx + sdz * sdz) <= curStopSq then
            overshot = true
          end
        end
      end

      local reached = (distSq < curStopSq or overshot)
      if not reached then
        if movedFlag == true and prevDx ~= nil then
          local pMagSq = prevDx * prevDx + prevDz * prevDz
          if pMagSq > 0.01 and distSq > 0.01 then
            local dot = (prevDx * dx + prevDz * dz) / math.sqrt(pMagSq * distSq)
            if dot < -0.35 then
              if (now - flipWindowStart) > 1.2 then
                flipCount = 1
                flipWindowStart = now
              else
                flipCount = flipCount + 1
              end
              if flipCount >= 3 then
                if Atlas.State then
                  Atlas.State._lastMifAborted = true
                end
                if p5 and p6 ~= nil then
                  Atlas.Movement.MarkRecentlyReached(p5, p6, 3.0)
                end
                if distSq < (effR + 6) * (effR + 6) then
                  reached = true
                else
                  return exitMif(true)
                end
              end
            end
          end
        end
        if not reached then
          local curDistEuc = math.sqrt(distSq)
          local prevDistEuc = (prevDistSq < math.huge) and math.sqrt(prevDistSq) or math.huge
          local isTurningBackClose = (isSoftToken and baseWalkSpeed > 65 and distSq < 144
            and prevDistEuc < math.huge and (prevDistEuc - curDistEuc) >= 0.45
            and (now - lastProgAt) < 0.70 and (now - mifStart) < 2.2)
          if bestDistSq == math.huge or (distSq < bestDistSq and (math.sqrt(bestDistSq) - curDistEuc) >= 0.75) then
            bestDistSq = distSq
            lastProgAt = now
            progJumped = false
          elseif isTurningBackClose then
            lastProgAt = now
            progJumped = false
          elseif not p10 and movedFlag == true then
            local noProg = now - lastProgAt
            if noProg > 0.45 and not progJumped then
              progJumped = true
              pcall(Atlas.Movement.JumpHelper)
            end
            if noProg > 1.0 then
              if Atlas.State then
                Atlas.State._lastMifAborted = true
              end
              if p5 and p6 ~= nil then
                Atlas.Movement.MarkRecentlyReached(p5, p6, 6.0)
              end
              return exitMif(true)
            end
          end
          prevDx, prevDz, prevDistSq = dx, dz, distSq
          prevPosX, prevPosZ = curPos.X, curPos.Z
        end
      end

      if reached then
        if p10 then
          local nowCloud = os.clock()
          if not lastCloudCheckAt or (nowCloud - lastCloudCheckAt) >= 0.15 then
            lastCloudCheckAt = nowCloud
            local getBuffInfo = Atlas.GameModules and Atlas.GameModules.BuffTile and Atlas.GameModules.BuffTile.GetBuffInfo
            if type(getBuffInfo) == "function" then
              local srvNow = (workspace and type(workspace.GetServerTimeNow) == "function") and select(2, pcall(workspace.GetServerTimeNow, workspace)) or os.time()
              if type(srvNow) ~= "number" or srvNow <= 0 then srvNow = os.time() end
              for _, buffName in ipairs(CLOUD_BUFFS) do
                local okB, bTime = pcall(Atlas.ClientStatCache, getBuffInfo, buffName)
                if okB and type(bTime) == "number" and (srvNow - bTime) < 1 then
                  p10 = nil
                  break
                end
              end
            end
          end
          if not p10 then
            return finishReach()
          end
          if not cloudWaitStart then
            cloudWaitStart = os.clock()
          end
          if (os.clock() - cloudWaitStart) > 0.75 then
            if p5 and p6 ~= nil then
              Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
            end
            p10 = nil
            return finishReach()
          elseif distSq <= 20.25 then
            Atlas.Movement.SafeMove(0, 0)
            waitHeartbeat()
            movedFlag = nil
            continue
          end
        else
          return finishReach(overshot and distSq >= curStopSq)
        end
      end

      if shouldBrake and baseWalkSpeed > 60 then
        local brakeSpd = Atlas.Movement.ComputeTokenApproachSpeed(math.sqrt(distSq), baseWalkSpeed, optsTbl)
        _tokenBrakeSpeed = brakeSpd
        if Atlas.State then
          Atlas.State._tokenBrakeSpeed = brakeSpd
        end
        if brakeSpd then
          local char = Atlas.Player and Atlas.Player.Character
          local hrp = Atlas.Player and Atlas.Player.HRP
          local hum = Atlas.Player and Atlas.Player.Humanoid
          if hum and hum.Parent then
            local curHumWs = tonumber(hum.WalkSpeed)
            if curHumWs and curHumWs > brakeSpd then
              pcall(function()
                hum.WalkSpeed = brakeSpd
              end)
              appliedBrakeWs = brakeSpd
            elseif appliedBrakeWs ~= nil then
              pcall(function()
                hum.WalkSpeed = brakeSpd
              end)
              appliedBrakeWs = brakeSpd
            end
          end
          if isAntiGlideSafeOnGround(char, hrp, hum) and distSq > 1e-4 then
            local okV, vel = pcall(function() return hrp.AssemblyLinearVelocity end)
            if okV and vel then
              local hSq = vel.X * vel.X + vel.Z * vel.Z
              if hSq > brakeSpd * brakeSpd then
                local invD = 1 / math.sqrt(distSq)
                pcall(function()
                  hrp.AssemblyLinearVelocity = Vector3.new(dx * invD * brakeSpd, vel.Y, dz * invD * brakeSpd)
                end)
              end
            end
          end
        elseif appliedBrakeWs ~= nil then
          restoreBrakedWalkSpeed()
        end
      else
        if appliedBrakeWs ~= nil or _tokenBrakeSpeed ~= nil then
          restoreBrakedWalkSpeed()
        end
      end

      Atlas.Movement.SafeMove(dx, dz)
      local dt = math.min((waitRenderStep()) or 0.016, 0.1)
      local hrpNow = Atlas.Player.HRP
      local curP = hrpNow and hrpNow.Position
      local hdx = curP and (curP.X - lastPos.X) or 0
      local hdz = curP and (curP.Z - lastPos.Z) or 0
      local safeDtM = math.max(dt, 0.004)
      local spdSqM = (hdx * hdx + hdz * hdz) / (safeDtM * safeDtM)
      local nowM = os.clock()
      local anchorMifSq = curP and ((curP.X - mifAnchorX) * (curP.X - mifAnchorX) + (curP.Z - mifAnchorZ) * (curP.Z - mifAnchorZ)) or 0
      if curP and anchorMifSq >= 1.44 then
        mifAnchorX, mifAnchorZ, mifAnchorAt = curP.X, curP.Z, nowM
      end
      local mifAnchorStuck = (not p10) and curP and ((nowM - mifAnchorAt) > 0.42) and (anchorMifSq < 1.44)
      if (nowM - mifStart) > 0.2 and curP and (spdSqM < 2.25 or mifAnchorStuck) then
        stuckTime = math.max(stuckTime + dt, mifAnchorStuck and (nowM - mifAnchorAt) or 0)
        stuckFrames = stuckFrames + 1
        movedFlag = true
        if stuckTime > 0.35 and stuckFrames >= 2 and not jumpedInField then
          jumpedInField = true
          Atlas.Movement.JumpHelper()
        end
        if stuckTime > 0.75 and stuckFrames >= 4 then
          if Atlas.State then
            Atlas.State._lastMifAborted = true
          end
          if p5 and p6 ~= nil then
            Atlas.Movement.MarkRecentlyReached(p5, p6, 6.0)
          end
          local dirVec = targetPos and curP and (targetPos - curP) or nil
          Atlas.Movement.SafeMove(0, 0)
          Atlas.Movement.RecordStuckAbort(ctx, dirVec)
          return exitMif(true)
        end
      else
        lastPos = curP or lastPos
        movedFlag = true
        stuckTime = 0
        stuckFrames = 0
        jumpedInField = false
      end
    end
  end

  local function pulseJump()
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return false
    end
    Atlas.Player.Humanoid.Jump = true
    waitHeartbeat()
    if Atlas.Player.Humanoid and Atlas.Player.Humanoid.Parent then
      Atlas.Player.Humanoid.Jump = false
    end
    return true
  end

  Atlas.Movement.SpecialActions["Mountain Top Field"] = function(ctx, p2)
    if not p2 or not Atlas.Movement.MoveStep(ctx, "Red Cannon") then
      return
    end
    local startT = os.clock()
    while os.clock() - startT < 2.25 do
      waitHeartbeat()
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
      local dx = p2.X - Atlas.Player.HRP.Position.X
      local dz = p2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        break
      end
    end
    Atlas.Movement.DeployGlider(ctx)
    return true
  end

  Atlas.Movement.SpecialActions.Night = function(ctx, p2)
    if not p2 then
      return
    end
    task.wait(0.25)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end
    Atlas.Movement.JumpHelper()
    local startT = os.clock()
    while os.clock() - startT < 1 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local dx = p2.X - Atlas.Player.HRP.Position.X
      local dz = p2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    Atlas.Movement.DeployGlider(ctx)
    return true
  end

  Atlas.Movement.SpecialActions.BluePortal = function(p1)
    return Atlas.Movement.MoveStep(p1, "Blue Portal")
  end
  Atlas.Movement.SpecialActions.RedPortal = function(p1)
    return Atlas.Movement.MoveStep(p1, "Red Portal")
  end
  Atlas.Movement.SpecialActions.BlueCannon = function(p1)
    if not Atlas.Movement.MoveStep(p1, "Blue Cannon") then
      return
    end
    Atlas.Movement.DeployGlider(p1)
    return true
  end
  Atlas.Movement.SpecialActions.YellowCannon = function(p1)
    if not Atlas.Movement.MoveStep(p1, "Yellow Cannon") then
      return
    end
    Atlas.Movement.DeployGlider(p1)
    return true
  end
  Atlas.Movement.SpecialActions.Slingshot = function(p1)
    if not Atlas.Movement.MoveStep(p1, "Slingshot") then
      return
    end
    Atlas.Movement.DeployGlider(p1)
    return true
  end

  Atlas.Movement.SpecialActions.KingBeetle = function(ctx)
    local decos = workspace and workspace:FindFirstChild("Decorations")
    local misc = decos and decos:FindFirstChild("Misc")
    if misc and misc:FindFirstChild("Blue Flower 5") then
      if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(227, 4, 120), 2) then
        return
      end
      task.wait(0.35)
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
      Atlas.Movement.JumpHelper()
      if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(219, 18, 132), 2) then
        return
      end
      if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(219, 4, 150), 2) then
        return
      end
      return true
    end
    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(219, 4, 125), 2) then
      return
    end
    task.wait(0.35)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end
    Atlas.Movement.JumpHelper()
    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(219, 4, 150), 2) then
      return
    end
    return true
  end

  Atlas.Movement.SpecialActions.Drop = function(ctx)
    task.wait(0.5)
    Atlas.Movement.DeployGlider(ctx)
    return true
  end

  Atlas.Movement.SpecialActions.Reset = function()
    if Atlas.Player and Atlas.Player.ResetCharacter then
      return Atlas.Player.ResetCharacter(15)
    end
    return false
  end

  Atlas.Movement.SpecialActions.Wait = function(ctx, p2)
    if not p2 then
      return
    end
    task.wait(0.2)
    local startT = os.clock()
    while os.clock() - startT < 0.2 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local dx = p2.X - Atlas.Player.HRP.Position.X
      local dz = p2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    local startT2 = os.clock()
    local target2 = p2 + Vector3.new(0, 0, 2)
    while os.clock() - startT2 < 0.2 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local dx = target2.X - Atlas.Player.HRP.Position.X
      local dz = target2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        Atlas.Movement.SafeMove(0, 0)
        return true
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    return true
  end

  Atlas.Movement.SpecialActions.Cannon = function(ctx, p2, p3)
    if not (p2 and type(p3) == "table" and Atlas.Movement.MoveStep(ctx, "Red Cannon")) then
      return
    end
    task.wait(p3[1] or 0)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end
    if not pulseJump() then return end
    waitHeartbeat()
    if not pulseJump() then return end
    local startT = os.clock()
    local maxGlide = p3[2] or 4
    while os.clock() - startT < maxGlide do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local dx = p2.X - Atlas.Player.HRP.Position.X
      local dz = p2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    pulseJump()
    Atlas.Movement.DeployGlider(ctx)
    return true
  end

  Atlas.Movement.SpecialActions.Glider = function(ctx)
    local startT = os.clock()
    while os.clock() - startT < 1 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
      if Atlas.Player.Character and Atlas.Player.Character:FindFirstChild("Glider") then
        return true
      end
      if not pulseJump() then return end
      waitHeartbeat()
    end
    return nil
  end

  local function runDiamondGlide(ctx, p2, maxDur)
    if not p2 then
      return
    end
    task.wait(0.3)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      return
    end
    if not Atlas.Movement.SpecialActions.Glider(ctx) then
      return
    end
    local startT = os.clock()
    while os.clock() - startT < maxDur do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local dx = p2.X - Atlas.Player.HRP.Position.X
      local dz = p2.Z - Atlas.Player.HRP.Position.Z
      if dx * dx + dz * dz < 16 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    pulseJump()
    Atlas.Movement.DeployGlider(ctx)
    return true
  end

  Atlas.Movement.SpecialActions.DiamondGlider = function(ctx, p2)
    return runDiamondGlide(ctx, p2, 2.6)
  end

  Atlas.Movement.SpecialActions.Diamond = function(ctx, p2)
    return runDiamondGlide(ctx, p2, 0.8)
  end

  local function runDiamondCamGlide(ctx, p2, upY)
    local uis = Atlas.Services and Atlas.Services.UserInputService
    local isTouchOnly = (uis and uis.TouchEnabled and not uis.KeyboardEnabled) == true
    if isTouchOnly then
      local hrp = Atlas.Player and Atlas.Player.HRP
      if hrp and hrp.Parent then
        local lookDir = Vector3.new(0, 0, (upY and upY > 0) and -1 or 1)
        pcall(function()
          hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
        end)
      end
      task.wait(0.1)
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        return
      end
      return Atlas.Movement.SpecialActions.Diamond(ctx, p2)
    end
    if Atlas.Movement.ShiftLockHelper(true, ctx) then
      return
    end
    local cam = workspace and workspace.CurrentCamera
    if cam then
      cam.CFrame = CFrame.fromMatrix(cam.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, upY, -0.5))
    end
    task.wait(0.2)
    if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
      pcall(Atlas.Movement.ShiftLockHelper, false, ctx)
      return
    end
    if Atlas.Movement.ShiftLockHelper(false, ctx) then
      return
    end
    return Atlas.Movement.SpecialActions.Diamond(ctx, p2)
  end

  Atlas.Movement.SpecialActions.Diamond1 = function(ctx, p2)
    return runDiamondCamGlide(ctx, p2, 1)
  end

  Atlas.Movement.SpecialActions.Diamond2 = function(ctx, p2)
    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(-340, 132, -378), 5) then
      return
    end
    return runDiamondCamGlide(ctx, p2, -1)
  end

  Atlas.Movement.SpecialActions.Diamond3 = function(ctx, p2)
    return runDiamondCamGlide(ctx, p2, -1)
  end

  local function jumpIfGrounded()
    local hum = Atlas.Player and Atlas.Player.Humanoid
    if not hum or not hum.Parent or hum.Health <= 0 then
      return
    end
    local st = getHumanoidStateSafe(hum)
    if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then
      return
    end
    local okJ, isJ = pcall(function() return hum.Jump end)
    if okJ and isJ then
      return
    end
    Atlas.Movement.JumpHelper()
  end

  Atlas.Movement.SpecialActions.MultiJump = function(ctx, p2)
    if not p2 then
      return
    end
    local startT = os.clock()
    while os.clock() - startT <= 2 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local curPos = Atlas.Player.HRP.Position
      local dx = p2.X - curPos.X
      local dz = p2.Z - curPos.Z
      if dx * dx + dz * dz < 16 then
        Atlas.Movement.SafeMove(0, 0)
        return true
      end
      if math.abs(curPos.Y - p2.Y) > 2 then
        jumpIfGrounded()
      end
      Atlas.Movement.SafeMove(dx, dz)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    return nil
  end

  Atlas.Movement.SpecialActions.CoconutJump = function(ctx, p2)
    if not p2 then
      return
    end
    local startT = os.clock()
    local target = p2 + Vector3.new(0, 0, 10)
    while os.clock() - startT <= 2 do
      if not Atlas.Player.IsAlive() or (ctx and ctx.cancelled) then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      local curPos = Atlas.Player.HRP.Position
      if getHumanoidStateSafe(Atlas.Player.Humanoid) == Enum.HumanoidStateType.Landed and math.abs(curPos.Y - target.Y) < 2 then
        Atlas.Movement.SafeMove(0, 0)
        return true
      end
      jumpIfGrounded()
      Atlas.Movement.SafeMove(target.X - curPos.X, target.Z - curPos.Z)
      waitRenderStep()
    end
    Atlas.Movement.SafeMove(0, 0)
    return nil
  end

  return
end
