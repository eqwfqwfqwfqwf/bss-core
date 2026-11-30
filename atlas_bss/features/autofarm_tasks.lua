-- ============================================================================
-- Atlas BSS :: features/autofarm_tasks.lua
-- Atlas in-field farming task pipeline (convert, sprinklers, x-flame, precise marks, showers, bubbles, flames, tokens, flowers)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local vec2, task_Convert, v145, v149, v155, v158, task_Sprinklers, v160, v161, task_Token
  _R[6] = Atlas.Config.autofarm
  _R[7] = nil
  _R[8] = _R[5]
  _R[9] = _R[5]

  -- === Task: setfield ===
  v149 = (function(_c1_1, _u1_2, _u1_3, _u1_4)
    return function(p1)
      local v5
      if _c1_1.multiplefields then
        if not _u1_2[1][_u1_2[2]] then
          _u1_2[1][_u1_2[2]] = os.clock()
        end
        if os.clock() - _u1_2[1][_u1_2[2]] < _c1_1.fieldinterval * 60 then
          v5 = _c1_1.field1
          if not v5 then
            if _c1_1.field3 ~= "None" then
              if not _u1_4[1][_u1_4[2]] then
                _u1_4[1][_u1_4[2]] = os.clock()
              end
              if os.clock() - _u1_4[1][_u1_4[2]] < _c1_1.fieldinterval * 60 then
                v5 = _c1_1.field3
                if not v5 then
                  v5 = _c1_1.field1
                end
              else
                _u1_2[1][_u1_2[2]] = os.clock()
                _u1_3[1][_u1_3[2]] = nil
                _u1_4[1][_u1_4[2]] = nil
                v5 = _c1_1.field1
                if not v5 then
                  v5 = _c1_1.field1
                end
              end
            elseif not v5 then
              v5 = _c1_1.field1
            end
          end
        else
          v5 = nil
          do
            local _subInit = if _c1_1.field2 ~= "None" then 97 else 35
            local _pc = _subInit
            while _pc and _pc ~= 176 do
              if _pc <= 81 then
                if _pc <= 35 then
                  if _pc <= 21 then
                    if _pc <= 10 then
                      if os.clock() - _u1_4[1][_u1_4[2]] < _c1_1.fieldinterval * 60 then
                        _pc = 81
                      else
                        _pc = 131
                      end
                    else
                      _u1_3[1][_u1_3[2]] = os.clock()
                      _pc = 105
                    end
                  else
                    if _pc <= 29 then
                      _u1_4[1][_u1_4[2]] = os.clock()
                      _pc = 10
                    else
                      if v5 then
                        _pc = 176
                      else
                        _pc = 116
                      end
                    end
                  end
                else
                  if _pc <= 56 then
                    if _pc <= 42 then
                      v5 = _c1_1.field2
                      _pc = 56
                    else
                      if v5 then
                        _pc = 176
                      else
                        _pc = 116
                      end
                    end
                  else
                    v5 = _c1_1.field3
                    if v5 then
                      _pc = 176
                    else
                      _pc = 192
                    end
                  end
                end
              else
                if _pc <= 114 then
                  if _pc <= 103 then
                    if _pc <= 97 then
                      if _u1_3[1][_u1_3[2]] then
                        _pc = 105
                      else
                        _pc = 21
                      end
                    else
                      if v5 then
                        _pc = 176
                      else
                        _pc = 192
                      end
                    end
                  else
                    if _pc <= 105 then
                      v5 = nil
                      if os.clock() - _u1_3[1][_u1_3[2]] < _c1_1.fieldinterval * 60 then
                        _pc = 42
                      else
                        _pc = 56
                      end
                    else
                      if _u1_4[1][_u1_4[2]] then
                        _pc = 10
                      else
                        _pc = 29
                      end
                    end
                  end
                else
                  if _pc <= 131 then
                    if _pc <= 116 then
                      if _c1_1.field3 ~= "None" then
                        _pc = 114
                      else
                        _pc = 103
                      end
                    else
                      _u1_2[1][_u1_2[2]] = os.clock()
                      _u1_3[1][_u1_3[2]] = nil
                      _u1_4[1][_u1_4[2]] = nil
                      v5 = _c1_1.field1
                      if v5 then
                        _pc = 176
                      else
                        _pc = 192
                      end
                    end
                  else
                    v5 = _c1_1.field1
                    _pc = 176
                  end
                end
              end
            end
          end
        end
      else
        v5 = _c1_1.field1
      end
      if v5 ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(v5, true)
      end
      Atlas.UI.Console.status(true, "Farming", v5)
      return "farm"
    end
  end)(_R[6], _openUpv(_uv, _R, 7), _openUpv(_uv, _R, 8), _openUpv(_uv, _R, 9))
  Atlas.TaskManager:Add("setfield", v149)
  _closeUpv(_uv, _R, 7)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 9)
  _R[6] = 0
  _R[8] = (function(_u1_1)
    return function()
      local v2
      v2 = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100
      if Atlas.Config.convert.wait then
        if not _u1_1[1][_u1_1[2]] then
          if 95 <= Atlas.Config.convert.honeyat then
            if 95 <= v2 then
              _u1_1[1][_u1_1[2]] = os.clock()
              return v2
            end
          elseif Atlas.Config.convert.honeyat <= v2 then
            _u1_1[1][_u1_1[2]] = os.clock()
            return v2
          end
        end
        if v2 < Atlas.Config.convert.honeyat then
          _u1_1[1][_u1_1[2]] = nil
          return v2
        end
      end
      return v2
    end
  end)(_openUpv(_uv, _R, 6))
  _R[9] = function()
    local pos, v3
    pos = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
    v3 = pos.X - Atlas.Player.HRP.Position.X
    pos = pos.Z - Atlas.Player.HRP.Position.Z
    if 81 < v3 * v3 + pos * pos then
      Atlas.Player.Humanoid.Health = 0
      Atlas.Player.LocalPlayer.CharacterAdded:Wait()
      task.wait(1)
      return true
    else
      return
    end
  end
  _R[10] = function(ctx, p2)
    local v1, v2, pos, now
    if p2.Whirligig and not (180 < os.time() - p2.Whirligig) or not (9 < ((Atlas.Player.LocalPlayer.SpawnPos.Value.Position - Atlas.Player.HRP.Position)).magnitude) then
      return true
    else
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Whirligig" })
      p2.Whirligig = os.time()
      pos = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
      now = os.clock()
      while true do
        if Atlas.Services.RunService.Heartbeat:Wait() then
          if ctx.cancelled then
            return
          elseif 4 < os.clock() - now then
            return
          else
            v1 = pos.X - Atlas.Player.HRP.Position.X
            v2 = pos.Z - Atlas.Player.HRP.Position.Z
            if not (v1 * v1 + v2 * v2 < 81) then
              continue
            end
          end
        end
        return true
      end
    end
  end
  Atlas.Features.ConvertPollen = (function(_c1_1, _c1_2, _c1_3, _c1_4, _u1_5)
    return function(ctx, p2, p3)
      local bG, v3, v5, v6, v7, v8, v9, v11
      local _pc_7 = 816
      while _pc_7 do
        if _pc_7 <= 368 then
          if _pc_7 <= 177 then
            if _pc_7 <= 73 then
              if _pc_7 <= 26 then
                if _pc_7 <= 20 then
                  if _pc_7 <= 10 then
                    if _pc_7 <= 9 then
                      return
                    else
                      if p2 then
                        _pc_7 = 611
                      else
                        _pc_7 = 433
                      end
                    end
                  else
                    if _pc_7 <= 11 then
                      if v11.honey and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Festive Blessing") then
                        _pc_7 = 796
                      else
                        _pc_7 = 9
                      end
                    else
                      return "balloon"
                    end
                  end
                else
                  if _pc_7 <= 25 then
                    if _pc_7 <= 24 then
                      return "balloon"
                    else
                      if p2 then
                        _pc_7 = 58
                      else
                        _pc_7 = 24
                      end
                    end
                  else
                    return "restart"
                  end
                end
              else
                if _pc_7 <= 65 then
                  if _pc_7 <= 52 then
                    if _pc_7 <= 44 then
                      if p2 and (v11.instant and v11.instants and v11.instants.Whirligig and not _c1_4(ctx, v6)) then
                        _pc_7 = 52
                      else
                        _pc_7 = 24
                      end
                    else
                      return "restart"
                    end
                  else
                    if _pc_7 <= 58 then
                      if v11.honeymask and not (Atlas.Player.Character:FindFirstChild("Honey Mask") or not _c1_3(ctx, "Honey Mask")) then
                        _pc_7 = 26
                      else
                        _pc_7 = 44
                      end
                    else
                      if (v11.resetconvert or v11.reset) and _c1_2() then
                        _pc_7 = 20
                      else
                        _pc_7 = 25
                      end
                    end
                  end
                else
                  if _pc_7 <= 70 then
                    if _pc_7 <= 69 then
                      if p2 then
                        _pc_7 = 327
                      else
                        _pc_7 = 480
                      end
                    else
                      if v7 and v11.balloonbloat then
                        _pc_7 = 73
                      else
                        _pc_7 = 11
                      end
                    end
                  else
                    bG = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, "Bubble Bloat")
                    if bG then
                      _pc_7 = 164
                    else
                      _pc_7 = 11
                    end
                  end
                end
              end
            else
              if _pc_7 <= 151 then
                if _pc_7 <= 137 then
                  if _pc_7 <= 107 then
                    if _pc_7 <= 106 then
                      if p2 then
                        _pc_7 = 149
                      else
                        _pc_7 = 159
                      end
                    else
                      if Atlas.Player.Character:FindFirstChild("Honey Mask") or not _c1_3(ctx, "Honey Mask") then
                        _pc_7 = 157
                      else
                        _pc_7 = 158
                      end
                    end
                  else
                    if _pc_7 <= 125 then
                      return "restart"
                    else
                      return "balloon"
                    end
                  end
                else
                  if _pc_7 <= 149 then
                    if _pc_7 <= 148 then
                      if p2 then
                        _pc_7 = 151
                      else
                        _pc_7 = 159
                      end
                    else
                      if v11.honeymask then
                        _pc_7 = 107
                      else
                        _pc_7 = 148
                      end
                    end
                  else
                    if v11.instant and (v11.instants and (v11.instants.Whirligig and not _c1_4(ctx, v6))) then
                      _pc_7 = 125
                    else
                      _pc_7 = 137
                    end
                  end
                end
              else
                if _pc_7 <= 159 then
                  if _pc_7 <= 158 then
                    if _pc_7 <= 157 then
                      if p2 then
                        _pc_7 = 151
                      else
                        _pc_7 = 159
                      end
                    else
                      return "restart"
                    end
                  else
                    return "balloon"
                  end
                else
                  if _pc_7 <= 164 then
                    if _pc_7 <= 163 then
                      return "balloon"
                    else
                      bG = bG.Obj:FindFirstChild("BG")
                      _pc_7 = 817
                    end
                  else
                    if (v11.resetconvert or v11.reset) and _c1_2() then
                      _pc_7 = 163
                    else
                      _pc_7 = 106
                    end
                  end
                end
              end
            end
          else
            if _pc_7 <= 289 then
              if _pc_7 <= 237 then
                if _pc_7 <= 192 then
                  if _pc_7 <= 186 then
                    if _pc_7 <= 179 then
                      if v11.balloonbloat then
                        _pc_7 = 240
                      else
                        _pc_7 = 507
                      end
                    else
                      if v11.balloonbag then
                        _pc_7 = 501
                      else
                        _pc_7 = 179
                      end
                    end
                  else
                    if _pc_7 <= 190 then
                      if Atlas.State.CurrentField then
                        _pc_7 = 192
                      else
                        _pc_7 = 199
                      end
                    else
                      bG = Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField
                      if bG then
                        _pc_7 = 311
                      else
                        _pc_7 = 199
                      end
                    end
                  end
                else
                  if _pc_7 <= 221 then
                    if _pc_7 <= 199 then
                      if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.MasterRoomShop)).magnitude < 20 then
                        _pc_7 = 311
                      else
                        _pc_7 = 9
                      end
                    else
                      v6 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
                      if v6.Coconut and os.time() - v6.Coconut < 10 then
                        _pc_7 = 431
                      else
                        _pc_7 = 409
                      end
                    end
                  else
                    if v7 then
                      _pc_7 = 359
                    else
                      _pc_7 = 297
                    end
                  end
                end
              else
                if _pc_7 <= 252 then
                  if _pc_7 <= 240 then
                    if _pc_7 <= 238 then
                      v7 = v11.balloon
                      if v7 then
                        _pc_7 = 594
                      else
                        _pc_7 = 369
                      end
                    else
                      bG = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, "Bubble Bloat")
                      if bG then
                        _pc_7 = 260
                      else
                        _pc_7 = 507
                      end
                    end
                  else
                    if 0.8 < bG.Bar.Size.Y.Scale then
                      _pc_7 = 289
                    else
                      _pc_7 = 280
                    end
                  end
                else
                  if _pc_7 <= 280 then
                    if _pc_7 <= 260 then
                      bG = bG.Obj:FindFirstChild("BG")
                      _pc_7 = 818
                    else
                      _pc_7 = 507
                    end
                  else
                    return "balloon"
                  end
                end
              end
            else
              if _pc_7 <= 326 then
                if _pc_7 <= 309 then
                  if _pc_7 <= 306 then
                    if _pc_7 <= 297 then
                      bG = v11.honey
                      if bG then
                        _pc_7 = 359
                      else
                        _pc_7 = 9
                      end
                    else
                      return
                    end
                  else
                    if _pc_7 <= 307 then
                      return "honey"
                    else
                      return
                    end
                  end
                else
                  if _pc_7 <= 315 then
                    if _pc_7 <= 311 then
                      if v7 then
                        _pc_7 = 481
                      else
                        _pc_7 = 11
                      end
                    else
                      v9 = _c1_1()
                      v11 = Atlas.Config.convert
                      v6 = v8
                      if p2 then
                        _pc_7 = 221
                      else
                        _pc_7 = 433
                      end
                    end
                  else
                    if v7 then
                      _pc_7 = 186
                    else
                      _pc_7 = 468
                    end
                  end
                end
              else
                if _pc_7 <= 347 then
                  if _pc_7 <= 332 then
                    if _pc_7 <= 327 then
                      if v11.instant and (v11.instants and v11.instants.Whirligig) then
                        _pc_7 = 332
                      else
                        _pc_7 = 480
                      end
                    else
                      if _c1_4(ctx, v6) then
                        _pc_7 = 347
                      else
                        _pc_7 = 358
                      end
                    end
                  else
                    return "balloon"
                  end
                else
                  if _pc_7 <= 359 then
                    if _pc_7 <= 358 then
                      return "restart"
                    else
                      bG = v9 >= v11.honeyat
                      if bG then
                        _pc_7 = 450
                      else
                        _pc_7 = 9
                      end
                    end
                  else
                    if p2 then
                      _pc_7 = 327
                    else
                      _pc_7 = 480
                    end
                  end
                end
              end
            end
          end
        else
          if _pc_7 <= 543 then
            if _pc_7 <= 450 then
              if _pc_7 <= 409 then
                if _pc_7 <= 399 then
                  if _pc_7 <= 392 then
                    if _pc_7 <= 369 then
                      if p3 then
                        _pc_7 = 326
                      else
                        _pc_7 = 392
                      end
                    else
                      if v7 then
                        _pc_7 = 601
                      else
                        _pc_7 = 468
                      end
                    end
                  else
                    if _pc_7 <= 393 then
                      if bG then
                        _pc_7 = 311
                      else
                        _pc_7 = 9
                      end
                    else
                      if v7 then
                        _pc_7 = 359
                      else
                        _pc_7 = 297
                      end
                    end
                  end
                else
                  if _pc_7 <= 403 then
                    if _pc_7 <= 401 then
                      return
                    else
                      if p2 then
                        _pc_7 = 608
                      else
                        _pc_7 = 433
                      end
                    end
                  else
                    if v6["Micro-Converter"] and os.time() - v6["Micro-Converter"] < 5 then
                      _pc_7 = 401
                    else
                      _pc_7 = 403
                    end
                  end
                end
              else
                if _pc_7 <= 440 then
                  if _pc_7 <= 433 then
                    if _pc_7 <= 431 then
                      return
                    else
                      if p3 and 0 < v9 then
                        _pc_7 = 307
                      else
                        _pc_7 = 238
                      end
                    end
                  else
                    if _pc_7 <= 438 then
                      if v11.honeymask then
                        _pc_7 = 485
                      else
                        _pc_7 = 368
                      end
                    else
                      return "balloon"
                    end
                  end
                else
                  if _pc_7 <= 443 then
                    if _pc_7 <= 441 then
                      return
                    else
                      bG = _u1_5[1][_u1_5[2]] == 0
                      if bG then
                        _pc_7 = 311
                      else
                        _pc_7 = 190
                      end
                    end
                  else
                    v3 = v11.convertfield
                    bG = not v3
                    if v3 then
                      _pc_7 = 443
                    else
                      _pc_7 = 393
                    end
                  end
                end
              end
            else
              if _pc_7 <= 481 then
                if _pc_7 <= 465 then
                  if _pc_7 <= 454 then
                    if _pc_7 <= 453 then
                      if p2 then
                        _pc_7 = 438
                      else
                        _pc_7 = 480
                      end
                    else
                      if (v11.resetconvert or v11.reset) and _c1_2() then
                        _pc_7 = 440
                      else
                        _pc_7 = 453
                      end
                    end
                  else
                    if _pc_7 <= 462 then
                      if v7 then
                        _pc_7 = 359
                      else
                        _pc_7 = 297
                      end
                    else
                      if _u1_5[1][_u1_5[2]] then
                        _pc_7 = 589
                      else
                        _pc_7 = 306
                      end
                    end
                  end
                else
                  if _pc_7 <= 480 then
                    if _pc_7 <= 468 then
                      if v11.wait then
                        _pc_7 = 465
                      else
                        _pc_7 = 237
                      end
                    else
                      return "balloon"
                    end
                  else
                    if v11.balloonbag then
                      _pc_7 = 65
                    else
                      _pc_7 = 70
                    end
                  end
                end
              else
                if _pc_7 <= 507 then
                  if _pc_7 <= 501 then
                    if _pc_7 <= 485 then
                      if Atlas.Player.Character:FindFirstChild("Honey Mask") or not _c1_3(ctx, "Honey Mask") then
                        _pc_7 = 69
                      else
                        _pc_7 = 806
                      end
                    else
                      return "balloon"
                    end
                  else
                    if v7 then
                      _pc_7 = 601
                    else
                      _pc_7 = 468
                    end
                  end
                else
                  if _pc_7 <= 537 then
                    if _pc_7 <= 515 then
                      if os.clock() - _u1_5[1][_u1_5[2]] < v11.waittime then
                        _pc_7 = 441
                      else
                        _pc_7 = 462
                      end
                    else
                      if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Festive Blessing") then
                        _pc_7 = 554
                      else
                        _pc_7 = 433
                      end
                    end
                  else
                    v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura")
                    _pc_7 = 555
                  end
                end
              end
            end
          else
            if _pc_7 <= 712 then
              if _pc_7 <= 608 then
                if _pc_7 <= 589 then
                  if _pc_7 <= 555 then
                    if _pc_7 <= 554 then
                      return
                    else
                      if v5 then
                        _pc_7 = 309
                      else
                        _pc_7 = 537
                      end
                    end
                  else
                    if _pc_7 <= 564 then
                      v5 = Atlas.Config.autofarm.gummy
                      if v5 then
                        _pc_7 = 543
                      else
                        _pc_7 = 537
                      end
                    else
                      if _u1_5[1][_u1_5[2]] ~= 0 then
                        _pc_7 = 515
                      else
                        _pc_7 = 399
                      end
                    end
                  end
                else
                  if _pc_7 <= 601 then
                    if _pc_7 <= 594 then
                      v7 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "HiveBalloon")
                      if p3 then
                        _pc_7 = 326
                      else
                        _pc_7 = 392
                      end
                    else
                      bG = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Balloon Blessing")
                      if bG and not (3600 - (os.time() - bG) <= v11.balloonat * 60) then
                        _pc_7 = 468
                      else
                        _pc_7 = 454
                      end
                    end
                  else
                    if v11.honey and v11.honeyat <= v9 and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Festive Blessing") then
                      do
                        if p2 and v11.instant and v11.instants and (v11.instants["Micro Converter"] or v11.instants["Micro-Converter"]) then
                          local pTimes = (type(v6) == "table") and v6 or nil
                          if not pTimes then
                            local okPt, resPt = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
                            if okPt and type(resPt) == "table" then
                              pTimes = resPt
                            end
                          end
                          local lastMc = pTimes and pTimes["Micro-Converter"]
                          if not (lastMc and os.time() - lastMc < 5) and Atlas.State.CurrentField and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField then
                            local okMc, mcCount = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "Micro-Converter" })
                            if okMc and type(mcCount) == "number" and mcCount > 0 then
                              Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Micro-Converter" })
                              if pTimes then
                                pTimes["Micro-Converter"] = os.time()
                              end
                              return
                            end
                          end
                        end
                      end
                      _pc_7 = 766
                    else
                      _pc_7 = 10
                    end
                  end
                end
              else
                if _pc_7 <= 688 then
                  if _pc_7 <= 633 then
                    if _pc_7 <= 611 then
                      if Atlas.Config.autofarm.pop and (Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura") or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Tidal Surge")) or Atlas.Config.autofarm.scorching and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura") then
                        _pc_7 = 309
                      else
                        _pc_7 = 564
                      end
                    else
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Snowflake" })
                      v6.Snowflake = os.time()
                      return
                    end
                  else
                    v3 = v6.Coconut
                    bG = not v3
                    if v3 then
                      _pc_7 = 694
                    else
                      _pc_7 = 703
                    end
                  end
                else
                  if _pc_7 <= 703 then
                    if _pc_7 <= 694 then
                      bG = os.time() - v6.Coconut > 10
                      _pc_7 = 703
                    else
                      if bG and Atlas.State.CurrentField and not (Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= Atlas.State.CurrentField) then
                        _pc_7 = 740
                      else
                        _pc_7 = 726
                      end
                    end
                  else
                    bG = v9 >= v11.coconutat
                    _pc_7 = 819
                  end
                end
              end
            else
              if _pc_7 <= 802 then
                if _pc_7 <= 766 then
                  if _pc_7 <= 726 then
                    if _pc_7 <= 717 then
                      bG = v11.coconut
                      if bG then
                        _pc_7 = 712
                      else
                        _pc_7 = 726
                      end
                    else
                      if p2 then
                        _pc_7 = 611
                      else
                        _pc_7 = 433
                      end
                    end
                  else
                    if _pc_7 <= 740 then
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Coconut" })
                      v6.Coconut = os.time()
                      return
                    else
                      if Atlas.Config.beesmas.snowflake and (v9 >= Atlas.Config.beesmas.snowflakeat and not (v6.Snowflake and not (3 < os.time() - v6.Snowflake)) and (Atlas.State.CurrentField and not (Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= Atlas.State.CurrentField) and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cool Breeze"))) then
                        _pc_7 = 633
                      else
                        _pc_7 = 717
                      end
                    end
                  end
                else
                  if _pc_7 <= 796 then
                    if _pc_7 <= 788 then
                      return "honey"
                    else
                      if (v11.resetconvert or v11.reset) then
                        _pc_7 = 802
                      else
                        _pc_7 = 788
                      end
                    end
                  else
                    _c1_2()
                    return "honey"
                  end
                end
              else
                if _pc_7 <= 816 then
                  if _pc_7 <= 814 then
                    if _pc_7 <= 806 then
                      return "restart"
                    else
                      return
                    end
                  else
                    if ctx.cancelled then
                      _pc_7 = 814
                    else
                      _pc_7 = 315
                    end
                  end
                else
                  if _pc_7 <= 818 then
                    if _pc_7 <= 817 then
                      if bG and 0.8 < bG.Bar.Size.Y.Scale then
                        _pc_7 = 177
                      else
                        _pc_7 = 11
                      end
                    else
                      if bG then
                        _pc_7 = 252
                      else
                        _pc_7 = 507
                      end
                    end
                  else
                    if bG then
                      _pc_7 = 688
                    else
                      _pc_7 = 726
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[8], _R[9], Atlas.Features.EquipGear, _R[10], _openUpv(_uv, _R, 6))

  -- === Task: convert ===
  task_Convert = (function(_c1_1)
    return function(ctx, p2)
      local v2, v3, now
      if _c1_1 then
        if p2 or Atlas.Config.convert.honey or Atlas.Config.convert.balloon then
          v2 = Atlas.Features.ConvertPollen(ctx, true, _c1_1.Phase.Value ~= "Idle")
          if not v2 then
            if p2 then
              v2 = "honey"
              if not v2 then
                return
              end
            elseif not v2 then
              return
            end
          end
          if v2 == "restart" then
            return true
          else
            Atlas.UI.Console.status(true, "Converting", v2)
            while Atlas.Features.ConvertPollen(ctx, nil, true) and Atlas.Services.RunService.Heartbeat:Wait() do
              if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive", nil, nil, true) then
                v2 = Atlas.Webhooks.hourstart
                if v2 then
                  v2 = Atlas.Webhooks.laststatus ~= 2
                  if v2 then
                    v2 = Atlas.Config.webhook.graph
                    if v2 or Atlas.Config.webhook.dashboard then
                      Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 2
                      Atlas.Webhooks.laststatus = 2
                    end
                  end
                end
                if Atlas.Config.convert.balloon and Atlas.Config.convert.enzymes and Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "HiveBalloon") then
                  Atlas.Features.UseBuffs({ Skip = true, Enzymes = true })
                end
                if Atlas.Config.beesmas.coolbreeze and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cool Breeze") then
                  v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "PlayerActiveTimes")
                  v3 = v2.Snowflake
                  now = not v3
                  if v3 then
                    if os.time() - v2.Snowflake > 3 then
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Snowflake" })
                      v2.Snowflake = os.time()
                    end
                  elseif now then
                    Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Snowflake" })
                    v2.Snowflake = os.time()
                  end
                end
                if _c1_1.Phase.Value == "Idle" then
                  Atlas.ClientStatCache(Atlas.Modules.Hives, Atlas.Player.LocalPlayer, _c1_1.Platform.Value)
                  now = os.clock()
                  while true do
                    v2 = _c1_1.Phase.Value == "Idle"
                    if v2 and os.clock() - now < 2 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                    break
                  end
                  if _c1_1.Phase.Value == "Idle" then
                    Atlas.UI.Console.error("Failed to press convert button")
                  end
                end
                now = os.clock()
                while true do
                  v2 = ctx.cancelled
                  v3 = not v2
                  if v2 then
                    if v3 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                  elseif os.clock() - now < 1 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    continue
                  end
                  break
                end
              else
                return true
              end
            end
            now = os.clock()
            while not (ctx.cancelled or not (os.clock() - now < 5)) do
              Atlas.Services.RunService.Heartbeat:Wait()
            end
            if ctx.cancelled then
              return true
            else
              return
            end
          end
        else
          return
        end
      else
        return
      end
    end
  end)(Atlas.Player.Hive)
  Atlas.TaskManager:Add("convert", task_Convert, true, nil, { "combofield", "ignorefield", "ignoreconvert" })
  _closeUpv(_uv, _R, 6)
  Atlas.State.Timers.mask = function()
    local v7, v8, v9, v10
    v9 = Atlas.Config.convert.honeymask
    if not v9 then
      v9 = Atlas.Config.beesmas.honeymaskwreath
    end
    Atlas.TaskManager:Cancel("convert", v9, Atlas.TaskManager.task2, "cancelled2")
    v10 = Atlas.TaskManager
    v8 = v10
    v7 = v10.Cancel
    v10 = Atlas.Config.combat.demonmask
    if not v10 then
      v10 = v9
    end
    v7(v8, "mask", v10, Atlas.TaskManager.task2, "cancelled", true)
    return
  end

  -- === Task: mask ===
  _R[144] = (function(_c1_1)
    return function(p1)
      local v32
      v32 = Atlas.Config.convert.defaultmask
      if (v32 ~= "Demon Mask" or not (Atlas.Config.vars.movement ~= "Tween")) and (v32 ~= "Diamond Mask" or not (Atlas.Config.vars.movement ~= "Tween" and not Atlas.Player.Character:FindFirstChild("Glider"))) and not (Atlas.Player.Character:FindFirstChild(v32) or not _c1_1(p1, v32)) then
        return true
      else
        return
      end
    end
  end)(Atlas.Features.EquipGear)
  Atlas.TaskManager:Add("mask", _R[144], true, "mask", { "combofield", "ignoremask" })

  -- === Task: movetofield ===
  v145 = function(ctx)
    local i, item, pos, i2, item2, pos2, v33
    if Atlas.State.CurrentField and Atlas.Features and Atlas.Features.EnsureFieldTracked then
      pcall(Atlas.Features.EnsureFieldTracked, Atlas.State.CurrentField)
    end
    pos2 = Atlas.Player.HRP.Position
    for i, item in ipairs(Atlas.Data.FieldBounds) do
      if ctx.cancelled then
        return true
      elseif ctx.cancelled2 then
        return true
      elseif item.min.X <= pos2.X and (pos2.X <= item.max.X and item.min.Y <= pos2.Y and (pos2.Y <= item.max.Y and item.min.Z <= pos2.Z and pos2.Z <= item.max.Z)) then
        if item.name ~= Atlas.State.CurrentField then
          break
        else
          return
        end
      end
    end
    if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
      return true
    else
      v33 = Atlas.State.CurrentFieldPos
      if Atlas.State.CurrentField == "Coconut Field" then
        v33 = v33 + Vector3.new(0, 0, -10)
      end
      if Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, v33) then
        if Atlas.Config.vars.movement ~= "Walk" or Atlas.Movement.FindPath(ctx, v33, Atlas.State.CurrentField) then
          pos = Atlas.Player.HRP.Position
          Atlas.State.CurrentFieldPart = nil
          for i2, item2 in ipairs(Atlas.Data.FieldBounds) do
            if ctx.cancelled then
              return true
            elseif ctx.cancelled2 then
              return true
            elseif item2.min.X <= pos.X and (pos.X <= item2.max.X and item2.min.Y <= pos.Y and (pos.Y <= item2.max.Y and item2.min.Z <= pos.Z and pos.Z <= item2.max.Z)) then
              if item2.name ~= Atlas.State.CurrentField then
                Atlas.State.CurrentFieldPart = item2.name
                return true
              else
                return
              end
            end
          end
          return true
        else
          return true
        end
      else
        return true
      end
    end
  end
  Atlas.TaskManager:Add("movetofield", v145, true, _R[5], { "ignorefield" })

  -- === Task: avoidmondo ===
  v145 = function(p1)
    local v1, v3, v5, hrp
    if Atlas.State.CurrentField == "Mountain Top Field" then
      hrp = Atlas.State.Trackers.mondo:FindFirstChild("HumanoidRootPart")
      if hrp then
        v1 = Atlas.Config.combat
        v3 = v1.stingers
        if v3 then
          v3 = v1.stingers2
          if v3 then
            v3 = v1.stingers2["Mondo Chick"]
          end
        end
        v5 = v1.starsaw
        if v5 then
          v5 = v1.starsaw2
          if v5 then
            v5 = v1.starsaw2["Mondo Chick"]
            if v3 then
              Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
            elseif v5 then
              Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
            end
          elseif v3 then
            Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
          elseif v5 then
            Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
          end
        elseif v3 then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
        elseif v5 then
          Atlas.Features.UseBuffs({ Skip = true, Stingers = v3, StarSaw = v5 })
        end
        if not p1.avoid then
          v3 = {}
          p1.avoid = v3
        end
        p1.avoid[hrp] = 40
        p1.range = nil
        p1.ignoremask = true
        p1.ignoremats = true
        p1.ignoreconvert = true
        p1.ignoresprinklers = true
        p1.ignoreavoidmobs = true
        p1.ignorestatus = true
        return
      end
    end
    return
  end
  Atlas.TaskManager:Add("avoidmondo", v145, true, "avoidmondo", { "ignorefield" })

  -- === Task: avoidsnail ===
  v145 = function(p1)
    local v2, k, v7, v8, target, hrp, v14
    v2 = Atlas.State.Trackers.snailold
    if v2 then
      if v2[1].Parent then
        if v2 then
          k = Atlas.Config.combat
          v7 = k.stingers
          if v7 then
            v7 = k.stingers2
            if v7 then
              v7 = k.stingers2["Stump Snail"]
            end
          end
          v8 = k.starsaw
          if v8 then
            v8 = k.starsaw2
            if v8 then
              v8 = k.starsaw2["Stump Snail"]
              if v7 then
                Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
              elseif v8 then
                Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
              end
            elseif v7 then
              Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
            elseif v8 then
              Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
            end
          elseif v7 then
            Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
          elseif v8 then
            Atlas.Features.UseBuffs({ Skip = true, Stingers = v7, StarSaw = v8 })
          end
          if not p1.avoid then
            v7 = {}
            p1.avoid = v7
          end
          p1.avoid[v2[2]] = 25
          p1.range = hrp
          p1.ignoremask = true
          p1.ignoremats = true
          p1.ignoreconvert = true
          p1.ignoresprinklers = true
          p1.ignoreavoidmobs = true
          p1.ignorestatus = true
          return
        end
      else
        Atlas.State.Trackers.snailold = nil
      end
    end
    k, v7, v8 = pairs(Atlas.State.Trackers.stumpsnail)
    v14 = nil
    for k in k, v7, v8 do
      target = k:FindFirstChild("Target")
      hrp = k:FindFirstChild("HumanoidRootPart")
      if hrp then
        if target then
          if not hrp then
            continue
          end
        else
          v14 = true
          if not hrp then
            continue
          end
        end
      else
        v14 = true
        if not hrp then
          continue
        end
      end
      if target and target.Value and not (target.Value.Name ~= Atlas.Player.LocalPlayer.Name) then
        Atlas.State.Trackers.snailold = { k, hrp }
        return true
      end
    end
    if v14 then
      return
    else
      Atlas.TaskManager.tasks.avoidsnail = nil
      return
    end
  end
  Atlas.TaskManager:Add("avoidsnail", v145, true, "avoidsnail", { "ignorefield" })

  -- === Task: avoidvicious ===
  v145 = function(ctx)
    local k, v, v6, i, item, v11, v12, v2
    k = Atlas.State.Trackers.viciousold
    if k then
      if k[1].Parent then
        if k then
          if not ctx.avoid then
            v6 = {}
            ctx.avoid = v6
          end
          ctx.origin = k[2].root.Position
          ctx.range = 30
          for k, v in pairs(Atlas.State.Trackers.avoid) do
            ctx.avoid[k] = v
          end
          ctx.ignoremask = true
          ctx.ignoremats = true
          ctx.ignoreconvert = true
          ctx.ignoresprinklers = true
          ctx.ignoreavoidmobs = true
          ctx.ignorestatus = true
          v12 = workspace.Particles.WTs:FindFirstChild("WaitingThorn")
          if v12 and v12.Parent then
            ctx.loot = true
            ctx.origin = v12.Position + Vector3.new(0, 0, 5)
            ctx.range = 6
            return
          else
            return
          end
        end
      else
        Atlas.State.Trackers.viciousold = v11
      end
    end
    k = {}
    item = k
    item[1] = Atlas.State.Trackers.viciousgifted
    item[2] = Atlas.State.Trackers.vicious
    for i, item in ipairs(k) do
      for v12, v2 in pairs(item) do
        if ctx.cancelled then
          return true
        elseif Atlas.State.CurrentField == v2.field then
          Atlas.State.Trackers.viciousold = { v12, v2 }
          return true
        end
      end
    end
    return
  end
  Atlas.TaskManager:Add("avoidvicious", v145, true, "avoidvicious", { "ignorefield" })

  -- === Task: avoidaphid ===
  v145 = function(p1)
    local v1, k, v
    v1 = Atlas.State.Trackers.aphidold
    if v1 then
      if v1[1].Parent then
        if v1 then
          v1 = v1[2].root
          if not p1.avoid then
            v = {}
            p1.avoid = v
          end
          p1.avoid[v1] = 20
          p1.origin = v1.Position
          p1.range = 60
          p1.ignoremask = true
          p1.ignoremats = true
          p1.ignoreconvert = true
          p1.ignoresprinklers = true
          p1.ignoreavoidmobs = true
          p1.ignorestatus = true
          return
        end
      else
        Atlas.State.Trackers.aphidold = nil
      end
    end
    for k, v in pairs(Atlas.State.Trackers.aphid) do
      if Atlas.State.CurrentField == v.field then
        Atlas.State.Trackers.aphidold = { k, v }
        return true
      end
    end
    return
  end
  Atlas.TaskManager:Add("avoidaphid", v145, true, "avoidaphid", { "ignorefield" })

  -- === Task: graphstatus2 ===
  v145 = function()
    if Atlas.Webhooks.hourstart then
      if Atlas.Webhooks.laststatus ~= 1 then
        Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 1
        Atlas.Webhooks.laststatus = 1
      end
      if Atlas.State.CurrentField then
        if Atlas.Webhooks.lastfield ~= Atlas.State.CurrentField then
          Atlas.Webhooks.graph.field[tostring(os.time() - Atlas.Webhooks.hourstart)] = Atlas.State.CurrentField
          Atlas.Webhooks.lastfield = Atlas.State.CurrentField
          return
        else
          return
        end
      else
        return
      end
    else
      return
    end
  end
  Atlas.TaskManager:Add("graphstatus2", v145, true, "graphstatus2", { "ignorestatus" })

  -- === Task: combococonut ===
  _R[144] = function(ctx, p2)
    local v3, k, v, v6, v7, v10, now, v16, v2, v19, v21, v22
    local v23, v26, v28
    local _forStack_1 = {}
    local _pc_1 = 524
    while _pc_1 do
      if _pc_1 <= 372 then
        if _pc_1 <= 257 then
          if _pc_1 <= 183 then
            if _pc_1 <= 156 then
              if _pc_1 <= 52 then
                if _pc_1 <= 21 then
                  if _pc_1 <= 10 then
                    Atlas.Player.Humanoid:Move(Vector3.new(0, 0, 0), false)
                    Atlas.Services.RunService.PreRender:Wait()
                    _pc_1 = 21
                  else
                    if ctx.cancelled or (ctx.cancelled2 or not v7[v28]) then
                      _pc_1 = 429
                    else
                      _pc_1 = 10
                    end
                  end
                else
                  k = Atlas.Services.TweenService
                  v3 = k.Create
                  v21 = Atlas.Player.HRP
                  v22 = TweenInfo.new(math.sqrt(v) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                  v23 = { CFrame = CFrame.new(v28) }
                  v19 = v3(k, v21, v22, v23)
                  v19:Play()
                  v19.Completed:Wait()
                  _pc_1 = 73
                end
              else
                if _pc_1 <= 148 then
                  if _pc_1 <= 73 then
                    if p2 then
                      _pc_1 = 21
                    else
                      _pc_1 = 430
                    end
                  else
                    return true
                  end
                else
                  Atlas.Player.Humanoid.WalkSpeed = Atlas.Config.vars.walkspeed2
                  _pc_1 = 227
                end
              end
            else
              if _pc_1 <= 175 then
                if _pc_1 <= 171 then
                  if _pc_1 <= 168 then
                    if ctx.cancelled then
                      _pc_1 = 205
                    else
                      _pc_1 = 252
                    end
                  else
                    v16 = Atlas.Player.HRP.Position
                    v2 = 0
                    _pc_1 = 192
                  end
                else
                  v16 = Atlas.Player.HRP.Position
                  v2 = 0
                  _pc_1 = 219
                end
              else
                if _pc_1 <= 179 then
                  v2 = v2 + v3
                  if 0.1 < v2 then
                    _pc_1 = 258
                  else
                    _pc_1 = 219
                  end
                else
                  if v7[v28] then
                    _pc_1 = 185
                  else
                    _pc_1 = 257
                  end
                end
              end
            end
          else
            if _pc_1 <= 219 then
              if _pc_1 <= 195 then
                if _pc_1 <= 192 then
                  if _pc_1 <= 185 then
                    v10 = v28.X - Atlas.Player.HRP.Position.X
                    v6 = v28.Z - Atlas.Player.HRP.Position.Z
                    if v10 * v10 + v6 * v6 < 64 then
                      _pc_1 = 222
                    else
                      _pc_1 = 254
                    end
                  else
                    _pc_1 = 168
                  end
                else
                  if ((Atlas.Player.HRP.Position - v16)).magnitude < 0.1 then
                    _pc_1 = 179
                  else
                    _pc_1 = 175
                  end
                end
              else
                if _pc_1 <= 205 then
                  return true
                else
                  _pc_1 = 192
                end
              end
            else
              if _pc_1 <= 252 then
                if _pc_1 <= 227 then
                  if _pc_1 <= 222 then
                    if p2 then
                      _pc_1 = 21
                    else
                      _pc_1 = 430
                    end
                  else
                    Atlas.Player.Humanoid:Move(Vector3.new(v10, 0, v6).Unit, false)
                    v3 = Atlas.Services.RunService.PreRender:Wait()
                    if 0.2 < os.clock() - now then
                      _pc_1 = 195
                    else
                      _pc_1 = 171
                    end
                  end
                else
                  if ctx.cancelled2 then
                    _pc_1 = 148
                  else
                    _pc_1 = 183
                  end
                end
              else
                if _pc_1 <= 254 then
                  if Atlas.Config.vars.wsenabled and (Atlas.Config.vars.smartws and (Atlas.Config.vars.smartcombo and Atlas.Player.Humanoid.WalkSpeed < Atlas.Config.vars.walkspeed2)) then
                    _pc_1 = 156
                  else
                    _pc_1 = 227
                  end
                else
                  return true
                end
              end
            end
          end
        else
          if _pc_1 <= 312 then
            if _pc_1 <= 284 then
              if _pc_1 <= 266 then
                if _pc_1 <= 263 then
                  if _pc_1 <= 258 then
                    return true
                  else
                    Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
                    v3 = v28.X - Atlas.Player.HRP.Position.X
                    k = v28.Z - Atlas.Player.HRP.Position.Z
                    v = v3 * v3 + k * k
                    if 64 < v then
                      _pc_1 = 52
                    else
                      _pc_1 = 73
                    end
                  end
                else
                  return true
                end
              else
                if _pc_1 <= 275 then
                  if _pc_1 <= 267 then
                    Atlas.TaskManager.tasks.combococonut = nil
                    return
                  else
                    table.remove(_forStack_1)
                    if v28 then
                      _pc_1 = 634
                    else
                      _pc_1 = 624
                    end
                  end
                else
                  if ctx.cancelled then
                    _pc_1 = 393
                  else
                    _pc_1 = 394
                  end
                end
              end
            else
              if _pc_1 <= 298 then
                if _pc_1 <= 289 then
                  if _pc_1 <= 288 then
                    return true
                  else
                    k = Atlas.Config.vars.walkspeed2
                    _pc_1 = 636
                  end
                else
                  if v2.Field == Atlas.State.CurrentField then
                    _pc_1 = 312
                  else
                    _pc_1 = 314
                  end
                end
              else
                if _pc_1 <= 307 then
                  v26 = true
                  v28 = v16
                  _pc_1 = 275
                else
                  if ctx.avoid then
                    _pc_1 = 324
                  else
                    _pc_1 = 319
                  end
                end
              end
            end
          else
            if _pc_1 <= 339 then
              if _pc_1 <= 324 then
                if _pc_1 <= 319 then
                  if _pc_1 <= 314 then
                    v26 = true
                    _pc_1 = 519
                  else
                    v26 = true
                    v28 = v16
                    _pc_1 = 275
                  end
                else
                  if Atlas.Movement.MathHelper(v16, ctx.avoid) then
                    _pc_1 = 314
                  else
                    _pc_1 = 307
                  end
                end
              else
                if _pc_1 <= 331 then
                  if 1 < v2.End - (os.clock() + v3 / (k * k)) then
                    _pc_1 = 342
                  else
                    _pc_1 = 339
                  end
                else
                  _pc_1 = 298
                end
              end
            else
              if _pc_1 <= 368 then
                if _pc_1 <= 356 then
                  if _pc_1 <= 342 then
                    v26 = true
                    _pc_1 = 519
                  else
                    v2.Field = Atlas.Movement.RawHelper(v16)
                    if v2.Field then
                      _pc_1 = 368
                    else
                      _pc_1 = 387
                    end
                  end
                else
                  if p2 then
                    _pc_1 = 372
                  else
                    _pc_1 = 298
                  end
                end
              else
                if _pc_1 <= 369 then
                  k = Atlas.Config.vars.smartws
                  _pc_1 = 635
                else
                  v3 = v16.X - Atlas.Player.HRP.Position.X
                  k = v16.Z - Atlas.Player.HRP.Position.Z
                  v3 = v3 * v3 + k * k
                  k = Atlas.Config.vars.wsenabled
                  if k then
                    _pc_1 = 369
                  else
                    _pc_1 = 380
                  end
                end
              end
            end
          end
        end
      else
        if _pc_1 <= 551 then
          if _pc_1 <= 447 then
            if _pc_1 <= 394 then
              if _pc_1 <= 387 then
                if _pc_1 <= 383 then
                  if _pc_1 <= 380 then
                    k = Atlas.Player.Humanoid.WalkSpeed
                    _pc_1 = 331
                  else
                    k = Atlas.Config.vars.smartcombo
                    _pc_1 = 637
                  end
                else
                  v7[v16] = nil
                  v26 = true
                  _pc_1 = 519
                end
              else
                if _pc_1 <= 393 then
                  if _pc_1 <= 391 then
                    if v2.Field then
                      _pc_1 = 368
                    else
                      _pc_1 = 356
                    end
                  else
                    return true
                  end
                else
                  if ctx.cancelled2 then
                    _pc_1 = 288
                  else
                    _pc_1 = 391
                  end
                end
              end
            else
              if _pc_1 <= 429 then
                if _pc_1 <= 417 then
                  if _pc_1 <= 410 then
                    now = os.clock()
                    v16 = Atlas.Player.HRP.Position
                    v2 = 0
                    _pc_1 = 168
                  else
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc_1 = 430
                  end
                else
                  return true
                end
              else
                if _pc_1 <= 430 then
                  if ctx.cancelled or (ctx.cancelled2 or not v7[v28]) then
                    _pc_1 = 429
                  else
                    _pc_1 = 417
                  end
                else
                  v3, k = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Coconut Combo")
                  if v3 and os.time() - v3 < 10 and Atlas.Config.autofarm.comboamount <= k then
                    _pc_1 = 539
                  else
                    _pc_1 = 507
                  end
                end
              end
            end
          else
            if _pc_1 <= 528 then
              if _pc_1 <= 522 then
                if _pc_1 <= 519 then
                  if _pc_1 <= 507 then
                    v7 = Atlas.State.Trackers.combococonut
                    if Atlas.Config.detected.fastcombococonut then
                      _pc_1 = 528
                    else
                      _pc_1 = 533
                    end
                  else
                    v28 = nil
                    _pc_1 = 522
                  end
                else
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v16 = _gv0
                    v2 = _gv1
                    _pc_1 = 284
                  else
                    _pc_1 = 275
                  end
                end
              else
                if _pc_1 <= 524 then
                  if Atlas.Config.autofarm.comboamount < 100 then
                    _pc_1 = 447
                  else
                    _pc_1 = 507
                  end
                else
                  k, v, v6 = pairs(v7)
                  v26 = nil
                  table.insert(_forStack_1, _prepGenIter(k, v, v6))
                  _pc_1 = 620
                end
              end
            else
              if _pc_1 <= 545 then
                if _pc_1 <= 539 then
                  if _pc_1 <= 533 then
                    k, v, v6 = pairs(v7)
                    v26 = nil
                    table.insert(_forStack_1, _prepGenIter(k, v, v6))
                    _pc_1 = 519
                  else
                    return
                  end
                else
                  table.remove(_forStack_1)
                  if v28 then
                    _pc_1 = 634
                  else
                    _pc_1 = 624
                  end
                end
              else
                if _pc_1 <= 548 then
                  if ctx.cancelled then
                    _pc_1 = 266
                  else
                    _pc_1 = 569
                  end
                else
                  v.Field = Atlas.Movement.RawHelper(k)
                  if v.Field then
                    _pc_1 = 559
                  else
                    _pc_1 = 576
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 588 then
            if _pc_1 <= 568 then
              if _pc_1 <= 563 then
                if _pc_1 <= 559 then
                  if _pc_1 <= 556 then
                    v26 = true
                    if v3 then
                      _pc_1 = 600
                    else
                      _pc_1 = 620
                    end
                  else
                    v3 = v.Field == Atlas.State.CurrentField
                    if v3 then
                      _pc_1 = 565
                    else
                      _pc_1 = 556
                    end
                  end
                else
                  if v.Field then
                    _pc_1 = 559
                  else
                    _pc_1 = 551
                  end
                end
              else
                if _pc_1 <= 565 then
                  v3 = v.Points >= 30
                  if v3 then
                    _pc_1 = 556
                  else
                    _pc_1 = 592
                  end
                else
                  return true
                end
              end
            else
              if _pc_1 <= 576 then
                if _pc_1 <= 572 then
                  if _pc_1 <= 569 then
                    if ctx.cancelled2 then
                      _pc_1 = 568
                    else
                      _pc_1 = 563
                    end
                  else
                    v26 = v3
                    v28 = k
                    _pc_1 = 545
                  end
                else
                  v7[k] = nil
                  v26 = true
                  _pc_1 = 620
                end
              else
                if _pc_1 <= 580 then
                  v26 = true
                  v3 = true
                  if Atlas.Movement.MathHelper(k, ctx.avoid) then
                    _pc_1 = 620
                  else
                    _pc_1 = 572
                  end
                else
                  v28 = k
                  _pc_1 = 545
                end
              end
            end
          else
            if _pc_1 <= 624 then
              if _pc_1 <= 620 then
                if _pc_1 <= 600 then
                  if _pc_1 <= 592 then
                    v3 = v.End - os.clock() <= 1.5
                    _pc_1 = 556
                  else
                    v26 = true
                    if ctx.avoid then
                      _pc_1 = 580
                    else
                      _pc_1 = 588
                    end
                  end
                else
                  v28 = nil
                  _pc_1 = 622
                end
              else
                if _pc_1 <= 622 then
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc_1 = 548
                  else
                    _pc_1 = 545
                  end
                else
                  if v26 then
                    _pc_1 = 629
                  else
                    _pc_1 = 267
                  end
                end
              end
            else
              if _pc_1 <= 635 then
                if _pc_1 <= 634 then
                  if _pc_1 <= 629 then
                    return
                  else
                    if Atlas.Config.detected.fastcombococonut then
                      _pc_1 = 263
                    else
                      _pc_1 = 410
                    end
                  end
                else
                  if k then
                    _pc_1 = 383
                  else
                    _pc_1 = 380
                  end
                end
              else
                if _pc_1 <= 636 then
                  if k then
                    _pc_1 = 331
                  else
                    _pc_1 = 380
                  end
                else
                  if k then
                    _pc_1 = 289
                  else
                    _pc_1 = 380
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("combococonut", _R[144], true, "combococonut", { "loot", "nowait" })

  -- === Task: avoidmobs ===
  v145 = function(p1)
    local k, v2, v3, v5, v7, v8, v23, target, home
    v8 = {}
    k, v2, v3 = pairs(Atlas.State.Trackers.mob)
    v7 = nil
    for k in k, v2, v3 do
      if not k or k.Parent == nil then
        Atlas.State.Trackers.mob[k] = nil
        continue
      end
      v23 = k:FindFirstChild("MonsterType")
      if v23 then
        v23 = v23.Value
      end
      target = k:FindFirstChild("Target")
      home = k:FindFirstChild("Home")
      if v23 and home and home.Value and target and target.Value and not (target.Value.Name ~= Atlas.Player.LocalPlayer.Name) then
        v5 = v23 == "Ladybug"
        if v5 then
          v8[home.Value.Name] = v23
          v7 = true
        else
          v5 = v23 == "Rhino Beetle"
          if v5 or v23 == "Spider" then
            v8[home.Value.Name] = v23
            v7 = true
          elseif v23 ~= "Mantis" then
            if v23 ~= "Scorpion" then
              if v23 == "Werewolf" then
                v8[home.Value.Name] = v23
                v7 = true
              end
            else
              v8[home.Value.Name] = v23
              v7 = true
            end
          else
            v8[home.Value.Name] = v23
            v7 = true
          end
        end
      end
    end
    if v7 then
      local res = Atlas.Features.KillMob(p1, v8, true)
      local stillAlive = false
      for m in pairs(Atlas.State.Trackers.mob) do
        if not m or m.Parent == nil then
          Atlas.State.Trackers.mob[m] = nil
        else
          local tObj = m:FindFirstChild("Target")
          if tObj and tObj.Value and tObj.Value.Name == Atlas.Player.LocalPlayer.Name then
            stillAlive = true
            break
          end
        end
      end
      if not stillAlive then
        Atlas.TaskManager.tasks.avoidmobs = nil
      end
      return res
    else
      Atlas.TaskManager.tasks.avoidmobs = nil
      return
    end
  end
  Atlas.TaskManager:Add("avoidmobs", v145, true, "avoidmobs", { "ignoreavoidmobs" })
  v149 = function()
    Atlas.State.Trackers.sprinklers = nil
    Atlas.TaskManager.context.cancelled = true
    return
  end
  Atlas.ConnectionManager:Add("died", Atlas.Player.Humanoid.Died:Connect(v149))
  v155 = (function(_c1_1)
    return function(p1)
      Atlas.Player.Character = p1
      Atlas.Player.Humanoid = p1:WaitForChild("Humanoid")
      Atlas.Player.HRP = p1:WaitForChild("HumanoidRootPart")
      Atlas.ConnectionManager:Cancel("died")
      Atlas.ConnectionManager:Add("died", Atlas.Player.Humanoid.Died:Connect(_c1_1))
      return
    end
  end)(v149)
  Atlas.ConnectionManager:Add("character", Atlas.Player.LocalPlayer.CharacterAdded:Connect(v155))
  _R[6] = function(ctx, p2, p3)
    local i, item
    for i, item in ipairs(p3) do
      if ctx.cancelled then
        return true
      elseif ctx.cancelled2 then
        return true
      elseif Atlas.Movement.MoveInField(nil, ctx, item, 4) then
        return true
      else
        if 1 < i then
          task.wait(0.1)
          Atlas.Movement.JumpHelper()
          task.wait(0.2)
        else
          task.wait(0.1)
        end
        Atlas.Movement.DeployGlider(ctx)
        if ctx.cancelled then
          return true
        elseif ctx.cancelled2 then
          return true
        else
          Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Sprinkler Builder" })
          if 1 < #p3 and i < #p3 then
            task.wait(0.8)
          end
        end
      end
    end
    return
  end

  -- === Task: sprinklers ===
  task_Sprinklers = (function(_c1_1)
    return function(p1)
      local v7, v8, v9, v12
      if Atlas.State.Trackers.sprinklers ~= Atlas.State.CurrentField then
        if Atlas.State.Gates.followfield ~= Atlas.State.CurrentField and Atlas.Config.misc.sprinkleronly then
          return
        else
          v7 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, v12, "EquippedSprinkler")
          if p1.onesprinkler then
            v8 = { p1.origin }
            if v8 then
              if _c1_1(p1, v7, v8) then
                return true
              end
            end
            Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
            return
          elseif v7 ~= "The Supreme Saturator" and v7 ~= "Basic Sprinkler" then
            if v7 ~= "Silver Soakers" then
              if v7 ~= "Golden Gushers" then
                v8 = nil
                if v7 ~= "Diamond Drenchers" then
                  if v8 then
                    if _c1_1(p1, v7, v8) then
                      return true
                    end
                  end
                  Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
                  return
                else
                  v8 = { Atlas.State.CurrentFieldPos + Vector3.new(-16, 0, 0), Atlas.State.CurrentFieldPos + Vector3.new(16, 0, 0), Atlas.State.CurrentFieldPos + Vector3.new(0, 0, 16), Atlas.State.CurrentFieldPos + Vector3.new(0, 0, -16) }
                  if v8 then
                    if _c1_1(p1, v7, v8) then
                      return true
                    end
                  end
                  Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
                  return
                end
              else
                v8 = { Atlas.State.CurrentFieldPos + Vector3.new(12, 0, -12), Atlas.State.CurrentFieldPos + Vector3.new(-16, 0, -12), Atlas.State.CurrentFieldPos + Vector3.new(0, 0, 12) }
                if _c1_1(p1, v7, v8) then
                  return true
                else
                  Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
                  return
                end
              end
            else
              v8 = { Atlas.State.CurrentFieldPos + Vector3.new(-12, 0, -12), Atlas.State.CurrentFieldPos + Vector3.new(12, 0, 12) }
              if _c1_1(p1, v7, v8) then
                return true
              else
                Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
                return
              end
            end
          else
            v8 = {}
            if Atlas.Config.autofarm.sprinklerpos ~= "Top" then
              if Atlas.Config.autofarm.sprinklerpos ~= "Bottom" then
                v9 = Atlas.State.CurrentFieldPos
              else
                v9 = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, Atlas.State.CurrentFieldSize.Z / 4)
                if not v9 then
                  v9 = Atlas.State.CurrentFieldPos
                end
              end
            else
              v9 = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, -Atlas.State.CurrentFieldSize.Z / 4)
              if not v9 then
                if Atlas.Config.autofarm.sprinklerpos ~= "Bottom" then
                  v9 = Atlas.State.CurrentFieldPos
                else
                  v9 = Atlas.State.CurrentFieldPos + Vector3.new(0, 0, Atlas.State.CurrentFieldSize.Z / 4)
                  if not v9 then
                    v9 = Atlas.State.CurrentFieldPos
                  end
                end
              end
            end
            v8[1] = v9
            if _c1_1(p1, v7, v8) then
              return true
            else
              Atlas.State.Trackers.sprinklers = Atlas.State.CurrentField
              return
            end
          end
        end
      else
        return
      end
    end
  end)(_R[6])
  Atlas.TaskManager:Add("sprinklers", task_Sprinklers, true, "sprinklers", { "combofield", "loot", "ignoresprinklers" })
  Atlas.TaskManager:Add("materials", Atlas.Features.UseBuffs, true, "materials", { "ignoremats" })

  -- === Task: xflame ===
  v161 = function(ctx)
    local k, v4, v5, k2, v, pos, k3, v2, v11, k4, v13, v14
    local v16, v30, i, v32, i2
    local _forStack = {}
    local _pc = 124
    while _pc do
      if _pc <= 116 then
        if _pc <= 53 then
          if _pc <= 28 then
            if _pc <= 14 then
              if _pc <= 9 then
                if _pc <= 3 then
                  if _pc <= 2 then
                    if k then
                      _pc = 139
                    else
                      _pc = 91
                    end
                  else
                    table.remove(_forStack)
                    k3 = 0
                    v2 = nil
                    k = nil
                    table.insert(_forStack, { kind = "num", cur = Atlas.State.CurrentFieldPos.X - v5 - 3, lim = Atlas.State.CurrentFieldPos.X + v5, step = 3 })
                    _pc = 89
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k4 = _gv0
                    _pc = 75
                  else
                    _pc = 121
                  end
                end
              else
                if _pc <= 13 then
                  if _pc <= 12 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v4 = _gv1
                      _pc = 36
                    else
                      _pc = 56
                    end
                  else
                    return true
                  end
                else
                  if ctx.cancelled2 then
                    _pc = 16
                  else
                    _pc = 42
                  end
                end
              end
            else
              if _pc <= 19 then
                if _pc <= 17 then
                  if _pc <= 16 then
                    return true
                  else
                    v11 = true
                    _pc = 12
                  end
                else
                  if Atlas.State.Trackers.collected[k] then
                    _pc = 17
                  else
                    _pc = 38
                  end
                end
              else
                if _pc <= 27 then
                  if _pc <= 26 then
                    if v then
                      _pc = 28
                    else
                      _pc = 17
                    end
                  else
                    if v13 < k4 then
                      _pc = 28
                    else
                      _pc = 17
                    end
                  end
                else
                  if ctx.avoid then
                    _pc = 32
                  else
                    _pc = 30
                  end
                end
              end
            end
          else
            if _pc <= 38 then
              if _pc <= 32 then
                if _pc <= 30 then
                  if _pc <= 29 then
                    v30 = pos
                    k4 = v13
                    i2 = k
                    _pc = 17
                  else
                    v30 = pos
                    k4 = v13
                    i2 = k
                    _pc = 17
                  end
                else
                  if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                    _pc = 17
                  else
                    _pc = 29
                  end
                end
              else
                if _pc <= 36 then
                  if _pc <= 35 then
                    if pos then
                      _pc = 19
                    else
                      _pc = 17
                    end
                  else
                    if ctx.cancelled then
                      _pc = 13
                    else
                      _pc = 14
                    end
                  end
                else
                  pos = v4.Position
                  v = pos.X - Atlas.Player.HRP.Position.X
                  k3 = pos.Z - Atlas.Player.HRP.Position.Z
                  v13 = v * v + k3 * k3
                  if v4.End - os.clock() - 0.5 < v13 / (Atlas.Player.Humanoid.WalkSpeed * Atlas.Player.Humanoid.WalkSpeed) then
                    _pc = 45
                  else
                    _pc = 49
                  end
                end
              end
            else
              if _pc <= 47 then
                if _pc <= 45 then
                  if _pc <= 42 then
                    v = v4.Touched
                    pos = not v
                    if v then
                      _pc = 35
                    else
                      _pc = 47
                    end
                  else
                    v11 = true
                    _pc = 12
                  end
                else
                  if v4.Field == Atlas.State.CurrentField then
                    _pc = 19
                  else
                    _pc = 17
                  end
                end
              else
                if _pc <= 49 then
                  v = not v30
                  if v30 then
                    _pc = 27
                  else
                    _pc = 26
                  end
                else
                  if v11 then
                    _pc = 73
                  else
                    _pc = 54
                  end
                end
              end
            end
          end
        else
          if _pc <= 89 then
            if _pc <= 64 then
              if _pc <= 60 then
                if _pc <= 56 then
                  if _pc <= 54 then
                    Atlas.TaskManager.tasks.precise = nil
                    _pc = 73
                  else
                    table.remove(_forStack)
                    if v30 then
                      _pc = 64
                    else
                      _pc = 53
                    end
                  end
                else
                  _pc = 73
                end
              else
                if _pc <= 62 then
                  if _pc <= 61 then
                    if v11 then
                      _pc = 60
                    else
                      _pc = 62
                    end
                  else
                    Atlas.TaskManager.tasks.precise = nil
                    _pc = 60
                  end
                else
                  if Atlas.Movement.MoveInField(nil, ctx, v30, 6, k2, i2, nil, Atlas.State.Trackers.collected) then
                    _pc = 70
                  else
                    _pc = 61
                  end
                end
              end
            else
              if _pc <= 75 then
                if _pc <= 73 then
                  if _pc <= 70 then
                    return true
                  else
                    if purple then
                      _pc = 220
                    else
                      _pc = 182
                    end
                  end
                else
                  v4 = k4.X - i
                  v11 = k4.Z - i2
                  v4 = v4 * v4 + v11 * v11
                  if v4 <= 225 then
                    _pc = 142
                  else
                    _pc = 9
                  end
                end
              else
                if _pc <= 84 then
                  if _pc <= 83 then
                    return true
                  else
                    v4 = v.Position
                    k = v.Buff == "Precision"
                    if k then
                      _pc = 189
                    else
                      _pc = 91
                    end
                  end
                else
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i = _lf.cur
                    _pc = 218
                  else
                    _pc = 127
                  end
                end
              end
            end
          else
            if _pc <= 106 then
              if _pc <= 98 then
                if _pc <= 91 then
                  if _pc <= 90 then
                    if ctx.cancelled then
                      _pc = 197
                    else
                      _pc = 130
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      v = _gv1
                      _pc = 202
                    else
                      _pc = 138
                    end
                  end
                else
                  return
                end
              else
                if _pc <= 105 then
                  if _pc <= 103 then
                    return true
                  else
                    table.remove(_forStack)
                    _pc = 89
                  end
                else
                  v5 = os.time() - k > 40
                  if v5 and Atlas.TaskManager.tasks.precise then
                    _pc = 108
                  else
                    _pc = 73
                  end
                end
              end
            else
              if _pc <= 114 then
                if _pc <= 111 then
                  if _pc <= 108 then
                    k2 = Atlas.State.Trackers.precise
                    i, v32, i2 = pairs(k2)
                    v5 = i2
                    v11 = nil
                    v30 = nil
                    k4 = nil
                    i2 = nil
                    table.insert(_forStack, _prepGenIter(i, v32, v5))
                    _pc = 12
                  else
                    k = Vector3.new(i, 0, i2)
                    k3 = v5
                    v2 = k2
                    _pc = 208
                  end
                else
                  return
                end
              else
                if _pc <= 115 then
                  v4 = k2 < v2
                  _pc = 225
                else
                  v5 = pos.precisemark
                  if v5 then
                    _pc = 195
                  else
                    _pc = 73
                  end
                end
              end
            end
          end
        end
      else
        if _pc <= 180 then
          if _pc <= 145 then
            if _pc <= 130 then
              if _pc <= 122 then
                if _pc <= 121 then
                  if _pc <= 118 then
                    return true
                  else
                    table.remove(_forStack)
                    v4 = v5 > k3
                    if v4 then
                      _pc = 180
                    else
                      _pc = 206
                    end
                  end
                else
                  v30 = v4
                  v11 = k4
                  i2 = k2
                  _pc = 91
                end
              else
                if _pc <= 127 then
                  if _pc <= 124 then
                    pos = Atlas.Config.autofarm
                    k, v4 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
                    if k then
                      _pc = 176
                    else
                      _pc = 204
                    end
                  else
                    table.remove(_forStack)
                    if k then
                      _pc = 212
                    else
                      _pc = 114
                    end
                  end
                else
                  if ctx.cancelled2 then
                    _pc = 103
                  else
                    _pc = 169
                  end
                end
              end
            else
              if _pc <= 139 then
                if _pc <= 138 then
                  if _pc <= 132 then
                    if Atlas.Movement.MathHelper(v4, ctx.avoid) then
                      _pc = 91
                    else
                      _pc = 122
                    end
                  else
                    table.remove(_forStack)
                    if v30 and Atlas.Movement.MoveInField(nil, ctx, v30, 4, v2.bufftoken, i2, true) then
                      _pc = 217
                    else
                      _pc = 182
                    end
                  end
                else
                  if ctx.avoid then
                    _pc = 132
                  else
                    _pc = 147
                  end
                end
              else
                if _pc <= 143 then
                  if _pc <= 142 then
                    v5 = v5 + 1
                    k2 = k2 + v4
                    _pc = 9
                  else
                    if v2.Active then
                      _pc = 192
                    else
                      _pc = 223
                    end
                  end
                else
                  if k4 < v11 then
                    _pc = 139
                  else
                    _pc = 91
                  end
                end
              end
            end
          else
            if _pc <= 165 then
              if _pc <= 152 then
                if _pc <= 149 then
                  if _pc <= 147 then
                    v30 = v4
                    v11 = k4
                    i2 = k2
                    _pc = 91
                  else
                    if v2.Field ~= Atlas.State.CurrentField then
                      _pc = 223
                    else
                      _pc = 167
                    end
                  end
                else
                  k = k3.X - ctx.origin.X
                  k2 = k3.Z - ctx.origin.Z
                  if ctx.range * ctx.range < k * k + k2 * k2 then
                    _pc = 223
                  else
                    _pc = 165
                  end
                end
              else
                if _pc <= 163 then
                  if _pc <= 156 then
                    v2.Field = Atlas.Movement.RawHelper(k3)
                    if v2.Field then
                      _pc = 149
                    else
                      _pc = 163
                    end
                  else
                    v4[k3] = nil
                    _pc = 223
                  end
                else
                  v[k3] = true
                  _pc = 223
                end
              end
            else
              if _pc <= 171 then
                if _pc <= 169 then
                  if _pc <= 167 then
                    if ctx.range then
                      _pc = 152
                    else
                      _pc = 165
                    end
                  else
                    k4, v13, v14 = pairs(v)
                    v5 = 0
                    k2 = 0
                    table.insert(_forStack, _prepGenIter(k4, v13, v14))
                    _pc = 9
                  end
                else
                  k = v4.X - Atlas.Player.HRP.Position.X
                  v5 = v4.Z - Atlas.Player.HRP.Position.Z
                  k4 = k * k + v5 * v5
                  k = not v30
                  if v30 then
                    _pc = 145
                  else
                    _pc = 2
                  end
                end
              else
                if _pc <= 176 then
                  if pos.scorchingscore ~= 0 and pos.scorchingscore < v4 then
                    _pc = 98
                  else
                    _pc = 214
                  end
                else
                  if not ctx.avoid then
                    _pc = 111
                  else
                    _pc = 208
                  end
                end
              end
            end
          end
        else
          if _pc <= 208 then
            if _pc <= 197 then
              if _pc <= 189 then
                if _pc <= 187 then
                  if _pc <= 182 then
                    v = {}
                    v4 = Atlas.State.Trackers.flame
                    v5 = Atlas.State.CurrentFieldSize.X * 0.5
                    v16 = Atlas.State.CurrentFieldSize.Z * 0.5
                    do local _i, _s, _c = pairs(v4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 223
                  else
                    if ctx.cancelled2 then
                      _pc = 210
                    else
                      _pc = 84
                    end
                  end
                else
                  k = ctx.ignoreheight
                  if k or math.abs(v4.Y - Atlas.Player.HRP.Position.Y) < 6 then
                    _pc = 171
                  else
                    _pc = 91
                  end
                end
              else
                if _pc <= 195 then
                  if _pc <= 192 then
                    if v2.Field then
                      _pc = 149
                    else
                      _pc = 156
                    end
                  else
                    v5 = v4 == 10
                    if v5 then
                      _pc = 106
                    else
                      _pc = 73
                    end
                  end
                else
                  return true
                end
              end
            else
              if _pc <= 202 then
                if _pc <= 201 then
                  if _pc <= 198 then
                    if ctx.cancelled then
                      _pc = 83
                    else
                      _pc = 209
                    end
                  else
                    return true
                  end
                else
                  if ctx.cancelled then
                    _pc = 118
                  else
                    _pc = 187
                  end
                end
              else
                if _pc <= 206 then
                  if _pc <= 204 then
                    return
                  else
                    v4 = v5 == k3
                    if v4 then
                      _pc = 211
                    else
                      _pc = 208
                    end
                  end
                else
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i2 = _lf.cur
                    _pc = 90
                  else
                    _pc = 105
                  end
                end
              end
            end
          else
            if _pc <= 217 then
              if _pc <= 211 then
                if _pc <= 210 then
                  if _pc <= 209 then
                    if ctx.cancelled2 then
                      _pc = 201
                    else
                      _pc = 143
                    end
                  else
                    return true
                  end
                else
                  v4 = v5 > 0
                  _pc = 224
                end
              else
                if _pc <= 214 then
                  if _pc <= 212 then
                    return Atlas.Movement.MoveInField(true, ctx, k, 5)
                  else
                    k, v4 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
                    if pos.precise then
                      _pc = 195
                    else
                      _pc = 116
                    end
                  end
                else
                  return true
                end
              end
            else
              if _pc <= 223 then
                if _pc <= 220 then
                  if _pc <= 218 then
                    table.insert(_forStack, { kind = "num", cur = Atlas.State.CurrentFieldPos.Z - v16 - 3, lim = Atlas.State.CurrentFieldPos.Z + v16, step = 3 })
                    _pc = 208
                  else
                    v2 = Atlas.State.Trackers.field[Atlas.State.CurrentField]
                    k2, v, pos = pairs(v2.bufftoken)
                    v30 = nil
                    v11 = nil
                    i2 = nil
                    table.insert(_forStack, _prepGenIter(k2, v, pos))
                    _pc = 91
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    v2 = _gv1
                    _pc = 198
                  else
                    _pc = 3
                  end
                end
              else
                if _pc <= 224 then
                  if v4 then
                    _pc = 115
                  else
                    _pc = 208
                  end
                else
                  if v4 then
                    _pc = 180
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
  end
  Atlas.TaskManager:Add("xflame", v161, true, "xflame", { "loot" })

  -- === Task: xflamelineup ===
  v158 = function(ctx)
    local k, v, now, v5, v6, pos, v8, v11, v12, v38, v39, v40
    local v41
    if Atlas.State.Trackers.xflame and 18 <= Atlas.State.Trackers.xflame and (Atlas.State.Trackers.scorching and Atlas.State.Trackers.scorching >= Atlas.Config.autofarm.xflametokens or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")) then
      ctx.origin = Atlas.State.CurrentFieldPos
      if 22 <= Atlas.State.Trackers.xflame then
        v = 30
      else
        v = 40
      end
      ctx.range = v
      ctx.xflame = true
      if Atlas.TaskManager.tasks.precise then
        v5 = Atlas.State.Trackers.precise
        v39, v40, v41 = pairs(v5)
        now = v41
        v38 = nil
        v11 = nil
        v41 = nil
        for k, v in v39, v40, now do
          if ctx.cancelled then
            return true
          elseif ctx.cancelled2 then
            return true
          elseif v.Field == Atlas.State.CurrentField then
            pos = v.Position
            v6 = pos.X - ctx.origin.X
            v8 = pos.Z - ctx.origin.Z
            v12 = v6 * v6 + v8 * v8
            if not (v.End - os.clock() - 0.5 < v12 / (Atlas.Player.Humanoid.WalkSpeed * Atlas.Player.Humanoid.WalkSpeed)) then
              v6 = not v38
              if v38 then
                v6 = v12 < v11
              end
              if v6 and v12 < ctx.range * ctx.range then
                if ctx.avoid then
                  if not Atlas.Movement.MathHelper(pos, ctx.avoid) then
                    v38 = pos
                    v11 = v12
                    v41 = k
                  end
                else
                  v38 = pos
                  v11 = v12
                  v41 = k
                end
              end
            end
          end
        end
        if v38 then
          if Atlas.Movement.MoveInField(nil, ctx, v38, 6, v5, v41, nil, Atlas.State.Trackers.collected) then
            return true
          else
            now = os.clock()
            while not (ctx.cancelled or ctx.cancelled2 or not (v5[v41] and os.clock() - now < 4)) do
              Atlas.Services.RunService.Heartbeat:Wait()
            end
            return true
          end
        end
      end
    end
    return
  end
  Atlas.TaskManager:Add("xflamelineup", v158, true, "xflamelineup", { "avoid", "loot", "range", "origin" })

  -- === Task: preciseavoid ===
  v161 = function(ctx)
    local k, v2, v3, k2, v, v6, k3, v8, v9, v10, v11, v13
    local v14, v15, v16, v17, v19
    local _forStack_1 = {}
    local _pc_1 = 84
    while _pc_1 do
      if _pc_1 <= 229 then
        if _pc_1 <= 157 then
          if _pc_1 <= 111 then
            if _pc_1 <= 81 then
              if _pc_1 <= 67 then
                if _pc_1 <= 5 then
                  k, v2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
                  k2 = k
                  v = v2
                  v6 = v9.scorching
                  if v6 then
                    _pc_1 = 133
                  else
                    _pc_1 = 157
                  end
                else
                  v2 = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100 >= Atlas.Config.convert.precisestandat
                  if k then
                    _pc_1 = 5
                  else
                    _pc_1 = 412
                  end
                end
              else
                if _pc_1 <= 73 then
                  v2 = Atlas.Config.convert.precisestand
                  if v2 then
                    _pc_1 = 67
                  else
                    _pc_1 = 408
                  end
                else
                  k = v9.precisemark
                  _pc_1 = 73
                end
              end
            else
              if _pc_1 <= 100 then
                if _pc_1 <= 84 then
                  v9 = Atlas.Config.autofarm
                  k = v9.precise
                  if k then
                    _pc_1 = 73
                  else
                    _pc_1 = 81
                  end
                else
                  return
                end
              else
                if _pc_1 <= 110 then
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    _pc_1 = 111
                  else
                    _pc_1 = 119
                  end
                else
                  k3 = k3 + 1
                  _pc_1 = 110
                end
              end
            end
          else
            if _pc_1 <= 133 then
              if _pc_1 <= 119 then
                if _pc_1 <= 113 then
                  v6 = false
                  _pc_1 = 157
                else
                  table.remove(_forStack_1)
                  if k3 < 3 then
                    _pc_1 = 113
                  else
                    _pc_1 = 157
                  end
                end
              else
                if _pc_1 <= 123 then
                  k, v2, v3 = pairs(Atlas.State.Trackers.precisemark)
                  k3 = 0
                  table.insert(_forStack_1, _prepGenIter(k, v2, v3))
                  _pc_1 = 110
                else
                  v6 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
                  _pc_1 = 413
                end
              end
            else
              if _pc_1 <= 150 then
                if _pc_1 <= 149 then
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v = _gv1
                    _pc_1 = 160
                  else
                    _pc_1 = 344
                  end
                else
                  v2 = Atlas.State.Trackers.precise
                  k2, v, v6 = pairs(v2)
                  v15 = 0
                  v13 = nil
                  v16 = nil
                  v10 = nil
                  v11 = nil
                  table.insert(_forStack_1, _prepGenIter(k2, v, v6))
                  _pc_1 = 149
                end
              else
                v14 = not v6
                if v6 then
                  _pc_1 = 150
                else
                  _pc_1 = 342
                end
              end
            end
          end
        else
          if _pc_1 <= 181 then
            if _pc_1 <= 174 then
              if _pc_1 <= 165 then
                if _pc_1 <= 160 then
                  if ctx.cancelled then
                    _pc_1 = 330
                  else
                    _pc_1 = 181
                  end
                else
                  if v15 ~= 0 then
                    _pc_1 = 355
                  else
                    _pc_1 = 348
                  end
                end
              else
                if _pc_1 <= 171 then
                  return true
                else
                  k = k + 1
                  v3 = v2[k3]
                  if v3 and not v3.Mark and v3.Touched then
                    _pc_1 = 193
                  else
                    _pc_1 = 291
                  end
                end
              end
            else
              if _pc_1 <= 178 then
                if _pc_1 <= 176 then
                  if ctx.cancelled2 then
                    _pc_1 = 270
                  else
                    _pc_1 = 191
                  end
                else
                  v15 = v15 + 1
                  if v.Touched or v.Field ~= Atlas.State.CurrentField or Atlas.State.Trackers.collected[k2] then
                    _pc_1 = 149
                  else
                    _pc_1 = 277
                  end
                end
              else
                if ctx.cancelled2 then
                  _pc_1 = 171
                else
                  _pc_1 = 178
                end
              end
            end
          else
            if _pc_1 <= 203 then
              if _pc_1 <= 191 then
                if _pc_1 <= 183 then
                  v19 = Atlas.State.Trackers.precisegroup[k2]
                  k3, v8, v9 = pairs(Atlas.State.Trackers.precisegroup)
                  k = 0
                  v17 = nil
                  table.insert(_forStack_1, _prepGenIter(k3, v8, v9))
                  _pc_1 = 291
                else
                  if v19 ~= v8 then
                    _pc_1 = 291
                  else
                    _pc_1 = 174
                  end
                end
              else
                if _pc_1 <= 193 then
                  v17 = "Collect"
                  _pc_1 = 291
                else
                  k = v8.X - ctx.origin.X
                  k3 = v8.Z - ctx.origin.Z
                  if ctx.range * ctx.range < k * k + k3 * k3 then
                    _pc_1 = 149
                  else
                    _pc_1 = 226
                  end
                end
              end
            else
              if _pc_1 <= 226 then
                if _pc_1 <= 211 then
                  if ctx.xflame and ctx.range then
                    _pc_1 = 203
                  else
                    _pc_1 = 226
                  end
                else
                  if ctx.avoid then
                    _pc_1 = 229
                  else
                    _pc_1 = 241
                  end
                end
              else
                if Atlas.Movement.MathHelper(v8, ctx.avoid) then
                  _pc_1 = 149
                else
                  _pc_1 = 236
                end
              end
            end
          end
        end
      else
        if _pc_1 <= 320 then
          if _pc_1 <= 277 then
            if _pc_1 <= 270 then
              if _pc_1 <= 241 then
                if _pc_1 <= 236 then
                  v13 = v8
                  v16 = v3
                  v10 = v17
                  v11 = k2
                  _pc_1 = 149
                else
                  v13 = v8
                  v16 = v3
                  v10 = v17
                  v11 = k2
                  _pc_1 = 149
                end
              else
                if _pc_1 <= 250 then
                  if v13 and v16 <= v3 then
                    _pc_1 = 149
                  else
                    _pc_1 = 211
                  end
                else
                  return true
                end
              end
            else
              if _pc_1 <= 275 then
                if _pc_1 <= 274 then
                  if v17 then
                    _pc_1 = 306
                  else
                    _pc_1 = 149
                  end
                else
                  if ctx.cancelled then
                    _pc_1 = 302
                  else
                    _pc_1 = 176
                  end
                end
              else
                v17 = "Collect"
                if v14 then
                  _pc_1 = 183
                else
                  _pc_1 = 274
                end
              end
            end
          else
            if _pc_1 <= 302 then
              if _pc_1 <= 291 then
                if _pc_1 <= 289 then
                  v17 = "Purple"
                  if v17 then
                    _pc_1 = 306
                  else
                    _pc_1 = 149
                  end
                else
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    v8 = _gv1
                    _pc_1 = 275
                  else
                    _pc_1 = 318
                  end
                end
              else
                if _pc_1 <= 292 then
                  k = k == 3
                  if k and v.Mark then
                    _pc_1 = 289
                  else
                    _pc_1 = 328
                  end
                else
                  return true
                end
              end
            else
              if _pc_1 <= 318 then
                if _pc_1 <= 306 then
                  v8 = v.Position
                  k = v8.X - Atlas.Player.HRP.Position.X
                  v3 = v8.Z - Atlas.Player.HRP.Position.Z
                  v3 = k * k + v3 * v3
                  if v.End - os.clock() - 0.5 < v3 / (Atlas.Player.Humanoid.WalkSpeed * Atlas.Player.Humanoid.WalkSpeed) then
                    _pc_1 = 149
                  else
                    _pc_1 = 250
                  end
                else
                  table.remove(_forStack_1)
                  if v17 then
                    _pc_1 = 306
                  else
                    _pc_1 = 292
                  end
                end
              else
                ctx.avoid[v.Position] = 8
                if v17 then
                  _pc_1 = 306
                else
                  _pc_1 = 149
                end
              end
            end
          end
        else
          if _pc_1 <= 346 then
            if _pc_1 <= 336 then
              if _pc_1 <= 328 then
                if _pc_1 <= 324 then
                  v3 = {}
                  ctx.avoid = v3
                  _pc_1 = 320
                else
                  if ctx.avoid then
                    _pc_1 = 320
                  else
                    _pc_1 = 324
                  end
                end
              else
                if _pc_1 <= 330 then
                  return true
                else
                  ctx.precise = { v10, v11, v13 }
                  return
                end
              end
            else
              if _pc_1 <= 344 then
                if _pc_1 <= 342 then
                  v14 = v9.precisemark
                  if v14 then
                    _pc_1 = 346
                  else
                    _pc_1 = 150
                  end
                else
                  table.remove(_forStack_1)
                  if v13 then
                    _pc_1 = 336
                  else
                    _pc_1 = 165
                  end
                end
              else
                v14 = v == 10
                _pc_1 = 414
              end
            end
          else
            if _pc_1 <= 408 then
              if _pc_1 <= 355 then
                if _pc_1 <= 348 then
                  Atlas.TaskManager.tasks.precise = nil
                  _pc_1 = 355
                else
                  return
                end
              else
                if _pc_1 <= 383 then
                  v14 = os.time() - k2 < 30
                  _pc_1 = 150
                else
                  if k then
                    _pc_1 = 5
                  else
                    _pc_1 = 412
                  end
                end
              end
            else
              if _pc_1 <= 413 then
                if _pc_1 <= 412 then
                  if v2 then
                    _pc_1 = 5
                  else
                    _pc_1 = 100
                  end
                else
                  if v6 then
                    _pc_1 = 123
                  else
                    _pc_1 = 157
                  end
                end
              else
                if v14 then
                  _pc_1 = 383
                else
                  _pc_1 = 150
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("preciseavoid", v161, true, "precise", { "loot" })

  -- === Task: precisemaintain ===
  v161 = function(p1)
    local k, v, v5
    local _forStack = {}
    local _pc = 14
    while _pc do
      if _pc <= 33 then
        if _pc <= 19 then
          if _pc <= 14 then
            if _pc <= 1 then
              k, v = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
              if v and not (v < 10) and not (40 < os.time() - k) then
                _pc = 64
              else
                _pc = 26
              end
            else
              if p1.precise then
                _pc = 1
              else
                _pc = 64
              end
            end
          else
            Atlas.TaskManager.task2 = v5
            return v5.fn(p1)
          end
        else
          if _pc <= 26 then
            do local _i, _s, _c = ipairs(Atlas.TaskManager.fallback); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
            _pc = 50
          else
            if v.name ~= "precise" then
              _pc = 50
            else
              _pc = 53
            end
          end
        end
      else
        if _pc <= 51 then
          if _pc <= 50 then
            v5 = nil
            _pc = 51
          else
            local _lf = _forStack[#_forStack]
            local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
            if _gv0 ~= nil then
              _lf.ctrl = _gv0
              k = _gv0
              v = _gv1
              _pc = 33
            else
              _pc = 19
            end
          end
        else
          if _pc <= 53 then
            v5 = v
            _pc = 19
          else
            return
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("precisemaintain", v161, true, "precise", { "loot" })

  -- === Task: showers ===
  v160 = function(ctx, p2)
    local k, v, v8, k2, v2, now, v13, pos, v15, v16, v17, v18
    local v24
    local _forStack_1 = {}
    local _pc_1 = 731
    while _pc_1 do
      if _pc_1 <= 327 then
        if _pc_1 <= 132 then
          if _pc_1 <= 81 then
            if _pc_1 <= 63 then
              if _pc_1 <= 31 then
                if _pc_1 <= 27 then
                  if _pc_1 <= 16 then
                    if v.Field then
                      _pc_1 = 259
                    else
                      _pc_1 = 266
                    end
                  else
                    v13[k] = nil
                    _pc_1 = 265
                  end
                else
                  Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
                  if Atlas.Config.detected.fastshower then
                    _pc_1 = 327
                  else
                    _pc_1 = 556
                  end
                end
              else
                if _pc_1 <= 48 then
                  return true
                else
                  k, v, v8 = pairs(v13)
                  v24 = nil
                  v15 = nil
                  table.insert(_forStack_1, _prepGenIter(k, v, v8))
                  _pc_1 = 265
                end
              end
            else
              if _pc_1 <= 78 then
                if _pc_1 <= 73 then
                  if _pc_1 <= 71 then
                    if v2.Field then
                      _pc_1 = 73
                    else
                      _pc_1 = 218
                    end
                  else
                    if v2.Field ~= Atlas.State.CurrentField then
                      _pc_1 = 223
                    else
                      _pc_1 = 84
                    end
                  end
                else
                  table.remove(_forStack_1)
                  if v24 then
                    _pc_1 = 31
                  else
                    _pc_1 = 625
                  end
                end
              else
                if _pc_1 <= 80 then
                  return true
                else
                  return true
                end
              end
            end
          else
            if _pc_1 <= 110 then
              if _pc_1 <= 96 then
                if _pc_1 <= 84 then
                  if _pc_1 <= 82 then
                    if ctx.cancelled then
                      _pc_1 = 80
                    else
                      _pc_1 = 237
                    end
                  else
                    k = k2.X - Atlas.Player.HRP.Position.X
                    v = k2.Z - Atlas.Player.HRP.Position.Z
                    k = k * k + v * v
                    v = v2.Start
                    v8 = Atlas.Config.vars.wsenabled
                    if v8 then
                      _pc_1 = 96
                    else
                      _pc_1 = 120
                    end
                  end
                else
                  v8 = Atlas.Config.vars.smartws
                  _pc_1 = 732
                end
              else
                if _pc_1 <= 101 then
                  k = k / (v8 * v8)
                  v8 = os.clock() + k
                  if p2 and 1 < v2.End - v8 then
                    _pc_1 = 223
                  else
                    _pc_1 = 163
                  end
                else
                  v8 = Atlas.Config.vars.smartshower
                  _pc_1 = 734
                end
              end
            else
              if _pc_1 <= 120 then
                if _pc_1 <= 117 then
                  v8 = Atlas.Config.vars.walkspeed2
                  _pc_1 = 733
                else
                  v8 = Atlas.Player.Humanoid.WalkSpeed
                  _pc_1 = 101
                end
              else
                if _pc_1 <= 127 then
                  if Atlas.Movement.MathHelper(k2, ctx.avoid) then
                    _pc_1 = 223
                  else
                    _pc_1 = 132
                  end
                else
                  v24 = k2
                  v15 = v16
                  _pc_1 = 223
                end
              end
            end
          end
        else
          if _pc_1 <= 237 then
            if _pc_1 <= 191 then
              if _pc_1 <= 163 then
                if _pc_1 <= 142 then
                  if _pc_1 <= 138 then
                    v24 = k2
                    v15 = v16
                    _pc_1 = 223
                  else
                    if ctx.xflame and ctx.range then
                      _pc_1 = 191
                    else
                      _pc_1 = 189
                    end
                  end
                else
                  if v8 < v + 1.75 then
                    _pc_1 = 200
                  else
                    _pc_1 = 223
                  end
                end
              else
                if _pc_1 <= 189 then
                  if ctx.avoid then
                    _pc_1 = 127
                  else
                    _pc_1 = 138
                  end
                else
                  k = k2.X - ctx.origin.X
                  v = k2.Z - ctx.origin.Z
                  if ctx.range * ctx.range < k * k + v * v then
                    _pc_1 = 223
                  else
                    _pc_1 = 189
                  end
                end
              end
            else
              if _pc_1 <= 223 then
                if _pc_1 <= 218 then
                  if _pc_1 <= 200 then
                    v16 = v + k + (v + 1.75 - v8)
                    if v24 and v15 <= v16 then
                      _pc_1 = 223
                    else
                      _pc_1 = 142
                    end
                  else
                    v2.Field = Atlas.Movement.RawHelper(k2)
                    if v2.Field then
                      _pc_1 = 73
                    else
                      _pc_1 = 226
                    end
                  end
                else
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v2 = _gv1
                    _pc_1 = 82
                  else
                    _pc_1 = 78
                  end
                end
              else
                if _pc_1 <= 226 then
                  v13[k2] = nil
                  _pc_1 = 223
                else
                  if ctx.cancelled2 then
                    _pc_1 = 81
                  else
                    _pc_1 = 71
                  end
                end
              end
            end
          else
            if _pc_1 <= 266 then
              if _pc_1 <= 263 then
                if _pc_1 <= 259 then
                  if _pc_1 <= 240 then
                    k, v, v8 = pairs(v13)
                    v24 = nil
                    v15 = nil
                    table.insert(_forStack_1, _prepGenIter(k, v, v8))
                    _pc_1 = 223
                  else
                    if v.Field ~= Atlas.State.CurrentField then
                      _pc_1 = 265
                    else
                      _pc_1 = 263
                    end
                  end
                else
                  if 1 < v.End - os.clock() then
                    _pc_1 = 265
                  else
                    _pc_1 = 628
                  end
                end
              else
                if _pc_1 <= 265 then
                  local _lf = _forStack_1[#_forStack_1]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc_1 = 714
                  else
                    _pc_1 = 281
                  end
                else
                  v.Field = Atlas.Movement.RawHelper(k)
                  if v.Field then
                    _pc_1 = 259
                  else
                    _pc_1 = 27
                  end
                end
              end
            else
              if _pc_1 <= 285 then
                if _pc_1 <= 281 then
                  table.remove(_forStack_1)
                  if v24 then
                    _pc_1 = 31
                  else
                    _pc_1 = 625
                  end
                else
                  Atlas.Services.RunService.Heartbeat:Wait()
                  _pc_1 = 296
                end
              else
                if _pc_1 <= 296 then
                  if ctx.cancelled or (ctx.cancelled2 or not v13[v24]) then
                    _pc_1 = 624
                  else
                    _pc_1 = 285
                  end
                else
                  k = v24.X - Atlas.Player.HRP.Position.X
                  v = v24.Z - Atlas.Player.HRP.Position.Z
                  v8 = k * k + v * v
                  if 25 < v8 then
                    _pc_1 = 416
                  else
                    _pc_1 = 392
                  end
                end
              end
            end
          end
        end
      else
        if _pc_1 <= 556 then
          if _pc_1 <= 447 then
            if _pc_1 <= 421 then
              if _pc_1 <= 416 then
                if _pc_1 <= 407 then
                  if _pc_1 <= 392 then
                    if p2 then
                      _pc_1 = 604
                    else
                      _pc_1 = 296
                    end
                  else
                    return true
                  end
                else
                  v = Atlas.Services.TweenService
                  k = v.Create
                  v16 = Atlas.Player.HRP
                  v17 = TweenInfo.new(math.sqrt(v8) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                  v18 = { CFrame = CFrame.new(v24) }
                  pos = k(v, v16, v17, v18)
                  pos:Play()
                  pos.Completed:Wait()
                  _pc_1 = 392
                end
              else
                if _pc_1 <= 418 then
                  if v13[v24] then
                    _pc_1 = 519
                  else
                    _pc_1 = 426
                  end
                else
                  if ctx.cancelled2 then
                    _pc_1 = 423
                  else
                    _pc_1 = 418
                  end
                end
              end
            else
              if _pc_1 <= 427 then
                if _pc_1 <= 426 then
                  if _pc_1 <= 423 then
                    return true
                  else
                    return true
                  end
                else
                  if Atlas.Config.vars.wsenabled then
                    _pc_1 = 441
                  else
                    _pc_1 = 512
                  end
                end
              else
                if _pc_1 <= 441 then
                  if Atlas.Config.vars.smartws and Atlas.Config.vars.smartshower and Atlas.Player.Humanoid.WalkSpeed < Atlas.Config.vars.walkspeed2 then
                    _pc_1 = 484
                  else
                    _pc_1 = 449
                  end
                else
                  if ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                    _pc_1 = 465
                  else
                    _pc_1 = 467
                  end
                end
              end
            end
          else
            if _pc_1 <= 484 then
              if _pc_1 <= 465 then
                if _pc_1 <= 457 then
                  if _pc_1 <= 449 then
                    _pc_1 = 512
                  else
                    return true
                  end
                else
                  v15 = v15 + k
                  if 0.1 < v15 then
                    _pc_1 = 457
                  else
                    _pc_1 = 576
                  end
                end
              else
                if _pc_1 <= 467 then
                  pos = Atlas.Player.HRP.Position
                  v15 = 0
                  _pc_1 = 576
                else
                  Atlas.Player.Humanoid.WalkSpeed = Atlas.Config.vars.walkspeed2
                  _pc_1 = 449
                end
              end
            else
              if _pc_1 <= 519 then
                if _pc_1 <= 512 then
                  Atlas.Player.Humanoid:Move(Vector3.new(v, 0, k2).Unit, false)
                  k = Atlas.Services.RunService.PreRender:Wait()
                  if 0.2 < os.clock() - now then
                    _pc_1 = 447
                  else
                    _pc_1 = 578
                  end
                else
                  v = v24.X - Atlas.Player.HRP.Position.X
                  k2 = v24.Z - Atlas.Player.HRP.Position.Z
                  if v * v + k2 * k2 < 25 then
                    _pc_1 = 527
                  else
                    _pc_1 = 427
                  end
                end
              else
                if _pc_1 <= 527 then
                  if p2 then
                    _pc_1 = 604
                  else
                    _pc_1 = 296
                  end
                else
                  now = os.clock()
                  pos = Atlas.Player.HRP.Position
                  v15 = 0
                  _pc_1 = 576
                end
              end
            end
          end
        else
          if _pc_1 <= 652 then
            if _pc_1 <= 624 then
              if _pc_1 <= 604 then
                if _pc_1 <= 578 then
                  if _pc_1 <= 576 then
                    if ctx.cancelled then
                      _pc_1 = 407
                    else
                      _pc_1 = 421
                    end
                  else
                    pos = Atlas.Player.HRP.Position
                    v15 = 0
                    _pc_1 = 576
                  end
                else
                  if ctx.cancelled or ctx.cancelled2 or not v13[v24] then
                    _pc_1 = 624
                  else
                    _pc_1 = 616
                  end
                end
              else
                if _pc_1 <= 616 then
                  Atlas.Player.Humanoid:Move(Vector3.new(0, 0, 0), false)
                  Atlas.Services.RunService.PreRender:Wait()
                  _pc_1 = 604
                else
                  return true
                end
              end
            else
              if _pc_1 <= 628 then
                if _pc_1 <= 625 then
                  return
                else
                  if v24 and v15 <= v.Start then
                    _pc_1 = 265
                  else
                    _pc_1 = 696
                  end
                end
              else
                if _pc_1 <= 637 then
                  if ctx.cancelled2 then
                    _pc_1 = 48
                  else
                    _pc_1 = 16
                  end
                else
                  v15 = v.Start
                  v24 = k
                  _pc_1 = 265
                end
              end
            end
          else
            if _pc_1 <= 716 then
              if _pc_1 <= 698 then
                if _pc_1 <= 696 then
                  if _pc_1 <= 683 then
                    k2 = k.X - ctx.origin.X
                    v2 = k.Z - ctx.origin.Z
                    if ctx.range * ctx.range < k2 * k2 + v2 * v2 then
                      _pc_1 = 265
                    else
                      _pc_1 = 698
                    end
                  else
                    if ctx.xflame and ctx.range then
                      _pc_1 = 683
                    else
                      _pc_1 = 698
                    end
                  end
                else
                  if ctx.avoid and Atlas.Movement.MathHelper(k, ctx.avoid) then
                    _pc_1 = 265
                  else
                    _pc_1 = 652
                  end
                end
              else
                if _pc_1 <= 714 then
                  if ctx.cancelled then
                    _pc_1 = 716
                  else
                    _pc_1 = 637
                  end
                else
                  return true
                end
              end
            else
              if _pc_1 <= 732 then
                if _pc_1 <= 731 then
                  v13 = Atlas.State.Trackers.shower
                  if Atlas.Config.detected.fastshower then
                    _pc_1 = 63
                  else
                    _pc_1 = 240
                  end
                else
                  if v8 then
                    _pc_1 = 110
                  else
                    _pc_1 = 120
                  end
                end
              else
                if _pc_1 <= 733 then
                  if v8 then
                    _pc_1 = 101
                  else
                    _pc_1 = 120
                  end
                else
                  if v8 then
                    _pc_1 = 117
                  else
                    _pc_1 = 120
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("showers", v160, true, "showers", { "loot", "nowait" })

  -- === Task: precise ===
  v161 = function(ctx)
    local i, item, now, k, v, v6, v7, v8, v9, v10, pos, v12
    local v13, v14, v15, now2
    i = ctx.precise
    if i then
      v15 = Atlas.Config.convert.precisestand
      if v15 then
        v15 = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100 >= Atlas.Config.convert.precisestandat
      end
      v14 = i[2]
      pos = i[3]
      v13 = Atlas.State.Trackers.precise
      if i[1] ~= "Purple" then
        do
          local _subInit = if v15 then 467 else 26
          local _forStack = {}
          local _pc = _subInit
          while _pc and _pc ~= 229 do
            if _pc <= 318 then
              if _pc <= 281 then
                if _pc <= 247 then
                  if _pc <= 195 then
                    if _pc <= 33 then
                      if _pc <= 26 then
                        if Atlas.Movement.MoveInField(true, ctx, pos, 6, v13, v14, nil, Atlas.State.Trackers.collected) then
                          _pc = 195
                        else
                          _pc = 199
                        end
                      else
                        if os.clock() - now2 < 4 and Atlas.Services.RunService.Heartbeat:Wait() then
                          _pc = 426
                        else
                          _pc = 229
                        end
                      end
                    else
                      return true
                    end
                  else
                    if _pc <= 199 then
                      return
                    else
                      v15 = v.Field == Atlas.State.CurrentField
                      if v15 then
                        _pc = 292
                      else
                        _pc = 320
                      end
                    end
                  end
                else
                  if _pc <= 262 then
                    if _pc <= 256 then
                      if _pc <= 254 then
                        return true
                      else
                        if ctx.cancelled2 then
                          _pc = 254
                        else
                          _pc = 288
                        end
                      end
                    else
                      Atlas.Services.RunService.Heartbeat:Wait()
                      _pc = 281
                    end
                  else
                    if _pc <= 278 then
                      return true
                    else
                      if ctx.cancelled or (ctx.cancelled2 or not (v13[v14] and os.clock() - now < 4)) then
                        _pc = 278
                      else
                        _pc = 262
                      end
                    end
                  end
                end
              else
                if _pc <= 303 then
                  if _pc <= 288 then
                    if _pc <= 286 then
                      if _pc <= 285 then
                        return true
                      else
                        if ctx.cancelled2 then
                          _pc = 285
                        else
                          _pc = 328
                        end
                      end
                    else
                      v8 = v8 + 1
                      i = v.Touched
                      v15 = not i
                      if i then
                        _pc = 400
                      else
                        _pc = 247
                      end
                    end
                  else
                    if _pc <= 292 then
                      v15 = not Atlas.State.Trackers.collected[k]
                      if v15 then
                        _pc = 387
                      else
                        _pc = 320
                      end
                    else
                      return true
                    end
                  end
                else
                  if _pc <= 311 then
                    if _pc <= 309 then
                      v9 = v9 + 1
                      if pos then
                        _pc = 318
                      else
                        _pc = 311
                      end
                    else
                      pos = v.Position
                      v10 = i
                      v12 = k
                      _pc = 320
                    end
                  else
                    if _pc <= 315 then
                      pos = v.Position
                      v10 = i
                      v12 = k
                      _pc = 320
                    else
                      if i < v10 then
                        _pc = 315
                      else
                        _pc = 320
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 366 then
                if _pc <= 335 then
                  if _pc <= 325 then
                    if _pc <= 323 then
                      if _pc <= 320 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k = _gv0
                          v = _gv1
                          _pc = 336
                        else
                          _pc = 325
                        end
                      else
                        v14 = v12
                        if pos then
                          _pc = 33
                        else
                          _pc = 229
                        end
                      end
                    else
                      table.remove(_forStack)
                      i = v8 > 2
                      if i and v9 == 0 then
                        _pc = 391
                      else
                        _pc = 323
                      end
                    end
                  else
                    if _pc <= 328 then
                      k, v, v6 = pairs(v13)
                      v8 = 0
                      v9 = 0
                      pos = nil
                      v10 = nil
                      v12 = nil
                      table.insert(_forStack, _prepGenIter(k, v, v6))
                      _pc = 320
                    else
                      return true
                    end
                  end
                else
                  if _pc <= 346 then
                    if _pc <= 341 then
                      if _pc <= 336 then
                        if ctx.cancelled then
                          _pc = 390
                        else
                          _pc = 256
                        end
                      else
                        if v15 then
                          _pc = 380
                        else
                          _pc = 320
                        end
                      end
                    else
                      if not Atlas.Movement.MathHelper(v.Position, ctx.avoid) then
                        _pc = 380
                      else
                        _pc = 320
                      end
                    end
                  else
                    if _pc <= 364 then
                      if ctx.cancelled then
                        _pc = 335
                      else
                        _pc = 286
                      end
                    else
                      if Atlas.Movement.MoveInField(nil, ctx, pos, 6, v13, v14, nil, Atlas.State.Trackers.collected) then
                        _pc = 364
                      else
                        _pc = 328
                      end
                    end
                  end
                end
              else
                if _pc <= 400 then
                  if _pc <= 390 then
                    if _pc <= 387 then
                      if _pc <= 380 then
                        i = v.Position.X - Atlas.Player.HRP.Position.X
                        item = v.Position.Z - Atlas.Player.HRP.Position.Z
                        i = i * i + item * item
                        if v.End - os.clock() - 0.5 < i / (Atlas.Player.Humanoid.WalkSpeed * Atlas.Player.Humanoid.WalkSpeed) then
                          _pc = 320
                        else
                          _pc = 309
                        end
                      else
                        i = ctx.avoid
                        v15 = not i
                        if i then
                          _pc = 346
                        else
                          _pc = 341
                        end
                      end
                    else
                      return true
                    end
                  else
                    if _pc <= 391 then
                      now = os.clock()
                      Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
                      _pc = 281
                    else
                      if v15 then
                        _pc = 292
                      else
                        _pc = 320
                      end
                    end
                  end
                else
                  if _pc <= 426 then
                    if _pc <= 408 then
                      if ctx.cancelled2 then
                        _pc = 303
                      else
                        _pc = 366
                      end
                    else
                      if ctx.cancelled then
                        _pc = 441
                      else
                        _pc = 408
                      end
                    end
                  else
                    if _pc <= 441 then
                      return true
                    else
                      now2 = os.clock()
                      if pos then
                        _pc = 33
                      else
                        _pc = 229
                      end
                    end
                  end
                end
              end
            end
          end
        end
      else
        i, item = Atlas.Movement.PathGrid(ctx.avoid)
        now = _R[114](ctx, Atlas.Player.HRP.Position, pos, nil, i, item)
        v7 = ctx.cancelled
        if v7 or ctx.cancelled2 then
          return true
        elseif now then
          for i, item in ipairs(now) do
            if Atlas.Movement.MoveInField(nil, ctx, item.Position, 4, v13, v14) then
              return true
            end
          end
          i = Atlas.Config.convert.precisestand
          if i then
            i = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100 >= Atlas.Config.convert.precisestandat
          end
          Atlas.State.Trackers.collected[v14] = true
          if i then
            now = os.clock()
            Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
            while not (ctx.cancelled or (ctx.cancelled2 or not v13[v14] or not (os.clock() - now < 4))) do
              Atlas.Services.RunService.Heartbeat:Wait()
            end
          else
            v = Atlas.Config.autofarm.precisemarkstand
            if v then
              v = not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
              if v then
                now = os.clock()
                Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
                while not (ctx.cancelled or (ctx.cancelled2 or not v13[v14] or not (os.clock() - now < 4))) do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
              end
            end
          end
          return true
        else
          Atlas.UI.Console.warn("No path to precise found")
          Atlas.State.Trackers.collected[v14] = true
          return true
        end
      end
    end
    return
  end
  Atlas.TaskManager:Add("precise", v161, true, "precise", { "loot" })
  _R[6] = { inspire = "Inspire", focus = "Focus", red = "Red Boost", blue = "Blue Boost" }

  -- === Task: dupedsmiley ===
  v161 = (function(_c1_1)
    return function(ctx)
      local k, v, v4, pos, k2, v2, v8, v10, v11, now, pos2, v15
      local k3, v31, v32, k4, k5, k6, v41, v42, k7, k8, v3, v48
      local _forStack_1 = {}
      local _pc_1 = 589
      while _pc_1 do
        if _pc_1 <= 331 then
          if _pc_1 <= 186 then
            if _pc_1 <= 84 then
              if _pc_1 <= 40 then
                if _pc_1 <= 32 then
                  if _pc_1 <= 29 then
                    if _pc_1 <= 23 then
                      k = pos.X - Atlas.Player.HRP.Position.X
                      v4 = pos.Z - Atlas.Player.HRP.Position.Z
                      now = k * k + v4 * v4
                      if v10 then
                        _pc_1 = 217
                      else
                        _pc_1 = 244
                      end
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k8 = _gv0
                        v3 = _gv1
                        _pc_1 = 548
                      else
                        _pc_1 = 516
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc_1 <= 37 then
                    if _pc_1 <= 33 then
                      v10 = v3
                      v2 = now
                      v11 = k8
                      _pc_1 = 29
                    else
                      _pc_1 = 230
                    end
                  else
                    if Atlas.Config.autoquest.enabled then
                      _pc_1 = 267
                    else
                      _pc_1 = 233
                    end
                  end
                end
              else
                if _pc_1 <= 69 then
                  if _pc_1 <= 64 then
                    if _pc_1 <= 54 then
                      k = pos.X - ctx.origin.X
                      v4 = pos.Z - ctx.origin.Z
                      if ctx.range * ctx.range < k * k + v4 * v4 then
                        _pc_1 = 215
                      else
                        _pc_1 = 37
                      end
                    else
                      if Atlas.Config.autofarm.smileyboosts then
                        _pc_1 = 299
                      else
                        _pc_1 = 275
                      end
                    end
                  else
                    v8 = true
                    if v3.Field ~= Atlas.State.CurrentField then
                      _pc_1 = 29
                    else
                      _pc_1 = 23
                    end
                  end
                else
                  if _pc_1 <= 80 then
                    if _pc_1 <= 77 then
                      return true
                    else
                      if ctx.cancelled2 then
                        _pc_1 = 195
                      else
                        _pc_1 = 84
                      end
                    end
                  else
                    if v[v11] then
                      _pc_1 = 186
                    else
                      _pc_1 = 88
                    end
                  end
                end
              end
            else
              if _pc_1 <= 117 then
                if _pc_1 <= 106 then
                  if _pc_1 <= 104 then
                    if _pc_1 <= 88 then
                      return true
                    else
                      return true
                    end
                  else
                    pos2 = Atlas.Player.HRP.Position
                    v15 = 0
                    _pc_1 = 157
                  end
                else
                  if _pc_1 <= 114 then
                    if _pc_1 <= 110 then
                      pos2 = Atlas.Player.HRP.Position
                      v15 = 0
                      _pc_1 = 157
                    else
                      v15 = v15 + k
                      if 0.1 < v15 then
                        _pc_1 = 104
                      else
                        _pc_1 = 157
                      end
                    end
                  else
                    if ctx.cancelled or ctx.cancelled2 or not v10.ChargeStart or not (os.clock() - v10.ChargeStart < 1) then
                      _pc_1 = 148
                    else
                      _pc_1 = 174
                    end
                  end
                end
              else
                if _pc_1 <= 148 then
                  if _pc_1 <= 137 then
                    if _pc_1 <= 130 then
                      if ((Atlas.Player.HRP.Position - pos2)).magnitude < 0.1 then
                        _pc_1 = 114
                      else
                        _pc_1 = 110
                      end
                    else
                      Atlas.Player.Humanoid:Move(Vector3.new(pos, 0, v2).Unit, false)
                      k = Atlas.Services.RunService.PreRender:Wait()
                      if 0.2 < os.clock() - now then
                        _pc_1 = 130
                      else
                        _pc_1 = 106
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc_1 <= 174 then
                    if _pc_1 <= 157 then
                      _pc_1 = 196
                    else
                      Atlas.Services.RunService.Heartbeat:Wait()
                      _pc_1 = 117
                    end
                  else
                    pos = v10.Position.X - Atlas.Player.HRP.Position.X
                    v2 = v10.Position.Z - Atlas.Player.HRP.Position.Z
                    k = pos * pos + v2 * v2
                    if v10.ChargeStart or k < 16 then
                      _pc_1 = 117
                    else
                      _pc_1 = 137
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 244 then
              if _pc_1 <= 221 then
                if _pc_1 <= 198 then
                  if _pc_1 <= 196 then
                    if _pc_1 <= 195 then
                      return true
                    else
                      if ctx.cancelled then
                        _pc_1 = 198
                      else
                        _pc_1 = 80
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc_1 <= 217 then
                    if _pc_1 <= 215 then
                      v8 = true
                      _pc_1 = 29
                    else
                      v8 = true
                      if v2 <= now then
                        _pc_1 = 29
                      else
                        _pc_1 = 244
                      end
                    end
                  else
                    return
                  end
                end
              else
                if _pc_1 <= 233 then
                  if _pc_1 <= 230 then
                    if _pc_1 <= 224 then
                      v[k8] = nil
                      v8 = true
                      _pc_1 = 29
                    else
                      v8 = true
                      if ctx.avoid then
                        _pc_1 = 550
                      else
                        _pc_1 = 33
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_1 <= 242 then
                    if _pc_1 <= 234 then
                      now = os.clock()
                      pos2 = Atlas.Player.HRP.Position
                      v15 = 0
                      _pc_1 = 196
                    else
                      if ctx.cancelled2 then
                        _pc_1 = 32
                      else
                        _pc_1 = 282
                      end
                    end
                  else
                    if ctx.xflame and ctx.range then
                      _pc_1 = 54
                    else
                      _pc_1 = 230
                    end
                  end
                end
              end
            else
              if _pc_1 <= 282 then
                if _pc_1 <= 267 then
                  if _pc_1 <= 260 then
                    if _pc_1 <= 249 then
                      _pc_1 = 64
                    else
                      return
                    end
                  else
                    if Atlas.State.Quests.tasks.dupedtokens then
                      _pc_1 = 249
                    else
                      _pc_1 = 260
                    end
                  end
                else
                  if _pc_1 <= 281 then
                    if _pc_1 <= 275 then
                      _pc_1 = 507
                    else
                      if v8 then
                        _pc_1 = 221
                      else
                        _pc_1 = 541
                      end
                    end
                  else
                    pos = v3.Position
                    if v3.Field then
                      _pc_1 = 69
                    else
                      _pc_1 = 571
                    end
                  end
                end
              else
                if _pc_1 <= 315 then
                  if _pc_1 <= 314 then
                    if _pc_1 <= 299 then
                      if Atlas.Config.autofarm.smileyboosts2 then
                        _pc_1 = 373
                      else
                        _pc_1 = 317
                      end
                    else
                      if k ~= "morph" then
                        _pc_1 = 378
                      else
                        _pc_1 = 315
                      end
                    end
                  else
                    do local _i, _s, _c = ipairs(Atlas.State.WorldObjects.morphs); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                    _pc_1 = 331
                  end
                else
                  if _pc_1 <= 327 then
                    if _pc_1 <= 317 then
                      _pc_1 = 507
                    else
                      if v[1] then
                        _pc_1 = 314
                      else
                        _pc_1 = 360
                      end
                    end
                  else
                    pos2 = nil
                    _pc_1 = 333
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 428 then
            if _pc_1 <= 383 then
              if _pc_1 <= 355 then
                if _pc_1 <= 340 then
                  if _pc_1 <= 334 then
                    if _pc_1 <= 333 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v2 = _gv1
                        _pc_1 = 334
                      else
                        _pc_1 = 343
                      end
                    else
                      if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, v2) then
                        _pc_1 = 340
                      else
                        _pc_1 = 331
                      end
                    end
                  else
                    pos2 = true
                    _pc_1 = 343
                  end
                else
                  if _pc_1 <= 346 then
                    if _pc_1 <= 343 then
                      table.remove(_forStack_1)
                      if pos2 then
                        _pc_1 = 360
                      else
                        _pc_1 = 346
                      end
                    else
                      return
                    end
                  else
                    table.remove(_forStack_1)
                    _pc_1 = 507
                  end
                end
              else
                if _pc_1 <= 370 then
                  if _pc_1 <= 368 then
                    if _pc_1 <= 360 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc_1 = 327
                      else
                        _pc_1 = 355
                      end
                    else
                      if k2 < v[2] then
                        _pc_1 = 370
                      else
                        _pc_1 = 360
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_1 <= 378 then
                    if _pc_1 <= 373 then
                      do local _i, _s, _c = pairs(Atlas.Config.autofarm.smileyboosts2); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 360
                    else
                      v10 = k == "love"
                      if v10 and not Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Baby Love") then
                        _pc_1 = 500
                      else
                        _pc_1 = 430
                      end
                    end
                  else
                    pos = k == "red"
                    _pc_1 = 590
                  end
                end
              end
            else
              if _pc_1 <= 402 then
                if _pc_1 <= 394 then
                  if _pc_1 <= 391 then
                    if _pc_1 <= 385 then
                      pos, k2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, _c1_1[k])
                      if pos then
                        _pc_1 = 368
                      else
                        _pc_1 = 391
                      end
                    else
                      return
                    end
                  else
                    k3, v31, v32 = pairs(Atlas.State.Trackers.dupedbear)
                    v2 = 0
                    table.insert(_forStack_1, _prepGenIter(k3, v31, v32))
                    _pc_1 = 420
                  end
                else
                  if _pc_1 <= 398 then
                    if _pc_1 <= 396 then
                      k6, v41, v42 = pairs(Atlas.State.Trackers.precisemark)
                      v2 = 0
                      table.insert(_forStack_1, _prepGenIter(k6, v41, v42))
                      _pc_1 = 453
                    else
                      v2 = v2 + 1
                      _pc_1 = 433
                    end
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k5 = _gv0
                      _pc_1 = 403
                    else
                      _pc_1 = 414
                    end
                  end
                end
              else
                if _pc_1 <= 412 then
                  if _pc_1 <= 405 then
                    if _pc_1 <= 403 then
                      v2 = v2 + 1
                      _pc_1 = 402
                    else
                      table.remove(_forStack_1)
                      do local _i, _s, _c = pairs(Atlas.State.Trackers.dupedtokens); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 402
                    end
                  else
                    return
                  end
                else
                  if _pc_1 <= 420 then
                    if _pc_1 <= 414 then
                      table.remove(_forStack_1)
                      if v2 < v[2] then
                        _pc_1 = 412
                      else
                        _pc_1 = 360
                      end
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k3 = _gv0
                        _pc_1 = 436
                      else
                        _pc_1 = 480
                      end
                    end
                  else
                    if k ~= "marks" then
                      _pc_1 = 360
                    else
                      _pc_1 = 396
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 474 then
              if _pc_1 <= 451 then
                if _pc_1 <= 434 then
                  if _pc_1 <= 433 then
                    if _pc_1 <= 430 then
                      pos = k == "inspire"
                      if pos then
                        _pc_1 = 385
                      else
                        _pc_1 = 383
                      end
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k4 = _gv0
                        _pc_1 = 398
                      else
                        _pc_1 = 405
                      end
                    end
                  else
                    pos = k == "blue"
                    if pos or k == "focus" then
                      _pc_1 = 385
                    else
                      _pc_1 = 440
                    end
                  end
                else
                  if _pc_1 <= 440 then
                    if _pc_1 <= 436 then
                      v2 = v2 + 1
                      _pc_1 = 420
                    else
                      if k ~= "duped" then
                        _pc_1 = 428
                      else
                        _pc_1 = 394
                      end
                    end
                  else
                    v2 = v2 + 1
                    _pc_1 = 453
                  end
                end
              else
                if _pc_1 <= 463 then
                  if _pc_1 <= 454 then
                    if _pc_1 <= 453 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k6 = _gv0
                        _pc_1 = 451
                      else
                        _pc_1 = 454
                      end
                    else
                      table.remove(_forStack_1)
                      do local _i, _s, _c = pairs(Atlas.State.Trackers.mark); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 463
                    end
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k7 = _gv0
                      _pc_1 = 474
                    else
                      _pc_1 = 470
                    end
                  end
                else
                  if _pc_1 <= 470 then
                    if _pc_1 <= 465 then
                      return
                    else
                      table.remove(_forStack_1)
                      if v2 < v[2] then
                        _pc_1 = 465
                      else
                        _pc_1 = 360
                      end
                    end
                  else
                    v2 = v2 + 1
                    _pc_1 = 463
                  end
                end
              end
            else
              if _pc_1 <= 548 then
                if _pc_1 <= 507 then
                  if _pc_1 <= 500 then
                    if _pc_1 <= 480 then
                      table.remove(_forStack_1)
                      do local _i, _s, _c = pairs(Atlas.State.Trackers.dupedsmiley); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 433
                    else
                      return
                    end
                  else
                    v = Atlas.State.Trackers.dupedsmiley
                    k8, v3, v48 = pairs(v)
                    v8 = nil
                    v10 = nil
                    v2 = nil
                    v11 = nil
                    table.insert(_forStack_1, _prepGenIter(k8, v3, v48))
                    _pc_1 = 29
                  end
                else
                  if _pc_1 <= 541 then
                    if _pc_1 <= 516 then
                      table.remove(_forStack_1)
                      if v10 then
                        _pc_1 = 234
                      else
                        _pc_1 = 281
                      end
                    else
                      Atlas.TaskManager.tasks.dupedsmiley = nil
                      return
                    end
                  else
                    if ctx.cancelled then
                      _pc_1 = 77
                    else
                      _pc_1 = 242
                    end
                  end
                end
              else
                if _pc_1 <= 565 then
                  if _pc_1 <= 557 then
                    if _pc_1 <= 550 then
                      v8 = true
                      k = true
                      if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                        _pc_1 = 29
                      else
                        _pc_1 = 557
                      end
                    else
                      v8 = k
                      v10 = v3
                      v2 = now
                      v11 = k8
                      _pc_1 = 29
                    end
                  else
                    _pc_1 = 69
                  end
                else
                  if _pc_1 <= 589 then
                    if _pc_1 <= 571 then
                      v3.Field = Atlas.Movement.RawHelper(pos)
                      if v3.Field then
                        _pc_1 = 565
                      else
                        _pc_1 = 224
                      end
                    else
                      if Atlas.Config.autofarm.dupedtokens then
                        _pc_1 = 64
                      else
                        _pc_1 = 40
                      end
                    end
                  else
                    if pos then
                      _pc_1 = 385
                    else
                      _pc_1 = 434
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[6])
  Atlas.TaskManager:Add("dupedsmiley", v161, true, "dupedsmiley", { "loot" })
  _R[6] = {
    ["Brown Bear Morph"] = "rbxassetid://1472425802",
    ["Panda Bear Morph"] = "rbxassetid://1472580249",
    ["Polar Bear Morph"] = "rbxassetid://1472532912",
    ["Mother Bear Morph"] = "rbxassetid://2032949183",
    ["Black Bear Morph"] = "rbxassetid://1472491940",
    ["Science Bear Morph"] = "rbxassetid://1489734171",
    ["Gummy Bear Morph"] = "rbxassetid://1837410537",
  }

  -- === Task: dupedbear ===
  v161 = (function(_c1_1)
    return function(ctx)
      local k, v, v5, k2, v2, v8, v9, pos, now, pos2, v15, v16
      local v18, v20
      local _forStack = {}
      local _pc = 25
      while _pc do
        if _pc <= 202 then
          if _pc <= 114 then
            if _pc <= 70 then
              if _pc <= 52 then
                if _pc <= 38 then
                  if _pc <= 25 then
                    if Atlas.Config.autofarm.dupedtokens then
                      _pc = 373
                    else
                      _pc = 378
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      v2 = _gv1
                      _pc = 243
                    else
                      _pc = 174
                    end
                  end
                else
                  if _pc <= 39 then
                    pos2 = _c1_1[v]
                    _pc = 349
                  else
                    return true
                  end
                end
              else
                if _pc <= 63 then
                  if _pc <= 59 then
                    if ctx.cancelled2 then
                      _pc = 52
                    else
                      _pc = 81
                    end
                  else
                    now = os.clock()
                    pos2 = Atlas.Player.HRP.Position
                    v20 = 0
                    _pc = 176
                  end
                else
                  if v15 then
                    _pc = 71
                  else
                    _pc = 180
                  end
                end
              end
            else
              if _pc <= 81 then
                if _pc <= 72 then
                  if _pc <= 71 then
                    return
                  else
                    v8 = v16.Position.X - Atlas.Player.HRP.Position.X
                    pos = v16.Position.Z - Atlas.Player.HRP.Position.Z
                    k = v8 * v8 + pos * pos
                    if v16.ChargeStart or k < 16 then
                      _pc = 88
                    else
                      _pc = 150
                    end
                  end
                else
                  if v[v18] then
                    _pc = 72
                  else
                    _pc = 173
                  end
                end
              else
                if _pc <= 88 then
                  if _pc <= 87 then
                    return true
                  else
                    if ctx.cancelled or (ctx.cancelled2 or not v16.ChargeStart or not (os.clock() - v16.ChargeStart < 1)) then
                      _pc = 87
                    else
                      _pc = 114
                    end
                  end
                else
                  Atlas.Services.RunService.Heartbeat:Wait()
                  _pc = 88
                end
              end
            end
          else
            if _pc <= 165 then
              if _pc <= 150 then
                if _pc <= 145 then
                  if _pc <= 135 then
                    if ((Atlas.Player.HRP.Position - pos2)).magnitude < 0.1 then
                      _pc = 159
                    else
                      _pc = 165
                    end
                  else
                    return true
                  end
                else
                  Atlas.Player.Humanoid:Move(Vector3.new(v8, 0, pos).Unit, false)
                  k = Atlas.Services.RunService.PreRender:Wait()
                  if 0.2 < os.clock() - now then
                    _pc = 135
                  else
                    _pc = 161
                  end
                end
              else
                if _pc <= 161 then
                  if _pc <= 159 then
                    v20 = v20 + k
                    if 0.1 < v20 then
                      _pc = 145
                    else
                      _pc = 176
                    end
                  else
                    pos2 = Atlas.Player.HRP.Position
                    v20 = 0
                    _pc = 176
                  end
                else
                  pos2 = Atlas.Player.HRP.Position
                  v20 = 0
                  _pc = 176
                end
              end
            else
              if _pc <= 176 then
                if _pc <= 174 then
                  if _pc <= 173 then
                    return true
                  else
                    table.remove(_forStack)
                    if v16 then
                      _pc = 63
                    else
                      _pc = 70
                    end
                  end
                else
                  if ctx.cancelled then
                    _pc = 179
                  else
                    _pc = 59
                  end
                end
              else
                if _pc <= 180 then
                  if _pc <= 179 then
                    return true
                  else
                    Atlas.TaskManager.tasks.dupedbear = nil
                    return
                  end
                else
                  return true
                end
              end
            end
          end
        else
          if _pc <= 284 then
            if _pc <= 252 then
              if _pc <= 243 then
                if _pc <= 207 then
                  if _pc <= 203 then
                    v16 = v2
                    v5 = v20
                    v18 = k2
                    _pc = 38
                  else
                    k = pos.X - ctx.origin.X
                    v9 = pos.Z - ctx.origin.Z
                    v15 = true
                    if ctx.range * ctx.range < k * k + v9 * v9 then
                      _pc = 38
                    else
                      _pc = 277
                    end
                  end
                else
                  if _pc <= 232 then
                    v15 = true
                    if v2.Field ~= Atlas.State.CurrentField then
                      _pc = 38
                    else
                      _pc = 284
                    end
                  else
                    if ctx.cancelled then
                      _pc = 202
                    else
                      _pc = 245
                    end
                  end
                end
              else
                if _pc <= 247 then
                  if _pc <= 245 then
                    if ctx.cancelled2 then
                      _pc = 252
                    else
                      _pc = 290
                    end
                  else
                    v2.Field = Atlas.Movement.RawHelper(pos)
                    if v2.Field then
                      _pc = 232
                    else
                      _pc = 280
                    end
                  end
                else
                  return true
                end
              end
            else
              if _pc <= 273 then
                if _pc <= 262 then
                  if _pc <= 255 then
                    v15 = true
                    k = true
                    if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                      _pc = 38
                    else
                      _pc = 273
                    end
                  else
                    if ctx.xflame and ctx.range then
                      _pc = 207
                    else
                      _pc = 277
                    end
                  end
                else
                  v15 = k
                  v16 = v2
                  v5 = v20
                  v18 = k2
                  _pc = 38
                end
              else
                if _pc <= 280 then
                  if _pc <= 277 then
                    v15 = true
                    if ctx.avoid then
                      _pc = 255
                    else
                      _pc = 203
                    end
                  else
                    v[k2] = nil
                    v15 = true
                    _pc = 38
                  end
                else
                  k = pos.X - Atlas.Player.HRP.Position.X
                  v9 = pos.Z - Atlas.Player.HRP.Position.Z
                  v20 = k * k + v9 * v9
                  if v16 then
                    _pc = 362
                  else
                    _pc = 262
                  end
                end
              end
            end
          else
            if _pc <= 345 then
              if _pc <= 297 then
                if _pc <= 294 then
                  if _pc <= 290 then
                    v15 = true
                    if pos2 ~= v2.Icon then
                      _pc = 294
                    else
                      _pc = 38
                    end
                  else
                    pos = v2.Position
                    if v2.Field then
                      _pc = 232
                    else
                      _pc = 247
                    end
                  end
                else
                  if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, v) then
                    _pc = 39
                  else
                    _pc = 359
                  end
                end
              else
                if _pc <= 325 then
                  if _pc <= 317 then
                    if Atlas.State.Quests.tasks.dupedtokens then
                      _pc = 373
                    else
                      _pc = 345
                    end
                  else
                    return
                  end
                else
                  return
                end
              end
            else
              if _pc <= 361 then
                if _pc <= 359 then
                  if _pc <= 349 then
                    table.remove(_forStack)
                    v = Atlas.State.Trackers.dupedbear
                    k2, v2, v8 = pairs(v)
                    v15 = nil
                    v16 = nil
                    v5 = nil
                    v18 = nil
                    table.insert(_forStack, _prepGenIter(k2, v2, v8))
                    _pc = 38
                  else
                    pos2 = nil
                    _pc = 361
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 297
                  else
                    _pc = 349
                  end
                end
              else
                if _pc <= 373 then
                  if _pc <= 362 then
                    v15 = true
                    if v5 <= v20 then
                      _pc = 38
                    else
                      _pc = 262
                    end
                  else
                    do local _i, _s, _c = ipairs(Atlas.State.WorldObjects.morphs); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 359
                  end
                else
                  if Atlas.Config.autoquest.enabled then
                    _pc = 317
                  else
                    _pc = 325
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[6])
  Atlas.TaskManager:Add("dupedbear", v161, true, "dupedbear", { "loot" })
  Atlas.State.Timers.petals = function()
    if Atlas.Config.autofarm.petals or Atlas.Config.autofarm.blooms or Atlas.Config.autoquest.petals then
      return
    else
      Atlas.TaskManager.tasks.petals = nil
      return
    end
  end

  -- === Task: petals ===
  v161 = function(ctx)
    local v2, v4, v6, k, v10, v11, v12, v15, v16, v18
    local _forStack = {}
    local _pc = 2
    while _pc do
      if _pc <= 63 then
        if _pc <= 39 then
          if _pc <= 16 then
            if _pc <= 9 then
              if _pc <= 2 then
                if Atlas.Config.autofarm.petals then
                  _pc = 9
                else
                  _pc = 162
                end
              else
                v4 = Atlas.State.Trackers.field[Atlas.State.CurrentField].petal
                k, v10, v11 = pairs(v4)
                v18 = nil
                v6 = nil
                v15 = nil
                table.insert(_forStack, _prepGenIter(k, v10, v11))
                _pc = 16
              end
            else
              local _lf = _forStack[#_forStack]
              local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                k = _gv0
                _pc = 50
              else
                _pc = 42
              end
            end
          else
            if _pc <= 34 then
              if _pc <= 24 then
                if v18 then
                  _pc = 54
                else
                  _pc = 47
                end
              else
                return Atlas.Movement.MoveInField(true, ctx, v6, 5, v4, v6, true)
              end
            else
              return true
            end
          end
        else
          if _pc <= 50 then
            if _pc <= 47 then
              if _pc <= 42 then
                table.remove(_forStack)
                if v6 then
                  _pc = 34
                else
                  _pc = 24
                end
              else
                Atlas.TaskManager.tasks.petals = nil
                return
              end
            else
              if ctx.cancelled then
                _pc = 39
              else
                _pc = 55
              end
            end
          else
            if _pc <= 55 then
              if _pc <= 54 then
                return
              else
                if ctx.cancelled2 then
                  _pc = 123
                else
                  _pc = 80
                end
              end
            else
              if ctx.xflame and ctx.range then
                _pc = 101
              else
                _pc = 124
              end
            end
          end
        end
      else
        if _pc <= 101 then
          if _pc <= 77 then
            if _pc <= 72 then
              if _pc <= 65 then
                v18 = true
                v2 = true
                if Atlas.Movement.MathHelper(k, ctx.avoid) then
                  _pc = 16
                else
                  _pc = 72
                end
              else
                v18 = v2
                v6 = k
                v15 = v16
                _pc = 16
              end
            else
              v18 = true
              if v15 <= v16 then
                _pc = 16
              else
                _pc = 63
              end
            end
          else
            if _pc <= 92 then
              if _pc <= 80 then
                v2 = k.X - Atlas.Player.HRP.Position.X
                v12 = k.Z - Atlas.Player.HRP.Position.Z
                v16 = v2 * v2 + v12 * v12
                if v6 then
                  _pc = 77
                else
                  _pc = 63
                end
              else
                v6 = k
                v15 = v16
                _pc = 16
              end
            else
              v2 = k.X - ctx.origin.X
              v12 = k.Z - ctx.origin.Z
              v18 = true
              if ctx.range * ctx.range < v2 * v2 + v12 * v12 then
                _pc = 16
              else
                _pc = 124
              end
            end
          end
        else
          if _pc <= 150 then
            if _pc <= 124 then
              if _pc <= 123 then
                return true
              else
                v18 = true
                if ctx.avoid then
                  _pc = 65
                else
                  _pc = 92
                end
              end
            else
              return
            end
          else
            if _pc <= 168 then
              if _pc <= 162 then
                if Atlas.Config.autoquest.enabled then
                  _pc = 169
                else
                  _pc = 150
                end
              else
                return
              end
            else
              if Atlas.State.Quests.tasks.petals then
                _pc = 9
              else
                _pc = 168
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("petals", v161, true, "petals", { "loot" })

  -- === Task: dupedtokens ===
  v161 = function(ctx)
    local k, v, v4, v5, v6, v7, v8, pos, v10, v11, v13, v14
    local v16
    local _forStack = {}
    local _pc = 1
    while _pc do
      if _pc <= 171 then
        if _pc <= 99 then
          if _pc <= 48 then
            if _pc <= 20 then
              if _pc <= 9 then
                if _pc <= 1 then
                  if Atlas.Config.autofarm.dupedtokens then
                    _pc = 21
                  else
                    _pc = 9
                  end
                else
                  if Atlas.Config.autoquest.enabled then
                    _pc = 241
                  else
                    _pc = 20
                  end
                end
              else
                return
              end
            else
              if _pc <= 39 then
                if _pc <= 21 then
                  v6 = Atlas.State.Trackers.dupedtokens
                  k, v, v4 = pairs(v6)
                  v10 = nil
                  v11 = nil
                  v13 = nil
                  v14 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v4))
                  _pc = 39
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 99
                  else
                    _pc = 83
                  end
                end
              else
                return
              end
            end
          else
            if _pc <= 85 then
              if _pc <= 83 then
                if _pc <= 63 then
                  Atlas.TaskManager.tasks.dupedtokens = nil
                  return
                else
                  table.remove(_forStack)
                  if v11 then
                    _pc = 113
                  else
                    _pc = 97
                  end
                end
              else
                v10 = true
                if os.clock() - v.Start < 2 then
                  _pc = 39
                else
                  _pc = 319
                end
              end
            else
              if _pc <= 98 then
                if _pc <= 97 then
                  if v10 then
                    _pc = 48
                  else
                    _pc = 63
                  end
                else
                  return true
                end
              else
                if ctx.cancelled then
                  _pc = 240
                else
                  _pc = 101
                end
              end
            end
          end
        else
          if _pc <= 125 then
            if _pc <= 113 then
              if _pc <= 108 then
                if _pc <= 101 then
                  if ctx.cancelled2 then
                    _pc = 98
                  else
                    _pc = 85
                  end
                else
                  if ctx.cancelled then
                    _pc = 138
                  else
                    _pc = 136
                  end
                end
              else
                v8 = os.clock()
                pos = Atlas.Player.HRP.Position
                v13 = 0
                _pc = 108
              end
            else
              if _pc <= 122 then
                if _pc <= 121 then
                  return true
                else
                  return true
                end
              else
                if v6[v14] then
                  _pc = 224
                else
                  _pc = 122
                end
              end
            end
          else
            if _pc <= 157 then
              if _pc <= 138 then
                if _pc <= 136 then
                  if ctx.cancelled2 then
                    _pc = 121
                  else
                    _pc = 125
                  end
                else
                  return true
                end
              else
                Atlas.Services.RunService.Heartbeat:Wait()
                _pc = 160
              end
            else
              if _pc <= 168 then
                if _pc <= 160 then
                  if ctx.cancelled or (ctx.cancelled2 or not v11.ChargeStart or not (os.clock() - v11.ChargeStart < 1)) then
                    _pc = 168
                  else
                    _pc = 157
                  end
                else
                  return true
                end
              else
                if ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                  _pc = 202
                else
                  _pc = 195
                end
              end
            end
          end
        end
      else
        if _pc <= 286 then
          if _pc <= 224 then
            if _pc <= 195 then
              if _pc <= 193 then
                if _pc <= 183 then
                  pos = Atlas.Player.HRP.Position
                  v13 = 0
                  _pc = 108
                else
                  return true
                end
              else
                pos = Atlas.Player.HRP.Position
                v13 = 0
                _pc = 108
              end
            else
              if _pc <= 204 then
                if _pc <= 202 then
                  v13 = v13 + k
                  if 0.1 < v13 then
                    _pc = 193
                  else
                    _pc = 108
                  end
                else
                  Atlas.Player.Humanoid:Move(Vector3.new(v, 0, v5).Unit, false)
                  k = Atlas.Services.RunService.PreRender:Wait()
                  if 0.2 < os.clock() - v8 then
                    _pc = 171
                  else
                    _pc = 183
                  end
                end
              else
                v = v11.Position.X - Atlas.Player.HRP.Position.X
                v5 = v11.Position.Z - Atlas.Player.HRP.Position.Z
                k = v * v + v5 * v5
                if v11.ChargeStart or k < 16 then
                  _pc = 160
                else
                  _pc = 204
                end
              end
            end
          else
            if _pc <= 250 then
              if _pc <= 241 then
                if _pc <= 240 then
                  return true
                else
                  if Atlas.State.Quests.tasks.dupedtokens then
                    _pc = 21
                  else
                    _pc = 250
                  end
                end
              else
                return
              end
            else
              if _pc <= 279 then
                if _pc <= 267 then
                  if ctx.xflame and ctx.range then
                    _pc = 286
                  else
                    _pc = 334
                  end
                else
                  v10 = true
                  v5 = true
                  if Atlas.Movement.MathHelper(v8, ctx.avoid) then
                    _pc = 39
                  else
                    _pc = 331
                  end
                end
              else
                v5 = v8.X - ctx.origin.X
                v7 = v8.Z - ctx.origin.Z
                v10 = true
                if ctx.range * ctx.range < v5 * v5 + v7 * v7 then
                  _pc = 39
                else
                  _pc = 334
                end
              end
            end
          end
        else
          if _pc <= 331 then
            if _pc <= 316 then
              if _pc <= 304 then
                if _pc <= 302 then
                  v5 = v8.X - Atlas.Player.HRP.Position.X
                  v7 = v8.Z - Atlas.Player.HRP.Position.Z
                  v16 = v5 * v5 + v7 * v7
                  if v11 then
                    _pc = 357
                  else
                    _pc = 267
                  end
                else
                  v.Field = Atlas.Movement.RawHelper(v8)
                  if v.Field then
                    _pc = 339
                  else
                    _pc = 345
                  end
                end
              else
                v8 = v.Position
                if v.Field then
                  _pc = 339
                else
                  _pc = 304
                end
              end
            else
              if _pc <= 328 then
                if _pc <= 319 then
                  if Atlas.State.WorldObjects.duped[string.match(v.Icon, "%d+")] then
                    _pc = 316
                  else
                    _pc = 360
                  end
                else
                  v11 = v
                  v13 = v16
                  v14 = k
                  _pc = 39
                end
              else
                v10 = v5
                v11 = v
                v13 = v16
                v14 = k
                _pc = 39
              end
            end
          else
            if _pc <= 345 then
              if _pc <= 339 then
                if _pc <= 334 then
                  v10 = true
                  if ctx.avoid then
                    _pc = 279
                  else
                    _pc = 328
                  end
                else
                  v10 = true
                  if v.Field ~= Atlas.State.CurrentField then
                    _pc = 39
                  else
                    _pc = 302
                  end
                end
              else
                v6[k] = nil
                v10 = true
                _pc = 39
              end
            else
              if _pc <= 357 then
                v10 = true
                if v13 <= v16 then
                  _pc = 39
                else
                  _pc = 267
                end
              else
                v6[k] = nil
                v10 = true
                _pc = 39
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("dupedtokens", v161, true, "dupedtokens", { "loot" })

  -- === Task: coconuts ===
  v160 = function(ctx)
    local v2, k, v, v5, v6, v7, v8, now, pos, v12, v13, k2
    local v3, v38, v40, v41, v42
    pos = Atlas.Config.convert.coconut
    if pos then
      pos = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100 >= Atlas.Config.convert.coconutat
      if pos then
        v6 = Atlas.State.Trackers.coconut
        do
          local _subInit = if Atlas.Config.detected.fastcoconut then 682 else 418
          local _forStack = {}
          local _pc = _subInit
          while _pc and _pc ~= 273 do
            if _pc <= 569 then
              if _pc <= 474 then
                if _pc <= 436 then
                  if _pc <= 428 then
                    if _pc <= 418 then
                      if _pc <= 112 then
                        return
                      else
                        k, v, v5 = pairs(v6)
                        v12 = nil
                        v7 = nil
                        table.insert(_forStack, _prepGenIter(k, v, v5))
                        _pc = 437
                      end
                    else
                      if ctx.cancelled then
                        _pc = 580
                      else
                        _pc = 430
                      end
                    end
                  else
                    if _pc <= 434 then
                      if _pc <= 430 then
                        if ctx.cancelled2 then
                          _pc = 436
                        else
                          _pc = 458
                        end
                      else
                        table.remove(_forStack)
                        if v12 then
                          _pc = 273
                        else
                          _pc = 112
                        end
                      end
                    else
                      return true
                    end
                  end
                else
                  if _pc <= 458 then
                    if _pc <= 447 then
                      if _pc <= 437 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k2 = _gv0
                          v3 = _gv1
                          _pc = 428
                        else
                          _pc = 434
                        end
                      else
                        if v3.Field ~= Atlas.State.CurrentField then
                          _pc = 437
                        else
                          _pc = 460
                        end
                      end
                    else
                      if v3.Field then
                        _pc = 447
                      else
                        _pc = 462
                      end
                    end
                  else
                    if _pc <= 462 then
                      if _pc <= 460 then
                        v2 = k2.X - Atlas.Player.HRP.Position.X
                        k = k2.Z - Atlas.Player.HRP.Position.Z
                        v2 = v2 * v2 + k * k
                        k = v3.Start
                        v = Atlas.Config.vars.wsenabled
                        if v then
                          _pc = 502
                        else
                          _pc = 482
                        end
                      else
                        v3.Field = Atlas.Movement.RawHelper(k2)
                        if v3.Field then
                          _pc = 447
                        else
                          _pc = 487
                        end
                      end
                    else
                      v = Atlas.Config.vars.smartcoconut
                      _pc = 692
                    end
                  end
                end
              else
                if _pc <= 522 then
                  if _pc <= 490 then
                    if _pc <= 487 then
                      if _pc <= 482 then
                        v = Atlas.Player.Humanoid.WalkSpeed
                        _pc = 493
                      else
                        v6[k2] = nil
                        _pc = 437
                      end
                    else
                      v = Atlas.Config.vars.walkspeed2
                      _pc = 691
                    end
                  else
                    if _pc <= 502 then
                      if _pc <= 493 then
                        v2 = v2 / (v * v)
                        v = os.clock() + v2
                        if v < k + 2.5 then
                          _pc = 577
                        else
                          _pc = 437
                        end
                      else
                        v = Atlas.Config.vars.smartws
                        _pc = 690
                      end
                    else
                      if ctx.xflame and ctx.range then
                        _pc = 554
                      else
                        _pc = 537
                      end
                    end
                  end
                else
                  if _pc <= 539 then
                    if _pc <= 537 then
                      if _pc <= 534 then
                        _pc = 537
                      else
                        if ctx.avoid then
                          _pc = 539
                        else
                          _pc = 550
                        end
                      end
                    else
                      if Atlas.Movement.MathHelper(k2, ctx.avoid) then
                        _pc = 437
                      else
                        _pc = 569
                      end
                    end
                  else
                    if _pc <= 554 then
                      if _pc <= 550 then
                        v12 = k2
                        v7 = v8
                        _pc = 437
                      else
                        v2 = k2.X - ctx.origin.X
                        k = k2.Z - ctx.origin.Z
                        if ctx.range * ctx.range < v2 * v2 + k * k then
                          _pc = 437
                        else
                          _pc = 534
                        end
                      end
                    else
                      v12 = k2
                      v7 = v8
                      _pc = 437
                    end
                  end
                end
              end
            else
              if _pc <= 634 then
                if _pc <= 609 then
                  if _pc <= 582 then
                    if _pc <= 580 then
                      if _pc <= 577 then
                        v8 = k + v2 + (k + 2.5 - v)
                        if v12 and v7 <= v8 then
                          _pc = 437
                        else
                          _pc = 522
                        end
                      else
                        return true
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 634
                      else
                        _pc = 628
                      end
                    end
                  else
                    if _pc <= 608 then
                      if _pc <= 583 then
                        if v.Field ~= Atlas.State.CurrentField then
                          _pc = 582
                        else
                          _pc = 672
                        end
                      else
                        return true
                      end
                    else
                      if ctx.avoid and Atlas.Movement.MathHelper(k, ctx.avoid) then
                        _pc = 582
                      else
                        _pc = 677
                      end
                    end
                  end
                else
                  if _pc <= 622 then
                    if _pc <= 619 then
                      if _pc <= 611 then
                        v2 = k.X - ctx.origin.X
                        v7 = k.Z - ctx.origin.Z
                        if ctx.range * ctx.range < v2 * v2 + v7 * v7 then
                          _pc = 582
                        else
                          _pc = 650
                        end
                      else
                        if ctx.xflame and ctx.range then
                          _pc = 611
                        else
                          _pc = 609
                        end
                      end
                    else
                      v6[k] = nil
                      _pc = 582
                    end
                  else
                    if _pc <= 631 then
                      if _pc <= 628 then
                        table.remove(_forStack)
                        if v12 then
                          _pc = 273
                        else
                          _pc = 112
                        end
                      else
                        if v12 and v13 <= v.Start then
                          _pc = 582
                        else
                          _pc = 619
                        end
                      end
                    else
                      if ctx.cancelled then
                        _pc = 608
                      else
                        _pc = 674
                      end
                    end
                  end
                end
              else
                if _pc <= 674 then
                  if _pc <= 669 then
                    if _pc <= 662 then
                      if _pc <= 650 then
                        _pc = 609
                      else
                        v.Field = Atlas.Movement.RawHelper(k)
                        if v.Field then
                          _pc = 583
                        else
                          _pc = 622
                        end
                      end
                    else
                      return true
                    end
                  else
                    if _pc <= 672 then
                      if _pc <= 670 then
                        if v.Field then
                          _pc = 583
                        else
                          _pc = 662
                        end
                      else
                        if 1 < v.End - os.clock() then
                          _pc = 582
                        else
                          _pc = 631
                        end
                      end
                    else
                      if ctx.cancelled2 then
                        _pc = 669
                      else
                        _pc = 670
                      end
                    end
                  end
                else
                  if _pc <= 690 then
                    if _pc <= 682 then
                      if _pc <= 677 then
                        v13 = v.Start
                        v12 = k
                        _pc = 582
                      else
                        k, v, v5 = pairs(v6)
                        v12 = nil
                        v13 = nil
                        table.insert(_forStack, _prepGenIter(k, v, v5))
                        _pc = 582
                      end
                    else
                      if v then
                        _pc = 474
                      else
                        _pc = 482
                      end
                    end
                  else
                    if _pc <= 691 then
                      if v then
                        _pc = 493
                      else
                        _pc = 482
                      end
                    else
                      if v then
                        _pc = 490
                      else
                        _pc = 482
                      end
                    end
                  end
                end
              end
            end
          end
        end
        if pos or Atlas.Config.detected.fastcoconut then
          Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
        end
        if Atlas.Config.detected.fastcoconut then
          v2 = v12.X - Atlas.Player.HRP.Position.X
          k = v12.Z - Atlas.Player.HRP.Position.Z
          v = v2 * v2 + k * k
          if 64 < v then
            k = Atlas.Services.TweenService
            v2 = k.Create
            v40 = Atlas.Player.HRP
            v41 = TweenInfo.new(math.sqrt(v) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
            v42 = { CFrame = CFrame.new(v12) }
            v38 = v2(k, v40, v41, v42)
            v38:Play()
            v38.Completed:Wait()
          end
        else
          now = os.clock()
          pos = Atlas.Player.HRP.Position
          v13 = 0
          while true do
            if ctx.cancelled then
              return true
            elseif ctx.cancelled2 then
              return true
            elseif v6[v12] then
              v8 = v12.X - Atlas.Player.HRP.Position.X
              v5 = v12.Z - Atlas.Player.HRP.Position.Z
              if v8 * v8 + v5 * v5 < 64 then
                break
              else
                if Atlas.Config.vars.wsenabled and (Atlas.Config.vars.smartws and (Atlas.Config.vars.smartcoconut and Atlas.Player.Humanoid.WalkSpeed < Atlas.Config.vars.walkspeed2)) then
                  Atlas.Player.Humanoid.WalkSpeed = Atlas.Config.vars.walkspeed2
                end
                Atlas.Player.Humanoid:Move(Vector3.new(v8, 0, v5).Unit, false)
                v2 = Atlas.Services.RunService.PreRender:Wait()
                if 0.2 < os.clock() - now then
                  if ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                    v13 = v13 + v2
                    if 0.1 < v13 then
                      return true
                    end
                  else
                    pos = Atlas.Player.HRP.Position
                    v13 = 0
                  end
                else
                  pos = Atlas.Player.HRP.Position
                  v13 = 0
                end
              end
            else
              return true
            end
          end
        end
        while not (ctx.cancelled or (ctx.cancelled2 or not v6[v12])) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return true
      end
    end
    if Atlas.Config.autofarm.coconuts then
      v6 = Atlas.State.Trackers.coconut
      do
        local _subInit_1 = if Atlas.Config.detected.fastcoconut then 682 else 418
        local _forStack_1 = {}
        local _pc_1 = _subInit_1
        while _pc_1 and _pc_1 ~= 273 do
          if _pc_1 <= 569 then
            if _pc_1 <= 474 then
              if _pc_1 <= 436 then
                if _pc_1 <= 428 then
                  if _pc_1 <= 418 then
                    if _pc_1 <= 112 then
                      return
                    else
                      k, v, v5 = pairs(v6)
                      v12 = nil
                      v7 = nil
                      table.insert(_forStack_1, _prepGenIter(k, v, v5))
                      _pc_1 = 437
                    end
                  else
                    if ctx.cancelled then
                      _pc_1 = 580
                    else
                      _pc_1 = 430
                    end
                  end
                else
                  if _pc_1 <= 434 then
                    if _pc_1 <= 430 then
                      if ctx.cancelled2 then
                        _pc_1 = 436
                      else
                        _pc_1 = 458
                      end
                    else
                      table.remove(_forStack_1)
                      if v12 then
                        _pc_1 = 273
                      else
                        _pc_1 = 112
                      end
                    end
                  else
                    return true
                  end
                end
              else
                if _pc_1 <= 458 then
                  if _pc_1 <= 447 then
                    if _pc_1 <= 437 then
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v3 = _gv1
                        _pc_1 = 428
                      else
                        _pc_1 = 434
                      end
                    else
                      if v3.Field ~= Atlas.State.CurrentField then
                        _pc_1 = 437
                      else
                        _pc_1 = 460
                      end
                    end
                  else
                    if v3.Field then
                      _pc_1 = 447
                    else
                      _pc_1 = 462
                    end
                  end
                else
                  if _pc_1 <= 462 then
                    if _pc_1 <= 460 then
                      v2 = k2.X - Atlas.Player.HRP.Position.X
                      k = k2.Z - Atlas.Player.HRP.Position.Z
                      v2 = v2 * v2 + k * k
                      k = v3.Start
                      v = Atlas.Config.vars.wsenabled
                      if v then
                        _pc_1 = 502
                      else
                        _pc_1 = 482
                      end
                    else
                      v3.Field = Atlas.Movement.RawHelper(k2)
                      if v3.Field then
                        _pc_1 = 447
                      else
                        _pc_1 = 487
                      end
                    end
                  else
                    v = Atlas.Config.vars.smartcoconut
                    _pc_1 = 692
                  end
                end
              end
            else
              if _pc_1 <= 522 then
                if _pc_1 <= 490 then
                  if _pc_1 <= 487 then
                    if _pc_1 <= 482 then
                      v = Atlas.Player.Humanoid.WalkSpeed
                      _pc_1 = 493
                    else
                      v6[k2] = nil
                      _pc_1 = 437
                    end
                  else
                    v = Atlas.Config.vars.walkspeed2
                    _pc_1 = 691
                  end
                else
                  if _pc_1 <= 502 then
                    if _pc_1 <= 493 then
                      v2 = v2 / (v * v)
                      v = os.clock() + v2
                      if v < k + 2.5 then
                        _pc_1 = 577
                      else
                        _pc_1 = 437
                      end
                    else
                      v = Atlas.Config.vars.smartws
                      _pc_1 = 690
                    end
                  else
                    if ctx.xflame and ctx.range then
                      _pc_1 = 554
                    else
                      _pc_1 = 537
                    end
                  end
                end
              else
                if _pc_1 <= 539 then
                  if _pc_1 <= 537 then
                    if _pc_1 <= 534 then
                      _pc_1 = 537
                    else
                      if ctx.avoid then
                        _pc_1 = 539
                      else
                        _pc_1 = 550
                      end
                    end
                  else
                    if Atlas.Movement.MathHelper(k2, ctx.avoid) then
                      _pc_1 = 437
                    else
                      _pc_1 = 569
                    end
                  end
                else
                  if _pc_1 <= 554 then
                    if _pc_1 <= 550 then
                      v12 = k2
                      v7 = v8
                      _pc_1 = 437
                    else
                      v2 = k2.X - ctx.origin.X
                      k = k2.Z - ctx.origin.Z
                      if ctx.range * ctx.range < v2 * v2 + k * k then
                        _pc_1 = 437
                      else
                        _pc_1 = 534
                      end
                    end
                  else
                    v12 = k2
                    v7 = v8
                    _pc_1 = 437
                  end
                end
              end
            end
          else
            if _pc_1 <= 634 then
              if _pc_1 <= 609 then
                if _pc_1 <= 582 then
                  if _pc_1 <= 580 then
                    if _pc_1 <= 577 then
                      v8 = k + v2 + (k + 2.5 - v)
                      if v12 and v7 <= v8 then
                        _pc_1 = 437
                      else
                        _pc_1 = 522
                      end
                    else
                      return true
                    end
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc_1 = 634
                    else
                      _pc_1 = 628
                    end
                  end
                else
                  if _pc_1 <= 608 then
                    if _pc_1 <= 583 then
                      if v.Field ~= Atlas.State.CurrentField then
                        _pc_1 = 582
                      else
                        _pc_1 = 672
                      end
                    else
                      return true
                    end
                  else
                    if ctx.avoid and Atlas.Movement.MathHelper(k, ctx.avoid) then
                      _pc_1 = 582
                    else
                      _pc_1 = 677
                    end
                  end
                end
              else
                if _pc_1 <= 622 then
                  if _pc_1 <= 619 then
                    if _pc_1 <= 611 then
                      v2 = k.X - ctx.origin.X
                      v7 = k.Z - ctx.origin.Z
                      if ctx.range * ctx.range < v2 * v2 + v7 * v7 then
                        _pc_1 = 582
                      else
                        _pc_1 = 650
                      end
                    else
                      if ctx.xflame and ctx.range then
                        _pc_1 = 611
                      else
                        _pc_1 = 609
                      end
                    end
                  else
                    v6[k] = nil
                    _pc_1 = 582
                  end
                else
                  if _pc_1 <= 631 then
                    if _pc_1 <= 628 then
                      table.remove(_forStack_1)
                      if v12 then
                        _pc_1 = 273
                      else
                        _pc_1 = 112
                      end
                    else
                      if v12 and v13 <= v.Start then
                        _pc_1 = 582
                      else
                        _pc_1 = 619
                      end
                    end
                  else
                    if ctx.cancelled then
                      _pc_1 = 608
                    else
                      _pc_1 = 674
                    end
                  end
                end
              end
            else
              if _pc_1 <= 674 then
                if _pc_1 <= 669 then
                  if _pc_1 <= 662 then
                    if _pc_1 <= 650 then
                      _pc_1 = 609
                    else
                      v.Field = Atlas.Movement.RawHelper(k)
                      if v.Field then
                        _pc_1 = 583
                      else
                        _pc_1 = 622
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc_1 <= 672 then
                    if _pc_1 <= 670 then
                      if v.Field then
                        _pc_1 = 583
                      else
                        _pc_1 = 662
                      end
                    else
                      if 1 < v.End - os.clock() then
                        _pc_1 = 582
                      else
                        _pc_1 = 631
                      end
                    end
                  else
                    if ctx.cancelled2 then
                      _pc_1 = 669
                    else
                      _pc_1 = 670
                    end
                  end
                end
              else
                if _pc_1 <= 690 then
                  if _pc_1 <= 682 then
                    if _pc_1 <= 677 then
                      v13 = v.Start
                      v12 = k
                      _pc_1 = 582
                    else
                      k, v, v5 = pairs(v6)
                      v12 = nil
                      v13 = nil
                      table.insert(_forStack_1, _prepGenIter(k, v, v5))
                      _pc_1 = 582
                    end
                  else
                    if v then
                      _pc_1 = 474
                    else
                      _pc_1 = 482
                    end
                  end
                else
                  if _pc_1 <= 691 then
                    if v then
                      _pc_1 = 493
                    else
                      _pc_1 = 482
                    end
                  else
                    if v then
                      _pc_1 = 490
                    else
                      _pc_1 = 482
                    end
                  end
                end
              end
            end
          end
        end
      end
      if pos or Atlas.Config.detected.fastcoconut then
        Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
      end
      if Atlas.Config.detected.fastcoconut then
        v2 = v12.X - Atlas.Player.HRP.Position.X
        k = v12.Z - Atlas.Player.HRP.Position.Z
        v = v2 * v2 + k * k
        if 64 < v then
          k = Atlas.Services.TweenService
          v2 = k.Create
          v40 = Atlas.Player.HRP
          v41 = TweenInfo.new(math.sqrt(v) / 800, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
          v42 = { CFrame = CFrame.new(v12) }
          v38 = v2(k, v40, v41, v42)
          v38:Play()
          v38.Completed:Wait()
        end
      else
        now = os.clock()
        pos = Atlas.Player.HRP.Position
        v13 = 0
        while true do
          if ctx.cancelled then
            return true
          elseif ctx.cancelled2 then
            return true
          elseif v6[v12] then
            v8 = v12.X - Atlas.Player.HRP.Position.X
            v5 = v12.Z - Atlas.Player.HRP.Position.Z
            if v8 * v8 + v5 * v5 < 64 then
              break
            else
              if Atlas.Config.vars.wsenabled and (Atlas.Config.vars.smartws and (Atlas.Config.vars.smartcoconut and Atlas.Player.Humanoid.WalkSpeed < Atlas.Config.vars.walkspeed2)) then
                Atlas.Player.Humanoid.WalkSpeed = Atlas.Config.vars.walkspeed2
              end
              Atlas.Player.Humanoid:Move(Vector3.new(v8, 0, v5).Unit, false)
              v2 = Atlas.Services.RunService.PreRender:Wait()
              if 0.2 < os.clock() - now then
                if ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
                  v13 = v13 + v2
                  if 0.1 < v13 then
                    return true
                  end
                else
                  pos = Atlas.Player.HRP.Position
                  v13 = 0
                end
              else
                pos = Atlas.Player.HRP.Position
                v13 = 0
              end
            end
          else
            return true
          end
        end
      end
      while not (ctx.cancelled or (ctx.cancelled2 or not v6[v12])) do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      return true
    else
      return
    end
  end
  Atlas.TaskManager:Add("coconuts", v160, true, "coconuts", { "loot", "nowait" })

  -- === Task: tokenlink ===
  v161 = function(ctx)
    local k, v, v6, v8, v10, v12, v15, v16, v17, v18
    local _ft = Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
    if not _ft then
      return
    end
    v10 = _ft.tokenlink
    k, v, v6 = pairs(v10)
    v15 = nil
    v16 = nil
    v18 = nil
    for k, v in k, v, v6 do
      if ctx.cancelled then
        return true
      elseif ctx.cancelled2 then
        return true
      else
        v8 = ctx.ignoreheight
        if v8 or math.abs(v.Y - Atlas.Player.HRP.Position.Y) < 6 then
          v8 = v.X - Atlas.Player.HRP.Position.X
          v12 = v.Z - Atlas.Player.HRP.Position.Z
          v17 = v8 * v8 + v12 * v12
          if not (v15 and v16 <= v17) then
            if ctx.xflame and ctx.range then
              v8 = v.X - ctx.origin.X
              v12 = v.Z - ctx.origin.Z
              if not (ctx.range * ctx.range < v8 * v8 + v12 * v12) then
                if ctx.avoid then
                  if not Atlas.Movement.MathHelper(v, ctx.avoid) then
                    v15 = v
                    v16 = v17
                    v18 = k
                  end
                else
                  v15 = v
                  v16 = v17
                  v18 = k
                end
              end
            elseif ctx.avoid then
              if not Atlas.Movement.MathHelper(v, ctx.avoid) then
                v15 = v
                v16 = v17
                v18 = k
              end
            else
              v15 = v
              v16 = v17
              v18 = k
            end
          end
        end
      end
    end
    if v15 then
      return Atlas.Movement.MoveInField(true, ctx, v15, 4, v10, v18, true)
    else
      return
    end
  end
  Atlas.TaskManager:Add("tokenlink", v161, true, nil, { "ignoreprio" })

  -- === Task: prioritytoken ===
  v161 = function(ctx, p2)
    local k, v, v5, k2, v2, v8, k3, v3, pos, v12, v13, v15
    local v17, v18, v19, v21
    local _forStack = {}
    local _pc = 394
    while _pc do
      if _pc <= 216 then
        if _pc <= 121 then
          if _pc <= 54 then
            if _pc <= 44 then
              if _pc <= 24 then
                if _pc <= 10 then
                  do local _i, _s, _c = pairs(v15.priotokenloot); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 53
                else
                  do local _i, _s, _c = pairs(v15.priotoken); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 216
                end
              else
                if _pc <= 34 then
                  if ctx.cancelled2 then
                    _pc = 123
                  else
                    _pc = 124
                  end
                else
                  if v12 then
                    _pc = 45
                  else
                    _pc = 54
                  end
                end
              end
            else
              if _pc <= 53 then
                if _pc <= 45 then
                  return Atlas.Movement.MoveInField(true, ctx, v12, 4, v15[v18], v13, true)
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v2 = _gv1
                    _pc = 219
                  else
                    _pc = 121
                  end
                end
              else
                return
              end
            end
          else
            if _pc <= 103 then
              if _pc <= 81 then
                if _pc <= 55 then
                  k = v2.X - Atlas.Player.HRP.Position.X
                  v = v2.Z - Atlas.Player.HRP.Position.Z
                  v3 = k * k + v * v
                  if v12 and v17 <= v3 then
                    _pc = 53
                  else
                    _pc = 117
                  end
                else
                  k = v2.X - ctx.origin.X
                  v = v2.Z - ctx.origin.Z
                  if ctx.range * ctx.range < k * k + v * v then
                    _pc = 53
                  else
                    _pc = 95
                  end
                end
              else
                if _pc <= 95 then
                  if ctx.avoid and Atlas.Movement.MathHelper(v2, ctx.avoid) then
                    _pc = 53
                  else
                    _pc = 103
                  end
                else
                  v18 = "priotokenloot"
                  v12 = v2
                  v17 = v3
                  v13 = k2
                  _pc = 53
                end
              end
            else
              if _pc <= 120 then
                if _pc <= 117 then
                  if ctx.xflame and ctx.range then
                    _pc = 81
                  else
                    _pc = 95
                  end
                else
                  return true
                end
              else
                table.remove(_forStack)
                if p2 then
                  _pc = 44
                else
                  _pc = 24
                end
              end
            end
          end
        else
          if _pc <= 195 then
            if _pc <= 131 then
              if _pc <= 124 then
                if _pc <= 123 then
                  return true
                else
                  k = ctx.ignoreheight
                  if k or math.abs(v2.Y - Atlas.Player.HRP.Position.Y) < 6 then
                    _pc = 55
                  else
                    _pc = 53
                  end
                end
              else
                if _pc <= 129 then
                  if ctx.xflame and ctx.range then
                    _pc = 131
                  else
                    _pc = 157
                  end
                else
                  k = v3.X - ctx.origin.X
                  v = v3.Z - ctx.origin.Z
                  if ctx.range * ctx.range < k * k + v * v then
                    _pc = 216
                  else
                    _pc = 157
                  end
                end
              end
            else
              if _pc <= 161 then
                if _pc <= 157 then
                  if ctx.avoid and Atlas.Movement.MathHelper(v3, ctx.avoid) then
                    _pc = 216
                  else
                    _pc = 161
                  end
                else
                  v18 = "priotoken"
                  v12 = v3
                  v17 = v2
                  v13 = k3
                  _pc = 216
                end
              else
                k = v3.X - Atlas.Player.HRP.Position.X
                v = v3.Z - Atlas.Player.HRP.Position.Z
                v2 = k * k + v * v
                if v12 and v17 <= v2 then
                  _pc = 216
                else
                  _pc = 129
                end
              end
            end
          else
            if _pc <= 208 then
              if _pc <= 206 then
                if _pc <= 204 then
                  table.remove(_forStack)
                  if v12 then
                    _pc = 45
                  else
                    _pc = 54
                  end
                else
                  return true
                end
              else
                if ctx.cancelled2 then
                  _pc = 214
                else
                  _pc = 210
                end
              end
            else
              if _pc <= 214 then
                if _pc <= 210 then
                  k = ctx.ignoreheight
                  if k or math.abs(v3.Y - Atlas.Player.HRP.Position.Y) < 6 then
                    _pc = 195
                  else
                    _pc = 216
                  end
                else
                  return true
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k3 = _gv0
                  v3 = _gv1
                  _pc = 217
                else
                  _pc = 204
                end
              end
            end
          end
        end
      else
        if _pc <= 303 then
          if _pc <= 270 then
            if _pc <= 250 then
              if _pc <= 219 then
                if _pc <= 217 then
                  if ctx.cancelled then
                    _pc = 206
                  else
                    _pc = 208
                  end
                else
                  if ctx.cancelled then
                    _pc = 120
                  else
                    _pc = 34
                  end
                end
              else
                if _pc <= 221 then
                  k, v, v5 = pairs(v15.bufftoken)
                  v12 = nil
                  v17 = nil
                  v19 = nil
                  v18 = nil
                  v13 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v5))
                  _pc = 250
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 283
                  else
                    _pc = 386
                  end
                end
              end
            else
              if _pc <= 254 then
                if _pc <= 253 then
                  return true
                else
                  k2 = pos.X - Atlas.Player.HRP.Position.X
                  v2 = pos.Z - Atlas.Player.HRP.Position.Z
                  v21 = k2 * k2 + v2 * v2
                  k2 = not v12
                  if v12 then
                    _pc = 270
                  else
                    _pc = 285
                  end
                end
              else
                if v21 < v17 then
                  _pc = 275
                else
                  _pc = 250
                end
              end
            end
          else
            if _pc <= 283 then
              if _pc <= 275 then
                if _pc <= 272 then
                  if ctx.cancelled2 then
                    _pc = 253
                  else
                    _pc = 375
                  end
                else
                  k2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, v.Buff)
                  if k2 then
                    _pc = 319
                  else
                    _pc = 312
                  end
                end
              else
                if _pc <= 282 then
                  return true
                else
                  if ctx.cancelled then
                    _pc = 282
                  else
                    _pc = 272
                  end
                end
              end
            else
              if _pc <= 299 then
                if _pc <= 285 then
                  if k2 then
                    _pc = 275
                  else
                    _pc = 250
                  end
                else
                  k2 = 0
                  if 4 < v2 then
                    _pc = 250
                  else
                    _pc = 303
                  end
                end
              else
                if v12 and v19 <= k2 then
                  _pc = 250
                else
                  _pc = 329
                end
              end
            end
          end
        else
          if _pc <= 332 then
            if _pc <= 319 then
              if _pc <= 312 then
                if _pc <= 310 then
                  v2 = 0
                  if k2 then
                    _pc = 314
                  else
                    _pc = 299
                  end
                else
                  v2 = k2
                  if v2 then
                    _pc = 326
                  else
                    _pc = 310
                  end
                end
              else
                if _pc <= 314 then
                  k2 = v2 / k2.TimerDur
                  if k2 then
                    _pc = 373
                  else
                    _pc = 299
                  end
                else
                  v2 = k2.TimerDur - (os.time() - k2.TimerStart)
                  if v2 then
                    _pc = 326
                  else
                    _pc = 310
                  end
                end
              end
            else
              if _pc <= 329 then
                if _pc <= 326 then
                  if k2 then
                    _pc = 314
                  else
                    _pc = 299
                  end
                else
                  if ctx.xflame and ctx.range then
                    _pc = 332
                  else
                    _pc = 342
                  end
                end
              else
                v2 = pos.X - ctx.origin.X
                v8 = pos.Z - ctx.origin.Z
                if ctx.range * ctx.range < v2 * v2 + v8 * v8 then
                  _pc = 250
                else
                  _pc = 342
                end
              end
            end
          else
            if _pc <= 373 then
              if _pc <= 355 then
                if _pc <= 342 then
                  if ctx.avoid and Atlas.Movement.MathHelper(pos, ctx.avoid) then
                    _pc = 250
                  else
                    _pc = 355
                  end
                else
                  v18 = "bufftoken"
                  v12 = pos
                  v17 = v21
                  v19 = k2
                  v13 = k
                  _pc = 250
                end
              else
                if 4 < v2 then
                  _pc = 250
                else
                  _pc = 303
                end
              end
            else
              if _pc <= 386 then
                if _pc <= 375 then
                  pos = v.Position
                  k2 = ctx.ignoreheight
                  if k2 or math.abs(pos.Y - Atlas.Player.HRP.Position.Y) < 6 then
                    _pc = 254
                  else
                    _pc = 250
                  end
                else
                  table.remove(_forStack)
                  _pc = 10
                end
              else
                v15 = Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
                if not v15 then
                  return
                end
                v12 = k2
                v17 = nil
                v18 = nil
                if p2 then
                  _pc = 10
                else
                  _pc = 221
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("prioritytoken", v161, true, _R[5], { "ignoreprio" })

  -- === Task: clouds ===
  v161 = function(ctx)
    local v1, i, item, pos, v5, v6, v7, v9, v11, k, v, v24
    local v25
    local _forStack = {}
    local _pc = 176
    while _pc do
      if _pc <= 102 then
        if _pc <= 69 then
          if _pc <= 36 then
            if _pc <= 31 then
              if _pc <= 21 then
                return
              else
                return Atlas.Movement.MoveInField(true, ctx, v6, 8, i, v25, nil, nil, true, true)
              end
            else
              return true
            end
          else
            if _pc <= 65 then
              if _pc <= 62 then
                Atlas.TaskManager.tasks.clouds = nil
                return
              else
                table.remove(_forStack)
                i = Atlas.State.Trackers.cloud
                k, v, v24 = pairs(i)
                v7 = nil
                v6 = nil
                v9 = nil
                v25 = nil
                table.insert(_forStack, _prepGenIter(k, v, v24))
                _pc = 150
              end
            else
              if ctx.range then
                _pc = 79
              else
                _pc = 87
              end
            end
          end
        else
          if _pc <= 79 then
            if _pc <= 77 then
              if _pc <= 72 then
                v7 = true
                if v.Field ~= Atlas.State.CurrentField then
                  _pc = 150
                else
                  _pc = 122
                end
              else
                if ctx.cancelled2 then
                  _pc = 107
                else
                  _pc = 72
                end
              end
            else
              v1 = pos.X - ctx.origin.X
              item = pos.Z - ctx.origin.Z
              v7 = true
              if ctx.range * ctx.range < v1 * v1 + item * item then
                _pc = 150
              else
                _pc = 87
              end
            end
          else
            if _pc <= 96 then
              if _pc <= 87 then
                if ctx.avoid then
                  _pc = 96
                else
                  _pc = 102
                end
              else
                v7 = true
                if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                  _pc = 150
                else
                  _pc = 102
                end
              end
            else
              v6 = v.Plane
              v7 = true
              v9 = v11
              v25 = k
              _pc = 150
            end
          end
        end
      else
        if _pc <= 158 then
          if _pc <= 134 then
            if _pc <= 122 then
              if _pc <= 107 then
                return true
              else
                pos = v.Plane.Position
                v1 = pos.X - Atlas.Player.HRP.Position.X
                item = pos.Z - Atlas.Player.HRP.Position.Z
                v11 = v1 * v1 + item * item
                if v6 then
                  _pc = 134
                else
                  _pc = 69
                end
              end
            else
              v7 = true
              if v9 <= v11 then
                _pc = 150
              else
                _pc = 69
              end
            end
          else
            if _pc <= 150 then
              if _pc <= 146 then
                if ctx.cancelled then
                  _pc = 36
                else
                  _pc = 77
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 146
                else
                  _pc = 159
                end
              end
            else
              if v7 then
                _pc = 163
              else
                _pc = 62
              end
            end
          end
        else
          if _pc <= 164 then
            if _pc <= 163 then
              if _pc <= 159 then
                table.remove(_forStack)
                if v6 then
                  _pc = 31
                else
                  _pc = 158
                end
              else
                return
              end
            else
              v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, item)
              if v5 and os.time() - v5 < 6 then
                _pc = 21
              else
                _pc = 175
              end
            end
          else
            if _pc <= 175 then
              local _lf = _forStack[#_forStack]
              local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                i = _gv0
                item = _gv1
                _pc = 164
              else
                _pc = 65
              end
            else
              v1 = {}
              item = v1
              item[1] = "Cloud Boost"
              item[2] = "Cloud Boost+"
              do local _i, _s, _c = ipairs(v1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
              _pc = 175
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("clouds", v161, true, "clouds", { "loot" })

  -- === Task: blooms ===
  v158 = function(ctx)
    local k, v, v3, v4, v5, v7, pos, v11, v12, v13
    if not Atlas.Config.autofarm.blooms then
      if Atlas.Config.autoquest.enabled then
        if not Atlas.State.Quests.tasks.blooms then
          return
        end
      else
        return
      end
    end
    v5 = Atlas.Config.autofarm
    if v5.scorching and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura") or v5.pop and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura") then
      return
    elseif v5.gummy and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura") then
      return
    else
      v5 = Atlas.State.Trackers.bloom
      k, v, v3 = pairs(v5)
      v11 = nil
      v12 = nil
      for k, v in k, v, v3 do
        if ctx.cancelled then
          return true
        elseif ctx.cancelled2 then
          return true
        else
          pos = v.Position
          if v.Field then
            if v.Field == Atlas.State.CurrentField then
              v4 = pos.X - Atlas.Player.HRP.Position.X
              v7 = pos.Z - Atlas.Player.HRP.Position.Z
              v13 = v4 * v4 + v7 * v7
              if not (v11 and v12 <= v13) then
                if ctx.avoid then
                  if not Atlas.Movement.MathHelper(pos, ctx.avoid) then
                    v11 = pos
                    v12 = v13
                  end
                else
                  v11 = pos
                  v12 = v13
                end
              end
            end
          else
            v.Field = Atlas.Movement.RawHelper(pos)
            if v.Field then
              if v.Field == Atlas.State.CurrentField then
                v4 = pos.X - Atlas.Player.HRP.Position.X
                v7 = pos.Z - Atlas.Player.HRP.Position.Z
                v13 = v4 * v4 + v7 * v7
                if not (v11 and v12 <= v13) then
                  if ctx.avoid then
                    if not Atlas.Movement.MathHelper(pos, ctx.avoid) then
                      v11 = pos
                      v12 = v13
                    end
                  else
                    v11 = pos
                    v12 = v13
                  end
                end
              end
            else
              v5[k] = nil
            end
          end
        end
      end
      if v11 then
        ctx.origin = v11
        ctx.range = 25
        return
      else
        return
      end
    end
  end
  Atlas.TaskManager:Add("blooms", v158, true, "blooms", { "avoid", "loot", "range", "origin" })

  -- === Task: fuzzbombs ===
  v161 = function(ctx)
    local k, v, v4, v5, v6, pos, v8, v10, v11, v12, v33, v34
    local v36, v37, v38, v39
    local _forStack = {}
    local _pc = 85
    while _pc do
      if _pc <= 58 then
        if _pc <= 14 then
          if _pc <= 10 then
            if _pc <= 9 then
              if _pc <= 1 then
                if ctx.cancelled then
                  _pc = 82
                else
                  _pc = 10
                end
              else
                return true
              end
            else
              if ctx.cancelled2 then
                _pc = 9
              else
                _pc = 14
              end
            end
          else
            if _pc <= 12 then
              pos = v.Plane.Position
              v6 = pos.X - Atlas.Player.HRP.Position.X
              v8 = pos.Z - Atlas.Player.HRP.Position.Z
              v12 = v6 * v6 + v8 * v8
              if v36 then
                _pc = 58
              else
                _pc = 77
              end
            else
              v10 = true
              if v.Field ~= Atlas.State.CurrentField then
                _pc = 121
              else
                _pc = 12
              end
            end
          end
        else
          if _pc <= 36 then
            if _pc <= 32 then
              if _pc <= 25 then
                v10 = true
                if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                  _pc = 121
                else
                  _pc = 32
                end
              else
                v36 = v.Plane
                v10 = true
                v11 = v12
                v39 = k
                _pc = 121
              end
            else
              if ctx.avoid then
                _pc = 25
              else
                _pc = 32
              end
            end
          else
            if _pc <= 44 then
              v6 = pos.X - ctx.origin.X
              v8 = pos.Z - ctx.origin.Z
              v10 = true
              if ctx.range * ctx.range < v6 * v6 + v8 * v8 then
                _pc = 121
              else
                _pc = 36
              end
            else
              v10 = true
              if v11 <= v12 then
                _pc = 121
              else
                _pc = 77
              end
            end
          end
        end
      else
        if _pc <= 103 then
          if _pc <= 85 then
            if _pc <= 82 then
              if _pc <= 77 then
                if ctx.range then
                  _pc = 44
                else
                  _pc = 36
                end
              else
                return true
              end
            else
              v5 = Atlas.State.Trackers.fuzzbomb
              v37, v38, v39 = pairs(v5)
              v4 = v39
              v10 = v6
              v36 = nil
              v11 = v34
              v39 = v33
              table.insert(_forStack, _prepGenIter(v37, v38, v4))
              _pc = 121
            end
          else
            if _pc <= 97 then
              table.remove(_forStack)
              if v36 then
                _pc = 103
              else
                _pc = 146
              end
            else
              return Atlas.Movement.MoveInField(true, ctx, v36, 2, v5, v39, true, nil, true)
            end
          end
        else
          if _pc <= 145 then
            if _pc <= 121 then
              local _lf = _forStack[#_forStack]
              local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                k = _gv0
                v = _gv1
                _pc = 1
              else
                _pc = 97
              end
            else
              return
            end
          else
            if _pc <= 146 then
              if v10 then
                _pc = 145
              else
                _pc = 151
              end
            else
              Atlas.TaskManager.tasks.fuzzbombs = nil
              return
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("fuzzbombs", v161, true, "fuzzbombs", { "loot" })

  -- === Task: bubbles ===
  v161 = function(ctx)
    local k, v, v3, v4, v5, pos, v7, v11, v12, v37, v38, v39
    local v40
    local _forStack = {}
    local _pc = 54
    while _pc do
      if _pc <= 84 then
        if _pc <= 62 then
          if _pc <= 37 then
            if _pc <= 3 then
              if _pc <= 2 then
                return
              else
                if Atlas.Config.autofarm.pop then
                  _pc = 45
                else
                  _pc = 2
                end
              end
            else
              if _pc <= 21 then
                return
              else
                v4 = Atlas.State.Trackers.bubble
                v38, v39, v40 = pairs(v4)
                v3 = v40
                v37 = nil
                v11 = nil
                v40 = nil
                table.insert(_forStack, _prepGenIter(v38, v39, v3))
                _pc = 178
              end
            end
          else
            if _pc <= 54 then
              if _pc <= 45 then
                if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura") or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Tidal Surge") then
                  _pc = 37
                else
                  _pc = 21
                end
              else
                if Atlas.Config.autofarm.bubbles then
                  _pc = 37
                else
                  _pc = 3
                end
              end
            else
              table.remove(_forStack)
              if v37 then
                _pc = 107
              else
                _pc = 66
              end
            end
          end
        else
          if _pc <= 74 then
            if _pc <= 73 then
              if _pc <= 66 then
                return
              else
                return true
              end
            else
              if ctx.cancelled2 then
                _pc = 73
              else
                _pc = 84
              end
            end
          else
            if _pc <= 82 then
              if _pc <= 76 then
                if v.Field ~= Atlas.State.CurrentField then
                  _pc = 178
                else
                  _pc = 179
                end
              else
                if ctx.cancelled then
                  _pc = 87
                else
                  _pc = 74
                end
              end
            else
              pos = v.Position
              if v.Field then
                _pc = 76
              else
                _pc = 193
              end
            end
          end
        end
      else
        if _pc <= 157 then
          if _pc <= 136 then
            if _pc <= 107 then
              if _pc <= 87 then
                return true
              else
                return Atlas.Movement.MoveInField(true, ctx, v37, 8.5, v4, v40, true)
              end
            else
              v5 = pos.X - ctx.origin.X
              v7 = pos.Z - ctx.origin.Z
              if ctx.range * ctx.range < v5 * v5 + v7 * v7 then
                _pc = 178
              else
                _pc = 170
              end
            end
          else
            if _pc <= 149 then
              if _pc <= 143 then
                v37 = pos
                v11 = v12
                v40 = k
                _pc = 178
              else
                if Atlas.Movement.MathHelper(pos, ctx.avoid) then
                  _pc = 178
                else
                  _pc = 173
                end
              end
            else
              if ctx.range then
                _pc = 136
              else
                _pc = 170
              end
            end
          end
        else
          if _pc <= 178 then
            if _pc <= 173 then
              if _pc <= 170 then
                if ctx.avoid then
                  _pc = 149
                else
                  _pc = 143
                end
              else
                v37 = pos
                v11 = v12
                v40 = k
                _pc = 178
              end
            else
              local _lf = _forStack[#_forStack]
              local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                k = _gv0
                v = _gv1
                _pc = 82
              else
                _pc = 62
              end
            end
          else
            if _pc <= 189 then
              if _pc <= 179 then
                v5 = pos.X - Atlas.Player.HRP.Position.X
                v7 = pos.Z - Atlas.Player.HRP.Position.Z
                v12 = v5 * v5 + v7 * v7
                if v37 and v11 <= v12 then
                  _pc = 178
                else
                  _pc = 157
                end
              else
                v4[k] = nil
                _pc = 178
              end
            else
              v.Field = Atlas.Movement.RawHelper(pos)
              if v.Field then
                _pc = 76
              else
                _pc = 189
              end
            end
          end
        end
      end
    end
  end
  Atlas.TaskManager:Add("bubbles", v161, true, "bubbles", { "loot" })

  -- === Task: flames ===
  v161 = function(ctx)
    local k, v2, v3, k2, v7, v8, v9, v10, v11, i, v13, v16
    local v18, v20, v22, v23
    v11 = Atlas.Config.autofarm
    k2 = v11.flames
    if k2 then
      k2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Flame Heat")
    end
    v7 = nil
    v8 = nil
    if v11.scorching then
      k, v2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
      v7 = k
      v8 = v2
    end
    if not (v11.flames and k2 and 4 < os.time() - k2) then
      if v7 then
        if v11.scorchingscore ~= 0 and not (v8 < v11.scorchingscore) then
          return
        end
      else
        return
      end
    end
    v13 = {}
    v7 = Atlas.State.Trackers.flame
    v8 = Atlas.State.CurrentFieldSize.X * 0.5
    v16 = Atlas.State.CurrentFieldSize.Z * 0.5
    for k, v2 in pairs(v7) do
      if ctx.cancelled then
        return true
      elseif ctx.cancelled2 then
        return true
      elseif v2.Active then
        if v2.Field then
          if v2.Field == Atlas.State.CurrentField then
            if ctx.range then
              v9 = k.X - ctx.origin.X
              v10 = k.Z - ctx.origin.Z
              if not (ctx.range * ctx.range < v9 * v9 + v10 * v10) then
                v13[k] = true
              end
            else
              v13[k] = true
            end
          end
        else
          v2.Field = Atlas.Movement.RawHelper(k)
          if v2.Field then
            if v2.Field == Atlas.State.CurrentField then
              if ctx.range then
                v9 = k.X - ctx.origin.X
                v10 = k.Z - ctx.origin.Z
                if not (ctx.range * ctx.range < v9 * v9 + v10 * v10) then
                  v13[k] = true
                end
              else
                v13[k] = true
              end
            end
          else
            v7[k] = nil
          end
        end
      end
    end
    v18 = 0
    v20 = nil
    v3 = nil
    for v2 = Atlas.State.CurrentFieldPos.X - v8, Atlas.State.CurrentFieldPos.X + v8, 3 do
      for i = Atlas.State.CurrentFieldPos.Z - v16, Atlas.State.CurrentFieldPos.Z + v16, 3 do
        if ctx.cancelled then
          return true
        elseif ctx.cancelled2 then
          return true
        else
          k2, v7, v8 = pairs(v13)
          v22 = 0
          v23 = 0
          for k2 in k2, v7, v8 do
            k = k2.X - v2
            v9 = k2.Z - i
            k = k * k + v9 * v9
            if k <= 225 then
              v22 = v22 + 1
              v23 = v23 + k
            end
          end
          k2 = v22 > v18
          if k2 then
            k = ctx.avoid
            k2 = not k
            if k then
              if not Atlas.Movement.MathHelper(Vector3.new(v2, Atlas.Player.HRP.Position.Y, i), ctx.avoid) then
                v3 = Vector3.new(v2, 0, i)
                v18 = v22
                v20 = v23
              end
            elseif k2 then
              v3 = Vector3.new(v2, 0, i)
              v18 = v22
              v20 = v23
            end
          else
            k2 = v22 == v18
            if k2 then
              k2 = v22 > 0
              if k2 then
                k2 = v23 < v20
                if k2 then
                  k = ctx.avoid
                  k2 = not k
                  if k then
                    if not Atlas.Movement.MathHelper(Vector3.new(v2, Atlas.Player.HRP.Position.Y, i), ctx.avoid) then
                      v3 = Vector3.new(v2, 0, i)
                      v18 = v22
                      v20 = v23
                    end
                  elseif k2 then
                    v3 = Vector3.new(v2, 0, i)
                    v18 = v22
                    v20 = v23
                  end
                end
              end
            end
          end
        end
      end
    end
    if v3 then
      return Atlas.Movement.MoveInField(true, ctx, v3, 5)
    else
      return
    end
  end
  Atlas.TaskManager:Add("flames", v161, true, "flames", { "loot" })
  _R[144] = {
    check = function(p1, p2)
      local i, item, v5, v6, v7, v8
      v6 = p1.items
      if v6 then
        v7 = p2.X
        v8 = p2.Z
        for i, item in ipairs(v6) do
          v5 = v7 - item.x
          v6 = v8 - item.z
          if v5 * v5 + v6 * v6 < item.r then
            return true
          end
        end
        return
      else
        return true
      end
    end,
  }
  _R[6] = function(p1)
    local k, v, v4, v5, v6, v7
    k, v, v4 = ipairs(p1)
    v5 = nil
    for k, v in k, v, v4 do
      v6 = v.x - Atlas.Player.HRP.Position.X
      v7 = v.z - Atlas.Player.HRP.Position.Z
      v6 = v6 * v6 + v7 * v7
      if v5 then
        if v6 < v5 then
          v5 = v6
        end
      else
        v5 = v6
      end
    end
    return v5
  end
  _R[144].task = (function(_c1_1)
    return function(p1, p2)
      local v36
      if p2 then
        if Atlas.ThreadManager:Get("overlap") then
          if p2 then
            return
          end
        else
          v36 = function()
            local v1, v3, k, v, pos, k2, v9, v10, i, item, i2, item2
            local v18
            local _forStack = {}
            local _pc = 276
            while _pc do
              if _pc <= 146 then
                if _pc <= 63 then
                  if _pc <= 43 then
                    if _pc <= 35 then
                      if _pc <= 22 then
                        if _pc <= 16 then
                          do local _i, _s, _c = ipairs(v3); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 60
                        else
                          table.remove(_forStack)
                          _pc = 16
                        end
                      else
                        if _pc <= 27 then
                          table.insert(v3, { "mark", k2, v9 })
                          _pc = 53
                        else
                          v18 = {}
                          v3 = {}
                          if Atlas.Config.autofarm.balloons then
                            _pc = 54
                          else
                            _pc = 50
                          end
                        end
                      end
                    else
                      if _pc <= 38 then
                        if _pc <= 37 then
                          return
                        else
                          do local _i, _s, _c = pairs(Atlas.State.Trackers.mark); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 53
                        end
                      else
                        if task.wait(0.25) then
                          _pc = 47
                        else
                          _pc = 37
                        end
                      end
                    end
                  else
                    if _pc <= 54 then
                      if _pc <= 50 then
                        if _pc <= 47 then
                          if Atlas.TaskManager.status ~= "farm" then
                            _pc = 272
                          else
                            _pc = 35
                          end
                        else
                          if Atlas.Config.autofarm.marks then
                            _pc = 38
                          else
                            _pc = 16
                          end
                        end
                      else
                        if _pc <= 53 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k2 = _gv0
                            v9 = _gv1
                            _pc = 27
                          else
                            _pc = 22
                          end
                        else
                          do local _i, _s, _c = pairs(Atlas.State.Trackers.balloon); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 253
                        end
                      end
                    else
                      if _pc <= 61 then
                        if _pc <= 60 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i = _gv0
                            item = _gv1
                            _pc = 242
                          else
                            _pc = 237
                          end
                        else
                          v18 = k
                          if v18 then
                            _pc = 67
                          else
                            _pc = 63
                          end
                        end
                      else
                        v18 = nil
                        _pc = 67
                      end
                    end
                  end
                else
                  if _pc <= 89 then
                    if _pc <= 73 then
                      if _pc <= 67 then
                        if _pc <= 66 then
                          if v18 then
                            _pc = 67
                          else
                            _pc = 63
                          end
                        else
                          v1.items = v18
                          _pc = 43
                        end
                      else
                        if _pc <= 71 then
                          k2 = 10
                          _pc = 279
                        else
                          v1.Field = Atlas.Movement.RawHelper(pos)
                          if v1.Field then
                            _pc = 172
                          else
                            _pc = 79
                          end
                        end
                      end
                    else
                      if _pc <= 87 then
                        if _pc <= 79 then
                          Atlas.State.Trackers[item[1]][item[2]] = nil
                          _pc = 60
                        else
                          if i ~= i2 then
                            _pc = 192
                          else
                            _pc = 179
                          end
                        end
                      else
                        if #k ~= #v18 or not (_c1_1(k) < _c1_1(v18)) then
                          _pc = 60
                        else
                          _pc = 181
                        end
                      end
                    end
                  else
                    if _pc <= 111 then
                      if _pc <= 100 then
                        if _pc <= 95 then
                          v10 = v1[1] == "balloon"
                          if v10 then
                            _pc = 156
                          else
                            _pc = 153
                          end
                        else
                          v.Field = Atlas.Movement.RawHelper(v9)
                          if v.Field then
                            _pc = 105
                          else
                            _pc = 146
                          end
                        end
                      else
                        if _pc <= 105 then
                          if v.Field ~= Atlas.State.CurrentField then
                            _pc = 179
                          else
                            _pc = 113
                          end
                        else
                          if v.Field then
                            _pc = 105
                          else
                            _pc = 100
                          end
                        end
                      end
                    else
                      if _pc <= 134 then
                        if _pc <= 113 then
                          v1 = pos.X - v9.X
                          v = pos.Z - v9.Z
                          v1 = v1 * v1 + v * v
                          v = k2 + v10
                          if v1 < v * v then
                            _pc = 134
                          else
                            _pc = 179
                          end
                        else
                          table.insert(k, { x = v9.X, z = v9.Z, r = v10 * v10 })
                          _pc = 179
                        end
                      else
                        Atlas.State.Trackers[v1[1]][v1[2]] = nil
                        _pc = 179
                      end
                    end
                  end
                end
              else
                if _pc <= 227 then
                  if _pc <= 181 then
                    if _pc <= 172 then
                      if _pc <= 156 then
                        if _pc <= 153 then
                          v10 = v.Radius
                          _pc = 111
                        else
                          v10 = 10
                          _pc = 277
                        end
                      else
                        if _pc <= 158 then
                          v9 = v.Body.Position
                          _pc = 278
                        else
                          if v1.Field ~= Atlas.State.CurrentField then
                            _pc = 60
                          else
                            _pc = 185
                          end
                        end
                      end
                    else
                      if _pc <= 179 then
                        if _pc <= 176 then
                          v9 = v.Position
                          _pc = 95
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i2 = _gv0
                            item2 = _gv1
                            _pc = 87
                          else
                            _pc = 187
                          end
                        end
                      else
                        v18 = k
                        _pc = 60
                      end
                    end
                  else
                    if _pc <= 210 then
                      if _pc <= 187 then
                        if _pc <= 185 then
                          k = {
                            { x = pos.X, z = pos.Z, r = k2 * k2 },
                          }
                          do local _i, _s, _c = ipairs(v3); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 179
                        else
                          table.remove(_forStack)
                          if #v18 < #k then
                            _pc = 210
                          else
                            _pc = 89
                          end
                        end
                      else
                        if _pc <= 192 then
                          v1 = v3[i2]
                          v = v1[3]
                          v9 = v1[1] == "balloon"
                          if v9 then
                            _pc = 158
                          else
                            _pc = 176
                          end
                        else
                          v18 = k
                          _pc = 60
                        end
                      end
                    else
                      if _pc <= 224 then
                        if _pc <= 220 then
                          if v1.Field then
                            _pc = 172
                          else
                            _pc = 73
                          end
                        else
                          k2 = v1.Radius
                          _pc = 220
                        end
                      else
                        k2 = item[1] == "balloon"
                        if k2 then
                          _pc = 71
                        else
                          _pc = 224
                        end
                      end
                    end
                  end
                else
                  if _pc <= 269 then
                    if _pc <= 250 then
                      if _pc <= 237 then
                        if _pc <= 233 then
                          pos = v1.Body.Position
                          _pc = 280
                        else
                          table.remove(_forStack)
                          v1 = p1
                          k = #v18 > 0
                          if k then
                            _pc = 66
                          else
                            _pc = 61
                          end
                        end
                      else
                        if _pc <= 242 then
                          v1 = item[3]
                          pos = item[1] == "balloon"
                          if pos then
                            _pc = 233
                          else
                            _pc = 250
                          end
                        else
                          pos = v1.Position
                          _pc = 227
                        end
                      end
                    else
                      if _pc <= 261 then
                        if _pc <= 253 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k = _gv0
                            v = _gv1
                            _pc = 261
                          else
                            _pc = 269
                          end
                        else
                          table.insert(v3, { "balloon", k, v })
                          _pc = 253
                        end
                      else
                        table.remove(_forStack)
                        _pc = 50
                      end
                    end
                  else
                    if _pc <= 277 then
                      if _pc <= 276 then
                        if _pc <= 272 then
                          p1.items = nil
                          _pc = 43
                        else
                          _pc = 43
                        end
                      else
                        if v10 then
                          _pc = 111
                        else
                          _pc = 153
                        end
                      end
                    else
                      if _pc <= 279 then
                        if _pc <= 278 then
                          if v9 then
                            _pc = 95
                          else
                            _pc = 176
                          end
                        else
                          if k2 then
                            _pc = 220
                          else
                            _pc = 224
                          end
                        end
                      else
                        if pos then
                          _pc = 227
                        else
                          _pc = 250
                        end
                      end
                    end
                  end
                end
              end
            end
          end
          Atlas.ThreadManager:Add("overlap", v36)
          return
        end
      end
      if Atlas.Config.autofarm.balloons or Atlas.Config.autofarm.marks then
        return
      else
        Atlas.ThreadManager:Cancel("overlap")
        return
      end
    end
  end)(_R[6])

  -- === Task: token ===
  task_Token = (function(_c1_1)
    return function(ctx)
      local k, v, v5, v6, k2, v2, v10, v12, v13, v14, v15, v16
      local v17, k3, v3, v33, k4, v4, i, item, k5, v7, k6, v8
      local v46, k7, v9, k8, v11, i2, item2, k9, v57
      local _forStack = {}
      local _pc = 1215
      while _pc do
        if _pc <= 616 then
          if _pc <= 308 then
            if _pc <= 147 then
              if _pc <= 94 then
                if _pc <= 48 then
                  if _pc <= 41 then
                    if _pc <= 39 then
                      if _pc <= 23 then
                        return
                      else
                        if ctx.range then
                          _pc = 62
                        else
                          _pc = 356
                        end
                      end
                    else
                      table.remove(_forStack)
                      _pc = 308
                    end
                  else
                    if _pc <= 46 then
                      if _pc <= 45 then
                        if k2 then
                          _pc = 396
                        else
                          _pc = 312
                        end
                      else
                        k2 = ctx.loot
                        _pc = 1255
                      end
                    else
                      if ctx.cancelled then
                        _pc = 414
                      else
                        _pc = 173
                      end
                    end
                  end
                else
                  if _pc <= 59 then
                    if _pc <= 58 then
                      if _pc <= 50 then
                        return true
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i = _gv0
                          item = _gv1
                          _pc = 324
                        else
                          _pc = 41
                        end
                      end
                    else
                      table.remove(_forStack)
                      if v12 then
                        _pc = 1199
                      else
                        _pc = 23
                      end
                    end
                  else
                    if _pc <= 78 then
                      if _pc <= 62 then
                        v6 = v4.X - ctx.origin.X
                        k2 = v4.Z - ctx.origin.Z
                        if ctx.range * ctx.range < v6 * v6 + k2 * k2 then
                          _pc = 394
                        else
                          _pc = 356
                        end
                      else
                        v6 = v57.X - Atlas.Player.HRP.Position.X
                        k2 = v57.Z - Atlas.Player.HRP.Position.Z
                        v2 = v6 * v6 + k2 * k2
                        if v12 and v14 <= v2 then
                          _pc = 175
                        else
                          _pc = 105
                        end
                      end
                    else
                      v6 = ctx.avoid
                      if v6 then
                        _pc = 107
                      else
                        _pc = 114
                      end
                    end
                  end
                end
              else
                if _pc <= 122 then
                  if _pc <= 114 then
                    if _pc <= 107 then
                      if _pc <= 105 then
                        if ctx.range then
                          _pc = 147
                        else
                          _pc = 94
                        end
                      else
                        v6 = Atlas.Movement.MathHelper(v57, ctx.avoid)
                        _pc = 114
                      end
                    else
                      k2 = not v6
                      if v6 then
                        _pc = 144
                      else
                        _pc = 120
                      end
                    end
                  else
                    if _pc <= 120 then
                      if _pc <= 116 then
                        k2 = ctx.loot
                        _pc = 1254
                      else
                        k2 = ctx.avoid
                        if k2 then
                          _pc = 139
                        else
                          _pc = 116
                        end
                      end
                    else
                      if k2 then
                        _pc = 139
                      else
                        _pc = 124
                      end
                    end
                  end
                else
                  if _pc <= 135 then
                    if _pc <= 131 then
                      if _pc <= 124 then
                        if _c1_1:check(v57) then
                          _pc = 139
                        else
                          _pc = 175
                        end
                      else
                        v6 = Atlas.Config.autofarm.balloons
                        k2 = not v6
                        if v6 then
                          _pc = 122
                        else
                          _pc = 135
                        end
                      end
                    else
                      k2 = not Atlas.Config.autofarm.marks
                      if k2 then
                        _pc = 139
                      else
                        _pc = 124
                      end
                    end
                  else
                    if _pc <= 144 then
                      if _pc <= 139 then
                        v16 = "bufftoken"
                        v12 = v57
                        v14 = v2
                        v15 = v
                        v13 = k3
                        _pc = 175
                      else
                        if k2 then
                          _pc = 139
                        else
                          _pc = 175
                        end
                      end
                    else
                      v6 = v57.X - ctx.origin.X
                      k2 = v57.Z - ctx.origin.Z
                      if ctx.range * ctx.range < v6 * v6 + k2 * k2 then
                        _pc = 175
                      else
                        _pc = 94
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 229 then
                if _pc <= 183 then
                  if _pc <= 175 then
                    if _pc <= 173 then
                      if _pc <= 170 then
                        if ctx.cancelled then
                          _pc = 521
                        else
                          _pc = 507
                        end
                      else
                        if ctx.cancelled2 then
                          _pc = 413
                        else
                          _pc = 392
                        end
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k3 = _gv0
                        v3 = _gv1
                        _pc = 403
                      else
                        _pc = 372
                      end
                    end
                  else
                    if _pc <= 179 then
                      if _pc <= 176 then
                        table.remove(_forStack)
                        _pc = 415
                      else
                        if not Atlas.Config.autofarm.ignorehoney then
                          _pc = 346
                        else
                          _pc = 415
                        end
                      end
                    else
                      v6 = Atlas.Movement.MathHelper(v4, ctx.avoid)
                      _pc = 339
                    end
                  end
                else
                  if _pc <= 201 then
                    if _pc <= 192 then
                      if _pc <= 190 then
                        table.remove(_forStack)
                        _pc = 58
                      else
                        v6 = v7.X - Atlas.Player.HRP.Position.X
                        k2 = v7.Z - Atlas.Player.HRP.Position.Z
                        v10 = v6 * v6 + k2 * k2
                        if v12 and v14 <= v10 then
                          _pc = 277
                        else
                          _pc = 246
                        end
                      end
                    else
                      v6 = ctx.ignoreheight
                      if v6 or math.abs(v7.Y - Atlas.Player.HRP.Position.Y) < 6 then
                        _pc = 192
                      else
                        _pc = 277
                      end
                    end
                  else
                    if _pc <= 209 then
                      if _pc <= 204 then
                        v12 = v7
                        v14 = v10
                        v15 = v
                        v16 = item
                        v13 = k5
                        _pc = 277
                      else
                        v6 = v7.X - ctx.origin.X
                        k2 = v7.Z - ctx.origin.Z
                        if ctx.range * ctx.range < v6 * v6 + k2 * k2 then
                          _pc = 277
                        else
                          _pc = 229
                        end
                      end
                    else
                      if ctx.avoid then
                        _pc = 248
                      else
                        _pc = 232
                      end
                    end
                  end
                end
              else
                if _pc <= 272 then
                  if _pc <= 248 then
                    if _pc <= 246 then
                      if _pc <= 232 then
                        v12 = v7
                        v14 = v10
                        v15 = v
                        v16 = item
                        v13 = k5
                        _pc = 277
                      else
                        if ctx.range then
                          _pc = 209
                        else
                          _pc = 229
                        end
                      end
                    else
                      if Atlas.Movement.MathHelper(v7, ctx.avoid) then
                        _pc = 277
                      else
                        _pc = 204
                      end
                    end
                  else
                    if _pc <= 269 then
                      if _pc <= 268 then
                        return true
                      else
                        if ctx.cancelled2 then
                          _pc = 268
                        else
                          _pc = 201
                        end
                      end
                    else
                      if ctx.cancelled then
                        _pc = 276
                      else
                        _pc = 269
                      end
                    end
                  end
                else
                  if _pc <= 280 then
                    if _pc <= 277 then
                      if _pc <= 276 then
                        return true
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k5 = _gv0
                          v7 = _gv1
                          _pc = 272
                        else
                          _pc = 190
                        end
                      end
                    else
                      if ctx.cancelled2 then
                        _pc = 310
                      else
                        _pc = 367
                      end
                    end
                  else
                    if _pc <= 301 then
                      if _pc <= 282 then
                        v6 = {}
                        item = v6
                        item[1] = "priotoken"
                        item[2] = "priotokenloot"
                        item[3] = "tokenlink"
                        do local _i, _s, _c = ipairs(v6); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 58
                      else
                        table.remove(_forStack)
                        if ctx.ignoreprio then
                          _pc = 282
                        else
                          _pc = 308
                        end
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 401
                      else
                        _pc = 59
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc <= 415 then
              if _pc <= 367 then
                if _pc <= 331 then
                  if _pc <= 320 then
                    if _pc <= 312 then
                      if _pc <= 310 then
                        return true
                      else
                        if _c1_1:check(v4) then
                          _pc = 396
                        else
                          _pc = 394
                        end
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v2 = _gv1
                        _pc = 170
                      else
                        _pc = 176
                      end
                    end
                  else
                    if _pc <= 330 then
                      if _pc <= 324 then
                        do local _i, _s, _c = pairs(v[item]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 277
                      else
                        if k2 then
                          _pc = 396
                        else
                          _pc = 394
                        end
                      end
                    else
                      k2 = not Atlas.Config.autofarm.marks
                      if k2 then
                        _pc = 396
                      else
                        _pc = 312
                      end
                    end
                  end
                else
                  if _pc <= 346 then
                    if _pc <= 339 then
                      if _pc <= 335 then
                        v6 = Atlas.Config.autofarm.balloons
                        k2 = not v6
                        if v6 then
                          _pc = 45
                        else
                          _pc = 331
                        end
                      else
                        k2 = not v6
                        if v6 then
                          _pc = 330
                        else
                          _pc = 351
                        end
                      end
                    else
                      do local _i, _s, _c = pairs(v.treattoken); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 320
                    end
                  else
                    if _pc <= 356 then
                      if _pc <= 351 then
                        k2 = ctx.avoid
                        if k2 then
                          _pc = 396
                        else
                          _pc = 46
                        end
                      else
                        v6 = ctx.avoid
                        if v6 then
                          _pc = 183
                        else
                          _pc = 339
                        end
                      end
                    else
                      v57 = v3.Position
                      v6 = ctx.ignoreheight
                      if v6 or math.abs(v57.Y - Atlas.Player.HRP.Position.Y) < 6 then
                        _pc = 78
                      else
                        _pc = 175
                      end
                    end
                  end
                end
              else
                if _pc <= 396 then
                  if _pc <= 392 then
                    if _pc <= 387 then
                      if _pc <= 372 then
                        table.remove(_forStack)
                        do local _i, _s, _c = pairs(v.token); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 394
                      else
                        k2 = ctx.loot
                        v6 = not k2
                        if k2 then
                          _pc = 395
                        else
                          _pc = 179
                        end
                      end
                    else
                      v6 = ctx.ignoreheight
                      if v6 or math.abs(v4.Y - Atlas.Player.HRP.Position.Y) < 6 then
                        _pc = 406
                      else
                        _pc = 394
                      end
                    end
                  else
                    if _pc <= 395 then
                      if _pc <= 394 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k4 = _gv0
                          v4 = _gv1
                          _pc = 48
                        else
                          _pc = 301
                        end
                      else
                        if v6 then
                          _pc = 346
                        else
                          _pc = 415
                        end
                      end
                    else
                      v16 = "token"
                      v12 = v4
                      v14 = v2
                      v15 = v
                      v13 = k4
                      _pc = 394
                    end
                  end
                else
                  if _pc <= 406 then
                    if _pc <= 403 then
                      if _pc <= 401 then
                        v6 = ctx.loot2
                        if v6 then
                          _pc = 346
                        else
                          _pc = 387
                        end
                      else
                        if ctx.cancelled then
                          _pc = 50
                        else
                          _pc = 280
                        end
                      end
                    else
                      v6 = v4.X - Atlas.Player.HRP.Position.X
                      k2 = v4.Z - Atlas.Player.HRP.Position.Z
                      v2 = v6 * v6 + k2 * k2
                      if v12 and v14 <= v2 then
                        _pc = 394
                      else
                        _pc = 39
                      end
                    end
                  else
                    if _pc <= 414 then
                      if _pc <= 413 then
                        return true
                      else
                        return true
                      end
                    else
                      do local _i, _s, _c = pairs(v.bufftoken); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 175
                    end
                  end
                end
              end
            else
              if _pc <= 487 then
                if _pc <= 460 then
                  if _pc <= 439 then
                    if _pc <= 426 then
                      if _pc <= 420 then
                        v6 = ctx.ignoreheight
                        if v6 or math.abs(v2.Y - Atlas.Player.HRP.Position.Y) < 6 then
                          _pc = 426
                        else
                          _pc = 320
                        end
                      else
                        v6 = v2.X - Atlas.Player.HRP.Position.X
                        v10 = v2.Z - Atlas.Player.HRP.Position.Z
                        v17 = v6 * v6 + v10 * v10
                        if v12 and v14 <= v17 then
                          _pc = 320
                        else
                          _pc = 458
                        end
                      end
                    else
                      v6 = Atlas.Movement.MathHelper(v2, ctx.avoid)
                      _pc = 498
                    end
                  else
                    if _pc <= 458 then
                      if _pc <= 446 then
                        v6 = v2.X - ctx.origin.X
                        v10 = v2.Z - ctx.origin.Z
                        if ctx.range * ctx.range < v6 * v6 + v10 * v10 then
                          _pc = 320
                        else
                          _pc = 460
                        end
                      else
                        if ctx.range then
                          _pc = 446
                        else
                          _pc = 460
                        end
                      end
                    else
                      v6 = ctx.avoid
                      if v6 then
                        _pc = 439
                      else
                        _pc = 498
                      end
                    end
                  end
                else
                  if _pc <= 471 then
                    if _pc <= 467 then
                      if _pc <= 462 then
                        v16 = "treattoken"
                        v12 = v2
                        v14 = v17
                        v15 = v
                        v13 = k2
                        _pc = 320
                      else
                        v6 = Atlas.Config.autofarm.balloons
                        v10 = not v6
                        if v6 then
                          _pc = 487
                        else
                          _pc = 471
                        end
                      end
                    else
                      v10 = not Atlas.Config.autofarm.marks
                      if v10 then
                        _pc = 462
                      else
                        _pc = 478
                      end
                    end
                  else
                    if _pc <= 485 then
                      if _pc <= 478 then
                        if _c1_1:check(v2) then
                          _pc = 462
                        else
                          _pc = 320
                        end
                      else
                        v10 = ctx.avoid
                        _pc = 1256
                      end
                    else
                      if v10 then
                        _pc = 462
                      else
                        _pc = 478
                      end
                    end
                  end
                end
              else
                if _pc <= 521 then
                  if _pc <= 498 then
                    if _pc <= 490 then
                      if _pc <= 488 then
                        if v10 then
                          _pc = 462
                        else
                          _pc = 320
                        end
                      else
                        v10 = ctx.loot
                        if v10 then
                          _pc = 462
                        else
                          _pc = 485
                        end
                      end
                    else
                      v10 = not v6
                      if v6 then
                        _pc = 488
                      else
                        _pc = 490
                      end
                    end
                  else
                    if _pc <= 513 then
                      if _pc <= 507 then
                        if ctx.cancelled2 then
                          _pc = 513
                        else
                          _pc = 420
                        end
                      else
                        return true
                      end
                    else
                      return true
                    end
                  end
                else
                  if _pc <= 591 then
                    if _pc <= 583 then
                      if _pc <= 534 then
                        k, v, v5 = pairs(Atlas.State.Trackers.field)
                        v12 = nil
                        v14 = nil
                        v15 = nil
                        v16 = nil
                        v13 = nil
                        table.insert(_forStack, _prepGenIter(k, v, v5))
                        _pc = 308
                      else
                        return true
                      end
                    else
                      if ctx.cancelled then
                        _pc = 583
                      else
                        _pc = 616
                      end
                    end
                  else
                    if _pc <= 593 then
                      k = v57.X - Atlas.Player.HRP.Position.X
                      v = v57.Z - Atlas.Player.HRP.Position.Z
                      v5 = k * k + v * v
                      if v12 and v2 <= v5 then
                        _pc = 699
                      else
                        _pc = 619
                      end
                    else
                      if ctx.cancelled2 then
                        _pc = 700
                      else
                        _pc = 711
                      end
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 926 then
            if _pc <= 775 then
              if _pc <= 671 then
                if _pc <= 633 then
                  if _pc <= 628 then
                    if _pc <= 624 then
                      if _pc <= 619 then
                        if ctx.range then
                          _pc = 660
                        else
                          _pc = 671
                        end
                      else
                        v = not k
                        if k then
                          _pc = 631
                        else
                          _pc = 628
                        end
                      end
                    else
                      v = ctx.avoid
                      if v then
                        _pc = 641
                      else
                        _pc = 639
                      end
                    end
                  else
                    if _pc <= 631 then
                      if _pc <= 630 then
                        if v then
                          _pc = 641
                        else
                          _pc = 646
                        end
                      else
                        if v then
                          _pc = 641
                        else
                          _pc = 699
                        end
                      end
                    else
                      k = Atlas.Config.autofarm.balloons
                      v = not k
                      if k then
                        _pc = 630
                      else
                        _pc = 654
                      end
                    end
                  end
                else
                  if _pc <= 646 then
                    if _pc <= 641 then
                      if _pc <= 639 then
                        v = ctx.loot
                        _pc = 1257
                      else
                        v16 = "bufftoken"
                        v12 = v57
                        v2 = v5
                        v13 = k7
                        _pc = 699
                      end
                    else
                      if _c1_1:check(v57) then
                        _pc = 641
                      else
                        _pc = 699
                      end
                    end
                  else
                    if _pc <= 660 then
                      if _pc <= 654 then
                        v = not Atlas.Config.autofarm.marks
                        if v then
                          _pc = 641
                        else
                          _pc = 646
                        end
                      else
                        k = v57.X - ctx.origin.X
                        v = v57.Z - ctx.origin.Z
                        if ctx.range * ctx.range < k * k + v * v then
                          _pc = 699
                        else
                          _pc = 671
                        end
                      end
                    else
                      k = ctx.avoid
                      if k then
                        _pc = 684
                      else
                        _pc = 624
                      end
                    end
                  end
                end
              else
                if _pc <= 724 then
                  if _pc <= 699 then
                    if _pc <= 691 then
                      if _pc <= 684 then
                        k = Atlas.Movement.MathHelper(v57, ctx.avoid)
                        _pc = 624
                      else
                        table.remove(_forStack)
                        do local _i, _s, _c = pairs(v15.token); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 790
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k7 = _gv0
                        v9 = _gv1
                        _pc = 591
                      else
                        _pc = 691
                      end
                    end
                  else
                    if _pc <= 711 then
                      if _pc <= 700 then
                        return true
                      else
                        v57 = v9.Position
                        k = ctx.ignoreheight
                        if k or math.abs(v57.Y - Atlas.Player.HRP.Position.Y) < 6 then
                          _pc = 593
                        else
                          _pc = 699
                        end
                      end
                    else
                      _pc = 1185
                    end
                  end
                else
                  if _pc <= 743 then
                    if _pc <= 732 then
                      if _pc <= 729 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k6 = _gv0
                          v8 = _gv1
                          _pc = 809
                        else
                          _pc = 897
                        end
                      else
                        return true
                      end
                    else
                      k = ctx.ignoreheight
                      if k or math.abs(v8.Y - Atlas.Player.HRP.Position.Y) < 6 then
                        _pc = 1085
                      else
                        _pc = 729
                      end
                    end
                  else
                    if _pc <= 767 then
                      if _pc <= 749 then
                        k = ctx.ignoreheight
                        if k or math.abs(v11.Y - Atlas.Player.HRP.Position.Y) < 6 then
                          _pc = 775
                        else
                          _pc = 790
                        end
                      else
                        if ctx.range then
                          _pc = 866
                        else
                          _pc = 1185
                        end
                      end
                    else
                      k = v11.X - Atlas.Player.HRP.Position.X
                      v = v11.Z - Atlas.Player.HRP.Position.Z
                      v5 = k * k + v * v
                      if v12 and v2 <= v5 then
                        _pc = 790
                      else
                        _pc = 767
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 828 then
                if _pc <= 802 then
                  if _pc <= 790 then
                    if _pc <= 784 then
                      if _pc <= 783 then
                        if v then
                          _pc = 908
                        else
                          _pc = 790
                        end
                      else
                        return true
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k8 = _gv0
                        v11 = _gv1
                        _pc = 873
                      else
                        _pc = 832
                      end
                    end
                  else
                    if _pc <= 797 then
                      if _pc <= 795 then
                        if ctx.cancelled2 then
                          _pc = 807
                        else
                          _pc = 743
                        end
                      else
                        v = ctx.loot
                        _pc = 1258
                      end
                    else
                      v16 = v3
                      v13 = k3
                      v12 = v17
                      v2 = v33
                      if v then
                        _pc = 1181
                      else
                        _pc = 814
                      end
                    end
                  end
                else
                  if _pc <= 809 then
                    if _pc <= 808 then
                      if _pc <= 807 then
                        return true
                      else
                        if v then
                          _pc = 908
                        else
                          _pc = 817
                        end
                      end
                    else
                      if ctx.cancelled then
                        _pc = 884
                      else
                        _pc = 795
                      end
                    end
                  else
                    if _pc <= 817 then
                      if _pc <= 814 then
                        _pc = 846
                      else
                        v = _c1_1:check(v11)
                        _pc = 877
                      end
                    else
                      k = ctx.loot
                      v = not k
                      if k then
                        _pc = 802
                      else
                        _pc = 1049
                      end
                    end
                  end
                end
              else
                if _pc <= 873 then
                  if _pc <= 842 then
                    if _pc <= 837 then
                      if _pc <= 832 then
                        table.remove(_forStack)
                        if ctx.ignoreprio then
                          _pc = 1023
                        else
                          _pc = 1034
                        end
                      else
                        v = not k
                        if k then
                          _pc = 783
                        else
                          _pc = 842
                        end
                      end
                    else
                      v = ctx.avoid
                      if v then
                        _pc = 908
                      else
                        _pc = 797
                      end
                    end
                  else
                    if _pc <= 866 then
                      if _pc <= 846 then
                        do local _i, _s, _c = pairs(v15.bufftoken); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 699
                      else
                        k = v11.X - ctx.origin.X
                        v = v11.Z - ctx.origin.Z
                        if ctx.range * ctx.range < k * k + v * v then
                          _pc = 790
                        else
                          _pc = 724
                        end
                      end
                    else
                      if ctx.cancelled then
                        _pc = 732
                      else
                        _pc = 1081
                      end
                    end
                  end
                else
                  if _pc <= 885 then
                    if _pc <= 884 then
                      if _pc <= 877 then
                        if v then
                          _pc = 908
                        else
                          _pc = 790
                        end
                      else
                        return true
                      end
                    else
                      k = Atlas.Config.autofarm.balloons
                      v = not k
                      if k then
                        _pc = 808
                      else
                        _pc = 1035
                      end
                    end
                  else
                    if _pc <= 908 then
                      if _pc <= 897 then
                        table.remove(_forStack)
                        _pc = 846
                      else
                        v16 = "token"
                        v12 = v11
                        v2 = v5
                        v13 = k8
                        _pc = 790
                      end
                    else
                      return true
                    end
                  end
                end
              end
            end
          else
            if _pc <= 1098 then
              if _pc <= 1009 then
                if _pc <= 955 then
                  if _pc <= 932 then
                    if _pc <= 929 then
                      if _pc <= 927 then
                        table.remove(_forStack)
                        _pc = 1033
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k9 = _gv0
                          v57 = _gv1
                          _pc = 1012
                        else
                          _pc = 927
                        end
                      end
                    else
                      if Atlas.Movement.MathHelper(v57, ctx.avoid) then
                        _pc = 929
                      else
                        _pc = 957
                      end
                    end
                  else
                    if _pc <= 951 then
                      if _pc <= 946 then
                        v12 = v57
                        v2 = k2
                        v16 = item2
                        v13 = k9
                        _pc = 929
                      else
                        if ctx.range then
                          _pc = 962
                        else
                          _pc = 955
                        end
                      end
                    else
                      if ctx.avoid then
                        _pc = 932
                      else
                        _pc = 946
                      end
                    end
                  end
                else
                  if _pc <= 985 then
                    if _pc <= 962 then
                      if _pc <= 957 then
                        v12 = v57
                        v2 = k2
                        v16 = item2
                        v13 = k9
                        _pc = 929
                      else
                        k = v57.X - ctx.origin.X
                        v = v57.Z - ctx.origin.Z
                        if ctx.range * ctx.range < k * k + v * v then
                          _pc = 929
                        else
                          _pc = 955
                        end
                      end
                    else
                      return true
                    end
                  else
                    if _pc <= 1003 then
                      if _pc <= 995 then
                        k = v57.X - Atlas.Player.HRP.Position.X
                        v = v57.Z - Atlas.Player.HRP.Position.Z
                        k2 = k * k + v * v
                        if v12 and v2 <= k2 then
                          _pc = 929
                        else
                          _pc = 951
                        end
                      else
                        k = ctx.ignoreheight
                        if k or math.abs(v57.Y - Atlas.Player.HRP.Position.Y) < 6 then
                          _pc = 995
                        else
                          _pc = 929
                        end
                      end
                    else
                      if ctx.cancelled2 then
                        _pc = 985
                      else
                        _pc = 1003
                      end
                    end
                  end
                end
              else
                if _pc <= 1034 then
                  if _pc <= 1016 then
                    if _pc <= 1014 then
                      if _pc <= 1012 then
                        if ctx.cancelled then
                          _pc = 926
                        else
                          _pc = 1009
                        end
                      else
                        table.remove(_forStack)
                        if v12 then
                          _pc = 1199
                        else
                          _pc = 23
                        end
                      end
                    else
                      do local _i, _s, _c = pairs(v15[item2]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 929
                    end
                  else
                    if _pc <= 1033 then
                      if _pc <= 1023 then
                        k = {}
                        item2 = k
                        item2[1] = "priotoken"
                        item2[2] = "priotokenloot"
                        item2[3] = "tokenlink"
                        do local _i, _s, _c = ipairs(k); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 1033
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i2 = _gv0
                          item2 = _gv1
                          _pc = 1016
                        else
                          _pc = 1014
                        end
                      end
                    else
                      if v12 then
                        _pc = 1199
                      else
                        _pc = 23
                      end
                    end
                  end
                else
                  if _pc <= 1061 then
                    if _pc <= 1049 then
                      if _pc <= 1035 then
                        v = not Atlas.Config.autofarm.marks
                        if v then
                          _pc = 908
                        else
                          _pc = 817
                        end
                      else
                        v = not Atlas.Config.autofarm.ignorehoney
                        _pc = 802
                      end
                    else
                      k = Atlas.Movement.MathHelper(v11, ctx.avoid)
                      _pc = 837
                    end
                  else
                    if _pc <= 1085 then
                      if _pc <= 1081 then
                        if ctx.cancelled2 then
                          _pc = 784
                        else
                          _pc = 749
                        end
                      else
                        k = v8.X - Atlas.Player.HRP.Position.X
                        v = v8.Z - Atlas.Player.HRP.Position.Z
                        v5 = k * k + v * v
                        if v12 and v2 <= v5 then
                          _pc = 729
                        else
                          _pc = 1098
                        end
                      end
                    else
                      if ctx.range then
                        _pc = 1113
                      else
                        _pc = 1171
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 1171 then
                if _pc <= 1142 then
                  if _pc <= 1113 then
                    if _pc <= 1112 then
                      if _pc <= 1106 then
                        v16 = "treattoken"
                        v12 = v8
                        v2 = v5
                        v13 = k6
                        _pc = 729
                      else
                        if v then
                          _pc = 1106
                        else
                          _pc = 729
                        end
                      end
                    else
                      k = v8.X - ctx.origin.X
                      v = v8.Z - ctx.origin.Z
                      if ctx.range * ctx.range < k * k + v * v then
                        _pc = 729
                      else
                        _pc = 1171
                      end
                    end
                  else
                    if _pc <= 1141 then
                      if _pc <= 1123 then
                        k = Atlas.Movement.MathHelper(v8, ctx.avoid)
                        _pc = 1167
                      else
                        if v then
                          _pc = 1106
                        else
                          _pc = 1144
                        end
                      end
                    else
                      v = ctx.loot
                      _pc = 1259
                    end
                  end
                else
                  if _pc <= 1158 then
                    if _pc <= 1154 then
                      if _pc <= 1144 then
                        if _c1_1:check(v8) then
                          _pc = 1106
                        else
                          _pc = 729
                        end
                      else
                        k = Atlas.Config.autofarm.balloons
                        v = not k
                        if k then
                          _pc = 1141
                        else
                          _pc = 1158
                        end
                      end
                    else
                      v = not Atlas.Config.autofarm.marks
                      if v then
                        _pc = 1106
                      else
                        _pc = 1144
                      end
                    end
                  else
                    if _pc <= 1167 then
                      if _pc <= 1163 then
                        v = ctx.avoid
                        if v then
                          _pc = 1106
                        else
                          _pc = 1142
                        end
                      else
                        v = not k
                        if k then
                          _pc = 1112
                        else
                          _pc = 1163
                        end
                      end
                    else
                      k = ctx.avoid
                      if k then
                        _pc = 1123
                      else
                        _pc = 1167
                      end
                    end
                  end
                end
              else
                if _pc <= 1254 then
                  if _pc <= 1199 then
                    if _pc <= 1185 then
                      if _pc <= 1181 then
                        k6, v8, v46 = pairs(v15.treattoken)
                        v12 = k3
                        v2 = v4
                        v16 = k3
                        v13 = nil
                        table.insert(_forStack, _prepGenIter(k6, v8, v46))
                        _pc = 729
                      else
                        k = ctx.avoid
                        if k then
                          _pc = 1061
                        else
                          _pc = 837
                        end
                      end
                    else
                      return Atlas.Movement.MoveInField(true, ctx, v12, 4, v15[v16], v13, true)
                    end
                  else
                    if _pc <= 1253 then
                      if _pc <= 1215 then
                        if ctx.ignorefield then
                          _pc = 534
                        else
                          _pc = 1253
                        end
                      else
                        v15 = Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField]
                        if not v15 then
                          return
                        end
                        v = ctx.loot2
                        if v then
                          _pc = 802
                        else
                          _pc = 828
                        end
                      end
                    else
                      if k2 then
                        _pc = 139
                      else
                        _pc = 131
                      end
                    end
                  end
                else
                  if _pc <= 1257 then
                    if _pc <= 1256 then
                      if _pc <= 1255 then
                        if k2 then
                          _pc = 396
                        else
                          _pc = 335
                        end
                      else
                        if v10 then
                          _pc = 462
                        else
                          _pc = 467
                        end
                      end
                    else
                      if v then
                        _pc = 641
                      else
                        _pc = 633
                      end
                    end
                  else
                    if _pc <= 1258 then
                      if v then
                        _pc = 908
                      else
                        _pc = 885
                      end
                    else
                      if v then
                        _pc = 1106
                      else
                        _pc = 1154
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
  end)(_R[144])
  Atlas.TaskManager:Add("token", task_Token, true)

  -- === Task: leaves ===
  v161 = (function(_c1_1)
    return function(ctx)
      local k, v, v4, v6, v8, pos, v10, v11, v17, v18, v25, v26
      local v27, v28
      local _forStack = {}
      local _pc = 114
      while _pc do
        if _pc <= 107 then
          if _pc <= 54 then
            if _pc <= 31 then
              if _pc <= 18 then
                if _pc <= 6 then
                  Atlas.Services.RunService.Heartbeat:Wait()
                  _pc = 48
                else
                  if Atlas.Movement.MoveInField(nil, ctx, v25, 4, v6, v28) then
                    _pc = 107
                  else
                    _pc = 48
                  end
                end
              else
                if _pc <= 29 then
                  if v8 then
                    _pc = 54
                  else
                    _pc = 74
                  end
                else
                  v25 = pos
                  v17 = v18
                  v28 = k
                  _pc = 85
                end
              end
            else
              if _pc <= 42 then
                if _pc <= 37 then
                  if ctx.cancelled2 then
                    _pc = 215
                  else
                    _pc = 118
                  end
                else
                  return true
                end
              else
                if _pc <= 48 then
                  if ctx.cancelled or (ctx.cancelled2 or not v6[v28]) then
                    _pc = 99
                  else
                    _pc = 6
                  end
                else
                  v25 = pos
                  v17 = v18
                  v28 = k
                  _pc = 85
                end
              end
            end
          else
            if _pc <= 82 then
              if _pc <= 64 then
                if _pc <= 62 then
                  return
                else
                  table.remove(_forStack)
                  if v25 then
                    _pc = 18
                  else
                    _pc = 62
                  end
                end
              else
                if _pc <= 74 then
                  if _c1_1:check(pos) then
                    _pc = 31
                  else
                    _pc = 85
                  end
                else
                  if ctx.cancelled then
                    _pc = 42
                  else
                    _pc = 37
                  end
                end
              end
            else
              if _pc <= 89 then
                if _pc <= 85 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 82
                  else
                    _pc = 64
                  end
                else
                  v8 = not Atlas.Config.autofarm.marks
                  _pc = 29
                end
              else
                if _pc <= 99 then
                  return true
                else
                  return true
                end
              end
            end
          end
        else
          if _pc <= 156 then
            if _pc <= 128 then
              if _pc <= 118 then
                if _pc <= 114 then
                  v6 = Atlas.State.Trackers.leaves
                  v26, v27, v28 = pairs(v6)
                  v4 = v28
                  v25 = nil
                  v17 = v11
                  v28 = v8
                  table.insert(_forStack, _prepGenIter(v26, v27, v4))
                  _pc = 85
                else
                  pos = k.Position
                  if v.Field then
                    _pc = 149
                  else
                    _pc = 156
                  end
                end
              else
                if _pc <= 122 then
                  if ctx.xflame and ctx.range then
                    _pc = 132
                  else
                    _pc = 163
                  end
                else
                  v6[k] = nil
                  _pc = 85
                end
              end
            else
              if _pc <= 142 then
                if _pc <= 132 then
                  v8 = pos.X - ctx.origin.X
                  v10 = pos.Z - ctx.origin.Z
                  if ctx.range * ctx.range < v8 * v8 + v10 * v10 then
                    _pc = 85
                  else
                    _pc = 163
                  end
                else
                  v11 = Atlas.Movement.MathHelper(pos, ctx.avoid)
                  _pc = 170
                end
              else
                if _pc <= 149 then
                  if v.Field ~= Atlas.State.CurrentField then
                    _pc = 85
                  else
                    _pc = 209
                  end
                else
                  v.Field = Atlas.Movement.RawHelper(pos)
                  if v.Field then
                    _pc = 149
                  else
                    _pc = 128
                  end
                end
              end
            end
          else
            if _pc <= 170 then
              if _pc <= 163 then
                if _pc <= 161 then
                  v8 = ctx.loot
                  _pc = 216
                else
                  v11 = ctx.avoid
                  if v11 then
                    _pc = 142
                  else
                    _pc = 165
                  end
                end
              else
                if _pc <= 165 then
                  v8 = ctx.avoid
                  if v8 then
                    _pc = 54
                  else
                    _pc = 161
                  end
                else
                  if v11 then
                    _pc = 85
                  else
                    _pc = 165
                  end
                end
              end
            else
              if _pc <= 209 then
                if _pc <= 204 then
                  v10 = Atlas.Config.autofarm.balloons
                  v8 = not v10
                  if v10 then
                    _pc = 29
                  else
                    _pc = 89
                  end
                else
                  v8 = pos.X - Atlas.Player.HRP.Position.X
                  v10 = pos.Z - Atlas.Player.HRP.Position.Z
                  v18 = v8 * v8 + v10 * v10
                  if v25 and v17 <= v18 then
                    _pc = 85
                  else
                    _pc = 122
                  end
                end
              else
                if _pc <= 215 then
                  return true
                else
                  if v8 then
                    _pc = 54
                  else
                    _pc = 204
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[144])
  Atlas.TaskManager:Add("leaves", v161, true, "leaves", { "loot" })
  _R[6] = _R[5]
  _R[7] = _R[5]
  _R[8] = nil
  _R[9] = (function(_u1_1)
    return function(D)
      local S = D
      local B, Q = pairs, 0
      for E, U in B(S) do
        Q += 1
        if type(E) ~= "vector" then
          return true
        elseif _u1_1[1][_u1_1[2]][E] ~= U then
          return true
        end
      end
      D, B = _u1_1[1][_u1_1[2]], 0
      for I in pairs(D) do
        B += 1
      end
      if Q ~= B then
        return true
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: flower ===
  v161 = (function(_u1_1, _c1_2, _u1_3, _u1_4, _c1_5)
    return function(ctx)
      local k, v, now, i, item, v9, v11, v13, v14, v17, v18, v19
      local v21, v23, v29
      local _forStack = {}
      local _pc = 1
      while _pc do
        if _pc <= 90 then
          if _pc <= 50 then
            if _pc <= 25 then
              if _pc <= 15 then
                if _pc <= 6 then
                  if _pc <= 5 then
                    if _pc <= 1 then
                      v17 = Atlas.State.CurrentFieldSize.X
                      v18 = Atlas.State.CurrentFieldSize.Z
                      if ctx.avoid then
                        _pc = 148
                      else
                        _pc = 65
                      end
                    else
                      if k then
                        _pc = 39
                      else
                        _pc = 50
                      end
                    end
                  else
                    if not Atlas.Config.autofarm.marks then
                      _pc = 39
                    else
                      _pc = 50
                    end
                  end
                else
                  if _pc <= 13 then
                    if v14 < 5 then
                      _pc = 124
                    else
                      _pc = 157
                    end
                  else
                    k = ctx.loot
                    _pc = 182
                  end
                end
              else
                if _pc <= 22 then
                  if _pc <= 17 then
                    if v14 < 5 then
                      _pc = 124
                    else
                      _pc = 157
                    end
                  else
                    return true
                  end
                else
                  if _pc <= 23 then
                    if ctx.cancelled2 then
                      _pc = 59
                    else
                      _pc = 63
                    end
                  else
                    do local _i, _s, _c = ipairs(v23); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 64
                  end
                end
              end
            else
              if _pc <= 38 then
                if _pc <= 32 then
                  if _pc <= 28 then
                    now = os.clock()
                    Atlas.TaskManager.task2.priority = Atlas.TaskManager.priority.preciseavoid
                    _pc = 53
                  else
                    k = ctx.avoid
                    if k then
                      _pc = 39
                    else
                      _pc = 15
                    end
                  end
                else
                  if _pc <= 36 then
                    if Atlas.Movement.MoveInField(nil, ctx, item.Position, 4) then
                      _pc = 22
                    else
                      _pc = 64
                    end
                  else
                    return true
                  end
                end
              else
                if _pc <= 42 then
                  if _pc <= 39 then
                    v23 = _R[114](ctx, Atlas.Player.HRP.Position, v11, nil, item, v29, true)
                    if ctx.cancelled then
                      _pc = 62
                    else
                      _pc = 23
                    end
                  else
                    k = v11.X - ctx.origin.X
                    v = v11.Z - ctx.origin.Z
                    if ctx.range * ctx.range < k * k + v * v then
                      _pc = 17
                    else
                      _pc = 32
                    end
                  end
                else
                  if _pc <= 48 then
                    v = Atlas.Config.autofarm.balloons
                    k = not v
                    if v then
                      _pc = 5
                    else
                      _pc = 6
                    end
                  else
                    if _c1_5:check(v11) then
                      _pc = 39
                    else
                      _pc = 142
                    end
                  end
                end
              end
            end
          else
            if _pc <= 64 then
              if _pc <= 59 then
                if _pc <= 53 then
                  if _pc <= 52 then
                    if ctx.range then
                      _pc = 42
                    else
                      _pc = 32
                    end
                  else
                    if ctx.cancelled or ctx.cancelled2 or not (os.clock() - now < 0.25) then
                      _pc = 38
                    else
                      _pc = 60
                    end
                  end
                else
                  if _pc <= 57 then
                    return true
                  else
                    return true
                  end
                end
              else
                if _pc <= 62 then
                  if _pc <= 60 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 53
                  else
                    return true
                  end
                else
                  if _pc <= 63 then
                    if v23 then
                      _pc = 25
                    else
                      _pc = 142
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 36
                    else
                      _pc = 57
                    end
                  end
                end
              end
            else
              if _pc <= 76 then
                if _pc <= 67 then
                  if _pc <= 65 then
                    v19 = 0
                    v21 = 0
                    if ctx.range then
                      _pc = 76
                    else
                      _pc = 173
                    end
                  else
                    v = Atlas.Config.autofarm.balloons
                    k = not v
                    if v then
                      _pc = 166
                    else
                      _pc = 171
                    end
                  end
                else
                  if _pc <= 70 then
                    return true
                  else
                    v11 = nil
                    v9 = nil
                    if v19 < 100 then
                      _pc = 178
                    else
                      _pc = 168
                    end
                  end
                end
              else
                if _pc <= 80 then
                  if _pc <= 79 then
                    if ctx.cancelled2 then
                      _pc = 159
                    else
                      _pc = 80
                    end
                  else
                    v11 = v13[math.random(1, #v13)]
                    v14 = v14 + 1
                    k = v11.X - Atlas.Player.HRP.Position.X
                    v = v11.Z - Atlas.Player.HRP.Position.Z
                    if k * k + v * v < 36 then
                      _pc = 13
                    else
                      _pc = 52
                    end
                  end
                else
                  if _pc <= 84 then
                    return Atlas.Movement.MoveInField(true, ctx, Vector3.new(v11, 0, v9), 4)
                  else
                    table.remove(_forStack)
                    v14 = 0
                    if 0 < #v13 then
                      _pc = 142
                    else
                      _pc = 157
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 144 then
            if _pc <= 124 then
              if _pc <= 111 then
                if _pc <= 99 then
                  if _pc <= 98 then
                    if _pc <= 92 then
                      if ctx.cancelled2 then
                        _pc = 165
                      else
                        _pc = 99
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 144
                      else
                        _pc = 90
                      end
                    end
                  else
                    v11 = Atlas.State.CurrentFieldPos.X + math.random(-v17 / 2, v17 / 2)
                    v9 = Atlas.State.CurrentFieldPos.Z + math.random(-v18 / 2, v18 / 2)
                    v21 = v21 + 1
                    k = v11 - Atlas.Player.HRP.Position.X
                    v = v9 - Atlas.Player.HRP.Position.Z
                    if 36 < k * k + v * v then
                      _pc = 118
                    else
                      _pc = 173
                    end
                  end
                else
                  if _pc <= 109 then
                    k = Atlas.Config.autofarm.balloons
                    v = not k
                    if k then
                      _pc = 119
                    else
                      _pc = 111
                    end
                  else
                    if not Atlas.Config.autofarm.marks then
                      _pc = 168
                    else
                      _pc = 114
                    end
                  end
                end
              else
                if _pc <= 118 then
                  if _pc <= 114 then
                    if _c1_5:check(Vector3.new(v11, 0, v9)) then
                      _pc = 168
                    else
                      _pc = 173
                    end
                  else
                    if ctx.avoid or ctx.loot then
                      _pc = 168
                    else
                      _pc = 109
                    end
                  end
                else
                  if _pc <= 119 then
                    if v then
                      _pc = 168
                    else
                      _pc = 114
                    end
                  else
                    if ctx.cancelled then
                      _pc = 135
                    else
                      _pc = 79
                    end
                  end
                end
              end
            else
              if _pc <= 135 then
                if _pc <= 129 then
                  if _pc <= 126 then
                    k = ctx.loot
                    _pc = 183
                  else
                    return true
                  end
                else
                  if _pc <= 130 then
                    if ctx.cancelled2 then
                      _pc = 167
                    else
                      _pc = 136
                    end
                  else
                    return true
                  end
                end
              else
                if _pc <= 140 then
                  if _pc <= 136 then
                    v11 = Atlas.State.CurrentFieldPos.X + math.random(-v17 / 2, v17 / 2)
                    v9 = Atlas.State.CurrentFieldPos.Z + math.random(-v18 / 2, v18 / 2)
                    v19 = v19 + 1
                    k = v11 - ctx.origin.X
                    v = v9 - ctx.origin.Z
                    k = k * k + v * v
                    if k < ctx.range * ctx.range and 36 < k then
                      _pc = 169
                    else
                      _pc = 76
                    end
                  else
                    if ctx.cancelled then
                      _pc = 129
                    else
                      _pc = 92
                    end
                  end
                else
                  if _pc <= 142 then
                    if v14 < 5 then
                      _pc = 124
                    else
                      _pc = 157
                    end
                  else
                    table.insert(v13, v)
                    _pc = 98
                  end
                end
              end
            end
          else
            if _pc <= 167 then
              if _pc <= 160 then
                if _pc <= 157 then
                  if _pc <= 148 then
                    if _u1_1[1][_u1_1[2]] and not _c1_2(ctx.avoid) then
                      _pc = 160
                    else
                      _pc = 181
                    end
                  else
                    v11 = nil
                    v9 = nil
                    if v11 then
                      _pc = 84
                    else
                      _pc = 28
                    end
                  end
                else
                  if _pc <= 159 then
                    return true
                  else
                    item = _u1_3[1][_u1_3[2]]
                    v29 = _u1_4[1][_u1_4[2]]
                    if next(item) then
                      _pc = 163
                    else
                      _pc = 157
                    end
                  end
                end
              else
                if _pc <= 165 then
                  if _pc <= 163 then
                    v13 = {}
                    do local _i, _s, _c = pairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 98
                  else
                    return true
                  end
                else
                  if _pc <= 166 then
                    if k or _c1_5:check(Vector3.new(v11, 0, v9)) then
                      _pc = 168
                    else
                      _pc = 76
                    end
                  else
                    return true
                  end
                end
              end
            else
              if _pc <= 173 then
                if _pc <= 169 then
                  if _pc <= 168 then
                    if v11 then
                      _pc = 84
                    else
                      _pc = 28
                    end
                  else
                    k = ctx.avoid
                    if k then
                      _pc = 168
                    else
                      _pc = 126
                    end
                  end
                else
                  if _pc <= 171 then
                    k = not Atlas.Config.autofarm.marks
                    _pc = 166
                  else
                    v11 = nil
                    v9 = nil
                    if v21 < 100 then
                      _pc = 140
                    else
                      _pc = 168
                    end
                  end
                end
              else
                if _pc <= 181 then
                  if _pc <= 178 then
                    if ctx.cancelled then
                      _pc = 70
                    else
                      _pc = 130
                    end
                  else
                    _u1_1[1][_u1_1[2]] = ctx.avoid
                    k, v = Atlas.Movement.PathGrid(ctx.avoid)
                    _u1_3[1][_u1_3[2]] = k
                    _u1_4[1][_u1_4[2]] = v
                    _pc = 160
                  end
                else
                  if _pc <= 182 then
                    if k then
                      _pc = 39
                    else
                      _pc = 48
                    end
                  else
                    if k then
                      _pc = 168
                    else
                      _pc = 67
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), _R[9], _openUpv(_uv, _R, 7), _openUpv(_uv, _R, 8), _R[144])
  Atlas.TaskManager:Add("flower", v161, true, nil, { "ignoreflower" })
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 7)
  _closeUpv(_uv, _R, 8)
  local myGui = Atlas.UI.ScreenGui
  local myAtlas = Atlas
  _R[8] = myGui.Destroying
  _R[7] = _R[8]
  _R[6] = _R[8].Connect
  _R[8] = function()
    local k, v, now, k2, v2, v7, k3, k4, v3
    if Atlas.State then
      Atlas.State.IsRunning = nil
      Atlas.State.SyncCounter = nil
    end
    if Atlas.TaskManager and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled = true
    end
    if Atlas.Net then
      pcall(Atlas.Net.ToggleDashboard, false)
      pcall(Atlas.Net.ToggleMain, false)
    end
    now = os.clock()
    pcall(function()
      while Atlas.Player and Atlas.Player.HRP and 0.1 < Atlas.Player.HRP.AssemblyLinearVelocity.magnitude and os.clock() - now < 2 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.list then
      for k, v in pairs(Atlas.ConnectionManager.list) do
        v7 = (function(_c2_1)
          return function()
            _c2_1:Disconnect()
            return
          end
        end)(v)
        pcall(v7)
      end
    end
    if Atlas.ThreadManager and Atlas.ThreadManager.list then
      for k2, v2 in pairs(Atlas.ThreadManager.list) do
        pcall(task.cancel, v2)
      end
    end
    if Atlas.State and Atlas.State.Session and type(restorefunction) == "function" then
      for k3 in pairs(Atlas.State.Session) do
        pcall(restorefunction, k3)
      end
    end
    if Atlas.UI and Atlas.UI.Templates then
      for k4, v3 in pairs(Atlas.UI.Templates) do
        pcall(function() v3:Destroy() end)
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
    return
  end
  _R[6](_R[7], _R[8])
  vec2 = Vector2.new(450, 280)
  _R[75] = Vector2.new(450, 280)
  _R[76] = Vector2.new(450, 280)
  _R[10] = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
  _R[77] = nil
  _R[78] = _R[5]
  _R[79] = _R[5]
  _R[80] = {}
  _R[6] = Instance.new("ImageLabel")
  _R[6].Active = true
  _R[6].BackgroundColor3 = Color3.new(0.08235294371843338, 0.08627451211214066, 0.09019608050584793)
  _R[6].BorderSizePixel = 0
  _R[6].ClipsDescendants = true
  _R[6].Position = UDim2.new(0, 5, 0, 100)
  _R[6].Size = UDim2.fromOffset(vec2.X, vec2.Y)
  _R[6].Parent = Atlas.UI.ScreenGui
  Atlas.UI.MainFrame = _R[6]
  _R[7] = Instance.new("UICorner")
  _R[7].CornerRadius = UDim.new(0, 5)
  _R[7].Parent = _R[6]
  Atlas.UI.Elements.fields = {}
  _R[7] = Atlas.UI.ScreenGui.AbsoluteSize.X >= 850
  if _R[7] then
    _R[7] = Atlas.UI.ScreenGui.AbsoluteSize.Y >= 500
  end
  _R[81] = Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
  if _G.desktop then
    _R[82] = _G.desktop
    return
  else
    _R[82] = _R[7]
    return
  end
end
