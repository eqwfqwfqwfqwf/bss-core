-- ============================================================================
-- Atlas BSS :: startup.lua
-- Beequip/Sticker inventory cache, Avatar thumbnails, WebSocket connect, background loops & ConfigApply
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _newCell, _prepGenIter = _RT._openUpv, _RT._newCell, _RT._prepGenIter
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end

  local v7, v8, v9, v10, v11, v12, v13, v14, v17, v18, v19, v20
  local v21, v22, v23, i, item, i2, v58, i3, item2, k, v, k2
  local v2, k3, v3, k4, v4, i4, item3, i5, item4, i6, item5, k5
  local v5, i7, item6, i8, item7, v94, i9, item8, i10, item9, k6, v6
  local k7, v15, v168, v169, v170, v171, v172, v173
  local _forStack = {}
  local _pc = 20525
  while _pc do
    if _pc <= 26312 then
      if _pc <= 21216 then
        if _pc <= 19553 then
          if _pc <= 18724 then
            if _pc <= 18039 then
              if _pc <= 17897 then
                if _pc <= 17846 then
                  table.remove(_forStack)
                  _R[6] = math.floor(Atlas.Player.LocalPlayer.CoreStats.Honey.Value / 50000)
                  if 1 <= _R[6] then
                    _pc = 34608
                  else
                    _pc = 24882
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v2 = _gv1
                    _pc = 28171
                  else
                    _pc = 20257
                  end
                end
              else
                v18 = nil
                _pc = 33154
              end
            else
              if _pc <= 18417 then
                if _pc <= 18377 then
                  v13 = Atlas.Services.GetService("RbxAnalyticsService"):GetClientId()
                  _pc = 30939
                else
                  if v58.IsMine and 0.1 < v58.GrowthPercent then
                    _pc = 30918
                  else
                    _pc = 33004
                  end
                end
              else
                v7 = (function(_u1_1, _c1_2, _c1_3, _c1_4)
                  return function()
                    if not _u1_1[1][_u1_1[2]] then
                      Atlas.Net.MainSocket:Send(_c1_2)
                      _u1_1[1][_u1_1[2]] = true
                    end
                    Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "eviction_cell", x = _c1_3, y = _c1_4 }))
                    return
                  end
                end)(_openUpv(_uv, _R, 16), v12, v172, v173)
                task.spawn(v7)
                _pc = 22184
              end
            end
          else
            if _pc <= 18978 then
              if _pc <= 18975 then
                if _pc <= 18819 then
                  if not Atlas.Net.MainSocket and os.clock() - _R[6] < 4 then
                    _pc = 31023
                  else
                    _pc = 24648
                  end
                else
                  v10 = 1
                  _pc = 23861
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i10 = _gv0
                  item9 = _gv1
                  _pc = 33759
                else
                  _pc = 25741
                end
              end
            else
              if _pc <= 19132 then
                if _pc <= 19129 then
                  table.remove(_forStack)
                  _pc = 20554
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k4 = _gv0
                    v4 = _gv1
                    _pc = 26080
                  else
                    _pc = 19129
                  end
                end
              else
                do local _i, _s, _c = pairs(v6); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 21216
              end
            end
          end
        else
          if _pc <= 20525 then
            if _pc <= 20269 then
              if _pc <= 20257 then
                if _pc <= 19820 then
                  table.remove(_forStack)
                  v7 = nil
                  if v2.Mutas then
                    _pc = 32417
                  else
                    _pc = 20554
                  end
                else
                  table.remove(_forStack)
                  _pc = 20858
                end
              else
                table.remove(_forStack)
                v9 = Atlas.Player.Hive.Cells.DescendantAdded
                v7 = v9
                _R[6] = v9.Connect
                v9 = function(D)
                  local S = D
                  Atlas.Services.RunService.Heartbeat:Wait()
                  S:Destroy()
                end
                _R[6](v7, v9)
                v9 = Atlas.Player.Hive.Cells.DescendantRemoving
                v7 = v9
                _R[6] = v9.Connect
                v9 = function(D)
                  local b
                  b = D.Parent
                  while D.Parent do
                    Atlas.Services.RunService.Heartbeat:Wait()
                  end
                  while D.Parent ~= b do
                    pcall(function()
                  D.Parent = b
                end)
                    Atlas.Services.RunService.Heartbeat:Wait()
                  end
                end
                _R[6](v7, v9)
                v7 = function()
                  local _cv4 = _newCell(nil)
                  local _cv14 = _newCell(nil)
                  local k, v, v5, v6, folder, k2, v2, v13, v15, v19, mod, mod2
                  mod = require(game.ReplicatedStorage.LocalAnimation.LocalBees)
                  mod2 = require(game.ReplicatedStorage.LocalAnimation.LocalBees.LocalBeeAnimator)
                  v6 = _RT.getUpvalue(mod.GetByFEID, 1)
                  if type(v6) ~= "table" then v6 = {} end
                  v13 = {}
                  if next(v6) then
                    folder = Instance.new("Folder")
                    folder.Name = "Bees2"
                    folder.Parent = workspace
                    for k, v in pairs(v6) do
                      if v.FlyingEntity.Alive then
                        v5 = v.Body:Clone()
                        v5.Parent = folder
                        v13[k] = table.clone(v)
                        v13[k].Body = v5
                      end
                    end
                    debug.setupvalue(mod.GetByFEID, 1, {})
                    _cv4[3] = 0
                    _cv14[3] = 0
                    for v5 in pairs(v13) do
                      _cv14[3] = _cv14[3] + 1
                    end
                    v15 = {}
                    for k2, v2 in pairs(v13) do
                      v15[v2] = v2.FlyingEntity.Pos
                    end
                    v5 = Atlas.Services.RunService.RenderStepped
                    v = v5
                    k = v5.Connect
                    v5 = (function(_u2_1, _u2_2)
                      return function(D)
                        local a = D
                        _u2_1[3] += a
                        if _u2_1[3] >= 0.016129032258064516 then
                          D = _u2_1[3]
                          _u2_1[3] = 0
                          local I, a, h = table.create(_u2_2[3]), table.create(_u2_2[3]), pairs
                          for _, b in h(v13) do
                            if not (b.FlyingEntity.Pos) then
                              b.FlyingEntity.Pos = v15[b]
                            end
                            Atlas.ClientStatCache(mod2.Update, b, D)
                            local S, E = pcall(Atlas.ClientStatCache, mod.UpdatePositioning, b, D)
                            if S then
                              if E then
                                v15[b] = E.Position
                                table.insert(I, b.Body)
                                table.insert(a, E)
                              end
                            end
                          end
                          workspace:BulkMoveTo(I, a, Enum.BulkMoveMode.FireCFrameChanged)
                        end
                      end
                    end)(_cv4, _cv14)
                    k(v, v5)
                    _cv4 = _newCell(_cv4[3])
                    _cv14 = _newCell(_cv14[3])
                  end
                  workspace.Bees:ClearAllChildren()
                  v19 = function(D)
                    local S = D
                    Atlas.Services.RunService.Heartbeat:Wait()
                    S:Destroy()
                  end
                  Atlas.ConnectionManager:Add("Freeze Bees", workspace.Bees.ChildAdded:Connect(v19))
                  return
                end
                pcall(v7)
                do
                  local _pl = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
                    or _RT.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
                  v58 = table.pack(type(_pl) == "table" and _pl or {})
                end
                do local _i, _s, _c = ipairs(table.unpack(v58, 1, v58.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 33004
              end
            else
              if _pc <= 20323 then
                if _pc <= 20285 then
                  v10 = 1
                  _pc = 20607
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k6 = _gv0
                    v6 = _gv1
                    _pc = 19553
                  else
                    _pc = 33314
                  end
                end
              else
                if _R[6] ~= 1 then
                  _pc = 21471
                else
                  _pc = 36111
                end
              end
            end
          else
            if _pc <= 20818 then
              if _pc <= 20607 then
                if _pc <= 20554 then
                  v17["x" .. v13 .. "y" .. v14] = { type = v2.Type, gifted = v20, mutation = v7, level = v2.Lvl }
                  _pc = 17897
                else
                  v7.limit = v10
                  v10 = v23 > 5
                  if v10 then
                    _pc = 20818
                  else
                    _pc = 37325
                  end
                end
              else
                v10 = 5
                _pc = 38470
              end
            else
              if _pc <= 20952 then
                if _pc <= 20858 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 21316
                  else
                    _pc = 32326
                  end
                else
                  v171 = (function(_c1_1, _c1_2)
                    return function(D)
                      local B = D
                      if B ~= _c1_1.Value then
                        _c1_2.Value = _c1_1.Value
                      end
                    end
                  end)(v11, item)
                  _R[6] = item.Changed:Connect(v171)
                  _pc = 30185
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k7 = _gv0
                  v15 = _gv1
                  _pc = 30833
                else
                  _pc = 22428
                end
              end
            end
          end
        end
      else
        if _pc <= 23233 then
          if _pc <= 22184 then
            if _pc <= 21765 then
              if _pc <= 21471 then
                if _pc <= 21316 then
                  do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 17897
                else
                  Atlas.ConfigApply = function(p1, p2, keepSession)
                    local i, v5, v6, i2, v8, v9, v10, v11, v12, v13, v14, v15
                    local v16, v18, v20, v32
                    if p2 == nil then
                      p2 = Atlas.State.IsRunning
                    end
                    Atlas.State.SuppressConfigSave = true
                    Atlas.UI.Controls.ToggleSwitch(p1.home.stop_everything, true)
                    if Atlas.UI.ActiveBeeSelect then
                      Atlas.UI.ActiveBeeSelect[1]:Destroy()
                      Atlas.UI.ActiveBeeSelect = nil
                    end
                    if not (keepSession and Atlas.ThreadManager:Get("stats")) then
                      Atlas.State.SessionStartTime = os.clock()
                      Atlas.State.SessionStartHoney = Atlas.Player.LocalPlayer.CoreStats.Honey.Value
                      Atlas.UI.Console.clear()
                      Atlas.UI.Console.log("Started")
                      Atlas.ThreadManager:Cancel("stats")
                      v32 = function()
                        local v2, v9, v10, v11, v13, v14, v16, v17, v19
                        v2 = p1.home
                        v9 = Atlas.Player.LocalPlayer.CoreStats.Honey
                        v10 = workspace.ServerTime
                        v11 = v2.uptime
                        v13 = v2.server_uptime
                        v14 = v2.session_honey
                        v16 = v2.honey_per_hour
                        while true do
                          v17 = os.clock() - Atlas.State.SessionStartTime
                          v19 = v9.Value - Atlas.State.SessionStartHoney
                          local _srvSec = type(v10.Value) == "number" and v10.Value or 0
                          local _honey = type(v19) == "number" and v19 or 0
                          v11.Text = "Uptime: " .. string.format("%02i:%02i:%02i", math.floor(v17 / 60 / 60), math.floor(v17 / 60 % 60), math.floor(v17 % 60))
                          v13.Text = "Server Uptime: " .. string.format("%02i:%02i:%02i", math.floor(_srvSec / 60 / 60), math.floor(_srvSec / 60 % 60), math.floor(_srvSec % 60))
                          v14.Text = "Session Honey: " .. Atlas.Utils.FormatNumber(_honey)
                          v16.Text = "Honey Per Hour: " .. Atlas.Utils.FormatNumber(_honey / math.max(v17, 0.001) * 3600)
                          task.wait(1)
                        end
                      end
                      Atlas.ThreadManager:Add("stats", v32)
                    end
                    local _okApply, _errApply = pcall(function()
                    v8 = p1.farming
                    v9 = Atlas.Config.puffshrooms
                    v10 = Atlas.Config.autofarm
                    v11 = Atlas.Config.beesmas
                    v12 = Atlas.Config.convert
                    v14 = Atlas.Config.sprouts
                    v15 = Atlas.Config.face
                    v16 = Atlas.Config.misc
                    for i = 1, 3 do
                      if not Atlas.State.FieldTokens[v10["field" .. i]] then
                        v10["field" .. i] = "Dandelion Field"
                      end
                    end
                    Atlas.UI.Controls.SetDropdown(v8.field1, v10.field1)
                    Atlas.UI.Controls.SetDropdown(v8.field2, v10.field2)
                    Atlas.UI.Controls.SetDropdown(v8.field3, v10.field3)
                    Atlas.UI.Controls.SetSlider(v8.fieldinterval, v10.fieldinterval)
                    Atlas.UI.Controls.ToggleSwitch(v8.autofarm, v10.enabled)
                    Atlas.UI.Controls.ToggleSwitch(v8.sprinklers, v10.sprinklers)
                    Atlas.UI.Controls.ToggleSwitch(v8.autodig, v10.autodig)
                    Atlas.UI.Controls.ToggleSwitch(v8.scorching, v10.scorching)
                    Atlas.UI.Controls.SetSlider(v8.scorchingscore, v10.scorchingscore)
                    Atlas.UI.Controls.ToggleSwitch(v8.xflame, v10.xflame)
                    Atlas.UI.Controls.SetSlider(v8.xflametokens, v10.xflametokens)
                    Atlas.UI.Controls.ToggleSwitch(v8.pop, v10.pop)
                    Atlas.UI.Controls.ToggleSwitch(v8.gummy, v10.gummy)
                    Atlas.UI.Controls.ToggleSwitch(v8.blooms, v10.blooms)
                    Atlas.UI.Controls.ToggleSwitch(v8.petals, v10.petals)
                    Atlas.UI.Controls.ToggleSwitch(v8.bubbles, v10.bubbles)
                    Atlas.UI.Controls.ToggleSwitch(v8.coconuts, v10.coconuts)
                    Atlas.UI.Controls.ToggleSwitch(v8.combococonuts, v10.combococonuts)
                    Atlas.UI.Controls.SetSlider(v8.comboamount, v10.comboamount)
                    Atlas.UI.Controls.ToggleSwitch(v8.combofield, v10.combofield)
                    Atlas.UI.Controls.ToggleSwitch(v8.dupedtokens, v10.dupedtokens)
                    Atlas.UI.Controls.ToggleSwitch(v8.smileyboosts, v10.smileyboosts)
                    Atlas.UI.Controls.ToggleSwitch(v8.flames, v10.flames)
                    Atlas.UI.Controls.ToggleSwitch(v8.fuzzbombs, v10.fuzzbombs)
                    Atlas.UI.Controls.ToggleSwitch(v8.leaves, v10.leaves)
                    Atlas.UI.Controls.ToggleSwitch(v8.marks, v10.marks)
                    Atlas.UI.Controls.ToggleSwitch(v8.precise, v10.precise)
                    Atlas.UI.Controls.ToggleSwitch(v8.precisemark, v10.precisemark)
                    Atlas.UI.Controls.ToggleSwitch(v8.precisemarkstand, v10.precisemarkstand)
                    Atlas.UI.Controls.ToggleSwitch(v8.showers, v10.showers)
                    Atlas.UI.Controls.ToggleSwitch(v8.clouds, v10.clouds)
                    Atlas.UI.Controls.ToggleSwitch(v8.balloons, v10.balloons)
                    Atlas.UI.Controls.ToggleSwitch(v8.ignorehoney, v10.ignorehoney)
                    Atlas.UI.Controls.SetDropdown(v8.priority, v10.priority)
                    Atlas.UI.Controls.SetDropdown(v8.dupedtokens2, v10.dupedtokens2)
                    Atlas.UI.Controls.SetDropdown(v8.sprinklerpos, v10.sprinklerpos)
                    Atlas.UI.Controls.ToggleSwitch(v8.honey, v12.honey)
                    Atlas.UI.Controls.SetSlider(v8.honeyat, v12.honeyat)
                    Atlas.UI.Controls.ToggleSwitch(v8.balloon, v12.balloon)
                    Atlas.UI.Controls.SetSlider(v8.balloonat, v12.balloonat)
                    Atlas.UI.Controls.ToggleSwitch(v8.wait, v12.wait)
                    Atlas.UI.Controls.SetSlider(v8.waittime, v12.waittime)
                    Atlas.UI.Controls.ToggleSwitch(v8.precisestand, v12.precisestand)
                    Atlas.UI.Controls.SetSlider(v8.precisestandat, v12.precisestandat)
                    Atlas.UI.Controls.ToggleSwitch(v8.coconut, v12.coconut)
                    Atlas.UI.Controls.SetSlider(v8.coconutat, v12.coconutat)
                    Atlas.UI.Controls.ToggleSwitch(v8.instant, v12.instant)
                    Atlas.UI.Controls.SetDropdown(v8.instants, v12.instants)
                    Atlas.UI.Controls.ToggleSwitch(v8.honeymask, v12.honeymask)
                    Atlas.UI.Controls.SetDropdown(v8.defaultmask, v12.defaultmask)
                    Atlas.UI.Controls.ToggleSwitch(v8.festivegift, v12.festivegift)
                    Atlas.UI.Controls.ToggleSwitch(v8.convertfield, v12.convertfield)
                    Atlas.UI.Controls.ToggleSwitch(v8.balloonbag, v12.balloonbag)
                    Atlas.UI.Controls.ToggleSwitch(v8.balloonbloat, v12.balloonbloat)
                    Atlas.UI.Controls.ToggleSwitch(v8.enzymes, v12.enzymes)
                    Atlas.UI.Controls.ToggleSwitch(v8.resetconvert, v12.resetconvert)
                    Atlas.UI.Controls.ToggleSwitch(v8.guiding, v10.guiding)
                    Atlas.UI.Controls.SetDropdown(v8.guidingfieldsbl, v10.guidingfieldsbl)
                    Atlas.UI.Controls.ToggleSwitch(v8.sprouts, v14.enabled)
                    Atlas.UI.Controls.SetDropdown(v8.fieldsbl2, v14.fieldsbl2)
                    Atlas.UI.Controls.SetDropdown(v8.raritybl, v14.raritybl)
                    Atlas.UI.Controls.ToggleSwitch(v8.plant, v14.plant)
                    Atlas.UI.Controls.ToggleSwitch(v8.collect, v14.collect)
                    Atlas.UI.Controls.ToggleSwitch(v8.plantday, v14.plantday)
                    Atlas.UI.Controls.ToggleSwitch(v8.plantnight, v14.plantnight)
                    Atlas.UI.Controls.SetTextBox(v8.amount, v14.amount)
                    v8.sproutsleft.Text = "Amount Left: ?"
                    if Atlas.State.IsBeesmas then
                      Atlas.UI.Controls.ToggleSwitch(v8.snowflake, v11.snowflake)
                      Atlas.UI.Controls.SetSlider(v8.snowflakeat, v11.snowflakeat)
                      Atlas.UI.Controls.ToggleSwitch(v8.honeymaskwreath, v11.honeymaskwreath)
                      Atlas.UI.Controls.ToggleSwitch(v8.coolbreeze, v11.coolbreeze)
                    end
                    Atlas.UI.Controls.ToggleSwitch(v8.balloons2, v15.balloons)
                    Atlas.UI.Controls.ToggleSwitch(v8.gballoons, v15.gballoons)
                    Atlas.UI.Controls.ToggleSwitch(v8.bubbles2, v15.bubbles)
                    Atlas.UI.Controls.ToggleSwitch(v8.gbubbles, v15.gbubbles)
                    Atlas.UI.Controls.ToggleSwitch(v8.blooms2, v15.blooms)
                    Atlas.UI.Controls.ToggleSwitch(v8.center, v15.center)
                    Atlas.UI.Controls.ToggleSwitch(v8.fires, v15.fires)
                    Atlas.UI.Controls.ToggleSwitch(v8.refresh, v15.refresh)
                    Atlas.UI.Controls.ToggleSwitch(v8.shiftlock, v15.shiftlock)
                    Atlas.UI.Controls.SetDropdown(v8.method, v15.method)
                    Atlas.UI.Controls.SetDropdown(v8.direction, v15.direction)
                    Atlas.UI.Controls.ToggleSwitch(v8.puffshrooms, v9.enabled)
                    Atlas.UI.Controls.ToggleSwitch(v8.highlvlpriority, v9.highlvlpriority)
                    Atlas.UI.Controls.ToggleSwitch(v8.maintain, v9.maintain)
                    Atlas.UI.Controls.SetSlider(v8.min, v9.min)
                    Atlas.UI.Controls.SetSlider(v8.max, v9.max)
                    Atlas.UI.Controls.SetSlider(v8.mintime, v9.mintime)
                    Atlas.UI.Controls.SetDropdown(v8.rarity, v9.rarity)
                    Atlas.UI.Controls.SetDropdown(v8.fieldsbl, v9.fieldsbl)
                    Atlas.UI.Controls.SetDropdown(v8.priorityfields, v9.priorityfields)
                    Atlas.UI.Controls.SetDropdown(v8.follow, v16.follow)
                    Atlas.UI.Controls.SetDropdown(v8.followfieldsbl, v16.followfieldsbl)
                    Atlas.UI.Controls.ToggleSwitch(v8.sprinkleronly, v16.sprinkleronly)
                    Atlas.UI.Controls.ToggleSwitch(v8.badges, v10.badges)
                    Atlas.UI.Controls.SetDropdown(v8.badgesbl, v10.badgesbl)
                    Atlas.UI.Controls.SetDropdown(v8.badgesp, v10.badgesp)
                    Atlas.UI.Controls.ToggleSwitch(v8.badgesclaim, v10.badgesclaim)
                    i = p1.combat
                    v5 = Atlas.Config.combat
                    v6 = Atlas.Config.amulet
                    Atlas.UI.Controls.ToggleSwitch(i.demonmask, v5.demonmask)
                    Atlas.UI.Controls.SetDropdown(i.dmwhitelist, v5.dmwhitelist)
                    Atlas.UI.Controls.ToggleSwitch(i.stingers, v5.stingers)
                    Atlas.UI.Controls.SetDropdown(i.stingers2, v5.stingers2)
                    Atlas.UI.Controls.ToggleSwitch(i.starsaw, v5.starsaw)
                    Atlas.UI.Controls.SetDropdown(i.starsaw2, v5.starsaw2)
                    Atlas.UI.Controls.ToggleSwitch(i.babylove, v5.babylove)
                    Atlas.UI.Controls.ToggleSwitch(i.tunnelbear, v5.tunnelbear)
                    Atlas.UI.Controls.ToggleSwitch(i.kingbeetle, v5.kingbeetle)
                    Atlas.UI.Controls.ToggleSwitch(i.kbamulet, v6.kb)
                    Atlas.UI.Controls.ToggleSwitch(i.kbamuletold, v6.kbold)
                    Atlas.UI.Controls.ToggleSwitch(i.avoidmobs, v5.avoidmobs)
                    Atlas.UI.Controls.ToggleSwitch(i.aphid, v5.aphid)
                    Atlas.UI.Controls.ToggleSwitch(i.ladybug, v5.ladybug)
                    Atlas.UI.Controls.ToggleSwitch(i.beetle, v5.beetle)
                    Atlas.UI.Controls.ToggleSwitch(i.spider, v5.spider)
                    Atlas.UI.Controls.ToggleSwitch(i.mantis, v5.mantis)
                    Atlas.UI.Controls.ToggleSwitch(i.scorpion, v5.scorpion)
                    Atlas.UI.Controls.ToggleSwitch(i.werewolf, v5.werewolf)
                    Atlas.UI.Controls.ToggleSwitch(i.vicious, v5.vicious)
                    Atlas.UI.Controls.ToggleSwitch(i.viciousdaily, v5.viciousdaily)
                    Atlas.UI.Controls.ToggleSwitch(i.viciousgifted, v5.viciousgifted)
                    Atlas.UI.Controls.ToggleSwitch(i.viciousignore, v5.viciousignore)
                    Atlas.UI.Controls.SetSlider(i.viciousmin, v5.viciousmin)
                    Atlas.UI.Controls.SetSlider(i.viciousmax, v5.viciousmax)
                    Atlas.UI.Controls.ToggleSwitch(i.windy, v5.windy)
                    Atlas.UI.Controls.SetSlider(i.windymin, v5.windymin)
                    Atlas.UI.Controls.SetSlider(i.windymax, v5.windymax)
                    Atlas.UI.Controls.ToggleSwitch(i.windydegrade, v5.windydegrade)
                    Atlas.UI.Controls.SetSlider(i.windymaxkills, v5.windymaxkills)
                    Atlas.UI.Controls.ToggleSwitch(i.vialsdonate, v5.vialsdonate)
                    Atlas.UI.Controls.SetSlider(i.vialsmin, v5.vialsmin)
                    Atlas.UI.Controls.ToggleSwitch(i.crab, v5.crab)
                    Atlas.UI.Controls.SetDropdown(i.crabmethod, v5.crabmethod)
                    Atlas.UI.Controls.ToggleSwitch(i.craboil, v5.craboil)
                    Atlas.UI.Controls.ToggleSwitch(i.mondo, v5.mondo)
                    Atlas.UI.Controls.ToggleSwitch(i.lootmondo, v5.lootmondo)
                    Atlas.UI.Controls.SetSlider(i.mondotime, v5.mondotime)
                    Atlas.UI.Controls.ToggleSwitch(i.mondoprep, v5.mondoprep)
                    Atlas.UI.Controls.SetSlider(i.mondopreptime, v5.mondopreptime)
                    Atlas.UI.Controls.ToggleSwitch(i.ant, v5.ant)
                    Atlas.UI.Controls.ToggleSwitch(i.antpass, v5.antpass)
                    Atlas.UI.Controls.ToggleSwitch(i.antamulet, v6.ant)
                    Atlas.UI.Controls.ToggleSwitch(i.antamuletold, v6.antold)
                    Atlas.UI.Controls.ToggleSwitch(i.snail, v5.snail)
                    Atlas.UI.Controls.ToggleSwitch(i.snailamulet, v6.snail)
                    Atlas.UI.Controls.ToggleSwitch(i.snailold, v6.snailold)
                    i = p1.quests
                    v5 = Atlas.Config.autoquest
                    v6 = v5.enabled
                    v5.enabled = true
                    Atlas.UI.Controls.SetDropdown(i.bestbluefield, v5.bestbluefield)
                    Atlas.UI.Controls.SetDropdown(i.bestredfield, v5.bestredfield)
                    Atlas.UI.Controls.SetDropdown(i.bestwhitefield, v5.bestwhitefield)
                    Atlas.UI.Controls.SetDropdown(i.goomethod, v5.goomethod)
                    if Atlas.State.IsBeesmas then
                      Atlas.UI.Controls.ToggleSwitch(i.xmas, v5.xmas)
                      Atlas.UI.Controls.ToggleSwitch(i.xmasprio, v5.xmasprio)
                    end
                    Atlas.UI.Controls.ToggleSwitch(i.pollen, v5.pollen)
                    Atlas.UI.Controls.ToggleSwitch(i.goo, v5.goo)
                    Atlas.UI.Controls.ToggleSwitch(i.mobs, v5.mobs)
                    Atlas.UI.Controls.ToggleSwitch(i.ants, v5.ants)
                    Atlas.UI.Controls.ToggleSwitch(i.ragetokens, v5.ragetokens)
                    Atlas.UI.Controls.ToggleSwitch(i.puffshrooms, v5.puffshrooms)
                    Atlas.UI.Controls.ToggleSwitch(i.petals, v5.petals)
                    Atlas.UI.Controls.ToggleSwitch(i.nearblooms, v5.nearblooms)
                    Atlas.UI.Controls.ToggleSwitch(i.dupedtokens, v5.dupedtokens)
                    Atlas.UI.Controls.ToggleSwitch(i.windshrine, v5.windshrine)
                    Atlas.UI.Controls.ToggleSwitch(i.memorymatch, v5.memorymatch)
                    Atlas.UI.Controls.ToggleSwitch(i.sharebeans, v5.sharebeans)
                    Atlas.UI.Controls.ToggleSwitch(i.craft, v5.craft)
                    Atlas.UI.Controls.ToggleSwitch(i.items, v5.items)
                    Atlas.UI.Controls.ToggleSwitch(i.toys, v5.toys)
                    Atlas.UI.Controls.ToggleSwitch(i.tools, v5.tools)
                    Atlas.UI.Controls.ToggleSwitch(i.planters, v5.planters)
                    Atlas.UI.Controls.SetDropdown(i.allowedplanters, v5.allowedplanters)
                    Atlas.UI.Controls.ToggleSwitch(i.bearpriority, v5.bearpriority)
                    if Atlas.State.IsBeesmas then
                      Atlas.UI.Controls.ToggleSwitch(i.beebear, v5.beebear)
                      Atlas.UI.Controls.ToggleSwitch(i.gummybear, v5.gummybear)
                      Atlas.UI.Controls.ToggleSwitch(i.stickbug, v5.stickbug)
                    end
                    Atlas.UI.Controls.ToggleSwitch(i.blackbear, v5.blackbear)
                    Atlas.UI.Controls.ToggleSwitch(i.motherbear, v5.motherbear)
                    Atlas.UI.Controls.ToggleSwitch(i.pandabear, v5.pandabear)
                    Atlas.UI.Controls.ToggleSwitch(i.sciencebear, v5.sciencebear)
                    Atlas.UI.Controls.ToggleSwitch(i.dapperbear, v5.dapperbear)
                    Atlas.UI.Controls.ToggleSwitch(i.onett, v5.onett)
                    Atlas.UI.Controls.ToggleSwitch(i.spiritbear, v5.spiritbear)
                    Atlas.UI.Controls.ToggleSwitch(i.blackbear2, v5.blackbear2)
                    Atlas.UI.Controls.ToggleSwitch(i.brownbear, v5.brownbear)
                    Atlas.UI.Controls.ToggleSwitch(i.buckobee, v5.buckobee)
                    Atlas.UI.Controls.ToggleSwitch(i.rileybee, v5.rileybee)
                    Atlas.UI.Controls.ToggleSwitch(i.honeybee, v5.honeybee)
                    Atlas.UI.Controls.ToggleSwitch(i.polarbear, v5.polarbear)
                    Atlas.UI.Controls.ToggleSwitch(i.feedbees, v5.feedbees)
                    Atlas.UI.Controls.ToggleSwitch(i.levelbees, v5.levelbees)
                    Atlas.UI.Controls.ToggleSwitch(i.treats, v5.treats)
                    Atlas.UI.Controls.ToggleSwitch(i.rj, v5.rj)
                    Atlas.UI.Controls.SetDropdown(i.rjbl, v5.rjbl)
                    Atlas.UI.Controls.ToggleSwitch(i.enabled, v6)
                    Atlas.UI.Controls.SetDropdown(i.claim, v5.claim)
                    v14 = p1.planters
                    v15 = Atlas.Config.planters
                    Atlas.UI.Controls.ToggleSwitch(v14.enabled, v15.enabled)
                    Atlas.UI.Controls.SetDropdown(v14.method, v15.method)
                    i2 = v14.manual
                    Atlas.UI.Controls.ToggleSwitch(i2.farmfield, v15.manual.farmfield)
                    for v8 = 1, 3 do
                      v9 = v15.manual["planter" .. v8]
                      Atlas.UI.Controls.ToggleSwitch(i2["harvest" .. v8], v9.harvest)
                      Atlas.UI.Controls.ToggleSwitch(i2["plant" .. v8], v9.plant)
                      Atlas.UI.Controls.ToggleSwitch(i2["ignoresmoking" .. v8], v9.ignoresmoking)
                      Atlas.UI.Controls.SetDropdown(i2["planter" .. v8], v9.planter)
                      for i = 1, 4 do
                        Atlas.UI.Controls.SetDropdown(i2["field" .. v8 .. i], v9["field" .. i])
                      end
                      Atlas.UI.Controls.ToggleSwitch(i2["harvestatpercentage" .. v8], v9.harvestatpercentage)
                      Atlas.UI.Controls.SetSlider(i2["harvestat" .. v8], v9.harvestat)
                      Atlas.UI.Controls.ToggleSwitch(i2["harvestaftertime" .. v8], v9.harvestaftertime)
                      i = Atlas.UI.Controls.SetSlider
                      v5 = "timetoharvest" .. v8
                      i(i2[v5], v9.timetoharvest)
                    end
                    v16 = v14.nectar
                    v18 = v15.nectar
                    Atlas.UI.Controls.ToggleSwitch(v16.farmfield, v18.farmfield)
                    Atlas.UI.Controls.ToggleSwitch(v16.ignoresmoking, v18.ignoresmoking)
                    Atlas.UI.Controls.ToggleSwitch(v16.ignorefielddeg, v18.ignorefielddeg)
                    Atlas.UI.Controls.SetDropdown(v16.preset, v18.preset, true)
                    Atlas.UI.Controls.SetDropdown(v16.allowedplanters, v18.allowedplanters)
                    Atlas.UI.Controls.SetDropdown(v16.blacklistedfields, v18.blacklistedfields)
                    Atlas.UI.Controls.ToggleSwitch(v16.harvestatpercentage, v18.harvestatpercentage)
                    Atlas.UI.Controls.SetSlider(v16.harvestat, v18.harvestat)
                    Atlas.UI.Controls.ToggleSwitch(v16.harvestaftertime, v18.harvestaftertime)
                    Atlas.UI.Controls.SetSlider(v16.timetoharvest, v18.timetoharvest)
                    v11 = {}
                    v5 = v11
                    v5[1] = "Comforting"
                    v5[2] = "Motivating"
                    v5[3] = "Satisfying"
                    v5[4] = "Refreshing"
                    v5[5] = "Invigorating"
                    for i, v5 in ipairs(v11) do
                      Atlas.UI.Controls.ToggleSwitch(v16["farm" .. v5], v18[string.lower(v5)], true)
                      Atlas.UI.Controls.SetSlider(v16[v5 .. "p"], v18[string.lower(v5) .. "p"], true)
                      i2 = Atlas.UI.Controls.SetSlider
                      v8 = v16[v5 .. "min"]
                      i2(v8, v18[string.lower(v5) .. "min"], true)
                    end
                    i2 = v14.cycles
                    for v8 = 1, 5 do
                      v9 = v15.cycles["cycle" .. v8]
                      Atlas.UI.Controls.ToggleSwitch(i2["harvestatpercentage" .. v8], v9.harvestatpercentage)
                      Atlas.UI.Controls.SetSlider(i2["harvestat" .. v8], v9.harvestat)
                      Atlas.UI.Controls.ToggleSwitch(i2["harvestaftertime" .. v8], v9.harvestaftertime)
                      Atlas.UI.Controls.SetSlider(i2["timetoharvest" .. v8], v9.timetoharvest)
                      Atlas.UI.Controls.ToggleSwitch(i2["ignoresmoking" .. v8], v9.ignoresmoking)
                      for i = 1, 3 do
                        v5 = v9["planter" .. i]
                        Atlas.UI.Controls.SetDropdown(i2["planter" .. v8 .. i], v5.planter)
                        v6 = Atlas.UI.Controls.SetDropdown
                        i = v8 .. i
                        v6(i2["field" .. i], v5.field)
                      end
                    end
                    i = v14.rewards
                    v5 = v15.rewards
                    Atlas.UI.Controls.ToggleSwitch(i.enabled, v5.enabled)
                    Atlas.UI.Controls.ToggleSwitch(i.swirled, v5.swirled)
                    Atlas.UI.Controls.SetDropdown(i.swirledp, v5.swirledp)
                    Atlas.UI.Controls.ToggleSwitch(i.caustic, v5.caustic)
                    Atlas.UI.Controls.SetDropdown(i.causticp, v5.causticp)
                    v8 = p1.toys
                    i = Atlas.Config.dispensers
                    v5 = Atlas.Config.memorymatch
                    v6 = Atlas.Config.boosters
                    i2 = Atlas.Config.beesmas
                    v9 = Atlas.Config.amulet
                    v10 = Atlas.Config.misc
                    v11 = Atlas.Config.toys
                    v12 = Atlas.Config.hive
                    v14 = v11.enabled
                    v11.enabled = true
                    if Atlas.State.IsBeesmas then
                      Atlas.UI.Controls.ToggleSwitch(v8.beesmasfeast, i2.beesmasfeast)
                      Atlas.UI.Controls.ToggleSwitch(v8.candles, i2.candles)
                      Atlas.UI.Controls.ToggleSwitch(v8.gingerbreadhouse, i2.gingerbreadhouse)
                      Atlas.UI.Controls.ToggleSwitch(v8.onettlidart, i2.onettlidart)
                      Atlas.UI.Controls.ToggleSwitch(v8.samovar, i2.samovar)
                      Atlas.UI.Controls.ToggleSwitch(v8.stockings, i2.stockings)
                      Atlas.UI.Controls.ToggleSwitch(v8.snowmachine, i2.snowmachine)
                      Atlas.UI.Controls.ToggleSwitch(v8.gummybeacon, i2.gummybeacon)
                      Atlas.UI.Controls.ToggleSwitch(v8.gummybeacon2, i2.gummybeacon2)
                      Atlas.UI.Controls.SetDropdown(v8.gummybeacon3, i2.gummybeacon3)
                    end
                    Atlas.UI.Controls.ToggleSwitch(v8.honeystorm, v11.honeystorm)
                    Atlas.UI.Controls.ToggleSwitch(v8.wealthclock, v11.wealthclock)
                    Atlas.UI.Controls.ToggleSwitch(v8.sproutsummoner, v11.sproutsummoner)
                    Atlas.UI.Controls.ToggleSwitch(v8.meteor, v11.meteor)
                    Atlas.UI.Controls.ToggleSwitch(v8.boosters, v6.enabled)
                    Atlas.UI.Controls.SetDropdown(v8.allowed, v6.allowed)
                    Atlas.UI.Controls.SetDropdown(v8.fieldsbl, v6.fieldsbl)
                    Atlas.UI.Controls.ToggleSwitch(v8.required, v6.required)
                    Atlas.UI.Controls.SetSlider(v8.min, v6.min)
                    Atlas.UI.Controls.SetSlider(v8.wanted, v6.wanted)
                    Atlas.UI.Controls.SetSlider(v8.dicetime, v6.dicetime)
                    Atlas.UI.Controls.ToggleSwitch(v8.blueberry, i.blueberry)
                    Atlas.UI.Controls.ToggleSwitch(v8.honey, i.honey)
                    Atlas.UI.Controls.ToggleSwitch(v8.strawberry, i.strawberry)
                    Atlas.UI.Controls.ToggleSwitch(v8.treat, i.treat)
                    Atlas.UI.Controls.ToggleSwitch(v8.coconut, i.coconut)
                    Atlas.UI.Controls.ToggleSwitch(v8.antpass, i.antpass)
                    Atlas.UI.Controls.ToggleSwitch(v8.robopass, i.robopass)
                    Atlas.UI.Controls.ToggleSwitch(v8.royaljelly, i.royaljelly)
                    Atlas.UI.Controls.ToggleSwitch(v8.glue, i.glue)
                    Atlas.UI.Controls.SetDropdown(v8.blacklist, v5.blacklist)
                    Atlas.UI.Controls.ToggleSwitch(v8.basic, v5.basic)
                    Atlas.UI.Controls.ToggleSwitch(v8.mega, v5.mega)
                    Atlas.UI.Controls.ToggleSwitch(v8.night, v5.night)
                    Atlas.UI.Controls.ToggleSwitch(v8.extreme, v5.extreme)
                    if Atlas.State.IsBeesmas then
                      Atlas.UI.Controls.ToggleSwitch(v8.wintermm, i2.wintermm)
                    end
                    Atlas.UI.Controls.ToggleSwitch(v8.windshrine, v11.windshrine)
                    Atlas.UI.Controls.ToggleSwitch(v8.farmwinds, v11.farmwinds)
                    Atlas.UI.Controls.SetDropdown(v8.windsfieldsbl, v11.windsfieldsbl)
                    Atlas.UI.Controls.SetTextBox(v8.shrineitem, v11.shrineitem)
                    Atlas.UI.Controls.SetTextBox(v8.shrineamount, v11.shrineamount)
                    Atlas.UI.Controls.ToggleSwitch(v8.materials, v11.materials)
                    Atlas.UI.Controls.ToggleSwitch(v8.stacker, v11.stacker)
                    Atlas.UI.Controls.ToggleSwitch(v8.tickets, v11.tickets)
                    Atlas.UI.Controls.ToggleSwitch(v8.discard, v11.discard)
                    Atlas.UI.Controls.ToggleSwitch(v8.printer, v11.printer)
                    Atlas.UI.Controls.SetDropdown(v8.printereggs, v11.printereggs)
                    Atlas.UI.Controls.ToggleSwitch(v8.hiddenstickers, v11.hiddenstickers, true)
                    if v8.nextitem then v8.nextitem.Text = "Next item: ?" end
                    if v8.hiveslot then v8.hiveslot.Text = "Next hive slot: 0?" end
                    if v8.prog then Atlas.UI.Controls.ToggleSwitch(v8.prog, v11.prog) end
                    Atlas.UI.Controls.ToggleSwitch(v8.bqbuy, v10.bqbuy)
                    Atlas.UI.Controls.SetSlider(v8.dapperslots, v10.dapperslots)
                    Atlas.UI.Controls.ToggleSwitch(v8.bqdel, v10.bqdel)
                    Atlas.UI.Controls.ToggleSwitch(v8.realpot, v10.realpot)
                    Atlas.UI.Controls.ToggleSwitch(v8.waxpredictor, v10.waxpredictor)
                    Atlas.UI.Controls.ToggleSwitch(v8.condenser, v11.condenser)
                    Atlas.UI.Controls.SetDropdown(v8.nectars, v11.nectars)
                    Atlas.UI.Controls.ToggleSwitch(v8.moonamulet, false)
                    Atlas.UI.Controls.ToggleSwitch(v8.staramulet, false)
                    Atlas.UI.Controls.ToggleSwitch(v8.rolldouble, v9.rolldouble)
                    v8.availablerolls.Text = "Available Rolls: 0?"
                    v12.bee = false
                    Atlas.UI.Controls.ToggleSwitch(v8.giftedbasic, false)
                    Atlas.UI.Controls.ToggleSwitch(v8.buyeggs, v12.buyeggs)
                    Atlas.UI.Controls.SetSlider(v8.eggsamount, v12.eggsamount)
                    Atlas.UI.Controls.ToggleSwitch(v8.buyrj, v12.buyrj)
                    Atlas.UI.Controls.SetSlider(v8.rjamount, v12.rjamount)
                    Atlas.UI.Controls.ToggleSwitch(v8.rj, false)
                    Atlas.UI.Controls.ToggleSwitch(v8.rjstopgifted, v12.rjstopgifted)
                    Atlas.UI.Controls.SetDropdown(v8.rjbeetypes, v12.rjbeetypes)
                    Atlas.UI.Controls.SetDropdown(v8.rjrarity, v12.rjrarity)
                    Atlas.UI.Controls.ToggleSwitch(v8.mutations, false)
                    Atlas.UI.Controls.ToggleSwitch(v8.neonberry, v12.neonberry)
                    Atlas.UI.Controls.SetDropdown(v8.feedtype, v12.feedtype)
                    Atlas.UI.Controls.SetSlider(v8.feedamount, v12.feedamount)
                    Atlas.UI.Controls.SetDropdown(v8.beetypes, v12.beetypes)
                    Atlas.UI.Controls.ToggleSwitch(v8.lvlup, v12.lvlup)
                    Atlas.UI.Controls.ToggleSwitch(v8.buytreats, v12.buytreats)
                    Atlas.UI.Controls.SetSlider(v8.targetlvl, v12.targetlvl)
                    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v14)
                    Atlas.UI.Controls.ToggleSwitch(v8.interrupt, v11.interrupt)
                    Atlas.UI.Controls.SetDropdown(v8.intwhitelist, v11.intwhitelist)
                    v8 = p1.rbc
                    v9 = Atlas.Config.amulet
                    v10 = Atlas.Config.rbc
                    if not v10.buydrives then
                      v10.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
                    end
                    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v10.enabled, true)
                    Atlas.UI.Controls.SetDropdown(v8.preset, v10.preset)
                    Atlas.UI.Controls.SetDropdown(v8.buydrives, v10.buydrives)
                    Atlas.UI.Controls.ToggleSwitch(v8.materials, v10.materials)
                    Atlas.UI.Controls.ToggleSwitch(v8.quitround, v10.quitround)
                    Atlas.UI.Controls.ToggleSwitch(v8.disableround, v10.disableround)
                    Atlas.UI.Controls.SetSlider(v8.minround, v10.minround)
                    Atlas.UI.Controls.ToggleSwitch(v8.buypass, v10.buypass)
                    Atlas.UI.Controls.SetSlider(v8.passcooldown, v10.passcooldown)
                    Atlas.UI.Controls.ToggleSwitch(v8.precise, v10.precise)
                    Atlas.UI.Controls.SetSlider(v8.precisemin, v10.precisemin)
                    Atlas.UI.Controls.ToggleSwitch(v8.rerollbees, v10.rerollbees)
                    Atlas.UI.Controls.SetSlider(v8.rerollbeesmax, v10.rerollbeesmax)
                    Atlas.UI.Controls.ToggleSwitch(v8.goldcog, v10.goldcog)
                    Atlas.UI.Controls.SetSlider(v8.goldcogmax, v10.goldcogmax)
                    Atlas.UI.Controls.ToggleSwitch(v8.boosters, v10.boosters)
                    Atlas.UI.Controls.ToggleSwitch(v8.boostersrbc, v10.boostersrbc)
                    Atlas.UI.Controls.SetSlider(v8.boostersround, v10.boostersround)
                    Atlas.UI.Controls.ToggleSwitch(v8.stacker, v10.stacker)
                    Atlas.UI.Controls.ToggleSwitch(v8.stackerrbc, v10.stackerrbc)
                    Atlas.UI.Controls.SetSlider(v8.stackerround, v10.stackerround)
                    Atlas.UI.Controls.SetDropdown(v8.bestbluefield, v10.bestbluefield)
                    Atlas.UI.Controls.SetDropdown(v8.bestredfield, v10.bestredfield)
                    Atlas.UI.Controls.SetDropdown(v8.bestwhitefield, v10.bestwhitefield)
                    Atlas.UI.Controls.SetDropdown(v8.goomethod, v10.goomethod)
                    Atlas.UI.Controls.ToggleSwitch(v8.homepage, v10.homepage)
                    Atlas.UI.Controls.SetSlider(v8.homepagemin, v10.homepagemin)
                    Atlas.UI.Controls.ToggleSwitch(v8.highestcog, v10.highestcog)
                    Atlas.UI.Controls.ToggleSwitch(v8.cogconvert, v10.cogconvert)
                    Atlas.UI.Controls.SetSlider(v8.highestcogmax, v10.highestcogmax)
                    Atlas.UI.Controls.ToggleSwitch(v8.rerollquests, v10.rerollquests)
                    Atlas.UI.Controls.SetSlider(v8.rerollquestsmin, v10.rerollquestsmin)
                    Atlas.UI.Controls.ToggleSwitch(v8.cogupgrades, v10.cogupgrades)
                    Atlas.UI.Controls.ToggleSwitch(v8.rerollupgrades, v10.rerollupgrades)
                    Atlas.UI.Controls.SetSlider(v8.rerollupgradesmax, v10.rerollupgradesmax)
                    Atlas.UI.Controls.ToggleSwitch(v8.upgrades, v10.upgrades)
                    Atlas.UI.Controls.ToggleSwitch(v8.mask, v10.mask)
                    Atlas.UI.Controls.SetSlider(v8.maskmin, v10.maskmin)
                    Atlas.UI.Controls.SetDropdown(v8.bluemask, v10.bluemask)
                    Atlas.UI.Controls.SetDropdown(v8.redmask, v10.redmask)
                    Atlas.UI.Controls.SetDropdown(v8.whitemask, v10.whitemask)
                    Atlas.UI.Controls.ToggleSwitch(v8.tool, v10.tool)
                    Atlas.UI.Controls.SetSlider(v8.toolmin, v10.toolmin)
                    Atlas.UI.Controls.SetDropdown(v8.bluetool, v10.bluetool)
                    Atlas.UI.Controls.SetDropdown(v8.redtool, v10.redtool)
                    Atlas.UI.Controls.SetDropdown(v8.whitetool, v10.whitetool)
                    Atlas.UI.Controls.ToggleSwitch(v8.amulet, v9.cog)
                    Atlas.UI.Controls.ToggleSwitch(v8.amuletold, v9.cogold)
                    i = p1.webhook
                    v5 = Atlas.Config.webhook
                    Atlas.State.Gates.inventory = Atlas.Webhooks.getinventory()
                    Atlas.State.Gates.dashboard = nil
                    Atlas.UI.Controls.ToggleSwitch(i.enabled, v5.enabled)
                    Atlas.UI.Controls.SetSlider(i.interval, v5.interval)
                    Atlas.UI.Controls.SetTextBox(i.url, v5.url)
                    Atlas.UI.Controls.ToggleSwitch(i.balloon, v5.balloon)
                    Atlas.UI.Controls.ToggleSwitch(i.nectars, v5.nectars)
                    Atlas.UI.Controls.ToggleSwitch(i.planters, v5.planters)
                    Atlas.UI.Controls.ToggleSwitch(i.items, v5.items)
                    Atlas.UI.Controls.ToggleSwitch(i.console, v5.console)
                    Atlas.UI.Controls.ToggleSwitch(i.questdone, v5.questdone)
                    Atlas.UI.Controls.ToggleSwitch(i.stickers, v5.stickers)
                    Atlas.UI.Controls.ToggleSwitch(i.beequips, v5.beequips)
                    Atlas.UI.Controls.ToggleSwitch(i.drives, v5.drives)
                    Atlas.UI.Controls.ToggleSwitch(i.dappershop, v5.dappershop)
                    Atlas.UI.Controls.ToggleSwitch(i.disconnect, v5.disconnect)
                    Atlas.UI.Controls.SetTextBox(i.disconnectid, v5.disconnectid)
                    Atlas.UI.Controls.ToggleSwitch(i.graphenabled, v5.graph)
                    Atlas.UI.Controls.SetTextBox(i.graphurl, v5.graphurl)
                    Atlas.UI.Controls.ToggleSwitch(i.dashboard, v5.dashboard)
                    Atlas.UI.Controls.SetTextBox(i.key, v5.key)
                    v18 = p1.config
                    v20 = Atlas.Config.vars
                    if v20.movement == "Tween" then
                      v20.cannon = false
                      v20.jumpshortcuts = false
                    end
                    if 90 < v20.walkspeed then
                      v20.walkspeed = 90
                    end
                    if 12 < v20.tweenspeed and not _G.unlocktween then
                      v20.tweenspeed = 12
                    end
                    Atlas.UI.Controls.ToggleSwitch(v18.cannon, v20.cannon)
                    Atlas.UI.Controls.ToggleSwitch(v18.jumpshortcuts, v20.jumpshortcuts)
                    Atlas.UI.Controls.SetDropdown(v18.movement, v20.movement)
                    Atlas.UI.Controls.ToggleSwitch(v18.wsenabled, v20.wsenabled)
                    Atlas.UI.Controls.ToggleSwitch(v18.smartws, v20.smartws)
                    Atlas.UI.Controls.ToggleSwitch(v18.smartcombo, v20.smartcombo)
                    Atlas.UI.Controls.ToggleSwitch(v18.smartcoconut, v20.smartcoconut)
                    Atlas.UI.Controls.ToggleSwitch(v18.smartshower, v20.smartshower)
                    Atlas.UI.Controls.SetSlider(v18.walkspeed, v20.walkspeed)
                    Atlas.UI.Controls.SetSlider(v18.walkspeed2, v20.walkspeed2)
                    Atlas.UI.Controls.SetSlider(v18.tweenspeed, v20.tweenspeed)
                    Atlas.UI.Controls.RemoveAllDropdownItems(v18.config)
                    v5 = table.pack(listfiles("atlas1"))
                    for i2, v8 in ipairs(table.unpack(v5, 1, v5.n)) do
                      v10 = string.gsub(v8, "\\", "/")
                      if v10 ~= "atlas1/default.json" and v10 ~= "atlas1/autoprog.json" and v10 ~= "atlas1/manual_backup.json" then
                        if string.find(v10, ".json", 1, true) then
                            v6 = Atlas.UI.Controls.AddDropdownItem
                            v15 = v18.config
                            v16 = v18.settingsfolder
                            v5 = string.gsub
                            v11 = string.gsub(v10, "atlas1/", "")
                            v12 = ".json"
                            v13 = ""
                            v6(v15, v16, v5(v11, v12, v13))
                        end
                      end
                    end
                    Atlas.UI.Controls.SetDropdown(v18.config, Atlas.State.ConfigName)
                    Atlas.UI.Controls.SetTextBox(v18.title, v20.title)
                    i = v20.title
                    v5 = not i
                    if i then
                      if v20.title == "" then
                        v18.title.Callback("Atlas v1.2")
                      end
                    elseif v5 then
                      v18.title.Callback("Atlas v1.2")
                    end
                    Atlas.UI.Controls.SetTextBox(v18.background, v20.background)
                    Atlas.UI.Controls.SetTextBox(v18.scale, v20.scale)
                    i = v18.color
                    v5 = type(v20.color) == "table"
                    if v5 then
                      v5 = Color3.fromHSV(unpack(v20.color))
                    end
                    i(v5)
                    v8 = p1.debug
                    i = Atlas.Config.autofarm
                    v6 = Atlas.Config.misc
                    v9 = Atlas.Config.assist
                    v10 = Atlas.Config.antilag
                    v11 = Atlas.Config.detected
                    Atlas.UI.Controls.ToggleSwitch(v8.anonymous, v6.anonymous)
                    Atlas.UI.Controls.ToggleSwitch(v8.multiplefields, i.multiplefields)
                    Atlas.UI.Controls.ToggleSwitch(v8.mobiletoggle, v6.mobiletoggle)
                    Atlas.UI.Controls.ToggleSwitch(v8.console, v6.console)
                    Atlas.UI.Controls.ToggleSwitch(v8.autorejoin, v6.autorejoin, true)
                    Atlas.UI.Controls.ToggleSwitch(v8.tokens, v10.tokens)
                    Atlas.UI.Controls.ToggleSwitch(v8.honeytokens, v10.honeytokens)
                    Atlas.UI.Controls.ToggleSwitch(v8.particles, v10.particles)
                    Atlas.UI.Controls.SetDropdown(v8.particlesbl, v10.particlesbl)
                    Atlas.UI.Controls.ToggleSwitch(v8.dupedtokens, v10.dupedtokens)
                    Atlas.UI.Controls.ToggleSwitch(v8.blooms, v10.blooms)
                    Atlas.UI.Controls.ToggleSwitch(v8.marks, v10.marks)
                    Atlas.UI.Controls.ToggleSwitch(v8.bees, v10.bees)
                    Atlas.UI.Controls.ToggleSwitch(v8.flowers, v10.flowers)
                    Atlas.UI.Controls.ToggleSwitch(v8.balloons, v10.balloons)
                    Atlas.UI.Controls.ToggleSwitch(v8.decorations, v10.decorations)
                    Atlas.UI.Controls.ToggleSwitch(v8.textures, v10.textures)
                    Atlas.UI.Controls.ToggleSwitch(v8.rendering, v10.norender)
                    Atlas.UI.Controls.ToggleSwitch(v8.players, v10.players)
                    Atlas.UI.Controls.ToggleSwitch(v8.bssui, v10.bssui)
                    Atlas.UI.Controls.ToggleSwitch(v8.main, v10.main)
                    Atlas.UI.Controls.ToggleSwitch(v8.fastshower, v11.fastshower, true)
                    Atlas.UI.Controls.ToggleSwitch(v8.fastcoconut, v11.fastcoconut, true)
                    Atlas.UI.Controls.ToggleSwitch(v8.fastcombococonut, v11.fastcombococonut, true)
                    Atlas.UI.Controls.ToggleSwitch(v8.tprare, v11.tprare, true)
                    Atlas.UI.Controls.SetDropdown(v8.rares, v11.rares)
                    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v9.enabled)
                    Atlas.UI.Controls.ToggleSwitch(v8.combococonuts, v9.combococonuts)
                    Atlas.UI.Controls.ToggleSwitch(v8.showers, v9.showers)
                    end)
                    Atlas.State.SuppressConfigSave = nil
                    if not _okApply then
                      warn("[Atlas.ConfigApply]", _errApply)
                      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
                        pcall(Atlas.UI.Console.error, "[ConfigApply]", _errApply)
                      end
                    end
                    Atlas.Utils.SaveConfig()
                    Atlas.UI.Controls.ToggleSwitch(p1.home.stop_everything, not p2, true)
                    Atlas.State.IsRunning = p2
                    if Atlas.Features and Atlas.Features.SyncProgressionTabControls then
                      pcall(Atlas.Features.SyncProgressionTabControls, false)
                    end
                    if p2 and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and not Atlas.State.AutoProgApplying and Atlas.Features and Atlas.Features.AutoProg then
                      Atlas.Features.AutoProg.Enable("apply")
                    elseif Atlas.Features and Atlas.Features.RefreshProgressionUI then
                      pcall(Atlas.Features.RefreshProgressionUI)
                    end
                    return
                  end
                  Atlas.ConfigApply(Atlas.UI.Elements, true)
                  return "__ATLAS_STOP__"
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i6 = _gv0
                  item5 = _gv1
                  _pc = 26516
                else
                  _pc = 26312
                end
              end
            else
              if _pc <= 22011 then
                if _pc <= 21779 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i7 = _gv0
                    item6 = _gv1
                    _pc = 23628
                  else
                    _pc = 26043
                  end
                else
                  table.remove(_forStack)
                  v170 = Atlas.Services.HttpService
                  _R[6] = Atlas.Services.HttpService.JSONEncode
                  v171 = { type = "eviction" }
                  v12 = { hive = v17 }
                  if 0 < #v18 and v18 then
                    _pc = 33154
                  else
                    _pc = 18039
                  end
                end
              else
                Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(v172, v173, "Eviction", 1, false)
                task.wait(0.3)
                _pc = 21216
              end
            end
          else
            if _pc <= 22382 then
              if _pc <= 22359 then
                if _pc <= 22203 then
                  do local _i, _s, _c = pairs(v8.Honeycomb); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 20323
                else
                  _R[6] = Atlas.ClientStatCache(item4.FetchBeequip, item4, v8)
                  _pc = 29701
                end
              else
                v19 = nil
                _pc = 28762
              end
            else
              if _pc <= 22428 then
                if _pc <= 22409 then
                  v13 = gethwid()
                  if v13 then
                    _pc = 30939
                  else
                    _pc = 18377
                  end
                else
                  table.remove(_forStack)
                  _pc = 20323
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i9 = _gv0
                  item8 = _gv1
                  _pc = 32426
                else
                  _pc = 22011
                end
              end
            end
          end
        else
          if _pc <= 25261 then
            if _pc <= 24648 then
              if _pc <= 23861 then
                if _pc <= 23628 then
                  table.insert(v22, { stat_name = "+Ability: " .. item6[1], value = 0, modifier = "+" })
                  _pc = 21779
                else
                  v7.level = v10
                  v10 = v20.EquipLimit
                  if v10 then
                    _pc = 20607
                  else
                    _pc = 20285
                  end
                end
              else
                v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                v171 = function()
                  local leaveGamePage, v10
                  v10 = Atlas.Services.GetService("CoreGui").RobloxGui.SettingsClippingShield.SettingsShield.MenuContainer.Page.PageViewClipper.PageView.PageViewInnerFrame
                  while Atlas.Services.RunService.Heartbeat:Wait() do
                    leaveGamePage = v10:FindFirstChild("LeaveGamePage")
                    if leaveGamePage then
                      leaveGamePage.Visible = false
                    end
                  end
                  return
                end
                Atlas.ThreadManager:Add("Disable Roblox Leave Menu", v171)
                v7 = (function(_c1_1)
                  return function()
                    local v3, v5, v7, v9
                    v5 = function(p1, p2)
                      if p2 then
                        return Atlas.Modules.StatTools.Get(_c1_1, p2)
                      else
                        return _c1_1
                      end
                    end
                    v3 = newcclosure(v5)
                    hookfunction(Atlas.GameModules.ClientStatCache.Get, v3)
                    hookfunction(Atlas.GameModules.ClientStatCache.Update, v3)
                    v7 = function() end
                    hookfunction(Atlas.GameModules.ClientStatCache.Set, v7)
                    v9 = function() end
                    hookfunction(Atlas.GameModules.ClientStatCache.FullReset, v9)
                    Atlas.State.Session[Atlas.GameModules.ClientStatCache.Get] = true
                    Atlas.State.Session[Atlas.GameModules.ClientStatCache.Update] = true
                    Atlas.State.Session[Atlas.GameModules.ClientStatCache.Set] = true
                    Atlas.State.Session[Atlas.GameModules.ClientStatCache.FullReset] = true
                    return
                  end
                end)(v8)
                pcall(v7)
                v7 = function()
                  Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.Alerts.Visible = false
                  return
                end
                pcall(v7)
                v7 = function()
                  local v6
                  if Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.DebugView:FindFirstChild("MeterHUD") then
                    return
                  else
                    v6 = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.MeterHUD
                    v6:Clone().Parent = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui
                    v6.Visible = false
                    v6.Parent = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.DebugView
                    return
                  end
                end
                pcall(v7)
                v7 = function()
                  local v10
                  v10 = game.Players.LocalPlayer
                  if v10.PlayerGui.ScreenGui.DebugView:FindFirstChild("RewardsPopUp") then
                    return
                  else
                    v10.PlayerGui.ScreenGui.RewardsPopUp.Parent = v10.PlayerGui.ScreenGui.DebugView
                    return
                  end
                end
                pcall(v7)
                v7 = function()
                  if not _RT.hasHookFunction() then return end
                  local conns = _RT.getConnections(Atlas.Events.PlayerAbilityEvent.OnClientEvent)
                  local c1 = conns and conns[1]
                  local v2 = c1 and c1.Function
                  if type(v2) ~= "function" then return end
                  local v8 = function() end
                  pcall(hookfunction, v2, v8)
                  Atlas.State.Session[v2] = true
                  return
                end
                pcall(v7)
                v171 = function()
                  local v2, item, i, v7, i2, item2, v13, v14, k, v, v19, v21
                  v19 = {}
                  v7 = table.pack(workspace[Atlas.Player.LocalPlayer.Name]:GetChildren())
                  for v2, item in ipairs(table.unpack(v7, 1, v7.n)) do
                    if item.Name ~= "Glider" then
                      if item.Name ~= "Parachute" then
                        if item:IsA("Accessory") then
                          v19[item.Name] = item:Clone()
                        end
                      end
                    end
                  end
                  while Atlas.Services.RunService.Heartbeat:Wait() do
                    v21 = workspace[Atlas.Player.LocalPlayer.Name]
                    v2 = table.pack(v21:GetChildren())
                    for i, v7 in ipairs(table.unpack(v2, 1, v2.n)) do
                      item = v7.Name ~= "Glider"
                      if item then
                        item = v7.Name ~= "Parachute"
                        if item and v7:IsA("Accessory") then
                          item = v19[v7.Name]
                          if item then
                            if v7:FindFirstChild("Display") then
                              v13 = v7.Display.Gui
                              v14 = item.Display.Gui
                              v2 = table.pack(v13:GetChildren())
                              for i2, item2 in ipairs(table.unpack(v2, 1, v2.n)) do
                                v14[item2.Name]:Clone().Parent = v13
                                item2:Destroy()
                              end
                            end
                          else
                            item = (function(_c2_1)
                              return function()
                                _c2_1.Parent = nil
                                return
                              end
                            end)(v7)
                            pcall(item)
                          end
                        end
                      end
                    end
                    for k, v in pairs(v19) do
                      if not v21:FindFirstChild(k) then
                        item = (function(_c2_1, _c2_2)
                          return function()
                            _c2_1.Parent = _c2_2
                            return
                          end
                        end)(v, v21)
                        pcall(item)
                      end
                    end
                  end
                  return
                end
                Atlas.ThreadManager:Add("Freeze Avatar Items", v171)
                _R[6] = table.pack(Atlas.Player.Hive.Cells:GetDescendants())
                do local _i, _s, _c = ipairs(table.unpack(_R[6], 1, _R[6].n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 35059
              end
            else
              if _pc <= 24915 then
                if _pc <= 24882 then
                  v7 = (function(_c1_1)
                    return function()
                      local v2, v7
                      v7 = function(p1, p2, p3)
                        local v5
                        v5 = Atlas.Modules.AmuletTypes[p1[1].Type]
                        if v5 then
                          p2 = Atlas.ClientStatCache(Atlas.Modules.Amulets, p1[1])
                          Atlas.Events.ClientAcceptAmulet:FireServer(v5.Group, p1[1].Type, p2)
                          return
                        else
                          return
                        end
                      end
                      do
                        local _c = _RT.getConnections(Atlas.Events.ServerOfferReward.OnClientEvent)
                        local _fn = _c and _c[1] and _c[1].Function
                        if _RT.hasHookFunction() and type(_fn) == "function" then
                          pcall(hookfunction, _fn, newcclosure(v7))
                        end
                      end
                      if _c1_1.Amulets.Star and 25000000 <= Atlas.Player.LocalPlayer.CoreStats.Honey.Value then
                        Atlas.Events.ToyEvent:FireServer("Bronze Star Amulet Generator")
                      end
                      if _c1_1.Amulets.Moon then
                        v2 = _c1_1.Eggs.MoonCharm
                        if v2 and 100 <= v2 then
                          task.wait(0.5)
                          Atlas.Events.ToyEvent:FireServer("Moon Amulet Generator")
                          return
                        end
                      end
                      return
                    end
                  end)(v8)
                  task.spawn(v7)
                  _R[6] = {}
                  item2 = _R[6]
                  item2[1] = { Type = "Helmet", Category = "Accessory" }
                  item2[2] = { Type = "Pouch", Category = "Accessory" }
                  item2[3] = { Type = "Scooper", Category = "Collector" }
                  item2[4] = { Type = "Brave Guard", Category = "Accessory" }
                  item2[5] = { Type = "Hasty Guard", Category = "Accessory" }
                  item2[6] = { Type = "Belt Pocket", Category = "Accessory" }
                  item2[7] = { Type = "Basic Boots", Category = "Accessory" }
                  item2[8] = { Type = "Parachute", Category = "Parachute" }
                  item2[9] = { Type = "Basic Sprinkler", Category = "Sprinkler" }
                  do local _i, _s, _c = ipairs(_R[6]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 38256
                else
                  table.remove(_forStack)
                  v7 = (function(_c1_1)
                    return function()
                      local i, item, i2, item2
                      item2 = {}
                      item = item2
                      item[1] = "Book"
                      item[2] = "Inbox"
                      for i, item in ipairs(item2) do
                        for i2, item2 in ipairs(_c1_1.Stickers[item]) do
                          Atlas.Events.StickerDiscard:FireServer(item2)
                        end
                      end
                      return
                    end
                  end)(v8)
                  pcall(v7)
                  v7 = (function(_c1_1)
                    return function()
                      local i, item, i2, item2, v7
                      v7 = {}
                      item = v7
                      item[1] = "Case"
                      item[2] = "Storage"
                      item[3] = "Inbox"
                      for i, item in ipairs(v7) do
                        for i2, item2 in ipairs(_c1_1.Beequips[item]) do
                          if item2.IDS then
                            Atlas.Events.BeequipEvent:FireServer("Discard", { BeequipIDs = item2.IDs })
                          end
                        end
                      end
                      return
                    end
                  end)(v8)
                  pcall(v7)
                  _R[16] = nil
                  v17 = {}
                  v18 = {}
                  v19 = {}
                  do local _i, _s, _c = pairs(v8.Honeycomb); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 20858
                end
              else
                Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", item2)
                Atlas.Events.ItemPackageEvent:InvokeServer("Equip", item2)
                _pc = 38256
              end
            end
          else
            if _pc <= 26043 then
              if _pc <= 26033 then
                if _pc <= 25741 then
                  table.remove(_forStack)
                  _pc = 23233
                else
                  table.remove(_forStack)
                  _pc = 37184
                end
              else
                table.remove(_forStack)
                if v9 then
                  _pc = 26940
                else
                  _pc = 37184
                end
              end
            else
              if _pc <= 26080 then
                if _pc <= 26054 then
                  do local _i, _s, _c = pairs(v7); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 31767
                else
                  v7 = string.match(Atlas.ClientStatCache(Atlas.Modules.BeeMutations, k4, v4), "%s(.+)")
                  _pc = 19132
                end
              else
                table.remove(_forStack)
                _pc = 26054
              end
            end
          end
        end
      end
    else
      if _pc <= 32426 then
        if _pc <= 30185 then
          if _pc <= 28762 then
            if _pc <= 26944 then
              if _pc <= 26940 then
                if _pc <= 26516 then
                  table.insert(v21, { wax_type = Atlas.Modules.WaxTypes[item5[1]].Name .. " Wax", success = item5[2] })
                  _pc = 21765
                else
                  do local _i, _s, _c = ipairs(v9); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 31628
                end
              else
                if v3 ~= "Gifted" then
                  _pc = 29423
                else
                  _pc = 33968
                end
              end
            else
              if _pc <= 28171 then
                if _pc <= 27067 then
                  table.remove(_forStack)
                  do local _i, _s, _c = ipairs(v10); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 21779
                else
                  v13 = tonumber(string.sub(k, 2))
                  v14 = tonumber(string.sub(k2, 2))
                  do local _i, _s, _c = ipairs(v2.Traits); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 29423
                end
              else
                v12.stickers = v19
                v12.total_honey = v8.Totals.Honey
                v12.place_id = game.PlaceId
                v12.job_id = game.JobId
                v12.account_name = Atlas.Player.LocalPlayer.Name
                v12.account_age = Atlas.Player.LocalPlayer.AccountAge
                v12.avatar_headshot = Atlas.Services.HttpService:JSONDecode(game:HttpGet("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. Atlas.Player.LocalPlayer.UserId .. "&size=420x420&format=Png&isCircular=true")).data[1].imageUrl
                v12.avatar = Atlas.Services.HttpService:JSONDecode(game:HttpGet("https://thumbnails.roblox.com/v1/users/avatar?userIds=" .. Atlas.Player.LocalPlayer.UserId .. "&size=420x420&format=Png")).data[1].imageUrl
                if gethwid then
                  _pc = 22409
                else
                  _pc = 18377
                end
              end
            end
          else
            if _pc <= 29423 then
              if _pc <= 28945 then
                if _pc <= 28790 then
                  v11 = Atlas.Modules.BeeStatModsTypes[v5.Stat]
                  _R[6] = Atlas.ClientStatCache(v11.Desc, v5)
                  v168, v169 = Atlas.Webhooks.getmodifier(_R[6], v5.Value, v11.Op)
                  v13 = table.insert
                  v14 = { stat_name = string.match(_R[6], "%s(.+)"), value = math.round(v169 * 1000) / 1000, modifier = v168 }
                  v13(v22, v14)
                  _pc = 31767
                else
                  table.remove(_forStack)
                  _R[6] = {}
                  item8 = _R[6]
                  item8[1] = "Book"
                  item8[2] = "Inbox"
                  do local _i, _s, _c = ipairs(_R[6]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 23233
                end
              else
                v20 = false
                _pc = 29424
              end
            else
              if _pc <= 29701 then
                if _pc <= 29424 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    v3 = _gv1
                    _pc = 26944
                  else
                    _pc = 19820
                  end
                else
                  v20 = Atlas.Modules.BeequipTypes[_R[6].T]
                  i8, item7, v94 = Atlas.ClientStatCache(_R[6].GenerateModifiers, _R[6])
                  v7 = i8
                  v9 = item7
                  v10 = v94
                  v21 = {}
                  v22 = {}
                  v23 = math.round(_R[6].Q * 5 * 1000) / 1000
                  if _R[6].W then
                    _pc = 32636
                  else
                    _pc = 26054
                  end
                end
              else
                Atlas.ConnectionManager:Add(item:GetFullName(), _R[6])
                _pc = 35059
              end
            end
          end
        else
          if _pc <= 31751 then
            if _pc <= 30939 then
              if _pc <= 30918 then
                if _pc <= 30833 then
                  v172 = tonumber(string.sub(k6, 2))
                  v173 = tonumber(string.sub(k7, 2))
                  if Atlas.Net.MainSocket then
                    _pc = 18724
                  else
                    _pc = 22184
                  end
                else
                  Atlas.Events.PlanterModelCollect:FireServer(v58.ActorID)
                  _pc = 33004
                end
              else
                v12.hwid = v13
                v12.executor = identifyexecutor()
                v171.data = v12
                v12 = _R[6](v170, v171)
                if Atlas.Net.MainSocket then
                  _pc = 31751
                else
                  _pc = 22203
                end
              end
            else
              if _pc <= 31628 then
                if _pc <= 31023 then
                  task.wait()
                  _pc = 18819
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i8 = _gv0
                    item7 = _gv1
                    _pc = 33736
                  else
                    _pc = 26033
                  end
                end
              else
                v7 = (function(_c1_1, _u1_2)
                  return function()
                    Atlas.Net.MainSocket:Send(_c1_1)
                    _u1_2[1][_u1_2[2]] = true
                    return
                  end
                end)(v12, _openUpv(_uv, _R, 16))
                task.spawn(v7)
                _pc = 22203
              end
            end
          else
            if _pc <= 32326 then
              if _pc <= 31873 then
                if _pc <= 31767 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k5 = _gv0
                    v5 = _gv1
                    _pc = 28790
                  else
                    _pc = 27067
                  end
                else
                  task.wait(2)
                  return "__ATLAS_STOP__"
                end
              else
                table.remove(_forStack)
                _R[6] = {}
                item3 = _R[6]
                item3[1] = "Case"
                item3[2] = "Storage"
                item3[3] = "Inbox"
                do local _i, _s, _c = ipairs(_R[6]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 37950
              end
            else
              if _pc <= 32417 then
                if _pc <= 32382 then
                  v7.potential = v10
                  v7.stats = v22
                  v7.waxes = v21
                  _R[6](v18, v7)
                  _pc = 34840
                else
                  v9, v10, v11 = pairs(v2.Mutas)
                  v7 = nil
                  table.insert(_forStack, _prepGenIter(v9, v10, v11))
                  _pc = 19132
                end
              else
                do local _i, _s, _c = ipairs(v8.Stickers[item8]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 18978
              end
            end
          end
        end
      else
        if _pc <= 35059 then
          if _pc <= 33736 then
            if _pc <= 33004 then
              if _pc <= 32636 then
                if _pc <= 32544 then
                  if item4.FetchBeequip then
                    _pc = 22359
                  else
                    _pc = 37916
                  end
                else
                  do local _i, _s, _c = ipairs(_R[6].W); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 21765
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i2 = _gv0
                  v58 = _gv1
                  _pc = 18417
                else
                  _pc = 17846
                end
              end
            else
              if _pc <= 33314 then
                if _pc <= 33154 then
                  v12.beequips = v18
                  if 0 < #v19 and v19 then
                    _pc = 28762
                  else
                    _pc = 22382
                  end
                else
                  table.remove(_forStack)
                  if Atlas.Net.MainSocket then
                    _pc = 36831
                  else
                    _pc = 31873
                  end
                end
              else
                _R[6] = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item7)
                v168, v169 = Atlas.Webhooks.getmodifier(_R[6], item7.Value, item7.Op)
                v11 = table.insert
                v12 = { hive_bonus = true, stat_name = string.match(_R[6], "%s(.+)"), value = math.round(v169 * 1000) / 1000, modifier = v168 }
                v11(v22, v12)
                _pc = 31628
              end
            end
          else
            if _pc <= 34260 then
              if _pc <= 33968 then
                if _pc <= 33759 then
                  table.insert(v19, Atlas.ClientStatCache(item9.GetTypeDef, item9).Name)
                  _pc = 18978
                else
                  v20 = true
                  _pc = 19820
                end
              else
                v11 = item:Clone()
                if item:IsA("ValueBase") then
                  _pc = 20952
                else
                  _pc = 35621
                end
              end
            else
              if _pc <= 34840 then
                if _pc <= 34608 then
                  Atlas.Modules.EggTypes.Eviction.Hidden = false
                  Atlas.Modules.EggTypes.Eviction.HideRow = true
                  Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", { Category = "Eggs", Type = "Eviction", Amount = _R[6] })
                  _pc = 24882
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i5 = _gv0
                    item4 = _gv1
                    _pc = 32544
                  else
                    _pc = 35706
                  end
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i = _gv0
                  item = _gv1
                  _pc = 34260
                else
                  _pc = 20269
                end
              end
            end
          end
        else
          if _pc <= 37184 then
            if _pc <= 35973 then
              if _pc <= 35706 then
                if _pc <= 35621 then
                  v171 = (function(_c1_1, _c1_2)
                    return function(I)
                      if I == "GuiState" then
                        return
                      else
                        if I == "Parent" then
                          return
                        else
                          pcall(function()
                      if _c1_1[I] ~= _c1_2[I] then
                        _c1_1[I] = _c1_2[I]
                      end
                    end)
                          return
                        end
                      end
                    end
                  end)(item, v11)
                  _R[6] = item.Changed:Connect(v171)
                  _pc = 30185
                else
                  table.remove(_forStack)
                  _pc = 37950
                end
              else
                do local _i, _s, _c = ipairs(v8.Beequips[item3]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 34840
              end
            else
              if _pc <= 36831 then
                if _pc <= 36111 then
                  setthreadidentity(5)
                  require(game.workspace.Toys["Memory Match"].ClientEffect)()
                  setthreadidentity(8)
                  _R[6] = os.clock()
                  _pc = 18819
                else
                  v7 = function()
                    Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "eviction_end" }))
                    return
                  end
                  task.spawn(v7)
                  _pc = 31873
                end
              else
                _R[6] = table.insert
                v7 = { name = v20.DisplayName }
                v10 = v20.Requirements.Lvl
                if v10 then
                  _pc = 23861
                else
                  _pc = 18975
                end
              end
            end
          else
            if _pc <= 37950 then
              if _pc <= 37916 then
                if _pc <= 37325 then
                  v10 = v23
                  _pc = 32382
                else
                  _R[6] = item4
                  _pc = 29701
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i4 = _gv0
                  item3 = _gv1
                  _pc = 35973
                else
                  _pc = 28945
                end
              end
            else
              if _pc <= 38256 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i3 = _gv0
                  item2 = _gv1
                  _pc = 25261
                else
                  _pc = 24915
                end
              else
                if v10 then
                  _pc = 32382
                else
                  _pc = 37325
                end
              end
            end
          end
        end
      end
    end
  end
end
