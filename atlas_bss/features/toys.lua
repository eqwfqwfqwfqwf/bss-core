-- ============================================================================
-- Atlas BSS :: features/toys.lua
-- Rare tokens, field boosters, dispensers, memory matches, Dapper shop, nectar condenser, sticker stacker & Wind Shrine
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.registerRare(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime

  local v147

  -- === Task: rare ===
  v147 = function(ctx)
    local k, v, now, v7, v9, v10, v11
    if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 then
      return
    else
      k, v, now = pairs(Atlas.State.Trackers.rare)
      v7 = nil
      v9 = nil
      for k, v in k, v, now do
        if ctx.cancelled then
          return true
        else
          v10 = v.X - Atlas.Player.HRP.Position.X
          v11 = v.Z - Atlas.Player.HRP.Position.Z
          v10 = v10 * v10 + v11 * v11
          if v7 then
            if v10 < v9 then
              v7 = v
              v9 = v10
            end
          else
            v7 = v
            v9 = v10
          end
        end
      end
      if v7 then
        Atlas.Player.HRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        Atlas.Player.HRP.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        Atlas.Player.HRP.CFrame = CFrame.new(v7 + Vector3.new(0, 2, 0))
        now = os.clock()
        while not (ctx.cancelled or not (os.clock() - now < 1)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return true
      else
        return
      end
    end
  end
  Atlas.TaskManager:Add("rare", v147, _R[5], "rare")
end

function M.registerBoosters(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v6, v8, v9, v10, v11, v147
  if not (Atlas.TaskManager and Atlas.TaskManager.priority and Atlas.TaskManager.priority.rare) then
    M.registerRare(Atlas)
  end
  v6 = {
    ["Field Booster"] = {
      ["Sunflower Field"] = true,
      ["Dandelion Field"] = true,
      ["Spider Field"] = true,
      ["Clover Field"] = true,
      ["Pineapple Patch"] = true,
      ["Pumpkin Patch"] = true,
      ["Cactus Field"] = true,
    },
    ["Blue Field Booster"] = { ["Blue Flower Field"] = true, ["Bamboo Field"] = true, ["Pine Tree Forest"] = true, ["Stump Field"] = true },
    ["Red Field Booster"] = { ["Mushroom Field"] = true, ["Strawberry Field"] = true, ["Rose Field"] = true, ["Pepper Patch"] = true },
  }
  _R[7] = _R[5]
  v8 = function(ctx, p2)
    local k, v9, v10, now, v17
    local _forStack = {}
    local _pc = 1
    while _pc do
      if _pc <= 41 then
        if _pc <= 18 then
          if _pc <= 6 then
            if _pc <= 1 then
              now = os.clock()
              if ctx then
                _pc = 23
              else
                _pc = 6
              end
            else
              k = ctx
              _pc = 26
            end
          else
            if _pc <= 13 then
              return
            else
              do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
              _pc = 41
            end
          end
        else
          if _pc <= 26 then
            if _pc <= 23 then
              k = ctx.cancelled
              _pc = 26
            else
              if k or not (os.clock() - now < 5) or not Atlas.Services.RunService.Heartbeat:Wait() then
                _pc = 13
              else
                _pc = 18
              end
            end
          else
            local _lf = _forStack[#_forStack]
            local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
            if _gv0 ~= nil then
              _lf.ctrl = _gv0
              k = _gv0
              _pc = 54
            else
              _pc = 62
            end
          end
        end
      else
        if _pc <= 48 then
          if _pc <= 44 then
            if _pc <= 43 then
              if v17 then
                _pc = 44
              else
                _pc = 48
              end
            else
              if v17.start < v9 then
                _pc = 50
              else
                _pc = 41
              end
            end
          else
            return true
          end
        else
          if _pc <= 54 then
            if _pc <= 50 then
              return true
            else
              v17 = p2[k]
              v9, v10 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, k .. " Boost")
              if v10 then
                _pc = 43
              else
                _pc = 41
              end
            end
          else
            table.remove(_forStack)
            if ctx then
              _pc = 23
            else
              _pc = 6
            end
          end
        end
      end
    end
  end
  v9 = function(p1, p2)
    local v2
    v2 = p1.Eggs[string.gsub(p2, " ", "")]
    if v2 then
      return v2 > 0
    else
      return v2
    end
  end
  v10 = function(p1, p2, p3)
    local v2, v4
    v2 = p1[p2]
    v4 = not v2
    if v2 then
      return os.time() - v2 > p3
    else
      return v4
    end
  end
  v11 = (function(_u1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2)
      local v2, v3, v4, k, v10, pos, k2, v13, v14, k3, v, v17
      local k4, v5, v20, k5, v6, v23, v25, v30, v32, v34, v35, v36
      local v38, v39, v40
      local _forStack = {}
      local _pc = 2
      while _pc do
        if _pc <= 906 then
          if _pc <= 498 then
            if _pc <= 249 then
              if _pc <= 136 then
                if _pc <= 50 then
                  if _pc <= 27 then
                    if _pc <= 8 then
                      if _pc <= 2 then
                        if Atlas.Config.rbc.enabled and Atlas.Features.CheckRBCStart() then
                          _pc = 1650
                        else
                          _pc = 8
                        end
                      else
                        v14 = {}
                        v35 = {}
                        v36 = Atlas.Config.boosters
                        do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 1646
                      end
                    else
                      pos = math.abs(v38.start - v2)
                      v25 = string.find(v6, "Booster", 1, true)
                      if v25 then
                        _pc = 943
                      else
                        _pc = 939
                      end
                    end
                  else
                    if _pc <= 39 then
                      if _pc <= 36 then
                        v10 = v2
                        k3 = v6
                        _pc = 498
                      else
                        local _bt = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, v38.field .. " Boost")
                        local _bg = _bt and _bt.Obj and _bt.Obj:FindFirstChild("BG")
                        v = (_bg and _bg:FindFirstChild("Bar") and _bg.Bar.Size.Y.Scale) or 0
                        if v30 and not (k3 ~= "Field Dice" and (k3 ~= "Smooth Dice" and k3 ~= "Loaded Dice")) and (_c1_4(v13, "Glitter", 905) and _c1_5(v14, "Glitter")) then
                          _pc = 1362
                        else
                          _pc = 1315
                        end
                      end
                    else
                      v2 = Atlas.Player.BeeCount >= 25
                      _pc = 1670
                    end
                  end
                else
                  if _pc <= 126 then
                    if _pc <= 70 then
                      if _pc <= 59 then
                        v32 = _c1_4(v13, "Loaded Dice", 2)
                        _pc = 1668
                      else
                        v2 = v36.allowed[v10]
                        if v2 then
                          _pc = 1209
                        else
                          _pc = 1599
                        end
                      end
                    else
                      if Atlas.Config.vars.movement ~= "Tween" then
                        _pc = 333
                      else
                        _pc = 986
                      end
                    end
                  else
                    if _pc <= 132 then
                      if _pc <= 130 then
                        if p2 then
                          _pc = 1126
                        else
                          _pc = 1590
                        end
                      else
                        v2 = nil
                        if v * 15 < 0.5 then
                          _pc = 1207
                        else
                          _pc = 871
                        end
                      end
                    else
                      v32 = _c1_5(v14, "Loaded Dice")
                      _pc = 1665
                    end
                  end
                end
              else
                if _pc <= 203 then
                  if _pc <= 179 then
                    if _pc <= 178 then
                      if _pc <= 175 then
                        v4 = v2
                        k = k3
                        _pc = 532
                      else
                        v2 = nil
                        _pc = 179
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        _pc = 657
                      else
                        _pc = 1592
                      end
                    end
                  else
                    if _pc <= 190 then
                      if _pc <= 180 then
                        _u1_1[1][_u1_1[2]] = os.clock() + 30
                        Atlas.TaskManager.tasks.boostersmaintain = true
                        Atlas.TaskManager:Cancel("boostersmaintain", true, Atlas.TaskManager.task1, "cancelled")
                        return
                      else
                        v2 = nil
                        if _c1_4(v13, "Field Dice", 720) then
                          _pc = 220
                        else
                          _pc = 520
                        end
                      end
                    else
                      v2 = "Field Dice"
                      _pc = 520
                    end
                  end
                else
                  if _pc <= 238 then
                    if _pc <= 220 then
                      if _pc <= 210 then
                        v2 = nil
                        if _c1_4(v13, "Loaded Dice", 780) then
                          _pc = 203
                        else
                          _pc = 520
                        end
                      else
                        v2 = nil
                        if _c1_4(v13, "Smooth Dice", 780) then
                          _pc = 210
                        else
                          _pc = 520
                        end
                      end
                    else
                      if v then
                        _pc = 425
                      else
                        _pc = 1022
                      end
                    end
                  else
                    if _pc <= 243 then
                      if _pc <= 240 then
                        v34 = v39 >= 2
                        _pc = 1673
                      else
                        v34 = _c1_4(v13, "Smooth Dice", 2)
                        _pc = 1666
                      end
                    else
                      v34 = _c1_4(v13, "Smooth Dice", 780)
                      if v34 and _c1_4(v13, "Loaded Dice", 780) then
                        _pc = 357
                      else
                        _pc = 1075
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 357 then
                if _pc <= 320 then
                  if _pc <= 275 then
                    if _pc <= 263 then
                      if _pc <= 260 then
                        v4 = k3 ~= "Field Dice"
                        if v4 and k3 ~= "Smooth Dice" then
                          _pc = 275
                        else
                          _pc = 263
                        end
                      else
                        v34 = _c1_4(v13, "Field Dice", 720)
                        if v34 then
                          _pc = 249
                        else
                          _pc = 1075
                        end
                      end
                    else
                      v34 = k3 ~= "Loaded Dice"
                      if v34 then
                        _pc = 357
                      else
                        _pc = 263
                      end
                    end
                  else
                    if _pc <= 318 then
                      if _pc <= 277 then
                        v34 = _c1_5(v14, "Smooth Dice")
                        _pc = 1674
                      else
                        if v2 ~= "Loaded Dice" then
                          _pc = 432
                        else
                          _pc = 1269
                        end
                      end
                    else
                      k3 = nil
                      if v38 then
                        _pc = 832
                      else
                        _pc = 491
                      end
                    end
                  end
                else
                  if _pc <= 342 then
                    if _pc <= 333 then
                      if _pc <= 322 then
                        v2 = v10 ~= "Red Field Booster"
                        if v2 or Atlas.Player.BeeCount >= 15 then
                          _pc = 342
                        else
                          _pc = 1599
                        end
                      else
                        v2 = _R[114](p1, Atlas.Player.HRP.Position, v, Atlas.Config.vars.cannon)
                        if v2 then
                          _pc = 650
                        else
                          _pc = 532
                        end
                      end
                    else
                      do local _i, _s, _c = pairs(_c1_2[v10]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 178
                    end
                  else
                    if _pc <= 355 then
                      if _pc <= 349 then
                        v3 = v38.field == k2
                        if v3 then
                          _pc = 506
                        else
                          _pc = 1379
                        end
                      else
                        v2 = nil
                        if v40 then
                          _pc = 1244
                        else
                          _pc = 871
                        end
                      end
                    else
                      v2 = "Smooth Dice"
                      if v2 then
                        _pc = 871
                      else
                        _pc = 524
                      end
                    end
                  end
                end
              else
                if _pc <= 436 then
                  if _pc <= 417 then
                    if _pc <= 394 then
                      if _pc <= 393 then
                        if v32 then
                          _pc = 473
                        else
                          _pc = 1189
                        end
                      else
                        v4 = {}
                        v2 = {}
                        v10 = v2
                        v10[1] = "Field Booster"
                        v10[2] = "Blue Field Booster"
                        v10[3] = "Red Field Booster"
                        k, v10, pos = ipairs(v2)
                        v = nil
                        table.insert(_forStack, _prepGenIter(k, v10, pos))
                        _pc = 1599
                      end
                    else
                      v2 = "Glitter"
                      _pc = 871
                    end
                  else
                    if _pc <= 432 then
                      if _pc <= 425 then
                        k3, v, v17 = pairs(v4)
                        v4 = nil
                        k = nil
                        table.insert(_forStack, _prepGenIter(k3, v, v17))
                        _pc = 532
                      else
                        Atlas.UI.Console.status(nil, "Using", v2)
                        _pc = 1027
                      end
                    else
                      v2 = nil
                      if v32 then
                        _pc = 132
                      else
                        _pc = 871
                      end
                    end
                  end
                else
                  if _pc <= 473 then
                    if _pc <= 462 then
                      if _pc <= 443 then
                        v2 = nil
                        if _c1_4(v13, "Field Dice", 1) then
                          _pc = 863
                        else
                          _pc = 818
                        end
                      else
                        v39 = v39 - v38.combo
                        _pc = 635
                      end
                    else
                      v14 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                      v13 = v14.PlayerActiveTimes
                      k = v14.ToyTimes
                      if v38 then
                        _pc = 1070
                      else
                        _pc = 1535
                      end
                    end
                  else
                    if _pc <= 497 then
                      if _pc <= 491 then
                        if v39 ~= 0 or not v38 or not (v40 or v30) then
                          _pc = 536
                        else
                          _pc = 39
                        end
                      else
                        if v34 then
                          _pc = 132
                        else
                          _pc = 436
                        end
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k5 = _gv0
                        v6 = _gv1
                        _pc = 1003
                      else
                        _pc = 1278
                      end
                    end
                  end
                end
              end
            end
          else
            if _pc <= 675 then
              if _pc <= 606 then
                if _pc <= 545 then
                  if _pc <= 524 then
                    if _pc <= 520 then
                      if _pc <= 506 then
                        v2 = true
                        _pc = 1592
                      else
                        if v2 then
                          _pc = 871
                        else
                          _pc = 524
                        end
                      end
                    else
                      _u1_1[1][_u1_1[2]] = os.clock() + 1
                      return
                    end
                  else
                    if _pc <= 536 then
                      if _pc <= 532 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k3 = _gv0
                          v = _gv1
                          _pc = 126
                        else
                          _pc = 1048
                        end
                      else
                        v2 = nil
                        if 0 < v39 then
                          _pc = 855
                        else
                          _pc = 1596
                        end
                      end
                    else
                      v2 = nil
                      if _c1_5(v14, "Field Dice") then
                        _pc = 1130
                      else
                        _pc = 871
                      end
                    end
                  end
                else
                  if _pc <= 571 then
                    if _pc <= 557 then
                      if _pc <= 555 then
                        v5 = Atlas.Movement.TweenTo(p1, Atlas.State.CurrentFieldPos)
                        p2 = not v5
                        if v5 then
                          _pc = 607
                        else
                          _pc = 557
                        end
                      else
                        if p2 then
                          _pc = 577
                        else
                          _pc = 571
                        end
                      end
                    else
                      if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= v3 then
                        _pc = 606
                      else
                        _pc = 1027
                      end
                    end
                  else
                    if _pc <= 592 then
                      if _pc <= 577 then
                        return true
                      else
                        if Atlas.Config.vars.movement ~= "Tween" then
                          _pc = 607
                        else
                          _pc = 555
                        end
                      end
                    else
                      return true
                    end
                  end
                end
              else
                if _pc <= 648 then
                  if _pc <= 615 then
                    if _pc <= 614 then
                      if _pc <= 607 then
                        p2 = Atlas.Config.vars.movement == "Walk"
                        if p2 and not Atlas.Movement.FindPath(p1, Atlas.State.CurrentFieldPos, v3) then
                          _pc = 577
                        else
                          _pc = 571
                        end
                      else
                        return true
                      end
                    else
                      if Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= v3 then
                        _pc = 592
                      else
                        _pc = 1027
                      end
                    end
                  else
                    if _pc <= 635 then
                      if _pc <= 630 then
                        local _bt2 = v38 and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, v38.field .. " Boost")
                        local _bg2 = _bt2 and _bt2.Obj and _bt2.Obj:FindFirstChild("BG")
                        local _scale2 = (_bg2 and _bg2:FindFirstChild("Bar") and _bg2.Bar.Size.Y.Scale) or 0
                        if v34 or not v40 or v30 or not _c1_4(v13, "Field Dice", 1) or not _c1_5(v14, "Field Dice") or v36.wanted ~= 1 and not (v38 and _scale2 < 0.3) then
                          _pc = 1452
                        else
                          _pc = 1406
                        end
                      else
                        v32 = v36.allowed["Loaded Dice"]
                        v34 = v36.allowed["Smooth Dice"]
                        v40 = v36.allowed["Field Dice"]
                        v30 = v36.allowed.Glitter
                        if 0 < v39 and not (v38 and not (v39 < v36.wanted)) then
                          _pc = 394
                        else
                          _pc = 393
                        end
                      end
                    else
                      v2 = "Loaded Dice"
                      if v2 then
                        _pc = 871
                      else
                        _pc = 524
                      end
                    end
                  end
                else
                  if _pc <= 659 then
                    if _pc <= 657 then
                      if _pc <= 650 then
                        k4, v5, v20 = ipairs(v2)
                        v3 = 0
                        table.insert(_forStack, _prepGenIter(k4, v5, v20))
                        _pc = 1287
                      else
                        if v38 then
                          _pc = 349
                        else
                          _pc = 1190
                        end
                      end
                    else
                      if v2 < v4 then
                        _pc = 830
                      else
                        _pc = 532
                      end
                    end
                  else
                    if _pc <= 664 then
                      if _pc <= 661 then
                        _c1_3(p1, v35)
                        return true
                      else
                        _pc = 1022
                      end
                    else
                      return true
                    end
                  end
                end
              end
            else
              if _pc <= 830 then
                if _pc <= 730 then
                  if _pc <= 699 then
                    if _pc <= 692 then
                      if _pc <= 678 then
                        if Atlas.Features.DoToy(p1, { Name = k, Position = workspace.Toys[k].Platform.Position }) then
                          _pc = 675
                        else
                          _pc = 661
                        end
                      else
                        v32 = _c1_4(v13, "Loaded Dice", 780)
                        _pc = 710
                      end
                    else
                      v32 = _c1_4(v13, "Field Dice", 720)
                      if v32 then
                        _pc = 719
                      else
                        _pc = 1343
                      end
                    end
                  else
                    if _pc <= 719 then
                      if _pc <= 710 then
                        if v32 then
                          _pc = 648
                        else
                          _pc = 1343
                        end
                      else
                        v32 = _c1_4(v13, "Smooth Dice", 780)
                        _pc = 1667
                      end
                    else
                      v32 = k3 ~= "Loaded Dice"
                      if v32 then
                        _pc = 648
                      else
                        _pc = 699
                      end
                    end
                  end
                else
                  if _pc <= 819 then
                    if _pc <= 818 then
                      if _pc <= 814 then
                        v2 = nil
                        if v40 then
                          _pc = 443
                        else
                          _pc = 818
                        end
                      else
                        if v2 then
                          _pc = 871
                        else
                          _pc = 524
                        end
                      end
                    else
                      if not v36.fieldsbl[k2] then
                        _pc = 506
                      else
                        _pc = 178
                      end
                    end
                  else
                    if _pc <= 828 then
                      if _pc <= 823 then
                        if v * 15 * 60 < v36.dicetime then
                          _pc = 1560
                        else
                          _pc = 497
                        end
                      else
                        if p2 then
                          _pc = 524
                        else
                          _pc = 1590
                        end
                      end
                    else
                      v4 = v2
                      k = k3
                      _pc = 532
                    end
                  end
                end
              else
                if _pc <= 857 then
                  if _pc <= 852 then
                    if _pc <= 850 then
                      if _pc <= 832 then
                        v2 = {}
                        v6 = v2
                        v6[1] = "Field Booster"
                        v6[2] = "Blue Field Booster"
                        v6[3] = "Red Field Booster"
                        v6[4] = "Loaded Dice"
                        v6[5] = "Smooth Dice"
                        v6[6] = "Field Dice"
                        v6[7] = "Glitter"
                        k5, v6, v23 = ipairs(v2)
                        v10 = nil
                        k3 = nil
                        table.insert(_forStack, _prepGenIter(k5, v6, v23))
                        _pc = 498
                      else
                        table.remove(_forStack)
                        if v then
                          _pc = 1327
                        else
                          _pc = 1022
                        end
                      end
                    else
                      v2 = v13[v6]
                      if v2 then
                        _pc = 27
                      else
                        _pc = 498
                      end
                    end
                  else
                    if _pc <= 855 then
                      if _pc <= 854 then
                        if v32 and not (v34 or v40 or v30 or not (v36.wanted <= 3) or not _c1_4(v13, "Loaded Dice", 2) or not _c1_5(v14, "Loaded Dice")) then
                          _pc = 1349
                        else
                          _pc = 1381
                        end
                      else
                        if v36.required then
                          _pc = 1489
                        else
                          _pc = 854
                        end
                      end
                    else
                      if v2 then
                        _pc = 130
                      else
                        _pc = 524
                      end
                    end
                  end
                else
                  if _pc <= 872 then
                    if _pc <= 871 then
                      if _pc <= 863 then
                        v2 = nil
                        if _c1_5(v14, "Field Dice") then
                          _pc = 954
                        else
                          _pc = 520
                        end
                      else
                        if p2 and not (v2 ~= "Glitter" and v2 ~= "Loaded Dice") then
                          _pc = 1563
                        else
                          _pc = 857
                        end
                      end
                    else
                      if v3 then
                        _pc = 506
                      else
                        _pc = 178
                      end
                    end
                  else
                    if _pc <= 873 then
                      v32 = v39 >= 3
                      if v32 then
                        _pc = 59
                      else
                        _pc = 1343
                      end
                    else
                      v2 = "Smooth Dice"
                      _pc = 871
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 1297 then
            if _pc <= 1130 then
              if _pc <= 986 then
                if _pc <= 947 then
                  if _pc <= 941 then
                    if _pc <= 939 then
                      if _pc <= 934 then
                        if v10 then
                          _pc = 1202
                        else
                          _pc = 36
                        end
                      else
                        if pos < 1 then
                          _pc = 941
                        else
                          _pc = 498
                        end
                      end
                    else
                      if v10 then
                        _pc = 1202
                      else
                        _pc = 36
                      end
                    end
                  else
                    if _pc <= 945 then
                      if _pc <= 943 then
                        v25 = 4
                        _pc = 1664
                      else
                        if pos < v25 then
                          _pc = 934
                        else
                          _pc = 498
                        end
                      end
                    else
                      if v32 then
                        _pc = 873
                      else
                        _pc = 630
                      end
                    end
                  end
                else
                  if _pc <= 977 then
                    if _pc <= 954 then
                      if _pc <= 950 then
                        v2 = k[v6]
                        _pc = 1669
                      else
                        if k3 ~= "Field Dice" and k3 ~= "Smooth Dice" and k3 ~= "Loaded Dice" then
                          _pc = 1393
                        else
                          _pc = 190
                        end
                      end
                    else
                      if v4 then
                        _pc = 984
                      else
                        _pc = 947
                      end
                    end
                  else
                    if _pc <= 984 then
                      if _pc <= 980 then
                        if k3 ~= "Field Dice" and k3 ~= "Smooth Dice" then
                          _pc = 730
                        else
                          _pc = 699
                        end
                      else
                        if v30 or not (v36.wanted <= 2 and _c1_4(v13, "Smooth Dice", 2) and _c1_5(v14, "Smooth Dice")) then
                          _pc = 947
                        else
                          _pc = 906
                        end
                      end
                    else
                      v2 = ((Atlas.Player.HRP.Position - v)).magnitude
                      if v4 then
                        _pc = 659
                      else
                        _pc = 175
                      end
                    end
                  end
                end
              else
                if _pc <= 1048 then
                  if _pc <= 1022 then
                    if _pc <= 1003 then
                      if _pc <= 1000 then
                        v2 = "Field Dice"
                        _pc = 871
                      else
                        v2 = string.find(v6, "Booster", 1, true)
                        if v2 then
                          _pc = 950
                        else
                          _pc = 852
                        end
                      end
                    else
                      if v32 then
                        _pc = 473
                      else
                        _pc = 1189
                      end
                    end
                  else
                    if _pc <= 1039 then
                      if _pc <= 1027 then
                        Atlas.Events.PlayerActivesCommand:FireServer({ Name = v2 })
                        v13[v2] = os.time()
                        _c1_3(p1, v35)
                        return true
                      else
                        k3 = workspace.Toys[v10]
                        k2, v13 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, k3)
                        if k2 then
                          _pc = 1550
                        else
                          _pc = 1599
                        end
                      end
                    else
                      table.remove(_forStack)
                      if k then
                        _pc = 678
                      else
                        _pc = 664
                      end
                    end
                  end
                else
                  if _pc <= 1075 then
                    if _pc <= 1070 then
                      if _pc <= 1061 then
                        if _c1_4(v13, "Glitter", 905) and _c1_5(v14, "Glitter") and ((v34 or v32) and v * 15 < 0.5) then
                          _pc = 417
                        else
                          _pc = 355
                        end
                      else
                        v3 = v38.field
                        if v3 then
                          _pc = 320
                        else
                          _pc = 1535
                        end
                      end
                    else
                      if v30 and _c1_4(v13, "Glitter", 905) and _c1_5(v14, "Glitter") and _c1_4(v13, "Field Dice", 1) and _c1_4(v13, "Smooth Dice", 120) and _c1_4(v13, "Loaded Dice", 120) then
                        _pc = 1106
                      else
                        _pc = 814
                      end
                    end
                  else
                    if _pc <= 1126 then
                      if _pc <= 1106 then
                        v2 = "Glitter"
                        if v2 then
                          _pc = 871
                        else
                          _pc = 524
                        end
                      else
                        if v2 ~= "Field Dice" and v2 ~= "Smooth Dice" then
                          _pc = 828
                        else
                          _pc = 318
                        end
                      end
                    else
                      if not v32 then
                        _pc = 1265
                      else
                        _pc = 1546
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 1209 then
                if _pc <= 1160 then
                  if _pc <= 1145 then
                    if _pc <= 1144 then
                      if _pc <= 1142 then
                        v4 = not v32
                        if v32 then
                          _pc = 1144
                        else
                          _pc = 1150
                        end
                      else
                        if v4 then
                          _pc = 1152
                        else
                          _pc = 1145
                        end
                      end
                    else
                      k = v * 15 < 2
                      if k and v * 15 > 0.5 then
                        _pc = 1531
                      else
                        _pc = 1061
                      end
                    end
                  else
                    if _pc <= 1152 then
                      if _pc <= 1150 then
                        v4 = not v34
                        if v34 then
                          _pc = 1144
                        else
                          _pc = 1160
                        end
                      else
                        k = v * 15 * 60 > v36.dicetime
                        if k then
                          _pc = 1531
                        else
                          _pc = 1145
                        end
                      end
                    else
                      if v < 0.3 then
                        _pc = 1152
                      else
                        _pc = 1145
                      end
                    end
                  end
                else
                  if _pc <= 1190 then
                    if _pc <= 1189 then
                      if _pc <= 1170 then
                        k = _c1_5(v14, "Field Dice")
                        _pc = 1672
                      else
                        if v34 or (v40 or v30) then
                          _pc = 473
                        else
                          _pc = 524
                        end
                      end
                    else
                      v3 = v38
                      if v3 then
                        _pc = 506
                      else
                        _pc = 1379
                      end
                    end
                  else
                    if _pc <= 1207 then
                      if _pc <= 1202 then
                        if v10 < v2 then
                          _pc = 1383
                        else
                          _pc = 498
                        end
                      else
                        v2 = "Glitter"
                        _pc = 871
                      end
                    else
                      v2 = v10 ~= "Field Booster"
                      if v2 then
                        _pc = 322
                      else
                        _pc = 50
                      end
                    end
                  end
                end
              else
                if _pc <= 1269 then
                  if _pc <= 1250 then
                    if _pc <= 1244 then
                      if _pc <= 1217 then
                        if v34 and not v40 then
                          _pc = 984
                        else
                          _pc = 947
                        end
                      else
                        v2 = nil
                        if _c1_4(v13, "Field Dice", 1) then
                          _pc = 545
                        else
                          _pc = 871
                        end
                      end
                    else
                      k3 = v36.fieldsbl
                      v3 = not k3
                      if k3 then
                        _pc = 819
                      else
                        _pc = 872
                      end
                    end
                  else
                    if _pc <= 1268 then
                      if _pc <= 1265 then
                        v2 = nil
                        if not v13["Field Dice"] or 720 < os.time() - v13["Field Dice"] then
                          _pc = 1512
                        else
                          _pc = 871
                        end
                      else
                        if v34 then
                          _pc = 132
                        else
                          _pc = 823
                        end
                      end
                    else
                      Atlas.UI.Console.status(nil, "Using", v2, "for", v3, "boost")
                      Atlas.Movement.GetFieldAtPos(v3)
                      if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(p1) then
                        _pc = 614
                      else
                        _pc = 615
                      end
                    end
                  end
                else
                  if _pc <= 1287 then
                    if _pc <= 1285 then
                      if _pc <= 1278 then
                        table.remove(_forStack)
                        _pc = 536
                      else
                        pos = Atlas.Player.HRP.Position
                        _pc = 1671
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k4 = _gv0
                        v5 = _gv1
                        _pc = 1302
                      else
                        _pc = 1288
                      end
                    end
                  else
                    if _pc <= 1292 then
                      if _pc <= 1288 then
                        table.remove(_forStack)
                        if v4 then
                          _pc = 1292
                        else
                          _pc = 1299
                        end
                      else
                        if v3 < v4 then
                          _pc = 1297
                        else
                          _pc = 532
                        end
                      end
                    else
                      v4 = v3
                      k = k3
                      _pc = 532
                    end
                  end
                end
              end
            end
          else
            if _pc <= 1563 then
              if _pc <= 1383 then
                if _pc <= 1327 then
                  if _pc <= 1306 then
                    if _pc <= 1302 then
                      if _pc <= 1299 then
                        v4 = v3
                        k = k3
                        _pc = 532
                      else
                        v10 = v5.Position
                        pos = k4 == 1
                        if pos then
                          _pc = 1285
                        else
                          _pc = 1306
                        end
                      end
                    else
                      pos = v2[k4 - 1].Position
                      _pc = 1311
                    end
                  else
                    if _pc <= 1315 then
                      if _pc <= 1311 then
                        v3 = v3 + ((v10 - pos)).magnitude
                        _pc = 1287
                      else
                        k = _c1_4(v13, "Field Dice", 1)
                        if k then
                          _pc = 1170
                        else
                          _pc = 1061
                        end
                      end
                    else
                      if p2 then
                        _pc = 180
                      else
                        _pc = 238
                      end
                    end
                  end
                else
                  if _pc <= 1362 then
                    if _pc <= 1349 then
                      if _pc <= 1343 then
                        if v34 then
                          _pc = 240
                        else
                          _pc = 1075
                        end
                      else
                        v2 = "Loaded Dice"
                        _pc = 871
                      end
                    else
                      if v32 then
                        _pc = 497
                      else
                        _pc = 1268
                      end
                    end
                  else
                    if _pc <= 1381 then
                      if _pc <= 1379 then
                        v3 = not v38
                        if v38 then
                          _pc = 872
                        else
                          _pc = 1250
                        end
                      else
                        v4 = not v32
                        if v32 then
                          _pc = 977
                        else
                          _pc = 1217
                        end
                      end
                    else
                      v10 = v2
                      k3 = v6
                      _pc = 498
                    end
                  end
                end
              else
                if _pc <= 1531 then
                  if _pc <= 1452 then
                    if _pc <= 1406 then
                      if _pc <= 1393 then
                        v2 = "Field Dice"
                        _pc = 520
                      else
                        v2 = "Field Dice"
                        _pc = 871
                      end
                    else
                      if v32 then
                        _pc = 873
                      else
                        _pc = 1343
                      end
                    end
                  else
                    if _pc <= 1512 then
                      if _pc <= 1489 then
                        v2 = nil
                        if v39 < v36.wanted then
                          _pc = 854
                        else
                          _pc = 1596
                        end
                      else
                        v2 = "Field Dice"
                        _pc = 871
                      end
                    else
                      if k3 ~= "Field Dice" and (k3 ~= "Smooth Dice" and k3 ~= "Loaded Dice") or not v13["Field Dice"] or 720 < os.time() - v13["Field Dice"] then
                        _pc = 1000
                      else
                        _pc = 1061
                      end
                    end
                  end
                else
                  if _pc <= 1550 then
                    if _pc <= 1546 then
                      if _pc <= 1535 then
                        v3 = Atlas.Config.autofarm.field1
                        _pc = 320
                      else
                        v2 = nil
                        if v * 15 < 0.5 then
                          _pc = 1265
                        else
                          _pc = 871
                        end
                      end
                    else
                      if v13 ~= "Red" then
                        _pc = 1553
                      else
                        _pc = 1599
                      end
                    end
                  else
                    if _pc <= 1560 then
                      if _pc <= 1553 then
                        v4[v10] = k3.Platform.Position
                        v = true
                        _pc = 1599
                      else
                        v2 = "Glitter"
                        _pc = 871
                      end
                    else
                      _u1_1[1][_u1_1[2]] = os.clock() + 30
                      Atlas.TaskManager.tasks.boostersmaintain = true
                      Atlas.TaskManager:Cancel("boostersmaintain", true, Atlas.TaskManager.task1, "cancelled")
                      _pc = 524
                    end
                  end
                end
              end
            else
              if _pc <= 1650 then
                if _pc <= 1609 then
                  if _pc <= 1596 then
                    if _pc <= 1592 then
                      if _pc <= 1590 then
                        if v2 ~= "Loaded Dice" then
                          _pc = 524
                        else
                          _pc = 318
                        end
                      else
                        table.remove(_forStack)
                        if v2 then
                          _pc = 1039
                        else
                          _pc = 1599
                        end
                      end
                    else
                      if v2 then
                        _pc = 871
                      else
                        _pc = 524
                      end
                    end
                  else
                    if _pc <= 1601 then
                      if _pc <= 1599 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k = _gv0
                          v10 = _gv1
                          _pc = 70
                        else
                          _pc = 850
                        end
                      else
                        table.remove(_forStack)
                        table.sort(v14, Atlas.Features.PickBestField)
                        v38 = v14[1]
                        v39 = v36.wanted
                        if v38 then
                          _pc = 462
                        else
                          _pc = 635
                        end
                      end
                    else
                      k, v10 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, v2 .. " Boost")
                      if k then
                        _pc = 1615
                      else
                        _pc = 1646
                      end
                    end
                  end
                else
                  if _pc <= 1632 then
                    if _pc <= 1623 then
                      if _pc <= 1615 then
                        v35[v2] = { combo = v10, start = k }
                        pos = v36.fieldsbl
                        k2 = not pos
                        if pos then
                          _pc = 1641
                        else
                          _pc = 1623
                        end
                      else
                        if k2 then
                          _pc = 1632
                        else
                          _pc = 1646
                        end
                      end
                    else
                      table.insert(v14, { field = v2, combo = v10, start = k })
                      _pc = 1646
                    end
                  else
                    if _pc <= 1646 then
                      if _pc <= 1641 then
                        if not v36.fieldsbl[v2] then
                          _pc = 1632
                        else
                          _pc = 1646
                        end
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          v2 = _gv0
                          _pc = 1609
                        else
                          _pc = 1601
                        end
                      end
                    else
                      _u1_1[1][_u1_1[2]] = os.clock() + 1
                      return
                    end
                  end
                end
              else
                if _pc <= 1669 then
                  if _pc <= 1666 then
                    if _pc <= 1665 then
                      if _pc <= 1664 then
                        if v25 then
                          _pc = 945
                        else
                          _pc = 939
                        end
                      else
                        if v32 then
                          _pc = 980
                        else
                          _pc = 1343
                        end
                      end
                    else
                      if v34 then
                        _pc = 277
                      else
                        _pc = 1075
                      end
                    end
                  else
                    if _pc <= 1668 then
                      if _pc <= 1667 then
                        if v32 then
                          _pc = 692
                        else
                          _pc = 1343
                        end
                      else
                        if v32 then
                          _pc = 136
                        else
                          _pc = 1343
                        end
                      end
                    else
                      if v2 then
                        _pc = 27
                      else
                        _pc = 852
                      end
                    end
                  end
                else
                  if _pc <= 1672 then
                    if _pc <= 1671 then
                      if _pc <= 1670 then
                        if v2 then
                          _pc = 322
                        else
                          _pc = 1599
                        end
                      else
                        if pos then
                          _pc = 1311
                        else
                          _pc = 1306
                        end
                      end
                    else
                      if k then
                        _pc = 1142
                      else
                        _pc = 1061
                      end
                    end
                  else
                    if _pc <= 1673 then
                      if v34 then
                        _pc = 243
                      else
                        _pc = 1075
                      end
                    else
                      if v34 then
                        _pc = 260
                      else
                        _pc = 1075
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
  end)(_openUpv(_uv, _R, 7), v6, v8, v10, v9)
  Atlas.State.Timers.boosters = (function(_u1_1, _c1_2)
    return function()
      local v8, v9, v12
      _u1_1[1][_u1_1[2]] = v8
      v9 = Atlas.Config.boosters.enabled
      Atlas.TaskManager:Cancel("boostersmaintain", v9, Atlas.TaskManager.task1, "cancelled", true)
      Atlas.TaskManager:Cancel("boostedfield", v9, Atlas.TaskManager.task1, "cancelled", true)
      if v9 then
        if Atlas.ThreadManager:Get("boosters") then
          if v9 then
            return
          end
        else
          v12 = function()
            local v2, v3, v5, v7, v8
            v5 = Atlas.Config.autofarm
            v7 = Atlas.Config.boosters
            v8 = Atlas.Config.toys
            while Atlas.Services.RunService.Heartbeat:Wait() do
              v2 = _u1_1[1][_u1_1[2]]
              v3 = not v2
              if v2 then
                if os.clock() > _u1_1[1][_u1_1[2]] then
                  if v5.enabled and (Atlas.State.IsRunning and v8.enabled and (v7.enabled and (v7.allowed and Atlas.TaskManager.task1 and Atlas.TaskManager.priority.boostersmaintain < Atlas.TaskManager.task1.priority)))
                    and not (Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25)) then
                    _c1_2(nil, true)
                  end
                end
              elseif v3 then
                if v5.enabled and (Atlas.State.IsRunning and v8.enabled and (v7.enabled and (v7.allowed and Atlas.TaskManager.task1 and Atlas.TaskManager.priority.boostersmaintain < Atlas.TaskManager.task1.priority)))
                  and not (Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25)) then
                  _c1_2(nil, true)
                end
              end
            end
            return
          end
          Atlas.ThreadManager:Add("boosters", v12)
          return
        end
      end
      Atlas.ThreadManager:Cancel("boosters")
      return
    end
  end)(_openUpv(_uv, _R, 7), v11)

  -- === Task: boostersmaintain ===
  v147 = (function(_c1_1, _u1_2)
    return function(p1)
      if Atlas.Config.toys.enabled then
        if Atlas.Config.boosters.allowed then
          if _c1_1(p1) then
            return true
          else
            Atlas.TaskManager.tasks.boostersmaintain = nil
            _u1_2[1][_u1_2[2]] = nil
            return
          end
        else
          Atlas.TaskManager.tasks.boostersmaintain = nil
          return
        end
      else
        Atlas.TaskManager.tasks.boostersmaintain = nil
        return
      end
    end
  end)(v11, _openUpv(_uv, _R, 7))
  Atlas.TaskManager:Add("boostersmaintain", v147, nil, "boostersmaintain")
  _closeUpv(_uv, _R, 7)
  return
end

function M.registerToysAndShrine(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v10, v12, v13, v15, v16, v17, v18, v145
  _R[6] = {}
  _R[7] = {}
  _R[8] = nil
  _R[9] = nil
  v10 = {
    Samovar = 10,
    ["Snow Machine"] = 10,
    ["Treat Dispenser"] = 10,
    ["Memory Match"] = 10,
    ["Sprout Summoner"] = 15,
    ["Mythic Meteor Shower"] = 15,
    ["Mega Memory Match"] = 15,
    ["Beesmas Feast"] = 15,
    ["Strawberry Dispenser"] = 15,
    ["Honeyday Candles"] = 15,
    ["Glue Dispenser"] = 20,
    ["Free Ant Pass Dispenser"] = 20,
    ["Sticker Printer"] = 25,
    ["Onett's Lid Art"] = 30,
    ["Night Memory Match"] = 30,
    ["Free Robo Pass Dispenser"] = 30,
    ["Extreme Memory Match"] = 35,
    ["Coconut Dispenser"] = 35,
  }
  v12 = (function(_c1_1, _c1_2)
    return function(p1)
      local v2
      v2 = _c1_1[p1]
      if v2 and Atlas.Player.BeeCount < v2 then
        return false
      elseif p1 ~= "Coconut Dispenser" or not _c1_2("CoconutCrab") then
        if p1 ~= "Night Memory Match" or not (Atlas.Services.Lighting.ClockTime < 19) or not (5 < Atlas.Services.Lighting.ClockTime) or not (Atlas.Config.vars.movement ~= "Tween" and 50 < Atlas.Player.Humanoid.WalkSpeed) then
          if p1 == "Mythic Meteor Shower" or not (p1 ~= "Free Royal Jelly Dispenser") or not (p1 ~= "Gummy Beacon") then
            if Atlas.Config.vars.movement ~= "Tween" then
              if not (Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))) then
                return false
              end
            else
              if p1 ~= "Strawberry Dispenser" then
                if p1 ~= "Honeyday Candles" then
                  if p1 ~= "Blueberry Dispenser" or Atlas.State.Gates.gates.BlueHQ then
                    return true
                  else
                    return false
                  end
                end
              end
              if Atlas.State.Gates.gates.RedHQ then
                if p1 ~= "Blueberry Dispenser" or Atlas.State.Gates.gates.BlueHQ then
                  return true
                else
                  return false
                end
              else
                return false
              end
            end
          end
          if p1 ~= "Strawberry Dispenser" then
            if p1 ~= "Honeyday Candles" then
              if p1 ~= "Blueberry Dispenser" or Atlas.State.Gates.gates.BlueHQ then
                return true
              else
                return false
              end
            end
          end
          if Atlas.State.Gates.gates.RedHQ then
            if p1 ~= "Blueberry Dispenser" or Atlas.State.Gates.gates.BlueHQ then
              return true
            else
              return false
            end
          else
            return false
          end
        else
          return false
        end
      else
        return false
      end
    end
  end)(v10, Atlas.Features.IsMonsterReady)
  v13 = function(p1)
    local v1, k
    if Atlas.Config.toys.printereggs then
      for k in pairs(Atlas.Config.toys.printereggs) do
        v1 = p1.Eggs[string.gsub(string.gsub(k, " Egg", ""), " ", "")]
        if v1 and 0 < v1 then
          return k
        end
      end
      return
    else
      return
    end
  end
  v15 = function()
    local k, v5, v6, v8
    k, v5, v6 = pairs(Atlas.State.Trackers.sprout)
    v8 = 0
    for k in k, v5, v6 do
      v8 = v8 + 1
    end
    return v8
  end
  v16 = function(ctx, p2, p3, p4, p5)
    local v1, pos, k, v, v12, k2, v2, v16, pos2, pos3, v21, v23
    local v24, dist
    local _forStack = {}
    local _pc = 3
    while _pc do
      if _pc <= 65 then
        if _pc <= 34 then
          if _pc <= 20 then
            if _pc <= 11 then
              if _pc <= 3 then
                k, v, v12 = pairs(p3)
                p3 = pos
                v21 = nil
                v23 = nil
                v24 = pos
                table.insert(_forStack, _prepGenIter(k, v, v12))
                _pc = 121
              else
                pos3 = v
                _pc = 25
              end
            else
              if _pc <= 15 then
                if dist and dist < p3 then
                  _pc = 20
                else
                  _pc = 121
                end
              else
                p3 = dist
                v21 = k
                v23 = v
                v24 = v1
                _pc = 121
              end
            end
          else
            if _pc <= 32 then
              if _pc <= 25 then
                if Atlas.Config.vars.movement ~= "Tween" then
                  _pc = 56
                else
                  _pc = 32
                end
              else
                dist = ((p2 - pos3)).magnitude
                v1 = nil
                if p3 then
                  _pc = 15
                else
                  _pc = 34
                end
              end
            else
              p3 = dist
              v21 = k
              v23 = v
              v24 = v1
              _pc = 121
            end
          end
        else
          if _pc <= 56 then
            if _pc <= 47 then
              if _pc <= 43 then
                dist = p4[p5][k]
                v1 = nil
                if p3 then
                  _pc = 15
                else
                  _pc = 34
                end
              else
                dist = nil
                if v1 then
                  _pc = 57
                else
                  _pc = 81
                end
              end
            else
              if _pc <= 50 then
                return
              else
                if p5 then
                  _pc = 43
                else
                  _pc = 82
                end
              end
            end
          else
            if _pc <= 63 then
              if _pc <= 57 then
                k2, v2, v16 = ipairs(v1)
                dist = 0
                table.insert(_forStack, _prepGenIter(k2, v2, v16))
                _pc = 80
              else
                table.remove(_forStack)
                if p3 then
                  _pc = 15
                else
                  _pc = 34
                end
              end
            else
              dist = dist + ((pos - pos2)).magnitude
              _pc = 80
            end
          end
        end
      else
        if _pc <= 93 then
          if _pc <= 80 then
            if _pc <= 72 then
              if _pc <= 69 then
                pos = v2.Position
                pos2 = k2 == 1
                if pos2 then
                  _pc = 72
                else
                  _pc = 75
                end
              else
                pos2 = p2
                _pc = 122
              end
            else
              if _pc <= 75 then
                pos2 = v1[k2 - 1].Position
                _pc = 65
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k2 = _gv0
                  v2 = _gv1
                  _pc = 69
                else
                  _pc = 63
                end
              end
            end
          else
            if _pc <= 82 then
              if _pc <= 81 then
                if p3 then
                  _pc = 15
                else
                  _pc = 34
                end
              else
                v1 = _R[114](ctx, p2, pos3, Atlas.Config.vars.cannon)
                if ctx.cancelled then
                  _pc = 50
                else
                  _pc = 47
                end
              end
            else
              return v21, v23, v24
            end
          end
        else
          if _pc <= 119 then
            if _pc <= 108 then
              if _pc <= 101 then
                pos3 = workspace.Toys["Gummy Bee Claimer"].Platform.Position
                _pc = 123
              else
                pos3 = k == "Glue Dispenser"
                if pos3 then
                  _pc = 101
                else
                  _pc = 11
                end
              end
            else
              if _pc <= 117 then
                if ctx.cancelled then
                  _pc = 119
                else
                  _pc = 108
                end
              else
                return
              end
            end
          else
            if _pc <= 122 then
              if _pc <= 121 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  k = _gv0
                  v = _gv1
                  _pc = 117
                else
                  _pc = 93
                end
              else
                if pos2 then
                  _pc = 65
                else
                  _pc = 75
                end
              end
            else
              if pos3 then
                _pc = 25
              else
                _pc = 11
              end
            end
          end
        end
      end
    end
  end
  v17 = (function(_c1_1)
    return function(ctx, p2)
      local v1, v2, v3, v5, v6, pos, v9
      v9 = {}
      pos = Atlas.Player.HRP.Position
      v5 = nil
      if Atlas.Config.vars.movement == "Walk" then
        local _useCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
        if _useCannon and Atlas.Config.vars.jumpshortcuts then
          v5 = _R[116].Both
        elseif _useCannon then
          v5 = _R[116].Cannon
        elseif Atlas.Config.vars.jumpshortcuts then
          v5 = _R[116].Jump
        else
          v5 = _R[116].Default
        end
      end
      v6 = nil
      if p2["Night Memory Match"] then
        pos = workspace.Toys["Night Memory Match"].Platform.Position
        p2["Night Memory Match"] = nil
        table.insert(v9, { Name = "Night Memory Match", Position = pos })
        v6 = "Night Memory Match"
      end
      while true do
        if next(p2) then
          if ctx.cancelled then
            return
          else
            v1, v2, v3 = _c1_1(ctx, pos, p2, v5, v6)
            if v1 then
              pos = v1 == "Glue Dispenser"
              if pos then
                pos = Atlas.Player.LocalPlayer.SpawnPos.Value.Position
                if not pos then
                  pos = v2
                end
              else
                pos = v2
              end
              p2[v1] = nil
              table.insert(v9, { Name = v1, Waypoints = v3, Position = v2 })
              v6 = v1
            else
              return
            end
          end
        else
          return v9
        end
      end
    end
  end)(v16)
  v18 = (function(_u1_1, _c1_2, _c1_3)
    return function(p1)
      local k, v, v4, v7, v8, v9, v10, v13, v14, v15, v16, v18
      local v19, v21
      local _forStack = {}
      local _pc = 212
      while _pc do
        if _pc <= 106 then
          if _pc <= 56 then
            if _pc <= 31 then
              if _pc <= 13 then
                if _pc <= 5 then
                  if _pc <= 2 then
                    v10 = v[3]
                    if v14 then
                      _pc = 92
                    else
                      _pc = 60
                    end
                  else
                    v7 = os.time() - v21
                    v14 = nil
                    if v7 < v18 then
                      _pc = 181
                    else
                      _pc = 2
                    end
                  end
                else
                  v18 = v[1]
                  v19 = v[2]
                  if k ~= "Sticker Printer" then
                    _pc = 194
                  else
                    _pc = 178
                  end
                end
              else
                if _pc <= 20 then
                  if _pc <= 17 then
                    v21 = p1.ToyPlaytimes[k]
                    if v19 then
                      _pc = 169
                    else
                      _pc = 191
                    end
                  else
                    v21 = p1.ToyTimes[k]
                    if v19 then
                      _pc = 169
                    else
                      _pc = 191
                    end
                  end
                else
                  v7 = _c1_3(k)
                  v14 = not v7
                  if v7 then
                    _pc = 133
                  else
                    _pc = 91
                  end
                end
              end
            else
              if _pc <= 47 then
                if _pc <= 46 then
                  if _pc <= 37 then
                    v13 = math.min(v13, 30)
                    _pc = 213
                  else
                    if v13 then
                      _pc = 37
                    else
                      _pc = 50
                    end
                  end
                else
                  if v8 == "Red" then
                    _pc = 46
                  else
                    _pc = 85
                  end
                end
              else
                if _pc <= 50 then
                  if _pc <= 49 then
                    if v9 then
                      _pc = 46
                    else
                      _pc = 85
                    end
                  else
                    v13 = 30
                    _pc = 186
                  end
                else
                  v7 = (tonumber(p1.Eggs and p1.Eggs.Gumdrops) or 0) <= 0
                  _pc = 214
                end
              end
            end
          else
            if _pc <= 85 then
              if _pc <= 64 then
                if _pc <= 62 then
                  if _pc <= 60 then
                    v7 = k == "Glue Dispenser"
                    if v7 then
                      _pc = 56
                    else
                      _pc = 106
                    end
                  else
                    v13 = 30
                    _pc = 186
                  end
                else
                  v13 = math.min(v13, 300)
                  _pc = 215
                end
              else
                if _pc <= 78 then
                  if _pc <= 71 then
                    v10 = workspace.Toys[k]
                    v7, v8 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v10)
                    v9 = not v7
                    if v7 then
                      _pc = 47
                    else
                      _pc = 49
                    end
                  else
                    v13 = math.min(v13, v14)
                    _pc = 216
                  end
                else
                  v15[k] = v10.Platform.Position
                  v16 = true
                  _pc = 186
                end
              end
            else
              if _pc <= 92 then
                if _pc <= 91 then
                  if _pc <= 90 then
                    if v13 then
                      _pc = 64
                    else
                      _pc = 111
                    end
                  else
                    if v14 then
                      _pc = 90
                    else
                      _pc = 71
                    end
                  end
                else
                  if v13 then
                    _pc = 78
                  else
                    _pc = 108
                  end
                end
              else
                if _pc <= 98 then
                  if v13 then
                    _pc = 113
                  else
                    _pc = 62
                  end
                else
                  v7 = k == "Sticker Printer"
                  if v7 and not _c1_2(p1) then
                    _pc = 98
                  else
                    _pc = 31
                  end
                end
              end
            end
          end
        else
          if _pc <= 181 then
            if _pc <= 138 then
              if _pc <= 113 then
                if _pc <= 111 then
                  if _pc <= 108 then
                    v13 = v14
                    _pc = 186
                  else
                    v13 = 300
                    _pc = 186
                  end
                else
                  v13 = math.min(v13, 30)
                  _pc = 217
                end
              else
                if _pc <= 135 then
                  if _pc <= 133 then
                    if v10 and not Atlas.ClientStatCache(Atlas.Modules.StatReqs, p1, v10) then
                      _pc = 90
                    else
                      _pc = 71
                    end
                  else
                    v21 = p1.ToyTimes[k]
                    if v19 then
                      _pc = 169
                    else
                      _pc = 191
                    end
                  end
                else
                  v7 = Atlas.ClientStatCache(Atlas.Modules.StatTools.GetTotalPlaytime, p1, true)
                  if v7 then
                    _pc = 171
                  else
                    _pc = 166
                  end
                end
              end
            else
              if _pc <= 169 then
                if _pc <= 166 then
                  if _pc <= 164 then
                    v14 = v19 - v7
                    _pc = 2
                  else
                    v7 = 0
                    _pc = 171
                  end
                else
                  if v21 then
                    _pc = 138
                  else
                    _pc = 191
                  end
                end
              else
                if _pc <= 178 then
                  if _pc <= 171 then
                    v7 = v7 - v21
                    v14 = nil
                    if v7 < v19 then
                      _pc = 164
                    else
                      _pc = 2
                    end
                  else
                    v21 = p1.SystemTimes.StickerPrinter
                    if v19 then
                      _pc = 169
                    else
                      _pc = 191
                    end
                  end
                else
                  v14 = v18 - v7
                  _pc = 2
                end
              end
            end
          else
            if _pc <= 212 then
              if _pc <= 191 then
                if _pc <= 187 then
                  if _pc <= 186 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 13
                    else
                      _pc = 193
                    end
                  else
                    if p1.ToyPlaytimes then
                      _pc = 17
                    else
                      _pc = 20
                    end
                  end
                else
                  v14 = nil
                  if v21 then
                    _pc = 5
                  else
                    _pc = 2
                  end
                end
              else
                if _pc <= 194 then
                  if _pc <= 193 then
                    return v16, v13, v15
                  else
                    if v19 then
                      _pc = 187
                    else
                      _pc = 135
                    end
                  end
                else
                  v15 = {}
                  k, v, v4 = pairs(_u1_1[1][_u1_1[2]])
                  v13 = nil
                  v16 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v4))
                  _pc = 186
                end
              end
            else
              if _pc <= 215 then
                if _pc <= 214 then
                  if _pc <= 213 then
                    if v13 then
                      _pc = 186
                    else
                      _pc = 50
                    end
                  else
                    if v7 then
                      _pc = 98
                    else
                      _pc = 106
                    end
                  end
                else
                  if v13 then
                    _pc = 186
                  else
                    _pc = 111
                  end
                end
              else
                if _pc <= 216 then
                  if v13 then
                    _pc = 186
                  else
                    _pc = 108
                  end
                else
                  if v13 then
                    _pc = 186
                  else
                    _pc = 62
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), v13, v12)
  Atlas.Features.DoToy = (function(_c1_1, _c1_2, _c1_3)
    return function(ctx, p2)
      local k, v3, now, now2, now3, now4, v10, v29, name, v31, v32, v34
      if p2.Name ~= "Glue Dispenser" and ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
        return true
      else
        name = p2.Name
        if name ~= "Sticker Printer" then
          Atlas.UI.Console.status(v29, "Doing", p2.Name)
          now3 = nil
          if not (name ~= "Glue Dispenser" or Atlas.Movement.SpecialActions["Glue Dispenser"](ctx, p2.Position)) then
            return true
          end
        else
          k = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          now3 = _c1_1(k)
          if now3 then
            Atlas.UI.Console.status(nil, "Doing", name, "(" .. now3 .. ")")
          else
            return "skip"
          end
        end
        if name ~= "Glue Dispenser" then
          if Atlas.Movement.WalkTo(ctx, p2.Position, name, p2.Waypoints, true) then
            if name == "Sticker Printer" then
              Atlas.Events.StickerPrinterActivate:FireServer(now3)
              k = Atlas.Runtime.getUpvalue(require(Atlas.Services.ReplicatedStorage.Stickers.StickerPrinters.StickerPrinterAnimator).RunTest, 1)
              if type(k) ~= "table" then
                return
              end
              now2 = os.clock()
              while true do
                if k.IsAnimating or not (os.clock() - now2 < 5) then
                  return
                elseif ctx.cancelled then
                  return true
                else
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
              end
            end
          else
            return true
          end
        end
        v34 = workspace.Toys and workspace.Toys:FindFirstChild(name)
        if not v34 then
          return
        end
        v31, v32 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v34)
        now2 = v31
        now3 = v32
        if now2 then
          if now3 ~= "Red" then
            v10 = 0
            if name == "Sprout Summoner" then
              v10 = 0
              if Atlas.Config.sprouts.enabled then
                k, v3, now = pairs(Atlas.State.Trackers.sprout)
                v10 = 0
                for k in k, v3, now do
                  v10 = v10 + 1
                end
              end
            end
            v31 = Atlas.ClientStatCache
            k = Atlas.Modules
            if not not v10 then
              v31(k.Toys, Atlas.Player.LocalPlayer, v34)
              if name == "Ant Pass Dispenser" or name == "Free Ant Pass Dispenser" then
                if name == "Free Ant Pass Dispenser" and Atlas.State.Timers and Atlas.State.Timers.antchallenge then
                  Atlas.State.Timers.antchallenge()
                end
                return
              elseif name ~= "Robo Pass Dispenser" and name ~= "Free Robo Pass Dispenser" then
                if name ~= "Blue Portal" then
                  if name ~= "Red Portal" then
                    if now2 then
                      local _toyWaitStart = os.clock()
                      while now3 ~= "Red" and (os.clock() - _toyWaitStart < 4) do
                        if ctx.cancelled then
                          return true
                        else
                          v31, v32 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v34)
                          now3 = v32
                          Atlas.Services.RunService.Heartbeat:Wait()
                          if not v31 then
                            break
                          end
                        end
                      end
                    end
                    if not (name ~= "Honey Wreath" and (name ~= "Beesmas Feast" and name ~= "Honeyday Candles" and not (name == "Samovar") and name ~= "Stockings" and name ~= "Onett's Lid Art")) then
                      Atlas.TaskManager.task1.priority = 0
                      now3 = os.clock()
                      if name ~= "Stockings" then
                        while true do
                          now4 = nil
                          if not ctx.cancelled then
                            k = os.clock() - now3
                            v3 = name == "Beesmas Feast"
                            if v3 then
                              v3 = 10
                              if not v3 then
                                v3 = 5
                              end
                            else
                              v3 = 5
                            end
                            now4 = nil
                            if k < v3 then
                              now4 = nil
                              if Atlas.Services.RunService.Heartbeat:Wait() then
                                do
                                  local _cs = Atlas.Runtime.getUpvalue(Atlas.Modules.CameraCutScenes, 3)
                                  now4 = (type(_cs) == "table") and _cs[1] or nil
                                end
                                if now4 then
                                  k = not now4.Completed
                                  if k then
                                    k = name ~= "Beesmas Feast"
                                    if not ((k or now4.ShowDur == 0.41) and os.time() - now4.StartTick < 5) then
                                      continue
                                    end
                                  else
                                    continue
                                  end
                                else
                                  k = now4
                                  if k then
                                    k = name ~= "Beesmas Feast"
                                    if not ((k or now4.ShowDur == 0.41) and os.time() - now4.StartTick < 5) then
                                      continue
                                    end
                                  else
                                    continue
                                  end
                                end
                              end
                            end
                          end
                          break
                        end
                        if now4 then
                          now = os.clock()
                          while not (ctx.cancelled or now4.Completed or not (os.clock() - now < 5)) do
                            Atlas.Services.RunService.Heartbeat:Wait()
                          end
                        end
                        now3 = os.clock()
                      end
                      now = {
                          origin = Atlas.Player.HRP.Position,
                          range = 25,
                          loot = true,
                          loot2 = true,
                          ignoreflower = true,
                          ignorefield = true,
                          ignoremask = true,
                          ignoremats = true,
                          ignoreprio = true,
                          ignorestatus = true,
                        }
                      now4 = nil
                      if name ~= "Onett's Lid Art" then
                        now.ignoreheight = true
                        now4 = nil
                      end
                      while not (ctx.cancelled or not (os.clock() - now3 < 5) or not Atlas.Services.RunService.Heartbeat:Wait()) do
                        if _c1_2("toys", now) then
                          if name == "Stockings" then
                            task.wait(0.25)
                          end
                          now4 = os.clock()
                          if now4 then
                            if not (0.25 < os.clock() - now4) then
                              continue
                            end
                          else
                            continue
                          end
                        elseif now4 then
                          if not (0.25 < os.clock() - now4) then
                            continue
                          end
                        else
                          continue
                        end
                        break
                      end
                      if ctx.cancelled then
                        return true
                      else
                        Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.toys
                        return
                      end
                    end
                  else
                    return
                  end
                else
                  return
                end
              else
                if name == "Free Robo Pass Dispenser" and Atlas.State.Timers and Atlas.State.Timers.rbcstart then
                  Atlas.State.Timers.rbcstart()
                end
                return
              end
            end
            if name ~= "Snow Machine" then
              if name ~= "Honeystorm" then
                if string.find(name, "Memory Match", 1, true) then
                  now = os.clock()
                  while not (ctx.cancelled or not (os.clock() - now < 2)) do
                    Atlas.Services.RunService.Heartbeat:Wait()
                  end
                  if ctx.cancelled then
                    return true
                  else
                    return
                  end
                elseif name ~= "Sprout Summoner" or not Atlas.Config.sprouts.enabled then
                  if name ~= "Free Robo Pass Dispenser" then
                    if name == "Free Ant Pass Dispenser" then
                      Atlas.State.Timers.antchallenge()
                    end
                  else
                    Atlas.State.Timers.rbcstart()
                  end
                  return
                else
                  now = os.clock()
                  while not (ctx.cancelled or not (_c1_3() <= v10 and os.clock() - now < 2)) do
                    Atlas.Services.RunService.Heartbeat:Wait()
                  end
                  if ctx.cancelled then
                    return true
                  elseif v10 < _c1_3() then
                    return true
                  else
                    return
                  end
                end
              else
                Atlas.Movement.GetFieldAtPos("Clover Field")
                Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.puffshrooms
                now3 = os.clock()
                now4 = nil
                now = {
                  loot = true,
                  loot2 = true,
                  ignoremask = true,
                  ignoremats = true,
                  ignoreconvert = true,
                  ignorestatus = true,
                }
                while not (ctx.cancelled or not (os.clock() - now3 < 35) or not Atlas.Services.RunService.Heartbeat:Wait()) do
                  if _c1_2("toys", now) then
                    now4 = os.clock()
                    if now4 then
                      if not (4 < os.clock() - now4) then
                        continue
                      end
                    else
                      continue
                    end
                  elseif now4 then
                    if not (4 < os.clock() - now4) then
                      continue
                    end
                  else
                    continue
                  end
                  break
                end
                if ctx.cancelled then
                  return true
                else
                  Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.toys
                  return
                end
              end
            else
              Atlas.Movement.GetFieldAtPos("Blue Flower Field")
              Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.puffshrooms
              Atlas.State.WorldObjects.sprout["6087969886"] = true
              now3 = os.clock()
              now4 = nil
              now = {
                loot = true,
                ignoremask = true,
                ignoremats = true,
                ignoreconvert = true,
                ignorestatus = true,
              }
              while not (ctx.cancelled or not (os.clock() - now3 < 35 and Atlas.Services.RunService.Heartbeat:Wait())) do
                if _c1_2("toys", now) then
                  now4 = os.clock()
                  if now4 then
                    if not (4 < os.clock() - now4) then
                      continue
                    end
                  else
                    continue
                  end
                elseif now4 then
                  if not (4 < os.clock() - now4) then
                    continue
                  end
                else
                  continue
                end
                break
              end
              if Atlas.Config.autofarm.prioritytokens and not Atlas.Config.autofarm.prioritytokens["6087969886"] then
                Atlas.State.WorldObjects.sprout["6087969886"] = nil
              end
              if ctx.cancelled then
                return true
              else
                Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.toys
                if 0 --[[vm_key_Dp]] + 356760789 == 356760792 then
                end
                return
              end
            end
          else
            return "skip"
          end
        else
          return "skip"
        end
      end
    end
  end)(v13, Atlas.Features.SetTaskContext, v15)
  Atlas.State.Timers.toys = (function(_u1_1, _c1_2, _u1_3, _c1_4, _c1_5)
    return function(p1, p2)
      local v4, cooldown, playtimeCooldown, v7, v8, v9, v10, v12
      local _pc_3 = 596
      while _pc_3 do
        if _pc_3 <= 320 then
          if _pc_3 <= 139 then
            if _pc_3 <= 77 then
              if _pc_3 <= 36 then
                if _pc_3 <= 21 then
                  if _pc_3 <= 11 then
                    if _pc_3 <= 5 then
                      if Atlas.TaskManager.priority.toys <= Atlas.TaskManager.task1.priority then
                        _pc_3 = 523
                      else
                        _pc_3 = 510
                      end
                    else
                      Atlas.TaskManager.context.cancelled = true
                      _pc_3 = 553
                    end
                  else
                    v7 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                    if (p1 ~= "Glue Dispenser" or (tonumber(v7.Eggs and v7.Eggs.Gumdrops) or 0) > 0) and (p1 ~= "Sticker Printer" or _c1_4(v7)) then
                      _pc_3 = 233
                    else
                      _pc_3 = 27
                    end
                  end
                else
                  if _pc_3 <= 27 then
                    v12 = os.clock() + 30
                    if _u1_1[1][_u1_1[2]] then
                      _pc_3 = 367
                    else
                      _pc_3 = 401
                    end
                  else
                    playtimeCooldown = os.clock() + 300
                    if _u1_1[1][_u1_1[2]] then
                      _pc_3 = 60
                    else
                      _pc_3 = 70
                    end
                  end
                end
              else
                if _pc_3 <= 72 then
                  if _pc_3 <= 70 then
                    if _pc_3 <= 60 then
                      v4 = math.min(_u1_1[1][_u1_1[2]], playtimeCooldown)
                      if v4 then
                        _pc_3 = 72
                      else
                        _pc_3 = 70
                      end
                    else
                      _u1_1[1][_u1_1[2]] = playtimeCooldown
                      return
                    end
                  else
                    playtimeCooldown = v4
                    _pc_3 = 70
                  end
                else
                  if _pc_3 <= 75 then
                    if p1 ~= "Sticker Printer" then
                      _pc_3 = 198
                    else
                      _pc_3 = 196
                    end
                  else
                    return
                  end
                end
              end
            else
              if _pc_3 <= 106 then
                if _pc_3 <= 98 then
                  if _pc_3 <= 94 then
                    if _pc_3 <= 89 then
                      playtimeCooldown = os.time() - v4
                      if v4 then
                        _pc_3 = 94
                      else
                        _pc_3 = 98
                      end
                    else
                      if playtimeCooldown < cooldown.Value and _u1_1[1][_u1_1[2]] < os.clock() + cooldown.Value - playtimeCooldown then
                        _pc_3 = 77
                      else
                        _pc_3 = 98
                      end
                    end
                  else
                    _u1_1[1][_u1_1[2]] = nil
                    if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.toys <= Atlas.TaskManager.task1.priority then
                      _pc_3 = 176
                    else
                      _pc_3 = 162
                    end
                  end
                else
                  if _pc_3 <= 104 then
                    v4 = v12
                    if v12 then
                      _pc_3 = 139
                    else
                      _pc_3 = 98
                    end
                  else
                    v12 = v7.ToyPlaytimes
                    if v12 then
                      _pc_3 = 125
                    else
                      _pc_3 = 104
                    end
                  end
                end
              else
                if _pc_3 <= 125 then
                  if _pc_3 <= 108 then
                    v8 = Atlas.ClientStatCache(Atlas.Modules.StatTools.GetTotalPlaytime, v7, true)
                    if v8 then
                      _pc_3 = 136
                    else
                      _pc_3 = 217
                    end
                  else
                    v12 = v7.ToyPlaytimes[p1]
                    _pc_3 = 597
                  end
                else
                  if _pc_3 <= 136 then
                    v4 = v8 - v12
                    if v12 then
                      _pc_3 = 139
                    else
                      _pc_3 = 98
                    end
                  else
                    if v4 < playtimeCooldown.Value and _u1_1[1][_u1_1[2]] < os.clock() + playtimeCooldown.Value - v4 then
                      _pc_3 = 209
                    else
                      _pc_3 = 98
                    end
                  end
                end
              end
            end
          else
            if _pc_3 <= 233 then
              if _pc_3 <= 209 then
                if _pc_3 <= 196 then
                  if _pc_3 <= 176 then
                    if _pc_3 <= 162 then
                      return
                    else
                      Atlas.TaskManager.context.cancelled = true
                      _pc_3 = 162
                    end
                  else
                    v4 = v7.SystemTimes.StickerPrinter
                    if v4 then
                      _pc_3 = 89
                    else
                      _pc_3 = 220
                    end
                  end
                else
                  if _pc_3 <= 198 then
                    v4 = v7.ToyTimes[p1]
                    if v4 then
                      _pc_3 = 89
                    else
                      _pc_3 = 220
                    end
                  else
                    return
                  end
                end
              else
                if _pc_3 <= 220 then
                  if _pc_3 <= 217 then
                    v8 = 0
                    _pc_3 = 136
                  else
                    playtimeCooldown = v4
                    if v4 then
                      _pc_3 = 94
                    else
                      _pc_3 = 98
                    end
                  end
                else
                  if _pc_3 <= 232 then
                    if playtimeCooldown then
                      _pc_3 = 106
                    else
                      _pc_3 = 75
                    end
                  else
                    if _c1_5(p1) and not (v9 and not Atlas.ClientStatCache(Atlas.Modules.StatReqs, v7, v9)) then
                      _pc_3 = 232
                    else
                      _pc_3 = 36
                    end
                  end
                end
              end
            else
              if _pc_3 <= 292 then
                if _pc_3 <= 267 then
                  if _pc_3 <= 255 then
                    if _pc_3 <= 249 then
                      Atlas.TaskManager.context.cancelled = true
                      _pc_3 = 267
                    else
                      if Atlas.TaskManager.task1.name ~= "windshrine" then
                        _pc_3 = 267
                      else
                        _pc_3 = 292
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_3 <= 273 then
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 267
                  else
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 267
                  end
                end
              else
                if _pc_3 <= 306 then
                  if _pc_3 <= 294 then
                    if Atlas.TaskManager.task1.name ~= "toys" and Atlas.TaskManager.task1.name ~= "stacker" and Atlas.TaskManager.task1.name ~= "dappershop" then
                      _pc_3 = 306
                    else
                      _pc_3 = 273
                    end
                  else
                    if Atlas.TaskManager.task1.name == "nectarcondenser" then
                      _pc_3 = 249
                    else
                      _pc_3 = 255
                    end
                  end
                else
                  if _pc_3 <= 319 then
                    if v9 then
                      _pc_3 = 352
                    else
                      _pc_3 = 349
                    end
                  else
                    playtimeCooldown = not cooldown
                    if cooldown then
                      _pc_3 = 319
                    else
                      _pc_3 = 355
                    end
                  end
                end
              end
            end
          end
        else
          if _pc_3 <= 440 then
            if _pc_3 <= 378 then
              if _pc_3 <= 349 then
                if _pc_3 <= 343 then
                  if _pc_3 <= 342 then
                    if _pc_3 <= 335 then
                      cooldown = v10:FindFirstChild("Cooldown")
                      _pc_3 = 320
                    else
                      if playtimeCooldown then
                        _pc_3 = 558
                      else
                        _pc_3 = 343
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_3 <= 344 then
                    cooldown = { Value = 3600 }
                    if cooldown then
                      _pc_3 = 320
                    else
                      _pc_3 = 335
                    end
                  else
                    if cooldown then
                      _pc_3 = 464
                    else
                      _pc_3 = 342
                    end
                  end
                end
              else
                if _pc_3 <= 367 then
                  if _pc_3 <= 355 then
                    if _pc_3 <= 352 then
                      v9 = require(v9)
                      if cooldown then
                        _pc_3 = 464
                      else
                        _pc_3 = 342
                      end
                    else
                      playtimeCooldown = v10:FindFirstChild("PlaytimeCooldown")
                      if v9 then
                        _pc_3 = 352
                      else
                        _pc_3 = 349
                      end
                    end
                  else
                    v10 = math.min(_u1_1[1][_u1_1[2]], v12)
                    if v10 then
                      _pc_3 = 378
                    else
                      _pc_3 = 401
                    end
                  end
                else
                  if _pc_3 <= 375 then
                    if _u1_1[1][_u1_1[2]] then
                      _pc_3 = 21
                    else
                      _pc_3 = 385
                    end
                  else
                    v12 = v10
                    _pc_3 = 401
                  end
                end
              end
            else
              if _pc_3 <= 401 then
                if _pc_3 <= 388 then
                  if _pc_3 <= 385 then
                    if _pc_3 <= 384 then
                      return
                    else
                      return
                    end
                  else
                    v10 = workspace.Toys[p1]
                    v9 = v10:FindFirstChild("Requirements")
                    if p1 ~= "Sticker Printer" then
                      _pc_3 = 335
                    else
                      _pc_3 = 344
                    end
                  end
                else
                  if _pc_3 <= 396 then
                    _u1_3[1][_u1_3[2]][p1] = v10
                    _c1_2[p1] = v10
                    if Atlas.TaskManager.tasks.toys then
                      _pc_3 = 375
                    else
                      _pc_3 = 384
                    end
                  else
                    _u1_1[1][_u1_1[2]] = v12
                    return
                  end
                end
              else
                if _pc_3 <= 417 then
                  if _pc_3 <= 403 then
                    _u1_3[1][_u1_3[2]][p1] = nil
                    _c1_2[p1] = v8
                    if Atlas.TaskManager.task1 then
                      _pc_3 = 294
                    else
                      _pc_3 = 267
                    end
                  else
                    return
                  end
                else
                  if _pc_3 <= 418 then
                    if Atlas.TaskManager.task1.name ~= "toys" and Atlas.TaskManager.task1.name ~= "stacker" then
                      _pc_3 = 440
                    else
                      _pc_3 = 11
                    end
                  else
                    if Atlas.TaskManager.task1.name ~= "dappershop" then
                      _pc_3 = 488
                    else
                      _pc_3 = 551
                    end
                  end
                end
              end
            end
          else
            if _pc_3 <= 551 then
              if _pc_3 <= 510 then
                if _pc_3 <= 477 then
                  if _pc_3 <= 464 then
                    if _pc_3 <= 456 then
                      v10 = { nil, playtimeCooldown.Value, v9 }
                      _pc_3 = 396
                    else
                      v10 = { cooldown.Value, nil, v9 }
                      if v10 then
                        _pc_3 = 396
                      else
                        _pc_3 = 456
                      end
                    end
                  else
                    return
                  end
                else
                  if _pc_3 <= 488 then
                    if Atlas.TaskManager.task1.name ~= "nectarcondenser" then
                      _pc_3 = 537
                    else
                      _pc_3 = 589
                    end
                  else
                    return
                  end
                end
              else
                if _pc_3 <= 537 then
                  if _pc_3 <= 523 then
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 510
                  else
                    if Atlas.TaskManager.task1.name ~= "windshrine" then
                      _pc_3 = 553
                    else
                      _pc_3 = 591
                    end
                  end
                else
                  if _pc_3 <= 544 then
                    _u1_1[1][_u1_1[2]] = v9
                    _u1_3[1][_u1_3[2]] = _c1_2
                    Atlas.TaskManager.tasks.toys = true
                    if Atlas.TaskManager.task1 then
                      _pc_3 = 5
                    else
                      _pc_3 = 477
                    end
                  else
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 553
                  end
                end
              end
            else
              if _pc_3 <= 587 then
                if _pc_3 <= 579 then
                  if _pc_3 <= 558 then
                    if _pc_3 <= 553 then
                      return
                    else
                      if cooldown then
                        _pc_3 = 464
                      else
                        _pc_3 = 456
                      end
                    end
                  else
                    _u1_1[1][_u1_1[2]] = nil
                    _u1_3[1][_u1_3[2]] = {}
                    Atlas.TaskManager.tasks.toys = nil
                    if Atlas.TaskManager.task1 then
                      _pc_3 = 418
                    else
                      _pc_3 = 417
                    end
                  end
                else
                  if _pc_3 <= 586 then
                    if p2 then
                      _pc_3 = 388
                    else
                      _pc_3 = 403
                    end
                  else
                    if p1 ~= "toggle" then
                      _pc_3 = 586
                    else
                      _pc_3 = 579
                    end
                  end
                end
              else
                if _pc_3 <= 591 then
                  if _pc_3 <= 589 then
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 553
                  else
                    Atlas.TaskManager.context.cancelled = true
                    _pc_3 = 553
                  end
                else
                  if _pc_3 <= 596 then
                    if p1 ~= "toggle" or not p2 then
                      _pc_3 = 587
                    else
                      _pc_3 = 544
                    end
                  else
                    if v12 then
                      _pc_3 = 108
                    else
                      _pc_3 = 104
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 8), _R[7], _openUpv(_uv, _R, 6), v13, v12)

  -- === Task: toys ===
  v145 = (function(_u1_1, _u1_2, _u1_3, _c1_4, _c1_5)
    return function(ctx, p2)
      local v1, v2, item, v4, v5, v19, v20, v21
      if not p2 and Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
        return
      end
      if not p2 then
        if ctx.nointerrupt then
          v1 = Atlas.Config.toys.intwhitelist
          v2 = not v1
          if v1 then
            v2 = not Atlas.Config.toys.intwhitelist.Toys
          end
          if v2 then
            if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
              return
            else
              v1 = _u1_2[1][_u1_2[2]]["Wealth Clock"]
              if v1 then
                item = v1[2]
                v20 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                v4 = v20.ToyPlaytimes
                if v4 then
                  v4 = v20.ToyPlaytimes["Wealth Clock"]
                end
                v2 = v1[3]
                if v4 then
                  p2 = Atlas.ClientStatCache(Atlas.Modules.StatTools.GetTotalPlaytime, v20, true)
                  if not p2 then
                    p2 = 0
                  end
                  v1 = p2 - v4
                  if v1 < item then
                    v5 = os.clock() + (item - v1)
                    if _u1_1[1][_u1_1[2]] then
                      item = math.min(_u1_1[1][_u1_1[2]], v5)
                      if item then
                        v5 = item
                      end
                    end
                    _u1_1[1][_u1_1[2]] = v5
                    return
                  end
                end
                if Atlas.ClientStatCache(Atlas.Modules.StatReqs, v20, v2) then
                  v4 = workspace.Toys["Wealth Clock"]
                  v1, v2 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v4)
                  if v1 and v2 ~= "Red" then
                    if Atlas.Features.DoToy(ctx, { Name = "Wealth Clock", Position = v4.Platform.Position }) then
                      return true
                    end
                  else
                    item = os.clock() + 30
                    if _u1_1[1][_u1_1[2]] then
                      v1 = math.min(_u1_1[1][_u1_1[2]], item)
                      if v1 then
                        item = v1
                      end
                    end
                    _u1_1[1][_u1_1[2]] = item
                    return
                  end
                else
                  item = os.clock() + 300
                  if _u1_1[1][_u1_1[2]] then
                    item = math.min(_u1_1[1][_u1_1[2]], item)
                  end
                  _u1_1[1][_u1_1[2]] = item
                  return
                end
              end
              return
            end
          end
        end
        if _u1_3[1][_u1_3[2]] and os.clock() < _u1_3[1][_u1_3[2]] then
          return
        else
          _u1_3[1][_u1_3[2]] = v21
          v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          v19, v20, v21 = _c1_4(v2)
          v1 = v20
          if v19 then
            v2 = _c1_5(ctx, v21)
            if v2 then
              for v2, item in ipairs(v2) do
                if ctx.cancelled then
                  return true
                else
                  v19 = Atlas.Features.DoToy(ctx, item)
                  if v19 ~= "skip" then
                    if v19 then
                      return true
                    end
                  end
                end
              end
              v2 = os.clock()
              if not v1 then
                v1 = 300
              end
              _u1_3[1][_u1_3[2]] = v2 + v1
              return true
            else
              return
            end
          else
            v2 = os.clock()
            if not v1 then
              v1 = 300
            end
            _u1_3[1][_u1_3[2]] = v2 + v1
            return
          end
        end
      end
      if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
        return
      else
        v1 = _u1_2[1][_u1_2[2]]["Wealth Clock"]
        if v1 then
          item = v1[2]
          v20 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          v4 = v20.ToyPlaytimes
          if v4 then
            v4 = v20.ToyPlaytimes["Wealth Clock"]
          end
          v2 = v1[3]
          if v4 then
            p2 = Atlas.ClientStatCache(Atlas.Modules.StatTools.GetTotalPlaytime, v20, true)
            if not p2 then
              p2 = 0
            end
            v1 = p2 - v4
            if v1 < item then
              v5 = os.clock() + (item - v1)
              if _u1_1[1][_u1_1[2]] then
                item = math.min(_u1_1[1][_u1_1[2]], v5)
                if item then
                  v5 = item
                end
              end
              _u1_1[1][_u1_1[2]] = v5
              return
            end
          end
          if Atlas.ClientStatCache(Atlas.Modules.StatReqs, v20, v2) then
            v4 = workspace.Toys["Wealth Clock"]
            v1, v2 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v4)
            if v1 and v2 ~= "Red" then
              if Atlas.Features.DoToy(ctx, { Name = "Wealth Clock", Position = v4.Platform.Position }) then
                return true
              end
            else
              item = os.clock() + 30
              if _u1_1[1][_u1_1[2]] then
                v1 = math.min(_u1_1[1][_u1_1[2]], item)
                if v1 then
                  item = v1
                end
              end
              _u1_1[1][_u1_1[2]] = item
              return
            end
          else
            item = os.clock() + 300
            if _u1_1[1][_u1_1[2]] then
              item = math.min(_u1_1[1][_u1_1[2]], item)
            end
            _u1_1[1][_u1_1[2]] = item
            return
          end
        end
        return
      end
    end
  end)(_openUpv(_uv, _R, 9), _openUpv(_uv, _R, 6), _openUpv(_uv, _R, 8), v18, v17)
  Atlas.TaskManager:Add("toys", v145, nil, "toys", { "passive" })
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 9)
  _R[6] = nil
  Atlas.State.Timers.dappershop = (function(_u1_1)
    return function()
      _u1_1[1][_u1_1[2]] = nil
      Atlas.TaskManager:Cancel("dappershop", Atlas.Config.misc.bqbuy, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: dappershop ===
  v145 = (function(_u1_1)
    return function(p1)
      local k, v, v7, v2, v10, v11, val, i, item, v43
      local _forStack = {}
      local _pc = 14
      while _pc do
        if _pc <= 207 then
          if _pc <= 132 then
            if _pc <= 55 then
              if _pc <= 19 then
                if _pc <= 14 then
                  if _pc <= 1 then
                    if p1.nointerrupt then
                      _pc = 164
                    else
                      _pc = 351
                    end
                  else
                    if Atlas.Config.toys.enabled and Atlas.Config.misc.bqbuy2 and not (_u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]]) then
                      _pc = 1
                    else
                      _pc = 19
                    end
                  end
                else
                  return
                end
              else
                if _pc <= 54 then
                  if v7 then
                    _pc = 94
                  else
                    _pc = 175
                  end
                else
                  _u1_1[1][_u1_1[2]] = nil
                  local _apReserved = (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and tonumber(Atlas.State.AutoProgReservedHoney)) or 0
                  val = math.max(0, Atlas.Player.LocalPlayer.CoreStats.Honey.Value - _apReserved)
                  v43 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                  if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and type(v43) == "table" and type(v43.Beequips) == "table" then
                    local _stor = type(v43.Beequips.Storage) == "table" and #v43.Beequips.Storage or 0
                    local _storCap = tonumber(v43.Beequips.StorageSize) or 10
                    if _stor >= _storCap then
                      _u1_1[1][_u1_1[2]] = os.clock() + 300
                      return
                    end
                  end
                  v7 = table.pack(Atlas.ClientStatCache(Atlas.Modules.CyclingShopTools.GetCache))
                  do local _i, _s, _c = pairs(table.unpack(v7, 1, v7.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 175
                end
              end
            else
              if _pc <= 105 then
                if _pc <= 94 then
                  if _pc <= 83 then
                    v7 = Atlas.Config.misc.bqbuy2[v.DisplayName]
                    if string.match(k, "%d+") ~= "1" then
                      _pc = 54
                    else
                      _pc = 105
                    end
                  else
                    if v7[1] and v.CycleCount < v.CycleLimit and v7[2] < v.Packs[1].Quality * 5 and tonumber(string.match(k, "%d+")) <= Atlas.Config.misc.dapperslots then
                      _pc = 327
                    else
                      _pc = 175
                    end
                  end
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + (v.NextUpdate - os.time()) + 2
                  if v7 then
                    _pc = 94
                  else
                    _pc = 175
                  end
                end
              else
                if _pc <= 131 then
                  return
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + 300
                  return
                end
              end
            end
          else
            if _pc <= 164 then
              if _pc <= 159 then
                if _pc <= 151 then
                  if _pc <= 140 then
                    return
                  else
                    if Atlas.Config.toys.intwhitelist.Toys then
                      _pc = 351
                    else
                      _pc = 140
                    end
                  end
                else
                  table.remove(_forStack)
                  if _u1_1[1][_u1_1[2]] then
                    _pc = 131
                  else
                    _pc = 132
                  end
                end
              else
                if _pc <= 163 then
                  return
                else
                  if Atlas.Config.toys.intwhitelist then
                    _pc = 151
                  else
                    _pc = 163
                  end
                end
              end
            else
              if _pc <= 199 then
                if _pc <= 196 then
                  if _pc <= 175 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 83
                    else
                      _pc = 159
                    end
                  else
                    v11 = val < v2.Amount
                    _pc = 352
                  end
                else
                  v10 = false
                  _pc = 258
                end
              else
                if _pc <= 202 then
                  do local _i, _s, _c = ipairs(v.Requirements); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 266
                else
                  if Atlas.ClientStatCache(Atlas.Modules.StatReqs, v43, item) then
                    _pc = 266
                  else
                    _pc = 215
                  end
                end
              end
            end
          end
        else
          if _pc <= 266 then
            if _pc <= 246 then
              if _pc <= 218 then
                if _pc <= 215 then
                  if _pc <= 213 then
                    table.remove(_forStack)
                    if v10 then
                      _pc = 219
                    else
                      _pc = 175
                    end
                  else
                    v10 = false
                    _pc = 213
                  end
                else
                  return true
                end
              else
                if _pc <= 219 then
                  Atlas.UI.Console.status(nil, "Buying", v.DisplayName, "from Dapper Bear Shop")
                  if Atlas.Movement.WalkTo(p1, Atlas.Data.Shops.DapperBeequipShop, "Dapper Bear") then
                    _pc = 246
                  else
                    _pc = 218
                  end
                else
                  task.wait(0.25)
                  Atlas.UI.Console.status(true)
                  if Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", { Type = k, Category = "Bundle", Amount = 1 }) then
                    _pc = 291
                  else
                    _pc = 267
                  end
                end
              end
            else
              if _pc <= 260 then
                if _pc <= 258 then
                  if _pc <= 255 then
                    v11 = v2.Category == "Honey"
                    if v11 then
                      _pc = 196
                    else
                      _pc = 262
                    end
                  else
                    table.remove(_forStack)
                    if v10 then
                      _pc = 260
                    else
                      _pc = 175
                    end
                  end
                else
                  if v.Requirements then
                    _pc = 202
                  else
                    _pc = 306
                  end
                end
              else
                if _pc <= 262 then
                  v11 = v2.Category ~= "Honey"
                  if v11 and not Atlas.ClientStatCache(Atlas.Modules.ItemPackages.PlayerHas, v2, v43) then
                    _pc = 199
                  else
                    _pc = 319
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 207
                  else
                    _pc = 213
                  end
                end
              end
            end
          else
            if _pc <= 321 then
              if _pc <= 306 then
                if _pc <= 291 then
                  if _pc <= 267 then
                    Atlas.UI.Console.error("Failed to buy", v.DisplayName)
                    _pc = 175
                  else
                    Atlas.UI.Console.log("Purchased", v.DisplayName, "with", math.round(v.Packs[1].Quality * 5 * 100) / 100, "potential")
                    task.wait(0.25)
                    v43 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
                    _pc = 175
                  end
                else
                  if v10 then
                    _pc = 219
                  else
                    _pc = 175
                  end
                end
              else
                if _pc <= 319 then
                  v10 = true
                  _pc = 321
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v7 = _gv0
                    v2 = _gv1
                    _pc = 255
                  else
                    _pc = 258
                  end
                end
              end
            else
              if _pc <= 342 then
                if _pc <= 327 then
                  do local _i, _s, _c = ipairs(v.Cost); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 319
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + 300
                  return
                end
              else
                if _pc <= 351 then
                  if Atlas.State.Gates.gates.DapperShop then
                    _pc = 55
                  else
                    _pc = 342
                  end
                else
                  if v11 then
                    _pc = 199
                  else
                    _pc = 262
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6))
  Atlas.TaskManager:Add("dappershop", v145, _R[5], "dappershop", { "passive" })
  _closeUpv(_uv, _R, 6)
  _R[6] = _R[5]
  Atlas.State.Timers.nectarcondenser = (function(_u1_1)
    return function()
      local v8
      _u1_1[1][_u1_1[2]] = v8
      Atlas.TaskManager:Cancel("nectarcondenser", Atlas.Config.toys.condenser, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))
  _R[7] = (function(_u1_1)
    return function(ctx)
      local i, item, now, v5, item2, v8, v9, v11, v12, pos
      v12 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
      v11 = {}
      v9 = {}
      item = v9
      item[1] = "Comforting"
      item[2] = "Motivating"
      item[3] = "Satisfying"
      item[4] = "Refreshing"
      item[5] = "Invigorating"
      for i, item in ipairs(v9) do
        v5 = v12.Eggs[item .. "Vial"]
        if v5 then
          if v5 < 10 then
            if Atlas.Config.toys.nectars[item] then
              v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, item .. " Nectar")
              if v5 then
                v5 = v5.Obj:FindFirstChild("BG")
                if v5 and 43320 < v5.Bar.Size.Y.Scale * 24 * 60 * 60 then
                  table.insert(v11, item)
                end
              end
            end
          end
        elseif 0 < 10 then
          if Atlas.Config.toys.nectars[item] then
            v5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, item .. " Nectar")
            if v5 then
              v5 = v5.Obj:FindFirstChild("BG")
              if v5 and 43320 < v5.Bar.Size.Y.Scale * 24 * 60 * 60 then
                table.insert(v11, item)
              end
            end
          end
        end
      end
      if #v11 ~= 0 then
        pos = workspace.Toys["Nectar Condenser"].Platform.Position
        v8 = Atlas.UI.Console.status
        item = string.lower
        v5 = table.pack(table.concat(v11, ", "))
        v8(nil, "Condensing", item(table.unpack(v5, 1, v5.n)), "nectars")
        if Atlas.Movement.WalkTo(ctx, pos, "Nectar Condenser") then
          for v5, item2 in ipairs(v11) do
            if ctx.cancelled then
              return true
            else
              Atlas.Events.NectarCondenser:FireServer(item2)
              now = os.clock()
              while true do
                v8 = os.clock() - now < 5
                if v8 and Atlas.Services.RunService.Heartbeat:Wait() then
                  if ctx.cancelled then
                    return true
                  end
                else
                  break
                end
              end
            end
          end
          return
        else
          return true
        end
      else
        _u1_1[1][_u1_1[2]] = os.clock() + 120
        return
      end
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: nectarcondenser ===
  v145 = (function(_u1_1, _c1_2)
    return function(p1)
      local v2
      if Atlas.Config.toys.enabled and Atlas.Config.toys.condenser then
        if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
          return
        elseif type(Atlas.Config.toys.nectars) == "table" and next(Atlas.Config.toys.nectars) then
          if not _u1_1[1][_u1_1[2]] then
            v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "SystemTimes", "NectarCondenser" })
            if v2 and os.time() - v2 < 5 then
              _u1_1[1][_u1_1[2]] = os.clock() + (5 - (os.time() - v2))
              return
            end
          end
          return _c1_2(p1)
        else
          if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.condenser then
            Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.condenser, false)
          end
          return
        end
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 6), _R[7])
  Atlas.TaskManager:Add("nectarcondenser", v145, _R[5], "nectarcondenser", { "passive" })
  _closeUpv(_uv, _R, 6)
  _R[6] = nil
  _R[7] = _R[5]
  _R[8] = function(p1)
    local v2, v7
    v7 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.GetModsBySource, p1, "Sticker Stack")
    if v7 then
      if #v7 ~= 0 then
        v2 = v7[1]
        return v2.Dur - (os.time() - v2.Start)
      else
        return
      end
    else
      return
    end
  end
  Atlas.State.Timers.stacker = (function(_u1_1)
    return function()
      local v8
      _u1_1[1][_u1_1[2]] = v8
      Atlas.TaskManager:Cancel("rbc", Atlas.Config.rbc.enabled, Atlas.TaskManager.task1, "cancelled", true)
      Atlas.TaskManager:Cancel("stacker", Atlas.Config.toys.stacker, Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))

  -- === Task: stacker ===
  v145 = (function(_u1_1, _u1_2, _c1_3)
    return function(p1, p2)
      local v1, k, v, v5, v7, v8, v40, v41, v43
      local _forStack_1 = {}
      local _pc_1 = 8
      while _pc_1 do
        if _pc_1 <= 193 then
          if _pc_1 <= 109 then
            if _pc_1 <= 73 then
              if _pc_1 <= 29 then
                if _pc_1 <= 22 then
                  if _pc_1 <= 8 then
                    v1 = Atlas.Config.toys.enabled
                    k = not v1
                    if v1 then
                      _pc_1 = 29
                    else
                      _pc_1 = 397
                    end
                  else
                    if os.clock() < _u1_1[1][_u1_1[2]] then
                      _pc_1 = 39
                    else
                      _pc_1 = 385
                    end
                  end
                else
                  k = _u1_1[1][_u1_1[2]]
                  if _u1_1[1][_u1_1[2]] then
                    _pc_1 = 22
                  else
                    _pc_1 = 397
                  end
                end
              else
                if _pc_1 <= 58 then
                  if _pc_1 <= 39 then
                    return
                  else
                    _u1_1[1][_u1_1[2]] = nil
                    v43 = workspace.Toys["Sticker Stack"]
                    if _u1_2[1][_u1_2[2]] then
                      _pc_1 = 73
                    else
                      _pc_1 = 364
                    end
                  end
                else
                  v5 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                  if Atlas.Config.toys.stickers1 or Atlas.ClientStatCache(Atlas.Modules.StatReqs, v5, _u1_2[1][_u1_2[2]]) then
                    _pc_1 = 328
                  else
                    _pc_1 = 337
                  end
                end
              end
            else
              if _pc_1 <= 96 then
                if _pc_1 <= 93 then
                  if _pc_1 <= 92 then
                    return
                  else
                    table.remove(_forStack_1)
                    _pc_1 = 324
                  end
                else
                  if Atlas.Config.toys.tickets then
                    _pc_1 = 125
                  else
                    _pc_1 = 111
                  end
                end
              else
                if _pc_1 <= 100 then
                  if 0 < 25 then
                    _pc_1 = 111
                  else
                    _pc_1 = 233
                  end
                else
                  if v1 < 25 then
                    _pc_1 = 111
                  else
                    _pc_1 = 233
                  end
                end
              end
            end
          else
            if _pc_1 <= 147 then
              if _pc_1 <= 128 then
                if _pc_1 <= 125 then
                  if _pc_1 <= 111 then
                    _u1_1[1][_u1_1[2]] = os.clock() + 300
                    return
                  else
                    v1 = v5.Eggs.Ticket
                    if v1 then
                      _pc_1 = 109
                    else
                      _pc_1 = 100
                    end
                  end
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + 45
                  return
                end
              else
                if _pc_1 <= 141 then
                  if ((Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop)).magnitude < 500 and not Atlas.Movement.TalkToNPC(p1) then
                    _pc_1 = 147
                  else
                    _pc_1 = 221
                  end
                else
                  return true
                end
              end
            else
              if _pc_1 <= 186 then
                if _pc_1 <= 179 then
                  if _pc_1 <= 163 then
                    v1(nil, "Doing Sticker Stacker", "(" .. v7 .. ")")
                    if Atlas.Movement.WalkTo(p1, v43.Platform.Position, "Sticker Stack", nil, true) then
                      _pc_1 = 193
                    else
                      _pc_1 = 191
                    end
                  else
                    _u1_1[1][_u1_1[2]] = os.clock() + 45
                    return
                  end
                else
                  v8 = "Tickets"
                  _pc_1 = 205
                end
              else
                if _pc_1 <= 191 then
                  return true
                else
                  v40, v41 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v43)
                  if v40 and v41 ~= "Red" then
                    _pc_1 = 200
                  else
                    _pc_1 = 179
                  end
                end
              end
            end
          end
        else
          if _pc_1 <= 302 then
            if _pc_1 <= 233 then
              if _pc_1 <= 221 then
                if _pc_1 <= 205 then
                  if _pc_1 <= 200 then
                    v = Atlas.Events.StickerStackActivate
                    k = v
                    v1 = v.FireServer
                    if v8 then
                      _pc_1 = 205
                    else
                      _pc_1 = 186
                    end
                  else
                    v1(k, v8)
                    _u1_1[1][_u1_1[2]] = os.clock() + 45
                    return true
                  end
                else
                  v1 = Atlas.UI.Console.status
                  if v7 then
                    _pc_1 = 163
                  else
                    _pc_1 = 228
                  end
                end
              else
                if _pc_1 <= 228 then
                  v7 = "Tickets"
                  _pc_1 = 163
                else
                  v40, v41 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v43)
                  if v40 and v41 ~= "Red" then
                    _pc_1 = 141
                  else
                    _pc_1 = 128
                  end
                end
              end
            else
              if _pc_1 <= 270 then
                if _pc_1 <= 259 then
                  if _pc_1 <= 258 then
                    v7 = nil
                    v8 = nil
                    _pc_1 = 259
                  else
                    local _lf = _forStack_1[#_forStack_1]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc_1 = 293
                    else
                      _pc_1 = 93
                    end
                  end
                else
                  v8 = v
                  _pc_1 = 93
                end
              else
                if _pc_1 <= 293 then
                  v7 = Atlas.ClientStatCache(v.GetTypeName, v)
                  if v7 and not (string.find(v7, "Star Sign", 1, true) or string.find(v7, "Cub Skin", 1, true) or (string.find(v7, "Hive Skin", 1, true) or not Atlas.Config.toys.stickers1[v7])) then
                    _pc_1 = 270
                  else
                    _pc_1 = 258
                  end
                else
                  v8 = nil
                  v7 = nil
                  if Atlas.Config.toys.stickers1 then
                    _pc_1 = 307
                  else
                    _pc_1 = 324
                  end
                end
              end
            end
          else
            if _pc_1 <= 333 then
              if _pc_1 <= 324 then
                if _pc_1 <= 315 then
                  if _pc_1 <= 307 then
                    do local _i, _s, _c = ipairs(Atlas.ClientStatCache(Atlas.Modules.StickerStack.GetDonatableStickerFiles, v5)); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                    _pc_1 = 258
                  else
                    _u1_1[1][_u1_1[2]] = os.clock() + v1
                    return
                  end
                else
                  if v8 then
                    _pc_1 = 233
                  else
                    _pc_1 = 96
                  end
                end
              else
                if _pc_1 <= 328 then
                  if Atlas.ClientStatCache(Atlas.Modules.StickerStackMachine.IsAnimating) then
                    _pc_1 = 350
                  else
                    _pc_1 = 333
                  end
                else
                  v1 = _c1_3(v5)
                  if v1 and 0 < v1 then
                    _pc_1 = 315
                  else
                    _pc_1 = 302
                  end
                end
              end
            else
              if _pc_1 <= 364 then
                if _pc_1 <= 350 then
                  if _pc_1 <= 337 then
                    _u1_1[1][_u1_1[2]] = os.clock() + 300
                    return
                  else
                    _u1_1[1][_u1_1[2]] = os.clock() + 45
                    return
                  end
                else
                  _u1_2[1][_u1_2[2]] = require(v43.Requirements)
                  _pc_1 = 73
                end
              else
                if _pc_1 <= 385 then
                  if Atlas.Config.rbc.stacker and (Atlas.Config.rbc.stackerrbc and not p2) then
                    _pc_1 = 92
                  else
                    _pc_1 = 58
                  end
                else
                  if k then
                    _pc_1 = 39
                  else
                    _pc_1 = 385
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), _openUpv(_uv, _R, 7), _R[8])
  Atlas.TaskManager:Add("stacker", v145, nil, "stacker", { "passive" })
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 7)
  _R[6] = nil
  Atlas.State.Timers.windshrine = (function(_u1_1)
    return function()
      local v12
      _u1_1[1][_u1_1[2]] = v12
      Atlas.TaskManager:Cancel("windshrine", (Atlas.Config.toys.windshrine or Atlas.Config.combat.vialsdonate or Atlas.Config.combat.donatevials), Atlas.TaskManager.task1, "cancelled", true)
      return
    end
  end)(_openUpv(_uv, _R, 6))
  Atlas.Features.DonateWindShrine = (function(_u1_1, _c1_2)
    return function(ctx, p2, p3)
      local v8, v9, now, now2, v12, pos
      local _pc = 9
      while _pc do
        if _pc <= 134 then
          if _pc <= 39 then
            if _pc <= 24 then
              if _pc <= 19 then
                if _pc <= 9 then
                  if _u1_1[1][_u1_1[2]] then
                    _pc = 80
                  else
                    _pc = 322
                  end
                else
                  p2 = "CloudVial"
                  if p2 then
                    _pc = 194
                  else
                    _pc = 27
                  end
                end
              else
                if _pc <= 22 then
                  p3 = v12.CloudVial
                  do
                    local _minVials = tonumber(Atlas.Config.combat.vialsmin) or 3
                    if p3 and _minVials <= p3 then
                      _pc = 19
                    else
                      _pc = 202
                    end
                  end
                else
                  if Atlas.Config.combat.vialsdonate or Atlas.Config.combat.donatevials then
                    _pc = 22
                  else
                    _pc = 202
                  end
                end
              end
            else
              if _pc <= 31 then
                if _pc <= 27 then
                  if Atlas.Config.toys.enabled and Atlas.Config.toys.windshrine then
                    _pc = 51
                  else
                    _pc = 245
                  end
                else
                  if p2 then
                    _pc = 194
                  else
                    _pc = 24
                  end
                end
              else
                p2 = Atlas.Config.toys.shrineitem
                p3 = Atlas.Config.toys.shrineamount
                _pc = 47
              end
            end
          else
            if _pc <= 80 then
              if _pc <= 51 then
                if _pc <= 47 then
                  if p2 then
                    _pc = 194
                  else
                    _pc = 69
                  end
                else
                  p3 = v12[Atlas.Config.toys.shrineitem]
                  if p3 and Atlas.Config.toys.shrineamount <= p3 then
                    _pc = 39
                  else
                    _pc = 47
                  end
                end
              else
                if _pc <= 69 then
                  _u1_1[1][_u1_1[2]] = os.clock() + 45
                  return
                else
                  v12 = nil
                  if p2 then
                    _pc = 194
                  else
                    _pc = 250
                  end
                end
              end
            else
              if _pc <= 128 then
                if _pc <= 109 then
                  if ctx.cancelled or not (os.clock() - now < 8) or not Atlas.Services.RunService.Heartbeat:Wait() then
                    _pc = 161
                  else
                    _pc = 128
                  end
                else
                  if _c1_2("windshrine", v8) then
                    _pc = 143
                  else
                    _pc = 147
                  end
                end
              else
                if Atlas.TaskManager.task1 then
                  Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.windshrine
                end
                return true
              end
            end
          end
        else
          if _pc <= 203 then
            if _pc <= 161 then
              if _pc <= 143 then
                if _pc <= 136 then
                  if 1 < os.clock() - now2 then
                    _pc = 134
                  else
                    _pc = 109
                  end
                else
                  now2 = os.clock()
                  if now2 then
                    _pc = 136
                  else
                    _pc = 109
                  end
                end
              else
                if _pc <= 147 then
                  if now2 then
                    _pc = 136
                  else
                    _pc = 109
                  end
                else
                  if Atlas.TaskManager.task1 then
                    Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.windshrine
                  end
                  return true
                end
              end
            else
              if _pc <= 202 then
                if _pc <= 194 then
                  pos = workspace.NPCs["Wind Shrine"].Platform.Position
                  Atlas.UI.Console.status(nil, "Donating", p3 .. "x", p2, "to Wind Shrine")
                  if Atlas.Movement.WalkTo(ctx, pos, "Wind Shrine") then
                    _pc = 203
                  else
                    _pc = 235
                  end
                else
                  if p2 then
                    _pc = 194
                  else
                    _pc = 27
                  end
                end
              else
                Atlas.TaskManager.task1.priority = 0
                _u1_1[1][_u1_1[2]] = os.clock() + 3600
                Atlas.Events.WindShrineDonation:InvokeServer(p2, p3)
                task.wait(0.5)
                Atlas.Events.WindShrineTrigger:FireServer()
                task.wait(0.5)
                v8 = {
                  origin = pos,
                  range = 50,
                  loot = true,
                  loot2 = true,
                  ignoreprio = true,
                  ignoreflower = true,
                  ignorefield = true,
                  ignoremask = true,
                  ignoremats = true,
                  ignoreconvert = true,
                  ignoresprinklers = true,
                  ignoreavoidmobs = true,
                  ignorestatus = true,
                }
                now = os.clock()
                now2 = nil
                _pc = 109
              end
            end
          else
            if _pc <= 246 then
              if _pc <= 237 then
                if _pc <= 235 then
                  return true
                else
                  v12 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Eggs")
                  if p2 then
                    _pc = 194
                  else
                    _pc = 24
                  end
                end
              else
                if _pc <= 245 then
                  if p2 then
                    _pc = 194
                  else
                    _pc = 69
                  end
                else
                  v12 = nil
                  if Atlas.Config.toys.windshrine then
                    _pc = 237
                  else
                    _pc = 31
                  end
                end
              end
            else
              if _pc <= 295 then
                if _pc <= 250 then
                  if Atlas.Config.combat.vialsdonate or Atlas.Config.combat.donatevials then
                    _pc = 237
                  else
                    _pc = 246
                  end
                else
                  _u1_1[1][_u1_1[2]] = os.clock() + (3600 - (os.time() - v9))
                  return
                end
              else
                v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "SystemTimes", "WindShrine" })
                if v9 and os.time() - v9 < 3600 then
                  _pc = 295
                else
                  _pc = 80
                end
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 6), Atlas.Features.SetTaskContext)

  -- === Task: windshrine ===
  v145 = (function(_u1_1)
    return function(p1)
      if Atlas.Config.toys.enabled then
        if _u1_1[1][_u1_1[2]] and os.clock() < _u1_1[1][_u1_1[2]] then
          return
        else
          return Atlas.Features.DonateWindShrine(p1)
        end
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 6))
  Atlas.TaskManager:Add("windshrine", v145, _R[5], "windshrine", { "passive" })
  _closeUpv(_uv, _R, 6)
  return
end

return M
