-- ============================================================================
-- Atlas BSS :: ui/modals.lua
-- Configuration modals (BearPriority, Bee, BeequipBuy/Delete, Materials, Mutations, Planters, RBC, SmileyBoosts, Stickers)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _newCell, _prepGenIter = _RT._newCell, _RT._prepGenIter

  local i, v8, v9, v13, v16, v17, v18, v19, v20, v21, v23, v31
  local function getBeequipIcon(name)
    local ok, tex = pcall(function()
      local icons = Atlas.Services.ReplicatedStorage.Beequips.BeequipTypes.Icons
      local obj = icons and icons:FindFirstChild(name)
      return obj and obj.Texture or ""
    end)
    return (ok and type(tex) == "string") and tex or ""
  end

  local function getEggIcon(itemName)
    local ok, tex = pcall(function()
      local eggs = Atlas.Services.ReplicatedStorage.EggTypes
      local obj = eggs and eggs:FindFirstChild(string.gsub(tostring(itemName), " ", "") .. "Icon")
      return obj and obj.Texture or ""
    end)
    return (ok and type(tex) == "string") and tex or ""
  end

  _R[95].BearPriority = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v10 = p2[p3]
      if type(v10) ~= "table" then
        v10 = {}
        p2[p3] = v10
      end
      local v11 = {}
      local v5 = { Box = p1 }
      _c1_1(v11, p1)
      for i, item in ipairs(_c1_2) do
        local v13 = { item }
        table.insert(v11, v13)
        if i == 1 then
          local hint = _c1_3("Priority 1 is more important", v5)
          hint.TextXAlignment = Enum.TextXAlignment.Center
          hint.Size = UDim2.new(1, -15, 0, 17)
        end
        local ha = Atlas.UI.Templates.ha:Clone()
        if i == 1 then
          ha.Visible = false
        end
        ha.Size = UDim2.new(1, 0, 0, 12)
        ha.Parent = p1
        table.insert(v13, ha)
        local v6 = v10[item]
        if type(v6) ~= "table" then
          v6 = { false, #_c1_2 }
          v10[item] = v6
        end
        local tgl = _c1_4(item, v5, Atlas.State.Timers.quests, v6, 1, nil, true)
        tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl, v6[1])
        table.insert(v13, tgl.Instance)
        local sld = _c1_5("Priority", v5, Atlas.State.Timers.quests, 1, #_c1_2, v6, 2, { Left = true })
        sld.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(sld, v6[2], nil, true)
        table.insert(v13, sld.Instance)
      end
    end
  end)(_R[96], _R[12], Atlas.UI.AddLabel, Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Bee = function(p1, p2, p3, p4)
    if not p1 or type(p2) ~= "table" then
      return
    end
    local cfgMap = p2[p3]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      p2[p3] = cfgMap
    end
    local gridFrame
    if p4 then
      gridFrame = p1.Frame.ScrollingFrame.Frame
      for _, child in ipairs(gridFrame:GetChildren()) do
        if not child:IsA("UIGridLayout") then
          child:Destroy()
        end
      end
    else
      local tb = p1:FindFirstChild("TextBox")
      if tb then tb:Destroy() end
      local hdr = Atlas.UI.Templates.ha:Clone()
      hdr.Name = "Header"
      hdr.Size = UDim2.new(1, 0, 0, 4)
      hdr.Parent = p1
      gridFrame = Instance.new("Frame")
      gridFrame.AutomaticSize = Enum.AutomaticSize.XY
      gridFrame.BackgroundTransparency = 1
      gridFrame.BorderSizePixel = 0
      gridFrame.Parent = p1
      local grid = Instance.new("UIGridLayout")
      grid.CellSize = UDim2.new(0, 48, 0, 48)
      grid.CellPadding = UDim2.new(0, 4, 0, 4)
      grid.FillDirectionMaxCells = 5
      grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
      grid.SortOrder = Enum.SortOrder.LayoutOrder
      grid.Parent = gridFrame
    end
    local honeycomb = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Honeycomb")
    if type(honeycomb) ~= "table" then
      honeycomb = {}
    end
    local starTpl = Instance.new("TextLabel")
    starTpl.BackgroundTransparency = 1
    starTpl.Font = Enum.Font.GothamBold
    starTpl.TextColor3 = Color3.new(1, 0.8980392217636108, 0)
    starTpl.TextSize = 15
    starTpl.TextStrokeTransparency = 0
    starTpl.Text = "★"
    starTpl.TextXAlignment = Enum.TextXAlignment.Left
    starTpl.TextYAlignment = Enum.TextYAlignment.Top
    starTpl.Position = UDim2.new(0, 2, 0, 0)
    local lvlTpl = Instance.new("TextLabel")
    lvlTpl.BackgroundTransparency = 1
    lvlTpl.Font = Enum.Font.GothamBold
    lvlTpl.TextSize = 13
    lvlTpl.TextStrokeTransparency = 0
    lvlTpl.TextXAlignment = Enum.TextXAlignment.Left
    lvlTpl.TextYAlignment = Enum.TextYAlignment.Bottom
    lvlTpl.Position = UDim2.new(0, 2, 0, 0)
    lvlTpl.Size = UDim2.new(1, 0, 1, 0)
    local checkTpl = Instance.new("ImageLabel")
    checkTpl.AnchorPoint = Vector2.new(1, 1)
    checkTpl.BackgroundTransparency = 1
    checkTpl.Image = "rbxassetid://11478378840"
    checkTpl.Position = UDim2.new(1, -2, 1, 0)
    checkTpl.Size = UDim2.new(0.4000000059604645, 0, 0.4000000059604645, 0)
    local colorMap = {
      None = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468),
      Red = Color3.new(0.9176470637321472, 0.29411765933036804, 0.27843138575553894),
      Blue = Color3.new(0.35686275362968445, 0.6235294342041016, 0.929411768913269),
    }
    for col = 1, 5 do
      local colData = honeycomb["x" .. col]
      for row = 1, 10 do
        local cell = type(colData) == "table" and colData["y" .. row] or nil
        local beeType = cell and Atlas.Modules and Atlas.Modules.BeeTypes and Atlas.Modules.BeeTypes[cell.Type] or nil
        if cell and beeType then
          local isGifted = false
          if type(cell.Traits) == "table" then
            for _, tr in ipairs(cell.Traits) do
              if tr == "Gifted" then
                isGifted = true
                break
              end
            end
          end
          local btn = Instance.new("ImageButton")
          btn.AutoButtonColor = false
          btn.BackgroundColor3 = beeType.RarityColor3
          btn.BorderSizePixel = 0
          btn.LayoutOrder = (10 - row) * 5 + col
          btn.Image = beeType.FaceOutline or ""
          if not beeType.PrecoloredFace then
            btn.ImageColor3 = colorMap[beeType.ColorType] or colorMap.None
          end
          btn.Parent = gridFrame
          local mutColor = nil
          if type(cell.Mutas) == "table" and Atlas.Modules.BeeMutationTypes then
            for mk in pairs(cell.Mutas) do
              local mInfo = Atlas.Modules.BeeMutationTypes[mk]
              if mInfo and mInfo.Color then
                mutColor = mInfo.Color
              end
              break
            end
          end
          local lvlLbl = lvlTpl:Clone()
          lvlLbl.TextColor3 = mutColor or Color3.new(1, 1, 1)
          lvlLbl.Text = tostring(cell.Lvl or "")
          lvlLbl.Parent = btn
          if isGifted then
            starTpl:Clone().Parent = btn
          end
          local selected = cfgMap[col .. "," .. row] == true
          local chk = checkTpl:Clone()
          chk.Visible = selected
          chk.Parent = btn
          btn.MouseButton1Click:Connect(function()
            selected = not selected
            cfgMap[col .. "," .. row] = selected and true or nil
            chk.Visible = selected
            Atlas.Utils.SaveConfig()
          end)
        else
          local blank = Instance.new("Frame")
          blank.Name = "x" .. col .. "y" .. row
          blank.LayoutOrder = (10 - row) * 5 + col
          blank.BackgroundTransparency = 1
          blank.BorderSizePixel = 0
          blank.Parent = gridFrame
        end
      end
    end
    for row = 10, 1, -1 do
      local rowEmpty = true
      for col = 1, 5 do
        local colData = honeycomb["x" .. col]
        if type(colData) == "table" and colData["y" .. row] then
          rowEmpty = false
          break
        end
      end
      if rowEmpty then
        for col = 1, 5 do
          local blank = gridFrame:FindFirstChild("x" .. col .. "y" .. row)
          if blank then blank:Destroy() end
        end
      end
    end
    starTpl:Destroy()
    lvlTpl:Destroy()
    checkTpl:Destroy()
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
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v13 = p2[p3]
      if type(v13) ~= "table" then
        v13 = {}
        p2[p3] = v13
      end
      local v14 = {}
      local v7 = { Box = p1 }
      _c1_1(v14, p1)
      for i2, item in ipairs(_c1_2) do
        local v15 = { item }
        table.insert(v14, v15)
        local v6 = Atlas.UI.Templates.ha:Clone()
        if i2 == 1 then
          v6.Visible = false
        end
        v6.Size = UDim2.new(1, 0, 0, 12)
        v6.Parent = p1
        table.insert(v15, v6)
        local v9 = v13[item]
        if type(v9) ~= "table" then
          v9 = { false, 0 }
          v13[item] = v9
        end
        local tgl = _c1_3("       " .. item, v7, Atlas.State.Timers.dappershop, v9, 1, nil, true)
        tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl, v9[1])
        table.insert(v15, tgl.Instance)
        local ico = Instance.new("ImageLabel")
        ico.BackgroundTransparency = 1
        ico.Image = getBeequipIcon(item)
        ico.Position = UDim2.new(0, 25, 0, 0)
        ico.Size = UDim2.new(0, 20, 0, 20)
        ico.Parent = tgl.Instance
        local sld = _c1_4("Minimum Potential To Buy", v7, Atlas.State.Timers.dappershop, 0, 5, v9, 2, { Left = true })
        sld.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(sld, v9[2], nil, true)
        table.insert(v15, sld.Instance)
      end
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
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v29 = p2[p3]
      if type(v29) ~= "table" then
        v29 = {}
        p2[p3] = v29
      end
      local v16 = { Box = p1 }
      local filterState = { "All" }
      local v31 = {}
      local function applyFilter()
        if not p1.Parent then
          return
        end
        local mode = filterState[1]
        local query = string.lower(tostring(p1.TextBox.Text or ""))
        for _, item in ipairs(v31) do
          local stateOk = (mode == "All") or (mode == "Enabled" and item[2][1]) or (mode == "Disabled" and not item[2][1])
          local matched = stateOk and (query == "" or string.find(string.lower(item[1]), query, 1, true) ~= nil)
          for k = 3, #item do
            item[k].Visible = matched
          end
        end
        for _, item in ipairs(v31) do
          local hidFirst = false
          for k = 3, #item do
            if item[k].Visible then
              item[k].Visible = false
              hidFirst = true
              break
            end
          end
          if hidFirst then
            break
          end
        end
      end
      p1.TextBox.Changed:Connect(function(prop)
        if prop ~= nil and prop ~= "Text" then
          return
        end
        applyFilter()
      end)
      _c1_1("Filter", v16, { "All", "Enabled", "Disabled" }, nil, applyFilter, filterState, 1, { Width = 150 }).Button.Text = "   Filter: All"
      local function refreshBqDel()
        if Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.bqdel and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.bqdel then
          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, false)
          Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, true)
        end
      end
      for idx, bqName in ipairs(_c1_2) do
        local v18 = v29[bqName]
        if type(v18) ~= "table" then
          v18 = { false, 1, false }
          v29[bqName] = v18
        end
        local v13 = { bqName, v18 }
        table.insert(v31, v13)
        local sep = Atlas.UI.Templates.ha:Clone()
        if idx == 1 then
          sep.Visible = false
        end
        sep.Size = UDim2.new(1, 0, 0, 12)
        sep.Parent = p1
        table.insert(v13, sep)
        local tgl1 = _c1_3("       " .. bqName, v16, refreshBqDel, v18, 1, nil, true)
        tgl1.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl1, v18[1])
        table.insert(v13, tgl1.Instance)
        local ico = Instance.new("ImageLabel")
        ico.BackgroundTransparency = 1
        ico.Image = getBeequipIcon(bqName)
        ico.Position = UDim2.new(0, 25, 0, 0)
        ico.Size = UDim2.new(0, 20, 0, 20)
        ico.Parent = tgl1.Instance
        local tgl2 = _c1_3("Always Delete", v16, refreshBqDel, v18, 3, nil, true)
        tgl2.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl2, v18[3])
        table.insert(v13, tgl2.Instance)
        local sld = _c1_4("Minimum Potential To Keep", v16, refreshBqDel, 1, 5, v18, 2, { Left = true })
        sld.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.SetSlider(sld, v18[2], nil, true)
        table.insert(v13, sld.Instance)
      end
    end
  end)(Atlas.UI.AddDropdown, _R[12], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Materials = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    local SSA_STARS = { "Pop Star", "Scorching Star", "Gummy Star" }
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v26 = p2[p3]
      if type(v26) ~= "table" then
        v26 = {}
        p2[p3] = v26
      end
      local v27 = {}
      local v6 = { Box = p1 }
      _c1_1(v27, p1)
      local visibleIdx = 0
      for _, item in ipairs(_c1_2) do
        if not string.find(item, "Drive", 1, true) then
          visibleIdx = visibleIdx + 1
          local row = { item }
          table.insert(v27, row)
          local sep = Atlas.UI.Templates.ha:Clone()
          if visibleIdx == 1 then
            sep.Visible = false
          end
          sep.Size = UDim2.new(1, 0, 0, 12)
          sep.Parent = p1
          table.insert(row, sep)
          local cfgRow = v26[item]
          if type(cfgRow) ~= "table" then
            if item == "Stinger" then
              cfgRow = { false, _c1_3[item], false, false }
            else
              cfgRow = { false, _c1_3[item], false, false, false, false }
            end
            v26[item] = cfgRow
          end
          local tgl = _c1_4("       " .. item, v6, nil, cfgRow, 1, nil, true)
          tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
          table.insert(row, tgl.Instance)
          local icon = Instance.new("ImageLabel")
          icon.BackgroundTransparency = 1
          icon.Image = getEggIcon(item)
          icon.Position = UDim2.new(0, 25, 0, 0)
          icon.Size = UDim2.new(0, 20, 0, 20)
          icon.Parent = tgl.Instance
          local isSecs = (item == "Gumdrops" or item == "Stinger" or item == "Snowflake")
          local unitLabel = "Interval (" .. (isSecs and "secs)" or "mins)")
          local minVal = (item == "Stinger" and 10) or (item == "Snowflake" and 3) or (item == "Gumdrops" and 2) or 1
          local sld = _c1_5(unitLabel, v6, nil, minVal, 60, cfgRow, 2, { Left = true })
          sld.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
          table.insert(row, sld.Instance)
          local intTgl = _c1_4("Use After Interval", v6, nil, cfgRow, 3, nil, true)
          intTgl.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.ToggleSwitch(intTgl, cfgRow[3])
          table.insert(row, intTgl.Instance)
          if item == "Stinger" then
            local sawTgl = _c1_4("Auto Star Saw", v6, nil, cfgRow, 4, { Tooltip = "This is only when 2nd SSA ability is active" }, true)
            sawTgl.Instance.Size = UDim2.new(1, -15, 0, 20)
            Atlas.UI.Controls.ToggleSwitch(sawTgl, cfgRow[4])
            table.insert(row, sawTgl.Instance)
          else
            for sIdx, starName in ipairs(SSA_STARS) do
              local sTgl = _c1_4("Use When " .. starName, v6, nil, cfgRow, sIdx + 3, nil, true)
              sTgl.Instance.Size = UDim2.new(1, -15, 0, 20)
              Atlas.UI.Controls.ToggleSwitch(sTgl, cfgRow[sIdx + 3])
              table.insert(row, sTgl.Instance)
            end
          end
        end
      end
    end
  end)(_R[96], _R[11], _R[99], Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Mutations = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v17 = p2[p3]
      if type(v17) ~= "table" then
        v17 = {}
        p2[p3] = v17
      end
      local v19 = {}
      local v10 = { Box = p1 }
      _c1_1(v19, p1)
      local mutList = {}
      for mName, mDef in pairs(Atlas.Modules and Atlas.Modules.BeeMutationTypes or {}) do
        table.insert(mutList, { Name = mName, Mutation = mDef })
      end
      table.sort(mutList, function(a, b)
        return a.Name < b.Name
      end)
      for idx, item in ipairs(mutList) do
        local mName = item.Name
        local mDef = item.Mutation
        if type(mDef) == "table" and type(mDef.MinValue) == "table" and type(mDef.MaxValue) == "table" then
          local row = { mName }
          table.insert(v19, row)
          local sep = Atlas.UI.Templates.ha:Clone()
          if idx == 1 then
            sep.Visible = false
          end
          sep.Size = UDim2.new(1, 0, 0, 12)
          sep.Parent = p1
          table.insert(row, sep)
          local minV = mDef.MinValue[1] or 0
          local maxV = mDef.MaxValue[2] or minV
          local prefix = (mDef.Op == "Mul") and "x " or "+ "
          local disp = prefix .. tostring(mDef.DisplayName or mName)
          local cfgRow = v17[mName]
          if type(cfgRow) ~= "table" then
            cfgRow = { false, minV }
            v17[mName] = cfgRow
          end
          local tgl = _c1_2(disp, v10, nil, cfgRow, 1, nil, true)
          tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
          table.insert(row, tgl.Instance)
          local sld = _c1_3("Minimum", v10, nil, minV, maxV, cfgRow, 2, { Left = true, Res = mDef.Interval })
          sld.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
          table.insert(row, sld.Instance)
        end
      end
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
      if type(p4) ~= "table" or not section or not section.Box then
        return
      end
      for idx, item in ipairs(p4) do
        local row = {}
        table.insert(p1, row)
        local v22 = item[1]
        table.insert(row, v22 .. table.concat(item))
        local sep = Atlas.UI.Templates.ha:Clone()
        if idx == 1 then
          sep.Visible = false
        end
        sep.Size = UDim2.new(1, 0, 0, 12)
        sep.Parent = section.Box
        table.insert(row, sep)
        local tgl = _c1_1("       " .. v22, section, nil, p3, v22, nil, true)
        tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl, p3[v22])
        table.insert(row, tgl.Instance)
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.Image = getEggIcon(v22)
        img.Position = UDim2.new(0, 25, 0, 0)
        img.Size = UDim2.new(0, 20, 0, 20)
        img.Parent = tgl.Instance
        local descFrame = Instance.new("Frame")
        descFrame.BackgroundTransparency = 1
        descFrame.BorderSizePixel = 0
        descFrame.Size = UDim2.new(1, 0, 0, 17)
        descFrame.Parent = section.Box
        table.insert(row, descFrame)
        local lay = Instance.new("UIListLayout")
        lay.FillDirection = Enum.FillDirection.Horizontal
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Wraps = true
        lay.Parent = descFrame
        for j, item2 in ipairs(item) do
          if j > 1 then
            local fIcon = _c1_2 and _c1_2[item2]
            if fIcon then
              local holder = Instance.new("Frame")
              holder.BackgroundTransparency = 1
              holder.BorderSizePixel = 0
              holder.Size = UDim2.new(0, 17, 0, 17)
              holder.Parent = descFrame
              local icon = Instance.new("ImageLabel")
              icon.BackgroundTransparency = 1
              icon.BorderSizePixel = 0
              icon.Image = fIcon
              icon.Size = UDim2.new(0, 17, 0, 17)
              icon.Position = UDim2.new(0, 0, 0, 0)
              icon.Parent = holder
            else
              local lbl = Atlas.UI.Templates.label:Clone()
              lbl.AutomaticSize = Enum.AutomaticSize.X
              lbl.Text = tostring(item2)
              lbl.TextWrapped = true
              lbl.Size = UDim2.new(0, 0, 0, 17)
              lbl.Parent = descFrame
            end
          end
        end
      end
    end
  end)(Atlas.UI.AddToggle, _R[84])
  _R[95].Planters = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v17 = p2[p3]
      if type(v17) ~= "table" then
        v17 = {}
        p2[p3] = v17
      end
      local v20 = {}
      local lay = p1:FindFirstChild("UIListLayout")
      if lay then
        lay.Padding = UDim.new(0, 8)
      end
      _c1_1(v20, p1)
      for _, item in ipairs(_c1_2) do
        local v15 = {}
        local v10 = _c1_3(item[1], p1)
        v20[v10] = v15
        v10.OnFirstOpen = { _c1_4, v15, v10, v17, item[2] }
      end
    end
  end)(_R[97], v31, Atlas.UI.AddSection, i)
  _R[95].RBCBeePriority = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    local RARITY_ORDER = {
      Common = 1,
      Rare = 2,
      Epic = 3,
      Legendary = 4,
      Mythic = 5,
      Event = 6,
    }
    local COLOR_RED = Color3.new(0.9176470637321472, 0.29411765933036804, 0.27843138575553894)
    local COLOR_BLUE = Color3.new(0.35686275362968445, 0.6235294342041016, 0.929411768913269)
    local COLOR_WHITE = Color3.new(0.10588235408067703, 0.16470588743686676, 0.2078431397676468)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v23 = p2[p3]
      if type(v23) ~= "table" then
        v23 = {}
        p2[p3] = v23
      end
      local v31 = {}
      local v32 = {}
      local sortMode = { "Name" }
      local v12 = { Box = p1 }
      _c1_1(v31, p1)
      local beeTypes = (Atlas.Modules and Atlas.Modules.BeeTypes) or {}
      local beeNames = {}
      for bName in pairs(beeTypes) do
        if bName ~= "Digital" then
          table.insert(beeNames, bName)
        end
      end
      table.sort(beeNames, function(a, b)
        local rA = RARITY_ORDER[beeTypes[a] and beeTypes[a].Rarity] or 99
        local rB = RARITY_ORDER[beeTypes[b] and beeTypes[b].Rarity] or 99
        if rA ~= rB then
          return rA < rB
        end
        return a < b
      end)
      local v21 = math.max(1, #beeNames)
      local function applySort(mode)
        for idx, row in ipairs(v31) do
          local order
          if mode == "Name" then
            order = idx
          else
            local entry = v23[row[1]]
            order = (type(entry) == "table" and tonumber(entry[1])) or (v21 + idx)
          end
          for j = 2, #row do
            row[j].LayoutOrder = order
          end
        end
      end
      _c1_2("Sort By", v12, { "Name", "Priority" }, nil, applySort, sortMode, 1, { Width = 150 }).Button.Text = "   Sort By: Name"
      local function applyPreset(presetName)
        if type(presetName) ~= "string" then
          return
        end
        local rbcData = Atlas.Data and Atlas.Data.RBCData
        local presetMap = rbcData and rbcData[string.lower(presetName) .. "bees"]
        if type(presetMap) ~= "table" then
          return
        end
        for _, item in ipairs(v32) do
          local prio = presetMap[item[1]] or v21
          Atlas.UI.Controls.SetSlider(item[2], prio, nil, true)
          Atlas.UI.Controls.SetSlider(item[3], 1, nil, true)
        end
      end
      _c1_2("Load Preset", v12, { "Blue", "Red", "White" }, nil, applyPreset, nil, nil, { Width = 150, Clear = true })
      local noteLbl = _c1_3("Priority 1 is more important\nDigital Bee is always prioritized", v12)
      noteLbl.TextXAlignment = Enum.TextXAlignment.Center
      noteLbl.Size = UDim2.new(1, -15, 0, 34)
      for idx, bName in ipairs(beeNames) do
        local beeDef = beeTypes[bName]
        if type(beeDef) == "table" then
          local row = { bName }
          table.insert(v31, row)
          local ctrlRow = { bName }
          table.insert(v32, ctrlRow)
          local sep = Atlas.UI.Templates.ha:Clone()
          if idx == 1 then
            sep.Visible = false
          end
          sep.Size = UDim2.new(1, 0, 0, 12)
          sep.Parent = p1
          table.insert(row, sep)
          local lbl = _c1_3("          " .. bName .. " Bee", v12)
          table.insert(row, lbl)
          local face = Instance.new("ImageLabel")
          face.BackgroundColor3 = beeDef.RarityColor3 or Color3.new(0.2, 0.2, 0.2)
          face.BorderSizePixel = 0
          face.LayoutOrder = 0
          face.Image = beeDef.FaceOutline or ""
          if not beeDef.PrecoloredFace then
            if beeDef.ColorType == "Red" then
              face.ImageColor3 = COLOR_RED
            elseif beeDef.ColorType == "Blue" then
              face.ImageColor3 = COLOR_BLUE
            else
              face.ImageColor3 = COLOR_WHITE
            end
          end
          face.Size = UDim2.new(0, 20, 0, 20)
          face.Position = UDim2.new(0, 8, 0, -2)
          face.Parent = lbl
          local corner = Instance.new("UICorner")
          corner.CornerRadius = UDim.new(0, 4)
          corner.Parent = face
          local cfgRow = v23[bName]
          if type(cfgRow) ~= "table" then
            cfgRow = { v21, 1 }
            v23[bName] = cfgRow
          end
          local onPrioChange = function(newVal)
            if sortMode[1] ~= "Priority" then
              return
            end
            for j = 2, #row do
              row[j].LayoutOrder = newVal
            end
          end
          local prioSld = _c1_4("Priority", v12, onPrioChange, 1, v21, cfgRow, 1, { Left = true })
          prioSld.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.SetSlider(prioSld, cfgRow[1], nil, true)
          table.insert(row, prioSld.Instance)
          table.insert(ctrlRow, prioSld)
          local rndSld = _c1_4("Minimum Round", v12, nil, 1, 24, cfgRow, 2, { Left = true })
          rndSld.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.SetSlider(rndSld, cfgRow[2], nil, true)
          table.insert(row, rndSld.Instance)
          table.insert(ctrlRow, rndSld)
        end
      end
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
    local SSA_STARS = { "Pop Star", "Scorching Star", "Gummy Star" }
    return function(p1, section, p3)
      if not section or not section.Box or type(p3) ~= "table" then
        return
      end
      for idx, item in ipairs(_c1_1) do
        local row = { item }
        table.insert(p1, row)
        local sep = Atlas.UI.Templates.ha:Clone()
        if idx == 1 then
          sep.Visible = false
        end
        sep.Size = UDim2.new(1, 0, 0, 12)
        sep.Parent = section.Box
        table.insert(row, sep)
        local isDrive = string.find(item, "Drive", 1, true) ~= nil
        local cfgRow = p3[item]
        if type(cfgRow) ~= "table" then
          if item == "Stinger" then
            cfgRow = { false, false, false, false }
          elseif isDrive then
            cfgRow = { false, false, true, true, false, false, 1 }
          else
            cfgRow = { false, false, _c1_2[item], false, false, false, false }
          end
          p3[item] = cfgRow
        end
        local tgl = _c1_3("       " .. item, section, nil, cfgRow, 1, nil, true)
        tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
        table.insert(row, tgl.Instance)
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.Image = getEggIcon(item)
        img.Position = UDim2.new(0, 25, 0, 0)
        img.Size = UDim2.new(0, 20, 0, 20)
        img.Parent = tgl.Instance
        local qDd = _c1_4("Quest Required", section, _c1_5, nil, nil, cfgRow, 2, { Multiple = true })
        Atlas.UI.Controls.SetDropdown(qDd, cfgRow[2])
        table.insert(row, qDd.Instance)
        if isDrive then
          local t3 = _c1_3("Require Digital Bee", section, nil, cfgRow, 3, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t3, cfgRow[3])
          table.insert(row, t3.Instance)
          local t4 = _c1_3("Always Use If Max (with Digital)", section, nil, cfgRow, 4, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
          table.insert(row, t4.Instance)
          local t5 = _c1_3("Reset To Use Multiple (with Digital)", section, nil, cfgRow, 5, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t5, cfgRow[5])
          table.insert(row, t5.Instance)
          local t6 = _c1_3("Only Use If Remaining Is Above Limit", section, nil, cfgRow, 6, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t6, cfgRow[6])
          table.insert(row, t6.Instance)
          local s7 = _c1_6("Minimum Amount To Always Have", section, nil, 1, 4, cfgRow, 7, { Left = true })
          Atlas.UI.Controls.SetSlider(s7, cfgRow[7], nil, true)
          table.insert(row, s7.Instance)
        elseif item == "Stinger" then
          local t3 = _c1_3("Auto Stinger", section, nil, cfgRow, 3, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t3, cfgRow[3])
          table.insert(row, t3.Instance)
          local t4 = _c1_3("Auto Star Saw", section, nil, cfgRow, 4, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
          table.insert(row, t4.Instance)
        else
          local isSecs = (item == "Gumdrops" or item == "Stinger" or item == "Snowflake")
          local unitLabel = "Interval (" .. (isSecs and "secs)" or "mins)")
          local minVal = (item == "Snowflake" and 3) or (item == "Gumdrops" and 2) or 1
          local s3 = _c1_6(unitLabel, section, nil, minVal, 60, cfgRow, 3, { Left = true })
          Atlas.UI.Controls.SetSlider(s3, cfgRow[3], nil, true)
          table.insert(row, s3.Instance)
          local t4 = _c1_3("Use After Interval", section, nil, cfgRow, 4, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
          table.insert(row, t4.Instance)
          for sIdx, starName in ipairs(SSA_STARS) do
            local st = _c1_3("Use When " .. starName, section, nil, cfgRow, sIdx + 4, nil, true)
            Atlas.UI.Controls.ToggleSwitch(st, cfgRow[sIdx + 4])
            table.insert(row, st.Instance)
          end
        end
      end
    end
  end)(_R[11], _R[99], Atlas.UI.AddToggle, Atlas.UI.AddDropdown, _R[12], Atlas.UI.AddSlider)
  v8 = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3, p4, p5, p6, p7)
      local v3 = string.gsub(string.gsub(p4, "Rounds ", ""), "Round ", "")
      local v8Cfg = p3[v3]
      if type(v8Cfg) ~= "table" then
        v8Cfg = {}
        p3[v3] = v8Cfg
      end
      local v10 = {}
      local v14 = _c1_1(p4, p1)
      local onDelete = function()
        if not v14 then
          return
        end
        local sec = v14
        v14 = nil
        p3[v3] = nil
        p2[sec] = nil
        if Atlas.UI._pruneModalResources and sec.Instance then
          Atlas.UI._pruneModalResources(sec.Instance)
        end
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
        if sec.Instance then
          sec.Instance:Destroy()
        end
        if p6 then
          Atlas.UI.Controls.ToggleDropdown(p6, {}, false)
          for _, item in ipairs(p5) do
            p7[item] = true
            Atlas.UI.Controls.AddDropdownItem(p6, {}, "Round " .. item)
          end
          if type(p6.Items) == "table" then
            for k, v in pairs(p6.Items) do
              local order = tonumber(string.match(k, "%d+"))
              if order and type(v) == "table" and v[1] then
                v[1].LayoutOrder = order
              end
            end
          end
        end
      end
      _c1_2("Delete Group", v14, onDelete)
      p2[v14] = v10
      v14.OnFirstOpen = { _c1_3, v10, v14, v8Cfg }
    end
  end)(Atlas.UI.AddSection, Atlas.UI.AddButton, i)
  _R[95].RBCMaterials = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v9 = p2[p3]
      if type(v9) ~= "table" then
        v9 = {}
        p2[p3] = v9
      end
      local v11 = {}
      local v30 = { Box = p1 }
      local lay = p1:FindFirstChild("UIListLayout")
      if lay then
        lay.Padding = UDim.new(0, 8)
      end
      _c1_1(v11, p1)
      local availRounds = {}
      for r = 1, 25 do
        availRounds[r] = true
      end
      local groupDd = nil
      local onCreateGroup = function(selected)
        if type(selected) ~= "table" then
          return
        end
        local rounds = {}
        local minR, maxR = nil, nil
        for k in pairs(selected) do
          Atlas.UI.Controls.RemoveDropdownItem(groupDd, k)
          local r = tonumber(string.match(tostring(k), "%d+"))
          if r and r >= 1 and r <= 25 then
            availRounds[r] = nil
            table.insert(rounds, r)
            if not minR or r < minR then
              minR = r
            end
            if not maxR or r > maxR then
              maxR = r
            end
          end
        end
        if not minR then
          return
        end
        if minR == maxR then
          _c1_3(p1, v11, v9, "Round " .. minR, { minR }, groupDd, availRounds)
          return
        end
        local isContiguous = true
        for r = minR, maxR do
          if not selected["Round " .. r] then
            isContiguous = false
            break
          end
        end
        local title
        if isContiguous then
          title = "Rounds " .. minR .. " - " .. maxR
        else
          table.sort(rounds)
          local parts = {}
          for _, r in ipairs(rounds) do
            table.insert(parts, tostring(r))
          end
          title = "Rounds " .. table.concat(parts, ", ")
        end
        _c1_3(p1, v11, v9, title, rounds, groupDd, availRounds)
      end
      groupDd = _c1_2("Create Group", v30, nil, nil, onCreateGroup, nil, nil, { Left = true, Width = 150, Multiple = true, Close = true })
      for k, v in pairs(v9) do
        if type(v) == "table" and type(k) == "string" then
          if string.find(k, "Round ", 1, true) then
            local r = tonumber(string.match(k, "%d+"))
            if r and r >= 1 and r <= 25 then
              availRounds[r] = nil
              _c1_3(p1, v11, v9, "Round " .. r, { r }, groupDd, availRounds)
            end
          else
            local dashPos = string.find(k, "-", 1, true)
            if dashPos then
              local rStart = tonumber(string.match(k, "%d+"))
              local rEnd = tonumber(string.match(k, "%d+", dashPos + 1))
              if rStart and rEnd and rStart >= 1 and rEnd <= 25 and rStart < rEnd then
                local rounds = {}
                for r = rStart, rEnd do
                  availRounds[r] = nil
                  table.insert(rounds, r)
                end
                _c1_3(p1, v11, v9, "Rounds " .. k, rounds, groupDd, availRounds)
              end
            else
              local rounds = {}
              for numStr in string.gmatch(k, "%d+") do
                local r = tonumber(numStr)
                if r and r >= 1 and r <= 25 then
                  availRounds[r] = nil
                  table.insert(rounds, r)
                end
              end
              if #rounds == 1 then
                _c1_3(p1, v11, v9, "Round " .. k, rounds, groupDd, availRounds)
              elseif #rounds > 1 then
                _c1_3(p1, v11, v9, "Rounds " .. k, rounds, groupDd, availRounds)
              end
            end
          end
        end
      end
      for r = 1, 25 do
        if availRounds[r] then
          Atlas.UI.Controls.AddDropdownItem(groupDd, v30, "Round " .. r)
        end
      end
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
      if not section or not section.Instance or not section.Box or type(p4) ~= "table" then
        return
      end
      section.Instance.AutomaticSize = Enum.AutomaticSize.Y
      section.Instance.Size = UDim2.new(1, 0, 0, 0)
      if section.Box:FindFirstChild("UIPadding") then
        section.Box.UIPadding.PaddingBottom = UDim.new(0, 8)
      end
      section.Box.AutomaticSize = Enum.AutomaticSize.Y
      section.Box.Size = UDim2.new(1, 0, 0, 0)
      local getModDesc = Atlas.Modules and Atlas.Modules.Buffs and Atlas.Modules.Buffs.GetModDescArray
      for idx, item in ipairs(p4) do
        if type(item) == "table" and item.Name then
          local row = {}
          table.insert(p1, row)
          table.insert(row, tostring(item.Name) .. tostring(item.Description or ""))
          local sep = Atlas.UI.Templates.ha:Clone()
          if idx == 1 then
            sep.Visible = false
          end
          sep.Size = UDim2.new(1, 0, 0, 12)
          sep.Parent = section.Box
          table.insert(row, sep)
          local maxStacks = tonumber(item.MaxStacks) or 1
          local cfgRow = p3[item.Name]
          if type(cfgRow) ~= "table" then
            cfgRow = { false, false, maxStacks, false }
            p3[item.Name] = cfgRow
          end
          local t1 = _c1_1(item.Name, section, nil, cfgRow, 1, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t1, cfgRow[1])
          table.insert(row, t1.Instance)
          local t2 = _c1_1("Lock Upgrade", section, nil, cfgRow, 2, nil, true)
          Atlas.UI.Controls.ToggleSwitch(t2, cfgRow[2])
          table.insert(row, t2.Instance)
          if maxStacks > 1 then
            local s3 = _c1_2("Maximum Level", section, nil, 1, maxStacks, cfgRow, 3, { Left = true })
            Atlas.UI.Controls.SetSlider(s3, cfgRow[3], nil, true)
            table.insert(row, s3.Instance)
          end
          local dd4 = _c1_3("Rounds To Buy At", section, _c1_4, nil, nil, cfgRow, 4, { Multiple = true, Blacklist = true })
          Atlas.UI.Controls.SetDropdown(dd4, cfgRow[4])
          table.insert(row, dd4.Instance)
          local zones = {}
          if type(item.BuffMods) == "table" then
            for mIdx, mod in ipairs(item.BuffMods) do
              if type(mod) == "table" and type(mod.Params) == "table" and mod.Params.Zone then
                zones[mIdx] = mod.Params.Zone
              end
            end
          end
          local descArr = nil
          if getModDesc and Atlas.ClientStatCache then
            local okD, resD = pcall(Atlas.ClientStatCache, getModDesc, item.Name, 1)
            if okD and type(resD) == "table" then
              descArr = resD
            end
          end
          descArr = descArr or {}
          if next(zones) then
            local zFrame = Instance.new("Frame")
            zFrame.AutomaticSize = Enum.AutomaticSize.Y
            zFrame.BackgroundTransparency = 1
            zFrame.BorderSizePixel = 0
            zFrame.Size = UDim2.new(1, 0, 0, 0)
            zFrame.Parent = section.Box
            table.insert(row, zFrame)
            local zLay = Instance.new("UIListLayout")
            zLay.FillDirection = Enum.FillDirection.Horizontal
            zLay.SortOrder = Enum.SortOrder.LayoutOrder
            zLay.Wraps = true
            zLay.Parent = zFrame
            for i2, item3 in ipairs(descArr) do
              local rawDesc = tostring(item3[1] or "")
              local zoneName = zones[i2]
              local cleanDesc = zoneName and string.gsub(rawDesc, zoneName .. " Pollen", "") or rawDesc
              local lbl = Atlas.UI.Templates.label:Clone()
              lbl.AutomaticSize = Enum.AutomaticSize.X
              lbl.RichText = true
              local prefix = (i2 == 1) and "Buffs: " or ", "
              local hexCol = item3[2] and "\"#ff6040\"" or "\"#5aff5a\""
              lbl.Text = prefix .. "<font color=" .. hexCol .. "> " .. cleanDesc .. "</font>"
              lbl.TextWrapped = true
              lbl.Size = UDim2.new(0, 0, 0, 17)
              lbl.Parent = zFrame
              if zoneName then
                local holder = Instance.new("Frame")
                holder.BackgroundTransparency = 1
                holder.BorderSizePixel = 0
                holder.Size = UDim2.new(0, 12, 0, 17)
                holder.Parent = zFrame
                local zIcon = Instance.new("ImageLabel")
                zIcon.BackgroundTransparency = 1
                zIcon.BorderSizePixel = 0
                zIcon.Image = (_c1_5 and _c1_5[zoneName]) or ""
                zIcon.Size = UDim2.new(0, 17, 0, 17)
                zIcon.Position = UDim2.new(0, 0, 0, 0)
                zIcon.Parent = holder
              end
            end
          else
            local parts = {}
            for _, item4 in ipairs(descArr) do
              local hexCol = item4[2] and "\"#ff6040\"" or "\"#5aff5a\""
              table.insert(parts, "<font color=" .. hexCol .. "> " .. tostring(item4[1] or "") .. "</font>")
            end
            local lbl = Atlas.UI.Templates.label:Clone()
            lbl.AutomaticSize = Enum.AutomaticSize.XY
            lbl.RichText = true
            lbl.Text = "Buffs: " .. table.concat(parts, ", ")
            lbl.TextWrapped = true
            lbl.Parent = section.Box
            table.insert(row, lbl)
          end
        end
      end
    end
  end)(Atlas.UI.AddToggle, Atlas.UI.AddSlider, Atlas.UI.AddDropdown, v13, _R[84])
  _R[95].RBCUpgrades = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v22 = p2[p3]
      if type(v22) ~= "table" then
        v22 = {}
        p2[p3] = v22
      end
      local v4 = {}
      local lay = p1:FindFirstChild("UIListLayout")
      if lay then
        lay.Padding = UDim.new(0, 8)
      end
      _c1_1(v4, p1)
      local upgradeTypes = (Atlas.Modules and Atlas.Modules.RBCUpgradeTypes) or {}
      for idx, item in ipairs(upgradeTypes) do
        local v20 = {}
        local tierName = _c1_3[idx] or ("Tier " .. tostring(idx))
        local v15 = _c1_2(tierName .. " Upgrades", p1)
        v4[v15] = v20
        v15.OnFirstOpen = { _c1_4, v20, v15, v22, item }
        v15.IgnoreTween = true
      end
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
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v24 = p2[p3]
      if type(v24) ~= "table" then
        v24 = {}
        p2[p3] = v24
      end
      local v26 = {}
      local v16 = { Box = p1 }
      _c1_1(v26, p1)
      for idx, labelName in ipairs(_c1_2) do
        local row = { labelName }
        table.insert(v26, row)
        if labelName ~= "Baby Love" then
          local sep = Atlas.UI.Templates.ha:Clone()
          if idx == 1 then
            sep.Visible = false
          end
          sep.Size = UDim2.new(1, 0, 0, 12)
          sep.Parent = p1
          table.insert(row, sep)
        else
          table.insert(row, false)
        end
        local key = _c1_3[labelName]
        local cfgRow = v24[key]
        if type(cfgRow) ~= "table" then
          cfgRow = { false, 0 }
          v24[key] = cfgRow
        end
        local tgl = _c1_4(labelName, v16, nil, cfgRow, 1, nil, true)
        tgl.Instance.Size = UDim2.new(1, -15, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
        table.insert(row, tgl.Instance)
        if labelName ~= "Bear Morph" and labelName ~= "Baby Love" then
          local sld = _c1_5("Minimum", v16, nil, 0, 10, cfgRow, 2, { Left = true })
          sld.Instance.Size = UDim2.new(1, -15, 0, 20)
          Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
          table.insert(row, sld.Instance)
        end
      end
    end
  end)(_R[96], _R[12], i, Atlas.UI.AddToggle, Atlas.UI.AddSlider)
  _R[95].Stickers = (function(_c1_1)
    return function(p1, p2, p3)
      if not p1 or type(p2) ~= "table" then
        return
      end
      local v18 = p2[p3]
      if type(v18) ~= "table" then
        v18 = {}
        p2[p3] = v18
      end
      local filterState = { "All" }
      local entries = {}
      local function matchesFilter(item, mode)
        if not item[4] then
          return false
        end
        if mode == "Enabled" then
          return item[3] == true
        elseif mode == "Disabled" then
          return not item[3]
        end
        return true
      end
      local tb = p1:FindFirstChild("TextBox")
      if tb then
        tb.Changed:Connect(function(prop)
          if prop ~= nil and prop ~= "Text" then
            return
          end
          if not p1.Parent then
            return
          end
          local query = string.lower(tostring(tb.Text or ""))
          local mode = filterState[1]
          for _, item in ipairs(entries) do
            local match = (query == "") or (string.find(string.lower(item[1]), query, 1, true) ~= nil)
            item[4] = match
            item[2].Visible = matchesFilter(item, mode)
          end
        end)
      end
      local onFilterChange = function(mode)
        for _, item in ipairs(entries) do
          item[2].Visible = matchesFilter(item, mode)
        end
      end
      _c1_1("Filter", { Box = p1 }, { "All", "Enabled", "Disabled" }, nil, onFilterChange, filterState, 1, { Width = 150 }).Button.Text = "   Filter: All"
      local sep = Atlas.UI.Templates.ha:Clone()
      sep.Size = UDim2.new(1, 0, 0, 4)
      sep.Parent = p1
      local gridFrame = Instance.new("Frame")
      gridFrame.AutomaticSize = Enum.AutomaticSize.XY
      gridFrame.BackgroundTransparency = 1
      gridFrame.BorderSizePixel = 0
      gridFrame.Parent = p1
      local grid = Instance.new("UIGridLayout")
      grid.CellSize = UDim2.new(0, 52, 0, 52)
      grid.CellPadding = UDim2.new(0, 4, 0, 4)
      grid.FillDirectionMaxCells = 20
      grid.SortOrder = Enum.SortOrder.LayoutOrder
      grid.Parent = gridFrame
      local checkTpl = Instance.new("TextLabel")
      checkTpl.AnchorPoint = Vector2.new(1, 1)
      checkTpl.BackgroundTransparency = 1
      checkTpl.Font = Enum.Font.SourceSans
      checkTpl.TextScaled = true
      checkTpl.TextSize = 14
      checkTpl.TextXAlignment = Enum.TextXAlignment.Right
      checkTpl.Position = UDim2.new(1, 0, 1, 0)
      checkTpl.Size = UDim2.new(0.30000001192092896, 0, 0.30000001192092896, 0)
      checkTpl.Text = "✅"
      checkTpl.ZIndex = 2
      local sharedTooltip = nil
      local hoveredBtn = nil
      local function getSharedTooltip()
        if sharedTooltip and sharedTooltip.Parent ~= nil then
          return sharedTooltip
        end
        if not sharedTooltip then
          local tl = Instance.new("TextLabel")
          tl.Name = "AtlasStickerTooltip"
          tl.BackgroundColor3 = Color3.new(0.003921568859368563, 0.003921568859368563, 0.003921568859368563)
          tl.BackgroundTransparency = 0.3
          tl.BorderSizePixel = 0
          tl.TextColor3 = Color3.new(1, 1, 1)
          tl.Font = Enum.Font.Highway
          tl.TextSize = 20
          tl.TextXAlignment = Enum.TextXAlignment.Center
          tl.ZIndex = 2
          local corner = Instance.new("UICorner")
          corner.CornerRadius = UDim.new(0, 4)
          corner.Parent = tl
          sharedTooltip = tl
        end
        return sharedTooltip
      end
      p1.AncestryChanged:Connect(function(_, parent)
        if parent == nil and sharedTooltip then
          pcall(function() sharedTooltip:Destroy() end)
          sharedTooltip = nil
          hoveredBtn = nil
        end
      end)
      local stickerTypes = (Atlas.Modules and Atlas.Modules.StickerTypes) or {}
      for sKey, sDef in pairs(stickerTypes) do
        if type(sDef) == "table" and not sDef.Test and not sDef.System and not sDef.HiddenFromIndex and sDef.CosmeticType == "Sticker" and not string.find(tostring(sKey), "Star Sign", 1, true) then
          local sName = tostring(sDef.Name or sKey)
          local sDesc = tostring(sDef.StackBuffDesc or "")
          local imgBtn = Instance.new("ImageButton")
          imgBtn.BackgroundTransparency = 1
          imgBtn.LayoutOrder = tonumber(sDef.SortID) or 0
          imgBtn.Parent = gridFrame
          local isEnabled = v18[sName] and true or nil
          local row = { sName, imgBtn, isEnabled, true }
          table.insert(entries, row)
          local chk = checkTpl:Clone()
          chk.Visible = (isEnabled == true)
          chk.Parent = imgBtn
          local icon = Instance.new("ImageLabel")
          icon.AnchorPoint = Vector2.new(0.5, 0.5)
          icon.BackgroundTransparency = 1
          icon.Image = sDef.Image or ""
          icon.Position = UDim2.new(0.5, 0, 0.5, 0)
          icon.Size = UDim2.new(1, 0, 1, 0)
          icon.Parent = imgBtn
          local cachedW = nil
          imgBtn.MouseEnter:Connect(function()
            hoveredBtn = imgBtn
            local tl = getSharedTooltip()
            if not cachedW then
              local w1, w2 = 100, 100
              if Atlas.Services and Atlas.Services.TextService then
                local ok1, sz1 = pcall(Atlas.Services.TextService.GetTextSize, Atlas.Services.TextService, sName, 20, Enum.Font.Highway, Vector2.new(500, 200))
                local ok2, sz2 = pcall(Atlas.Services.TextService.GetTextSize, Atlas.Services.TextService, sDesc, 20, Enum.Font.Highway, Vector2.new(500, 200))
                if ok1 and sz1 then w1 = sz1.X end
                if ok2 and sz2 then w2 = sz2.X end
              end
              cachedW = math.max(w1, w2) + 10
            end
            tl.Text = sName .. "\n" .. sDesc
            tl.Size = UDim2.fromOffset(cachedW, 40)
            local inset = Vector2.new(0, 0)
            if Atlas.Services and Atlas.Services.GetService then
              local okG, gs = pcall(Atlas.Services.GetService, "GuiService")
              if okG and gs then
                local okI, iv = pcall(function() return gs:GetGuiInset() end)
                if okI and iv then inset = iv end
              end
            end
            icon:TweenSize(UDim2.new(1.2999999523162842, 0, 1.2999999523162842, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15, true)
            tl.Position = UDim2.fromOffset(icon.AbsolutePosition.X + icon.AbsoluteSize.X / 2 + inset.X - cachedW / 2, icon.AbsolutePosition.Y + inset.Y - 25)
            tl.Parent = Atlas.UI.ScreenGui
          end)
          imgBtn.MouseLeave:Connect(function()
            icon:TweenSize(UDim2.new(1, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.1, true)
            if hoveredBtn == imgBtn and sharedTooltip then
              sharedTooltip.Parent = nil
              hoveredBtn = nil
            end
          end)
          imgBtn.MouseButton1Click:Connect(function()
            if v18[sName] then
              chk.Visible = false
              row[3] = nil
              v18[sName] = nil
            else
              chk.Visible = true
              row[3] = true
              v18[sName] = true
            end
            imgBtn.Visible = matchesFilter(row, filterState[1])
            if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.stacker then
              pcall(Atlas.State.Timers.stacker)
            end
            if Atlas.Utils and Atlas.Utils.SaveConfig then
              Atlas.Utils.SaveConfig()
            end
          end)
        end
      end
      checkTpl:Destroy()
    end
  end)(Atlas.UI.AddDropdown)
  return
end
