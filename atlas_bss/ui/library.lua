-- ============================================================================
-- Atlas BSS :: ui/library.lua
-- Atlas Glass UI v4 — Liquid Glass Flexbox Library, Top Pill Bar + Sub-Tabs,
-- Flat Glass Cards, Floating Overlay Popover Dropdowns, Native HSV Picker,
-- Modal Dialog Host & Amulet Modal Builder (Zero Legacy Templates)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local Build = Atlas.UI._build
  local findChild = T.FindChild
  local getViewportSize = T.GetViewportSize
  local getSafeTopInset = T.GetSafeTopInset
  local mainFrame = _R[6] or Atlas.UI.MainFrame
  local isDesktop = (_R[82] == true)
  local wrappedLabels = _R[80] or {}
  _R[80] = wrappedLabels

  local ROW_H = isDesktop and 40 or 44
  local BTN_H = isDesktop and 36 or 40
  local INPUT_H = isDesktop and 36 or 40
  local SLIDER_H = isDesktop and 56 or 62
  local TWO_COL_BREAKPOINT = 700

  local FAST_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  local SPRING_TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  local MAIN_TWEEN = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  Atlas.UI._folderTween = FAST_TWEEN

  local function isInsideContainer(inst, container)
    if not inst or not container then return false end
    local cur = inst
    for _ = 1, 20 do
      if cur == container then return true end
      local okP, par = pcall(function() return cur.Parent end)
      if not okP or not par then break end
      cur = par
    end
    return false
  end

  local function getGuiInsetOffset()
    local ins = Vector2.new(0, 0)
    pcall(function()
      local sg = Atlas.UI and Atlas.UI.ScreenGui
      local ignoreIns = sg and (sg.IgnoreGuiInset == true or (Enum and Enum.ScreenInsets and sg.ScreenInsets == Enum.ScreenInsets.None))
      if ignoreIns then
        local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
        if gs and type(gs.GetGuiInset) == "function" then
          local okI, topL = pcall(gs.GetGuiInset, gs)
          if okI and topL then ins = topL end
        end
      end
    end)
    return ins
  end

  local function getOverlayParent()
    if Atlas.UI and Atlas.UI._overlayLayer and Atlas.UI._overlayLayer.Parent then
      return Atlas.UI._overlayLayer
    end
    return Atlas.UI and Atlas.UI.ScreenGui
  end

  -- Pure geometry helper (also directly unit-testable)
  Atlas.UI.ComputePopoverRect = function(anchorPos, anchorSize, popW, popH, vpSize, safeTop)
    local vpW = (vpSize and vpSize.X > 0) and vpSize.X or 1280
    local vpH = (vpSize and vpSize.Y > 0) and vpSize.Y or 720
    local topMargin = math.max(8, (tonumber(safeTop) or 0) + 6)
    local margin = 8
    local w = math.clamp(math.floor(popW or 240), 180, math.max(180, math.floor(vpW - margin * 2)))
    local maxAvailH = math.max(120, math.floor(vpH - topMargin - margin))
    local h = math.clamp(math.floor(popH or 200), 80, maxAvailH)

    local ax = (anchorPos and anchorPos.X) or (vpW * 0.5 - w * 0.5)
    local ay = (anchorPos and anchorPos.Y) or (vpH * 0.5)
    local aw = (anchorSize and anchorSize.X) or w
    local ah = (anchorSize and anchorSize.Y) or 36

    -- Align right edge with trigger right edge when trigger is narrower or right-aligned, clamped in viewport
    local x = math.floor(ax + aw - w)
    if x < margin then x = math.floor(ax) end
    x = math.clamp(x, margin, math.max(margin, math.floor(vpW - w - margin)))

    local spaceBelow = vpH - (ay + ah + 6) - margin
    local spaceAbove = (ay - 6) - topMargin
    local y, flipped = 0, false
    if spaceBelow >= h or spaceBelow >= spaceAbove then
      y = math.floor(ay + ah + 6)
      if y + h > vpH - margin then
        h = math.max(100, math.floor(vpH - margin - y))
      end
    else
      flipped = true
      if spaceAbove < h then
        h = math.max(100, math.floor(spaceAbove))
      end
      y = math.max(topMargin, math.floor(ay - h - 6))
    end
    return x, y, w, h, flipped
  end

  -- Forward declarations for popover & toggle registries
  local closeActivePopover = function() end
  local hideGlassTooltip = function() end
  local liveToggles = setmetatable({}, { __mode = "k" })
  local liveSliders = setmetatable({}, { __mode = "k" })
  local allTabPages = {}

  -- --------------------------------------------------------------------------
  -- 1. Modal Resource Pruner (Atlas.UI._pruneModalResources)
  -- --------------------------------------------------------------------------
  Atlas.UI._modalMeta = Atlas.UI._modalMeta or setmetatable({}, { __mode = "k" })
  local modalMeta = Atlas.UI._modalMeta

  local function pruneModalResources(modal)
    if not modal then return end
    closeActivePopover()
    hideGlassTooltip()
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
      local strayBackdrop = findChild(Atlas.UI.ScreenGui, "ModalBackdrop")
      if strayBackdrop and (not Atlas.UI.ActiveBeeSelect or Atlas.UI.ActiveBeeSelect[1] == modal) then
        pcall(function() strayBackdrop:Destroy() end)
      end
    end
  end
  Atlas.UI._pruneModalResources = pruneModalResources

  -- --------------------------------------------------------------------------
  -- 2. Responsive Column Reflow + Window Resize Grip & Minimize Controller
  -- --------------------------------------------------------------------------
  local function reflowGridPage(page, winW)
    if not page or not page.gridWrap then return end
    local wantTwo = (page.allowTwoCol == true) and ((winW or 860) >= TWO_COL_BREAKPOINT) and (page.col2HasCards == true)
    if page._isTwoCol == wantTwo then
      return
    end
    page._isTwoCol = wantTwo
    if page.gridLayout then
      page.gridLayout.FillDirection = wantTwo and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
      page.gridLayout.Padding = UDim.new(0, 10)
    end
    if page.col1 then
      page.col1.Size = wantTwo and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)
    end
    if page.col2 then
      page.col2.Size = wantTwo and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)
      page.col2.Visible = (page.col2HasCards == true)
    end
  end

  local function reflowAllPages(winW)
    for _, page in ipairs(allTabPages) do
      reflowGridPage(page, winW)
    end
  end

  local mainResizeHit = isDesktop and 20 or 28
  local resizeHandle = Instance.new("Frame")
  resizeHandle.Name = "Resize"
  resizeHandle.BackgroundTransparency = 1
  resizeHandle.BorderSizePixel = 0
  resizeHandle.Position = UDim2.new(1, -mainResizeHit, 1, -mainResizeHit)
  resizeHandle.Size = UDim2.fromOffset(mainResizeHit, mainResizeHit)
  resizeHandle.ZIndex = 10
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
    dot.ZIndex = 11
    T.ApplyCorner(dot, 2)
    dot.Parent = resizeHandle
  end

  local resizeMouseStart, resizeSizeStart = nil, nil
  T.BindDrag(resizeHandle, nil, {
    onStart = function(pos)
      closeActivePopover()
      hideGlassTooltip()
      resizeMouseStart = pos
      resizeSizeStart = Vector2.new(mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset)
    end,
    onMove = function(pos)
      if not pos or not resizeMouseStart or not resizeSizeStart then return end
      local minSz = _R[88] or Vector2.new(336, 264)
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
        Atlas.UI._searchBox.Visible = (w >= 540)
        Atlas.UI._searchBox.Size = UDim2.fromOffset((w >= 680) and 206 or 146, 28)
      end
      if Atlas.UI._statusPill then
        Atlas.UI._statusPill.Visible = (w >= 460)
      end
      reflowAllPages(w)
    end,
  })

  if Atlas.UI._minimizeBtn then
    Atlas.UI._minimizeBtn.MouseButton1Click:Connect(function()
      closeActivePopover()
      hideGlassTooltip()
      Atlas.UI._isMinimized = not Atlas.UI._isMinimized
      local collapsed = Atlas.UI._isMinimized
      local curSz = _R[89] or Vector2.new(860, 560)
      resizeHandle.Visible = not collapsed
      if Atlas.UI._topNavWrap then Atlas.UI._topNavWrap.Visible = not collapsed end
      if Atlas.UI._contentHost then Atlas.UI._contentHost.Visible = not collapsed end
      if Atlas.UI._minimizeIcon then
        Atlas.UI._minimizeIcon.Image = collapsed and Icons.Ids.plus or Icons.Ids.minus
      end
      T.Tween(mainFrame, MAIN_TWEEN, {
        Size = UDim2.fromOffset(curSz.X, collapsed and 46 or curSz.Y),
      })
    end)
  end

  -- --------------------------------------------------------------------------
  -- 3. Top Pill Bar Navigation + Contextual Sub-Tab Strip + Live Search
  -- --------------------------------------------------------------------------
  local navScroll = Atlas.UI._navScroll or _R[87]
  local contentHost = Atlas.UI._contentHost or mainFrame

  local TAB_ORDER = {
    Home        = { order = 1,  icon = Icons.Ids.home },
    Progression = { order = 2,  icon = Icons.Ids.progression },
    Farming     = { order = 3,  icon = Icons.Ids.farming },
    Combat      = { order = 4,  icon = Icons.Ids.combat },
    Quests      = { order = 5,  icon = Icons.Ids.quests },
    Planters    = { order = 6,  icon = Icons.Ids.planters },
    Toys        = { order = 7,  icon = Icons.Ids.toys },
    RBC         = { order = 8,  icon = Icons.Ids.rbc },
    Webhook     = { order = 9,  icon = Icons.Ids.webhook },
    Config      = { order = 10, icon = Icons.Ids.config },
    Debug       = { order = 11, icon = Icons.Ids.debug },
  }

  local extraTabOrder = 50
  local activeTabRec = nil
  Atlas.UI._tabs = {}

  local function createGridPage(parentHost, namePrefix, allowTwoCol)
    local sc = Instance.new("ScrollingFrame")
    sc.Name = namePrefix .. "_Scroll"
    sc.Active = true
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.Size = UDim2.fromScale(1, 1)
    sc.CanvasSize = UDim2.fromOffset(0, 0)
    sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.ScrollingDirection = Enum.ScrollingDirection.Y
    pcall(function() sc.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    sc.ScrollBarThickness = 4
    sc.ScrollBarImageColor3 = T.Border
    sc.ScrollBarImageTransparency = 0.25
    sc.Visible = false
    sc.ZIndex = 3
    T.ApplyPadding(sc, 4, 8, 12, 2)
    sc.Parent = parentHost

    local gridWrap = Instance.new("Frame")
    gridWrap.Name = "GridWrap"
    gridWrap.BackgroundTransparency = 1
    gridWrap.BorderSizePixel = 0
    gridWrap.AutomaticSize = Enum.AutomaticSize.Y
    gridWrap.Size = UDim2.new(1, 0, 0, 0)
    gridWrap.Parent = sc

    local gridLayout = Instance.new("UIListLayout")
    gridLayout.FillDirection = Enum.FillDirection.Vertical
    gridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Padding = UDim.new(0, 10)
    gridLayout.Parent = gridWrap

    local col1 = Instance.new("Frame")
    col1.Name = "Col1"
    col1.LayoutOrder = 1
    col1.BackgroundTransparency = 1
    col1.BorderSizePixel = 0
    col1.AutomaticSize = Enum.AutomaticSize.Y
    col1.Size = UDim2.new(1, 0, 0, 0)
    col1.Parent = gridWrap
    local c1Lay = Instance.new("UIListLayout")
    c1Lay.SortOrder = Enum.SortOrder.LayoutOrder
    c1Lay.Padding = UDim.new(0, 10)
    c1Lay.Parent = col1

    local col2 = Instance.new("Frame")
    col2.Name = "Col2"
    col2.LayoutOrder = 2
    col2.BackgroundTransparency = 1
    col2.BorderSizePixel = 0
    col2.AutomaticSize = Enum.AutomaticSize.Y
    col2.Size = UDim2.new(1, 0, 0, 0)
    col2.Visible = false
    col2.Parent = gridWrap
    local c2Lay = Instance.new("UIListLayout")
    c2Lay.SortOrder = Enum.SortOrder.LayoutOrder
    c2Lay.Padding = UDim.new(0, 10)
    c2Lay.Parent = col2

    local page = {
      scroll = sc,
      gridWrap = gridWrap,
      gridLayout = gridLayout,
      col1 = col1,
      col2 = col2,
      allowTwoCol = (allowTwoCol == true),
      col2HasCards = false,
      _isTwoCol = nil,
    }
    -- Mark column ownership so AddSection knows when col2 receives a card
    col1:SetAttribute("_atlasGridPageIdx", #allTabPages + 1)
    col2:SetAttribute("_atlasGridPageIdx", #allTabPages + 1)
    col2:SetAttribute("_atlasIsCol2", true)
    table.insert(allTabPages, page)

    local curW = (_R[89] and _R[89].X) or mainFrame.Size.X.Offset
    reflowGridPage(page, curW)
    return page
  end

  local function styleTopPill(rec, isActive)
    if not rec or not rec.button then return end
    if isActive then
      rec.button.BackgroundColor3 = T.Accent
      rec.button.BackgroundTransparency = 0.04
      if rec.grad then
        rec.grad.Enabled = true
        rec.grad.Color = ColorSequence.new({
          ColorSequenceKeypoint.new(0, T.Accent),
          ColorSequenceKeypoint.new(1, T.Accent2),
        })
      end
      if rec.stroke then
        rec.stroke.Color = T.AccentSoft
        rec.stroke.Transparency = 0.15
      end
      if rec.icon then rec.icon.ImageColor3 = T.TextOnAccent end
      if rec.label then
        rec.label.TextColor3 = T.TextOnAccent
        T.ApplyFont(rec.label, "Heading")
      end
    else
      rec.button.BackgroundColor3 = T.BgSurface
      rec.button.BackgroundTransparency = 0.52
      if rec.grad then rec.grad.Enabled = false end
      if rec.stroke then
        rec.stroke.Color = T.BorderSubtle
        rec.stroke.Transparency = 0.58
      end
      if rec.icon then rec.icon.ImageColor3 = T.TextSecondary end
      if rec.label then
        rec.label.TextColor3 = T.TextSecondary
        T.ApplyFont(rec.label, "Medium")
      end
    end
  end

  local function styleSubTabPill(subRec, isActive, hasSearchHit)
    if not subRec or not subRec.button then return end
    if isActive then
      subRec.button.BackgroundColor3 = T.AccentDim
      subRec.button.BackgroundTransparency = 0.10
      if subRec.stroke then
        subRec.stroke.Color = T.Accent
        subRec.stroke.Transparency = 0.18
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.AccentSoft end
      if subRec.label then
        subRec.label.TextColor3 = T.TextPrimary
        T.ApplyFont(subRec.label, "Heading")
      end
    elseif hasSearchHit then
      subRec.button.BackgroundColor3 = T.InfoSoft
      subRec.button.BackgroundTransparency = 0.28
      if subRec.stroke then
        subRec.stroke.Color = T.Cyan
        subRec.stroke.Transparency = 0.35
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.Cyan end
      if subRec.label then
        subRec.label.TextColor3 = T.TextPrimary
        T.ApplyFont(subRec.label, "Medium")
      end
    else
      subRec.button.BackgroundColor3 = T.BgSubCard
      subRec.button.BackgroundTransparency = 0.48
      if subRec.stroke then
        subRec.stroke.Color = T.BorderSubtle
        subRec.stroke.Transparency = 0.56
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.TextMuted end
      if subRec.label then
        subRec.label.TextColor3 = T.TextSecondary
        T.ApplyFont(subRec.label, "Medium")
      end
    end
  end

  Atlas.UI._refreshActiveTab = function()
    for _, tabRec in pairs(Atlas.UI._tabs) do
      if tabRec then
        styleTopPill(tabRec, tabRec == activeTabRec)
        for _, st in ipairs(tabRec.subTabs or {}) do
          styleSubTabPill(st, st == tabRec.activeSubTab, st._searchMatched)
        end
      end
    end
  end

  local searchTextCache = setmetatable({}, { __mode = "k" })
  local function extractInstSearchText(inst)
    if not inst then return "" end
    local cached = searchTextCache[inst]
    if cached ~= nil then return cached end
    local parts = {}
    local function visit(obj, depth)
      if depth > 4 then return end
      local cn = obj.ClassName
      if cn == "TextLabel" or cn == "TextButton" or cn == "TextBox" then
        local txt = obj.Text
        if type(txt) == "string" and txt ~= "" and txt ~= "?" then
          table.insert(parts, txt)
        end
        if cn == "TextBox" and type(obj.PlaceholderText) == "string" and obj.PlaceholderText ~= "" then
          table.insert(parts, obj.PlaceholderText)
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
    if res ~= "" then searchTextCache[inst] = res end
    return res
  end

  local function collectTabColumns(tabRec)
    local map = {}
    if not tabRec then return map end
    if tabRec.defaultPage then
      map[tabRec.defaultPage.col1] = tabRec.defaultPage
      if tabRec.defaultPage.col2 then map[tabRec.defaultPage.col2] = tabRec.defaultPage end
    end
    for _, st in ipairs(tabRec.subTabs or {}) do
      if st.page then
        map[st.page.col1] = st
        if st.page.col2 then map[st.page.col2] = st end
      end
    end
    return map
  end

  local function applyActiveTabSearch(rawQuery)
    local query = string.lower((tostring(rawQuery or ""):gsub("^%s+", ""):gsub("%s+$", "")))
    if Atlas.UI._clearSearchBtn then
      Atlas.UI._clearSearchBtn.Visible = (query ~= "")
    end
    if type(Atlas.UI.Sections) ~= "table" or not activeTabRec then
      return
    end
    local colOwner = collectTabColumns(activeTabRec)
    local subTabHits = {}

    for _, sec in ipairs(Atlas.UI.Sections) do
      local owner = sec and sec.ParentFrame and colOwner[sec.ParentFrame]
      if sec and sec.Instance and owner then
        if query == "" then
          if sec._savedInstanceVis ~= nil then
            sec.Instance.Visible = sec._savedInstanceVis
            sec._savedInstanceVis = nil
          end
          if sec._searchHidden then
            for child in pairs(sec._searchHidden) do
              if child and child.Parent then pcall(function() child.Visible = true end) end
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
            if type(owner) == "table" and owner.isSubTab then
              subTabHits[owner] = true
            end
            if sec._preSearchOpen == nil then
              sec._preSearchOpen = (sec.Open == true)
            end
            if not sec.Open then
              Atlas.UI.Controls.ToggleFolder(sec, true, false)
            end
          end
        end
      end
    end

    -- Highlight sub-tabs containing search matches; auto-switch if current sub-tab has 0 matches
    if #(activeTabRec.subTabs or {}) > 0 then
      local firstHit = nil
      for _, st in ipairs(activeTabRec.subTabs) do
        local hit = (query ~= "") and (subTabHits[st] == true)
        st._searchMatched = hit
        if hit and not firstHit then firstHit = st end
        styleSubTabPill(st, st == activeTabRec.activeSubTab, hit)
      end
      if query ~= "" and firstHit and activeTabRec.activeSubTab and not subTabHits[activeTabRec.activeSubTab] then
        activeTabRec.SelectSubTab(firstHit.name)
      end
    end
  end
  Atlas.UI.ApplySearchFilter = applyActiveTabSearch

  if Atlas.UI._searchInput then
    Atlas.UI._searchInput.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then return end
      applyActiveTabSearch(Atlas.UI._searchInput.Text)
    end)
  end
  if Atlas.UI._clearSearchBtn and Atlas.UI._searchInput then
    Atlas.UI._clearSearchBtn.MouseButton1Click:Connect(function()
      Atlas.UI._searchInput.Text = ""
      applyActiveTabSearch("")
    end)
  end

  Atlas.UI.AddTab = function(name, _legacyOrder, icon, twoColumns, isDefault)
    local nameStr = tostring(name or "Tab")
    local meta = TAB_ORDER[nameStr]
    local itemOrder, defaultIcon
    if meta then
      itemOrder, defaultIcon = meta.order, meta.icon
    else
      extraTabOrder = extraTabOrder + 1
      itemOrder, defaultIcon = extraTabOrder, Icons.Ids.layers
    end

    -- Top Pill Capsule Button
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = nameStr .. "TabPill"
    tabBtn.LayoutOrder = itemOrder
    tabBtn.AutoButtonColor = false
    tabBtn.BorderSizePixel = 0
    tabBtn.Text = ""
    tabBtn.AutomaticSize = Enum.AutomaticSize.X
    tabBtn.Size = UDim2.fromOffset(0, 28)
    tabBtn.ZIndex = 6
    T.ApplyCorner(tabBtn, 999)
    T.ApplyPadding(tabBtn, 0, 12, 0, 10)
    local pillStroke = T.ApplyStroke(tabBtn, T.BorderSubtle, 1, 0.58)
    local pillGrad = Instance.new("UIGradient")
    pillGrad.Rotation = 0
    pillGrad.Enabled = false
    pillGrad.Parent = tabBtn

    local pLay = Instance.new("UIListLayout")
    pLay.FillDirection = Enum.FillDirection.Horizontal
    pLay.VerticalAlignment = Enum.VerticalAlignment.Center
    pLay.SortOrder = Enum.SortOrder.LayoutOrder
    pLay.Padding = UDim.new(0, 6)
    pLay.Parent = tabBtn

    local resolvedIcon = (meta and defaultIcon) or Icons.Get(icon or defaultIcon, defaultIcon or "")
    local ico = Icons.Create(tabBtn, resolvedIcon, 14, T.TextSecondary, { Name = "Icon", ZIndex = 7 })
    ico.LayoutOrder = 1

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.LayoutOrder = 2
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Medium")
    lbl.Text = nameStr
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.NavItem
    lbl.AutomaticSize = Enum.AutomaticSize.X
    lbl.Size = UDim2.fromOffset(0, 20)
    lbl.ZIndex = 7
    lbl.Parent = tabBtn

    -- Tab Page Container inside ContentHost
    local pageContainer = Instance.new("Frame")
    pageContainer.Name = nameStr .. "Page"
    pageContainer.BackgroundTransparency = 1
    pageContainer.BorderSizePixel = 0
    pageContainer.Size = UDim2.fromScale(1, 1)
    pageContainer.Visible = false
    pageContainer.ZIndex = 3
    pageContainer.Parent = contentHost

    -- Contextual Sub-Tab Strip (hidden until tabRec.AddSubTab is called)
    local subBarWrap = Instance.new("Frame")
    subBarWrap.Name = "SubTabStrip"
    subBarWrap.BackgroundTransparency = 1
    subBarWrap.BorderSizePixel = 0
    subBarWrap.Position = UDim2.fromOffset(0, 0)
    subBarWrap.Size = UDim2.new(1, 0, 0, 34)
    subBarWrap.Visible = false
    subBarWrap.ZIndex = 4
    subBarWrap.Parent = pageContainer

    local subBarScroll = Instance.new("ScrollingFrame")
    subBarScroll.Name = "SubTabScroll"
    subBarScroll.Active = true
    subBarScroll.BackgroundTransparency = 1
    subBarScroll.BorderSizePixel = 0
    subBarScroll.Size = UDim2.fromScale(1, 1)
    subBarScroll.CanvasSize = UDim2.fromOffset(0, 0)
    subBarScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
    subBarScroll.ScrollingDirection = Enum.ScrollingDirection.X
    pcall(function() subBarScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    subBarScroll.ScrollBarThickness = 0
    subBarScroll.ZIndex = 4
    T.ApplyPadding(subBarScroll, 2, 4, 2, 2)
    local stLay = Instance.new("UIListLayout")
    stLay.FillDirection = Enum.FillDirection.Horizontal
    stLay.VerticalAlignment = Enum.VerticalAlignment.Center
    stLay.SortOrder = Enum.SortOrder.LayoutOrder
    stLay.Padding = UDim.new(0, 6)
    stLay.Parent = subBarScroll
    subBarScroll.Parent = subBarWrap

    local pagesHost = Instance.new("Frame")
    pagesHost.Name = "PagesHost"
    pagesHost.BackgroundTransparency = 1
    pagesHost.BorderSizePixel = 0
    pagesHost.Position = UDim2.fromOffset(0, 0)
    pagesHost.Size = UDim2.fromScale(1, 1)
    pagesHost.ZIndex = 3
    pagesHost.Parent = pageContainer

    local defaultPage = createGridPage(pagesHost, nameStr .. "_Default", twoColumns == true)
    defaultPage.scroll.Visible = true

    local rec = {
      name = nameStr,
      button = tabBtn,
      grad = pillGrad,
      stroke = pillStroke,
      icon = ico,
      label = lbl,
      container = pageContainer,
      subBarWrap = subBarWrap,
      subBarScroll = subBarScroll,
      pagesHost = pagesHost,
      defaultPage = defaultPage,
      twoColumns = (twoColumns == true),
      subTabs = {},
      subTabsByName = {},
      activeSubTab = nil,
      col1 = defaultPage.col1,
      col2 = defaultPage.col2,
    }

    local function selectSubTab(subName)
      local target = rec.subTabsByName[subName]
      if not target then return end
      closeActivePopover()
      hideGlassTooltip()
      defaultPage.scroll.Visible = false
      for _, st in ipairs(rec.subTabs) do
        local on = (st == target)
        st.page.scroll.Visible = on
        styleSubTabPill(st, on, st._searchMatched)
      end
      rec.activeSubTab = target
    end
    rec.SelectSubTab = selectSubTab

    rec.AddSubTab = function(subName, subIcon, makeDefault)
      local sName = tostring(subName or ("Sub" .. tostring(#rec.subTabs + 1)))
      if rec.subTabsByName[sName] then
        local existing = rec.subTabsByName[sName]
        return existing.page.col1, existing.page.col2, existing
      end

      if not subBarWrap.Visible then
        subBarWrap.Visible = true
        pagesHost.Position = UDim2.fromOffset(0, 38)
        pagesHost.Size = UDim2.new(1, 0, 1, -38)
        defaultPage.scroll.Visible = false
      end

      local sBtn = Instance.new("TextButton")
      sBtn.Name = "SubTab_" .. sName
      sBtn.LayoutOrder = #rec.subTabs + 1
      sBtn.AutoButtonColor = false
      sBtn.BorderSizePixel = 0
      sBtn.Text = ""
      sBtn.AutomaticSize = Enum.AutomaticSize.X
      sBtn.Size = UDim2.fromOffset(0, 26)
      sBtn.ZIndex = 5
      T.ApplyCorner(sBtn, 8)
      T.ApplyPadding(sBtn, 0, 10, 0, 10)
      local sStroke = T.ApplyStroke(sBtn, T.BorderSubtle, 1, 0.56)

      local sbLay = Instance.new("UIListLayout")
      sbLay.FillDirection = Enum.FillDirection.Horizontal
      sbLay.VerticalAlignment = Enum.VerticalAlignment.Center
      sbLay.SortOrder = Enum.SortOrder.LayoutOrder
      sbLay.Padding = UDim.new(0, 5)
      sbLay.Parent = sBtn

      local sIco = nil
      if subIcon then
        sIco = Icons.Create(sBtn, subIcon, 12, T.TextMuted, { Name = "Icon", ZIndex = 6 })
        sIco.LayoutOrder = 1
      end
      local sLbl = Instance.new("TextLabel")
      sLbl.Name = "Label"
      sLbl.LayoutOrder = 2
      sLbl.BackgroundTransparency = 1
      T.ApplyFont(sLbl, "Medium")
      sLbl.Text = sName
      sLbl.TextColor3 = T.TextSecondary
      sLbl.TextSize = T.Sizes.SubTab
      sLbl.AutomaticSize = Enum.AutomaticSize.X
      sLbl.Size = UDim2.fromOffset(0, 18)
      sLbl.ZIndex = 6
      sLbl.Parent = sBtn
      sBtn.Parent = subBarScroll

      local sPage = createGridPage(pagesHost, nameStr .. "_" .. sName, rec.twoColumns)
      local stRec = {
        isSubTab = true,
        name = sName,
        button = sBtn,
        stroke = sStroke,
        icon = sIco,
        label = sLbl,
        page = sPage,
        _searchMatched = false,
      }
      table.insert(rec.subTabs, stRec)
      rec.subTabsByName[sName] = stRec

      sBtn.MouseButton1Click:Connect(function()
        selectSubTab(sName)
      end)
      pcall(function()
        sBtn.MouseEnter:Connect(function()
          if rec.activeSubTab ~= stRec then
            T.Tween(sBtn, FAST_TWEEN, { BackgroundColor3 = T.BgHover, BackgroundTransparency = 0.25 })
            sLbl.TextColor3 = T.TextPrimary
          end
        end)
        sBtn.MouseLeave:Connect(function()
          if rec.activeSubTab ~= stRec then
            styleSubTabPill(stRec, false, stRec._searchMatched)
          end
        end)
      end)

      if makeDefault or #rec.subTabs == 1 then
        selectSubTab(sName)
      else
        styleSubTabPill(stRec, false, false)
      end
      return sPage.col1, sPage.col2, stRec
    end

    local function activateTab()
      if activeTabRec == rec then return end
      closeActivePopover()
      hideGlassTooltip()
      if Atlas.UI._searchInput and Atlas.UI._searchInput.Text ~= "" then
        applyActiveTabSearch("")
      end
      if activeTabRec then
        activeTabRec.container.Visible = false
        styleTopPill(activeTabRec, false)
      end
      styleTopPill(rec, true)
      rec.container.Visible = true
      activeTabRec = rec
      _R[79] = tabBtn
      _R[77] = defaultPage.scroll
      _R[78] = nil
      if Atlas.UI._searchInput and Atlas.UI._searchInput.Text ~= "" then
        applyActiveTabSearch(Atlas.UI._searchInput.Text)
      end
    end
    rec.activate = activateTab

    pcall(function()
      tabBtn.MouseEnter:Connect(function()
        if activeTabRec ~= rec then
          T.Tween(tabBtn, FAST_TWEEN, { BackgroundColor3 = T.BgHover, BackgroundTransparency = 0.24 })
          lbl.TextColor3 = T.TextPrimary
          ico.ImageColor3 = T.TextPrimary
        end
      end)
      tabBtn.MouseLeave:Connect(function()
        if activeTabRec ~= rec then
          styleTopPill(rec, false)
        end
      end)
    end)
    tabBtn.MouseButton1Click:Connect(activateTab)

    styleTopPill(rec, false)
    Atlas.UI._tabs[nameStr] = rec
    tabBtn.Parent = navScroll
    if isDefault then
      activateTab()
    end

    return defaultPage.col1, rec, defaultPage.col2
  end

  Atlas.UI.SelectTab = function(tabName, subTabName)
    local t = Atlas.UI._tabs and Atlas.UI._tabs[tabName]
    if t and type(t.activate) == "function" then
      t.activate()
      if subTabName and type(t.SelectSubTab) == "function" then
        t.SelectSubTab(subTabName)
      end
    end
  end

  -- --------------------------------------------------------------------------
  -- 4. Flat Liquid Glass Cards (AddSection — Native AutomaticSize.Y!)
  -- --------------------------------------------------------------------------
  Atlas.UI.Sections = Atlas.UI.Sections or {}
  local sectionOrderByParent = setmetatable({}, { __mode = "k" })

  local function markColumnPopulated(targetParent)
    if not targetParent then return end
    local okIdx, pageIdx = pcall(function() return targetParent:GetAttribute("_atlasGridPageIdx") end)
    local okC2, isC2 = pcall(function() return targetParent:GetAttribute("_atlasIsCol2") end)
    if okIdx and type(pageIdx) == "number" and allTabPages[pageIdx] then
      local page = allTabPages[pageIdx]
      if okC2 and isC2 == true then
        page.col2HasCards = true
        local curW = (_R[89] and _R[89].X) or mainFrame.Size.X.Offset
        page._isTwoCol = nil
        reflowGridPage(page, curW)
      end
    end
  end

  Atlas.UI.AddSection = function(title, col1, col2, opts)
    local titleStr = tostring(title or "")
    local startOpen = not (opts and opts.Collapsed == true)
    local section = { Dropdowns = {}, Title = titleStr, Open = startOpen }

    local card = Instance.new("Frame")
    card.Name = titleStr .. "Card"
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Size = UDim2.new(1, 0, 0, 0)
    card.ZIndex = 4
    T.ApplyGlass(card, (opts and opts.Tier) or "card", { Radius = T.Radius.Card })

    local cardLay = Instance.new("UIListLayout")
    cardLay.SortOrder = Enum.SortOrder.LayoutOrder
    cardLay.Padding = UDim.new(0, 0)
    cardLay.Parent = card

    -- Card Header (38px clickable collapse bar)
    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "Header"
    headerBtn.LayoutOrder = 1
    headerBtn.AutoButtonColor = false
    headerBtn.BackgroundTransparency = 1
    headerBtn.BorderSizePixel = 0
    headerBtn.Text = ""
    headerBtn.Size = UDim2.new(1, 0, 0, 38)
    headerBtn.ZIndex = 5
    headerBtn.Parent = card

    local titleLeft = 12
    local customAccent = opts and opts.Accent or nil
    if opts and opts.Icon then
      local icoCol = customAccent or T.Accent
      local badgeBg = customAccent and Color3.fromRGB(24, 34, 52) or T.AccentDim
      local tile, icoImg = Icons.Create(headerBtn, opts.Icon, 13, icoCol, {
        Name = "HeaderIcon",
        Badge = true,
        BadgePadding = 4,
        Radius = 7,
        BadgeBg = badgeBg,
        BadgeBorder = icoCol,
      })
      tile.AnchorPoint = Vector2.new(0, 0.5)
      tile.Position = UDim2.new(0, 10, 0.5, 0)
      tile.ZIndex = 6
      if not customAccent and Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { tile, T.AccentDim, role = "dim" })
        table.insert(Atlas.UI.Elements.uicolor, { icoImg, T.Accent, prop = "ImageColor3" })
      end
      titleLeft = 38
    else
      local dot = Instance.new("Frame")
      dot.Name = "AccentDot"
      dot.BackgroundColor3 = customAccent or T.Accent
      dot.BorderSizePixel = 0
      dot.AnchorPoint = Vector2.new(0, 0.5)
      dot.Position = UDim2.new(0, 12, 0.5, 0)
      dot.Size = UDim2.fromOffset(6, 6)
      dot.ZIndex = 6
      T.ApplyCorner(dot, 999)
      dot.Parent = headerBtn
      if not customAccent and Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { dot, T.Accent })
      end
      titleLeft = 24
    end

    local rightPad = 32
    if opts and opts.Badge and Atlas.UI.Components and Atlas.UI.Components.CreateBadge then
      local badge = Atlas.UI.Components.CreateBadge(headerBtn, {
        Name = "CardBadge",
        Text = opts.Badge,
        Variant = opts.BadgeVariant or "neutral",
        Width = opts.BadgeWidth,
        Height = 20,
        FontRole = opts.BadgeFontRole or "Mono",
      })
      if badge then
        badge.AnchorPoint = Vector2.new(1, 0.5)
        badge.Position = UDim2.new(1, -32, 0.5, 0)
        badge.ZIndex = 6
        rightPad = (tonumber(opts.BadgeWidth) or 68) + 42
      end
    end

    local hdrTitle = Instance.new("TextLabel")
    hdrTitle.Name = "Title"
    hdrTitle.BackgroundTransparency = 1
    T.ApplyFont(hdrTitle, "Heading")
    hdrTitle.Text = string.upper(titleStr)
    hdrTitle.TextColor3 = T.TextPrimary
    hdrTitle.TextSize = 11
    hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
    hdrTitle.TextTruncate = Enum.TextTruncate.AtEnd
    hdrTitle.Position = UDim2.fromOffset(titleLeft, 0)
    hdrTitle.Size = UDim2.new(1, -(titleLeft + rightPad), 1, 0)
    hdrTitle.ZIndex = 6
    hdrTitle.Parent = headerBtn

    local chev = Icons.Create(headerBtn, "chevron_right", 13, T.TextMuted, {
      Name = "Chevron",
      AnchorPoint = Vector2.new(1, 0.5),
      Position = UDim2.new(1, -10, 0.5, 0),
      ZIndex = 6,
    })
    chev.Rotation = startOpen and 90 or 0

    -- Subtle divider between header & body
    local divider = Instance.new("Frame")
    divider.Name = "HeaderRule"
    divider.LayoutOrder = 2
    divider.BackgroundColor3 = T.BorderSubtle
    divider.BackgroundTransparency = 0.42
    divider.BorderSizePixel = 0
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Visible = startOpen
    divider.ZIndex = 5
    T.BindRole(divider, "BackgroundColor3", "BorderSubtle")
    divider.Parent = card

    -- Body Container (Native AutomaticSize.Y + UIListLayout — ZERO manual height math!)
    local box = Instance.new("Frame")
    box.Name = "Box"
    box.LayoutOrder = 3
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.Size = UDim2.new(1, 0, 0, 0)
    box.Visible = startOpen
    box.ZIndex = 5
    T.ApplyPadding(box, 8, 10, 10, 10)
    local bLay = Instance.new("UIListLayout")
    bLay.SortOrder = Enum.SortOrder.LayoutOrder
    bLay.Padding = UDim.new(0, 6)
    bLay.Parent = box
    box.Parent = card

    local targetParent = col2 or col1
    if targetParent then
      local nextOrd = (sectionOrderByParent[targetParent] or 0) + 1
      sectionOrderByParent[targetParent] = nextOrd
      card.LayoutOrder = (opts and opts.LayoutOrder) or nextOrd
      card.Parent = targetParent
      markColumnPopulated(targetParent)
    end

    headerBtn.MouseButton1Click:Connect(function()
      Atlas.UI.Controls.ToggleFolder(section, not section.Open, true)
    end)

    section.Instance = card
    section.Header = headerBtn
    section.Indicator = chev
    section.Frame = divider
    section.Box = box
    section.ParentFrame = targetParent
    section.TitleLabel = hdrTitle
    table.insert(Atlas.UI.Sections, section)
    return section
  end

  Atlas.UI.Controls.ToggleFolder = function(section, open, animate)
    if not (section and section.Instance) then return end
    if open and section.OnFirstOpen then
      local firstOpen = section.OnFirstOpen
      section.OnFirstOpen = nil
      if type(firstOpen) == "function" then
        pcall(firstOpen)
      elseif type(firstOpen) == "table" and type(firstOpen[1]) == "function" then
        pcall(firstOpen[1], table.unpack(firstOpen, 2))
      end
    end
    section.Open = (open == true)
    if section.Frame then section.Frame.Visible = section.Open end
    if section.Box then section.Box.Visible = section.Open end
    local targetRot = section.Open and 90 or 0
    if section.Indicator then
      if animate then
        T.Tween(section.Indicator, FAST_TWEEN, { Rotation = targetRot })
      else
        section.Indicator.Rotation = targetRot
      end
    end
  end

  -- With native AutomaticSize.Y, RefreshFolder only ensures safety for legacy callers
  Atlas.UI.Controls.RefreshFolder = function(_section, _instant)
    return
  end

  Atlas.UI.Controls.RefreshAllOpenFolders = function(_onlyParentFrame)
    return
  end

  -- --------------------------------------------------------------------------
  -- 5. Core Glass Widgets: Divider, Label, Button, Tooltip, Toggle, TextBox, Keybind
  -- --------------------------------------------------------------------------
  local function nextSectionOrder(section)
    if type(section) ~= "table" then return 0 end
    local n = (section._nextOrder or 0) + 1
    section._nextOrder = n
    return n
  end

  Atlas.UI.AddDivider = function(section, height, opts)
    if not (section and section.Box) then return nil end
    local titleArg = opts and opts.Title or nil
    local sep = Build.Divider(titleArg)
    sep.LayoutOrder = nextSectionOrder(section)
    if not titleArg and height then
      sep.Size = UDim2.new(1, 0, 0, tonumber(height) or 10)
    end
    if opts and opts.Line == false then
      local ln = findChild(sep, "Line", "Frame")
      if ln then ln.Visible = false end
    end
    sep.Parent = section.Box
    return sep
  end
  Atlas.UI.AddSeparator = Atlas.UI.AddDivider

  Atlas.UI.AddLabel = function(text, section, wrap, opts)
    if not (section and section.Box) then return nil end
    local textStr = tostring(text or "")
    local label = Build.Label(textStr, {
      Size = (opts and opts.Size) or T.Sizes.Control,
      FontRole = (opts and opts.FontRole) or "Body",
      Color = (opts and opts.Color) or ((opts and opts.Accent) and T.AccentSoft or ((opts and opts.Muted) and T.TextMuted or T.TextSecondary)),
      Align = (opts and opts.Align) or Enum.TextXAlignment.Left,
      Wrap = (wrap ~= false),
    })
    label.LayoutOrder = nextSectionOrder(section)
    if opts and opts.RichText then label.RichText = true end
    if not wrap then
      label.TextWrapped = false
      label.TextTruncate = Enum.TextTruncate.AtEnd
      label.AutomaticSize = Enum.AutomaticSize.None
      label.Size = UDim2.new(1, 0, 0, math.max(20, (opts and opts.Size and (opts.Size + 8)) or 22))
    else
      label.AutomaticSize = Enum.AutomaticSize.Y
      label.Size = UDim2.new(1, 0, 0, 0)
      local list = wrappedLabels[section]
      if type(list) ~= "table" then list = {}; wrappedLabels[section] = list end
      table.insert(list, label)
    end
    label.Parent = section.Box
    return label
  end

  Atlas.UI.AddButton = function(text, section, cb, opts)
    if not (section and section.Box) then return nil end
    local labelStr = tostring(text or "")
    local variant = (opts and opts.Variant) or "secondary"

    local button = Instance.new("TextButton")
    button.Name = "GlassButton"
    button.LayoutOrder = nextSectionOrder(section)
    button.AutoButtonColor = false
    button.BorderSizePixel = 0
    T.ApplyFont(button, "Heading")
    button.Text = labelStr
    button.TextSize = T.Sizes.Control
    button.TextTruncate = Enum.TextTruncate.AtEnd
    button.TextXAlignment = (opts and opts.Align) or Enum.TextXAlignment.Center
    button.Size = (opts and opts.Width) and UDim2.fromOffset(opts.Width, BTN_H) or UDim2.new(1, 0, 0, BTN_H)
    button.ZIndex = 5

    local btnPadL = (opts and opts.Icon) and 34 or 12
    local btnPadR = (opts and tonumber(opts.RightPad)) or 12
    T.ApplyPadding(button, 0, btnPadR, 0, btnPadL)

    local stroke
    if variant == "primary" then
      T.ApplyCorner(button, T.Radius.Control)
      button.BackgroundColor3 = T.Accent
      button.BackgroundTransparency = 0.04
      button.TextColor3 = T.TextOnAccent
      T.ApplyAccentGradient(button, 0)
      stroke = T.ApplyStroke(button, T.AccentSoft, 1, 0.25)
      table.insert(Atlas.UI.Elements.uicolor, { button, T.Accent })
      table.insert(Atlas.UI.Elements.uicolor, { button, T.TextOnAccent, role = "onAccent", prop = "TextColor3" })
      table.insert(Atlas.UI.Elements.uicolor, { stroke, T.AccentSoft, role = "stroke" })
    elseif variant == "danger" then
      T.ApplyCorner(button, T.Radius.Control)
      button.BackgroundColor3 = T.DangerSoft
      button.BackgroundTransparency = 0.14
      button.TextColor3 = T.Danger
      stroke = T.ApplyStroke(button, T.Danger, 1, 0.35)
    elseif variant == "ghost" then
      T.ApplyCorner(button, T.Radius.Control)
      button.BackgroundColor3 = T.BgCard
      button.BackgroundTransparency = 0.45
      button.TextColor3 = T.TextSecondary
      stroke = T.ApplyStroke(button, T.BorderSubtle, 1, 0.48)
      T.BindRole(button, "BackgroundColor3", "BgCard")
      T.BindRole(stroke, "Color", "BorderSubtle")
    else
      T.ApplyGlass(button, "pill", { Radius = T.Radius.Control, Alpha = 0.24, NoSheen = true })
      button.TextColor3 = T.TextPrimary
      stroke = findChild(button, nil, "UIStroke")
    end

    if opts and opts.Icon then
      local icoCol = (variant == "primary") and T.TextOnAccent or ((variant == "danger") and T.Danger or T.AccentSoft)
      local bIco = Icons.Create(button, opts.Icon, 14, icoCol, {
        Name = "BtnIcon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12 - btnPadL, 0.5, 0),
        ZIndex = 6,
      })
      if variant == "primary" then
        table.insert(Atlas.UI.Elements.uicolor, { bIco, T.TextOnAccent, role = "onAccent", prop = "ImageColor3" })
      elseif variant == "secondary" or variant == "ghost" then
        table.insert(Atlas.UI.Elements.uicolor, { bIco, T.AccentSoft, role = "soft", prop = "ImageColor3" })
      end
    end

    pcall(function()
      button.MouseEnter:Connect(function()
        if variant == "primary" then
          T.Tween(button, FAST_TWEEN, { BackgroundTransparency = 0 })
        elseif variant == "danger" then
          T.Tween(button, FAST_TWEEN, { BackgroundTransparency = 0.04 })
        else
          T.Tween(button, FAST_TWEEN, { BackgroundColor3 = T.BgHover, BackgroundTransparency = 0.12 })
          if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.25 }) end
        end
      end)
      button.MouseLeave:Connect(function()
        if variant == "primary" then
          T.Tween(button, FAST_TWEEN, { BackgroundTransparency = 0.04 })
        elseif variant == "danger" then
          T.Tween(button, FAST_TWEEN, { BackgroundTransparency = 0.14 })
        elseif variant == "ghost" then
          T.Tween(button, FAST_TWEEN, { BackgroundColor3 = T.BgCard, BackgroundTransparency = 0.45 })
          if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.BorderSubtle, Transparency = 0.48 }) end
        else
          T.Tween(button, FAST_TWEEN, { BackgroundColor3 = T.BgSurface, BackgroundTransparency = 0.24 })
          if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Transparency = 0.52 }) end
        end
      end)
    end)

    button.MouseButton1Click:Connect(function()
      if type(cb) == "function" then cb() end
    end)
    button.Parent = section.Box
    return button
  end

  -- Liquid Glass Tooltip Popover (inside OverlayLayer)
  local tipFrame, tipTitle, tipBody, tipAnchor, tipToken = nil, nil, nil, nil, 0
  hideGlassTooltip = function()
    tipToken = tipToken + 1
    tipAnchor = nil
    if tipFrame then
      tipFrame.Visible = false
      tipFrame.Parent = nil
    end
  end

  local function showGlassTooltip(anchorInst, titleStr, bodyStr)
    local overlay = getOverlayParent()
    if not (overlay and anchorInst) then return end
    tipToken = tipToken + 1
    if not tipFrame then
      local f = Instance.new("Frame")
      f.Name = "AtlasGlassTooltip"
      f.AutomaticSize = Enum.AutomaticSize.Y
      f.ZIndex = 195
      T.ApplyGlass(f, "popover", { Radius = 10, Alpha = 0.04 })
      T.ApplyPadding(f, 8, 10, 8, 10)
      local lay = Instance.new("UIListLayout")
      lay.SortOrder = Enum.SortOrder.LayoutOrder
      lay.Padding = UDim.new(0, 3)
      lay.Parent = f

      local tl = T.CreateText(f, { Name = "TipTitle", Order = 1, FontRole = "Heading", Size = 12, Color = T.TextPrimary, Truncate = true, Height = 16 })
      tl.ZIndex = 196
      local bl = T.CreateText(f, { Name = "TipBody", Order = 2, FontRole = "Body", Size = 11, Color = T.TextSecondary, Wrap = true })
      bl.ZIndex = 196
      tipFrame, tipTitle, tipBody = f, tl, bl
    end
    tipAnchor = anchorInst
    tipFrame.BackgroundColor3 = T.BgBase
    tipTitle.Text = tostring(titleStr or "Info")
    tipBody.Text = tostring(bodyStr or "")

    local vp = getViewportSize()
    local ins = getGuiInsetOffset()
    local tipW = math.clamp(math.min(264, math.floor(vp.X - 24)), 180, 264)
    tipFrame.Size = UDim2.fromOffset(tipW, 0)
    local ap = anchorInst.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local as = anchorInst.AbsoluteSize or Vector2.new(20, 20)
    local cx = math.clamp(math.floor(ap.X + as.X * 0.5 + ins.X), math.floor(tipW * 0.5) + 8, math.max(math.floor(tipW * 0.5) + 8, math.floor(vp.X - tipW * 0.5 - 8)))
    local safeTop = getSafeTopInset()
    local topY = math.floor(ap.Y + ins.Y - 8)
    if topY < safeTop + 64 then
      tipFrame.AnchorPoint = Vector2.new(0.5, 0)
      tipFrame.Position = UDim2.fromOffset(cx, math.floor(ap.Y + as.Y + ins.Y + 8))
    else
      tipFrame.AnchorPoint = Vector2.new(0.5, 1)
      tipFrame.Position = UDim2.fromOffset(cx, topY)
    end
    tipFrame.Visible = true
    tipFrame.Parent = overlay
  end
  Atlas.UI.ShowTooltip = showGlassTooltip
  Atlas.UI.HideTooltip = hideGlassTooltip

  -- Liquid Glass Toggle Switch (iOS/VisionOS 42x24 Pill)
  local function applyToggleVisuals(obj, isOn, instant)
    if not obj then return end
    local track = obj.TextButton
    local knob = obj.Knob
    local titleLbl = obj.Title
    local stroke = obj.TrackStroke
    local grad = obj.TrackGrad
    local isDanger = (obj.Options and obj.Options.Danger == true)
    local activeCol = isDanger and T.Danger or T.Accent

    if track then
      local targetBg = isOn and activeCol or T.BgInput
      local targetAlpha = isOn and 0.04 or 0.16
      if grad then
        grad.Enabled = (isOn and not isDanger)
        if grad.Enabled then
          grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.Accent),
            ColorSequenceKeypoint.new(1, T.Accent2),
          })
        end
      end
      if instant or (Atlas.State and Atlas.State.SuppressConfigSave) then
        track.BackgroundColor3 = targetBg
        track.BackgroundTransparency = targetAlpha
      else
        T.Tween(track, FAST_TWEEN, { BackgroundColor3 = targetBg, BackgroundTransparency = targetAlpha })
      end
    end
    if knob then
      local targetPos = isOn and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
      local targetBg = isOn and Color3.fromRGB(255, 255, 255) or T.TextSecondary
      if instant or (Atlas.State and Atlas.State.SuppressConfigSave) then
        knob.Position = targetPos
        knob.BackgroundColor3 = targetBg
      else
        T.Tween(knob, SPRING_TWEEN, { Position = targetPos, BackgroundColor3 = targetBg })
      end
    end
    if stroke then
      local sc = isOn and activeCol or T.Border
      local sa = isOn and 0.15 or 0.45
      if instant then
        stroke.Color = sc
        stroke.Transparency = sa
      else
        T.Tween(stroke, FAST_TWEEN, { Color = sc, Transparency = sa })
      end
    end
    if titleLbl then
      titleLbl.TextColor3 = isOn and T.TextPrimary or T.TextSecondary
    end
  end

  Atlas.UI.AddToggle = function(text, section, cb, tbl, key, opts, _skipColor)
    if not (section and section.Box) then return nil end
    local labelStr = tostring(text or "")
    local obj = {}

    local row = Instance.new("Frame")
    row.Name = "ToggleRow"
    row.LayoutOrder = nextSectionOrder(section)
    row.BackgroundColor3 = T.BgHover
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, ROW_H)
    row.ZIndex = 5
    T.ApplyCorner(row, 8)
    row.Parent = section.Box

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "Hitbox"
    hitbox.AutoButtonColor = false
    hitbox.BackgroundTransparency = 1
    hitbox.BorderSizePixel = 0
    hitbox.Text = ""
    hitbox.Size = UDim2.new(1, -52, 1, 0)
    hitbox.ZIndex = 6
    hitbox.Parent = row

    local leftOffset = 6
    local rightReserve = 52
    if opts and opts.Icon then
      Icons.Create(row, opts.Icon, 15, opts.IconColor or T.TextSecondary, {
        Name = "RowIcon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 6, 0.5, 0),
        ZIndex = 6,
      })
      leftOffset = 28
    end

    if opts and opts.Tooltip then
      local tipHit = isDesktop and 22 or 28
      local tipBtn = Instance.new("TextButton")
      tipBtn.Name = "TooltipBtn"
      tipBtn.AutoButtonColor = false
      tipBtn.BackgroundTransparency = 1
      tipBtn.Text = ""
      tipBtn.AnchorPoint = Vector2.new(1, 0.5)
      tipBtn.Position = UDim2.new(1, -50, 0.5, 0)
      tipBtn.Size = UDim2.fromOffset(tipHit, tipHit)
      tipBtn.ZIndex = 7
      tipBtn.Parent = row

      local ring = Instance.new("Frame")
      ring.AnchorPoint = Vector2.new(0.5, 0.5)
      ring.Position = UDim2.fromScale(0.5, 0.5)
      ring.Size = UDim2.fromOffset(18, 18)
      ring.ZIndex = 7
      T.ApplyGlass(ring, "input", { Radius = 999, Alpha = 0.25, NoSheen = true })
      ring.Parent = tipBtn
      local tIco = Icons.Create(ring, "info", 11, T.TextMuted, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 8,
      })
      pcall(function()
        tipBtn.MouseEnter:Connect(function()
          tIco.ImageColor3 = T.AccentSoft
          showGlassTooltip(tipBtn, labelStr, opts.Tooltip)
        end)
        tipBtn.MouseLeave:Connect(function()
          tIco.ImageColor3 = T.TextMuted
          if tipAnchor == tipBtn then hideGlassTooltip() end
        end)
      end)
      tipBtn.MouseButton1Click:Connect(function()
        if tipAnchor == tipBtn and tipFrame and tipFrame.Visible then
          hideGlassTooltip()
        else
          showGlassTooltip(tipBtn, labelStr, opts.Tooltip)
          local tok = tipToken
          if type(task) == "table" and type(task.delay) == "function" then
            task.delay(4.5, function()
              if tipToken == tok and tipAnchor == tipBtn then hideGlassTooltip() end
            end)
          end
        end
      end)
      rightReserve = 78
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Medium")
    titleLbl.Text = labelStr
    titleLbl.TextColor3 = T.TextSecondary
    titleLbl.TextSize = T.Sizes.Control
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(leftOffset, 0)
    titleLbl.Size = UDim2.new(1, -(leftOffset + rightReserve), 1, 0)
    titleLbl.ZIndex = 6
    titleLbl.Parent = row
    hitbox.Size = UDim2.new(1, -rightReserve, 1, 0)

    -- 42x24 Pill Switch
    local track = Instance.new("TextButton")
    track.Name = "SwitchTrack"
    track.AutoButtonColor = false
    track.BackgroundColor3 = T.BgInput
    track.BackgroundTransparency = 0.16
    track.BorderSizePixel = 0
    track.Text = ""
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -4, 0.5, 0)
    track.Size = UDim2.fromOffset(42, 24)
    track.ZIndex = 6
    T.ApplyCorner(track, 999)
    local trackStroke = T.ApplyStroke(track, T.Border, 1, 0.45)
    local trackGrad = Instance.new("UIGradient")
    trackGrad.Rotation = 0
    trackGrad.Enabled = false
    trackGrad.Parent = track
    track.Parent = row

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 3, 0.5, 0)
    knob.Size = UDim2.fromOffset(18, 18)
    knob.BackgroundColor3 = T.TextSecondary
    knob.BorderSizePixel = 0
    knob.ZIndex = 7
    T.ApplyCorner(knob, 999)
    knob.Parent = track

    pcall(function()
      row.MouseEnter:Connect(function()
        T.Tween(row, FAST_TWEEN, { BackgroundTransparency = 0.72 })
      end)
      row.MouseLeave:Connect(function()
        T.Tween(row, FAST_TWEEN, { BackgroundTransparency = 1 })
      end)
    end)

    local function onClick()
      Atlas.UI.Controls.ToggleSwitch(obj)
    end
    track.MouseButton1Click:Connect(onClick)
    hitbox.MouseButton1Click:Connect(onClick)

    obj.Callback = cb
    obj.Value1 = tbl
    obj.Value2 = key
    obj.Options = opts
    obj.Toggled = false
    obj.Instance = row
    obj.TextButton = track
    obj.Button = track
    obj.Knob = knob
    obj.TrackStroke = trackStroke
    obj.TrackGrad = trackGrad
    obj.Title = titleLbl
    obj.Text = labelStr
    liveToggles[obj] = true
    return obj
  end

  Atlas.UI.Controls.ToggleSwitch = function(obj, forcedState, skipCallback)
    if not obj then return end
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
        if not inGroup then blockedMsg = "You must join the bss group" end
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
        Atlas.UI.SetStatusPill(
          newState and "STOPPED" or "ACTIVE",
          newState and T.Danger or T.Success,
          newState and T.DangerSoft or T.SuccessSoft
        )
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
    if not (section and section.Box) then return nil end
    local container = Instance.new("Frame")
    container.Name = "GlassInput"
    container.LayoutOrder = nextSectionOrder(section)
    container.Size = (opts and opts.Size and opts.Size < 180) and UDim2.fromOffset(opts.Size, INPUT_H) or UDim2.new(1, 0, 0, INPUT_H)
    container.ZIndex = 5
    T.ApplyGlass(container, "input", { Radius = T.Radius.Control, Alpha = 0.14, NoSheen = true })
    local stroke = findChild(container, nil, "UIStroke")
    container.Parent = section.Box

    local capReserve = 0
    if opts and type(opts.Caption) == "string" and opts.Caption ~= "" then
      local capW = math.clamp(#opts.Caption * 7 + 16, 48, 96)
      capReserve = capW + 8
      local cap = Instance.new("TextLabel")
      cap.Name = "FieldCaption"
      cap.BackgroundColor3 = T.BgSurface
      cap.BackgroundTransparency = 0.28
      cap.BorderSizePixel = 0
      T.ApplyFont(cap, "Mono")
      cap.Text = string.upper(opts.Caption)
      cap.TextColor3 = T.TextMuted
      cap.TextSize = 10
      cap.TextXAlignment = Enum.TextXAlignment.Center
      cap.TextTruncate = Enum.TextTruncate.AtEnd
      cap.AnchorPoint = Vector2.new(1, 0.5)
      cap.Position = UDim2.new(1, -6, 0.5, 0)
      cap.Size = UDim2.fromOffset(capW, 22)
      cap.ZIndex = 6
      T.ApplyCorner(cap, 6)
      T.BindRole(cap, "BackgroundColor3", "BgSurface")
      cap.Parent = container
    end

    local tb = Instance.new("TextBox")
    tb.Name = "InputBox"
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.ClearTextOnFocus = false
    T.ApplyFont(tb, (opts and opts.Number) and "MonoReg" or "Body")
    tb.Text = ""
    tb.PlaceholderText = tostring(placeholder or "")
    tb.PlaceholderColor3 = T.TextMuted
    tb.TextColor3 = T.TextPrimary
    tb.TextSize = T.Sizes.Control
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.TextTruncate = Enum.TextTruncate.AtEnd
    tb.Position = UDim2.fromOffset(10, 0)
    tb.Size = UDim2.new(1, -(20 + capReserve), 1, 0)
    tb.ZIndex = 6
    tb.Parent = container

    tb.Focused:Connect(function()
      if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Accent, Thickness = 1.3, Transparency = 0.08 }) end
    end)
    tb.FocusLost:Connect(function()
      if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Thickness = 1, Transparency = 0.45 }) end
      if opts and opts.Number then
        local num = tonumber(tb.Text)
        if num and num == num and math.abs(num) ~= math.huge then
          if tbl and key ~= nil then tbl[key] = num; Atlas.Utils.SaveConfig() end
          if type(cb) == "function" then cb(num) end
          if opts.Clear then tb.Text = "" end
        else
          tb.Text = ""
          if tbl and key ~= nil then tbl[key] = false; Atlas.Utils.SaveConfig() end
          if type(cb) == "function" then cb(nil) end
        end
      else
        if tbl and key ~= nil then tbl[key] = tb.Text; Atlas.Utils.SaveConfig() end
        if type(cb) == "function" then cb(tb.Text) end
        if opts and opts.Clear then tb.Text = "" end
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
    if not (obj and obj.Instance) then return end
    if not val then val = "" end
    if obj.Number then
      local num = tonumber(val)
      if num and num == num and math.abs(num) ~= math.huge then
        if not obj.Clear then obj.Instance.Text = tostring(val) end
        if type(obj.Callback) == "function" then obj.Callback(num) end
      else
        obj.Instance.Text = ""
        if type(obj.Callback) == "function" then obj.Callback(nil) end
      end
    else
      local s = tostring(val)
      if not obj.Clear then obj.Instance.Text = s end
      if type(obj.Callback) == "function" then obj.Callback(s) end
    end
  end

  Atlas.UI.AddKeybind = function(title, section, defaultKey, onChanged, tbl, key, opts)
    if not (section and section.Box) then return nil end
    local row = Instance.new("Frame")
    row.Name = (opts and opts.Name) or "KeybindRow"
    row.LayoutOrder = (opts and opts.LayoutOrder) or nextSectionOrder(section)
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, ROW_H)
    row.ZIndex = 5
    row.Parent = section.Box

    local keyBtnW = isDesktop and 136 or 102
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
    lbl.Size = UDim2.new(1, -(keyBtnW + 12), 1, 0)
    lbl.ZIndex = 6
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Name = (opts and opts.ButtonName) or "KeybindButton"
    btn.AutoButtonColor = false
    T.ApplyFont(btn, "Mono")
    btn.TextColor3 = T.AccentSoft
    btn.TextSize = 11
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, 0, 0.5, 0)
    btn.Size = UDim2.fromOffset(keyBtnW, 28)
    btn.ZIndex = 6
    T.ApplyGlass(btn, "input", { Radius = 7, Alpha = 0.14, NoSheen = true })
    local stroke = findChild(btn, nil, "UIStroke")
    table.insert(Atlas.UI.Elements.uicolor, { btn, T.AccentSoft, role = "soft", prop = "TextColor3" })
    btn.Parent = row

    local captureConn = nil
    local function stopCapture()
      if Atlas.State then Atlas.State.CapturingMenuKey = false end
      if captureConn then pcall(function() captureConn:Disconnect() end); captureConn = nil end
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
        pcall(function() Atlas.ConnectionManager:Cancel("menukey_capture") end)
      end
      if stroke then stroke.Color = T.Border; stroke.Transparency = 0.45 end
      btn.TextColor3 = T.AccentSoft
    end

    local currentKey = tostring(defaultKey or "RightControl")
    local function setKey(keyName)
      local clean = (type(keyName) == "string" and keyName ~= "") and keyName or "RightControl"
      currentKey = clean
      btn.Text = clean
    end
    setKey(currentKey)

    pcall(function()
      btn.Destroying:Connect(stopCapture)
      if mainFrame and mainFrame.GetPropertyChangedSignal then
        mainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
          if not mainFrame.Visible and captureConn then
            stopCapture()
            setKey((tbl and key ~= nil and tbl[key]) or currentKey)
          end
        end)
      end
    end)

    btn.MouseButton1Click:Connect(function()
      stopCapture()
      if Atlas.State then Atlas.State.CapturingMenuKey = true end
      btn.Text = "Press key..."
      btn.TextColor3 = T.Accent
      if stroke then stroke.Color = T.Accent; stroke.Transparency = 0.05 end
      captureConn = Atlas.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not input then return end
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.MouseButton2 or ut == Enum.UserInputType.Touch then
          stopCapture(); setKey((tbl and key ~= nil and tbl[key]) or currentKey); return
        end
        if ut ~= Enum.UserInputType.Keyboard then return end
        local kc = input.KeyCode
        if not kc or kc == Enum.KeyCode.Unknown then return end
        if gameProcessed and kc ~= Enum.KeyCode.Escape then return end
        stopCapture()
        if kc == Enum.KeyCode.Escape then setKey((tbl and key ~= nil and tbl[key]) or currentKey); return end
        local kName = kc.Name
        if tbl and key ~= nil then
          tbl[key] = kName
          if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
        end
        setKey(kName)
        if type(onChanged) == "function" then onChanged(kName) end
      end)
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
        Atlas.ConnectionManager:Add("menukey_capture", captureConn)
      end
    end)

    return { Row = row, Instance = row, Button = btn, SetKey = setKey }
  end

  -- --------------------------------------------------------------------------
  -- 6. Floating Glass Popover Dropdown (Rendered in OverlayLayer ZIndex=180!)
  -- --------------------------------------------------------------------------
  local activePopoverDd = nil
  local activePopoverScrim = nil
  local activePopoverFrame = nil

  local function computeMultiSummary(dd)
    local selectedCount = 0
    local firstSelected = nil
    local total = 0
    local isBl = (dd.Options and dd.Options.Blacklist == true)
    for _, keyName in ipairs(dd.ItemOrder or {}) do
      local entry = dd.Items[keyName]
      if entry then
        total = total + 1
        local checked = entry[2] == true
        local active = (isBl and not checked) or (not isBl and checked)
        if active then
          selectedCount = selectedCount + 1
          if not firstSelected then firstSelected = tostring(keyName) end
        end
      end
    end
    if selectedCount == 0 then
      return "None", 0
    elseif selectedCount == 1 then
      return firstSelected, 1
    elseif total > 0 and selectedCount == total then
      return "All (" .. tostring(selectedCount) .. ")", selectedCount
    end
    return tostring(selectedCount) .. " selected", selectedCount
  end

  local function updateDropdownTriggerVisual(dd)
    if not dd or not dd.ValueLabel then return end
    local opts = dd.Options
    if opts and opts.Multiple then
      local txt, cnt = computeMultiSummary(dd)
      dd.ValueLabel.Text = txt
      dd.ValueLabel.TextColor3 = (cnt > 0) and T.AccentSoft or T.TextMuted
      if dd.ValuePillStroke then
        dd.ValuePillStroke.Color = (cnt > 0) and T.Accent or T.BorderSubtle
        dd.ValuePillStroke.Transparency = (cnt > 0) and 0.45 or 0.55
      end
    else
      local sel = dd._selectedKey
      if sel ~= nil and sel ~= false and tostring(sel) ~= "" then
        dd.ValueLabel.Text = tostring(sel)
        dd.ValueLabel.TextColor3 = T.TextPrimary
      else
        dd.ValueLabel.Text = "Select..."
        dd.ValueLabel.TextColor3 = T.TextMuted
      end
    end
  end

  closeActivePopover = function(skipCloseCallback)
    local dd = activePopoverDd
    activePopoverDd = nil
    if activePopoverScrim then
      pcall(function() activePopoverScrim:Destroy() end)
      activePopoverScrim = nil
    end
    if activePopoverFrame then
      pcall(function() activePopoverFrame:Destroy() end)
      activePopoverFrame = nil
    end
    if dd then
      dd.Open = false
      if dd.Indicator then
        T.Tween(dd.Indicator, FAST_TWEEN, { Rotation = 0 })
        dd.Indicator.ImageColor3 = T.TextMuted
      end
      if dd.ValuePillStroke then
        dd.ValuePillStroke.Color = T.BorderSubtle
        dd.ValuePillStroke.Transparency = 0.52
      end
      updateDropdownTriggerVisual(dd)
      if not skipCloseCallback and dd.Options and dd.Options.Close then
        local selected = {}
        for k, entry in pairs(dd.Items or {}) do
          if entry[2] then
            selected[k] = true
            entry[2] = false
          end
        end
        updateDropdownTriggerVisual(dd)
        if type(dd.Callback) == "function" then
          dd.Callback(selected)
        end
      end
    end
  end
  Atlas.UI._closeActivePopover = closeActivePopover

  local function commitMultiDropdown(dd)
    local isBl = (dd.Options and dd.Options.Blacklist == true)
    local outMap = {}
    for k, ent in pairs(dd.Items or {}) do
      local chk = ent[2] == true
      if (isBl and not chk) or (not isBl and chk) then
        outMap[k] = true
      end
    end
    local prev = nil
    if dd.Value1 and dd.Value2 ~= nil then
      prev = dd.Value1[dd.Value2]
      dd.Value1[dd.Value2] = outMap
      Atlas.Utils.SaveConfig()
    end
    updateDropdownTriggerVisual(dd)
    if type(dd.Callback) == "function" then
      dd.Callback(outMap, prev)
    end
  end

  local function openDropdownPopover(dd)
    local overlay = getOverlayParent()
    if not (overlay and dd and dd.Instance) then return end
    if activePopoverDd == dd then
      closeActivePopover(false)
      return
    end
    closeActivePopover(false)
    hideGlassTooltip()
    if (dd.ItemCount or 0) <= 0 then return end

    local opts = dd.Options or {}
    local isMulti = (opts.Multiple == true)
    local isBl = (opts.Blacklist == true)
    local showSearch = ((dd.ItemCount or 0) > 6)
    local showActions = isMulti and not opts.Close

    -- Click-outside invisible scrim
    local scrim = Instance.new("TextButton")
    scrim.Name = "PopoverDismissScrim"
    scrim.AutoButtonColor = false
    scrim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    scrim.BackgroundTransparency = 0.82
    scrim.BorderSizePixel = 0
    scrim.Text = ""
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.ZIndex = 181
    scrim.Active = true
    scrim.MouseButton1Click:Connect(function()
      closeActivePopover(false)
    end)
    scrim.Parent = overlay
    activePopoverScrim = scrim

    -- Estimate Popover Rect from trigger geometry
    local vp = getViewportSize()
    local ins = getGuiInsetOffset()
    local anchorObj = dd.ValuePill or dd.Instance
    local ap = (anchorObj.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)) + ins
    local as = anchorObj.AbsoluteSize or Vector2.new(220, 34)
    local itemStep = isDesktop and 32 or 36
    local headerH = 12 + (showSearch and 36 or 0) + (showActions and 30 or 0)
    local idealH = math.min(isDesktop and 290 or 250, headerH + (dd.ItemCount or 1) * itemStep + 10)
    local idealW = math.clamp(math.max(dd.Instance.AbsoluteSize and dd.Instance.AbsoluteSize.X or 240, 236), 220, math.min(340, vp.X - 20))
    local px, py, pw, ph = Atlas.UI.ComputePopoverRect(ap, as, idealW, idealH, vp, getSafeTopInset())

    local pop = Instance.new("Frame")
    pop.Name = "GlassDropdownPopover"
    pop.Active = true
    pop.ClipsDescendants = true
    pop.Position = UDim2.fromOffset(px, py)
    pop.Size = UDim2.fromOffset(pw, ph)
    pop.ZIndex = 185
    T.ApplyGlass(pop, "popover", { Radius = 12, Alpha = 0.04 })
    pop.Parent = overlay
    activePopoverFrame = pop
    activePopoverDd = dd
    dd.Open = true

    if dd.Indicator then
      T.Tween(dd.Indicator, FAST_TWEEN, { Rotation = 180 })
      dd.Indicator.ImageColor3 = T.AccentSoft
    end
    if dd.ValuePillStroke then
      dd.ValuePillStroke.Color = T.Accent
      dd.ValuePillStroke.Transparency = 0.12
    end

    local cursorY = 8
    local searchTb = nil
    if showSearch then
      local sWrap = Instance.new("Frame")
      sWrap.Name = "PopSearch"
      sWrap.Position = UDim2.fromOffset(8, cursorY)
      sWrap.Size = UDim2.new(1, -16, 0, 30)
      sWrap.ZIndex = 186
      T.ApplyGlass(sWrap, "input", { Radius = 8, Alpha = 0.14, NoSheen = true })
      sWrap.Parent = pop
      Icons.Create(sWrap, "search", 12, T.TextMuted, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0),
        ZIndex = 187,
      })
      searchTb = Instance.new("TextBox")
      searchTb.Name = "SearchInput"
      searchTb.BackgroundTransparency = 1
      searchTb.BorderSizePixel = 0
      searchTb.ClearTextOnFocus = false
      T.ApplyFont(searchTb, "Body")
      searchTb.Text = ""
      searchTb.PlaceholderText = "Filter " .. tostring(dd.Text or "options") .. "..."
      searchTb.PlaceholderColor3 = T.TextMuted
      searchTb.TextColor3 = T.TextPrimary
      searchTb.TextSize = 12
      searchTb.TextXAlignment = Enum.TextXAlignment.Left
      searchTb.Position = UDim2.fromOffset(26, 0)
      searchTb.Size = UDim2.new(1, -34, 1, 0)
      searchTb.ZIndex = 187
      searchTb.Parent = sWrap
      cursorY = cursorY + 36
    end

    local rowRefs = {}
    local function styleOptionRow(rowBtn, chkIco, lbl, selected)
      rowBtn.BackgroundColor3 = selected and T.AccentDim or T.BgHover
      rowBtn.BackgroundTransparency = selected and 0.25 or 1
      lbl.TextColor3 = selected and T.TextPrimary or T.TextSecondary
      T.ApplyFont(lbl, selected and "Heading" or "Body")
      if chkIco then chkIco.Visible = selected end
    end

    if showActions then
      local actBar = Instance.new("Frame")
      actBar.Name = "MultiActions"
      actBar.BackgroundTransparency = 1
      actBar.Position = UDim2.fromOffset(8, cursorY)
      actBar.Size = UDim2.new(1, -16, 0, 24)
      actBar.ZIndex = 186
      actBar.Parent = pop

      local function makeMiniAct(name, txt, xScale, xOff, onTap)
        local b = Instance.new("TextButton")
        b.Name = name
        b.AutoButtonColor = false
        T.ApplyFont(b, "Heading")
        b.Text = txt
        b.TextColor3 = T.AccentSoft
        b.TextSize = 11
        b.Position = UDim2.new(xScale, xOff, 0, 0)
        b.Size = UDim2.new(0.5, -3, 1, 0)
        b.ZIndex = 187
        T.ApplyGlass(b, "pill", { Radius = 7, Alpha = 0.34, NoSheen = true })
        b.MouseButton1Click:Connect(onTap)
        b.Parent = actBar
      end
      makeMiniAct("SelectAll", "Select All", 0, 0, function()
        for _, k in ipairs(dd.ItemOrder or {}) do
          if dd.Items[k] then dd.Items[k][2] = not isBl end
        end
        for k, ref in pairs(rowRefs) do
          styleOptionRow(ref.btn, ref.chk, ref.lbl, dd.Items[k] and dd.Items[k][2] == true)
        end
        commitMultiDropdown(dd)
      end)
      makeMiniAct("ClearAll", "Clear", 0.5, 3, function()
        for _, k in ipairs(dd.ItemOrder or {}) do
          if dd.Items[k] then dd.Items[k][2] = isBl end
        end
        for k, ref in pairs(rowRefs) do
          styleOptionRow(ref.btn, ref.chk, ref.lbl, dd.Items[k] and dd.Items[k][2] == true)
        end
        commitMultiDropdown(dd)
      end)
      cursorY = cursorY + 30
    end

    local listScroll = Instance.new("ScrollingFrame")
    listScroll.Name = "OptionScroll"
    listScroll.Active = true
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.Position = UDim2.fromOffset(6, cursorY)
    listScroll.Size = UDim2.new(1, -12, 1, -(cursorY + 6))
    listScroll.CanvasSize = UDim2.fromOffset(0, 0)
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pcall(function() listScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    listScroll.ScrollBarThickness = 4
    listScroll.ScrollBarImageColor3 = T.Border
    listScroll.ScrollBarImageTransparency = 0.25
    listScroll.ZIndex = 186
    T.ApplyPadding(listScroll, 2, 4, 4, 2)
    local lLay = Instance.new("UIListLayout")
    lLay.SortOrder = Enum.SortOrder.LayoutOrder
    lLay.Padding = UDim.new(0, 3)
    lLay.Parent = listScroll
    listScroll.Parent = pop

    for idx, itemKey in ipairs(dd.ItemOrder or {}) do
      local entry = dd.Items[itemKey]
      if entry then
        local rowBtn = Instance.new("TextButton")
        rowBtn.Name = "Opt_" .. tostring(idx)
        rowBtn.LayoutOrder = idx
        rowBtn.AutoButtonColor = false
        rowBtn.BorderSizePixel = 0
        rowBtn.Text = ""
        rowBtn.Size = UDim2.new(1, 0, 0, itemStep - 3)
        rowBtn.ZIndex = 187
        T.ApplyCorner(rowBtn, 7)
        rowBtn.Parent = listScroll

        local textLeft = 10
        if opts.Field or opts.Planter or opts.Drives then
          local img = (opts.Field and _R[84][itemKey]) or (opts.Planter and _R[85][itemKey]) or (opts.Drives and _R[86][itemKey]) or ""
          if img ~= "" then
            local iImg = Instance.new("ImageLabel")
            iImg.BackgroundTransparency = 1
            iImg.Image = img
            iImg.ScaleType = Enum.ScaleType.Fit
            if itemKey == "None" then iImg.ImageColor3 = T.TextMuted end
            iImg.AnchorPoint = Vector2.new(0, 0.5)
            iImg.Position = UDim2.new(0, 8, 0.5, 0)
            iImg.Size = UDim2.fromOffset(16, 16)
            iImg.ZIndex = 188
            iImg.Parent = rowBtn
            textLeft = 30
          end
        end

        local optLbl = Instance.new("TextLabel")
        optLbl.Name = "Text"
        optLbl.BackgroundTransparency = 1
        optLbl.Text = tostring(itemKey)
        optLbl.TextSize = 12
        optLbl.TextXAlignment = Enum.TextXAlignment.Left
        optLbl.TextTruncate = Enum.TextTruncate.AtEnd
        optLbl.Position = UDim2.fromOffset(textLeft, 0)
        optLbl.Size = UDim2.new(1, -(textLeft + 26), 1, 0)
        optLbl.ZIndex = 188
        optLbl.Parent = rowBtn

        local chkIco = Icons.Create(rowBtn, "check", 13, T.AccentSoft, {
          Name = "Check",
          AnchorPoint = Vector2.new(1, 0.5),
          Position = UDim2.new(1, -8, 0.5, 0),
          ZIndex = 188,
        })

        local isSel = isMulti and (entry[2] == true) or ((not isMulti) and dd._selectedKey == itemKey)
        styleOptionRow(rowBtn, chkIco, optLbl, isSel)
        rowRefs[itemKey] = { btn = rowBtn, chk = chkIco, lbl = optLbl }

        pcall(function()
          rowBtn.MouseEnter:Connect(function()
            local curSel = isMulti and (entry[2] == true) or ((not isMulti) and dd._selectedKey == itemKey)
            if not curSel then
              rowBtn.BackgroundColor3 = T.BgHover
              rowBtn.BackgroundTransparency = 0.40
              optLbl.TextColor3 = T.TextPrimary
            end
          end)
          rowBtn.MouseLeave:Connect(function()
            local curSel = isMulti and (entry[2] == true) or ((not isMulti) and dd._selectedKey == itemKey)
            styleOptionRow(rowBtn, chkIco, optLbl, curSel)
          end)
        end)

        rowBtn.MouseButton1Click:Connect(function()
          if isMulti then
            entry[2] = not entry[2]
            styleOptionRow(rowBtn, chkIco, optLbl, entry[2] == true)
            if not opts.Close then
              commitMultiDropdown(dd)
            else
              updateDropdownTriggerVisual(dd)
            end
          else
            dd._selectedKey = itemKey
            updateDropdownTriggerVisual(dd)
            closeActivePopover(true)
            local prev = nil
            if dd.Value1 and dd.Value2 ~= nil then
              prev = dd.Value1[dd.Value2]
              dd.Value1[dd.Value2] = itemKey
              Atlas.Utils.SaveConfig()
            end
            if type(dd.Callback) == "function" then
              dd.Callback(itemKey, prev)
            end
          end
        end)
      end
    end

    if searchTb then
      searchTb.Changed:Connect(function(prop)
        if prop ~= nil and prop ~= "Text" then return end
        local q = string.lower(tostring(searchTb.Text or ""))
        for k, ref in pairs(rowRefs) do
          ref.btn.Visible = (q == "") or (string.find(string.lower(tostring(k)), q, 1, true) ~= nil)
        end
        listScroll.CanvasPosition = Vector2.new(0, 0)
      end)
    end
  end

  Atlas.UI.AddDropdown = function(title, section, items, sortKeys, cb, tbl, key, opts)
    if not (section and section.Box) then return nil end
    local labelStr = tostring(title or "")
    local dd = {}

    local row = Instance.new("Frame")
    row.Name = "DropdownRow"
    row.LayoutOrder = nextSectionOrder(section)
    row.BackgroundTransparency = 1
    row.Size = (opts and opts.Width and opts.Width < 180) and UDim2.fromOffset(opts.Width, ROW_H) or UDim2.new(1, 0, 0, ROW_H)
    row.ZIndex = 5
    row.Parent = section.Box

    -- Title on left
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Medium")
    titleLbl.Text = labelStr
    titleLbl.TextColor3 = T.TextSecondary
    titleLbl.TextSize = T.Sizes.Control
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(6, 0)
    titleLbl.Size = UDim2.new(0.46, -6, 1, 0)
    titleLbl.ZIndex = 6
    titleLbl.Parent = row

    -- Frosted Value Pill on right
    local valPill = Instance.new("Frame")
    valPill.Name = "ValuePill"
    valPill.AnchorPoint = Vector2.new(1, 0.5)
    valPill.Position = UDim2.new(1, 0, 0.5, 0)
    valPill.Size = UDim2.new(0.54, -4, 0, isDesktop and 30 or 34)
    valPill.ZIndex = 6
    T.ApplyGlass(valPill, "input", { Radius = 8, Alpha = 0.16, NoSheen = true })
    local pillStroke = findChild(valPill, nil, "UIStroke")
    valPill.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Name = "ValueText"
    valLbl.BackgroundTransparency = 1
    T.ApplyFont(valLbl, "Body")
    valLbl.Text = "Select..."
    valLbl.TextColor3 = T.TextMuted
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.TextTruncate = Enum.TextTruncate.AtEnd
    valLbl.Position = UDim2.fromOffset(10, 0)
    valLbl.Size = UDim2.new(1, -30, 1, 0)
    valLbl.ZIndex = 7
    valLbl.Parent = valPill

    local chev = Icons.Create(valPill, "chevron_down", 13, T.TextMuted, {
      Name = "Chevron",
      AnchorPoint = Vector2.new(1, 0.5),
      Position = UDim2.new(1, -8, 0.5, 0),
      ZIndex = 7,
    })

    -- Invisible full-row trigger button (+ legacy Text bridge so `dd.Button.Text = "Field 1: Pine"` works seamlessly!)
    local trigger = Instance.new("TextButton")
    trigger.Name = "Trigger"
    trigger.AutoButtonColor = false
    trigger.BackgroundTransparency = 1
    trigger.BorderSizePixel = 0
    trigger.Text = ""
    trigger.TextTransparency = 1
    trigger.Size = UDim2.fromScale(1, 1)
    trigger.ZIndex = 8
    trigger.Parent = row

    local syncingText = false
    pcall(function()
      trigger:GetPropertyChangedSignal("Text"):Connect(function()
        if syncingText then return end
        local raw = trigger.Text
        if type(raw) == "string" and raw ~= "" then
          syncingText = true
          local parsedVal = string.match(raw, "^.-:%s*(.+)$")
          if parsedVal and parsedVal ~= "" then
            dd._selectedKey = parsedVal
            valLbl.Text = parsedVal
            valLbl.TextColor3 = T.TextPrimary
          elseif raw == labelStr then
            valLbl.Text = "Select..."
            valLbl.TextColor3 = T.TextMuted
          else
            valLbl.Text = raw
            valLbl.TextColor3 = T.TextPrimary
          end
          trigger.Text = ""
          syncingText = false
        end
      end)
    end)

    pcall(function()
      trigger.MouseEnter:Connect(function()
        if pillStroke and not dd.Open then
          T.Tween(pillStroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.35 })
        end
      end)
      trigger.MouseLeave:Connect(function()
        if pillStroke and not dd.Open then
          T.Tween(pillStroke, FAST_TWEEN, { Color = T.BorderSubtle, Transparency = 0.52 })
        end
      end)
    end)

    trigger.MouseButton1Click:Connect(function()
      if (dd.ItemCount or 0) > 0 then
        openDropdownPopover(dd)
      end
    end)

    dd.Options = opts
    dd.Section = section
    dd.Callback = cb
    dd.Value1 = tbl
    dd.Value2 = key
    dd.ItemCount = 0
    dd.Items = {}
    dd.ItemOrder = {}
    dd.Open = false
    dd.Instance = row
    dd.Indicator = chev
    dd.Button = trigger
    dd.TitleLabel = titleLbl
    dd.ValuePill = valPill
    dd.ValuePillStroke = pillStroke
    dd.ValueLabel = valLbl
    dd.Text = labelStr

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
        if plr and plr.Name then Atlas.UI.Controls.AddDropdownItem(dd, section, plr.Name) end
      end))
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerRemoving:Connect(function(plr)
        if plr and plr.Name then Atlas.UI.Controls.RemoveDropdownItem(dd, plr.Name) end
      end))
    elseif type(items) == "table" then
      local list = items
      if sortKeys then
        list = {}
        for k in pairs(items) do table.insert(list, k) end
        table.sort(list)
      end
      for _, val in ipairs(list) do
        Atlas.UI.Controls.AddDropdownItem(dd, section, val)
      end
    end

    if opts and opts.Field and Atlas.UI.Elements and Atlas.UI.Elements.fields then
      table.insert(Atlas.UI.Elements.fields, { dd, section, opts.FieldColor })
    end
    if section.Dropdowns then section.Dropdowns[dd] = true end
    Atlas.UI._allDropdowns = Atlas.UI._allDropdowns or setmetatable({}, { __mode = "k" })
    Atlas.UI._allDropdowns[dd] = true
    updateDropdownTriggerVisual(dd)
    return dd
  end

  Atlas.UI._refreshDropdownSelectionColors = function()
    if type(Atlas.UI._allDropdowns) ~= "table" then return end
    for dd in pairs(Atlas.UI._allDropdowns) do
      if dd then updateDropdownTriggerVisual(dd) end
    end
  end

  Atlas.UI.Controls.ToggleDropdown = function(dd, _section, open, skipCallback)
    if not dd then return end
    if open then
      openDropdownPopover(dd)
    elseif activePopoverDd == dd then
      closeActivePopover(skipCallback == true)
    end
  end

  Atlas.UI.Controls.AddDropdownItem = function(dd, _section, itemKey)
    if not dd or itemKey == nil then return end
    if dd.Items and dd.Items[itemKey] then
      Atlas.UI.Controls.RemoveDropdownItem(dd, itemKey)
    end
    local isBl = (dd.Options and dd.Options.Blacklist == true)
    local initChecked = isBl and true or false
    dd.Items[itemKey] = { nil, initChecked }
    table.insert(dd.ItemOrder, itemKey)
    dd.ItemCount = (dd.ItemCount or 0) + 1
    updateDropdownTriggerVisual(dd)
  end

  Atlas.UI.Controls.RemoveDropdownItem = function(dd, itemKey)
    if not (dd and dd.Items and dd.Items[itemKey]) then return end
    dd.Items[itemKey] = nil
    for i = #dd.ItemOrder, 1, -1 do
      if dd.ItemOrder[i] == itemKey then
        table.remove(dd.ItemOrder, i)
        break
      end
    end
    dd.ItemCount = math.max(0, (dd.ItemCount or 0) - 1)
    if activePopoverDd == dd then
      closeActivePopover(true)
    end
    updateDropdownTriggerVisual(dd)
  end

  Atlas.UI.Controls.RemoveAllDropdownItems = function(dd)
    if not dd then return end
    if activePopoverDd == dd then closeActivePopover(true) end
    dd.Items = {}
    dd.ItemOrder = {}
    dd.ItemCount = 0
    dd.Open = false
    updateDropdownTriggerVisual(dd)
  end

  Atlas.UI.Controls.SetDropdown = function(dd, val, skipCallback)
    if not dd then return end
    local opts = dd.Options
    if opts and opts.Multiple then
      local isBl = (opts.Blacklist == true)
      local valTbl = type(val) == "table" and val or nil
      if valTbl then
        for k, v in pairs(valTbl) do
          local entry = dd.Items[k]
          if entry then
            entry[2] = isBl and (not v) or (v == true)
          end
        end
      end
      local defaultChecked = isBl and true or false
      for k, entry in pairs(dd.Items) do
        if not valTbl or rawget(valTbl, k) == nil then
          entry[2] = defaultChecked
        end
      end
    else
      dd._selectedKey = (val ~= nil and val ~= false) and val or nil
    end
    updateDropdownTriggerVisual(dd)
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
  -- 7. Liquid Glass Slider (2-Row SubCard + Mono Value Pill + Mobile Touch Track)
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
    if rounded ~= rounded or math.abs(rounded) == math.huge then rounded = minVal end
    return math.clamp(rounded, minVal, maxVal)
  end

  Atlas.UI.AddSlider = function(title, section, cb, minVal, maxVal, tbl, key, opts)
    if not (section and section.Box) then return nil end
    local obj = {}

    local card = Instance.new("Frame")
    card.Name = "GlassSlider"
    card.LayoutOrder = nextSectionOrder(section)
    card.Size = UDim2.new(1, 0, 0, SLIDER_H)
    card.ZIndex = 5
    T.ApplyGlass(card, "subcard", { Radius = 9, Alpha = 0.34, NoSheen = true })
    local cardStroke = findChild(card, nil, "UIStroke")
    card.Parent = section.Box

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Medium")
    titleLbl.Text = tostring(title or "")
    titleLbl.TextColor3 = T.TextSecondary
    titleLbl.TextSize = T.Sizes.Control
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(10, 6)
    titleLbl.Size = UDim2.new(1, -86, 0, 20)
    titleLbl.ZIndex = 6
    titleLbl.Parent = card

    local valPill = Instance.new("TextLabel")
    valPill.Name = "ValuePill"
    valPill.BackgroundColor3 = T.BgInput
    valPill.BackgroundTransparency = 0.16
    valPill.BorderSizePixel = 0
    T.ApplyFont(valPill, "Mono")
    valPill.Text = tostring(minVal or 0)
    valPill.TextColor3 = T.AccentSoft
    valPill.TextSize = 11
    valPill.TextXAlignment = Enum.TextXAlignment.Center
    valPill.AnchorPoint = Vector2.new(1, 0)
    valPill.Position = UDim2.new(1, -8, 0, 6)
    valPill.AutomaticSize = Enum.AutomaticSize.X
    valPill.Size = UDim2.fromOffset(0, 20)
    valPill.ZIndex = 6
    T.ApplyCorner(valPill, 6)
    T.ApplyPadding(valPill, 0, 8, 0, 8)
    local valStroke = T.ApplyStroke(valPill, T.BorderSubtle, 1, 0.48)
    T.BindRole(valPill, "BackgroundColor3", "BgInput")
    table.insert(Atlas.UI.Elements.uicolor, { valPill, T.AccentSoft, role = "soft", prop = "TextColor3" })
    valPill.Parent = card

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.BackgroundColor3 = T.BgInput
    track.BackgroundTransparency = 0.10
    track.BorderSizePixel = 0
    track.Position = UDim2.new(0, 12, 1, isDesktop and -16 or -19)
    track.Size = UDim2.new(1, -24, 0, 6)
    track.ZIndex = 6
    T.ApplyCorner(track, 999)
    T.BindRole(track, "BackgroundColor3", "BgInput")
    track.Parent = card

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.BackgroundColor3 = T.Accent
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.ZIndex = 7
    T.ApplyCorner(fill, 999)
    T.ApplyAccentGradient(fill, 0)
    table.insert(Atlas.UI.Elements.uicolor, { fill, T.Accent })
    fill.Parent = track

    local thumbHalo = Instance.new("Frame")
    thumbHalo.Name = "Halo"
    thumbHalo.AnchorPoint = Vector2.new(0.5, 0.5)
    thumbHalo.Position = UDim2.new(0, 0, 0.5, 0)
    thumbHalo.Size = UDim2.fromOffset(24, 24)
    thumbHalo.BackgroundColor3 = T.Accent
    thumbHalo.BackgroundTransparency = 1
    thumbHalo.BorderSizePixel = 0
    thumbHalo.ZIndex = 7
    T.ApplyCorner(thumbHalo, 999)
    table.insert(Atlas.UI.Elements.uicolor, { thumbHalo, T.Accent })
    thumbHalo.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = "Thumb"
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.Size = UDim2.fromOffset(16, 16)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    thumb.ZIndex = 8
    T.ApplyCorner(thumb, 999)
    local thumbStroke = T.ApplyStroke(thumb, T.Accent, 2, 0.08)
    table.insert(Atlas.UI.Elements.uicolor, { thumbStroke, T.Accent, role = "stroke" })
    thumb.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "Hitbox"
    hitbox.AutoButtonColor = false
    hitbox.BackgroundTransparency = 1
    hitbox.Text = ""
    hitbox.Position = UDim2.new(0, 4, 1, -34)
    hitbox.Size = UDim2.new(1, -8, 0, 32)
    hitbox.ZIndex = 9
    hitbox.Parent = card

    local suffix = (opts and type(opts.Suffix) == "string") and opts.Suffix or ""
    local trackStartX, trackWidth = nil, nil
    local isActive = false

    local lockedScroll = nil
    local function setScrollLock(locked)
      if locked then
        local cur = card.Parent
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

    local function applyDragX(absX)
      if not absX or not trackStartX or not trackWidth or trackWidth <= 0 then return end
      local mn = tonumber(obj.Min) or 0
      local mx = tonumber(obj.Max) or mn
      if mx < mn then mx = mn end
      local ratio = (mx > mn) and math.clamp((absX - trackStartX) / trackWidth, 0, 1) or 0
      local rounded = roundSliderValue(mn + ratio * (mx - mn), mn, mx, opts)
      local snapped = (mx > mn) and math.clamp((rounded - mn) / (mx - mn), 0, 1) or 0
      fill.Size = UDim2.new(snapped, 0, 1, 0)
      thumb.Position = UDim2.new(snapped, 0, 0.5, 0)
      thumbHalo.Position = UDim2.new(snapped, 0, 0.5, 0)
      valPill.Text = tostring(rounded) .. suffix
      local prev = obj._lastVal
      if tbl and key ~= nil then
        prev = tbl[key]
        tbl[key] = rounded
      end
      obj._lastVal = rounded
      if type(cb) == "function" and prev ~= rounded then cb(rounded) end
    end

    T.BindDrag(hitbox, nil, {
      onStart = function(pos)
        isActive = true
        T.Tween(thumbHalo, FAST_TWEEN, { BackgroundTransparency = 0.72 })
        T.Tween(thumb, FAST_TWEEN, { Size = UDim2.fromOffset(18, 18) })
        if cardStroke then T.Tween(cardStroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.25 }) end
        if valStroke then T.Tween(valStroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.15 }) end
        trackStartX = track.AbsolutePosition.X
        trackWidth = track.AbsoluteSize.X
        setScrollLock(true)
        if pos and trackWidth > 0 then applyDragX(pos.X) end
      end,
      onMove = function(pos)
        if pos then applyDragX(pos.X) end
      end,
      onEnd = function()
        isActive = false
        T.Tween(thumbHalo, FAST_TWEEN, { BackgroundTransparency = 1 })
        T.Tween(thumb, FAST_TWEEN, { Size = UDim2.fromOffset(16, 16) })
        if cardStroke then T.Tween(cardStroke, FAST_TWEEN, { Color = T.Border, Transparency = 0.52 }) end
        if valStroke then T.Tween(valStroke, FAST_TWEEN, { Color = T.BorderSubtle, Transparency = 0.48 }) end
        setScrollLock(false)
        Atlas.Utils.SaveConfig()
      end,
    })

    pcall(function()
      card.Destroying:Connect(function() setScrollLock(false) end)
      card.AncestryChanged:Connect(function(_, par) if par == nil then setScrollLock(false) end end)
    end)

    obj.Options = opts
    obj.Callback = cb
    obj.Value1 = tbl
    obj.Value2 = key
    obj.Min = minVal
    obj.Max = maxVal
    obj.Instance = card
    obj.Track = track
    obj.Indicator = fill
    obj.Thumb = thumb
    obj.ThumbHalo = thumbHalo
    obj.Value = valPill
    obj.Title = titleLbl
    obj.Text = titleLbl
    obj.Suffix = suffix
    obj._usesScaleFill = true
    liveSliders[obj] = true
    return obj
  end

  Atlas.UI.Controls.SetSlider = function(obj, val, skipCallback, _useLiveWidth)
    if not obj then return end
    local minVal = tonumber(obj.Min) or 0
    local maxVal = tonumber(obj.Max) or minVal
    if minVal ~= minVal or math.abs(minVal) == math.huge then minVal = 0 end
    if maxVal ~= maxVal or math.abs(maxVal) == math.huge then maxVal = minVal end
    if maxVal < minVal then maxVal = minVal end

    local num = tonumber(val)
    if num == nil or num ~= num or math.abs(num) == math.huge then num = minVal end
    local rounded = roundSliderValue(math.clamp(num, minVal, maxVal), minVal, maxVal, obj.Options)
    local ratio = (maxVal > minVal) and math.clamp((rounded - minVal) / (maxVal - minVal), 0, 1) or 0

    if obj.Indicator then obj.Indicator.Size = UDim2.new(ratio, 0, 1, 0) end
    if obj.Thumb then obj.Thumb.Position = UDim2.new(ratio, 0, 0.5, 0) end
    if obj.ThumbHalo then obj.ThumbHalo.Position = UDim2.new(ratio, 0, 0.5, 0) end
    if obj.Value then obj.Value.Text = tostring(rounded) .. (obj.Suffix or "") end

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

  -- Reactive theme listener for toggles & sliders (keeps dynamic ON/OFF states crisp on theme switch!)
  T.OnThemeChanged(function()
    for tObj in pairs(liveToggles) do
      if tObj and tObj.Instance and tObj.Instance.Parent then
        applyToggleVisuals(tObj, tObj.Toggled == true, true)
      end
    end
  end)

  -- --------------------------------------------------------------------------
  -- 8. Centered Liquid Glass Modal Scrim & Native HSV Color Picker
  -- --------------------------------------------------------------------------
  local function createModalBackdrop(onDismiss)
    local scrim = Instance.new("TextButton")
    scrim.Name = "ModalBackdrop"
    scrim.AutoButtonColor = false
    scrim.BackgroundColor3 = Color3.fromRGB(3, 6, 12)
    scrim.BackgroundTransparency = 0.44
    scrim.BorderSizePixel = 0
    scrim.Text = ""
    scrim.Size = UDim2.fromScale(1, 1)
    scrim.ZIndex = 90
    scrim.Active = true
    scrim.MouseButton1Click:Connect(function()
      if type(onDismiss) == "function" then onDismiss() end
    end)
    scrim.Parent = Atlas.UI.ScreenGui
    return scrim
  end

  local function closeActiveModal()
    closeActivePopover(true)
    hideGlassTooltip()
    if Atlas.UI.ActiveBeeSelect then
      local prevModal = Atlas.UI.ActiveBeeSelect[1]
      pruneModalResources(prevModal)
      if prevModal then pcall(function() prevModal:Destroy() end) end
      Atlas.UI.ActiveBeeSelect = nil
    end
  end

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

  local GLASS_SWATCHES = {
    { name = "Glacier", col = Color3.fromRGB(56, 189, 248) },
    { name = "Indigo",  col = Color3.fromRGB(129, 140, 248) },
    { name = "Mint",    col = Color3.fromRGB(52, 211, 153) },
    { name = "Coral",   col = Color3.fromRGB(251, 113, 133) },
    { name = "Honey",   col = Color3.fromRGB(245, 166, 35) },
    { name = "Blossom", col = Color3.fromRGB(244, 114, 182) },
    { name = "Ice",     col = Color3.fromRGB(96, 165, 250) },
    { name = "Silver",  col = Color3.fromRGB(226, 232, 240) },
  }

  Atlas.UI.AddColorPicker = function(_legacyKey, label, section, cb, tbl, key)
    if not (section and section.Box) then return cb end
    local button = Atlas.UI.AddButton(tostring(label or "Custom Accent Color"), section, nil, {
      Variant = "secondary",
      Icon = "palette",
      RightPad = 34,
    })

    local swatch = Instance.new("Frame")
    swatch.Name = "AccentSwatch"
    swatch.BackgroundColor3 = T.Accent
    swatch.BorderSizePixel = 0
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Position = UDim2.new(1, 24, 0.5, 0)
    swatch.Size = UDim2.fromOffset(18, 18)
    swatch.ZIndex = 6
    T.ApplyCorner(swatch, 999)
    T.ApplyStroke(swatch, Color3.fromRGB(255, 255, 255), 1.2, 0.45)
    swatch.Parent = button
    table.insert(Atlas.UI.Elements.uicolor, { swatch, T.Accent })

    button.MouseButton1Click:Connect(function()
      closeActiveModal()
      local vp = getViewportSize()
      local safeTop = getSafeTopInset()
      local modalW = math.min(328, math.max(280, math.floor(vp.X - 24)))
      local modalH = math.min(468, math.max(340, math.floor(vp.Y - math.max(36, safeTop + 20))))

      local modal, body, scroll, origSearch, closeBtn = Build.Modal()
      modal.Name = "ColorPickerModal"
      local posX = math.clamp(math.floor((vp.X - modalW) * 0.5), 8, math.max(8, vp.X - modalW - 8))
      local minY = math.max(16, safeTop + 6)
      local posY = math.clamp(math.floor(safeTop + ((vp.Y - safeTop) - modalH) * 0.5), minY, math.max(minY, vp.Y - modalH - 8))
      modal.Position = UDim2.fromOffset(posX, posY)
      modal.Size = UDim2.fromOffset(modalW, modalH)
      if origSearch then origSearch:Destroy() end

      local function dismissPicker()
        pruneModalResources(modal)
        pcall(function() modal:Destroy() end)
        if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
          Atlas.UI.ActiveBeeSelect = nil
        end
      end

      modalMeta[modal] = { backdrop = createModalBackdrop(dismissPicker), closeBtn = closeBtn }
      local bar, _, cBtn = _R[162](modal, "Custom Accent Color", nil, false)
      if cBtn then cBtn.Visible = false end
      local hClose = Instance.new("TextButton")
      hClose.Name = "HeaderClose"
      hClose.AutoButtonColor = false
      hClose.Text = ""
      hClose.Position = UDim2.new(1, -38, 0, 10)
      hClose.Size = UDim2.fromOffset(26, 26)
      hClose.ZIndex = 99
      T.ApplyGlass(hClose, "pill", { Radius = 7, Alpha = 0.30, NoSheen = true })
      Icons.Create(hClose, "close", 13, T.TextSecondary, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 100 })
      hClose.MouseButton1Click:Connect(dismissPicker)
      hClose.Parent = bar

      local curH, curS, curV = T.Accent:ToHSV()

      -- Preview Banner
      local prevCard = Instance.new("Frame")
      prevCard.LayoutOrder = 1
      prevCard.Size = UDim2.new(1, 0, 0, 38)
      prevCard.ZIndex = 97
      T.ApplyGlass(prevCard, "subcard", { Radius = 9, Alpha = 0.25, NoSheen = true })
      prevCard.Parent = scroll

      local prevChip = Instance.new("Frame")
      prevChip.BackgroundColor3 = T.Accent
      prevChip.BorderSizePixel = 0
      prevChip.Position = UDim2.fromOffset(8, 8)
      prevChip.Size = UDim2.fromOffset(48, 22)
      prevChip.ZIndex = 98
      T.ApplyCorner(prevChip, 6)
      prevChip.Parent = prevCard

      local prevLbl = T.CreateText(prevCard, { FontRole = "Mono", Size = 12, Color = T.TextPrimary, Height = 38, Truncate = true })
      prevLbl.Position = UDim2.fromOffset(66, 0)
      prevLbl.Size = UDim2.new(1, -74, 1, 0)
      prevLbl.ZIndex = 98

      -- Native Saturation/Value 2D Canvas (Zero external texture needed!)
      local svBox = Instance.new("Frame")
      svBox.Name = "SVCanvas"
      svBox.LayoutOrder = 2
      svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
      svBox.BorderSizePixel = 0
      svBox.ClipsDescendants = true
      svBox.Size = UDim2.new(1, 0, 0, 146)
      svBox.ZIndex = 97
      T.ApplyCorner(svBox, 10)
      T.ApplyStroke(svBox, T.Border, 1, 0.35)
      svBox.Parent = scroll

      local satLayer = Instance.new("Frame")
      satLayer.BackgroundColor3 = Color3.new(1, 1, 1)
      satLayer.BorderSizePixel = 0
      satLayer.Size = UDim2.fromScale(1, 1)
      satLayer.ZIndex = 98
      local satG = Instance.new("UIGradient")
      satG.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
      satG.Rotation = 0
      satG.Parent = satLayer
      satLayer.Parent = svBox

      local valLayer = Instance.new("Frame")
      valLayer.BackgroundColor3 = Color3.new(0, 0, 0)
      valLayer.BorderSizePixel = 0
      valLayer.Size = UDim2.fromScale(1, 1)
      valLayer.ZIndex = 99
      local valG = Instance.new("UIGradient")
      valG.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
      valG.Rotation = 90
      valG.Parent = valLayer
      valLayer.Parent = svBox

      local svCursor = Instance.new("Frame")
      svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
      svCursor.BackgroundColor3 = Color3.new(1, 1, 1)
      svCursor.BackgroundTransparency = 0.1
      svCursor.BorderSizePixel = 0
      svCursor.Size = UDim2.fromOffset(14, 14)
      svCursor.ZIndex = 100
      T.ApplyCorner(svCursor, 999)
      T.ApplyStroke(svCursor, Color3.fromRGB(10, 15, 25), 2, 0)
      svCursor.Parent = svBox

      -- Rainbow Hue Bar
      local hueBar = Instance.new("Frame")
      hueBar.Name = "HueBar"
      hueBar.LayoutOrder = 3
      hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
      hueBar.BorderSizePixel = 0
      hueBar.Size = UDim2.new(1, 0, 0, 20)
      hueBar.ZIndex = 97
      T.ApplyCorner(hueBar, 999)
      T.ApplyStroke(hueBar, T.Border, 1, 0.35)
      local hGrad = Instance.new("UIGradient")
      hGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 1, 1)),
        ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
        ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
        ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
        ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
        ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
        ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 1, 1)),
      })
      hGrad.Parent = hueBar
      hueBar.Parent = scroll

      local hueKnob = Instance.new("Frame")
      hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
      hueKnob.Position = UDim2.new(curH, 0, 0.5, 0)
      hueKnob.Size = UDim2.fromOffset(16, 16)
      hueKnob.BackgroundColor3 = Color3.new(1, 1, 1)
      hueKnob.BorderSizePixel = 0
      hueKnob.ZIndex = 99
      T.ApplyCorner(hueKnob, 999)
      T.ApplyStroke(hueKnob, Color3.fromRGB(10, 15, 25), 2, 0)
      hueKnob.Parent = hueBar

      -- Swatches Row
      local swRow = Instance.new("Frame")
      swRow.LayoutOrder = 4
      swRow.BackgroundTransparency = 1
      swRow.Size = UDim2.new(1, 0, 0, 28)
      swRow.ZIndex = 97
      swRow.Parent = scroll
      local swLay = Instance.new("UIListLayout")
      swLay.FillDirection = Enum.FillDirection.Horizontal
      swLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
      swLay.VerticalAlignment = Enum.VerticalAlignment.Center
      swLay.Padding = UDim.new(0, 8)
      swLay.Parent = swRow

      local hexHost = { Box = scroll, _nextOrder = 10 }
      local hexObj = Atlas.UI.AddTextBox("#38BDF8", nil, hexHost, nil, nil, nil, { Caption = "HEX" })
      local rgbObj = Atlas.UI.AddTextBox("56, 189, 248", nil, hexHost, nil, nil, nil, { Caption = "RGB" })
      local hexInput, rgbInput = hexObj.Instance, rgbObj.Instance

      local function applyColor(h, s, v, fromDrag, initOnly)
        local col, hexStr, rgbStr = Atlas.UI.HSVToColor(h, s, v)
        curH, curS, curV = h, s, v
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(math.clamp(s, 0, 1), 1 - math.clamp(v, 0, 1))
        hueKnob.Position = UDim2.new(math.clamp(h, 0, 1), 0, 0.5, 0)
        prevChip.BackgroundColor3 = col
        prevLbl.Text = hexStr .. "  (" .. rgbStr .. ")"
        hexInput.Text = hexStr
        rgbInput.Text = rgbStr
        if initOnly then return end
        if tbl and key ~= nil then
          tbl[key] = { h, s, v }
          if not fromDrag then Atlas.Utils.SaveConfig() end
        end
        T.SetAccentColor(col)
        if type(cb) == "function" then cb(col) end
      end

      for _, sw in ipairs(GLASS_SWATCHES) do
        local sb = Instance.new("TextButton")
        sb.AutoButtonColor = false
        sb.BackgroundColor3 = sw.col
        sb.BorderSizePixel = 0
        sb.Text = ""
        sb.Size = UDim2.fromOffset(24, 24)
        sb.ZIndex = 98
        T.ApplyCorner(sb, 999)
        T.ApplyStroke(sb, Color3.fromRGB(255, 255, 255), 1, 0.45)
        sb.MouseButton1Click:Connect(function() applyColor(sw.col:ToHSV()) end)
        sb.Parent = swRow
      end

      local function updateSV(pos)
        local sz = svBox.AbsoluteSize
        if not pos or not sz or sz.X <= 0 or sz.Y <= 0 then return end
        local s = math.clamp((pos.X - svBox.AbsolutePosition.X) / sz.X, 0, 1)
        local v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / sz.Y, 0, 1)
        applyColor(curH, s, v, true)
      end
      T.BindDrag(svBox, nil, {
        onStart = function(pos) pcall(function() scroll.ScrollingEnabled = false end); updateSV(pos) end,
        onMove = updateSV,
        onEnd = function() pcall(function() scroll.ScrollingEnabled = true end); Atlas.Utils.SaveConfig() end,
      })

      local function updateHue(pos)
        local sw = hueBar.AbsoluteSize.X
        if not pos or sw <= 0 then return end
        local h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / sw, 0, 1)
        applyColor(h, curS, curV, true)
      end
      T.BindDrag(hueBar, nil, {
        onStart = function(pos) pcall(function() scroll.ScrollingEnabled = false end); updateHue(pos) end,
        onMove = updateHue,
        onEnd = function() pcall(function() scroll.ScrollingEnabled = true end); Atlas.Utils.SaveConfig() end,
      })

      hexInput.FocusLost:Connect(function()
        local hex = hexInput.Text:match("^#?([a-fA-F0-9]+)$")
        if hex and (#hex == 6 or #hex == 3) then
          if #hex == 3 then hex = hex:gsub("(.)", "%1%1") end
          local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
          if r and g and b then applyColor(Color3.fromRGB(r, g, b):ToHSV()); return end
        end
        local _, hs = Atlas.UI.HSVToColor(curH, curS, curV)
        hexInput.Text = hs
      end)
      rgbInput.FocusLost:Connect(function()
        local rS, gS, bS = rgbInput.Text:match("^(%d+),%s*(%d+),%s*(%d+)$")
        local r, g, b = tonumber(rS), tonumber(gS), tonumber(bS)
        if r and g and b and r <= 255 and g <= 255 and b <= 255 then
          applyColor(Color3.fromRGB(r, g, b):ToHSV())
        else
          local _, _, rs = Atlas.UI.HSVToColor(curH, curS, curV)
          rgbInput.Text = rs
        end
      end)

      local footer = closeBtn.Parent
      closeBtn.Position = UDim2.new(0.5, 4, 0, 0)
      closeBtn.Size = UDim2.new(0.5, -4, 1, 0)
      closeBtn.MouseButton1Click:Connect(dismissPicker)

      local resetBtn = Instance.new("TextButton")
      resetBtn.Name = "ResetBtn"
      resetBtn.AutoButtonColor = false
      T.ApplyFont(resetBtn, "Heading")
      resetBtn.Text = "Reset Theme"
      resetBtn.TextColor3 = T.TextSecondary
      resetBtn.TextSize = 12
      resetBtn.Position = UDim2.new(0, 0, 0, 0)
      resetBtn.Size = UDim2.new(0.5, -4, 1, 0)
      resetBtn.ZIndex = 97
      T.ApplyGlass(resetBtn, "subcard", { Radius = 9, Alpha = 0.25, NoSheen = true })
      resetBtn.MouseButton1Click:Connect(function()
        local pDef = T.Presets and T.Presets[T.ActivePreset]
        local defCol = (pDef and pDef.Accent) or Color3.fromRGB(56, 189, 248)
        local dh, ds, dv = defCol:ToHSV()
        applyColor(dh, ds, dv, false, true)
        if tbl and key ~= nil then tbl[key] = false; Atlas.Utils.SaveConfig() end
        T.SetAccentColor(nil)
        if type(cb) == "function" then cb(nil) end
      end)
      resetBtn.Parent = footer

      local saved = tbl and key ~= nil and tbl[key]
      if type(saved) == "table" and type(saved[1]) == "number" and type(saved[2]) == "number" and type(saved[3]) == "number" then
        applyColor(saved[1], saved[2], saved[3], false, true)
      else
        local ih, is, iv = (T.Accent or Color3.fromRGB(56, 189, 248)):ToHSV()
        applyColor(ih, is, iv, false, true)
      end

      Atlas.UI.ActiveBeeSelect = { modal }
      modal.Parent = Atlas.UI.ScreenGui
      if Atlas.Services and Atlas.Services.UserInputService and Atlas.Services.UserInputService.InputBegan then
        pcall(function()
          local escConn = Atlas.Services.UserInputService.InputBegan:Connect(function(inp)
            if inp and inp.KeyCode == Enum.KeyCode.Escape and not (Atlas.State and Atlas.State.CapturingMenuKey) then
              dismissPicker()
            end
          end)
          if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
            Atlas.ConnectionManager:Add("modal_escape", escConn)
          end
        end)
      end
    end)

    return cb
  end

  -- --------------------------------------------------------------------------
  -- 9. Modal Registry (_R[95]), Modal Search Helpers (_R[96], _R[97]) & Opener (_R[65])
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
          if item[idx] then item[idx].Visible = matched end
        end
        if matched and not hidFirst then
          hidFirst = true
          if item[2] then item[2].Visible = false end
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
            if type(ofo) == "function" then pcall(ofo)
            elseif type(ofo) == "table" and type(ofo[1]) == "function" then pcall(ofo[1], table.unpack(ofo, 2)) end
          end
          local anyMatched = (query == "")
          local titleMatched = (query ~= "") and (string.find(string.lower(tostring(sec.Title or "")), query, 1, true) ~= nil)
          local hidFirst = false
          for _, item in ipairs(rows) do
            local matched = (query == "") or titleMatched or (string.find(string.lower(tostring(item[1] or "")), query, 1, true) ~= nil)
            if matched then anyMatched = true end
            for idx = 2, #item do
              if item[idx] then item[idx].Visible = matched end
            end
            if matched and not hidFirst then
              hidFirst = true
              if item[2] then item[2].Visible = false end
            end
          end
          sec.Instance.Visible = anyMatched or titleMatched
          if query ~= "" and (anyMatched or titleMatched) and not sec.Open then
            Atlas.UI.Controls.ToggleFolder(sec, true, false)
          end
        end
      end
    end)
  end

  local function openModal(actionName, titleText, cfgTbl, cfgKey)
    closeActiveModal()
    local vp = getViewportSize()
    local targetW = 460
    local targetH = math.min(540, math.max(320, math.floor(vp.Y * 0.84)))
    if actionName == "Select Position" then
      targetW = 374
      targetH = math.min(560, math.max(340, math.floor(vp.Y * 0.86)))
    elseif actionName == "Configure Stickers" then
      targetW = math.min(530, math.max(340, math.floor(vp.X * 0.84)))
      targetH = math.min(540, math.max(340, math.floor(vp.Y * 0.86)))
    elseif titleText == "Monthly Rewards" then
      targetW = 480
    end
    targetW = math.min(targetW, math.max(300, math.floor(vp.X - 24)))
    local minSz = Vector2.new(math.min(320, targetW), 280)
    local curSz = Vector2.new(targetW, targetH)

    local modal, body, scroll, _, closeBtn = Build.Modal()
    modal.Name = "Modal_" .. tostring(titleText or actionName or "Dialog")
    local safeTop = getSafeTopInset()
    local posX = math.clamp(math.floor((vp.X - curSz.X) * 0.5), 8, math.max(8, vp.X - curSz.X - 8))
    local minModalY = math.max(16, safeTop + 6)
    local posY = math.clamp(math.floor(safeTop + ((vp.Y - safeTop) - curSz.Y) * 0.5), minModalY, math.max(minModalY, vp.Y - curSz.Y - 8))
    modal.Position = UDim2.fromOffset(posX, posY)
    modal.Size = UDim2.fromOffset(curSz.X, curSz.Y)

    local function dismissModal()
      pruneModalResources(modal)
      pcall(function() modal:Destroy() end)
      if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
        Atlas.UI.ActiveBeeSelect = nil
      end
    end

    modalMeta[modal] = { backdrop = createModalBackdrop(dismissModal), body = body, scroll = scroll, closeBtn = closeBtn }
    closeBtn.MouseButton1Click:Connect(dismissModal)

    local mResize = Instance.new("Frame")
    mResize.Name = "Resize"
    mResize.BackgroundTransparency = 1
    mResize.Position = UDim2.new(1, -22, 1, -22)
    mResize.Size = UDim2.fromOffset(22, 22)
    mResize.ZIndex = 99
    mResize.Parent = modal
    local mStart, mSz = nil, nil
    T.BindDrag(mResize, nil, {
      onStart = function(pos) mStart = pos; mSz = Vector2.new(modal.Size.X.Offset, modal.Size.Y.Offset) end,
      onMove = function(pos)
        if not pos or not mStart or not mSz then return end
        local cvp = getViewportSize()
        local w = math.clamp(math.floor(mSz.X + (pos.X - mStart.X)), minSz.X, math.max(minSz.X, cvp.X - 16))
        local h = math.clamp(math.floor(mSz.Y + (pos.Y - mStart.Y)), minSz.Y, math.max(minSz.Y, cvp.Y - 24))
        modal.Size = UDim2.fromOffset(w, h)
        curSz = Vector2.new(w, h)
      end,
    })

    local bar, _, cBtn = _R[162](modal, titleText or actionName, nil, true)
    if cBtn then cBtn.Visible = false end
    local hClose = Instance.new("TextButton")
    hClose.Name = "HeaderClose"
    hClose.AutoButtonColor = false
    hClose.Text = ""
    hClose.Position = UDim2.new(1, -38, 0, 10)
    hClose.Size = UDim2.fromOffset(26, 26)
    hClose.ZIndex = 99
    T.ApplyGlass(hClose, "pill", { Radius = 7, Alpha = 0.30, NoSheen = true })
    Icons.Create(hClose, "close", 13, T.TextSecondary, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 100 })
    hClose.MouseButton1Click:Connect(dismissModal)
    hClose.Parent = bar

    Atlas.UI.ActiveBeeSelect = { modal, modalBuilders.Bee, actionName }
    modal.Parent = Atlas.UI.ScreenGui

    if Atlas.Services and Atlas.Services.UserInputService and Atlas.Services.UserInputService.InputBegan then
      pcall(function()
        local escConn = Atlas.Services.UserInputService.InputBegan:Connect(function(inp)
          if inp and inp.KeyCode == Enum.KeyCode.Escape and not (Atlas.State and Atlas.State.CapturingMenuKey) then
            dismissModal()
          end
        end)
        if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
          Atlas.ConnectionManager:Add("modal_escape", escConn)
        end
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
    if not (section and section.Box) then return nil end
    return Atlas.UI.AddButton(tostring(buttonLabel or "Configure"), section, function()
      openModal(buttonLabel, modalTitle, cfgTbl, cfgKey)
    end, { Variant = "secondary", Icon = "sliders_h" })
  end
  Atlas.UI.AddModalButton = _R[65]

  -- --------------------------------------------------------------------------
  -- 10. Shared Modal Data Lists & Amulet Modal Builder
  -- --------------------------------------------------------------------------
  _R[11] = {
    "Blue Drive", "Red Drive", "White Drive", "Glitched Drive",
    "Gumdrops", "Stinger", "Enzymes", "Glue", "Oil", "Snowflake",
    "Blue Extract", "Red Extract", "Jelly Beans", "Cloud Vial",
    "Tropical Drink", "Purple Potion", "Super Smoothie",
  }

  _R[99] = {
    Gumdrops = 2, Stinger = 30, Enzymes = 10, Glue = 10, Oil = 10,
    Snowflake = 3, ["Blue Extract"] = 10, ["Red Extract"] = 10,
    ["Jelly Beans"] = 1, ["Cloud Vial"] = 3, ["Tropical Drink"] = 10,
    ["Purple Potion"] = 15, ["Super Smoothie"] = 20,
  }

  local function collectAmuletPools(amuletName)
    local amuletDef = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amuletName]
    if not (amuletDef and type(amuletDef.Mods) == "table") then return {} end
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
      local hdrText = item.Pool and ("Pool " .. poolNum .. " — " .. tostring(item.Select) .. " Mod(s)") or ("Pool " .. poolNum)
      local hdr = Atlas.UI.AddLabel(hdrText, host, false, { Color = T.AccentSoft, Size = 13, FontRole = "Heading" })
      table.insert(host.Objects, hdr)
      if item.Pool then
        for _, sub in ipairs(item.Pool) do
          local desc = tostring(sub.Desc or "")
          local minV = type(sub.Value) == "table" and sub.Value[1] or 0
          local maxV = type(sub.Value) == "table" and (sub.Value[2] or sub.Value[1]) or minV
          local res = math.abs(tonumber(sub.Resolution) or 0.01)
          if string.find(desc, "%", 1, true) then minV, maxV, res = minV * 100, maxV * 100, res * 100 end
          if minV < 0 or maxV < 0 then minV, maxV = math.abs(minV), math.abs(maxV) end
          if minV > maxV then minV, maxV = maxV, minV end
          local tail = string.match(desc, "%s(.+)") or desc
          local chancePct = nil
          if sub.Chance and sub.Chance ~= 1 then chancePct = math.floor(sub.Chance * 1000) / 10
          elseif item.Chance and item.Chance ~= 1 then chancePct = math.floor(item.Chance * 1000) / 10 end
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
        if string.find(desc, "%", 1, true) then minV, maxV, res = minV * 100, maxV * 100, res * 100 end
        if minV < 0 or maxV < 0 then minV, maxV = math.abs(minV), math.abs(maxV) end
        if minV > maxV then minV, maxV = maxV, minV end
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
    if type(cfgMap) ~= "table" then cfgMap = {}; cfgTbl[cfgKey] = cfgMap end
    local tb = findChild(scroll, "TextBox", "TextBox")
    if tb then tb:Destroy() end
    local lay = findChild(scroll, nil, "UIListLayout")
    if lay then lay.Padding = UDim.new(0, 6) end

    local isFixedTier = (string.find(amuletTitle, "King Beetle", 1, true) ~= nil) or (string.find(amuletTitle, "Moon", 1, true) ~= nil)
    local isStar = (string.find(amuletTitle, "Star Amulet", 1, true) ~= nil)
    if not isFixedTier and not cfgMap.Type then cfgMap.Type = "Bronze" end
    local fullAmuletName = isFixedTier and amuletTitle or (tostring(cfgMap.Type or "Bronze") .. " " .. amuletTitle)
    local pools = collectAmuletPools(fullAmuletName)
    local host = { Box = scroll, Objects = {}, _buildGen = 1, _curGen = 1 }

    local infoCard = Instance.new("Frame")
    infoCard.Name = "AmuletHintCard"
    infoCard.LayoutOrder = nextSectionOrder(host)
    infoCard.Size = UDim2.new(1, 0, 0, 0)
    infoCard.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyCardStyle(infoCard, { Tier = "subcard", Radius = 9, Padding = 9, LayoutPadding = 4 })
    infoCard.Parent = scroll
    T.CreateText(infoCard, { Order = 1, Text = "You cannot enable more required mods than available in the pool.", Size = 11, Color = T.TextSecondary })
    T.CreateText(infoCard, { Order = 2, Text = "When more optional mods are enabled than slots available, it replaces whenever every rolled mod is wanted.", Size = 11, Color = T.TextSecondary })

    local titleLbl = Atlas.UI.AddLabel(fullAmuletName, host, false, { Color = T.TextPrimary, Size = 15, FontRole = "Heading" })
    titleLbl.Size = UDim2.new(1, 0, 0, 24)

    if not isFixedTier then
      local tiers = { "Bronze", "Silver", "Gold", "Diamond" }
      if amuletTitle ~= "Stick Bug Amulet" then table.insert(tiers, "Supreme") end
      local tierDd = nil
      local function onTierChange(newTier, oldTier)
        if newTier == oldTier then return end
        host._buildGen = (host._buildGen or 1) + 1
        host._curGen = host._buildGen
        for _, item in ipairs(host.Objects) do pcall(function() item:Destroy() end) end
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
      Atlas.UI.Controls.SetDropdown(tierDd, cfgMap.Type, true)
    end
    buildAmuletPoolsUI(host, cfgMap, pools, isStar)
  end

  _R[12] = {
    "Bee Bear", "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear",
    "Gummy Bear", "Honey Bee", "Mother Bear", "Onett", "Panda Bear",
    "Polar Bear", "Riley Bee", "Science Bear", "Spirit Bear", "Stick Bug",
  }
  if _R[74] then
    table.remove(_R[12], 1)
  end
  return
end
