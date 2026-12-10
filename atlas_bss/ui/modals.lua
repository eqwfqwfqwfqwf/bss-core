-- ============================================================================
-- Atlas BSS :: ui/modals.lua
-- Obsidian Honey Studio Configuration Modals
-- (BearPriority, Bee, BeequipBuy, BeequipDelete, Materials, Mutations,
--  Planters, RBCBeePriority, RBCMaterials, RBCUpgrades, SmileyBoosts, Stickers)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local Build = Atlas.UI._build
  local findChild = T.FindChild
  local modalBuilders = _R[95]
  local bindFlatSearch = _R[96]
  local bindSectionSearch = _R[97]
  local fieldIcons = _R[84]
  local materialsList = _R[11]
  local defaultIntervals = _R[99]
  local bearList = _R[12]

  local BEE_COLOR_MAP = {
    None = Color3.fromRGB(27, 42, 53),
    Red  = Color3.fromRGB(234, 75, 71),
    Blue = Color3.fromRGB(91, 159, 237),
  }

  local SSA_STARS = { "Pop Star", "Scorching Star", "Gummy Star" }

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

  local function nextModalOrder(hostOrSection)
    if type(hostOrSection) ~= "table" then return 0 end
    local n = (hostOrSection._nextOrder or 0) + 1
    hostOrSection._nextOrder = n
    return n
  end

  local function addModalSpacer(hostOrSection, hideFirst)
    local sep
    if type(hostOrSection) == "table" and hostOrSection.Box and Atlas.UI and Atlas.UI.AddDivider then
      sep = Atlas.UI.AddDivider(hostOrSection, 10)
    else
      sep = Build.Divider()
      sep.Size = UDim2.new(1, 0, 0, 10)
      sep.Parent = hostOrSection
    end
    if sep and hideFirst then
      sep.Visible = false
    end
    return sep
  end

  local function escapeRichText(str)
    return (tostring(str or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
  end

  -- --------------------------------------------------------------------------
  -- 1. Bear Priority Modal
  -- --------------------------------------------------------------------------
  modalBuilders.BearPriority = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

    local hint = Atlas.UI.AddLabel("Priority 1 is most important", host, false, {
      Muted = true,
      Size = 11,
      Align = Enum.TextXAlignment.Center,
    })
    if hint then
      hint.Size = UDim2.new(1, 0, 0, 18)
    end

    for i, bearName in ipairs(bearList or {}) do
      local row = { bearName }
      table.insert(searchRows, row)
      local sep = addModalSpacer(host, i == 1)
      table.insert(row, sep)

      local entry = cfgMap[bearName]
      if type(entry) ~= "table" then
        entry = { false, #bearList }
        cfgMap[bearName] = entry
      end

      local tgl = Atlas.UI.AddToggle(bearName, host, Atlas.State.Timers.quests, entry, 1, nil, true)
      Atlas.UI.Controls.ToggleSwitch(tgl, entry[1], true)
      table.insert(row, tgl.Instance)

      local sld = Atlas.UI.AddSlider("Priority", host, Atlas.State.Timers.quests, 1, #bearList, entry, 2, { Left = true })
      Atlas.UI.Controls.SetSlider(sld, entry[2], true, true)
      table.insert(row, sld.Instance)
    end
  end

  -- --------------------------------------------------------------------------
  -- 2. Hive Bee Position Grid Modal (5x10 Rounded Hive Cells)
  -- --------------------------------------------------------------------------
  modalBuilders.Bee = function(scrollOrModal, cfgTbl, cfgKey, isRefresh)
    if not scrollOrModal or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end

    local gridFrame
    if isRefresh then
      gridFrame = scrollOrModal.Frame.ScrollingFrame:FindFirstChild("HiveGrid") or scrollOrModal.Frame.ScrollingFrame.Frame
      if not gridFrame then return end
      for _, child in ipairs(gridFrame:GetChildren()) do
        if not child:IsA("UIGridLayout") then
          child:Destroy()
        end
      end
    else
      local tb = findChild(scrollOrModal, "TextBox", "TextBox")
      if tb then tb:Destroy() end
      local host = { Box = scrollOrModal }
      local hdr = Atlas.UI.AddLabel("Tap hive slots to toggle selection", host, false, {
        Muted = true,
        Size = 11,
        Align = Enum.TextXAlignment.Center,
      })
      if hdr then hdr.Size = UDim2.new(1, 0, 0, 18) end

      gridFrame = Instance.new("Frame")
      gridFrame.Name = "Frame"
      gridFrame.LayoutOrder = nextModalOrder(host)
      gridFrame.AutomaticSize = Enum.AutomaticSize.XY
      gridFrame.BackgroundTransparency = 1
      gridFrame.BorderSizePixel = 0
      gridFrame.Parent = scrollOrModal

      local grid = Instance.new("UIGridLayout")
      grid.CellSize = UDim2.fromOffset(54, 54)
      grid.CellPadding = UDim2.fromOffset(6, 6)
      grid.FillDirectionMaxCells = 5
      grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
      grid.SortOrder = Enum.SortOrder.LayoutOrder
      grid.Parent = gridFrame
    end

    local honeycomb = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Honeycomb")
    if type(honeycomb) ~= "table" then
      honeycomb = {}
    end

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
          local selected = cfgMap[col .. "," .. row] == true

          local btn = Instance.new("ImageButton")
          btn.Name = "Cell_" .. col .. "_" .. row
          btn.AutoButtonColor = false
          btn.BackgroundColor3 = beeType.RarityColor3 or T.BgSurface
          btn.BorderSizePixel = 0
          btn.LayoutOrder = (10 - row) * 5 + col
          btn.Image = beeType.FaceOutline or ""
          if not beeType.PrecoloredFace then
            btn.ImageColor3 = BEE_COLOR_MAP[beeType.ColorType] or BEE_COLOR_MAP.None
          end
          T.ApplyCorner(btn, 8)
          local cellStroke = T.ApplyStroke(btn, selected and T.Accent or T.Border, selected and 2 or 1, selected and 0 or 0.3)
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

          local lvlPill = Instance.new("TextLabel")
          lvlPill.Name = "Level"
          lvlPill.BackgroundColor3 = T.BgBase
          lvlPill.BackgroundTransparency = 0.25
          lvlPill.BorderSizePixel = 0
          T.ApplyFont(lvlPill, "Mono")
          lvlPill.TextColor3 = mutColor or T.TextPrimary
          lvlPill.TextSize = 11
          lvlPill.Text = tostring(cell.Lvl or "")
          lvlPill.Position = UDim2.new(0, 3, 1, -18)
          lvlPill.Size = UDim2.fromOffset(22, 15)
          T.ApplyCorner(lvlPill, 4)
          lvlPill.Parent = btn

          if isGifted then
            Icons.Create(btn, "star", 13, Color3.fromRGB(255, 224, 64), {
              Name = "GiftedStar",
              Position = UDim2.fromOffset(3, 3),
              ZIndex = 3,
            })
          end

          local chk = Instance.new("Frame")
          chk.Name = "SelectedBadge"
          chk.AnchorPoint = Vector2.new(1, 1)
          chk.BackgroundColor3 = T.Success
          chk.BorderSizePixel = 0
          chk.Position = UDim2.new(1, -3, 1, -3)
          chk.Size = UDim2.fromOffset(18, 18)
          chk.Visible = selected
          chk.ZIndex = 3
          T.ApplyCorner(chk, 5)
          Icons.Create(chk, "check", 12, T.TextOnAccent, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            ZIndex = 4,
          })
          chk.Parent = btn

          btn.MouseButton1Click:Connect(function()
            selected = not selected
            cfgMap[col .. "," .. row] = selected and true or nil
            chk.Visible = selected
            if cellStroke then
              cellStroke.Color = selected and T.Accent or T.Border
              cellStroke.Thickness = selected and 2 or 1
              cellStroke.Transparency = selected and 0 or 0.3
            end
            Atlas.Utils.SaveConfig()
          end)
        else
          local blank = Instance.new("Frame")
          blank.Name = "x" .. col .. "y" .. row
          blank.LayoutOrder = (10 - row) * 5 + col
          blank.BackgroundColor3 = T.BgCard
          blank.BackgroundTransparency = 0.65
          blank.BorderSizePixel = 0
          T.ApplyCorner(blank, 8)
          blank.Parent = gridFrame
        end
      end
    end

    -- Prune completely empty rows cleanly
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
  end

  -- --------------------------------------------------------------------------
  -- 3. Beequips To Buy Modal
  -- --------------------------------------------------------------------------
  local DAPPER_BEEQUIPS = {
    "Bandage", "Thimble", "Sweatband", "Bottle Cap", "Paperclip",
    "Thumbtack", "Smiley Sticker", "Whistle", "Camo Bandana", "Beret",
    "Bead Lizard", "Bang Snap", "Kazoo", "Pink Eraser", "Camphor Lip Balm",
    "Rose Headband", "Candy Ring", "Charm Bracelet", "Demon Talisman", "Autumn Sunhat",
  }

  modalBuilders.BeequipBuy = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

    for idx, bqName in ipairs(DAPPER_BEEQUIPS) do
      local row = { bqName }
      table.insert(searchRows, row)
      local sep = addModalSpacer(host, idx == 1)
      table.insert(row, sep)

      local cfgRow = cfgMap[bqName]
      if type(cfgRow) ~= "table" then
        cfgRow = { false, 0 }
        cfgMap[bqName] = cfgRow
      end

      local tgl = Atlas.UI.AddToggle(bqName, host, Atlas.State.Timers.dappershop, cfgRow, 1, {
        Icon = getBeequipIcon(bqName),
        IconColor = Color3.new(1, 1, 1),
      }, true)
      Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1], true)
      table.insert(row, tgl.Instance)

      local sld = Atlas.UI.AddSlider("Minimum Potential To Buy", host, Atlas.State.Timers.dappershop, 0, 5, cfgRow, 2, { Left = true })
      Atlas.UI.Controls.SetSlider(sld, cfgRow[2], true, true)
      table.insert(row, sld.Instance)
    end
  end

  -- --------------------------------------------------------------------------
  -- 4. Beequips To Delete Modal
  -- --------------------------------------------------------------------------
  local ALL_BEEQUIPS = {
    "Bandage", "Thimble", "Sweatband", "Bottle Cap", "Paperclip",
    "Thumbtack", "Smiley Sticker", "Whistle", "Camo Bandana", "Beret",
    "Bead Lizard", "Bang Snap", "Kazoo", "Pink Shades", "Camphor Lip Balm",
    "Pink Eraser", "Rose Headband", "Candy Ring", "Lei", "Charm Bracelet",
    "Demon Talisman", "Autumn Sunhat", "Elf Cap", "Single Mitten", "Warm Scarf",
    "Peppermint Antennas", "Beesmas Top", "Pinecone", "Icicles", "Beesmas Tree Hat",
    "Bubble Light", "Snow Tiara", "Snowglobe", "Reindeer Antlers", "Toy Horn",
    "Paper Angel", "Toy Drum", "Lump Of Coal", "Poinsettia", "Electric Candle",
    "Festive Wreath",
  }

  modalBuilders.BeequipDelete = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local host = { Box = scroll }
    local filterState = { "All" }
    local entries = {}

    local function applyFilter()
      if not scroll.Parent then return end
      local mode = filterState[1]
      local tb = findChild(scroll, "TextBox", "TextBox")
      local query = string.lower(tostring((tb and tb.Text) or ""))
      for _, item in ipairs(entries) do
        local stateOk = (mode == "All") or (mode == "Enabled" and item[2][1]) or (mode == "Disabled" and not item[2][1])
        local matched = stateOk and (query == "" or string.find(string.lower(item[1]), query, 1, true) ~= nil)
        for k = 3, #item do
          item[k].Visible = matched
        end
      end
      for _, item in ipairs(entries) do
        local hidFirst = false
        for k = 3, #item do
          if item[k].Visible then
            item[k].Visible = false
            hidFirst = true
            break
          end
        end
        if hidFirst then break end
      end
    end

    local tb = findChild(scroll, "TextBox", "TextBox")
    if tb then
      tb.LayoutOrder = -100
      tb.Changed:Connect(function(prop)
        if prop ~= nil and prop ~= "Text" then return end
        applyFilter()
      end)
    end
    Atlas.UI.AddDropdown("Filter", host, { "All", "Enabled", "Disabled" }, nil, applyFilter, filterState, 1, { Width = 150 }).Button.Text = "Filter: All"

    local function refreshBqDel()
      if Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.bqdel and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.bqdel then
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, false)
        Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.toys.bqdel, true)
      end
    end

    for idx, bqName in ipairs(ALL_BEEQUIPS) do
      local cfgRow = cfgMap[bqName]
      if type(cfgRow) ~= "table" then
        cfgRow = { false, 1, false }
        cfgMap[bqName] = cfgRow
      end
      local row = { bqName, cfgRow }
      table.insert(entries, row)
      local sep = addModalSpacer(host, idx == 1)
      table.insert(row, sep)

      local tgl1 = Atlas.UI.AddToggle(bqName, host, refreshBqDel, cfgRow, 1, {
        Icon = getBeequipIcon(bqName),
        IconColor = Color3.new(1, 1, 1),
      }, true)
      Atlas.UI.Controls.ToggleSwitch(tgl1, cfgRow[1], true)
      table.insert(row, tgl1.Instance)

      local tgl2 = Atlas.UI.AddToggle("Always Delete", host, refreshBqDel, cfgRow, 3, nil, true)
      Atlas.UI.Controls.ToggleSwitch(tgl2, cfgRow[3], true)
      table.insert(row, tgl2.Instance)

      local sld = Atlas.UI.AddSlider("Minimum Potential To Keep", host, refreshBqDel, 1, 5, cfgRow, 2, { Left = true })
      Atlas.UI.Controls.SetSlider(sld, cfgRow[2], true, true)
      table.insert(row, sld.Instance)
    end
  end

  -- --------------------------------------------------------------------------
  -- 5. Auto Materials Modal
  -- --------------------------------------------------------------------------
  modalBuilders.Materials = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

    local visibleIdx = 0
    for _, item in ipairs(materialsList or {}) do
      if not string.find(item, "Drive", 1, true) then
        visibleIdx = visibleIdx + 1
        local row = { item }
        table.insert(searchRows, row)
        local sep = addModalSpacer(host, visibleIdx == 1)
        table.insert(row, sep)

        local cfgRow = cfgMap[item]
        if type(cfgRow) ~= "table" then
          if item == "Stinger" then
            cfgRow = { false, defaultIntervals[item], false, false }
          else
            cfgRow = { false, defaultIntervals[item], false, false, false, false }
          end
          cfgMap[item] = cfgRow
        end

        local tgl = Atlas.UI.AddToggle(item, host, nil, cfgRow, 1, {
          Icon = getEggIcon(item),
          IconColor = Color3.new(1, 1, 1),
        }, true)
        Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
        table.insert(row, tgl.Instance)

        local isSecs = (item == "Gumdrops" or item == "Stinger" or item == "Snowflake")
        local unitLabel = "Interval (" .. (isSecs and "secs)" or "mins)")
        local minVal = (item == "Stinger" and 10) or (item == "Snowflake" and 3) or (item == "Gumdrops" and 2) or 1
        local sld = Atlas.UI.AddSlider(unitLabel, host, nil, minVal, 60, cfgRow, 2, { Left = true })
        Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
        table.insert(row, sld.Instance)

        local intTgl = Atlas.UI.AddToggle("Use After Interval", host, nil, cfgRow, 3, nil, true)
        Atlas.UI.Controls.ToggleSwitch(intTgl, cfgRow[3])
        table.insert(row, intTgl.Instance)

        if item == "Stinger" then
          local sawTgl = Atlas.UI.AddToggle("Auto Star Saw", host, nil, cfgRow, 4, {
            Tooltip = "This is only when 2nd SSA ability is active",
          }, true)
          Atlas.UI.Controls.ToggleSwitch(sawTgl, cfgRow[4])
          table.insert(row, sawTgl.Instance)
        else
          for sIdx, starName in ipairs(SSA_STARS) do
            local sTgl = Atlas.UI.AddToggle("Use When " .. starName, host, nil, cfgRow, sIdx + 3, nil, true)
            Atlas.UI.Controls.ToggleSwitch(sTgl, cfgRow[sIdx + 3])
            table.insert(row, sTgl.Instance)
          end
        end
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 6. Bee Mutations Modal
  -- --------------------------------------------------------------------------
  modalBuilders.Mutations = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

    local mutList = {}
    for mName, mDef in pairs((Atlas.Modules and Atlas.Modules.BeeMutationTypes) or {}) do
      table.insert(mutList, { Name = mName, Mutation = mDef })
    end
    table.sort(mutList, function(a, b) return a.Name < b.Name end)

    for idx, item in ipairs(mutList) do
      local mName = item.Name
      local mDef = item.Mutation
      if type(mDef) == "table" and type(mDef.MinValue) == "table" and type(mDef.MaxValue) == "table" then
        local row = { mName }
        table.insert(searchRows, row)
        local sep = addModalSpacer(host, idx == 1)
        table.insert(row, sep)

        local minV = mDef.MinValue[1] or 0
        local maxV = mDef.MaxValue[2] or minV
        local prefix = (mDef.Op == "Mul") and "x " or "+ "
        local disp = prefix .. tostring(mDef.DisplayName or mName)

        local cfgRow = cfgMap[mName]
        if type(cfgRow) ~= "table" then
          cfgRow = { false, minV }
          cfgMap[mName] = cfgRow
        end

        local tgl = Atlas.UI.AddToggle(disp, host, nil, cfgRow, 1, nil, true)
        Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
        table.insert(row, tgl.Instance)

        local sld = Atlas.UI.AddSlider("Minimum", host, nil, minV, maxV, cfgRow, 2, { Left = true, Res = mDef.Interval })
        Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
        table.insert(row, sld.Instance)
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 7. Planter Monthly / Weekly Rewards Modal
  -- --------------------------------------------------------------------------
  local PLANTER_REWARDS = {
    {
      "Candy Planter",
      {
        { "Glue", "10 every week by planting in ", "Stump Field", " 3 times." },
      },
    },
    {
      "Red Clay Planter",
      {
        { "Stinger", "10 every 2 weeks by planting in ", "Clover Field", ", ", "Spider Field", " and ", "Cactus Field" },
      },
    },
    {
      "Tacky Planter",
      {
        { "Loaded Dice", "1 every month by planting in ", "Mountain Top Field" },
      },
    },
    {
      "Pesticide Planter",
      {
        { "Bitterberry", "100 every month by planting in ", "Strawberry Field" },
        { "Neonberry", "10 every month by planting in ", "Stump Field", ", ", "Mountain Top Field", " and ", "Coconut Field" },
      },
    },
    {
      "Heat-Treated Planter",
      {
        { "Red Extract", "100 every month by planting in ", "Mushroom Field", ", ", "Strawberry Field", ", ", "Rose Field", " and ", "Pepper Patch" },
        { "Enzymes", "100 every month by planting in ", "Pineapple Patch", " 3 times." },
        { "Loaded Dice", "1 every ~day by planting in ", "Mushroom Field" },
      },
    },
    {
      "Hydroponic Planter",
      {
        { "Blue Extract", "100 every month by planting in ", "Blue Flower Field", ", ", "Bamboo Field", ", ", "Pine Tree Forest", " and ", "Stump Field" },
        { "Oil", "100 every month by planting in ", "Sunflower Field", " 3 times." },
        { "Loaded Dice", "1 every ~day by planting in ", "Blue Flower Field" },
      },
    },
    {
      "The Planter Of Plenty",
      {
        { "Super Smoothie", "10 every month by planting in ", "Bamboo Field" },
      },
    },
  }

  local function buildPlanterRewardRows(rowList, section, cfgMap, rewardDefs, planterName)
    if type(rewardDefs) ~= "table" or not section or not section.Box then
      return
    end
    for idx, item in ipairs(rewardDefs) do
      local rewardName = item[1]
      local storageKey = (rewardName == "Loaded Dice" and type(planterName) == "string") and (planterName .. " - " .. rewardName) or rewardName
      local row = { rewardName .. table.concat(item) }
      table.insert(rowList, row)
      local sep = addModalSpacer(section, idx == 1)
      table.insert(row, sep)

      local tgl = Atlas.UI.AddToggle(rewardName, section, Atlas.State.Timers.planters, cfgMap, storageKey, {
        Icon = getEggIcon(rewardName),
        IconColor = Color3.new(1, 1, 1),
      }, true)
      Atlas.UI.Controls.ToggleSwitch(tgl, cfgMap[storageKey] == true, true)
      table.insert(row, tgl.Instance)

      local descFrame = Instance.new("Frame")
      descFrame.Name = "RewardDesc"
      descFrame.LayoutOrder = nextModalOrder(section)
      descFrame.AutomaticSize = Enum.AutomaticSize.Y
      descFrame.BackgroundTransparency = 1
      descFrame.BorderSizePixel = 0
      descFrame.Size = UDim2.new(1, 0, 0, 18)
      descFrame.Parent = section.Box
      table.insert(row, descFrame)

      local lay = Instance.new("UIListLayout")
      lay.FillDirection = Enum.FillDirection.Horizontal
      lay.SortOrder = Enum.SortOrder.LayoutOrder
      pcall(function() lay.Wraps = true end)
      lay.Parent = descFrame

      for j = 2, #item do
        local token = item[j]
        local fIcon = fieldIcons and fieldIcons[token]
        if fIcon then
          local holder = Instance.new("Frame")
          holder.LayoutOrder = j
          holder.BackgroundTransparency = 1
          holder.BorderSizePixel = 0
          holder.Size = UDim2.fromOffset(18, 18)
          holder.Parent = descFrame
          local ico = Instance.new("ImageLabel")
          ico.BackgroundTransparency = 1
          ico.Image = fIcon
          ico.Size = UDim2.fromOffset(16, 16)
          ico.Position = UDim2.fromOffset(1, 1)
          ico.Parent = holder
        else
          local lbl = Build.Label()
          lbl.LayoutOrder = j
          lbl.AutomaticSize = Enum.AutomaticSize.X
          lbl.TextSize = 12
          lbl.TextColor3 = T.TextSecondary
          lbl.Text = tostring(token)
          lbl.TextWrapped = true
          lbl.Size = UDim2.new(0, 0, 0, 18)
          lbl.Parent = descFrame
        end
      end
    end
  end

  modalBuilders.Planters = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local sectionMap = {}
    local lay = findChild(scroll, nil, "UIListLayout")
    if lay then lay.Padding = UDim.new(0, 8) end
    bindSectionSearch(sectionMap, scroll)

    for idx, planterDef in ipairs(PLANTER_REWARDS) do
      local rows = {}
      local sec = Atlas.UI.AddSection(planterDef[1], scroll)
      if sec and sec.Instance then sec.Instance.LayoutOrder = idx end
      sectionMap[sec] = rows
      sec.OnFirstOpen = { buildPlanterRewardRows, rows, sec, cfgMap, planterDef[2], planterDef[1] }
    end
  end

  -- --------------------------------------------------------------------------
  -- 8. RBC Bee Priority Modal
  -- --------------------------------------------------------------------------
  local RARITY_ORDER = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
    Event = 6,
  }

  modalBuilders.RBCBeePriority = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local sliderRows = {}
    local sortMode = { "Name" }
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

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
      if rA ~= rB then return rA < rB end
      return a < b
    end)

    local maxPrio = math.max(1, #beeNames)
    local function syncFirstRowSpacer()
      local minOrder = math.huge
      local firstSep = nil
      for _, row in ipairs(searchRows) do
        local sep = row[2]
        local hdr = row[3]
        if sep then sep.Visible = (hdr == nil or hdr.Visible ~= false) end
        if hdr and hdr.Visible ~= false and hdr.LayoutOrder < minOrder then
          minOrder = hdr.LayoutOrder
          firstSep = sep
        end
      end
      if firstSep then firstSep.Visible = false end
    end

    local function applySort(mode)
      local stride = #searchRows + 1
      for idx, row in ipairs(searchRows) do
        local order
        if mode == "Name" then
          order = idx
        else
          local entry = cfgMap[row[1]]
          order = (type(entry) == "table" and tonumber(entry[1])) or (maxPrio + idx)
        end
        local baseOrder = 100 + (order * stride + idx) * 10
        for j = 2, #row do
          row[j].LayoutOrder = baseOrder + j
        end
      end
      syncFirstRowSpacer()
    end

    Atlas.UI.AddDropdown("Sort By", host, { "Name", "Priority" }, nil, applySort, sortMode, 1, { Width = 150 }).Button.Text = "Sort By: Name"

    local function applyPreset(presetName)
      if type(presetName) ~= "string" then return end
      local rbcData = Atlas.Data and Atlas.Data.RBCData
      local presetMap = rbcData and rbcData[string.lower(presetName) .. "bees"]
      if type(presetMap) ~= "table" then return end
      local prevSup = Atlas.State and Atlas.State.SuppressConfigSave
      if Atlas.State then Atlas.State.SuppressConfigSave = true end
      for _, item in ipairs(sliderRows) do
        local prio = presetMap[item[1]] or maxPrio
        Atlas.UI.Controls.SetSlider(item[2], prio, true, true)
        Atlas.UI.Controls.SetSlider(item[3], 1, true, true)
      end
      if Atlas.State then Atlas.State.SuppressConfigSave = prevSup end
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
      if sortMode[1] == "Priority" then
        applySort("Priority")
      end
    end
    Atlas.UI.AddDropdown("Load Preset", host, { "Blue", "Red", "White" }, nil, applyPreset, nil, nil, { Width = 150, Clear = true })

    local note = Atlas.UI.AddLabel("Priority 1 is most important | Digital Bee is always prioritized", host, false, {
      Muted = true,
      Size = 11,
      Align = Enum.TextXAlignment.Center,
    })
    if note then note.Size = UDim2.new(1, 0, 0, 20) end

    for idx, bName in ipairs(beeNames) do
      local beeDef = beeTypes[bName]
      if type(beeDef) == "table" then
        local row = { bName }
        table.insert(searchRows, row)
        local ctrlRow = { bName }
        table.insert(sliderRows, ctrlRow)

        local sep = addModalSpacer(host, idx == 1)
        table.insert(row, sep)

        local headerRow = Instance.new("Frame")
        headerRow.Name = "BeeHeader_" .. bName
        headerRow.LayoutOrder = nextModalOrder(host)
        headerRow.BackgroundTransparency = 1
        headerRow.BorderSizePixel = 0
        headerRow.Size = UDim2.new(1, 0, 0, 24)
        headerRow.Parent = scroll
        table.insert(row, headerRow)

        local face = Instance.new("ImageLabel")
        face.BackgroundColor3 = beeDef.RarityColor3 or T.BgSurface
        face.BorderSizePixel = 0
        face.Image = beeDef.FaceOutline or ""
        if not beeDef.PrecoloredFace then
          face.ImageColor3 = BEE_COLOR_MAP[beeDef.ColorType] or BEE_COLOR_MAP.None
        end
        face.Size = UDim2.fromOffset(22, 22)
        face.Position = UDim2.fromOffset(2, 1)
        T.ApplyCorner(face, 5)
        face.Parent = headerRow

        local nameLbl = Instance.new("TextLabel")
        nameLbl.BackgroundTransparency = 1
        T.ApplyFont(nameLbl, "Heading")
        nameLbl.Text = bName .. " Bee"
        nameLbl.TextColor3 = T.TextPrimary
        nameLbl.TextSize = 13
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Position = UDim2.fromOffset(30, 0)
        nameLbl.Size = UDim2.new(1, -34, 1, 0)
        nameLbl.Parent = headerRow

        local cfgRow = cfgMap[bName]
        if type(cfgRow) ~= "table" then
          cfgRow = { maxPrio, 1 }
          cfgMap[bName] = cfgRow
        end

        local rowIdx = #searchRows
        local function onPrioChange(newVal)
          if sortMode[1] ~= "Priority" then return end
          local stride = #searchRows + 1
          local baseOrder = 100 + ((tonumber(newVal) or maxPrio) * stride + rowIdx) * 10
          for j = 2, #row do
            row[j].LayoutOrder = baseOrder + j
          end
          syncFirstRowSpacer()
        end

        local prioSld = Atlas.UI.AddSlider("Priority", host, onPrioChange, 1, maxPrio, cfgRow, 1, { Left = true })
        Atlas.UI.Controls.SetSlider(prioSld, cfgRow[1], true, true)
        table.insert(row, prioSld.Instance)
        table.insert(ctrlRow, prioSld)

        local rndSld = Atlas.UI.AddSlider("Minimum Round", host, nil, 1, 24, cfgRow, 2, { Left = true })
        Atlas.UI.Controls.SetSlider(rndSld, cfgRow[2], true, true)
        table.insert(row, rndSld.Instance)
        table.insert(ctrlRow, rndSld)
      end
    end
    applySort("Name")
  end

  -- --------------------------------------------------------------------------
  -- 9. RBC Materials Per-Round Groups Modal
  -- --------------------------------------------------------------------------
  local RBC_QUEST_TYPES = {
    "Honey", "Red Pollen", "White Pollen", "Blue Pollen", "Goo",
    "Kill Cogmowers", "Kill Mechsquitos", "Kill Mega Mechsquitos",
    "Field Cogmowers", "Field Mechsquitos", "Field Mega Mechsquitos", "Field Cogturrets",
  }

  local function buildRBCMaterialRows(rowList, section, groupCfg)
    if not section or not section.Box or type(groupCfg) ~= "table" then
      return
    end
    for idx, item in ipairs(materialsList or {}) do
      local row = { item }
      table.insert(rowList, row)
      local sep = addModalSpacer(section, idx == 1)
      table.insert(row, sep)

      local isDrive = string.find(item, "Drive", 1, true) ~= nil
      local cfgRow = groupCfg[item]
      if type(cfgRow) ~= "table" then
        if item == "Stinger" then
          cfgRow = { false, false, false, false }
        elseif isDrive then
          cfgRow = { false, false, true, true, false, false, 1 }
        else
          cfgRow = { false, false, defaultIntervals[item], false, false, false, false }
        end
        groupCfg[item] = cfgRow
      end

      local tgl = Atlas.UI.AddToggle(item, section, nil, cfgRow, 1, {
        Icon = getEggIcon(item),
        IconColor = Color3.new(1, 1, 1),
      }, true)
      Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
      table.insert(row, tgl.Instance)

      local qDd = Atlas.UI.AddDropdown("Quest Required", section, RBC_QUEST_TYPES, nil, nil, cfgRow, 2, { Multiple = true })
      Atlas.UI.Controls.SetDropdown(qDd, cfgRow[2])
      table.insert(row, qDd.Instance)

      if isDrive then
        local t3 = Atlas.UI.AddToggle("Require Digital Bee", section, nil, cfgRow, 3, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t3, cfgRow[3])
        table.insert(row, t3.Instance)
        local t4 = Atlas.UI.AddToggle("Always Use If Max (with Digital)", section, nil, cfgRow, 4, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
        table.insert(row, t4.Instance)
        local t5 = Atlas.UI.AddToggle("Reset To Use Multiple (with Digital)", section, nil, cfgRow, 5, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t5, cfgRow[5])
        table.insert(row, t5.Instance)
        local t6 = Atlas.UI.AddToggle("Only Use If Remaining Is Above Limit", section, nil, cfgRow, 6, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t6, cfgRow[6])
        table.insert(row, t6.Instance)
        local s7 = Atlas.UI.AddSlider("Minimum Amount To Always Have", section, nil, 1, 4, cfgRow, 7, { Left = true })
        Atlas.UI.Controls.SetSlider(s7, cfgRow[7], nil, true)
        table.insert(row, s7.Instance)
      elseif item == "Stinger" then
        local t3 = Atlas.UI.AddToggle("Auto Stinger", section, nil, cfgRow, 3, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t3, cfgRow[3])
        table.insert(row, t3.Instance)
        local t4 = Atlas.UI.AddToggle("Auto Star Saw", section, nil, cfgRow, 4, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
        table.insert(row, t4.Instance)
      else
        local isSecs = (item == "Gumdrops" or item == "Stinger" or item == "Snowflake")
        local unitLabel = "Interval (" .. (isSecs and "secs)" or "mins)")
        local minVal = (item == "Snowflake" and 3) or (item == "Gumdrops" and 2) or 1
        local s3 = Atlas.UI.AddSlider(unitLabel, section, nil, minVal, 60, cfgRow, 3, { Left = true })
        Atlas.UI.Controls.SetSlider(s3, cfgRow[3], nil, true)
        table.insert(row, s3.Instance)
        local t4 = Atlas.UI.AddToggle("Use After Interval", section, nil, cfgRow, 4, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t4, cfgRow[4])
        table.insert(row, t4.Instance)
        for sIdx, starName in ipairs(SSA_STARS) do
          local st = Atlas.UI.AddToggle("Use When " .. starName, section, nil, cfgRow, sIdx + 4, nil, true)
          Atlas.UI.Controls.ToggleSwitch(st, cfgRow[sIdx + 4])
          table.insert(row, st.Instance)
        end
      end
    end
  end

  local function addRBCRoundGroup(host, scroll, sectionMap, cfgMap, groupTitle, roundNums, groupDd, availRounds)
    local groupKey = string.gsub(string.gsub(groupTitle, "Rounds ", ""), "Round ", "")
    local groupCfg = cfgMap[groupKey]
    if type(groupCfg) ~= "table" then
      groupCfg = {}
      cfgMap[groupKey] = groupCfg
    end
    local rows = {}
    local sec = Atlas.UI.AddSection(groupTitle, scroll)
    if sec and sec.Instance then sec.Instance.LayoutOrder = nextModalOrder(host) end
    Atlas.UI.AddButton("Delete Group", sec, function()
      if not sec then return end
      local target = sec
      sec = nil
      cfgMap[groupKey] = nil
      sectionMap[target] = nil
      if Atlas.UI._pruneModalResources and target.Instance then
        Atlas.UI._pruneModalResources(target.Instance)
      end
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if target.Instance then
        target.Instance:Destroy()
      end
      if groupDd then
        Atlas.UI.Controls.ToggleDropdown(groupDd, {}, false, true)
        for _, rNum in ipairs(roundNums) do
          availRounds[rNum] = true
          Atlas.UI.Controls.AddDropdownItem(groupDd, {}, "Round " .. rNum)
        end
        if type(groupDd.Items) == "table" then
          for k, v in pairs(groupDd.Items) do
            local ord = tonumber(string.match(k, "%d+"))
            if ord and type(v) == "table" and v[1] then
              v[1].LayoutOrder = ord
            end
          end
        end
      end
    end, { Variant = "danger" })
    sectionMap[sec] = rows
    sec.OnFirstOpen = { buildRBCMaterialRows, rows, sec, groupCfg }
  end

  modalBuilders.RBCMaterials = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local sectionMap = {}
    local host = { Box = scroll }
    local lay = findChild(scroll, nil, "UIListLayout")
    if lay then lay.Padding = UDim.new(0, 8) end
    bindSectionSearch(sectionMap, scroll)

    local availRounds = {}
    for r = 1, 25 do availRounds[r] = true end

    local groupDd = nil
    local function onCreateGroup(selected)
      if type(selected) ~= "table" then return end
      local rounds = {}
      local minR, maxR = nil, nil
      for k in pairs(selected) do
        Atlas.UI.Controls.RemoveDropdownItem(groupDd, k)
        local r = tonumber(string.match(tostring(k), "%d+"))
        if r and r >= 1 and r <= 25 then
          availRounds[r] = nil
          table.insert(rounds, r)
          if not minR or r < minR then minR = r end
          if not maxR or r > maxR then maxR = r end
        end
      end
      if not minR then return end
      if minR == maxR then
        addRBCRoundGroup(host, scroll, sectionMap, cfgMap, "Round " .. minR, { minR }, groupDd, availRounds)
        return
      end
      local contiguous = true
      for r = minR, maxR do
        if not selected["Round " .. r] then
          contiguous = false
          break
        end
      end
      local title
      if contiguous then
        title = "Rounds " .. minR .. " - " .. maxR
      else
        table.sort(rounds)
        local parts = {}
        for _, r in ipairs(rounds) do table.insert(parts, tostring(r)) end
        title = "Rounds " .. table.concat(parts, ", ")
      end
      addRBCRoundGroup(host, scroll, sectionMap, cfgMap, title, rounds, groupDd, availRounds)
    end

    groupDd = Atlas.UI.AddDropdown("Create Group", host, nil, nil, onCreateGroup, nil, nil, {
      Left = true,
      Width = 150,
      Multiple = true,
      Close = true,
    })

    for k, v in pairs(cfgMap) do
      if type(v) == "table" and type(k) == "string" then
        if string.find(k, "Round ", 1, true) then
          local r = tonumber(string.match(k, "%d+"))
          if r and r >= 1 and r <= 25 then
            availRounds[r] = nil
            addRBCRoundGroup(host, scroll, sectionMap, cfgMap, "Round " .. r, { r }, groupDd, availRounds)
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
              addRBCRoundGroup(host, scroll, sectionMap, cfgMap, "Rounds " .. k, rounds, groupDd, availRounds)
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
              addRBCRoundGroup(host, scroll, sectionMap, cfgMap, "Round " .. k, rounds, groupDd, availRounds)
            elseif #rounds > 1 then
              addRBCRoundGroup(host, scroll, sectionMap, cfgMap, "Rounds " .. k, rounds, groupDd, availRounds)
            end
          end
        end
      end
    end

    for r = 1, 25 do
      if availRounds[r] then
        Atlas.UI.Controls.AddDropdownItem(groupDd, host, "Round " .. r)
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 10. RBC Upgrades Modal
  -- --------------------------------------------------------------------------
  local UPGRADE_TIERS = { "Common", "Rare", "Epic", "Legendary" }
  local ROUND_LABELS = {}
  for r = 1, 25 do
    ROUND_LABELS[r] = "Round " .. r
  end

  local function buildRBCUpgradeRows(rowList, section, cfgMap, upgrades)
    if not section or not section.Instance or not section.Box or type(upgrades) ~= "table" then
      return
    end
    section.Instance.AutomaticSize = Enum.AutomaticSize.Y
    section.Instance.Size = UDim2.new(1, 0, 0, 0)
    local bPad = findChild(section.Box, nil, "UIPadding")
    if bPad then bPad.PaddingBottom = UDim.new(0, 8) end
    section.Box.AutomaticSize = Enum.AutomaticSize.Y
    section.Box.Size = UDim2.new(1, 0, 0, 0)

    local getModDesc = Atlas.Modules and Atlas.Modules.Buffs and Atlas.Modules.Buffs.GetModDescArray
    for idx, item in ipairs(upgrades) do
      if type(item) == "table" and item.Name then
        local row = { tostring(item.Name) .. tostring(item.Description or "") }
        table.insert(rowList, row)
        local sep = addModalSpacer(section, idx == 1)
        table.insert(row, sep)

        local maxStacks = tonumber(item.MaxStacks) or 1
        local cfgRow = cfgMap[item.Name]
        if type(cfgRow) ~= "table" then
          cfgRow = { false, false, maxStacks, false }
          cfgMap[item.Name] = cfgRow
        end

        local t1 = Atlas.UI.AddToggle(item.Name, section, nil, cfgRow, 1, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t1, cfgRow[1])
        table.insert(row, t1.Instance)

        local t2 = Atlas.UI.AddToggle("Lock Upgrade", section, nil, cfgRow, 2, nil, true)
        Atlas.UI.Controls.ToggleSwitch(t2, cfgRow[2])
        table.insert(row, t2.Instance)

        if maxStacks > 1 then
          local s3 = Atlas.UI.AddSlider("Maximum Level", section, nil, 1, maxStacks, cfgRow, 3, { Left = true })
          Atlas.UI.Controls.SetSlider(s3, cfgRow[3], nil, true)
          table.insert(row, s3.Instance)
        end

        local dd4 = Atlas.UI.AddDropdown("Rounds To Buy At", section, ROUND_LABELS, nil, nil, cfgRow, 4, { Multiple = true, Blacklist = true })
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
          if okD and type(resD) == "table" then descArr = resD end
        end
        descArr = descArr or {}

        if next(zones) then
          local zFrame = Instance.new("Frame")
          zFrame.LayoutOrder = nextModalOrder(section)
          zFrame.AutomaticSize = Enum.AutomaticSize.Y
          zFrame.BackgroundTransparency = 1
          zFrame.BorderSizePixel = 0
          zFrame.Size = UDim2.new(1, 0, 0, 0)
          zFrame.Parent = section.Box
          table.insert(row, zFrame)

          local zLay = Instance.new("UIListLayout")
          zLay.FillDirection = Enum.FillDirection.Horizontal
          zLay.SortOrder = Enum.SortOrder.LayoutOrder
          pcall(function() zLay.Wraps = true end)
          zLay.Parent = zFrame

          local zOrder = 0
          for i2, descItem in ipairs(descArr) do
            local rawDesc = tostring(descItem[1] or "")
            local zoneName = zones[i2]
            local cleanDesc = zoneName and string.gsub(rawDesc, zoneName .. " Pollen", "") or rawDesc
            local lbl = Build.Label()
            zOrder = zOrder + 1
            lbl.LayoutOrder = zOrder
            lbl.AutomaticSize = Enum.AutomaticSize.X
            lbl.RichText = true
            lbl.TextSize = 12
            local prefix = (i2 == 1) and "Buffs: " or ", "
            local hexCol = descItem[2] and '"#FB7185"' or '"#34D399"'
            lbl.Text = prefix .. "<font color=" .. hexCol .. "> " .. escapeRichText(cleanDesc) .. "</font>"
            lbl.TextWrapped = true
            lbl.Size = UDim2.new(0, 0, 0, 18)
            lbl.Parent = zFrame
            if zoneName then
              local holder = Instance.new("Frame")
              zOrder = zOrder + 1
              holder.LayoutOrder = zOrder
              holder.BackgroundTransparency = 1
              holder.Size = UDim2.fromOffset(18, 18)
              holder.Parent = zFrame
              local zIcon = Instance.new("ImageLabel")
              zIcon.BackgroundTransparency = 1
              zIcon.Image = (fieldIcons and fieldIcons[zoneName]) or ""
              zIcon.Size = UDim2.fromOffset(16, 16)
              zIcon.Position = UDim2.fromOffset(1, 1)
              zIcon.Parent = holder
            end
          end
        else
          local parts = {}
          for _, descItem in ipairs(descArr) do
            local hexCol = descItem[2] and '"#FB7185"' or '"#34D399"'
            table.insert(parts, "<font color=" .. hexCol .. "> " .. escapeRichText(tostring(descItem[1] or "")) .. "</font>")
          end
          local lbl = Build.Label()
          lbl.LayoutOrder = nextModalOrder(section)
          lbl.AutomaticSize = Enum.AutomaticSize.Y
          lbl.RichText = true
          lbl.TextSize = 12
          lbl.Text = "Buffs: " .. table.concat(parts, ", ")
          lbl.TextWrapped = true
          lbl.Parent = section.Box
          table.insert(row, lbl)
        end
      end
    end
  end

  modalBuilders.RBCUpgrades = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local sectionMap = {}
    local lay = findChild(scroll, nil, "UIListLayout")
    if lay then lay.Padding = UDim.new(0, 8) end
    bindSectionSearch(sectionMap, scroll)

    local upgradeTypes = (Atlas.Modules and Atlas.Modules.RBCUpgradeTypes) or {}
    for idx, tierList in ipairs(upgradeTypes) do
      local rows = {}
      local tierName = UPGRADE_TIERS[idx] or ("Tier " .. tostring(idx))
      local sec = Atlas.UI.AddSection(tierName .. " Upgrades", scroll)
      if sec and sec.Instance then sec.Instance.LayoutOrder = idx end
      sectionMap[sec] = rows
      sec.OnFirstOpen = { buildRBCUpgradeRows, rows, sec, cfgMap, tierList }
      sec.IgnoreTween = true
    end
  end

  -- --------------------------------------------------------------------------
  -- 11. Smiley Boosts Modal
  -- --------------------------------------------------------------------------
  local SMILEY_BOOST_ORDER = {
    "Bear Morph", "Baby Love", "Inspire", "Focus",
    "Red Boost", "Blue Boost", "Duped Tokens In Field", "Amount Of Marks In Field",
  }

  local SMILEY_BOOST_KEYS = {
    ["Bear Morph"]               = "morph",
    ["Baby Love"]                = "love",
    Inspire                      = "inspire",
    Focus                        = "focus",
    ["Red Boost"]                = "red",
    ["Blue Boost"]               = "blue",
    ["Duped Tokens In Field"]    = "duped",
    ["Amount Of Marks In Field"] = "marks",
  }

  modalBuilders.SmileyBoosts = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local searchRows = {}
    local host = { Box = scroll }
    bindFlatSearch(searchRows, scroll)

    for idx, labelName in ipairs(SMILEY_BOOST_ORDER) do
      local row = { labelName }
      table.insert(searchRows, row)
      if labelName ~= "Baby Love" then
        local sep = addModalSpacer(host, idx == 1)
        table.insert(row, sep)
      else
        table.insert(row, false)
      end

      local bKey = SMILEY_BOOST_KEYS[labelName]
      local cfgRow = cfgMap[bKey]
      if type(cfgRow) ~= "table" then
        cfgRow = { false, 0 }
        cfgMap[bKey] = cfgRow
      end

      local tgl = Atlas.UI.AddToggle(labelName, host, nil, cfgRow, 1, nil, true)
      Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
      table.insert(row, tgl.Instance)

      if labelName ~= "Bear Morph" and labelName ~= "Baby Love" then
        local sld = Atlas.UI.AddSlider("Minimum", host, nil, 0, 10, cfgRow, 2, { Left = true })
        Atlas.UI.Controls.SetSlider(sld, cfgRow[2], nil, true)
        table.insert(row, sld.Instance)
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 12. Stickers Grid Modal (Single Shared AtlasStickerTooltip + Clean Cleanup)
  -- --------------------------------------------------------------------------
  modalBuilders.Stickers = function(scroll, cfgTbl, cfgKey)
    if not scroll or type(cfgTbl) ~= "table" then
      return
    end
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local filterState = { "All" }
    local entries = {}

    local function matchesFilter(item, mode)
      if not item[4] then return false end
      if mode == "Enabled" then return item[3] == true end
      if mode == "Disabled" then return not item[3] end
      return true
    end

    local tb = findChild(scroll, "TextBox", "TextBox")
    if tb then
      tb.LayoutOrder = -100
      tb.Changed:Connect(function(prop)
        if prop ~= nil and prop ~= "Text" then return end
        if not scroll.Parent then return end
        local query = string.lower(tostring(tb.Text or ""))
        local mode = filterState[1]
        for _, item in ipairs(entries) do
          item[4] = (query == "") or (string.find(string.lower(item[1]), query, 1, true) ~= nil)
          item[2].Visible = matchesFilter(item, mode)
        end
      end)
    end

    local host = { Box = scroll }
    Atlas.UI.AddDropdown("Filter", host, { "All", "Enabled", "Disabled" }, nil, function(mode)
      for _, item in ipairs(entries) do
        item[2].Visible = matchesFilter(item, mode)
      end
    end, filterState, 1, { Width = 150 }).Button.Text = "Filter: All"

    local gridFrame = Instance.new("Frame")
    gridFrame.Name = "StickerGrid"
    gridFrame.LayoutOrder = nextModalOrder(host)
    gridFrame.AutomaticSize = Enum.AutomaticSize.XY
    gridFrame.BackgroundTransparency = 1
    gridFrame.BorderSizePixel = 0
    gridFrame.Size = UDim2.new(1, 0, 0, 0)
    gridFrame.Parent = scroll

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(58, 58)
    grid.CellPadding = UDim2.fromOffset(6, 6)
    grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = gridFrame

    -- Single shared tooltip (zero per-sticker TextLabel allocations!)
    local sharedTooltip = nil
    local hoveredBtn = nil

    local function getSharedTooltip()
      if sharedTooltip and sharedTooltip.Parent ~= nil then
        return sharedTooltip
      end
      if not sharedTooltip then
        local tl = Instance.new("TextLabel")
        tl.Name = "AtlasStickerTooltip"
        tl.BackgroundColor3 = T.BgCard
        tl.BackgroundTransparency = 0.03
        tl.BorderSizePixel = 0
        tl.TextColor3 = T.TextPrimary
        T.ApplyFont(tl, "Medium")
        tl.TextSize = 12
        tl.RichText = true
        tl.TextWrapped = true
        tl.TextXAlignment = Enum.TextXAlignment.Center
        tl.TextYAlignment = Enum.TextYAlignment.Center
        tl.AnchorPoint = Vector2.new(0.5, 1)
        tl.ZIndex = 140
        T.ApplyCorner(tl, 8)
        T.ApplyRimStroke(tl, nil, nil, 1, 0.2, 135)
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingBottom = UDim.new(0, 6)
        pad.Parent = tl
        sharedTooltip = tl
      end
      return sharedTooltip
    end

    scroll.AncestryChanged:Connect(function(_, parent)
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
        local isEnabled = cfgMap[sName] and true or nil

        local tile = Instance.new("ImageButton")
        tile.Name = "Sticker_" .. sName
        tile.AutoButtonColor = false
        tile.BackgroundColor3 = isEnabled and T.AccentDim or T.BgSurface
        tile.BackgroundTransparency = isEnabled and 0.25 or 0.15
        tile.BorderSizePixel = 0
        tile.LayoutOrder = tonumber(sDef.SortID) or 0
        T.ApplyCorner(tile, 8)
        local tileStroke = T.ApplyStroke(tile, isEnabled and T.Accent or T.Border, isEnabled and 1.5 or 1, isEnabled and 0.1 or 0.35)
        tile.Parent = gridFrame

        local row = { sName, tile, isEnabled, true }
        table.insert(entries, row)

        local icon = Instance.new("ImageLabel")
        icon.Name = "Sprite"
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.BackgroundTransparency = 1
        icon.Image = sDef.Image or ""
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.Size = UDim2.new(0.82, 0, 0.82, 0)
        icon.Parent = tile

        local chk = Instance.new("Frame")
        chk.Name = "Check"
        chk.AnchorPoint = Vector2.new(1, 1)
        chk.BackgroundColor3 = T.Success
        chk.BorderSizePixel = 0
        chk.Position = UDim2.new(1, -3, 1, -3)
        chk.Size = UDim2.fromOffset(18, 18)
        chk.Visible = (isEnabled == true)
        chk.ZIndex = 3
        T.ApplyCorner(chk, 5)
        Icons.Create(chk, "check", 12, T.TextOnAccent, {
          AnchorPoint = Vector2.new(0.5, 0.5),
          Position = UDim2.fromScale(0.5, 0.5),
          ZIndex = 4,
        })
        chk.Parent = tile

        local cachedW = nil
        tile.MouseEnter:Connect(function()
          hoveredBtn = tile
          local tl = getSharedTooltip()
          if not cachedW then
            local w1, w2 = 120, 120
            if Atlas.Services and Atlas.Services.TextService then
              local ok1, sz1 = pcall(Atlas.Services.TextService.GetTextSize, Atlas.Services.TextService, sName, 13, T.Fonts.Heading, Vector2.new(360, 100))
              local ok2, sz2 = pcall(Atlas.Services.TextService.GetTextSize, Atlas.Services.TextService, sDesc, 12, T.Fonts.Body, Vector2.new(360, 100))
              if ok1 and sz1 then w1 = sz1.X end
              if ok2 and sz2 then w2 = sz2.X end
            end
            cachedW = math.clamp(math.max(w1, w2) + 24, 140, 340)
          end
          tl.Text = '<b>' .. escapeRichText(sName) .. '</b>\n<font color="#A8B3C8">' .. escapeRichText(sDesc) .. "</font>"
          tl.BackgroundColor3 = T.BgCard
          tl.AutomaticSize = Enum.AutomaticSize.Y
          tl.Size = UDim2.fromOffset(cachedW, 0)
          local inset = Vector2.new(0, 0)
          pcall(function()
            local sg = Atlas.UI and Atlas.UI.ScreenGui
            local ignoreIns = sg and (sg.IgnoreGuiInset == true or (Enum and Enum.ScreenInsets and sg.ScreenInsets == Enum.ScreenInsets.None))
            if ignoreIns then
              local gs = Atlas.Services.GetService("GuiService")
              if gs then inset = gs:GetGuiInset() end
            end
          end)
          pcall(function()
            icon:TweenSize(UDim2.new(0.95, 0, 0.95, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.14, true)
          end)
          local sgSz = (Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.AbsoluteSize) or Vector2.new(1280, 720)
          local safeTop = (T.GetSafeTopInset and T.GetSafeTopInset()) or 0
          local centerX = math.clamp(tile.AbsolutePosition.X + tile.AbsoluteSize.X * 0.5 + inset.X, cachedW * 0.5 + 8, math.max(cachedW * 0.5 + 8, sgSz.X - cachedW * 0.5 - 8))
          local anchorTopY = tile.AbsolutePosition.Y + inset.Y - 6
          if anchorTopY < safeTop + 62 then
            tl.AnchorPoint = Vector2.new(0.5, 0)
            tl.Position = UDim2.fromOffset(centerX, tile.AbsolutePosition.Y + tile.AbsoluteSize.Y + inset.Y + 6)
          else
            tl.AnchorPoint = Vector2.new(0.5, 1)
            tl.Position = UDim2.fromOffset(centerX, anchorTopY)
          end
          tl.Parent = Atlas.UI.ScreenGui
        end)

        tile.MouseLeave:Connect(function()
          pcall(function()
            icon:TweenSize(UDim2.new(0.82, 0, 0.82, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.1, true)
          end)
          if hoveredBtn == tile and sharedTooltip then
            sharedTooltip.Parent = nil
            hoveredBtn = nil
          end
        end)

        tile.MouseButton1Click:Connect(function()
          if cfgMap[sName] then
            chk.Visible = false
            row[3] = nil
            cfgMap[sName] = nil
            tile.BackgroundColor3 = T.BgSurface
            tile.BackgroundTransparency = 0.15
            if tileStroke then tileStroke.Color = T.Border; tileStroke.Thickness = 1; tileStroke.Transparency = 0.35 end
          else
            chk.Visible = true
            row[3] = true
            cfgMap[sName] = true
            tile.BackgroundColor3 = T.AccentDim
            tile.BackgroundTransparency = 0.25
            if tileStroke then tileStroke.Color = T.Accent; tileStroke.Thickness = 1.5; tileStroke.Transparency = 0.1 end
          end
          tile.Visible = matchesFilter(row, filterState[1])
          if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.stacker then
            pcall(Atlas.State.Timers.stacker)
          end
          if Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.discard then
            local discardFn = Atlas._R and Atlas._R[111]
            if type(discardFn) == "function" then
              pcall(discardFn, true)
            end
          end
          if Atlas.Utils and Atlas.Utils.SaveConfig then
            Atlas.Utils.SaveConfig()
          end
        end)
      end
    end
  end

  return
end
