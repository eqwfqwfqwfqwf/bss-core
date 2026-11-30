-- ============================================================================
-- Atlas BSS :: ui/modals.lua
-- Configuration modals (BearPriority, Bee, BeequipBuy/Delete, Materials, Mutations, Planters, RBC, SmileyBoosts, Stickers)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _newCell, _prepGenIter = _RT._newCell, _RT._prepGenIter

  local i, v8, v9, v13, v16, v17, v18, v19, v20, v21, v23, v31
  _R[95].BearPriority = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3)
      local i, item, ha, v5, v6, v10, v11, v13, v38
      v10 = p2[p3]
      if v10 then
        if type(v10) ~= "table" then
          v10 = {}
          p2[p3] = v10
        end
      else
        v10 = {}
        p2[p3] = v10
      end
      v11 = {}
      v5 = { Box = p1 }
      _c1_1(v11, p1)
      for i, item in ipairs(_c1_2) do
        v13 = {}
        table.insert(v13, item)
        table.insert(v11, v13)
        if i == 1 then
          v38 = _c1_3("Priority 1 is more important", v5)
          v38.TextXAlignment = Enum.TextXAlignment.Center
          v38.Size = UDim2.new(1, -15, 0, 17)
        end
        ha = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          ha.Visible = false
        end
        ha.Size = UDim2.new(1, 0, 0, 12)
        ha.Parent = p1
        table.insert(v13, ha)
        v6 = v10[item]
        if v6 then
          if type(v6) ~= "table" then
            v10[item] = { false, #_c1_2 }
            v6 = v10[item]
          end
        else
          v10[item] = { false, #_c1_2 }
          v6 = v10[item]
        end
        v38 = _c1_4(item, v5, Atlas.State.Timers.quests, v6, 1, nil, true)
        v38.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(v38, v6[1])
        table.insert(v13, v38.Instance)
        v38 = _c1_5("Priority", v5, Atlas.State.Timers.quests, 1, #_c1_2, v6, 2, { Left = true })
        v38.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(v38, v6[2], nil, true)
        table.insert(v13, v38.Instance)
      end
      return
    end
  end)(_R[96], _R[12], Atlas.UI.AddLabel, Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Bee = function(p1, p2, p3, p4)
    local _cv24 = _newCell(nil)
    local v1, v2, i, v4, v5, v6, k, label, icon, v18, i2, v21
    local v22, v26
    local _forStack = {}
    local _pc = 195
    while _pc do
      if _pc <= 327 then
        if _pc <= 256 then
          if _pc <= 85 then
            if _pc <= 66 then
              if _pc <= 55 then
                if _pc <= 35 then
                  p4 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, v6, "Honeycomb")
                  p1.TextBox:Destroy()
                  v1 = Atlas.UI.Templates.ha:Clone()
                  v1.Name = "Header"
                  v1.Size = UDim2.new(1, 0, 0, 4)
                  v1.Parent = p1
                  p3 = Instance.new("Frame")
                  p3.AutomaticSize = Enum.AutomaticSize.XY
                  p3.BackgroundTransparency = 1
                  p3.BorderSizePixel = 0
                  p3.Parent = p1
                  v1 = Instance.new("UIGridLayout")
                  v1.CellSize = UDim2.new(0, 48, 0, 48)
                  v1.CellPadding = UDim2.new(0, 4, 0, 4)
                  v1.FillDirectionMaxCells = 5
                  v1.HorizontalAlignment = Enum.HorizontalAlignment.Center
                  v1.SortOrder = Enum.SortOrder.LayoutOrder
                  v1.Parent = p3
                  _pc = 112
                else
                  if v2:IsA("UIGridLayout") then
                    _pc = 66
                  else
                    _pc = 61
                  end
                end
              else
                if _pc <= 61 then
                  v2:Destroy()
                  _pc = 66
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v1 = _gv0
                    v2 = _gv1
                    _pc = 55
                  else
                    _pc = 67
                  end
                end
              end
            else
              if _pc <= 80 then
                if _pc <= 67 then
                  table.remove(_forStack)
                  _pc = 112
                else
                  p2 = v1
                  if p4 then
                    _pc = 85
                  else
                    _pc = 35
                  end
                end
              else
                p3 = p1.Frame.ScrollingFrame.Frame
                v5 = table.pack(p3:GetChildren())
                do local _i, _s, _c = ipairs(table.unpack(v5, 1, v5.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 66
              end
            end
          else
            if _pc <= 199 then
              if _pc <= 195 then
                if _pc <= 112 then
                  p1 = Instance.new("TextLabel")
                  p1.BackgroundTransparency = 1
                  p1.Font = Enum.Font.GothamBold
                  p1.TextColor3 = Color3.new(1, 0.8980392217636108, 0)
                  p1.TextSize = 15
                  p1.TextStrokeTransparency = 0
                  p1.Text = "★"
                  p1.TextXAlignment = Enum.TextXAlignment.Left
                  p1.TextYAlignment = Enum.TextYAlignment.Top
                  p1.Position = UDim2.new(0, 2, 0, 0)
                  label = Instance.new("TextLabel")
                  label.BackgroundTransparency = 1
                  label.Font = Enum.Font.GothamBold
                  label.TextSize = 13
                  label.TextStrokeTransparency = 0
                  label.TextXAlignment = Enum.TextXAlignment.Left
                  label.TextYAlignment = Enum.TextYAlignment.Bottom
                  label.Position = UDim2.new(0, 2, 0, 0)
                  label.Size = UDim2.new(1, 0, 1, 0)
                  icon = Instance.new("ImageLabel")
                  icon.AnchorPoint = Vector2.new(1, 1)
                  icon.BackgroundTransparency = 1
                  icon.Image = "rbxassetid://11478378840"
                  icon.Position = UDim2.new(1, -2, 1, 0)
                  icon.Size = UDim2.new(0.4000000059604645, 0, 0.4000000059604645, 0)
                  v18 = { None = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468), Red = Color3.new(0.9176470637321472, 0.29411765933036804, 0.27843138575553894), Blue = Color3.new(0.35686275362968445, 0.6235294342041016, 0.929411768913269) }
                  table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 5, step = 1 })
                  _pc = 508
                else
                  v1 = p2[p3]
                  if v1 and not (type(v1) ~= "table") then
                    _pc = 80
                  else
                    _pc = 199
                  end
                end
              else
                v1 = {}
                p2[p3] = v1
                p2 = v1
                if p4 then
                  _pc = 85
                else
                  _pc = 35
                end
              end
            else
              if _pc <= 253 then
                if _pc <= 246 then
                  v1.TextColor3 = v5
                  v1.Text = v22.Lvl
                  v1.Parent = v4
                  if v26 then
                    _pc = 256
                  else
                    _pc = 261
                  end
                else
                  v5 = Color3.new(1, 1, 1)
                  _pc = 246
                end
              else
                p1:Clone().Parent = v4
                _pc = 261
              end
            end
          end
        else
          if _pc <= 296 then
            if _pc <= 286 then
              if _pc <= 276 then
                if _pc <= 261 then
                  v5 = icon:Clone()
                  if _cv24[3] then
                    _pc = 276
                  else
                    _pc = 289
                  end
                else
                  v2 = true
                  if v2 then
                    _pc = 278
                  else
                    _pc = 286
                  end
                end
              else
                if _pc <= 278 then
                  v5.Visible = v2
                  v5.Parent = v4
                  v6 = (function(_u2_1, _c2_2, _c2_3, _c2_4, _c2_5)
                    return function()
                      local v2, v3, v6, v8
                      _u2_1[3] = not _u2_1[3]
                      v2 = _c2_2
                      v3 = _c2_3 .. "," .. _c2_4
                      v6 = _u2_1[3]
                      if not _u2_1[3] then
                        v6 = v8
                      end
                      v2[v3] = v6
                      _c2_5.Visible = _u2_1[3]
                      Atlas.Utils.SaveConfig()
                      return
                    end
                  end)(_cv24, p2, i2, i, v5)
                  v4.MouseButton1Click:Connect(v6)
                  _cv24 = _newCell(_cv24[3])
                  _pc = 407
                else
                  v2 = false
                  _pc = 278
                end
              end
            else
              if _pc <= 291 then
                if _pc <= 289 then
                  v2 = _cv24[3]
                  if v2 then
                    _pc = 278
                  else
                    _pc = 286
                  end
                else
                  v1 = label:Clone()
                  if v5 then
                    _pc = 246
                  else
                    _pc = 253
                  end
                end
              else
                v26 = true
                _pc = 459
              end
            end
          else
            if _pc <= 319 then
              if _pc <= 318 then
                if _pc <= 305 then
                  v4.Parent = p3
                  v5 = nil
                  if v22.Mutas then
                    _pc = 454
                  else
                    _pc = 291
                  end
                else
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    v4 = _lf.cur
                    _pc = 324
                  else
                    _pc = 327
                  end
                end
              else
                v1 = true
                _pc = 322
              end
            else
              if _pc <= 324 then
                if _pc <= 322 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    v2 = _lf.cur
                    _pc = 364
                  else
                    _pc = 336
                  end
                else
                  table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 5, step = 1 })
                  _pc = 319
                end
              else
                p1:Destroy()
                label:Destroy()
                icon:Destroy()
                return
              end
            end
          end
        end
      else
        if _pc <= 423 then
          if _pc <= 364 then
            if _pc <= 346 then
              if _pc <= 339 then
                if _pc <= 336 then
                  table.remove(_forStack)
                  if v1 then
                    _pc = 339
                  else
                    _pc = 318
                  end
                else
                  table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 5, step = 1 })
                  _pc = 345
                end
              else
                if _pc <= 345 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    v1 = _lf.cur
                    _pc = 349
                  else
                    _pc = 346
                  end
                else
                  table.remove(_forStack)
                  _pc = 318
                end
              end
            else
              if _pc <= 361 then
                if _pc <= 349 then
                  p3["x" .. v1 .. "y" .. v4]:Destroy()
                  _pc = 345
                else
                  v1 = false
                  _pc = 336
                end
              else
                v2 = p4["x" .. v2]
                if v2 and v2["y" .. v4] then
                  _pc = 361
                else
                  _pc = 319
                end
              end
            end
          else
            if _pc <= 375 then
              if _pc <= 374 then
                if _pc <= 373 then
                  v26 = nil
                  _pc = 374
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    v4 = _gv0
                    v5 = _gv1
                    _pc = 492
                  else
                    _pc = 459
                  end
                end
              else
                v1 = Instance.new("Frame")
                v1.Name = "x" .. i2 .. "y" .. i
                v1.LayoutOrder = (10 - i) * 5 + i2
                v1.BackgroundTransparency = 1
                v1.BorderSizePixel = 0
                v1.Parent = p3
                _pc = 407
              end
            else
              if _pc <= 415 then
                if _pc <= 407 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i = _lf.cur
                    _pc = 507
                  else
                    _pc = 509
                  end
                else
                  v4.ImageColor3 = v18[k.ColorType]
                  _pc = 305
                end
              else
                v21 = p4["x" .. i2]
                table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 10, step = 1 })
                _pc = 407
              end
            end
          end
        else
          if _pc <= 459 then
            if _pc <= 450 then
              if _pc <= 438 then
                if _pc <= 433 then
                  v22 = v21
                  if v22 then
                    _pc = 512
                  else
                    _pc = 375
                  end
                else
                  table.remove(_forStack)
                  table.insert(_forStack, { kind = "num", cur = 10 - -1, lim = 1, step = -1 })
                  _pc = 318
                end
              else
                if _pc <= 444 then
                  v5 = Atlas.Modules.BeeMutationTypes[k].Color
                  _pc = 451
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    _pc = 444
                  else
                    _pc = 451
                  end
                end
              end
            else
              if _pc <= 454 then
                if _pc <= 451 then
                  table.remove(_forStack)
                  _pc = 291
                else
                  do local _i, _s, _c = pairs(v22.Mutas); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  v5 = nil
                  _pc = 450
                end
              else
                table.remove(_forStack)
                v4 = Instance.new("ImageButton")
                v4.AutoButtonColor = false
                v4.BackgroundColor3 = k.RarityColor3
                v4.BorderSizePixel = 0
                v4.LayoutOrder = (10 - i) * 5 + i2
                v4.Image = k.FaceOutline
                if k.PrecoloredFace then
                  _pc = 305
                else
                  _pc = 415
                end
              end
            end
          else
            if _pc <= 507 then
              if _pc <= 492 then
                if _pc <= 477 then
                  v22 = v21["y" .. i]
                  if v22 then
                    _pc = 512
                  else
                    _pc = 375
                  end
                else
                  if v5 ~= "Gifted" then
                    _pc = 373
                  else
                    _pc = 296
                  end
                end
              else
                if v21 then
                  _pc = 477
                else
                  _pc = 433
                end
              end
            else
              if _pc <= 509 then
                if _pc <= 508 then
                  local _lf = _forStack[#_forStack]
                  _lf.cur = _lf.cur + _lf.step
                  if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                    i2 = _lf.cur
                    _pc = 423
                  else
                    _pc = 438
                  end
                else
                  table.remove(_forStack)
                  _pc = 508
                end
              else
                _cv24[3] = p2[i2 .. "," .. i]
                k = Atlas.Modules.BeeTypes[v22.Type]
                do local _i, _s, _c = ipairs(v22.Traits); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 373
              end
            end
          end
        end
      end
    end
  end
  _R[12] = {
    "Bandage",
    "Thimble",
    "Sweatband",
    "Bottle Cap",
    "Paperclip",
    "Thumbtack",
    "Smiley Sticker",
    "Whistle",
    "Camo Bandana",
    "Beret",
    "Bead Lizard",
    "Bang Snap",
    "Kazoo",
    "Pink Eraser",
    "Camphor Lip Balm",
    "Rose Headband",
    "Candy Ring",
    "Charm Bracelet",
    "Demon Talisman",
    "Autumn Sunhat",
  }
  _R[95].BeequipBuy = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local i2, item, v6, v7, v9, v13, v14, v15, v26
      v13 = p2[p3]
      if v13 then
        if type(v13) ~= "table" then
          v13 = {}
          p2[p3] = v13
        end
      else
        v13 = {}
        p2[p3] = v13
      end
      v14 = {}
      v7 = { Box = p1 }
      _c1_1(v14, p1)
      for i2, item in ipairs(_c1_2) do
        v15 = {}
        table.insert(v15, item)
        table.insert(v14, v15)
        v6 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v6.Visible = false
        end
        v6.Size = UDim2.new(1, 0, 0, 12)
        v6.Parent = p1
        table.insert(v15, v6)
        v9 = v13[item]
        if v9 then
          if type(v9) ~= "table" then
            v13[item] = { false, 0 }
            v9 = v13[item]
          end
        else
          v13[item] = { false, 0 }
          v9 = v13[item]
        end
        v26 = _c1_3("       " .. item, v7, Atlas.State.Timers.dappershop, v9, 1, nil, true)
        v26.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(v26, v9[1])
        table.insert(v15, v26.Instance)
        v6 = Instance.new("ImageLabel")
        v6.BackgroundTransparency = 1
        v6.Image = Atlas.Services.ReplicatedStorage.Beequips.BeequipTypes.Icons[item].Texture
        v6.Position = UDim2.new(0, 25, 0, 0)
        v6.Size = UDim2.new(0, 20, 0, 20)
        v6.Parent = v26.Instance
        v26 = _c1_4("Minimum Potential To Buy", v7, Atlas.State.Timers.dappershop, 0, 5, v9, 2, { Left = true })
        v26.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(v26, v9[2], nil, true)
        table.insert(v15, v26.Instance)
      end
      return
    end
  end)(_R[96], _R[12], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[12] = {
    "Bandage",
    "Thimble",
    "Sweatband",
    "Bottle Cap",
    "Paperclip",
    "Thumbtack",
    "Smiley Sticker",
    "Whistle",
    "Camo Bandana",
    "Beret",
    "Bead Lizard",
    "Bang Snap",
    "Kazoo",
    "Pink Shades",
    "Camphor Lip Balm",
    "Pink Eraser",
    "Rose Headband",
    "Candy Ring",
    "Lei",
    "Charm Bracelet",
    "Demon Talisman",
    "Autumn Sunhat",
    "Elf Cap",
    "Single Mitten",
    "Warm Scarf",
    "Peppermint Antennas",
    "Beesmas Top",
    "Pinecone",
    "Icicles",
    "Beesmas Tree Hat",
    "Bubble Light",
    "Snow Tiara",
    "Snowglobe",
    "Reindeer Antlers",
    "Toy Horn",
    "Paper Angel",
    "Toy Drum",
    "Lump Of Coal",
    "Poinsettia",
    "Electric Candle",
    "Festive Wreath",
  }
  _R[95].BeequipDelete = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local v2, v8, v11, v13, v14, v16, v17, v18, v19, v29, v31, v33
      local v12
      v29 = p2[p3]
      if v29 then
        if type(v29) ~= "table" then
          v29 = {}
          p2[p3] = v29
        end
      else
        v29 = {}
        p2[p3] = v29
      end
      v16 = { Box = p1 }
      v2 = {}
      p2 = v2
      p2[1] = "All"
      v31 = {}
      v11 = function()
        local i, item, i2, item2, i3, item3, v11, i4, item4, k, v
        local _forStack = {}
        local _pc = 152
        while _pc do
          if _pc <= 95 then
            if _pc <= 65 then
              if _pc <= 21 then
                if _pc <= 6 then
                  if _pc <= 4 then
                    table.remove(_forStack)
                    if i then
                      _pc = 139
                    else
                      _pc = 39
                    end
                  else
                    table.remove(_forStack)
                    do local _i, _s, _c = ipairs(v31); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 39
                  end
                else
                  if _pc <= 17 then
                    v.Visible = false
                    i = true
                    _pc = 4
                  else
                    item = k > 2
                    if item and v.Visible then
                      _pc = 17
                    else
                      _pc = 159
                    end
                  end
                end
              else
                if _pc <= 39 then
                  if _pc <= 26 then
                    do local _i, _s, _c = ipairs(item4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 159
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i4 = _gv0
                      item4 = _gv1
                      _pc = 26
                    else
                      _pc = 139
                    end
                  end
                else
                  if _pc <= 46 then
                    if string.find(string.lower(item[1]), string.lower(p1.TextBox.Text), 1, true) then
                      _pc = 101
                    else
                      _pc = 85
                    end
                  else
                    v11 = v2[1] == "All"
                    if v11 then
                      _pc = 46
                    else
                      _pc = 115
                    end
                  end
                end
              end
            else
              if _pc <= 83 then
                if _pc <= 78 then
                  if _pc <= 76 then
                    if 2 < i3 then
                      _pc = 81
                    else
                      _pc = 78
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i3 = _gv0
                      item3 = _gv1
                      _pc = 76
                    else
                      _pc = 83
                    end
                  end
                else
                  if _pc <= 81 then
                    item3.Visible = false
                    _pc = 78
                  else
                    table.remove(_forStack)
                    _pc = 129
                  end
                end
              else
                if _pc <= 91 then
                  if _pc <= 85 then
                    do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 78
                  else
                    item2.Visible = true
                    _pc = 95
                  end
                else
                  if _pc <= 93 then
                    table.remove(_forStack)
                    _pc = 129
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i2 = _gv0
                      item2 = _gv1
                      _pc = 99
                    else
                      _pc = 93
                    end
                  end
                end
              end
            end
          else
            if _pc <= 129 then
              if _pc <= 110 then
                if _pc <= 101 then
                  if _pc <= 99 then
                    if 2 < i2 then
                      _pc = 91
                    else
                      _pc = 95
                    end
                  else
                    do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 95
                  end
                else
                  if _pc <= 106 then
                    v11 = v2[1] == "Disabled"
                    if v11 then
                      _pc = 110
                    else
                      _pc = 85
                    end
                  else
                    v11 = not item[2][1]
                    _pc = 161
                  end
                end
              else
                if _pc <= 118 then
                  if _pc <= 115 then
                    v11 = v2[1] == "Enabled"
                    if v11 then
                      _pc = 118
                    else
                      _pc = 106
                    end
                  else
                    v11 = item[2][1]
                    _pc = 162
                  end
                else
                  if _pc <= 121 then
                    return
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 130
                    else
                      _pc = 6
                    end
                  end
                end
              end
            else
              if _pc <= 159 then
                if _pc <= 139 then
                  if _pc <= 130 then
                    if p1.Parent then
                      _pc = 65
                    else
                      _pc = 121
                    end
                  else
                    return
                  end
                else
                  if _pc <= 152 then
                    do local _i, _s, _c = ipairs(v31); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 129
                  else
                    i = nil
                    _pc = 160
                  end
                end
              else
                if _pc <= 161 then
                  if _pc <= 160 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 21
                    else
                      _pc = 4
                    end
                  else
                    if v11 then
                      _pc = 46
                    else
                      _pc = 85
                    end
                  end
                else
                  if v11 then
                    _pc = 46
                  else
                    _pc = 106
                  end
                end
              end
            end
          end
        end
      end
      p1.TextBox.Changed:Connect(v11)
      _c1_1("Filter", v16, { "All", "Enabled", "Disabled" }, nil, v11, v2, 1, { Width = 150 }).Button.Text = "   Filter: All"
      v17 = function()
        if Atlas.Config.misc.bqdel then
          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, false)
          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, true)
          return
        else
          return
        end
      end
      for p2, p3 in ipairs(_c1_2) do
        v13 = {}
        table.insert(v13, p3)
        table.insert(v31, v13)
        v18 = v29[p3]
        if v18 then
          if type(v18) ~= "table" then
            v29[p3] = { false, 1, false }
            v18 = v29[p3]
          end
        else
          v29[p3] = { false, 1, false }
          v18 = v29[p3]
        end
        table.insert(v13, v18)
        v8 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v8.Visible = false
        end
        v8.Size = UDim2.new(1, 0, 0, 12)
        v8.Parent = p1
        table.insert(v13, v8)
        v14 = _c1_3("       " .. p3, v16, v17, v18, 1, nil, true)
        v14.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(v14, v18[1])
        table.insert(v13, v14.Instance)
        v8 = Instance.new("ImageLabel")
        v8.BackgroundTransparency = 1
        v8.Image = Atlas.Services.ReplicatedStorage.Beequips.BeequipTypes.Icons[p3].Texture
        v8.Position = UDim2.new(0, 25, 0, 0)
        v8.Size = UDim2.new(0, 20, 0, 20)
        v8.Parent = v14.Instance
        v14 = _c1_3("Always Delete", v16, v17, v18, 3, nil, true)
        v14.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(v14, v18[3])
        table.insert(v13, v14.Instance)
        v19 = _c1_4("Minimum Potential To Keep", v16, v17, 1, 5, v18, 2, { Left = true })
        v19.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(v19, v18[2], nil, true)
        table.insert(v13, v19.Instance)
      end
      return
    end
  end)(Atlas.UI.AddDropdown, _R[12], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Materials = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3)
      local i, item, v5, v6, icon, v14, v15, v18, v24, v26, v27, v29
      local _forStack = {}
      local _pc = 16
      while _pc do
        if _pc <= 318 then
          if _pc <= 167 then
            if _pc <= 110 then
              if _pc <= 75 then
                if _pc <= 42 then
                  if _pc <= 16 then
                    v26 = p2[p3]
                    if v26 then
                      _pc = 75
                    else
                      _pc = 42
                    end
                  else
                    v26 = {}
                    p2[p3] = v26
                    _pc = 411
                  end
                else
                  if type(v26) ~= "table" then
                    _pc = 414
                  else
                    _pc = 411
                  end
                end
              else
                if _pc <= 106 then
                  if _pc <= 82 then
                    _c1_1(v27, p1)
                    do local _i, _s, _c = ipairs(_c1_2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 106
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 388
                    else
                      _pc = 395
                    end
                  end
                else
                  v29 = {}
                  table.insert(v29, item)
                  table.insert(v27, v29)
                  p2 = Atlas.UI.Templates.ha:Clone()
                  if i - 4 ~= 1 then
                    _pc = 123
                  else
                    _pc = 118
                  end
                end
              end
            else
              if _pc <= 157 then
                if _pc <= 123 then
                  if _pc <= 118 then
                    p2.Visible = false
                    _pc = 123
                  else
                    p2.Size = UDim2.new(1, 0, 0, 12)
                    p2.Parent = p1
                    table.insert(v29, p2)
                    v24 = v26[item]
                    v5 = not v24
                    if v24 then
                      _pc = 157
                    else
                      _pc = 167
                    end
                  end
                else
                  if type(v24) ~= "table" then
                    _pc = 386
                  else
                    _pc = 371
                  end
                end
              else
                if _pc <= 161 then
                  v24 = v26[item]
                  _pc = 371
                else
                  if v5 then
                    _pc = 386
                  else
                    _pc = 371
                  end
                end
              end
            end
          else
            if _pc <= 216 then
              if _pc <= 193 then
                if _pc <= 191 then
                  if _pc <= 182 then
                    v26[item] = {
                      false,
                      _c1_3[item],
                      false,
                      false,
                      false,
                      false,
                    }
                    _pc = 161
                  else
                    v26[item] = { false, _c1_3[item], false, false }
                    _pc = 161
                  end
                else
                  v18 = item == "Snowflake"
                  if v18 then
                    _pc = 331
                  else
                    _pc = 195
                  end
                end
              else
                if _pc <= 195 then
                  v18 = item == "Gumdrops"
                  if v18 then
                    _pc = 355
                  else
                    _pc = 350
                  end
                else
                  v14 = _c1_4("Use When " .. p3, v6, nil, v24, p2 + 3, nil, true)
                  v14.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.ToggleSwitch(v14, v24[p2 + 3])
                  table.insert(v29, v14.Instance)
                  _pc = 245
                end
              end
            else
              if _pc <= 277 then
                if _pc <= 245 then
                  if _pc <= 235 then
                    table.remove(_forStack)
                    _pc = 106
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      p2 = _gv0
                      p3 = _gv1
                      _pc = 216
                    else
                      _pc = 235
                    end
                  end
                else
                  v5 = {}
                  p3 = v5
                  p3[1] = "Pop Star"
                  p3[2] = "Scorching Star"
                  p3[3] = "Gummy Star"
                  do local _i, _s, _c = ipairs(v5); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 245
                end
              else
                if _pc <= 299 then
                  v14 = _c1_4("Auto Star Saw", v6, nil, v24, 4, { Tooltip = "This is only when 2nd SSA ability is active" }, true)
                  v14.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.ToggleSwitch(v14, v24[4])
                  table.insert(v29, v14.Instance)
                  _pc = 106
                else
                  v14 = _c1_5(v15, v6, nil, v18, 60, v24, 2, { Left = true })
                  v14.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.SetSlider(v14, v24[2], nil, true)
                  table.insert(v29, v14.Instance)
                  v14 = _c1_4("Use After Interval", v6, nil, v24, 3, nil, true)
                  v14.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.ToggleSwitch(v14, v24[3])
                  table.insert(v29, v14.Instance)
                  if item ~= "Stinger" then
                    _pc = 277
                  else
                    _pc = 299
                  end
                end
              end
            end
          end
        else
          if _pc <= 386 then
            if _pc <= 350 then
              if _pc <= 335 then
                if _pc <= 333 then
                  if _pc <= 331 then
                    v18 = 3
                    _pc = 415
                  else
                    p2 = item == "Snowflake"
                    _pc = 418
                  end
                else
                  p2 = item == "Stinger"
                  _pc = 419
                end
              else
                if _pc <= 347 then
                  if _pc <= 337 then
                    p2 = "secs)"
                    if p2 then
                      _pc = 347
                    else
                      _pc = 358
                    end
                  else
                    v15 = "Interval (" .. p2
                    v18 = item == "Stinger"
                    if v18 then
                      _pc = 353
                    else
                      _pc = 193
                    end
                  end
                else
                  v18 = 1
                  _pc = 318
                end
              end
            else
              if _pc <= 358 then
                if _pc <= 355 then
                  if _pc <= 353 then
                    v18 = 10
                    _pc = 417
                  else
                    v18 = 2
                    _pc = 416
                  end
                else
                  p2 = "mins)"
                  _pc = 347
                end
              else
                if _pc <= 371 then
                  v14 = _c1_4("       " .. item, v6, nil, v24, 1, nil, true)
                  v14.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.ToggleSwitch(v14, v24[1])
                  table.insert(v29, v14.Instance)
                  icon = Instance.new("ImageLabel")
                  icon.BackgroundTransparency = 1
                  icon.Image = Atlas.Services.ReplicatedStorage.EggTypes[string.gsub(item, " ", "") .. "Icon"].Texture
                  icon.Position = UDim2.new(0, 25, 0, 0)
                  icon.Size = UDim2.new(0, 20, 0, 20)
                  icon.Parent = v14.Instance
                  p2 = item == "Gumdrops"
                  if p2 then
                    _pc = 337
                  else
                    _pc = 335
                  end
                else
                  if item ~= "Stinger" then
                    _pc = 182
                  else
                    _pc = 191
                  end
                end
              end
            end
          else
            if _pc <= 414 then
              if _pc <= 403 then
                if _pc <= 395 then
                  if _pc <= 388 then
                    if string.find(item, "Drive", 1, true) then
                      _pc = 106
                    else
                      _pc = 110
                    end
                  else
                    return
                  end
                else
                  v6 = { Box = p1 }
                  _pc = 82
                end
              else
                if _pc <= 411 then
                  v27 = {}
                  if not v26 then
                    _pc = 82
                  else
                    _pc = 403
                  end
                else
                  v26 = {}
                  p2[p3] = v26
                  _pc = 411
                end
              end
            else
              if _pc <= 417 then
                if _pc <= 416 then
                  if _pc <= 415 then
                    if v18 then
                      _pc = 318
                    else
                      _pc = 195
                    end
                  else
                    if v18 then
                      _pc = 318
                    else
                      _pc = 350
                    end
                  end
                else
                  if v18 then
                    _pc = 318
                  else
                    _pc = 193
                  end
                end
              else
                if _pc <= 418 then
                  if p2 then
                    _pc = 337
                  else
                    _pc = 358
                  end
                else
                  if p2 then
                    _pc = 337
                  else
                    _pc = 333
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[96], _R[11], _R[99], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Mutations = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3)
      local v2, v3, v4, i, item, name, v9, v10, v12, v17, v19, v28
      local v33, v21
      v17 = p2[p3]
      if v17 then
        if type(v17) ~= "table" then
          v17 = {}
          p2[p3] = v17
        end
      else
        v17 = {}
        p2[p3] = v17
      end
      v19 = {}
      v10 = { Box = p1 }
      _c1_1(v19, p1)
      name = {}
      for v2 in pairs(Atlas.Modules.BeeMutationTypes) do
        table.insert(name, { Name = v2, Mutation = mutation })
      end
      v3 = function(p1, p2)
        return p1.Name < p2.Name
      end
      table.sort(name, v3)
      for i, item in ipairs(name) do
        name = item.Name
        p2 = Atlas.Modules.BeeMutationTypes[name]
        v33 = {}
        table.insert(v33, name)
        table.insert(v19, v33)
        v2 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v2.Visible = false
        end
        v2.Size = UDim2.new(1, 0, 0, 12)
        v2.Parent = p1
        table.insert(v33, v2)
        v4 = p2.MinValue[1]
        v28 = p2.MaxValue[2]
        v2 = p2.Op == "Mul"
        if v2 then
          v2 = "x "
          if not v2 then
            v2 = "+ "
          end
        else
          v2 = "+ "
        end
        v9 = v2 .. p2.DisplayName
        v12 = v17[name]
        if v12 then
          if type(v12) ~= "table" then
            v17[name] = { false, v4 }
            v12 = v17[name]
          end
        else
          v17[name] = { false, v4 }
          v12 = v17[name]
        end
        name = _c1_2(v9, v10, nil, v12, 1, nil, true)
        name.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(name, v12[1])
        table.insert(v33, name.Instance)
        p2 = _c1_3("Minimum", v10, nil, v4, v28, v12, 2, { Left = true, Res = p2.Interval })
        p2.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(p2, v12[2], nil, true)
        table.insert(v33, p2.Instance)
      end
      return
    end
  end)(_R[96], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  v31 = {}
  v9 = {}
  _R[12] = v9
  _R[12][1] = "Candy Planter"
  _R[12][2] = {
    { "Glue", "10 every week by planting in ", "Stump Field", " 3 times." },
  }
  v20 = {}
  _R[12] = v20
  _R[12][1] = "Red Clay Planter"
  _R[12][2] = {
    {
      "Stinger",
      "10 every 2 weeks by planting in ",
      "Clover Field",
      ", ",
      "Spider Field",
      " and ",
      "Cactus Field",
    },
  }
  v16 = {}
  _R[12] = v16
  _R[12][1] = "Tacky Planter"
  _R[12][2] = {
    { "Loaded Dice", "1 every month by planting in ", "Mountain Top Field" },
  }
  v8 = {}
  i = {}
  v13 = i
  v13[1] = { "Bitterberry", "100 every month by planting in ", "Strawberry Field" }
  v13[2] = {
    "Neonberry",
    "10 every month by planting in ",
    "Stump Field",
    ", ",
    "Mountain Top Field",
    " and ",
    "Coconut Field",
  }
  _R[12] = v8
  _R[12][1] = "Pesticide Planter"
  _R[12][2] = i
  v17 = {}
  i = {}
  v23 = i
  v23[1] = {
    "Red Extract",
    "100 every month by planting in ",
    "Mushroom Field",
    ", ",
    "Strawberry Field",
    ", ",
    "Rose Field",
    " and ",
    "Pepper Patch",
  }
  v23[2] = { "Enzymes", "100 every month by planting in ", "Pineapple Patch", " 3 times." }
  v23[3] = { "Loaded Dice", "1 every ~day by planting in ", "Mushroom Field" }
  _R[12] = v17
  _R[12][1] = "Heat-Treated Planter"
  _R[12][2] = i
  v18 = {}
  i = {}
  v23 = i
  v23[1] = {
    "Blue Extract",
    "100 every month by planting in ",
    "Blue Flower Field",
    ", ",
    "Bamboo Field",
    ", ",
    "Pine Tree Forest",
    " and ",
    "Stump Field",
  }
  v23[2] = { "Oil", "100 every month by planting in ", "Sunflower Field", " 3 times." }
  v23[3] = { "Loaded Dice", "1 every ~day by planting in ", "Blue Flower Field" }
  _R[12] = v18
  _R[12][1] = "Hydroponic Planter"
  _R[12][2] = i
  v19 = {}
  i = {}
  v13 = i
  v13[1] = { "Super Smoothie", "10 every month by planting in ", "Bamboo Field" }
  _R[12] = v19
  _R[12][1] = "The Planter Of Plenty"
  _R[12][2] = i
  v21 = v31
  v21[1] = v9
  v21[2] = v20
  v21[3] = v16
  v21[4] = v8
  v21[5] = v17
  v21[6] = v18
  v21[7] = v19
  i = (function(_c1_1, _c1_2)
    return function(p1, section, p3, p4)
      local i, item, v6, v7, item2, frame, icon, v22
      for i, item in ipairs(p4) do
        p4 = {}
        table.insert(p1, p4)
        v22 = item[1]
        v6 = table.insert
        v7 = v22 .. table.concat(item)
        v6(p4, v7)
        v6 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v6.Visible = false
        end
        v6.Size = UDim2.new(1, 0, 0, 12)
        v6.Parent = section.Box
        table.insert(p4, v6)
        frame = _c1_1("       " .. v22, section, nil, p3, v22, nil, true)
        frame.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(frame, p3[v22])
        table.insert(p4, frame.Instance)
        v7 = Instance.new("ImageLabel")
        v7.BackgroundTransparency = 1
        v7.Image = Atlas.Services.ReplicatedStorage.EggTypes[string.gsub(v22, " ", "") .. "Icon"].Texture
        v7.Position = UDim2.new(0, 25, 0, 0)
        v7.Size = UDim2.new(0, 20, 0, 20)
        v7.Parent = frame.Instance
        frame = Instance.new("Frame")
        frame.BackgroundTransparency = 1
        frame.BorderSizePixel = 0
        frame.Size = UDim2.new(1, 0, 0, 17)
        frame.Parent = section.Box
        table.insert(p4, frame)
        v6 = Instance.new("UIListLayout")
        v6.FillDirection = Enum.FillDirection.Horizontal
        v6.SortOrder = Enum.SortOrder.LayoutOrder
        v6.Wraps = true
        v6.Parent = frame
        for p4, item2 in ipairs(item) do
          if 1 < p4 then
            v6 = _c1_2[item2]
            if v6 then
              v7 = Instance.new("Frame")
              v7.BackgroundTransparency = 1
              v7.BorderSizePixel = 0
              v7.Size = UDim2.new(0, 17, 0, 17)
              v7.Parent = frame
              icon = Instance.new("ImageLabel")
              icon.BackgroundTransparency = 1
              icon.BorderSizePixel = 0
              icon.Image = v6
              icon.Size = UDim2.new(0, 17, 0, 17)
              icon.Position = UDim2.new(0, 0, 0, 0)
              icon.Parent = v7
            else
              v6 = Atlas.UI.Templates.label:Clone()
              v6.AutomaticSize = Enum.AutomaticSize.X
              v6.Text = item2
              v6.TextWrapped = true
              v6.Size = UDim2.new(0, 0, 0, 17)
              v6.Parent = frame
            end
          end
        end
      end
      return
    end
  end)(Atlas.UI.AddToggle, _R[84])
  _R[95].Planters = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local i, item, v10, v15, v17, v20
      v17 = p2[p3]
      if v17 then
        if type(v17) ~= "table" then
          v17 = {}
          p2[p3] = v17
        end
      else
        v17 = {}
        p2[p3] = v17
      end
      v20 = {}
      p1.UIListLayout.Padding = UDim.new(0, 8)
      _c1_1(v20, p1)
      for i, item in ipairs(_c1_2) do
        v15 = {}
        v10 = _c1_3(item[1], p1)
        v20[v10] = v15
        v10.OnFirstOpen = {
          _c1_4,
          v15,
          v10,
          v17,
          item[2],
        }
      end
      return
    end
  end)(_R[97], v31, Atlas.UI.AddSection, i)
  _R[95].RBCBeePriority = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local v2, corner, i, item, v9, v10, color, v12, v13, v15, v16, v19
      local v21, v23, v31, v32, v34, v38, v35, v36, v37
      v2 = p2[p3]
      if v2 and not (type(v2) ~= "table") then
        v23 = v2
      else
        v2 = {}
        p2[p3] = v2
        v23 = v2
      end
      v31 = {}
      v32 = {}
      v9 = {}
      v2 = v9
      v2[1] = "Name"
      v12 = { Box = p1 }
      _c1_1(v31, p1)
      v19 = {}
      for v2 in pairs(Atlas.Modules.BeeTypes) do
        if v2 ~= "Digital" then
          table.insert(v19, v2)
        end
      end
      v34 = {
        Common = 1,
        Rare = 2,
        Epic = 3,
        Legendary = 4,
        Mythic = 5,
        Event = 6,
      }
      corner = function(p1, p2)
        local v1, v2
        v1 = v34[Atlas.Modules.BeeTypes[p1].Rarity]
        v2 = v34[Atlas.Modules.BeeTypes[p2].Rarity]
        if v1 ~= v2 then
          return v1 < v2
        else
          return p1 < p2
        end
      end
      table.sort(v19, corner)
      v21 = #v19
      v15 = (function(_c2_1)
        return function(p1)
          local i, item, i2, item2, v11
          for i, item in ipairs(v31) do
            v11 = p1 == "Name"
            if v11 then
              v11 = i
              if not v11 then
                v11 = _c2_1[item[1]]
                if v11 then
                  v11 = _c2_1[item[1]][1]
                  if not v11 then
                    v11 = v21 + i
                  end
                else
                  v11 = v21 + i
                end
              end
            else
              v11 = _c2_1[item[1]]
              if v11 then
                v11 = _c2_1[item[1]][1]
                if not v11 then
                  v11 = v21 + i
                end
              else
                v11 = v21 + i
              end
            end
            for i2, item2 in ipairs(item) do
              if i2 ~= 1 then
                item2.LayoutOrder = v11
              end
            end
          end
          return
        end
      end)(v23)
      _c1_2("Sort By", v12, { "Name", "Priority" }, nil, v15, v9, 1, { Width = 150 }).Button.Text = "   Sort By: Name"
      v15 = function(p1)
        local i, item, v8, v9, v10
        p1 = Atlas.Data.RBCData[string.lower(p1) .. "bees"]
        for i, item in ipairs(v32) do
          v8 = Atlas.UI.Controls.SetSlider
          v9 = item[2]
          v10 = p1[item[1]]
          if not v10 then
            v10 = v21
          end
          v8(v9, v10, nil, true)
          Atlas.UI.Controls.SetSlider(item[3], 1, nil, true)
        end
        return
      end
      _c1_2("Load Preset", v12, { "Blue", "Red", "White" }, nil, v15, nil, nil, { Width = 150, Clear = true })
      v10 = _c1_3("Priority 1 is more important\nDigital Bee is always prioritized", v12)
      v10.TextXAlignment = Enum.TextXAlignment.Center
      v10.Size = UDim2.new(1, -15, 0, 34)
      for i, item in ipairs(v19) do
        v19 = {}
        table.insert(v19, item)
        table.insert(v31, v19)
        v38 = {}
        table.insert(v38, item)
        table.insert(v32, v38)
        v2 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v2.Visible = false
        end
        v2.Size = UDim2.new(1, 0, 0, 12)
        v2.Parent = p1
        table.insert(v19, v2)
        corner = Atlas.Modules.BeeTypes[item]
        v10 = _c1_3("          " .. item .. " Bee", v12)
        table.insert(v19, v10)
        v2 = Instance.new("ImageLabel")
        v2.BackgroundColor3 = corner.RarityColor3
        v2.BorderSizePixel = 0
        v2.LayoutOrder = 0
        v2.Image = corner.FaceOutline
        if not corner.PrecoloredFace then
          color = corner.ColorType == "Red"
          if color then
            color = Color3.new(0.9176470637321472, 0.29411765933036804, 0.27843138575553894)
            if not color then
              color = corner.ColorType == "Blue"
              if color then
                color = Color3.new(0.35686275362968445, 0.6235294342041016, 0.929411768913269)
                if not color then
                  color = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
                end
              else
                color = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
              end
            end
          else
            color = corner.ColorType == "Blue"
            if color then
              color = Color3.new(0.35686275362968445, 0.6235294342041016, 0.929411768913269)
              if not color then
                color = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
              end
            else
              color = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
            end
          end
          v2.ImageColor3 = color
        end
        v2.Size = UDim2.new(0, 20, 0, 20)
        v2.Position = UDim2.new(0, 8, 0, -2)
        v2.Parent = v10
        corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = v2
        v16 = v23[item]
        if v16 then
          if type(v16) ~= "table" then
            v23[item] = { v21, 1 }
            v16 = v23[item]
          end
        else
          v23[item] = { v21, 1 }
          v16 = v23[item]
        end
        v13 = (function(_c2_1)
          return function(p1)
            local i, item
            if v9[1] ~= "Priority" then
              return
            else
              for i, item in ipairs(_c2_1) do
                if i ~= 1 then
                  item.LayoutOrder = p1
                end
              end
              return
            end
          end
        end)(v19)
        v10 = _c1_4("Priority", v12, v13, 1, v21, v16, 1, { Left = true })
        v10.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(v10, v16[1], nil, true)
        table.insert(v19, v10.Instance)
        table.insert(v38, v10)
        v10 = _c1_4("Minimum Round", v12, nil, 1, 24, v16, 2, { Left = true })
        v10.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(v10, v16[2], nil, true)
        table.insert(v19, v10.Instance)
        table.insert(v38, v10)
      end
      return
    end
  end)(_R[96], Atlas.UI.AddDropdown, Atlas.UI.AddLabel, Atlas.UI.AddSlider)
  _R[12] = {
    "Honey",
    "Red Pollen",
    "White Pollen",
    "Blue Pollen",
    "Goo",
    "Kill Cogmowers",
    "Kill Mechsquitos",
    "Kill Mega Mechsquitos",
    "Field Cogmowers",
    "Field Mechsquitos",
    "Field Mega Mechsquitos",
    "Field Cogturrets",
  }
  i = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5, _c1_6)
    return function(p1, section, p3)
      local ha, i, item, i2, item2, v16, v17, icon, v20, v21, v22, v27
      local _forStack = {}
      local _pc = 560
      while _pc do
        if _pc <= 218 then
          if _pc <= 71 then
            if _pc <= 47 then
              if _pc <= 39 then
                if _pc <= 26 then
                  if _pc <= 25 then
                    return
                  else
                    v27 = {}
                    table.insert(p1, v27)
                    table.insert(v27, item)
                    ha = Atlas.UI.Templates.ha:Clone()
                    if i ~= 1 then
                      _pc = 84
                    else
                      _pc = 71
                    end
                  end
                else
                  v21 = _c1_3("       " .. item, section, nil, v22, 1, nil, true)
                  v21.Instance.Size = UDim2.new(1, -15, 0, 20)
                  Atlas.UI.Controls.ToggleSwitch(v21, v22[1])
                  table.insert(v27, v21.Instance)
                  icon = Instance.new("ImageLabel")
                  icon.BackgroundTransparency = 1
                  icon.Image = Atlas.Services.ReplicatedStorage.EggTypes[string.gsub(item, " ", "") .. "Icon"].Texture
                  icon.Position = UDim2.new(0, 25, 0, 0)
                  icon.Size = UDim2.new(0, 20, 0, 20)
                  icon.Parent = v21.Instance
                  v16 = _c1_4("Quest Required", section, _c1_5, nil, nil, v22, 2, { Multiple = true })
                  Atlas.UI.Controls.SetDropdown(v16, v22[2])
                  table.insert(v27, v16.Instance)
                  if ha then
                    _pc = 220
                  else
                    _pc = 238
                  end
                end
              else
                if _pc <= 45 then
                  if item ~= "Stinger" then
                    _pc = 68
                  else
                    _pc = 66
                  end
                else
                  v22 = p3[item]
                  _pc = 39
                end
              end
            else
              if _pc <= 66 then
                if _pc <= 50 then
                  if type(v22) ~= "table" then
                    _pc = 45
                  else
                    _pc = 39
                  end
                else
                  p3[item] = { false, false, false, false }
                  _pc = 47
                end
              else
                if _pc <= 68 then
                  if ha then
                    _pc = 77
                  else
                    _pc = 437
                  end
                else
                  ha.Visible = false
                  _pc = 84
                end
              end
            end
          else
            if _pc <= 143 then
              if _pc <= 92 then
                if _pc <= 84 then
                  if _pc <= 77 then
                    p3[item] = {
                      false,
                      false,
                      true,
                      true,
                      false,
                      false,
                      1,
                    }
                    _pc = 47
                  else
                    ha.Size = UDim2.new(1, 0, 0, 12)
                    ha.Parent = section.Box
                    table.insert(v27, ha)
                    v22 = p3[item]
                    ha = string.find(item, "Drive", 1, true)
                    i2 = not v22
                    if v22 then
                      _pc = 50
                    else
                      _pc = 92
                    end
                  end
                else
                  if i2 then
                    _pc = 45
                  else
                    _pc = 39
                  end
                end
              else
                if _pc <= 131 then
                  v20 = item == "Gumdrops"
                  if v20 then
                    _pc = 218
                  else
                    _pc = 293
                  end
                else
                  icon = _c1_3("Auto Stinger", section, nil, v22, 3, nil, true)
                  Atlas.UI.Controls.ToggleSwitch(icon, v22[3])
                  table.insert(v27, icon.Instance)
                  icon = _c1_3("Auto Star Saw", section, nil, v22, 4, nil, true)
                  Atlas.UI.Controls.ToggleSwitch(icon, v22[4])
                  table.insert(v27, icon.Instance)
                  _pc = 473
                end
              end
            else
              if _pc <= 198 then
                if _pc <= 180 then
                  i2 = item == "Snowflake"
                  _pc = 563
                else
                  i2 = "mins)"
                  _pc = 334
                end
              else
                if _pc <= 201 then
                  i2 = "secs)"
                  if i2 then
                    _pc = 334
                  else
                    _pc = 198
                  end
                else
                  v20 = 2
                  _pc = 561
                end
              end
            end
          end
        else
          if _pc <= 400 then
            if _pc <= 255 then
              if _pc <= 238 then
                if _pc <= 236 then
                  if _pc <= 220 then
                    icon = _c1_3("Require Digital Bee", section, nil, v22, 3, nil, true)
                    Atlas.UI.Controls.ToggleSwitch(icon, v22[3])
                    table.insert(v27, icon.Instance)
                    icon = _c1_3("Always Use If Max (with Digital)", section, nil, v22, 4, nil, true)
                    Atlas.UI.Controls.ToggleSwitch(icon, v22[4])
                    table.insert(v27, icon.Instance)
                    icon = _c1_3("Reset To Use Multiple (with Digital)", section, nil, v22, 5, nil, true)
                    Atlas.UI.Controls.ToggleSwitch(icon, v22[5])
                    table.insert(v27, icon.Instance)
                    icon = _c1_3("Only Use If Remaining Is Above Limit", section, nil, v22, 6, nil, true)
                    Atlas.UI.Controls.ToggleSwitch(icon, v22[6])
                    table.insert(v27, icon.Instance)
                    v16 = _c1_6("Minimum Amount To Always Have", section, nil, 1, 4, v22, 7, { Left = true })
                    Atlas.UI.Controls.SetSlider(v16, v22[7], nil, true)
                    table.insert(v27, v16.Instance)
                    _pc = 473
                  else
                    i2 = item == "Stinger"
                    _pc = 564
                  end
                else
                  if item ~= "Stinger" then
                    _pc = 413
                  else
                    _pc = 143
                  end
                end
              else
                if _pc <= 240 then
                  icon = _c1_3("Use When " .. item2, section, nil, v22, i2 + 4, nil, true)
                  Atlas.UI.Controls.ToggleSwitch(icon, v22[i2 + 4])
                  table.insert(v27, icon.Instance)
                  _pc = 398
                else
                  v16 = _c1_6(v17, section, nil, v20, 60, v22, 3, { Left = true })
                  Atlas.UI.Controls.SetSlider(v16, v22[3], nil, true)
                  table.insert(v27, v16.Instance)
                  icon = _c1_3("Use After Interval", section, nil, v22, 4, nil, true)
                  Atlas.UI.Controls.ToggleSwitch(icon, v22[4])
                  table.insert(v27, icon.Instance)
                  ha = {}
                  item2 = ha
                  item2[1] = "Pop Star"
                  item2[2] = "Scorching Star"
                  item2[3] = "Gummy Star"
                  do local _i, _s, _c = ipairs(ha); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 398
                end
              end
            else
              if _pc <= 334 then
                if _pc <= 293 then
                  v20 = 1
                  _pc = 255
                else
                  v17 = "Interval (" .. i2
                  v20 = item == "Snowflake"
                  if v20 then
                    _pc = 415
                  else
                    _pc = 131
                  end
                end
              else
                if _pc <= 398 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i2 = _gv0
                    item2 = _gv1
                    _pc = 240
                  else
                    _pc = 400
                  end
                else
                  table.remove(_forStack)
                  _pc = 473
                end
              end
            end
          else
            if _pc <= 560 then
              if _pc <= 437 then
                if _pc <= 415 then
                  if _pc <= 413 then
                    i2 = item == "Gumdrops"
                    if i2 then
                      _pc = 201
                    else
                      _pc = 236
                    end
                  else
                    v20 = 3
                    _pc = 562
                  end
                else
                  p3[item] = {
                    false,
                    false,
                    _c1_2[item],
                    false,
                    false,
                    false,
                    false,
                  }
                  _pc = 47
                end
              else
                if _pc <= 473 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 26
                  else
                    _pc = 25
                  end
                else
                  do local _i, _s, _c = ipairs(_c1_1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 473
                end
              end
            else
              if _pc <= 562 then
                if _pc <= 561 then
                  if v20 then
                    _pc = 255
                  else
                    _pc = 293
                  end
                else
                  if v20 then
                    _pc = 255
                  else
                    _pc = 131
                  end
                end
              else
                if _pc <= 563 then
                  if i2 then
                    _pc = 201
                  else
                    _pc = 198
                  end
                else
                  if i2 then
                    _pc = 201
                  else
                    _pc = 180
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(_R[11], _R[99], Atlas.UI.AddToggle, Atlas.UI.AddDropdown, _R[12], Atlas.UI.AddSlider)
  v8 = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3, p4, p5, p6, p7)
      local v3, v7, v8, v10, v14
      v3 = string.gsub(string.gsub(p4, "Rounds ", ""), "Round ", "")
      v8 = p3[v3]
      if v8 then
        if type(v8) ~= "table" then
          v8 = {}
          p3[v3] = v8
        end
      else
        v8 = {}
        p3[v3] = v8
      end
      v10 = {}
      v14 = _c1_1(p4, p1)
      v7 = function()
        local i, item, v5, k, v
        p3[v3] = v5
        Atlas.Utils.SaveConfig()
        v14.Instance:Destroy()
        v14 = nil
        Atlas.UI.Controls.ToggleDropdown(p6, {}, false)
        for i, item in ipairs(p5) do
          p7[item] = true
          Atlas.UI.Controls.AddDropdownItem(p6, {}, "Round " .. item)
        end
        for k, v in pairs(p6.Items) do
          v[1].LayoutOrder = tonumber(string.match(k, "%d+"))
        end
        return
      end
      _c1_2("Delete Group", v14, v7)
      p2[v14] = v10
      v14.OnFirstOpen = { _c1_3, v10, v14, v8 }
      return
    end
  end)(Atlas.UI.AddSection, Atlas.UI.AddButton, i)
  _R[95].RBCMaterials = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3)
      local i, k, v, v6, v7, v9, v11, v12, v13, v30, v33, v40
      local packed, v14
      i = p2[p3]
      if i and not (type(i) ~= "table") then
        v9 = i
      else
        i = {}
        p2[p3] = i
        v9 = i
      end
      v11 = {}
      v30 = { Box = p1 }
      p1.UIListLayout.Padding = UDim.new(0, 8)
      _c1_1(v11, p1)
      v12 = {}
      for _i_2 = 1, 25 do
        i = _i_2
        v12[i] = true
      end
      i = nil
      v33 = (function(_c2_1)
        return function(p1_2)
          local v2, v3, v4, v5, v6, v12_2, v21, k, v
          local _forStack = {}
          local _pc = 136
          while _pc do
            if _pc <= 77 then
              if _pc <= 49 then
                if _pc <= 11 then
                  if _pc <= 3 then
                    if _pc <= 1 then
                      _c1_3(p1, v11, _c2_1, "Round " .. v12_2, { v12_2 }, i, v12)
                      return
                    else
                      v12_2 = v2
                      if v21 then
                        _pc = 129
                      else
                        _pc = 67
                      end
                    end
                  else
                    if _pc <= 9 then
                      table.remove(_forStack)
                      if v2 then
                        _pc = 26
                      else
                        _pc = 13
                      end
                    else
                      table.remove(_forStack)
                      if v12_2 then
                        _pc = 175
                      else
                        _pc = 149
                      end
                    end
                  end
                else
                  if _pc <= 26 then
                    if _pc <= 13 then
                      table.sort(v6)
                      k, v, p1_2 = ipairs(v6)
                      v2 = true
                      v3 = "Rounds "
                      table.insert(_forStack, _prepGenIter(k, v, p1_2))
                      _pc = 116
                    else
                      v3 = "Rounds " .. v12_2 .. " - " .. v21
                      _pc = 52
                    end
                  else
                    if _pc <= 35 then
                      table.remove(_forStack)
                      _pc = 52
                    else
                      v2 = true
                      _pc = 50
                    end
                  end
                end
              else
                if _pc <= 67 then
                  if _pc <= 52 then
                    if _pc <= 50 then
                      local _lf = _forStack[#_forStack]
                      _lf.cur = _lf.cur + _lf.step
                      if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                        v3 = _lf.cur
                        _pc = 131
                      else
                        _pc = 9
                      end
                    else
                      _c1_3(p1, v11, _c2_1, v3, v6, i, v12)
                      return
                    end
                  else
                    if _pc <= 59 then
                      v21 = v2
                      _pc = 106
                    else
                      v21 = v2
                      _pc = 106
                    end
                  end
                else
                  if _pc <= 76 then
                    if _pc <= 69 then
                      v2 = false
                      _pc = 9
                    else
                      if v21 then
                        _pc = 129
                      else
                        _pc = 67
                      end
                    end
                  else
                    table.insert(_forStack, { kind = "num", cur = v12_2 - 1, lim = v21, step = 1 })
                    _pc = 49
                  end
                end
              end
            else
              if _pc <= 106 then
                if _pc <= 97 then
                  if _pc <= 82 then
                    if _pc <= 80 then
                      if v2 < v12_2 then
                        _pc = 3
                      else
                        _pc = 76
                      end
                    else
                      Atlas.UI.Controls.RemoveDropdownItem(i, v3)
                      v2 = tonumber(string.match(v3, "%d+"))
                      table.insert(v6, v2)
                      if v12_2 then
                        _pc = 80
                      else
                        _pc = 117
                      end
                    end
                  else
                    if _pc <= 96 then
                      if v2 then
                        _pc = 102
                      else
                        _pc = 97
                      end
                    else
                      v3 = v3 .. ", "
                      _pc = 100
                    end
                  end
                else
                  if _pc <= 102 then
                    if _pc <= 100 then
                      v3 = v3 .. v
                      _pc = 116
                    else
                      v2 = false
                      _pc = 100
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      v3 = _gv0
                      _pc = 82
                    else
                      _pc = 11
                    end
                  end
                end
              else
                if _pc <= 131 then
                  if _pc <= 117 then
                    if _pc <= 116 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 96
                      else
                        _pc = 35
                      end
                    else
                      v12_2 = v2
                      if v21 then
                        _pc = 129
                      else
                        _pc = 67
                      end
                    end
                  else
                    if _pc <= 129 then
                      if v21 < v2 then
                        _pc = 59
                      else
                        _pc = 106
                      end
                    else
                      if p1_2["Round " .. v3] then
                        _pc = 49
                      else
                        _pc = 69
                      end
                    end
                  end
                else
                  if _pc <= 149 then
                    if _pc <= 136 then
                      v6 = {}
                      v3, v4, v5 = pairs(p1_2)
                      v12_2 = nil
                      v21 = nil
                      table.insert(_forStack, _prepGenIter(v3, v4, v5))
                      _pc = 106
                    else
                      return
                    end
                  else
                    if v12_2 ~= v21 then
                      _pc = 77
                    else
                      _pc = 1
                    end
                  end
                end
              end
            end
          end
        end
      end)(v9)
      i = _c1_2("Create Group", v30, nil, nil, v33, nil, nil, { Left = true, Width = 150, Multiple = true, Close = true })
      for k, v in pairs(v9) do
        if type(v) == "table" then
          if string.find(k, "Round ", 1, true) then
            packed = table.pack(string.match(k, "%d+"))
            packed = tonumber(table.unpack(packed, 1, packed.n))
            if 1 <= packed and packed <= 25 then
              v12[packed] = nil
              _c1_3(p1, v11, v9, "Round " .. k, { packed }, i, v12)
            end
          elseif string.find(k, "-", 1, true) then
            v13 = tonumber(string.match(k, "%d+"))
            v7 = tonumber(string.match(k, "%d+", string.find(k, "-", 1, true) + 1))
            if v13 then
              v6 = v7
              if v6 then
                v6 = v13 >= 1
                if v6 then
                  v6 = v7 <= 25
                  if v6 and v13 < v7 then
                    v40 = {}
                    for v6 = v13, v7 do
                      v12[v6] = nil
                      table.insert(v40, v6)
                    end
                    _c1_3(p1, v11, v9, "Rounds " .. k, v40, i, v12)
                  end
                end
              end
            else
              v6 = v13
              if v6 then
                v6 = v13 >= 1
                if v6 then
                  v6 = v7 <= 25
                  if v6 and v13 < v7 then
                    v40 = {}
                    for v6 = v13, v7 do
                      v12[v6] = nil
                      table.insert(v40, v6)
                    end
                    _c1_3(p1, v11, v9, "Rounds " .. k, v40, i, v12)
                  end
                end
              end
            end
          else
            v40 = {}
            for v6 in string.gmatch(k, "%d+") do
              v13 = tonumber(v6)
              if 1 <= v13 and v13 <= 25 then
                v12[v13] = nil
                table.insert(v40, v13)
              end
            end
            _c1_3(p1, v11, v9, "Rounds " .. k, v40, i, v12)
          end
        end
      end
      for p2 in pairs(v12) do
        Atlas.UI.Controls.AddDropdownItem(i, v30, "Round " .. p2)
      end
      return
    end
  end)(_R[97], Atlas.UI.AddDropdown, v8)
  _R[12] = { "Common", "Rare", "Epic", "Legendary" }
  v13 = {}
  for _i_7 = 1, 25 do
    i = _i_7
    table.insert(v13, "Round " .. i)
  end
  i = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, section, p3, p4)
      local i, item, v7, v8, item2, v15, i2, item3, i3, item4, v21, v23
      local v25
      section.Instance.AutomaticSize = Enum.AutomaticSize.Y
      section.Instance.Size = UDim2.new(1, 0, 0, 0)
      section.Box.UIPadding.PaddingBottom = UDim.new(0, 8)
      section.Box.AutomaticSize = Enum.AutomaticSize.Y
      section.Box.Size = UDim2.new(1, 0, 0, 0)
      for i, item in ipairs(p4) do
        v25 = {}
        table.insert(p1, v25)
        table.insert(v25, item.Name .. item.Description)
        v7 = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          v7.Visible = false
        end
        v7.Size = UDim2.new(1, 0, 0, 12)
        v7.Parent = section.Box
        table.insert(v25, v7)
        v8 = p3[item.Name]
        v7 = not v8
        if v8 then
          if type(v8) ~= "table" then
            p3[item.Name] = { false, false, item.MaxStacks, false }
            v8 = p3[item.Name]
          end
        elseif v7 then
          p3[item.Name] = { false, false, item.MaxStacks, false }
          v8 = p3[item.Name]
        end
        item2 = _c1_1(item.Name, section, nil, v8, 1, nil, true)
        Atlas.UI.Controls.ToggleSwitch(item2, v8[1])
        table.insert(v25, item2.Instance)
        item2 = _c1_1("Lock Upgrade", section, nil, v8, 2, nil, true)
        Atlas.UI.Controls.ToggleSwitch(item2, v8[2])
        table.insert(v25, item2.Instance)
        if 1 < item.MaxStacks then
          item2 = _c1_2("Maximum Level", section, nil, 1, item.MaxStacks, v8, 3, { Left = true })
          Atlas.UI.Controls.SetSlider(item2, v8[3], nil, true)
          table.insert(v25, item2.Instance)
        end
        item2 = _c1_3("Rounds To Buy At", section, _c1_4, nil, nil, v8, 4, { Multiple = true, Blacklist = true })
        Atlas.UI.Controls.SetDropdown(item2, v8[4])
        table.insert(v25, item2.Instance)
        v23 = {}
        for p4, item2 in ipairs(item.BuffMods) do
          if item2.Params and item2.Params.Zone then
            v23[p4] = item2.Params.Zone
          end
        end
        if next(v23) then
          p4 = Instance.new("Frame")
          p4.AutomaticSize = Enum.AutomaticSize.Y
          p4.BackgroundTransparency = 1
          p4.BorderSizePixel = 0
          p4.Size = UDim2.new(1, 0, 0, 0)
          p4.Parent = section.Box
          table.insert(v25, p4)
          v7 = Instance.new("UIListLayout")
          v7.FillDirection = Enum.FillDirection.Horizontal
          v7.SortOrder = Enum.SortOrder.LayoutOrder
          v7.Wraps = true
          v7.Parent = p4
          for i2, item3 in ipairs(Atlas.ClientStatCache(Atlas.Modules.Buffs.GetModDescArray, item.Name, 1)) do
            item4 = item3[1]
            item2 = v23[i2]
            if item2 then
              i3 = string.gsub(item4, item2 .. " Pollen", "")
            else
              i3 = item4
            end
            v7 = Atlas.UI.Templates.label:Clone()
            v7.AutomaticSize = Enum.AutomaticSize.X
            v7.RichText = true
            v15 = i2 == 1
            if v15 then
              v15 = "Buffs: "
              if not v15 then
                v15 = ", "
              end
            else
              v15 = ", "
            end
            v21 = item3[2]
            if v21 then
              v21 = "\"#ff6040\""
              if not v21 then
                v21 = "\"#5aff5a\""
              end
            else
              v21 = "\"#5aff5a\""
            end
            v7.Text = v15 .. "<font color=" .. v21 .. "> " .. i3 .. "</font>"
            v7.TextWrapped = true
            v7.Size = UDim2.new(0, 0, 0, 17)
            v7.Parent = p4
            if item2 then
              v7 = Instance.new("Frame")
              v7.BackgroundTransparency = 1
              v7.BorderSizePixel = 0
              v7.Size = UDim2.new(0, 12, 0, 17)
              v7.Parent = p4
              v8 = Instance.new("ImageLabel")
              v8.BackgroundTransparency = 1
              v8.BorderSizePixel = 0
              v8.Image = _c1_5[item2]
              v8.Size = UDim2.new(0, 17, 0, 17)
              v8.Position = UDim2.new(0, 0, 0, 0)
              v8.Parent = v7
            end
          end
        else
          item2 = {}
          for i3, item4 in ipairs(Atlas.ClientStatCache(Atlas.Modules.Buffs.GetModDescArray, item.Name, 1)) do
            v7 = table.insert
            p4 = item4[2]
            if p4 then
              p4 = "\"#ff6040\""
              if not p4 then
                p4 = "\"#5aff5a\""
              end
            else
              p4 = "\"#5aff5a\""
            end
            v7(item2, "<font color=" .. p4 .. "> " .. item4[1] .. "</font>")
          end
          v8 = Atlas.UI.Templates.label:Clone()
          v8.AutomaticSize = Enum.AutomaticSize.XY
          v8.RichText = true
          v8.Text = "Buffs: " .. table.concat(item2, ", ")
          v8.TextWrapped = true
          v8.Parent = section.Box
          table.insert(v25, v8)
        end
      end
      return
    end
  end)(Atlas.UI.AddToggle, Atlas.UI.AddSlider, Atlas.UI.AddDropdown, v13, _R[84])
  _R[95].RBCUpgrades = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local v4, i, item, v15, v20, v22
      v22 = p2[p3]
      if v22 then
        if type(v22) ~= "table" then
          v22 = {}
          p2[p3] = v22
        end
      else
        v22 = {}
        p2[p3] = v22
      end
      v4 = {}
      p1.UIListLayout.Padding = UDim.new(0, 8)
      _c1_1(v4, p1)
      for i, item in ipairs(Atlas.Modules.RBCUpgradeTypes) do
        v20 = {}
        v15 = _c1_2(_c1_3[i] .. " Upgrades", p1)
        v4[v15] = v20
        v15.OnFirstOpen = {
          _c1_4,
          v20,
          v15,
          v22,
          item,
        }
        v15.IgnoreTween = true
      end
      return
    end
  end)(_R[97], Atlas.UI.AddSection, _R[12], i)
  _R[12] = {
    "Bear Morph",
    "Baby Love",
    "Inspire",
    "Focus",
    "Red Boost",
    "Blue Boost",
    "Duped Tokens In Field",
    "Amount Of Marks In Field",
  }
  i = {
    ["Bear Morph"] = "morph",
    ["Baby Love"] = "love",
    Inspire = "inspire",
    Focus = "focus",
    ["Red Boost"] = "red",
    ["Blue Boost"] = "blue",
    ["Duped Tokens In Field"] = "duped",
    ["Amount Of Marks In Field"] = "marks",
  }
  _R[95].SmileyBoosts = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3)
      local ha, v10, v11, v14, v16, v24, v26, v28
      v24 = p2[p3]
      if v24 then
        if type(v24) ~= "table" then
          v24 = {}
          p2[p3] = v24
        end
      else
        v24 = {}
        p2[p3] = v24
      end
      v26 = {}
      v16 = { Box = p1 }
      _c1_1(v26, p1)
      for p2, p3 in ipairs(_c1_2) do
        v28 = {}
        table.insert(v28, p3)
        table.insert(v26, v28)
        if p3 ~= "Baby Love" then
          ha = Atlas.UI.Templates.ha:Clone()
          if p2 == 1 then
            ha.Visible = false
          end
          ha.Size = UDim2.new(1, 0, 0, 12)
          ha.Parent = p1
          table.insert(v28, ha)
        else
          table.insert(v28, false)
        end
        v10 = _c1_3[p3]
        v11 = v24[v10]
        if v11 then
          if type(v11) ~= "table" then
            v24[v10] = { false, 0 }
            v11 = v24[v10]
          end
        else
          v24[v10] = { false, 0 }
          v11 = v24[v10]
        end
        ha = _c1_4(p3, v16, nil, v11, 1, nil, true)
        ha.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(ha, v11[1])
        table.insert(v28, ha.Instance)
        if p3 ~= "Bear Morph" then
          if p3 ~= "Baby Love" then
            v14 = _c1_5("Minimum", v16, nil, 0, 10, v11, 2, { Left = true })
            v14.Instance.Size = UDim2.new(1, -15, 0, 20)
            Atlas.UI.Controls.SetSlider(v14, v11[2], nil, true)
            table.insert(v28, v14.Instance)
          end
        end
      end
      return
    end
  end)(_R[96], _R[12], i, Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Stickers = (function(_c1_1)
    return function(p1, p2, p3)
      local v2, v3, v, v7, v8, name, imgBtn, v11, v12, v13, frame, label
      local v18, v20, v22, icon, label2, v26, v21
      v2 = p2[p3]
      if v2 and not (type(v2) ~= "table") then
        v18 = v2
      else
        v2 = {}
        p2[p3] = v2
        v18 = v2
      end
      v7 = {}
      v2 = v7
      v2[1] = "All"
      v20 = {}
      v = p1.TextBox.Changed
      v3 = v
      v2 = v.Connect
      v = function()
        local i, item, v6, v7_2, v9, v15
        for i, item in ipairs(v20) do
          if p1.Parent then
            v15 = v7[1]
            v6 = string.find(string.lower(item[1]), string.lower(p1.TextBox.Text), 1, true)
            if v6 then
              v6 = true
              if not v6 then
                v6 = false
              end
            else
              v6 = false
            end
            v7_2 = item[2]
            if v6 then
              v9 = v15 == "All"
              if not v9 then
                v9 = v15 == "Enabled"
                if v9 then
                  v9 = item[3]
                  if not v9 then
                    v9 = v15 == "Disabled"
                    if v9 then
                      v9 = not item[3]
                    end
                  end
                else
                  v9 = v15 == "Disabled"
                  if v9 then
                    v9 = not item[3]
                  end
                end
              end
            else
              v9 = v6
            end
            v7_2.Visible = v9
            item[4] = v6
          else
            return
          end
        end
        return
      end
      v2(v3, v)
      v13 = function(p1)
        local i, item, v5, v6
        for i, item in ipairs(v20) do
          v5 = item[2]
          v6 = item[4]
          if p1 ~= "All" then
            if p1 ~= "Enabled" then
              if p1 == "Disabled" then
                if v6 then
                  v6 = not item[3]
                end
                v5.Visible = v6
              end
            else
              if v6 then
                v6 = item[3]
              end
              v5.Visible = v6
            end
          else
            v5.Visible = v6
          end
        end
        return
      end
      _c1_1("Filter", { Box = p1 }, { "All", "Enabled", "Disabled" }, nil, v13, v7, 1, { Width = 150 }).Button.Text = "   Filter: All"
      v3 = Atlas.UI.Templates.ha:Clone()
      v3.Size = UDim2.new(1, 0, 0, 4)
      v3.Parent = p1
      frame = Instance.new("Frame")
      frame.AutomaticSize = Enum.AutomaticSize.XY
      frame.BackgroundTransparency = 1
      frame.BorderSizePixel = 0
      frame.Parent = p1
      v2 = Instance.new("UIGridLayout")
      v2.CellSize = UDim2.new(0, 52, 0, 52)
      v2.CellPadding = UDim2.new(0, 4, 0, 4)
      v2.FillDirectionMaxCells = 20
      v2.SortOrder = Enum.SortOrder.LayoutOrder
      v2.Parent = frame
      label = Instance.new("TextLabel")
      label.AnchorPoint = Vector2.new(1, 1)
      label.BackgroundTransparency = 1
      label.Font = Enum.Font.SourceSans
      label.TextScaled = true
      label.TextSize = 14
      label.TextXAlignment = Enum.TextXAlignment.Right
      label.Position = UDim2.new(1, 0, 1, 0)
      label.Size = UDim2.new(0.30000001192092896, 0, 0.30000001192092896, 0)
      label.Text = "✅"
      label.ZIndex = 2
      for v3, v in pairs(Atlas.Modules.StickerTypes) do
        v2 = v.Test
        v13 = not v2
        if v2 then
          if v13 then
            v13 = not v.HiddenFromIndex
            if v13 then
              v13 = v.CosmeticType == "Sticker"
              if v13 and not string.find(v3, "Star Sign", 1, true) then
                imgBtn = Instance.new("ImageButton")
                imgBtn.BackgroundTransparency = 1
                imgBtn.LayoutOrder = v.SortID
                imgBtn.Parent = frame
                v2 = v18[v.Name]
                v8 = {}
                name = v.Name
                if v2 then
                  v11 = true
                  if not v11 then
                    v11 = nil
                  end
                else
                  v11 = v2
                  if not v11 then
                    v11 = nil
                  end
                end
                v8[1] = name
                v8[2] = imgBtn
                v8[3] = v11
                v8[4] = true
                table.insert(v20, v8)
                v22 = label:Clone()
                if v2 then
                  v2 = true
                  if not v2 then
                    v2 = false
                  end
                else
                  v2 = false
                end
                v22.Visible = v2
                v22.Parent = imgBtn
                icon = Instance.new("ImageLabel")
                icon.AnchorPoint = Vector2.new(0.5, 0.5)
                icon.BackgroundTransparency = 1
                icon.Image = v.Image
                icon.Position = UDim2.new(0.5, 0, 0.5, 0)
                icon.Size = UDim2.new(1, 0, 1, 0)
                icon.Parent = imgBtn
                v12 = Atlas.Services.TextService:GetTextSize(v.Name, 20, Enum.Font.Highway, Vector2.new(500, 200)).X
                v13 = Atlas.Services.TextService:GetTextSize(v.StackBuffDesc, 20, Enum.Font.Highway, Vector2.new(500, 200)).X
                label2 = Instance.new("TextLabel")
                label2.BackgroundColor3 = Color3.new(0.003921568859368563, 0.003921568859368563, 0.003921568859368563)
                label2.BackgroundTransparency = 0.3
                label2.BorderSizePixel = 0
                label2.TextColor3 = Color3.new(1, 1, 1)
                label2.Font = Enum.Font.Highway
                label2.TextSize = 20
                label2.TextXAlignment = Enum.TextXAlignment.Center
                label2.Text = v.Name .. "\n" .. v.StackBuffDesc
                label2.Size = UDim2.fromOffset(math.max(v12, v13) + 10, 40)
                label2.ZIndex = 2
                v2 = Instance.new("UICorner")
                v2.CornerRadius = UDim.new(0, 4)
                v2.Parent = label2
                name = (function(_c2_1, _c2_2)
                  return function()
                    local v12
                    v12 = Atlas.Services.GetService("GuiService"):GetGuiInset()
                    _c2_1:TweenSize(UDim2.new(1.2999999523162842, 0, 1.2999999523162842, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15, true)
                    _c2_2.Position = UDim2.fromOffset(_c2_1.AbsolutePosition.X + _c2_1.AbsoluteSize.X / 2 + v12.X - _c2_2.Size.X.Offset / 2, _c2_1.AbsolutePosition.Y + v12.Y - 25)
                    _c2_2.Parent = Atlas.UI.ScreenGui
                    return
                  end
                end)(icon, label2)
                imgBtn.MouseEnter:Connect(name)
                v13 = (function(_c2_1, _c2_2)
                  return function()
                    _c2_1:TweenSize(UDim2.new(1, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.1, true)
                    _c2_2.Parent = nil
                    return
                  end
                end)(icon, label2)
                imgBtn.MouseLeave:Connect(v13)
                v26 = (function(_c2_1, _c2_2, _c2_3, _c2_4, _c2_5)
                  return function()
                    local v3, v5, v7_2
                    if _c2_1[_c2_2.Name] then
                      _c2_3.Visible = false
                      _c2_4[3] = v7_2
                      _c2_1[_c2_2.Name] = v7_2
                    else
                      _c2_3.Visible = true
                      _c2_4[3] = true
                      _c2_1[_c2_2.Name] = true
                    end
                    v3 = _c2_5
                    v5 = _c2_4[4]
                    if v5 then
                      v5 = v7[1] == "All"
                      if not v5 then
                        if v7[1] ~= "Enabled" then
                          v5 = v7[1] == "Disabled"
                          if v5 then
                            v5 = not _c2_4[3]
                          end
                        else
                          v5 = _c2_4[3]
                          if not v5 then
                            v5 = v7[1] == "Disabled"
                            if v5 then
                              v5 = not _c2_4[3]
                            end
                          end
                        end
                      end
                    end
                    v3.Visible = v5
                    Atlas.State.Timers.stacker()
                    Atlas.Utils.SaveConfig()
                    return
                  end
                end)(v18, v, v22, v8, imgBtn)
                imgBtn.MouseButton1Click:Connect(v26)
              end
            end
          end
        else
          v13 = not v.System
          if v13 then
            v13 = not v.HiddenFromIndex
            if v13 then
              v13 = v.CosmeticType == "Sticker"
              if v13 and not string.find(v3, "Star Sign", 1, true) then
                imgBtn = Instance.new("ImageButton")
                imgBtn.BackgroundTransparency = 1
                imgBtn.LayoutOrder = v.SortID
                imgBtn.Parent = frame
                v2 = v18[v.Name]
                v8 = {}
                name = v.Name
                if v2 then
                  v11 = true
                  if not v11 then
                    v11 = nil
                  end
                else
                  v11 = v2
                  if not v11 then
                    v11 = nil
                  end
                end
                v8[1] = name
                v8[2] = imgBtn
                v8[3] = v11
                v8[4] = true
                table.insert(v20, v8)
                v22 = label:Clone()
                if v2 then
                  v2 = true
                  if not v2 then
                    v2 = false
                  end
                else
                  v2 = false
                end
                v22.Visible = v2
                v22.Parent = imgBtn
                icon = Instance.new("ImageLabel")
                icon.AnchorPoint = Vector2.new(0.5, 0.5)
                icon.BackgroundTransparency = 1
                icon.Image = v.Image
                icon.Position = UDim2.new(0.5, 0, 0.5, 0)
                icon.Size = UDim2.new(1, 0, 1, 0)
                icon.Parent = imgBtn
                v12 = Atlas.Services.TextService:GetTextSize(v.Name, 20, Enum.Font.Highway, Vector2.new(500, 200)).X
                v13 = Atlas.Services.TextService:GetTextSize(v.StackBuffDesc, 20, Enum.Font.Highway, Vector2.new(500, 200)).X
                label2 = Instance.new("TextLabel")
                label2.BackgroundColor3 = Color3.new(0.003921568859368563, 0.003921568859368563, 0.003921568859368563)
                label2.BackgroundTransparency = 0.3
                label2.BorderSizePixel = 0
                label2.TextColor3 = Color3.new(1, 1, 1)
                label2.Font = Enum.Font.Highway
                label2.TextSize = 20
                label2.TextXAlignment = Enum.TextXAlignment.Center
                label2.Text = v.Name .. "\n" .. v.StackBuffDesc
                label2.Size = UDim2.fromOffset(math.max(v12, v13) + 10, 40)
                label2.ZIndex = 2
                v2 = Instance.new("UICorner")
                v2.CornerRadius = UDim.new(0, 4)
                v2.Parent = label2
                name = (function(_c2_1, _c2_2)
                  return function()
                    local v12
                    v12 = Atlas.Services.GetService("GuiService"):GetGuiInset()
                    _c2_1:TweenSize(UDim2.new(1.2999999523162842, 0, 1.2999999523162842, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15, true)
                    _c2_2.Position = UDim2.fromOffset(_c2_1.AbsolutePosition.X + _c2_1.AbsoluteSize.X / 2 + v12.X - _c2_2.Size.X.Offset / 2, _c2_1.AbsolutePosition.Y + v12.Y - 25)
                    _c2_2.Parent = Atlas.UI.ScreenGui
                    return
                  end
                end)(icon, label2)
                imgBtn.MouseEnter:Connect(name)
                v13 = (function(_c2_1, _c2_2)
                  return function()
                    _c2_1:TweenSize(UDim2.new(1, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.1, true)
                    _c2_2.Parent = nil
                    return
                  end
                end)(icon, label2)
                imgBtn.MouseLeave:Connect(v13)
                v26 = (function(_c2_1, _c2_2, _c2_3, _c2_4, _c2_5)
                  return function()
                    local v3, v5, v7_2
                    if _c2_1[_c2_2.Name] then
                      _c2_3.Visible = false
                      _c2_4[3] = v7_2
                      _c2_1[_c2_2.Name] = v7_2
                    else
                      _c2_3.Visible = true
                      _c2_4[3] = true
                      _c2_1[_c2_2.Name] = true
                    end
                    v3 = _c2_5
                    v5 = _c2_4[4]
                    if v5 then
                      v5 = v7[1] == "All"
                      if not v5 then
                        if v7[1] ~= "Enabled" then
                          v5 = v7[1] == "Disabled"
                          if v5 then
                            v5 = not _c2_4[3]
                          end
                        else
                          v5 = _c2_4[3]
                          if not v5 then
                            v5 = v7[1] == "Disabled"
                            if v5 then
                              v5 = not _c2_4[3]
                            end
                          end
                        end
                      end
                    end
                    v3.Visible = v5
                    Atlas.State.Timers.stacker()
                    Atlas.Utils.SaveConfig()
                    return
                  end
                end)(v18, v, v22, v8, imgBtn)
                imgBtn.MouseButton1Click:Connect(v26)
              end
            end
          end
        end
      end
      label:Destroy()
      return
    end
  end)(Atlas.UI.AddDropdown)
  return
end
