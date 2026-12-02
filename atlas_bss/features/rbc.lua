-- ============================================================================
-- Atlas BSS :: features/rbc.lua
-- Robo Bear Challenge (quest/bee/upgrade rerollers, cog upgrades, round runner & challenge starter)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.initCore(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v8, v9, v20, v21, v22, task_Rbc, task_Menus
  v8 = function(ctx, p2, p3, p4)
    if Atlas.Data.RBCData[p2] and Atlas.Data.RBCData[p2] and os.clock() < Atlas.Data.RBCData[p2] then
      while not (ctx.cancelled or not p3.Visible or not (os.clock() < Atlas.Data.RBCData[p2])) do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if ctx.cancelled then
        return true
      end
    end
    Atlas.Data.RBCData[p2] = os.clock() + p4
    return
  end
  v9 = function(p1)
    local v2
    if p1.Type ~= "Convert Pollen" then
      if p1.Color ~= Atlas.Config.rbc.preset then
        if p1.Zone and Atlas.State.Trackers[string.lower(Atlas.Config.rbc.preset) .. "fieldsmap"][p1.Zone] then
          return 2
        elseif p1.Color == "White" or p1.Zone and Atlas.State.Trackers.whitefieldsmap[p1.Zone] then
          return 1
        else
          if Atlas.Config.rbc.preset == "Blue" then
            if p1.Color ~= "Red" then
              if p1.Zone and Atlas.State.Trackers.redfieldsmap[p1.Zone] then
                return -1
              end
            else
              return -1
            end
          end
          v2 = Atlas.Config.rbc.preset == "Red"
          if v2 then
            v2 = p1.Color == "Blue"
            if not v2 then
              v2 = p1.Zone
              if v2 then
                v2 = Atlas.State.Trackers.bluefieldsmap[p1.Zone]
                if v2 then
                  return -1
                end
              end
              if p1.Color then
                return 0
              elseif p1.Zone then
                return 0
              elseif p1.Type ~= "Collect Goo" then
                if p1.Type ~= "Make Honey" then
                  if p1.Type ~= "Collect Pollen" then
                    return 0
                  else
                    return 8
                  end
                else
                  return 8
                end
              else
                return 8
              end
            end
            return -1
          end
          if p1.Color then
            return 0
          elseif p1.Zone then
            return 0
          elseif p1.Type ~= "Collect Goo" then
            if p1.Type ~= "Make Honey" then
              if p1.Type ~= "Collect Pollen" then
                return 0
              else
                return 8
              end
            else
              return 8
            end
          else
            return 8
          end
        end
      else
        return 2
      end
    else
      return -25
    end
  end
  v20 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(ctx, p2, p3)
      local v2, v3, k, v5, text, now, v11, v12, i, item, k2, v
      local v32, i2, item2
      local _forStack = {}
      local _pc = 1
      while _pc do
        if _pc <= 202 then
          if _pc <= 128 then
            if _pc <= 75 then
              if _pc <= 37 then
                if _pc <= 7 then
                  if _pc <= 1 then
                    if _c1_1(ctx, "questselect", _c1_2, 0.3) then
                      _pc = 37
                    else
                      _pc = 7
                    end
                  else
                    v11 = {}
                    k, v5, text = ipairs(p3.ActiveQuestOptions)
                    v12 = nil
                    table.insert(_forStack, _prepGenIter(k, v5, text))
                    _pc = 339
                  end
                else
                  return
                end
              else
                if _pc <= 67 then
                  if _pc <= 40 then
                    table.insert(item2, Atlas.ClientStatCache(Atlas.Modules.Quests.GetTaskDescription, p2, item))
                    _pc = 292
                  else
                    table.remove(_forStack)
                    if Atlas.Config.rbc.rerollquests and Atlas.Config.rbc.rerollquestsmin <= p3.Round and (_c1_3.RerollButton.Visible and not (_c1_3.RerollButton.BackgroundTransparency ~= 0)) then
                      _pc = 146
                    else
                      _pc = 296
                    end
                  end
                else
                  table.remove(_forStack)
                  Atlas.UI.Console.log("Quest", k, "(" .. v5.Reward, "cogs):", table.concat(item2, ", "))
                  table.insert(v11, { index = k, reward = v5.Reward, tasks = v5.Tasks })
                  _pc = 339
                end
              end
            else
              if _pc <= 118 then
                if _pc <= 107 then
                  if _pc <= 87 then
                    item2 = {}
                    do local _i, _s, _c = ipairs(v5.Tasks); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 292
                  else
                    v2 = item2.Color
                    v3 = not v2
                    if v2 then
                      _pc = 179
                    else
                      _pc = 166
                    end
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v = _gv1
                    _pc = 122
                  else
                    _pc = 250
                  end
                end
              else
                if _pc <= 122 then
                  do local _i, _s, _c = ipairs(v.tasks); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 291
                else
                  v3 = item2.Color == Atlas.Config.rbc.preset
                  if v3 then
                    _pc = 284
                  else
                    _pc = 175
                  end
                end
              end
            end
          else
            if _pc <= 166 then
              if _pc <= 154 then
                if _pc <= 146 then
                  if _pc <= 138 then
                    v3 = item2.Type == "Collect Pollen"
                    _pc = 392
                  else
                    if v12 and (Atlas.Config.rbc.cogconvert or not (Atlas.Config.rbc.highestcog and not (Atlas.Config.rbc.highestcogmax < p3.Round))) then
                      _pc = 274
                    else
                      _pc = 241
                    end
                  end
                else
                  table.remove(_forStack)
                  if k then
                    _pc = 118
                  else
                    _pc = 250
                  end
                end
              else
                if _pc <= 162 then
                  if _pc <= 158 then
                    v3 = item2.Type == "Make Honey"
                    _pc = 393
                  else
                    v3 = item2.Type == "Collect Goo"
                    if v3 then
                      _pc = 284
                    else
                      _pc = 158
                    end
                  end
                else
                  v3 = not item2.Zone
                  if v3 then
                    _pc = 162
                  else
                    _pc = 128
                  end
                end
              end
            else
              if _pc <= 187 then
                if _pc <= 179 then
                  if _pc <= 175 then
                    v3 = item2.Zone
                    if v3 then
                      _pc = 267
                    else
                      _pc = 253
                    end
                  else
                    if v3 then
                      _pc = 162
                    else
                      _pc = 128
                    end
                  end
                else
                  return
                end
              else
                if _pc <= 200 then
                  Atlas.Services.RunService.Heartbeat:Wait()
                  _pc = 202
                else
                  if ctx.cancelled or not _c1_2.Visible or text ~= v5.Text1.Text or not (os.clock() - now < 2) then
                    _pc = 210
                  else
                    _pc = 200
                  end
                end
              end
            end
          end
        else
          if _pc <= 292 then
            if _pc <= 253 then
              if _pc <= 241 then
                if _pc <= 231 then
                  if _pc <= 210 then
                    return true
                  else
                    Atlas.UI.Console.log("Rerolling Quests")
                    v5 = _c1_3.RerollButton
                    text = v5.Text1.Text
                    now = os.clock()
                    Atlas.Events.RoboBearReroll:FireServer()
                    _pc = 202
                  end
                else
                  k2, v, v32 = ipairs(v11)
                  k = true
                  table.insert(_forStack, _prepGenIter(k2, v, v32))
                  _pc = 118
                end
              else
                if _pc <= 250 then
                  if _pc <= 246 then
                    v3 = item2.Zone
                    if v3 and Atlas.State.Trackers.whitefieldsmap[item2.Zone] then
                      _pc = 284
                    else
                      _pc = 291
                    end
                  else
                    table.remove(_forStack)
                    if k then
                      _pc = 274
                    else
                      _pc = 296
                    end
                  end
                else
                  v3 = item2.Color == "White"
                  if v3 then
                    _pc = 284
                  else
                    _pc = 246
                  end
                end
              end
            else
              if _pc <= 284 then
                if _pc <= 274 then
                  if _pc <= 267 then
                    v3 = Atlas.State.Trackers[string.lower(Atlas.Config.rbc.preset) .. "fieldsmap"][item2.Zone]
                    _pc = 394
                  else
                    if _c1_1(ctx, "reroll", _c1_2, 0.3) then
                      _pc = 187
                    else
                      _pc = 231
                    end
                  end
                else
                  k = nil
                  _pc = 154
                end
              else
                if _pc <= 291 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i2 = _gv0
                    item2 = _gv1
                    _pc = 107
                  else
                    _pc = 154
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 335
                  else
                    _pc = 75
                  end
                end
              end
            end
          else
            if _pc <= 375 then
              if _pc <= 335 then
                if _pc <= 313 then
                  if _pc <= 296 then
                    v3 = function(p1, p2)
                      local k2, v, v3, i, item, k3, v2, v11, k4, v4, v14
                      local _forStack = {}
                      local _pc = 156
                      while _pc do
                        if _pc <= 66 then
                          if _pc <= 27 then
                            if _pc <= 21 then
                              if _pc <= 14 then
                                if _pc <= 6 then
                                  table.remove(_forStack)
                                  k4, v4, v14 = ipairs(p2.tasks)
                                  k2 = 0
                                  table.insert(_forStack, _prepGenIter(k4, v4, v14))
                                  _pc = 26
                                else
                                  table.remove(_forStack)
                                  v = v3 > k2
                                  if v then
                                    _pc = 25
                                  else
                                    _pc = 27
                                  end
                                end
                              else
                                if _pc <= 17 then
                                  return p1.reward > p2.reward
                                else
                                  k2 = k2 + _c1_4(v4)
                                  _pc = 26
                                end
                              end
                            else
                              if _pc <= 26 then
                                if _pc <= 25 then
                                  return v
                                else
                                  local _lf = _forStack[#_forStack]
                                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                                  if _gv0 ~= nil then
                                    _lf.ctrl = _gv0
                                    k4 = _gv0
                                    v4 = _gv1
                                    _pc = 21
                                  else
                                    _pc = 14
                                  end
                                end
                              else
                                v = v3 == k2
                                if v then
                                  _pc = 17
                                else
                                  _pc = 25
                                end
                              end
                            end
                          else
                            if _pc <= 44 then
                              if _pc <= 35 then
                                if _pc <= 29 then
                                  k3, v2, v11 = ipairs(p1.tasks)
                                  v3 = 0
                                  table.insert(_forStack, _prepGenIter(k3, v2, v11))
                                  _pc = 86
                                else
                                  if Atlas.Config.rbc.cogconvert then
                                    _pc = 39
                                  else
                                    _pc = 29
                                  end
                                end
                              else
                                if _pc <= 39 then
                                  return p1.reward > p2.reward
                                else
                                  k3 = true
                                  _pc = 130
                                end
                              end
                            else
                              if _pc <= 47 then
                                if _pc <= 46 then
                                  if k3 then
                                    _pc = 35
                                  else
                                    _pc = 116
                                  end
                                else
                                  if p1.reward ~= p2.reward then
                                    _pc = 46
                                  else
                                    _pc = 29
                                  end
                                end
                              else
                                if v.Type ~= "Convert Pollen" then
                                  _pc = 69
                                else
                                  _pc = 44
                                end
                              end
                            end
                          end
                        else
                          if _pc <= 105 then
                            if _pc <= 86 then
                              if _pc <= 70 then
                                if _pc <= 69 then
                                  k3 = nil
                                  _pc = 70
                                else
                                  local _lf = _forStack[#_forStack]
                                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                                  if _gv0 ~= nil then
                                    _lf.ctrl = _gv0
                                    k2 = _gv0
                                    v = _gv1
                                    _pc = 66
                                  else
                                    _pc = 130
                                  end
                                end
                              else
                                if _pc <= 72 then
                                  k3 = nil
                                  if Atlas.Config.rbc.cogconvert then
                                    _pc = 47
                                  else
                                    _pc = 94
                                  end
                                else
                                  local _lf = _forStack[#_forStack]
                                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                                  if _gv0 ~= nil then
                                    _lf.ctrl = _gv0
                                    k3 = _gv0
                                    v2 = _gv1
                                    _pc = 124
                                  else
                                    _pc = 6
                                  end
                                end
                              end
                            else
                              if _pc <= 103 then
                                if _pc <= 94 then
                                  do local _i, _s, _c = ipairs(p1.tasks); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                                  _pc = 69
                                else
                                  local _lf = _forStack[#_forStack]
                                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                                  if _gv0 ~= nil then
                                    _lf.ctrl = _gv0
                                    i = _gv0
                                    item = _gv1
                                    _pc = 110
                                  else
                                    _pc = 105
                                  end
                                end
                              else
                                table.remove(_forStack)
                                _pc = 47
                              end
                            end
                          else
                            if _pc <= 116 then
                              if _pc <= 110 then
                                if _pc <= 108 then
                                  k3 = true
                                  _pc = 105
                                else
                                  if item.Type ~= "Convert Pollen" then
                                    _pc = 103
                                  else
                                    _pc = 108
                                  end
                                end
                              else
                                return p1.reward > p2.reward
                              end
                            else
                              if _pc <= 130 then
                                if _pc <= 124 then
                                  v3 = v3 + _c1_4(v2)
                                  _pc = 86
                                else
                                  table.remove(_forStack)
                                  do local _i, _s, _c = ipairs(p2.tasks); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                                  _pc = 103
                                end
                              else
                                if Atlas.Config.rbc.highestcog and p3.Round <= Atlas.Config.rbc.highestcogmax then
                                  _pc = 72
                                else
                                  _pc = 29
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                    table.sort(v11, v3)
                    v5 = os.clock()
                    Atlas.UI.Console.log("Picked Quest", v11[1].index)
                    Atlas.Events.RoboBearQuestSelect:FireServer(v11[1].index)
                    _pc = 391
                  else
                    v12 = true
                    _pc = 40
                  end
                else
                  if item.Type ~= "Convert Pollen" then
                    _pc = 40
                  else
                    _pc = 313
                  end
                end
              else
                if _pc <= 339 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v5 = _gv1
                    _pc = 87
                  else
                    _pc = 67
                  end
                else
                  return
                end
              end
            else
              if _pc <= 392 then
                if _pc <= 391 then
                  if _pc <= 389 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 391
                  else
                    if ctx.cancelled or not (_c1_2.Visible and os.clock() - v5 < 2) then
                      _pc = 375
                    else
                      _pc = 389
                    end
                  end
                else
                  if v3 then
                    _pc = 284
                  else
                    _pc = 128
                  end
                end
              else
                if _pc <= 393 then
                  if v3 then
                    _pc = 284
                  else
                    _pc = 138
                  end
                else
                  if v3 then
                    _pc = 284
                  else
                    _pc = 253
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v8, _R[14], _R[12], v9)
  v21 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(ctx, p2, p3)
      local k, v, v3, v5, v6, v7, v9, v11, k2, v2, v19, k3
      local v4
      local _forStack = {}
      local _pc = 466
      while _pc do
        if _pc <= 296 then
          if _pc <= 193 then
            if _pc <= 132 then
              if _pc <= 54 then
                if _pc <= 38 then
                  if _pc <= 36 then
                    if _pc <= 11 then
                      k2, v2, v19 = ipairs(p3.ActiveBeeOptions)
                      v3 = nil
                      table.insert(_forStack, _prepGenIter(k2, v2, v19))
                      _pc = 278
                    else
                      table.remove(_forStack)
                      _pc = 185
                    end
                  else
                    do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 177
                  end
                else
                  if _pc <= 48 then
                    if Atlas.Data.RBCData.rerollbees then
                      _pc = 132
                    else
                      _pc = 153
                    end
                  else
                    Atlas.Data.RBCData.rerollbees = 0
                    _pc = 141
                  end
                end
              else
                if _pc <= 90 then
                  if _pc <= 83 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 90
                  else
                    if ctx.cancelled or not _c1_2.Visible or v5 ~= v3.Text1.Text or not (os.clock() - v6 < 2) then
                      _pc = 105
                    else
                      _pc = 83
                    end
                  end
                else
                  if _pc <= 105 then
                    return true
                  else
                    if Atlas.Data.RBCData.reroll_bees_round ~= p3.Round then
                      _pc = 54
                    else
                      _pc = 141
                    end
                  end
                end
              end
            else
              if _pc <= 171 then
                if _pc <= 153 then
                  if _pc <= 141 then
                    if _pc <= 135 then
                      if _c1_1(ctx, "rerrollbees", _c1_2, 0.3) then
                        _pc = 170
                      else
                        _pc = 48
                      end
                    else
                      Atlas.Data.RBCData.rerollbees = Atlas.Data.RBCData.rerollbees + 1
                      Atlas.Data.RBCData.reroll_bees_round = p3.Round
                      v3 = _c1_3.RerollButton
                      v5 = v3.Text1.Text
                      v6 = os.clock()
                      Atlas.Events.RoboBearReroll:FireServer()
                      _pc = 90
                    end
                  else
                    Atlas.Data.RBCData.rerollbees = 0
                    _pc = 141
                  end
                else
                  if _pc <= 170 then
                    return
                  else
                    p2 = nil
                    _pc = 36
                  end
                end
              else
                if _pc <= 185 then
                  if _pc <= 177 then
                    local _lf = _forStack[#_forStack]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      v5 = _gv0
                      _pc = 193
                    else
                      _pc = 36
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 38
                    else
                      _pc = 189
                    end
                  end
                else
                  if _pc <= 189 then
                    table.remove(_forStack)
                    if p2 then
                      _pc = 135
                    else
                      _pc = 11
                    end
                  else
                    if v11[k][v5].Type ~= "Digital" then
                      _pc = 177
                    else
                      _pc = 171
                    end
                  end
                end
              end
            end
          else
            if _pc <= 272 then
              if _pc <= 259 then
                if _pc <= 251 then
                  if _pc <= 244 then
                    if _pc <= 228 then
                      k, v, v3 = pairs(p3.ActiveBees)
                      p2 = true
                      table.insert(_forStack, _prepGenIter(k, v, v3))
                      _pc = 185
                    else
                      v5 = v11["x" .. v2[1]]["y" .. v2[2]]
                      v6 = v5.Mutas
                      if v6 then
                        _pc = 302
                      else
                        _pc = 388
                      end
                    end
                  else
                    p2 = v3.gifted
                    v = not p2
                    if p2 then
                      _pc = 269
                    else
                      _pc = 282
                    end
                  end
                else
                  if _pc <= 254 then
                    if ctx.cancelled or not _c1_2.Visible or v6 ~= _c1_4.MainFrame.ActiveBeesTxt.Text or not (os.clock() - v5 < 2) then
                      _pc = 393
                    else
                      _pc = 355
                    end
                  else
                    v = not v3.beequip
                    if v then
                      _pc = 417
                    else
                      _pc = 278
                    end
                  end
                end
              else
                if _pc <= 269 then
                  if _pc <= 262 then
                    v9 = k
                    if v9 then
                      _pc = 372
                    else
                      _pc = 333
                    end
                  else
                    if v then
                      _pc = 381
                    else
                      _pc = 317
                    end
                  end
                else
                  if _pc <= 271 then
                    k = nil
                    _pc = 272
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k3 = _gv0
                      v4 = _gv1
                      _pc = 315
                    else
                      _pc = 412
                    end
                  end
                end
              end
            else
              if _pc <= 279 then
                if _pc <= 275 then
                  if _pc <= 273 then
                    v = v6
                    if v then
                      _pc = 381
                    else
                      _pc = 336
                    end
                  else
                    v = v9 == v3.priority
                    if v then
                      _pc = 251
                    else
                      _pc = 278
                    end
                  end
                else
                  if _pc <= 278 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      v2 = _gv1
                      _pc = 244
                    else
                      _pc = 424
                    end
                  else
                    v = not v3.beequip
                    if v then
                      _pc = 273
                    else
                      _pc = 336
                    end
                  end
                end
              else
                if _pc <= 284 then
                  if _pc <= 282 then
                    v = k
                    if v then
                      _pc = 381
                    else
                      _pc = 317
                    end
                  else
                    v9 = p3.Round >= k[2]
                    if v9 then
                      _pc = 372
                    else
                      _pc = 333
                    end
                  end
                else
                  if _pc <= 293 then
                    v9 = 100
                    _pc = 307
                  else
                    if Atlas.Config.rbc.beepriority then
                      _pc = 436
                    else
                      _pc = 400
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 377 then
            if _pc <= 326 then
              if _pc <= 315 then
                if _pc <= 307 then
                  if _pc <= 302 then
                    if _pc <= 299 then
                      v3 = 1
                      _pc = 374
                    else
                      v6 = next(v5.Mutas)
                      _pc = 388
                    end
                  else
                    do local _i, _s, _c = ipairs(v5.Traits); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 271
                  end
                else
                  if _pc <= 312 then
                    k = true
                    _pc = 412
                  else
                    if v4 ~= "Gifted" then
                      _pc = 271
                    else
                      _pc = 312
                    end
                  end
                end
              else
                if _pc <= 320 then
                  if _pc <= 317 then
                    p2 = v3.beequip
                    v = not p2
                    if p2 then
                      _pc = 332
                    else
                      _pc = 398
                    end
                  else
                    if v9 then
                      _pc = 344
                    else
                      _pc = 278
                    end
                  end
                else
                  if _pc <= 325 then
                    if v then
                      _pc = 417
                    else
                      _pc = 278
                    end
                  else
                    p2 = v3.mutated
                    v = not p2
                    if p2 then
                      _pc = 411
                    else
                      _pc = 279
                    end
                  end
                end
              end
            else
              if _pc <= 344 then
                if _pc <= 336 then
                  if _pc <= 333 then
                    if _pc <= 332 then
                      if v then
                        _pc = 381
                      else
                        _pc = 326
                      end
                    else
                      v9 = 100
                      _pc = 307
                    end
                  else
                    p2 = v3.mutated
                    v = not p2
                    if p2 then
                      _pc = 325
                    else
                      _pc = 259
                    end
                  end
                else
                  if _pc <= 341 then
                    if v5.Type ~= "Digital" then
                      _pc = 296
                    else
                      _pc = 441
                    end
                  else
                    v = v9 < v3.priority
                    if v then
                      _pc = 381
                    else
                      _pc = 275
                    end
                  end
                end
              else
                if _pc <= 372 then
                  if _pc <= 355 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 254
                  else
                    v9 = k[1]
                    if v9 then
                      _pc = 307
                    else
                      _pc = 333
                    end
                  end
                else
                  if _pc <= 374 then
                    k(v, v3)
                    _pc = 254
                  else
                    v7 = v5.Equips[1]
                    _pc = 341
                  end
                end
              end
            end
          else
            if _pc <= 417 then
              if _pc <= 400 then
                if _pc <= 393 then
                  if _pc <= 388 then
                    if _pc <= 381 then
                      v3 = {
                        index = k2,
                        priority = v9,
                        beequip = v7,
                        mutated = v6,
                        gifted = k,
                        lvl = v5.Lvl,
                      }
                      _pc = 278
                    else
                      v7 = v5.Equips
                      if v7 then
                        _pc = 377
                      else
                        _pc = 341
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc <= 398 then
                    v = v7
                    if v then
                      _pc = 381
                    else
                      _pc = 326
                    end
                  else
                    v9 = Atlas.Data.RBCData[string.lower(Atlas.Config.rbc.preset) .. "bees"][v5.Type]
                    if v9 then
                      _pc = 307
                    else
                      _pc = 293
                    end
                  end
                end
              else
                if _pc <= 412 then
                  if _pc <= 411 then
                    if v then
                      _pc = 273
                    else
                      _pc = 336
                    end
                  else
                    table.remove(_forStack)
                    v = not v3
                    if v3 then
                      _pc = 320
                    else
                      _pc = 420
                    end
                  end
                else
                  if _pc <= 415 then
                    v3 = v3.index
                    _pc = 482
                  else
                    v = v3.gifted == k
                    if v and v5.Lvl > v3.lvl then
                      _pc = 381
                    else
                      _pc = 278
                    end
                  end
                end
              end
            else
              if _pc <= 441 then
                if _pc <= 424 then
                  if _pc <= 420 then
                    if v then
                      _pc = 381
                    else
                      _pc = 278
                    end
                  else
                    table.remove(_forStack)
                    v5 = os.clock()
                    v6 = _c1_4.MainFrame.ActiveBeesTxt.Text
                    v7 = Atlas.Events.RoboBearBeeSelect
                    v = v7
                    k = v7.FireServer
                    if v3 then
                      _pc = 415
                    else
                      _pc = 299
                    end
                  end
                else
                  if _pc <= 436 then
                    k = Atlas.Config.rbc.beepriority[v5.Type]
                    if k then
                      _pc = 284
                    else
                      _pc = 262
                    end
                  else
                    v9 = 0
                    _pc = 307
                  end
                end
              else
                if _pc <= 466 then
                  if _pc <= 452 then
                    v11 = p2.Honeycomb
                    if Atlas.Config.rbc.rerollbees and (_c1_3.RerollButton.Visible and not (_c1_3.RerollButton.BackgroundTransparency ~= 0 or not (Atlas.Data.RBCData.reroll_bees_round ~= p3.Round or Atlas.Data.RBCData.rerollbees < Atlas.Config.rbc.rerollbeesmax))) then
                      _pc = 228
                    else
                      _pc = 11
                    end
                  else
                    if _c1_1(ctx, "beeselect", _c1_2, 0.3) then
                      _pc = 481
                    else
                      _pc = 452
                    end
                  end
                else
                  if _pc <= 481 then
                    return
                  else
                    if v3 then
                      _pc = 374
                    else
                      _pc = 299
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v8, _R[15], _R[12], _R[11])
  v22 = (function(_c1_1, _c1_2, _c1_3)
    return function(ctx, p2, p3)
      local v2, v3, k, v6, now, k2, v, v21, v22, v24
      local _forStack = {}
      local _pc = 226
      while _pc do
        if _pc <= 174 then
          if _pc <= 93 then
            if _pc <= 55 then
              if _pc <= 13 then
                if _pc <= 7 then
                  if _pc <= 6 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v6 = _gv1
                      _pc = 238
                    else
                      _pc = 7
                    end
                  else
                    table.remove(_forStack)
                    if v24 and Atlas.Config.rbc.rerollupgrades and _c1_3.RerollButton.Visible and not (_c1_3.RerollButton.BackgroundTransparency ~= 0) and (Atlas.Data.RBCData.reroll_upgrades_round ~= p3.Round or Atlas.Data.RBCData.reroll_upgrades < Atlas.Config.rbc.rerollupgradesmax) then
                      _pc = 421
                    else
                      _pc = 13
                    end
                  end
                else
                  return
                end
              else
                if _pc <= 37 then
                  if _pc <= 22 then
                    v22 = Atlas.Data.RBCData.cogupgrades[v6[1]]
                    _pc = 37
                  else
                    do local _i, _s, _c = ipairs(p3.ActiveUpgrades); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 66
                  end
                else
                  table.remove(_forStack)
                  if (p2.Eggs and p2.Eggs.Cog or 0) < v6[2] then
                    _pc = 221
                  else
                    _pc = 160
                  end
                end
              end
            else
              if _pc <= 67 then
                if _pc <= 66 then
                  if _pc <= 64 then
                    v21 = v[2] + 1
                    _pc = 55
                  else
                    v21 = 1
                    _pc = 67
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v = _gv1
                    _pc = 217
                  else
                    _pc = 55
                  end
                end
              else
                if _pc <= 79 then
                  if _pc <= 72 then
                    if _c1_1(ctx, "upgradeselect", _c1_2, 0.3) then
                      _pc = 140
                    else
                      _pc = 79
                    end
                  else
                    p2 = os.clock()
                    Atlas.Events.RoboBearUpgradeSelect:FireServer(k)
                    Atlas.UI.Console.log("Upgrading", v6[1], "to level", v21)
                    _pc = 128
                  end
                else
                  return true
                end
              end
            end
          else
            if _pc <= 144 then
              if _pc <= 116 then
                if _pc <= 111 then
                  if _pc <= 94 then
                    return true
                  else
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 128
                  end
                else
                  if Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "RoboChallenges", "ActiveChallenge", "ActiveUpgradeOptions" })[k] ~= "None" then
                    _pc = 111
                  else
                    _pc = 94
                  end
                end
              else
                if _pc <= 140 then
                  if _pc <= 128 then
                    if ctx.cancelled or not (_c1_2.Visible and os.clock() - p2 < 2) then
                      _pc = 93
                    else
                      _pc = 116
                    end
                  else
                    return true
                  end
                else
                  v22 = v21 <= v2[3]
                  if v22 then
                    _pc = 214
                  else
                    _pc = 6
                  end
                end
              end
            else
              if _pc <= 160 then
                if _pc <= 154 then
                  if _pc <= 147 then
                    v22 = v2[1]
                    if v22 then
                      _pc = 144
                    else
                      _pc = 6
                    end
                  else
                    v22 = not v2[4]["Round " .. p3.Round]
                    if v22 then
                      _pc = 198
                    else
                      _pc = 6
                    end
                  end
                else
                  if v22 then
                    _pc = 203
                  else
                    _pc = 191
                  end
                end
              else
                if _pc <= 166 then
                  if _pc <= 162 then
                    if v22 then
                      _pc = 203
                    else
                      _pc = 6
                    end
                  else
                    v6[3] = true
                    _c1_2.LockFrame["Button" .. k].ImageTransparency = 0
                    Atlas.Events.RoboBearUpgradeLock:FireServer(k, true)
                    if v22 then
                      _pc = 203
                    else
                      _pc = 6
                    end
                  end
                else
                  return true
                end
              end
            end
          end
        else
          if _pc <= 238 then
            if _pc <= 203 then
              if _pc <= 191 then
                if _pc <= 190 then
                  if _pc <= 177 then
                    if _c1_1(ctx, "upgradelock", _c1_2, 0.3) then
                      _pc = 174
                    else
                      _pc = 166
                    end
                  else
                    if v22 then
                      _pc = 198
                    else
                      _pc = 6
                    end
                  end
                else
                  if Atlas.Config.rbc.upgrades and Atlas.Config.rbc.upgrades2 then
                    _pc = 209
                  else
                    _pc = 162
                  end
                end
              else
                if _pc <= 198 then
                  if _pc <= 196 then
                    v22 = v2
                    if v22 then
                      _pc = 144
                    else
                      _pc = 6
                    end
                  else
                    if (p2.Eggs and p2.Eggs.Cog or 0) < v6[2] and (v2[2] and not v6[3]) then
                      _pc = 177
                    else
                      _pc = 162
                    end
                  end
                else
                  if (p2.Eggs and p2.Eggs.Cog or 0) >= v6[2] then
                    _pc = 72
                  else
                    _pc = 6
                  end
                end
              end
            else
              if _pc <= 217 then
                if _pc <= 214 then
                  if _pc <= 209 then
                    v2 = Atlas.Config.rbc.upgrades2[v6[1]]
                    if v2 then
                      _pc = 147
                    else
                      _pc = 196
                    end
                  else
                    v3 = v2[4]
                    v22 = not v3
                    if v3 then
                      _pc = 154
                    else
                      _pc = 190
                    end
                  end
                else
                  if v[1] ~= v6[1] then
                    _pc = 66
                  else
                    _pc = 64
                  end
                end
              else
                if _pc <= 226 then
                  if _pc <= 221 then
                    v24 = nil
                    if v22 then
                      _pc = 203
                    else
                      _pc = 191
                    end
                  else
                    k, v6, now = ipairs(p3.ActiveUpgradeOptions)
                    v24 = true
                    table.insert(_forStack, _prepGenIter(k, v6, now))
                    _pc = 6
                  end
                else
                  if v6 ~= "None" then
                    _pc = 240
                  else
                    _pc = 6
                  end
                end
              end
            end
          else
            if _pc <= 385 then
              if _pc <= 308 then
                if _pc <= 292 then
                  if _pc <= 240 then
                    v22 = Atlas.Config.rbc.cogupgrades
                    if v22 then
                      _pc = 22
                    else
                      _pc = 37
                    end
                  else
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 308
                  end
                else
                  if ctx.cancelled or not (_c1_2.Visible and not (v6 ~= k.Text1.Text or not (os.clock() - now < 2))) then
                    _pc = 312
                  else
                    _pc = 292
                  end
                end
              else
                if _pc <= 321 then
                  if _pc <= 312 then
                    return true
                  else
                    Atlas.Data.RBCData.reroll_upgrades = Atlas.Data.RBCData.reroll_upgrades + 1
                    Atlas.Data.RBCData.reroll_upgrades_round = p3.Round
                    k = _c1_3.RerollButton
                    v6 = k.Text1.Text
                    now = os.clock()
                    Atlas.Events.RoboBearReroll:FireServer()
                    _pc = 308
                  end
                else
                  Atlas.Data.RBCData.reroll_upgrades = 0
                  _pc = 321
                end
              end
            else
              if _pc <= 407 then
                if _pc <= 403 then
                  if _pc <= 390 then
                    if Atlas.Data.RBCData.reroll_upgrades_round ~= p3.Round then
                      _pc = 385
                    else
                      _pc = 321
                    end
                  else
                    Atlas.UI.Console.log("Rerolling Upgrades")
                    if Atlas.Data.RBCData.reroll_upgrades then
                      _pc = 390
                    else
                      _pc = 412
                    end
                  end
                else
                  return
                end
              else
                if _pc <= 412 then
                  Atlas.Data.RBCData.reroll_upgrades = 0
                  _pc = 321
                else
                  if _c1_1(ctx, "rerrollupgrades", _c1_2, 0.3) then
                    _pc = 407
                  else
                    _pc = 403
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v8, _R[16], _R[12])

  -- === Task: menus ===
  task_Menus = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5, _c1_6, _c1_7, _c1_8, _c1_9, _c1_10, _c1_11, _c1_12, _c1_13, _c1_14)
    return function(ctx)
      local v1, visible, v4, v5, i, item, v18, guiGrid, chancesFrame
      if not (Atlas.Player and Atlas.Player.HRP) then
        return
      end
      v1 = Atlas.Player.HRP.Position
      if _c1_1 and (_c1_2 and _c1_1.X <= v1.X and (v1.X <= _c1_2.X and (_c1_1.Y <= v1.Y and (v1.Y <= _c1_2.Y and v1.Z >= _c1_1.Z and v1.Z <= _c1_2.Z and Atlas.Features.DoAntChallenge(ctx, _c1_1, _c1_2))))) then
        return true
      else
        if _c1_3 and _c1_3.Visible then
          if Atlas.Config.rbc.enabled then
            Atlas.UI.Console.status(true)
            v4 = _c1_4 and _c1_4.Visible
            while not (ctx.cancelled or not _c1_3.Visible or not Atlas.Services.RunService.Heartbeat:Wait()) do
              guiGrid = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
              chancesFrame = guiGrid and guiGrid.RoboChallenges and guiGrid.RoboChallenges.ActiveChallenge
              if chancesFrame then
                if _c1_5 and _c1_5.Visible then
                  _c1_6(ctx, guiGrid, chancesFrame)
                elseif _c1_7 and _c1_7.Visible then
                  _c1_8(ctx, guiGrid, chancesFrame)
                elseif _c1_9 and _c1_9.Visible then
                  if Atlas.Config.rbc.cogupgrades then
                    if _c1_10(ctx, guiGrid, chancesFrame) then
                      continue
                    end
                  elseif Atlas.Config.rbc.upgrades and _c1_10(ctx, guiGrid, chancesFrame) then
                    continue
                  end
                end
              end
              if _c1_11 and _c1_11.Visible then
                if Atlas.Data.RBCData.starttime then
                  v1 = os.clock() - Atlas.Data.RBCData.starttime
                  if v1 < 0.25 then
                    task.wait(0.25 - v1)
                  end
                end
                v5 = os.clock()
                Atlas.Data.RBCData.starttime = v5
                v1 = Atlas.Events
                if v4 then
                  visible = "RoboBearClaimRewards"
                  if not visible then
                    visible = "RoboBearRoundStart"
                  end
                else
                  visible = v4
                  if not visible then
                    visible = "RoboBearRoundStart"
                  end
                end
                v1[visible]:FireServer()
                if v4 then
                  Atlas.ClientStatCache(Atlas.Modules.RoboBearGuiClose)
                end
                while true do
                  v1 = ctx.cancelled
                  visible = not v1
                  if v1 then
                    if visible then
                      if os.clock() - v5 < 2 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    end
                  else
                    visible = _c1_3.Visible
                    if visible then
                      if os.clock() - v5 < 2 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    end
                  end
                  break
                end
                if ctx.cancelled then
                  return true
                end
              end
            end
            if ctx.cancelled then
              return true
            end
          else
            task.wait(0.25)
            return true
          end
        end
        if _c1_12 and _c1_12.Visible then
          Atlas.State.Quests.Current = nil
          Atlas.State.Quests.lastcheck = 0
          v18 = Atlas.State.Quests.Dialog(ctx, _c1_12)
          task.wait(0.25)
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
          if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.OnQuestStateChanged then
            pcall(Atlas.Features.AutoProg.OnQuestStateChanged)
          end
          if v18 then
            return true
          end
        end
        if _c1_13 and _c1_13.Visible then
          v1 = table.pack(_c1_13:GetChildren())
          for v4, v5 in ipairs(table.unpack(v1, 1, v1.n)) do
            guiGrid = v5:FindFirstChild("GuiGrid")
            if guiGrid and v5.Position.Y.Scale ~= 1 then
              chancesFrame = v5:FindFirstChild("ChancesFrame")
              if chancesFrame and chancesFrame.CountLabel.Text ~= "0" then
                v1 = table.pack(guiGrid:GetChildren())
                for i, item in ipairs(table.unpack(v1, 1, v1.n)) do
                  if item:FindFirstChild("MemoryMatchGuiSlot") then
                    if _c1_14:Do(ctx, v5, item:GetChildren()) then
                      return true
                    else
                      break
                    end
                  end
                end
              end
            end
          end
          return
        else
          return
        end
      end
    end
  end)(_R[6], _R[7], _R[11], _R[17], _R[14], v20, _R[15], v21, _R[16], v22, _R[13], _R[19], _R[18], Atlas.Features.MemoryMatch)
  Atlas.TaskManager:Add("menus", task_Menus)
  Atlas.Data.RBCData = {
    bluebees = {
      Windy = 1,
      Bear = 2,
      Tabby = 3,
      Vicious = 4,
      Cobalt = 5,
      Basic = 6,
      Cool = 7,
      Fuzzy = 8,
      Music = 9,
      Rage = 10,
      Commander = 11,
      Frosty = 12,
      Bubble = 13,
      Tadpole = 14,
      Looker = 15,
      Ninja = 16,
      Bomber = 17,
      Buoyant = 18,
      Bucko = 19,
      Bumble = 20,
      Shocked = 21,
      Gummy = 22,
      Puppy = 23,
    },
    redbees = {
      Vicious = 1,
      Bear = 2,
      Tabby = 3,
      Photon = 4,
      Festive = 5,
      Crimson = 6,
      Basic = 7,
      Riley = 8,
      Rad = 9,
      Brave = 10,
      Commander = 11,
      Carpenter = 12,
      Precise = 13,
      Spicy = 14,
      Vector = 15,
      Fuzzy = 16,
    },
    whitebees = {
      Tabby = 1,
      Bear = 2,
      Photon = 3,
      Gummy = 4,
      Vector = 5,
    },
    cogupgrades = {
      Botnet = true,
      Credit = true,
      RAM = true,
      Subscribe = true,
      beeBay = true,
      ["Stack Overflow"] = true,
    },
  }
  _R[6] = function(p1, p2)
    local v2, i, item, v7, v9, v10, v18
    v7 = {}
    for i, item in ipairs(p1) do
      v9 = Atlas.Modules.TaskTypes[item.Type]
      if v9 then
        v10 = item.StartValue
        v18 = Atlas.ClientStatCache(v9.GetStat, item, p2)
        if not v18 then
          v18 = 0
        end
        v2 = v18 - v10
        v9 = item.Amount
        v10 = v2 < 0
        if v10 then
          v10 = 0
          if not v10 then
            v10 = v2
          end
        else
          v10 = v2
        end
        v2 = v10 / v9
        v9 = v2 > 1
        if v9 then
          v9 = 1
          if not v9 then
            v9 = v2
          end
        else
          v9 = v2
        end
        v7[i] = v9
      end
    end
    return v7
  end
  _R[7] = function(p1, p2, p3, p4)
    local i, dist, v5
    i = p3 - p2
    dist = i.magnitude
    if dist < p4 then
      return
    else
      v5 = i.unit
      for i = 1, math.floor(dist / p4) - 1 do
        p1[p2 + v5 * (i * p4)] = 15
      end
      return
    end
  end

  -- === Task: rbc ===
  task_Rbc = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(ctx)
      local k, v, now, k2, v2, v7, v8, v9, v10, k3, v13, k4
      local v3, k5, v4, v20, k6, v5, v25, k7, v6, k8, v11, k9
      local v12, k10, k11, v53, v54, v55, v56, v57, v58, v62, v66, v68
      local v69, v70, v71, v73, now2, v76, v77
      local _forStack = {}
      local _pc = 1592
      while _pc do
        if _pc <= 1073 then
          if _pc <= 412 then
            if _pc <= 296 then
              if _pc <= 181 then
                if _pc <= 114 then
                  if _pc <= 52 then
                    if _pc <= 29 then
                      if _pc <= 20 then
                        if Atlas.Config.rbc.quitround and Atlas.Config.rbc.minround <= v66.Round then
                          _pc = 73
                        else
                          _pc = 29
                        end
                      else
                        k, v, now = ipairs(Atlas.TaskManager.queue)
                        v68 = nil
                        v69 = nil
                        table.insert(_forStack, _prepGenIter(k, v, now))
                        _pc = 114
                      end
                    else
                      if _pc <= 46 then
                        return true
                      else
                        if ctx.cancelled or not (os.clock() - now < 4) then
                          _pc = 63
                        else
                          _pc = 58
                        end
                      end
                    end
                  else
                    if _pc <= 63 then
                      if _pc <= 58 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        _pc = 52
                      else
                        if ctx.cancelled then
                          _pc = 46
                        else
                          _pc = 29
                        end
                      end
                    else
                      if _pc <= 73 then
                        now = os.clock()
                        Atlas.Events.RoboBearRoundEnd:FireServer(true)
                        _pc = 52
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k = _gv0
                          v = _gv1
                          _pc = 1571
                        else
                          _pc = 1535
                        end
                      end
                    end
                  end
                else
                  if _pc <= 129 then
                    if _pc <= 123 then
                      if _pc <= 119 then
                        v70 = nil
                        _pc = 123
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k2 = _gv0
                          v2 = _gv1
                          _pc = 127
                        else
                          _pc = 1509
                        end
                      end
                    else
                      if _pc <= 127 then
                        if v2.name ~= "convert" then
                          _pc = 119
                        else
                          _pc = 129
                        end
                      else
                        v70 = v2
                        _pc = 1509
                      end
                    end
                  else
                    if _pc <= 172 then
                      if _pc <= 166 then
                        if v58 then
                          _pc = 565
                        else
                          _pc = 456
                        end
                      else
                        v62[k8] = v11
                        _pc = 488
                      end
                    else
                      v62 = {}
                      do local _i, _s, _c = pairs(Atlas.State.Trackers.avoid); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 488
                    end
                  end
                end
              else
                if _pc <= 233 then
                  if _pc <= 199 then
                    if _pc <= 193 then
                      if _pc <= 188 then
                        k2 = Atlas.Config.rbc.preset == "Red"
                        if k2 then
                          _pc = 210
                        else
                          _pc = 195
                        end
                      else
                        k2 = "red"
                        _pc = 283
                      end
                    else
                      if _pc <= 195 then
                        k2 = Atlas.Config.rbc.preset == "Blue"
                        _pc = 1622
                      else
                        k2 = v7[1] == "Mountain Top Field"
                        if k2 then
                          _pc = 188
                        else
                          _pc = 217
                        end
                      end
                    end
                  else
                    if _pc <= 217 then
                      if _pc <= 210 then
                        k2 = string.lower(Atlas.Config.rbc.preset)
                        _pc = 279
                      else
                        k2 = Atlas.State.Trackers.redfieldsmap[v7[1]]
                        if k2 then
                          _pc = 193
                        else
                          _pc = 283
                        end
                      end
                    else
                      if _pc <= 221 then
                        v53 = Atlas.Config.rbc[k2 .. "tool"]
                        if Atlas.Config.rbc.tool and not Atlas.Player.Character:FindFirstChild(v53) and _c1_1(ctx, v53) then
                          _pc = 269
                        else
                          _pc = 181
                        end
                      else
                        return true
                      end
                    end
                  end
                else
                  if _pc <= 279 then
                    if _pc <= 266 then
                      if _pc <= 249 then
                        v53 = Atlas.Config.rbc[k2 .. "mask"]
                        if Atlas.Config.rbc.mask and not Atlas.Player.Character:FindFirstChild(v53) and _c1_1(ctx, v53) then
                          _pc = 233
                        else
                          _pc = 266
                        end
                      else
                        _pc = 221
                      end
                    else
                      if _pc <= 269 then
                        return true
                      else
                        if k2 then
                          _pc = 283
                        else
                          _pc = 217
                        end
                      end
                    end
                  else
                    if _pc <= 290 then
                      if _pc <= 283 then
                        if k8.Round ~= 10 and k8.Round ~= 20 then
                          _pc = 249
                        else
                          _pc = 221
                        end
                      else
                        if k9 ~= "Mechsquito" then
                          _pc = 326
                        else
                          _pc = 302
                        end
                      end
                    else
                      table.remove(_forStack)
                      do local _i, _s, _c = pairs(Atlas.State.Trackers.cogsaw); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 440
                    end
                  end
                end
              end
            else
              if _pc <= 360 then
                if _pc <= 328 then
                  if _pc <= 316 then
                    if _pc <= 307 then
                      if _pc <= 302 then
                        if next(v12) then
                          _pc = 339
                        else
                          _pc = 448
                        end
                      else
                        if v2 and next(v12) then
                          _pc = 346
                        else
                          _pc = 364
                        end
                      end
                    else
                      if _pc <= 308 then
                        _c1_3(v62, k10.Pos, k10.PosNext, 10)
                        _pc = 322
                      else
                        if k10.Alive then
                          _pc = 368
                        else
                          _pc = 322
                        end
                      end
                    end
                  else
                    if _pc <= 323 then
                      if _pc <= 322 then
                        local _lf = _forStack[#_forStack]
                        local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k10 = _gv0
                          _pc = 316
                        else
                          _pc = 333
                        end
                      else
                        v62[k10.Part] = 15
                        if k10.Moving and k10.PosNext then
                          _pc = 308
                        else
                          _pc = 322
                        end
                      end
                    else
                      if _pc <= 326 then
                        if k9 ~= "Bee" then
                          _pc = 307
                        else
                          _pc = 448
                        end
                      else
                        v2.Quests["Field Mechsquitos"] = true
                        _pc = 448
                      end
                    end
                  end
                else
                  if _pc <= 347 then
                    if _pc <= 339 then
                      if _pc <= 333 then
                        table.remove(_forStack)
                        _pc = 448
                      else
                        v62[Atlas.Player.HRP.Position] = 10
                        if v2 then
                          _pc = 328
                        else
                          _pc = 448
                        end
                      end
                    else
                      if _pc <= 346 then
                        if k9 ~= "Cogmower" then
                          _pc = 359
                        else
                          _pc = 347
                        end
                      else
                        v2.Quests["Field Cogmowers"] = true
                        _pc = 364
                      end
                    end
                  else
                    if _pc <= 359 then
                      if _pc <= 349 then
                        v2.Quests["Field Cogturrets"] = true
                        _pc = 364
                      else
                        if k9 ~= "Mega Mechsquito" then
                          _pc = 362
                        else
                          _pc = 360
                        end
                      end
                    else
                      v2.Quests["Field Mega Mechsquitos"] = true
                      _pc = 364
                    end
                  end
                end
              else
                if _pc <= 387 then
                  if _pc <= 378 then
                    if _pc <= 364 then
                      if _pc <= 362 then
                        if k9 ~= "Cogturret" then
                          _pc = 364
                        else
                          _pc = 349
                        end
                      else
                        do local _i, _s, _c = pairs(v12); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 322
                      end
                    else
                      if _pc <= 368 then
                        k = Atlas.Movement.RawHelper(k10.Pos)
                        if k and not (k ~= v7[1]) then
                          _pc = 323
                        else
                          _pc = 322
                        end
                      else
                        if k3 then
                          _pc = 385
                        else
                          _pc = 410
                        end
                      end
                    end
                  else
                    if _pc <= 381 then
                      if _pc <= 379 then
                        if v73 then
                          _pc = 381
                        else
                          _pc = 398
                        end
                      else
                        k2 = next(v62)
                        if k2 then
                          _pc = 394
                        else
                          _pc = 412
                        end
                      end
                    else
                      if _pc <= 385 then
                        v58 = " Goo in"
                        if v58 then
                          _pc = 441
                        else
                          _pc = 414
                        end
                      else
                        _pc = 909
                      end
                    end
                  end
                else
                  if _pc <= 400 then
                    if _pc <= 394 then
                      if _pc <= 390 then
                        Atlas.Movement.GetFieldAtPos(v7[1], true)
                        if v73 then
                          _pc = 381
                        else
                          _pc = 398
                        end
                      else
                        if v62 then
                          _pc = 428
                        else
                          _pc = 432
                        end
                      end
                    else
                      if _pc <= 398 then
                        k = Atlas.UI.Console.status
                        if v58 then
                          _pc = 406
                        else
                          _pc = 378
                        end
                      else
                        table.remove(_forStack)
                        if v7[1] ~= Atlas.State.CurrentField then
                          _pc = 390
                        else
                          _pc = 379
                        end
                      end
                    end
                  else
                    if _pc <= 410 then
                      if _pc <= 406 then
                        v58 = " " .. v58[1] .. " Pollen"
                        _pc = 1623
                      else
                        v58 = k3
                        if v58 then
                          _pc = 441
                        else
                          _pc = 414
                        end
                      end
                    else
                      v62 = k2
                      if v62 then
                        _pc = 428
                      else
                        _pc = 432
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc <= 839 then
              if _pc <= 617 then
                if _pc <= 448 then
                  if _pc <= 428 then
                    if _pc <= 417 then
                      if _pc <= 414 then
                        v58 = ""
                        _pc = 441
                      else
                        Atlas.Features.UseBuffs(v2, now, v57)
                        _pc = 387
                      end
                    else
                      if _pc <= 422 then
                        _c1_3(v62, k11.Start, k11.EndPos, 10)
                        _pc = 440
                      else
                        v71.avoid = v62
                        _c1_4("rbc", v71)
                        if v2 then
                          v2.Gumdrops = true
                          _pc = 417
                        else
                          _pc = 387
                        end
                      end
                    end
                  else
                    if _pc <= 440 then
                      if _pc <= 432 then
                        v62 = nil
                        _pc = 428
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k11 = _gv0
                          _pc = 422
                        else
                          _pc = 400
                        end
                      end
                    else
                      if _pc <= 441 then
                        k(true, "RBC: Farming" .. v58, v7[1])
                        _pc = 381
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k9 = _gv0
                          v12 = _gv1
                          _pc = 290
                        else
                          _pc = 296
                        end
                      end
                    end
                  end
                else
                  if _pc <= 565 then
                    if _pc <= 458 then
                      if _pc <= 456 then
                        k2 = v58
                        if k2 then
                          _pc = 283
                        else
                          _pc = 199
                        end
                      else
                        k = Atlas.Config.rbc.mask
                        if k or Atlas.Config.rbc.tool then
                          _pc = 166
                        else
                          _pc = 181
                        end
                      end
                    else
                      if _pc <= 488 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k8 = _gv0
                          v11 = _gv1
                          _pc = 172
                        else
                          _pc = 570
                        end
                      else
                        k2 = string.lower(v58[1])
                        if k2 then
                          _pc = 283
                        else
                          _pc = 199
                        end
                      end
                    end
                  else
                    if _pc <= 602 then
                      if _pc <= 570 then
                        table.remove(_forStack)
                        do local _i, _s, _c = pairs(Atlas.Modules.FlyingEntities); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 448
                      else
                        if k then
                          _pc = 166
                        else
                          _pc = 181
                        end
                      end
                    else
                      table.remove(_forStack)
                      k = not v73
                      if v73 then
                        _pc = 602
                      else
                        _pc = 458
                      end
                    end
                  end
                end
              else
                if _pc <= 709 then
                  if _pc <= 695 then
                    if _pc <= 690 then
                      if _pc <= 689 then
                        if v58 then
                          _pc = 697
                        else
                          _pc = 690
                        end
                      else
                        k2 = v58
                        if k2 then
                          _pc = 722
                        else
                          _pc = 717
                        end
                      end
                    else
                      if _pc <= 692 then
                        k2 = not v6.Zone
                        if k2 then
                          _pc = 722
                        else
                          _pc = 689
                        end
                      else
                        if k2 then
                          _pc = 722
                        else
                          _pc = 689
                        end
                      end
                    end
                  else
                    if _pc <= 701 then
                      if _pc <= 697 then
                        k2 = v6.Color == v58[1]
                        if k2 then
                          _pc = 722
                        else
                          _pc = 717
                        end
                      else
                        k3 = nil
                        _pc = 702
                      end
                    else
                      if _pc <= 702 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k7 = _gv0
                          v6 = _gv1
                          _pc = 714
                        else
                          _pc = 617
                        end
                      else
                        do local _i, _s, _c = ipairs(v20); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 701
                      end
                    end
                  end
                else
                  if _pc <= 826 then
                    if _pc <= 717 then
                      if _pc <= 714 then
                        k = v6.Color
                        k2 = not k
                        if k then
                          _pc = 695
                        else
                          _pc = 692
                        end
                      else
                        if v7 and v6.Zone == v7[1] then
                          _pc = 722
                        else
                          _pc = 701
                        end
                      end
                    else
                      if _pc <= 722 then
                        k3 = true
                        _pc = 617
                      else
                        if k2[v8][k3].Type ~= "Digital" then
                          _pc = 835
                        else
                          _pc = 862
                        end
                      end
                    end
                  else
                    if _pc <= 835 then
                      if _pc <= 834 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          v8 = _gv0
                          v9 = _gv1
                          _pc = 847
                        else
                          _pc = 852
                        end
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k3 = _gv0
                          _pc = 826
                        else
                          _pc = 839
                        end
                      end
                    else
                      table.remove(_forStack)
                      _pc = 834
                    end
                  end
                end
              end
            else
              if _pc <= 996 then
                if _pc <= 930 then
                  if _pc <= 909 then
                    if _pc <= 852 then
                      if _pc <= 847 then
                        do local _i, _s, _c = pairs(v9); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 835
                      else
                        table.remove(_forStack)
                        v73 = nil
                        now2 = nil
                        v76 = nil
                        v77 = nil
                        _pc = 909
                      end
                    else
                      if _pc <= 862 then
                        v57 = true
                        _pc = 839
                      else
                        if ctx.cancelled or not Atlas.Services.RunService.Heartbeat:Wait() then
                          _pc = 1492
                        else
                          _pc = 1493
                        end
                      end
                    end
                  else
                    if _pc <= 921 then
                      if _pc <= 916 then
                        k = v66.Round == 10
                        if k or v66.Round == 20 then
                          _pc = 955
                        else
                          _pc = 1464
                        end
                      else
                        k = Atlas.Config.toys.stacker
                        if k then
                          _pc = 950
                        else
                          _pc = 926
                        end
                      end
                    else
                      if _pc <= 926 then
                        if Atlas.Config.toys.wealthclock and v68.fn(Atlas.TaskManager.context, true) then
                          _pc = 935
                        else
                          _pc = 916
                        end
                      else
                        return true
                      end
                    end
                  end
                else
                  if _pc <= 987 then
                    if _pc <= 950 then
                      if _pc <= 935 then
                        return true
                      else
                        k = v66.Round >= Atlas.Config.rbc.stackerround
                        _pc = 1624
                      end
                    else
                      if _pc <= 955 then
                        v53 = Atlas.Config.rbc.redmask
                        if Atlas.Config.rbc.mask and not Atlas.Player.Character:FindFirstChild(v53) and _c1_1(ctx, v53) then
                          _pc = 1473
                        else
                          _pc = 1456
                        end
                      else
                        k2 = true
                        v10 = true
                        _pc = 1307
                      end
                    end
                  else
                    if _pc <= 993 then
                      if _pc <= 989 then
                        v2.Quests.Honey = true
                        _pc = 1437
                      else
                        k2 = nil
                        _pc = 1242
                      end
                    else
                      k2 = true
                      if v3.Type ~= "Collect Goo" then
                        _pc = 1307
                      else
                        _pc = 1056
                      end
                    end
                  end
                end
              else
                if _pc <= 1036 then
                  if _pc <= 1011 then
                    if _pc <= 1006 then
                      if _pc <= 1000 then
                        if k8.Round < Atlas.Config.rbc.goldcogmax then
                          _pc = 1209
                        else
                          _pc = 1310
                        end
                      else
                        if v8 < k2 then
                          _pc = 1201
                        else
                          _pc = 1377
                        end
                      end
                    else
                      if _pc <= 1008 then
                        k2 = v73
                        if k2 then
                          _pc = 1242
                        else
                          _pc = 993
                        end
                      else
                        v8 = v3.Color
                        if v8 or v3.Zone then
                          _pc = 1343
                        else
                          _pc = 996
                        end
                      end
                    end
                  else
                    if _pc <= 1027 then
                      if _pc <= 1019 then
                        v13 = Atlas.Movement.RawHelper(v77)
                        if v13 then
                          _pc = 1195
                        else
                          _pc = 1419
                        end
                      else
                        v2.Quests["White Pollen"] = true
                        _pc = 709
                      end
                    else
                      if Atlas.State.FieldTokens[Atlas.Movement.RawHelper(v4.Pos)] then
                        _pc = 1271
                      else
                        _pc = 1116
                      end
                    end
                  end
                else
                  if _pc <= 1056 then
                    if _pc <= 1051 then
                      if _pc <= 1045 then
                        v2 = 5
                        if v2 then
                          _pc = 1235
                        else
                          _pc = 1428
                        end
                      else
                        if v2 then
                          _pc = 1117
                        else
                          _pc = 1437
                        end
                      end
                    else
                      if _pc <= 1053 then
                        if v3.Type ~= "Defeat Monsters" then
                          _pc = 1011
                        else
                          _pc = 1444
                        end
                      else
                        table.insert(v20, v3)
                        k2 = true
                        _pc = 1307
                      end
                    end
                  else
                    if _pc <= 1065 then
                      if _pc <= 1062 then
                        if Atlas.Config.rbc.goldcog then
                          _pc = 1000
                        else
                          _pc = 1262
                        end
                      else
                        now2 = os.clock()
                        _pc = 1348
                      end
                    else
                      v2.Quests["Kill Mechsquitos"] = true
                      _pc = 1437
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 1308 then
            if _pc <= 1192 then
              if _pc <= 1136 then
                if _pc <= 1104 then
                  if _pc <= 1092 then
                    if _pc <= 1082 then
                      if _pc <= 1075 then
                        if Atlas.State.Trackers[string.lower(Atlas.Config.rbc.preset) .. "fieldsmap"][v3.Zone] then
                          _pc = 1279
                        else
                          _pc = 1136
                        end
                      else
                        if v3.MonsterType ~= "Mechsquito" then
                          _pc = 1259
                        else
                          _pc = 1073
                        end
                      end
                    else
                      if _pc <= 1086 then
                        v58 = { v3.Color, 3 }
                        _pc = 1314
                      else
                        v2.Quests.Honey = true
                        v2.Quests.Goo = true
                        _pc = 1437
                      end
                    end
                  else
                    if _pc <= 1097 then
                      if _pc <= 1094 then
                        v77 = v73.Pos
                        _pc = 1019
                      else
                        v2.Quests["Kill Mega Mechsquitos"] = true
                        _pc = 1437
                      end
                    else
                      if _pc <= 1102 then
                        v9 = 0.5
                        _pc = 1625
                      else
                        v8 = v5.Pos.X - Atlas.Player.HRP.Position.X
                        v9 = v5.Pos.Z - Atlas.Player.HRP.Position.Z
                        v8 = v8 * v8 + v9 * v9
                        if k then
                          _pc = 1006
                        else
                          _pc = 1299
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1123 then
                    if _pc <= 1117 then
                      if _pc <= 1116 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k5 = _gv0
                          v4 = _gv1
                          _pc = 1036
                        else
                          _pc = 1446
                        end
                      else
                        if v3.Type ~= "Defeat Monsters" then
                          _pc = 1189
                        else
                          _pc = 1140
                        end
                      end
                    else
                      if _pc <= 1120 then
                        v2.Quests["Blue Pollen"] = true
                        _pc = 709
                      else
                        v2.Quests["Red Pollen"] = true
                        _pc = 709
                      end
                    end
                  else
                    if _pc <= 1133 then
                      if _pc <= 1125 then
                        v2 = { RBC = true, Round = k8.Round, Quests = {} }
                        _pc = 1290
                      else
                        k3 = v8 > v9
                        _pc = 1369
                      end
                    else
                      v8 = Atlas.State.Trackers.whitefieldsmap[v3.Zone]
                      if v8 then
                        _pc = 1148
                      else
                        _pc = 1286
                      end
                    end
                  end
                end
              else
                if _pc <= 1170 then
                  if _pc <= 1150 then
                    if _pc <= 1145 then
                      if _pc <= 1140 then
                        if v3.MonsterType ~= "Cogmower" then
                          _pc = 1082
                        else
                          _pc = 1317
                        end
                      else
                        v8 = v3.Color == "White"
                        if v8 then
                          _pc = 1203
                        else
                          _pc = 1383
                        end
                      end
                    else
                      if _pc <= 1148 then
                        v8 = not v7
                        if v7 then
                          _pc = 1322
                        else
                          _pc = 1309
                        end
                      else
                        if v58[2] < 2 then
                          _pc = 1162
                        else
                          _pc = 1383
                        end
                      end
                    end
                  else
                    if _pc <= 1162 then
                      if _pc <= 1153 then
                        v9 = 0.25
                        _pc = 1133
                      else
                        v58 = { v3.Color, 2 }
                        _pc = 1314
                      end
                    else
                      if _pc <= 1168 then
                        v2 = v76
                        if v2 then
                          _pc = 1235
                        else
                          _pc = 1428
                        end
                      else
                        k3 = "gold cogmower"
                        if k3 then
                          _pc = 1245
                        else
                          _pc = 1178
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1181 then
                    if _pc <= 1177 then
                      if _pc <= 1173 then
                        if Atlas.State.Trackers.bluefieldsmap[v7[1]] then
                          _pc = 1120
                        else
                          _pc = 1185
                        end
                      else
                        return true
                      end
                    else
                      if _pc <= 1178 then
                        k3 = "cogmower"
                        _pc = 1245
                      else
                        if Atlas.State.Trackers.whitefieldsmap[v7[1]] then
                          _pc = 1027
                        else
                          _pc = 709
                        end
                      end
                    end
                  else
                    if _pc <= 1189 then
                      if _pc <= 1185 then
                        if Atlas.State.Trackers.redfieldsmap[v7[1]] then
                          _pc = 1340
                        else
                          _pc = 1181
                        end
                      else
                        if v3.Type ~= "Collect Goo" then
                          _pc = 1358
                        else
                          _pc = 1092
                        end
                      end
                    else
                      if v58[1] ~= "Blue" then
                        _pc = 1431
                      else
                        _pc = 1263
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 1242 then
                if _pc <= 1216 then
                  if _pc <= 1201 then
                    if _pc <= 1197 then
                      if _pc <= 1195 then
                        v8 = Atlas.UI.Console.status
                        if v76 then
                          _pc = 1170
                        else
                          _pc = 1276
                        end
                      else
                        table.remove(_forStack)
                        if k2 then
                          _pc = 1425
                        else
                          _pc = 1319
                        end
                      end
                    else
                      if _pc <= 1199 then
                        v58 = { v3.Color, 1 }
                        _pc = 1314
                      else
                        k = v5
                        k2 = v8
                        _pc = 1377
                      end
                    end
                  else
                    if _pc <= 1209 then
                      if _pc <= 1203 then
                        v8 = not v58
                        if v58 then
                          _pc = 1150
                        else
                          _pc = 1216
                        end
                      else
                        do local _i, _s, _c = pairs(Atlas.State.Trackers.goldcog); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 1116
                      end
                    else
                      if _pc <= 1214 then
                        k2 = v77
                        if k2 then
                          _pc = 1242
                        else
                          _pc = 993
                        end
                      else
                        if v8 then
                          _pc = 1162
                        else
                          _pc = 1383
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1235 then
                    if _pc <= 1228 then
                      if _pc <= 1222 then
                        k2 = nil
                        _pc = 1361
                      else
                        k2 = os.clock() - now2
                        if v76 then
                          _pc = 1045
                        else
                          _pc = 1168
                        end
                      end
                    else
                      if _pc <= 1233 then
                        k2 = v77
                        if k2 then
                          _pc = 1401
                        else
                          _pc = 1222
                        end
                      else
                        if v2 < k2 then
                          _pc = 1398
                        else
                          _pc = 1348
                        end
                      end
                    end
                  else
                    if _pc <= 1238 then
                      if _pc <= 1237 then
                        if v58 then
                          _pc = 1192
                        else
                          _pc = 1173
                        end
                      else
                        k2 = true
                        if v70.fn(ctx) then
                          _pc = 1177
                        else
                          _pc = 1307
                        end
                      end
                    else
                      v71.origin = k2
                      if v73 then
                        _pc = 1233
                      else
                        _pc = 1312
                      end
                    end
                  end
                end
              else
                if _pc <= 1276 then
                  if _pc <= 1259 then
                    if _pc <= 1253 then
                      if _pc <= 1245 then
                        v8(true, "Killing", k3, "in", v13)
                        v7 = { v13, 1 }
                        if v73 then
                          _pc = 1214
                        else
                          _pc = 1008
                        end
                      else
                        if k8.RoundState ~= "Lost" then
                          _pc = 1391
                        else
                          _pc = 1297
                        end
                      end
                    else
                      if _pc <= 1256 then
                        if v58[1] ~= "White" then
                          _pc = 709
                        else
                          _pc = 1338
                        end
                      else
                        if v3.MonsterType ~= "Mega Mechsquito" then
                          _pc = 1437
                        else
                          _pc = 1097
                        end
                      end
                    end
                  else
                    if _pc <= 1263 then
                      if _pc <= 1262 then
                        if v73 then
                          _pc = 1435
                        else
                          _pc = 1378
                        end
                      else
                        v2.Quests["Blue Pollen"] = true
                        _pc = 709
                      end
                    else
                      if _pc <= 1271 then
                        v76 = true
                        now2 = nil
                        v73 = v4
                        _pc = 1446
                      else
                        k3 = v76
                        if k3 then
                          _pc = 1245
                        else
                          _pc = 1178
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1297 then
                    if _pc <= 1286 then
                      if _pc <= 1279 then
                        v7 = { v3.Zone, 1 }
                        k2 = true
                        _pc = 1307
                      else
                        k2 = true
                        if v7 then
                          _pc = 1307
                        else
                          _pc = 1352
                        end
                      end
                    else
                      if _pc <= 1290 then
                        v54, v55, v56 = ipairs(v)
                        k2 = nil
                        v10 = nil
                        v58 = nil
                        v7 = nil
                        table.insert(_forStack, _prepGenIter(v54, v55, v56))
                        _pc = 1307
                      else
                        Atlas.TaskManager.tasks.rbc = nil
                        return
                      end
                    end
                  else
                    if _pc <= 1307 then
                      if _pc <= 1299 then
                        k = v5
                        k2 = v8
                        _pc = 1377
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k4 = _gv0
                          v3 = _gv1
                          _pc = 1388
                        else
                          _pc = 1197
                        end
                      end
                    else
                      if now2 then
                        _pc = 1228
                      else
                        _pc = 1065
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc <= 1425 then
              if _pc <= 1358 then
                if _pc <= 1327 then
                  if _pc <= 1314 then
                    if _pc <= 1310 then
                      if _pc <= 1309 then
                        if v8 then
                          _pc = 1332
                        else
                          _pc = 1286
                        end
                      else
                        if v73 then
                          _pc = 1435
                        else
                          _pc = 1378
                        end
                      end
                    else
                      if _pc <= 1312 then
                        k2 = v73
                        if k2 then
                          _pc = 1401
                        else
                          _pc = 1222
                        end
                      else
                        k2 = true
                        if v3.Zone then
                          _pc = 1075
                        else
                          _pc = 1307
                        end
                      end
                    end
                  else
                    if _pc <= 1319 then
                      if _pc <= 1317 then
                        v2.Quests["Kill Cogmowers"] = true
                        _pc = 1437
                      else
                        Atlas.TaskManager.tasks.rbc = nil
                        return true
                      end
                    else
                      if _pc <= 1322 then
                        if v7[2] < 2 then
                          _pc = 1332
                        else
                          _pc = 1286
                        end
                      else
                        v8 = v8 / v9
                        v9 = Atlas.Config.rbc.preset == "Blue"
                        if v9 then
                          _pc = 1102
                        else
                          _pc = 1153
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1343 then
                    if _pc <= 1338 then
                      if _pc <= 1332 then
                        v7 = { v3.Zone, 2 }
                        k2 = true
                        _pc = 1307
                      else
                        v2.Quests["White Pollen"] = true
                        _pc = 709
                      end
                    else
                      if _pc <= 1340 then
                        v2.Quests["Red Pollen"] = true
                        _pc = 709
                      else
                        if v3.Color ~= Atlas.Config.rbc.preset then
                          _pc = 1145
                        else
                          _pc = 1199
                        end
                      end
                    end
                  else
                    if _pc <= 1352 then
                      if _pc <= 1348 then
                        v2 = nil
                        if Atlas.Config.rbc.materials then
                          _pc = 1125
                        else
                          _pc = 1290
                        end
                      else
                        v7 = { v3.Zone, 3 }
                        k2 = true
                        _pc = 1307
                      end
                    else
                      v8 = v3.Type == "Make Honey"
                      if (v8 or v3.Type == "Collect Pollen") and not (v3.Color or v3.Zone) then
                        _pc = 989
                      else
                        _pc = 1437
                      end
                    end
                  end
                end
              else
                if _pc <= 1391 then
                  if _pc <= 1377 then
                    if _pc <= 1365 then
                      if _pc <= 1361 then
                        if not v7 then
                          local _colorKey = (v58 and v58[1]) or Atlas.Config.rbc.preset or "Blue"
                          local _lowCol = string.lower(tostring(_colorKey))
                          local _bestF = Atlas.Config.rbc["best" .. _lowCol .. "field"]
                          if type(_bestF) ~= "string" then
                            local _list = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers[_lowCol .. "fields"]
                            _bestF = (type(_list) == "table" and _list[1]) or "Rose Field"
                          end
                          v7 = { _bestF, 4 }
                        end
                        v71.range = k2
                        if v2 then
                          _pc = 1237
                        else
                          _pc = 709
                        end
                      else
                        now2 = nil
                        v76 = nil
                        v73 = k
                        if v73 then
                          _pc = 1435
                        else
                          _pc = 1008
                        end
                      end
                    else
                      if _pc <= 1369 then
                        k2 = true
                        if k3 then
                          _pc = 1238
                        else
                          _pc = 1307
                        end
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k6 = _gv0
                          v5 = _gv1
                          _pc = 1420
                        else
                          _pc = 1407
                        end
                      end
                    end
                  else
                    if _pc <= 1383 then
                      if _pc <= 1378 then
                        if v10 then
                          _pc = 1411
                        else
                          _pc = 1440
                        end
                      else
                        if v3.Color and not v58 then
                          _pc = 1086
                        else
                          _pc = 1314
                        end
                      end
                    else
                      if _pc <= 1388 then
                        if k[k4] < 1 then
                          _pc = 1051
                        else
                          _pc = 1307
                        end
                      else
                        k = _c1_2(v, now)
                        v20 = {}
                        if v73 and not v73.Alive then
                          _pc = 1308
                        else
                          _pc = 1348
                        end
                      end
                    end
                  end
                else
                  if _pc <= 1411 then
                    if _pc <= 1401 then
                      if _pc <= 1398 then
                        v73 = nil
                        _pc = 1348
                      else
                        k2 = 44
                        if k2 then
                          _pc = 1361
                        else
                          _pc = 1222
                        end
                      end
                    else
                      if _pc <= 1407 then
                        table.remove(_forStack)
                        if k then
                          _pc = 1365
                        else
                          _pc = 1440
                        end
                      else
                        k6, v5, v25 = pairs(Atlas.State.Trackers.cog)
                        k = nil
                        k2 = nil
                        table.insert(_forStack, _prepGenIter(k6, v5, v25))
                        _pc = 1377
                      end
                    end
                  else
                    if _pc <= 1420 then
                      if _pc <= 1419 then
                        if v73 then
                          _pc = 1214
                        else
                          _pc = 1008
                        end
                      else
                        if Atlas.State.FieldTokens[Atlas.Movement.RawHelper(v5.Pos)] then
                          _pc = 1104
                        else
                          _pc = 1377
                        end
                      end
                    else
                      if v73 then
                        _pc = 1435
                      else
                        _pc = 1062
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 1509 then
                if _pc <= 1446 then
                  if _pc <= 1435 then
                    if _pc <= 1428 then
                      if _pc <= 1426 then
                        v8 = Atlas.Player.LocalPlayer.CoreStats.Pollen.Value
                        v9 = Atlas.Player.LocalPlayer.CoreStats.Capacity.Value
                        k3 = v8 > v3.Amount
                        if k3 then
                          _pc = 1369
                        else
                          _pc = 1327
                        end
                      else
                        if 1 < k2 then
                          _pc = 1398
                        else
                          _pc = 1348
                        end
                      end
                    else
                      if _pc <= 1431 then
                        if v58[1] ~= "Red" then
                          _pc = 1256
                        else
                          _pc = 1123
                        end
                      else
                        if v73.Pos then
                          _pc = 1094
                        else
                          _pc = 1019
                        end
                      end
                    end
                  else
                    if _pc <= 1440 then
                      if _pc <= 1437 then
                        if v3.Type ~= "Convert Pollen" then
                          _pc = 1053
                        else
                          _pc = 1426
                        end
                      else
                        if v73 then
                          _pc = 1435
                        else
                          _pc = 1008
                        end
                      end
                    else
                      if _pc <= 1444 then
                        k2 = true
                        if v3.MonsterType ~= "Cogmower" then
                          _pc = 1307
                        else
                          _pc = 987
                        end
                      else
                        table.remove(_forStack)
                        _pc = 1310
                      end
                    end
                  end
                else
                  if _pc <= 1475 then
                    if _pc <= 1464 then
                      if _pc <= 1456 then
                        _pc = 1464
                      else
                        now = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                        k8 = now.RoboChallenges.ActiveChallenge
                        if k8 and k8.RoundState ~= "Complete" then
                          _pc = 1253
                        else
                          _pc = 1475
                        end
                      end
                    else
                      if _pc <= 1473 then
                        return true
                      else
                        Atlas.TaskManager.tasks.rbc = nil
                        return
                      end
                    end
                  else
                    if _pc <= 1493 then
                      if _pc <= 1492 then
                        return true
                      else
                        if Atlas.Config.toys.enabled then
                          _pc = 921
                        else
                          _pc = 916
                        end
                      end
                    else
                      table.remove(_forStack)
                      v71 = { ignoremats = true, ignoremask = true }
                      v = v66.ActiveQuest.Tasks
                      k2 = v8.Honeycomb
                      v8, v9, v10 = pairs(v66.ActiveBees)
                      v57 = nil
                      table.insert(_forStack, _prepGenIter(v8, v9, v10))
                      _pc = 834
                    end
                  end
                end
              else
                if _pc <= 1588 then
                  if _pc <= 1574 then
                    if _pc <= 1567 then
                      if _pc <= 1535 then
                        table.remove(_forStack)
                        do local _i, _s, _c = ipairs(Atlas.TaskManager.fallback); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 119
                      else
                        Atlas.TaskManager.tasks.rbc = v71
                        return
                      end
                    else
                      if _pc <= 1571 then
                        if v.name ~= "interrupt" then
                          _pc = 1578
                        else
                          _pc = 114
                        end
                      else
                        v68 = v
                        _pc = 114
                      end
                    end
                  else
                    if _pc <= 1584 then
                      if _pc <= 1578 then
                        if v.name ~= "toys" then
                          _pc = 1588
                        else
                          _pc = 1574
                        end
                      else
                        v69 = v
                        _pc = 114
                      end
                    else
                      if v.name ~= "stacker" then
                        _pc = 114
                      else
                        _pc = 1584
                      end
                    end
                  end
                else
                  if _pc <= 1622 then
                    if _pc <= 1615 then
                      if _pc <= 1592 then
                        v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                        v66 = v8.RoboChallenges.ActiveChallenge
                        if v66 and v66.RoundState ~= "Complete" then
                          _pc = 1621
                        else
                          _pc = 1615
                        end
                      else
                        Atlas.TaskManager.tasks.rbc = k3
                        return
                      end
                    else
                      if _pc <= 1621 then
                        if v66.RoundState ~= "Lost" then
                          _pc = 20
                        else
                          _pc = 1567
                        end
                      else
                        if k2 then
                          _pc = 210
                        else
                          _pc = 217
                        end
                      end
                    end
                  else
                    if _pc <= 1624 then
                      if _pc <= 1623 then
                        if v58 then
                          _pc = 441
                        else
                          _pc = 378
                        end
                      else
                        if k and v69.fn(Atlas.TaskManager.context, true) then
                          _pc = 930
                        else
                          _pc = 926
                        end
                      end
                    else
                      if v9 then
                        _pc = 1133
                      else
                        _pc = 1153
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
  end)(Atlas.Features.EquipGear, _R[6], _R[7], Atlas.Features.SetTaskContext)
  Atlas.TaskManager:Add("rbc", task_Rbc, _R[5], "rbc")
  return
end

function M.registerStart(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local task_Rbcstart
  Atlas.State.RBCNextCheck = nil
  Atlas.State.Timers.rbcstart = function()
    Atlas.State.RBCNextCheck = nil
    Atlas.TaskManager:Cancel("rbcstart", Atlas.Config.rbc.enabled, Atlas.TaskManager.task1, "cancelled", true)
    return
  end
  Atlas.Features.CheckRBCStart = function(p1, p2)
    local v2, v3, v4
    if p1 then
      if not p2 then
        p2 = p1.RoboChallenges.ActiveChallenge
      end
    else
      p1 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
      if not p2 then
        p2 = p1.RoboChallenges.ActiveChallenge
      end
    end
    if Atlas.Player.BeeCount < 25 then
      return
    elseif Atlas.ClientStatCache(Atlas.Modules.StatReqs, p1, { Type = "Completed Quests", Name = "Robo1" }) then
      if p2 then
        v2 = p2.RoundState == "Running"
        if v2 then
          return v2
        else
          v3 = Atlas.Config.rbc.disableround
          if v3 then
            v4 = p2.FinishedRound
            if not v4 then
              v4 = 0
            end
            v3 = v4 + 1 >= Atlas.Config.rbc.minround
          end
          return not v3
        end
      else
        v2 = p1.Eggs.RoboPass
        if v2 and 0 < v2 then
          return true
        else
          if 30 <= Atlas.Player.BeeCount and Atlas.Config.rbc.buypass then
            v2 = p1.Eggs.Ticket
            if v2 and 50 <= v2 then
              if Atlas.Config.rbc.passcooldown ~= 0 then
                if Atlas.Data.RBCData.pass then
                  if Atlas.Config.rbc.passcooldown * 60 < os.clock() - Atlas.Data.RBCData.pass then
                    return "buy"
                  else
                    return
                  end
                else
                  return "buy"
                end
              else
                return "buy"
              end
            end
          end
          return
        end
      end
    else
      return
    end
  end

  -- === Task: rbcstart ===
  task_Rbcstart = (function(_c1_1, _c1_2)
    return function(ctx)
      local k, v5, now, v7, v8, v9, v10, v11, v12, v36, v38, v39
      local v40
      local _forStack_1 = {}
      local _pc_1 = 16
      while _pc_1 do
        if _pc_1 <= 365 then
          if _pc_1 <= 224 then
            if _pc_1 <= 117 then
              if _pc_1 <= 69 then
                if _pc_1 <= 36 then
                  if _pc_1 <= 16 then
                    if _pc_1 <= 7 then
                      if ctx.cancelled or not (os.clock() - now < 4) then
                        _pc_1 = 656
                      else
                        _pc_1 = 36
                      end
                    else
                      if Atlas.State.RBCNextCheck and os.clock() < Atlas.State.RBCNextCheck then
                        _pc_1 = 654
                      else
                        _pc_1 = 41
                      end
                    end
                  else
                    v36 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "RoboPass" })
                    if v36 then
                      _pc_1 = 682
                    else
                      _pc_1 = 670
                    end
                  end
                else
                  if _pc_1 <= 41 then
                    v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                    v9 = v8.RoboChallenges.ActiveChallenge
                    if v9 and v9.RoundState == "Running" then
                      _pc_1 = 69
                    else
                      _pc_1 = 635
                    end
                  else
                    Atlas.TaskManager.tasks.rbc = true
                    return true
                  end
                end
              else
                if _pc_1 <= 78 then
                  if _pc_1 <= 72 then
                    Atlas.State.RBCNextCheck = os.clock() + 300
                    return
                  else
                    if k ~= "buy" then
                      _pc_1 = 597
                    else
                      _pc_1 = 608
                    end
                  end
                else
                  if _pc_1 <= 96 then
                    if _c1_1(ctx, v38) then
                      _pc_1 = 524
                    else
                      _pc_1 = 532
                    end
                  else
                    Atlas.UI.Console.status(nil, "Starting RBC Round", v9.Round + 1)
                    _pc_1 = 504
                  end
                end
              end
            else
              if _pc_1 <= 146 then
                if _pc_1 <= 133 then
                  if _pc_1 <= 125 then
                    Atlas.UI.Console.status(nil, "Starting Robo Bear Challenge")
                    _pc_1 = 504
                  else
                    v8 = Atlas.Modules.NPCTypes["Robo Bear"].Model
                    if v9 then
                      _pc_1 = 117
                    else
                      _pc_1 = 125
                    end
                  end
                else
                  if _pc_1 <= 137 then
                    v39, v40 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
                    k = not v40
                    if v40 then
                      _pc_1 = 474
                    else
                      _pc_1 = 146
                    end
                  else
                    if k then
                      _pc_1 = 265
                    else
                      _pc_1 = 192
                    end
                  end
                end
              else
                if _pc_1 <= 192 then
                  if _pc_1 <= 177 then
                    return true
                  else
                    k = v8.Eggs.Cog
                    if k and (50 <= k and Atlas.Services.RunService.Heartbeat:Wait()) then
                      _pc_1 = 345
                    else
                      _pc_1 = 133
                    end
                  end
                else
                  if _pc_1 <= 218 then
                    return true
                  else
                    if ctx.cancelled or not (os.clock() - now < 90 and (v40 or 0) < 10 and Atlas.Services.RunService.Heartbeat:Wait()) then
                      _pc_1 = 244
                    else
                      _pc_1 = 227
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 326 then
              if _pc_1 <= 294 then
                if _pc_1 <= 244 then
                  if _pc_1 <= 227 then
                    _c1_2("rbcstart", v7)
                    v39, v40 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
                    _pc_1 = 224
                  else
                    if ctx.cancelled then
                      _pc_1 = 218
                    else
                      _pc_1 = 192
                    end
                  end
                else
                  if _pc_1 <= 265 then
                    Atlas.UI.Console.status(true, "Maintaining 10x Precision")
                    Atlas.Movement.GetFieldAtPos("Rose Field")
                    now = os.clock()
                    v7 = { ignoremask = true, ignoremats = true }
                    _pc_1 = 224
                  else
                    v11 = v8.Eggs.Cog > 100
                    if v11 then
                      _pc_1 = 357
                    else
                      _pc_1 = 344
                    end
                  end
                end
              else
                if _pc_1 <= 308 then
                  if _pc_1 <= 306 then
                    v11 = v10 < 5
                    if v11 then
                      _pc_1 = 391
                    else
                      _pc_1 = 344
                    end
                  else
                    return true
                  end
                else
                  if _pc_1 <= 321 then
                    Atlas.UI.Console.error("Failed to buy", v7.drive)
                    _pc_1 = 388
                  else
                    v12 = { Category = "Bundle", Type = "Robo Bear " .. v7.drive .. " Drive", Amount = 1 }
                    if Atlas.Modules:CanPurchase(v12, v8) then
                      _pc_1 = 337
                    else
                      _pc_1 = 133
                    end
                  end
                end
              end
            else
              if _pc_1 <= 352 then
                if _pc_1 <= 344 then
                  if _pc_1 <= 337 then
                    Atlas.UI.Console.status(nil, "Buying", v7.drive, "Drive")
                    if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.DigitalBeeShop, "Digital Bee Shop") then
                      _pc_1 = 375
                    else
                      _pc_1 = 308
                    end
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      _pc_1 = 371
                    else
                      _pc_1 = 386
                    end
                  end
                else
                  if _pc_1 <= 345 then
                    k, v5, now = pairs(Atlas.Config.rbc.buydrives)
                    v7 = nil
                    table.insert(_forStack_1, _prepGenIter(k, v5, now))
                    _pc_1 = 344
                  else
                    v11 = not v7
                    if v7 then
                      _pc_1 = 365
                    else
                      _pc_1 = 370
                    end
                  end
                end
              else
                if _pc_1 <= 357 then
                  if _pc_1 <= 354 then
                    v10 = 0
                    _pc_1 = 306
                  else
                    v11 = v8.RoboChallenges.HighestRound > 14
                    _pc_1 = 683
                  end
                else
                  if _pc_1 <= 361 then
                    v7 = { drive = k, amount = v10 }
                    _pc_1 = 344
                  else
                    v11 = k ~= "Glitched"
                    if v11 then
                      _pc_1 = 401
                    else
                      _pc_1 = 344
                    end
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 504 then
            if _pc_1 <= 401 then
              if _pc_1 <= 386 then
                if _pc_1 <= 371 then
                  if _pc_1 <= 370 then
                    if v11 then
                      _pc_1 = 361
                    else
                      _pc_1 = 344
                    end
                  else
                    v10 = v8.Eggs[k .. "Drive"]
                    if v10 then
                      _pc_1 = 306
                    else
                      _pc_1 = 354
                    end
                  end
                else
                  if _pc_1 <= 375 then
                    task.wait(0.25)
                    Atlas.UI.Console.status(true)
                    if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", v12) then
                      _pc_1 = 393
                    else
                      _pc_1 = 321
                    end
                  else
                    table.remove(_forStack_1)
                    if v7 then
                      _pc_1 = 326
                    else
                      _pc_1 = 133
                    end
                  end
                end
              else
                if _pc_1 <= 391 then
                  if _pc_1 <= 388 then
                    _pc_1 = 192
                  else
                    v11 = k ~= "Glitched"
                    if v11 then
                      _pc_1 = 352
                    else
                      _pc_1 = 294
                    end
                  end
                else
                  if _pc_1 <= 393 then
                    task.wait(0.25)
                    v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                    _pc_1 = 388
                  else
                    v11 = v7.drive == "Glitched"
                    if v11 or v10 < v7.amount then
                      _pc_1 = 361
                    else
                      _pc_1 = 344
                    end
                  end
                end
              end
            else
              if _pc_1 <= 424 then
                if _pc_1 <= 411 then
                  if _pc_1 <= 404 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc_1 = 424
                  else
                    Atlas.UI.Console.error("Failed to open Robo Bear dialog")
                    Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.rbc.enabled, false)
                    return
                  end
                else
                  if _pc_1 <= 417 then
                    task.wait(0.2)
                    Atlas.State.Quests.rbc = os.clock()
                    return true
                  else
                    if ctx.cancelled or v7.Visible or not (os.clock() - now < 2) then
                      _pc_1 = 469
                    else
                      _pc_1 = 404
                    end
                  end
                end
              else
                if _pc_1 <= 474 then
                  if _pc_1 <= 469 then
                    if ctx.cancelled or v7.Visible then
                      _pc_1 = 417
                    else
                      _pc_1 = 411
                    end
                  else
                    k = v40 < 10
                    if k or os.time() - v39 > 30 then
                      _pc_1 = 265
                    else
                      _pc_1 = 192
                    end
                  end
                else
                  if _pc_1 <= 486 then
                    Atlas.ClientStatCache(Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, v8)
                    now = os.clock()
                    v7 = Atlas.State.GuiRefs.Dialog
                    _pc_1 = 424
                  else
                    if Atlas.Movement.WalkTo(ctx, v8.Platform.Position, "Robo Bear") then
                      _pc_1 = 486
                    else
                      _pc_1 = 177
                    end
                  end
                end
              end
            end
          else
            if _pc_1 <= 629 then
              if _pc_1 <= 572 then
                if _pc_1 <= 532 then
                  if _pc_1 <= 524 then
                    return true
                  else
                    _pc_1 = 535
                  end
                else
                  if _pc_1 <= 535 then
                    if Atlas.Config.rbc.precise and (Atlas.Config.rbc.precisemin == 1 or v9 and Atlas.Config.rbc.precisemin <= v9.Round) then
                      _pc_1 = 137
                    else
                      _pc_1 = 192
                    end
                  else
                    return true
                  end
                end
              else
                if _pc_1 <= 597 then
                  if _pc_1 <= 586 then
                    v38 = Atlas.Config.rbc[string.lower(Atlas.Config.rbc.preset) .. "tool"]
                    if Atlas.Config.rbc.tool and not Atlas.Player.Character:FindFirstChild(v38) then
                      _pc_1 = 96
                    else
                      _pc_1 = 535
                    end
                  else
                    v38 = Atlas.Config.rbc[string.lower(Atlas.Config.rbc.preset) .. "mask"]
                    if Atlas.Config.rbc.mask and not (Atlas.Player.Character:FindFirstChild(v38) or not _c1_1(ctx, v38)) then
                      _pc_1 = 572
                    else
                      _pc_1 = 586
                    end
                  end
                else
                  if _pc_1 <= 608 then
                    if Atlas.Features.DoToy(ctx, { Name = "Robo Pass Dispenser", Position = workspace.Toys["Robo Pass Dispenser"].Platform.Position }) then
                      _pc_1 = 629
                    else
                      _pc_1 = 640
                    end
                  else
                    return true
                  end
                end
              end
            else
              if _pc_1 <= 656 then
                if _pc_1 <= 640 then
                  if _pc_1 <= 635 then
                    k = Atlas.Features.CheckRBCStart(v8, v9)
                    if k then
                      _pc_1 = 78
                    else
                      _pc_1 = 72
                    end
                  else
                    now = os.clock()
                    _pc_1 = 7
                  end
                else
                  if _pc_1 <= 654 then
                    return
                  else
                    return true
                  end
                end
              else
                if _pc_1 <= 677 then
                  if _pc_1 <= 670 then
                    if 0 ~= 0 then
                      _pc_1 = 656
                    else
                      _pc_1 = 677
                    end
                  else
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc_1 = 7
                  end
                else
                  if _pc_1 <= 682 then
                    if v36 ~= 0 then
                      _pc_1 = 656
                    else
                      _pc_1 = 677
                    end
                  else
                    if v11 then
                      _pc_1 = 352
                    else
                      _pc_1 = 344
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.EquipGear, Atlas.Features.SetTaskContext)
  Atlas.TaskManager:Add("rbcstart", task_Rbcstart, _R[5], "rbcstart")
  return
end

return M
