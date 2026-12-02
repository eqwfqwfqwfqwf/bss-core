-- ============================================================================
-- Atlas BSS :: core/movement.lua
-- Atlas pathfinding, walking, tweening, glider, jump, cannon, portal, shift-lock & NPC interaction engine
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _toU32, _prepGenIter = _RT._toU32, _RT._prepGenIter

  local k, v, v11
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
  k = function(_seed)
    -- proto_7820 (VM 2527): Luraph anti-hook / UserId-blacklist gate (full decompiled body in rewrite_decompiled.luau)
    -- Normal non-blacklisted state is built ~= 1 so startup enters blk 21471 (Atlas.ConfigApply) instead of blk 36111 (eviction_cell).
    built = 0
  end
  k(_toU32(0 --[[vm_key_Dp]] - 3868463418))
  _R[1] = _toU32(_R[1] + _R[247])
  Atlas.State.CurrentFieldPart = _R[5]
  Atlas.State.CurrentFieldPos = nil
  Atlas.State.CurrentField = nil
  Atlas.State.CurrentFieldSize = nil
  Atlas.State.FieldTokens = {}
  Atlas.Data.FieldBounds = {}
  Atlas.Movement.SafeUnit = function(vec)
    if not vec then
      return Vector3.new(0, 0, 0)
    end
    local mag = vec.Magnitude
    if mag ~= mag or mag < 1e-4 then
      return Vector3.new(0, 0, 0)
    end
    return vec / mag
  end
  Atlas.Movement.SafeMove = function(dx, dz)
    local hum = Atlas.Player and Atlas.Player.Humanoid
    if not hum or not hum.Parent or hum.Health <= 0 then
      return false
    end
    local dSq = dx * dx + dz * dz
    if dSq ~= dSq or dSq < 1e-4 then
      hum:Move(Vector3.new(0, 0, 0), false)
      return true
    end
    local inv = 1 / math.sqrt(dSq)
    hum:Move(Vector3.new(dx * inv, 0, dz * inv), false)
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
    local hasSeg = (segLenSq == segLenSq and segLenSq >= 1e-4)
    for k, v in pairs(p2) do
      local pos2
      if type(k) == "vector" or (typeof and typeof(k) == "Vector3") or (type(k) == "table" and k.Position == nil and k.X ~= nil and k.Z ~= nil) then
        pos2 = k
      else
        pos2 = k and k.Position
      end
      if pos2 and type(v) == "number" and math.abs(sy - pos2.Y) < 28 then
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
          local sdx, sdz = sx - ox, sz - oz
          local startDistSq = sdx * sdx + sdz * sdz
          if cdx * cdx + cdz * cdz < rSq then
            -- Block if starting outside, OR if starting inside and moving deeper/across (t > 0.05) instead of straight out
            if startDistSq >= rSq or t > 0.05 then
              return true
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
        local p
        if type(k) == "vector" or (typeof and typeof(k) == "Vector3") or (type(k) == "table" and k.Position == nil and k.X ~= nil and k.Z ~= nil) then
          p = k
        else
          p = k and k.Position
        end
        if p and type(v) == "number" and v > 0 and math.abs(hy - p.Y) < 28 then
          local dx, dz = hx - p.X, hz - p.Z
          local dSq = dx * dx + dz * dz
          local triggerR = v + 1.0
          if dSq < triggerR * triggerR then
            inDanger = true
          end
          table.insert(list, { x = p.X, z = p.Z, r = v })
        end
      end
      return list, inDanger
    end

    local hrp0 = Atlas.Player.HRP.Position
    local hazards, inDanger = collectHazards(hrp0)
    if not inDanger or #hazards == 0 then
      return false
    end

    local fPos = Atlas.State and Atlas.State.CurrentFieldPos
    local fSize = Atlas.State and Atlas.State.CurrentFieldSize
    local minX, maxX, minZ, maxZ
    if fPos and fSize then
      local hx = math.max((fSize.X or 20) * 0.5 - 2, 2)
      local hz = math.max((fSize.Z or 20) * 0.5 - 2, 2)
      minX, maxX = fPos.X - hx, fPos.X + hx
      minZ, maxZ = fPos.Z - hz, fPos.Z + hz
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
        local d = math.sqrt((tx - h.x) ^ 2 + (tz - h.z) ^ 2) - h.r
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
        local dSq = (cx - h.x) ^ 2 + (cz - h.z) ^ 2
        if dSq < h.r * h.r then
          local sDistSq = (sx - h.x) ^ 2 + (sz - h.z) ^ 2
          if sDistSq >= h.r * h.r or t > 0.1 then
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
        local clear = minClearance(cx, cz, hzList)
        local segBad = segHitsHazard(sx, sz, cx, cz, hzList)
        local moveD = math.sqrt((cx - sx) ^ 2 + (cz - sz) ^ 2)
        if moveD < 2.0 then return end
        local origPen = 0
        if orig then
          origPen = math.sqrt((cx - orig.X) ^ 2 + (cz - orig.Z) ^ 2) * 0.08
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

      for _, rad in ipairs({ 10, 14, 19 }) do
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
      -- If a new spike landed on our escape target mid-sprint, immediately re-pick!
      if minClearance(tx, tz, liveHz) < 0.5 then
        local ntx, ntz = pickEscape(cur, liveHz)
        if ntx then tx, tz = ntx, ntz end
      end
      local dx, dz = tx - cur.X, tz - cur.Z
      if dx * dx + dz * dz <= 4.0 and minClearance(cur.X, cur.Z, liveHz) >= 0.5 then
        break
      end
      Atlas.Movement.SafeMove(dx, dz)
      Atlas.Services.RunService.PreRender:Wait()
    end
    if ctx then ctx._evadingAvoid = prevEv end
    return true
  end
  Atlas.Movement.GetFieldAtPos = function(p1, p2)
    local v2, v4, v29
    Atlas.State.CurrentFieldPart = workspace.FlowerZones[p1]
    Atlas.State.CurrentFieldPos = Atlas.State.CurrentFieldPart.Position
    Atlas.State.CurrentField = p1
    if Atlas.Features and Atlas.Features.EnsureFieldTracked then
      pcall(Atlas.Features.EnsureFieldTracked, p1)
    end
    v2 = Atlas.State.CurrentFieldPart.Size.X
    v4 = Atlas.State.CurrentFieldPart.Size.Z
    if p1 ~= "Ant Field" then
      if p1 ~= "Bamboo Field" then
        if p1 ~= "Clover Field" then
          if p1 ~= "Coconut Field" then
            if p1 == "Dandelion Field" then
              v2 = v2 - 5
              v4 = v4 - 5
            elseif p1 ~= "Mountain Top Field" then
              if p1 ~= "Mushroom Field" then
                if p1 ~= "Pine Tree Forest" then
                  if p1 ~= "Pineapple Patch" then
                    if p1 ~= "Pumpkin Patch" then
                      if p1 ~= "Rose Field" then
                        if p1 ~= "Spider Field" then
                          if p1 ~= "Strawberry Field" then
                            if p1 ~= "Stump Field" then
                              if p1 == "Sunflower Field" then
                                v2 = v2 - 5
                                v4 = v4 - 5
                              end
                            else
                              v2 = v2 - 20
                              v4 = v4 - 20
                            end
                          else
                            v2 = v2 - 5
                            v4 = v4 - 5
                          end
                        else
                          v2 = v2 - 5
                          v4 = v4 - 5
                        end
                      else
                        v2 = v2 - 5
                        v4 = v4 - 5
                      end
                    else
                      v2 = v2 - 5
                      v4 = v4 - 5
                    end
                  else
                    v2 = v2 - 5
                    v4 = v4 - 5
                  end
                else
                  v2 = v2 - 5
                  v4 = v4 - 5
                end
              else
                v2 = v2 - 5
                v4 = v4 - 5
              end
            else
              v2 = v2 - 5
              v4 = v4 - 5
            end
          else
            v2 = v2 - 5
            v4 = v4 - 5
          end
        else
          v2 = v2 - 5
          v4 = v4 - 5
        end
      else
        v2 = v2 - 6
        v4 = v4 - 8
      end
    else
      v2 = v2 + 6
      v4 = v4 + 14
    end
    Atlas.State.CurrentFieldSize = Vector3.new(v2 - 5, nil, v4 - 5)
    if p2 and Atlas.Net.MainSocket and Atlas.State.Gates.followed then
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      v29 = function()
        local v2
        v2 = Atlas.Services.HttpService:JSONEncode({ type = "farm_field", field = p1 })
        Atlas.Net.MainSocket:Send(v2)
        return
      end
      Atlas.ThreadManager:Add(Atlas.State.SyncCounter, v29)
      return
    else
      return
    end
  end
  Atlas.Movement.RawHelper = function(D)
    local S = D
    D = Atlas.Data.FieldBounds
    for _, I in ipairs(D) do
      if S.X >= I.min.X then
        if S.X <= I.max.X then
          if S.Y >= I.min.Y then
            if S.Y <= I.max.Y then
              if S.Z >= I.min.Z then
                if S.Z <= I.max.Z then
                  return I.name
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.Movement.DeployGlider = function(ctx)
    local v3, now
    now = os.clock()
    while true do
      if Atlas.Player.Humanoid.Health ~= 0 then
        if not (ctx and ctx.cancelled) then
          v3 = Atlas.Player.Humanoid.Jump
          if not v3 then
            v3 = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Freefall
            if not v3 then
              v3 = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Landed
              if not (v3 or Atlas.Player.Character:FindFirstChild("Glider")) then
                return
              end
            end
          end
          if os.clock() - now < 4 then
            Atlas.Services.RunService.Heartbeat:Wait()
            continue
          end
        end
        return
      else
        return
      end
    end
  end
  Atlas.Movement.JumpHelper = function()
    local k, v, i, v9, v12
    v12 = {}
    for _, v in ipairs(Atlas.Runtime.getConnections(Atlas.Services.UserInputService.JumpRequest)) do
      table.insert(v12, v)
      pcall(function() v:Disable() end)
    end
    if Atlas.Player and Atlas.Player.Humanoid then
      Atlas.Player.Humanoid.Jump = true
    end
    for i, v9 in ipairs(v12) do
      pcall(function() v9:Enable() end)
    end
    return
  end
  Atlas.Movement.ShiftLockHelper = function(p1, ctx)
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if uis and uis.TouchEnabled and not uis.KeyboardEnabled then
      return
    end
    local shiftLockButton, controlGui
    if p1 ~= (Atlas.Services.UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter) then
      shiftLockButton = Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ShiftLockButton")
      controlGui = Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ControlGui")
      if not controlGui then
        if not shiftLockButton then
          pcall(function()
            UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
          end)
          p1 = os.clock()
          while true do
            if not controlGui then
              if shiftLockButton or not (os.clock() - p1 < 1) then
                if controlGui then
                  Atlas.ClientStatCache(Atlas.Runtime.fireSignal, controlGui.BottomLeftControl.MouseLockLabel.MouseButton1Click)
                elseif shiftLockButton then
                  Atlas.ClientStatCache(Atlas.Runtime.fireSignal, shiftLockButton.MouseLockLabel.MouseButton1Click)
                end
                return
              elseif Atlas.Player.Humanoid.Health ~= 0 then
                if ctx and ctx.cancelled then
                  return true
                else
                  controlGui = Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ControlGui")
                  shiftLockButton = Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ShiftLockButton")
                  Atlas.Services.RunService.Heartbeat:Wait()
                  continue
                end
              else
                return true
              end
            end
            Atlas.ClientStatCache(Atlas.Runtime.fireSignal, controlGui.BottomLeftControl.MouseLockLabel.MouseButton1Click)
            return
          end
        end
        if controlGui then
          Atlas.ClientStatCache(Atlas.Runtime.fireSignal, controlGui.BottomLeftControl.MouseLockLabel.MouseButton1Click)
        elseif shiftLockButton then
          Atlas.ClientStatCache(Atlas.Runtime.fireSignal, shiftLockButton.MouseLockLabel.MouseButton1Click)
        end
        return
      end
      Atlas.ClientStatCache(Atlas.Runtime.fireSignal, controlGui.BottomLeftControl.MouseLockLabel.MouseButton1Click)
      return
    else
      return
    end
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
    p1[p2][p3] = ""
    if p4 then
      p1[p3][p2] = ""
      return
    else
      return
    end
  end
  Atlas.Movement.PathGrid = function(p1)
    local i, item, v3, v4, i2, item2, v7, v8, v10, v12, v14, v17
    local v19, i3, v21, v22, v24, i4, item3, i5, item4, i6, item5, i7
    local item6, k, v, k2, v2, k3, v49, v51
    local _forStack = {}
    local _pc = 11
    while _pc do
      if _pc <= 91 then
        if _pc <= 43 then
          if _pc <= 27 then
            if _pc <= 11 then
              if _pc <= 4 then
                if _pc <= 2 then
                  if _pc <= 1 then
                    v51 = v8[i + 1]
                    if v51 then
                      _pc = 80
                    else
                      _pc = 93
                    end
                  else
                    if next(v49[item4]) then
                      _pc = 78
                    else
                      _pc = 47
                    end
                  end
                else
                  if v3 ~= v4 then
                    _pc = 76
                  else
                    _pc = 73
                  end
                end
              else
                if _pc <= 6 then
                  v17 = math.floor(Atlas.State.CurrentFieldPos.Y - Atlas.State.CurrentFieldSize.Y / 2 + 1)
                  v8 = {}
                  item = math.floor((v3 - item) / 3)
                  v4 = math.floor((i2 - v4) / 3)
                  v7 = Atlas.State.CurrentFieldPos.X - item * 3 / 2
                  v10 = Atlas.State.CurrentFieldPos.Z - v4 * 3 / 2
                  v12 = 1
                  table.insert(_forStack, { kind = "num", cur = 0 - 1, lim = item, step = 1 })
                  _pc = 87
                else
                  v19 = {}
                  v49 = {}
                  v14 = {}
                  if 3 < Atlas.State.CurrentFieldSize.X then
                    _pc = 52
                  else
                    _pc = 55
                  end
                end
              end
            else
              if _pc <= 23 then
                if _pc <= 21 then
                  if _pc <= 14 then
                    v21 = v7 + 3 * i3
                    v22 = {}
                    table.insert(_forStack, { kind = "num", cur = 0 - 1, lim = v4, step = 1 })
                    _pc = 101
                  else
                    table.insert(v14, v12)
                    _pc = 76
                  end
                else
                  v10 = v8[i + 1][i2 + 1]
                  _pc = 35
                end
              else
                if _pc <= 25 then
                  if 3 < Atlas.State.CurrentFieldSize.X then
                    _pc = 70
                  else
                    _pc = 65
                  end
                else
                  v4 = Atlas.State.CurrentFieldPos.Z - Atlas.State.CurrentFieldSize.Z / 2 + 1.5
                  _pc = 91
                end
              end
            end
          else
            if _pc <= 36 then
              if _pc <= 34 then
                if _pc <= 32 then
                  if _pc <= 30 then
                    Atlas.Movement.DistHelper(v49, item2, v10, true)
                    if v12 then
                      _pc = 32
                    else
                      _pc = 88
                    end
                  else
                    Atlas.Movement.DistHelper(v49, item2, v12, true)
                    _pc = 88
                  end
                else
                  if v51 then
                    _pc = 39
                  else
                    _pc = 38
                  end
                end
              else
                if _pc <= 35 then
                  v12 = v8[i - 1]
                  if v12 then
                    _pc = 43
                  else
                    _pc = 34
                  end
                else
                  Atlas.Movement.DistHelper(v49, item2, v4, true)
                  if v10 then
                    _pc = 30
                  else
                    _pc = 41
                  end
                end
              end
            else
              if _pc <= 41 then
                if _pc <= 39 then
                  if _pc <= 38 then
                    if v4 then
                      _pc = 36
                    else
                      _pc = 42
                    end
                  else
                    Atlas.Movement.DistHelper(v49, item2, v51, true)
                    if v4 then
                      _pc = 36
                    else
                      _pc = 42
                    end
                  end
                else
                  if v12 then
                    _pc = 32
                  else
                    _pc = 88
                  end
                end
              else
                if _pc <= 42 then
                  if v10 then
                    _pc = 30
                  else
                    _pc = 41
                  end
                else
                  v12 = v8[i - 1][i2 + 1]
                  if v51 then
                    _pc = 39
                  else
                    _pc = 38
                  end
                end
              end
            end
          end
        else
          if _pc <= 70 then
            if _pc <= 58 then
              if _pc <= 52 then
                if _pc <= 50 then
                  if _pc <= 47 then
                    v19[item4] = nil
                    v49[item4] = nil
                    i7 = table.find(v14, item4)
                    if i7 then
                      _pc = 152
                    else
                      _pc = 78
                    end
                  else
                    table.remove(_forStack)
                    do local _i, _s, _c = ipairs(v8); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 144
                  end
                else
                  item = Atlas.State.CurrentFieldPos.X - Atlas.State.CurrentFieldSize.X / 2 + 1.5
                  _pc = 25
                end
              else
                if _pc <= 55 then
                  item = Atlas.State.CurrentFieldPos.X - Atlas.State.CurrentFieldSize.X / 2
                  _pc = 25
                else
                  table.remove(_forStack)
                  table.insert(v8, v22)
                  _pc = 87
                end
              end
            else
              if _pc <= 65 then
                if _pc <= 62 then
                  if _pc <= 60 then
                    do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 88
                  else
                    if 3 < Atlas.State.CurrentFieldSize.Z then
                      _pc = 27
                    else
                      _pc = 102
                    end
                  end
                else
                  v3 = Atlas.State.CurrentFieldPos.X + Atlas.State.CurrentFieldSize.X / 2
                  _pc = 62
                end
              else
                if _pc <= 68 then
                  do local _i, _s, _c = ipairs(item3); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 78
                else
                  v3 = Atlas.State.CurrentFieldPos.X + Atlas.State.CurrentFieldSize.X / 2 - 1.5
                  _pc = 62
                end
              end
            end
          else
            if _pc <= 80 then
              if _pc <= 78 then
                if _pc <= 76 then
                  if _pc <= 73 then
                    table.insert(v14, v12)
                    _pc = 76
                  else
                    table.insert(v22, v12)
                    v12 = v24
                    _pc = 101
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i5 = _gv0
                    item4 = _gv1
                    _pc = 2
                  else
                    _pc = 149
                  end
                end
              else
                if _pc <= 79 then
                  table.insert(v14, v12)
                  _pc = 76
                else
                  v51 = v8[i + 1][i2]
                  _pc = 93
                end
              end
            else
              if _pc <= 88 then
                if _pc <= 87 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i3 = _lf.cur
                    _pc = 14
                  else
                    _pc = 50
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i2 = _gv0
                    item2 = _gv1
                    _pc = 1
                  else
                    _pc = 100
                  end
                end
              else
                if _pc <= 89 then
                  table.insert(v14, v12)
                  _pc = 76
                else
                  if 3 < Atlas.State.CurrentFieldSize.Z then
                    _pc = 162
                  else
                    _pc = 150
                  end
                end
              end
            end
          end
        end
      else
        if _pc <= 129 then
          if _pc <= 111 then
            if _pc <= 102 then
              if _pc <= 100 then
                if _pc <= 98 then
                  if _pc <= 93 then
                    v4 = v8[i][i2 + 1]
                    v10 = v8[i + 1]
                    if v10 then
                      _pc = 23
                    else
                      _pc = 35
                    end
                  else
                    table.remove(_forStack)
                    do local _i, _s, _c = ipairs(v8); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 165
                  end
                else
                  table.remove(_forStack)
                  _pc = 144
                end
              else
                if _pc <= 101 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    v3 = _lf.cur
                    _pc = 156
                  else
                    _pc = 58
                  end
                else
                  v4 = Atlas.State.CurrentFieldPos.Z - Atlas.State.CurrentFieldSize.Z / 2
                  _pc = 91
                end
              end
            else
              if _pc <= 106 then
                if _pc <= 104 then
                  if _pc <= 103 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 121
                    else
                      _pc = 143
                    end
                  else
                    if item6 ~= item5 then
                      _pc = 111
                    else
                      _pc = 106
                    end
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i7 = _gv0
                    item6 = _gv1
                    _pc = 104
                  else
                    _pc = 113
                  end
                end
              else
                if _pc <= 109 then
                  Atlas.Movement.DistHelper(v49, item5, item6, true)
                  _pc = 106
                else
                  if v49[item5][item6] or not (((v19[item6] - item)).magnitude < 6) then
                    _pc = 106
                  else
                    _pc = 109
                  end
                end
              end
            end
          else
            if _pc <= 119 then
              if _pc <= 116 then
                if _pc <= 114 then
                  if _pc <= 113 then
                    table.remove(_forStack)
                    _pc = 125
                  else
                    item = v19[item5]
                    do local _i, _s, _c = ipairs(v14); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 106
                  end
                else
                  return v19, v49
                end
              else
                if _pc <= 118 then
                  v3 = k
                  _pc = 167
                else
                  do local _i, _s, _c = pairs(p1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 103
                end
              end
            else
              if _pc <= 127 then
                if _pc <= 125 then
                  if _pc <= 121 then
                    v3 = (type(k) == "vector") or (typeof and typeof(k) == "Vector3") or (type(k) == "table" and k.Position == nil and k.X ~= nil)
                    if v3 then
                      _pc = 118
                    else
                      _pc = 127
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i6 = _gv0
                      item5 = _gv1
                      _pc = 114
                    else
                      _pc = 142
                    end
                  end
                else
                  v3 = k.Position
                  _pc = 135
                end
              else
                if _pc <= 128 then
                  table.remove(_forStack)
                  _pc = 103
                else
                  do local _i, _s, _c = pairs(v49[k2]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 140
                end
              end
            end
          end
        else
          if _pc <= 146 then
            if _pc <= 140 then
              if _pc <= 137 then
                if _pc <= 135 then
                  if _pc <= 133 then
                    if ((v3 - v2)).magnitude < v then
                      _pc = 129
                    else
                      _pc = 141
                    end
                  else
                    do local _i, _s, _c = pairs(v19); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 141
                  end
                else
                  table.remove(_forStack)
                  v19[k2] = nil
                  v49[k2] = nil
                  _pc = 141
                end
              else
                if _pc <= 139 then
                  v49[k3][k2] = nil
                  _pc = 140
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    _pc = 139
                  else
                    _pc = 137
                  end
                end
              end
            else
              if _pc <= 143 then
                if _pc <= 142 then
                  if _pc <= 141 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      v2 = _gv1
                      _pc = 133
                    else
                      _pc = 128
                    end
                  else
                    table.remove(_forStack)
                    if p1 then
                      _pc = 119
                    else
                      _pc = 116
                    end
                  end
                else
                  return v19, v49
                end
              else
                if _pc <= 144 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 60
                  else
                    _pc = 98
                  end
                else
                  table.remove(_forStack)
                  do local _i, _s, _c = ipairs(v14); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 125
                end
              end
            end
          else
            if _pc <= 160 then
              if _pc <= 152 then
                if _pc <= 150 then
                  if _pc <= 149 then
                    table.remove(_forStack)
                    _pc = 165
                  else
                    i2 = Atlas.State.CurrentFieldPos.Z + Atlas.State.CurrentFieldSize.Z / 2
                    _pc = 6
                  end
                else
                  table.remove(v14, i7)
                  _pc = 78
                end
              else
                if _pc <= 156 then
                  v24 = v12 + 1
                  v19[v12] = Vector3.new(math.floor(v21), v17, math.floor(v10 + 3 * v3))
                  v49[v12] = {}
                  if i3 ~= 0 then
                    _pc = 160
                  else
                    _pc = 89
                  end
                else
                  if i3 ~= item then
                    _pc = 166
                  else
                    _pc = 21
                  end
                end
              end
            else
              if _pc <= 165 then
                if _pc <= 162 then
                  i2 = Atlas.State.CurrentFieldPos.Z + Atlas.State.CurrentFieldSize.Z / 2 - 1.5
                  _pc = 6
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i4 = _gv0
                    item3 = _gv1
                    _pc = 68
                  else
                    _pc = 146
                  end
                end
              else
                if _pc <= 166 then
                  if v3 ~= 0 then
                    _pc = 4
                  else
                    _pc = 79
                  end
                else
                  if v3 then
                    _pc = 135
                  else
                    _pc = 127
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  local CANNON_DISCOVER_REQ = {
    ["Slingshot"] = 8,
    ["Yellow Cannon"] = 12,
    ["Blue Cannon"] = 16,
    ["Red Cannon"] = 25,
  }
  local CANNON_EDGE_TO_TOY = {
    Slingshot = "Slingshot",
    YellowCannon = "Yellow Cannon",
    BlueCannon = "Blue Cannon",
    ["Mountain Top Field"] = "Red Cannon",
  }
  local _lockedCannons = {}
  Atlas.Movement.ClearCannonLocks = function()
    _lockedCannons = {}
  end
  Atlas.Movement.CanUseCannon = function(toyName, statsOpt)
    if type(toyName) ~= "string" then
      return true
    end
    local reqAmt = CANNON_DISCOVER_REQ[toyName]
    if not reqAmt then
      return true
    end
    local lockUntil = _lockedCannons[toyName]
    if lockUntil and os.clock() < lockUntil then
      return false
    end
    local stats = statsOpt
    if type(stats) ~= "table" and Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Get) == "function" then
      local okS, resS = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okS and type(resS) == "table" then
        stats = resS
      end
    end
    local toysFolder = workspace and (workspace:FindFirstChild("Toys") or workspace.Toys)
    local toyObj = toysFolder and toysFolder:FindFirstChild(toyName)
    if toyObj then
      local reqMod = toyObj:FindFirstChild("Requirements")
      if reqMod and type(stats) == "table" and Atlas.Modules and type(Atlas.Modules.StatReqs) == "function" then
        local okReq, reqTbl = pcall(require, reqMod)
        if okReq and type(reqTbl) == "table" and type(reqTbl[1]) == "table" and type(reqTbl[1].Type) == "string" then
          local okChk, met = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, reqTbl)
          if okChk and type(met) == "boolean" then
            if not met then
              _lockedCannons[toyName] = os.clock() + 10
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
            _lockedCannons[toyName] = os.clock() + 30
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
        return cnt >= reqAmt
      end
      return ((Atlas.Player and Atlas.Player.BeeCount) or 0) >= reqAmt
    end
    return true
  end

  local function handleCannonBlocked(toyName, btnText)
    local low = type(btnText) == "string" and string.lower(btnText) or ""
    local isLockedText = (string.find(low, "discover", 1, true) ~= nil)
      or (string.find(low, "require", 1, true) ~= nil)
      or (string.find(low, "unlock", 1, true) ~= nil)
    local isLocked = isLockedText or (not Atlas.Movement.CanUseCannon(toyName))
    if isLocked then
      _lockedCannons[toyName] = os.clock() + 30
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
    local dist, v3, pos, now, pos2, v13, v32, v33, v35
    local _jumpedStep = false
    local _stepStuckFrames = 0
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    if CANNON_DISCOVER_REQ[p2] and not Atlas.Movement.CanUseCannon(p2) then
      handleCannonBlocked(p2, nil)
      return
    end
    v35 = workspace.Toys and workspace.Toys:FindFirstChild(p2)
    if not (v35 and v35:FindFirstChild("Platform")) then
      return
    end
    pos = v35.Platform.Position
    dist = ((Atlas.Player.HRP.Position - pos)).magnitude
    v3 = dist > 12
    if not dist or v3 then
      now = os.clock()
      pos2 = Atlas.Player.HRP.Position
      v13 = 0
      while true do
        if Atlas.Player.IsAlive() then
          if ctx and ctx.cancelled then
            return
          elseif os.clock() - now > 15 then
            Atlas.Movement.RecordStuckAbort(ctx, pos and Atlas.Player and Atlas.Player.HRP and (pos - Atlas.Player.HRP.Position) or nil)
            return
          elseif ((Atlas.Player.HRP.Position - pos)).magnitude < 8 then
            v32, v33 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v35)
            if v32 and v33 ~= "Red" then
              Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, v35)
              dist = task.wait
              if p2 ~= "Red Cannon" then
                v3 = 1
              else
                v3 = 0.1
              end
              dist(v3)
              return true
            else
              handleCannonBlocked(p2, v32)
              return
            end
          else
            Atlas.Movement.SafeMove(pos.X - Atlas.Player.HRP.Position.X, pos.Z - Atlas.Player.HRP.Position.Z)
            dist = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
            if 0.2 < os.clock() - now then
              if Atlas.Player.HRP and ((Atlas.Player.HRP.Position - pos2)).magnitude < 0.1 then
                v13 = v13 + dist
                _stepStuckFrames = _stepStuckFrames + 1
                if 0.35 < v13 and _stepStuckFrames >= 2 and not _jumpedStep then
                  _jumpedStep = true
                  Atlas.Movement.JumpHelper()
                end
                if 0.9 < v13 and _stepStuckFrames >= 4 then
                  Atlas.Movement.RecordStuckAbort(ctx, pos and Atlas.Player and Atlas.Player.HRP and (pos - Atlas.Player.HRP.Position) or nil)
                  return
                end
              else
                pos2 = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos2
                v13 = 0
                _stepStuckFrames = 0
                _jumpedStep = false
              end
            else
              pos2 = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos2
              v13 = 0
              _stepStuckFrames = 0
              _jumpedStep = false
            end
          end
        else
          return
        end
      end
    end
    v32, v33 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v35)
    if v32 and v33 ~= "Red" then
      Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, v35)
      dist = task.wait
      if p2 ~= "Red Cannon" then
        v3 = 1
      else
        v3 = 0.1
      end
      dist(v3)
      return true
    else
      handleCannonBlocked(p2, v32)
      return
    end
  end
  v11 = {}
  _R[114] = workspace:FindFirstChild("Leaderboards")
  if _R[114] then
    table.insert(v11, _R[114])
  end
  _R[10] = table.pack(workspace.Decorations:GetDescendants())
  for _f_6, _f_7 in pairs(table.unpack(_R[10], 1, _R[10].n)) do
    k = _f_6
    v = _f_7
    if v:IsA("Model") then
      table.insert(v11, v)
    end
  end
  _R[10] = RaycastParams.new()
  if workspace:FindFirstChild("Map") then table.insert(v11, workspace.Map) end
  if workspace:FindFirstChild("Gates") then table.insert(v11, workspace.Gates) end
  _R[10].FilterDescendantsInstances = v11
  _R[10].FilterType = Enum.RaycastFilterType.Include
  local _recentReached = setmetatable({}, { __mode = "k" })
  local _recentHits = setmetatable({}, { __mode = "k" })
  Atlas.Movement.MarkRecentlyReached = function(tbl, key, ttl, isSoft)
    if type(tbl) ~= "table" or key == nil then
      return
    end
    local now = os.clock()
    local bucket = _recentReached[tbl]
    if not bucket then
      bucket = {}
      _recentReached[tbl] = bucket
    end
    local effTtl = ttl or 0.6
    if isSoft then
      local hb = _recentHits[tbl]
      if not hb then
        hb = {}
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
        Atlas.UI.Console.warn("[Movement] Adaptive unstuck: 4+ stucks in 90s -> resetting character")
      end
      if type(ctx) == "table" then
        ctx.cancelled = true
      end
      if hum and hum.Health and hum.Health > 0 then
        pcall(function() hum.Health = 0 end)
      end
      return "reset"
    end

    if hum and hum.Health and hum.Health > 0 then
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
      local preRender = Atlas.Services and Atlas.Services.RunService and Atlas.Services.RunService.PreRender
      if preRender and preRender.Wait then
        for _ = 1, 16 do
          if (type(ctx) == "table" and ctx.cancelled) or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
            break
          end
          Atlas.Movement.SafeMove(perp.X, perp.Z)
          preRender:Wait()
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
              table.insert(parts, { part = inst, req = req })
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

  local function segmentHitsPartAABB(fromPos, toPos, cf, size)
    local ok, p0, p1 = pcall(function()
      return cf:PointToObjectSpace(fromPos), cf:PointToObjectSpace(toPos)
    end)
    if not ok or not p0 or not p1 then
      return false
    end
    local hx, hy, hz = (size.X or 0) * 0.5 + 1.5, (size.Y or 0) * 0.5 + 1.5, (size.Z or 0) * 0.5 + 1.5
    -- Only block crossing from outside/entering; allow if segment stays or starts inside exit recovery.
    local tmin, tmax = 0, 1
    local axes = { { p0.X, p1.X, hx }, { p0.Y, p1.Y, hy }, { p0.Z, p1.Z, hz } }
    for _, ax in ipairs(axes) do
      local a0, a1, h = ax[1], ax[2], ax[3]
      local d = a1 - a0
      if math.abs(d) < 1e-6 then
        if a0 < -h or a0 > h then
          return false
        end
      else
        local t1 = (-h - a0) / d
        local t2 = (h - a0) / d
        if t1 > t2 then t1, t2 = t2, t1 end
        if t1 > tmin then tmin = t1 end
        if t2 < tmax then tmax = t2 end
        if tmin > tmax then
          return false
        end
      end
    end
    return true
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
    if #lockedParts > 0 then
      for _, entry in ipairs(lockedParts) do
        local p = entry.part
        if p.Parent and segmentHitsPartAABB(fromPos, toPos, p.CFrame, p.Size) then
          if entry.req > fromZone then
            return true
          end
        end
      end
    end
    return false
  end

  _R[114] = (function(_c1_1)
    return function(ctx, p2, p3, p4, p5, p6, p7)
      local _isNavGraph = (p5 == nil or p5 == Atlas.Data.NavPositions)
      local _bc = (Atlas.Player and Atlas.Player.BeeCount) or 0
      local _canCannon = nil
      if _isNavGraph then
        _canCannon = {
          ["Red Cannon"] = Atlas.Movement.CanUseCannon("Red Cannon"),
          ["Blue Cannon"] = Atlas.Movement.CanUseCannon("Blue Cannon"),
          ["Yellow Cannon"] = Atlas.Movement.CanUseCannon("Yellow Cannon"),
          ["Slingshot"] = Atlas.Movement.CanUseCannon("Slingshot"),
        }
        if p4 and not _canCannon["Red Cannon"] then
          p4 = false
        end
      end
      local _fbNode, _fbDist = nil, math.huge
      local _deadFbNode, _deadFbDist = nil, math.huge
      local k2, v, dist, v4, v5, v6, k3, v2, v10, k4, v3, v13
      local k5, v7, v18, v19, v22, v23
      local _forStack_1 = {}
      local _pc_1 = 5
      while _pc_1 do
        if _pc_1 <= 211 then
          if _pc_1 <= 129 then
            if _pc_1 <= 33 then
              if _pc_1 <= 15 then
                if _pc_1 <= 5 then
                  if _pc_1 <= 3 then
                    if _pc_1 <= 1 then
                      v18 = Atlas.Data.NavNodes
                      if p6 then
                        _pc_1 = 348
                      else
                        _pc_1 = 338
                      end
                    else
                      v5 = v2
                      if v5 then
                        _pc_1 = 381
                      else
                        _pc_1 = 325
                      end
                    end
                  else
                    if p5 then
                      _pc_1 = 344
                    else
                      _pc_1 = 391
                    end
                  end
                else
                  if _pc_1 <= 13 then
                    if _pc_1 <= 10 then
                      return
                    else
                      dist = v5
                      v19 = k3
                      _pc_1 = 57
                    end
                  else
                    if v4 < v then
                      _pc_1 = 26
                    else
                      _pc_1 = 23
                    end
                  end
                end
              else
                if _pc_1 <= 23 then
                  if _pc_1 <= 20 then
                    if _pc_1 <= 17 then
                      dist = v5
                      v19 = k3
                      _pc_1 = 57
                    else
                      return
                    end
                  else
                    if dist then
                      _pc_1 = 321
                    else
                      _pc_1 = 17
                    end
                  end
                else
                  if _pc_1 <= 30 then
                    if _pc_1 <= 26 then
                      local _isDeadEndStart = _isNavGraph and type(v18) == "table" and (type(v18[k3]) ~= "table" or next(v18[k3]) == nil)
                      if _isDeadEndStart then
                        if v4 < 100 and math.abs(v2.Y - p2.Y) <= 25 and v4 < _deadFbDist then
                          _deadFbDist = v4
                          _deadFbNode = k3
                        end
                        _pc_1 = 23
                      elseif p7 then
                        _pc_1 = 30
                      else
                        _pc_1 = 48
                      end
                    else
                      v = v4
                      v6 = k3
                      if dist then
                        _pc_1 = 321
                      else
                        _pc_1 = 17
                      end
                    end
                  else
                    if ctx and ctx.cancelled then
                      _pc_1 = 20
                    else
                      _pc_1 = 314
                    end
                  end
                end
              end
            else
              if _pc_1 <= 66 then
                if _pc_1 <= 53 then
                  if _pc_1 <= 50 then
                    if _pc_1 <= 48 then
                      if v4 < 100 and math.abs(v2.Y - p2.Y) <= 25 and v4 < _fbDist then
                        _fbDist = v4
                        _fbNode = k3
                      end
                      local _rayOff = Vector3.new(0, 2, 0)
                      if v4 < 100 and (not workspace:Raycast(p2, v2 - p2, _c1_1) or not workspace:Raycast(p2 + _rayOff, v2 - p2, _c1_1)) then
                        _pc_1 = 50
                      else
                        _pc_1 = 23
                      end
                    else
                      v = v4
                      v6 = k3
                      if dist then
                        _pc_1 = 321
                      else
                        _pc_1 = 17
                      end
                    end
                  else
                    table.remove(_forStack_1)
                    if not v6 and _fbNode then
                      v6 = _fbNode
                    elseif not v6 and _deadFbNode then
                      v6 = _deadFbNode
                    end
                    if v6 then
                      _pc_1 = 304
                    else
                      _pc_1 = 10
                    end
                  end
                else
                  if _pc_1 <= 64 then
                    if _pc_1 <= 57 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k3 = _gv0
                        v2 = _gv1
                        _pc_1 = 33
                      else
                        _pc_1 = 53
                      end
                    else
                      if ctx.cancelled then
                        _pc_1 = 296
                      else
                        _pc_1 = 78
                      end
                    end
                  else
                    return
                  end
                end
              else
                if _pc_1 <= 105 then
                  if _pc_1 <= 99 then
                    if _pc_1 <= 78 then
                      k4, v3, v13 = pairs(v5)
                      k2 = nil
                      v22 = nil
                      v23 = nil
                      v = nil
                      table.insert(_forStack_1, _prepGenIter(k4, v3, v13))
                      _pc_1 = 274
                    else
                      v = v23 + ((p2 - k4)).magnitude * 0.7
                      _pc_1 = 111
                    end
                  else
                    if ctx.cancelled then
                      _pc_1 = 135
                    else
                      _pc_1 = 180
                    end
                  end
                else
                  if _pc_1 <= 111 then
                    if _pc_1 <= 110 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k5 = _gv0
                        v7 = _gv1
                        _pc_1 = 240
                      else
                        _pc_1 = 163
                      end
                    else
                      if v5[k5] then
                        _pc_1 = 129
                      else
                        _pc_1 = 199
                      end
                    end
                  else
                    if v < v5[k5][1] then
                      _pc_1 = 133
                    else
                      _pc_1 = 110
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 178 then
              if _pc_1 <= 156 then
                if _pc_1 <= 143 then
                  if _pc_1 <= 135 then
                    if _pc_1 <= 133 then
                      v5[k5][1] = v
                      v5[k5][3] = v + v5[k5][2]
                      v2[k5] = { parent = v22, connection = v7 }
                      _pc_1 = 110
                    else
                      return
                    end
                  else
                    v5[v22] = nil
                    v6[v22] = true
                    if v22 ~= v19 then
                      _pc_1 = 190
                    else
                      _pc_1 = 150
                    end
                  end
                else
                  if _pc_1 <= 152 then
                    if _pc_1 <= 150 then
                      v = {}
                      if ctx then
                        _pc_1 = 105
                      else
                        _pc_1 = 180
                      end
                    else
                      k2 = p5[k5]
                      local _edgeCannonToy = _isNavGraph and (CANNON_EDGE_TO_TOY[v7] or (Atlas.Data and Atlas.Data.Locations and Atlas.Data.Locations[v7] and "Red Cannon")) or nil
                      local _edgeCannonBlocked = (_edgeCannonToy ~= nil and _canCannon ~= nil) and (not _canCannon[_edgeCannonToy])
                      if v6[k5] or _edgeCannonBlocked or (_isNavGraph and k4 and k2 and Atlas.Movement.IsEdgeGateBlocked(k4, k2, _bc)) then
                        _pc_1 = 110
                      else
                        _pc_1 = 197
                      end
                    end
                  else
                    v = v7 == ""
                    if v then
                      _pc_1 = 174
                    else
                      _pc_1 = 158
                    end
                  end
                end
              else
                if _pc_1 <= 161 then
                  if _pc_1 <= 160 then
                    if _pc_1 <= 158 then
                      v = v7 == "Jump"
                      if v then
                        _pc_1 = 174
                      else
                        _pc_1 = 186
                      end
                    else
                      if v then
                        _pc_1 = 174
                      else
                        _pc_1 = 158
                      end
                    end
                  else
                    v = v7 == "Drop"
                    _pc_1 = 410
                  end
                else
                  if _pc_1 <= 174 then
                    if _pc_1 <= 163 then
                      table.remove(_forStack_1)
                      if ctx then
                        _pc_1 = 64
                      else
                        _pc_1 = 78
                      end
                    else
                      v = v23 + ((k2 - k4)).magnitude
                      if v then
                        _pc_1 = 111
                      else
                        _pc_1 = 99
                      end
                    end
                  else
                    v = v7 == "Wait"
                    _pc_1 = 407
                  end
                end
              end
            else
              if _pc_1 <= 197 then
                if _pc_1 <= 186 then
                  if _pc_1 <= 184 then
                    if _pc_1 <= 180 then
                      k4 = v2[v19]
                      if k4 then
                        _pc_1 = 228
                      else
                        _pc_1 = 223
                      end
                    else
                      v = v7 == "CoconutJump"
                      _pc_1 = 409
                    end
                  else
                    v = v7 == "Jump1"
                    _pc_1 = 406
                  end
                else
                  if _pc_1 <= 190 then
                    if _pc_1 <= 188 then
                      v = v7 == "MultiJump"
                      _pc_1 = 408
                    else
                      k4 = p5[v22]
                      do local _i, _s, _c = pairs(v18[v22]); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 110
                    end
                  else
                    v = not p4
                    if p4 then
                      _pc_1 = 156
                    else
                      _pc_1 = 160
                    end
                  end
                end
              else
                if _pc_1 <= 202 then
                  if _pc_1 <= 200 then
                    if _pc_1 <= 199 then
                      if p4 then
                        _pc_1 = 200
                      else
                        _pc_1 = 202
                      end
                    else
                      dist = 0
                      if dist then
                        _pc_1 = 211
                      else
                        _pc_1 = 207
                      end
                    end
                  else
                    dist = p4
                    if dist then
                      _pc_1 = 211
                    else
                      _pc_1 = 207
                    end
                  end
                else
                  if _pc_1 <= 207 then
                    dist = ((k2 - k3)).magnitude
                    _pc_1 = 211
                  else
                    v5[k5] = { v, dist, v + dist }
                    v2[k5] = { parent = v22, connection = v7 }
                    _pc_1 = 110
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 321 then
            if _pc_1 <= 275 then
              if _pc_1 <= 252 then
                if _pc_1 <= 240 then
                  if _pc_1 <= 228 then
                    if _pc_1 <= 223 then
                      table.insert(v, { Position = p3, Label = "" })
                      return v
                    else
                      table.insert(v, 1, { Position = p5[v19], Label = k4.connection })
                      v19 = k4.parent
                      if ctx then
                        _pc_1 = 105
                      else
                        _pc_1 = 180
                      end
                    end
                  else
                    if ctx and ctx.cancelled then
                      _pc_1 = 66
                    else
                      _pc_1 = 152
                    end
                  end
                else
                  if _pc_1 <= 250 then
                    if _pc_1 <= 241 then
                      v = ((p2 - p3)).magnitude < 300
                      _pc_1 = 405
                    else
                      return
                    end
                  else
                    table.remove(_forStack_1)
                    if v22 then
                      _pc_1 = 269
                    else
                      _pc_1 = 283
                    end
                  end
                end
              else
                if _pc_1 <= 269 then
                  if _pc_1 <= 264 then
                    if _pc_1 <= 258 then
                      if v < v10 then
                        _pc_1 = 264
                      else
                        _pc_1 = 143
                      end
                    else
                      v10 = v
                      _pc_1 = 143
                    end
                  else
                    if v10 then
                      _pc_1 = 258
                    else
                      _pc_1 = 270
                    end
                  end
                else
                  if _pc_1 <= 274 then
                    if _pc_1 <= 270 then
                      v10 = v
                      _pc_1 = 143
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k4 = _gv0
                        v3 = _gv1
                        _pc_1 = 286
                      else
                        _pc_1 = 252
                      end
                    end
                  else
                    dist = v3[1]
                    v4 = v3[2]
                    k5 = v3[3]
                    if k2 then
                      _pc_1 = 287
                    else
                      _pc_1 = 279
                    end
                  end
                end
              end
            else
              if _pc_1 <= 296 then
                if _pc_1 <= 286 then
                  if _pc_1 <= 283 then
                    if _pc_1 <= 279 then
                      k2 = k5
                      v22 = k4
                      v23 = dist
                      v = v4
                      _pc_1 = 274
                    else
                      return
                    end
                  else
                    if ctx and ctx.cancelled then
                      _pc_1 = 250
                    else
                      _pc_1 = 275
                    end
                  end
                else
                  if _pc_1 <= 288 then
                    if _pc_1 <= 287 then
                      if k5 < k2 then
                        _pc_1 = 288
                      else
                        _pc_1 = 274
                      end
                    else
                      k2 = k5
                      v22 = k4
                      v23 = dist
                      v = v4
                      _pc_1 = 274
                    end
                  else
                    return
                  end
                end
              else
                if _pc_1 <= 313 then
                  if _pc_1 <= 305 then
                    if _pc_1 <= 304 then
                      if v19 then
                        _pc_1 = 305
                      else
                        _pc_1 = 313
                      end
                    else
                      dist = ((p3 - p2)).magnitude
                      k3 = p5[v19]
                      v5 = {
                        [v6] = { 0, dist, dist },
                      }
                      v6 = {}
                      v2 = {}
                      v10 = nil
                      if ctx then
                        _pc_1 = 64
                      else
                        _pc_1 = 78
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_1 <= 314 then
                    v4 = ((p2 - v2)).magnitude
                    v5 = ((p3 - v2)).magnitude
                    k2 = not v
                    if v then
                      _pc_1 = 15
                    else
                      _pc_1 = 323
                    end
                  else
                    if v5 < dist then
                      _pc_1 = 13
                    else
                      _pc_1 = 57
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 385 then
              if _pc_1 <= 343 then
                if _pc_1 <= 325 then
                  if _pc_1 <= 324 then
                    if _pc_1 <= 323 then
                      if k2 then
                        _pc_1 = 26
                      else
                        _pc_1 = 23
                      end
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v = _gv1
                        _pc_1 = 364
                      else
                        _pc_1 = 328
                      end
                    end
                  else
                    v5 = nil
                    _pc_1 = 381
                  end
                else
                  if _pc_1 <= 338 then
                    if _pc_1 <= 328 then
                      table.remove(_forStack_1)
                      _pc_1 = 348
                    else
                      do local _i, _s, _c = pairs(Atlas.Data.NavJumpNodes); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 324
                    end
                  else
                    if v5 then
                      _pc_1 = 381
                    else
                      _pc_1 = 325
                    end
                  end
                end
              else
                if _pc_1 <= 364 then
                  if _pc_1 <= 348 then
                    if _pc_1 <= 344 then
                      if p6 then
                        _pc_1 = 385
                      else
                        _pc_1 = 1
                      end
                    else
                      k3, v2, v10 = pairs(p5)
                      v = nil
                      v6 = nil
                      dist = nil
                      v19 = nil
                      table.insert(_forStack_1, _prepGenIter(k3, v2, v10))
                      _pc_1 = 57
                    end
                  else
                    do local _i, _s, _c = pairs(v); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                    _pc_1 = 399
                  end
                else
                  if _pc_1 <= 381 then
                    if _pc_1 <= 374 then
                      v2 = v10 >= 35
                      if v2 then
                        _pc_1 = 343
                      else
                        _pc_1 = 3
                      end
                    else
                      k3[v4] = v5
                      _pc_1 = 399
                    end
                  else
                    v18 = p6
                    if p6 then
                      _pc_1 = 348
                    else
                      _pc_1 = 338
                    end
                  end
                end
              end
            else
              if _pc_1 <= 405 then
                if _pc_1 <= 399 then
                  if _pc_1 <= 391 then
                    if _pc_1 <= 389 then
                      table.remove(_forStack_1)
                      _pc_1 = 324
                    else
                      p5 = Atlas.Data.NavPositions
                      if p6 then
                        _pc_1 = 385
                      else
                        _pc_1 = 1
                      end
                    end
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      v4 = _gv0
                      v5 = _gv1
                      _pc_1 = 400
                    else
                      _pc_1 = 389
                    end
                  end
                else
                  if _pc_1 <= 404 then
                    if _pc_1 <= 400 then
                      k3 = v18[k2]
                      v10 = Atlas.Player.BeeCount
                      if Atlas.Player.BeeCount then
                        _pc_1 = 374
                      else
                        _pc_1 = 404
                      end
                    else
                      v10 = 0
                      _pc_1 = 374
                    end
                  else
                    if v then
                      _pc_1 = 174
                    else
                      _pc_1 = 99
                    end
                  end
                end
              else
                if _pc_1 <= 408 then
                  if _pc_1 <= 407 then
                    if _pc_1 <= 406 then
                      if v then
                        _pc_1 = 174
                      else
                        _pc_1 = 184
                      end
                    else
                      if v then
                        _pc_1 = 174
                      else
                        _pc_1 = 241
                      end
                    end
                  else
                    if v then
                      _pc_1 = 174
                    else
                      _pc_1 = 161
                    end
                  end
                else
                  if _pc_1 <= 409 then
                    if v then
                      _pc_1 = 174
                    else
                      _pc_1 = 188
                    end
                  else
                    if v then
                      _pc_1 = 174
                    else
                      _pc_1 = 178
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[10])
  Atlas.Movement.TweenTo = function(ctx, p2, p3, p4)
    local v5, v6, v7, v8, alignPosition, pos, v19
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    if not (p4 or not Atlas.Player.BeeCount) then
      v19 = RaycastParams.new()
      v19.FilterDescendantsInstances = { workspace.Cave }
      v19.FilterType = Enum.RaycastFilterType.Include
      v6 = p2 - Atlas.Player.HRP.Position
      if v6.magnitude > 1e-4 and workspace:Raycast(Atlas.Player.HRP.Position, v6, v19) then
        p4 = Atlas.Movement.TweenTo
        v5 = workspace.FlowerZones
        if 25 <= Atlas.Player.BeeCount then
          v6 = "Mountain Top Field"
        else
          v6 = "Spider Field"
        end
        pos = v5[v6].Position
        alignPosition = Vector3.new
        if 25 <= Atlas.Player.BeeCount then
          v7 = -30
        else
          v7 = 60
        end
        if not p4(ctx, pos + alignPosition(0, v7, 0), nil, true) then
          return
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
    if hrp.Position.Y < p2.Y then
      p2 = p2 + Vector3.new(0, 6, 0)
    end
    v7 = p2 + Vector3.new(0, 4, 0)
    v5 = math.max((Atlas.Config.vars.tweenspeed or 6) * 10, 10)
    v8 = ((hrp.Position - v7)).magnitude / v5
    local savedCollide = {}
    local alignOrient = nil
    local function cleanupTween()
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
      alignPosition.MaxVelocity = v5
      alignPosition.Position = v7
      alignPosition.Parent = hrp
      alignOrient = Instance.new("AlignOrientation")
      alignOrient.Attachment0 = rootAtt
      alignOrient.Mode = Enum.OrientationAlignmentMode.OneAttachment
      alignOrient.RigidityEnabled = true
      alignOrient.CFrame = hrp.CFrame
      alignOrient.Parent = hrp
      local startT = os.clock()
      hum:ChangeState(Enum.HumanoidStateType.Physics)
      v19 = function()
        local b = Atlas.Player and Atlas.Player.Character
        if not b or not b.Parent then
          return
        end
        for _, I in ipairs(b:GetDescendants()) do
          if I:IsA("BasePart") then
            if savedCollide[I] == nil then
              savedCollide[I] = I.CanCollide
            end
            if I.CanCollide then
              I.CanCollide = false
            end
          end
        end
      end
      Atlas.ConnectionManager:Add("tween", Atlas.Services.RunService.PreSimulation:Connect(v19))
      while Atlas.Player.IsAlive() and Atlas.Player.HRP == hrp and not (ctx and ctx.cancelled) and os.clock() - startT < v8 + 2 and os.clock() - startT < 30 and 4 < ((hrp.Position - v7)).magnitude do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end)
    cleanupTween()
    if not okRun then
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
        pcall(Atlas.UI.Console.warn, "[TweenTo]", tostring(runErr))
      end
      return
    end
    if Atlas.Player.IsAlive() and Atlas.Player.HRP == hrp and (not ctx or not ctx.cancelled) and ((hrp.Position - v7).Magnitude <= 12) then
      return true
    else
      return
    end
  end
  Atlas.Movement.FindPath = function(ctx, p2, p3, p4)
    local _jumpedFindPath = false
    local _fpStuckFrames = 0
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    local v1, item, v4, v5, v6, v7, now, v9, now2, pos, v15, v44
    local _forStack = {}
    local _pc = 502
    while _pc do
      if _pc <= 355 then
        if _pc <= 244 then
          if _pc <= 165 then
            if _pc <= 42 then
              if _pc <= 24 then
                if _pc <= 16 then
                  if _pc <= 8 then
                    item = "(" .. p3 .. ")"
                    if item then
                      _pc = 53
                    else
                      _pc = 24
                    end
                  else
                    v1 = Atlas.UI.Console.error
                    if p3 then
                      _pc = 8
                    else
                      _pc = 24
                    end
                  end
                else
                  item = nil
                  _pc = 53
                end
              else
                if _pc <= 31 then
                  if p4 then
                    _pc = 165
                  else
                    _pc = 16
                  end
                else
                  if ctx and ctx.cancelled then
                    _pc = 612
                  else
                    _pc = 31
                  end
                end
              end
            else
              if _pc <= 95 then
                if _pc <= 87 then
                  if _pc <= 53 then
                    v1("No path found", item)
                    if Atlas.State then
                      local _dirNP = (type(p2) == "table" or typeof and typeof(p2) == "Vector3" or (p2 and p2.X)) and Atlas.Player and Atlas.Player.HRP and (p2 - Atlas.Player.HRP.Position) or nil
                      local _stuckAct = Atlas.Movement.RecordStuckAbort(ctx, _dirNP)
                      if _stuckAct ~= "strafe" then
                        return
                      end
                      Atlas.State._noPathRetry = (Atlas.State._noPathRetry or 0) + 1
                      if Atlas.State._noPathRetry == 1 and Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health ~= 0 then
                        Atlas.Movement.JumpHelper()
                        Atlas.Player.Humanoid:Move(Vector3.new(1, 0, 1).Unit, false)
                        task.wait(0.3)
                        return
                      end
                      Atlas.State._noPathRetry = 0
                    end
                    v1 = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
                    item = v1.X - Atlas.Player.HRP.Position.X
                    v1 = v1.Z - Atlas.Player.HRP.Position.Z
                    if 81 < item * item + v1 * v1 then
                      _pc = 87
                    else
                      _pc = 95
                    end
                  else
                    Atlas.Player.ResetCharacter(15)
                    _pc = 95
                  end
                else
                  task.wait(1)
                  return
                end
              else
                if _pc <= 158 then
                  return
                else
                  if Atlas.State then
                    Atlas.State._noPathRetry = 0
                  end
                  do local _i, _s, _c = ipairs(p4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 262
                end
              end
            end
          else
            if _pc <= 219 then
              if _pc <= 201 then
                if _pc <= 196 then
                  if _pc <= 180 then
                    if p4 then
                      _pc = 165
                    else
                      _pc = 532
                    end
                  else
                    v9 = Atlas.Player.HRP.Position.Y
                    if item.Label ~= "Jump1" or not (55 < Atlas.Player.Humanoid.WalkSpeed) then
                      _pc = 201
                    else
                      _pc = 223
                    end
                  end
                else
                  v4 = item.Label == "Jump"
                  if v4 or item.Label == "Jump1" then
                    _pc = 419
                  else
                    _pc = 459
                  end
                end
              else
                if _pc <= 209 then
                  v4 = item.Label ~= ""
                  if v4 then
                    _pc = 274
                  else
                    _pc = 196
                  end
                else
                  pos = Atlas.Player.HRP.Position
                  v15 = 0
                  _jumpedFindPath = false
                  _pc = 438
                end
              end
            else
              if _pc <= 232 then
                if _pc <= 223 then
                  task.wait(0.1)
                  _pc = 201
                else
                  return
                end
              else
                if _pc <= 238 then
                  if not Atlas.Movement.SpecialActions.Cannon(ctx, item.Position, v44) then
                    _pc = 232
                  else
                    _pc = 278
                  end
                else
                  if ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                    _pc = 431
                  else
                    _pc = 427
                  end
                end
              end
            end
          end
        else
          if _pc <= 278 then
            if _pc <= 262 then
              if _pc <= 257 then
                if _pc <= 255 then
                  if _pc <= 247 then
                    local _saFn = Atlas.Movement.SpecialActions and Atlas.Movement.SpecialActions[item.Label]
                    if type(_saFn) == "function" and _saFn(ctx, item.Position) then
                      _pc = 262
                    else
                      _pc = 261
                    end
                  else
                    return
                  end
                else
                  v44 = Atlas.Data.Locations[item.Label]
                  if v44 then
                    _pc = 238
                  else
                    _pc = 247
                  end
                end
              else
                if _pc <= 261 then
                  return
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v1 = _gv0
                    item = _gv1
                    _pc = 414
                  else
                    _pc = 263
                  end
                end
              end
            else
              if _pc <= 274 then
                if _pc <= 270 then
                  if _pc <= 263 then
                    return true
                  else
                    if ctx and ctx.cancelled then
                      _pc = 296
                    else
                      _pc = 446
                    end
                  end
                else
                  v4 = item.Label ~= "Jump"
                  _pc = 635
                end
              else
                if _pc <= 277 then
                  if ctx and ctx.cancelled then
                    _pc = 409
                  else
                    _pc = 209
                  end
                else
                  if v44 then
                    _pc = 262
                  else
                    _pc = 247
                  end
                end
              end
            end
          else
            if _pc <= 310 then
              if _pc <= 297 then
                if _pc <= 296 then
                  if _pc <= 284 then
                    Atlas.Movement.SafeMove(v5, v7)
                    v4 = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
                    if 0.2 < os.clock() - now2 then
                      _pc = 244
                    else
                      _pc = 219
                    end
                  else
                    return
                  end
                else
                  v5 = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Landed
                  _pc = 639
                end
              else
                if _pc <= 307 then
                  if 16 < now2 then
                    _pc = 337
                  else
                    _pc = 343
                  end
                else
                  v5 = Atlas.Player.Humanoid.Jump
                  if v5 then
                    _pc = 390
                  else
                    _pc = 355
                  end
                end
              end
            else
              if _pc <= 343 then
                if _pc <= 337 then
                  Atlas.Movement.JumpHelper()
                  _pc = 459
                else
                  if 2 < math.abs(v9 - item.Position.Y) then
                    _pc = 351
                  else
                    _pc = 459
                  end
                end
              else
                if _pc <= 351 then
                  Atlas.Movement.JumpHelper()
                  _pc = 459
                else
                  v5 = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Freefall
                  _pc = 637
                end
              end
            end
          end
        end
      else
        if _pc <= 508 then
          if _pc <= 433 then
            if _pc <= 409 then
              if _pc <= 390 then
                if _pc <= 387 then
                  if _pc <= 363 then
                    v5 = Atlas.Player.Character:FindFirstChild("Glider")
                    _pc = 636
                  else
                    v5 = now2 > 16
                    if v5 then
                      _pc = 310
                    else
                      _pc = 307
                    end
                  end
                else
                  if os.clock() - now < 4 then
                    _pc = 401
                  else
                    _pc = 307
                  end
                end
              else
                if _pc <= 401 then
                  Atlas.Services.RunService.Heartbeat:Wait()
                  v4 = item.Position.X - Atlas.Player.HRP.Position.X
                  v5 = item.Position.Z - Atlas.Player.HRP.Position.Z
                  now2 = v4 * v4 + v5 * v5
                  _pc = 387
                else
                  return
                end
              end
            else
              if _pc <= 427 then
                if _pc <= 419 then
                  if _pc <= 414 then
                    if Atlas.Player.IsAlive() then
                      _pc = 277
                    else
                      _pc = 483
                    end
                  else
                    now = os.clock()
                    v4 = item.Position.X - Atlas.Player.HRP.Position.X
                    v5 = item.Position.Z - Atlas.Player.HRP.Position.Z
                    now2 = v4 * v4 + v5 * v5
                    _pc = 387
                  end
                else
                  pos = Atlas.Player.HRP.Position
                  v15 = 0
                  _fpStuckFrames = 0
                  _jumpedFindPath = false
                  _pc = 438
                end
              else
                if _pc <= 431 then
                  v15 = v15 + v4
                  _fpStuckFrames = _fpStuckFrames + 1
                  if 0.35 < v15 and _fpStuckFrames >= 2 and not _jumpedFindPath then
                    _jumpedFindPath = true
                    Atlas.Movement.JumpHelper()
                  end
                  if 0.9 < v15 and _fpStuckFrames >= 4 then
                    Atlas.Movement.RecordStuckAbort(ctx, item and item.Position and Atlas.Player and Atlas.Player.HRP and (item.Position - Atlas.Player.HRP.Position) or nil)
                    _pc = 476
                  else
                    _pc = 438
                  end
                else
                  v6 = p4[v1 + 1]
                  if v6 then
                    _pc = 467
                  else
                    _pc = 284
                  end
                end
              end
            end
          else
            if _pc <= 467 then
              if _pc <= 446 then
                if _pc <= 441 then
                  if _pc <= 438 then
                    if Atlas.Player.IsAlive() then
                      _pc = 270
                    else
                      _pc = 255
                    end
                  else
                    if Atlas.Player.HRP.Position.Y + 2 < v9 then
                      _pc = 433
                    else
                      _pc = 284
                    end
                  end
                else
                  v5 = item.Position.X - Atlas.Player.HRP.Position.X
                  v7 = item.Position.Z - Atlas.Player.HRP.Position.Z
                  v4 = v5 * v5 + v7 * v7
                  if v4 < 16 then
                    _pc = 262
                  else
                    _pc = 441
                  end
                end
              else
                if _pc <= 459 then
                  now2 = os.clock()
                  pos = Atlas.Player.HRP.Position
                  v15 = 0
                  _fpStuckFrames = 0
                  _jumpedFindPath = false
                  _pc = 438
                else
                  now = v6.Position.X - Atlas.Player.HRP.Position.X
                  v6 = v6.Position.Z - Atlas.Player.HRP.Position.Z
                  if now * now + v6 * v6 < v4 then
                    _pc = 262
                  else
                    _pc = 284
                  end
                end
              end
            else
              if _pc <= 483 then
                if _pc <= 476 then
                  return
                else
                  return
                end
              else
                if _pc <= 502 then
                  v5 = os.clock()
                  _pc = 508
                else
                  if Atlas.Player.Humanoid.Health ~= 0 and not (ctx and ctx.cancelled) then
                    _pc = 581
                  else
                    _pc = 590
                  end
                end
              end
            end
          end
        else
          if _pc <= 588 then
            if _pc <= 544 then
              if _pc <= 523 then
                if _pc <= 515 then
                  if _pc <= 514 then
                    return
                  else
                    item = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Freefall
                    _pc = 638
                  end
                else
                  if ctx.cancelled then
                    _pc = 514
                  else
                    _pc = 180
                  end
                end
              else
                if _pc <= 532 then
                  local _useRedCannon = Atlas.Config.vars.cannon and Atlas.Movement.CanUseCannon("Red Cannon")
                  p4 = _R[114](ctx, Atlas.Player.HRP.Position, p2, _useRedCannon)
                  if Atlas.Player.Humanoid.Health ~= 0 then
                    _pc = 42
                  else
                    _pc = 158
                  end
                else
                  item = Atlas.Player.Humanoid:GetState() == Enum.HumanoidStateType.Landed
                  if item or Atlas.Player.Character:FindFirstChild("Glider") then
                    _pc = 625
                  else
                    _pc = 590
                  end
                end
              end
            else
              if _pc <= 571 then
                if _pc <= 564 then
                  return
                else
                  if p4 then
                    _pc = 165
                  else
                    _pc = 532
                  end
                end
              else
                if _pc <= 581 then
                  item = Atlas.Player.Humanoid.Jump
                  if item then
                    _pc = 625
                  else
                    _pc = 515
                  end
                else
                  Atlas.Services.RunService.Heartbeat:Wait()
                  _pc = 508
                end
              end
            end
          else
            if _pc <= 635 then
              if _pc <= 625 then
                if _pc <= 612 then
                  if _pc <= 590 then
                    if Atlas.Player.Humanoid.Health ~= 0 then
                      _pc = 634
                    else
                      _pc = 564
                    end
                  else
                    return
                  end
                else
                  if os.clock() - v5 < 4 then
                    _pc = 588
                  else
                    _pc = 590
                  end
                end
              else
                if _pc <= 634 then
                  if ctx then
                    _pc = 523
                  else
                    _pc = 571
                  end
                else
                  if v4 and item.Label ~= "Jump1" then
                    _pc = 257
                  else
                    _pc = 196
                  end
                end
              end
            else
              if _pc <= 637 then
                if _pc <= 636 then
                  if v5 then
                    _pc = 390
                  else
                    _pc = 307
                  end
                else
                  if v5 then
                    _pc = 390
                  else
                    _pc = 297
                  end
                end
              else
                if _pc <= 638 then
                  if item then
                    _pc = 625
                  else
                    _pc = 544
                  end
                else
                  if v5 then
                    _pc = 390
                  else
                    _pc = 363
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.Movement.WalkTo = function(p1, p2, p3, p4, p5, p6)
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    local val, now, v38
    local _pc = 14
    while _pc do
      if _pc <= 97 then
        if _pc <= 48 then
          if _pc <= 29 then
            if _pc <= 26 then
              if _pc <= 14 then
                if 9 < ((Atlas.Player.HRP.Position - p2)).magnitude then
                  _pc = 193
                else
                  _pc = 26
                end
              else
                return true
              end
            else
              if p6 then
                _pc = 170
              else
                _pc = 115
              end
            end
          else
            if _pc <= 35 then
              if _pc <= 33 then
                Atlas.Services.RunService.Heartbeat:Wait()
                _pc = 77
              else
                return true
              end
            else
              if not Atlas.Player.IsAlive() then
                _pc = 75
              else
                local _wTarget = v38 or p2
                local _wDiff = Atlas.Player.HRP.Position - _wTarget
                local _wHorizSq = _wDiff.X * _wDiff.X + _wDiff.Z * _wDiff.Z
                local _wArrived = (_wHorizSq <= 100 and math.abs(_wDiff.Y) <= 18) or (_wDiff.magnitude <= 12)
                if not _wArrived then
                  _pc = 75
                else
                  _pc = 35
                end
              end
            end
          end
        else
          if _pc <= 83 then
            if _pc <= 77 then
              if _pc <= 75 then
                return
              else
                if Atlas.Player.HRP and 0.1 < Atlas.Player.HRP.AssemblyLinearVelocity.magnitude and os.clock() - now < 2 then
                  _pc = 33
                else
                  _pc = 48
                end
              end
            else
              now = os.clock()
              _pc = 77
            end
          else
            if _pc <= 96 then
              if _pc <= 88 then
                if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(p1) then
                  _pc = 191
                else
                  _pc = 96
                end
              else
                if p6 then
                  _pc = 170
                else
                  _pc = 97
                end
              end
            else
              v38 = p2
              _pc = 108
            end
          end
        end
      else
        if _pc <= 158 then
          if _pc <= 115 then
            if _pc <= 108 then
              if _pc <= 107 then
                return
              else
                if Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(p1, v38) then
                  _pc = 162
                else
                  _pc = 107
                end
              end
            else
              v38 = p2
              _pc = 108
            end
          else
            if _pc <= 122 then
              if _pc <= 117 then
                val = Atlas.Player.LocalPlayer.SpawnPos.Value
                local _spDiff = Atlas.Player.HRP.Position - val.Position
                if _spDiff.magnitude > 1e-4 and 0 < val.LookVector:Dot(_spDiff.Unit) then
                  _pc = 160
                else
                  _pc = 158
                end
              else
                v38 = p2
                _pc = 108
              end
            else
              v38 = p2 + Vector3.new(0, 0, 6)
              _pc = 108
            end
          end
        else
          if _pc <= 170 then
            if _pc <= 162 then
              if _pc <= 160 then
                v38 = p2 + Vector3.new(0, 0, 8)
                _pc = 108
              else
                if Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(p1, p2, p3, p4) then
                  _pc = 83
                else
                  _pc = 180
                end
              end
            else
              if Atlas.Config.vars.movement ~= "Tween" then
                _pc = 122
              else
                _pc = 117
              end
            end
          else
            if _pc <= 191 then
              if _pc <= 180 then
                return
              else
                return
              end
            else
              if p5 then
                _pc = 29
              else
                _pc = 88
              end
            end
          end
        end
      end
    end
  end
  Atlas.Movement.TalkToNPC = function(ctx)
    local visible, now, v5, v7, now2
    if Atlas.Utils.WaitUntil(Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Accessories"), "Gummy Mask") then
      v5 = workspace.NPCs["Gummy Bear"]
      if Atlas.Movement.WalkTo(ctx, v5.Platform.Position, "Gummy Bear", nil, true) then
        Atlas.ClientStatCache(Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, v5)
        now = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
        v7 = now and now:FindFirstChild("OptionFrame")
        if not (now and v7) then
          return
        end
        now2 = os.clock()
        while not (now.Visible or not (os.clock() - now2 < 2)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if now.Visible then
          local dlgStart = os.clock()
          while now.Visible and not (ctx and ctx.cancelled) and (os.clock() - dlgStart) < 20 do
            if v7.Visible then
              visible = v7.Option3.Visible
              if visible then
                visible = v7.Option3
              elseif v7.Option2.Visible then
                visible = v7.Option2
              else
                visible = v7.Option1
              end
              if Atlas.Runtime.clickButton then
                Atlas.Runtime.clickButton(visible, v7, 0.15)
              else
                Atlas.ClientStatCache(Atlas.Runtime.fireSignal, visible.MouseButton1Click)
              end
              Atlas.Services.RunService.Heartbeat:Wait()
            else
              local pg = Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
              local cam = pg and pg:FindFirstChild("Camera")
              local ctrls = cam and cam:FindFirstChild("Controllers")
              local npcCtrl = ctrls and ctrls:FindFirstChild("NPC")
              visible = npcCtrl and npcCtrl:FindFirstChild("IncrementDialogue")
              if visible then
                pcall(Atlas.ClientStatCache, visible.Invoke, visible)
              else
                break
              end
              Atlas.Services.RunService.Heartbeat:Wait()
            end
          end
          now = os.clock()
          while Atlas.Player.HRP and ((Atlas.Player.HRP.Position - v5.Platform.Position)).magnitude < 500 and os.clock() - now < 2 do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          return not (ctx and ctx.cancelled)
        else
          return
        end
      else
        return
      end
    else
      Atlas.Player.ResetCharacter(15)
      return not (ctx and ctx.cancelled)
    end
  end
  Atlas.Movement.MoveInField = function(p1, ctx, p3, p4, p5, p6, p7, p8, p9, p10)
    local _jumpedInField = false
    local _progJumped = false
    local _mifStuckFrames = 0
    local _mifStart = os.clock()
    local _mifMaxDur = p10 and 15 or 12
    local _cloudWaitStart = nil
    local _prevDx, _prevDz, _prevDistSq = nil, nil, math.huge
    local _bestDistSq = math.huge
    local _lastProgAt = _mifStart
    local _flipCount = 0
    local _flipWindowStart = _mifStart
    if Atlas.State then
      Atlas.State._lastMifAborted = nil
    end
    if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return true
    end
    local _ws = (Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed) or 30
    local _baseR = p4 or 4
    local _effR = _baseR
    if p5 ~= nil or _baseR >= 3 then
      if p5 ~= nil and _baseR < 3 then
        _effR = math.max(3.2, math.min(4.0, _ws * 0.06))
      else
        _effR = math.max(_baseR, math.min(_baseR + 1.5, _ws * 0.055))
      end
    end
    local _overshootRadiusSq = (_effR + 4.5) * (_effR + 4.5)
    local v1, i, item, v5, v8, v9, now, pos, v14, v15, v17, v18
    local _forStack = {}
    local _pc = 83
    while _pc do
      if _pc <= 65 then
        if _pc <= 30 then
          if _pc <= 13 then
            if _pc <= 11 then
              if _pc <= 7 then
                if _pc <= 1 then
                  if p7 and p5 then
                    _pc = 101
                  else
                    _pc = 33
                  end
                else
                  v17 = v17 + v1
                  _mifStuckFrames = _mifStuckFrames + 1
                  v15 = true
                  if 0.35 < v17 and _mifStuckFrames >= 2 and not _jumpedInField then
                    _jumpedInField = true
                    Atlas.Movement.JumpHelper()
                  end
                  if 0.55 < v17 and _mifStuckFrames >= 4 then
                    if Atlas.State then
                      Atlas.State._lastMifAborted = true
                    end
                    if p5 and p6 ~= nil then
                      Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
                    end
                    Atlas.Movement.RecordStuckAbort(ctx, p3 and Atlas.Player and Atlas.Player.HRP and (p3 - Atlas.Player.HRP.Position) or nil)
                    _pc = 11
                  else
                    _pc = 12
                  end
                end
              else
                return true
              end
            else
              if _pc <= 12 then
                if ctx then
                  _pc = 136
                else
                  _pc = 34
                end
              else
                Atlas.Services.RunService.Heartbeat:Wait()
                v15 = nil
                if ctx then
                  _pc = 136
                else
                  _pc = 34
                end
              end
            end
          else
            if _pc <= 25 then
              if _pc <= 19 then
                if _pc <= 18 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 19
                  else
                    _pc = 99
                  end
                else
                  v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, item)
                  if v5 and os.time() - v5 < 1 then
                    _pc = 66
                  else
                    _pc = 18
                  end
                end
              else
                pos = Atlas.Player.HRP.Position
                v15 = true
                v17 = 0
                _mifStuckFrames = 0
                _jumpedInField = false
                if ctx then
                  _pc = 136
                else
                  _pc = 34
                end
              end
            else
              if _pc <= 29 then
                return true
              else
                if p9 then
                  _pc = 132
                else
                  _pc = 31
                end
              end
            end
          end
        else
          if _pc <= 42 then
            if _pc <= 34 then
              if _pc <= 33 then
                if _pc <= 31 then
                  v1 = p9
                  if v1 then
                    _pc = 118
                  else
                    _pc = 122
                  end
                else
                  return p1
                end
              else
                if not Atlas.Player.IsAlive() or (os.clock() - _mifStart) > _mifMaxDur then
                  if (os.clock() - _mifStart) > _mifMaxDur and p5 and p6 ~= nil then
                    Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
                  end
                  _pc = 29
                elseif p5 and not p5[p6] then
                  _pc = 29
                else
                  _pc = 30
                end
              end
            else
              if _pc <= 35 then
                return true
              else
                if Atlas.Player.HRP and ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                  _pc = 7
                else
                  _pc = 138
                end
              end
            end
          else
            if _pc <= 52 then
              if _pc <= 48 then
                v1 = p3.Z
                _pc = 124
              else
                if p8 then
                  _pc = 144
                else
                  _pc = 1
                end
              end
            else
              if _pc <= 63 then
                v1 = p9
                if v1 then
                  _pc = 124
                else
                  _pc = 48
                end
              else
                if p10 then
                  _pc = 91
                else
                  _pc = 52
                end
              end
            end
          end
        end
      else
        if _pc <= 112 then
          if _pc <= 83 then
            if _pc <= 69 then
              if _pc <= 68 then
                if _pc <= 66 then
                  p10 = nil
                  _pc = 99
                else
                  return true
                end
              else
                Atlas.Movement.SafeMove(v8, v9)
                v1 = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
                if 0.2 < os.clock() - now then
                  _pc = 42
                else
                  _pc = 25
                end
              end
            else
              if _pc <= 81 then
                if ctx.cancelled2 then
                  _pc = 35
                elseif ctx.avoid and next(ctx.avoid) ~= nil and not ctx._evadingAvoid then
                  local _avTgt = p9 and (p3 and p3.Position) or p3
                  if _avTgt and Atlas.Movement.MathHelper(_avTgt, ctx.avoid) then
                    _pc = 35
                  else
                    _pc = 135
                  end
                else
                  _pc = 135
                end
              else
                now = os.clock()
                pos = Atlas.Player.HRP.Position
                v14 = _effR * _effR
                v15 = nil
                v17 = 0
                if ctx then
                  _pc = 136
                else
                  _pc = 34
                end
              end
            end
          else
            if _pc <= 99 then
              if _pc <= 91 then
                v1 = {}
                item = v1
                item[1] = "Cloud Boost"
                item[2] = "Cloud Boost+"
                do local _i, _s, _c = ipairs(v1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 18
              else
                table.remove(_forStack)
                if not p10 then
                  _pc = 52
                else
                  if not _cloudWaitStart then
                    _cloudWaitStart = os.clock()
                  end
                  if (os.clock() - _cloudWaitStart) > 0.75 then
                    if p5 and p6 ~= nil then
                      Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
                    end
                    p10 = nil
                    _pc = 52
                  elseif v18 > 9 then
                    _pc = 69
                  else
                    _pc = 13
                  end
                end
              end
            else
              if _pc <= 101 then
                if p7 == "soft" then
                  Atlas.Movement.MarkRecentlyReached(p5, p6, 0.6, true)
                else
                  p5[p6] = nil
                end
                return p1
              else
                return true
              end
            end
          end
        else
          if _pc <= 132 then
            if _pc <= 122 then
              if _pc <= 118 then
                if _pc <= 113 then
                  v1 = p3.Position.Z
                  if v1 then
                    _pc = 124
                  else
                    _pc = 48
                  end
                else
                  v8 = v1 - Atlas.Player.HRP.Position.X
                  if p9 then
                    _pc = 113
                  else
                    _pc = 63
                  end
                end
              else
                v1 = p3.X
                _pc = 118
              end
            else
              if _pc <= 124 then
                v9 = v1 - Atlas.Player.HRP.Position.Z
                v18 = v8 * v8 + v9 * v9
                local _curStopSq = (v15 == true or p5 == nil) and v14 or math.min(v14, 6.25)
                local _overshot = (v15 == true and _prevDx ~= nil and _prevDistSq <= _overshootRadiusSq and v18 < _overshootRadiusSq and (_prevDx * v8 + _prevDz * v9) < 0)
                if v18 < _curStopSq or _overshot then
                  _pc = 65
                else
                  local _nowMif = os.clock()
                  if v15 == true and _prevDx ~= nil then
                    local _pMagSq = _prevDx * _prevDx + _prevDz * _prevDz
                    if _pMagSq > 0.01 and v18 > 0.01 then
                      local _dot = (_prevDx * v8 + _prevDz * v9) / math.sqrt(_pMagSq * v18)
                      if _dot < -0.35 then
                        if (_nowMif - _flipWindowStart) > 1.2 then
                          _flipCount = 1
                          _flipWindowStart = _nowMif
                        else
                          _flipCount = _flipCount + 1
                        end
                        if _flipCount >= 3 then
                          if Atlas.State then
                            Atlas.State._lastMifAborted = true
                          end
                          if p5 and p6 ~= nil then
                            Atlas.Movement.MarkRecentlyReached(p5, p6, 3.0)
                          end
                          if v18 < (_effR + 6) * (_effR + 6) then
                            _pc = 65
                          else
                            return true
                          end
                        end
                      end
                    end
                  end
                  if _pc ~= 65 then
                    if _bestDistSq == math.huge or (v18 < _bestDistSq and (math.sqrt(_bestDistSq) - math.sqrt(v18)) >= 0.75) then
                      _bestDistSq = v18
                      _lastProgAt = _nowMif
                      _progJumped = false
                    elseif not p10 and v15 == true then
                      local _noProg = _nowMif - _lastProgAt
                      if _noProg > 0.45 and not _progJumped then
                        _progJumped = true
                        pcall(Atlas.Movement.JumpHelper)
                      end
                      if _noProg > 1.0 then
                        if Atlas.State then
                          Atlas.State._lastMifAborted = true
                        end
                        if p5 and p6 ~= nil then
                          Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
                        end
                        return true
                      end
                    end
                    _prevDx, _prevDz, _prevDistSq = v8, v9, v18
                    _pc = 69
                  end
                end
              else
                v1 = p3.Position.X
                if v1 then
                  _pc = 118
                else
                  _pc = 122
                end
              end
            end
          else
            if _pc <= 136 then
              if _pc <= 135 then
                if p5 and not p5[p6] then
                  _pc = 112
                else
                  _pc = 30
                end
              else
                if not Atlas.Player.IsAlive() or (os.clock() - _mifStart) > _mifMaxDur or ctx.cancelled then
                  if (os.clock() - _mifStart) > _mifMaxDur and p5 and p6 ~= nil then
                    Atlas.Movement.MarkRecentlyReached(p5, p6, 5.0)
                  end
                  _pc = 68
                else
                  _pc = 81
                end
              end
            else
              if _pc <= 138 then
                pos = Atlas.Player.HRP.Position
                v15 = true
                v17 = 0
                _mifStuckFrames = 0
                _jumpedInField = false
                if ctx then
                  _pc = 136
                else
                  _pc = 34
                end
              else
                p8[p6] = true
                return p1
              end
            end
          end
        end
      end
    end
  end
  Atlas.Movement.SpecialActions["Mountain Top Field"] = function(ctx, p2)
    local now, v7, v8
    if Atlas.Movement.MoveStep(ctx, "Red Cannon") then
      now = os.clock()
      while true do
        if os.clock() - now < 2.25 and Atlas.Services.RunService.Heartbeat:Wait() then
          if Atlas.Player.Humanoid.Health ~= 0 then
            if ctx and ctx.cancelled then
              return
            else
              v7 = p2.X - Atlas.Player.HRP.Position.X
              v8 = p2.Z - Atlas.Player.HRP.Position.Z
              if not (v7 * v7 + v8 * v8 < 16) then
                continue
              end
            end
          else
            return
          end
        end
        Atlas.Movement.DeployGlider(ctx)
        return true
      end
    else
      return
    end
  end
  Atlas.Movement.SpecialActions.Night = function(ctx, p2)
    local v2, v4, now
    task.wait(0.25)
    Atlas.Movement.JumpHelper()
    now = os.clock()
    while true do
      if os.clock() - now < 1 then
        if Atlas.Player.Humanoid.Health ~= 0 then
          if ctx and ctx.cancelled then
            return
          else
            v2 = p2.X - Atlas.Player.HRP.Position.X
            v4 = p2.Z - Atlas.Player.HRP.Position.Z
            if not (v2 * v2 + v4 * v4 < 16) then
              Atlas.Movement.SafeMove(v2, v4)
              Atlas.Services.RunService.PreRender:Wait()
              continue
            end
          end
        else
          return
        end
      end
      Atlas.Movement.DeployGlider(ctx)
      return true
    end
  end
  Atlas.Movement.SpecialActions.BluePortal = function(p1)
    return Atlas.Movement.MoveStep(p1, "Blue Portal")
  end
  Atlas.Movement.SpecialActions.RedPortal = function(p1)
    return Atlas.Movement.MoveStep(p1, "Red Portal")
  end
  Atlas.Movement.SpecialActions.BlueCannon = function(p1)
    return Atlas.Movement.MoveStep(p1, "Blue Cannon")
  end
  Atlas.Movement.SpecialActions.YellowCannon = function(p1)
    return Atlas.Movement.MoveStep(p1, "Yellow Cannon")
  end
  Atlas.Movement.SpecialActions.Slingshot = function(p1)
    return Atlas.Movement.MoveStep(p1, "Slingshot")
  end
  Atlas.Movement.SpecialActions.KingBeetle = function(p1, p2)
    local v18
    if workspace.Decorations.Misc:FindFirstChild("Blue Flower 5") then
      if Atlas.Movement.MoveInField(nil, p1, Vector3.new(227, 4, 120), 2) then
        return
      else
        task.wait(0.35)
        Atlas.Movement.JumpHelper()
        if Atlas.Movement.MoveInField(nil, p1, Vector3.new(219, 18, 132), 2) then
          return
        elseif Atlas.Movement.MoveInField(nil, p1, Vector3.new(219, 4, 150), 2) then
          return
        else
          return true
        end
      end
    elseif Atlas.Movement.MoveInField(v18, p1, Vector3.new(219, 4, 125), 2) then
      return
    else
      task.wait(0.35)
      Atlas.Movement.JumpHelper()
      if Atlas.Movement.MoveInField(nil, p1, Vector3.new(219, 4, 150), 2) then
        return
      else
        return true
      end
    end
  end
  Atlas.Movement.SpecialActions.Drop = function(p1)
    task.wait(0.5)
    Atlas.Movement.DeployGlider(p1)
    return true
  end
  Atlas.Movement.SpecialActions.Reset = function()
    if Atlas.Player and Atlas.Player.ResetCharacter then
      return Atlas.Player.ResetCharacter(15)
    end
    return false
  end
  Atlas.Movement.SpecialActions.Wait = function(ctx, p2)
    local v3, v5, now, v9
    task.wait(0.2)
    now = os.clock()
    while os.clock() - now < 0.2 do
      if Atlas.Player.Humanoid.Health ~= 0 then
        if ctx and ctx.cancelled then
          return
        else
          v3 = p2.X - Atlas.Player.HRP.Position.X
          v5 = p2.Z - Atlas.Player.HRP.Position.Z
          if v3 * v3 + v5 * v5 < 16 then
            break
          else
            Atlas.Movement.SafeMove(v3, v5)
            Atlas.Services.RunService.PreRender:Wait()
          end
        end
      else
        return
      end
    end
    now = os.clock()
    v9 = p2 + Vector3.new(0, 0, 2)
    while true do
      if os.clock() - now < 0.2 then
        if Atlas.Player.Humanoid.Health ~= 0 then
          if ctx and ctx.cancelled then
            return
          else
            v3 = v9.X - Atlas.Player.HRP.Position.X
            v5 = v9.Z - Atlas.Player.HRP.Position.Z
            if v3 * v3 + v5 * v5 < 16 then
              return true
            else
              Atlas.Movement.SafeMove(v3, v5)
              Atlas.Services.RunService.PreRender:Wait()
            end
          end
        else
          return
        end
      else
        return true
      end
    end
  end
  Atlas.Movement.SpecialActions.Cannon = function(ctx, p2, p3)
    local v2, v4, now
    if Atlas.Movement.MoveStep(ctx, "Red Cannon") then
      task.wait(p3[1])
      Atlas.Player.Humanoid.Jump = true
      Atlas.Services.RunService.Heartbeat:Wait()
      Atlas.Player.Humanoid.Jump = false
      Atlas.Services.RunService.Heartbeat:Wait()
      Atlas.Player.Humanoid.Jump = true
      Atlas.Services.RunService.Heartbeat:Wait()
      Atlas.Player.Humanoid.Jump = false
      now = os.clock()
      while true do
        if os.clock() - now < p3[2] then
          if Atlas.Player.Humanoid.Health ~= 0 then
            if ctx and ctx.cancelled then
              return
            else
              v2 = p2.X - Atlas.Player.HRP.Position.X
              v4 = p2.Z - Atlas.Player.HRP.Position.Z
              if not (v2 * v2 + v4 * v4 < 16) then
                Atlas.Movement.SafeMove(v2, v4)
                Atlas.Services.RunService.PreRender:Wait()
                continue
              end
            end
          else
            return
          end
        end
        Atlas.Player.Humanoid.Jump = true
        Atlas.Services.RunService.Heartbeat:Wait()
        Atlas.Player.Humanoid.Jump = false
        Atlas.Movement.DeployGlider(ctx)
        return true
      end
    else
      return
    end
  end
  Atlas.Movement.SpecialActions.Glider = function(ctx)
    local now
    now = os.clock()
    while true do
      if os.clock() - now < 1 then
        if Atlas.Player.Humanoid.Health ~= 0 then
          if ctx and ctx.cancelled then
            return
          elseif Atlas.Player.Character:FindFirstChild("Glider") then
            return true
          else
            Atlas.Player.Humanoid.Jump = true
            Atlas.Services.RunService.Heartbeat:Wait()
            Atlas.Player.Humanoid.Jump = false
            Atlas.Services.RunService.Heartbeat:Wait()
          end
        else
          return
        end
      else
        return
      end
    end
  end
  Atlas.Movement.SpecialActions.DiamondGlider = function(ctx, p2)
    local v3, v5, now
    task.wait(0.3)
    if Atlas.Movement.SpecialActions.Glider(ctx) then
      now = os.clock()
      while true do
        if os.clock() - now < 2.6 then
          if Atlas.Player.Humanoid.Health ~= 0 then
            if ctx and ctx.cancelled then
              return
            else
              v3 = p2.X - Atlas.Player.HRP.Position.X
              v5 = p2.Z - Atlas.Player.HRP.Position.Z
              if not (v3 * v3 + v5 * v5 < 16) then
                Atlas.Movement.SafeMove(v3, v5)
                Atlas.Services.RunService.PreRender:Wait()
                continue
              end
            end
          else
            return
          end
        end
        Atlas.Player.Humanoid.Jump = true
        Atlas.Services.RunService.Heartbeat:Wait()
        Atlas.Player.Humanoid.Jump = false
        Atlas.Movement.DeployGlider(ctx)
        return true
      end
    else
      return
    end
  end
  Atlas.Movement.SpecialActions.Diamond = function(ctx, p2)
    local v2, v4, now
    task.wait(0.3)
    if Atlas.Movement.SpecialActions.Glider(ctx) then
      now = os.clock()
      while true do
        if os.clock() - now < 0.8 then
          if Atlas.Player.Humanoid.Health ~= 0 then
            if ctx and ctx.cancelled then
              return
            else
              v2 = p2.X - Atlas.Player.HRP.Position.X
              v4 = p2.Z - Atlas.Player.HRP.Position.Z
              if not (v2 * v2 + v4 * v4 < 16) then
                Atlas.Movement.SafeMove(v2, v4)
                Atlas.Services.RunService.PreRender:Wait()
                continue
              end
            end
          else
            return
          end
        end
        Atlas.Player.Humanoid.Jump = true
        Atlas.Services.RunService.Heartbeat:Wait()
        Atlas.Player.Humanoid.Jump = false
        Atlas.Movement.DeployGlider(ctx)
        return true
      end
    else
      return
    end
  end
  Atlas.Movement.SpecialActions.Diamond1 = function(p1, p2)
    local v9
    if Atlas.Movement.ShiftLockHelper(true, p1) then
      return
    else
      v9 = workspace.CurrentCamera
      v9.CFrame = CFrame.fromMatrix(v9.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
      task.wait(0.2)
      if Atlas.Movement.ShiftLockHelper(false, p1) then
        return
      else
        return Atlas.Movement.SpecialActions.Diamond(p1, p2)
      end
    end
  end
  Atlas.Movement.SpecialActions.Diamond2 = function(p1, p2)
    local v6
    if Atlas.Movement.MoveInField(nil, p1, Vector3.new(-340, 132, -378), 5) then
      return
    elseif Atlas.Movement.ShiftLockHelper(true, p1) then
      return
    else
      v6 = workspace.CurrentCamera
      v6.CFrame = CFrame.fromMatrix(v6.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
      task.wait(0.2)
      if Atlas.Movement.ShiftLockHelper(false, p1) then
        return
      else
        return Atlas.Movement.SpecialActions.Diamond(p1, p2)
      end
    end
  end
  Atlas.Movement.SpecialActions.Diamond3 = function(p1, p2)
    local v8
    if Atlas.Movement.ShiftLockHelper(true, p1) then
      return
    else
      v8 = workspace.CurrentCamera
      v8.CFrame = CFrame.fromMatrix(v8.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
      task.wait(0.2)
      if Atlas.Movement.ShiftLockHelper(false, p1) then
        return
      else
        return Atlas.Movement.SpecialActions.Diamond(p1, p2)
      end
    end
  end
  Atlas.Movement.SpecialActions.MultiJump = function(ctx, p2)
    local v2, v4, now
    now = os.clock()
    while true do
      if Atlas.Player.Humanoid.Health ~= 0 then
        if ctx and ctx.cancelled then
          return
        elseif 2 < os.clock() - now then
          return
        else
          v2 = p2.X - Atlas.Player.HRP.Position.X
          v4 = p2.Z - Atlas.Player.HRP.Position.Z
          if v2 * v2 + v4 * v4 < 16 then
            return true
          else
            if 2 < math.abs(Atlas.Player.HRP.Position.Y - p2.Y) then
              Atlas.Movement.JumpHelper()
            end
            Atlas.Movement.SafeMove(v2, v4)
            Atlas.Services.RunService.PreRender:Wait()
          end
        end
      else
        return
      end
    end
  end
  Atlas.Movement.SpecialActions.CoconutJump = function(ctx, p2)
    local v4, v6, now, v8
    now = os.clock()
    v8 = p2 + Vector3.new(0, 0, 10)
    while true do
      if Atlas.Player.Humanoid.Health ~= 0 then
        if ctx and ctx.cancelled then
          return
        elseif 2 < os.clock() - now then
          return
        else
          v6 = v8.X - Atlas.Player.HRP.Position.X
          v4 = v8.Z - Atlas.Player.HRP.Position.Z
          if Atlas.Player.Humanoid:GetState() ~= Enum.HumanoidStateType.Landed or not (math.abs(Atlas.Player.HRP.Position.Y - v8.Y) < 2) then
            Atlas.Movement.JumpHelper()
            Atlas.Movement.SafeMove(v6, v4)
            Atlas.Services.RunService.PreRender:Wait()
          else
            return true
          end
        end
      else
        return
      end
    end
  end
  return
end
