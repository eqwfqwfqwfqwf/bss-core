-- ============================================================================
-- Atlas BSS :: features/hive_amulets.lua
-- Hive automation (Gifted Basic, Royal Jelly, Mutations, Level Up) & Moon/Star Amulet roller
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v6, v7, v8, v17, v18, v19, v20, v21, v147
  v17 = function(ctx)
    local v4, i, item, k, v11, v12, v14, v16, v17, v19, v20, v21
    local v22, v23, v27, v29
    v4 = Atlas.Config.hive.bee
    i = not v4
    if v4 then
      if not next(Atlas.Config.hive.bee) then
        Atlas.UI.Notify("Auto Gifted Basic Bee", "No bee selected")
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.giftedbasic, false)
        return
      end
    elseif i then
      Atlas.UI.Notify("Auto Gifted Basic Bee", "No bee selected")
      Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.giftedbasic, false)
      return
    end
    v17 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
    if not v17.Settings then
      i = {}
      v17.Settings = i
    end
    v4 = {}
    v12 = v4
    v12[1] = "RollToLegendary"
    v12[2] = "RollToMythic"
    v12[3] = "RollToMutation"
    v12[4] = "RollToGifted"
    for i, item in ipairs(v4) do
      Atlas.Events.PlayerSettingsEvent:FireServer(item, false)
      v17.Settings[item] = false
    end
    for k in pairs(Atlas.Config.hive.bee) do
      if ctx.cancelled then
        return true
      else
        v4, i = string.match(k, "(%d+),(%d+)")
        v12 = v4
        v27 = i
        if v12 and v27 then
          v4 = v17.Honeycomb["x" .. v12]
          if v4 then
            v29 = v4["y" .. v27]
            if v29 and (v29.Type ~= "Basic" or v29.Traits[1] ~= "Gifted") then
              v4 = v17.Eggs.RoyalJelly
              if v4 and v4 ~= 0 then
                v4 = v17.Eggs.Basic
                if v4 and v4 ~= 0 then
                  v19 = Atlas.UI.Console.status
                  if v29.Type ~= "Basic" then
                    v22 = "basic egg"
                  else
                    v22 = "royal jelly"
                  end
                  v19(nil, "Using", v22, "on cell x" .. v12 .. " y" .. v27)
                  if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive") then
                    if v29.Type ~= "Basic" then
                      ctx = "Basic"
                    else
                      ctx = "RoyalJelly"
                    end
                    v19, v20, v21, v22, v23 = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(tonumber(v12), tonumber(v27), ctx, 1, false)
                    if v20 then
                      v17.Eggs[ctx] = v19
                      v17.Honeycomb = v21
                      v17.DiscoveredBees = v22
                      v17.Totals.EggUses = v23
                      Atlas.ClientStatCache(Atlas.Modules.GateManager)
                      if Atlas.Features and Atlas.Features.SyncBeeCountAndFields then
                        pcall(Atlas.Features.SyncBeeCountAndFields, v17)
                      end
                      task.wait(0.3)
                      if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                        pcall(Atlas.Features.DismissBeePopUp, 0.25)
                      end
                      return true
                    else
                      v4 = Atlas.UI.Console.error
                      if v29.Type ~= "Basic" then
                        item = "basic egg"
                      else
                        item = "royal jelly"
                      end
                      v4("Failed to use " .. item .. " on cell x" .. v12 .. " y" .. v27)
                      Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                      return
                    end
                  else
                    return true
                  end
                else
                  if Atlas.Config.hive.buyeggs then
                    v11 = Atlas.Config.hive.eggsamount
                    if Atlas.Config.hive.buyall and v11 then
                      v19 = v11
                    else
                      v19 = 1
                    end
                    v16 = { Category = "Eggs", Type = "Basic", Amount = v19 }
                    v14 = Atlas.ClientStatCache(Atlas.Modules.ItemPackages.GetCost, v16, v17)
                    if v14 and (v14.Amount and v14.Amount <= Atlas.Player.LocalPlayer.CoreStats.Honey.Value) then
                      Atlas.UI.Console.status(nil, "Purchasing", v11 .. "x basic eggs")
                      i = 0
                      if i < v11 then
                        while true do
                          if ctx.cancelled then
                            return true
                          elseif Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.BasicEggShop, "Basic Egg Shop") then
                            if Atlas.Player.LocalPlayer.CoreStats.Honey.Value < Atlas.ClientStatCache(Atlas.Modules.ItemPackages.GetCost, v16, v17).Amount then
                              if 0 < i then
                                return true
                              else
                                Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                                return
                              end
                            elseif Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", v16) then
                              i = i + v19
                              task.wait(0.25)
                              v17 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                              if not (i < v11) then
                                if 0 < i then
                                  return true
                                else
                                  Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                                  return
                                end
                              end
                            else
                              Atlas.UI.Console.error("Failed to buy basic eggs")
                              if 0 < i then
                                return true
                              else
                                Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                                return
                              end
                            end
                          else
                            return true
                          end
                        end
                      end
                      if v11 <= i then
                        return true
                      end
                    end
                  end
                  Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                  return
                end
              else
                i = Atlas.Config.hive.rjamount * 1000000
                if Atlas.Config.hive.buyrj and i <= Atlas.Player.LocalPlayer.CoreStats.Honey.Value then
                  v11 = Atlas.Config.hive.rjamount
                  if Atlas.Config.hive.buyall and v11 then
                    v19 = v11
                  elseif v11 ~= 100 then
                    v19 = 10
                  else
                    v19 = 100
                  end
                  v16 = { Category = "Eggs", Type = "RoyalJelly", Amount = v19 }
                  Atlas.UI.Console.status(nil, "Purchasing", v11 .. "x royal jellies (" .. Atlas.Utils.FormatNumber(i) .. " honey)")
                  i = 0
                  if i < v11 then
                    while true do
                      if ctx.cancelled then
                        return true
                      elseif Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop") then
                        if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", v16) then
                          i = i + v19
                          task.wait(0.25)
                          v17 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                          if not (i < v11) then
                            if v11 <= i then
                              Atlas.State.Trackers.rjnextwake = nil
                              return true
                            else
                              Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                              return
                            end
                          end
                        else
                          Atlas.UI.Console.error("Failed to buy royal jellies")
                          if 0 < i then
                            Atlas.State.Trackers.rjnextwake = nil
                            return true
                          else
                            Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                            return
                          end
                        end
                      else
                        return true
                      end
                    end
                  end
                  if v11 <= i then
                    Atlas.State.Trackers.rjnextwake = nil
                    return true
                  end
                end
                Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                return
              end
            end
          end
        end
      end
    end
    return
  end
  v18 = function(ctx)
    local v1, k, k2, v, v9, v11, v14, v16, k3, v22, v23, k4
    local _forStack = {}
    local _pc = 21
    while _pc do
      if _pc <= 195 then
        if _pc <= 144 then
          if _pc <= 103 then
            if _pc <= 30 then
              if _pc <= 21 then
                if _pc <= 2 then
                  if Atlas.Config.hive.rjbeetypes and next(Atlas.Config.hive.rjbeetypes) or Atlas.Config.hive.rjrarity and next(Atlas.Config.hive.rjrarity) then
                    _pc = 30
                  else
                    _pc = 103
                  end
                else
                  if Atlas.Config.hive.bee and next(Atlas.Config.hive.bee) then
                    _pc = 2
                  else
                    _pc = 42
                  end
                end
              else
                v14 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                do local _i, _s, _c = pairs(Atlas.Config.hive.bee); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 249
              end
            else
              if _pc <= 42 then
                Atlas.UI.Notify("Auto Royal Jelly", "No bee selected")
                Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.rj, false)
                return
              else
                Atlas.UI.Notify("Auto Royal Jelly", "No bees or rarities selected")
                Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.rj, false)
                return
              end
            end
          else
            if _pc <= 122 then
              if _pc <= 113 then
                if _pc <= 110 then
                  v16 = v1["y" .. v11]
                  if v16 then
                    _pc = 211
                  else
                    _pc = 249
                  end
                else
                  k2, v = string.match(k, "(%d+),(%d+)")
                  v9 = k2
                  v11 = v
                  if v9 and v11 then
                    _pc = 205
                  else
                    _pc = 249
                  end
                end
              else
                v = "Any " .. Atlas.Modules.BeeTypes[v16.Type].Rarity
                do local _i, _s, _c = pairs(Atlas.Config.hive.rjrarity); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 144
              end
            else
              if _pc <= 142 then
                v1 = true
                _pc = 150
              else
                v1 = nil
                _pc = 145
              end
            end
          end
        else
          if _pc <= 161 then
            if _pc <= 153 then
              if _pc <= 150 then
                if _pc <= 145 then
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k4 = _gv0
                    _pc = 153
                  else
                    _pc = 150
                  end
                else
                  table.remove(_forStack)
                  if v1 then
                    _pc = 249
                  else
                    _pc = 244
                  end
                end
              else
                if k4 ~= v then
                  _pc = 144
                else
                  _pc = 142
                end
              end
            else
              if _pc <= 160 then
                return true
              else
                if Atlas.Config.hive.rjrarity then
                  _pc = 122
                else
                  _pc = 244
                end
              end
            end
          else
            if _pc <= 188 then
              if _pc <= 166 then
                if _pc <= 164 then
                  if ctx.cancelled then
                    _pc = 160
                  else
                    _pc = 113
                  end
                else
                  return
                end
              else
                v1 = true
                _pc = 190
              end
            else
              if _pc <= 190 then
                table.remove(_forStack)
                if v1 then
                  _pc = 249
                else
                  _pc = 240
                end
              else
                if v ~= "Gifted" then
                  _pc = 197
                else
                  _pc = 188
                end
              end
            end
          end
        end
      else
        if _pc <= 235 then
          if _pc <= 209 then
            if _pc <= 200 then
              if _pc <= 199 then
                if _pc <= 197 then
                  v1 = nil
                  _pc = 199
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v = _gv1
                    _pc = 195
                  else
                    _pc = 190
                  end
                end
              else
                do local _i, _s, _c = ipairs(v16.Traits); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 197
              end
            else
              if _pc <= 205 then
                v1 = v14.Honeycomb["x" .. v9]
                if v1 then
                  _pc = 110
                else
                  _pc = 249
                end
              else
                table.remove(_forStack)
                if v1 then
                  _pc = 249
                else
                  _pc = 161
                end
              end
            end
          else
            if _pc <= 227 then
              if _pc <= 225 then
                if _pc <= 211 then
                  if Atlas.Config.hive.rjstopgifted then
                    _pc = 200
                  else
                    _pc = 240
                  end
                else
                  v1 = nil
                  _pc = 227
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k3 = _gv0
                  _pc = 237
                else
                  _pc = 209
                end
              end
            else
              if _pc <= 228 then
                do local _i, _s, _c = pairs(Atlas.Config.hive.rjbeetypes); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 225
              else
                v1 = true
                _pc = 209
              end
            end
          end
        else
          if _pc <= 270 then
            if _pc <= 244 then
              if _pc <= 240 then
                if _pc <= 237 then
                  if v16.Type ~= k3 then
                    _pc = 225
                  else
                    _pc = 235
                  end
                else
                  if Atlas.Config.hive.rjbeetypes then
                    _pc = 228
                  else
                    _pc = 161
                  end
                end
              else
                if v14.Eggs.RoyalJelly and v14.Eggs.RoyalJelly ~= 0 then
                  _pc = 316
                else
                  _pc = 327
                end
              end
            else
              if _pc <= 249 then
                local _lf = _forStack[#_forStack]
                local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  _pc = 164
                else
                  _pc = 166
                end
              else
                v14.Eggs.RoyalJelly = ctx
                v14.Honeycomb = v22
                v14.DiscoveredBees = v23
                v14.Totals.EggUses = k4
                Atlas.ClientStatCache(Atlas.Modules.GateManager)
                task.wait(0.3)
                if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                  pcall(Atlas.Features.DismissBeePopUp, 0.25)
                end
                return true
              end
            end
          else
            if _pc <= 300 then
              if _pc <= 299 then
                if _pc <= 280 then
                  Atlas.UI.Console.error("Failed to use royal jelly on cell x" .. v9 .. " y" .. v11)
                  Atlas.State.Trackers.rjnextwake = os.clock() + 300
                  return
                else
                  return true
                end
              else
                ctx, k3, v22, v23, k4 = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(tonumber(v9), tonumber(v11), "RoyalJelly", 1, false)
                if k3 then
                  _pc = 270
                else
                  _pc = 280
                end
              end
            else
              if _pc <= 316 then
                Atlas.UI.Console.status(nil, "Using royal jelly on cell x" .. v9 .. " y" .. v11)
                if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive") then
                  _pc = 300
                else
                  _pc = 299
                end
              else
                Atlas.State.Trackers.rjnextwake = os.clock() + 300
                return
              end
            end
          end
        end
      end
    end
  end
  v19 = function(ctx)
    local k, v, v5, k2, v7, v8, v9, k3, v12, v13, v14, v15
    local v16, v19, v26, k4, v2, v30, v31
    local _forStack = {}
    local _pc = 44
    while _pc do
      if _pc <= 320 then
        if _pc <= 217 then
          if _pc <= 154 then
            if _pc <= 75 then
              if _pc <= 44 then
                if _pc <= 29 then
                  if _pc <= 6 then
                    Atlas.UI.Notify("Auto Mutations", "No bee selected")
                    Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.mutations, false)
                    return
                  else
                    k3, v12, v13, v14, v15 = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(tonumber(v8), tonumber(v9), k, v16, false)
                    if v12 then
                      _pc = 624
                    else
                      _pc = 614
                    end
                  end
                else
                  k = Atlas.Config.hive.bee
                  v = not k
                  if k then
                    _pc = 75
                  else
                    _pc = 562
                  end
                end
              else
                if _pc <= 65 then
                  v8 = 0
                  if Atlas.Config.hive.mutations2 then
                    _pc = 590
                  else
                    _pc = 140
                  end
                else
                  if not next(Atlas.Config.hive.bee) then
                    _pc = 6
                  else
                    _pc = 65
                  end
                end
              end
            else
              if _pc <= 109 then
                if _pc <= 94 then
                  v19 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                  if v19.Settings then
                    _pc = 563
                  else
                    _pc = 567
                  end
                else
                  v19.Settings.RollToMutation = true
                  Atlas.Events.PlayerSettingsEvent:FireServer("RollToMutation", true)
                  _pc = 549
                end
              else
                if _pc <= 140 then
                  if v8 ~= 0 then
                    _pc = 502
                  else
                    _pc = 513
                  end
                else
                  k, v = string.match(k3, "(%d+),(%d+)")
                  v8 = k
                  v9 = v
                  if v8 and v9 then
                    _pc = 408
                  else
                    _pc = 403
                  end
                end
              end
            end
          else
            if _pc <= 182 then
              if _pc <= 169 then
                if _pc <= 163 then
                  v31 = "bitterberries"
                  _pc = 250
                else
                  if v5.Mutas then
                    _pc = 333
                  else
                    _pc = 399
                  end
                end
              else
                if _pc <= 171 then
                  if not Atlas.Config.hive.neonberry then
                    _pc = 213
                  elseif v19.Eggs.Neonberry and v19.Eggs.Neonberry ~= 0 then
                    _pc = 277
                  else
                    _pc = 339
                  end
                else
                  v19.Eggs.Neonberry = v26
                  v19.Honeycomb = k4
                  v19.DiscoveredBees = v2
                  v19.Totals.EggUses = v30
                  Atlas.ClientStatCache(Atlas.Modules.GateManager)
                  task.wait(0.3)
                  return true
                end
              end
            else
              if _pc <= 197 then
                if _pc <= 194 then
                  v31 = "royal jelly"
                  _pc = 250
                else
                  Atlas.UI.Console.error("Failed to use neonberry on cell x" .. v8 .. " y" .. v9)
                  Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                  return
                end
              else
                if _pc <= 213 then
                  if Atlas.Config.hive.feedtype ~= "Bitterberry" then
                    _pc = 194
                  else
                    _pc = 163
                  end
                else
                  v = Atlas.Config.hive.mutations2[k4]
                  if v then
                    _pc = 287
                  else
                    _pc = 272
                  end
                end
              end
            end
          end
        else
          if _pc <= 266 then
            if _pc <= 250 then
              if _pc <= 226 then
                if _pc <= 225 then
                  k = nil
                  _pc = 226
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k4 = _gv0
                    v2 = _gv1
                    _pc = 217
                  else
                    _pc = 264
                  end
                end
              else
                if _pc <= 242 then
                  do local _i, _s, _c = pairs(v5.Mutas); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 225
                else
                  Atlas.UI.Console.status(nil, "Using", v31, "on cell x" .. v8 .. " y" .. v9)
                  if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive") then
                    _pc = 291
                  else
                    _pc = 319
                  end
                end
              end
            else
              if _pc <= 261 then
                if _pc <= 257 then
                  if Atlas.Config.hive.feedtype ~= "Royal Jelly" or v19.Eggs.RoyalJelly and not (v19.Eggs.RoyalJelly < 1000) then
                    _pc = 323
                  else
                    _pc = 365
                  end
                else
                  if v2 >= v[2] then
                    _pc = 320
                  else
                    _pc = 225
                  end
                end
              else
                if _pc <= 264 then
                  table.remove(_forStack)
                  if k then
                    _pc = 403
                  else
                    _pc = 399
                  end
                else
                  return true
                end
              end
            end
          else
            if _pc <= 287 then
              if _pc <= 272 then
                if _pc <= 269 then
                  v16 = Atlas.Config.hive.feedamount
                  if v16 then
                    _pc = 29
                  else
                    _pc = 645
                  end
                else
                  k2 = v
                  if k2 then
                    _pc = 261
                  else
                    _pc = 225
                  end
                end
              else
                if _pc <= 277 then
                  Atlas.UI.Console.status(nil, "Using neonberry on cell x" .. v8 .. " y" .. v9)
                  if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive") then
                    _pc = 379
                  else
                    _pc = 266
                  end
                else
                  k2 = v[1]
                  if k2 then
                    _pc = 261
                  else
                    _pc = 225
                  end
                end
              end
            else
              if _pc <= 300 then
                if _pc <= 291 then
                  k = string.gsub(Atlas.Config.hive.feedtype, " ", "")
                  if Atlas.Config.hive.feedtype ~= "Bitterberry" then
                    _pc = 645
                  else
                    _pc = 269
                  end
                else
                  Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                  return
                end
              else
                if _pc <= 319 then
                  return true
                else
                  k = true
                  _pc = 264
                end
              end
            end
          end
        end
      else
        if _pc <= 460 then
          if _pc <= 406 then
            if _pc <= 379 then
              if _pc <= 339 then
                if _pc <= 333 then
                  if _pc <= 323 then
                    if v5.Radiation then
                      _pc = 213
                    else
                      _pc = 171
                    end
                  else
                    k = Atlas.Config.hive.feedtype == "Bitterberry"
                    if k or Atlas.Config.hive.beetypes[v5.Type] then
                      _pc = 242
                    else
                      _pc = 399
                    end
                  end
                else
                  Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                  return
                end
              else
                if _pc <= 365 then
                  Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                  return
                else
                  v26, ctx, k4, v2, v30 = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(tonumber(v8), tonumber(v9), "Neonberry", 1, false)
                  if ctx then
                    _pc = 182
                  else
                    _pc = 197
                  end
                end
              end
            else
              if _pc <= 403 then
                if _pc <= 399 then
                  if Atlas.Config.hive.feedtype ~= "Bitterberry" or v19.Eggs.Bitterberry and not (v19.Eggs.Bitterberry < Atlas.Config.hive.feedamount) then
                    _pc = 257
                  else
                    _pc = 300
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    _pc = 416
                  else
                    _pc = 406
                  end
                end
              else
                if _pc <= 404 then
                  return true
                else
                  return
                end
              end
            end
          else
            if _pc <= 426 then
              if _pc <= 412 then
                if _pc <= 408 then
                  k = v19.Honeycomb["x" .. v8]
                  if k then
                    _pc = 412
                  else
                    _pc = 403
                  end
                else
                  v5 = k["y" .. v9]
                  if v5 then
                    _pc = 169
                  else
                    _pc = 403
                  end
                end
              else
                if _pc <= 416 then
                  if ctx.cancelled then
                    _pc = 404
                  else
                    _pc = 154
                  end
                else
                  Atlas.UI.Notify("Auto Mutations", "No bee types selected")
                  Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.mutations, false)
                  return
                end
              end
            else
              if _pc <= 453 then
                if _pc <= 439 then
                  k2, v7, v8 = pairs(Atlas.Config.hive.beetypes)
                  v5 = 0
                  table.insert(_forStack, _prepGenIter(k2, v7, v8))
                  _pc = 460
                else
                  table.remove(_forStack)
                  if v5 ~= 0 then
                    _pc = 94
                  else
                    _pc = 426
                  end
                end
              else
                if _pc <= 456 then
                  if v5 ~= 0 then
                    _pc = 94
                  else
                    _pc = 426
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    _pc = 462
                  else
                    _pc = 453
                  end
                end
              end
            end
          end
        else
          if _pc <= 563 then
            if _pc <= 513 then
              if _pc <= 500 then
                if _pc <= 462 then
                  v5 = v5 + 1
                  _pc = 460
                else
                  v5 = 0
                  if Atlas.Config.hive.beetypes then
                    _pc = 439
                  else
                    _pc = 456
                  end
                end
              else
                if _pc <= 502 then
                  if Atlas.Config.hive.feedtype ~= "Royal Jelly" then
                    _pc = 94
                  else
                    _pc = 500
                  end
                else
                  Atlas.UI.Notify("Auto Mutations", "No mutations selected")
                  Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.mutations, false)
                  return
                end
              end
            else
              if _pc <= 549 then
                if _pc <= 545 then
                  table.remove(_forStack)
                  if v8 ~= 0 then
                    _pc = 502
                  else
                    _pc = 513
                  end
                else
                  do local _i, _s, _c = pairs(Atlas.Config.hive.bee); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 403
                end
              else
                if _pc <= 562 then
                  if v then
                    _pc = 6
                  else
                    _pc = 65
                  end
                else
                  if Atlas.Config.hive.feedtype ~= "Royal Jelly" then
                    _pc = 549
                  else
                    _pc = 109
                  end
                end
              end
            end
          else
            if _pc <= 586 then
              if _pc <= 583 then
                if _pc <= 567 then
                  v = {}
                  v19.Settings = v
                  _pc = 563
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 586
                  else
                    _pc = 545
                  end
                end
              else
                if _pc <= 584 then
                  v8 = v8 + 1
                  _pc = 583
                else
                  if v[1] then
                    _pc = 584
                  else
                    _pc = 583
                  end
                end
              end
            else
              if _pc <= 614 then
                if _pc <= 590 then
                  k, v, v5 = pairs(Atlas.Config.hive.mutations2)
                  v8 = 0
                  table.insert(_forStack, _prepGenIter(k, v, v5))
                  _pc = 583
                else
                  Atlas.UI.Console.error("Failed to use", v31, "on cell x" .. v8 .. " y" .. v9)
                  Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                  return
                end
              else
                if _pc <= 624 then
                  v19.Eggs[k] = k3
                  v19.Honeycomb = v13
                  v19.DiscoveredBees = v14
                  v19.Totals.EggUses = v15
                  Atlas.ClientStatCache(Atlas.Modules.GateManager)
                  task.wait(0.3)
                  return true
                else
                  v16 = 1
                  _pc = 29
                end
              end
            end
          end
        end
      end
    end
  end
  v20 = { Digital = 1, Tabby = 2, Crimson = 3 }
  v21 = {
    Event = 4,
    Mythic = 5,
    Legendary = 6,
    Epic = 7,
    Rare = 8,
    Common = 9,
  }
  v6 = {
    10000000000,
    1000000000,
    100000000,
    10000000,
    1000000,
    100000,
    10000,
    1000,
    100,
    10,
  }
  Atlas.Features.LevelUpHive = (function(_c1_1, _c1_2, _c1_3)
    return function(ctx, p2)
      local v3, k, v, k2, v2, v10, v11, v12, v13, v14, v16, v18
      local v19, v21, v22, k3, v4, v32, i, item, i2, item2, v38, v39
      local v40, v41, v42, v43, v44
      v16 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
      v11 = {}
      v18 = Atlas.Config.hive.targetlvl
      v19 = Atlas.Modules.LvlToBond[v18]
      if v19 then
        for k, v in pairs(v16.Honeycomb) do
          if type(v) == "table" then
            for k2, v2 in pairs(v) do
              if type(v2) == "table" and type(v2.Type) == "string" then
                v21 = tonumber(string.sub(k, 2))
                v3 = tonumber(string.sub(k2, 2))
                local btDef = Atlas.Modules.BeeTypes and Atlas.Modules.BeeTypes[v2.Type]
                v12 = (type(btDef) == "table" and btDef.Rarity)
                  or (Atlas.Data and Atlas.Data.ShopItems and Atlas.Data.ShopItems.event and Atlas.Data.ShopItems.event[v2.Type] and "Event")
                  or "Common"
                local curLvl = tonumber(v2.Lvl) or 1
                v13 = curLvl < v18
                if v13 then
                  v13 = v19 - (Atlas.Modules.LvlToBond[curLvl] or 0)
                  if not v13 then
                    v13 = 0
                  end
                else
                  v13 = 0
                end
                v14 = table.insert
                v22 = { x = v21, y = v3, lvl = curLvl }
            v21 = v13 > 0
            if v21 then
              if not v13 then
                v13 = nil
              end
            else
              v13 = v21
              if not v13 then
                v13 = nil
              end
            end
            v22.neededbond = v13
            v13 = _c1_1[v2.Type]
            if not v13 then
              v13 = _c1_2[v12]
              if not v13 then
                v13 = 99
              end
            end
            v22.priority = v13
            v14(v11, v22)
              end
            end
          end
        end
        k = function(p1, p2)
          return p1.priority < p2.priority
        end
        table.sort(v11, k)
        v3 = v16.ModifierCaches and v16.ModifierCaches.Value and v16.ModifierCaches.Value.TreatBondMultiplier
        if v3 then
          v10 = tonumber(v3._) or 1
        else
          v10 = 1
        end
        if not v10 or v10 <= 0 then
          v10 = 1
        end
        k3, v4, v32 = ipairs(v11)
        v3 = 0
        local perBeeTreats = 0
        for k3, v4 in k3, v4, v32 do
          if v4.neededbond then
            v3 = v3 + v4.neededbond
            perBeeTreats = perBeeTreats + math.ceil(v4.neededbond / (10 * v10))
          end
        end
        if v3 ~= 0 then
          k2 = perBeeTreats
          v3 = (v16.Eggs and tonumber(v16.Eggs.Treat)) or 0
          v12 = k2 - v3
          v = v12 * 10000
          if p2 then
            if 0 < v12 and v then
              return v
            else
              return 0
            end
          elseif 0 < v12 then
            if Atlas.Config.hive.buytreats and Atlas.Player.LocalPlayer.CoreStats.Honey.Value >= v then
              Atlas.UI.Console.status(nil, "Purchasing", v12 .. "x treats (" .. Atlas.Utils.FormatNumber(v) .. " honey)")
              k = 0
              if k < v12 then
                while true do
                  if ctx and ctx.cancelled then
                    return true, "cancelled"
                  elseif Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.TreatShop, "Treat Shop") then
                    if Atlas.Config.hive.buyall2 and v12 then
                      v13 = v12
                    else
                      v13 = 1
                      local remTreats = v12 - k
                      for i, item in ipairs(_c1_3) do
                        if item <= remTreats then
                          v13 = item
                          break
                        end
                      end
                    end
                    v38 = { Category = "Eggs", Type = "Treat", Amount = v13 }
                    if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", v38) then
                      k = k + v13
                      task.wait(0.25)
                      v16 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                      if not (k < v12) then
                        if v12 <= k then
                          Atlas.State.Trackers.lvlupnextwake = nil
                          return true, "purchased"
                        else
                          Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
                          return nil, "failed"
                        end
                      end
                    else
                      Atlas.UI.Console.error("Failed to buy treats")
                      Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
                      return nil, "failed"
                    end
                  elseif ctx and ctx.cancelled then
                    return true, "cancelled"
                  else
                    Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
                    return nil, "walk_failed"
                  end
                end
              end
              if v12 <= k then
                Atlas.State.Trackers.lvlupnextwake = nil
                return true, "purchased"
              end
            end
            Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
            return nil, "failed"
          else
            local fedAny = false
            for i2, item2 in ipairs(v11) do
              local ownedTreats = (v16.Eggs and tonumber(v16.Eggs.Treat)) or 0
              if ctx and ctx.cancelled then
                return true, "cancelled"
              elseif item2.neededbond and ownedTreats > 0 then
                v44 = math.min(math.ceil(item2.neededbond / (10 * v10)), ownedTreats)
                Atlas.UI.Console.status(nil, "Feeding x" .. v44, "treats to cell x" .. item2.x .. " y" .. item2.y)
                if Atlas.Movement.WalkTo(ctx, Atlas.Player.LocalPlayer.SpawnPos.Value.Position, "Hive") then
                  v39, v40, v41, v42, v43 = Atlas.Events.ConstructHiveCellFromEgg:InvokeServer(item2.x, item2.y, "Treat", v44, false)
                  if v40 then
                    fedAny = true
                    if v16.Eggs then v16.Eggs.Treat = v39 end
                    v16.Honeycomb = v41
                    v16.DiscoveredBees = v42
                    if v16.Totals then v16.Totals.EggUses = v43 end
                    Atlas.ClientStatCache(Atlas.Modules.GateManager)
                    task.wait(0.3)
                  else
                    Atlas.UI.Console.error("Failed to use", "Treat", "on cell x" .. item2.x .. " y" .. item2.y)
                    Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
                    return nil, "feed_failed"
                  end
                elseif ctx and ctx.cancelled then
                  return true, "cancelled"
                else
                  Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
                  return nil, "walk_failed"
                end
              end
            end
            if fedAny then
              Atlas.State.Trackers.lvlupnextwake = nil
            end
            return nil, fedAny and "fed" or "noop"
          end
        else
          if not p2 and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.lvlup then
            Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.lvlup, false)
          end
          if p2 then
            return 0
          else
            return nil, "done"
          end
        end
      else
        if not p2 then
          Atlas.UI.Notify("Auto Level Up", "Invalid target level")
          if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.lvlup then
            Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.lvlup, false)
          end
          return nil, "invalid"
        end
        return 0, "invalid"
      end
    end
  end)(v20, v21, v6)

  -- === Task: hive ===
  v147 = (function(_c1_1, _c1_2, _c1_3)
    return function(p1)
      if Atlas.Config.hive.giftedbasic then
        if Atlas.State.Trackers.giftedbasicnextwake then
          if Atlas.State.Trackers.giftedbasicnextwake < os.clock() and _c1_1(p1) then
            return true
          end
        elseif _c1_1(p1) then
          return true
        end
      end
      if Atlas.Config.hive.rj then
        if Atlas.State.Trackers.rjnextwake then
          if Atlas.State.Trackers.rjnextwake < os.clock() and _c1_2(p1) then
            return true
          end
        elseif _c1_2(p1) then
          return true
        end
      end
      if Atlas.Config.hive.mutations then
        if Atlas.State.Trackers.mutationsnextwake then
          if Atlas.State.Trackers.mutationsnextwake < os.clock() and _c1_3(p1) then
            return true
          end
        elseif _c1_3(p1) then
          return true
        end
      end
      if Atlas.Config.hive.lvlup then
        if Atlas.State.Trackers.lvlupnextwake then
          if Atlas.State.Trackers.lvlupnextwake < os.clock() and Atlas.Features.LevelUpHive(p1) then
            return true
          end
        elseif Atlas.Features.LevelUpHive(p1) then
          return true
        end
      end
      if not (Atlas.Config.hive.giftedbasic or Atlas.Config.hive.rj or Atlas.Config.hive.mutations or Atlas.Config.hive.lvlup) then
        Atlas.TaskManager.tasks.hive = nil
      end
      return
    end
  end)(v17, v18, v19)
  Atlas.TaskManager:Add("hive", v147, _R[5], "hive")
  v6 = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp
  v7 = (function(_c1_1, _c1_2)
    return function(ctx)
      local v2, v3, now, visible, v11
      if Atlas.Config.vars.movement ~= "Tween" then
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.moonamulet, false)
        return
      else
        v2 = Atlas.Config.amulet.moon
        v3 = not v2
        if v2 then
          if not Atlas.Config.amulet.moon.P1 then
            Atlas.UI.Notify("Auto Moon Amulet", "No amulet config set")
            Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.moonamulet, false)
            return
          end
        elseif v3 then
          Atlas.UI.Notify("Auto Moon Amulet", "No amulet config set")
          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.moonamulet, false)
          return
        end
        v11 = workspace.Toys and workspace.Toys:FindFirstChild("Moon Amulet Generator")
        if not v11 then
          Atlas.State.Trackers.moonamuletnextwake = os.clock() + 300
          return
        end
        local _moonRollFails = 0
        while true do
          if ctx.cancelled then
            return true
          else
            v3 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "MoonCharm" })
            if v3 then
              if v3 < 100 then
                Atlas.State.Trackers.moonamuletnextwake = os.clock() + 300
                return
              end
            elseif 0 < 100 then
              Atlas.State.Trackers.moonamuletnextwake = os.clock() + 300
              return
            end
            Atlas.UI.Console.status(nil, "Doing", "Moon Amulet", "Generator")
            visible = _c1_1.Visible
            if visible and string.find(_c1_1.AmuletFrame.Title.Text, "Moon Amulet", 1, true) then
              v2 = _c1_2.ShouldReplace(Atlas.Config.amulet.moon, "Moon Amulet")
              if v2 ~= "disable" then
                if v2 then
                  while _c1_1.Visible do
                    task.wait(1)
                    if ctx.cancelled then
                      return true
                    end
                  end
                end
              else
                Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.moonamulet, false)
                return
              end
            end
            if Atlas.Movement.WalkTo(ctx, v11.Platform.Position, "Moon Amulet Generator") then
              Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, v11)
              now = os.clock()
              while true do
                v2 = ctx.cancelled
                v3 = not v2
                if v2 then
                  if v3 then
                    v2 = Atlas.State.Trackers["Moon Amulet"]
                    v3 = not v2
                    if v2 then
                      if os.clock() - Atlas.State.Trackers["Moon Amulet"] > 0.5 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    elseif v3 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                  end
                else
                  v3 = os.clock() - now < 4
                  if v3 then
                    v2 = Atlas.State.Trackers["Moon Amulet"]
                    v3 = not v2
                    if v2 then
                      if os.clock() - Atlas.State.Trackers["Moon Amulet"] > 0.5 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    elseif v3 then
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
              local _gotMoon = Atlas.State.Trackers["Moon Amulet"] and (os.clock() - Atlas.State.Trackers["Moon Amulet"] <= 0.6)
              if _gotMoon then
                _moonRollFails = 0
              else
                _moonRollFails = _moonRollFails + 1
                if _moonRollFails >= 3 then
                  Atlas.State.Trackers.moonamuletnextwake = os.clock() + 120
                  return
                end
              end
            else
              return true
            end
          end
        end
      end
    end
  end)(v6, Atlas.Features.AmuletUtils)
  v8 = (function(_c1_1, _c1_2)
    return function(ctx)
      local v2, v4, v5, v7, v9, v11, v13, v18, val
      local _canRedCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
      if Atlas.Config.vars.movement ~= "Tween" and not _canRedCannon then
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.staramulet, false)
        return
      elseif Atlas.Config.amulet.star and (Atlas.Config.amulet.star.P1 and Atlas.Config.amulet.star.Type) then
        v13 = Atlas.Config.amulet.star.Type .. " Star Amulet"
        v18 = v13 .. " Generator"
        v7 = workspace.Toys and workspace.Toys:FindFirstChild(v18)
        if not v7 then
          Atlas.State.Trackers.staramuletnextwake = os.clock() + 300
          return
        end
        val = v7.Cooldown.Value
        local _starRollFails = 0
        while true do
          if ctx.cancelled then
            return true
          else
            v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "ToyTimes", v18 })
            if v9 and os.time() - v9 < val then
              v2 = os.clock()
              while true do
                v4 = ctx.cancelled
                v5 = not v4
                if v4 then
                  if v5 then
                    if os.clock() - v2 <= 1 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                  end
                else
                  v5 = os.time() - v9 < val
                  if v5 then
                    if os.clock() - v2 <= 1 then
                      Atlas.Services.RunService.Heartbeat:Wait()
                      continue
                    end
                  end
                end
                break
              end
            end
            v4, v5 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v7)
            if v4 and v5 ~= "Red" then
              Atlas.UI.Elements.toys.availablerolls.Text = "Available Rolls: " .. math.floor(Atlas.Player.LocalPlayer.CoreStats.Honey.Value / v7.CostAmount.Value)
              Atlas.UI.Console.status(nil, "Doing", v13, "Generator")
              v2 = _c1_1.Visible
              if v2 and string.find(_c1_1.AmuletFrame.Title.Text, v13, 1, true) then
                v11 = _c1_2.ShouldReplace(Atlas.Config.amulet.star, v13)
                if v11 ~= "disable" then
                  if v11 then
                    while _c1_1.Visible do
                      task.wait(1)
                      if ctx.cancelled then
                        return true
                      end
                    end
                  end
                else
                  Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.staramulet, false)
                  return
                end
              end
              if Atlas.Movement.WalkTo(ctx, v7.Platform.Position, v18) then
                Atlas.ClientStatCache(Atlas.Modules.Toys, Atlas.Player.LocalPlayer, v7)
                v2 = os.clock()
                while true do
                  v4 = ctx.cancelled
                  v5 = not v4
                  if v4 then
                    if v5 then
                      v4 = Atlas.State.Trackers[v13]
                      v5 = not v4
                      if v4 then
                        if os.clock() - Atlas.State.Trackers[v13] > 0.5 then
                          Atlas.Services.RunService.Heartbeat:Wait()
                          continue
                        end
                      elseif v5 then
                        Atlas.Services.RunService.Heartbeat:Wait()
                        continue
                      end
                    end
                  else
                    v5 = os.clock() - v2 < 4
                    if v5 then
                      v4 = Atlas.State.Trackers[v13]
                      v5 = not v4
                      if v4 then
                        if os.clock() - Atlas.State.Trackers[v13] > 0.5 then
                          Atlas.Services.RunService.Heartbeat:Wait()
                          continue
                        end
                      elseif v5 then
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
                local _gotStar = Atlas.State.Trackers[v13] and (os.clock() - Atlas.State.Trackers[v13] <= 0.6)
                if _gotStar then
                  _starRollFails = 0
                else
                  _starRollFails = _starRollFails + 1
                  if _starRollFails >= 3 then
                    Atlas.State.Trackers.staramuletnextwake = os.clock() + 120
                    return
                  end
                end
              else
                return true
              end
            else
              Atlas.State.Trackers.staramuletnextwake = os.clock() + 300
              return
            end
          end
        end
      else
        Atlas.UI.Notify("Auto Star Amulet", "No amulet config set")
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.staramulet, false)
        return
      end
    end
  end)(v6, Atlas.Features.AmuletUtils)

  -- === Task: amulet ===
  v147 = (function(_c1_1, _c1_2)
    return function(p1)
      if Atlas.Config.amulet.moonenabled then
        if Atlas.State.Trackers.moonamuletnextwake then
          if Atlas.State.Trackers.moonamuletnextwake < os.clock() and _c1_1(p1) then
            return true
          end
        elseif _c1_1(p1) then
          return true
        end
      end
      if Atlas.Config.amulet.starenabled then
        if Atlas.State.Trackers.staramuletnextwake then
          if Atlas.State.Trackers.staramuletnextwake < os.clock() then
            return _c1_2(p1)
          end
        else
          return _c1_2(p1)
        end
      end
      return
    end
  end)(v7, v8)
  Atlas.TaskManager:Add("amulet", v147, nil, "amulet")
  return
end
