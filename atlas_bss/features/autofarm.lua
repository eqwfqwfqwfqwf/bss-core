-- ============================================================================
-- Atlas BSS :: features/autofarm.lua
-- Core autofarm helpers, field buffs/materials, EquipItem, main farm runner, sprouts, puffshrooms & field modes
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.initBuffs(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v6, v7, v20
  v20 = function(p1, p2, p3, p4, p5, p6, p7, p8)
    local v5, v15
    if p5 then
      if p2[p1] then
        v5 = os.time() - p2[p1]
        if p4 then
          p5 = p4
          if p3 then
            v15 = 1
          else
            v15 = 60
          end
        else
          p5 = 15
          if p3 then
            v15 = 1
          else
            v15 = 60
          end
        end
        if not (p5 * v15 < v5) then
          if p1 ~= "Stinger" then
            if p6 or p7 or p8 then
              if p2[p1] then
                v5 = os.time() - p2[p1]
                if p4 then
                  if p3 then
                    p2 = 1
                  else
                    p2 = 60
                  end
                else
                  p4 = 15
                  if p3 then
                    p2 = 1
                  else
                    p2 = 60
                  end
                end
                if not (p4 * p2 < v5) then
                  return
                end
              end
              if p1 ~= "Cloud Vial" then
                if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, p1) then
                  if p1 ~= "Cloud Vial" then
                    return
                  end
                else
                  return true
                end
              end
              if not (Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cloud Boost") or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cloud Boost+")) then
                return true
              end
            end
            return
          else
            return
          end
        end
      end
      return true
    end
    if p1 ~= "Stinger" then
      if p6 or p7 or p8 then
        if p2[p1] then
          v5 = os.time() - p2[p1]
          if p4 then
            if p3 then
              p2 = 1
            else
              p2 = 60
            end
          else
            p4 = 15
            if p3 then
              p2 = 1
            else
              p2 = 60
            end
          end
          if not (p4 * p2 < v5) then
            return
          end
        end
        if p1 ~= "Cloud Vial" then
          if Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, p1) then
            if p1 ~= "Cloud Vial" then
              return
            end
          else
            return true
          end
        end
        if not (Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cloud Boost") or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Cloud Boost+")) then
          return true
        end
      end
      return
    else
      return
    end
  end
  v6 = {
    "Gumdrops",
    "Stinger",
    "Enzymes",
    "Glue",
    "Oil",
    "Snowflake",
    "Blue Extract",
    "Red Extract",
    "Jelly Beans",
    "Cloud Vial",
    "Tropical Drink",
    "Purple Potion",
    "Super Smoothie",
  }
  v7 = { "Blue Drive", "Red Drive", "White Drive", "Glitched Drive" }
  Atlas.Features.UseBuffs = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3)
      local i, item, v6, i2, item2, v10, v11, v12, v13, v14, v16, v18
      local v19, v20, v21, v22, k, v, v33, k2, v36, v37, v41, v42
      local v43, v44, v45
      p1 = p1 or {}
      local _forStack = {}
      local _pc = 816
      while _pc do
        if _pc <= 482 then
          if _pc <= 332 then
            if _pc <= 247 then
              if _pc <= 217 then
                if _pc <= 194 then
                  if _pc <= 168 then
                    if _pc <= 17 then
                      if _pc <= 8 then
                        if type(p2) ~= "table" then
                          return
                        end
                        v13 = p2.PlayerActiveTimes or {}
                        v16 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura")
                        v18 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
                        v19 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura")
                        v6 = {}
                        item = v6
                        item[1] = _c1_1
                        if p1.RBC then
                          _pc = 174
                        else
                          _pc = 168
                        end
                      else
                        p2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                        _pc = 8
                      end
                    else
                      do local _i, _s, _c = ipairs(v6); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 194
                    end
                  else
                    if _pc <= 189 then
                      if _pc <= 174 then
                        table.insert(v6, _c1_2)
                        _pc = 168
                      else
                        return
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i = _gv0
                        item = _gv1
                        _pc = 782
                      else
                        _pc = 189
                      end
                    end
                  end
                else
                  if _pc <= 207 then
                    if _pc <= 200 then
                      if _pc <= 196 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i2 = _gv0
                          item2 = _gv1
                          _pc = 379
                        else
                          _pc = 332
                        end
                      else
                        v6 = os.time() - v13[item2] > 10
                        if v6 then
                          _pc = 269
                        else
                          _pc = 207
                        end
                      end
                    else
                      v6 = item2 == "Stinger"
                      if v6 then
                        _pc = 350
                      else
                        _pc = 283
                      end
                    end
                  else
                    if _pc <= 209 then
                      v6 = os.time() - v13[item2] > 2.5
                      _pc = 386
                    else
                      v11 = v13[item2]
                      v6 = not v11
                      if v11 then
                        _pc = 321
                      else
                        _pc = 226
                      end
                    end
                  end
                end
              else
                if _pc <= 228 then
                  if _pc <= 224 then
                    if _pc <= 222 then
                      if _pc <= 220 then
                        v6 = v18
                        if v6 then
                          _pc = 259
                        else
                          _pc = 318
                        end
                      else
                        v6 = v16
                        if v6 then
                          _pc = 259
                        else
                          _pc = 318
                        end
                      end
                    else
                      v6 = item2 == "Oil"
                      if v6 then
                        _pc = 245
                      else
                        _pc = 774
                      end
                    end
                  else
                    if _pc <= 226 then
                      if v6 then
                        _pc = 269
                      else
                        _pc = 774
                      end
                    else
                      v10 = Atlas.Config.toys.materials2[item2]
                      if v6 then
                        _pc = 269
                      else
                        _pc = 392
                      end
                    end
                  end
                else
                  if _pc <= 244 then
                    if _pc <= 235 then
                      if _pc <= 233 then
                        if v6 <= 0 then
                          _pc = 196
                        else
                          _pc = 254
                        end
                      else
                        v43 = v16
                        _pc = 348
                      end
                    else
                      if v6 then
                        _pc = 269
                      else
                        _pc = 392
                      end
                    end
                  else
                    if _pc <= 245 then
                      v6 = p1.Oil
                      _pc = 817
                    else
                      v6 = os.time() - v13[item2] > 600
                      if v6 then
                        _pc = 269
                      else
                        _pc = 224
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 299 then
                if _pc <= 269 then
                  if _pc <= 259 then
                    if _pc <= 256 then
                      if _pc <= 254 then
                        v14 = item2 == "Gumdrops"
                        if v14 then
                          _pc = 388
                        else
                          _pc = 316
                        end
                      else
                        v10 = Atlas.Config.toys.materials2
                        if v10 then
                          _pc = 228
                        else
                          _pc = 244
                        end
                      end
                    else
                      v6 = p2.Abilities
                      if v6 then
                        _pc = 299
                      else
                        _pc = 207
                      end
                    end
                  else
                    if _pc <= 262 then
                      if _pc <= 261 then
                        if v6 then
                          _pc = 269
                        else
                          _pc = 283
                        end
                      else
                        v6 = os.time() - v13[item2] > 29
                        if v6 then
                          _pc = 269
                        else
                          _pc = 283
                        end
                      end
                    else
                      Atlas.UI.Console.log("Using material:", item2)
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = item2 })
                      v13[item2] = os.time()
                      _pc = 196
                    end
                  end
                else
                  if _pc <= 285 then
                    if _pc <= 283 then
                      if _pc <= 280 then
                        v6 = p1.StarSaw
                        if v6 then
                          _pc = 259
                        else
                          _pc = 304
                        end
                      else
                        v6 = item2 == "Enzymes"
                        if v6 then
                          _pc = 354
                        else
                          _pc = 224
                        end
                      end
                    else
                      v11 = v13[item2]
                      v6 = not v11
                      if v11 then
                        _pc = 200
                      else
                        _pc = 320
                      end
                    end
                  else
                    if _pc <= 292 then
                      v6 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Unlimited Gumdrops")
                      _pc = 828
                    else
                      v6 = p2.Abilities["Star Saw"]
                      _pc = 822
                    end
                  end
                end
              else
                if _pc <= 316 then
                  if _pc <= 311 then
                    if _pc <= 307 then
                      if _pc <= 304 then
                        v6 = Atlas.Config.toys.materials
                        if v6 then
                          _pc = 352
                        else
                          _pc = 207
                        end
                      else
                        v6 = v10[1]
                        _pc = 827
                      end
                    else
                      if v16 then
                        _pc = 222
                      else
                        _pc = 220
                      end
                    end
                  else
                    if _pc <= 313 then
                      v14 = item2 == "Stinger"
                      _pc = 388
                    else
                      v14 = item2 == "Snowflake"
                      _pc = 818
                    end
                  end
                else
                  if _pc <= 321 then
                    if _pc <= 320 then
                      if _pc <= 318 then
                        v6 = v19
                        if v6 then
                          _pc = 259
                        else
                          _pc = 207
                        end
                      else
                        if v6 then
                          _pc = 269
                        else
                          _pc = 207
                        end
                      end
                    else
                      v6 = os.time() - v13[item2] > 600
                      if v6 then
                        _pc = 269
                      else
                        _pc = 774
                      end
                    end
                  else
                    if _pc <= 329 then
                      v11 = v13[item2]
                      v6 = not v11
                      if v11 then
                        _pc = 262
                      else
                        _pc = 261
                      end
                    else
                      table.remove(_forStack)
                      _pc = 194
                    end
                  end
                end
              end
            end
          else
            if _pc <= 402 then
              if _pc <= 362 then
                if _pc <= 350 then
                  if _pc <= 343 then
                    if _pc <= 337 then
                      if _pc <= 334 then
                        v44 = v18
                        _pc = 346
                      else
                        if _c1_3(item2, v13, v14, v41, v42, v43, v44, v45) then
                          _pc = 269
                        else
                          _pc = 196
                        end
                      end
                    else
                      v45 = v19
                      _pc = 337
                    end
                  else
                    if _pc <= 348 then
                      if _pc <= 346 then
                        v45 = v10[6]
                        if v45 then
                          _pc = 343
                        else
                          _pc = 337
                        end
                      else
                        v44 = v10[5]
                        if v44 then
                          _pc = 334
                        else
                          _pc = 346
                        end
                      end
                    else
                      v6 = p1.Stingers
                      _pc = 819
                    end
                  end
                else
                  if _pc <= 356 then
                    if _pc <= 354 then
                      if _pc <= 352 then
                        v6 = v10
                        _pc = 820
                      else
                        v6 = p1.Enzymes
                        _pc = 821
                      end
                    else
                      v10 = v13[item2]
                      v6 = not v10
                      if v10 then
                        _pc = 209
                      else
                        _pc = 386
                      end
                    end
                  else
                    if _pc <= 360 then
                      if v6 then
                        _pc = 269
                      else
                        _pc = 224
                      end
                    else
                      v6 = v10[1]
                      _pc = 830
                    end
                  end
                end
              else
                if _pc <= 386 then
                  if _pc <= 371 then
                    if _pc <= 370 then
                      if _pc <= 367 then
                        v11 = v13[item2]
                        v6 = not v11
                        if v11 then
                          _pc = 247
                        else
                          _pc = 360
                        end
                      else
                        if v6 then
                          _pc = 394
                        else
                          _pc = 196
                        end
                      end
                    else
                      v41 = v10[2]
                      v42 = v10[3]
                      v43 = v10[4]
                      if v43 then
                        _pc = 235
                      else
                        _pc = 348
                      end
                    end
                  else
                    if _pc <= 379 then
                      v6 = p2.Eggs and p2.Eggs[string.gsub(item2, " ", "")]
                      if v6 then
                        _pc = 233
                      else
                        _pc = 196
                      end
                    else
                      if p1.RBC then
                        _pc = 763
                      else
                        _pc = 256
                      end
                    end
                  end
                else
                  if _pc <= 394 then
                    if _pc <= 392 then
                      if _pc <= 388 then
                        v6 = item2 == "Gumdrops"
                        if v6 then
                          _pc = 777
                        else
                          _pc = 386
                        end
                      else
                        v6 = item2 == "Stinger"
                        if v6 then
                          _pc = 280
                        else
                          _pc = 207
                        end
                      end
                    else
                      v6 = v10
                      if v6 then
                        _pc = 307
                      else
                        _pc = 196
                      end
                    end
                  else
                    if _pc <= 400 then
                      v45 = v21[7]
                      if v45 then
                        _pc = 415
                      else
                        _pc = 594
                      end
                    else
                      v10 = p2.Eggs and p2.Eggs[string.gsub(item2, " ", "")]
                      if v10 then
                        _pc = 480
                      else
                        _pc = 196
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 442 then
                if _pc <= 427 then
                  if _pc <= 415 then
                    if _pc <= 412 then
                      if _pc <= 409 then
                        if v21[2] then
                          _pc = 561
                        else
                          _pc = 576
                        end
                      else
                        v44 = v18
                        _pc = 400
                      end
                    else
                      v45 = v19
                      _pc = 594
                    end
                  else
                    if _pc <= 425 then
                      if _pc <= 420 then
                        v6 = item2 == "Stinger"
                        if v6 then
                          _pc = 699
                        else
                          _pc = 618
                        end
                      else
                        table.remove(_forStack)
                        if v21 then
                          _pc = 590
                        else
                          _pc = 552
                        end
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        v10 = _gv0
                        _pc = 730
                      else
                        _pc = 630
                      end
                    end
                  end
                else
                  if _pc <= 436 then
                    if _pc <= 432 then
                      if _pc <= 428 then
                        v21 = v[item2]
                        _pc = 590
                      else
                        v11 = v10 == 5
                        _pc = 638
                      end
                    else
                      v6 = v16
                      if v6 then
                        _pc = 543
                      else
                        _pc = 559
                      end
                    end
                  else
                    if _pc <= 438 then
                      v6 = v18
                      if v6 then
                        _pc = 543
                      else
                        _pc = 559
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      _lf.cur = _lf.cur + _lf.step
                      if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                        v10 = _lf.cur
                        _pc = 549
                      else
                        _pc = 425
                      end
                    end
                  end
                end
              else
                if _pc <= 458 then
                  if _pc <= 451 then
                    if _pc <= 447 then
                      if _pc <= 443 then
                        v21 = nil
                        if Atlas.Config.rbc.materials then
                          _pc = 534
                        else
                          _pc = 522
                        end
                      else
                        if type(v) ~= "table" then
                          _pc = 552
                        else
                          _pc = 491
                        end
                      end
                    else
                      v6 = v21[1]
                      _pc = 831
                    end
                  else
                    if _pc <= 455 then
                      v6 = p2.Abilities["Star Saw"]
                      _pc = 824
                    else
                      if v6 then
                        _pc = 751
                      else
                        _pc = 618
                      end
                    end
                  end
                else
                  if _pc <= 473 then
                    if _pc <= 466 then
                      if _pc <= 459 then
                        v6 = os.time() - v13[item2] > 10
                        if v6 then
                          _pc = 751
                        else
                          _pc = 618
                        end
                      else
                        k, v, v33 = pairs(Atlas.Config.rbc.materials2)
                        v21 = nil
                        table.insert(_forStack, _prepGenIter(k, v, v33))
                        _pc = 552
                      end
                    else
                      v43 = v16
                      _pc = 574
                    end
                  else
                    if _pc <= 480 then
                      if v10 ~= 0 then
                        _pc = 659
                      else
                        _pc = 196
                      end
                    else
                      v11 = v21[4]
                      if v11 then
                        _pc = 432
                      else
                        _pc = 638
                      end
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 630 then
            if _pc <= 552 then
              if _pc <= 522 then
                if _pc <= 497 then
                  if _pc <= 487 then
                    if _pc <= 486 then
                      if _pc <= 484 then
                        v6 = item2 == "Stinger"
                        if v6 then
                          _pc = 737
                        else
                          _pc = 704
                        end
                      else
                        v10 = nil
                        _pc = 487
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        _pc = 734
                      else
                        _pc = 524
                      end
                    end
                  else
                    if _pc <= 491 then
                      if _pc <= 488 then
                        v12 = true
                        if v37 then
                          _pc = 501
                        else
                          _pc = 617
                        end
                      else
                        if string.find(k, "Round ", 1, true) then
                          _pc = 648
                        else
                          _pc = 621
                        end
                      end
                    else
                      v10 = p3
                      if v10 then
                        _pc = 569
                      else
                        _pc = 604
                      end
                    end
                  end
                else
                  if _pc <= 502 then
                    if _pc <= 501 then
                      if _pc <= 500 then
                        if v16 then
                          _pc = 436
                        else
                          _pc = 438
                        end
                      else
                        if v21 then
                          _pc = 557
                        else
                          _pc = 749
                        end
                      end
                    else
                      v20 = tonumber(string.match(k, "%d+"))
                      v11 = tonumber(string.match(k, "%d+", string.find(k, "-", 1, true) + 1))
                      if v20 and v11 and 1 <= v20 and (v11 <= 25 and v20 < v11) then
                        _pc = 706
                      else
                        _pc = 552
                      end
                    end
                  else
                    if _pc <= 518 then
                      v21 = v[item2]
                      _pc = 630
                    else
                      v12 = nil
                      if v21 then
                        _pc = 409
                      else
                        _pc = 585
                      end
                    end
                  end
                end
              else
                if _pc <= 534 then
                  if _pc <= 531 then
                    if _pc <= 529 then
                      if _pc <= 524 then
                        table.remove(_forStack)
                        v12 = nil
                        if v10 then
                          _pc = 585
                        else
                          _pc = 566
                        end
                      else
                        v10 = v36
                        if v10 then
                          _pc = 569
                        else
                          _pc = 604
                        end
                      end
                    else
                      v22 = v20 <= 25
                      if v22 and p1.Round == v20 then
                        _pc = 518
                      else
                        _pc = 427
                      end
                    end
                  else
                    if _pc <= 533 then
                      if p3 then
                        _pc = 482
                      else
                        _pc = 553
                      end
                    else
                      v21 = nil
                      if Atlas.Config.rbc.materials2 then
                        _pc = 466
                      else
                        _pc = 522
                      end
                    end
                  end
                else
                  if _pc <= 545 then
                    if _pc <= 543 then
                      if _pc <= 538 then
                        v6 = v21[1]
                        if v6 then
                          _pc = 484
                        else
                          _pc = 196
                        end
                      else
                        v6 = p2.Abilities
                        if v6 then
                          _pc = 455
                        else
                          _pc = 618
                        end
                      end
                    else
                      if p3 or not v21[3] then
                        _pc = 402
                      else
                        _pc = 196
                      end
                    end
                  else
                    if _pc <= 549 then
                      if p1.Round ~= v10 then
                        _pc = 442
                      else
                        _pc = 720
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 447
                      else
                        _pc = 590
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 577 then
                if _pc <= 566 then
                  if _pc <= 557 then
                    if _pc <= 555 then
                      if _pc <= 553 then
                        v11 = p3
                        if v11 then
                          _pc = 432
                        else
                          _pc = 638
                        end
                      else
                        if v21[6] and type(v21[7]) == "number" and v10 - 1 < v21[7] then
                          _pc = 196
                        else
                          _pc = 676
                        end
                      end
                    else
                      v10 = v21[1]
                      if v10 then
                        _pc = 545
                      else
                        _pc = 196
                      end
                    end
                  else
                    if _pc <= 561 then
                      if _pc <= 559 then
                        v6 = v19
                        if v6 then
                          _pc = 543
                        else
                          _pc = 618
                        end
                      else
                        do local _i, _s, _c = pairs(v21[2]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 486
                      end
                    else
                      if v37 then
                        _pc = 656
                      else
                        _pc = 196
                      end
                    end
                  end
                else
                  if _pc <= 574 then
                    if _pc <= 569 then
                      if _pc <= 567 then
                        v6 = v21
                        if v6 then
                          _pc = 484
                        else
                          _pc = 196
                        end
                      else
                        if v21[5] then
                          _pc = 606
                        else
                          _pc = 604
                        end
                      end
                    else
                      v44 = v21[6]
                      if v44 then
                        _pc = 412
                      else
                        _pc = 400
                      end
                    end
                  else
                    if _pc <= 576 then
                      if v37 then
                        _pc = 488
                      else
                        _pc = 196
                      end
                    else
                      do local _i, _s, _c = string.gmatch(k, "%d+"); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 427
                    end
                  end
                end
              else
                if _pc <= 606 then
                  if _pc <= 594 then
                    if _pc <= 590 then
                      if _pc <= 585 then
                        if v37 then
                          _pc = 501
                        else
                          _pc = 617
                        end
                      else
                        table.remove(_forStack)
                        _pc = 522
                      end
                    else
                      if _c1_3(item2, v13, v14, v41, v42, v43, v44, v45) then
                        _pc = 751
                      else
                        _pc = 196
                      end
                    end
                  else
                    if _pc <= 604 then
                      if v36 then
                        _pc = 196
                      else
                        _pc = 687
                      end
                    else
                      task.wait(0.5)
                      Atlas.Player.ResetCharacter(15)
                      return
                    end
                  end
                else
                  if _pc <= 619 then
                    if _pc <= 618 then
                      if _pc <= 617 then
                        if v6 then
                          _pc = 751
                        else
                          _pc = 420
                        end
                      else
                        if v21 then
                          _pc = 538
                        else
                          _pc = 567
                        end
                      end
                    else
                      v11 = v10 <= 25
                      if v11 and p1.Round == v10 then
                        _pc = 428
                      else
                        _pc = 552
                      end
                    end
                  else
                    if _pc <= 621 then
                      if string.find(k, "-", 1, true) then
                        _pc = 502
                      else
                        _pc = 577
                      end
                    else
                      table.remove(_forStack)
                      if v21 then
                        _pc = 590
                      else
                        _pc = 552
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc <= 771 then
              if _pc <= 704 then
                if _pc <= 656 then
                  if _pc <= 643 then
                    if _pc <= 640 then
                      if _pc <= 638 then
                        if not v11 then
                          _pc = 196
                        else
                          _pc = 555
                        end
                      else
                        v10 = true
                        _pc = 524
                      end
                    else
                      v6 = v21[4]
                      _pc = 826
                    end
                  else
                    if _pc <= 648 then
                      if _pc <= 645 then
                        v10 = v13[item2]
                        v6 = not v10
                        if v10 then
                          _pc = 459
                        else
                          _pc = 458
                        end
                      else
                        v10 = tonumber(string.match(k, "%d+"))
                        v11 = v10 and v10 >= 1
                        if v11 then
                          _pc = 619
                        else
                          _pc = 552
                        end
                      end
                    else
                      v12 = true
                      if v37 then
                        _pc = 501
                      else
                        _pc = 617
                      end
                    end
                  end
                else
                  if _pc <= 687 then
                    if _pc <= 676 then
                      if _pc <= 659 then
                        if v12 then
                          _pc = 533
                        else
                          _pc = 555
                        end
                      else
                        v36 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, item2)
                        if v36 then
                          _pc = 497
                        else
                          _pc = 529
                        end
                      end
                    else
                      Atlas.UI.Console.log("Using material:", item2)
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = item2 })
                      v13[item2] = os.time()
                      _pc = 196
                    end
                  else
                    if _pc <= 699 then
                      v6 = v21
                      _pc = 825
                    else
                      v6 = item2 ~= "Stinger"
                      if v6 then
                        _pc = 714
                      else
                        _pc = 196
                      end
                    end
                  end
                end
              else
                if _pc <= 734 then
                  if _pc <= 720 then
                    if _pc <= 714 then
                      if _pc <= 706 then
                        table.insert(_forStack, { kind = "num", cur = v20 - 1, lim = v11, step = 1 })
                        _pc = 442
                      else
                        v41 = v21[3]
                        v42 = v21[4]
                        v43 = v21[5]
                        if v43 then
                          _pc = 473
                        else
                          _pc = 574
                        end
                      end
                    else
                      v21 = v[item2]
                      _pc = 425
                    end
                  else
                    if _pc <= 730 then
                      v20 = tonumber(v10)
                      v22 = v20 and v20 >= 1
                      if v22 then
                        _pc = 531
                      else
                        _pc = 427
                      end
                    else
                      if p1.Quests and p1.Quests[k2] then
                        _pc = 640
                      else
                        _pc = 486
                      end
                    end
                  end
                else
                  if _pc <= 751 then
                    if _pc <= 749 then
                      if _pc <= 737 then
                        v6 = _c1_3(item2, v13, v14, 29, v21[3])
                        _pc = 823
                      else
                        v10 = v21
                        if v10 then
                          _pc = 545
                        else
                          _pc = 196
                        end
                      end
                    else
                      Atlas.UI.Console.log("Using material:", item2)
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = item2 })
                      v13[item2] = os.time()
                      _pc = 196
                    end
                  else
                    if _pc <= 763 then
                      v37 = string.find(item2, "Drive", 1, true)
                      v21 = nil
                      if p1.Skip then
                        _pc = 522
                      else
                        _pc = 443
                      end
                    else
                      v6 = Atlas.Config.toys.materials
                      if v6 then
                        _pc = 394
                      else
                        _pc = 196
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 821 then
                if _pc <= 816 then
                  if _pc <= 780 then
                    if _pc <= 777 then
                      if _pc <= 774 then
                        v11 = p1.Skip
                        v6 = not v11
                        if v11 then
                          _pc = 370
                        else
                          _pc = 771
                        end
                      else
                        v6 = p1.Gumdrops
                        if v6 then
                          _pc = 356
                        else
                          _pc = 292
                        end
                      end
                    else
                      v6 = v10[4]
                      _pc = 829
                    end
                  else
                    if _pc <= 782 then
                      do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 196
                    else
                      if p2 then
                        _pc = 8
                      else
                        _pc = 17
                      end
                    end
                  end
                else
                  if _pc <= 819 then
                    if _pc <= 818 then
                      if _pc <= 817 then
                        if v6 then
                          _pc = 217
                        else
                          _pc = 774
                        end
                      else
                        if v14 then
                          _pc = 388
                        else
                          _pc = 313
                        end
                      end
                    else
                      if v6 then
                        _pc = 329
                      else
                        _pc = 283
                      end
                    end
                  else
                    if _pc <= 820 then
                      if v6 then
                        _pc = 362
                      else
                        _pc = 207
                      end
                    else
                      if v6 then
                        _pc = 367
                      else
                        _pc = 224
                      end
                    end
                  end
                end
              else
                if _pc <= 826 then
                  if _pc <= 824 then
                    if _pc <= 823 then
                      if _pc <= 822 then
                        if v6 then
                          _pc = 285
                        else
                          _pc = 207
                        end
                      else
                        if v6 then
                          _pc = 751
                        else
                          _pc = 704
                        end
                      end
                    else
                      if v6 then
                        _pc = 645
                      else
                        _pc = 618
                      end
                    end
                  else
                    if _pc <= 825 then
                      if v6 then
                        _pc = 451
                      else
                        _pc = 618
                      end
                    else
                      if v6 then
                        _pc = 500
                      else
                        _pc = 618
                      end
                    end
                  end
                else
                  if _pc <= 829 then
                    if _pc <= 828 then
                      if _pc <= 827 then
                        if v6 then
                          _pc = 371
                        else
                          _pc = 196
                        end
                      else
                        if v6 then
                          _pc = 356
                        else
                          _pc = 386
                        end
                      end
                    else
                      if v6 then
                        _pc = 311
                      else
                        _pc = 207
                      end
                    end
                  else
                    if _pc <= 830 then
                      if v6 then
                        _pc = 780
                      else
                        _pc = 207
                      end
                    else
                      if v6 then
                        _pc = 643
                      else
                        _pc = 618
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
  end)(v6, v7, v20)
  Atlas.Movement.SpecialActions["Glue Dispenser"] = function(ctx, p2)
    local v1, v2, now, now2, pos, v9, v28
    if not (ctx and p2 and Atlas.Player and Atlas.Player.HRP) then
      return
    end
    if ((Atlas.Player.HRP.Position - p2)).magnitude > 500 then
      local toysFolder = workspace:FindFirstChild("Toys")
      local gbc = toysFolder and toysFolder:FindFirstChild("Gummy Bee Claimer")
      local gbcPlat = gbc and gbc:FindFirstChild("Platform")
      if not gbcPlat then
        return
      end
      if Atlas.Movement.WalkTo(ctx, gbcPlat.Position + Vector3.new(-2, 0, 8), "Gummy Bee Claimer", v28, true) then
        if not (Atlas.State.Trackers.gummybee and not (2 < os.clock() - Atlas.State.Trackers.gummybee)) then
          v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "PlayerActiveTimes", "Gumdrops" })
          local gumWaitStart = os.clock()
          while not (ctx.cancelled or (os.clock() - gumWaitStart) > 5 or not (v2 and os.time() - v2 < 2)) do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          task.wait(0.2)
          Atlas.Movement.DeployGlider(ctx)
          if ctx.cancelled then
            return
          else
            Atlas.Movement.JumpHelper()
            now = os.clock()
            while not (ctx.cancelled or not (os.clock() - now < 1)) do
              v1 = Atlas.State.Trackers.gummybee
              v2 = not v1
              if v1 then
                if os.clock() - Atlas.State.Trackers.gummybee > 2 then
                  Atlas.Services.RunService.Heartbeat:Wait()
                  continue
                end
              elseif v2 then
                Atlas.Services.RunService.Heartbeat:Wait()
                continue
              end
              break
            end
            if ctx.cancelled then
              return
            end
          end
        end
        Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Gumdrops" })
        now = os.clock()
        while not (ctx.cancelled or not (os.clock() - now < 4) or not (Atlas.Player and Atlas.Player.HRP) or not (500 < ((Atlas.Player.HRP.Position - p2)).magnitude)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if ctx.cancelled or not (Atlas.Player and Atlas.Player.HRP) then
          return
        elseif 500 < ((Atlas.Player.HRP.Position - p2)).magnitude then
          return
        else
          Atlas.Movement.DeployGlider(ctx)
          if ctx.cancelled then
            return
          end
        end
      else
        return
      end
    end
    now2 = os.clock()
    if not (Atlas.Player and Atlas.Player.HRP and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    pos = Atlas.Player.HRP.Position
    v9 = 0
    local _glueStuckFrames = 0
    while true do
      if ctx.cancelled or not (Atlas.Player and Atlas.Player.HRP and Atlas.Player.IsAlive()) or (os.clock() - now2) > 8 then
        Atlas.Movement.SafeMove(0, 0)
        return
      elseif ((Atlas.Player.HRP.Position - p2)).magnitude < 8 then
        Atlas.Movement.SafeMove(0, 0)
        return true
      else
        Atlas.Movement.SafeMove(p2.X - Atlas.Player.HRP.Position.X, p2.Z - Atlas.Player.HRP.Position.Z)
        v1 = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
        if 0.2 < os.clock() - now2 then
          if Atlas.Player.HRP and ((Atlas.Player.HRP.Position - pos)).magnitude < 0.1 then
            v9 = v9 + v1
            _glueStuckFrames = _glueStuckFrames + 1
            if 0.4 < v9 and _glueStuckFrames >= 4 then
              Atlas.Movement.SafeMove(0, 0)
              return
            end
          else
            pos = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos
            v9 = 0
            _glueStuckFrames = 0
          end
        else
          pos = Atlas.Player.HRP and Atlas.Player.HRP.Position or pos
          v9 = 0
          _glueStuckFrames = 0
        end
      end
    end
  end
  _R[110] = function(p1)
    local v22
    if p1 then
      if Atlas.ThreadManager:Get("face") then
        if p1 then
          return
        end
      else
        v22 = function()
          local v1, v, v3, v4, v5, v6, i, item, k, v2, k2, v7
          local k3, v8, v20, k4, v9, pos, v26, v28, v29, v31
          local _forStack = {}
          local _pc = 19
          while _pc do
            if _pc <= 403 then
              if _pc <= 250 then
                if _pc <= 175 then
                  if _pc <= 144 then
                    if _pc <= 103 then
                      if _pc <= 98 then
                        if _pc <= 19 then
                          v26 = Atlas.Config.autofarm
                          v28 = Atlas.Config.face
                          _pc = 650
                        else
                          if v5 and v5.Parent then
                            pcall(function() v5.MaxTorque = Vector3.new(0, 0, 0) end)
                          end
                          if Atlas.Player and Atlas.Player.Humanoid then
                            Atlas.Player.Humanoid.AutoRotate = true
                          end
                          _pc = 650
                        end
                      else
                        if _pc <= 101 then
                          v1 = v26.enabled
                          if v1 then
                            _pc = 508
                          else
                            _pc = 646
                          end
                        else
                          return
                        end
                      end
                    else
                      if _pc <= 134 then
                        if _pc <= 120 then
                          if Atlas.Player and Atlas.Player.HRP then
                            v5 = Instance.new("BodyGyro")
                            Atlas.State.FarmHighlight = v5
                            v5.D = 500
                            v5.P = 3000
                            v5.Parent = Atlas.Player.HRP
                            if pos then
                              _pc = 682
                            else
                              _pc = 98
                            end
                          else
                            _pc = 650
                          end
                        else
                          v8.Field = Atlas.Movement.RawHelper(k3)
                          if v8.Field then
                            _pc = 167
                          else
                            _pc = 164
                          end
                        end
                      else
                        if _pc <= 139 then
                          v = Atlas.State.Trackers.flame
                          do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 166
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k3 = _gv0
                            v8 = _gv1
                            _pc = 441
                          else
                            _pc = 284
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 167 then
                      if _pc <= 164 then
                        if _pc <= 148 then
                          if v3 then
                            _pc = 189
                          else
                            _pc = 192
                          end
                        else
                          v[k3] = nil
                          _pc = 144
                        end
                      else
                        if _pc <= 166 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k4 = _gv0
                            v9 = _gv1
                            _pc = 197
                          else
                            _pc = 255
                          end
                        else
                          if v8.Field ~= v29 then
                            _pc = 144
                          else
                            _pc = 339
                          end
                        end
                      end
                    else
                      if _pc <= 173 then
                        if _pc <= 170 then
                          if v9.Field then
                            _pc = 462
                          else
                            _pc = 443
                          end
                        else
                          v1 = true
                          _pc = 324
                        end
                      else
                        v = Atlas.State.Trackers.flame
                        k3, v8, v20 = pairs(v)
                        v1 = nil
                        v3 = nil
                        table.insert(_forStack, _prepGenIter(k3, v8, v20))
                        _pc = 144
                      end
                    end
                  end
                else
                  if _pc <= 219 then
                    if _pc <= 195 then
                      if _pc <= 189 then
                        if _pc <= 185 then
                          if v28.fires then
                            _pc = 139
                          else
                            Atlas.State.DigPaused = nil
                            _pc = 439
                          end
                        else
                          Atlas.State.DigPaused = nil
                          _pc = 439
                        end
                      else
                        if _pc <= 192 then
                          Atlas.State.DigPaused = v1
                          _pc = 439
                        else
                          v1 = v28.balloons
                          if (v1 or v28.gballoons) and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Tidal Surge") then
                            if not (Atlas.Player and Atlas.Player.HRP) then
                              _pc = 650
                            else
                              _pc = 434
                            end
                          else
                            if not (Atlas.Player and Atlas.Player.HRP) then
                              _pc = 650
                            else
                              _pc = 322
                            end
                          end
                        end
                      end
                    else
                      if _pc <= 206 then
                        if _pc <= 197 then
                          if v9.Active and not v9.Dark then
                            _pc = 170
                          else
                            _pc = 166
                          end
                        else
                          pos = v1
                          v31 = v3
                          _pc = 343
                        end
                      else
                        if _pc <= 210 then
                          if v3 < v31 then
                            _pc = 229
                          else
                            _pc = 343
                          end
                        else
                          if pos then
                            _pc = 210
                          else
                            _pc = 206
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 238 then
                      if _pc <= 231 then
                        if _pc <= 229 then
                          pos = v1
                          v31 = v3
                          _pc = 343
                        else
                          if v7.Field ~= v29 then
                            _pc = 343
                          else
                            _pc = 233
                          end
                        end
                      else
                        if _pc <= 233 then
                          v3 = v1.X - Atlas.Player.HRP.Position.X
                          v4 = v1.Z - Atlas.Player.HRP.Position.Z
                          v3 = v3 * v3 + v4 * v4
                          if 36 < v3 then
                            _pc = 219
                          else
                            _pc = 343
                          end
                        else
                          v1 = v7.Position
                          if v7.Field then
                            _pc = 231
                          else
                            _pc = 245
                          end
                        end
                      end
                    else
                      if _pc <= 245 then
                        if _pc <= 243 then
                          v[k2] = nil
                          _pc = 343
                        else
                          v7.Field = Atlas.Movement.RawHelper(v1)
                          if v7.Field then
                            _pc = 231
                          else
                            _pc = 243
                          end
                        end
                      else
                        v = Atlas.State.Trackers.bloom
                        do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 343
                      end
                    end
                  end
                end
              else
                if _pc <= 339 then
                  if _pc <= 313 then
                    if _pc <= 284 then
                      if _pc <= 258 then
                        if _pc <= 255 then
                          table.remove(_forStack)
                          _pc = 439
                        else
                          if v8.Field then
                            _pc = 167
                          else
                            _pc = 134
                          end
                        end
                      else
                        if _pc <= 279 then
                          pos = Atlas.State.CurrentFieldPos
                          _pc = 496
                        else
                          table.remove(_forStack)
                          if pos then
                            _pc = 148
                          else
                            _pc = 483
                          end
                        end
                      end
                    else
                      if _pc <= 293 then
                        if _pc <= 286 then
                          v1 = v28.fires
                          if v1 and v28.refresh then
                            _pc = 175
                          else
                            _pc = 185
                          end
                        else
                          v3 = nil
                          pos = k3
                          v31 = v5
                          _pc = 144
                        end
                      else
                        if _pc <= 301 then
                          v4 = not v3
                          if v3 then
                            _pc = 318
                          else
                            _pc = 315
                          end
                        else
                          v4 = not pos
                          if pos then
                            _pc = 301
                          else
                            _pc = 318
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 322 then
                      if _pc <= 318 then
                        if _pc <= 315 then
                          if v5 < v31 then
                            _pc = 293
                          else
                            _pc = 144
                          end
                        else
                          if v4 then
                            _pc = 293
                          else
                            _pc = 144
                          end
                        end
                      else
                        if _pc <= 319 then
                          table.remove(_forStack)
                          _pc = 286
                        else
                          if v28.blooms then
                            _pc = 250
                          else
                            _pc = 286
                          end
                        end
                      end
                    else
                      if _pc <= 329 then
                        if _pc <= 324 then
                          v4 = v5 > 25
                          if v4 then
                            _pc = 313
                          else
                            _pc = 144
                          end
                        else
                          v1 = Atlas.State.CurrentFieldPos.X - Atlas.Player.HRP.Position.X
                          v = Atlas.State.CurrentFieldPos.Z - Atlas.Player.HRP.Position.Z
                          if 36 < v1 * v1 + v * v then
                            _pc = 279
                          else
                            _pc = 496
                          end
                        end
                      else
                        v4 = v8.End - os.clock()
                        v5 = k3.X - Atlas.Player.HRP.Position.X
                        v6 = k3.Z - Atlas.Player.HRP.Position.Z
                        v5 = v5 * v5 + v6 * v6
                        if 3 < v4 and v5 < 900 then
                          _pc = 173
                        else
                          _pc = 324
                        end
                      end
                    end
                  end
                else
                  if _pc <= 379 then
                    if _pc <= 352 then
                      if _pc <= 344 then
                        if _pc <= 343 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k2 = _gv0
                            v7 = _gv1
                            _pc = 238
                          else
                            _pc = 319
                          end
                        else
                          v1 = v28.center
                          if v1 then
                            _pc = 486
                          else
                            _pc = 496
                          end
                        end
                      else
                        if _pc <= 348 then
                          do local _i, _s, _c = ipairs(v4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 392
                        else
                          v4 = v1.X - Atlas.Player.HRP.Position.X
                          v1 = v1.Z - Atlas.Player.HRP.Position.Z
                          v1 = v4 * v4 + v1 * v1
                          if 25 < v1 then
                            _pc = 393
                          else
                            _pc = 419
                          end
                        end
                      end
                    else
                      if _pc <= 362 then
                        if _pc <= 354 then
                          table.insert(v4, { Atlas.State.Trackers.balloon })
                          _pc = 403
                        else
                          if v2.Field ~= v29 then
                            _pc = 419
                          else
                            _pc = 352
                          end
                        end
                      else
                        if _pc <= 365 then
                          if not (v2 and v2.Body and v2.Body.Parent) then
                            v[k] = nil
                            _pc = 419
                          elseif v3 and (not v2.Body.BrickColor or v2.Body.BrickColor.Name ~= "Gold") then
                            _pc = 419
                          else
                            _pc = 379
                          end
                        else
                          v1 = v2 and v2.Body and v2.Body.Position
                          if not v1 then
                            v[k] = nil
                            _pc = 419
                          elseif v2.Field then
                            _pc = 362
                          else
                            _pc = 425
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 393 then
                      if _pc <= 390 then
                        if _pc <= 383 then
                          v = item[1]
                          v3 = item[2]
                          do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 419
                        else
                          if v31 < v1 then
                            _pc = 395
                          else
                            _pc = 419
                          end
                        end
                      else
                        if _pc <= 392 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i = _gv0
                            item = _gv1
                            _pc = 383
                          else
                            _pc = 430
                          end
                        else
                          if pos then
                            _pc = 390
                          else
                            _pc = 420
                          end
                        end
                      end
                    else
                      if _pc <= 401 then
                        if _pc <= 395 then
                          pos = (v2.Body and v2.Body.Position) or v2.Position
                          v31 = v1
                          _pc = 419
                        else
                          v[k] = nil
                          _pc = 419
                        end
                      else
                        if v28.gballoons then
                          _pc = 405
                        else
                          _pc = 348
                        end
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 531 then
                if _pc <= 454 then
                  if _pc <= 438 then
                    if _pc <= 423 then
                      if _pc <= 419 then
                        if _pc <= 405 then
                          table.insert(v4, { Atlas.State.Trackers.balloon, true })
                          _pc = 348
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k = _gv0
                            v2 = _gv1
                            _pc = 365
                          else
                            _pc = 423
                          end
                        end
                      else
                        if _pc <= 420 then
                          pos = (v2.Body and v2.Body.Position) or v2.Position
                          v31 = v1
                          _pc = 419
                        else
                          table.remove(_forStack)
                          _pc = 392
                        end
                      end
                    else
                      if _pc <= 430 then
                        if _pc <= 425 then
                          v2.Field = Atlas.Movement.RawHelper(v1)
                          if v2.Field then
                            _pc = 362
                          else
                            _pc = 401
                          end
                        else
                          table.remove(_forStack)
                          _pc = 322
                        end
                      else
                        if _pc <= 434 then
                          v4 = {}
                          if v28.balloons then
                            _pc = 354
                          else
                            _pc = 403
                          end
                        else
                          if v1 then
                            _pc = 486
                          else
                            _pc = 496
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 448 then
                      if _pc <= 441 then
                        if _pc <= 439 then
                          v1 = not pos
                          if pos then
                            _pc = 438
                          else
                            _pc = 344
                          end
                        else
                          if v8.Active and not v8.Dark then
                            _pc = 258
                          else
                            _pc = 144
                          end
                        end
                      else
                        if _pc <= 443 then
                          v9.Field = Atlas.Movement.RawHelper(k4)
                          if v9.Field then
                            _pc = 462
                          else
                            _pc = 481
                          end
                        else
                          if pos then
                            _pc = 452
                          else
                            _pc = 454
                          end
                        end
                      end
                    else
                      if _pc <= 452 then
                        if _pc <= 450 then
                          v1 = k4.X - Atlas.Player.HRP.Position.X
                          v3 = k4.Z - Atlas.Player.HRP.Position.Z
                          v1 = v1 * v1 + v3 * v3
                          if 25 < v1 then
                            _pc = 448
                          else
                            _pc = 166
                          end
                        else
                          if v1 < v31 then
                            _pc = 457
                          else
                            _pc = 166
                          end
                        end
                      else
                        pos = k4
                        v31 = v1
                        _pc = 166
                      end
                    end
                  end
                else
                  if _pc <= 508 then
                    if _pc <= 483 then
                      if _pc <= 462 then
                        if _pc <= 457 then
                          pos = k4
                          v31 = v1
                          _pc = 166
                        else
                          if v9.Field ~= v29 then
                            _pc = 166
                          else
                            _pc = 450
                          end
                        end
                      else
                        if _pc <= 481 then
                          v[k4] = nil
                          _pc = 166
                        else
                          Atlas.State.DigPaused = v1
                          _pc = 439
                        end
                      end
                    else
                      if _pc <= 496 then
                        if _pc <= 486 then
                          if Atlas.State.CurrentFieldPos then
                            _pc = 329
                          else
                            _pc = 496
                          end
                        else
                          local _uisFace = Atlas.Services and Atlas.Services.UserInputService
                          local _touchOnlyFace = _uisFace and _uisFace.TouchEnabled and not _uisFace.KeyboardEnabled
                          if v28.method ~= "BodyGyro" and not _touchOnlyFace then
                            _pc = 628
                          else
                            _pc = 510
                          end
                        end
                      else
                        if _pc <= 499 then
                          v5 = Atlas.State.Trackers.bubble
                          v1, v, v3 = pairs(v5)
                          pos = nil
                          v31 = nil
                          table.insert(_forStack, _prepGenIter(v1, v, v3))
                          _pc = 520
                        else
                          v1 = Atlas.State.IsRunning
                          _pc = 693
                        end
                      end
                    end
                  else
                    if _pc <= 521 then
                      if _pc <= 512 then
                        if _pc <= 510 then
                          v5 = Atlas.State.FarmHighlight
                          if v5 and Atlas.Player and Atlas.Player.HRP and v5.Parent == Atlas.Player.HRP then
                            _pc = 659
                          else
                            if v5 then
                              pcall(function() v5:Destroy() end)
                            end
                            Atlas.State.FarmHighlight = nil
                            _pc = 120
                          end
                        else
                          pcall(function() Atlas.State.FarmHighlight:Destroy() end)
                          Atlas.State.FarmHighlight = nil
                          if Atlas.Player and Atlas.Player.Humanoid then
                            Atlas.Player.Humanoid.AutoRotate = true
                          end
                          _pc = 650
                        end
                      else
                        if _pc <= 520 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v1 = _gv0
                            v = _gv1
                            _pc = 564
                          else
                            _pc = 568
                          end
                        else
                          v6 = v4.X - Atlas.Player.HRP.Position.X
                          i = v4.Z - Atlas.Player.HRP.Position.Z
                          v6 = v6 * v6 + i * i
                          if 36 < v6 then
                            _pc = 531
                          else
                            _pc = 520
                          end
                        end
                      end
                    else
                      if _pc <= 528 then
                        if _pc <= 525 then
                          pos = v4
                          v31 = v6
                          _pc = 520
                        else
                          if v.Field ~= v29 then
                            _pc = 520
                          else
                            _pc = 521
                          end
                        end
                      else
                        if pos then
                          _pc = 559
                        else
                          _pc = 525
                        end
                      end
                    end
                  end
                end
              else
                if _pc <= 597 then
                  if _pc <= 573 then
                    if _pc <= 562 then
                      if _pc <= 559 then
                        if _pc <= 541 then
                          v.Field = Atlas.Movement.RawHelper(v4)
                          if v.Field then
                            _pc = 528
                          else
                            _pc = 562
                          end
                        else
                          if v31 < v6 then
                            _pc = 560
                          else
                            _pc = 520
                          end
                        end
                      else
                        if _pc <= 560 then
                          pos = v4
                          v31 = v6
                          _pc = 520
                        else
                          v5[v1] = nil
                          _pc = 520
                        end
                      end
                    else
                      if _pc <= 568 then
                        if _pc <= 564 then
                          v4 = v.Position
                          if v.Field then
                            _pc = 528
                          else
                            _pc = 541
                          end
                        else
                          table.remove(_forStack)
                          _pc = 674
                        end
                      else
                        if _pc <= 572 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v4 = _gv0
                            v5 = _gv1
                            _pc = 583
                          else
                            _pc = 585
                          end
                        else
                          v = Atlas.State.Trackers.bubble
                          do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 572
                        end
                      end
                    end
                  else
                    if _pc <= 588 then
                      if _pc <= 583 then
                        if _pc <= 578 then
                          v1 = v5.Position
                          if v5.Field then
                            _pc = 603
                          else
                            _pc = 590
                          end
                        else
                          if v5.Gold then
                            _pc = 578
                          else
                            _pc = 572
                          end
                        end
                      else
                        if _pc <= 585 then
                          table.remove(_forStack)
                          _pc = 195
                        else
                          v[v4] = nil
                          _pc = 572
                        end
                      end
                    else
                      if _pc <= 595 then
                        if _pc <= 590 then
                          v5.Field = Atlas.Movement.RawHelper(v1)
                          if v5.Field then
                            _pc = 603
                          else
                            _pc = 588
                          end
                        else
                          if pos then
                            _pc = 618
                          else
                            _pc = 597
                          end
                        end
                      else
                        pos = v1
                        v31 = v3
                        _pc = 572
                      end
                    end
                  end
                else
                  if _pc <= 650 then
                    if _pc <= 619 then
                      if _pc <= 615 then
                        if _pc <= 603 then
                          if v5.Field ~= Atlas.State.CurrentField then
                            _pc = 572
                          else
                            _pc = 615
                          end
                        else
                          v3 = v1.X - Atlas.Player.HRP.Position.X
                          i = v1.Z - Atlas.Player.HRP.Position.Z
                          v3 = v3 * v3 + i * i
                          if 36 < v3 then
                            _pc = 595
                          else
                            _pc = 572
                          end
                        end
                      else
                        if _pc <= 618 then
                          if v31 < v3 then
                            _pc = 619
                          else
                            _pc = 572
                          end
                        else
                          pos = v1
                          v31 = v3
                          _pc = 572
                        end
                      end
                    else
                      if _pc <= 639 then
                        if _pc <= 628 then
                          if pos then
                            _pc = 639
                          else
                            _pc = 650
                          end
                        else
                          local _uis = Atlas.Services and Atlas.Services.UserInputService
                          if _uis and _uis.TouchEnabled and not _uis.KeyboardEnabled then
                            if Atlas.Player and Atlas.Player.HRP then
                              local _hp = Atlas.Player.HRP.Position
                              local _dx, _dz = pos.X - _hp.X, pos.Z - _hp.Z
                              if (_dx * _dx + _dz * _dz) > 6.25 then
                                Atlas.Player.HRP.CFrame = CFrame.lookAt(_hp, Vector3.new(pos.X, _hp.Y, pos.Z))
                              end
                            end
                          else
                            Atlas.Movement.ShiftLockHelper(true)
                            v3 = workspace.CurrentCamera
                            if v3 then
                              local _cp = v3.CFrame.Position
                              local _tgt = Vector3.new(pos.X, _cp.Y - 30, pos.Z)
                              if (_tgt - _cp).Magnitude > 0.25 then
                                v3.CFrame = CFrame.lookAt(_cp, _tgt)
                              end
                            end
                          end
                          _pc = 650
                        end
                      else
                        if _pc <= 646 then
                          if Atlas.State.FarmHighlight then
                            _pc = 512
                          else
                            _pc = 654
                          end
                        else
                          if Atlas.Services.RunService.Heartbeat:Wait() then
                            _pc = 101
                          else
                            _pc = 103
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 674 then
                      if _pc <= 659 then
                        if _pc <= 654 then
                          Atlas.State.DigPaused = nil
                          Atlas.Movement.ShiftLockHelper(false)
                          if Atlas.Player and Atlas.Player.Humanoid then
                            Atlas.Player.Humanoid.AutoRotate = true
                          end
                          _pc = 650
                        else
                          if pos then
                            _pc = 682
                          else
                            _pc = 98
                          end
                        end
                      else
                        if _pc <= 660 then
                          if not (Atlas.Player and Atlas.Player.HRP) then
                            Atlas.State.DigPaused = nil
                            _pc = 650
                          else
                            v29 = Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
                            pos = nil
                            if v29 ~= Atlas.State.CurrentField then
                              Atlas.State.DigPaused = nil
                              _pc = 496
                            else
                              _pc = 690
                            end
                          end
                        else
                          if v28.gbubbles then
                            _pc = 573
                          else
                            _pc = 195
                          end
                        end
                      end
                    else
                      if _pc <= 690 then
                        if _pc <= 682 then
                          if v5 and v5.Parent and Atlas.Player and Atlas.Player.HRP then
                            local _hp = Atlas.Player.HRP.Position
                            local _dx, _dz = pos.X - _hp.X, pos.Z - _hp.Z
                            if (_dx * _dx + _dz * _dz) > 6.25 then
                              if Atlas.Player.Humanoid then
                                Atlas.Player.Humanoid.AutoRotate = false
                              end
                              v5.MaxTorque = Vector3.new(0, 400000, 0)
                              v5.CFrame = CFrame.lookAt(_hp, Vector3.new(pos.X, _hp.Y, pos.Z))
                            else
                              v5.MaxTorque = Vector3.new(0, 0, 0)
                              if Atlas.Player.Humanoid then
                                Atlas.Player.Humanoid.AutoRotate = true
                              end
                            end
                          end
                          _pc = 650
                        else
                          pos = nil
                          v31 = nil
                          if v28.bubbles then
                            _pc = 499
                          else
                            _pc = 674
                          end
                        end
                      else
                        if v1 and Atlas.TaskManager and Atlas.TaskManager.status == "farm" then
                          _pc = 660
                        else
                          _pc = 646
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
        Atlas.ThreadManager:Add("face", v22)
        return
      end
    end
    if not (Atlas.Config.face.balloons or (Atlas.Config.face.gballoons or (Atlas.Config.face.bubbles or Atlas.Config.face.gbubbles or (Atlas.Config.face.blooms or Atlas.Config.face.center or Atlas.Config.face.fires)))) then
      Atlas.ThreadManager:Cancel("face")
      Atlas.Movement.ShiftLockHelper(false)
      Atlas.State.DigPaused = nil
      if Atlas.Player and Atlas.Player.Humanoid then
        Atlas.Player.Humanoid.AutoRotate = true
      end
      if Atlas.State.FarmHighlight then
        pcall(function() Atlas.State.FarmHighlight:Destroy() end)
        Atlas.State.FarmHighlight = nil
        return
      end
    end
    return
  end
  return
end

function M.initRunner(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _newCell, _prepGenIter = _RT._newCell, _RT._prepGenIter
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end

  local v20, antField, v149, v289
  Atlas.Features.EquipGear = function(p1, p2, p3)
    if type(p2) ~= "string" or p2 == "" then
      return
    end
    local k, v, v4, v5, v7, i
    local _forStack = {}
    local _pc = 274
    while _pc do
      if _pc <= 134 then
        if _pc <= 79 then
          if _pc <= 34 then
            if _pc <= 13 then
              if _pc <= 11 then
                if _pc <= 3 then
                  local ownedGear = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, v5)
                  if type(ownedGear) ~= "table" then
                    return
                  end
                  do local _i, _s, _c = ipairs(ownedGear); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 233
                else
                  v7 = "Collector"
                  _pc = 3
                end
              else
                v5 = "Collectors"
                _pc = 255
              end
            else
              if _pc <= 20 then
                v4 = p2 == "Gummy Mask"
                if v4 then
                  _pc = 138
                else
                  _pc = 67
                end
              else
                Atlas.UI.Console.error("Failed to equip", p2)
                return
              end
            end
          else
            if _pc <= 67 then
              if _pc <= 51 then
                if _pc <= 50 then
                  if p3 then
                    _pc = 203
                  else
                    _pc = 79
                  end
                else
                  table.remove(_forStack)
                  task.wait(0.25)
                  local okEq, eqRes = pcall(function()
                    return Atlas.Events.ItemPackageEvent:InvokeServer("Equip", { Type = p2, Category = v7 })
                  end)
                  if okEq and eqRes then
                    _pc = 87
                  else
                    _pc = 34
                  end
                end
              else
                v4 = p2 == "Gummyballer"
                _pc = 73
              end
            else
              if _pc <= 73 then
                if v4 then
                  _pc = 138
                else
                  _pc = 134
                end
              else
                Atlas.UI.Console.status(nil, "Equiping", p2)
                _pc = 203
              end
            end
          end
        else
          if _pc <= 96 then
            if _pc <= 87 then
              if _pc <= 86 then
                if _pc <= 84 then
                  return
                else
                  if p1 and p1.cancelled then
                    table.remove(_forStack)
                    return true
                  end
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i = _lf.cur
                    _pc = 20
                  else
                    _pc = 51
                  end
                end
              else
                task.wait(0.25)
                return
              end
            else
              if _pc <= 91 then
                v5 = p2 == "Diamond Mask"
                if v5 and Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.DiamondMaskShop, p2) then
                  _pc = 51
                else
                  _pc = 191
                end
              else
                v5 = p2 == "Dark Scythe"
                _pc = 276
              end
            end
          else
            if _pc <= 105 then
              if _pc <= 98 then
                if Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.RedHQ, p2) then
                  _pc = 51
                else
                  _pc = 91
                end
              else
                v5 = p2 == "Tide Popper"
                _pc = 275
              end
            else
              if _pc <= 125 then
                if Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.BlueHQ, p2) then
                  _pc = 51
                else
                  _pc = 200
                end
              else
                v5 = p2 == "Bubble Mask"
                if v5 then
                  _pc = 125
                else
                  _pc = 105
                end
              end
            end
          end
        end
      else
        if _pc <= 214 then
          if _pc <= 191 then
            if _pc <= 163 then
              if _pc <= 161 then
                if _pc <= 138 then
                  if Atlas.Movement.SpecialActions["Glue Dispenser"](p1, Atlas.Data.Shops.GummyBearShop) then
                    _pc = 51
                  else
                    _pc = 134
                  end
                else
                  v5 = p2 == "Honey Mask"
                  if v5 and Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.MasterRoomShop, p2) or not (p2 ~= "Petal Wand" or not Atlas.Movement.WalkTo(p1, Atlas.Data.Shops["Petal Shop"], p2)) then
                    _pc = 51
                  else
                    _pc = 163
                  end
                end
              else
                if i ~= 4 then
                  _pc = 86
                else
                  _pc = 185
                end
              end
            else
              if _pc <= 185 then
                return true
              else
                v5 = p2 == "Demon Mask"
                if v5 and Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.LavaShop, p2) then
                  _pc = 51
                else
                  _pc = 161
                end
              end
            end
          else
            if _pc <= 203 then
              if _pc <= 200 then
                v5 = p2 == "Fire Mask"
                if v5 then
                  _pc = 98
                else
                  _pc = 96
                end
              else
                table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 4, step = 1 })
                _pc = 86
              end
            else
              if _pc <= 206 then
                table.remove(_forStack)
                if v4 then
                  _pc = 50
                else
                  _pc = 84
                end
              else
                v4 = true
                _pc = 206
              end
            end
          end
        else
          if _pc <= 248 then
            if _pc <= 236 then
              if _pc <= 233 then
                if _pc <= 218 then
                  if v ~= p2 then
                    _pc = 233
                  else
                    _pc = 214
                  end
                else
                  v4 = nil
                  _pc = 236
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 218
                else
                  _pc = 206
                end
              end
            else
              if _pc <= 245 then
                v7 = "Accessory"
                _pc = 3
              else
                v5 = "Accessories"
                _pc = 255
              end
            end
          else
            if _pc <= 274 then
              if _pc <= 255 then
                if string.find(p2, "Mask") then
                  _pc = 245
                else
                  _pc = 11
                end
              else
                if string.find(p2, "Mask") then
                  _pc = 248
                else
                  _pc = 13
                end
              end
            else
              if _pc <= 275 then
                if v5 then
                  _pc = 125
                else
                  _pc = 200
                end
              else
                if v5 then
                  _pc = 98
                else
                  _pc = 91
                end
              end
            end
          end
        end
      end
    end
  end
  Atlas.Features.CheckDemonMask = (function(_c1_1)
    return function(p1, p2)
      local v2
      v2 = Atlas.Config and Atlas.Config.combat
      local char = Atlas.Player and Atlas.Player.Character
      if v2 and v2.demonmask and v2.dmwhitelist and v2.dmwhitelist[p2] and char and not char:FindFirstChild("Demon Mask") and _c1_1(p1, "Demon Mask", true) then
        return true
      else
        return
      end
    end
  end)(Atlas.Features.EquipGear)
  local _stallAnchorX, _stallAnchorY, _stallAnchorZ = nil, nil, nil
  local _stallAnchorAt = 0
  local _stallLastLogAt = 0
  local function resetStallDiag()
    _stallAnchorX = nil
    _stallAnchorY = nil
    _stallAnchorZ = nil
    _stallAnchorAt = 0
    _stallLastLogAt = 0
  end
  local function emitStallDiag(dur, t1Name, t2Name, movedOverride)
    local now = os.clock()
    if now - _stallLastLogAt < 5 then
      return false
    end
    _stallLastLogAt = now
    local hrp = Atlas.Player and Atlas.Player.HRP
    local curField = Atlas.State and Atlas.State.CurrentField
    local inField = false
    if hrp and curField and Atlas.Movement and Atlas.Movement.RawHelper then
      inField = (Atlas.Movement.RawHelper(hrp.Position) == curField)
    end
    local frozen = (Atlas.Modules and Atlas.Modules.CameraTools and Atlas.Modules.CameraTools.PlayerFrozen == true) or false
    local posStr = hrp and string.format("(%.0f,%.0f,%.0f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "(nil)"
    local extra = movedOverride and string.format(" moved=%.2f", movedOverride) or ""
    local msg = string.format(
      "%.1fs still on %s | t1=%s t2=%s | frozen=%s | inField=%s | pos=%s%s",
      dur, tostring(curField or "nil"), tostring(t1Name or "none"), tostring(t2Name or "none"),
      tostring(frozen), tostring(inField), posStr, extra
    )
    if Atlas.UI and Atlas.UI.Console then
      if Atlas.UI.Console.warn then
        pcall(Atlas.UI.Console.warn, "[StallDiag]", msg)
      elseif Atlas.UI.Console.fileLog then
        pcall(Atlas.UI.Console.fileLog, "StallDiag", msg)
      end
    end
    return true
  end
  local function checkStallDiag(t1Override, t2Override, taskDur, taskMoved)
    if not Atlas.State or not Atlas.State.IsRunning
      or not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.enabled)
      or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      resetStallDiag()
      return false
    end
    local t1Name = t1Override or (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name)
    if not t1Name and Atlas.State and Atlas.State.FieldSession and Atlas.State.FieldSession.lastTask then
      t1Name = "none(last=" .. tostring(Atlas.State.FieldSession.lastTask) .. ")"
    end
    local t2Name = t2Override or (Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name)
    local st = Atlas.TaskManager and Atlas.TaskManager.status
    if st == "convert" or t1Name == "convert" or t2Name == "convert"
      or (t2Name == "avoidmobs" and (not taskDur or taskDur < 15)) then
      resetStallDiag()
      return false
    end
    local isCombatHold = (t1Name == "vicious" or t1Name == "mondo" or t1Name == "crab"
      or t2Name == "avoidvicious" or t2Name == "avoidmondo" or t2Name == "avoidsnail" or t2Name == "avoidaphid")
    local minStallDur = (t1Name == "stumpsnail") and 30.0
      or (isCombatHold and 10.0)
      or ((t1Name == "antchallenge") and 6.0)
      or 1.8
    local hrp = Atlas.Player.HRP
    if not hrp then
      resetStallDiag()
      return false
    end
    local pos = hrp.Position
    local px, py, pz = pos.X, pos.Y, pos.Z
    local now = os.clock()
    if taskDur and taskDur >= minStallDur and taskMoved and taskMoved < 2.0 then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return emitStallDiag(taskDur, t1Name, t2Name, taskMoved)
    end
    if not _stallAnchorX then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return false
    end
    local dx = px - _stallAnchorX
    local dy = py - _stallAnchorY
    local dz = pz - _stallAnchorZ
    if dx * dx + dy * dy + dz * dz >= 2.25 then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return false
    end
    local stillDur = now - _stallAnchorAt
    if stillDur >= minStallDur then
      return emitStallDiag(stillDur, t1Name, t2Name, nil)
    end
    return false
  end
  Atlas.Features.CheckStallDiag = checkStallDiag
  Atlas.Features.ResetStallDiag = resetStallDiag

  -- === FieldSession Tracker, Dwell Info & Anti-Bounce Watchdog ===
  local NON_BOUNCE_TASKS = {
    convert = true,
    vicious = true,
    mondo = true,
    sprouts = true,
    puffshrooms = true,
    rare = true,
    crab = true,
    tunnelbear = true,
    kingbeetle = true,
    claimquests = true,
    menus = true,
    rbc = true,
    rbcstart = true,
    antchallenge = true,
    ["Ant Challenge"] = true,
  }

  local function ensureFieldSession()
    local fs = Atlas.State and Atlas.State.FieldSession
    if not fs then
      fs = {
        field = nil,
        enteredAt = 0,
        onField = false,
        lastLeftAt = 0,
        lastTask = nil,
        shortVisitTimestamps = {},
        elevatedDwellUntil = 0,
        bounceCount = 0,
        lastBounceLogAt = 0,
      }
      if Atlas.State then
        Atlas.State.FieldSession = fs
      end
    end
    return fs
  end

  local NON_FARM_ENTRY_TASKS = {
    mobs = true,
    vicious = true,
    mondo = true,
    sprouts = true,
    puffshrooms = true,
    rare = true,
    crab = true,
    tunnelbear = true,
    kingbeetle = true,
    antchallenge = true,
    ["Ant Challenge"] = true,
    planters = true,
    toys = true,
    boostersmaintain = true,
    claimquests = true,
    rbc = true,
    rbcstart = true,
    hiddenstickers = true,
    badges = true,
    convert = true,
  }

  local function markFieldEntered(fieldName, nowT, entryTask)
    if not fieldName then return end
    local fs = ensureFieldSession()
    local now = nowT or os.clock()
    if (not fs.onField) or fs.field ~= fieldName then
      fs.field = fieldName
      fs.enteredAt = now
      fs.onField = true
      fs.enteredByTask = entryTask
    elseif entryTask and fs.enteredByTask and NON_FARM_ENTRY_TASKS[fs.enteredByTask] and not NON_FARM_ENTRY_TASKS[entryTask] then
      -- Transitioned on the SAME field from a quick non-farm task (e.g. mobs) into actual farming (e.g. quests)
      fs.enteredAt = now
      fs.enteredByTask = entryTask
    end
  end

  local function recordFieldExit(interrupterTask, nowT)
    local fs = ensureFieldSession()
    if not fs.onField then return end
    local now = nowT or os.clock()
    local prevField = fs.field
    local prevEntryTask = fs.enteredByTask
    local dwellSec = math.max(0, now - (fs.enteredAt or now))
    fs.onField = false
    fs.enteredByTask = nil
    fs.lastLeftAt = now

    local tName = tostring(interrupterTask or fs.lastTask or "")
    local alive = not (Atlas.Player and Atlas.Player.IsAlive) or Atlas.Player.IsAlive()
    if not alive or prevField == nil or NON_BOUNCE_TASKS[tName] or (prevEntryTask and NON_FARM_ENTRY_TASKS[prevEntryTask]) then
      return
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp.CoreStats
    local pol = cs and cs.Pollen and tonumber(cs.Pollen.Value) or 0
    local cap = cs and cs.Capacity and tonumber(cs.Capacity.Value) or 0
    if cap > 0 and (pol / cap) >= 0.85 then
      return
    end

    if dwellSec < 8 then
      local list = fs.shortVisitTimestamps or {}
      local kept = {}
      for _, ts in ipairs(list) do
        if (now - ts) <= 120 then
          table.insert(kept, ts)
        end
      end
      table.insert(kept, now)
      fs.shortVisitTimestamps = kept
      fs.bounceCount = (fs.bounceCount or 0) + 1
      if (now - (fs.lastBounceLogAt or 0)) >= 3 then
        fs.lastBounceLogAt = now
        local msg = string.format("Left %s after %.1fs -> interrupted by %s (%d/3)", tostring(prevField), dwellSec, tName ~= "" and tName or "unknown", #kept)
        if Atlas.UI and Atlas.UI.Console then
          if Atlas.UI.Console.warn then
            pcall(Atlas.UI.Console.warn, "[AntiBounce]", msg)
          elseif Atlas.UI.Console.fileLog then
            pcall(Atlas.UI.Console.fileLog, "AntiBounce", msg)
          end
        end
      end
      if #kept >= 3 and now >= (fs.elevatedDwellUntil or 0) then
        fs.elevatedDwellUntil = now + 180
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
          pcall(Atlas.UI.Console.warn, "[AntiBounce]", "Elevated field dwell lock (75s for 180s) after 3 rapid bounces")
        end
      end
    end
  end

  local function getFieldDwellInfo(nowT)
    local fs = ensureFieldSession()
    local now = nowT or os.clock()
    local minDwell = (now < (fs.elevatedDwellUntil or 0)) and 75 or 45
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp.CoreStats
    local pol = cs and cs.Pollen and tonumber(cs.Pollen.Value) or 0
    local cap = cs and cs.Capacity and tonumber(cs.Capacity.Value) or 0
    local bagPct = (cap > 0) and (pol / cap * 100) or 0

    local curField = Atlas.State and Atlas.State.CurrentField
    local inCurField = false
    if curField and Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper then
      local okRaw, fName = pcall(Atlas.Movement.RawHelper, Atlas.Player.HRP.Position)
      inCurField = (okRaw and fName == curField)
    end
    if inCurField then
      if (not fs.onField) or fs.field ~= curField then
        fs.field = curField
        fs.enteredAt = now
        fs.onField = true
      end
      local dwellSec = math.max(0, now - (fs.enteredAt or now))
      return true, dwellSec, bagPct, minDwell, curField
    end
    return false, 0, bagPct, minDwell, fs.field
  end

  local function shouldDeferRoutineFieldInterrupt(graceSec, nowT)
    if not (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
      return false
    end
    local onFieldNow, dwellSec, bagPct, minDwell = getFieldDwellInfo(nowT)
    if not onFieldNow then
      return false
    end
    local limit = graceSec or minDwell
    if minDwell > 45 and graceSec then
      limit = math.max(graceSec, 45)
    end
    return (dwellSec < limit) and (bagPct < 85)
  end

  Atlas.Features.MarkFieldEntered = markFieldEntered
  Atlas.Features.RecordFieldExit = recordFieldExit
  Atlas.Features.GetFieldDwellInfo = getFieldDwellInfo
  Atlas.Features.ShouldDeferRoutineFieldInterrupt = shouldDeferRoutineFieldInterrupt
  ensureFieldSession()
  Atlas.Features.SetTaskContext = function(p1, p2)
    if not (Atlas.TaskManager and Atlas.TaskManager.context) then
      return
    end
    local _ctxTbl = Atlas.TaskManager.context
    local _savedCtx = {}
    for _ck, _cv in pairs(_ctxTbl) do
      _savedCtx[_ck] = _cv
    end
    local function _exitCtx(retVal)
      local _wasCancelled = _ctxTbl.cancelled
      table.clear(_ctxTbl)
      for _ck, _cv in pairs(_savedCtx) do
        _ctxTbl[_ck] = _cv
      end
      if _wasCancelled then
        _ctxTbl.cancelled = true
      end
      return retVal
    end
    local v2, v3, i, item, v, v16
    local _forStack = {}
    local _pc = 43
    while _pc do
      if _pc <= 33 then
        if _pc <= 13 then
          if _pc <= 5 then
            if _pc <= 2 then
              if _pc <= 1 then
                table.remove(_forStack)
                if v2 then
                  _pc = 35
                else
                  _pc = 52
                end
              else
                Atlas.TaskManager.context[v2] = v3
                _pc = 5
              end
            else
              if _pc <= 4 then
                table.remove(_forStack)
                _pc = 9
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  v2 = _gv0
                  v3 = _gv1
                  _pc = 2
                else
                  _pc = 4
                end
              end
            end
          else
            if _pc <= 9 then
              if _pc <= 7 then
                if Atlas.Config then
                  _pc = 31
                else
                  _pc = 20
                end
              else
                do local _i, _s, _c = ipairs(Atlas.TaskManager.fallback); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 35
              end
            else
              if _pc <= 11 then
                if Atlas.UI.Console then
                  _pc = 17
                else
                  _pc = 35
                end
              else
                Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
                v16 = (function(_c2_1, _c2_2)
                  return function()
                    if Atlas.Net and Atlas.Net.MainSocket then
                      pcall(function()
                        Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "error", message = _c2_1, task = tostring(p1) .. "." .. tostring(_c2_2 and _c2_2.name), v = Atlas.Version or "" }))
                      end)
                    end
                    return
                  end
                end)(v3, item)
                Atlas.ThreadManager:Add(Atlas.State.SyncCounter, v16)
                _pc = 35
              end
            end
          end
        else
          if _pc <= 23 then
            if _pc <= 20 then
              if _pc <= 17 then
                Atlas.UI.Console.error(v3)
                if Atlas.Net.MainSocket then
                  _pc = 13
                else
                  _pc = 35
                end
              else
                return _exitCtx()
              end
            else
              if _pc <= 21 then
                do local _i, _s, _c = ipairs(item.skipconditions); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 58
              else
                if Atlas.TaskManager.context.cancelled or not Atlas.State.IsRunning or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
                  return _exitCtx(true)
                end
                Atlas.TaskManager.context.cancelled2 = nil
                do
                  local _origPrio2 = item.priority
                  local _t2Start = os.clock()
                  local _t2Pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
                  Atlas.TaskManager.task2 = item
                  v2, v3 = pcall(item.fn, Atlas.TaskManager.context)
                  item.priority = _origPrio2
                  local _t2Dur = os.clock() - _t2Start
                  local _t2Moved = (_t2Pos and Atlas.Player and Atlas.Player.HRP) and (Atlas.Player.HRP.Position - _t2Pos).Magnitude or nil
                  checkStallDiag(p1, item and item.name, _t2Dur, _t2Moved)
                  if Atlas.TaskManager then
                    Atlas.TaskManager.task2 = nil
                  end
                end
                if v2 then
                  _pc = 48
                else
                  _pc = 11
                end
              end
            end
          else
            if _pc <= 31 then
              if _pc <= 28 then
                do local _i, _s, _c = pairs(p2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 5
              else
                v2 = item.taskname
                v3 = not v2
                if v2 then
                  _pc = 38
                else
                  _pc = 56
                end
              end
            else
              Atlas.TaskManager.status = "farm"
              _pc = 23
            end
          end
        end
      else
        if _pc <= 50 then
          if _pc <= 43 then
            if _pc <= 38 then
              if _pc <= 35 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i = _gv0
                  item = _gv1
                  _pc = 7
                else
                  _pc = 57
                end
              else
                if Atlas.TaskManager.tasks[item.taskname] then
                  _pc = 46
                else
                  _pc = 35
                end
              end
            else
              if _pc <= 42 then
                if v2 then
                  _pc = 35
                else
                  _pc = 11
                end
              else
                if p2 then
                  local _keepCancelled = Atlas.TaskManager.context.cancelled
                  table.clear(Atlas.TaskManager.context)
                  if _keepCancelled then
                    Atlas.TaskManager.context.cancelled = true
                  end
                  _pc = 28
                else
                  _pc = 9
                end
              end
            end
          else
            if _pc <= 48 then
              if _pc <= 46 then
                if item.skipconditions then
                  _pc = 21
                else
                  _pc = 52
                end
              else
                if v3 then
                  _pc = 60
                else
                  _pc = 42
                end
              end
            else
              if Atlas.TaskManager.context[v] then
                _pc = 55
              else
                _pc = 58
              end
            end
          end
        else
          if _pc <= 57 then
            if _pc <= 55 then
              if _pc <= 52 then
                if Atlas.TaskManager and Atlas.TaskManager.priority and Atlas.TaskManager.priority.combococonut and Atlas.TaskManager.priority.combococonut <= item.priority then
                  _pc = 33
                else
                  _pc = 23
                end
              else
                v2 = true
                _pc = 1
              end
            else
              if _pc <= 56 then
                if v3 then
                  _pc = 46
                else
                  _pc = 35
                end
              else
                return _exitCtx()
              end
            end
          else
            if _pc <= 60 then
              if _pc <= 58 then
                v2 = nil
                _pc = 62
              else
                return _exitCtx(true)
              end
            else
              local _lf = _forStack[#_forStack]
              local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                p2 = _gv0
                v = _gv1
                _pc = 50
              else
                _pc = 1
              end
            end
          end
        end
      end
    end
  end
  v149 = (function(_c1_1)
    return function()
      local k, v, v5, v6, v8, v9, v11, v13, v15, v17
      local _lastFarmState, _lastActiveTask, _taskStartedAt, _frozenSince, _lastLoopStatus
      local function logFarmState(state)
        if state ~= _lastFarmState then
          _lastFarmState = state
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
            Atlas.UI.Console.fileLog("Farm", state)
          end
        end
      end
      local _forStack = {}
      local _pc = 16
      while _pc do
        if _pc <= 58 then
          if _pc <= 27 then
            if _pc <= 12 then
              if _pc <= 6 then
                if _pc <= 3 then
                  if _pc <= 1 then
                    if v13.enabled then
                      _pc = 63
                    else
                      resetStallDiag()
                      logFarmState("idle: autofarm.enabled=false")
                      _pc = 12
                    end
                  else
                    return
                  end
                else
                  _lastLoopStatus = v15.status
                  v15.status = nil
                  v = Atlas.State.IsRunning
                  if Atlas.State.IsRunning then
                    _pc = 1
                  else
                    resetStallDiag()
                    logFarmState("idle: IsRunning=false (Stop Everything ON)")
                    _pc = 11
                  end
                end
              else
                if _pc <= 11 then
                  if v then
                    _pc = 63
                  else
                    _pc = 12
                  end
                else
                  if Atlas.Services.RunService.Heartbeat:Wait() then
                    _pc = 6
                  else
                    _pc = 3
                  end
                end
              end
            else
              if _pc <= 24 then
                if _pc <= 16 then
                  v11 = Atlas.Modules.CameraTools
                  v13 = Atlas.Config.autofarm
                  v15 = Atlas.TaskManager
                  _pc = 12
                else
                  table.remove(_forStack)
                  if v8 then
                    _pc = 57
                  else
                    _pc = 111
                  end
                end
              else
                if _pc <= 26 then
                  if v6 then
                    _pc = 99
                  else
                    _pc = 57
                  end
                else
                  v17 = v.name
                  _pc = 106
                end
              end
            end
          else
            if _pc <= 40 then
              if _pc <= 31 then
                if _pc <= 29 then
                  if v9 then
                    _pc = 40
                  else
                    _pc = 39
                  end
                else
                  Atlas.UI.Console.error("[Task:" .. tostring(v and v.name) .. "]", v9)
                  if Atlas.Net.MainSocket then
                    _pc = 45
                  else
                    _pc = 57
                  end
                end
              else
                if _pc <= 39 then
                  if v5 then
                    _pc = 57
                  else
                    _pc = 43
                  end
                else
                  v17 = nil
                  if v9 ~= "farm" then
                    _pc = 106
                  else
                    _pc = 27
                  end
                end
              end
            else
              if _pc <= 45 then
                if _pc <= 43 then
                  if Atlas.UI.Console then
                    _pc = 31
                  else
                    _pc = 57
                  end
                else
                  Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
                  v8 = Atlas.ThreadManager
                  v6 = v8
                  v5 = v8.Add
                  v8 = (function(_c2_1, _c2_2)
                    return function()
                      if Atlas.Net and Atlas.Net.MainSocket then
                        pcall(function()
                          Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "error", message = _c2_1, task = tostring(_c2_2 and _c2_2.name), v = Atlas.Version or "" }))
                        end)
                      end
                      return
                    end
                  end)(v9, v)
                  v5(v6, Atlas.State.SyncCounter, v8)
                  _pc = 57
                end
              else
                if _pc <= 57 then
                  v17 = nil
                  _pc = 58
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 104
                  else
                    _pc = 106
                  end
                end
              end
            end
          end
        else
          if _pc <= 101 then
            if _pc <= 84 then
              if _pc <= 67 then
                if _pc <= 63 then
                  if _pc <= 59 then
                    if v15.tasks[v.taskname] then
                      _pc = 99
                    else
                      _pc = 57
                    end
                  else
                    if Atlas.Player.IsAlive and Atlas.Player.IsAlive() then
                      local _isProg = (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) or (Atlas.Config.toys and Atlas.Config.toys.prog)
                      logFarmState("active: field1=" .. tostring(v13.field1) .. " prog=" .. tostring(_isProg))
                      _pc = 67
                    else
                      resetStallDiag()
                      logFarmState("idle: Humanoid dead/missing")
                      _pc = 84
                    end
                  end
                else
                  do
                    if v11 and v11.PlayerFrozen then
                      if not _frozenSince then
                        _frozenSince = os.clock()
                      else
                        local fDur = os.clock() - _frozenSince
                        local hasMenu = false
                        local refs = Atlas.State and Atlas.State.GuiRefs
                        if refs and refs.Dialog and refs.Dialog.Visible then hasMenu = true end
                        if refs and refs.MinigameLayer and refs.MinigameLayer.Visible then hasMenu = true end
                        local lp = Atlas.Player and Atlas.Player.LocalPlayer
                        local pg = lp and lp:FindFirstChild("PlayerGui")
                        local sg = pg and pg:FindFirstChild("ScreenGui")
                        local rbcGui = sg and sg:FindFirstChild("RoboBearGui")
                        if rbcGui and rbcGui.Visible then hasMenu = true end
                        if (not hasMenu and fDur > 20) or fDur > 45 then
                          if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                            pcall(Atlas.Features.DismissBeePopUp, 0)
                          end
                          pcall(function() v11.PlayerFrozen = false end)
                          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
                            pcall(Atlas.UI.Console.warn, "[Farm]", "Cleared stuck PlayerFrozen after " .. string.format("%.1fs", fDur))
                          end
                          _frozenSince = nil
                        end
                      end
                    else
                      _frozenSince = nil
                    end
                    local nowT = os.clock()
                    local ft = Atlas.State.FarmTelemetry
                    if not ft then
                      ft = { startTime = nowT, lastTick = nowT, fieldTime = 0, travelTime = 0, convertTime = 0, stuckAborts = 0, pollenPrev = nil, pollenRate = 0, smoothFieldStreak = 0 }
                      Atlas.State.FarmTelemetry = ft
                    end
                    local dt = math.min(math.max(nowT - (ft.lastTick or nowT), 0), 2)
                    ft.lastTick = nowT
                    local curStatus = Atlas.TaskManager.status or _lastLoopStatus
                    local task1Name = Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
                    local isConverting = (curStatus == "convert") or (task1Name == "convert")
                    local curField = Atlas.State.CurrentField
                    local inCurField = curField and Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper
                      and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == curField
                    local onFieldNow = (not isConverting) and inCurField and (curStatus == "farm" or (Atlas.State.IsRunning and v13.enabled))
                    if isConverting then
                      if Atlas.State.FieldSession and Atlas.State.FieldSession.onField then
                        recordFieldExit("convert", nowT)
                      end
                      ft.convertTime = ft.convertTime + dt
                      ft.smoothFieldStreak = 0
                      resetStallDiag()
                    elseif onFieldNow then
                      markFieldEntered(curField, nowT, task1Name or _lastActiveTask)
                      ft.fieldTime = ft.fieldTime + dt
                      ft.smoothFieldStreak = (ft.smoothFieldStreak or 0) + dt
                      if ft.smoothFieldStreak >= 20 then
                        ft.unstuckResets = 0
                        ft.smoothFieldStreak = 0
                      end
                      checkStallDiag()
                    else
                      if Atlas.State.FieldSession and Atlas.State.FieldSession.onField then
                        recordFieldExit(task1Name or _lastActiveTask, nowT)
                      end
                      ft.travelTime = ft.travelTime + dt
                      ft.smoothFieldStreak = 0
                    end
                    local curPollen = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.CoreStats and Atlas.Player.LocalPlayer.CoreStats.Pollen and Atlas.Player.LocalPlayer.CoreStats.Pollen.Value
                    if type(curPollen) == "number" then
                      if ft.pollenPrev ~= nil and dt > 0 then
                        local dPollen = curPollen - ft.pollenPrev
                        if dPollen > 0 then
                          local instRate = dPollen / dt
                          ft.pollenRate = (ft.pollenRate and ft.pollenRate > 0) and (ft.pollenRate * 0.7 + instRate * 0.3) or instRate
                        elseif not onFieldNow then
                          ft.pollenRate = (ft.pollenRate or 0) * 0.92
                        end
                      end
                      ft.pollenPrev = curPollen
                    end
                  end
                  table.clear(v15.context)
                  do local _i, _s, _c = ipairs(v15.queue); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 57
                end
              else
                if _pc <= 81 then
                  _c1_1(v17)
                  _pc = 12
                else
                  if Atlas.Player.WaitForAliveCharacter then
                    Atlas.Player.WaitForAliveCharacter(15)
                  end
                  task.wait(0.25)
                  _pc = 12
                end
              end
            else
              if _pc <= 96 then
                if _pc <= 91 then
                  return
                else
                  v8 = true
                  _pc = 24
                end
              else
                if _pc <= 99 then
                  v5 = v11 and v11.PlayerFrozen
                  if v5 and v.name ~= "menus" then
                    _pc = 57
                  else
                    _pc = 130
                  end
                else
                  v5 = v.taskname
                  v6 = not v5
                  if v5 then
                    _pc = 59
                  else
                    _pc = 26
                  end
                end
              end
            end
          else
            if _pc <= 123 then
              if _pc <= 106 then
                if _pc <= 104 then
                  if Atlas.Config then
                    _pc = 101
                  else
                    _pc = 91
                  end
                else
                  table.remove(_forStack)
                  if v17 then
                    _pc = 81
                  else
                    _pc = 12
                  end
                end
              else
                if _pc <= 111 then
                  v15.context.cancelled = nil
                  v15.task2 = nil
                  local _origPrio1 = v.priority
                  local _origName1 = v.name
                  local _t1Pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
                  v15.task1 = v
                  _taskStartedAt = os.clock()
                  v5, v6 = pcall(v.fn, v15.context)
                  local _ranName1 = (v and v.name) or _origName1
                  v.priority = _origPrio1
                  v.name = _origName1
                  v15.task1 = nil
                  do
                    local _dt = os.clock() - _taskStartedAt
                    if _ranName1 == "convert" then
                      resetStallDiag()
                    elseif _ranName1 ~= "antchallenge" and _dt >= 1.8 and _t1Pos and Atlas.Player and Atlas.Player.HRP and Atlas.State.CurrentField and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField then
                      checkStallDiag(_ranName1, nil, _dt, (Atlas.Player.HRP.Position - _t1Pos).Magnitude)
                    end
                    if _dt > 1.5 and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
                      Atlas.UI.Console.fileLog("TaskSlow", tostring(_ranName1) .. " took " .. string.format("%.2fs", _dt))
                    end
                    if v5 and v6 ~= nil and (v and v.name) ~= _lastActiveTask then
                      _lastActiveTask = v and v.name
                      if v6 ~= "farm" then
                        ensureFieldSession().lastTask = _lastActiveTask
                      end
                      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
                        Atlas.UI.Console.fileLog("Task", "active: " .. tostring(_lastActiveTask) .. " -> " .. tostring(v6))
                      end
                    elseif v5 and v6 ~= nil and v6 ~= "farm" and v and v.name then
                      ensureFieldSession().lastTask = v.name
                    end
                  end
                  v9 = v6
                  v15.status = nil
                  if v5 then
                    _pc = 29
                  else
                    _pc = 43
                  end
                else
                  do local _i, _s, _c = ipairs(v.skipconditions); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 128
                end
              end
            else
              if _pc <= 129 then
                if _pc <= 128 then
                  v8 = nil
                  _pc = 129
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v5 = _gv0
                    v6 = _gv1
                    _pc = 132
                  else
                    _pc = 24
                  end
                end
              else
                if _pc <= 130 then
                  if v.skipconditions then
                    _pc = 123
                  else
                    _pc = 111
                  end
                else
                  if v15.context[v6] then
                    _pc = 96
                  else
                    _pc = 128
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.SetTaskContext)
  Atlas.ThreadManager:Add("farm", v149)

  -- === Task: graphstatus1 ===
  antField = function(p1)
    if Atlas.Webhooks and Atlas.Webhooks.hourstart and Atlas.Webhooks.graph and Atlas.Webhooks.graph.status_changes then
      if Atlas.Webhooks.laststatus ~= 3 then
        Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 3
        Atlas.Webhooks.laststatus = 3
      end
    end
  end
  Atlas.TaskManager:Add("graphstatus1", antField, nil, "graphstatus1")
  do
    local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 15)
    local sg = pg and (pg:FindFirstChild("ScreenGui") or pg:WaitForChild("ScreenGui", 15))
    local rbp = sg and (sg:FindFirstChild("RoboBearPrompt") or sg:WaitForChild("RoboBearPrompt", 10))
    _R[11] = rbp
    local mf = rbp and (rbp:FindFirstChild("MainFrame") or rbp:WaitForChild("MainFrame", 5))
    _R[12] = mf and (mf:FindFirstChild("Box") or mf:WaitForChild("Box", 5))
    _R[13] = _R[12] and _R[12]:FindFirstChild("StartRoundButton")
    _R[14] = _R[12] and _R[12]:FindFirstChild("QuestSelectScreen")
    _R[15] = _R[12] and _R[12]:FindFirstChild("BeeSelectScreen")
    _R[16] = _R[12] and _R[12]:FindFirstChild("UpgradeSelectScreen")
    _R[17] = _R[12] and _R[12]:FindFirstChild("EndScreen")
  end
  Atlas.ConnectionManager.rbc = function(p1)
    local evStart = Atlas.Events and Atlas.Events.RoboBearRoundStart
    local evEnd = Atlas.Events and Atlas.Events.RoboBearRoundEnd
    local c1 = evStart and evStart.OnClientEvent and _RT.getConnections(evStart.OnClientEvent) or {}
    local c2 = evEnd and evEnd.OnClientEvent and _RT.getConnections(evEnd.OnClientEvent) or {}
    local v2 = type(c1[1]) == "table" and type(c1[1].Function) == "function" and c1[1].Function or nil
    local v6 = type(c2[1]) == "table" and type(c2[1].Function) == "function" and c2[1].Function or nil

    local function attachRbcEvFallback(enable)
      if enable then
        if not Atlas.ConnectionManager:Get("rbc_start_fb") and evStart and evStart.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_start_fb", evStart.OnClientEvent:Connect(function()
            if Atlas.TaskManager then
              Atlas.TaskManager.tasks.rbc = true
              if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("rbc_end_fb") and evEnd and evEnd.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_end_fb", evEnd.OnClientEvent:Connect(function()
            if Atlas.TaskManager then
              Atlas.TaskManager.tasks.rbc = nil
              if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
            end
          end))
        end
      else
        Atlas.ConnectionManager:Cancel("rbc_start_fb")
        Atlas.ConnectionManager:Cancel("rbc_end_fb")
      end
    end

    if not (v2 and v6 and _RT.hasHookFunction()) then
      attachRbcEvFallback(p1)
      return
    end
    if p1 and not isfunctionhooked(v2) then
      local origStart, origEnd
      local wrapStart = function(...)
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.rbc = true
          if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
        end
        if origStart then
          return origStart(...)
        end
      end
      local wrapEnd = function(...)
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.rbc = nil
          if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
        end
        if origEnd then
          return origEnd(...)
        end
      end
      local ok1, old1 = pcall(hookfunction, v2, newcclosure(wrapStart))
      if ok1 and type(old1) == "function" then origStart = old1 else ok1 = false end
      local ok2, old2 = false, nil
      if ok1 then
        ok2, old2 = pcall(hookfunction, v6, newcclosure(wrapEnd))
        if ok2 and type(old2) == "function" then origEnd = old2 else ok2 = false end
      end
      if ok1 and ok2 then
        Atlas.State.Session[v2] = true
        Atlas.State.Session[v6] = true
      else
        if ok1 then pcall(restorefunction, v2) end
        if ok2 then pcall(restorefunction, v6) end
        attachRbcEvFallback(true)
      end
      return
    elseif not p1 then
      if isfunctionhooked(v2) then
        pcall(restorefunction, v2)
        pcall(restorefunction, v6)
        Atlas.State.Session[v2] = nil
        Atlas.State.Session[v6] = nil
      end
      attachRbcEvFallback(false)
      return
    end
  end
  _R[18] = Atlas.State.GuiRefs.MinigameLayer
  _R[19] = Atlas.State.GuiRefs.Dialog
  local _fzInit = workspace:FindFirstChild("FlowerZones")
  antField = _fzInit and _fzInit:FindFirstChild("Ant Field") or nil
  _R[6] = nil
  _R[7] = _R[5]
  if antField then
    _R[6] = antField.Size + Vector3.new(3, 30, 9)
    v20 = antField.Position + Vector3.new(-2, 0, 0)
    _R[6] = Vector3.new(_R[6].X * 0.5, _R[6].Y * 0.5, _R[6].Z * 0.5)
    v289 = v20 + _R[6]
    _R[6] = v20 - _R[6]
    _R[7] = v289
    return
  else
    return
  end
end

function M.registerSproutsAndPuffs(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v6, v7, v9, v10, v12, k, v, v147, task_Interrupt
  v12 = { ["Sage green"] = 1, ["Light grey metallic"] = 2, ["Medium blue"] = 3, Alder = 4 }
  _R[13] = _R[5]
  v6 = {
    "Basic",
    "Rare",
    "Moon",
    "Gummy",
    "Epic+",
  }
  v7 = function()
    local k, v5, v6, v8
    k, v5, v6 = pairs(Atlas.State.Trackers.sprout)
    v8 = 0
    for k in k, v5, v6 do
      v8 = v8 + 1
    end
    return v8
  end
  _R[8] = (function(_c1_1)
    return function(ctx)
      local v2, v3, k, v, v8, v9, v10, v11, v13, v15
      local _forStack = {}
      local _pc = 99
      while _pc do
        if _pc <= 140 then
          if _pc <= 73 then
            if _pc <= 43 then
              if _pc <= 15 then
                if _pc <= 13 then
                  if _pc <= 9 then
                    if not k or not k.Parent or type(v) ~= "table" then
                      Atlas.State.Trackers.sprout[k] = nil
                      _pc = 167
                    else
                      v11 = v.Field
                      v13 = v.Rarity
                      v15 = not v11
                      if v11 then
                        _pc = 89
                      else
                        _pc = 25
                      end
                    end
                  else
                    v15 = v11 == "Mountain Top Field"
                    if v15 then
                      _pc = 96
                    else
                      _pc = 175
                    end
                  end
                else
                  return true
                end
              else
                if _pc <= 25 then
                  if _pc <= 16 then
                    v15 = _c1_1("CoconutCrab")
                    _pc = 212
                  else
                    if v15 then
                      _pc = 175
                    else
                      _pc = 84
                    end
                  end
                else
                  v2 = true
                  v15 = true
                  if v11 < v10 then
                    _pc = 63
                  else
                    _pc = 61
                  end
                end
              end
            else
              if _pc <= 59 then
                if _pc <= 53 then
                  if _pc <= 49 then
                    v2 = true
                    if v9.Rarity < v13 then
                      _pc = 59
                    else
                      _pc = 43
                    end
                  else
                    v3 = k
                    v9 = v
                    v10 = v11
                    _pc = 167
                  end
                else
                  v3 = k
                  v9 = v
                  v10 = v11
                  _pc = 167
                end
              else
                if _pc <= 63 then
                  if _pc <= 61 then
                    v2 = v15
                    _pc = 167
                  else
                    v3 = k
                    v9 = v
                    v10 = v11
                    _pc = 167
                  end
                else
                  v11 = not Atlas.Config.sprouts.raritybl.Gummy
                  _pc = 213
                end
              end
            end
          else
            if _pc <= 107 then
              if _pc <= 89 then
                if _pc <= 86 then
                  if _pc <= 84 then
                    v15 = v11 == "Stump Field"
                    if v15 then
                      _pc = 160
                    else
                      _pc = 137
                    end
                  else
                    v11 = (v13 == 2) and not Atlas.Config.sprouts.raritybl.Rare
                    _pc = 122
                  end
                else
                  v15 = v11 ~= Atlas.Config.autofarm.field1
                  if v15 then
                    _pc = 107
                  else
                    _pc = 84
                  end
                end
              else
                if _pc <= 99 then
                  if _pc <= 96 then
                    v15 = Atlas.State.Trackers.mondo
                    _pc = 175
                  else
                    k, v, v8 = pairs(Atlas.State.Trackers.sprout)
                    v2 = nil
                    v3 = nil
                    v9 = nil
                    v10 = nil
                    table.insert(_forStack, _prepGenIter(k, v, v8))
                    _pc = 167
                  end
                else
                  v15 = Atlas.Config.sprouts.fieldsbl
                  _pc = 209
                end
              end
            else
              if _pc <= 128 then
                if _pc <= 123 then
                  if _pc <= 122 then
                    if v11 then
                      _pc = 199
                    else
                      _pc = 128
                    end
                  else
                    v11 = v13 == 1
                    if v11 then
                      _pc = 189
                    else
                      _pc = 86
                    end
                  end
                else
                  v11 = v13 == 3
                  if v11 then
                    _pc = 194
                  else
                    _pc = 144
                  end
                end
              else
                if _pc <= 137 then
                  v15 = v11 == "Coconut Field"
                  if v15 then
                    _pc = 16
                  else
                    _pc = 13
                  end
                else
                  v11 = v11 == Atlas.Config.autofarm.field1
                  if v11 then
                    _pc = 199
                  else
                    _pc = 183
                  end
                end
              end
            end
          end
        else
          if _pc <= 199 then
            if _pc <= 175 then
              if _pc <= 154 then
                if _pc <= 146 then
                  if _pc <= 144 then
                    v11 = v13 == 4
                    if v11 then
                      _pc = 73
                    else
                      _pc = 154
                    end
                  else
                    if not (Atlas.Player and Atlas.Player.HRP and k and k.Parent) then
                      _pc = 167
                    else
                      v11 = k.Position.X - Atlas.Player.HRP.Position.X
                      v15 = k.Position.Z - Atlas.Player.HRP.Position.Z
                      v11 = v11 * v11 + v15 * v15
                      v2 = true
                      if v3 then
                        _pc = 49
                      else
                        _pc = 53
                      end
                    end
                  end
                else
                  v11 = v13 == 5
                  if v11 then
                    _pc = 207
                  else
                    _pc = 199
                  end
                end
              else
                if _pc <= 167 then
                  if _pc <= 160 then
                    v15 = _c1_1("StumpSnail")
                    _pc = 208
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 201
                    else
                      _pc = 180
                    end
                  end
                else
                  v2 = true
                  if v15 then
                    _pc = 167
                  else
                    _pc = 140
                  end
                end
              end
            else
              if _pc <= 189 then
                if _pc <= 183 then
                  if _pc <= 180 then
                    return v2, v3, v9
                  else
                    v11 = not Atlas.Config.sprouts.raritybl
                    _pc = 214
                  end
                else
                  v11 = not Atlas.Config.sprouts.raritybl.Basic
                  _pc = 210
                end
              else
                if _pc <= 194 then
                  v11 = not Atlas.Config.sprouts.raritybl.Moon
                  _pc = 211
                else
                  v2 = true
                  if v11 then
                    _pc = 146
                  else
                    _pc = 167
                  end
                end
              end
            end
          else
            if _pc <= 210 then
              if _pc <= 207 then
                if _pc <= 203 then
                  if _pc <= 201 then
                    if ctx.cancelled then
                      _pc = 15
                    else
                      _pc = 9
                    end
                  else
                    v15 = Atlas.Config.sprouts.fieldsbl[v11]
                    _pc = 215
                  end
                else
                  v11 = not Atlas.Config.sprouts.raritybl["Epic+"]
                  _pc = 199
                end
              else
                if _pc <= 209 then
                  if _pc <= 208 then
                    if v15 then
                      _pc = 175
                    else
                      _pc = 137
                    end
                  else
                    if v15 then
                      _pc = 203
                    else
                      _pc = 84
                    end
                  end
                else
                  if v11 then
                    _pc = 199
                  else
                    _pc = 86
                  end
                end
              end
            else
              if _pc <= 213 then
                if _pc <= 212 then
                  if _pc <= 211 then
                    if v11 then
                      _pc = 199
                    else
                      _pc = 144
                    end
                  else
                    if v15 then
                      _pc = 175
                    else
                      _pc = 13
                    end
                  end
                else
                  if v11 then
                    _pc = 199
                  else
                    _pc = 154
                  end
                end
              else
                if _pc <= 214 then
                  if v11 then
                    _pc = 199
                  else
                    _pc = 123
                  end
                else
                  if v15 then
                    _pc = 175
                  else
                    _pc = 84
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.State.Timers.sprouts = (function(_c1_1, _u1_2)
    return function()
      local sprouts, v12, v16, v4, v2
      v16 = Atlas.Config.sprouts.enabled
      if not v16 then
        v16 = Atlas.Config.sprouts.plant
        if not v16 then
          Atlas.ConnectionManager:Cancel("sprouts")
          Atlas.ConnectionManager:Cancel("sprouts2")
          Atlas.State.Trackers.sprout = {}
          Atlas.State.Trackers.sproutold = nil
          if Atlas.Config.sprouts.plant then
            Atlas.TaskManager.tasks.sprouts = true
          end
          Atlas.TaskManager:Cancel("sprouts", Atlas.TaskManager.tasks.sprouts, Atlas.TaskManager.task1, "cancelled")
          if v16 or not Atlas.TaskManager.task1 or Atlas.TaskManager.task1.name ~= "sprouts" then
            return
          else
            Atlas.TaskManager.context.cancelled = true
            return
          end
        end
      end
      if Atlas.ConnectionManager:Get("sprouts") then
        if not v16 then
          Atlas.ConnectionManager:Cancel("sprouts")
          Atlas.ConnectionManager:Cancel("sprouts2")
          Atlas.State.Trackers.sprout = {}
        end
        Atlas.State.Trackers.sproutold = nil
        if Atlas.Config.sprouts.plant then
          Atlas.TaskManager.tasks.sprouts = true
        end
        Atlas.TaskManager:Cancel("sprouts", Atlas.TaskManager.tasks.sprouts, Atlas.TaskManager.task1, "cancelled")
        if v16 or not Atlas.TaskManager.task1 or Atlas.TaskManager.task1.name ~= "sprouts" then
          return
        else
          Atlas.TaskManager.context.cancelled = true
          return
        end
      else
        sprouts = workspace:FindFirstChild("Sprouts")
        if not sprouts then
          return
        else
          v12 = function(p1)
            local v2
            if not p1 or p1.Name ~= "Sprout" or not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout) then
              return
            else
              if Atlas.TaskManager then Atlas.TaskManager.tasks.sprouts = true end
              v2 = (p1.BrickColor and _c1_1[p1.BrickColor.Name]) or 5
              Atlas.State.Trackers.sprout[p1] = { Rarity = v2, Field = Atlas.Movement.RawHelper(p1.Position) }
              if not (_u1_2[1][_u1_2[2]] or not (Atlas.TaskManager and Atlas.TaskManager.task1)) then
                if (Atlas.TaskManager.task1.name ~= "sprouts" or not Atlas.State.Trackers.sproutold) and Atlas.TaskManager.priority.sprouts < Atlas.TaskManager.task1.priority then
                  if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
                elseif Atlas.TaskManager.task1.name == "sprouts" and Atlas.State.Trackers.sproutold and Atlas.State.Trackers.sproutold[2] and Atlas.State.Trackers.sproutold[2].Rarity < v2 then
                  if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
                end
              end
              return
            end
          end
          Atlas.ConnectionManager:Add("sprouts", sprouts.ChildAdded:Connect(v12))
          v12 = function(D)
            local S = D
            if S and S.Name == "Sprout" and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout then
              Atlas.State.Trackers.sprout[S] = nil
            end
          end
          Atlas.ConnectionManager:Add("sprouts2", sprouts.ChildRemoved:Connect(v12))
          v12 = function()
            if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout) then
              return
            end
            for _, item in ipairs(sprouts:GetChildren()) do
              if item and item.Parent and item.Name == "Sprout" then
                local v9 = Atlas.State.Trackers.sprout
                local rarity = (item.BrickColor and _c1_1[item.BrickColor.Name]) or 5
                v9[item] = { Rarity = rarity, Field = Atlas.Movement.RawHelper(item.Position) }
                if Atlas.TaskManager then
                  Atlas.TaskManager:Cancel("sprouts", true, Atlas.TaskManager.task1, "cancelled", true)
                end
              end
            end
          end
          Atlas.ThreadManager:Add("sprouts", v12)
          Atlas.State.Trackers.sproutold = nil
          if Atlas.Config.sprouts.plant then
            Atlas.TaskManager.tasks.sprouts = true
          end
          Atlas.TaskManager:Cancel("sprouts", Atlas.TaskManager.tasks.sprouts, Atlas.TaskManager.task1, "cancelled")
          if v16 or not Atlas.TaskManager.task1 or Atlas.TaskManager.task1.name ~= "sprouts" then
            return
          else
            Atlas.TaskManager.context.cancelled = true
            return
          end
        end
      end
    end
  end)(v12, _openUpv(_uv, _R, 13))
  _R[281] = (function(_c1_1, _u1_2, _c1_3, _u1_4, _c1_5)
    return function(ctx, p2, target, p4)
      local v2, v3, k, v, now, now2, v10, v11, k2, v4
      local _forStack = {}
      local _pc = 18
      while _pc do
        if _pc <= 351 then
          if _pc <= 192 then
            if _pc <= 146 then
              if _pc <= 74 then
                if _pc <= 60 then
                  if _pc <= 45 then
                    if _pc <= 18 then
                      if Atlas.Player and Atlas.Player.HRP and ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
                        _pc = 45
                      else
                        _pc = 64
                      end
                    else
                      return true
                    end
                  else
                    _c1_1("sprouts")
                    _pc = 489
                  end
                else
                  if _pc <= 64 then
                    Atlas.Movement.GetFieldAtPos(target.Field)
                    _pc = 489
                  else
                    return true
                  end
                end
              else
                if _pc <= 95 then
                  if _pc <= 79 then
                    _u1_2[1][_u1_2[2]] = true
                    if Atlas.TaskManager and Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = 0
                    end
                    v2, v3, k = os.clock()
                    now = v2
                    now2 = v3
                    v10 = k
                    v11 = { loot = true }
                    _pc = 449
                  else
                    return true
                  end
                else
                  if _pc <= 142 then
                    v2 = Atlas.Services.Lighting.ClockTime >= 19
                    if v2 then
                      _pc = 163
                    else
                      _pc = 173
                    end
                  else
                    v2 = target.Field ~= "Mountain Top Field"
                    if v2 then
                      _pc = 460
                    else
                      _pc = 289
                    end
                  end
                end
              end
            else
              if _pc <= 168 then
                if _pc <= 159 then
                  if _pc <= 149 then
                    v2 = Atlas.Config.sprouts.plantnight
                    if v2 then
                      _pc = 142
                    else
                      _pc = 168
                    end
                  else
                    v2 = not Atlas.Config.sprouts.plantnight
                    if v2 then
                      _pc = 163
                    else
                      _pc = 149
                    end
                  end
                else
                  if _pc <= 163 then
                    do local _i, _s, _c = pairs(Atlas.State.Trackers.sprout); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 281
                  else
                    v2 = Atlas.Config.sprouts.plantday
                    if v2 then
                      _pc = 272
                    else
                      _pc = 449
                    end
                  end
                end
              else
                if _pc <= 173 then
                  if _pc <= 172 then
                    if v3 then
                      _pc = 200
                    else
                      _pc = 449
                    end
                  else
                    v2 = Atlas.Services.Lighting.ClockTime <= 5
                    _pc = 500
                  end
                else
                  if _pc <= 185 then
                    k = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                    if type(k) ~= "table" then
                      _pc = 449
                    else
                      v2 = k.PlayerActiveTimes and k.PlayerActiveTimes["Magic Bean"]
                      v3 = k.Eggs and k.Eggs.MagicBean
                      if v3 then
                        _pc = 443
                      else
                        _pc = 449
                      end
                    end
                  else
                    if os.time() - v2 > 5 then
                      _pc = 200
                    else
                      _pc = 449
                    end
                  end
                end
              end
            end
          else
            if _pc <= 299 then
              if _pc <= 276 then
                if _pc <= 272 then
                  if _pc <= 200 then
                    if _pc <= 198 then
                      v3 = not v2
                      if v2 then
                        _pc = 192
                      else
                        _pc = 172
                      end
                    else
                      v2 = Atlas.Config.sprouts
                      v2.amount = math.max(0, (v2.amount or 0) - 1)
                      v2.left = math.max(0, (v2.left or 0) - 1)
                      Atlas.Utils.SaveConfig()
                      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.sproutsleft then
                        Atlas.UI.Elements.farming.sproutsleft.Text = "Amount Left: " .. tostring(v2.left)
                      end
                      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Magic Bean" })
                      if type(k) == "table" and type(k.PlayerActiveTimes) == "table" then
                        k.PlayerActiveTimes["Magic Bean"] = os.time()
                      end
                      if Atlas.Webhooks and Atlas.Webhooks.stats then
                        Atlas.Webhooks.stats["Total Sprouts"] = (Atlas.Webhooks.stats["Total Sprouts"] or 0) + 1
                      end
                      Atlas.UI.Console.log("Planting sprout in", target.Field)
                      now = os.clock()
                      now2 = nil
                      v10 = true
                      _pc = 449
                    end
                  else
                    v2 = Atlas.Services.Lighting.ClockTime < 19
                    _pc = 501
                  end
                else
                  if _pc <= 275 then
                    if v2 then
                      _pc = 163
                    else
                      _pc = 149
                    end
                  else
                    if Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health ~= 0 then
                      _pc = 430
                    else
                      _pc = 437
                    end
                  end
                end
              else
                if _pc <= 282 then
                  if _pc <= 281 then
                    v2 = nil
                    _pc = 282
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k2 = _gv0
                      v4 = _gv1
                      _pc = 302
                    else
                      _pc = 299
                    end
                  end
                else
                  if _pc <= 289 then
                    v2 = not Atlas.State.Trackers.mondo
                    _pc = 499
                  else
                    table.remove(_forStack)
                    if v2 then
                      _pc = 449
                    else
                      _pc = 185
                    end
                  end
                end
              end
            else
              if _pc <= 321 then
                if _pc <= 312 then
                  if _pc <= 302 then
                    if v4.Field ~= target.Field then
                      _pc = 281
                    else
                      _pc = 312
                    end
                  else
                    v2 = true
                    _pc = 299
                  end
                else
                  if _pc <= 318 then
                    table.remove(_forStack)
                    _pc = 366
                  else
                    v2 = not p4
                    if p4 then
                      _pc = 423
                    else
                      _pc = 362
                    end
                  end
                end
              else
                if _pc <= 340 then
                  if _pc <= 337 then
                    v2 = target.Field ~= "Stump Field"
                    if v2 then
                      _pc = 389
                    else
                      _pc = 392
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 347
                    else
                      _pc = 318
                    end
                  end
                else
                  if _pc <= 347 then
                    if v.Field ~= target.Field then
                      _pc = 340
                    else
                      _pc = 413
                    end
                  else
                    if now2 then
                      _pc = 416
                    else
                      _pc = 405
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 430 then
            if _pc <= 401 then
              if _pc <= 382 then
                if _pc <= 369 then
                  if _pc <= 366 then
                    if _pc <= 362 then
                      if v2 then
                        _pc = 396
                      else
                        _pc = 422
                      end
                    else
                      v2 = Atlas.Config.sprouts.plant
                      if v2 then
                        _pc = 382
                      else
                        _pc = 449
                      end
                    end
                  else
                    v2 = Atlas.Config.sprouts.amount
                    _pc = 507
                  end
                else
                  if _pc <= 372 then
                    v2 = not _c1_5("CoconutCrab")
                    _pc = 504
                  else
                    v2 = Atlas.Config.autofarm.field1 == target.Field
                    _pc = 503
                  end
                end
              else
                if _pc <= 392 then
                  if _pc <= 389 then
                    v2 = target.Field ~= "Coconut Field"
                    if v2 then
                      _pc = 146
                    else
                      _pc = 372
                    end
                  else
                    v2 = not _c1_5("StumpSnail")
                    _pc = 502
                  end
                else
                  if _pc <= 396 then
                    if _c1_1("sprouts", v11) then
                      _pc = 426
                    else
                      _pc = 351
                    end
                  else
                    v2 = Atlas.Config.sprouts.left > 0
                    _pc = 505
                  end
                end
              end
            else
              if _pc <= 416 then
                if _pc <= 408 then
                  if _pc <= 405 then
                    if v10 then
                      _pc = 408
                    else
                      _pc = 366
                    end
                  else
                    do local _i, _s, _c = pairs(Atlas.State.Trackers.sprout); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 340
                  end
                else
                  if _pc <= 413 then
                    _u1_2[1][_u1_2[2]] = nil
                    Atlas.State.Trackers.sproutold = { k, v }
                    Atlas.UI.Console.status(nil, "Farming", _c1_3[v.Rarity], "Sprout in", v.Field)
                    if Atlas.TaskManager and Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.sprouts
                    end
                    return _u1_4[1][_u1_4[2]](ctx, k, v, true)
                  else
                    if 1 < os.clock() - now2 then
                      _pc = 458
                    else
                      _pc = 405
                    end
                  end
                end
              else
                if _pc <= 423 then
                  if _pc <= 422 then
                    if v10 then
                      _pc = 408
                    else
                      _pc = 366
                    end
                  else
                    if Atlas.Config.sprouts.collect then
                      _pc = 396
                    else
                      _pc = 422
                    end
                  end
                else
                  if _pc <= 426 then
                    now2 = os.clock()
                    if now2 then
                      _pc = 416
                    else
                      _pc = 405
                    end
                  else
                    if ctx.cancelled then
                      _pc = 95
                    else
                      _pc = 321
                    end
                  end
                end
              end
            end
          else
            if _pc <= 499 then
              if _pc <= 458 then
                if _pc <= 443 then
                  if _pc <= 437 then
                    ctx.cancelled = nil
                    _pc = 449
                  else
                    v3 = k.Eggs.MagicBean > 0
                    _pc = 506
                  end
                else
                  if _pc <= 449 then
                    if os.clock() - now < 20 and Atlas.Services.RunService.Heartbeat:Wait() then
                      _pc = 276
                    else
                      _pc = 458
                    end
                  else
                    _u1_2[1][_u1_2[2]] = nil
                    if Atlas.TaskManager.task1 then
                      Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.sprouts
                    end
                    return true
                  end
                end
              else
                if _pc <= 481 then
                  if _pc <= 460 then
                    v3 = Atlas.Config.sprouts.plantday
                    v2 = not v3
                    if v3 then
                      _pc = 275
                    else
                      _pc = 159
                    end
                  else
                    if ctx.cancelled then
                      _pc = 74
                    else
                      _pc = 79
                    end
                  end
                else
                  if _pc <= 489 then
                    if ctx.cancelled or not p2.Parent or not Atlas.Services.RunService.Heartbeat:Wait() then
                      _pc = 481
                    else
                      _pc = 60
                    end
                  else
                    if v2 then
                      _pc = 460
                    else
                      _pc = 449
                    end
                  end
                end
              end
            else
              if _pc <= 503 then
                if _pc <= 501 then
                  if _pc <= 500 then
                    if v2 then
                      _pc = 163
                    else
                      _pc = 168
                    end
                  else
                    if v2 and Atlas.Services.Lighting.ClockTime > 5 then
                      _pc = 163
                    else
                      _pc = 449
                    end
                  end
                else
                  if _pc <= 502 then
                    if v2 then
                      _pc = 389
                    else
                      _pc = 449
                    end
                  else
                    if v2 then
                      _pc = 369
                    else
                      _pc = 449
                    end
                  end
                end
              else
                if _pc <= 505 then
                  if _pc <= 504 then
                    if v2 then
                      _pc = 146
                    else
                      _pc = 449
                    end
                  else
                    if v2 then
                      _pc = 337
                    else
                      _pc = 449
                    end
                  end
                else
                  if _pc <= 506 then
                    if v3 then
                      _pc = 198
                    else
                      _pc = 449
                    end
                  else
                    if v2 then
                      _pc = 401
                    else
                      _pc = 449
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.SetTaskContext, _openUpv(_uv, _R, 13), v6, _openUpv(_uv, _R, 281), Atlas.Features.IsMonsterReady)
  v10 = (function(_c1_1)
    return function(ctx)
      local k, v3, now, v8, v14, v16
      k, v3, now = pairs(Atlas.State.Trackers.sprout)
      v14 = 0
      for k in k, v3, now do
        v14 = v14 + 1
      end
      v8 = Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.Config.autofarm.field1
      v16 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
      if v16.Eggs.MagicBean and v16.Eggs.MagicBean > 0 then
        Atlas.UI.Console.status(nil, "Planting sprout in", Atlas.Config.autofarm.field1)
        Atlas.Movement.GetFieldAtPos(Atlas.Config.autofarm.field1)
        if not v8 then
          if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
            return true
          elseif (Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, Atlas.State.CurrentFieldPos)) and (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, Atlas.State.CurrentFieldPos, Atlas.Config.autofarm.field1)) then
            if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= Atlas.Config.autofarm.field1 then
              return true
            end
          else
            return true
          end
        end
        k = v16.PlayerActiveTimes["Magic Bean"]
        if k and os.time() - k < 5 then
          now = os.clock()
          while not (ctx.cancelled or not (os.clock() - now < 5) or not Atlas.Services.RunService.Heartbeat:Wait()) do
          end
          if ctx.cancelled then
            return true
          elseif v14 < _c1_1() then
            return true
          end
        end
        k = Atlas.Config.sprouts
        if type(k.amount) == "number" then
          k.amount = math.max(0, k.amount - 1)
        end
        if type(k.left) == "number" then
          k.left = math.max(0, k.left - 1)
        end
        Atlas.Utils.SaveConfig()
        if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.sproutsleft then
          Atlas.UI.Elements.farming.sproutsleft.Text = "Amount Left: " .. tostring(Atlas.Config.sprouts.left or 0)
        end
        Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Magic Bean" })
        v16.PlayerActiveTimes["Magic Bean"] = os.time()
        now = os.clock()
        while not (ctx.cancelled or not (_c1_1() <= v14 and os.clock() - now < 2)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if ctx.cancelled then
          return true
        elseif v14 < _c1_1() then
          return true
        else
          return
        end
      else
        return
      end
    end
  end)(v7)

  -- === Task: sprouts ===
  v147 = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(ctx)
      local v2, v4, v5, v6, v9, v10, v24, v25, v26
      v2 = Atlas.State.Trackers.sproutold
      if v2 then
        if v2[1].Parent then
          if v2 then
            return _R[281](ctx, v2[1], v2[2])
          end
        else
          Atlas.State.Trackers.sproutold = v10
        end
      end
      v24, v25, v26 = _c1_1(ctx)
      v2 = v24
      v4 = v25
      v5 = v26
      if ctx.cancelled then
        return true
      elseif v5 then
        Atlas.State.Trackers.sproutold = { v4, v5 }
        v6 = Atlas.Webhooks.stats
        v6["Total Sprouts"] = v6["Total Sprouts"] + 1
        Atlas.UI.Console.status(nil, "Farming", _c1_2[v5.Rarity], "Sprout in", v5.Field)
        return _R[281](ctx, v4, v5)
      else
        if Atlas.Config.sprouts.plant and (Atlas.Config.sprouts.amount and (Atlas.Config.sprouts.left > 0 and ((Atlas.Config.autofarm.field1 ~= "Stump Field" or not _c1_3("StumpSnail")) and (Atlas.Config.autofarm.field1 ~= "Coconut Field" or not _c1_3("CoconutCrab")) and (Atlas.Config.autofarm.field1 ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo)))) then
          if Atlas.Config.sprouts.plantday or Atlas.Config.sprouts.plantnight then
            if Atlas.Config.sprouts.plantnight then
              v4 = Atlas.Services.Lighting.ClockTime >= 19
              if not v4 then
                v4 = Atlas.Services.Lighting.ClockTime <= 5
                if not v4 then
                  if not (Atlas.Config.sprouts.plantday and Atlas.Services.Lighting.ClockTime < 19 and 5 < Atlas.Services.Lighting.ClockTime) then
                    if v2 then
                      return
                    else
                      Atlas.TaskManager.tasks.sprouts = v9
                      return
                    end
                  end
                end
              end
              return _c1_4(ctx)
            end
            if not (Atlas.Config.sprouts.plantday and Atlas.Services.Lighting.ClockTime < 19 and 5 < Atlas.Services.Lighting.ClockTime) then
              if v2 then
                return
              else
                Atlas.TaskManager.tasks.sprouts = v9
                return
              end
            end
          end
          return _c1_4(ctx)
        end
        if v2 then
          return
        else
          Atlas.TaskManager.tasks.sprouts = v9
          return
        end
      end
    end
  end)(_R[8], v6, Atlas.Features.IsMonsterReady, v10)
  Atlas.TaskManager:Add("sprouts", v147, _R[5], "sprouts")
  _closeUpv(_uv, _R, 13)
  _closeUpv(_uv, _R, 281)
  v7 = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
  }
  _R[8] = nil
  v9 = {}
  for _f_15, _f_16 in pairs(v7) do
    k = _f_15
    v = _f_16
    v9[v] = k
  end
  v10 = (function(_c1_1, _c1_2)
    return function(ctx)
      local k, v, v4, k2, v6_1, v7, v8, v9, v10, v11, v12, v13
      local v14, v15, v18, v31, v32
      local _forStack = {}
      local _pc = 376
      while _pc do
        if _pc <= 196 then
          if _pc <= 114 then
            if _pc <= 78 then
              if _pc <= 50 then
                if _pc <= 43 then
                  if _pc <= 41 then
                    if _pc <= 35 then
                      v.Field = Atlas.Movement.RawHelper(v.Position)
                      if v.Field then
                        _pc = 244
                      else
                        _pc = 54
                      end
                    else
                      if ctx.cancelled then
                        _pc = 43
                      else
                        _pc = 339
                      end
                    end
                  else
                    return true
                  end
                else
                  if _pc <= 44 then
                    k2 = v.rarity < (_c1_1[v13.rarity] or 1)
                    if k2 then
                      _pc = 166
                    else
                      _pc = 154
                    end
                  else
                    k2 = v13.fieldsbl[v.Field]
                    _pc = 378
                  end
                end
              else
                if _pc <= 60 then
                  if _pc <= 54 then
                    v9[k] = nil
                    v10 = true
                    _pc = 153
                  else
                    k2 = _c1_2("CoconutCrab")
                    _pc = 166
                  end
                else
                  if _pc <= 64 then
                    v7 = string.find(v6_1, "s", 1, true)
                    _pc = 335
                  else
                    if v6_1.Field then
                      _pc = 96
                    else
                      _pc = 118
                    end
                  end
                end
              end
            else
              if _pc <= 95 then
                if _pc <= 90 then
                  if _pc <= 88 then
                    if ctx.cancelled then
                      _pc = 95
                    else
                      _pc = 78
                    end
                  else
                    v10 = v8
                    _pc = 116
                  end
                else
                  if _pc <= 92 then
                    v[k2] = nil
                    v10 = true
                    _pc = 116
                  else
                    return true
                  end
                end
              else
                if _pc <= 106 then
                  if _pc <= 96 then
                    if not (Atlas.Player and Atlas.Player.HRP) then
                      _pc = 116
                    else
                      k = k2.X - Atlas.Player.HRP.Position.X
                      v4 = k2.Z - Atlas.Player.HRP.Position.Z
                      k = k * k + v4 * v4
                      v10 = true
                      if v11 then
                        _pc = 106
                      else
                        _pc = 110
                      end
                    end
                  else
                    v10 = true
                    v8 = true
                    if k < v15 then
                      _pc = 114
                    else
                      _pc = 90
                    end
                  end
                else
                  if _pc <= 110 then
                    v11 = k2
                    v15 = k
                    v12 = v6_1
                    _pc = 116
                  else
                    v11 = k2
                    v15 = k
                    v12 = v6_1
                    _pc = 116
                  end
                end
              end
            end
          else
            if _pc <= 163 then
              if _pc <= 153 then
                if _pc <= 129 then
                  if _pc <= 118 then
                    if _pc <= 116 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v6_1 = _gv1
                        _pc = 88
                      else
                        _pc = 129
                      end
                    else
                      v6_1.Field = Atlas.Movement.RawHelper(k2)
                      if v6_1.Field then
                        _pc = 96
                      else
                        _pc = 92
                      end
                    end
                  else
                    return v10, v11, v12, true
                  end
                else
                  if _pc <= 148 then
                    v = Atlas.State.Trackers.puffshroomspore
                    do local _i, _s, _c = pairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 116
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 41
                    else
                      _pc = 240
                    end
                  end
                end
              else
                if _pc <= 157 then
                  if _pc <= 154 then
                    k2 = v.Field == "Stump Field"
                    if k2 then
                      _pc = 163
                    else
                      _pc = 246
                    end
                  else
                    if v.Field then
                      _pc = 244
                    else
                      _pc = 35
                    end
                  end
                else
                  if _pc <= 162 then
                    return v10, v11, v12
                  else
                    k2 = _c1_2("StumpSnail")
                    _pc = 377
                  end
                end
              end
            else
              if _pc <= 178 then
                if _pc <= 173 then
                  if _pc <= 166 then
                    v10 = true
                    if k2 then
                      _pc = 153
                    else
                      _pc = 249
                    end
                  else
                    v31, v32 = string.match(v6_1, "(%d+):(%d+)")
                    k2 = v31
                    v7 = v32
                    _pc = 175
                  end
                else
                  if _pc <= 175 then
                    v18 = 0
                    if k2 then
                      _pc = 184
                    else
                      _pc = 183
                    end
                  else
                    v18 = v18 + tonumber(v7)
                    _pc = 190
                  end
                end
              else
                if _pc <= 184 then
                  if _pc <= 183 then
                    if v7 then
                      _pc = 178
                    else
                      _pc = 190
                    end
                  else
                    v18 = 0 + tonumber(k2) * 60
                    if v7 then
                      _pc = 178
                    else
                      _pc = 190
                    end
                  end
                else
                  if _pc <= 190 then
                    v10 = true
                    if v18 < v13.mintime then
                      _pc = 153
                    else
                      _pc = 229
                    end
                  else
                    v7 = string.match(v6_1, "%d+")
                    k2 = nil
                    _pc = 175
                  end
                end
              end
            end
          end
        else
          if _pc <= 283 then
            if _pc <= 257 then
              if _pc <= 244 then
                if _pc <= 229 then
                  if _pc <= 223 then
                    if _pc <= 207 then
                      if k2 ~= 1 then
                        _pc = 196
                      else
                        _pc = 173
                      end
                    else
                      v10 = true
                      if v.level < v13.min then
                        _pc = 153
                      else
                        _pc = 157
                      end
                    end
                  else
                    v10 = true
                    if v13.max < v.level then
                      _pc = 153
                    else
                      _pc = 223
                    end
                  end
                else
                  if _pc <= 240 then
                    table.remove(_forStack)
                    if v11 then
                      _pc = 162
                    else
                      _pc = 148
                    end
                  else
                    k2 = v13.fieldsbl
                    if k2 then
                      _pc = 50
                    else
                      _pc = 44
                    end
                  end
                end
              else
                if _pc <= 249 then
                  if _pc <= 246 then
                    k2 = v.Field == "Coconut Field"
                    if k2 then
                      _pc = 60
                    else
                      _pc = 166
                    end
                  else
                    if v.Field ~= "Mountain Top Field" then
                      _pc = 266
                    else
                      _pc = 264
                    end
                  end
                else
                  if _pc <= 252 then
                    v6_1 = Atlas.State.Quests.tasks.puffshrooms == v.Field
                    _pc = 379
                  else
                    v6_1 = v13.priorityfields
                    if v6_1 then
                      _pc = 259
                    else
                      _pc = 274
                    end
                  end
                end
              end
            else
              if _pc <= 274 then
                if _pc <= 264 then
                  if _pc <= 259 then
                    v6_1 = v13.priorityfields[v.Field]
                    _pc = 274
                  else
                    v10 = true
                    if Atlas.State.Trackers.mondo then
                      _pc = 153
                    else
                      _pc = 266
                    end
                  end
                else
                  if _pc <= 266 then
                    if not (Atlas.Player and Atlas.Player.HRP and v and v.Position) then
                      _pc = 153
                    else
                      k2 = v.Position.X - Atlas.Player.HRP.Position.X
                      v6_1 = v.Position.Z - Atlas.Player.HRP.Position.Z
                      k2 = k2 * k2 + v6_1 * v6_1
                      v6_1 = Atlas.Config.autoquest.enabled
                      if v6_1 then
                        _pc = 252
                      else
                        _pc = 257
                      end
                    end
                  else
                    v7 = not v11
                    if v11 then
                      _pc = 292
                    else
                      _pc = 279
                    end
                  end
                end
              else
                if _pc <= 280 then
                  if _pc <= 279 then
                    if v7 then
                      _pc = 305
                    else
                      _pc = 296
                    end
                  else
                    if v7 then
                      _pc = 305
                    else
                      _pc = 281
                    end
                  end
                else
                  if _pc <= 281 then
                    v7 = v13.highlvlpriority
                    if v7 then
                      _pc = 283
                    else
                      _pc = 305
                    end
                  else
                    v7 = k2 < v15
                    _pc = 305
                  end
                end
              end
            end
          else
            if _pc <= 309 then
              if _pc <= 296 then
                if _pc <= 290 then
                  if _pc <= 286 then
                    v7 = v.level > v12.level
                    if v7 then
                      _pc = 305
                    else
                      _pc = 301
                    end
                  else
                    v7 = k2 < v15
                    _pc = 380
                  end
                else
                  if _pc <= 292 then
                    v7 = v.rarity > v12.rarity
                    if v7 then
                      _pc = 305
                    else
                      _pc = 296
                    end
                  else
                    v7 = not v14
                    if v14 then
                      _pc = 305
                    else
                      _pc = 298
                    end
                  end
                end
              else
                if _pc <= 301 then
                  if _pc <= 298 then
                    v8 = v13.highlvlpriority
                    v7 = not v8
                    if v8 then
                      _pc = 280
                    else
                      _pc = 286
                    end
                  else
                    v7 = v.level == v12.level
                    if v7 then
                      _pc = 290
                    else
                      _pc = 281
                    end
                  end
                else
                  if _pc <= 305 then
                    v10 = true
                    v8 = true
                    if v7 then
                      _pc = 309
                    else
                      _pc = 312
                    end
                  else
                    v11 = k
                    v12 = v
                    v14 = v6_1
                    v15 = k2
                    _pc = 153
                  end
                end
              end
            else
              if _pc <= 376 then
                if _pc <= 335 then
                  if _pc <= 312 then
                    v10 = v8
                    _pc = 153
                  else
                    v18 = 0
                    if v7 then
                      _pc = 207
                    else
                      _pc = 190
                    end
                  end
                else
                  if _pc <= 339 then
                    if not k or not k.Parent or type(v) ~= "table" or not v.timeleft then
                      v9[k] = nil
                      _pc = 153
                    else
                      local okPt, pText = pcall(function() return v.timeleft.Text end)
                      if not okPt or type(pText) ~= "string" then
                        v9[k] = nil
                        _pc = 153
                      else
                        v6_1 = pText
                        v31, v32 = string.gsub(v6_1, ":", "")
                        k2 = v32
                        v7 = k2 > 0
                        if v7 then
                          _pc = 335
                        else
                          _pc = 64
                        end
                      end
                    end
                  else
                    v9 = Atlas.State.Trackers.puffshroom
                    v13 = Atlas.Config.puffshrooms
                    k, v, v4 = pairs(v9)
                    v10 = nil
                    v11 = nil
                    v12 = nil
                    v14 = nil
                    v15 = nil
                    table.insert(_forStack, _prepGenIter(k, v, v4))
                    _pc = 153
                  end
                end
              else
                if _pc <= 378 then
                  if _pc <= 377 then
                    if k2 then
                      _pc = 166
                    else
                      _pc = 246
                    end
                  else
                    if k2 then
                      _pc = 166
                    else
                      _pc = 44
                    end
                  end
                else
                  if _pc <= 379 then
                    if v6_1 then
                      _pc = 274
                    else
                      _pc = 257
                    end
                  else
                    if v7 then
                      _pc = 305
                    else
                      _pc = 281
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v7, Atlas.Features.IsMonsterReady)
  Atlas.State.Timers.puffshrooms = (function(_c1_1, _u1_2)
    return function()
      local happenings, puffshrooms, v15, v20, v2
      v20 = Atlas.Config.puffshrooms.enabled
      if not v20 then
        v20 = Atlas.Config.autoquest.puffshrooms
        if not v20 then
          Atlas.ConnectionManager:Cancel("puffshrooms")
          Atlas.ConnectionManager:Cancel("puffshrooms2")
          Atlas.State.Trackers.puffshroom = {}
          Atlas.State.Trackers.puffold = nil
          Atlas.TaskManager:Cancel("puffshrooms", v20, Atlas.TaskManager.task1, "cancelled", true)
          return
        end
      end
      if Atlas.ConnectionManager:Get("puffshrooms") then
        if not v20 then
          Atlas.ConnectionManager:Cancel("puffshrooms")
          Atlas.ConnectionManager:Cancel("puffshrooms2")
          Atlas.State.Trackers.puffshroom = {}
        end
        Atlas.State.Trackers.puffold = nil
        Atlas.TaskManager:Cancel("puffshrooms", v20, Atlas.TaskManager.task1, "cancelled", true)
        return
      else
        happenings = workspace:FindFirstChild("Happenings")
        if happenings then
          puffshrooms = happenings:FindFirstChild("Puffshrooms")
          if not puffshrooms then
            return
          else
            v15 = function(p1)
              local k, v, text, v6, v7, v8, puffballTop, attachment, gui, nameRow, puffballStem, bar
              local v28, v29, v30, text2
              local _forStack = {}
              local _pc = 209
              while _pc do
                if _pc <= 123 then
                  if _pc <= 70 then
                    if _pc <= 41 then
                      if _pc <= 6 then
                        if _pc <= 3 then
                          if _pc <= 1 then
                            v = v[v30]
                            if v then
                              _pc = 151
                            else
                              _pc = 141
                            end
                          else
                            v6 = nil
                            _pc = 4
                          end
                        else
                          if _pc <= 4 then
                            local _lf = _forStack[#_forStack]
                            local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                            if _gv0 ~= nil then
                              _lf.ctrl = _gv0
                              k = _gv0
                              v = _gv1
                              _pc = 172
                            else
                              _pc = 187
                            end
                          else
                            v6 = 0
                            if string.find(text, "s", 1, true) then
                              _pc = 110
                            else
                              _pc = 103
                            end
                          end
                        end
                      else
                        if _pc <= 19 then
                          if _pc <= 14 then
                            if (Atlas.TaskManager.task1.name ~= "puffshrooms" or not Atlas.State.Trackers.puffold) and Atlas.TaskManager.priority.puffshrooms < Atlas.TaskManager.task1.priority then
                              _pc = 19
                            else
                              _pc = 99
                            end
                          else
                            Atlas.TaskManager.context.cancelled = true
                            return
                          end
                        else
                          if v ~= 1 then
                            _pc = 110
                          else
                            _pc = 66
                          end
                        end
                      end
                    else
                      if _pc <= 52 then
                        if _pc <= 47 then
                          if _pc <= 45 then
                            v6 = 0
                            if k then
                              _pc = 118
                            else
                              _pc = 109
                            end
                          else
                            if Atlas.State.Trackers.puffold and Atlas.State.Trackers.puffold[2].rarity < v then
                              _pc = 123
                            else
                              _pc = 63
                            end
                          end
                        else
                          v6 = v6 + tonumber(v)
                          _pc = 103
                        end
                      else
                        if _pc <= 66 then
                          if _pc <= 63 then
                            return
                          else
                            v28, v29 = string.match(text, "(%d+):(%d+)")
                            k = v28
                            v = v29
                            _pc = 45
                          end
                        else
                          return
                        end
                      end
                    end
                  else
                    if _pc <= 93 then
                      if _pc <= 83 then
                        if _pc <= 72 then
                          if _pc <= 71 then
                            return
                          else
                            Atlas.TaskManager.context.cancelled = true
                            _pc = 63
                          end
                        else
                          if _pc <= 77 then
                            v8.Field = Atlas.Movement.RawHelper(puffballStem.Position)
                            if v8.Field then
                              _pc = 72
                            else
                              _pc = 83
                            end
                          else
                            Atlas.State.Trackers.puffshroom[p1] = nil
                            return
                          end
                        end
                      else
                        if _pc <= 92 then
                          if _pc <= 86 then
                            if Atlas.Config.puffshrooms.max < v7 then
                              _pc = 71
                            else
                              _pc = 93
                            end
                          else
                            return
                          end
                        else
                          if v7 < Atlas.Config.puffshrooms.min then
                            _pc = 92
                          else
                            _pc = 77
                          end
                        end
                      end
                    else
                      if _pc <= 109 then
                        if _pc <= 103 then
                          if _pc <= 99 then
                            if Atlas.TaskManager.task1.name ~= "puffshrooms" then
                              _pc = 201
                            else
                              _pc = 47
                            end
                          else
                            if v6 < Atlas.Config.puffshrooms.mintime then
                              _pc = 70
                            else
                              _pc = 86
                            end
                          end
                        else
                          if v then
                            _pc = 52
                          else
                            _pc = 103
                          end
                        end
                      else
                        if _pc <= 118 then
                          if _pc <= 110 then
                            v = string.match(text, "%d+")
                            k = nil
                            _pc = 45
                          else
                            v6 = 0 + tonumber(k) * 60
                            if v then
                              _pc = 52
                            else
                              _pc = 103
                            end
                          end
                        else
                          text = v6.Text
                          v28, v29 = string.gsub(text, ":", "")
                          v = v29
                          if 0 < v then
                            _pc = 41
                          else
                            _pc = 6
                          end
                        end
                      end
                    end
                  end
                else
                  if _pc <= 187 then
                    if _pc <= 159 then
                      if _pc <= 144 then
                        if _pc <= 141 then
                          if _pc <= 134 then
                            v6 = bar:WaitForChild("NumberLabel", 2)
                            if v6 then
                              _pc = 175
                            else
                              _pc = 159
                            end
                          else
                            v = 1
                            _pc = 151
                          end
                        else
                          if _pc <= 143 then
                            return
                          else
                            bar = v:WaitForChild("Bar", 2)
                            if bar then
                              _pc = 134
                            else
                              _pc = 143
                            end
                          end
                        end
                      else
                        if _pc <= 151 then
                          if _pc <= 150 then
                            return
                          else
                            v7 = tonumber(string.match(text2, "Lvl (%d+)"))
                            if v7 then
                              _pc = 160
                            else
                              _pc = 185
                            end
                          end
                        else
                          return
                        end
                      end
                    else
                      if _pc <= 175 then
                        if _pc <= 172 then
                          if _pc <= 160 then
                            if not p1 or not p1.Parent or not puffballStem or not puffballStem.Parent or not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom) then
                              return
                            end
                            v8 = { Position = puffballStem.Position, timeleft = v6, rarity = v, level = v7 }
                            Atlas.State.Trackers.puffshroom[p1] = v8
                            if Atlas.TaskManager then Atlas.TaskManager.tasks.puffshrooms = true end
                            if _u1_2[1][_u1_2[2]] or not (Atlas.TaskManager and Atlas.TaskManager.task1) then
                              _pc = 201
                            else
                              _pc = 14
                            end
                          else
                            if v.Name ~= "BarRow" then
                              _pc = 3
                            else
                              _pc = 144
                            end
                          end
                        else
                          local fillBar = bar and bar:FindFirstChild("FillBar")
                          if not fillBar or fillBar.BackgroundColor3 ~= Color3.new(0.615686297416687, 0.4470588266849518, 0.2862745225429535) then
                            _pc = 3
                          else
                            _pc = 187
                          end
                        end
                      else
                        if _pc <= 185 then
                          if _pc <= 179 then
                            v30 = "Common"
                            _pc = 1
                          else
                            v7 = 1
                            _pc = 160
                          end
                        else
                          table.remove(_forStack)
                          if v6 then
                            _pc = 192
                          else
                            _pc = 150
                          end
                        end
                      end
                    end
                  else
                    if _pc <= 223 then
                      if _pc <= 209 then
                        if _pc <= 201 then
                          if _pc <= 192 then
                            local nl = nameRow and nameRow:FindFirstChild("TextLabel")
                            if not nl then
                              return
                            end
                            text2 = nl.Text
                            v = _c1_1
                            v30 = string.match(text2, "(%a*)%s+Puffshroom")
                            if v30 then
                              _pc = 1
                            else
                              _pc = 179
                            end
                          else
                            return
                          end
                        else
                          if _pc <= 202 then
                            v6 = table.pack(gui:GetChildren())
                            do local _i, _s, _c = pairs(table.unpack(v6, 1, v6.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                            _pc = 3
                          else
                            puffballTop = p1:WaitForChild("Puffball Top", 2)
                            if puffballTop then
                              _pc = 225
                            else
                              _pc = 216
                            end
                          end
                        end
                      else
                        if _pc <= 217 then
                          if _pc <= 216 then
                            return
                          else
                            nameRow = gui:WaitForChild("NameRow", 2)
                            if nameRow then
                              _pc = 238
                            else
                              _pc = 237
                            end
                          end
                        else
                          return
                        end
                      end
                    else
                      if _pc <= 231 then
                        if _pc <= 225 then
                          if _pc <= 224 then
                            return
                          else
                            attachment = puffballTop:WaitForChild("Attachment", 2)
                            if attachment then
                              _pc = 231
                            else
                              _pc = 244
                            end
                          end
                        else
                          gui = attachment:WaitForChild("Gui", 2)
                          if gui then
                            _pc = 217
                          else
                            _pc = 224
                          end
                        end
                      else
                        if _pc <= 238 then
                          if _pc <= 237 then
                            return
                          else
                            puffballStem = p1:WaitForChild("Puffball Stem", 2)
                            if puffballStem then
                              _pc = 202
                            else
                              _pc = 223
                            end
                          end
                        else
                          return
                        end
                      end
                    end
                  end
                end
              end
            end
            Atlas.ConnectionManager:Add("puffshrooms", puffshrooms.ChildAdded:Connect(v15))
            v15 = function(D)
              local S = D
              if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom then
                Atlas.State.Trackers.puffshroom[S] = nil
              end
            end
            Atlas.ConnectionManager:Add("puffshrooms2", puffshrooms.ChildRemoved:Connect(v15))
            v15 = function()
              local i, item, v8, v9, gui, nameRow, puffballStem, bar, v14, v16, text, v20
              local _forStack = {}
              local _pc = 7
              while _pc do
                if _pc <= 63 then
                  if _pc <= 32 then
                    if _pc <= 19 then
                      if _pc <= 7 then
                        if _pc <= 1 then
                          nameRow = gui:WaitForChild("NameRow", 2)
                          if nameRow then
                            _pc = 32
                          else
                            _pc = 19
                          end
                        else
                          v9 = table.pack(puffshrooms:GetChildren())
                          do local _i, _s, _c = ipairs(table.unpack(v9, 1, v9.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 19
                        end
                      else
                        if _pc <= 16 then
                          if Atlas.State.Trackers then
                            _pc = 99
                          else
                            _pc = 83
                          end
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i = _gv0
                            item = _gv1
                            _pc = 26
                          else
                            _pc = 38
                          end
                        end
                      end
                    else
                      if _pc <= 26 then
                        if _pc <= 20 then
                          v14 = table.pack(gui:GetChildren())
                          do local _i, _s, _c = pairs(table.unpack(v14, 1, v14.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 77
                        else
                          v8 = item:WaitForChild("Puffball Top", 2)
                          if v8 then
                            _pc = 39
                          else
                            _pc = 19
                          end
                        end
                      else
                        puffballStem = item:WaitForChild("Puffball Stem", 2)
                        if puffballStem then
                          _pc = 20
                        else
                          _pc = 19
                        end
                      end
                    end
                  else
                    if _pc <= 45 then
                      if _pc <= 39 then
                        if _pc <= 38 then
                          return
                        else
                          v9 = v8:WaitForChild("Attachment", 2)
                          if v9 then
                            _pc = 71
                          else
                            _pc = 19
                          end
                        end
                      else
                        local fillBar = bar and bar:FindFirstChild("FillBar")
                        if not fillBar or fillBar.BackgroundColor3 ~= Color3.new(0.615686297416687, 0.4470588266849518, 0.2862745225429535) then
                          _pc = 77
                        else
                          _pc = 63
                        end
                      end
                    else
                      if _pc <= 56 then
                        if _pc <= 49 then
                          bar = v9:WaitForChild("Bar", 2)
                          v20 = nil
                          if bar then
                            _pc = 56
                          else
                            _pc = 65
                          end
                        else
                          v14 = bar:WaitForChild("NumberLabel", 2)
                          v20 = nil
                          if v14 then
                            _pc = 45
                          else
                            _pc = 65
                          end
                        end
                      else
                        v20 = v14
                        _pc = 65
                      end
                    end
                  end
                else
                  if _pc <= 81 then
                    if _pc <= 77 then
                      if _pc <= 67 then
                        if _pc <= 65 then
                          table.remove(_forStack)
                          if v20 then
                            _pc = 16
                          else
                            _pc = 19
                          end
                        else
                          if v9.Name ~= "BarRow" then
                            _pc = 77
                          else
                            _pc = 49
                          end
                        end
                      else
                        if _pc <= 71 then
                          gui = v9:WaitForChild("Gui", 2)
                          if gui then
                            _pc = 1
                          else
                            _pc = 19
                          end
                        else
                          v20 = nil
                          _pc = 78
                        end
                      end
                    else
                      if _pc <= 79 then
                        if _pc <= 78 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v8 = _gv0
                            v9 = _gv1
                            _pc = 67
                          else
                            _pc = 65
                          end
                        else
                          v9 = v9[v16]
                          if v9 then
                            _pc = 87
                          else
                            _pc = 86
                          end
                        end
                      else
                        v8 = 1
                        _pc = 108
                      end
                    end
                  else
                    if _pc <= 86 then
                      if _pc <= 84 then
                        if _pc <= 83 then
                          return
                        else
                          v16 = "Common"
                          _pc = 79
                        end
                      else
                        v9 = 1
                        _pc = 87
                      end
                    else
                      if _pc <= 99 then
                        if _pc <= 87 then
                          v8 = tonumber(string.match(text, "Lvl (%d+)"))
                          if v8 then
                            _pc = 108
                          else
                            _pc = 81
                          end
                        else
                          local nl = nameRow and nameRow:FindFirstChild("TextLabel")
                          if not nl then
                            _pc = 19
                          else
                            text = nl.Text
                            v9 = _c1_1
                            v16 = string.match(text, "(%a*)%s+Puffshroom")
                            if v16 then
                              _pc = 79
                            else
                              _pc = 84
                            end
                          end
                        end
                      else
                        if item and item.Parent and puffballStem and puffballStem.Parent and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom then
                          Atlas.State.Trackers.puffshroom[item] = { Position = puffballStem.Position, timeleft = v20, rarity = v9, level = v8 }
                          if Atlas.TaskManager then
                            Atlas.TaskManager:Cancel("puffshrooms", true, Atlas.TaskManager.task1, "cancelled", true)
                          end
                        end
                        _pc = 19
                      end
                    end
                  end
                end
              end
            end
            Atlas.ThreadManager:Add("puffshrooms", v15)
            Atlas.State.Trackers.puffold = nil
            Atlas.TaskManager:Cancel("puffshrooms", v20, Atlas.TaskManager.task1, "cancelled", true)
            return
          end
        else
          return
        end
      end
    end
  end)(v7, _openUpv(_uv, _R, 8))
  v12 = (function(_c1_1, _c1_2, _c1_3, _u1_4)
    return function(ctx, p2, target)
      local v11, now, now2, v16
      local _forStack = {}
      local _pc = 2
      while _pc do
        if _pc <= 204 then
          if _pc <= 164 then
            if _pc <= 91 then
              if _pc <= 39 then
                if _pc <= 2 then
                  Atlas.UI.Console.status(v16, "Farming lvl", target.level, string.lower(_c1_1[target.rarity] or "unknown"), "puffshroom in", target.Field)
                  if target.Field ~= Atlas.State.CurrentField then
                    _pc = 358
                  else
                    _pc = 340
                  end
                else
                  return true
                end
              else
                if _pc <= 83 then
                  if not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= target.Field then
                    _pc = 91
                  else
                    _pc = 175
                  end
                else
                  return true
                end
              end
            else
              if _pc <= 152 then
                if _pc <= 125 then
                  if (Atlas.Config.vars.movement ~= "Tween" or Atlas.Movement.TweenTo(ctx, target.Position - Vector3.new(0, 4, 0))) and (Atlas.Config.vars.movement == "Tween" or Atlas.Movement.FindPath(ctx, target.Position, target.Field)) then
                    _pc = 83
                  else
                    _pc = 39
                  end
                else
                  local _hive = Atlas.Player and Atlas.Player.Hive
                  if Atlas.Features.ConvertPollen(ctx, true, _hive and _hive.Phase and _hive.Phase.Value ~= "Idle") or (Atlas.Player and Atlas.Player.HRP and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == target.Field) then
                    _pc = 175
                  else
                    _pc = 125
                  end
                end
              else
                return true
              end
            end
          else
            if _pc <= 184 then
              if _pc <= 170 then
                if _pc <= 165 then
                  if ctx.cancelled or not p2.Parent or not Atlas.Services.RunService.Heartbeat:Wait() then
                    _pc = 170
                  else
                    _pc = 184
                  end
                else
                  _u1_4[1][_u1_4[2]] = true
                  now = os.clock()
                  now2 = nil
                  v11 = {
                    origin = target.Position,
                    range = 25,
                    loot = true,
                    loot2 = true,
                    ignoreprio = true,
                  }
                  _pc = 195
                end
              else
                if _pc <= 175 then
                  v11 = { onesprinkler = true, origin = target.Position, range = 25 }
                  _pc = 165
                else
                  _c1_3("puffshrooms", v11)
                  _pc = 165
                end
              end
            else
              if _pc <= 198 then
                if _pc <= 195 then
                  if ctx.cancelled or not (os.clock() - now < 4) or not Atlas.Services.RunService.Heartbeat:Wait() then
                    _pc = 233
                  else
                    _pc = 204
                  end
                else
                  now2 = os.clock()
                  if now2 then
                    _pc = 210
                  else
                    _pc = 195
                  end
                end
              else
                if _c1_3("puffshrooms", v11) then
                  _pc = 198
                else
                  _pc = 221
                end
              end
            end
          end
        else
          if _pc <= 271 then
            if _pc <= 233 then
              if _pc <= 221 then
                if _pc <= 210 then
                  if 0.25 < os.clock() - now2 then
                    _pc = 233
                  else
                    _pc = 195
                  end
                else
                  if now2 then
                    _pc = 210
                  else
                    _pc = 195
                  end
                end
              else
                if _pc <= 224 then
                  _u1_4[1][_u1_4[2]] = nil
                  return true
                else
                  if ctx.cancelled then
                    _pc = 224
                  else
                    _pc = 289
                  end
                end
              end
            else
              if _pc <= 258 then
                if _pc <= 238 then
                  now2 = target
                  _pc = 280
                else
                  if now2 and type(now2.fn) == "function" then
                    Atlas.TaskManager.context.cancelled2 = nil
                    Atlas.TaskManager.task2 = now2
                    local okP2, resP2 = pcall(now2.fn, Atlas.TaskManager.context, true)
                    p2 = okP2 and resP2 or nil
                    Atlas.TaskManager.task2 = nil
                  else
                    p2 = nil
                  end
                  if p2 then
                    _pc = 271
                  else
                    _pc = 224
                  end
                end
              else
                if ctx.cancelled or not (os.clock() - now < 4 and Atlas.Services.RunService.Heartbeat:Wait()) then
                  _pc = 224
                else
                  _pc = 258
                end
              end
            end
          else
            if _pc <= 300 then
              if _pc <= 280 then
                if _pc <= 277 then
                  if target.name ~= "prioritytoken" then
                    _pc = 300
                  else
                    _pc = 238
                  end
                else
                  table.remove(_forStack)
                  _pc = 271
                end
              else
                if _pc <= 289 then
                  now = os.clock()
                  do local _i, _s, _c = ipairs(Atlas.TaskManager.fallback); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 300
                else
                  now2 = nil
                  _pc = 301
                end
              end
            else
              if _pc <= 340 then
                if _pc <= 301 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    p2 = _gv0
                    target = _gv1
                    _pc = 277
                  else
                    _pc = 280
                  end
                else
                  if Atlas.Player and Atlas.Player.HRP and ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
                    _pc = 164
                  else
                    _pc = 152
                  end
                end
              else
                Atlas.Movement.GetFieldAtPos(target.Field, true)
                _pc = 340
              end
            end
          end
        end
      end
    end
  end)(v9, Atlas.Player.Hive, Atlas.Features.SetTaskContext, _openUpv(_uv, _R, 8))

  -- === Task: puffshrooms ===
  v147 = (function(_c1_1, _c1_2)
    return function(ctx)
      local i, item, v3, v5, v8, v14, v15, v16, v17
      i = Atlas.State.Trackers.puffold
      if i then
        if i[1].Parent then
          if i then
            return _c1_1(ctx, i[1], i[2])
          end
        else
          Atlas.State.Trackers.puffold = nil
        end
      end
      local quests = Atlas.State and Atlas.State.Quests
      local qTasks = quests and quests.tasks
      if Atlas.Config.autoquest.enabled and quests and 0.25 < os.clock() - (quests.lastcheck or 0) then
        quests:Refresh()
      end
      if not (Atlas.Config.puffshrooms.enabled or (Atlas.Config.autoquest.enabled and qTasks and qTasks.puffshrooms)) then
        if Atlas.Config.autoquest.enabled and quests and type(quests.puffshrooms) == "table" and qTasks then
          for i, item in ipairs(quests.puffshrooms) do
            v8 = item.Field or true
            qTasks.puffshrooms = v8
          end
        end
        if not (Atlas.Config.autoquest.enabled and qTasks and qTasks.puffshrooms) then
          return
        end
      end
      if Atlas.Config.puffshrooms.maintain and not (qTasks and qTasks.puffshrooms) then
        i, item = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Puffshroom Blessing")
        if i and not (item ~= 100 or not (os.time() - i < 7500)) then
          Atlas.TaskManager.tasks.puffshrooms = nil
          return
        end
      end
      v14, v15, v16, v17 = _c1_2(ctx)
      i = v14
      item = v15
      v3 = v16
      if ctx.cancelled then
        return true
      else
        if v3 then
          if v17 then
            if v3 then
              Atlas.Movement.GetFieldAtPos(v3.Field, true)
              return "farm"
            end
          else
            Atlas.State.Trackers.puffold = { item, v3 }
            return _c1_1(ctx, item, v3)
          end
        end
        if i then
          return
        else
          Atlas.TaskManager.tasks.puffshrooms = nil
          return
        end
      end
    end
  end)(v12, v10)
  Atlas.TaskManager:Add("puffshrooms", v147, nil, "puffshrooms")
  _closeUpv(_uv, _R, 8)

  -- === Task: interrupt ===
  task_Interrupt = function(p1)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp or Atlas.Movement.RawHelper(hrp.Position) ~= Atlas.State.CurrentField then
      return
    end
    local v6 = Atlas.Config.autofarm
    if v6.scorching and ((Atlas.State.Trackers.scorching and 26 <= Atlas.State.Trackers.scorching) or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")) or v6.pop and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura") or v6.gummy and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura") then
      if Atlas.State.CurrentField and Atlas.State.CurrentFieldPos and ((hrp.Position - Atlas.State.CurrentFieldPos)).magnitude < 200 then
        p1.passive = true
        return
      end
      local sp = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
      if sp and sp.Value and ((hrp.Position - sp.Value.Position)).magnitude < 50 then
        p1.passive = true
        return
      end
    end
    if not Atlas.Config.toys.interrupt then
      p1.nointerrupt = true
    end
  end
  Atlas.TaskManager:Add("interrupt", task_Interrupt)
  return
end

function M.registerFieldModes(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v147

  -- === Task: combococonutfield ===
  v147 = (function(_c1_1)
    return function(ctx)
      local k, v, v3, pos, k2, v12, v13, v15, v16, found
      local _forStack = {}
      local _pc = 56
      while _pc do
        if _pc <= 91 then
          if _pc <= 56 then
            if _pc <= 31 then
              if _pc <= 23 then
                if _pc <= 7 then
                  if found then
                    _pc = 31
                  else
                    _pc = 44
                  end
                else
                  v12[k] = nil
                  _pc = 166
                end
              else
                if _pc <= 25 then
                  v.Field = Atlas.Movement.RawHelper(k)
                  if v.Field then
                    _pc = 123
                  else
                    _pc = 23
                  end
                else
                  return
                end
              end
            else
              if _pc <= 44 then
                if _pc <= 32 then
                  return true
                else
                  Atlas.TaskManager.tasks.combococonutfield = nil
                  return
                end
              else
                if _pc <= 49 then
                  if v.Field then
                    _pc = 123
                  else
                    _pc = 25
                  end
                else
                  v12 = Atlas.State.Trackers.combococonut
                  k, v, v3 = pairs(v12)
                  v15 = nil
                  v16 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v3))
                  _pc = 166
                end
              end
            end
          else
            if _pc <= 84 then
              if _pc <= 79 then
                if _pc <= 75 then
                  pos = not _c1_1("CoconutCrab")
                  _pc = 168
                else
                  table.remove(_forStack)
                  _pc = 166
                end
              else
                if _pc <= 82 then
                  v15 = k2
                  v16 = pos
                  _pc = 122
                else
                  if pos < v16 then
                    _pc = 85
                  else
                    _pc = 122
                  end
                end
              end
            else
              if _pc <= 89 then
                if _pc <= 85 then
                  v15 = k2
                  v16 = pos
                  _pc = 122
                else
                  pos = k2 ~= "Coconut Field"
                  if pos then
                    _pc = 91
                  else
                    _pc = 75
                  end
                end
              else
                pos = k2 ~= "Mountain Top Field"
                if pos or not Atlas.State.Trackers.mondo then
                  _pc = 94
                else
                  _pc = 122
                end
              end
            end
          end
        else
          if _pc <= 135 then
            if _pc <= 114 then
              if _pc <= 109 then
                if _pc <= 94 then
                  local fz = workspace:FindFirstChild("FlowerZones")
                  local zone = fz and fz:FindFirstChild(k2)
                  local hrp = Atlas.Player and Atlas.Player.HRP
                  if not (zone and hrp) then
                    _pc = 122
                  else
                    pos = zone.Position
                    v13 = pos.X - hrp.Position.X
                    pos = pos.Z - hrp.Position.Z
                    pos = v13 * v13 + pos * pos
                    if v15 then
                      _pc = 84
                    else
                      _pc = 82
                    end
                  end
                else
                  pos = k2 ~= "Stump Field"
                  if pos then
                    _pc = 89
                  else
                    _pc = 114
                  end
                end
              else
                if _pc <= 111 then
                  pos = k2 ~= v.Field
                  if pos then
                    _pc = 109
                  else
                    _pc = 122
                  end
                else
                  pos = not _c1_1("StumpSnail")
                  _pc = 169
                end
              end
            else
              if _pc <= 123 then
                if _pc <= 122 then
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    found = true
                    _pc = 111
                  else
                    _pc = 79
                  end
                else
                  do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 122
                end
              else
                if ctx.cancelled then
                  _pc = 32
                else
                  _pc = 49
                end
              end
            end
          else
            if _pc <= 166 then
              if _pc <= 143 then
                if _pc <= 137 then
                  if v15 ~= Atlas.State.CurrentField then
                    _pc = 143
                  else
                    _pc = 151
                  end
                else
                  Atlas.Movement.GetFieldAtPos(v15)
                  _pc = 151
                end
              else
                if _pc <= 151 then
                  ctx.combofield = true
                  return "farm"
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 135
                  else
                    _pc = 167
                  end
                end
              end
            else
              if _pc <= 168 then
                if _pc <= 167 then
                  table.remove(_forStack)
                  if v15 then
                    _pc = 137
                  else
                    _pc = 7
                  end
                else
                  if pos then
                    _pc = 91
                  else
                    _pc = 122
                  end
                end
              else
                if pos then
                  _pc = 89
                else
                  _pc = 122
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.TaskManager:Add("combococonutfield", v147, _R[5], "combococonutfield")

  -- === Task: follow ===
  v147 = function(p1)
    local v2, v31
    if not (Atlas.State.Gates.followfield and Atlas.State.Gates.following) then
      local followTarget = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.follow
      v31 = (type(followTarget) == "string" and followTarget ~= "") and workspace:FindFirstChild(followTarget) or nil
      local _followHrp = v31 and v31:FindFirstChild("HumanoidRootPart")
      if _followHrp then
        v2 = Atlas.Movement.RawHelper(_followHrp.Position)
        if v2 and v2 ~= Atlas.State.Gates.followfield then
          if Atlas.Config.misc.followfieldsbl then
            if not Atlas.Config.misc.followfieldsbl[v2] then
              Atlas.State.Gates.followfield = v2
            end
          else
            Atlas.State.Gates.followfield = v2
          end
        end
      end
    end
    if Atlas.State.Gates.followfield then
      if Atlas.Config.misc.sprinkleronly and not (Atlas.State.Trackers.sprinklers ~= Atlas.State.Gates.followfield) then
        if Atlas.Config.misc.sprinkleronly then
          p1.ignoresprinklers = true
          return
        end
      else
        if Atlas.State.Gates.followfield ~= Atlas.State.CurrentField then
          Atlas.Movement.GetFieldAtPos(Atlas.State.Gates.followfield)
        end
        Atlas.UI.Console.status(true, "Following player in", Atlas.State.Gates.followfield)
        return "farm"
      end
    end
    return
  end
  Atlas.TaskManager:Add("follow", v147, _R[5], "follow")
  local function isActiveQuestField(fieldName)
    if not fieldName then return false end
    local q = Atlas.State and Atlas.State.Quests
    if type(q) ~= "table" then return false end
    if q.Current and q.Current.Field == fieldName then
      return true
    end
    if type(q.list) == "table" then
      for _, qItem in ipairs(q.list) do
        if type(qItem) == "table" and qItem.Field == fieldName then
          return true
        end
      end
    end
    return false
  end
  Atlas.Features.PickBestField = function(p1, p2)
    local v2, v3
    v2 = (tonumber(p1.combo) or 0) + (isActiveQuestField(p1.field) and 0.75 or 0)
    v3 = (tonumber(p2.combo) or 0) + (isActiveQuestField(p2.field) and 0.75 or 0)
    if math.abs(v2 - v3) < 0.001 then
      if p1.field ~= Atlas.Config.autofarm.field1 then
        if p1.field ~= "Pepper Patch" then
          if p1.field ~= "Coconut Field" then
            if p1.field ~= "Pine Tree Forest" then
              if p1.field ~= "Rose Field" then
                if p1.field == "Strawberry Field" then
                  v2 = v2 + 1
                end
              else
                v2 = v2 + 2
              end
            else
              v2 = v2 + 3
            end
          else
            v2 = v2 + 3
          end
        else
          v2 = v2 + 3
        end
      else
        v2 = v2 + 4
      end
      if p2.field ~= Atlas.Config.autofarm.field1 then
        if p2.field ~= "Pepper Patch" then
          if p2.field ~= "Coconut Field" then
            if p2.field ~= "Pine Tree Forest" then
              if p2.field ~= "Rose Field" then
                if p2.field == "Strawberry Field" then
                  v3 = v3 + 1
                end
              else
                v3 = v3 + 2
              end
            else
              v3 = v3 + 3
            end
          else
            v3 = v3 + 3
          end
        else
          v3 = v3 + 3
        end
      else
        v3 = v3 + 4
      end
    end
    return v2 > v3
  end

  -- === Task: boostedfield ===
  v147 = (function(_c1_1)
    return function(p1)
      local k, v2, v4, v5, v10
      local _forStack = {}
      local _pc = 148
      while _pc do
        if _pc <= 83 then
          if _pc <= 58 then
            if _pc <= 43 then
              if _pc <= 37 then
                if _pc <= 23 then
                  table.insert(v10, { field = k, combo = v5, start = v4 })
                  _pc = 72
                else
                  return
                end
              else
                v10 = {}
                do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 72
              end
            else
              if _pc <= 52 then
                v4 = Atlas.Config.boosters.fieldsbl[k]
                _pc = 154
              else
                v4 = k == "Coconut Field"
                if v4 and _c1_1("CoconutCrab") or not (k ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo) then
                  _pc = 72
                else
                  _pc = 140
                end
              end
            end
          else
            if _pc <= 72 then
              if _pc <= 61 then
                v4 = k == "Stump Field"
                if v4 then
                  _pc = 137
                else
                  _pc = 58
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  _pc = 152
                else
                  _pc = 73
                end
              end
            else
              if _pc <= 73 then
                table.remove(_forStack)
                table.sort(v10, Atlas.Features.PickBestField)
                v2 = v10[1]
                if v2 and Atlas.Features and Atlas.Features.QuestDirector and Atlas.Features.QuestDirector.ShouldYieldBoostedField and Atlas.Features.QuestDirector.ShouldYieldBoostedField(v2.field, v2.combo) then
                  v2 = nil
                end
                if v2 then
                  _pc = 90
                else
                  _pc = 83
                end
              else
                return
              end
            end
          end
        else
          if _pc <= 140 then
            if _pc <= 101 then
              if _pc <= 90 then
                if _pc <= 86 then
                  Atlas.Movement.GetFieldAtPos(v2.field, true)
                  _pc = 101
                else
                  if v2.field ~= Atlas.State.CurrentField then
                    _pc = 86
                  else
                    _pc = 101
                  end
                end
              else
                Atlas.UI.Console.status(true, "Farming", v2.field, "with +" .. v2.combo * 100, "% pollen")
                return "farm"
              end
            else
              if _pc <= 137 then
                v4 = _c1_1("StumpSnail")
                _pc = 153
              else
                v4, v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, k .. " Boost")
                if v5 and Atlas.Config.boosters.min <= v5 then
                  _pc = 23
                else
                  _pc = 72
                end
              end
            end
          else
            if _pc <= 152 then
              if _pc <= 148 then
                if Atlas.Config.toys.enabled then
                  _pc = 43
                else
                  _pc = 37
                end
              else
                v4 = Atlas.Config.boosters.fieldsbl
                if v4 then
                  _pc = 52
                else
                  _pc = 61
                end
              end
            else
              if _pc <= 153 then
                if v4 then
                  _pc = 72
                else
                  _pc = 58
                end
              else
                if v4 then
                  _pc = 72
                else
                  _pc = 61
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.TaskManager:Add("boostedfield", v147, nil, "boostedfield")

  -- === Task: fieldwinds ===
  v147 = (function(_c1_1)
    return function(p1)
      local k, v3, v6, v14
      local _forStack = {}
      local _pc = 5
      while _pc do
        if _pc <= 60 then
          if _pc <= 37 then
            if _pc <= 20 then
              if _pc <= 5 then
                if _pc <= 2 then
                  return
                else
                  if Atlas.Config.toys.enabled then
                    _pc = 125
                  else
                    _pc = 2
                  end
                end
              else
                p1, v6 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, k .. " Winds")
                if v6 then
                  _pc = 86
                else
                  _pc = 74
                end
              end
            else
              if _pc <= 30 then
                p1 = k == "Coconut Field"
                if p1 and _c1_1("CoconutCrab") or not (k ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo) then
                  _pc = 74
                else
                  _pc = 20
                end
              else
                Atlas.Movement.GetFieldAtPos(v3.field, true)
                _pc = 46
              end
            end
          else
            if _pc <= 46 then
              if _pc <= 42 then
                p1 = _c1_1("StumpSnail")
                _pc = 127
              else
                Atlas.UI.Console.status(true, "Farming", v3.field, "with", v3.combo .. "x winds")
                return "farm"
              end
            else
              if _pc <= 57 then
                p1 = Atlas.Config.toys.windsfieldsbl
                if p1 then
                  _pc = 79
                else
                  _pc = 94
                end
              else
                if v3.field ~= Atlas.State.CurrentField then
                  _pc = 37
                else
                  _pc = 46
                end
              end
            end
          end
        else
          if _pc <= 86 then
            if _pc <= 75 then
              if _pc <= 74 then
                if _pc <= 67 then
                  table.remove(_forStack)
                  table.sort(v14, Atlas.Features.PickBestField)
                  v3 = v14[1]
                  if v3 then
                    _pc = 60
                  else
                    _pc = 75
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    _pc = 57
                  else
                    _pc = 67
                  end
                end
              else
                return
              end
            else
              if _pc <= 79 then
                p1 = Atlas.Config.toys.windsfieldsbl[k]
                _pc = 126
              else
                table.insert(v14, { field = k, combo = v6, start = p1 })
                _pc = 74
              end
            end
          else
            if _pc <= 125 then
              if _pc <= 94 then
                p1 = k == "Stump Field"
                if p1 then
                  _pc = 42
                else
                  _pc = 30
                end
              else
                v14 = {}
                do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 74
              end
            else
              if _pc <= 126 then
                if p1 then
                  _pc = 74
                else
                  _pc = 94
                end
              else
                if p1 then
                  _pc = 74
                else
                  _pc = 30
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.TaskManager:Add("fieldwinds", v147, _R[5], "fieldwinds")

  -- === Task: guiding ===
  v147 = (function(_c1_1)
    return function(ctx)
      local k, v, v3, v4, v6, v8, pos, v11
      local _forStack = {}
      local _pc = 141
      while _pc do
        if _pc <= 102 then
          if _pc <= 68 then
            if _pc <= 46 then
              if _pc <= 37 then
                if _pc <= 30 then
                  Atlas.Movement.GetFieldAtPos(v4, true)
                  _pc = 37
                else
                  Atlas.UI.Console.status(true, "Farming guiding star in", v4)
                  return "farm"
                end
              else
                if _pc <= 42 then
                  if v4 ~= Atlas.State.CurrentField then
                    _pc = 30
                  else
                    _pc = 37
                  end
                else
                  table.remove(_forStack)
                  if v4 then
                    _pc = 42
                  else
                    _pc = 50
                  end
                end
              end
            else
              if _pc <= 65 then
                if _pc <= 50 then
                  return
                else
                  if v11 or not (v.Field ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo) then
                    _pc = 137
                  else
                    _pc = 87
                  end
                end
              else
                v4 = v.Field
                v8 = pos
                _pc = 137
              end
            end
          else
            if _pc <= 84 then
              if _pc <= 78 then
                if _pc <= 76 then
                  if pos < v8 then
                    _pc = 78
                  else
                    _pc = 137
                  end
                else
                  v4 = v.Field
                  v8 = pos
                  _pc = 137
                end
              else
                v11 = v.Field == "Coconut Field"
                if v11 then
                  _pc = 94
                else
                  _pc = 65
                end
              end
            else
              if _pc <= 94 then
                if _pc <= 87 then
                  local hrp = Atlas.Player and Atlas.Player.HRP
                  if not hrp then
                    _pc = 137
                  else
                    v11 = pos.X - hrp.Position.X
                    pos = pos.Z - hrp.Position.Z
                    pos = v11 * v11 + pos * pos
                    if v4 then
                      _pc = 76
                    else
                      _pc = 68
                    end
                  end
                else
                  v11 = _c1_1("CoconutCrab")
                  _pc = 65
                end
              else
                v11 = _c1_1("StumpSnail")
                _pc = 142
              end
            end
          end
        else
          if _pc <= 122 then
            if _pc <= 114 then
              if _pc <= 108 then
                if _pc <= 105 then
                  v11 = v.Field == "Stump Field"
                  if v11 then
                    _pc = 102
                  else
                    _pc = 84
                  end
                else
                  v11 = Atlas.Config.autofarm.guidingfieldsbl
                  if v11 then
                    _pc = 122
                  else
                    _pc = 105
                  end
                end
              else
                return true
              end
            else
              if _pc <= 117 then
                if _pc <= 115 then
                  if ctx.cancelled then
                    _pc = 114
                  else
                    _pc = 127
                  end
                else
                  v.Field = Atlas.Movement.RawHelper(pos)
                  if v.Field then
                    _pc = 108
                  else
                    _pc = 130
                  end
                end
              else
                v11 = Atlas.Config.autofarm.guidingfieldsbl[v.Field]
                _pc = 143
              end
            end
          else
            if _pc <= 137 then
              if _pc <= 130 then
                if _pc <= 127 then
                  if not k or not k.Parent then
                    v6[k] = nil
                    _pc = 137
                  else
                    pos = k.Position
                    if v.Field then
                      _pc = 108
                    else
                      _pc = 117
                    end
                  end
                else
                  v6[k] = nil
                  _pc = 137
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 115
                else
                  _pc = 46
                end
              end
            else
              if _pc <= 142 then
                if _pc <= 141 then
                  v6 = Atlas.State.Trackers.guiding
                  k, v, v3 = pairs(v6)
                  v4 = nil
                  v8 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v3))
                  _pc = 137
                else
                  if v11 then
                    _pc = 65
                  else
                    _pc = 84
                  end
                end
              else
                if v11 then
                  _pc = 65
                else
                  _pc = 105
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.TaskManager:Add("guiding", v147, nil, "guiding")

  -- === Task: gummybeacon ===
  v147 = function(p1)
    local v7 = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.gummybeacon
    if not v7 or (Atlas.Config.beesmas and Atlas.Config.beesmas.gummybeacon3 and Atlas.Config.beesmas.gummybeacon3[v7]) then
      if Atlas.TaskManager then Atlas.TaskManager.tasks.gummybeacon = nil end
      return
    end
    if v7 ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(v7, true)
    end
    Atlas.UI.Console.status(true, "Farming gummy siege in", v7)
    return "farm"
  end
  Atlas.TaskManager:Add("gummybeacon", v147, nil, "gummybeacon")
  return
end

return M
