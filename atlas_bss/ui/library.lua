-- ============================================================================
-- Atlas BSS :: ui/library.lua
-- Atlas Deck UI v5 — Ground-Up Compact Bento Control Engine
-- (6-Hub Left Dock + Slim Segmented Sub-Views, 2-Column Tactile Bento Toggle
--  Tile Grids, Thumb Stepper Sliders, Mobile-Safe Floating Popovers,
--  Cross-Hub Global Search, Native HSV Picker, Modal Host & Amulet Builder)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local Build = Atlas.UI._build
  local findChild = T.FindChild
  local getViewportSize = T.GetViewportSize
  local getSafeInsets = T.GetSafeInsets
  local getSafeTopInset = T.GetSafeTopInset
  local getSafeBottomInset = T.GetSafeBottomInset
  local mainFrame = _R[6] or Atlas.UI.MainFrame
  local isDesktop = (_R[82] == true)
  local wrappedLabels = _R[80] or {}
  _R[80] = wrappedLabels

  -- Compact mobile-first heights (fits ~2x more settings per screen than v4!)
  local ROW_H = isDesktop and 32 or 34
  local TILE_H = isDesktop and 32 or 34
  local BTN_H = isDesktop and 32 or 34
  local INPUT_H = isDesktop and 32 or 34
  local SLIDER_H = isDesktop and 42 or 44
  local TWO_COL_BREAKPOINT = 560

  local FAST_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  local SPRING_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
  local MAIN_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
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

  -- Pure geometry helper (Android bottom-nav safe + unit-testable!)
  Atlas.UI.ComputePopoverRect = function(anchorPos, anchorSize, popW, popH, vpSize, safeTop, safeBottom)
    local vpW = (vpSize and vpSize.X > 0) and vpSize.X or 1280
    local vpH = (vpSize and vpSize.Y > 0) and vpSize.Y or 720
    local topMargin = math.max(8, (tonumber(safeTop) or 0) + 4)
    local botMargin = math.max(12, tonumber(safeBottom) or getSafeBottomInset() or 14)
    local margin = 8
    local w = math.clamp(math.floor(popW or 230), 180, math.max(180, math.floor(vpW - margin * 2)))
    local maxAvailH = math.max(100, math.floor(vpH - topMargin - botMargin))
    local h = math.clamp(math.floor(popH or 190), 80, maxAvailH)

    local ax = (anchorPos and anchorPos.X) or (vpW * 0.5 - w * 0.5)
    local ay = (anchorPos and anchorPos.Y) or (vpH * 0.5)
    local aw = (anchorSize and anchorSize.X) or w
    local ah = (anchorSize and anchorSize.Y) or 34

    local x = math.floor(ax + aw - w)
    if x < margin then x = math.floor(ax) end
    x = math.clamp(x, margin, math.max(margin, math.floor(vpW - w - margin)))

    local spaceBelow = (vpH - botMargin) - (ay + ah + 5)
    local spaceAbove = (ay - 5) - topMargin
    local y, flipped = 0, false
    if spaceBelow >= h or spaceBelow >= spaceAbove then
      y = math.floor(ay + ah + 5)
      if y + h > vpH - botMargin then
        h = math.max(96, math.floor(vpH - botMargin - y))
      end
    else
      flipped = true
      if spaceAbove < h then
        h = math.max(96, math.floor(spaceAbove))
      end
      y = math.max(topMargin, math.floor(ay - h - 5))
    end
    return x, y, w, h, flipped
  end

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
  -- 2. Responsive 2-Column Bento Reflow, Window Resize Grip & Minimize
  -- --------------------------------------------------------------------------
  local function reflowGridPage(page, winW)
    if not page or not page.gridWrap then return end
    local wantTwo = (page.allowTwoCol == true) and ((winW or 680) >= TWO_COL_BREAKPOINT) and (page.col2HasCards == true)
    if page._isTwoCol == wantTwo then
      return
    end
    page._isTwoCol = wantTwo
    if page.gridLayout then
      page.gridLayout.FillDirection = wantTwo and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
      page.gridLayout.Padding = UDim.new(0, 7)
    end
    if page.col1 then
      page.col1.Size = wantTwo and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
    end
    if page.col2 then
      page.col2.Size = wantTwo and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
      page.col2.Visible = (page.col2HasCards == true)
    end
  end

  local function reflowAllPages(winW)
    for _, page in ipairs(allTabPages) do
      reflowGridPage(page, winW)
    end
  end

  local mainResizeHit = isDesktop and 18 or 24
  local resizeHandle = Instance.new("Frame")
  resizeHandle.Name = "Resize"
  resizeHandle.BackgroundTransparency = 1
  resizeHandle.BorderSizePixel = 0
  resizeHandle.Position = UDim2.new(1, -mainResizeHit, 1, -mainResizeHit)
  resizeHandle.Size = UDim2.fromOffset(mainResizeHit, mainResizeHit)
  resizeHandle.ZIndex = 10
  resizeHandle.Parent = mainFrame

  local mGripOff = mainResizeHit - 16
  for idx, off in ipairs({ { 10 + mGripOff, 10 + mGripOff }, { 5 + mGripOff, 10 + mGripOff }, { 10 + mGripOff, 5 + mGripOff } }) do
    local dot = Instance.new("Frame")
    dot.Name = "Grip_" .. idx
    dot.BackgroundColor3 = T.TextMuted
    dot.BackgroundTransparency = 0.2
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
      local minSz = _R[88] or Vector2.new(328, 248)
      local uis = mainFrame:FindFirstChild("UIScale")
      local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
      local vp = getViewportSize()
      local tsI, rsI, bsI, lsI = getSafeInsets()
      local maxW = math.max(minSz.X, math.floor((vp.X - lsI - rsI - 8) / sc))
      local maxH = math.max(minSz.Y, math.floor((vp.Y - tsI - bsI - 8) / sc))
      local w = math.clamp(math.floor(resizeSizeStart.X + (pos.X - resizeMouseStart.X) / sc), minSz.X, maxW)
      local h = math.clamp(math.floor(resizeSizeStart.Y + (pos.Y - resizeMouseStart.Y) / sc), minSz.Y, maxH)
      mainFrame.Size = UDim2.fromOffset(w, h)
      _R[89] = Vector2.new(w, h)
      if Atlas.UI._searchBox then
        Atlas.UI._searchBox.Visible = (w >= 470)
        Atlas.UI._searchBox.Size = UDim2.fromOffset((w >= 680) and 180 or 126, 26)
      end
      if Atlas.UI._statusPill then
        Atlas.UI._statusPill.Visible = (w >= 410)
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
      local curSz = _R[89] or Vector2.new(720, 390)
      resizeHandle.Visible = not collapsed
      if Atlas.UI._leftDock then
        local dockScrollObj = Atlas.UI._navScroll
        if dockScrollObj then dockScrollObj.Visible = not collapsed end
      end
      if Atlas.UI._contentHost then Atlas.UI._contentHost.Visible = not collapsed end
      if Atlas.UI._minimizeIcon then
        Atlas.UI._minimizeIcon.Image = collapsed and Icons.Ids.plus or Icons.Ids.minus
      end
      T.Tween(mainFrame, MAIN_TWEEN, {
        Size = UDim2.fromOffset(curSz.X, collapsed and (Atlas.UI._headerHeight or 38) or curSz.Y),
      })
    end)
  end

  -- --------------------------------------------------------------------------
  -- 3. 6-Hub Left Icon Dock Architecture + Slim Segmented Sub-Views + Search
  -- --------------------------------------------------------------------------
  local dockScroll = Atlas.UI._navScroll or _R[87]
  local contentHost = Atlas.UI._contentHost or mainFrame

  local HUB_SPECS = {
    Play  = { order = 1, label = "Play",  icon = Icons.Ids.home },
    Farm  = { order = 2, label = "Farm",  icon = Icons.Ids.farming },
    Fight = { order = 3, label = "Fight", icon = Icons.Ids.combat },
    World = { order = 4, label = "World", icon = Icons.Ids.planters },
    Logs  = { order = 5, label = "Logs",  icon = Icons.Ids.radio },
    Setup = { order = 6, label = "Setup", icon = Icons.Ids.config },
  }

  -- Maps every tab file / SelectTab(name) cleanly onto its unified Dock Hub
  local LEGACY_TAB_TO_HUB = {
    Home        = { hub = "Play",  sub = "Dashboard", icon = "home" },
    Progression = { hub = "Play",  sub = "Auto-Prog", icon = "progression" },
    Farming     = { hub = "Farm",  sub = nil,         icon = "farming" },
    Combat      = { hub = "Fight", sub = nil,         icon = "combat" },
    Quests      = { hub = "Fight", sub = "Quests",    icon = "quests" },
    RBC         = { hub = "Fight", sub = "RBC",       icon = "rbc" },
    Planters    = { hub = "World", sub = nil,         icon = "planters" },
    Toys        = { hub = "World", sub = nil,         icon = "toys" },
    Debug       = { hub = "Logs",  sub = nil,         icon = "debug" },
    Webhook     = { hub = "Logs",  sub = "Webhooks",  icon = "webhook" },
    Config      = { hub = "Setup", sub = nil,         icon = "config" },
  }

  local hubsById = {}
  local hubOrderList = {}
  local activeHub = nil
  Atlas.UI._tabs = {}
  Atlas.UI._hubs = hubsById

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
    sc.ScrollBarThickness = 3
    sc.ScrollBarImageColor3 = T.Border
    sc.ScrollBarImageTransparency = 0.2
    sc.Visible = false
    sc.ZIndex = 3
    T.ApplyPadding(sc, 2, 6, 10, 1)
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
    gridLayout.Padding = UDim.new(0, 7)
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
    c1Lay.Padding = UDim.new(0, 7)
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
    c2Lay.Padding = UDim.new(0, 7)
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
    col1:SetAttribute("_atlasGridPageIdx", #allTabPages + 1)
    col2:SetAttribute("_atlasGridPageIdx", #allTabPages + 1)
    col2:SetAttribute("_atlasIsCol2", true)
    table.insert(allTabPages, page)

    local curW = (_R[89] and _R[89].X) or mainFrame.Size.X.Offset
    reflowGridPage(page, curW)
    return page
  end

  local function styleDockTile(hub, isActive)
    if not hub or not hub.button then return end
    if isActive then
      hub.button.BackgroundColor3 = T.AccentDim
      hub.button.BackgroundTransparency = 0.04
      if hub.stroke then
        hub.stroke.Color = T.Accent
        hub.stroke.Transparency = 0.15
      end
      if hub.indicator then
        hub.indicator.Visible = true
        hub.indicator.BackgroundColor3 = T.Accent
      end
      if hub.icon then hub.icon.ImageColor3 = T.AccentSoft end
      if hub.label then
        hub.label.TextColor3 = T.TextPrimary
        T.ApplyFont(hub.label, "Title")
      end
    else
      hub.button.BackgroundColor3 = T.BgSubCard
      hub.button.BackgroundTransparency = hub._searchHit and 0.25 or 0.96
      if hub.stroke then
        hub.stroke.Color = hub._searchHit and T.Cyan or T.BorderSubtle
        hub.stroke.Transparency = hub._searchHit and 0.20 or 1
      end
      if hub.indicator then
        hub.indicator.Visible = false
      end
      if hub.icon then hub.icon.ImageColor3 = hub._searchHit and T.Cyan or T.TextMuted end
      if hub.label then
        hub.label.TextColor3 = hub._searchHit and T.TextPrimary or T.TextMuted
        T.ApplyFont(hub.label, "Heading")
      end
    end
  end

  local function styleSubTabPill(subRec, isActive, hasSearchHit)
    if not subRec or not subRec.button then return end
    if isActive then
      subRec.button.BackgroundColor3 = T.Accent
      subRec.button.BackgroundTransparency = 0.02
      if subRec.stroke then
        subRec.stroke.Color = T.Accent
        subRec.stroke.Transparency = 0.08
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.TextOnAccent end
      if subRec.label then
        subRec.label.TextColor3 = T.TextOnAccent
        T.ApplyFont(subRec.label, "Title")
      end
    elseif hasSearchHit then
      subRec.button.BackgroundColor3 = T.InfoSoft
      subRec.button.BackgroundTransparency = 0.08
      if subRec.stroke then
        subRec.stroke.Color = T.Cyan
        subRec.stroke.Transparency = 0.20
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.Cyan end
      if subRec.label then
        subRec.label.TextColor3 = T.TextPrimary
        T.ApplyFont(subRec.label, "Heading")
      end
    else
      subRec.button.BackgroundColor3 = T.BgCard
      subRec.button.BackgroundTransparency = 0.06
      if subRec.stroke then
        subRec.stroke.Color = T.BorderSubtle
        subRec.stroke.Transparency = 0.35
      end
      if subRec.icon then subRec.icon.ImageColor3 = T.TextMuted end
      if subRec.label then
        subRec.label.TextColor3 = T.TextSecondary
        T.ApplyFont(subRec.label, "Heading")
      end
    end
  end

  Atlas.UI._refreshActiveTab = function()
    for _, hub in ipairs(hubOrderList) do
      styleDockTile(hub, hub == activeHub)
      for _, st in ipairs(hub.subTabs or {}) do
        styleSubTabPill(st, st == hub.activeSubTab, st._searchMatched)
      end
    end
  end

  local function selectSubTabInHub(hub, subRec)
    if not (hub and subRec) then return end
    closeActivePopover(true)
    hideGlassTooltip()
    hub.activeSubTab = subRec
    if hub.defaultPage and hub.defaultPage.scroll then
      hub.defaultPage.scroll.Visible = false
    end
    for _, st in ipairs(hub.subTabs) do
      local isAct = (st == subRec)
      if st.page and st.page.scroll then
        st.page.scroll.Visible = isAct
      end
      styleSubTabPill(st, isAct, st._searchMatched)
    end
    if subRec.page then
      local curW = (_R[89] and _R[89].X) or mainFrame.Size.X.Offset
      reflowGridPage(subRec.page, curW)
    end
  end

  local applyGlobalSearch -- forward decl

  local function selectHub(hub, targetSubName)
    if not hub then return end
    closeActivePopover(true)
    hideGlassTooltip()
    activeHub = hub
    for _, other in ipairs(hubOrderList) do
      local isAct = (other == hub)
      if other.container then other.container.Visible = isAct end
      styleDockTile(other, isAct)
    end
    if Atlas.UI.SetHubBanner then
      pcall(Atlas.UI.SetHubBanner, hub.hubTitle or hub.id)
    end
    if targetSubName and type(targetSubName) == "string" then
      local low = string.lower(targetSubName)
      for _, st in ipairs(hub.subTabs or {}) do
        if string.lower(st.name) == low or string.find(string.lower(st.name), low, 1, true) then
          selectSubTabInHub(hub, st)
          break
        end
      end
    elseif not hub.activeSubTab and #(hub.subTabs or {}) > 0 then
      selectSubTabInHub(hub, hub.subTabs[1])
    end
    if Atlas.UI._searchInput and tostring(Atlas.UI._searchInput.Text or "") ~= "" and applyGlobalSearch then
      applyGlobalSearch(Atlas.UI._searchInput.Text, true)
    end
  end

  local function ensureHub(hubId)
    if hubsById[hubId] then
      return hubsById[hubId]
    end
    local spec = HUB_SPECS[hubId] or { order = 50 + #hubOrderList, label = tostring(hubId), icon = Icons.Ids.layers }

    -- Compact Dock Tile Button (50x42 squircle: Icon on top, Bold label underneath)
    local btn = Instance.new("TextButton")
    btn.Name = "Hub_" .. tostring(hubId)
    btn.LayoutOrder = spec.order
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Size = UDim2.new(1, 0, 0, isDesktop and 46 or 40)
    btn.ZIndex = 7
    T.ApplyCorner(btn, 9)
    local bStroke = T.ApplyStroke(btn, T.BorderSubtle, 1, 1)
    btn.Parent = dockScroll

    local ind = Instance.new("Frame")
    ind.Name = "ActiveBar"
    ind.BackgroundColor3 = T.Accent
    ind.BorderSizePixel = 0
    ind.AnchorPoint = Vector2.new(0, 0.5)
    ind.Position = UDim2.new(0, 0, 0.5, 0)
    ind.Size = UDim2.fromOffset(3, 20)
    ind.Visible = false
    ind.ZIndex = 9
    T.ApplyCorner(ind, 99)
    ind.Parent = btn

    local ico = Icons.Create(btn, spec.icon, isDesktop and 17 or 15, T.TextMuted, {
      Name = "Icon",
      AnchorPoint = Vector2.new(0.5, 0),
      Position = UDim2.new(0.5, 0, 0, isDesktop and 6 or 5),
      ZIndex = 8,
    })

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Heading")
    lbl.Text = spec.label
    lbl.TextColor3 = T.TextMuted
    lbl.TextSize = isDesktop and 10 or 9
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.new(0, 2, 1, isDesktop and -16 or -14)
    lbl.Size = UDim2.new(1, -4, 0, 12)
    lbl.ZIndex = 8
    lbl.Parent = btn

    -- Hub Container inside ContentHost
    local container = Instance.new("Frame")
    container.Name = "HubPage_" .. tostring(hubId)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Size = UDim2.fromScale(1, 1)
    container.Visible = false
    container.ZIndex = 3
    container.Parent = contentHost

    -- Slim 28px Segmented Sub-Tab Bar (auto-hides if hub has <=1 sub-tab)
    local subStrip = Instance.new("ScrollingFrame")
    subStrip.Name = "SubTabStrip"
    subStrip.Active = true
    subStrip.BackgroundTransparency = 1
    subStrip.BorderSizePixel = 0
    subStrip.Position = UDim2.fromOffset(0, 0)
    subStrip.Size = UDim2.new(1, 0, 0, 28)
    subStrip.CanvasSize = UDim2.fromOffset(0, 0)
    subStrip.AutomaticCanvasSize = Enum.AutomaticSize.X
    subStrip.ScrollingDirection = Enum.ScrollingDirection.X
    pcall(function() subStrip.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    subStrip.ScrollBarThickness = 0
    subStrip.Visible = false
    subStrip.ZIndex = 5
    T.ApplyPadding(subStrip, 1, 2, 1, 1)
    local stLay = Instance.new("UIListLayout")
    stLay.FillDirection = Enum.FillDirection.Horizontal
    stLay.VerticalAlignment = Enum.VerticalAlignment.Center
    stLay.SortOrder = Enum.SortOrder.LayoutOrder
    stLay.Padding = UDim.new(0, 5)
    stLay.Parent = subStrip
    subStrip.Parent = container

    local pageArea = Instance.new("Frame")
    pageArea.Name = "PageArea"
    pageArea.BackgroundTransparency = 1
    pageArea.BorderSizePixel = 0
    pageArea.ClipsDescendants = true
    pageArea.Position = UDim2.fromOffset(0, 0)
    pageArea.Size = UDim2.fromScale(1, 1)
    pageArea.ZIndex = 3
    pageArea.Parent = container

    local hub = {
      id = hubId,
      name = hubId,
      hubTitle = spec.label,
      order = spec.order,
      button = btn,
      stroke = bStroke,
      indicator = ind,
      icon = ico,
      label = lbl,
      container = container,
      subStrip = subStrip,
      pageArea = pageArea,
      subTabs = {},
      subTabsByName = {},
      activeSubTab = nil,
      defaultPage = nil,
      _searchHit = false,
    }

    hub.AddSubTab = function(subTitle, subIcon, makeDefault, allowTwoCol)
      local sName = tostring(subTitle or "General")
      local existing = hub.subTabsByName[string.lower(sName)]
      if existing then
        if makeDefault then
          selectSubTabInHub(hub, existing)
        end
        return existing.page.col1, existing.page.col2, existing
      end

      local idx = #hub.subTabs + 1
      local sb = Instance.new("TextButton")
      sb.Name = "Sub_" .. sName
      sb.LayoutOrder = idx
      sb.AutoButtonColor = false
      sb.BorderSizePixel = 0
      sb.Text = ""
      sb.AutomaticSize = Enum.AutomaticSize.X
      sb.Size = UDim2.fromOffset(0, 25)
      sb.ZIndex = 6
      T.ApplyCorner(sb, 8)
      T.ApplyPadding(sb, 0, 10, 0, 9)
      local sbStroke = T.ApplyStroke(sb, T.BorderSubtle, 1, 0.35)
      local sbLay = Instance.new("UIListLayout")
      sbLay.FillDirection = Enum.FillDirection.Horizontal
      sbLay.VerticalAlignment = Enum.VerticalAlignment.Center
      sbLay.SortOrder = Enum.SortOrder.LayoutOrder
      sbLay.Padding = UDim.new(0, 5)
      sbLay.Parent = sb
      sb.Parent = subStrip

      local sbIco = nil
      if subIcon then
        sbIco = Icons.Create(sb, subIcon, 12, T.TextMuted, { Order = 1, ZIndex = 7 })
      end
      local sbLbl = Instance.new("TextLabel")
      sbLbl.Name = "Label"
      sbLbl.LayoutOrder = 2
      sbLbl.BackgroundTransparency = 1
      T.ApplyFont(sbLbl, "Heading")
      sbLbl.Text = sName
      sbLbl.TextColor3 = T.TextSecondary
      sbLbl.TextSize = T.Sizes.SubTab
      sbLbl.AutomaticSize = Enum.AutomaticSize.X
      sbLbl.Size = UDim2.fromOffset(0, 25)
      sbLbl.ZIndex = 7
      sbLbl.Parent = sb

      local subPage = createGridPage(pageArea, hubId .. "_" .. sName, allowTwoCol ~= false)
      local subRec = {
        name = sName,
        isSubTab = true,
        hub = hub,
        button = sb,
        stroke = sbStroke,
        icon = sbIco,
        label = sbLbl,
        page = subPage,
        _searchMatched = false,
      }
      table.insert(hub.subTabs, subRec)
      hub.subTabsByName[string.lower(sName)] = subRec

      -- Show segmented sub-tab strip cleanly whenever >= 2 sub-tabs exist (or 1 explicit sub-tab)
      local showStrip = (#hub.subTabs >= 2)
      subStrip.Visible = showStrip
      pageArea.Position = UDim2.fromOffset(0, showStrip and 32 or 0)
      pageArea.Size = UDim2.new(1, 0, 1, showStrip and -32 or 0)

      sb.MouseButton1Click:Connect(function()
        selectSubTabInHub(hub, subRec)
      end)

      if makeDefault or not hub.activeSubTab then
        selectSubTabInHub(hub, subRec)
      else
        styleSubTabPill(subRec, false, false)
      end
      return subPage.col1, subPage.col2, subRec
    end

    btn.MouseButton1Click:Connect(function()
      selectHub(hub)
    end)
    pcall(function()
      btn.MouseEnter:Connect(function()
        if activeHub ~= hub then
          btn.BackgroundColor3 = T.BgSubCard
          btn.BackgroundTransparency = 0.20
          if hub.icon then hub.icon.ImageColor3 = T.TextPrimary end
          if hub.label then hub.label.TextColor3 = T.TextPrimary end
        end
      end)
      btn.MouseLeave:Connect(function()
        if activeHub ~= hub then styleDockTile(hub, false) end
      end)
    end)

    hubsById[hubId] = hub
    table.insert(hubOrderList, hub)
    styleDockTile(hub, false)
    return hub
  end

  -- Pre-create all 6 permanent Dock Hubs in exact visual order!
  for _, hId in ipairs({ "Play", "Farm", "Fight", "World", "Logs", "Setup" }) do
    ensureHub(hId)
  end

  -- Cross-Hub Search Engine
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
        if type(txt) == "string" and txt ~= "" and txt ~= "?" and txt ~= "−" and txt ~= "+" then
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

  local function collectAllColumns()
    local map = {}
    for _, hub in ipairs(hubOrderList) do
      if hub.defaultPage then
        map[hub.defaultPage.col1] = { hub = hub, sub = nil }
        if hub.defaultPage.col2 then map[hub.defaultPage.col2] = { hub = hub, sub = nil } end
      end
      for _, st in ipairs(hub.subTabs or {}) do
        if st.page then
          map[st.page.col1] = { hub = hub, sub = st }
          if st.page.col2 then map[st.page.col2] = { hub = hub, sub = st } end
        end
      end
    end
    return map
  end

  applyGlobalSearch = function(rawQuery, skipAutoJump)
    local query = string.lower((tostring(rawQuery or ""):gsub("^%s+", ""):gsub("%s+$", "")))
    if Atlas.UI._clearSearchBtn then
      Atlas.UI._clearSearchBtn.Visible = (query ~= "")
    end
    if type(Atlas.UI.Sections) ~= "table" then return end

    local colOwners = collectAllColumns()
    local hubHits = {}
    local subHits = {}

    for _, sec in ipairs(Atlas.UI.Sections) do
      local owner = sec and sec.ParentFrame and colOwners[sec.ParentFrame]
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
            hubHits[owner.hub] = true
            if owner.sub then subHits[owner.sub] = true end
            if sec._preSearchOpen == nil then sec._preSearchOpen = (sec.Open == true) end
            if not sec.Open then Atlas.UI.Controls.ToggleFolder(sec, true, false) end
          end
        end
      end
    end

    local firstMatchingHub = nil
    for _, hub in ipairs(hubOrderList) do
      hub._searchHit = (query ~= "") and (hubHits[hub] == true)
      if hub._searchHit and not firstMatchingHub then
        firstMatchingHub = hub
      end
      styleDockTile(hub, hub == activeHub)
      local firstHitSub = nil
      for _, st in ipairs(hub.subTabs or {}) do
        st._searchMatched = (query ~= "") and (subHits[st] == true)
        if st._searchMatched and not firstHitSub then firstHitSub = st end
        styleSubTabPill(st, st == hub.activeSubTab, st._searchMatched)
      end
      if query ~= "" and hub == activeHub and firstHitSub and (not hub.activeSubTab or not hub.activeSubTab._searchMatched) then
        selectSubTabInHub(hub, firstHitSub)
      end
    end

    if not skipAutoJump and query ~= "" and firstMatchingHub and activeHub and not hubHits[activeHub] then
      selectHub(firstMatchingHub)
    end
  end
  Atlas.UI.ApplySearchFilter = applyGlobalSearch

  if Atlas.UI._searchInput then
    Atlas.UI._searchInput.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then return end
      applyGlobalSearch(Atlas.UI._searchInput.Text)
    end)
  end
  if Atlas.UI._clearSearchBtn and Atlas.UI._searchInput then
    Atlas.UI._clearSearchBtn.MouseButton1Click:Connect(function()
      Atlas.UI._searchInput.Text = ""
      applyGlobalSearch("")
    end)
  end

  -- Public Hub + Legacy Tab API
  Atlas.UI.GetHub = ensureHub

  Atlas.UI.AddTab = function(name, _legacyOrder, icon, twoColumns, isDefault)
    local tabName = tostring(name or "Tab")
    local mapInfo = LEGACY_TAB_TO_HUB[tabName]
    local hubId = (mapInfo and mapInfo.hub) or tabName
    local hub = ensureHub(hubId)

    -- Register alias so SelectTab(tabName) always finds the exact hub & sub-tab
    local aliasRec = {
      name = tabName,
      hub = hub,
      defaultSub = mapInfo and mapInfo.sub or nil,
      AddSubTab = hub.AddSubTab,
    }
    Atlas.UI._tabs[tabName] = aliasRec

    if mapInfo and mapInfo.sub then
      local c1, c2, subRec = hub.AddSubTab(mapInfo.sub, mapInfo.icon or icon, isDefault == true, twoColumns ~= false)
      aliasRec.subRec = subRec
      if isDefault or not activeHub then
        selectHub(hub, mapInfo.sub)
      end
      return c1, aliasRec, c2
    end

    if not hub.defaultPage then
      hub.defaultPage = createGridPage(hub.pageArea, hubId .. "_Main", twoColumns ~= false)
      if #(hub.subTabs or {}) == 0 then
        hub.defaultPage.scroll.Visible = true
      end
    end
    if isDefault or not activeHub then
      selectHub(hub)
    end
    return hub.defaultPage.col1, aliasRec, hub.defaultPage.col2
  end

  Atlas.UI.SelectTab = function(tabName, subTabName)
    if type(tabName) ~= "string" then return false end
    local hub = hubsById[tabName]
    local subTarget = subTabName
    if not hub then
      local alias = Atlas.UI._tabs[tabName]
      if alias and alias.hub then
        hub = alias.hub
        subTarget = subTabName or alias.defaultSub
      else
        local mapInfo = LEGACY_TAB_TO_HUB[tabName]
        if mapInfo then
          hub = hubsById[mapInfo.hub]
          subTarget = subTabName or mapInfo.sub
        end
      end
    end
    if not hub then return false end
    if type(subTarget) == "string" then
      local SUB_ALIASES = {
        appearance = "Style",
        ["profiles & import"] = "Profiles",
        movement = "Move",
        ["diagnostics & cloud"] = "Cloud",
        ["anti-lag"] = "Perf",
        ["boost & detected"] = "Perf",
      }
      subTarget = SUB_ALIASES[string.lower(subTarget)] or subTarget
    end
    selectHub(hub, subTarget)
    return true
  end

  -- --------------------------------------------------------------------------
  -- 4. Floating Clean Tooltip (Only shown when explicitly triggered — zero `(i)` spam)
  -- --------------------------------------------------------------------------
  local activeTooltipFrame = nil
  hideGlassTooltip = function()
    if activeTooltipFrame then
      pcall(function() activeTooltipFrame:Destroy() end)
      activeTooltipFrame = nil
    end
  end
  Atlas.UI.HideTooltip = hideGlassTooltip

  local function showGlassTooltip(anchorObj, text)
    hideGlassTooltip()
    if not (anchorObj and type(text) == "string" and text ~= "") then return end
    local overlay = getOverlayParent()
    if not overlay then return end

    local vp = getViewportSize()
    local ins = getGuiInsetOffset()
    local ap = (anchorObj.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)) + ins
    local as = anchorObj.AbsoluteSize or Vector2.new(20, 20)
    local tipW = math.clamp(math.floor(math.min(250, vp.X - 24)), 170, 250)
    local okSz, sz = pcall(function()
      return Atlas.Services.TextService:GetTextSize(text, 11, T.Fonts.Body, Vector2.new(tipW - 18, 160))
    end)
    local tipH = (okSz and sz and sz.Y > 0) and math.clamp(sz.Y + 14, 30, 150) or 46
    local x, y, w, h = Atlas.UI.ComputePopoverRect(ap, as, tipW, tipH, vp, getSafeTopInset(), getSafeBottomInset())

    local tip = Instance.new("Frame")
    tip.Name = "DeckTooltip"
    tip.Position = UDim2.fromOffset(x, y)
    tip.Size = UDim2.fromOffset(w, h)
    tip.ZIndex = 195
    T.ApplySurface(tip, "popover", { Radius = 9 })
    T.ApplyPadding(tip, 6, 9, 6, 9)
    local tipLbl = Build.Label(text, { Size = 11, FontRole = "Body", Color = T.TextPrimary, Wrap = true })
    tipLbl.Size = UDim2.new(1, 0, 1, 0)
    tipLbl.ZIndex = 196
    tipLbl.Parent = tip
    tip.Parent = overlay
    activeTooltipFrame = tip
  end
  Atlas.UI.ShowTooltip = showGlassTooltip

  -- --------------------------------------------------------------------------
  -- 5. Clean Bento Section Panel (Compact 26px header, supports ToggleGrid!)
  -- --------------------------------------------------------------------------
  local function nextSectionOrder(section)
    local n = (section._nextOrder or 0) + 1
    section._nextOrder = n
    return n
  end

  -- Flush open 2-column Toggle Tile pair whenever a non-tile control is added
  local function flushTilePair(section)
    if section then
      section._openTilePair = nil
    end
  end

  local function markPageCol2Used(parentFrame)
    if not parentFrame then return end
    local okIs2, is2 = pcall(function() return parentFrame:GetAttribute("_atlasIsCol2") end)
    if okIs2 and is2 == true then
      local okIdx, pIdx = pcall(function() return parentFrame:GetAttribute("_atlasGridPageIdx") end)
      local page = (okIdx and type(pIdx) == "number") and allTabPages[pIdx] or nil
      if page then
        page.col2HasCards = true
        page._isTwoCol = nil
        local curW = (_R[89] and _R[89].X) or mainFrame.Size.X.Offset
        reflowGridPage(page, curW)
      end
    end
  end

  Atlas.UI.AddSection = function(title, col1, col2, opts)
    local targetParent = col2 or col1
    if not targetParent then return nil end
    markPageCol2Used(targetParent)

    local startOpen = not (opts and opts.Collapsed == true)
    local isGrid = (opts and opts.ToggleGrid == true)

    local card = Instance.new("Frame")
    card.Name = "Section_" .. tostring(title or "Group")
    card.BorderSizePixel = 0
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Size = UDim2.new(1, 0, 0, 0)
    card.ZIndex = 4
    T.ApplySurface(card, (opts and opts.Tier) or "card", { Radius = T.Radius.Card })

    local cLay = Instance.new("UIListLayout")
    cLay.SortOrder = Enum.SortOrder.LayoutOrder
    cLay.Padding = UDim.new(0, 0)
    cLay.Parent = card

    -- Compact 32px Bento Group Header
    local header = Instance.new("TextButton")
    header.Name = "Header"
    header.LayoutOrder = 1
    header.AutoButtonColor = false
    header.BackgroundTransparency = 1
    header.BorderSizePixel = 0
    header.Text = ""
    header.Size = UDim2.new(1, 0, 0, 32)
    header.ZIndex = 5
    header.Parent = card

    local leftX = 9
    if opts and opts.Icon then
      local icoCol = opts.IconColor or T.Accent
      local icoBox, icoImg = Icons.Create(header, opts.Icon, 12, icoCol, {
        Name = "Icon",
        Badge = true,
        BadgePadding = 4,
        Radius = 6,
        BadgeBg = T.BgSurface,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0),
        ZIndex = 6,
      })
      if not opts.IconColor and Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { icoImg, T.Accent, prop = "ImageColor3" })
      end
      leftX = 33
    end

    local rightReserve = 28
    if opts and type(opts.Badge) == "string" and opts.Badge ~= "" then
      local bw = tonumber(opts.BadgeWidth) or 56
      local bdg = Atlas.UI.Components.CreateBadge(header, {
        Name = "HeaderBadge",
        Text = opts.Badge,
        Variant = opts.BadgeVariant or "accent",
        Width = bw,
        Height = 18,
        FontRole = opts.BadgeFontRole or "Mono",
      })
      bdg.AnchorPoint = Vector2.new(1, 0.5)
      bdg.Position = UDim2.new(1, -28, 0.5, 0)
      bdg.ZIndex = 6
      rightReserve = 34 + bw
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Title")
    titleLbl.Text = tostring(title or "")
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = T.Sizes.SectionHeader
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(leftX, 0)
    titleLbl.Size = UDim2.new(1, -(leftX + rightReserve), 1, 0)
    titleLbl.ZIndex = 6
    titleLbl.Parent = header

    local chev = Icons.Create(header, "chevron_down", 13, T.TextMuted, {
      Name = "Chevron",
      AnchorPoint = Vector2.new(1, 0.5),
      Position = UDim2.new(1, -9, 0.5, 0),
      ZIndex = 6,
    })
    chev.Rotation = startOpen and 0 or -90

    local hRule = Instance.new("Frame")
    hRule.Name = "HeaderRule"
    hRule.BackgroundColor3 = T.BorderSubtle
    hRule.BackgroundTransparency = 0.25
    hRule.BorderSizePixel = 0
    hRule.Position = UDim2.new(0, 8, 1, -1)
    hRule.Size = UDim2.new(1, -16, 0, 1)
    hRule.Visible = startOpen
    hRule.ZIndex = 6
    T.BindRole(hRule, "BackgroundColor3", "BorderSubtle")
    hRule.Parent = header

    local box = Instance.new("Frame")
    box.Name = "Body"
    box.LayoutOrder = 2
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.Size = UDim2.new(1, 0, 0, 0)
    box.Visible = startOpen
    box.ZIndex = 5
    T.ApplyPadding(box, 6, 8, 8, 8)
    local bLay = Instance.new("UIListLayout")
    bLay.SortOrder = Enum.SortOrder.LayoutOrder
    bLay.Padding = UDim.new(0, 5)
    bLay.Parent = box
    box.Parent = card

    card.Parent = targetParent

    local section = {
      Open = startOpen,
      Title = tostring(title or ""),
      ToggleGrid = isGrid,
      Instance = card,
      Header = header,
      HeaderRule = hRule,
      TitleLabel = titleLbl,
      Chevron = chev,
      Box = box,
      ParentFrame = targetParent,
      Dropdowns = {},
      _nextOrder = 0,
      _openTilePair = nil,
    }
    table.insert(Atlas.UI.Sections, section)

    header.MouseButton1Click:Connect(function()
      Atlas.UI.Controls.ToggleFolder(section, not section.Open, true)
    end)

    return section
  end

  Atlas.UI.Controls.ToggleFolder = function(section, open, animate)
    if not section then return end
    local wantOpen = (open == nil) and (not section.Open) or (open == true)
    if wantOpen and section.OnFirstOpen then
      local ofo = section.OnFirstOpen
      section.OnFirstOpen = nil
      if type(ofo) == "function" then pcall(ofo)
      elseif type(ofo) == "table" and type(ofo[1]) == "function" then pcall(ofo[1], table.unpack(ofo, 2)) end
    end
    section.Open = wantOpen
    if section.Box then section.Box.Visible = wantOpen end
    if section.HeaderRule then section.HeaderRule.Visible = wantOpen end
    if section.Chevron then
      if animate == false then
        section.Chevron.Rotation = wantOpen and 0 or -90
      else
        T.Tween(section.Chevron, FAST_TWEEN, { Rotation = wantOpen and 0 or -90 })
      end
    end
  end

  Atlas.UI.Controls.RefreshFolder = function() end
  Atlas.UI.Controls.RefreshAllOpenFolders = function() end

  -- --------------------------------------------------------------------------
  -- 6. Compact Bento Controls (Divider, Label, Button, Bento Toggle Tiles,
  --    Compact Switch Rows, Input, Keybind, Dropdown, Thumb Stepper Slider)
  -- --------------------------------------------------------------------------
  Atlas.UI.AddDivider = function(section, height, opts)
    if not (section and section.Box) then return nil end
    flushTilePair(section)
    local div = Build.Divider(opts and opts.Title or nil)
    div.LayoutOrder = nextSectionOrder(section)
    if type(height) == "number" and not (opts and opts.Title) then
      div.Size = UDim2.new(1, 0, 0, math.max(5, math.min(height, 12)))
    end
    div.Parent = section.Box
    return div
  end

  Atlas.UI.AddLabel = function(text, section, wrap, opts)
    if not (section and section.Box) then return nil end
    flushTilePair(section)
    local lbl = Build.Label(text, {
      Size = (opts and opts.Size) or T.Sizes.Caption,
      FontRole = (opts and opts.FontRole) or "Body",
      Color = (opts and opts.Color) or ((opts and opts.Muted) and T.TextMuted or T.TextSecondary),
      Align = (opts and opts.Align) or Enum.TextXAlignment.Left,
      Wrap = (wrap ~= false),
    })
    lbl.LayoutOrder = nextSectionOrder(section)
    if opts and opts.RichText then lbl.RichText = true end
    lbl.Parent = section.Box
    if wrap then table.insert(wrappedLabels, lbl) end
    return lbl
  end

  -- High-Contrast Action Button (WCAG-AA guaranteed text color on primary/danger/secondary!)
  Atlas.UI.AddButton = function(text, section, cb, opts)
    if not (section and section.Box) then return nil end
    flushTilePair(section)
    local variant = string.lower(tostring((opts and opts.Variant) or "secondary"))
    local isPrimary = (variant == "primary" or variant == "accent")
    local isDanger = (variant == "danger")

    local btn = Instance.new("TextButton")
    btn.Name = (opts and opts.Name) or "DeckButton"
    btn.LayoutOrder = nextSectionOrder(section)
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Size = UDim2.new(1, 0, 0, (opts and opts.Height) or BTN_H)
    btn.ZIndex = 5
    T.ApplyCorner(btn, T.Radius.Control)

    local fgCol, icoCol
    if isPrimary then
      btn.BackgroundColor3 = T.Accent
      btn.BackgroundTransparency = 0
      T.ApplyStroke(btn, T.Accent, 1, 0.25)
      fgCol = T.TextOnAccent
      icoCol = T.TextOnAccent
      table.insert(Atlas.UI.Elements.uicolor, { btn, T.Accent })
    elseif isDanger then
      btn.BackgroundColor3 = T.Danger
      btn.BackgroundTransparency = 0.06
      T.ApplyStroke(btn, T.Danger, 1, 0.20)
      fgCol = Color3.fromRGB(255, 255, 255)
      icoCol = Color3.fromRGB(255, 255, 255)
    else
      T.ApplySurface(btn, "pill", { Radius = T.Radius.Control })
      fgCol = T.TextPrimary
      icoCol = T.AccentSoft
    end

    local inner = Instance.new("Frame")
    inner.Name = "Content"
    inner.BackgroundTransparency = 1
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Position = UDim2.fromScale(0.5, 0.5)
    inner.AutomaticSize = Enum.AutomaticSize.X
    inner.Size = UDim2.fromOffset(0, BTN_H)
    inner.ZIndex = 6
    inner.Parent = btn
    local iLay = Instance.new("UIListLayout")
    iLay.FillDirection = Enum.FillDirection.Horizontal
    iLay.VerticalAlignment = Enum.VerticalAlignment.Center
    iLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
    iLay.SortOrder = Enum.SortOrder.LayoutOrder
    iLay.Padding = UDim.new(0, 6)
    iLay.Parent = inner

    if opts and opts.Icon then
      local ico = Icons.Create(inner, opts.Icon, 13, icoCol, { Order = 1, ZIndex = 7 })
      if isPrimary then
        table.insert(Atlas.UI.Elements.uicolor, { ico, T.TextOnAccent, role = "onAccent", prop = "ImageColor3" })
      elseif not isDanger then
        table.insert(Atlas.UI.Elements.uicolor, { ico, T.AccentSoft, role = "soft", prop = "ImageColor3" })
      end
    end

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.LayoutOrder = 2
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Title")
    lbl.Text = tostring(text or "")
    lbl.TextColor3 = fgCol
    lbl.TextSize = T.Sizes.Control
    lbl.AutomaticSize = Enum.AutomaticSize.X
    lbl.Size = UDim2.fromOffset(0, BTN_H)
    lbl.ZIndex = 7
    lbl.Parent = inner
    if isPrimary then
      table.insert(Atlas.UI.Elements.uicolor, { lbl, T.TextOnAccent, role = "onAccent", prop = "TextColor3" })
    end

    pcall(function()
      btn.MouseEnter:Connect(function()
        if isPrimary then
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.Accent2 })
        elseif isDanger then
          T.Tween(btn, FAST_TWEEN, { BackgroundTransparency = 0 })
        else
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
        end
      end)
      btn.MouseLeave:Connect(function()
        if isPrimary then
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.Accent })
        elseif isDanger then
          T.Tween(btn, FAST_TWEEN, { BackgroundTransparency = 0.06 })
        else
          T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
        end
      end)
    end)

    if type(cb) == "function" then
      btn.MouseButton1Click:Connect(cb)
    end
    btn.Parent = section.Box
    return btn
  end

  -- Tactile Toggle Visuals (Supports BOTH Compact 2-Column Bento Tiles AND Full-Width Switch Rows!)
  local function applyToggleVisuals(obj, on, instant)
    if not obj then return end
    local isDanger = (obj.Options and obj.Options.Danger == true)
    local activeCol = isDanger and T.Danger or T.Accent
    local activeBg = isDanger and T.DangerSoft or T.AccentDim
    local activeOnInk = isDanger and Color3.fromRGB(255, 255, 255) or T.TextOnAccent

    if obj._isTile then
      if obj.Instance then
        local bgCol = on and activeBg or T.BgSubCard
        if instant then
          obj.Instance.BackgroundColor3 = bgCol
        else
          T.Tween(obj.Instance, FAST_TWEEN, { BackgroundColor3 = bgCol })
        end
      end
      if obj.TileStroke then
        obj.TileStroke.Color = on and activeCol or T.BorderSubtle
        obj.TileStroke.Thickness = on and 1.4 or 1
        obj.TileStroke.Transparency = on and 0.12 or 0.38
      end
      if obj.CheckBox then
        local cbCol = on and activeCol or T.BgInput
        if instant then
          obj.CheckBox.BackgroundColor3 = cbCol
        else
          T.Tween(obj.CheckBox, FAST_TWEEN, { BackgroundColor3 = cbCol })
        end
      end
      if obj.CheckStroke then
        obj.CheckStroke.Color = on and activeCol or T.Border
      end
      if obj.CheckIcon then
        obj.CheckIcon.Visible = on
        obj.CheckIcon.ImageColor3 = activeOnInk
      end
      if obj.Label then
        obj.Label.TextColor3 = on and T.TextPrimary or T.TextSecondary
        T.ApplyFont(obj.Label, on and "Title" or "Heading")
      end
      return
    end

    -- Standard Compact Switch Row visuals
    local trackCol = on and activeCol or T.BgSurface
    local knobPos = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    local knobCol = on and activeOnInk or Color3.fromRGB(226, 232, 240)
    if obj.Track then
      if instant then
        obj.Track.BackgroundColor3 = trackCol
      else
        T.Tween(obj.Track, FAST_TWEEN, { BackgroundColor3 = trackCol })
      end
    end
    if obj.TrackStroke then
      obj.TrackStroke.Color = on and activeCol or T.Border
      obj.TrackStroke.Transparency = on and 0.08 or 0.35
    end
    if obj.Knob then
      if instant then
        obj.Knob.Position = knobPos
        obj.Knob.BackgroundColor3 = knobCol
      else
        T.Tween(obj.Knob, SPRING_TWEEN, { Position = knobPos })
        T.Tween(obj.Knob, FAST_TWEEN, { BackgroundColor3 = knobCol })
      end
    end
    if obj.RowStroke then
      obj.RowStroke.Color = on and activeCol or T.BorderSubtle
      obj.RowStroke.Transparency = on and 0.45 or 0.45
    end
    if obj.Instance then
      local rBg = on and activeBg or T.BgSubCard
      if instant then
        obj.Instance.BackgroundColor3 = rBg
      else
        T.Tween(obj.Instance, FAST_TWEEN, { BackgroundColor3 = rBg })
      end
    end
    if obj.Label then
      obj.Label.TextColor3 = on and T.TextPrimary or T.TextSecondary
      T.ApplyFont(obj.Label, on and "Title" or "Heading")
    end
  end

  Atlas.UI.AddToggle = function(text, section, cb, tbl, key, opts, _skipColor)
    if not (section and section.Box) then return nil end
    local useTile = (opts and opts.Tile == true)
      or ((section.ToggleGrid == true) and not (opts and (opts.FullWidth == true or opts.Danger == true or opts.Desc)))

    local obj
    if useTile then
      -- 2-Column Tactile Bento Chip inside a 34px TilePairRow (pure Lua pairRec — never attach fields to Roblox Instance!)
      local pairRec = section._openTilePair
      local pairFrame
      local slotIdx = 1
      if pairRec and pairRec.frame and pairRec.frame.Parent == section.Box and pairRec.count == 1 then
        pairFrame = pairRec.frame
        slotIdx = 2
        pairRec.count = 2
        if pairRec.firstTile and pairRec.firstTile.Parent == pairFrame then
          pairRec.firstTile.Size = UDim2.new(0.5, -3, 1, 0)
        end
        section._openTilePair = nil
      else
        pairFrame = Instance.new("Frame")
        pairFrame.Name = "TilePairRow"
        pairFrame.LayoutOrder = nextSectionOrder(section)
        pairFrame.BackgroundTransparency = 1
        pairFrame.BorderSizePixel = 0
        pairFrame.Size = UDim2.new(1, 0, 0, TILE_H)
        pairFrame.ZIndex = 5
        pairFrame.Parent = section.Box
      end

      local tile = Instance.new("TextButton")
      tile.Name = "ToggleTile_" .. tostring(text or "")
      tile.AutoButtonColor = false
      tile.BorderSizePixel = 0
      tile.Text = ""
      tile.Position = (slotIdx == 1) and UDim2.new(0, 0, 0, 0) or UDim2.new(0.5, 3, 0, 0)
      tile.Size = (slotIdx == 1) and UDim2.new(1, 0, 1, 0) or UDim2.new(0.5, -3, 1, 0)
      tile.ZIndex = 6
      T.ApplySurface(tile, "subcard", { Radius = 8 })
      local tileStroke = findChild(tile, nil, "UIStroke")
      tile.Parent = pairFrame
      if slotIdx == 1 then
        section._openTilePair = { frame = pairFrame, firstTile = tile, count = 1 }
      end

      local chkBox = Instance.new("Frame")
      chkBox.Name = "CheckBox"
      chkBox.BackgroundColor3 = T.BgInput
      chkBox.BorderSizePixel = 0
      chkBox.AnchorPoint = Vector2.new(0, 0.5)
      chkBox.Position = UDim2.new(0, 7, 0.5, 0)
      chkBox.Size = UDim2.fromOffset(16, 16)
      chkBox.ZIndex = 7
      T.ApplyCorner(chkBox, 5)
      local chkStroke = T.ApplyStroke(chkBox, T.Border, 1, 0.25)
      chkBox.Parent = tile

      local chkIco = Icons.Create(chkBox, "check", 11, T.TextOnAccent, {
        Name = "Check",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 8,
      })
      chkIco.Visible = false

      local lbl = Instance.new("TextLabel")
      lbl.Name = "Label"
      lbl.BackgroundTransparency = 1
      T.ApplyFont(lbl, "Heading")
      lbl.Text = tostring(text or "")
      lbl.TextColor3 = T.TextSecondary
      lbl.TextSize = 11
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.TextTruncate = Enum.TextTruncate.AtEnd
      lbl.Position = UDim2.fromOffset(28, 0)
      lbl.Size = UDim2.new(1, -33, 1, 0)
      lbl.ZIndex = 7
      lbl.Parent = tile

      obj = {
        _isTile = true,
        Text = tostring(text or ""),
        Options = opts,
        Callback = cb,
        Value1 = tbl,
        Value2 = key,
        Toggled = false,
        State = false,
        Instance = tile,
        Button = tile,
        Label = lbl,
        TileStroke = tileStroke,
        CheckBox = chkBox,
        CheckStroke = chkStroke,
        CheckIcon = chkIco,
      }
      liveToggles[obj] = true
      applyToggleVisuals(obj, false, true)

      tile.MouseButton1Click:Connect(function()
        Atlas.UI.Controls.ToggleSwitch(obj, nil, false)
      end)
      return obj
    end

    -- Full-Width Compact Tactile Switch Card (with optional clean inline subtitle — zero `(i)` clutter!)
    flushTilePair(section)
    local hasDesc = (opts and type(opts.Desc) == "string" and opts.Desc ~= "")
    local hasTip = (not hasDesc) and (opts and type(opts.Tooltip) == "string" and opts.Tooltip ~= "")
    local rowH = hasDesc and 44 or ROW_H

    local row = Instance.new("TextButton")
    row.Name = "ToggleRow"
    row.LayoutOrder = nextSectionOrder(section)
    row.AutoButtonColor = false
    row.BorderSizePixel = 0
    row.Text = ""
    row.Size = UDim2.new(1, 0, 0, rowH)
    row.ZIndex = 5
    T.ApplySurface(row, "subcard", { Radius = 8 })
    local rowStroke = findChild(row, nil, "UIStroke")
    row.Parent = section.Box

    local rightPad = hasTip and 68 or 48
    local lbl = Instance.new("TextLabel")
    lbl.Name = "Title"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Heading")
    lbl.Text = tostring(text or "")
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.Control
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = hasDesc and UDim2.fromOffset(9, 5) or UDim2.fromOffset(9, 0)
    lbl.Size = hasDesc and UDim2.new(1, -(rightPad + 12), 0, 17) or UDim2.new(1, -(rightPad + 12), 1, 0)
    lbl.ZIndex = 6
    lbl.Parent = row

    if hasDesc then
      local sub = Instance.new("TextLabel")
      sub.Name = "Subtitle"
      sub.BackgroundTransparency = 1
      T.ApplyFont(sub, "Body")
      sub.Text = tostring(opts.Desc)
      sub.TextColor3 = T.TextMuted
      sub.TextSize = 10
      sub.TextXAlignment = Enum.TextXAlignment.Left
      sub.TextTruncate = Enum.TextTruncate.AtEnd
      sub.Position = UDim2.fromOffset(9, 23)
      sub.Size = UDim2.new(1, -(rightPad + 12), 0, 15)
      sub.ZIndex = 6
      sub.Parent = row
    elseif hasTip then
      local tipBtn = Instance.new("TextButton")
      tipBtn.Name = "HintBtn"
      tipBtn.AutoButtonColor = false
      tipBtn.BackgroundColor3 = T.BgSurface
      tipBtn.BackgroundTransparency = 0.20
      tipBtn.BorderSizePixel = 0
      T.ApplyFont(tipBtn, "Title")
      tipBtn.Text = "?"
      tipBtn.TextColor3 = T.TextMuted
      tipBtn.TextSize = 10
      tipBtn.AnchorPoint = Vector2.new(1, 0.5)
      tipBtn.Position = UDim2.new(1, -48, 0.5, 0)
      tipBtn.Size = UDim2.fromOffset(18, 18)
      tipBtn.ZIndex = 8
      T.ApplyCorner(tipBtn, 999)
      tipBtn.Parent = row
      tipBtn.MouseButton1Click:Connect(function()
        if activeTooltipFrame then hideGlassTooltip() else showGlassTooltip(tipBtn, opts.Tooltip) end
      end)
    end

    local track = Instance.new("Frame")
    track.Name = "SwitchTrack"
    track.BackgroundColor3 = T.BgSurface
    track.BorderSizePixel = 0
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -7, 0.5, 0)
    track.Size = UDim2.fromOffset(36, 20)
    track.ZIndex = 6
    T.ApplyCorner(track, 999)
    local trackStroke = T.ApplyStroke(track, T.Border, 1, 0.35)
    track.Parent = row

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.BackgroundColor3 = Color3.fromRGB(226, 232, 240)
    knob.BorderSizePixel = 0
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 3, 0.5, 0)
    knob.Size = UDim2.fromOffset(15, 15)
    knob.ZIndex = 7
    T.ApplyCorner(knob, 999)
    knob.Parent = track

    obj = {
      _isTile = false,
      Text = tostring(text or ""),
      Options = opts,
      Callback = cb,
      Value1 = tbl,
      Value2 = key,
      Toggled = false,
      State = false,
      Instance = row,
      Button = row,
      Label = lbl,
      RowStroke = rowStroke,
      Track = track,
      TrackStroke = trackStroke,
      Knob = knob,
    }
    liveToggles[obj] = true
    applyToggleVisuals(obj, false, true)

    row.MouseButton1Click:Connect(function()
      Atlas.UI.Controls.ToggleSwitch(obj, nil, false)
    end)

    return obj
  end

  Atlas.UI.Controls.ToggleSwitch = function(obj, forcedState, skipCallback)
    if not obj then return end
    local tbl = obj.Value1
    local opts = obj.Options
    if forcedState ~= nil then
      local state = forcedState == true
      obj.Toggled = state
      obj.State = state
      applyToggleVisuals(obj, state, true)
      if Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything == obj then
        if Atlas.UI.SetStatusPill then
          Atlas.UI.SetStatusPill(
            state and "STOPPED" or "ACTIVE",
            state and T.Danger or T.Success,
            state and T.DangerSoft or T.SuccessSoft
          )
        end
        if type(Atlas.UI.Elements.home.updateMasterStatus) == "function" then
          pcall(Atlas.UI.Elements.home.updateMasterStatus, state == true)
        end
      end
      if tbl and obj.Value2 ~= nil then
        tbl[obj.Value2] = state
        Atlas.Utils.SaveConfig()
      end
      if not skipCallback and type(obj.Callback) == "function" then
        obj.Callback(state)
      end
      return
    end

    -- Feature prerequisites check when turning ON interactively
    if not obj.Toggled and opts then
      local blockedMsg = nil
      if opts.Tween and not (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement ~= "Walk") then
        blockedMsg = "Tween must be enabled in Setup -> Movement"
      elseif opts.FaceFires and not (Atlas.Config and Atlas.Config.face and Atlas.Config.face.fires) then
        blockedMsg = "Face fires must be enabled"
      elseif opts.Cannon and not (Atlas.Config and Atlas.Config.vars and (Atlas.Config.vars.movement ~= "Walk" or Atlas.Config.vars.cannon)) then
        blockedMsg = "You must enable Red Cannon in Setup -> Movement"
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
        if not inGroup then blockedMsg = "You must join the BSS group" end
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
    obj.State = newState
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
    flushTilePair(section)
    local container = Instance.new("Frame")
    container.Name = "DeckInput"
    container.LayoutOrder = nextSectionOrder(section)
    container.Size = (opts and opts.Size and opts.Size < 180) and UDim2.fromOffset(opts.Size, INPUT_H) or UDim2.new(1, 0, 0, INPUT_H)
    container.ZIndex = 5
    T.ApplySurface(container, "input", { Radius = T.Radius.Control })
    local stroke = findChild(container, nil, "UIStroke")
    container.Parent = section.Box

    local capReserve = 0
    if opts and type(opts.Caption) == "string" and opts.Caption ~= "" then
      local capW = math.clamp(#opts.Caption * 7 + 14, 44, 88)
      capReserve = capW + 6
      local cap = Instance.new("TextLabel")
      cap.Name = "FieldCaption"
      cap.BackgroundColor3 = T.BgSurface
      cap.BackgroundTransparency = 0.04
      cap.BorderSizePixel = 0
      T.ApplyFont(cap, "Mono")
      cap.Text = string.upper(opts.Caption)
      cap.TextColor3 = T.TextMuted
      cap.TextSize = 10
      cap.TextXAlignment = Enum.TextXAlignment.Center
      cap.TextTruncate = Enum.TextTruncate.AtEnd
      cap.AnchorPoint = Vector2.new(1, 0.5)
      cap.Position = UDim2.new(1, -5, 0.5, 0)
      cap.Size = UDim2.fromOffset(capW, 20)
      cap.ZIndex = 6
      T.ApplyCorner(cap, 5)
      T.BindRole(cap, "BackgroundColor3", "BgSurface")
      cap.Parent = container
    end

    local tb = Instance.new("TextBox")
    tb.Name = "InputBox"
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.ClearTextOnFocus = false
    T.ApplyFont(tb, (opts and opts.Number) and "Mono" or "Body")
    tb.Text = ""
    tb.PlaceholderText = tostring(placeholder or "")
    tb.PlaceholderColor3 = T.TextMuted
    tb.TextColor3 = T.TextPrimary
    tb.TextSize = T.Sizes.Control
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.TextTruncate = Enum.TextTruncate.AtEnd
    tb.Position = UDim2.fromOffset(9, 0)
    tb.Size = UDim2.new(1, -(16 + capReserve), 1, 0)
    tb.ZIndex = 6
    tb.Parent = container

    tb.Focused:Connect(function()
      if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Accent, Thickness = 1.4, Transparency = 0.05 }) end
    end)
    tb.FocusLost:Connect(function()
      if stroke then T.Tween(stroke, FAST_TWEEN, { Color = T.Border, Thickness = 1, Transparency = 0.28 }) end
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

  Atlas.UI.Controls.SetTextBox = function(obj, val, skipCallback)
    if not (obj and obj.Instance) then return end
    if not val then val = "" end
    if obj.Number then
      local num = tonumber(val)
      if num and num == num and math.abs(num) ~= math.huge then
        if not obj.Clear then obj.Instance.Text = tostring(val) end
        if not skipCallback and type(obj.Callback) == "function" then obj.Callback(num) end
      else
        obj.Instance.Text = ""
        if not skipCallback and type(obj.Callback) == "function" then obj.Callback(nil) end
      end
    else
      local s = tostring(val)
      if not obj.Clear then obj.Instance.Text = s end
      if not skipCallback and type(obj.Callback) == "function" then obj.Callback(s) end
    end
  end

  Atlas.UI.AddKeybind = function(title, section, defaultKey, onChanged, tbl, key, opts)
    if not (section and section.Box) then return nil end
    flushTilePair(section)
    local row = Instance.new("Frame")
    row.Name = (opts and opts.Name) or "KeybindRow"
    row.LayoutOrder = (opts and opts.LayoutOrder) or nextSectionOrder(section)
    row.Size = UDim2.new(1, 0, 0, ROW_H)
    row.ZIndex = 5
    T.ApplySurface(row, "subcard", { Radius = 8 })
    row.Parent = section.Box

    local keyBtnW = isDesktop and 126 or 96
    local lbl = Instance.new("TextLabel")
    lbl.Name = "Title"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Heading")
    lbl.Text = tostring(title or "Keybind")
    lbl.TextColor3 = T.TextPrimary
    lbl.TextSize = T.Sizes.Control
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(9, 0)
    lbl.Size = UDim2.new(1, -(keyBtnW + 18), 1, 0)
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
    btn.Position = UDim2.new(1, -5, 0.5, 0)
    btn.Size = UDim2.fromOffset(keyBtnW, 24)
    btn.ZIndex = 6
    T.ApplySurface(btn, "input", { Radius = 6 })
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
      if stroke then stroke.Color = T.Border; stroke.Transparency = 0.28 end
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
  -- 7. Compact Pill Dropdown + Safe-Area Floating Picker Sheet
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
        dd.ValuePillStroke.Color = (cnt > 0) and T.Accent or T.Border
        dd.ValuePillStroke.Transparency = (cnt > 0) and 0.25 or 0.35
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
        dd.ValuePillStroke.Color = T.Border
        dd.ValuePillStroke.Transparency = 0.35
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

    local scrim = Instance.new("TextButton")
    scrim.Name = "PopoverDismissScrim"
    scrim.AutoButtonColor = false
    scrim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    scrim.BackgroundTransparency = 0.68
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

    local vp = getViewportSize()
    local ins = getGuiInsetOffset()
    local anchorObj = dd.ValuePill or dd.Instance
    local ap = (anchorObj.AbsolutePosition or Vector2.new(vp.X * 0.5, vp.Y * 0.5)) + ins
    local as = anchorObj.AbsoluteSize or Vector2.new(200, 30)
    local itemStep = isDesktop and 30 or 33
    local headerH = 10 + (showSearch and 34 or 0) + (showActions and 28 or 0)
    local idealH = math.min(isDesktop and 270 or 220, headerH + (dd.ItemCount or 1) * itemStep + 8)
    local idealW = math.clamp(math.max(dd.Instance.AbsoluteSize and dd.Instance.AbsoluteSize.X or 226, 224), 210, math.min(320, vp.X - 24))
    local px, py, pw, ph = Atlas.UI.ComputePopoverRect(ap, as, idealW, idealH, vp, getSafeTopInset(), getSafeBottomInset())

    local pop = Instance.new("Frame")
    pop.Name = "DeckDropdownPopover"
    pop.Active = true
    pop.ClipsDescendants = true
    pop.Position = UDim2.fromOffset(px, py)
    pop.Size = UDim2.fromOffset(pw, ph)
    pop.ZIndex = 185
    T.ApplySurface(pop, "popover", { Radius = 11 })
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
      dd.ValuePillStroke.Transparency = 0.08
    end

    local cursorY = 7
    local searchTb = nil
    if showSearch then
      local sWrap = Instance.new("Frame")
      sWrap.Name = "PopSearch"
      sWrap.Position = UDim2.fromOffset(7, cursorY)
      sWrap.Size = UDim2.new(1, -14, 0, 28)
      sWrap.ZIndex = 186
      T.ApplySurface(sWrap, "input", { Radius = 7 })
      sWrap.Parent = pop
      Icons.Create(sWrap, "search", 12, T.TextMuted, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 7, 0.5, 0),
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
      searchTb.TextSize = 11
      searchTb.TextXAlignment = Enum.TextXAlignment.Left
      searchTb.Position = UDim2.fromOffset(24, 0)
      searchTb.Size = UDim2.new(1, -30, 1, 0)
      searchTb.ZIndex = 187
      searchTb.Parent = sWrap
      cursorY = cursorY + 34
    end

    local rowRefs = {}
    local function styleOptionRow(rowBtn, chkIco, lbl, selected)
      rowBtn.BackgroundColor3 = selected and T.AccentDim or T.BgHover
      rowBtn.BackgroundTransparency = selected and 0.06 or 1
      lbl.TextColor3 = selected and T.TextPrimary or T.TextSecondary
      T.ApplyFont(lbl, selected and "Title" or "Heading")
      if chkIco then chkIco.Visible = selected end
    end

    if showActions then
      local actBar = Instance.new("Frame")
      actBar.Name = "MultiActions"
      actBar.BackgroundTransparency = 1
      actBar.Position = UDim2.fromOffset(7, cursorY)
      actBar.Size = UDim2.new(1, -14, 0, 22)
      actBar.ZIndex = 186
      actBar.Parent = pop

      local function makeMiniAct(name, txt, xScale, xOff, onTap)
        local b = Instance.new("TextButton")
        b.Name = name
        b.AutoButtonColor = false
        T.ApplyFont(b, "Title")
        b.Text = txt
        b.TextColor3 = T.AccentSoft
        b.TextSize = 10
        b.Position = UDim2.new(xScale, xOff, 0, 0)
        b.Size = UDim2.new(0.5, -3, 1, 0)
        b.ZIndex = 187
        T.ApplySurface(b, "pill", { Radius = 6 })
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
      cursorY = cursorY + 28
    end

    local listScroll = Instance.new("ScrollingFrame")
    listScroll.Name = "OptionScroll"
    listScroll.Active = true
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.Position = UDim2.fromOffset(5, cursorY)
    listScroll.Size = UDim2.new(1, -10, 1, -(cursorY + 5))
    listScroll.CanvasSize = UDim2.fromOffset(0, 0)
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pcall(function() listScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    listScroll.ScrollBarThickness = 3
    listScroll.ScrollBarImageColor3 = T.Border
    listScroll.ScrollBarImageTransparency = 0.2
    listScroll.ZIndex = 186
    T.ApplyPadding(listScroll, 2, 4, 4, 2)
    local lLay = Instance.new("UIListLayout")
    lLay.SortOrder = Enum.SortOrder.LayoutOrder
    lLay.Padding = UDim.new(0, 2)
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
        rowBtn.Size = UDim2.new(1, 0, 0, itemStep - 2)
        rowBtn.ZIndex = 187
        T.ApplyCorner(rowBtn, 7)
        rowBtn.Parent = listScroll

        local textLeft = 9
        if opts.Field or opts.Planter or opts.Drives then
          local img = (opts.Field and _R[84][itemKey]) or (opts.Planter and _R[85][itemKey]) or (opts.Drives and _R[86][itemKey]) or ""
          if img ~= "" then
            local iImg = Instance.new("ImageLabel")
            iImg.BackgroundTransparency = 1
            iImg.Image = img
            iImg.ScaleType = Enum.ScaleType.Fit
            if itemKey == "None" then iImg.ImageColor3 = T.TextMuted end
            iImg.AnchorPoint = Vector2.new(0, 0.5)
            iImg.Position = UDim2.new(0, 7, 0.5, 0)
            iImg.Size = UDim2.fromOffset(15, 15)
            iImg.ZIndex = 188
            iImg.Parent = rowBtn
            textLeft = 28
          end
        end

        local optLbl = Instance.new("TextLabel")
        optLbl.Name = "Text"
        optLbl.BackgroundTransparency = 1
        optLbl.Text = tostring(itemKey)
        optLbl.TextSize = 11
        optLbl.TextXAlignment = Enum.TextXAlignment.Left
        optLbl.TextTruncate = Enum.TextTruncate.AtEnd
        optLbl.Position = UDim2.fromOffset(textLeft, 0)
        optLbl.Size = UDim2.new(1, -(textLeft + 24), 1, 0)
        optLbl.ZIndex = 188
        optLbl.Parent = rowBtn

        local chkIco = Icons.Create(rowBtn, "check", 13, T.Accent, {
          Name = "Check",
          AnchorPoint = Vector2.new(1, 0.5),
          Position = UDim2.new(1, -7, 0.5, 0),
          ZIndex = 188,
        })

        local isSel = isMulti and (entry[2] == true) or ((not isMulti) and dd._selectedKey == itemKey)
        styleOptionRow(rowBtn, chkIco, optLbl, isSel)
        rowRefs[itemKey] = { btn = rowBtn, chk = chkIco, lbl = optLbl }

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
    flushTilePair(section)
    local labelStr = tostring(title or "")
    local dd = {}

    local row = Instance.new("Frame")
    row.Name = "DropdownRow"
    row.LayoutOrder = nextSectionOrder(section)
    row.Size = (opts and opts.Width and opts.Width < 180) and UDim2.fromOffset(opts.Width, ROW_H) or UDim2.new(1, 0, 0, ROW_H)
    row.ZIndex = 5
    T.ApplySurface(row, "subcard", { Radius = 8 })
    row.Parent = section.Box

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Heading")
    titleLbl.Text = labelStr
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = T.Sizes.Control
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(9, 0)
    titleLbl.Size = UDim2.new(0.45, -9, 1, 0)
    titleLbl.ZIndex = 6
    titleLbl.Parent = row

    local valPill = Instance.new("Frame")
    valPill.Name = "ValuePill"
    valPill.AnchorPoint = Vector2.new(1, 0.5)
    valPill.Position = UDim2.new(1, -5, 0.5, 0)
    valPill.Size = UDim2.new(0.55, -6, 0, 24)
    valPill.ZIndex = 6
    T.ApplySurface(valPill, "input", { Radius = 6 })
    local pillStroke = findChild(valPill, nil, "UIStroke")
    valPill.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Name = "ValueText"
    valLbl.BackgroundTransparency = 1
    T.ApplyFont(valLbl, "Heading")
    valLbl.Text = "Select..."
    valLbl.TextColor3 = T.TextMuted
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.TextTruncate = Enum.TextTruncate.AtEnd
    valLbl.Position = UDim2.fromOffset(8, 0)
    valLbl.Size = UDim2.new(1, -24, 1, 0)
    valLbl.ZIndex = 7
    valLbl.Parent = valPill

    local chev = Icons.Create(valPill, "chevron_down", 12, T.TextMuted, {
      Name = "Chevron",
      AnchorPoint = Vector2.new(1, 0.5),
      Position = UDim2.new(1, -6, 0.5, 0),
      ZIndex = 7,
    })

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
    if activePopoverDd == dd then closeActivePopover(true) end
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
  -- 8. Compact Thumb-Stepper Bento Slider (42px tall + [ - ] [ Val ] [ + ])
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

  local function getSliderStep(minVal, maxVal, opts)
    if opts and type(opts.Res) == "number" and opts.Res > 0 then return opts.Res end
    if opts and opts.Decimal then return 0.5 end
    local span = math.abs((tonumber(maxVal) or 100) - (tonumber(minVal) or 0))
    if span >= 200 then return 5 end
    return 1
  end

  Atlas.UI.AddSlider = function(title, section, cb, minVal, maxVal, tbl, key, opts)
    if not (section and section.Box) then return nil end
    flushTilePair(section)
    local obj = {}

    local card = Instance.new("Frame")
    card.Name = "DeckSlider"
    card.LayoutOrder = nextSectionOrder(section)
    card.Size = UDim2.new(1, 0, 0, SLIDER_H)
    card.ZIndex = 5
    T.ApplySurface(card, "subcard", { Radius = 8 })
    local cardStroke = findChild(card, nil, "UIStroke")
    card.Parent = section.Box

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Heading")
    titleLbl.Text = tostring(title or "")
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = 11
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(9, 4)
    titleLbl.Size = UDim2.new(1, -112, 0, 18)
    titleLbl.ZIndex = 6
    titleLbl.Parent = card

    -- Compact Stepper Group: [ − ] [ Val ] [ + ]
    local stepWrap = Instance.new("Frame")
    stepWrap.Name = "Stepper"
    stepWrap.BackgroundTransparency = 1
    stepWrap.AnchorPoint = Vector2.new(1, 0)
    stepWrap.Position = UDim2.new(1, -6, 0, 3)
    stepWrap.AutomaticSize = Enum.AutomaticSize.X
    stepWrap.Size = UDim2.fromOffset(0, 20)
    stepWrap.ZIndex = 7
    stepWrap.Parent = card
    local swLay = Instance.new("UIListLayout")
    swLay.FillDirection = Enum.FillDirection.Horizontal
    swLay.VerticalAlignment = Enum.VerticalAlignment.Center
    swLay.SortOrder = Enum.SortOrder.LayoutOrder
    swLay.Padding = UDim.new(0, 3)
    swLay.Parent = stepWrap

    local function makeStepBtn(txt, order, dir)
      local b = Instance.new("TextButton")
      b.Name = (dir < 0) and "DecBtn" or "IncBtn"
      b.LayoutOrder = order
      b.AutoButtonColor = false
      T.ApplyFont(b, "Title")
      b.Text = txt
      b.TextColor3 = T.TextPrimary
      b.TextSize = 12
      b.Size = UDim2.fromOffset(20, 19)
      b.ZIndex = 8
      T.ApplySurface(b, "pill", { Radius = 5 })
      b.MouseButton1Click:Connect(function()
        local cur = tonumber(obj._lastVal) or tonumber(obj.Min) or 0
        local step = getSliderStep(obj.Min, obj.Max, obj.Options)
        Atlas.UI.Controls.SetSlider(obj, cur + dir * step, false)
      end)
      b.Parent = stepWrap
      return b
    end

    makeStepBtn("−", 1, -1)

    local valPill = Instance.new("TextLabel")
    valPill.Name = "ValuePill"
    valPill.LayoutOrder = 2
    valPill.BackgroundColor3 = T.BgInput
    valPill.BackgroundTransparency = 0.02
    valPill.BorderSizePixel = 0
    T.ApplyFont(valPill, "Mono")
    valPill.Text = tostring(minVal or 0)
    valPill.TextColor3 = T.AccentSoft
    valPill.TextSize = 11
    valPill.TextXAlignment = Enum.TextXAlignment.Center
    valPill.AutomaticSize = Enum.AutomaticSize.X
    valPill.Size = UDim2.fromOffset(0, 19)
    valPill.ZIndex = 7
    T.ApplyCorner(valPill, 5)
    T.ApplyPadding(valPill, 0, 6, 0, 6)
    local valStroke = T.ApplyStroke(valPill, T.BorderSubtle, 1, 0.35)
    T.BindRole(valPill, "BackgroundColor3", "BgInput")
    table.insert(Atlas.UI.Elements.uicolor, { valPill, T.AccentSoft, role = "soft", prop = "TextColor3" })
    valPill.Parent = stepWrap

    makeStepBtn("+", 3, 1)

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.BackgroundColor3 = T.BgInput
    track.BackgroundTransparency = 0.02
    track.BorderSizePixel = 0
    track.Position = UDim2.new(0, 10, 1, -11)
    track.Size = UDim2.new(1, -20, 0, 6)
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
    table.insert(Atlas.UI.Elements.uicolor, { fill, T.Accent })
    fill.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = "Thumb"
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.Size = UDim2.fromOffset(14, 14)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    thumb.ZIndex = 8
    T.ApplyCorner(thumb, 999)
    local thumbStroke = T.ApplyStroke(thumb, T.Accent, 2, 0.05)
    table.insert(Atlas.UI.Elements.uicolor, { thumbStroke, T.Accent, role = "stroke" })
    thumb.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "Hitbox"
    hitbox.AutoButtonColor = false
    hitbox.BackgroundTransparency = 1
    hitbox.Text = ""
    hitbox.Position = UDim2.new(0, 4, 1, -21)
    hitbox.Size = UDim2.new(1, -8, 0, 21)
    hitbox.ZIndex = 9
    hitbox.Parent = card

    local suffix = (opts and type(opts.Suffix) == "string") and opts.Suffix or ""
    local trackStartX, trackWidth = nil, nil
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
        T.Tween(thumb, FAST_TWEEN, { Size = UDim2.fromOffset(16, 16) })
        if cardStroke then T.Tween(cardStroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.15 }) end
        if valStroke then T.Tween(valStroke, FAST_TWEEN, { Color = T.Accent, Transparency = 0.10 }) end
        trackStartX = track.AbsolutePosition.X
        trackWidth = track.AbsoluteSize.X
        setScrollLock(true)
        if pos and trackWidth > 0 then applyDragX(pos.X) end
      end,
      onMove = function(pos)
        if pos then applyDragX(pos.X) end
      end,
      onEnd = function()
        T.Tween(thumb, FAST_TWEEN, { Size = UDim2.fromOffset(14, 14) })
        if cardStroke then T.Tween(cardStroke, FAST_TWEEN, { Color = T.BorderSubtle, Transparency = 0.38 }) end
        if valStroke then T.Tween(valStroke, FAST_TWEEN, { Color = T.BorderSubtle, Transparency = 0.35 }) end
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

  T.OnThemeChanged(function()
    for tObj in pairs(liveToggles) do
      if tObj and tObj.Instance and tObj.Instance.Parent then
        applyToggleVisuals(tObj, tObj.Toggled == true, true)
      end
    end
  end)

  -- --------------------------------------------------------------------------
  -- 9. Centered Safe-Area Modal Host & Native HSV Color Picker
  -- --------------------------------------------------------------------------
  local function createModalBackdrop(onDismiss)
    local scrim = Instance.new("TextButton")
    scrim.Name = "ModalBackdrop"
    scrim.AutoButtonColor = false
    scrim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    scrim.BackgroundTransparency = 0.42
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

  local DECK_SWATCHES = {
    { name = "Honey",   col = Color3.fromRGB(245, 158, 11) },
    { name = "Cobalt",  col = Color3.fromRGB(37, 99, 235) },
    { name = "Jade",    col = Color3.fromRGB(16, 185, 129) },
    { name = "Plum",    col = Color3.fromRGB(124, 58, 237) },
    { name = "Ruby",    col = Color3.fromRGB(225, 29, 72) },
    { name = "Sky",     col = Color3.fromRGB(14, 165, 233) },
    { name = "Tangerine", col = Color3.fromRGB(249, 115, 22) },
    { name = "Snow",    col = Color3.fromRGB(241, 245, 249) },
  }

  Atlas.UI.AddColorPicker = function(_legacyKey, label, section, cb, tbl, key)
    if not (section and section.Box) then return cb end
    local button = Atlas.UI.AddButton(tostring(label or "Custom Accent Color"), section, nil, {
      Variant = "secondary",
      Icon = "palette",
    })

    local swatch = Instance.new("Frame")
    swatch.Name = "AccentSwatch"
    swatch.BackgroundColor3 = T.Accent
    swatch.BorderSizePixel = 0
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Position = UDim2.new(1, -8, 0.5, 0)
    swatch.Size = UDim2.fromOffset(18, 18)
    swatch.ZIndex = 7
    T.ApplyCorner(swatch, 999)
    T.ApplyStroke(swatch, Color3.fromRGB(255, 255, 255), 1.5, 0.25)
    swatch.Parent = button
    table.insert(Atlas.UI.Elements.uicolor, { swatch, T.Accent })

    button.MouseButton1Click:Connect(function()
      closeActiveModal()
      local vp = getViewportSize()
      local tsI, rsI, bsI, lsI = getSafeInsets()
      local availW = math.max(280, vp.X - lsI - rsI)
      local availH = math.max(240, vp.Y - tsI - bsI)
      local modalW = math.min(320, math.max(264, math.floor(availW - 16)))
      local modalH = math.min(420, math.max(240, math.floor(availH - 12)))

      local modal, body, scroll, origSearch, closeBtn = Build.Modal()
      modal.Name = "ColorPickerModal"
      local posX = math.clamp(math.floor(lsI + (availW - modalW) * 0.5), lsI + 4, math.max(lsI + 4, vp.X - rsI - modalW - 4))
      local posY = math.clamp(math.floor(tsI + (availH - modalH) * 0.5), tsI + 4, math.max(tsI + 4, vp.Y - bsI - modalH - 4))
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
      hClose.Position = UDim2.new(1, -34, 0, 7)
      hClose.Size = UDim2.fromOffset(26, 26)
      hClose.ZIndex = 99
      T.ApplySurface(hClose, "pill", { Radius = 7 })
      Icons.Create(hClose, "close", 12, T.TextSecondary, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 100 })
      hClose.MouseButton1Click:Connect(dismissPicker)
      hClose.Parent = bar

      local curH, curS, curV = T.Accent:ToHSV()

      local prevCard = Instance.new("Frame")
      prevCard.LayoutOrder = 1
      prevCard.Size = UDim2.new(1, 0, 0, 34)
      prevCard.ZIndex = 97
      T.ApplySurface(prevCard, "subcard", { Radius = 8 })
      prevCard.Parent = scroll

      local prevChip = Instance.new("Frame")
      prevChip.BackgroundColor3 = T.Accent
      prevChip.BorderSizePixel = 0
      prevChip.Position = UDim2.fromOffset(7, 6)
      prevChip.Size = UDim2.fromOffset(44, 22)
      prevChip.ZIndex = 98
      T.ApplyCorner(prevChip, 6)
      prevChip.Parent = prevCard

      local prevLbl = T.CreateText(prevCard, { FontRole = "Mono", Size = 11, Color = T.TextPrimary, Height = 34, Truncate = true })
      prevLbl.Position = UDim2.fromOffset(60, 0)
      prevLbl.Size = UDim2.new(1, -66, 1, 0)
      prevLbl.ZIndex = 98

      local svBox = Instance.new("Frame")
      svBox.Name = "SVCanvas"
      svBox.LayoutOrder = 2
      svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
      svBox.BorderSizePixel = 0
      svBox.ClipsDescendants = true
      svBox.Size = UDim2.new(1, 0, 0, 126)
      svBox.ZIndex = 97
      T.ApplyCorner(svBox, 9)
      T.ApplyStroke(svBox, T.Border, 1, 0.30)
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
      svCursor.BackgroundTransparency = 0.05
      svCursor.BorderSizePixel = 0
      svCursor.Size = UDim2.fromOffset(14, 14)
      svCursor.ZIndex = 100
      T.ApplyCorner(svCursor, 999)
      T.ApplyStroke(svCursor, Color3.fromRGB(10, 12, 18), 2, 0)
      svCursor.Parent = svBox

      local hueBar = Instance.new("Frame")
      hueBar.Name = "HueBar"
      hueBar.LayoutOrder = 3
      hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
      hueBar.BorderSizePixel = 0
      hueBar.Size = UDim2.new(1, 0, 0, 20)
      hueBar.ZIndex = 97
      T.ApplyCorner(hueBar, 999)
      T.ApplyStroke(hueBar, T.Border, 1, 0.30)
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
      T.ApplyStroke(hueKnob, Color3.fromRGB(10, 12, 18), 2, 0)
      hueKnob.Parent = hueBar

      local swRow = Instance.new("Frame")
      swRow.LayoutOrder = 4
      swRow.BackgroundTransparency = 1
      swRow.Size = UDim2.new(1, 0, 0, 26)
      swRow.ZIndex = 97
      swRow.Parent = scroll
      local swLay = Instance.new("UIListLayout")
      swLay.FillDirection = Enum.FillDirection.Horizontal
      swLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
      swLay.VerticalAlignment = Enum.VerticalAlignment.Center
      swLay.Padding = UDim.new(0, 6)
      swLay.Parent = swRow

      local function applyColorLive(h, s, v, saveCfg)
        curH, curS, curV = math.clamp(h, 0, 1), math.clamp(s, 0, 1), math.clamp(v, 0, 1)
        local col, hexStr, rgbStr = Atlas.UI.HSVToColor(curH, curS, curV)
        svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
        svCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
        hueKnob.Position = UDim2.new(curH, 0, 0.5, 0)
        prevChip.BackgroundColor3 = col
        prevLbl.Text = hexStr .. "  (" .. rgbStr .. ")"
        if saveCfg and tbl and key ~= nil then
          tbl[key] = { curH, curS, curV }
          Atlas.Utils.SaveConfig()
        end
        if type(cb) == "function" then cb(col) end
      end

      for idx, sw in ipairs(DECK_SWATCHES) do
        local b = Instance.new("TextButton")
        b.Name = "Sw_" .. tostring(idx)
        b.LayoutOrder = idx
        b.AutoButtonColor = false
        b.BackgroundColor3 = sw.col
        b.BorderSizePixel = 0
        b.Text = ""
        b.Size = UDim2.fromOffset(24, 24)
        b.ZIndex = 98
        T.ApplyCorner(b, 999)
        T.ApplyStroke(b, Color3.fromRGB(255, 255, 255), 1.2, 0.45)
        b.MouseButton1Click:Connect(function()
          local sh, ss, sv = sw.col:ToHSV()
          applyColorLive(sh, ss, sv, true)
        end)
        b.Parent = swRow
      end

      local resetRow = Instance.new("TextButton")
      resetRow.LayoutOrder = 5
      resetRow.AutoButtonColor = false
      T.ApplyFont(resetRow, "Title")
      resetRow.Text = "Reset to Theme Default"
      resetRow.TextColor3 = T.TextPrimary
      resetRow.TextSize = 11
      resetRow.Size = UDim2.new(1, 0, 0, 28)
      resetRow.ZIndex = 98
      T.ApplySurface(resetRow, "pill", { Radius = 7 })
      resetRow.MouseButton1Click:Connect(function()
        if tbl and key ~= nil then tbl[key] = false; Atlas.Utils.SaveConfig() end
        if type(cb) == "function" then cb(false) end
        local dh, ds, dv = T.Accent:ToHSV()
        curH, curS, curV = dh, ds, dv
        svBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
        svCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
        hueKnob.Position = UDim2.new(curH, 0, 0.5, 0)
        local col, hexStr, rgbStr = Atlas.UI.HSVToColor(curH, curS, curV)
        prevChip.BackgroundColor3 = col
        prevLbl.Text = hexStr .. "  (" .. rgbStr .. ")"
      end)
      resetRow.Parent = scroll

      local function sampleSV(pos, save)
        local p0, sz0 = svBox.AbsolutePosition, svBox.AbsoluteSize
        if not (pos and p0 and sz0 and sz0.X > 0 and sz0.Y > 0) then return end
        applyColorLive(curH, (pos.X - p0.X) / sz0.X, 1 - (pos.Y - p0.Y) / sz0.Y, save)
      end
      T.BindDrag(svBox, nil, {
        onStart = function(pos) sampleSV(pos, false) end,
        onMove  = function(pos) sampleSV(pos, false) end,
        onEnd   = function(pos) sampleSV(pos, true) end,
      })

      local function sampleHue(pos, save)
        local p0, sz0 = hueBar.AbsolutePosition, hueBar.AbsoluteSize
        if not (pos and p0 and sz0 and sz0.X > 0) then return end
        applyColorLive((pos.X - p0.X) / sz0.X, curS, curV, save)
      end
      T.BindDrag(hueBar, nil, {
        onStart = function(pos) sampleHue(pos, false) end,
        onMove  = function(pos) sampleHue(pos, false) end,
        onEnd   = function(pos) sampleHue(pos, true) end,
      })

      closeBtn.MouseButton1Click:Connect(dismissPicker)
      applyColorLive(curH, curS, curV, false)
      Atlas.UI.ActiveBeeSelect = { modal, nil, "ColorPicker" }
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
    local tsI, rsI, bsI, lsI = getSafeInsets()
    local availW = math.max(280, vp.X - lsI - rsI)
    local availH = math.max(230, vp.Y - tsI - bsI)
    local targetW = 440
    local targetH = math.min(500, math.max(240, math.floor(availH * 0.90)))
    local isBeeModal = (actionName == "Select Position" or titleText == "Bee Position")
    local isStickerModal = (actionName == "Configure Stickers" or titleText == "Stacker Stickers" or titleText == "Discard Stickers")
    if isBeeModal then
      targetW = 360
      targetH = math.min(520, math.max(240, math.floor(availH * 0.92)))
    elseif isStickerModal then
      targetW = math.min(520, math.max(320, math.floor(availW * 0.88)))
      targetH = math.min(500, math.max(240, math.floor(availH * 0.92)))
    elseif titleText == "Monthly Rewards" then
      targetW = 460
    end
    targetW = math.min(targetW, math.max(280, math.floor(availW - 16)))
    local minSz = Vector2.new(math.min(300, targetW), math.min(230, targetH))
    local curSz = Vector2.new(targetW, targetH)

    local modal, body, scroll, _, closeBtn = Build.Modal()
    modal.Name = "Modal_" .. tostring(titleText or actionName or "Dialog")
    local posX = math.clamp(math.floor(lsI + (availW - curSz.X) * 0.5), lsI + 4, math.max(lsI + 4, vp.X - rsI - curSz.X - 4))
    local posY = math.clamp(math.floor(tsI + (availH - curSz.Y) * 0.5), tsI + 4, math.max(tsI + 4, vp.Y - bsI - curSz.Y - 4))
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
    mResize.Position = UDim2.new(1, -20, 1, -20)
    mResize.Size = UDim2.fromOffset(20, 20)
    mResize.ZIndex = 99
    mResize.Parent = modal
    local mStart, mSz = nil, nil
    T.BindDrag(mResize, nil, {
      onStart = function(pos) mStart = pos; mSz = Vector2.new(modal.Size.X.Offset, modal.Size.Y.Offset) end,
      onMove = function(pos)
        if not pos or not mStart or not mSz then return end
        local cvp = getViewportSize()
        local cts, crs, cbs, cls = getSafeInsets()
        local w = math.clamp(math.floor(mSz.X + (pos.X - mStart.X)), minSz.X, math.max(minSz.X, cvp.X - cls - crs - 10))
        local h = math.clamp(math.floor(mSz.Y + (pos.Y - mStart.Y)), minSz.Y, math.max(minSz.Y, cvp.Y - cts - cbs - 10))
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
    hClose.Position = UDim2.new(1, -34, 0, 7)
    hClose.Size = UDim2.fromOffset(26, 26)
    hClose.ZIndex = 99
    T.ApplySurface(hClose, "pill", { Radius = 7 })
    Icons.Create(hClose, "close", 12, T.TextSecondary, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 100 })
    hClose.MouseButton1Click:Connect(dismissModal)
    hClose.Parent = bar

    Atlas.UI.ActiveBeeSelect = { modal, modalBuilders.Bee, isBeeModal and "Select Position" or actionName }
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
      if isStickerModal and modalBuilders.Stickers then
        modalBuilders.Stickers(scroll, cfgTbl, cfgKey)
      elseif isBeeModal and modalBuilders.Bee then
        modalBuilders.Bee(scroll, cfgTbl, cfgKey)
      elseif titleText == "Materials" and modalBuilders.Materials then
        modalBuilders.Materials(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Bee Priority" or titleText == "RBC Bee Priority") and modalBuilders.RBCBeePriority then
        modalBuilders.RBCBeePriority(scroll, cfgTbl, cfgKey)
      elseif titleText == "RBC Materials" and modalBuilders.RBCMaterials then
        modalBuilders.RBCMaterials(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Upgrades" or titleText == "RBC Upgrades") and modalBuilders.RBCUpgrades then
        modalBuilders.RBCUpgrades(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Boosts" or titleText == "Boosts Required For Smiley") and modalBuilders.SmileyBoosts then
        modalBuilders.SmileyBoosts(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Priority" or titleText == "Bear Priority") and modalBuilders.BearPriority then
        modalBuilders.BearPriority(scroll, cfgTbl, cfgKey)
      elseif titleText == "Monthly Rewards" and modalBuilders.Planters then
        modalBuilders.Planters(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Beequips To Buy" or titleText == "BQs To Buy") and modalBuilders.BeequipBuy then
        modalBuilders.BeequipBuy(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Delete" or titleText == "BQs To Delete") and modalBuilders.BeequipDelete then
        modalBuilders.BeequipDelete(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Mutations" or titleText == "Mutations") and modalBuilders.Mutations then
        modalBuilders.Mutations(scroll, cfgTbl, cfgKey)
      elseif (actionName == "Configure Amulet" or (type(titleText) == "string" and string.find(titleText, "Amulet", 1, true))) and modalBuilders.Amulet then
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
  -- 11. Shared Modal Data Lists & Amulet Modal Builder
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
      local chLbl = Atlas.UI.AddLabel("Roll Chance: " .. tostring(chancePct) .. "%", host, false, { Muted = true, Size = 10 })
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
        local sep = Atlas.UI.AddDivider(host, 8)
        if sep then table.insert(host.Objects, sep) end
      end
      local poolCfg = cfgMap["P" .. pIdx]
      if type(poolCfg) ~= "table" then
        poolCfg = {}
        cfgMap["P" .. pIdx] = poolCfg
      end
      local poolNum = isStar and (pIdx - 1) or pIdx
      local hdrText = item.Pool and ("Pool " .. poolNum .. " — " .. tostring(item.Select) .. " Mod(s)") or ("Pool " .. poolNum)
      local hdr = Atlas.UI.AddLabel(hdrText, host, false, { Color = T.AccentSoft, Size = 12, FontRole = "Title" })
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
    if lay then lay.Padding = UDim.new(0, 5) end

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
    T.ApplyCardStyle(infoCard, { Tier = "subcard", Radius = 8, Padding = 8, LayoutPadding = 3 })
    infoCard.Parent = scroll
    T.CreateText(infoCard, { Order = 1, Text = "Required mods cannot exceed pool slot count.", Size = 10, Color = T.TextSecondary })
    T.CreateText(infoCard, { Order = 2, Text = "If more optional mods are checked than slots, it replaces when all rolled mods match.", Size = 10, Color = T.TextSecondary })

    local titleLbl = Atlas.UI.AddLabel(fullAmuletName, host, false, { Color = T.TextPrimary, Size = 14, FontRole = "Title" })
    titleLbl.Size = UDim2.new(1, 0, 0, 22)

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
