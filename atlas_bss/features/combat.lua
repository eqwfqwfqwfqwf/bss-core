-- ============================================================================
-- Atlas BSS :: features/combat.lua
-- Bosses (Coconut Crab, Tunnel Bear, King Beetle, Mondo Chick, Vicious Bee, Stump Snail), Mobs & Ant Challenge
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.registerBosses(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _newCell, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._newCell, _RT._prepGenIter

  local v7, v8, v147
  _R[6] = _R[5]
  Atlas.Features.CombatClock = function(ctx, p2)
    local k, v5, now, hrp
    now = os.clock()
    v5 = Atlas.State.Trackers[p2]
    while true do
      if ctx.cancelled or not (os.clock() - now < 5) or not Atlas.Services.RunService.Heartbeat:Wait() then
        return
      else
        for k in pairs(v5) do
          p2 = k:FindFirstChild("Target")
          hrp = k:FindFirstChild("HumanoidRootPart")
          if hrp and (p2 and p2.Value and not (p2.Value.Name ~= Atlas.Player.LocalPlayer.Name)) then
            return k, hrp
          end
        end
      end
    end
  end
  v8 = (function(_c1_1, _u1_2, _c1_3)
    return function(ctx)
      local _cv9 = _newCell(nil)
      local v2, v3, now, now2, now3, vec, vec2, part, v12, i, v36, v37
      local v41, v45, v46
      Atlas.UI.Console.status(v3, "Killing Coconut Crab")
      if _c1_1(ctx, "Coconut Crab") then
        return true
      else
        Atlas.Movement.GetFieldAtPos("Coconut Field")
        now = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, -10)
        if Atlas.Config.combat.crabmethod ~= "Tween" then
          if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
            return true
          else
            if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
              if Atlas.Config.vars.movement == "Tween" and not Atlas.Movement.TweenTo(ctx, now) or not (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, now, "Coconut Field")) then
                return true
              elseif Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
                return true
              end
            end
            v36, v37 = Atlas.Features.CombatClock(ctx, "cococrab")
            vec = Atlas.Config.combat
            do
              local _subInit = if not v36 then 373 else 426
              local _forStack = {}
              local _pc = _subInit
              while _pc and _pc ~= 198 do
                if _pc <= 202 then
                  if _pc <= 45 then
                    if _pc <= 29 then
                      if _pc <= 10 then
                        if _pc <= 3 then
                          if _pc <= 1 then
                            if ctx.cancelled then
                              _pc = 55
                            else
                              _pc = 3
                            end
                          else
                            v12 = { [v37] = 40 }
                            do local _i, _s, _c = pairs(Atlas.State.Trackers.crabcoconut); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                            _pc = 59
                          end
                        else
                          table.remove(_forStack)
                          if not _cv9[3] then
                            _pc = 45
                          else
                            _pc = 43
                          end
                        end
                      else
                        if _pc <= 22 then
                          v12[v37.Position + Vector3.new(0, 0, 40 * i)] = 40
                          v12[v37.Position + Vector3.new(0, 0, 40 * -i)] = 40
                          _pc = 32
                        else
                          table.remove(_forStack)
                          _pc = 43
                        end
                      end
                    else
                      if _pc <= 34 then
                        if _pc <= 32 then
                          local _lf = _forStack[#_forStack]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            i = _lf.cur
                            _pc = 22
                          else
                            _pc = 29
                          end
                        else
                          v2 = vec.stingers2
                          _pc = 929
                        end
                      else
                        if _pc <= 43 then
                          v2 = vec.stingers
                          if v2 then
                            _pc = 34
                          else
                            _pc = 491
                          end
                        else
                          table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 4, step = 1 })
                          _pc = 32
                        end
                      end
                    end
                  else
                    if _pc <= 59 then
                      if _pc <= 55 then
                        if _pc <= 51 then
                          table.remove(_forStack)
                          table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 5, step = 1 })
                          _pc = 58
                        else
                          return true
                        end
                      else
                        if _pc <= 58 then
                          local _lf = _forStack[#_forStack]
                          _lf.cur = _lf.cur + _lf.step
                          if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                            i = _lf.cur
                            _pc = 62
                          else
                            _pc = 10
                          end
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v2 = _gv0
                            _pc = 60
                          else
                            _pc = 51
                          end
                        end
                      end
                    else
                      if _pc <= 62 then
                        if _pc <= 60 then
                          v12[v2] = 24
                          _pc = 59
                        else
                          v12[v37.Position + Vector3.new(30 * i, 0, 0)] = 30
                          v12[v37.Position + Vector3.new(30 * -i, 0, 0)] = 30
                          _pc = 58
                        end
                      else
                        if _pc <= 92 then
                          now = v3
                          if now then
                            _pc = 821
                          else
                            _pc = 346
                          end
                        else
                          v2 = vec.stingers2["Coconut Crab"]
                          _pc = 491
                        end
                      end
                    end
                  end
                else
                  if _pc <= 426 then
                    if _pc <= 358 then
                      if _pc <= 346 then
                        if _pc <= 322 then
                          _cv9 = _newCell(_cv9[3])
                          _pc = 198
                        else
                          if vec.craboil then
                            _pc = 821
                          else
                            _pc = 457
                          end
                        end
                      else
                        if _pc <= 356 then
                          now = v2
                          if now then
                            _pc = 821
                          else
                            _pc = 346
                          end
                        else
                          if v2 then
                            _pc = 356
                          else
                            _pc = 92
                          end
                        end
                      end
                    else
                      if _pc <= 365 then
                        if _pc <= 364 then
                          return true
                        else
                          _u1_2[1][_u1_2[2]] = os.clock() + 30
                          return true
                        end
                      else
                        if _pc <= 373 then
                          if ctx.cancelled then
                            _pc = 364
                          else
                            _pc = 365
                          end
                        else
                          vec2 = Vector3.new(-260, 68.47079467773438, 420)
                          _cv9[3] = false
                          v3 = Atlas.ConnectionManager
                          v41 = v3.Add
                          v46 = v36.Destination:GetPropertyChangedSignal("Value")
                          v45 = v46
                          v2 = v46.Connect
                          v46 = (function(_u2_1)
                            return function()
                              _u2_1[3] = v36.Destination.Value == vec2
                            end
                          end)(_cv9)
                          v41(v3, "crab", v2(v45, v46))
                          part = {
                            nowait = true,
                            ignoremask = true,
                            ignoremats = true,
                            ignoreconvert = true,
                            ignoresprinklers = true,
                            ignoreavoidmobs = true,
                            ignorestatus = true,
                          }
                          _pc = 520
                        end
                      end
                    end
                  else
                    if _pc <= 520 then
                      if _pc <= 480 then
                        if _pc <= 457 then
                          part.avoid = v12
                          _c1_3("crab", part)
                          _pc = 520
                        else
                          v3 = vec.starsaw2["Coconut Crab"]
                          if v2 then
                            _pc = 356
                          else
                            _pc = 92
                          end
                        end
                      else
                        if _pc <= 491 then
                          v3 = vec.starsaw
                          if v3 then
                            _pc = 708
                          else
                            _pc = 358
                          end
                        else
                          if v36.Parent and Atlas.Services.RunService.Heartbeat:Wait() then
                            _pc = 1
                          else
                            _pc = 322
                          end
                        end
                      end
                    else
                      if _pc <= 821 then
                        if _pc <= 708 then
                          v3 = vec.starsaw2
                          _pc = 930
                        else
                          Atlas.Features.UseBuffs({ Skip = true, Stingers = v2, StarSaw = v3, Oil = vec.craboil })
                          _pc = 457
                        end
                      else
                        if _pc <= 929 then
                          if v2 then
                            _pc = 202
                          else
                            _pc = 491
                          end
                        else
                          if v3 then
                            _pc = 480
                          else
                            _pc = 358
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        else
          vec = Vector3.new(-258, 106, 483)
          if Atlas.State and Atlas.State._crabPart then
            pcall(function() Atlas.State._crabPart:Destroy() end)
            Atlas.State._crabPart = nil
          end
          part = Instance.new("Part")
          part.Anchored = true
          part.CanCollide = true
          part.Transparency = 1
          part.Size = (Atlas.State.CurrentFieldSize or Vector3.new(100, 4, 100)) + Vector3.new(10, 1, 10)
          part.Position = Vector3.new(-258, 106, 483)
          part.Parent = workspace
          if Atlas.State then
            Atlas.State._crabPart = part
          end
          if 50 < ((Atlas.Player.HRP.Position - Vector3.new(-258, 106, 483))).magnitude and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
            if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
              if part then pcall(function() part:Destroy() end); part = nil end
              return true
            elseif Atlas.Movement.TweenTo(ctx, Vector3.new(-450, 123, 483)) then
              now3 = os.clock()
              while 0.1 < Atlas.Player.HRP.AssemblyLinearVelocity.magnitude and os.clock() - now3 < 2 do
                Atlas.Services.RunService.Heartbeat:Wait()
              end
              if ((Atlas.Player.HRP.Position - Vector3.new(-450, 123, 483))).magnitude > 9 then
                if part then pcall(function() part:Destroy() end); part = nil end
                return true
              else
                while not (ctx.cancelled or not (os.clock() - now3 < 8)) do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
                if ctx.cancelled then
                  if part then pcall(function() part:Destroy() end); part = nil end
                  return true
                end
              end
            else
              if part then pcall(function() part:Destroy() end); part = nil end
              return true
            end
          end
          if 9 < ((Atlas.Player.HRP.Position - Vector3.new(-258, 106, 483))).magnitude then
            if Atlas.Movement.TweenTo(ctx, Vector3.new(-258, 106, 483)) then
              now2 = os.clock()
              while 0.1 < Atlas.Player.HRP.AssemblyLinearVelocity.magnitude and os.clock() - now2 < 2 do
                Atlas.Services.RunService.Heartbeat:Wait()
              end
              if 9 < ((Atlas.Player.HRP.Position - Vector3.new(-258, 106, 483))).magnitude then
                if part then pcall(function() part:Destroy() end); part = nil end
                return true
              end
            else
              if part then pcall(function() part:Destroy() end); part = nil end
              return true
            end
          end
          v2 = Atlas.Features.CombatClock(ctx, "cococrab")
          v12 = Atlas.Config.combat
          do
            local _subInit_1 = if v2 then 837 else 830
            local _forStack_1 = {}
            local _pc_1 = _subInit_1
            while _pc_1 and _pc_1 ~= 198 do
              if _pc_1 <= 642 then
                if _pc_1 <= 597 then
                  if _pc_1 <= 571 then
                    if _pc_1 <= 565 then
                      if _pc_1 <= 563 then
                        v3 = v12.stingers2
                        _pc_1 = 932
                      else
                        v3 = v12.stingers
                        if v3 then
                          _pc_1 = 563
                        else
                          _pc_1 = 591
                        end
                      end
                    else
                      if _pc_1 <= 568 then
                        v3 = v12.stingers2["Coconut Crab"]
                        _pc_1 = 931
                      else
                        if part then pcall(function() part:Destroy() end); part = nil end
                        return true
                      end
                    end
                  else
                    if _pc_1 <= 591 then
                      if _pc_1 <= 579 then
                        if 10 < math.abs(Atlas.Player.HRP.Position.Y - vec.Y) and not Atlas.Movement.TweenTo(ctx, Vector3.new(-258, 106, 483)) then
                          _pc_1 = 571
                        else
                          _pc_1 = 565
                        end
                      else
                        if v12.craboil then
                          _pc_1 = 690
                        else
                          _pc_1 = 672
                        end
                      end
                    else
                      if part then pcall(function() part:Destroy() end); part = nil end
                      table.insert(_forStack_1, { kind = "num", cur = 1 - 1, lim = 5, step = 1 })
                      _pc_1 = 613
                    end
                  end
                else
                  if _pc_1 <= 622 then
                    if _pc_1 <= 614 then
                      if _pc_1 <= 613 then
                        v3 = nil
                        _pc_1 = 614
                      else
                        local _lf = _forStack_1[#_forStack_1]
                        _lf.cur = _lf.cur + _lf.step
                        if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                          v2 = _lf.cur
                          _pc_1 = 649
                        else
                          _pc_1 = 661
                        end
                      end
                    else
                      if _pc_1 <= 615 then
                        return true
                      else
                        v3 = true
                        _pc_1 = 661
                      end
                    end
                  else
                    if _pc_1 <= 637 then
                      if _pc_1 <= 631 then
                        v3 = true
                        _pc_1 = 661
                      else
                        if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
                          _pc_1 = 613
                        else
                          _pc_1 = 631
                        end
                      end
                    else
                      return true
                    end
                  end
                end
              else
                if _pc_1 <= 686 then
                  if _pc_1 <= 667 then
                    if _pc_1 <= 649 then
                      if _pc_1 <= 643 then
                        if Atlas.Movement.TweenTo(ctx, Vector3.new(-258, 106, 483)) then
                          _pc_1 = 637
                        else
                          _pc_1 = 642
                        end
                      else
                        if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Coconut Field" then
                          _pc_1 = 643
                        else
                          _pc_1 = 622
                        end
                      end
                    else
                      if _pc_1 <= 661 then
                        table.remove(_forStack_1)
                        if v3 then
                          _pc_1 = 198
                        else
                          _pc_1 = 615
                        end
                      else
                        if part then pcall(function() part:Destroy() end); part = nil end
                        return true
                      end
                    end
                  else
                    if _pc_1 <= 684 then
                      if _pc_1 <= 672 then
                        _c1_3("crab", i)
                        _pc_1 = 684
                      else
                        if v2.Parent and Atlas.Services.RunService.Heartbeat:Wait() then
                          _pc_1 = 686
                        else
                          _pc_1 = 597
                        end
                      end
                    else
                      if ctx.cancelled then
                        _pc_1 = 667
                      else
                        _pc_1 = 579
                      end
                    end
                  end
                else
                  if _pc_1 <= 837 then
                    if _pc_1 <= 701 then
                      if _pc_1 <= 690 then
                        Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, Oil = v12.craboil })
                        _pc_1 = 672
                      else
                        _u1_2[1][_u1_2[2]] = os.clock() + 30
                        _pc_1 = 880
                      end
                    else
                      if _pc_1 <= 830 then
                        if ctx.cancelled then
                          _pc_1 = 880
                        else
                          _pc_1 = 701
                        end
                      else
                        i = {
                          origin = Vector3.new(-258, 106, 483),
                          range = 30,
                          loot = true,
                          ignoreprio = true,
                          ignoreflower = true,
                          ignorefield = true,
                          ignoremask = true,
                          ignoremats = true,
                          ignorestatus = true,
                        }
                        _pc_1 = 684
                      end
                    end
                  else
                    if _pc_1 <= 931 then
                      if _pc_1 <= 880 then
                        if part then pcall(function() part:Destroy() end); part = nil end
                        return true
                      else
                        if v3 then
                          _pc_1 = 690
                        else
                          _pc_1 = 591
                        end
                      end
                    else
                      if v3 then
                        _pc_1 = 568
                      else
                        _pc_1 = 591
                      end
                    end
                  end
                end
              end
            end
          end
        end
        if ctx.cancelled then
          if part then pcall(function() part:Destroy() end); part = nil end
          return true
        else
          if part then pcall(function() part:Destroy() end); part = nil end
          table.clear(ctx)
          now = os.clock()
          Atlas.TaskManager.task1.priority = 0
          now2 = {
            loot = true,
            loot2 = true,
            ignoreprio = true,
            ignoreflower = true,
            ignoremask = true,
            ignoremats = true,
            ignoreconvert = true,
            ignorestatus = true,
          }
          while true do
            if os.clock() - now < 40 and Atlas.Services.RunService.Heartbeat:Wait() then
              if Atlas.Player.Humanoid.Health ~= 0 then
                if ctx.cancelled then
                  if Atlas.TaskManager.task1 then
                    Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.crab
                  end
                  return true
                else
                  _c1_3("crab", now2)
                end
              else
                ctx.cancelled = nil
              end
            else
              if Atlas.TaskManager.task1 then
                Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.crab
              end
              return true
            end
          end
        end
      end
    end
  end)(Atlas.Features.CheckDemonMask, _openUpv(_uv, _R, 6), Atlas.Features.SetTaskContext)
  Atlas.State.Timers.crab = (function(_u1_1)
    return function()
      local v11
      _u1_1[1][_u1_1[2]] = v11
      Atlas.TaskManager:Cancel("crab", Atlas.Config.combat.crab, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: crab ===
  v147 = (function(_u1_1, _c1_2)
    return function(p1)
      local v2, v3, v4, v7, v8
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      elseif Atlas.Player.BeeCount < 35 then
        _u1_1[1][_u1_1[2]] = os.clock() + 300
        return
      else
        _u1_1[1][_u1_1[2]] = nil
        v7 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        v2 = Atlas.Modules.MonsterTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawner, "CoconutCrab").MonsterType.Value].Stats.RespawnCooldown
        v3 = v7.MonsterTimes.CoconutCrab
        if v3 then
          if v8 then
            v4 = v2 * (1 - v8)
            if v4 then
              v2 = v4
            end
          end
          v3 = os.time() - v3
          if v3 < v2 then
            _u1_1[1][_u1_1[2]] = os.clock() + (v2 - v3)
            return
          end
        end
        local okBoss, resBoss = pcall(_c1_2, p1)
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
        if resBoss then
          return true
        else
          _u1_1[1][_u1_1[2]] = os.clock() + 300
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v8)
  Atlas.TaskManager:Add("crab", v147, _R[5], "crab")
  _closeUpv(_uv, _R, 6)
  _R[6] = _R[5]
  v7 = (function(_c1_1, _u1_2, _c1_3)
    return function(ctx)
      local v3, v4, now, v6, part, v10, v11, parent
      local _pc = 7
      while _pc do
        if _pc <= 250 then
          if _pc <= 149 then
            if _pc <= 84 then
              if _pc <= 63 then
                if _pc <= 27 then
                  if _pc <= 22 then
                    if _pc <= 7 then
                      Atlas.UI.Console.status(nil, "Killing Tunnel Bear")
                      if _c1_1(ctx, "Tunnel Bear") then
                        _pc = 27
                      else
                        _pc = 22
                      end
                    else
                      if Atlas.Config.vars.movement == "Walk" then
                        _pc = 515
                      else
                        _pc = 504
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc <= 41 then
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(50, 0, -22), 8) then
                      _pc = 226
                    else
                      _pc = 310
                    end
                  end
                end
              else
                if _pc <= 75 then
                  if _pc <= 67 then
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37), 8) then
                      _pc = 240
                    else
                      _pc = 247
                    end
                  end
                else
                  if _pc <= 82 then
                    if v11 == 8 then
                      _pc = 75
                    else
                      _pc = 438
                    end
                  else
                    if now then
                      _pc = 75
                    else
                      _pc = 438
                    end
                  end
                end
              end
            else
              if _pc <= 129 then
                if _pc <= 114 then
                  if _pc <= 103 then
                    if _pc <= 97 then
                      if v11 ~= 3 then
                        _pc = 268
                      else
                        _pc = 266
                      end
                    else
                      _u1_2[1][_u1_2[2]] = os.clock() + 30
                      _pc = 41
                    end
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37), 8) then
                      _pc = 164
                    else
                      _pc = 140
                    end
                  end
                else
                  if _pc <= 117 then
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(0, 0, -22), 8) then
                      _pc = 149
                    else
                      _pc = 137
                    end
                  else
                    if v11 ~= 6 then
                      _pc = 133
                    else
                      _pc = 117
                    end
                  end
                end
              else
                if _pc <= 137 then
                  if _pc <= 133 then
                    if v11 ~= 7 then
                      _pc = 137
                    else
                      _pc = 114
                    end
                  else
                    _pc = 310
                  end
                else
                  if _pc <= 140 then
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(50, 0, 0), 8) then
                      _pc = 158
                    else
                      _pc = 154
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                end
              end
            end
          else
            if _pc <= 191 then
              if _pc <= 178 then
                if _pc <= 164 then
                  if _pc <= 158 then
                    if _pc <= 154 then
                      v11 = 1
                      _pc = 137
                    else
                      if part then pcall(function() part:Destroy() end); part = nil end
                      return true
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                else
                  if _pc <= 175 then
                    if v3.Parent and Atlas.Services.RunService.Heartbeat:Wait() then
                      _pc = 294
                    else
                      _pc = 317
                    end
                  else
                    now = not v11
                    if v11 then
                      _pc = 82
                    else
                      _pc = 84
                    end
                  end
                end
              else
                if _pc <= 184 then
                  if _pc <= 182 then
                    return true
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(150, 0, -22), 8) then
                      _pc = 492
                    else
                      _pc = 496
                    end
                  end
                else
                  if _pc <= 186 then
                    if ctx.cancelled then
                      _pc = 182
                    else
                      _pc = 302
                    end
                  else
                    if part then
                      _pc = 67
                    else
                      _pc = 239
                    end
                  end
                end
              end
            else
              if _pc <= 226 then
                if _pc <= 197 then
                  if _pc <= 194 then
                    if _pc <= 192 then
                      if ctx.cancelled then
                        _pc = 194
                      else
                        _pc = 197
                      end
                    else
                      if part then pcall(function() part:Destroy() end); part = nil end
                      return true
                    end
                  else
                    now = v4.Position.X - Atlas.Player.HRP.Position.X
                    v6 = v4.Position.Z - Atlas.Player.HRP.Position.Z
                    if now * now + v6 * v6 < 625 then
                      _pc = 217
                    else
                      _pc = 310
                    end
                  end
                else
                  if _pc <= 217 then
                    v11 = v11 + 1
                    _pc = 175
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                end
              else
                if _pc <= 240 then
                  if _pc <= 239 then
                    return true
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                else
                  if _pc <= 247 then
                    v11 = 0
                    _pc = 310
                  else
                    now = v10.stingers2
                    _pc = 517
                  end
                end
              end
            end
          end
        else
          if _pc <= 385 then
            if _pc <= 294 then
              if _pc <= 278 then
                if _pc <= 266 then
                  if _pc <= 259 then
                    if _pc <= 253 then
                      if part then pcall(function() part:Destroy() end); part = nil end
                      return true
                    else
                      Atlas.Features.UseBuffs({ Skip = true, Stingers = now })
                      _pc = 178
                    end
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(150, 0, 0), 8) then
                      _pc = 314
                    else
                      _pc = 310
                    end
                  end
                else
                  if _pc <= 268 then
                    if v11 ~= 4 then
                      _pc = 290
                    else
                      _pc = 184
                    end
                  else
                    if ctx.cancelled then
                      _pc = 41
                    else
                      _pc = 103
                    end
                  end
                end
              else
                if _pc <= 290 then
                  if _pc <= 286 then
                    if v11 ~= 2 then
                      _pc = 97
                    else
                      _pc = 292
                    end
                  else
                    if v11 ~= 5 then
                      _pc = 129
                    else
                      _pc = 63
                    end
                  end
                else
                  if _pc <= 292 then
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(100, 0, 0), 8) then
                      _pc = 420
                    else
                      _pc = 310
                    end
                  else
                    if ctx.cancelled then
                      _pc = 253
                    else
                      _pc = 429
                    end
                  end
                end
              end
            else
              if _pc <= 364 then
                if _pc <= 314 then
                  if _pc <= 310 then
                    if _pc <= 302 then
                      if part then pcall(function() part:Destroy() end); part = nil end
                      table.clear(ctx)
                      now = os.clock()
                      Atlas.TaskManager.task1.priority = 0
                      v6 = {
                        origin = Vector3.new(709, 6, -42),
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
                      _pc = 367
                    else
                      parent = v3.Parent
                      if parent and Atlas.Services.RunService.Heartbeat:Wait() then
                        _pc = 192
                      else
                        _pc = 217
                      end
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                else
                  if _pc <= 317 then
                    if part then
                      _pc = 423
                    else
                      _pc = 186
                    end
                  else
                    if Atlas.Player.Humanoid.Health ~= 0 then
                      _pc = 383
                    else
                      _pc = 390
                    end
                  end
                end
              else
                if _pc <= 382 then
                  if _pc <= 367 then
                    if os.clock() - now < 10 and Atlas.Services.RunService.Heartbeat:Wait() then
                      _pc = 364
                    else
                      _pc = 385
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    if Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.tunnelbear
                    end
                    return true
                  end
                else
                  if _pc <= 383 then
                    if ctx.cancelled then
                      _pc = 382
                    else
                      _pc = 386
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    if Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.tunnelbear
                    end
                    return true
                  end
                end
              end
            end
          else
            if _pc <= 458 then
              if _pc <= 429 then
                if _pc <= 420 then
                  if _pc <= 390 then
                    if _pc <= 386 then
                      _c1_3("tunnelbear", v6)
                      _pc = 367
                    else
                      ctx.cancelled = nil
                      _pc = 367
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                else
                  if _pc <= 423 then
                    if part then pcall(function() part:Destroy() end); part = nil end
                    _pc = 186
                  else
                    now = v10.stingers
                    if now then
                      _pc = 250
                    else
                      _pc = 178
                    end
                  end
                end
              else
                if _pc <= 444 then
                  if _pc <= 438 then
                    if v11 ~= 1 then
                      _pc = 286
                    else
                      _pc = 458
                    end
                  else
                    _pc = 310
                  end
                else
                  if _pc <= 448 then
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(50, 0, 0), 8) then
                      _pc = 448
                    else
                      _pc = 444
                    end
                  end
                end
              end
            else
              if _pc <= 496 then
                if _pc <= 488 then
                  if _pc <= 474 then
                    if _pc <= 469 then
                      now = v10.stingers2["Tunnel Bear"]
                      _pc = 516
                    else
                      v3, v4 = Atlas.Features.CombatClock(ctx, "tunnelbear")
                      v10 = Atlas.Config.combat
                      v11 = nil
                      if v3 then
                        _pc = 175
                      else
                        _pc = 278
                      end
                    end
                  else
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  end
                else
                  if _pc <= 492 then
                    if part then pcall(function() part:Destroy() end); part = nil end
                    return true
                  else
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(403, 7, -37) + Vector3.new(100, 0, -22), 8) then
                      _pc = 488
                    else
                      _pc = 310
                    end
                  end
                end
              else
                if _pc <= 515 then
                  if _pc <= 504 then
                    if Atlas.Movement.WalkTo(ctx, Vector3.new(403, 7, -37), "Tunnel Bear") then
                      _pc = 474
                    else
                      _pc = 191
                    end
                  else
                    if Atlas.State and Atlas.State._tbPart then
                      pcall(function() Atlas.State._tbPart:Destroy() end)
                      Atlas.State._tbPart = nil
                    end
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
                    _pc = 504
                  end
                else
                  if _pc <= 516 then
                    if now then
                      _pc = 259
                    else
                      _pc = 178
                    end
                  else
                    if now then
                      _pc = 469
                    else
                      _pc = 178
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.CheckDemonMask, _openUpv(_uv, _R, 6), Atlas.Features.SetTaskContext)
  Atlas.State.Timers.tunnelbear = (function(_u1_1)
    return function()
      _u1_1[1][_u1_1[2]] = nil
      Atlas.TaskManager:Cancel("tunnelbear", Atlas.Config.combat.tunnelbear, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: tunnelbear ===
  v147 = (function(_u1_1, _c1_2)
    return function(p1)
      local v1, v2, v3, v5, v6
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      elseif Atlas.Player.BeeCount < 15 then
        _u1_1[1][_u1_1[2]] = os.clock() + 300
        return
      else
        _u1_1[1][_u1_1[2]] = nil
        v5 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v6 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        v1 = Atlas.Modules.MonsterTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawner, "TunnelBear").MonsterType.Value].Stats.RespawnCooldown
        v2 = v5.MonsterTimes.TunnelBear
        if v2 then
          if v6 then
            v3 = v1 * (1 - v6)
            if v3 then
              v1 = v3
            end
          end
          v2 = os.time() - v2
          if v2 < v1 then
            _u1_1[1][_u1_1[2]] = os.clock() + (v1 - v2)
            return
          end
        end
        if Atlas.Config.combat.babylove then
          v1 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love")
          if not (v1 and not (20 < os.time() - v1)) then
            if Atlas.Config.combat.babylovefarm then
              if "Pineapple Patch" ~= Atlas.State.CurrentField then
                Atlas.Movement.GetFieldAtPos("Pineapple Patch")
              end
              Atlas.UI.Console.status(true, "Farming Baby Love in", "Pineapple Patch", "for Tunnel Bear")
              p1.combofield = true
              return "farm"
            else
              _u1_1[1][_u1_1[2]] = os.clock() + 1
              return
            end
          end
        end
        local okBoss, resBoss = pcall(_c1_2, p1)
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
        if resBoss then
          return true
        else
          _u1_1[1][_u1_1[2]] = os.clock() + 300
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v7)
  Atlas.TaskManager:Add("tunnelbear", v147, nil, "tunnelbear")
  _closeUpv(_uv, _R, 6)
  _R[6] = _R[5]
  v7 = (function(_c1_1, _u1_2, _c1_3)
    return function(ctx)
      local v2, v3, now, v5, v6
      Atlas.UI.Console.status(nil, "Killing King Beetle")
      if _c1_1(ctx, "King Beetle") then
        return true
      elseif Atlas.Movement.WalkTo(ctx, Vector3.new(182, 4, 150), "King Beetle") then
        v2 = Atlas.Features.CombatClock(ctx, "kingbeetle")
        v5 = Atlas.Config.combat
        if v2 then
          v6 = nil
          while not (ctx.cancelled or not (v2.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
            v3 = v5.stingers
            if v3 then
              v3 = v5.stingers2
              if v3 then
                v3 = v5.stingers2["King Beetle"]
                if v3 then
                  Atlas.Features.UseBuffs({ Skip = true, Stingers = v3 })
                  if v6 ~= "down" then
                    if v6 ~= "right" then
                      if v6 ~= "up" then
                        if v6 ~= "left" then
                          v6 = "down"
                          if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 150), 8) then
                            return true
                          end
                        elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(232, 4, 160), 8) then
                          return true
                        else
                          v6 = "down"
                          if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 150), 8) then
                            return true
                          end
                        end
                      elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(232, 4, 220), 8) then
                        return true
                      else
                        v6 = "left"
                        if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(242, 4, 180), 8) then
                          return true
                        end
                      end
                    elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(132, 4, 220), 8) then
                      return true
                    else
                      v6 = "up"
                      if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 240), 8) then
                        return true
                      end
                    end
                  elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(132, 4, 160), 8) then
                    return true
                  else
                    v6 = "right"
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(122, 4, 180), 8) then
                      return true
                    end
                  end
                  task.wait(1)
                  continue
                end
              end
            end
            if v6 ~= "down" then
              if v6 ~= "right" then
                if v6 ~= "up" then
                  if v6 ~= "left" then
                    v6 = "down"
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 150), 8) then
                      return true
                    end
                  elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(232, 4, 160), 8) then
                    return true
                  else
                    v6 = "down"
                    if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 150), 8) then
                      return true
                    end
                  end
                elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(232, 4, 220), 8) then
                  return true
                else
                  v6 = "left"
                  if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(242, 4, 180), 8) then
                    return true
                  end
                end
              elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(132, 4, 220), 8) then
                return true
              else
                v6 = "up"
                if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(182, 4, 240), 8) then
                  return true
                end
              end
            elseif Atlas.Movement.MoveInField(nil, ctx, Vector3.new(132, 4, 160), 8) then
              return true
            else
              v6 = "right"
              if Atlas.Movement.MoveInField(nil, ctx, Vector3.new(122, 4, 180), 8) then
                return true
              end
            end
            task.wait(1)
          end
          if ctx.cancelled then
            return true
          else
            table.clear(ctx)
            now = os.clock()
            Atlas.TaskManager.task1.priority = 0
            v5 = {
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
            while true do
              if os.clock() - now < 5 and Atlas.Services.RunService.Heartbeat:Wait() then
                if Atlas.Player.Humanoid.Health ~= 0 then
                  if ctx.cancelled then
                    if Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.kingbeetle
                    end
                    return true
                  else
                    _c1_3("kingbeetle", v5)
                  end
                else
                  ctx.cancelled = nil
                end
              else
                if Atlas.TaskManager.task1 then
                  Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.kingbeetle
                end
                return true
              end
            end
          end
        else
          if not ctx.cancelled then
            _u1_2[1][_u1_2[2]] = os.clock() + 30
          end
          return true
        end
      else
        return true
      end
    end
  end)(Atlas.Features.CheckDemonMask, _openUpv(_uv, _R, 6), Atlas.Features.SetTaskContext)
  Atlas.State.Timers.kingbeetle = (function(_u1_1)
    return function()
      local v10
      _u1_1[1][_u1_1[2]] = v10
      Atlas.TaskManager:Cancel("kingbeetle", Atlas.Config.combat.kingbeetle, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: kingbeetle ===
  v147 = (function(_u1_1, _c1_2)
    return function(p1)
      local v2, v4, v8, v11
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      else
        _u1_1[1][_u1_1[2]] = nil
        v4 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v11 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        v2 = Atlas.Modules.MonsterTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawner, "King Beetle Cave").MonsterType.Value].Stats.RespawnCooldown
        v4 = v4.MonsterTimes["King Beetle Cave"]
        if v4 then
          if v11 then
            v8 = v2 * (1 - v11)
            if v8 then
              v2 = v8
            end
          end
          v4 = os.time() - v4
          if v4 < v2 then
            _u1_1[1][_u1_1[2]] = os.clock() + (v2 - v4)
            return
          end
        end
        if Atlas.Config.combat.babylove then
          v8 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love")
          if not (v8 and not (os.time() - v8 > 20)) then
            if Atlas.Config.combat.babylovefarm then
              if "Blue Flower Field" ~= Atlas.State.CurrentField then
                Atlas.Movement.GetFieldAtPos("Blue Flower Field")
              end
              Atlas.UI.Console.status(true, "Farming Baby Love in", "Blue Flower Field", "for King Beetle")
              p1.combofield = true
              return "farm"
            else
              _u1_1[1][_u1_1[2]] = os.clock() + 1
              return
            end
          end
        end
        local okBoss, resBoss = pcall(_c1_2, p1)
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
        if resBoss then
          return true
        else
          _u1_1[1][_u1_1[2]] = os.clock() + 300
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v7)
  Atlas.TaskManager:Add("kingbeetle", v147, nil, "kingbeetle")
  _closeUpv(_uv, _R, 6)
  return
end

function M.registerMondoAndVicious(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v7, v147
  _R[6] = _R[5]
  v7 = (function(_u1_1, _c1_2, _c1_3)
    return function(ctx, p2)
      local k, v, now, v4, packed, v9, v12, v13, emote, guiAttachment, v30, numberLabel
      if p2:FindFirstChild("HumanoidRootPart") then
        emote = p2:FindFirstChild("Emote")
        if emote then
          v12 = Atlas.Config.combat
          if v12.mondotime < 15 then
            guiAttachment = p2.Head:FindFirstChild("GuiAttachment")
            if guiAttachment then
              v30 = guiAttachment:FindFirstChild("MonsterGui")
              do
                local _subInit = if v30 then 143 else 262
                local _forStack = {}
                local _pc = _subInit
                while _pc and _pc ~= 246 do
                  if _pc <= 126 then
                    if _pc <= 101 then
                      if _pc <= 94 then
                        if _pc <= 93 then
                          v13 = nil
                          _pc = 94
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k = _gv0
                            v = _gv1
                            _pc = 104
                          else
                            _pc = 168
                          end
                        end
                      else
                        if _pc <= 95 then
                          v13 = v30.FillBar.Size.X.Scale
                          _pc = 168
                        else
                          return true
                        end
                      end
                    else
                      if _pc <= 104 then
                        if _pc <= 102 then
                          numberLabel = v30
                          if v30 then
                            _pc = 107
                          else
                            _pc = 141
                          end
                        else
                          if v.Name ~= "BarRow" then
                            _pc = 93
                          else
                            _pc = 160
                          end
                        end
                      else
                        if _pc <= 107 then
                          v9 = numberLabel
                          if v9 then
                            _pc = 172
                          else
                            _pc = 93
                          end
                        else
                          if v12.mondotime < v13 * 15 then
                            _pc = 131
                          else
                            _pc = 246
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 149 then
                      if _pc <= 141 then
                        if _pc <= 131 then
                          _u1_1[1][_u1_1[2]] = os.clock() + (v13 * 15 - v12.mondotime) * 60
                          return
                        else
                          v9 = v30
                          if v9 then
                            _pc = 172
                          else
                            _pc = 93
                          end
                        end
                      else
                        if _pc <= 143 then
                          packed = table.pack(v30:GetChildren())
                          do local _i, _s, _c = ipairs(table.unpack(packed, 1, packed.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 93
                        else
                          numberLabel = v30:FindFirstChild("NumberLabel")
                          if v30 then
                            _pc = 107
                          else
                            _pc = 141
                          end
                        end
                      end
                    else
                      if _pc <= 168 then
                        if _pc <= 160 then
                          v30 = v:FindFirstChild("Bar")
                          if v30 then
                            _pc = 149
                          else
                            _pc = 102
                          end
                        else
                          table.remove(_forStack)
                          if v13 then
                            _pc = 126
                          else
                            _pc = 101
                          end
                        end
                      else
                        if _pc <= 172 then
                          if string.find(numberLabel.Text, "Time", 1, true) then
                            _pc = 95
                          else
                            _pc = 93
                          end
                        else
                          return true
                        end
                      end
                    end
                  end
                end
              end
            else
              return true
            end
          end
          Atlas.Movement.GetFieldAtPos("Mountain Top Field", true)
          Atlas.UI.Console.status(nil, "Killing Mondo Chick")
          if _c1_2(ctx, "Mondo Chick") then
            return true
          else
            now = {
              ignoremask = true,
              ignoremats = true,
              ignoreconvert = true,
              ignoresprinklers = true,
              ignoreavoidmobs = true,
              ignorestatus = true,
            }
            while p2.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
              if ctx.cancelled then
                return true
              else
                now.nowait = emote.Value == "Hide"
                _c1_3("mondo", now)
              end
            end
            if ctx.cancelled then
              return true
            else
              if v12.lootmondo then
                now = os.clock()
                v4 = {
                  loot = true,
                  loot2 = true,
                  ignoreflower = true,
                  ignoremask = true,
                  ignoremats = true,
                  ignoreconvert = true,
                  ignorestatus = true,
                }
                while not (ctx.cancelled or not (os.clock() - now < 60) or not Atlas.Services.RunService.Heartbeat:Wait()) do
                  _c1_3("mondo", v4)
                end
              end
              return true
            end
          end
        else
          return true
        end
      else
        return true
      end
    end
  end)(_openUpv(_uv, _R, 6), Atlas.Features.CheckDemonMask, Atlas.Features.SetTaskContext)
  Atlas.State.Timers.mondo = (function(_u1_1)
    return function()
      local v11
      _u1_1[1][_u1_1[2]] = v11
      Atlas.TaskManager:Cancel("mondo", Atlas.Config.combat.mondo, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: mondo ===
  v147 = (function(_u1_1, _c1_2, _c1_3, _c1_4)
    return function(ctx)
      local v1, v2, v3, v7, v8, v31, v32
      local _pc = 25
      while _pc do
        if _pc <= 146 then
          if _pc <= 98 then
            if _pc <= 76 then
              if _pc <= 46 then
                if _pc <= 43 then
                  if _pc <= 25 then
                    if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
                      _pc = 43
                    else
                      _pc = 146
                    end
                  else
                    return
                  end
                else
                  _u1_1[1][_u1_1[2]] = nil
                  v7 = Atlas.State.Trackers.mondo
                  if v7 then
                    _pc = 275
                  else
                    _pc = 151
                  end
                end
              else
                if _pc <= 57 then
                  Atlas.Movement.GetFieldAtPos("Mountain Top Field", true)
                  Atlas.UI.Console.status(nil, "Preparing to kill Mondo Chick")
                  if _c1_2(ctx, "Mondo Chick") then
                    _pc = 231
                  else
                    _pc = 234
                  end
                else
                  if Atlas.Config.combat.mondoprep then
                    _pc = 57
                  else
                    _pc = 275
                  end
                end
              end
            else
              if _pc <= 87 then
                if _pc <= 79 then
                  _u1_1[1][_u1_1[2]] = os.clock() + 300
                  return
                else
                  v7 = Atlas.State.Trackers.mondo
                  _pc = 275
                end
              else
                if _pc <= 94 then
                  return true
                else
                  return
                end
              end
            end
          else
            if _pc <= 119 then
              if _pc <= 106 then
                if _pc <= 99 then
                  _u1_1[1][_u1_1[2]] = os.clock() + v1 - v8
                  return
                else
                  v3 = workspace.Clock.SurfaceGui.TextLabel.Text
                  v31, v32 = string.match(v3, "(%d+):(%d+)")
                  v1 = v31
                  v2 = v32
                  if v1 then
                    _pc = 124
                  else
                    _pc = 141
                  end
                end
              else
                if _pc <= 117 then
                  if v1 then
                    _pc = 124
                  else
                    _pc = 214
                  end
                else
                  if v8 < v1 then
                    _pc = 99
                  else
                    _pc = 76
                  end
                end
              end
            else
              if _pc <= 138 then
                if _pc <= 124 then
                  v1 = tonumber(v1) * 60 + tonumber(v2)
                  if v1 ~= 0 then
                    _pc = 119
                  else
                    _pc = 261
                  end
                else
                  v8 = Atlas.Config.combat.mondopreptime
                  if v8 then
                    _pc = 106
                  else
                    _pc = 180
                  end
                end
              else
                if _pc <= 141 then
                  if v2 then
                    _pc = 117
                  else
                    _pc = 172
                  end
                else
                  if Atlas.Player.BeeCount < 25 then
                    _pc = 271
                  else
                    _pc = 46
                  end
                end
              end
            end
          end
        else
          if _pc <= 231 then
            if _pc <= 208 then
              if _pc <= 180 then
                if _pc <= 172 then
                  if _pc <= 151 then
                    if Atlas.Config.combat.mondoprep then
                      _pc = 138
                    else
                      _pc = 180
                    end
                  else
                    v2 = string.match(v3, "%d+")
                    if v1 then
                      _pc = 124
                    else
                      _pc = 214
                    end
                  end
                else
                  v8 = 0
                  _pc = 106
                end
              else
                if _pc <= 199 then
                  v1 = tonumber(v2)
                  if v1 ~= 0 then
                    _pc = 119
                  else
                    _pc = 261
                  end
                else
                  if _c1_4(ctx, v7) then
                    _pc = 94
                  else
                    _pc = 98
                  end
                end
              end
            else
              if _pc <= 221 then
                if _pc <= 214 then
                  if v2 then
                    _pc = 199
                  else
                    _pc = 261
                  end
                else
                  return
                end
              else
                if _pc <= 228 then
                  if Atlas.State.Trackers.mondo then
                    _pc = 87
                  else
                    _pc = 221
                  end
                else
                  return true
                end
              end
            end
          else
            if _pc <= 253 then
              if _pc <= 247 then
                if _pc <= 234 then
                  v3 = os.clock()
                  _pc = 247
                else
                  if Atlas.State.Trackers.mondo or not (os.clock() - v3 < 60 and Atlas.Services.RunService.Heartbeat:Wait()) then
                    _pc = 228
                  else
                    _pc = 251
                  end
                end
              else
                if _pc <= 251 then
                  if ctx.cancelled then
                    _pc = 257
                  else
                    _pc = 253
                  end
                else
                  _c1_3("mondo")
                  _pc = 247
                end
              end
            else
              if _pc <= 261 then
                if _pc <= 257 then
                  return true
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + 0.5
                  return
                end
              else
                if _pc <= 271 then
                  _u1_1[1][_u1_1[2]] = os.clock() + 300
                  return
                else
                  if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Mondo Chick Blessing") then
                    _pc = 79
                  else
                    _pc = 208
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), Atlas.Features.CheckDemonMask, Atlas.Features.SetTaskContext, v7)
  Atlas.TaskManager:Add("mondo", v147, _R[5], "mondo")
  _closeUpv(_uv, _R, 6)
  _R[6] = (function(_c1_1)
    return function(ctx, p2)
      local v2, v3, v4, v8, v10, waitingThorn
      v8 = p2[1]
      v10 = p2[2]
      v2 = Atlas.UI.Console.status
      v3 = tonumber(v10.lvl) or 1
      if v10.gifted then
        v4 = " Gifted"
      else
        v4 = ""
      end
      v2(nil, "Killing Lvl", v3 .. v4, "Vicious Bee in", v10.field)
      Atlas.Movement.GetFieldAtPos(v10.field)
      local fieldPart = workspace and workspace:FindFirstChild("FlowerZones") and workspace.FlowerZones:FindFirstChild(v10.field)
      local fieldCenter = fieldPart and fieldPart.Position or nil
      v4 = {
        avoid = Atlas.State.Trackers.avoid,
        ignoremask = true,
        ignoremats = true,
        ignoreconvert = true,
        ignoresprinklers = true,
        ignoreavoidmobs = true,
        ignorestatus = true,
      }
      local lastKnownPos = (v10.root and v10.root.Position) or fieldCenter
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.avoidvicious = true
      end
      while not (ctx.cancelled or not (v8 and v8.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
        local rootPos = (v10.root and v10.root.Position) or lastKnownPos
        if rootPos then
          lastKnownPos = rootPos
        end
        local wtFolder = workspace.Particles and workspace.Particles:FindFirstChild("WTs")
        waitingThorn = wtFolder and wtFolder:FindFirstChild("WaitingThorn")
        local useThorn = false
        if waitingThorn and waitingThorn.Parent then
          local okT, tPart = pcall(function()
            return waitingThorn:IsA("BasePart") and waitingThorn or waitingThorn:FindFirstChildWhichIsA("BasePart", true)
          end)
          if okT and tPart and tPart.Parent and (tonumber(tPart.Transparency) or 1) < 0.85 then
            local refPos = fieldCenter or rootPos
            if not refPos or (tPart.Position - refPos).Magnitude <= 95 then
              useThorn = true
              v4.loot = true
              v4.origin = tPart.Position + Vector3.new(0, 0, 5)
              v4.range = 18
            end
          end
        end
        v4.avoid = Atlas.State.Trackers.avoid
        if not useThorn then
          v4.loot = nil
          v4.origin = rootPos
          v4.range = 30
        end
        if Atlas.Movement and Atlas.Movement.EvadeAvoidZones and Atlas.Movement.EvadeAvoidZones(ctx, v4.avoid) then
          continue
        end
        _c1_1("vicious", v4)
      end
      if not ctx.cancelled and (not v8 or not v8.Parent) then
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
          _c1_1("vicious", lootCtx)
        end
      end
      return true
    end
  end)(Atlas.Features.SetTaskContext)

  -- === Task: vicious ===
  v147 = (function(_c1_1)
    return function(ctx)
      local vu = Atlas.Features and Atlas.Features.ViciousUtils
      local trk = Atlas.State and Atlas.State.Trackers
      local cfg = Atlas.Config and Atlas.Config.combat
      if not trk then
        Atlas.TaskManager.tasks.vicious = nil
        return
      end

      -- Resume already-engaged live Vicious Bee if still alive (ui/tabs/combat.lua clears viciousold when toggled OFF)
      local cached = trk.viciousold
      if cached then
        if cached[1] and cached[1].Parent and cached[2] then
          if (cfg and cfg.vicious) and (not vu or vu.MatchesLiveTarget(cached[1], cached[2])) then
            return _c1_1(ctx, cached)
          end
        end
        trk.viciousold = nil
      end

      if not (cfg and cfg.vicious) then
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
                local okMatch = vu and vu.MatchesLiveTarget(model, info)
                if not vu then
                  local minL = tonumber(cfg.viciousmin) or 1
                  local maxL = tonumber(cfg.viciousmax) or 12
                  local lvl = tonumber(info.lvl) or 1
                  okMatch = (lvl >= minL and lvl <= maxL) and (not cfg.viciousgifted or info.gifted)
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
            elseif vu and vu.MatchesThornTarget(th, info) then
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
        return _c1_1(ctx, liveTarget)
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
              return _c1_1(ctx, spawned)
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
          -- If still un-triggered after 4.5s, apply backoff so we never loop on a stale spike
          local afterSpawn = pickBestLive()
          if afterSpawn == "cancelled" then
            return true
          elseif afterSpawn then
            trk.viciousold = afterSpawn
            return _c1_1(ctx, afterSpawn)
          end
          trk.viciousBackoff = trk.viciousBackoff or {}
          trk.viciousBackoff[thornModel] = os.clock() + 45
          if vu and not vu.HasActionableTarget() then
            Atlas.TaskManager.tasks.vicious = nil
          end
          return true
        end
      end

      Atlas.TaskManager.tasks.vicious = nil
      return
    end
  end)(_R[6])
  Atlas.TaskManager:Add("vicious", v147, _R[5], "vicious")
  return
end

function M.registerMobs(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v6, v7, v8, v9, v11, v12, task_Mobs
  v9 = {}
  _R[10] = nil
  v11 = {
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
  v6 = {
    MushroomBush = 5,
    ["Ladybug Bush"] = 5,
    ["Ladybug Bush 2"] = 5,
    ["Ladybug Bush 3"] = 5,
    ["Rhino Bush"] = 5,
    ["Rhino Cave 1"] = 5,
    ["Rhino Cave 2"] = 5,
    ["Rhino Cave 3"] = 5,
    PineappleBeetle = 5,
    ["Spider Cave"] = 30,
    PineappleMantis1 = 30,
    ForestMantis1 = 30,
    ForestMantis2 = 30,
    RoseBush = 30,
    RoseBush2 = 30,
    WerewolfCave = 60,
  }
  v7 = function(ctx, p2, p3, p4, p5)
    local k, v, v3, k2, v2, v6, pos, pos2, pos3, v10, v11, v12
    local v14, v16, v18
    local _forStack = {}
    local _pc = 17
    while _pc do
      if _pc <= 68 then
        if _pc <= 43 then
          if _pc <= 17 then
            if _pc <= 13 then
              if _pc <= 5 then
                return v11, v12, v14, v16
              else
                if ctx.cancelled then
                  _pc = 105
                else
                  _pc = 107
                end
              end
            else
              if _pc <= 16 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 13
                else
                  _pc = 5
                end
              else
                k, v, v3 = pairs(p3)
                v18 = nil
                v14 = nil
                v11 = nil
                v12 = nil
                v16 = nil
                table.insert(_forStack, _prepGenIter(k, v, v3))
                _pc = 16
              end
            end
          else
            if _pc <= 40 then
              if _pc <= 34 then
                k2 = v14.ForestMantis1
                if k2 then
                  _pc = 53
                else
                  _pc = 115
                end
              else
                k2 = v.Mobs.WerewolfCave
                if k2 then
                  _pc = 34
                else
                  _pc = 112
                end
              end
            else
              p3 = nil
              if v10 then
                _pc = 46
              else
                _pc = 117
              end
            end
          end
        else
          if _pc <= 53 then
            if _pc <= 46 then
              if _pc <= 45 then
                return
              else
                k2, v2, v6 = ipairs(v10)
                p3 = 0
                table.insert(_forStack, _prepGenIter(k2, v2, v6))
                _pc = 80
              end
            else
              if _pc <= 52 then
                if k2 then
                  _pc = 53
                else
                  _pc = 112
                end
              else
                v14 = v.Mobs
                v18 = p3
                v11 = k
                v12 = pos2
                v16 = v10
                _pc = 16
              end
            end
          else
            if _pc <= 62 then
              if _pc <= 58 then
                p3 = p3 + ((pos - pos3)).magnitude
                _pc = 80
              else
                pos3 = v10[k2 - 1].Position
                _pc = 58
              end
            else
              pos3 = p2
              _pc = 118
            end
          end
        end
      else
        if _pc <= 98 then
          if _pc <= 81 then
            if _pc <= 73 then
              if _pc <= 70 then
                table.remove(_forStack)
                _pc = 117
              else
                pos = v2.Position
                pos3 = k2 == 1
                if pos3 then
                  _pc = 68
                else
                  _pc = 62
                end
              end
            else
              if _pc <= 80 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k2 = _gv0
                  v2 = _gv1
                  _pc = 73
                else
                  _pc = 70
                end
              else
                if p5 then
                  _pc = 84
                else
                  _pc = 98
                end
              end
            end
          else
            if _pc <= 96 then
              if _pc <= 84 then
                p3 = p4[p5] and p4[p5][k]
                v10 = nil
                _pc = 117
              else
                p3 = ((p2 - pos2)).magnitude
                v10 = nil
                _pc = 117
              end
            else
              v10 = _R[114](ctx, p2, pos2, Atlas.Config.vars.cannon)
              if ctx.cancelled then
                _pc = 45
              else
                _pc = 43
              end
            end
          end
        else
          if _pc <= 115 then
            if _pc <= 107 then
              if _pc <= 105 then
                return
              else
                pos2 = v.Position
                if Atlas.Config.vars.movement ~= "Tween" then
                  _pc = 81
                else
                  _pc = 96
                end
              end
            else
              if _pc <= 112 then
                if p3 and p3 < v18 then
                  _pc = 53
                else
                  _pc = 16
                end
              else
                k2 = v14.ForestMantis2
                _pc = 119
              end
            end
          else
            if _pc <= 118 then
              if _pc <= 117 then
                k2 = not v18
                if v18 then
                  _pc = 40
                else
                  _pc = 52
                end
              else
                if pos3 then
                  _pc = 58
                else
                  _pc = 62
                end
              end
            else
              if k2 then
                _pc = 53
              else
                _pc = 112
              end
            end
          end
        end
      end
    end
  end
  v8 = (function(_c1_1)
    return function(ctx, p2)
      local pos, v9, v10, v11, v12, v13, v14, v16
      v16 = {}
      pos = Atlas.Player.HRP.Position
      v13 = v9
      if Atlas.Config.vars.movement == "Walk" then
        local _useCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
        if _useCannon and Atlas.Config.vars.jumpshortcuts then
          v13 = _R[117].Both
        elseif _useCannon then
          v13 = _R[117].Cannon
        elseif Atlas.Config.vars.jumpshortcuts then
          v13 = _R[117].Jump
        else
          v13 = _R[117].Default
        end
      end
      v14 = v12
      while true do
        if next(p2) then
          if ctx.cancelled then
            return
          else
            v9, v10, v11, v12 = _c1_1(ctx, pos, p2, v13, v14)
            if v9 then
              p2[v9] = nil
              table.insert(v16, { Field = v9, Mobs = v11, Waypoints = v12, Position = v10 })
              pos = v10
              v14 = v9
            else
              return
            end
          end
        else
          return v16
        end
      end
    end
  end)(v7)
  v12 = (function(_c1_1, _c1_2)
    return function(p1, p2)
      local k, v, v4, v5, v6, v7, v9, v11, v12
      v9 = {}
      k, v, v4 = pairs(_c1_1)
      v6 = nil
      v11 = nil
      for k, v in k, v, v4 do
        if not (Atlas.Player.BeeCount < v[3]) then
          v5 = p1.MonsterTimes[k]
          if v5 then
            if p2 then
              v7 = v[2] * (1 - p2)
              if not v7 then
                v7 = v[2]
              end
            else
              v7 = p2
              if not v7 then
                v7 = v[2]
              end
            end
            v7 = v7 + _c1_2[k]
            v5 = os.time() - v5
            if v5 < v7 then
              v7 = v7 - v5
              if v6 then
                v6 = math.min(v6, v7)
                if not v6 then
                  v6 = v7
                end
              else
                v6 = v7
              end
            else
              if not v9[v[4]] then
                v5 = v[4]
                v7 = {}
                v12 = {}
                v7.Mobs = v12
                v9[v5] = v7
              end
              v9[v[4]].Position = workspace.FlowerZones[v[4]].Position
              v9[v[4]].Mobs[k] = v[1]
              v11 = true
            end
          else
            if not v9[v[4]] then
              v5 = v[4]
              v7 = {}
              v12 = {}
              v7.Mobs = v12
              v9[v5] = v7
            end
            v9[v[4]].Position = workspace.FlowerZones[v[4]].Position
            v9[v[4]].Mobs[k] = v[1]
            v11 = true
          end
        end
      end
      return v11, v6, v9
    end
  end)(v9, v6)
  Atlas.Features.KillMob = (function(_u1_1, _c1_2)
    return function(ctx, target, p3, p4)
      local v3, k, v9, v10, k2, v13, pos, v16, v, v18, i, item
      local v23, pos2, v29, v30, v31, v32
      if p3 then
        pos2 = Atlas.State.CurrentFieldPos
        if Atlas.State.CurrentFieldPos then
          if p3 then
            v23 = Atlas.State.CurrentField
            if Atlas.State.CurrentField then
              if p3 then
                if not target then
                  target = target.Mobs
                end
              else
                target = target.Mobs
              end
            else
              v23 = target.Field
              if p3 then
                if not target then
                  target = target.Mobs
                end
              else
                target = target.Mobs
              end
            end
          else
            v23 = target.Field
            do
              local _subInit = if p3 then 10 else 43
              local _pc = _subInit
              while _pc and _pc ~= 37 do
                if _pc <= 10 then
                  if target then
                    _pc = 37
                  else
                    _pc = 43
                  end
                else
                  target = target.Mobs
                  _pc = 37
                end
              end
            end
          end
        else
          pos2 = (type(target) == "table" and target.Position) or (Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position)
          do
            local _subInit_3 = if p3 then 1 else 26
            local _pc_3 = _subInit_3
            while _pc_3 and _pc_3 ~= 37 do
              if _pc_3 <= 20 then
                if _pc_3 <= 10 then
                  if _pc_3 <= 1 then
                    v23 = Atlas.State.CurrentField
                    if Atlas.State.CurrentField then
                      _pc_3 = 20
                    else
                      _pc_3 = 26
                    end
                  else
                    if target then
                      _pc_3 = 37
                    else
                      _pc_3 = 43
                    end
                  end
                else
                  if p3 then
                    _pc_3 = 10
                  else
                    _pc_3 = 43
                  end
                end
              else
                if _pc_3 <= 26 then
                  v23 = target.Field
                  if p3 then
                    _pc_3 = 10
                  else
                    _pc_3 = 43
                  end
                else
                  target = target.Mobs
                  _pc_3 = 37
                end
              end
            end
          end
        end
      else
        pos2 = target.Position
        do
          local _subInit_4 = if p3 then 1 else 26
          local _pc_4 = _subInit_4
          while _pc_4 and _pc_4 ~= 37 do
            if _pc_4 <= 20 then
              if _pc_4 <= 10 then
                if _pc_4 <= 1 then
                  v23 = Atlas.State.CurrentField
                  if Atlas.State.CurrentField then
                    _pc_4 = 20
                  else
                    _pc_4 = 26
                  end
                else
                  if target then
                    _pc_4 = 37
                  else
                    _pc_4 = 43
                  end
                end
              else
                if p3 then
                  _pc_4 = 10
                else
                  _pc_4 = 43
                end
              end
            else
              if _pc_4 <= 26 then
                v23 = target.Field
                if p3 then
                  _pc_4 = 10
                else
                  _pc_4 = 43
                end
              else
                target = target.Mobs
                _pc_4 = 37
              end
            end
          end
        end
      end
      item = {}
      for k, v9 in pairs(target) do
        table.insert(item, v9)
      end
      v31 = #item
      if p4 or not p3 then
        if not p3 and v23 and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
          Atlas.UI.Console.status(nil, "Killing mobs in", v23)
        end
        if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
          return true
        elseif Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= v23 then
          if (Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, pos2)) and (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, pos2, v23)) then
            if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= v23 then
              return true
            end
          else
            return true
          end
        elseif (p4 or not p3) and pos2 and Atlas.Player and Atlas.Player.HRP then
          local approachPos = pos2
          local spFolder = workspace and (workspace:FindFirstChild("MonsterSpawners") or workspace.MonsterSpawners)
          if spFolder and type(target) == "table" then
            for spName in pairs(target) do
              local spObj = spFolder:FindFirstChild(spName)
              local spPos = spObj and spObj.Position
              if spPos and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(spPos) == v23 then
                approachPos = spPos
                break
              end
            end
          end
          local _dxM = approachPos.X - Atlas.Player.HRP.Position.X
          local _dzM = approachPos.Z - Atlas.Player.HRP.Position.Z
          if (_dxM * _dxM + _dzM * _dzM) > 144 then
            Atlas.Movement.MoveInField(nil, ctx, approachPos, 8)
            if ctx.cancelled or (p3 and ctx.cancelled2) then
              return true
            end
          end
        end
      end
      local initialMonsterTimes = {}
      do
        local okInit, initStats = pcall(Atlas.ClientStatCache, Atlas.GameModules and Atlas.GameModules.ClientStatCache and Atlas.GameModules.ClientStatCache.Get)
        if okInit and type(initStats) == "table" and type(initStats.MonsterTimes) == "table" then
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
        if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mob then
          for m in pairs(Atlas.State.Trackers.mob) do
            if not m or m.Parent == nil then
              Atlas.State.Trackers.mob[m] = nil
            elseif isMobAliveTargetingMe(m) then
              local home = m:FindFirstChild("Home")
              local spName = home and home.Value and home.Value.Name
              if not spName or target[spName] then
                return true
              end
            end
          end
        end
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
        return false
      end
      local _confirmedKill = false
      local function isKillComplete()
        local aliveNow = hasAliveTargetMob()
        if aliveNow then
          lastAliveMobAt = os.clock()
        end
        local curMonsterTimes = nil
        local okStats, curStats = pcall(Atlas.ClientStatCache, Atlas.GameModules and Atlas.GameModules.ClientStatCache and Atlas.GameModules.ClientStatCache.Get)
        if okStats and type(curStats) == "table" and type(curStats.MonsterTimes) == "table" then
          curMonsterTimes = curStats.MonsterTimes
        end
        local killedCount = 0
        for spName in pairs(target) do
          local seenMob = seenSpawners[spName]
          local mobStillAlive = seenMob and isMobAliveTargetingMe(seenMob)
          local kt = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.killtimes and Atlas.State.Trackers.killtimes[spName]
          local killedByEvent = type(kt) == "number" and (os.time() - kt < 60) and not mobStillAlive
          local curMt = curMonsterTimes and curMonsterTimes[spName]
          local initMt = initialMonsterTimes[spName]
          local killedByCache = type(curMt) == "number" and (initMt == nil or curMt > initMt) and not mobStillAlive
          if killedByCache and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.killtimes then
            Atlas.State.Trackers.killtimes[spName] = os.time()
          end
          local killedByGone = seenMob ~= nil and seenMob.Parent == nil and not aliveNow
          if killedByEvent or killedByCache or killedByGone then
            killedCount = killedCount + 1
            _confirmedKill = true
          end
        end
        if v31 <= killedCount then
          return true
        end
        local _goneGrace = p3 and 0.9 or 2.0
        if v32 and not aliveNow and lastAliveMobAt and (os.clock() - lastAliveMobAt >= _goneGrace) then
          return true
        end
        return false
      end
      local function waitResponsive(dur)
        local t0 = os.clock()
        while os.clock() - t0 < dur do
          if ctx.cancelled or (p3 and ctx.cancelled2) or isKillComplete() then
            return
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
      end
      v30 = {}
      v32 = nil
      v29 = function()
        local k, v5, mobTarget, hrp, home, spName, monstersFolder
        while not ctx.cancelled do
          k = p3
          v5 = not k
          if (k and not ctx.cancelled2) or v5 then
            for mob in pairs(Atlas.State.Trackers.mob) do
              if not mob or mob.Parent == nil then
                Atlas.State.Trackers.mob[mob] = nil
              else
                mobTarget = mob:FindFirstChild("Target")
                hrp = mob:FindFirstChild("HumanoidRootPart")
                if hrp and mobTarget and mobTarget.Value and mobTarget.Value.Name == Atlas.Player.LocalPlayer.Name then
                  v30[mob] = hrp.Position
                  v32 = true
                  lastAliveMobAt = os.clock()
                  home = mob:FindFirstChild("Home")
                  spName = home and home.Value and home.Value.Name
                  if spName and target[spName] then
                    seenSpawners[spName] = mob
                  end
                end
              end
            end
            monstersFolder = workspace:FindFirstChild("Monsters")
            if monstersFolder then
              for _, mob in ipairs(monstersFolder:GetChildren()) do
                mobTarget = mob:FindFirstChild("Target")
                hrp = mob:FindFirstChild("HumanoidRootPart")
                home = mob:FindFirstChild("Home")
                spName = home and home.Value and home.Value.Name
                if hrp and spName and target[spName] and mobTarget and mobTarget.Value and mobTarget.Value.Name == Atlas.Player.LocalPlayer.Name then
                  Atlas.State.Trackers.mob[mob] = true
                  v30[mob] = hrp.Position
                  v32 = true
                  lastAliveMobAt = os.clock()
                  seenSpawners[spName] = mob
                end
              end
            end
            Atlas.Services.RunService.Heartbeat:Wait()
            continue
          end
          break
        end
        return
      end
      Atlas.ThreadManager:Add("mobs", v29)
      v16 = os.clock()
      local _preAggroCap = p3 and 1.5 or 2.5
      while not v32 and not ctx.cancelled and not (p3 and ctx.cancelled2) and os.clock() - v16 < _preAggroCap do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if ctx.cancelled or p3 and ctx.cancelled2 then
        Atlas.ThreadManager:Cancel("mobs")
        return true
      else
        v = nil
        if not v32 then
          v9 = os.clock() + 60
          if _u1_1[1][_u1_1[2]] then
            p4 = math.min(_u1_1[1][_u1_1[2]], v9)
            if p4 then
              v9 = p4
            end
          end
          _u1_1[1][_u1_1[2]] = v9
          -- Per-spawner no-aggro backoff so task_Questspriority (IsMonsterReady) NEVER infinite-loops on an empty spawner!
          if Atlas.State and Atlas.State.Trackers and type(target) == "table" then
            Atlas.State.Trackers.mobNoAggroUntil = Atlas.State.Trackers.mobNoAggroUntil or {}
            local untilT = os.clock() + 60
            for spName in pairs(target) do
              Atlas.State.Trackers.mobNoAggroUntil[spName] = untilT
            end
          end
          pcall(Atlas.ClientStatCache, Atlas.GameModules and Atlas.GameModules.ClientStatCache and Atlas.GameModules.ClientStatCache.Update)
          Atlas.ThreadManager:Cancel("mobs")
          if p3 then
            return
          end
          return true
        else
          while Atlas.Services.RunService.Heartbeat:Wait() do
            if ctx.cancelled or (p3 and ctx.cancelled2 or (60 < os.clock() - v16 or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= v23)) then
              Atlas.ThreadManager:Cancel("mobs")
              return true
            else
              if isKillComplete() then
                break
              else
                local kiteZ = 15
                if v23 ~= "Pine Tree Forest" then
                  local halfZ = (Atlas.State.CurrentFieldSize and Atlas.State.CurrentFieldSize.Z or 40) * 0.35
                  kiteZ = math.clamp(10, 6, math.max(6, halfZ))
                end
                if v then
                  if v ~= "left" then
                    k2 = pos2 + Vector3.new(0, 0, kiteZ)
                    v = "left"
                  else
                    k2 = pos2 - Vector3.new(0, 0, kiteZ)
                    v = "right"
                  end
                else
                  k2 = pos2 - Vector3.new(0, 0, kiteZ)
                  v = "right"
                end
                v3 = k2.X - Atlas.Player.HRP.Position.X
                p4 = k2.Z - Atlas.Player.HRP.Position.Z
                if 9 < v3 * v3 + p4 * p4 then
                  v13 = os.clock()
                  pos = Atlas.Player.HRP.Position
                  v18 = 0
                  while true do
                    if ctx.cancelled or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) or (os.clock() - v13) > 6 then
                      Atlas.ThreadManager:Cancel("mobs")
                      return true
                    elseif p3 and ctx.cancelled2 then
                      Atlas.ThreadManager:Cancel("mobs")
                      return true
                    elseif isKillComplete() then
                      break
                    else
                      k = k2.X - Atlas.Player.HRP.Position.X
                      v10 = k2.Z - Atlas.Player.HRP.Position.Z
                      if k * k + v10 * v10 < 9 then
                        break
                      else
                        Atlas.Movement.SafeMove(k, v10)
                        v3 = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
                        if 0.2 < os.clock() - v13 then
                          if Atlas.Player.HRP and ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                            v18 = v18 + v3
                            if 0.4 < v18 then
                              break
                            end
                          else
                            pos = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos
                            v18 = 0
                          end
                        else
                          pos = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos
                          v18 = 0
                        end
                      end
                    end
                  end
                end
                if isKillComplete() then
                  break
                end
                waitResponsive(0.35)
                if ctx.cancelled or (p3 and ctx.cancelled2) then
                  Atlas.ThreadManager:Cancel("mobs")
                  return true
                end
                if isKillComplete() then
                  break
                end
                if hasAliveTargetMob() then
                  Atlas.Movement.JumpHelper()
                end
                waitResponsive(0.55)
                if ctx.cancelled or (p3 and ctx.cancelled2) then
                  Atlas.ThreadManager:Cancel("mobs")
                  return true
                end
                if isKillComplete() then
                  break
                end
              end
            end
          end
          Atlas.ThreadManager:Cancel("mobs")
          if p3 and not _confirmedKill then
            return
          end
          target = {}
          for v16, v in pairs(v30) do
            table.insert(target, v)
          end
          v29 = {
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
          local _prevTask1 = Atlas.TaskManager.task1
          local _prevTask1Prio = _prevTask1 and _prevTask1.priority
          local function restoreTask1()
            Atlas.TaskManager.task1 = _prevTask1
            if _prevTask1 and _prevTask1Prio ~= nil then
              _prevTask1.priority = _prevTask1Prio
            end
          end
          if p3 then
            Atlas.TaskManager.task1 = { name = "mobs", priority = 0 }
          end
          if Atlas.TaskManager.task1 then
            Atlas.TaskManager.task1.priority = 0
          end
          for i, item in ipairs(target) do
            if ctx.cancelled then
              restoreTask1()
              return true
            else
              v29.origin = item
              v9 = os.clock()
              target = nil
              if i ~= 1 then
                while true do
                  target = ctx.cancelled
                  v3 = not target
                  if target then
                    if v3 then
                      if _c1_2("mobs", v29) then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    end
                  else
                    v3 = os.clock() - v9 < 4
                    if v3 then
                      if _c1_2("mobs", v29) then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    end
                  end
                  break
                end
              else
                while true do
                  v3 = ctx.cancelled
                  v10 = not v3
                  if v3 then
                    if v10 then
                      if Atlas.Services.RunService.Heartbeat:Wait() then
                        if _c1_2("mobs", v29) then
                          target = os.clock()
                          if target then
                            if not (0.25 < os.clock() - target) then
                              continue
                            end
                          else
                            continue
                          end
                        elseif target then
                          if not (0.25 < os.clock() - target) then
                            continue
                          end
                        else
                          continue
                        end
                      end
                    end
                  else
                    v10 = os.clock() - v9 < 4
                    if v10 then
                      if Atlas.Services.RunService.Heartbeat:Wait() then
                        if _c1_2("mobs", v29) then
                          target = os.clock()
                          if target then
                            if not (0.25 < os.clock() - target) then
                              continue
                            end
                          else
                            continue
                          end
                        elseif target then
                          if not (0.25 < os.clock() - target) then
                            continue
                          end
                        elseif os.clock() - v9 < 0.45 then
                          continue
                        end
                      end
                    end
                  end
                  break
                end
              end
            end
          end
          restoreTask1()
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 10), Atlas.Features.SetTaskContext)
  Atlas.State.Timers.mobs = (function(_c1_1, _c1_2, _c1_3, _u1_4)
    return function(p1, p2)
      local v2, v3, k, v, v7, v9, v10, v11, k2, val, v21
      if p2 then
        k2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v21 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        for k, v in pairs(_c1_1[p1]) do
          v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawner, k)
          if v9 then
            val = v9.MonsterType.Value
            v2 = Atlas.Modules.MonsterTypes[val]
            if v9 and v2.Stats.RespawnCooldown then
              _c1_2[k] = { val, v2.Stats.RespawnCooldown, v[1], v[2] }
              Atlas.TaskManager.tasks.mobs = true
              if v[1] <= Atlas.Player.BeeCount then
                if v21 then
                  v3 = v2.Stats.RespawnCooldown * (1 - v21)
                  if not v3 then
                    v3 = v2.Stats.RespawnCooldown
                  end
                else
                  v3 = v21
                  if not v3 then
                    v3 = v2.Stats.RespawnCooldown
                  end
                end
                v2 = v3 + _c1_3[k]
                v3 = k2.MonsterTimes[k]
                if v3 and v2 < os.time() - v3 then
                  _u1_4[1][_u1_4[2]] = nil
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
        for k2 in pairs(_c1_1[p1]) do
          _c1_2[k2] = v7
        end
        if not next(_c1_2) then
          Atlas.TaskManager.tasks.mobs = v11
        end
        _u1_4[1][_u1_4[2]] = v10
        if Atlas.TaskManager.task1 and not (Atlas.TaskManager.task1.name ~= "mobs") then
          Atlas.TaskManager.context.cancelled = true
          return
        else
          return
        end
      end
    end
  end)(v11, v9, v6, _openUpv(_uv, _R, 10))

  -- === Task: mobs ===
  task_Mobs = (function(_u1_1, _c1_2, _c1_3)
    return function(ctx)
      local now, i, item, v8, v12
      if ctx.nointerrupt then
        if Atlas.Config.toys.intwhitelist then
          if not Atlas.Config.toys.intwhitelist.Combat then
            return
          end
        else
          return
        end
      end
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      else
        _u1_1[1][_u1_1[2]] = v8
        v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v12 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        now, i, item = _c1_2(v8, v12)
        v8 = i
        if now then
          -- Smart AutoProg mob gating & bug-run batching:
          -- 1. Never defer mobs on the current field.
          -- 2. Defer all off-field mobs during first 25s on a field (no 0.5s bounce).
          -- 3. Batch staggered low-tier bugs (Ladybug/Rhino Beetle/Mantis/Scorpion) while farming on-field
          --    until >= 3 fields are ready (or >= 2 & >= 90s for quest mobs, or Pit-Stop at Hive) so 5-min bug timers stay synced!
          if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled
            and Atlas.Features and Atlas.Features.GetFieldDwellInfo and type(item) == "table" then
            local onFieldNow, dwellSec, bagPct, minDwell, curF = Atlas.Features.GetFieldDwellInfo()
            if onFieldNow and (bagPct or 0) < 85 then
              local hasLocalMob = (curF ~= nil and item[curF] ~= nil)
              if not hasLocalMob then
                local grace = ((minDwell or 45) > 45) and 45 or 25
                if (dwellSec or 0) < grace then
                  _u1_1[1][_u1_1[2]] = os.clock() + 2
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
                for _, fEntry in pairs(item) do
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
                    _u1_1[1][_u1_1[2]] = os.clock() + 2
                    return
                  end
                end
              end
            end
          end
          now = _c1_3(ctx, item)
          if now then
            for i, item in ipairs(now) do
              if ctx.cancelled then
                return true
              elseif Atlas.Features.KillMob(ctx, item) then
                return true
              end
            end
            now = os.clock()
            if not v8 then
              v8 = 300
            end
            _u1_1[1][_u1_1[2]] = now + v8
            return true
          else
            return
          end
        else
          now = os.clock()
          if not v8 then
            v8 = 300
          end
          _u1_1[1][_u1_1[2]] = now + v8
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 10), v12, v8)
  Atlas.TaskManager:Add("mobs", task_Mobs, _R[5], "mobs", { "passive" })
  _closeUpv(_uv, _R, 10)
  return
end

function M.registerAntChallenge(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v7, v8, task_Antchallenge
  _R[6] = _R[5]
  v7 = "Ant Challenge"
  v8 = function(p1, p2)
    local pos, v4
    pos = Atlas.Player.HRP.Position
    if p1 then
      if p2 then
        v4 = pos.X >= p1.X
        if v4 then
          v4 = pos.X <= p2.X
          if v4 then
            v4 = pos.Y >= p1.Y
            if v4 then
              v4 = pos.Y <= p2.Y
              if v4 then
                v4 = pos.Z >= p1.Z
                if v4 then
                  return pos.Z <= p2.Z
                end
              end
            end
          end
        end
        return v4
      else
        return p2
      end
    else
      return p1
    end
  end
  Atlas.Features.DoAntChallenge = (function(_c1_1, _c1_2, _c1_3)
    return function(ctx, p2, p3)
      local v2, k, i, v9, k2, v11, v12, v13, v14, hrp, v17, v19
      local v21, v22, v24, i2, v26
      local _forStack = {}
      local _pc = 10
      while _pc do
        if _pc <= 76 then
          if _pc <= 46 then
            if _pc <= 35 then
              if _pc <= 27 then
                if _pc <= 10 then
                  if _pc <= 9 then
                    local _lf = _forStack[#_forStack]
                    _lf.cur = _lf.cur + _lf.step
                    if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                      i2 = _lf.cur
                      _pc = 127
                    else
                      _pc = 118
                    end
                  else
                    if Atlas.TaskManager and Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.name = "antchallenge"
                    end
                    Atlas.UI.Console.status(v19, "Doing", "Ant Challenge")
                    Atlas.Movement.GetFieldAtPos("Ant Field")
                    if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprinklers ~= "Ant Field" then
                      Atlas.State.Trackers.sprinklers = nil
                    end
                    v21 = nil
                    v22 = Atlas.Config.combat
                    v24 = BrickColor.new("Really red")
                    v13 = workspace.Toys[_c1_1]
                    v12 = function()
                      v21 = nil
                    end
                    Atlas.ConnectionManager:Add("antchallenge", v13.Obstacles.ChildRemoved:Connect(v12))
                    v17 = v13.Walls.WallLeft
                    v19 = v13.Walls.WallRight
                    table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                    _pc = 9
                  end
                else
                  if _pc <= 13 then
                    table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 3, step = 1 })
                    _pc = 124
                  else
                    v14 = (function(_c2_1, _c2_2)
                      return function()
                        local Q
                        if _c2_1.BrickColor == v24 then
                          local I = _c2_2 == 1
                          if I then
                            Q = "front"
                          else
                            Q = I
                          end
                          if not (Q) then
                            local I = _c2_2 == 2
                            if I then
                              Q = "middle"
                            else
                              Q = I
                            end
                            if Q then
                              v21 = Q
                            else
                              Q = "back"
                              v21 = Q
                            end
                            return
                          end
                          v21 = Q
                        end
                      end
                    end)(k, i2)
                    v9(k2, v11, v2(v13, v14))
                    _pc = 9
                  end
                end
              else
                if _pc <= 32 then
                  if _pc <= 30 then
                    Atlas.ConnectionManager:Cancel("antchallenge")
                    if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprinklers == "Ant Field"
                      and not _c1_2(p2, p3) then
                      Atlas.State.Trackers.sprinklers = nil
                    end
                    return true
                  else
                    if ctx.cancelled or not (_c1_2(p2, p3) and Atlas.Services.RunService.Heartbeat:Wait()) then
                      _pc = 13
                    else
                      _pc = 39
                    end
                  end
                else
                  table.remove(_forStack)
                  do local _i, _s, _c = pairs(Atlas.State.Trackers.mob); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 49
                end
              end
            else
              if _pc <= 40 then
                if _pc <= 39 then
                  if _pc <= 37 then
                    i2[k.Position] = 8
                    _pc = 46
                  else
                    v2 = v22.stingers
                    if v2 then
                      _pc = 45
                    else
                      _pc = 106
                    end
                  end
                else
                  v13 = string.find(k2.Name, "Ant", 1, true)
                  if v13 then
                    _pc = 50
                  else
                    _pc = 49
                  end
                end
              else
                if _pc <= 45 then
                  if _pc <= 44 then
                    if v2 then
                      _pc = 54
                    else
                      _pc = 65
                    end
                  else
                    v2 = v22.stingers2
                    _pc = 128
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    _pc = 37
                  else
                    _pc = 35
                  end
                end
              end
            end
          else
            if _pc <= 61 then
              if _pc <= 54 then
                if _pc <= 49 then
                  if _pc <= 47 then
                    v2 = v22.stingers2[_c1_1]
                    _pc = 106
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      _pc = 61
                    else
                      _pc = 102
                    end
                  end
                else
                  if _pc <= 50 then
                    v13 = 17
                    _pc = 129
                  else
                    Atlas.Features.UseBuffs({ Skip = true, Stingers = v2, StarSaw = k })
                    _pc = 94
                  end
                end
              else
                if _pc <= 59 then
                  if _pc <= 56 then
                    k = v22.starsaw2[_c1_1]
                    if v2 then
                      _pc = 54
                    else
                      _pc = 65
                    end
                  else
                    i2[hrp] = v13
                    _pc = 49
                  end
                else
                  v13 = string.find(k2.Name, "Giant Ant", 1, true)
                  if v13 then
                    _pc = 69
                  else
                    _pc = 40
                  end
                end
              end
            else
              if _pc <= 69 then
                if _pc <= 68 then
                  if _pc <= 65 then
                    if k then
                      _pc = 54
                    else
                      _pc = 94
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    _lf.cur = _lf.cur + _lf.step
                    if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                      i = _lf.cur
                      _pc = 97
                    else
                      _pc = 70
                    end
                  end
                else
                  v13 = 25
                  _pc = 130
                end
              else
                if _pc <= 74 then
                  if _pc <= 70 then
                    table.remove(_forStack)
                    if v21 then
                      _pc = 78
                    else
                      _pc = 89
                    end
                  else
                    k2 = 593
                    _pc = 131
                  end
                else
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i = _lf.cur
                    _pc = 85
                  else
                    _pc = 88
                  end
                end
              end
            end
          end
        else
          if _pc <= 102 then
            if _pc <= 88 then
              if _pc <= 80 then
                if _pc <= 78 then
                  if _pc <= 77 then
                    k2 = v21 == "middle"
                    if k2 then
                      _pc = 74
                    else
                      _pc = 80
                    end
                  else
                    table.insert(_forStack, { kind = "num", cur = 20 - 20, lim = 160, step = 20 })
                    _pc = 76
                  end
                else
                  if _pc <= 79 then
                    k2 = 574
                    _pc = 132
                  else
                    k2 = 612
                    _pc = 82
                  end
                end
              else
                if _pc <= 85 then
                  if _pc <= 82 then
                    i2[v2(i, 39, k2)] = 20
                    _pc = 76
                  else
                    v2 = Vector3.new
                    k2 = v21 == "front"
                    if k2 then
                      _pc = 79
                    else
                      _pc = 77
                    end
                  end
                else
                  table.remove(_forStack)
                  _pc = 89
                end
              end
            else
              if _pc <= 94 then
                if _pc <= 93 then
                  if _pc <= 89 then
                    v19.avoid = i2
                    if _c1_3("antchallenge", v19) then
                      _pc = 32
                    else
                      _pc = 93
                    end
                  else
                    Atlas.Movement.JumpHelper()
                    _pc = 32
                  end
                else
                  i2 = { [Atlas.Player.HRP.Position] = 8 }
                  do local _i, _s, _c = pairs(Atlas.State.Trackers.antfire); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 46
                end
              else
                if _pc <= 100 then
                  if _pc <= 97 then
                    i2[Vector3.new(i, 39, 612)] = 15
                    _pc = 68
                  else
                    k = v22.starsaw2
                    _pc = 133
                  end
                else
                  table.remove(_forStack)
                  table.insert(_forStack, { kind = "num", cur = 8 - 8, lim = 160, step = 8 })
                  _pc = 68
                end
              end
            end
          else
            if _pc <= 127 then
              if _pc <= 108 then
                if _pc <= 106 then
                  if _pc <= 103 then
                    hrp = k2:FindFirstChild("HumanoidRootPart")
                    if hrp then
                      _pc = 59
                    else
                      _pc = 49
                    end
                  else
                    k = v22.starsaw
                    if k then
                      _pc = 100
                    else
                      _pc = 44
                    end
                  end
                else
                  Atlas.ConnectionManager:Cancel("left" .. p2)
                  Atlas.ConnectionManager:Cancel("right" .. p2)
                  _pc = 124
                end
              else
                if _pc <= 124 then
                  if _pc <= 118 then
                    table.remove(_forStack)
                    v19 = {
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
                    _pc = 32
                  else
                    local _lf = _forStack[#_forStack]
                    _lf.cur = _lf.cur + _lf.step
                    if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                      p2 = _lf.cur
                      _pc = 108
                    else
                      _pc = 30
                    end
                  end
                else
                  v26 = v17["Door" .. i2]
                  v9 = Atlas.ConnectionManager
                  k = v9.Add
                  v12 = v26:GetPropertyChangedSignal("BrickColor")
                  v11 = v12
                  v2 = v12.Connect
                  v12 = (function(_c2_1, _c2_2)
                    return function()
                      local Q
                      if _c2_1.BrickColor == v24 then
                        local E = _c2_2 == 1
                        if E then
                          Q = "front"
                        else
                          Q = E
                        end
                        if not (Q) then
                          local B = _c2_2 == 2
                          if B then
                            Q = "middle"
                          else
                            Q = B
                          end
                          if Q then
                            v21 = Q
                          else
                            Q = "back"
                            v21 = Q
                          end
                          return
                        end
                        v21 = Q
                      end
                    end
                  end)(v26, i2)
                  k(v9, "left" .. i2, v2(v11, v12))
                  k = v19["Door" .. i2]
                  i = Atlas.ConnectionManager
                  k2 = i
                  v9 = i.Add
                  v11 = "right" .. i2
                  v14 = k:GetPropertyChangedSignal("BrickColor")
                  v13 = v14
                  v2 = v14.Connect
                  _pc = 27
                end
              end
            else
              if _pc <= 130 then
                if _pc <= 129 then
                  if _pc <= 128 then
                    if v2 then
                      _pc = 47
                    else
                      _pc = 106
                    end
                  else
                    if v13 then
                      _pc = 103
                    else
                      _pc = 49
                    end
                  end
                else
                  if v13 then
                    _pc = 103
                  else
                    _pc = 40
                  end
                end
              else
                if _pc <= 132 then
                  if _pc <= 131 then
                    if k2 then
                      _pc = 82
                    else
                      _pc = 80
                    end
                  else
                    if k2 then
                      _pc = 82
                    else
                      _pc = 77
                    end
                  end
                else
                  if k then
                    _pc = 56
                  else
                    _pc = 44
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v7, v8, Atlas.Features.SetTaskContext)
  Atlas.State.Timers.antchallenge = (function(_u1_1)
    return function()
      _u1_1[1][_u1_1[2]] = nil
      Atlas.TaskManager:Cancel("antchallenge", Atlas.Config.combat.ant, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: antchallenge ===
  task_Antchallenge = (function(_u1_1, _c1_2, _c1_3)
    return function(ctx)
      local v2, v3, now, v5, v6, v10, now2, v17
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      elseif Atlas.Player.BeeCount < 20 then
        _u1_1[1][_u1_1[2]] = os.clock() + 300
        return
      else
        _u1_1[1][_u1_1[2]] = v6
        v17 = workspace.Toys[_c1_2]
        if v17.Busy.Value then
          _u1_1[1][_u1_1[2]] = os.clock() + 30
          return
        else
          v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          v3 = v2.Eggs.AntPass
          if v3 and v3 ~= 0 then
            Atlas.UI.Console.status(v10, "Doing", "Ant Challenge")
            if _c1_3(ctx, "Ant Challenge") then
              return true
            elseif Atlas.Movement.WalkTo(ctx, v17.Platform.Position, "Ant Challenge") then
              now = os.clock()
              if 20 < Atlas.Config.vars.tweenspeed then
                v5 = 6
              elseif 10 < Atlas.Config.vars.tweenspeed then
                v5 = 4
              else
                v5 = 2
              end
              while not (ctx.cancelled or not (os.clock() - now < v5)) do
                Atlas.Services.RunService.Heartbeat:Wait()
              end
              if v17.Busy.Value then
                _u1_1[1][_u1_1[2]] = os.clock() + 30
                return
              else
                Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, v17)
                now = os.clock()
                while os.clock() - now < 6 and not v17.Busy.Value do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
                return true
              end
            else
              if not ctx.cancelled then
                _u1_1[1][_u1_1[2]] = os.clock() + 30
                return
              end
              return true
            end
          else
            if Atlas.Config.combat.antpass then
              v2 = v2.Eggs.Ticket
              if v2 and 10 <= v2 then
                if Atlas.Features.DoToy(ctx, { Name = "Ant Pass Dispenser", Position = workspace.Toys["Ant Pass Dispenser"].Platform.Position }) then
                  return true
                else
                  now2 = os.clock()
                  while not (ctx.cancelled or not (os.clock() - now2 < 4)) do
                    v3 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "AntPass" })
                    if v3 then
                      if v3 == 0 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    elseif 0 == 0 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                    break
                  end
                  return true
                end
              end
            end
            _u1_1[1][_u1_1[2]] = os.clock() + 300
            return
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v7, Atlas.Features.CheckDemonMask)
  Atlas.TaskManager:Add("antchallenge", task_Antchallenge, _R[5], "antchallenge")
  _closeUpv(_uv, _R, 6)
  return
end

function M.registerStumpSnail(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv = _RT._openUpv, _RT._closeUpv

  local v7, task_Stumpsnail
  _R[6] = nil
  v7 = (function(_c1_1, _u1_2, _c1_3)
    return function(ctx)
      local v4, v23
      Atlas.UI.Console.status(true, "Killing Stump Snail")
      if _c1_1(ctx, "Stump Snail") then
        return true
      else
        Atlas.Movement.GetFieldAtPos("Stump Field")
        if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
          return true
        else
          if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Stump Field" then
            if (Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, Atlas.State.CurrentFieldPos)) and (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, Atlas.State.CurrentFieldPos, "Stump Field")) then
              if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= "Stump Field" then
                if not ctx.cancelled then
                  _u1_2[1][_u1_2[2]] = os.clock() + 30
                  return
                end
                return true
              end
            else
              if not ctx.cancelled then
                _u1_2[1][_u1_2[2]] = os.clock() + 30
                return
              end
              return true
            end
          end
          v23 = Atlas.Features.CombatClock(ctx, "stumpsnail")
          if v23 then
            v4 = { ignoremask = true, ignoremats = true, ignoreavoidmobs = true }
            while not (ctx.cancelled or not (v23.Parent and Atlas.Services.RunService.Heartbeat:Wait())) do
              _c1_3("stumpsnail", v4)
            end
            return true
          elseif ctx.cancelled then
            return true
          else
            _u1_2[1][_u1_2[2]] = os.clock() + 30
            return true
          end
        end
      end
    end
  end)(Atlas.Features.CheckDemonMask, _openUpv(_uv, _R, 6), Atlas.Features.SetTaskContext)
  Atlas.State.Timers.snail = (function(_u1_1)
    return function()
      local v6
      _u1_1[1][_u1_1[2]] = v6
      Atlas.TaskManager:Cancel("stumpsnail", Atlas.Config.combat.snail, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: stumpsnail ===
  task_Stumpsnail = (function(_u1_1, _c1_2)
    return function(p1)
      local v1, v2, v3, v5, v6
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      elseif Atlas.Player.BeeCount < 10 then
        _u1_1[1][_u1_1[2]] = os.clock() + 300
        return
      else
        _u1_1[1][_u1_1[2]] = nil
        v5 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
        v6 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetMonsterCooldownReduction)
        v1 = Atlas.Modules.MonsterTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawner, "StumpSnail").MonsterType.Value].Stats.RespawnCooldown
        v2 = v5.MonsterTimes.StumpSnail
        if v2 then
          if v6 then
            v3 = v1 * (1 - v6)
            if v3 then
              v1 = v3
            end
          end
          v2 = os.time() - v2
          if v2 < v1 then
            _u1_1[1][_u1_1[2]] = os.clock() + (v1 - v2)
            return
          end
        end
        local okBoss, resBoss = pcall(_c1_2, p1)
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
        if resBoss then
          return true
        else
          _u1_1[1][_u1_1[2]] = os.clock() + 300
          return
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v7)
  Atlas.TaskManager:Add("stumpsnail", task_Stumpsnail, _R[5], "stumpsnail")
  _closeUpv(_uv, _R, 6)
  return
end

return M
