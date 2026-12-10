-- ============================================================================
-- Atlas BSS :: ui/library.lua
-- Obsidian Honey Studio UI Library
-- (Categorized Nav Rail, Live Search Filter, Bento Sections, Modern Widgets,
--  HSV ColorPicker, Modal Dialog Host with Scrim & Amulet Modal Builder)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local Build = Atlas.UI._build
  local findChild = T.FindChild
  local mainFrame = _R[6] or Atlas.UI.MainFrame
  local isDesktop = (_R[82] == true)
  local wrappedLabels = _R[80] or {}
  _R[80] = wrappedLabels

  -- Smooth Studio v3 animation curves (ignores legacy 0.08s Linear _R[10])
  local FOLDER_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  local FAST_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  local SPRING_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  local MAIN_TWEEN = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  Atlas.UI._folderTween = FOLDER_TWEEN

  local function getViewportSize()
    local sg = Atlas.UI and Atlas.UI.ScreenGui
    if sg and sg.AbsoluteSize and sg.AbsoluteSize.X > 0 and sg.AbsoluteSize.Y > 0 then
      return sg.AbsoluteSize
    end
    local okVp, vp = pcall(function()
      local cam = workspace and workspace.CurrentCamera
      return cam and cam.ViewportSize
    end)
    if okVp and vp and vp.X > 0 and vp.Y > 0 then
      return vp
    end
    return Vector2.new(1280, 720)
  end

  local function isInsideContainer(inst, container)
    if not inst or not container then
      return false
    end
    local cur = inst
    for _ = 1, 20 do
      if cur == container then
        return true
      end
      local okP, par = pcall(function() return cur.Parent end)
      if not okP or not par then
        break
      end
      cur = par
    end
    return false
  end

  -- --------------------------------------------------------------------------
  -- 1. Modal Resource Pruner (Atlas.UI._pruneModalResources)
  -- --------------------------------------------------------------------------
  Atlas.UI._modalMeta = Atlas.UI._modalMeta or setmetatable({}, { __mode = "k" })
  local modalMeta = Atlas.UI._modalMeta

  local function pruneModalResources(modal)
    if not modal then
      return
    end
    local meta = modalMeta[modal]
    if meta and meta.backdrop then
      local scrim = meta.backdrop
      meta.backdrop = nil
      pcall(function() scrim:Destroy() end)
    end
    modalMeta[modal] = nil
    if type(Atlas.UI.Sections) == "table" then
      for i = #Atlas.UI.Sections, 1, -1 do
        local sec = Atlas.UI.Sections[i]
        if not sec or not sec.Instance or isInsideContainer(sec.ParentFrame, modal) or isInsideContainer(sec.Instance, modal) then
          if sec then
            if sec.Box then pcall(function() sec.Box:Destroy() end) end
            if sec.Frame then pcall(function() sec.Frame:Destroy() end) end
            if sec._tplBoxKey and Atlas.UI.Templates then Atlas.UI.Templates[sec._tplBoxKey] = nil end
            if sec._tplFrameKey and Atlas.UI.Templates then Atlas.UI.Templates[sec._tplFrameKey] = nil end
          end
          table.remove(Atlas.UI.Sections, i)
        end
      end
    end
    if Atlas.UI.Elements and type(Atlas.UI.Elements.uicolor) == "table" then
      local uiColor = Atlas.UI.Elements.uicolor
      for i = #uiColor, 1, -1 do
        local entry = uiColor[i]
        if not entry or not entry[1] or isInsideContainer(entry[1], modal) then
          if entry and entry[1] and T.MarkDestroyed then T.MarkDestroyed(entry[1]) end
          table.remove(uiColor, i)
        end
      end
    end
    if type(T._roleBindings) == "table" then
      for i = #T._roleBindings, 1, -1 do
        local b = T._roleBindings[i]
        if not b or not b[1] or isInsideContainer(b[1], modal) then
          if b and b[1] and T.MarkDestroyed then T.MarkDestroyed(b[1]) end
          table.remove(T._roleBindings, i)
        end
      end
    end
    if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
      pcall(function() Atlas.ConnectionManager:Cancel("modal_escape") end)
    end
    if Atlas.UI.ScreenGui then
      local tip = findChild(Atlas.UI.ScreenGui, "AtlasStickerTooltip")
      if tip then pcall(function() tip:Destroy() end) end
      local legacyTip = findChild(Atlas.UI.ScreenGui, "TextLabel")
      if legacyTip then pcall(function() legacyTip:Destroy() end) end
      local strayBackdrop = findChild(Atlas.UI.ScreenGui, "ModalBackdrop")
      if strayBackdrop and (not Atlas.UI.ActiveBeeSelect or Atlas.UI.ActiveBeeSelect[1] == modal) then
        pcall(function() strayBackdrop:Destroy() end)
      end
    end
  end
  Atlas.UI._pruneModalResources = pruneModalResources

  -- --------------------------------------------------------------------------
  -- 2. Main Window Resize Handle & Minimize Controller
  -- --------------------------------------------------------------------------
  local mainResizeHit = isDesktop and 18 or 28
  local resizeHandle = Instance.new("Frame")
  resizeHandle.Name = "Resize"
  resizeHandle.BackgroundTransparency = 1
  resizeHandle.BorderSizePixel = 0
  resizeHandle.Position = UDim2.new(1, -mainResizeHit, 1, -mainResizeHit)
  resizeHandle.Size = UDim2.fromOffset(mainResizeHit, mainResizeHit)
  resizeHandle.ZIndex = 8
  resizeHandle.Parent = mainFrame

  local mGripOff = mainResizeHit - 18
  for idx, off in ipairs({ { 11 + mGripOff, 11 + mGripOff }, { 6 + mGripOff, 11 + mGripOff }, { 11 + mGripOff, 6 + mGripOff } }) do
    local dot = Instance.new("Frame")
    dot.Name = "Grip_" .. idx
    dot.BackgroundColor3 = T.TextMuted
    dot.BackgroundTransparency = 0.25
    dot.BorderSizePixel = 0
    dot.Position = UDim2.fromOffset(off[1], off[2])
    dot.Size = UDim2.fromOffset(3, 3)
    dot.ZIndex = 9
    T.ApplyCorner(dot, 2)
    dot.Parent = resizeHandle
  end

  local resizeDrag = T.CreateDragDetector(resizeHandle, false, false)
  local activeTabRec = nil

  local resizeMouseStart = nil
  local resizeSizeStart = nil
  T.BindDrag(resizeHandle, resizeDrag, {
    onStart = function(pos)
      resizeMouseStart = pos
      resizeSizeStart = Vector2.new(mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset)
    end,
    onMove = function(pos)
      if not pos or not resizeMouseStart or not resizeSizeStart then
        return
      end
      local minSz = _R[88] or Vector2.new(640, 400)
      local uis = mainFrame:FindFirstChild("UIScale")
      local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
      local vp = getViewportSize()
      local maxW = math.max(minSz.X, math.floor((vp.X - 16) / sc))
      local maxH = math.max(minSz.Y, math.floor((vp.Y - 24) / sc))
      local w = math.clamp(math.floor(resizeSizeStart.X + (pos.X - resizeMouseStart.X) / sc), minSz.X, maxW)
      local h = math.clamp(math.floor(resizeSizeStart.Y + (pos.Y - resizeMouseStart.Y) / sc), minSz.Y, maxH)
      mainFrame.Size = UDim2.fromOffset(w, h)
      _R[89] = Vector2.new(w, h)

      if Atlas.UI._searchBox then
        Atlas.UI._searchBox.Visible = (w >= 620)
      end
      if Atlas.UI._searchInput then
        Atlas.UI._searchInput.PlaceholderText = (w >= 740) and "Search controls & sections..." or "Search..."
      end
      if Atlas.UI._statusPill then
        Atlas.UI._statusPill.Visible = (w >= 460)
      end
      if Atlas.UI._winTitle then
        Atlas.UI._winTitle.Size = (isDesktop or w >= 460) and UDim2.fromOffset(132, 20) or UDim2.new(1, -224, 0, 20)
      end
      if Atlas.UI._winSub then
        Atlas.UI._winSub.Size = (isDesktop or w >= 460) and UDim2.fromOffset(132, 14) or UDim2.new(1, -224, 0, 14)
      end
      local nextIconOnly = (not isDesktop) and (w < 520)
      local targetRail = (w >= 660 and isDesktop) and 186 or (nextIconOnly and 48 or 144)
      if Atlas.UI._railWidth ~= targetRail or Atlas.UI._isIconOnlyRail ~= nextIconOnly then
        Atlas.UI._railWidth = targetRail
        Atlas.UI._isIconOnlyRail = nextIconOnly
        local isNarrow = (targetRail <= 150)
        if Atlas.UI._navRail then
          Atlas.UI._navRail.Position = UDim2.new(0, 10, 0, 62)
          Atlas.UI._navRail.Size = UDim2.new(0, targetRail, 1, -72)
        end
        if Atlas.UI._navPad then
          local pSide = nextIconOnly and 4 or (isNarrow and 6 or 8)
          Atlas.UI._navPad.PaddingLeft = UDim.new(0, pSide)
          Atlas.UI._navPad.PaddingRight = UDim.new(0, pSide)
        end
        if Atlas.UI._navScroll then
          for _, ch in ipairs(Atlas.UI._navScroll:GetChildren()) do
            if type(ch.Name) == "string" and string.sub(ch.Name, 1, 9) == "Category_" then
              ch.Visible = not nextIconOnly
            end
          end
        end
        if Atlas.UI._tabs then
          for _, tabRec in pairs(Atlas.UI._tabs) do
            if tabRec then
              if tabRec.label then
                tabRec.label.Visible = not nextIconOnly
                tabRec.label.TextSize = isNarrow and 12 or T.Sizes.NavItem
              end
              if tabRec.icon then
                if nextIconOnly then
                  tabRec.icon.AnchorPoint = Vector2.new(0.5, 0.5)
                  tabRec.icon.Position = UDim2.fromScale(0.5, 0.5)
                  tabRec.icon.Size = UDim2.fromOffset(18, 18)
                else
                  tabRec.icon.AnchorPoint = Vector2.new(0, 0)
                  tabRec.icon.Position = UDim2.fromOffset(12, 7)
                  tabRec.icon.Size = UDim2.fromOffset(16, 16)
                end
              end
            end
          end
        end
        local hostOff = targetRail + 18
        if Atlas.UI._contentHost then
          Atlas.UI._contentHost.Position = UDim2.new(0, hostOff, 0, 56)
          Atlas.UI._contentHost.Size = UDim2.new(1, -hostOff, 1, -56)
        end
      end

      if activeTabRec then
        local c1, c2 = activeTabRec.col1, activeTabRec.col2
        for sec, lblList in pairs(wrappedLabels) do
          if sec and sec.Open and (sec.ParentFrame == c1 or sec.ParentFrame == c2) then
            local list = type(lblList) == "table" and lblList or { lblList }
            for _, lbl in ipairs(list) do
              if lbl and lbl.Parent then
                lbl.Size = UDim2.fromScale(1, 0)
              end
            end
            if type(task) == "table" and type(task.defer) == "function" then
              task.defer(function()
                if sec.Open and sec.Instance and sec.Instance.Parent then
                  Atlas.UI.Controls.RefreshFolder(sec, true)
                end
              end)
            else
              Atlas.UI.Controls.RefreshFolder(sec, true)
            end
          end
        end
      end
    end,
  })

  if Atlas.UI._minimizeBtn then
    Atlas.UI._minimizeBtn.MouseButton1Click:Connect(function()
      Atlas.UI._isMinimized = not Atlas.UI._isMinimized
      local collapsed = Atlas.UI._isMinimized
      local curSz = _R[89] or Vector2.new(860, 560)
      resizeHandle.Visible = not collapsed
      if Atlas.UI._navRail then Atlas.UI._navRail.Visible = not collapsed end
      if Atlas.UI._contentHost then Atlas.UI._contentHost.Visible = not collapsed end
      if Atlas.UI._minimizeIcon then
        Atlas.UI._minimizeIcon.Image = collapsed and Icons.Ids.plus or Icons.Ids.minus
      end
      T.Tween(mainFrame, MAIN_TWEEN, {
        Size = UDim2.fromOffset(curSz.X, collapsed and 54 or curSz.Y),
      })
    end)
  end

  -- --------------------------------------------------------------------------
  -- 3. Categorized Left Nav Rail & Live Search Filter Engine
  -- --------------------------------------------------------------------------
  local navScroll = Atlas.UI._navScroll or _R[87]
  local contentHost = Atlas.UI._contentHost or mainFrame

  local TAB_CATEGORIES = {
    Home        = { cat = "OVERVIEW",   catOrder = 100, order = 101, icon = Icons.Ids.home },
    Progression = { cat = "OVERVIEW",   catOrder = 100, order = 102, icon = Icons.Ids.progression },
    Farming     = { cat = "AUTOMATION", catOrder = 200, order = 201, icon = Icons.Ids.farming },
    Combat      = { cat = "AUTOMATION", catOrder = 200, order = 202, icon = Icons.Ids.combat },
    Quests      = { cat = "AUTOMATION", catOrder = 200, order = 203, icon = Icons.Ids.quests },
    Planters    = { cat = "AUTOMATION", catOrder = 200, order = 204, icon = Icons.Ids.planters },
    Toys        = { cat = "SYSTEMS",    catOrder = 300, order = 301, icon = Icons.Ids.toys },
    RBC         = { cat = "SYSTEMS",    catOrder = 300, order = 302, icon = Icons.Ids.rbc },
    Webhook     = { cat = "UTILITIES",  catOrder = 400, order = 401, icon = Icons.Ids.webhook },
    Config      = { cat = "UTILITIES",  catOrder = 400, order = 402, icon = Icons.Ids.config },
    Debug       = { cat = "UTILITIES",  catOrder = 400, order = 403, icon = Icons.Ids.debug },
  }

  local createdCategories = {}
  local extraTabOrder = 500
  Atlas.UI._tabs = {}

  local function ensureCategoryHeader(catName, catOrder)
    if createdCategories[catName] then
      return createdCategories[catName]
    end
    local hdr = Instance.new("TextLabel")
    hdr.Name = "Category_" .. catName
    hdr.BackgroundTransparency = 1
    hdr.BorderSizePixel = 0
    T.ApplyFont(hdr, "Heading")
    hdr.Text = catName
    hdr.TextColor3 = T.TextMuted
    hdr.TextSize = 11
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    hdr.LayoutOrder = catOrder
    hdr.Size = UDim2.new(1, 0, 0, (catOrder == 100) and 16 or 20)
    hdr.Visible = not (Atlas.UI._isIconOnlyRail == true)
    hdr.ZIndex = 3
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingTop = UDim.new(0, (catOrder == 100) and 1 or 5)
    pad.Parent = hdr
    hdr.Parent = navScroll
    createdCategories[catName] = hdr
    return hdr
  end

  local function styleNavRecord(rec, isActive)
    if not rec or not rec.button then return end
    if rec.activeBar then rec.activeBar.Visible = isActive end
    if isActive then
      T.Tween(rec.button, FAST_TWEEN, { BackgroundColor3 = T.BgSurface, BackgroundTransparency = 0 })
      if rec.stroke then rec.stroke.Color = T.BorderActive; rec.stroke.Transparency = 0.45 end
      if rec.icon then rec.icon.ImageColor3 = T.Accent end
      if rec.label then rec.label.TextColor3 = T.TextPrimary; T.ApplyFont(rec.label, "Heading") end
    else
      T.Tween(rec.button, FAST_TWEEN, { BackgroundColor3 = T.BgSurface, BackgroundTransparency = 1 })
      if rec.stroke then rec.stroke.Color = T.BorderActive; rec.stroke.Transparency = 1 end
      if rec.icon then rec.icon.ImageColor3 = T.TextSecondary end
      if rec.label then rec.label.TextColor3 = T.TextSecondary; T.ApplyFont(rec.label, "Medium") end
    end
  end
  Atlas.UI._refreshActiveTab = function()
    if Atlas.UI._tabs then
      for _, tabRec in pairs(Atlas.UI._tabs) do
        if tabRec and tabRec ~= activeTabRec and tabRec.stroke then
          tabRec.stroke.Color = T.BorderActive
        end
      end
    end
    if activeTabRec then
      styleNavRecord(activeTabRec, true)
    end
  end

  local searchTextCache = setmetatable({}, { __mode = "k" })
  local function extractInstSearchText(inst)
    if not inst then return "" end
    local cached = searchTextCache[inst]
    if cached ~= nil then
      return cached
    end
    local parts = {}
    local function visit(obj, depth)
      if depth > 4 then return end
      local cn = obj.ClassName
      if cn == "TextLabel" or cn == "TextButton" or cn == "TextBox" then
        local txt = obj.Text
        if type(txt) == "string" and txt ~= "" and txt ~= "?" then
          table.insert(parts, txt)
        end
        if cn == "TextBox" then
          local ph = obj.PlaceholderText
          if type(ph) == "string" and ph ~= "" then
            table.insert(parts, ph)
          end
        end
      end
      local ok, kids = pcall(function() return obj:GetChildren() end)
      if ok and type(kids) == "table" then
        for _, ch in ipairs(kids) do
          visit(ch, depth + 1)
        end
      end
    end
    visit(inst, 0)
    local res = string.lower(table.concat(parts, " "))
    if res ~= "" then
      searchTextCache[inst] = res
    end
    return res
  end

  local function applyActiveTabSearch(rawQuery)
    local query = string.lower((tostring(rawQuery or ""):gsub("^%s+", ""):gsub("%s+$", "")))
    if Atlas.UI._clearSearchBtn then
      Atlas.UI._clearSearchBtn.Visible = (query ~= "")
    end
    if Atlas.UI._searchInput then
      Atlas.UI._searchInput.Size = (query ~= "") and UDim2.new(1, -60, 1, 0) or UDim2.new(1, -38, 1, 0)
    end
    if type(Atlas.UI.Sections) ~= "table" or not activeTabRec then
      return
    end
    local col1Frame = activeTabRec.col1
    local col2Frame = activeTabRec.col2
    if not col1Frame and not col2Frame then
      return
    end

    for _, sec in ipairs(Atlas.UI.Sections) do
      if sec and sec.Instance and (sec.ParentFrame == col1Frame or sec.ParentFrame == col2Frame) then
        if query == "" then
          if sec._savedInstanceVis ~= nil then
            sec.Instance.Visible = sec._savedInstanceVis
            sec._savedInstanceVis = nil
          end
          if sec._searchHidden then
            for child in pairs(sec._searchHidden) do
              if child and child.Parent then
                pcall(function() child.Visible = true end)
              end
            end
            sec._searchHidden = nil
          end
          sec._savedChildVis = nil
          if sec._preSearchOpen ~= nil then
            local origOpen = sec._preSearchOpen
            sec._preSearchOpen = nil
            if sec.Open ~= origOpen then
              Atlas.UI.Controls.ToggleFolder(sec, origOpen, false)
            end
          end
          if sec.Open and sec.Instance.Visible then
            Atlas.UI.Controls.RefreshFolder(sec, true)
          end
        else
          if sec._savedInstanceVis == nil then
            sec._savedInstanceVis = sec.Instance.Visible
          end
          if sec._savedInstanceVis == false then
            sec.Instance.Visible = false
            continue
          end
          if not sec._savedChildVis then
            sec._savedChildVis = {}
            sec._searchHidden = {}
            if sec.Box then
              for _, ch in ipairs(sec.Box:GetChildren()) do
                local cn = ch.ClassName
                if cn ~= "UIPadding" and cn ~= "UIListLayout" and cn ~= "UICorner" and cn ~= "UIStroke" and cn ~= "UIGradient" then
                  sec._savedChildVis[ch] = ch.Visible
                end
              end
            end
          end
          local titleMatch = string.find(string.lower(tostring(sec.Title or "")), query, 1, true) ~= nil
          local anyChildMatch = false
          if sec.Box then
            for _, ch in ipairs(sec.Box:GetChildren()) do
              local cn = ch.ClassName
              if cn ~= "UIPadding" and cn ~= "UIListLayout" and cn ~= "UICorner" and cn ~= "UIStroke" and cn ~= "UIGradient" then
                local origVis = (sec._savedChildVis[ch] ~= false)
                if titleMatch then
                  if sec._searchHidden and sec._searchHidden[ch] then
                    ch.Visible = true
                    sec._searchHidden[ch] = nil
                  end
                  if origVis then anyChildMatch = true end
                else
                  local haystack = extractInstSearchText(ch)
                  local hit = origVis and (string.find(haystack, query, 1, true) ~= nil)
                  if origVis then
                    if hit then
                      if sec._searchHidden and sec._searchHidden[ch] then
                        ch.Visible = true
                        sec._searchHidden[ch] = nil
                      end
                    else
                      ch.Visible = false
                      if sec._searchHidden then sec._searchHidden[ch] = true end
                    end
                  end
                  if hit then anyChildMatch = true end
                end
              end
            end
          end
          local secMatched = titleMatch or anyChildMatch
          sec.Instance.Visible = secMatched
          if secMatched then
            if sec._preSearchOpen == nil then
              sec._preSearchOpen = (sec.Open == true)
            end
            if not sec.Open then
              Atlas.UI.Controls.ToggleFolder(sec, true, false)
            else
              Atlas.UI.Controls.RefreshFolder(sec, true)
            end
          end
        end
      end
    end
  end
  Atlas.UI.ApplySearchFilter = applyActiveTabSearch

  if Atlas.UI._searchInput then
    Atlas.UI._searchInput.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then
        return
      end
      applyActiveTabSearch(Atlas.UI._searchInput.Text)
    end)
  end

  Atlas.UI.AddTab = function(name, _legacyOrder, icon, twoColumns, isDefault)
    local nameStr = tostring(name or "Tab")
    local meta = TAB_CATEGORIES[nameStr]
    local catName, catOrder, itemOrder, defaultIcon
    if meta then
      catName, catOrder, itemOrder, defaultIcon = meta.cat, meta.catOrder, meta.order, meta.icon
    else
      extraTabOrder = extraTabOrder + 1
      catName, catOrder, itemOrder, defaultIcon = "OTHER", 500, extraTabOrder, Icons.Ids.layers
    end

    ensureCategoryHeader(catName, catOrder)

    local tabBtn, activeBar, activeStroke, ico, lbl = Build.TabButton()
    tabBtn.Name = nameStr .. "TabButton"
    tabBtn.LayoutOrder = itemOrder
    tabBtn.ClipsDescendants = true
    lbl.Text = nameStr
    lbl.TextSize = ((Atlas.UI._railWidth or 186) <= 150) and 12 or T.Sizes.NavItem
    if Atlas.UI._isIconOnlyRail then
      lbl.Visible = false
      ico.AnchorPoint = Vector2.new(0.5, 0.5)
      ico.Position = UDim2.fromScale(0.5, 0.5)
      ico.Size = UDim2.fromOffset(18, 18)
    end
    -- Always prefer verified canonical Lucide icon for known tabs
    local resolvedIcon = (meta and defaultIcon) or Icons.Get(icon or defaultIcon, defaultIcon or "")
    ico.Image = resolvedIcon

    if Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { activeBar, T.Accent })
      if activeStroke then
        table.insert(Atlas.UI.Elements.uicolor, { activeStroke, T.Accent, role = "stroke" })
      end
    end

    local tab1, col1Inner = Build.TabColumn()
    tab1.Name = nameStr .. "Tab1"
    Atlas.UI.Templates[nameStr .. "Tab1"] = tab1

    local col2Inner = nil
    local tab2 = nil
    if isDesktop and twoColumns then
      tab2, col2Inner = Build.TabColumn()
      tab2.Name = nameStr .. "Tab2"
      Atlas.UI.Templates[nameStr .. "Tab2"] = tab2
      tab1.Position = UDim2.new(0, 4, 0, 4)
      tab1.Size = UDim2.new(0.5, -6, 1, -8)
      tab2.Position = UDim2.new(0.5, 2, 0, 4)
      tab2.Size = UDim2.new(0.5, -6, 1, -8)
    else
      tab1.Position = UDim2.new(0, 4, 0, 4)
      tab1.Size = UDim2.new(1, -8, 1, -8)
    end

    local rec = {
      name = nameStr,
      button = tabBtn,
      activeBar = activeBar,
      stroke = activeStroke,
      icon = ico,
      label = lbl,
      tab1 = tab1,
      tab2 = tab2,
      col1 = col1Inner,
      col2 = col2Inner,
    }

    local function activateTab()
      if activeTabRec == rec then
        return
      end
      if Atlas.UI._searchInput and Atlas.UI._searchInput.Text ~= "" then
        applyActiveTabSearch("")
      end
      if activeTabRec then
        if activeTabRec.tab1 then activeTabRec.tab1.Parent = nil end
        if activeTabRec.tab2 then activeTabRec.tab2.Parent = nil end
        styleNavRecord(activeTabRec, false)
      end

      styleNavRecord(rec, true)
      tab1.Parent = contentHost
      activeTabRec = rec
      _R[79] = tabBtn
      _R[77] = tab1
      if isDesktop and twoColumns and tab2 then
        tab2.Parent = contentHost
        _R[78] = tab2
      else
        _R[78] = nil
      end

      if Atlas.UI._searchInput and Atlas.UI._searchInput.Text ~= "" then
        applyActiveTabSearch(Atlas.UI._searchInput.Text)
      end

      if type(task) == "table" and type(task.defer) == "function" then
        task.defer(function()
          if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
            Atlas.UI.Controls.RefreshAllOpenFolders(col1Inner)
            if col2Inner then
              Atlas.UI.Controls.RefreshAllOpenFolders(col2Inner)
            end
          end
        end)
      end
    end
    rec.activate = activateTab

    tabBtn.MouseEnter:Connect(function()
      if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
      if activeTabRec ~= rec then
        T.Tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = T.BgHover, BackgroundTransparency = 0.45 })
        lbl.TextColor3 = T.TextPrimary
      end
    end)
    tabBtn.MouseLeave:Connect(function()
      if activeTabRec ~= rec then
        T.Tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = T.BgSurface, BackgroundTransparency = 1 })
        lbl.TextColor3 = T.TextSecondary
      end
    end)
    tabBtn.MouseButton1Click:Connect(activateTab)

    Atlas.UI._tabs[nameStr] = rec
    tabBtn.Parent = navScroll
    if isDefault then
      activateTab()
    end

    return col1Inner, 243088035, col2Inner
  end

  Atlas.UI.SelectTab = function(tabName)
    local t = Atlas.UI._tabs and Atlas.UI._tabs[tabName]
    if t and type(t.activate) == "function" then
      t.activate()
    end
  end

  -- --------------------------------------------------------------------------
  -- 4. Bento Section Cards (AddSection, ToggleFolder, RefreshFolder, RefreshAllOpenFolders)
  -- --------------------------------------------------------------------------
  Atlas.UI.Sections = Atlas.UI.Sections or {}

  local SEC_HEADER_H = 38
  local SEC_BASE_H = 51 -- 38 header + 1 divider + 8 padTop + 10 padBot - 6 trailing = 51 + sum(h + 6) = 57 + contentY
  local SEC_ITEM_GAP = 6

  local function measureSectionHeight(section)
    local total = SEC_BASE_H
    if not (section and section.Box) then
      return total
    end
    local dropdownInsts = nil
    if section.Dropdowns then
      for dd in pairs(section.Dropdowns) do
        if dd and dd.Instance then
          dropdownInsts = dropdownInsts or {}
          dropdownInsts[dd.Instance] = true
        end
      end
    end
    for _, v in ipairs(section.Box:GetChildren()) do
      local cn = v.ClassName
      if cn ~= "UIPadding" and cn ~= "UIListLayout" and cn ~= "UICorner" and cn ~= "UIStroke" and cn ~= "UIGradient" and v.Visible then
        local h = 0
        if v.Name == "Dropdown" or (dropdownInsts and dropdownInsts[v]) then
          h = (v.Size and v.Size.Y and tonumber(v.Size.Y.Offset)) or 36
        else
          h = (v.AbsoluteSize and type(v.AbsoluteSize.Y) == "number") and v.AbsoluteSize.Y or 0
          if h <= 0 and v.Size and v.Size.Y then
            h = tonumber(v.Size.Y.Offset) or 0
          end
        end
        if h <= 0 then
          h = 22
        end
        total = total + (h + SEC_ITEM_GAP)
      end
    end
    return total
  end

  local sectionOrderByParent = setmetatable({}, { __mode = "k" })

  Atlas.UI.AddSection = function(title, col1, col2, opts)
    local titleStr = tostring(title or "")
    local section = { Dropdowns = {}, Title = titleStr, Open = false }
    local folder, headerBtn, accentDot, hdrTitle, chevron, divider, box, hoverFill, iconTile, iconImg, iconTileStroke = Build.SectionCard()
    folder.Name = titleStr .. "Section"

    Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
    local boxKey = Atlas.State.SyncCounter
    Atlas.UI.Templates[boxKey] = box
    box.Parent = nil

    Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
    local frameKey = Atlas.State.SyncCounter
    Atlas.UI.Templates[frameKey] = divider
    divider.Parent = nil

    hdrTitle.Text = titleStr

    local titleLeft = 29
    local customAccent = opts and opts.Accent or nil
    if opts and opts.Icon and iconTile and iconImg then
      accentDot.Visible = false
      iconTile.Visible = true
      iconImg.Image = Icons.Get(opts.Icon, Icons.Ids.layers)
      titleLeft = 39
      if customAccent then
        local h, s, v = customAccent:ToHSV()
        iconTile.BackgroundColor3 = Color3.fromHSV(h, math.min(1, s * 0.75), math.max(0.12, math.min(0.24, v * 0.22)))
        iconImg.ImageColor3 = customAccent
        if iconTileStroke then iconTileStroke.Color = customAccent end
      else
        table.insert(Atlas.UI.Elements.uicolor, { iconTile, T.AccentDim, role = "dim" })
        table.insert(Atlas.UI.Elements.uicolor, { iconImg, T.Accent, prop = "ImageColor3" })
        if iconTileStroke then table.insert(Atlas.UI.Elements.uicolor, { iconTileStroke, T.Accent, role = "stroke" }) end
      end
    else
      if customAccent then
        accentDot.BackgroundColor3 = customAccent
      else
        table.insert(Atlas.UI.Elements.uicolor, { accentDot, T.Accent })
      end
    end

    local rightPad = 34
    if opts and opts.Badge then
      local bw = tonumber(opts.BadgeWidth) or 60
      local secBadge = T.CreateBadge(headerBtn, opts.Badge, opts.BadgeVariant or "neutral", opts.BadgeTextColor, bw, opts.BadgeFontRole)
      if secBadge then
        secBadge.Position = UDim2.new(1, -(bw + 36), 0.5, -10)
        secBadge.ZIndex = 2
      end
      rightPad = bw + 44
    end
    hdrTitle.Position = UDim2.fromOffset(titleLeft, 0)
    hdrTitle.Size = UDim2.new(1, -(titleLeft + rightPad), 1, 0)

    table.insert(Atlas.UI.Elements.uicolor, { divider, divider.BackgroundColor3, true })

    local targetParent = (isDesktop and col2) or col1
    if targetParent then
      local nextOrd = (sectionOrderByParent[targetParent] or 0) + 1
      sectionOrderByParent[targetParent] = nextOrd
      folder.LayoutOrder = (opts and opts.LayoutOrder) or nextOrd
    end
    folder.Parent = targetParent

    headerBtn.MouseEnter:Connect(function()
      if hoverFill then
        T.Tween(hoverFill, FAST_TWEEN, { BackgroundTransparency = 0.5 })
      end
    end)
    headerBtn.MouseLeave:Connect(function()
      if hoverFill then
        T.Tween(hoverFill, FAST_TWEEN, { BackgroundTransparency = 1 })
      end
    end)
    headerBtn.MouseButton1Click:Connect(function()
      Atlas.UI.Controls.ToggleFolder(section, not section.Open, true)
    end)

    section.Instance = folder
    section.Indicator = chevron
    section.Frame = divider
    section.Box = box
    section.ParentFrame = targetParent
    section._tplBoxKey = boxKey
    section._tplFrameKey = frameKey
    table.insert(Atlas.UI.Sections, section)

    -- Live Roblox AutomaticSize sync: when cards/wrapped labels resolve height after Frame 0, snap open section cleanly
    local boxList = findChild(box, nil, "UIListLayout")
    if boxList then
      pcall(function()
        if type(boxList.GetPropertyChangedSignal) == "function" then
          local sig = boxList:GetPropertyChangedSignal("AbsoluteContentSize")
          if sig then
            sig:Connect(function()
              if not (section.Open and not section.IgnoreTween and section.Instance and section.Instance.Parent and box.Parent == section.Instance) then
                return
              end
              if section.Dropdowns then
                for dd in pairs(section.Dropdowns) do
                  if dd and dd.Open then
                    return
                  end
                end
              end
              local contentY = boxList.AbsoluteContentSize and boxList.AbsoluteContentSize.Y or 0
              if type(contentY) == "number" and contentY > 0 then
                local exactH = math.ceil((SEC_BASE_H + SEC_ITEM_GAP) + contentY)
                if math.abs((section.StartSize or 0) - exactH) >= 2 then
                  section.StartSize = exactH
                  section.Instance.Size = UDim2.new(1, 0, 0, exactH)
                end
              end
            end)
          end
        end
      end)
    end
    return section
  end

  Atlas.UI.Controls.RefreshFolder = function(section, instant)
    if not (section and section.Instance and (section.StartSize or section.Open)) then
      return
    end
    if section.Dropdowns then
      for dd in pairs(section.Dropdowns) do
        dd.Open = false
        if dd.Box then
          dd.Box.Visible = false
          dd.Box.Size = UDim2.new(1, 0, 1, -40)
        end
        if dd.Objects then dd.Objects.CanvasSize = UDim2.new(0, 0, 0, 0) end
        if dd.SearchInput and dd.SearchInput.Text ~= "" then
          dd.SearchInput.Text = ""
        end
        if dd.TriggerStroke then
          dd.TriggerStroke.Color = T.Border
          dd.TriggerStroke.Transparency = 0.22
        end
        if dd.Instance then
          local isCompact = (dd._isCompactWidth == true)
          dd.Instance.Size = isCompact and UDim2.fromOffset(dd.Options.Width, 36) or UDim2.new(1, 0, 0, 36)
        end
        if dd.Indicator then dd.Indicator.Rotation = 0 end
      end
    end
    local h = measureSectionHeight(section)
    section.StartSize = h
    local targetSize = section.Open and UDim2.new(1, 0, 0, h) or UDim2.new(1, 0, 0, SEC_HEADER_H)
    if instant then
      section.Instance.Size = targetSize
      return
    end
    T.Tween(section.Instance, FOLDER_TWEEN, { Size = targetSize })
  end

  Atlas.UI.Controls.RefreshAllOpenFolders = function(onlyParentFrame)
    if type(Atlas.UI.Sections) ~= "table" then
      return
    end
    for _, sec in ipairs(Atlas.UI.Sections) do
      if sec and sec.Open and not sec.IgnoreTween and sec.Instance and sec.Instance.Parent then
        if (not onlyParentFrame) or sec.ParentFrame == onlyParentFrame then
          pcall(Atlas.UI.Controls.RefreshFolder, sec, true)
        end
      end
    end
  end

  Atlas.UI.Controls.ToggleFolder = function(section, open, animate)
    if not (section and section.Instance) then
      return
    end
    if open and section.OnFirstOpen then
      local firstOpen = section.OnFirstOpen
      section.OnFirstOpen = nil
      if type(firstOpen) == "table" and type(firstOpen[1]) == "function" then
        firstOpen[1](table.unpack(firstOpen, 2))
      end
    end
    section.Open = (open == true)
    if section.Frame then
      section.Frame.Visible = section.Open
    end
    if section.Box then
      section.Box.BackgroundTransparency = 1
      section.Box.ClipsDescendants = not section.Open
      section.Box.Parent = section.Open and section.Instance or nil
    end
    if section.Frame then
      section.Frame.Parent = section.Open and section.Instance or nil
    end
    local measuredH = SEC_BASE_H
    if section.Open and not section.IgnoreTween then
      measuredH = measureSectionHeight(section)
      section.StartSize = measuredH
    elseif not section.StartSize then
      measuredH = measureSectionHeight(section)
      section.StartSize = measuredH
    end
    local targetSize = (section.Open and not section.IgnoreTween) and UDim2.new(1, 0, 0, measuredH) or UDim2.new(1, 0, 0, SEC_HEADER_H)
    local targetRot = section.Open and 90 or 0
    if animate then
      T.Tween(section.Instance, FOLDER_TWEEN, { Size = targetSize })
      if section.Indicator then
        T.Tween(section.Indicator, FOLDER_TWEEN, { Rotation = targetRot })
      end
    else
      section.Instance.Size = targetSize
      if section.Indicator then
        section.Indicator.Rotation = targetRot
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 5. Core Widgets: Divider, Label, Button, Toggle, TextBox, Keybind
  -- --------------------------------------------------------------------------
  local function nextSectionOrder(section)
    if type(section) ~= "table" then return 0 end
    local n = (section._nextOrder or 0) + 1
    section._nextOrder = n
    return n
  end

  Atlas.UI.AddDivider = function(section, height, opts)
    if not (section and section.Box) then
      return nil
    end
    local sep, rule = Build.Divider()
    sep.LayoutOrder = nextSectionOrder(section)
    local h = tonumber(height) or 12
    if opts and opts.Title then
      h = math.max(h, 22)
      rule.Visible = false
      local lbl = Instance.new("TextLabel")
      lbl.Name = "DividerTitle"
      lbl.BackgroundTransparency = 1
      T.ApplyFont(lbl, "Heading")
      lbl.Text = string.upper(tostring(opts.Title))
      lbl.TextColor3 = T.TextMuted
      lbl.TextSize = 11
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.Position = UDim2.fromOffset(2, 4)
      lbl.Size = UDim2.new(1, -4, 1, -4)
      lbl.Parent = sep
    elseif opts and opts.Line == false then
      rule.Visible = false
    end
    sep.Size = UDim2.new(1, 0, 0, h)
    sep.Parent = section.Box
    return sep
  end
  Atlas.UI.AddSeparator = Atlas.UI.AddDivider

  Atlas.UI.AddLabel = function(text, section, wrap, opts)
    if not (section and section.Box) then
      return nil
    end
    local textStr = tostring(text or "")
    local label = Build.Label()
    label.LayoutOrder = nextSectionOrder(section)
    label.Text = textStr
    label.Size = UDim2.new(1, 0, 0, 20)
    if opts then
      if opts.Color then label.TextColor3 = opts.Color
      elseif opts.Muted then label.TextColor3 = T.TextSecondary
      elseif opts.Accent then label.TextColor3 = T.Accent end
      if opts.Size then label.TextSize = math.max(11, math.floor(opts.Size + 0.5)) end
      if opts.FontRole then
        T.ApplyFont(label, opts.FontRole)
      elseif opts.Font then
        if opts.Font == T.Fonts.Title then T.ApplyFont(label, "Title")
        elseif opts.Font == T.Fonts.Heading then T.ApplyFont(label, "Heading")
        elseif opts.Font == T.Fonts.Mono then T.ApplyFont(label, "Mono")
        else
          pcall(function() label.Font = opts.Font end)
          if type(Font) == "table" or type(Font) == "userdata" then
            pcall(function() label.FontFace = Font.fromEnum(opts.Font) end)
          end
        end
      end
      if opts.RichText then label.RichText = true end
      if opts.Align then label.TextXAlignment = opts.Align end
    end
    if wrap then
      local list = wrappedLabels[section]
      if type(list) ~= "table" then
        list = list and { list } or {}
        wrappedLabels[section] = list
      end
      table.insert(list, label)
      label.AutomaticSize = Enum.AutomaticSize.Y
      label.TextWrapped = true
      local curW = (_R[89] and _R[89].X) or 860
      local railW = Atlas.UI._railWidth or 186
      local colW = isDesktop and ((curW - railW - 44) * 0.5) or (curW - railW - 36)
      local maxW = math.max(120, math.floor(colW - 28))
      local okSz, sz = pcall(function()
        return Atlas.Services.TextService:GetTextSize(textStr, label.TextSize, label.Font, Vector2.new(maxW, 140))
      end)
      label.Size = UDim2.new(1, 0, 0, math.max(20, (okSz and sz and sz.Y + 4) or 20))
    end
    label.Parent = section.Box
    return label
  end

  Atlas.UI.AddButton = function(text, section, cb, opts)
    if not (section and section.Box) then
      return nil
    end
    local labelStr = tostring(text or "")
    local button, stroke = Build.Button()
    button.LayoutOrder = nextSectionOrder(section)
    button.Text = labelStr
    local variant = opts and opts.Variant or "secondary"

    if opts and opts.Width then
      button.Size = UDim2.fromOffset(opts.Width, 36)
    else
      button.Size = UDim2.new(1, 0, 0, 36)
    end

    local function getButtonColors()
      if variant == "primary" then
        return T.Accent, T.AccentSoft, T.AccentDark, T.TextOnAccent, T.AccentSoft
      elseif variant == "danger" then
        return T.DangerSoft, Color3.fromRGB(74, 28, 38), Color3.fromRGB(44, 16, 22), T.Danger, T.Danger
      elseif variant == "ghost" then
        return T.BgCard, T.BgSurface, T.BgInput, T.TextSecondary, T.Border
      end
      return T.BgSurface, T.BgHover, T.BgInput, T.TextPrimary, T.Border
    end

    local btnPadL = (opts and opts.Icon) and ((variant == "secondary") and 34 or 32) or 12
    local btnPadR = (opts and tonumber(opts.RightPad)) or ((opts and opts.Icon) and 14 or 12)
    local bPad = Instance.new("UIPadding")
    bPad.Name = "BtnPadding"
    bPad.PaddingLeft = UDim.new(0, btnPadL)
    bPad.PaddingRight = UDim.new(0, btnPadR)
    bPad.Parent = button

    local idleBg, _, _, idleText, idleStroke = getButtonColors()
    if variant == "primary" then
      table.insert(Atlas.UI.Elements.uicolor, { button, T.Accent })
      table.insert(Atlas.UI.Elements.uicolor, { button, T.TextOnAccent, role = "textOnAccent", prop = "TextColor3" })
      if stroke then
        table.insert(Atlas.UI.Elements.uicolor, { stroke, T.Accent, role = "stroke" })
      end
      T.ApplyGradient(button, Color3.fromRGB(255, 255, 255), Color3.fromRGB(234, 234, 234), 90)
    elseif variant == "ghost" then
      T.BindRole(button, "BackgroundColor3", "BgCard")
      if stroke then T.BindRole(stroke, "Color", "Border") end
    elseif variant ~= "danger" then
      T.BindRole(button, "BackgroundColor3", "BgSurface")
      if stroke then T.BindRole(stroke, "Color", "Border") end
      T.ApplyGradient(button, Color3.fromRGB(255, 255, 255), Color3.fromRGB(238, 238, 238), 90)
      local accentEdge = Instance.new("Frame")
      accentEdge.Name = "AccentEdge"
      accentEdge.BackgroundColor3 = T.Accent
      accentEdge.BorderSizePixel = 0
      accentEdge.Position = UDim2.fromOffset(5 - btnPadL, 6)
      accentEdge.Size = UDim2.new(0, 3, 1, -12)
      T.ApplyCorner(accentEdge, 2)
      accentEdge.Parent = button
      table.insert(Atlas.UI.Elements.uicolor, { accentEdge, T.Accent })
    end

    local btnIcoRef = nil

    if opts and opts.Icon then
      local btnIcoCol = (variant == "primary") and T.TextOnAccent or ((variant == "danger") and T.Danger or T.Accent)
      local icoX = (variant == "secondary") and (14 - btnPadL) or (12 - btnPadL)
      local bIco = Icons.Create(button, opts.Icon, 14, btnIcoCol, {
        Name = "BtnIcon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, icoX, 0.5, 0),
        ZIndex = 2,
      })
      btnIcoRef = bIco
      if variant == "primary" then
        table.insert(Atlas.UI.Elements.uicolor, { bIco, T.TextOnAccent, role = "textOnAccent", prop = "ImageColor3" })
      elseif variant == "secondary" or variant == "ghost" then
        table.insert(Atlas.UI.Elements.uicolor, { bIco, T.Accent, prop = "ImageColor3" })
      end
    end

    button.BackgroundColor3 = idleBg
    button.TextColor3 = idleText
    if stroke then
      stroke.Color = idleStroke
      stroke.Transparency = (variant == "secondary") and 0.22 or 0.3
    end

    local isHovered = false
    button.MouseEnter:Connect(function()
      if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
      isHovered = true
      local _, hvBg = getButtonColors()
      T.Tween(button, FAST_TWEEN, { BackgroundColor3 = hvBg })
      if stroke and variant == "secondary" then
        T.Tween(stroke, FAST_TWEEN, { Color = T.BorderActive, Transparency = 0.28 })
      elseif stroke and variant == "ghost" then
        T.Tween(stroke, FAST_TWEEN, { Color = T.BorderActive, Transparency = 0.32 })
      end
    end)
    button.MouseLeave:Connect(function()
      isHovered = false
      local idBg = getButtonColors()
      T.Tween(button, FAST_TWEEN, { BackgroundColor3 = idBg })
      if stroke and (variant == "secondary" or variant == "ghost") then
        T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Transparency = 0.22 })
      end
    end)
    -- Zero-jitter tactile press (avoids UIScale on UIListLayout child which shifts sibling controls!)
    button.MouseButton1Down:Connect(function()
      local _, _, prBg = getButtonColors()
      button.BackgroundColor3 = prBg
      if stroke then
        stroke.Color = (variant == "danger") and T.Danger or T.BorderActive
        stroke.Transparency = 0.05
      end
      if btnIcoRef then
        btnIcoRef.Position = UDim2.new(0, btnIcoRef.Position.X.Offset, 0.5, 1)
      end
    end)
    button.MouseButton1Up:Connect(function()
      local idBg, hvBg, _, _, idStroke = getButtonColors()
      T.Tween(button, FAST_TWEEN, { BackgroundColor3 = isHovered and hvBg or idBg })
      if stroke then
        T.Tween(stroke, FAST_TWEEN, { Color = isHovered and ((variant == "danger") and T.Danger or T.BorderActive) or idStroke, Transparency = isHovered and 0.28 or 0.22 })
      end
      if btnIcoRef then
        btnIcoRef.Position = UDim2.new(0, btnIcoRef.Position.X.Offset, 0.5, 0)
      end
    end)
    button.MouseButton1Click:Connect(function()
      if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then
        local idBg, _, _, _, idStroke = getButtonColors()
        button.BackgroundColor3 = idBg
        if stroke then stroke.Color = idStroke; stroke.Transparency = 0.22 end
      end
      if type(cb) == "function" then
        cb()
      end
    end)

    button.Parent = section.Box
    return button
  end

  -- Shared Studio v3 Floating Tooltip Popover (hover on Desktop, tap-to-toggle on Mobile; zero Console/Webhook spam)
  local studioTipFrame, studioTipTitle, studioTipBody, studioTipAnchor, studioTipHideToken = nil, nil, nil, nil, 0
  local function hideStudioTooltip()
    studioTipHideToken = studioTipHideToken + 1
    studioTipAnchor = nil
    if studioTipFrame then
      studioTipFrame.Visible = false
      studioTipFrame.Parent = nil
    end
  end
  local function showStudioTooltip(anchorInst, titleStr, bodyStr)
    if not (Atlas.UI and Atlas.UI.ScreenGui and anchorInst) then return end
    studioTipHideToken = studioTipHideToken + 1
    if not studioTipFrame then
      local f = Instance.new("Frame")
      f.Name = "AtlasTooltip"
      f.BackgroundColor3 = T.BgCard
      f.BackgroundTransparency = 0.02
      f.BorderSizePixel = 0
      f.AutomaticSize = Enum.AutomaticSize.Y
      f.ZIndex = 150
      T.ApplyCorner(f, 8)
      T.ApplyRimStroke(f, nil, nil, 1, 0.18, 135)
      T.BindRole(f, "BackgroundColor3", "BgCard")
      local pad = Instance.new("UIPadding")
      pad.PaddingTop = UDim.new(0, 8)
      pad.PaddingBottom = UDim.new(0, 8)
      pad.PaddingLeft = UDim.new(0, 10)
      pad.PaddingRight = UDim.new(0, 10)
      pad.Parent = f
      local lay = Instance.new("UIListLayout")
      lay.SortOrder = Enum.SortOrder.LayoutOrder
      lay.Padding = UDim.new(0, 3)
      lay.Parent = f

      local tLbl = Instance.new("TextLabel")
      tLbl.Name = "TipTitle"
      tLbl.BackgroundTransparency = 1
      tLbl.LayoutOrder = 1
      T.ApplyFont(tLbl, "Heading")
      tLbl.TextColor3 = T.TextPrimary
      tLbl.TextSize = 12
      tLbl.TextXAlignment = Enum.TextXAlignment.Left
      tLbl.TextTruncate = Enum.TextTruncate.AtEnd
      tLbl.Size = UDim2.new(1, 0, 0, 16)
      tLbl.ZIndex = 151
      tLbl.Parent = f

      local bLbl = Instance.new("TextLabel")
      bLbl.Name = "TipBody"
      bLbl.BackgroundTransparency = 1
      bLbl.LayoutOrder = 2
      T.ApplyFont(bLbl, "Body")
      bLbl.TextColor3 = T.TextSecondary
      bLbl.TextSize = 12
      bLbl.TextWrapped = true
      bLbl.TextXAlignment = Enum.TextXAlignment.Left
      bLbl.TextYAlignment = Enum.TextYAlignment.Top
      bLbl.AutomaticSize = Enum.AutomaticSize.Y
      bLbl.Size = UDim2.new(1, 0, 0, 0)
      bLbl.ZIndex = 151
      bLbl.Parent = f

      studioTipFrame, studioTipTitle, studioTipBody = f, tLbl, bLbl
    end
    studioTipAnchor = anchorInst
    studioTipFrame.BackgroundColor3 = T.BgCard
    studioTipTitle.Text = tostring(titleStr or "Info")
    studioTipBody.Text = tostring(bodyStr or "")
    local vp = getViewportSize()
    local tipW = math.clamp(math.min(268, math.floor(vp.X - 24)), 180, 268)
    studioTipFrame.Size = UDim2.fromOffset(tipW, 0)

    local ins = Vector2.new(0, 0)
    pcall(function()
      local sg = Atlas.UI.ScreenGui
      local ignoreIns = sg and (sg.IgnoreGuiInset == true or (Enum and Enum.ScreenInsets and sg.ScreenInsets == Enum.ScreenInsets.None))
      if ignoreIns then
        local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
        if gs and type(gs.GetGuiInset) == "function" then
          local okI, topL = pcall(gs.GetGuiInset, gs)
          if okI and topL then ins = topL end
        end
      end
    end)
    local safeTop = (T.GetSafeTopInset and T.GetSafeTopInset()) or 0
    local ap = anchorInst.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local as = anchorInst.AbsoluteSize or Vector2.new(20, 20)
    local cx = math.clamp(math.floor(ap.X + as.X * 0.5 + ins.X), math.floor(tipW * 0.5) + 8, math.max(math.floor(tipW * 0.5) + 8, math.floor(vp.X - tipW * 0.5 - 8)))
    local topY = math.floor(ap.Y + ins.Y - 8)
    if topY < safeTop + 68 then
      studioTipFrame.AnchorPoint = Vector2.new(0.5, 0)
      studioTipFrame.Position = UDim2.fromOffset(cx, math.floor(ap.Y + as.Y + ins.Y + 8))
    else
      studioTipFrame.AnchorPoint = Vector2.new(0.5, 1)
      studioTipFrame.Position = UDim2.fromOffset(cx, topY)
    end
    studioTipFrame.Visible = true
    studioTipFrame.Parent = Atlas.UI.ScreenGui
  end
  Atlas.UI.ShowTooltip = showStudioTooltip
  Atlas.UI.HideTooltip = hideStudioTooltip

  Atlas.UI.AddToggle = function(text, section, cb, tbl, key, opts, skipColor)
    if not (section and section.Box) then
      return nil
    end
    local labelStr = tostring(text or "")
    local obj = {}
    local row, track, knob, titleLbl, hitbox, trackStroke, checkMark = Build.Toggle()
    row.LayoutOrder = nextSectionOrder(section)
    titleLbl.Text = labelStr
    row.Parent = section.Box

    local leftOffset = 6
    local rightReserve = 56
    if opts then
      if opts.Icon then
        local ico = Instance.new("ImageLabel")
        ico.Name = "SubIcon"
        ico.BackgroundTransparency = 1
        ico.Image = Icons.Get(opts.Icon, opts.Icon)
        ico.ImageColor3 = opts.IconColor or T.TextSecondary
        ico.Position = UDim2.fromOffset(6, 10)
        ico.Size = UDim2.fromOffset(16, 16)
        ico.Parent = row
        leftOffset = 28
      end
      if opts.Tooltip then
        local tipHit = isDesktop and 20 or 28
        local tipBtn = Instance.new("TextButton")
        tipBtn.Name = "TooltipBtn"
        tipBtn.AutoButtonColor = false
        tipBtn.BackgroundTransparency = 1
        tipBtn.BorderSizePixel = 0
        T.ApplyFont(tipBtn, "Body")
        tipBtn.Text = ""
        tipBtn.AnchorPoint = Vector2.new(1, 0.5)
        tipBtn.Position = UDim2.new(1, isDesktop and -54 or -52, 0.5, 0)
        tipBtn.Size = UDim2.fromOffset(tipHit, tipHit)
        tipBtn.ZIndex = 4

        local tipRing = Instance.new("Frame")
        tipRing.Name = "Ring"
        tipRing.BackgroundColor3 = T.BgInput
        tipRing.BorderSizePixel = 0
        tipRing.AnchorPoint = Vector2.new(0.5, 0.5)
        tipRing.Position = UDim2.fromScale(0.5, 0.5)
        tipRing.Size = UDim2.fromOffset(20, 20)
        tipRing.ZIndex = 4
        T.ApplyCorner(tipRing, 10)
        local tipStroke = T.ApplyStroke(tipRing, T.Border, 1, 0.3)
        T.BindRole(tipRing, "BackgroundColor3", "BgInput")
        if tipStroke then T.BindRole(tipStroke, "Color", "Border") end
        tipRing.Parent = tipBtn

        local tipIco = Icons.Create(tipRing, "info", 12, T.TextSecondary, {
          AnchorPoint = Vector2.new(0.5, 0.5),
          Position = UDim2.fromScale(0.5, 0.5),
          ZIndex = 5,
        })
        tipBtn.Parent = row
        pcall(function()
          tipBtn.MouseEnter:Connect(function()
            if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
            T.Tween(tipRing, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
            if tipIco then tipIco.ImageColor3 = T.Accent end
            if tipStroke then tipStroke.Color = T.BorderActive; tipStroke.Transparency = 0.1 end
            showStudioTooltip(tipBtn, labelStr, opts.Tooltip)
          end)
          tipBtn.MouseLeave:Connect(function()
            T.Tween(tipRing, FAST_TWEEN, { BackgroundColor3 = T.BgInput })
            if tipIco then tipIco.ImageColor3 = T.TextSecondary end
            if tipStroke then tipStroke.Color = T.Border; tipStroke.Transparency = 0.3 end
            if studioTipAnchor == tipBtn then
              hideStudioTooltip()
            end
          end)
        end)
        tipBtn.MouseButton1Click:Connect(function()
          if studioTipAnchor == tipBtn and studioTipFrame and studioTipFrame.Visible then
            hideStudioTooltip()
          else
            showStudioTooltip(tipBtn, labelStr, opts.Tooltip)
            local myTok = studioTipHideToken
            if type(task) == "table" and type(task.delay) == "function" then
              task.delay(4.5, function()
                if studioTipHideToken == myTok and studioTipAnchor == tipBtn then
                  hideStudioTooltip()
                end
              end)
            end
          end
        end)
        rightReserve = isDesktop and 80 or 84
      end
    end

    titleLbl.Position = UDim2.fromOffset(leftOffset, 0)
    titleLbl.Size = UDim2.new(1, -(leftOffset + rightReserve), 1, 0)
    hitbox.Size = UDim2.new(1, -rightReserve, 1, 0)

    row.MouseEnter:Connect(function()
      if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
      T.Tween(row, FAST_TWEEN, { BackgroundTransparency = 0.55 })
    end)
    row.MouseLeave:Connect(function()
      T.Tween(row, FAST_TWEEN, { BackgroundTransparency = 1 })
    end)

    local function onToggleClick()
      Atlas.UI.Controls.ToggleSwitch(obj)
    end
    track.MouseButton1Click:Connect(onToggleClick)
    hitbox.MouseButton1Click:Connect(onToggleClick)

    obj.Callback = cb
    obj.Value1 = tbl
    obj.Value2 = key
    obj.Options = opts
    obj.Toggled = false
    obj.Instance = row
    obj.TextButton = track
    obj.Knob = knob
    obj.TrackStroke = trackStroke
    obj.CheckMark = checkMark
    obj.Title = titleLbl
    obj.Text = labelStr

    T.BindRole(track, "BackgroundColor3", "BgInput", obj)
    if trackStroke then T.BindRole(trackStroke, "Color", "Border", obj) end

    if not skipColor and not (opts and opts.Danger) and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { track, T.Accent, toggleObj = obj })
      if trackStroke then
        table.insert(Atlas.UI.Elements.uicolor, { trackStroke, T.Accent, role = "stroke", toggleObj = obj })
      end
      if checkMark then
        table.insert(Atlas.UI.Elements.uicolor, { checkMark, T.TextOnAccent, role = "textOnAccent", prop = "ImageColor3" })
      end
    end
    return obj
  end

  local function applyToggleVisuals(obj, isOn)
    local track = obj.TextButton
    local knob = obj.Knob
    local titleLbl = obj.Title
    local stroke = obj.TrackStroke
    local checkMark = obj.CheckMark
    local isDanger = (obj.Options and obj.Options.Danger == true)
    local activeCol = isDanger and T.Danger or T.Accent

    if track then
      if not isOn then
        pcall(function()
          if track.Text ~= nil and track.Text ~= "" then
            track.Text = ""
          end
        end)
      end
      T.Tween(track, FAST_TWEEN, {
        BackgroundColor3 = isOn and activeCol or T.BgInput,
      })
    end
    if checkMark then
      checkMark.Visible = (isOn == true)
      checkMark.ImageColor3 = isDanger and Color3.fromRGB(12, 15, 22) or T.TextOnAccent
    end
    if knob then
      local targetPos = isOn and UDim2.new(0, 32, 0.5, 0) or UDim2.new(0, 12, 0.5, 0)
      local targetBg = isOn and Color3.fromRGB(255, 255, 255) or T.TextSecondary
      if Atlas.State and Atlas.State.SuppressConfigSave then
        knob.Position = targetPos
        knob.Size = UDim2.fromOffset(18, 18)
        knob.BackgroundColor3 = targetBg
      else
        if type(knob) == "userdata" then
          knob.Size = UDim2.fromOffset(21, 16)
        end
        T.Tween(knob, SPRING_TWEEN, {
          Position = targetPos,
          Size = UDim2.fromOffset(18, 18),
          BackgroundColor3 = targetBg,
        })
      end
    end
    if stroke then
      T.Tween(stroke, FAST_TWEEN, {
        Color = isOn and activeCol or T.Border,
        Transparency = isOn and 0.08 or 0.22,
      })
    end
    if titleLbl then
      titleLbl.TextColor3 = isOn and T.TextPrimary or T.TextSecondary
    end
  end

  Atlas.UI.Controls.ToggleSwitch = function(obj, forcedState, skipCallback)
    if not obj then
      return
    end
    if forcedState ~= nil then
      obj.Toggled = not forcedState
    end
    local opts = obj.Options
    local tbl = obj.Value1
    if not obj.Toggled and opts then
      local blockedMsg = nil
      if opts.Tween and not (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement ~= "Walk") then
        blockedMsg = "Tween must be enabled in config tab"
      elseif opts.FaceFires and not (Atlas.Config and Atlas.Config.face and Atlas.Config.face.fires) then
        blockedMsg = "Face fires must be enabled"
      elseif opts.Cannon and not (Atlas.Config and Atlas.Config.vars and (Atlas.Config.vars.movement ~= "Walk" or Atlas.Config.vars.cannon)) then
        blockedMsg = "You must enable the red cannon"
      elseif opts.Bee and not (Atlas.Config and Atlas.Config.hive and type(Atlas.Config.hive.bee) == "table" and next(Atlas.Config.hive.bee) ~= nil) then
        blockedMsg = "No bee selected"
      elseif opts.Group and not (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.group == true) then
        local inGroup = false
        local grps = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Groups")
        if type(grps) == "table" then
          for gk, gv in pairs(grps) do
            if gv == 3982592 or ((gk == 3982592 or gk == "3982592") and gv) then
              inGroup = true
              break
            end
          end
        end
        if not inGroup then
          blockedMsg = "You must join the bss group"
        end
      end
      if blockedMsg then
        applyToggleVisuals(obj, false)
        Atlas.UI.Notify(obj.Text, blockedMsg, "warning")
        if tbl and obj.Value2 ~= nil then
          tbl[obj.Value2] = false
          Atlas.Utils.SaveConfig()
        end
        return
      end
    end

    local newState = not obj.Toggled
    obj.Toggled = newState
    applyToggleVisuals(obj, newState)

    if Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything == obj then
      if Atlas.UI.SetStatusPill then
        Atlas.UI.SetStatusPill(newState and "STOPPED" or "ACTIVE")
      end
      if type(Atlas.UI.Elements.home.updateMasterStatus) == "function" then
        pcall(Atlas.UI.Elements.home.updateMasterStatus, newState == true)
      end
    end

    if tbl and obj.Value2 ~= nil then
      tbl[obj.Value2] = newState
      Atlas.Utils.SaveConfig()
    end
    if not skipCallback and type(obj.Callback) == "function" then
      obj.Callback(newState)
    end
  end

  Atlas.UI.AddTextBox = function(placeholder, _legacyKey, section, cb, tbl, key, opts)
    if not (section and section.Box) then
      return nil
    end
    local container, tb, stroke = Build.TextBox()
    container.LayoutOrder = nextSectionOrder(section)
    if opts and opts.Size and opts.Size < 180 then
      container.Size = UDim2.fromOffset(opts.Size, 36)
    else
      container.Size = UDim2.new(1, 0, 0, 36)
    end
    tb.PlaceholderText = tostring(placeholder or "")
    local capReserve = 0
    if opts and type(opts.Caption) == "string" and opts.Caption ~= "" then
      local capW = math.clamp(#opts.Caption * 7 + 14, 48, 92)
      capReserve = capW + 6
      local cap = Instance.new("TextLabel")
      cap.Name = "FieldCaption"
      cap.BackgroundColor3 = T.BgSubCard
      cap.BorderSizePixel = 0
      T.ApplyFont(cap, "Heading")
      cap.Text = string.upper(opts.Caption)
      cap.TextColor3 = T.TextMuted
      cap.TextSize = 11
      cap.TextXAlignment = Enum.TextXAlignment.Center
      cap.TextTruncate = Enum.TextTruncate.AtEnd
      cap.AnchorPoint = Vector2.new(1, 0.5)
      cap.Position = UDim2.new(1, -6, 0.5, 0)
      cap.Size = UDim2.fromOffset(capW, 22)
      T.ApplyCorner(cap, 5)
      T.BindRole(cap, "BackgroundColor3", "BgSubCard")
      cap.Parent = container
      tb.Size = UDim2.new(1, -(24 + capReserve), 1, 0)
    end
    container.Parent = section.Box

    local isFocused = false
    pcall(function()
      container.MouseEnter:Connect(function()
        if not isFocused and stroke then
          T.Tween(stroke, FAST_TWEEN, { Color = T.BorderActive, Transparency = 0.45 })
        end
      end)
      container.MouseLeave:Connect(function()
        if not isFocused and stroke then
          T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Transparency = 0.22 })
        end
      end)
    end)

    tb.Focused:Connect(function()
      isFocused = true
      if stroke then
        T.Tween(stroke, FAST_TWEEN, { Color = T.BorderActive, Thickness = 1.3, Transparency = 0 })
      end
    end)
    tb.FocusLost:Connect(function()
      isFocused = false
      if stroke then
        T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Thickness = 1, Transparency = 0.22 })
      end
      if opts and opts.Number then
        local num = tonumber(tb.Text)
        if num and num == num and math.abs(num) ~= math.huge then
          if tbl and key ~= nil then
            tbl[key] = num
            Atlas.Utils.SaveConfig()
          end
          if type(cb) == "function" then
            cb(num)
          end
          if opts.Clear then
            tb.Text = ""
          end
        else
          tb.Text = ""
          if tbl and key ~= nil then
            tbl[key] = false
            Atlas.Utils.SaveConfig()
          end
          if type(cb) == "function" then
            cb(nil)
          end
        end
      else
        if tbl and key ~= nil then
          tbl[key] = tb.Text
          Atlas.Utils.SaveConfig()
        end
        if type(cb) == "function" then
          cb(tb.Text)
        end
        if opts and opts.Clear then
          tb.Text = ""
        end
      end
    end)

    return {
      Instance = tb,
      Container = container,
      Stroke = stroke,
      Callback = cb,
      Number = opts and opts.Number or nil,
      Clear = opts and opts.Clear or nil,
    }
  end

  Atlas.UI.Controls.SetTextBox = function(obj, val)
    if not (obj and obj.Instance) then
      return
    end
    if not val then
      val = ""
    end
    if obj.Number then
      local num = tonumber(val)
      if num and num == num and math.abs(num) ~= math.huge then
        if not obj.Clear then
          obj.Instance.Text = tostring(val)
        end
        if type(obj.Callback) == "function" then
          obj.Callback(num)
        end
      else
        obj.Instance.Text = ""
        if type(obj.Callback) == "function" then
          obj.Callback(nil)
        end
      end
    else
      local s = tostring(val)
      if not obj.Clear then
        obj.Instance.Text = s
      end
      if type(obj.Callback) == "function" then
        obj.Callback(s)
      end
    end
  end

  Atlas.UI.AddKeybind = function(title, section, defaultKey, onChanged, tbl, key, opts)
    if not (section and section.Box) then
      return nil
    end
    local row = Instance.new("Frame")
    row.Name = (opts and opts.Name) or "KeybindRow"
    row.LayoutOrder = (opts and opts.LayoutOrder) or nextSectionOrder(section)
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 36)
    row.Parent = section.Box

    local keyBtnW = isDesktop and 136 or 92
    local lbl = Instance.new("TextLabel")
    lbl.Name = "Title"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Medium")
    lbl.Text = tostring(title or "Keybind")
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.Control
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(6, 0)
    lbl.Size = UDim2.new(1, -(keyBtnW + 10), 1, 0)
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Name = (opts and opts.ButtonName) or "KeybindButton"
    btn.AutoButtonColor = false
    btn.BackgroundColor3 = T.BgInput
    btn.BorderSizePixel = 0
    T.ApplyFont(btn, "Mono")
    btn.TextColor3 = T.AccentSoft
    btn.TextSize = 12
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, 0, 0.5, 0)
    btn.Size = UDim2.fromOffset(keyBtnW, 28)
    T.ApplyCorner(btn, 7)
    local stroke = T.ApplyStroke(btn, T.Border, 1, 0.22)
    T.BindRole(btn, "BackgroundColor3", "BgInput")
    T.BindRole(stroke, "Color", "Border")
    if Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { btn, T.AccentSoft, role = "soft", prop = "TextColor3" })
    end
    btn.Parent = row
    pcall(function()
      btn.MouseEnter:Connect(function()
        if not (Atlas.State and Atlas.State.CapturingMenuKey) then
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
          if stroke then stroke.Color = T.BorderActive; stroke.Transparency = 0.3 end
        end
      end)
      btn.MouseLeave:Connect(function()
        if not (Atlas.State and Atlas.State.CapturingMenuKey) then
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgInput })
          if stroke then stroke.Color = T.Border; stroke.Transparency = 0.22 end
        end
      end)
    end)

    local captureConn = nil
    local function stopCapture()
      if Atlas.State then
        Atlas.State.CapturingMenuKey = false
      end
      if captureConn then
        pcall(function() captureConn:Disconnect() end)
        captureConn = nil
      end
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
        pcall(function() Atlas.ConnectionManager:Cancel("menukey_capture") end)
      end
      if stroke then
        stroke.Color = T.Border
        stroke.Transparency = 0.2
      end
      btn.TextColor3 = T.AccentSoft
    end

    local currentKey = tostring(defaultKey or "RightControl")
    local function setKey(keyName)
      local clean = (type(keyName) == "string" and keyName ~= "") and keyName or "RightControl"
      currentKey = clean
      btn.Text = "[ " .. clean .. " ]"
    end
    setKey(currentKey)

    if btn.Destroying then
      pcall(function()
        btn.Destroying:Connect(stopCapture)
      end)
    end
    if mainFrame and type(mainFrame.GetPropertyChangedSignal) == "function" then
      pcall(function()
        mainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
          if not mainFrame.Visible and captureConn then
            stopCapture()
            setKey((tbl and key ~= nil and tbl[key]) or currentKey)
          end
        end)
      end)
    end

    btn.MouseButton1Click:Connect(function()
      stopCapture()
      if Atlas.State then
        Atlas.State.CapturingMenuKey = true
      end
      btn.Text = "[ Press any key... ]"
      btn.TextColor3 = T.Accent
      if stroke then
        stroke.Color = T.BorderActive
        stroke.Transparency = 0
      end
      captureConn = Atlas.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not input then return end
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.MouseButton2 or ut == Enum.UserInputType.Touch then
          stopCapture()
          setKey((tbl and key ~= nil and tbl[key]) or currentKey)
          return
        end
        if ut ~= Enum.UserInputType.Keyboard then
          return
        end
        local kc = input.KeyCode
        if not kc or kc == Enum.KeyCode.Unknown then
          return
        end
        if gameProcessed and kc ~= Enum.KeyCode.Escape then
          return
        end
        stopCapture()
        if kc == Enum.KeyCode.Escape then
          setKey((tbl and key ~= nil and tbl[key]) or currentKey)
          return
        end
        local kName = kc.Name
        if tbl and key ~= nil then
          tbl[key] = kName
          if Atlas.Utils and Atlas.Utils.SaveConfig then
            Atlas.Utils.SaveConfig()
          end
        end
        setKey(kName)
        if type(onChanged) == "function" then
          onChanged(kName)
        end
      end)
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
        Atlas.ConnectionManager:Add("menukey_capture", captureConn)
      end
    end)

    return {
      Row = row,
      Instance = row,
      Button = btn,
      SetKey = setKey,
    }
  end

  -- --------------------------------------------------------------------------
  -- 6. Modern Dropdown & Multi-Select (Zero Space-Padding, UIPadding + In-Drawer Search)
  -- --------------------------------------------------------------------------
  local DD_ITEM_STEP = 33
  local DD_SEARCH_HEIGHT = 38
  local DD_MAX_DRAWER_H = 224

  local function formatDropdownItem(entry, keyName, isChecked, isMulti)
    local label = tostring(keyName)
    if isMulti then
      local badge = entry[4]
      if badge then badge.Visible = (isChecked == true) end
      if entry[1] then
        entry[1].TextColor3 = isChecked and T.TextPrimary or T.TextSecondary
        entry[1].BackgroundColor3 = isChecked and T.AccentDim or T.BgHover
        entry[1].BackgroundTransparency = isChecked and 0.45 or 1
      end
    end
    return label
  end

  local function computeDropdownDrawerHeight(dd)
    local count = dd.ItemCount or 0
    if count <= 0 then
      return 0, false, 0
    end
    local hasSearch = (count >= 8)
    local listH = count * DD_ITEM_STEP + 10
    local total = listH + (hasSearch and DD_SEARCH_HEIGHT or 0)
    return math.min(total, DD_MAX_DRAWER_H), hasSearch, listH
  end

  local function updateDropdownLayout(dd)
    if not dd or not dd.Box then
      return
    end
    local hasSearch = ((dd.ItemCount or 0) >= 8)
    if dd.SearchRow then
      dd.SearchRow.Visible = hasSearch
    end
    if dd.Objects then
      if hasSearch then
        dd.Objects.Position = UDim2.new(0, 4, 0, 40)
        dd.Objects.Size = UDim2.new(1, -8, 1, -44)
      else
        dd.Objects.Position = UDim2.new(0, 4, 0, 4)
        dd.Objects.Size = UDim2.new(1, -8, 1, -8)
      end
    end
  end

  local function updateMultiBadge(dd)
    if not (dd and dd.CountBadge and dd.Options and dd.Options.Multiple) then
      return
    end
    local selectedCount = 0
    local isBl = dd.Options.Blacklist == true
    for _, entry in pairs(dd.Items or {}) do
      local checked = entry[2] == true
      if (isBl and not checked) or (not isBl and checked) then
        selectedCount = selectedCount + 1
      end
    end
    if selectedCount > 0 then
      dd.CountBadge.Text = tostring(selectedCount)
      dd.CountBadge.Visible = true
    else
      dd.CountBadge.Visible = false
    end
  end

  Atlas.UI.AddDropdown = function(title, section, items, sortKeys, cb, tbl, key, opts)
    if not (section and section.Box) then
      return nil
    end
    local labelStr = tostring(title or "")
    local dd = {}
    local dropdown, trigger, triggerStroke, chev, drawer, searchRow, searchTb, listScroll = Build.Dropdown()
    dropdown.LayoutOrder = nextSectionOrder(section)
    local isCompactWidth = (opts and opts.Width and opts.Width < 180)
    if isCompactWidth then
      dropdown.Size = UDim2.fromOffset(opts.Width, 36)
    else
      dropdown.Size = UDim2.new(1, 0, 0, 36)
    end

    trigger.Text = labelStr
    dropdown.Parent = section.Box

    local countBadge = nil
    if opts and opts.Multiple then
      local tPad = findChild(trigger, "TriggerPadding", "UIPadding")
      if tPad then tPad.PaddingRight = UDim.new(0, 66) end
      countBadge = Instance.new("TextLabel")
      countBadge.Name = "CountBadge"
      countBadge.BackgroundColor3 = T.AccentDim
      countBadge.BorderSizePixel = 0
      T.ApplyFont(countBadge, "Mono")
      countBadge.Text = "0"
      countBadge.TextColor3 = T.Accent
      countBadge.TextSize = 11
      countBadge.AnchorPoint = Vector2.new(1, 0.5)
      countBadge.Position = UDim2.new(1, -34, 0, 18)
      countBadge.Size = UDim2.fromOffset(26, 18)
      countBadge.Visible = false
      countBadge.ZIndex = 3
      T.ApplyCorner(countBadge, 5)
      countBadge.Parent = dropdown
      if Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { countBadge, T.AccentDim, role = "dim" })
        table.insert(Atlas.UI.Elements.uicolor, { countBadge, T.Accent, prop = "TextColor3" })
      end
    end

    trigger.MouseEnter:Connect(function()
      if triggerStroke then
        T.Tween(triggerStroke, FAST_TWEEN, { Color = T.BorderActive, Transparency = 0.3 })
      end
    end)
    trigger.MouseLeave:Connect(function()
      if triggerStroke and not dd.Open then
        T.Tween(triggerStroke, FAST_TWEEN, { Color = T.Border, Transparency = 0.22 })
      end
    end)

    searchTb.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then return end
      local q = string.lower(tostring(searchTb.Text or ""))
      local visCount = 0
      for k, entry in pairs(dd.Items or {}) do
        if entry and entry[1] then
          local show = (q == "") or (string.find(string.lower(tostring(k)), q, 1, true) ~= nil)
          entry[1].Visible = show
          if show then visCount = visCount + 1 end
        end
      end
      if dd.Objects and dd.Open then
        dd.Objects.CanvasSize = UDim2.new(0, 0, 0, visCount * DD_ITEM_STEP + 10)
        dd.Objects.CanvasPosition = Vector2.new(0, 0)
      end
    end)

    trigger.MouseButton1Click:Connect(function()
      if (dd.ItemCount or 0) > 0 then
        Atlas.UI.Controls.ToggleDropdown(dd, section, not dd.Open)
      end
    end)

    dd.Options = opts
    dd.Section = section
    dd.Callback = cb
    dd.Value1 = tbl
    dd.Value2 = key
    dd.ItemCount = 0
    dd.Items = {}
    dd.Open = false
    dd.Instance = dropdown
    dd.Indicator = chev
    dd.Box = drawer
    dd.Objects = listScroll
    dd.Button = trigger
    dd.Text = labelStr
    dd.SearchRow = searchRow
    dd.SearchInput = searchTb
    dd.TriggerStroke = triggerStroke
    dd.CountBadge = countBadge
    dd._isCompactWidth = isCompactWidth

    if opts and opts.Start then
      Atlas.UI.Controls.AddDropdownItem(dd, section, opts.Start)
    end
    if items == "Players" then
      for _, plr in ipairs(Atlas.Services.Players:GetPlayers()) do
        if plr ~= Atlas.Player.LocalPlayer and plr.Name then
          Atlas.UI.Controls.AddDropdownItem(dd, section, plr.Name)
        end
      end
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerAdded:Connect(function(plr)
        if plr and plr.Name then
          Atlas.UI.Controls.AddDropdownItem(dd, section, plr.Name)
        end
      end))
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerRemoving:Connect(function(plr)
        if plr and plr.Name then
          Atlas.UI.Controls.RemoveDropdownItem(dd, plr.Name)
        end
      end))
    elseif type(items) == "table" then
      local list = items
      if sortKeys then
        list = {}
        for k in pairs(items) do
          table.insert(list, k)
        end
        table.sort(list)
      end
      for _, val in ipairs(list) do
        Atlas.UI.Controls.AddDropdownItem(dd, section, val)
      end
    end

    if opts and opts.Field and Atlas.UI.Elements and Atlas.UI.Elements.fields then
      table.insert(Atlas.UI.Elements.fields, { dd, section, opts.FieldColor })
    end
    if section.Dropdowns then
      section.Dropdowns[dd] = true
    end
    Atlas.UI._allDropdowns = Atlas.UI._allDropdowns or setmetatable({}, { __mode = "k" })
    Atlas.UI._allDropdowns[dd] = true
    return dd
  end

  Atlas.UI._refreshDropdownSelectionColors = function()
    if type(Atlas.UI._allDropdowns) ~= "table" then return end
    for dd in pairs(Atlas.UI._allDropdowns) do
      if dd and dd.Items then
        local isMulti = (dd.Options and dd.Options.Multiple == true)
        for k, entry in pairs(dd.Items) do
          if entry and entry[1] then
            local isSel = (isMulti and entry[2] == true) or ((not isMulti) and dd._selectedKey == k)
            if isSel then
              pcall(function() entry[1].BackgroundColor3 = T.AccentDim end)
            end
          end
        end
        if dd.Open and dd.Indicator then
          pcall(function() dd.Indicator.ImageColor3 = T.Accent end)
        end
      end
    end
  end

  Atlas.UI.Controls.ToggleDropdown = function(dd, section, open, skipCallback)
    if not (dd and dd.Instance) then
      return
    end
    dd.Open = (open == true)
    local opts = dd.Options
    updateDropdownLayout(dd)

    local drawerH = 0
    if dd.Open then
      local h, _, listH = computeDropdownDrawerHeight(dd)
      drawerH = h
      if dd.Box then
        dd.Box.Visible = true
        dd.Box.Size = UDim2.new(1, 0, 0, drawerH)
      end
      if dd.Objects then
        dd.Objects.CanvasSize = UDim2.new(0, 0, 0, listH)
        dd.Objects.CanvasPosition = Vector2.new(0, 0)
      end
      if dd.TriggerStroke then
        dd.TriggerStroke.Color = T.BorderActive
        dd.TriggerStroke.Transparency = 0.15
      end
      if dd.Indicator then
        dd.Indicator.ImageColor3 = T.Accent
      end
    else
      if dd.Box then
        if type(dd.Box) == "userdata" and type(task) == "table" and type(task.delay) == "function" then
          task.delay(0.18, function()
            if not dd.Open and dd.Box then
              dd.Box.Visible = false
            end
          end)
        else
          dd.Box.Visible = false
        end
      end
      if dd.Objects then
        dd.Objects.CanvasSize = UDim2.new(0, 0, 0, 0)
      end
      if dd.SearchInput and dd.SearchInput.Text ~= "" then
        dd.SearchInput.Text = ""
      end
      if dd.TriggerStroke then
        dd.TriggerStroke.Color = T.Border
        dd.TriggerStroke.Transparency = 0.22
      end
      if dd.Indicator then
        dd.Indicator.ImageColor3 = T.TextSecondary
      end
    end

    local totalH = dd.Open and (40 + drawerH) or 36
    local targetSize = dd._isCompactWidth and UDim2.fromOffset(opts.Width, totalH) or UDim2.new(1, 0, 0, totalH)
    T.Tween(dd.Instance, FOLDER_TWEEN, { Size = targetSize })
    if dd.Indicator then
      T.Tween(dd.Indicator, FOLDER_TWEEN, { Rotation = dd.Open and 90 or 0 })
    end

    if section and not section.IgnoreTween and section.Instance and section.Dropdowns then
      local extraH = 0
      for otherDd in pairs(section.Dropdowns) do
        if otherDd.Open then
          local dh = computeDropdownDrawerHeight(otherDd)
          extraH = extraH + (dh + 4)
        end
      end
      T.Tween(section.Instance, FOLDER_TWEEN, { Size = UDim2.new(1, 0, 0, (section.StartSize or SEC_BASE_H) + extraH) })
    end

    -- Auto-scroll ancestor TabColumn on live Roblox when opening a Dropdown near the bottom of the viewport
    if dd.Open and type(dd.Instance) == "userdata" and type(task) == "table" and type(task.defer) == "function" then
      task.defer(function()
        if not (dd.Open and dd.Instance and dd.Instance.Parent) then return end
        local cur = dd.Instance.Parent
        local tabScroll = nil
        for _ = 1, 8 do
          if not cur then break end
          if cur.ClassName == "ScrollingFrame" then
            tabScroll = cur
            break
          end
          cur = cur.Parent
        end
        if tabScroll and tabScroll.AbsoluteSize and tabScroll.AbsoluteSize.Y > 0 then
          local ddBottom = (dd.Instance.AbsolutePosition.Y + 40 + drawerH)
          local scBottom = (tabScroll.AbsolutePosition.Y + tabScroll.AbsoluteSize.Y - 8)
          if ddBottom > scBottom then
            local delta = ddBottom - scBottom
            local nextY = math.max(0, (tabScroll.CanvasPosition.Y or 0) + delta)
            T.Tween(tabScroll, FOLDER_TWEEN, { CanvasPosition = Vector2.new(0, nextY) })
          end
        end
      end)
    end

    if dd.Open or not opts or not opts.Close then
      return
    end
    local selected = {}
    for k, entry in pairs(dd.Items or {}) do
      if entry[2] then
        selected[k] = true
        entry[2] = false
        entry[1].Text = formatDropdownItem(entry, k, false, true)
      end
    end
    updateMultiBadge(dd)
    if not skipCallback and type(dd.Callback) == "function" then
      dd.Callback(selected)
    end
  end

  Atlas.UI.Controls.AddDropdownItem = function(dd, section, itemKey)
    if not dd or itemKey == nil then
      return
    end
    if dd.Items and dd.Items[itemKey] then
      Atlas.UI.Controls.RemoveDropdownItem(dd, itemKey)
    end
    local itemBtn, checkBadge, itemPad = Build.DropdownItem()
    local opts = dd.Options
    local isMulti = (opts and opts.Multiple == true)
    local isBlacklist = (opts and opts.Blacklist == true)
    local initChecked = isBlacklist and true or false
    local entry = { itemBtn, initChecked, nil, checkBadge }
    dd.Items[itemKey] = entry
    dd.ItemCount = (dd.ItemCount or 0) + 1

    if opts and (opts.Field or opts.Planter or opts.Drives) then
      if itemPad then
        itemPad.PaddingLeft = UDim.new(0, 34)
      end
      local icon = Instance.new("ImageLabel")
      icon.Name = "ItemIcon"
      icon.BackgroundTransparency = 1
      local img = (opts.Field and _R[84][itemKey]) or (opts.Planter and _R[85][itemKey]) or (opts.Drives and _R[86][itemKey]) or ""
      icon.Image = img
      icon.ScaleType = Enum.ScaleType.Fit
      if itemKey == "None" then
        icon.ImageColor3 = T.TextMuted
      end
      icon.AnchorPoint = Vector2.new(0, 0.5)
      icon.Position = UDim2.new(0, -24, 0.5, 0)
      icon.Size = UDim2.fromOffset(16, 16)
      icon.ZIndex = 3
      icon.Parent = itemBtn
      entry[3] = icon
    end

    itemBtn.Text = formatDropdownItem(entry, itemKey, initChecked, isMulti)
    itemBtn.Parent = dd.Objects
    updateDropdownLayout(dd)
    if dd.Open then
      Atlas.UI.Controls.ToggleDropdown(dd, section or dd.Section, true)
    end

    itemBtn.MouseEnter:Connect(function()
      if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
      local isActiveItem = (isMulti and entry[2]) or ((not isMulti) and dd._selectedKey == itemKey)
      if not isActiveItem then
        itemBtn.BackgroundColor3 = T.BgHover
        itemBtn.BackgroundTransparency = 0.2
        itemBtn.TextColor3 = T.TextPrimary
      end
    end)
    itemBtn.MouseLeave:Connect(function()
      local isActiveItem = (isMulti and entry[2]) or ((not isMulti) and dd._selectedKey == itemKey)
      if isActiveItem then
        itemBtn.BackgroundColor3 = T.AccentDim
        itemBtn.BackgroundTransparency = 0.45
        itemBtn.TextColor3 = T.TextPrimary
      else
        itemBtn.BackgroundTransparency = 1
        itemBtn.TextColor3 = T.TextSecondary
      end
    end)

    if isMulti then
      itemBtn.MouseButton1Click:Connect(function()
        local newChecked = not entry[2]
        entry[2] = newChecked
        itemBtn.Text = formatDropdownItem(entry, itemKey, newChecked, true)
        updateMultiBadge(dd)
        if not (opts and opts.Close) then
          local outMap = {}
          for k, ent in pairs(dd.Items) do
            local chk = ent[2]
            if (isBlacklist and not chk) or (not isBlacklist and chk) then
              outMap[k] = true
            end
          end
          local prev = nil
          if dd.Value1 and dd.Value2 ~= nil then
            prev = dd.Value1[dd.Value2]
            dd.Value1[dd.Value2] = outMap
            Atlas.Utils.SaveConfig()
          end
          if type(dd.Callback) == "function" then
            dd.Callback(outMap, prev)
          end
        end
      end)
    else
      itemBtn.MouseButton1Click:Connect(function()
        dd._selectedKey = itemKey
        for k, ent in pairs(dd.Items or {}) do
          local sel = (k == itemKey)
          if ent[4] then ent[4].Visible = sel end
          if ent[1] then
            ent[1].TextColor3 = sel and T.TextPrimary or T.TextSecondary
            ent[1].BackgroundColor3 = sel and T.AccentDim or T.BgHover
            ent[1].BackgroundTransparency = sel and 0.45 or 1
          end
        end
        Atlas.UI.Controls.ToggleDropdown(dd, section, false)
        if not (opts and opts.Clear) and dd.Button then
          dd.Button.Text = dd.Text .. ": " .. tostring(itemKey)
        end
        local prev = nil
        if dd.Value1 and dd.Value2 ~= nil then
          prev = dd.Value1[dd.Value2]
          dd.Value1[dd.Value2] = itemKey
          Atlas.Utils.SaveConfig()
        end
        if type(dd.Callback) == "function" then
          dd.Callback(itemKey, prev)
        end
      end)
    end
  end

  Atlas.UI.Controls.RemoveDropdownItem = function(dd, itemKey)
    if not (dd and dd.Items) then
      return
    end
    local entry = dd.Items[itemKey]
    if entry then
      if entry[1] then pcall(function() entry[1]:Destroy() end) end
      dd.Items[itemKey] = nil
      dd.ItemCount = math.max(0, (dd.ItemCount or 0) - 1)
      updateDropdownLayout(dd)
      updateMultiBadge(dd)
      if dd.Open then
        if dd.ItemCount == 0 then
          Atlas.UI.Controls.ToggleDropdown(dd, dd.Section, false)
        else
          Atlas.UI.Controls.ToggleDropdown(dd, dd.Section, true)
        end
      end
    end
  end

  Atlas.UI.Controls.RemoveAllDropdownItems = function(dd)
    if not dd then
      return
    end
    if dd.Open then
      Atlas.UI.Controls.ToggleDropdown(dd, dd.Section, false)
    end
    if dd.Items then
      for _, entry in pairs(dd.Items) do
        if entry[1] then pcall(function() entry[1]:Destroy() end) end
      end
    end
    dd.Items = {}
    dd.ItemCount = 0
    dd.Open = false
    if dd.Box then dd.Box.Visible = false end
    if dd.Instance then
      dd.Instance.Size = (dd._isCompactWidth and dd.Options and dd.Options.Width)
        and UDim2.fromOffset(dd.Options.Width, 36)
        or UDim2.new(1, 0, 0, 36)
    end
    if dd.Indicator then dd.Indicator.Rotation = 0; dd.Indicator.ImageColor3 = T.TextSecondary end
    if dd.TriggerStroke then dd.TriggerStroke.Color = T.Border; dd.TriggerStroke.Transparency = 0.22 end
    if dd.Objects then dd.Objects.CanvasSize = UDim2.new(0, 0, 0, 0) end
    updateDropdownLayout(dd)
    updateMultiBadge(dd)
  end

  Atlas.UI.Controls.SetDropdown = function(dd, val, skipCallback)
    if not dd then
      return
    end
    local opts = dd.Options
    if opts and opts.Multiple then
      local isBlacklist = (opts.Blacklist == true)
      local valTbl = type(val) == "table" and val or nil
      if valTbl then
        for k, v in pairs(valTbl) do
          local checked = isBlacklist and (not v) or (v == true)
          local entry = dd.Items[k]
          if entry then
            entry[2] = checked
            entry[1].Text = formatDropdownItem(entry, k, checked, true)
          end
        end
      end
      local defaultChecked = isBlacklist and true or false
      for k, entry in pairs(dd.Items) do
        if not valTbl or rawget(valTbl, k) == nil then
          entry[2] = defaultChecked
          entry[1].Text = formatDropdownItem(entry, k, defaultChecked, true)
        end
      end
      updateMultiBadge(dd)
    else
      dd._selectedKey = (val ~= nil and val ~= false) and val or nil
      if dd.Items then
        for k, ent in pairs(dd.Items) do
          local sel = (dd._selectedKey ~= nil and k == dd._selectedKey)
          if ent[4] then ent[4].Visible = sel end
          if ent[1] then
            ent[1].TextColor3 = sel and T.TextPrimary or T.TextSecondary
            ent[1].BackgroundColor3 = sel and T.AccentDim or T.BgHover
            ent[1].BackgroundTransparency = sel and 0.45 or 1
          end
        end
      end
      if dd.Button then
        if val ~= nil and val ~= false then
          dd.Button.Text = dd.Text .. ": " .. tostring(val)
        else
          dd.Button.Text = dd.Text
        end
      end
    end
    local prev = nil
    if dd.Value1 and dd.Value2 ~= nil then
      prev = dd.Value1[dd.Value2]
      dd.Value1[dd.Value2] = val
      Atlas.Utils.SaveConfig()
    end
    if type(dd.Callback) == "function" and not skipCallback then
      dd.Callback(val, prev)
    end
  end

  -- --------------------------------------------------------------------------
  -- 7. Modern Slider (Thin 5px Gradient Track + Thumb Halo + Monospace Pill)
  -- --------------------------------------------------------------------------
  local function roundSliderValue(rawVal, minVal, maxVal, opts)
    local resStep = opts and opts.Res or nil
    local isDecimal = opts and opts.Decimal or nil
    local rounded
    if type(resStep) == "number" and resStep > 0 then
      rounded = math.floor(math.floor(rawVal / resStep + 0.5) * resStep * 100 + 0.5) / 100
    elseif isDecimal then
      rounded = math.floor(rawVal * 10 + 0.5) / 10
    else
      rounded = math.floor(rawVal + 0.5)
    end
    if rounded ~= rounded or math.abs(rounded) == math.huge then
      rounded = minVal
    end
    return math.clamp(rounded, minVal, maxVal)
  end

  Atlas.UI.AddSlider = function(title, section, cb, minVal, maxVal, tbl, key, opts)
    if not (section and section.Box) then
      return nil
    end
    local obj = {}
    local slider, titleLbl, valPill, track, fill, thumb, thumbStroke, hitbox, drag, fillGrad, thumbHalo, cardStroke, valStroke = Build.Slider()
    slider.LayoutOrder = nextSectionOrder(section)
    slider.Parent = section.Box

    titleLbl.Text = tostring(title or "")

    if not (opts and opts.SkipColor) and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      if fillGrad then
        table.insert(Atlas.UI.Elements.uicolor, { fillGrad, T.Accent, role = "accentGrad" })
      else
        table.insert(Atlas.UI.Elements.uicolor, { fill, T.Accent })
      end
      if thumbStroke then
        table.insert(Atlas.UI.Elements.uicolor, { thumbStroke, T.Accent, role = "stroke" })
      end
      if thumbHalo then
        table.insert(Atlas.UI.Elements.uicolor, { thumbHalo, T.Accent })
      end
      table.insert(Atlas.UI.Elements.uicolor, { valPill, T.AccentSoft, role = "soft", prop = "TextColor3" })
    end

    local isSliderActive = false
    local isSliderHovered = false
    local function setSliderHighlight(active, hovered)
      local lit = active or hovered
      if thumbHalo then
        T.Tween(thumbHalo, FAST_TWEEN, { BackgroundTransparency = active and 0.70 or (hovered and 0.82 or 1) })
      end
      if thumb then
        T.Tween(thumb, FAST_TWEEN, { Size = active and UDim2.fromOffset(16, 16) or UDim2.fromOffset(14, 14) })
      end
      if cardStroke then
        T.Tween(cardStroke, FAST_TWEEN, { Color = lit and T.BorderActive or T.Border, Transparency = lit and 0.25 or 0.3 })
      end
      if valStroke then
        T.Tween(valStroke, FAST_TWEEN, { Color = active and T.BorderActive or T.Border, Transparency = active and 0.12 or 0.3 })
      end
    end
    pcall(function()
      slider.MouseEnter:Connect(function()
        if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
        isSliderHovered = true
        setSliderHighlight(isSliderActive, true)
      end)
      slider.MouseLeave:Connect(function()
        isSliderHovered = false
        setSliderHighlight(isSliderActive, false)
      end)
    end)

    local trackStartX = nil
    local trackWidth = nil

    local function applyDragX(absX)
      if not absX or not trackStartX or not trackWidth or trackWidth <= 0 then
        return
      end
      local mn = tonumber(obj.Min) or 0
      local mx = tonumber(obj.Max) or mn
      if mx < mn then mx = mn end
      local clampedPx = math.clamp(absX - trackStartX, 0, trackWidth)
      local ratio = (mx > mn) and math.clamp(clampedPx / trackWidth, 0, 1) or 0
      local rawVal = mn + ratio * (mx - mn)
      local rounded = roundSliderValue(rawVal, mn, mx, opts)
      local snappedRatio = (mx > mn) and math.clamp((rounded - mn) / (mx - mn), 0, 1) or 0

      fill.Size = UDim2.new(snappedRatio, 0, 1, 0)
      thumb.Position = UDim2.new(snappedRatio, 0, 0.5, 0)
      if thumbHalo then
        thumbHalo.Position = UDim2.new(snappedRatio, 0, 0.5, 0)
      end
      valPill.Text = tostring(rounded)

      local prev = obj._lastVal
      if tbl and key ~= nil then
        prev = tbl[key]
        tbl[key] = rounded
      end
      obj._lastVal = rounded
      if type(cb) == "function" and prev ~= rounded then
        cb(rounded)
      end
    end

    -- Pause ancestor ScrollingFrame while dragging so mobile/PC slider drags never fight scroll
    local lockedScroll = nil
    local function setAncestorScrollLocked(locked)
      if locked then
        local cur = slider.Parent
        for _ = 1, 8 do
          if not cur then break end
          if cur.ClassName == "ScrollingFrame" then
            lockedScroll = cur
            pcall(function() cur.ScrollingEnabled = false end)
            break
          end
          cur = cur.Parent
        end
      elseif lockedScroll then
        local sf = lockedScroll
        lockedScroll = nil
        pcall(function() sf.ScrollingEnabled = true end)
      end
    end

    T.BindDrag(hitbox, drag, {
      onStart = function(pos)
        isSliderActive = true
        setSliderHighlight(true, isSliderHovered)
        trackStartX = track.AbsolutePosition.X
        trackWidth = track.AbsoluteSize.X
        setAncestorScrollLocked(true)
        if pos and trackWidth > 0 then
          applyDragX(pos.X)
        end
      end,
      onMove = function(pos)
        if pos then applyDragX(pos.X) end
      end,
      onEnd = function()
        isSliderActive = false
        setSliderHighlight(false, isSliderHovered)
        setAncestorScrollLocked(false)
        Atlas.Utils.SaveConfig()
      end,
    })
    if slider.Destroying then
      pcall(function()
        slider.Destroying:Connect(function() setAncestorScrollLocked(false) end)
      end)
    end
    if slider.AncestryChanged then
      pcall(function()
        slider.AncestryChanged:Connect(function(_, par)
          if par == nil then setAncestorScrollLocked(false) end
        end)
      end)
    end
    -- Immediate scroll lock + tap support on touch/click (without double-subtracting GuiInset.X or double-saving)
    pcall(function()
      hitbox.InputBegan:Connect(function(inp)
        if not inp then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
          setAncestorScrollLocked(true)
          trackStartX = track.AbsolutePosition.X
          trackWidth = track.AbsoluteSize.X
          if inp.Position and trackWidth > 0 then
            local insX = 0
            local sg = Atlas.UI and Atlas.UI.ScreenGui
            local ignoreIns = sg and (sg.IgnoreGuiInset == true or (Enum and Enum.ScreenInsets and sg.ScreenInsets == Enum.ScreenInsets.None))
            if ignoreIns then
              local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
              if gs and type(gs.GetGuiInset) == "function" then
                local okI, topL = pcall(gs.GetGuiInset, gs)
                if okI and topL and type(topL.X) == "number" then insX = topL.X end
              end
            end
            applyDragX(inp.Position.X - insX)
          end
        end
      end)
      hitbox.InputEnded:Connect(function(inp)
        if not inp then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
          if not isSliderActive then
            setAncestorScrollLocked(false)
            Atlas.Utils.SaveConfig()
          end
        end
      end)
    end)
    hitbox.MouseButton1Down:Connect(function(x)
      if isSliderActive then return end
      trackStartX = track.AbsolutePosition.X
      trackWidth = track.AbsoluteSize.X
      if type(x) == "number" and trackWidth > 0 then
        -- MouseButton1Down(x, y) is already in AbsolutePosition coordinates
        applyDragX(x)
      end
    end)

    obj.Options = opts
    obj.Callback = cb
    obj.Value1 = tbl
    obj.Value2 = key
    obj.Min = minVal
    obj.Max = maxVal
    obj.Instance = slider
    obj.Track = track
    obj.Indicator = fill
    obj.Thumb = thumb
    obj.ThumbHalo = thumbHalo
    obj.Value = valPill
    obj.Text = titleLbl
    obj._usesScaleFill = true
    return obj
  end

  Atlas.UI.Controls.SetSlider = function(obj, val, skipCallback, useLiveWidth)
    if not obj then
      return
    end
    local minVal = tonumber(obj.Min) or 0
    local maxVal = tonumber(obj.Max) or minVal
    if minVal ~= minVal or math.abs(minVal) == math.huge then minVal = 0 end
    if maxVal ~= maxVal or math.abs(maxVal) == math.huge then maxVal = minVal end
    if maxVal < minVal then maxVal = minVal end

    local num = tonumber(val)
    if num == nil or num ~= num or math.abs(num) == math.huge then
      num = minVal
    end
    local clamped = math.clamp(num, minVal, maxVal)
    local rounded = roundSliderValue(clamped, minVal, maxVal, obj.Options)
    local span = maxVal - minVal
    local ratio = (span > 0) and math.clamp((rounded - minVal) / span, 0, 1) or 0

    if obj.Indicator then
      if obj._usesScaleFill then
        obj.Indicator.Size = UDim2.new(ratio, 0, 1, 0)
      elseif obj.Options and obj.Options.Scale then
        obj.Indicator.Size = UDim2.new(ratio, 0, 0, 20)
      else
        local trackW = 100
        if useLiveWidth and obj.Instance and obj.Instance.AbsoluteSize and type(obj.Instance.AbsoluteSize.X) == "number" then
          trackW = obj.Instance.AbsoluteSize.X
        else
          local baseW = (mainFrame and mainFrame.AbsoluteSize and type(mainFrame.AbsoluteSize.X) == "number") and mainFrame.AbsoluteSize.X or 780
          trackW = isDesktop and math.max(80, baseW * 0.5 - 120) or math.max(80, baseW - 140)
        end
        obj.Indicator.Size = UDim2.fromOffset(ratio * math.max(0, trackW), 20)
      end
    end
    if obj.Thumb then
      obj.Thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
    end
    if obj.ThumbHalo then
      obj.ThumbHalo.Position = UDim2.new(ratio, 0, 0.5, 0)
    end
    if obj.Value then
      obj.Value.Text = tostring(rounded)
    end

    local prev = obj._lastVal
    if obj.Value1 and obj.Value2 ~= nil then
      prev = obj.Value1[obj.Value2]
      obj.Value1[obj.Value2] = rounded
      Atlas.Utils.SaveConfig()
    end
    obj._lastVal = rounded
    if type(obj.Callback) == "function" and not skipCallback then
      obj.Callback(rounded)
    end
  end

  -- --------------------------------------------------------------------------
  -- 8. Centered Modal Backdrop Scrim & Dialog Host
  -- --------------------------------------------------------------------------
  local function createModalBackdrop(onDismiss)
    local scrim = Instance.new("TextButton")
    scrim.Name = "ModalBackdrop"
    scrim.AutoButtonColor = false
    scrim.BackgroundColor3 = T.Colors.OverlayBg
    scrim.BackgroundTransparency = 0.42
    scrim.BorderSizePixel = 0
    T.ApplyFont(scrim, "Body")
    scrim.Text = ""
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.Position = UDim2.new(0, 0, 0, 0)
    scrim.ZIndex = 90
    scrim.Active = true
    scrim.MouseButton1Click:Connect(function()
      if type(onDismiss) == "function" then
        onDismiss()
      end
    end)
    scrim.Parent = Atlas.UI.ScreenGui
    return scrim
  end

  local function closeActiveModal()
    if Atlas.UI.ActiveBeeSelect then
      local prevModal = Atlas.UI.ActiveBeeSelect[1]
      pruneModalResources(prevModal)
      if prevModal then
        pcall(function() prevModal:Destroy() end)
      end
      Atlas.UI.ActiveBeeSelect = nil
    end
  end

  -- --------------------------------------------------------------------------
  -- 9. HSV ColorPicker Popover (Curated Studio Presets + Live Accent Re-Theme)
  -- --------------------------------------------------------------------------
  Atlas.UI.HSVToColor = function(hArg, sArg, vArg)
    local h = math.clamp(tonumber(hArg) or 0, 0, 1)
    local s = math.clamp(tonumber(sArg) or 0, 0, 1)
    local v = math.clamp(tonumber(vArg) or 0, 0, 1)
    local col = Color3.fromHSV(h, s, v)
    local r = math.round(col.R * 255)
    local g = math.round(col.G * 255)
    local b = math.round(col.B * 255)
    return col, string.format("#%02X%02X%02X", r, g, b), string.format("%d, %d, %d", r, g, b)
  end

  local STUDIO_SWATCHES = {
    { name = "Honey",   col = Color3.fromRGB(245, 166, 35) },
    { name = "Cyan",    col = Color3.fromRGB(56, 189, 248) },
    { name = "Emerald", col = Color3.fromRGB(52, 211, 153) },
    { name = "Rose",    col = Color3.fromRGB(251, 113, 133) },
    { name = "Violet",  col = Color3.fromRGB(167, 139, 250) },
    { name = "Steel",   col = Color3.fromRGB(74, 126, 199) },
  }

  Atlas.UI.AddColorPicker = function(_legacyKey, label, section, cb, tbl, key)
    if not (section and section.Box) then
      return cb
    end
    local button = Atlas.UI.AddButton(tostring(label or "Configure Color"), section, nil, { Variant = "secondary", RightPad = 32 })

    local swatch = Instance.new("Frame")
    swatch.Name = "AccentSwatch"
    swatch.BackgroundColor3 = T.Accent
    swatch.BorderSizePixel = 0
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    -- Compensate for button UIPadding.PaddingRight = 32 so swatch lands at W - 10
    swatch.Position = UDim2.new(1, 22, 0.5, 0)
    swatch.Size = UDim2.fromOffset(16, 16)
    T.ApplyCorner(swatch, 8)
    T.ApplyStroke(swatch, Color3.fromRGB(255, 255, 255), 1, 0.55)
    swatch.Parent = button
    table.insert(Atlas.UI.Elements.uicolor, { swatch, T.Accent })

    button.MouseButton1Click:Connect(function()
      closeActiveModal()
      local vp = getViewportSize()
      local cpSafeTop = (T.GetSafeTopInset and T.GetSafeTopInset()) or 0
      local modalW, modalH = 316, 478
      modalH = math.min(modalH, math.max(340, math.floor(vp.Y - math.max(36, cpSafeTop + 20))))

      local modal, body, scroll, origSearch, closeBtn = Build.Modal()
      modal.Name = "ColorPickerModal"
      local cpPosX = math.clamp(math.floor((vp.X - modalW) * 0.5), 8, math.max(8, vp.X - modalW - 8))
      local cpMinY = math.max(16, cpSafeTop + 6)
      local cpPosY = math.clamp(math.floor(cpSafeTop + ((vp.Y - cpSafeTop) - modalH) * 0.5), cpMinY, math.max(cpMinY, vp.Y - modalH - 8))
      modal.Position = UDim2.fromOffset(cpPosX, cpPosY)
      modal.Size = UDim2.fromOffset(modalW, modalH)
      if origSearch then origSearch:Destroy() end

      local function dismissPicker()
        pruneModalResources(modal)
        pcall(function() modal:Destroy() end)
        if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
          Atlas.UI.ActiveBeeSelect = nil
        end
      end

      modalMeta[modal] = {
        backdrop = createModalBackdrop(dismissPicker),
        closeBtn = closeBtn,
      }
      modal.AncestryChanged:Connect(function(_, par)
        if par == nil then
          local m = modalMeta[modal]
          if m and m.backdrop then
            local sc = m.backdrop
            m.backdrop = nil
            pcall(function() sc:Destroy() end)
          end
          modalMeta[modal] = nil
        end
      end)

      local bar, _, cBtn = _R[162](modal, "Accent Theme Color", function(expanded)
        T.Tween(modal, MAIN_TWEEN, { Size = UDim2.fromOffset(modalW, expanded and modalH or 46) })
      end, false)
      if cBtn then cBtn.Visible = false end
      local hClose = Instance.new("TextButton")
      hClose.Name = "HeaderClose"
      hClose.AutoButtonColor = false
      hClose.BackgroundColor3 = T.BgSurface
      hClose.BorderSizePixel = 0
      T.ApplyFont(hClose, "Body")
      hClose.Text = ""
      hClose.Position = UDim2.new(1, -38, 0, 10)
      hClose.Size = UDim2.fromOffset(26, 26)
      hClose.ZIndex = 99
      T.ApplyCorner(hClose, 7)
      local hCloseStroke = T.ApplyStroke(hClose, T.Border, 1, 0.3)
      local hCloseIco = Icons.Create(hClose, "close", 13, T.TextSecondary, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 100,
      })
      hClose.Parent = bar
      pcall(function()
        hClose.MouseEnter:Connect(function()
          T.Tween(hClose, FAST_TWEEN, { BackgroundColor3 = T.DangerSoft })
          if hCloseIco then hCloseIco.ImageColor3 = T.Danger end
          if hCloseStroke then hCloseStroke.Color = T.Danger end
        end)
        hClose.MouseLeave:Connect(function()
          T.Tween(hClose, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
          if hCloseIco then hCloseIco.ImageColor3 = T.TextSecondary end
          if hCloseStroke then hCloseStroke.Color = T.Border end
        end)
      end)
      hClose.MouseButton1Click:Connect(dismissPicker)

      local curH, curS, curV = T.Accent:ToHSV()

      local previewCard = Instance.new("Frame")
      previewCard.Name = "ColorPreview"
      previewCard.BackgroundColor3 = T.BgSubCard
      previewCard.BorderSizePixel = 0
      previewCard.LayoutOrder = 1
      previewCard.Size = UDim2.new(1, 0, 0, 36)
      T.ApplyCorner(previewCard, 8)
      T.ApplyStroke(previewCard, T.Border, 1, 0.25)
      previewCard.Parent = scroll

      local previewChip = Instance.new("Frame")
      previewChip.BackgroundColor3 = T.Accent
      previewChip.BorderSizePixel = 0
      previewChip.Position = UDim2.fromOffset(8, 7)
      previewChip.Size = UDim2.fromOffset(52, 22)
      T.ApplyCorner(previewChip, 6)
      previewChip.Parent = previewCard

      local previewLabel = Instance.new("TextLabel")
      previewLabel.BackgroundTransparency = 1
      T.ApplyFont(previewLabel, "Mono")
      previewLabel.Text = "#F5A623"
      previewLabel.TextColor3 = T.TextPrimary
      previewLabel.TextSize = 13
      previewLabel.TextXAlignment = Enum.TextXAlignment.Left
      previewLabel.Position = UDim2.fromOffset(70, 0)
      previewLabel.Size = UDim2.new(1, -78, 1, 0)
      previewLabel.Parent = previewCard

      local swRow = Instance.new("Frame")
      swRow.Name = "PresetsRow"
      swRow.BackgroundTransparency = 1
      swRow.LayoutOrder = 2
      swRow.Size = UDim2.new(1, 0, 0, 28)
      swRow.Parent = scroll
      local swLay = Instance.new("UIListLayout")
      swLay.FillDirection = Enum.FillDirection.Horizontal
      swLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
      swLay.Padding = UDim.new(0, 10)
      swLay.Parent = swRow

      local hexRow, hexInput, hexStroke = Build.TextBox()
      hexRow.LayoutOrder = 3
      T.ApplyFont(hexInput, "Mono")
      hexInput.PlaceholderText = "Hex (#F5A623)"
      hexRow.Parent = scroll
      pcall(function()
        hexInput.Focused:Connect(function() if hexStroke then hexStroke.Color = T.BorderActive; hexStroke.Transparency = 0 end end)
        hexInput.FocusLost:Connect(function() if hexStroke then hexStroke.Color = T.Border; hexStroke.Transparency = 0.22 end end)
      end)

      local rgbRow, rgbInput, rgbStroke = Build.TextBox()
      rgbRow.LayoutOrder = 4
      T.ApplyFont(rgbInput, "Mono")
      rgbInput.PlaceholderText = "RGB (245, 166, 35)"
      rgbRow.Parent = scroll
      pcall(function()
        rgbInput.Focused:Connect(function() if rgbStroke then rgbStroke.Color = T.BorderActive; rgbStroke.Transparency = 0 end end)
        rgbInput.FocusLost:Connect(function() if rgbStroke then rgbStroke.Color = T.Border; rgbStroke.Transparency = 0.22 end end)
      end)

      local valSlider = Instance.new("Frame")
      valSlider.Name = "BrightnessSlider"
      valSlider.BackgroundColor3 = Color3.new(1, 1, 1)
      valSlider.BorderSizePixel = 0
      valSlider.LayoutOrder = 5
      valSlider.Size = UDim2.new(1, 0, 0, 18)
      T.ApplyCorner(valSlider, 9)
      T.ApplyStroke(valSlider, T.Border, 1, 0.25)
      valSlider.Parent = scroll

      local valDrag = T.CreateDragDetector(valSlider, true, false)

      local valGrad = Instance.new("UIGradient")
      valGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(curH, curS, 1)),
      })
      valGrad.Parent = valSlider

      local valKnob = Instance.new("Frame")
      valKnob.AnchorPoint = Vector2.new(0.5, 0.5)
      valKnob.BackgroundColor3 = Color3.new(1, 1, 1)
      valKnob.BorderSizePixel = 0
      valKnob.Position = UDim2.new(1, -8, 0.5, 0)
      valKnob.Size = UDim2.fromOffset(14, 14)
      T.ApplyCorner(valKnob, 7)
      T.ApplyStroke(valKnob, T.BgBase, 2, 0)
      valKnob.Parent = valSlider

      local wheel, wheelDrag, _, wheelCursor = Build.ColorWheel()
      wheel.LayoutOrder = 6
      wheel.Parent = scroll

      local function applyColor(h, s, v, fromDrag, initOnly)
        local col, hexStr, rgbStr = Atlas.UI.HSVToColor(h, s, v)
        hexInput.Text = hexStr
        rgbInput.Text = rgbStr
        previewChip.BackgroundColor3 = col
        previewLabel.Text = hexStr .. "  (" .. rgbStr .. ")"
        if curH ~= h or curS ~= s then
          valGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
          })
        end
        if not fromDrag then
          local cv = math.clamp(v, 0, 1)
          valKnob.Position = UDim2.new(cv, math.round(7 - cv * 14), 0.5, 0)
          local ang = h * 2 * math.pi - math.pi
          local rad = s / 2
          wheelCursor.Position = UDim2.fromScale(math.cos(ang) * rad + 0.5, math.sin(ang) * rad * -1 + 0.5)
        end
        curH, curS, curV = h, s, v
        if initOnly then
          return
        end
        if tbl and key ~= nil then
          tbl[key] = { h, s, v }
          if not fromDrag then
            Atlas.Utils.SaveConfig()
          end
        end
        T.SetAccentColor(col)
        if type(cb) == "function" then
          cb(col)
        end
      end

      for _, sw in ipairs(STUDIO_SWATCHES) do
        local swBtn = Instance.new("TextButton")
        swBtn.Name = "Swatch_" .. sw.name
        swBtn.AutoButtonColor = false
        swBtn.BackgroundColor3 = sw.col
        swBtn.BorderSizePixel = 0
        T.ApplyFont(swBtn, "Body")
        swBtn.Text = ""
        swBtn.Size = UDim2.fromOffset(24, 24)
        T.ApplyCorner(swBtn, 12)
        T.ApplyStroke(swBtn, Color3.fromRGB(255, 255, 255), 1, 0.5)
        swBtn.Parent = swRow
        swBtn.MouseButton1Click:Connect(function()
          applyColor(sw.col:ToHSV())
        end)
      end

      local function updateWheelFromPos(pos)
        local sz = wheel.AbsoluteSize
        if not pos or not sz or sz.X <= 0 or sz.Y <= 0 then return end
        local rel = ((pos - wheel.AbsolutePosition) / sz - Vector2.new(0.5, 0.5)) * Vector2.new(1, -1)
        local mag = math.min(rel.Magnitude, 0.5)
        local unit = (rel.Magnitude > 0) and rel.Unit or Vector2.new(0, 0)
        local clamped = unit * mag
        wheelCursor.Position = UDim2.fromScale(clamped.X + 0.5, clamped.Y * -1 + 0.5)
        applyColor(math.clamp((math.atan2(clamped.Y, clamped.X) + math.pi) / (2 * math.pi), 0, 1), math.clamp(mag * 2, 0, 1), curV, true)
      end

      T.BindDrag(wheel, wheelDrag, {
        onStart = function(pos)
          pcall(function() scroll.ScrollingEnabled = false end)
          updateWheelFromPos(pos)
        end,
        onMove = updateWheelFromPos,
        onEnd = function()
          pcall(function() scroll.ScrollingEnabled = true end)
          Atlas.Utils.SaveConfig()
        end,
      })
      pcall(function()
        wheel.InputBegan:Connect(function(inp)
          if inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) and inp.Position then
            updateWheelFromPos(Vector2.new(inp.Position.X, inp.Position.Y))
            Atlas.Utils.SaveConfig()
          end
        end)
      end)

      local function updateValFromPos(pos)
        local sw = valSlider.AbsoluteSize.X
        if not pos or not sw or sw <= 0 then return end
        local ratio = math.clamp((pos.X - valSlider.AbsolutePosition.X) / sw, 0, 1)
        valKnob.Position = UDim2.new(ratio, math.round(7 - ratio * 14), 0.5, 0)
        applyColor(curH, curS, ratio, true)
      end

      T.BindDrag(valSlider, valDrag, {
        onStart = function(pos)
          pcall(function() scroll.ScrollingEnabled = false end)
          updateValFromPos(pos)
        end,
        onMove = updateValFromPos,
        onEnd = function()
          pcall(function() scroll.ScrollingEnabled = true end)
          Atlas.Utils.SaveConfig()
        end,
      })
      pcall(function()
        valSlider.InputBegan:Connect(function(inp)
          if inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) and inp.Position then
            updateValFromPos(Vector2.new(inp.Position.X, inp.Position.Y))
            Atlas.Utils.SaveConfig()
          end
        end)
      end)

      closeBtn.Position = UDim2.new(0.5, 58, 1, -27)
      closeBtn.Size = UDim2.fromOffset(104, 34)
      closeBtn.MouseButton1Click:Connect(dismissPicker)

      local resetBtn, resetStroke = Build.Button()
      resetBtn.Name = "Reset"
      resetBtn.Text = "Reset Theme"
      resetBtn.AnchorPoint = Vector2.new(0.5, 0.5)
      resetBtn.Position = UDim2.new(0.5, -58, 1, -27)
      resetBtn.Size = UDim2.fromOffset(104, 34)
      resetBtn.ZIndex = 98
      resetBtn.Parent = body
      pcall(function()
        resetBtn.MouseEnter:Connect(function()
          T.Tween(resetBtn, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
          if resetStroke then resetStroke.Color = T.BorderActive; resetStroke.Transparency = 0.25 end
        end)
        resetBtn.MouseLeave:Connect(function()
          T.Tween(resetBtn, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
          if resetStroke then resetStroke.Color = T.Border; resetStroke.Transparency = 0.25 end
        end)
      end)
      resetBtn.MouseButton1Click:Connect(function()
        local pDef = T.Presets and T.Presets[T.ActivePreset]
        local defCol = (pDef and pDef.Accent) or Color3.fromRGB(245, 166, 35)
        local dh, ds, dv = defCol:ToHSV()
        applyColor(dh, ds, dv, false, true)
        if tbl and key ~= nil then
          tbl[key] = false
          Atlas.Utils.SaveConfig()
        end
        T.SetAccentColor(nil)
        if type(cb) == "function" then
          cb(nil)
        end
      end)

      rgbInput.FocusLost:Connect(function()
        local rS, gS, bS = rgbInput.Text:match("^(%d+),%s*(%d+),%s*(%d+)$")
        local r, g, b = tonumber(rS), tonumber(gS), tonumber(bS)
        if r and g and b and r <= 255 and g <= 255 and b <= 255 then
          applyColor(Color3.fromRGB(r, g, b):ToHSV())
        else
          local _, _, rgbStr = Atlas.UI.HSVToColor(curH, curS, curV)
          rgbInput.Text = rgbStr
        end
      end)

      hexInput.FocusLost:Connect(function()
        local hex = hexInput.Text:match("^#?([a-fA-F0-9]+)$")
        if hex and (#hex == 6 or #hex == 3) then
          if #hex == 3 then hex = hex:gsub("(.)", "%1%1") end
          local r = tonumber(hex:sub(1, 2), 16)
          local g = tonumber(hex:sub(3, 4), 16)
          local b = tonumber(hex:sub(5, 6), 16)
          if r and g and b then
            applyColor(Color3.fromRGB(r, g, b):ToHSV())
            return
          end
        end
        local _, hexStr = Atlas.UI.HSVToColor(curH, curS, curV)
        hexInput.Text = hexStr
      end)

      local saved = tbl and key ~= nil and tbl[key]
      if type(saved) == "table" and type(saved[1]) == "number" and type(saved[2]) == "number" and type(saved[3]) == "number" then
        applyColor(saved[1], saved[2], saved[3], false, true)
      else
        local initCol = T.Accent or Color3.fromRGB(245, 166, 35)
        local ih, is, iv = initCol:ToHSV()
        applyColor(ih, is, iv, false, true)
      end

      Atlas.UI.ActiveBeeSelect = { modal }
      modal.Parent = Atlas.UI.ScreenGui
      if Atlas.Services and Atlas.Services.UserInputService and Atlas.Services.UserInputService.InputBegan then
        pcall(function()
          local escConn = Atlas.Services.UserInputService.InputBegan:Connect(function(inp)
            if inp and inp.KeyCode == Enum.KeyCode.Escape then
              if not (Atlas.State and Atlas.State.CapturingMenuKey) then
                dismissPicker()
              end
            end
          end)
          if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
            Atlas.ConnectionManager:Add("modal_escape", escConn)
          end
        end)
      end
      if type(modal) == "userdata" then
        pcall(function()
          local mScale = Instance.new("UIScale")
          mScale.Scale = 0.96
          mScale.Parent = modal
          modal.Position = UDim2.fromOffset(cpPosX + math.floor(modalW * 0.02), cpPosY + math.floor(modalH * 0.02))
          T.Tween(mScale, MAIN_TWEEN, { Scale = 1 })
          T.Tween(modal, MAIN_TWEEN, { Position = UDim2.fromOffset(cpPosX, cpPosY) })
          task.delay(0.24, function()
            if mScale and mScale.Parent then pcall(function() mScale:Destroy() end) end
          end)
        end)
      end
    end)

    return cb
  end

  -- --------------------------------------------------------------------------
  -- 10. Modal Registry (_R[95]), Modal Search Helpers (_R[96], _R[97]) & Opener (_R[65])
  -- --------------------------------------------------------------------------
  local modalBuilders = {}
  _R[95] = modalBuilders

  _R[96] = function(rows, scroll)
    local tb = findChild(scroll, "TextBox", "TextBox")
    if not tb then return end
    tb.LayoutOrder = -100
    tb.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then return end
      if not scroll.Parent then return end
      local query = string.lower(tostring(tb.Text or ""))
      local hidFirst = false
      for _, item in ipairs(rows) do
        local matched = (query == "") or (string.find(string.lower(tostring(item[1] or "")), query, 1, true) ~= nil)
        for idx = 2, #item do
          local obj = item[idx]
          if obj then obj.Visible = matched end
        end
        if matched and not hidFirst then
          hidFirst = true
          if item[2] then
            item[2].Visible = false
          end
        end
      end
    end)
  end

  _R[97] = function(sectionRowsMap, scroll)
    local tb = findChild(scroll, "TextBox", "TextBox")
    if not tb then return end
    tb.LayoutOrder = -100
    tb.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then return end
      if not scroll.Parent then return end
      local query = string.lower(tostring(tb.Text or ""))
      for sec, rows in pairs(sectionRowsMap) do
        if sec and sec.Instance and sec.Instance.Parent then
          if query ~= "" and sec.OnFirstOpen then
            local ofo = sec.OnFirstOpen
            sec.OnFirstOpen = nil
            if type(ofo) == "function" then
              pcall(ofo)
            elseif type(ofo) == "table" and type(ofo[1]) == "function" then
              pcall(ofo[1], table.unpack(ofo, 2))
            end
          end
          local anyMatched = (query == "")
          local titleMatched = (query ~= "") and (string.find(string.lower(tostring(sec.Title or "")), query, 1, true) ~= nil)
          local hidFirst = false
          for _, item in ipairs(rows) do
            local matched = (query == "") or titleMatched or (string.find(string.lower(tostring(item[1] or "")), query, 1, true) ~= nil)
            if matched then anyMatched = true end
            for idx = 2, #item do
              local obj = item[idx]
              if obj then obj.Visible = matched end
            end
            if matched and not hidFirst then
              hidFirst = true
              if item[2] then
                item[2].Visible = false
              end
            end
          end
          sec.Instance.Visible = anyMatched or titleMatched
          if query ~= "" and (anyMatched or titleMatched) and not sec.Open then
            Atlas.UI.Controls.ToggleFolder(sec, true, false)
          elseif not sec.IgnoreTween and sec.Open then
            Atlas.UI.Controls.RefreshFolder(sec)
          end
        end
      end
    end)
  end

  local function openModal(actionName, titleText, cfgTbl, cfgKey)
    closeActiveModal()
    local vp = getViewportSize()
    local targetW = 450
    local targetH = math.min(540, math.max(320, math.floor(vp.Y * 0.84)))
    if actionName == "Select Position" then
      targetW = 368
      targetH = math.min(560, math.max(340, math.floor(vp.Y * 0.86)))
    elseif actionName == "Configure Stickers" then
      targetW = math.min(520, math.max(340, math.floor(vp.X * 0.84)))
      targetH = math.min(540, math.max(340, math.floor(vp.Y * 0.86)))
    elseif titleText == "Monthly Rewards" then
      targetW = 470
    end
    targetW = math.min(targetW, math.max(300, math.floor(vp.X - 24)))
    local minSz = Vector2.new(math.min(320, targetW), 280)
    local curSz = Vector2.new(targetW, targetH)

    local modal, body, scroll, _, closeBtn = Build.Modal()
    modal.Name = "Modal_" .. tostring(titleText or actionName or "Dialog")
    local modalSafeTop = (T.GetSafeTopInset and T.GetSafeTopInset()) or 0
    local posX = math.clamp(math.floor((vp.X - curSz.X) * 0.5), 8, math.max(8, vp.X - curSz.X - 8))
    local minModalY = math.max(16, modalSafeTop + 6)
    local posY = math.clamp(math.floor(modalSafeTop + ((vp.Y - modalSafeTop) - curSz.Y) * 0.5), minModalY, math.max(minModalY, vp.Y - curSz.Y - 8))
    modal.Position = UDim2.fromOffset(posX, posY)
    modal.Size = UDim2.fromOffset(curSz.X, curSz.Y)

    local function dismissModal()
      pruneModalResources(modal)
      pcall(function() modal:Destroy() end)
      if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
        Atlas.UI.ActiveBeeSelect = nil
      end
    end

    modalMeta[modal] = {
      backdrop = createModalBackdrop(dismissModal),
      body = body,
      scroll = scroll,
      closeBtn = closeBtn,
    }
    modal.AncestryChanged:Connect(function(_, par)
      if par == nil then
        local m = modalMeta[modal]
        if m and m.backdrop then
          local sc = m.backdrop
          m.backdrop = nil
          pcall(function() sc:Destroy() end)
        end
        modalMeta[modal] = nil
      end
    end)

    closeBtn.MouseButton1Click:Connect(dismissModal)

    local mResizeHit = isDesktop and 18 or 28
    local mResize = Instance.new("Frame")
    mResize.Name = "Resize"
    mResize.BackgroundTransparency = 1
    mResize.BorderSizePixel = 0
    mResize.Position = UDim2.new(1, -mResizeHit, 1, -mResizeHit)
    mResize.Size = UDim2.fromOffset(mResizeHit, mResizeHit)
    mResize.ZIndex = 99
    mResize.Parent = modal
    local mgOff = mResizeHit - 18
    for gIdx, off in ipairs({ { 11 + mgOff, 11 + mgOff }, { 6 + mgOff, 11 + mgOff }, { 11 + mgOff, 6 + mgOff } }) do
      local gDot = Instance.new("Frame")
      gDot.Name = "Grip_" .. gIdx
      gDot.BackgroundColor3 = T.TextMuted
      gDot.BackgroundTransparency = 0.3
      gDot.BorderSizePixel = 0
      gDot.Position = UDim2.fromOffset(off[1], off[2])
      gDot.Size = UDim2.fromOffset(3, 3)
      gDot.ZIndex = 100
      T.ApplyCorner(gDot, 2)
      gDot.Parent = mResize
    end
    local mResizeDrag = T.CreateDragDetector(mResize, false, false)
    local mMouseStart = nil
    local mSizeStart = nil
    T.BindDrag(mResize, mResizeDrag, {
      onStart = function(pos)
        mMouseStart = pos
        mSizeStart = Vector2.new(modal.Size.X.Offset, modal.Size.Y.Offset)
      end,
      onMove = function(pos)
        if not pos or not mMouseStart or not mSizeStart then return end
        local curVp = getViewportSize()
        local maxW = math.max(minSz.X, math.floor(curVp.X - 16))
        local maxH = math.max(minSz.Y, math.floor(curVp.Y - 24))
        local w = math.clamp(math.floor(mSizeStart.X + (pos.X - mMouseStart.X)), minSz.X, maxW)
        local h = math.clamp(math.floor(mSizeStart.Y + (pos.Y - mMouseStart.Y)), minSz.Y, maxH)
        modal.Size = UDim2.fromOffset(w, h)
        curSz = Vector2.new(w, h)
      end,
    })

    local bar, _, cBtn = _R[162](modal, titleText or actionName, function(expanded)
      mResize.Visible = expanded
      T.Tween(modal, MAIN_TWEEN, { Size = UDim2.fromOffset(curSz.X, expanded and curSz.Y or 46) })
    end, true)
    if cBtn then cBtn.Visible = false end
    local hClose = Instance.new("TextButton")
    hClose.Name = "HeaderClose"
    hClose.AutoButtonColor = false
    hClose.BackgroundColor3 = T.BgSurface
    hClose.BorderSizePixel = 0
    T.ApplyFont(hClose, "Body")
    hClose.Text = ""
    hClose.Position = UDim2.new(1, -38, 0, 10)
    hClose.Size = UDim2.fromOffset(26, 26)
    hClose.ZIndex = 99
    T.ApplyCorner(hClose, 7)
    local hCloseStroke = T.ApplyStroke(hClose, T.Border, 1, 0.3)
    local hCloseIco = Icons.Create(hClose, "close", 13, T.TextSecondary, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 100,
    })
    hClose.Parent = bar
    pcall(function()
      hClose.MouseEnter:Connect(function()
        T.Tween(hClose, FAST_TWEEN, { BackgroundColor3 = T.DangerSoft })
        if hCloseIco then hCloseIco.ImageColor3 = T.Danger end
        if hCloseStroke then hCloseStroke.Color = T.Danger end
      end)
      hClose.MouseLeave:Connect(function()
        T.Tween(hClose, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
        if hCloseIco then hCloseIco.ImageColor3 = T.TextSecondary end
        if hCloseStroke then hCloseStroke.Color = T.Border end
      end)
    end)
    hClose.MouseButton1Click:Connect(dismissModal)

    -- Parent modal & register ActiveBeeSelect BEFORE builders (Amulet builder may yield)
    Atlas.UI.ActiveBeeSelect = { modal, modalBuilders.Bee, actionName }
    modal.Parent = Atlas.UI.ScreenGui
    if Atlas.Services and Atlas.Services.UserInputService and Atlas.Services.UserInputService.InputBegan then
      pcall(function()
        local escConn = Atlas.Services.UserInputService.InputBegan:Connect(function(inp)
          if inp and inp.KeyCode == Enum.KeyCode.Escape then
            if not (Atlas.State and Atlas.State.CapturingMenuKey) then
              dismissModal()
            end
          end
        end)
        if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
          Atlas.ConnectionManager:Add("modal_escape", escConn)
        end
      end)
    end
    if type(modal) == "userdata" then
      pcall(function()
        local mScale = Instance.new("UIScale")
        mScale.Scale = 0.96
        mScale.Parent = modal
        modal.Position = UDim2.fromOffset(posX + math.floor(curSz.X * 0.02), posY + math.floor(curSz.Y * 0.02))
        T.Tween(mScale, MAIN_TWEEN, { Scale = 1 })
        T.Tween(modal, MAIN_TWEEN, { Position = UDim2.fromOffset(posX, posY) })
        task.delay(0.24, function()
          if mScale and mScale.Parent then pcall(function() mScale:Destroy() end) end
        end)
      end)
    end

    local prevSuppress = Atlas.State and Atlas.State.SuppressConfigSave
    if Atlas.State then Atlas.State.SuppressConfigSave = true end
    local okBuild, buildErr = pcall(function()
      if actionName == "Configure Stickers" and modalBuilders.Stickers then
        modalBuilders.Stickers(scroll, cfgTbl, cfgKey)
      elseif actionName == "Select Position" and modalBuilders.Bee then
        modalBuilders.Bee(scroll, cfgTbl, cfgKey)
      elseif titleText == "Materials" and modalBuilders.Materials then
        modalBuilders.Materials(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Bee Priority" and modalBuilders.RBCBeePriority then
        modalBuilders.RBCBeePriority(scroll, cfgTbl, cfgKey)
      elseif titleText == "RBC Materials" and modalBuilders.RBCMaterials then
        modalBuilders.RBCMaterials(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Upgrades" and modalBuilders.RBCUpgrades then
        modalBuilders.RBCUpgrades(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Boosts" and modalBuilders.SmileyBoosts then
        modalBuilders.SmileyBoosts(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Priority" and modalBuilders.BearPriority then
        modalBuilders.BearPriority(scroll, cfgTbl, cfgKey)
      elseif titleText == "Monthly Rewards" and modalBuilders.Planters then
        modalBuilders.Planters(scroll, cfgTbl, cfgKey)
      elseif actionName == "Beequips To Buy" and modalBuilders.BeequipBuy then
        modalBuilders.BeequipBuy(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Delete" and modalBuilders.BeequipDelete then
        modalBuilders.BeequipDelete(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Mutations" and modalBuilders.Mutations then
        modalBuilders.Mutations(scroll, cfgTbl, cfgKey)
      elseif actionName == "Configure Amulet" and modalBuilders.Amulet then
        modalBuilders.Amulet(scroll, cfgTbl, cfgKey, titleText)
      end
    end)
    if Atlas.State then Atlas.State.SuppressConfigSave = prevSuppress end
    if not okBuild and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
      pcall(Atlas.UI.Console.error, "[Modal]", tostring(buildErr))
    end
    return modal
  end
  Atlas.UI.OpenModal = openModal

  _R[65] = function(buttonLabel, modalTitle, section, cfgTbl, cfgKey, _legacyTag)
    if not (section and section.Box) then
      return nil
    end
    return Atlas.UI.AddButton(tostring(buttonLabel or "Configure"), section, function()
      openModal(buttonLabel, modalTitle, cfgTbl, cfgKey)
    end, { Variant = "secondary", Icon = "sliders_h" })
  end
  Atlas.UI.AddModalButton = _R[65]

  -- --------------------------------------------------------------------------
  -- 11. Shared Modal Data Lists & Amulet Modal Builder
  -- --------------------------------------------------------------------------
  _R[11] = {
    "Blue Drive",
    "Red Drive",
    "White Drive",
    "Glitched Drive",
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

  _R[99] = {
    Gumdrops = 2,
    Stinger = 30,
    Enzymes = 10,
    Glue = 10,
    Oil = 10,
    Snowflake = 3,
    ["Blue Extract"] = 10,
    ["Red Extract"] = 10,
    ["Jelly Beans"] = 1,
    ["Cloud Vial"] = 3,
    ["Tropical Drink"] = 10,
    ["Purple Potion"] = 15,
    ["Super Smoothie"] = 20,
  }

  local function collectAmuletPools(amuletName)
    local amuletDef = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amuletName]
    if not (amuletDef and type(amuletDef.Mods) == "table") then
      return {}
    end
    local out = {}
    for i, item in ipairs(amuletDef.Mods) do
      if item.Pool then
        local poolOut = {
          OrigIndex = i,
          Select = (type(item.Select) == "function") and 2 or item.Select,
          Chance = item.Chance,
          Pool = {},
        }
        for _, sub in ipairs(item.Pool) do
          local cp = Atlas.Utils.DeepCopy(sub)
          if cp.RandomizedParams and cp.Params and cp.Params.Color and cp.Type == "BeeAttack" and cp.Op == "Add" then
            cp.Desc = "+1 Bee Attack"
          else
            local origVal = cp.Value
            cp.Value = (type(origVal) == "table") and (origVal[2] or origVal[1]) or origVal
            cp.Desc = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, cp)
            cp.Value = origVal
          end
          table.insert(poolOut.Pool, cp)
        end
        table.insert(out, poolOut)
      else
        local cp = Atlas.Utils.DeepCopy(item)
        cp.OrigIndex = i
        local origVal = cp.Value
        cp.Value = (type(origVal) == "table") and (origVal[2] or origVal[1]) or origVal
        cp.Desc = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, cp)
        cp.Value = origVal
        table.insert(out, cp)
      end
    end
    return out
  end

  local function addAmuletModControls(host, poolCfg, modKey, minV, maxV, res, showReq, chancePct)
    local isPassive = type(modKey) == "string" and string.find(modKey, "Passive", 1, true) ~= nil
    local cfgRow = poolCfg[modKey]
    if type(cfgRow) ~= "table" then
      cfgRow = isPassive and { false, false } or { false, false, minV }
      poolCfg[modKey] = cfgRow
    end
    local tgl = Atlas.UI.AddToggle(modKey, host, nil, cfgRow, 1, nil, true)
    Atlas.UI.Controls.ToggleSwitch(tgl, cfgRow[1])
    table.insert(host.Objects, tgl.Instance)
    if showReq then
      local req = Atlas.UI.AddToggle("Required", host, nil, cfgRow, 2, nil, true)
      Atlas.UI.Controls.ToggleSwitch(req, cfgRow[2])
      table.insert(host.Objects, req.Instance)
    end
    if not isPassive then
      local sld = Atlas.UI.AddSlider("Minimum", host, nil, minV, maxV, cfgRow, 3, { Left = true, Res = res })
      Atlas.UI.Controls.SetSlider(sld, cfgRow[3], nil, true)
      table.insert(host.Objects, sld.Instance)
    end
    if chancePct then
      local chLbl = Atlas.UI.AddLabel("Roll Chance: " .. tostring(chancePct) .. "%", host, false, { Muted = true, Size = 11 })
      table.insert(host.Objects, chLbl)
    end
  end

  local function buildAmuletPoolsUI(host, cfgMap, pools, isStar)
    local amuletUtils = Atlas.Features and Atlas.Features.AmuletUtils
    for i, item in ipairs(pools or {}) do
      local pIdx = item.OrigIndex or i
      if isStar and pIdx == 1 then
        local desc1 = tostring(item.Desc or "")
        local tail1 = string.match(desc1, "%s(.+)") or desc1
        local modPrefix = amuletUtils and amuletUtils.Modifier(desc1, item.Op) or "+"
        cfgMap.P1 = {
          [modPrefix .. " " .. tail1] = { true, true, type(item.Value) == "table" and item.Value[1] or item.Value },
        }
        continue
      end
      if (isStar and i > 2) or (not isStar and i > 1) then
        local sep = Atlas.UI.AddDivider(host, 10)
        if sep then table.insert(host.Objects, sep) end
      end
      local poolCfg = cfgMap["P" .. pIdx]
      if type(poolCfg) ~= "table" then
        poolCfg = {}
        cfgMap["P" .. pIdx] = poolCfg
      end
      local poolNum = isStar and (pIdx - 1) or pIdx
      local hdrText = item.Pool and ("Pool " .. poolNum .. " - " .. tostring(item.Select) .. " Mod(s)") or ("Pool " .. poolNum)
      local hdr = Atlas.UI.AddLabel(hdrText, host, false, { Color = T.AccentSoft, Size = 14, FontRole = "Heading" })
      table.insert(host.Objects, hdr)
      if item.Pool then
        for _, sub in ipairs(item.Pool) do
          local desc = tostring(sub.Desc or "")
          local minV = type(sub.Value) == "table" and sub.Value[1] or 0
          local maxV = type(sub.Value) == "table" and (sub.Value[2] or sub.Value[1]) or minV
          local res = math.abs(tonumber(sub.Resolution) or 0.01)
          if string.find(desc, "%", 1, true) then
            minV, maxV, res = minV * 100, maxV * 100, res * 100
          end
          if minV < 0 or maxV < 0 then
            minV, maxV = math.abs(minV), math.abs(maxV)
          end
          if minV > maxV then
            minV, maxV = maxV, minV
          end
          local tail = string.match(desc, "%s(.+)") or desc
          local chancePct = nil
          if sub.Chance and sub.Chance ~= 1 then
            chancePct = math.floor(sub.Chance * 1000) / 10
          elseif item.Chance and item.Chance ~= 1 then
            chancePct = math.floor(item.Chance * 1000) / 10
          end
          local modKey = (amuletUtils and amuletUtils.Modifier(desc, sub.Op) or "+") .. " " .. tail
          local showReq = (type(item.Select) == "number" and item.Select > 1)
          if not (host.Box and host.Box.Parent) or (host._buildGen and host._curGen ~= host._buildGen) then return end
          addAmuletModControls(host, poolCfg, modKey, minV, maxV, res, showReq, chancePct)
        end
      else
        local desc = tostring(item.Desc or "")
        local minV = type(item.Value) == "table" and item.Value[1] or 0
        local maxV = type(item.Value) == "table" and (item.Value[2] or item.Value[1]) or minV
        local res = math.abs(tonumber(item.Resolution) or 0.01)
        if string.find(desc, "%", 1, true) then
          minV, maxV, res = minV * 100, maxV * 100, res * 100
        end
        if minV < 0 or maxV < 0 then
          minV, maxV = math.abs(minV), math.abs(maxV)
        end
        if minV > maxV then
          minV, maxV = maxV, minV
        end
        local tail = string.match(desc, "%s(.+)") or desc
        local chancePct = (item.Chance and item.Chance ~= 1) and (math.floor(item.Chance * 1000) / 10) or nil
        local modKey = (amuletUtils and amuletUtils.Modifier(desc, item.Op) or "+") .. " " .. tail
        if not (host.Box and host.Box.Parent) or (host._buildGen and host._curGen ~= host._buildGen) then return end
        addAmuletModControls(host, poolCfg, modKey, minV, maxV, res, chancePct ~= nil, chancePct)
      end
    end
  end

  modalBuilders.Amulet = function(scroll, cfgTbl, cfgKey, amuletTitle)
    local cfgMap = cfgTbl[cfgKey]
    if type(cfgMap) ~= "table" then
      cfgMap = {}
      cfgTbl[cfgKey] = cfgMap
    end
    local tb = findChild(scroll, "TextBox", "TextBox")
    if tb then tb:Destroy() end
    local lay = findChild(scroll, nil, "UIListLayout")
    if lay then lay.Padding = UDim.new(0, 6) end

    local isFixedTier = (string.find(amuletTitle, "King Beetle", 1, true) ~= nil) or (string.find(amuletTitle, "Moon", 1, true) ~= nil)
    local isStar = (string.find(amuletTitle, "Star Amulet", 1, true) ~= nil)
    if not isFixedTier and not cfgMap.Type then
      cfgMap.Type = "Bronze"
    end
    local fullAmuletName = isFixedTier and amuletTitle or (tostring(cfgMap.Type or "Bronze") .. " " .. amuletTitle)
    local pools = collectAmuletPools(fullAmuletName)
    local host = { Box = scroll, Objects = {}, _buildGen = 1, _curGen = 1 }

    local infoCard = Instance.new("Frame")
    infoCard.Name = "AmuletHintCard"
    infoCard.LayoutOrder = nextSectionOrder(host)
    infoCard.Size = UDim2.new(1, 0, 0, 0)
    infoCard.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyCardStyle(infoCard, { Bg = T.BgCard, Border = T.Border, Radius = 8, Padding = 8, LayoutPadding = 4 })
    infoCard.Parent = scroll
    T.CreateText(infoCard, { Order = 1, Text = "You cannot enable more required mods than available in the pool.", Size = 11, Color = T.TextSecondary })
    T.CreateText(infoCard, { Order = 2, Text = "When more optional mods are enabled than slots available, it replaces whenever every rolled mod is wanted.", Size = 11, Color = T.TextSecondary })

    local titleLbl = Atlas.UI.AddLabel(fullAmuletName, host, false, { Color = T.TextPrimary, Size = 16, FontRole = "Heading" })
    titleLbl.Size = UDim2.new(1, 0, 0, 24)

    if not isFixedTier then
      local tiers = { "Bronze", "Silver", "Gold", "Diamond" }
      if amuletTitle ~= "Stick Bug Amulet" then
        table.insert(tiers, "Supreme")
      end
      local tierDd = nil
      local function onTierChange(newTier, oldTier)
        if newTier == oldTier then return end
        host._buildGen = (host._buildGen or 1) + 1
        host._curGen = host._buildGen
        for _, item in ipairs(host.Objects) do
          pcall(function() item:Destroy() end)
        end
        host.Objects = {}
        cfgMap = { Type = newTier }
        cfgTbl[cfgKey] = cfgMap
        if tierDd then tierDd.Value1 = cfgMap end
        titleLbl.Text = tostring(newTier) .. " " .. amuletTitle
        pools = collectAmuletPools(tostring(newTier) .. " " .. amuletTitle)
        local prevSup = Atlas.State and Atlas.State.SuppressConfigSave
        if Atlas.State then Atlas.State.SuppressConfigSave = true end
        buildAmuletPoolsUI(host, cfgMap, pools, isStar)
        if Atlas.State then Atlas.State.SuppressConfigSave = prevSup end
        if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
      end
      tierDd = Atlas.UI.AddDropdown("Amulet Type", host, tiers, nil, onTierChange, cfgMap, "Type", { Full = true })
      tierDd.Button.Text = "Amulet Type: " .. tostring(cfgMap.Type)
    end
    buildAmuletPoolsUI(host, cfgMap, pools, isStar)
  end

  _R[12] = {
    "Bee Bear",
    "Black Bear",
    "Brown Bear",
    "Bucko Bee",
    "Dapper Bear",
    "Gummy Bear",
    "Honey Bee",
    "Mother Bear",
    "Onett",
    "Panda Bear",
    "Polar Bear",
    "Riley Bee",
    "Science Bear",
    "Spirit Bear",
    "Stick Bug",
  }
  if _R[74] then
    table.remove(_R[12], 1)
  end
  return
end
