-- ============================================================================
-- Atlas BSS :: ui/console.lua
-- Atlas Deck UI v5 — Ground-Up Compact Bento Shell (Fixed Left 6-Hub Dock +
-- Single Slim Top Bar + Safe Bottom Clearance), Bento Components Kit,
-- Floating Terminal Console & Draggable Mobile Toggle Capsule
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  local T = Atlas.UI and Atlas.UI.Theme
  local Icons = Atlas.UI and Atlas.UI.Icons
  if not T or not Icons then
    error("[Atlas UI] ui/theme.lua must be loaded before ui/console.lua")
  end

  local findChild = T.FindChild
  local getViewportSize = T.GetViewportSize
  local getSafeInsets = T.GetSafeInsets
  local getSafeTopInset = T.GetSafeTopInset

  local FAST_TWEEN = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  local SMOOTH_TWEEN = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

  local function escapeRichText(str)
    return (tostring(str or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
  end

  local function formatVarargs(...)
    local n = select("#", ...)
    if n == 0 then return "" end
    local parts = table.create(n)
    for i = 1, n do
      parts[i] = tostring(select(i, ...))
    end
    return table.concat(parts, " ")
  end

  local function getListContentY(scroll)
    local lay = scroll and findChild(scroll, nil, "UIListLayout")
    if lay and lay.AbsoluteContentSize then
      return lay.AbsoluteContentSize.Y
    end
    return 0
  end

  local function getAbsY(obj)
    return (obj and obj.AbsoluteSize and obj.AbsoluteSize.Y) or 0
  end

  -- --------------------------------------------------------------------------
  -- 1. Compact Bento Components Kit (Atlas.UI.Components)
  -- --------------------------------------------------------------------------
  local C = {}
  Atlas.UI.Components = C

  C.CreateText = T.CreateText

  C.CreateBadge = function(parent, opts)
    opts = opts or {}
    local variant = string.lower(tostring(opts.Variant or "neutral"))
    local bg, fg, strokeCol = T.BgSurface, T.TextSecondary, T.Border
    if variant == "accent" or variant == "gold" then
      bg, fg, strokeCol = T.AccentDim, T.AccentSoft, T.Accent
    elseif variant == "solid" then
      bg, fg, strokeCol = T.Accent, T.TextOnAccent, T.Accent
    elseif variant == "success" then
      bg, fg, strokeCol = T.SuccessSoft, T.Success, T.Success
    elseif variant == "warning" then
      bg, fg, strokeCol = T.WarningSoft, T.Warning, T.Warning
    elseif variant == "danger" then
      bg, fg, strokeCol = T.DangerSoft, T.Danger, T.Danger
    elseif variant == "info" or variant == "cyan" then
      bg, fg, strokeCol = T.InfoSoft, T.Cyan, T.Cyan
    end

    local b = Instance.new("TextLabel")
    b.Name = opts.Name or "DeckBadge"
    b.BackgroundColor3 = opts.Bg or bg
    b.BackgroundTransparency = opts.Alpha or 0.04
    b.BorderSizePixel = 0
    T.ApplyFont(b, opts.FontRole or "Mono")
    b.Text = tostring(opts.Text or "")
    b.TextColor3 = opts.Color or fg
    b.TextSize = tonumber(opts.Size) or T.Sizes.Badge
    b.TextXAlignment = Enum.TextXAlignment.Center
    b.TextYAlignment = Enum.TextYAlignment.Center
    b.TextTruncate = Enum.TextTruncate.AtEnd
    if opts.Order then b.LayoutOrder = opts.Order end
    if opts.Width then
      b.Size = UDim2.fromOffset(opts.Width, tonumber(opts.Height) or 20)
    else
      b.AutomaticSize = Enum.AutomaticSize.X
      b.Size = UDim2.fromOffset(0, tonumber(opts.Height) or 20)
      T.ApplyPadding(b, 0, 7, 0, 7)
    end
    T.ApplyCorner(b, 6)
    local bStroke = T.ApplyStroke(b, opts.Border or strokeCol, 1, 0.35)

    if variant == "neutral" and not opts.Bg then
      T.BindRole(b, "BackgroundColor3", "BgSurface")
      T.BindRole(bStroke, "Color", "Border")
    elseif variant == "solid" and not opts.Bg and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { b, T.Accent })
      table.insert(Atlas.UI.Elements.uicolor, { b, T.TextOnAccent, role = "onAccent", prop = "TextColor3" })
      table.insert(Atlas.UI.Elements.uicolor, { bStroke, T.Accent, role = "stroke" })
    elseif (variant == "accent" or variant == "gold") and not opts.Bg and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { b, T.AccentDim, role = "dim" })
      table.insert(Atlas.UI.Elements.uicolor, { b, T.AccentSoft, role = "soft", prop = "TextColor3" })
      table.insert(Atlas.UI.Elements.uicolor, { bStroke, T.Accent, role = "stroke" })
    end
    if parent then b.Parent = parent end
    return b, bStroke
  end

  T.CreateBadge = function(parent, text, variant, textColor, width, fontRole)
    return C.CreateBadge(parent, {
      Text = text,
      Variant = variant,
      Color = textColor,
      Width = width,
      FontRole = fontRole,
    })
  end

  C.CreateProgressBar = function(parent, opts)
    opts = opts or {}
    local h = tonumber(opts.Height) or 7
    local track = Instance.new("Frame")
    track.Name = opts.Name or "ProgressTrack"
    track.BackgroundColor3 = T.BgInput
    track.BackgroundTransparency = 0.04
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Size = UDim2.new(1, 0, 0, h)
    if opts.Order then track.LayoutOrder = opts.Order end
    T.ApplyCorner(track, 999)
    local tStroke = T.ApplyStroke(track, T.BorderSubtle, 1, 0.35)
    T.BindRole(track, "BackgroundColor3", "BgInput")
    T.BindRole(tStroke, "Color", "BorderSubtle")

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.BackgroundColor3 = opts.Color or T.Accent
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(math.clamp(tonumber(opts.Value) or 0, 0, 1), 0, 1, 0)
    T.ApplyCorner(fill, 999)
    if not opts.Color then
      table.insert(Atlas.UI.Elements.uicolor, { fill, T.Accent })
    end
    fill.Parent = track
    if parent then track.Parent = parent end
    return track, fill
  end

  C.CreateCard = function(parent, opts)
    opts = opts or {}
    local card = Instance.new("Frame")
    card.Name = opts.Name or "BentoCard"
    card.BorderSizePixel = 0
    if opts.Order then card.LayoutOrder = opts.Order end
    if opts.Height then
      card.Size = UDim2.new(1, 0, 0, opts.Height)
      card.AutomaticSize = Enum.AutomaticSize.Y
    else
      card.Size = UDim2.new(1, 0, 0, 0)
      card.AutomaticSize = Enum.AutomaticSize.Y
    end
    T.ApplySurface(card, opts.Tier or "subcard", { Radius = opts.Radius or T.Radius.SubCard })
    T.ApplyPadding(card, opts.Padding or 8)
    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Padding = UDim.new(0, opts.Gap or 5)
    lay.Parent = card

    local hdrRow, titleLbl, badgeLbl, hdrIcon = nil, nil, nil, nil
    if opts.Title then
      hdrRow = Instance.new("Frame")
      hdrRow.Name = "CardHeader"
      hdrRow.BackgroundTransparency = 1
      hdrRow.BorderSizePixel = 0
      hdrRow.LayoutOrder = 1
      hdrRow.Size = UDim2.new(1, 0, 0, 20)
      hdrRow.Parent = card

      local leftX = 0
      if opts.Icon then
        local icoTint = opts.IconTint or T.Accent
        local ico = Icons.Create(hdrRow, opts.Icon, 13, icoTint, {
          Name = "Icon",
          AnchorPoint = Vector2.new(0, 0.5),
          Position = UDim2.new(0, 0, 0.5, 0),
        })
        hdrIcon = ico
        if (not opts.IconTint or opts.IconTint == T.Accent) and Atlas.UI.Elements.uicolor then
          table.insert(Atlas.UI.Elements.uicolor, { ico, T.Accent, prop = "ImageColor3" })
        elseif opts.IconTint == T.AccentSoft and Atlas.UI.Elements.uicolor then
          table.insert(Atlas.UI.Elements.uicolor, { ico, T.AccentSoft, role = "soft", prop = "ImageColor3" })
        end
        leftX = 18
      end

      local rightPad = 0
      if opts.BadgeText then
        badgeLbl = C.CreateBadge(hdrRow, {
          Name = "HeaderBadge",
          Text = opts.BadgeText,
          Variant = opts.BadgeVariant or "neutral",
          Width = opts.BadgeWidth,
          Height = 19,
          FontRole = opts.BadgeFontRole or "Mono",
        })
        badgeLbl.AnchorPoint = Vector2.new(1, 0.5)
        badgeLbl.Position = UDim2.new(1, 0, 0.5, 0)
        rightPad = (tonumber(opts.BadgeWidth) or 72) + 6
      end

      titleLbl = Instance.new("TextLabel")
      titleLbl.Name = "Title"
      titleLbl.BackgroundTransparency = 1
      T.ApplyFont(titleLbl, "Title")
      titleLbl.Text = tostring(opts.Title)
      titleLbl.TextColor3 = T.TextPrimary
      titleLbl.TextSize = T.Sizes.CardHeader
      titleLbl.TextXAlignment = Enum.TextXAlignment.Left
      titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
      titleLbl.Position = UDim2.fromOffset(leftX, 0)
      titleLbl.Size = UDim2.new(1, -(leftX + rightPad), 1, 0)
      titleLbl.Parent = hdrRow
    end

    if parent then card.Parent = parent end
    return card, hdrRow, hdrIcon, badgeLbl, titleLbl
  end

  -- Compact Bento KPI Tile (62px/72px tall — chunky bold readout, fits 2x2 cleanly on phone!)
  C.CreateKpiTile = function(parent, opts)
    opts = opts or {}
    local hasSub = (opts.SubInitial ~= nil)
    local defH = hasSub and 68 or 58
    local tile = Instance.new("Frame")
    tile.Name = opts.Name or "KpiTile"
    tile.BorderSizePixel = 0
    if opts.Order then tile.LayoutOrder = opts.Order end
    tile.Size = opts.Size or UDim2.new(0.5, -3, 0, defH)
    T.ApplySurface(tile, "subcard", { Radius = 10 })
    T.ApplyPadding(tile, 7, 9, 7, 9)

    local top = Instance.new("Frame")
    top.Name = "TopRow"
    top.BackgroundTransparency = 1
    top.Size = UDim2.new(1, 0, 0, 18)
    top.Parent = tile

    local tint = opts.IconTint or T.Accent
    local icoTile, kpiIco = Icons.Create(top, opts.Icon or "activity", 11, tint, {
      Name = "IconBadge",
      Badge = true,
      BadgePadding = 3,
      Radius = 5,
      BadgeBg = opts.IconBg or T.BgSurface,
    })
    icoTile.Position = UDim2.fromOffset(0, 0)
    if (not opts.IconTint or opts.IconTint == T.Accent) and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { kpiIco, T.Accent, prop = "ImageColor3" })
    elseif opts.IconTint == T.AccentSoft and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { kpiIco, T.AccentSoft, role = "soft", prop = "ImageColor3" })
    end

    local capLbl = Instance.new("TextLabel")
    capLbl.Name = "Caption"
    capLbl.BackgroundTransparency = 1
    T.ApplyFont(capLbl, "Heading")
    capLbl.Text = tostring(opts.Title or "")
    capLbl.TextColor3 = T.TextMuted
    capLbl.TextSize = 10
    capLbl.TextXAlignment = Enum.TextXAlignment.Left
    capLbl.TextTruncate = Enum.TextTruncate.AtEnd
    capLbl.Position = UDim2.fromOffset(22, 0)
    capLbl.Size = UDim2.new(1, -22, 1, 0)
    capLbl.Parent = top

    local valLbl = Instance.new("TextLabel")
    valLbl.Name = "Value"
    valLbl.BackgroundTransparency = 1
    T.ApplyFont(valLbl, opts.Mono and "Mono" or (opts.FontRole or "Display"))
    valLbl.Text = tostring(opts.InitialValue or "0")
    valLbl.TextColor3 = opts.ValueColor or T.TextPrimary
    valLbl.TextSize = tonumber(opts.ValueSize) or T.Sizes.HeroMetric
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.TextTruncate = Enum.TextTruncate.AtEnd
    valLbl.Position = UDim2.fromOffset(0, 20)
    valLbl.Size = UDim2.new(1, 0, 0, 22)
    valLbl.Parent = tile
    if opts.ValueColor == T.AccentSoft and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { valLbl, T.AccentSoft, role = "soft", prop = "TextColor3" })
    elseif opts.ValueColor == T.Accent and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { valLbl, T.Accent, prop = "TextColor3" })
    end

    local subLbl = nil
    if hasSub then
      subLbl = Instance.new("TextLabel")
      subLbl.Name = "SubValue"
      subLbl.BackgroundTransparency = 1
      T.ApplyFont(subLbl, "Mono")
      subLbl.Text = tostring(opts.SubInitial)
      subLbl.TextColor3 = T.TextMuted
      subLbl.TextSize = 10
      subLbl.TextXAlignment = Enum.TextXAlignment.Left
      subLbl.TextTruncate = Enum.TextTruncate.AtEnd
      subLbl.Position = UDim2.fromOffset(0, 42)
      subLbl.Size = UDim2.new(1, 0, 0, 14)
      subLbl.Parent = tile
    end

    if parent then tile.Parent = parent end
    return tile, valLbl, subLbl
  end

  C.CreateSegmentedBar = function(parent, specs, opts)
    opts = opts or {}
    local wrap = Instance.new("Frame")
    wrap.Name = opts.Name or "SegmentedBar"
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.Size = UDim2.new(1, 0, 0, 0)
    if opts.Order then wrap.LayoutOrder = opts.Order end
    local wLay = Instance.new("UIListLayout")
    wLay.SortOrder = Enum.SortOrder.LayoutOrder
    wLay.Padding = UDim.new(0, 5)
    wLay.Parent = wrap

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.LayoutOrder = 1
    track.BackgroundColor3 = T.BgInput
    track.BackgroundTransparency = 0.04
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Size = UDim2.new(1, 0, 0, tonumber(opts.Height) or 8)
    T.ApplyCorner(track, 999)
    local trStroke = T.ApplyStroke(track, T.BorderSubtle, 1, 0.35)
    T.BindRole(track, "BackgroundColor3", "BgInput")
    T.BindRole(trStroke, "Color", "BorderSubtle")
    track.Parent = wrap

    local segs = {}
    for _, sp in ipairs(specs or {}) do
      local f = Instance.new("Frame")
      f.Name = sp.name or tostring(sp.key)
      f.BackgroundColor3 = sp.color or T.Accent
      f.BorderSizePixel = 0
      f.Size = UDim2.new(0, 0, 1, 0)
      f.Parent = track
      segs[sp.key] = f
    end

    if opts.ShowLegend then
      local leg = Instance.new("Frame")
      leg.Name = "Legend"
      leg.LayoutOrder = 2
      leg.BackgroundTransparency = 1
      leg.Size = UDim2.new(1, 0, 0, 15)
      leg.Parent = wrap
      local lLay = Instance.new("UIListLayout")
      lLay.FillDirection = Enum.FillDirection.Horizontal
      lLay.VerticalAlignment = Enum.VerticalAlignment.Center
      lLay.Padding = UDim.new(0, 10)
      lLay.Parent = leg
      for idx, sp in ipairs(specs or {}) do
        local item = Instance.new("Frame")
        item.Name = "Leg_" .. tostring(sp.key)
        item.LayoutOrder = idx
        item.BackgroundTransparency = 1
        item.AutomaticSize = Enum.AutomaticSize.X
        item.Size = UDim2.fromOffset(0, 15)
        item.Parent = leg
        local dot = Instance.new("Frame")
        dot.Name = "Dot"
        dot.BackgroundColor3 = sp.color or T.Accent
        dot.BorderSizePixel = 0
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.Position = UDim2.new(0, 0, 0.5, 0)
        dot.Size = UDim2.fromOffset(7, 7)
        T.ApplyCorner(dot, 999)
        dot.Parent = item
        if (sp.useAccent or sp.color == T.Accent) and Atlas.UI.Elements.uicolor then
          table.insert(Atlas.UI.Elements.uicolor, { dot, T.Accent })
        end
        local lb = Instance.new("TextLabel")
        lb.Name = "Label"
        lb.BackgroundTransparency = 1
        T.ApplyFont(lb, "Heading")
        lb.Text = tostring(sp.label or sp.key)
        lb.TextColor3 = T.TextSecondary
        lb.TextSize = 10
        lb.AutomaticSize = Enum.AutomaticSize.X
        lb.Position = UDim2.fromOffset(10, 0)
        lb.Size = UDim2.fromOffset(0, 15)
        lb.Parent = item
      end
    end

    if parent then wrap.Parent = parent end
    return wrap, segs
  end

  C.CreateShortcutRow = function(parent, order, badgeText, badgeFg, badgeBg, descText, onClick)
    local isBtn = type(onClick) == "function"
    local row = Instance.new(isBtn and "TextButton" or "Frame")
    row.Name = "Shortcut_" .. tostring(badgeText or order)
    row.LayoutOrder = order or 1
    row.Size = UDim2.new(1, 0, 0, 30)
    if isBtn then
      row.AutoButtonColor = false
      row.Text = ""
    end
    T.ApplySurface(row, "pill", { Radius = 8, Alpha = 0.06 })

    local cap = Instance.new("TextLabel")
    cap.Name = "Badge"
    cap.BackgroundColor3 = badgeBg or T.AccentDim
    cap.BackgroundTransparency = 0.04
    cap.BorderSizePixel = 0
    T.ApplyFont(cap, "Mono")
    cap.Text = tostring(badgeText or "")
    cap.TextColor3 = badgeFg or T.AccentSoft
    cap.TextSize = 10
    cap.AutomaticSize = Enum.AutomaticSize.X
    cap.AnchorPoint = Vector2.new(0, 0.5)
    cap.Position = UDim2.new(0, 6, 0.5, 0)
    cap.Size = UDim2.fromOffset(0, 19)
    T.ApplyPadding(cap, 0, 7, 0, 7)
    T.ApplyCorner(cap, 5)
    local capStroke = T.ApplyStroke(cap, badgeFg or T.Accent, 1, 0.40)
    cap.Parent = row
    if (not badgeFg or badgeFg == T.Accent) and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { cap, T.AccentDim, role = "dim" })
      table.insert(Atlas.UI.Elements.uicolor, { cap, T.AccentSoft, role = "soft", prop = "TextColor3" })
      table.insert(Atlas.UI.Elements.uicolor, { capStroke, T.Accent, role = "stroke" })
    end

    local desc = Instance.new("TextLabel")
    desc.Name = "Desc"
    desc.BackgroundTransparency = 1
    T.ApplyFont(desc, "Body")
    desc.Text = tostring(descText or "")
    desc.TextColor3 = T.TextSecondary
    desc.TextSize = 11
    desc.TextXAlignment = Enum.TextXAlignment.Right
    desc.TextTruncate = Enum.TextTruncate.AtEnd
    desc.AnchorPoint = Vector2.new(1, 0.5)
    desc.Position = UDim2.new(1, isBtn and -22 or -8, 0.5, 0)
    desc.Size = UDim2.new(0.56, 0, 0, 16)
    desc.Parent = row

    if isBtn then
      Icons.Create(row, "chevron_right", 12, T.TextMuted, {
        Name = "Chev",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0.5, 0),
      })
      row.MouseButton1Click:Connect(onClick)
      pcall(function()
        row.MouseEnter:Connect(function()
          T.Tween(row, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
        end)
        row.MouseLeave:Connect(function()
          T.Tween(row, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
        end)
      end)
    end
    if parent then row.Parent = parent end
    return row, cap
  end

  -- --------------------------------------------------------------------------
  -- 2. Shared Modal / Divider / Bar Builders (Atlas.UI._build)
  -- --------------------------------------------------------------------------
  local Build = {}
  Atlas.UI._build = Build

  Build.Divider = function(titleOpt)
    local wrap = Instance.new("Frame")
    wrap.Name = "DeckDivider"
    wrap.BackgroundTransparency = 1
    wrap.BorderSizePixel = 0
    wrap.Size = UDim2.new(1, 0, 0, titleOpt and 20 or 8)
    if type(titleOpt) == "string" and titleOpt ~= "" then
      local lbl = Instance.new("TextLabel")
      lbl.Name = "DividerLabel"
      lbl.BackgroundTransparency = 1
      T.ApplyFont(lbl, "Title")
      lbl.Text = string.upper(titleOpt)
      lbl.TextColor3 = T.AccentSoft
      lbl.TextSize = 10
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.AutomaticSize = Enum.AutomaticSize.X
      lbl.Position = UDim2.fromOffset(2, 3)
      lbl.Size = UDim2.fromOffset(0, 14)
      lbl.Parent = wrap
      if Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { lbl, T.AccentSoft, role = "soft", prop = "TextColor3" })
      end
      local line = Instance.new("Frame")
      line.Name = "Line"
      line.BackgroundColor3 = T.BorderSubtle
      line.BackgroundTransparency = 0.25
      line.BorderSizePixel = 0
      line.Position = UDim2.new(0, 0, 1, -1)
      line.Size = UDim2.new(1, 0, 0, 1)
      T.BindRole(line, "BackgroundColor3", "BorderSubtle")
      line.Parent = wrap
    else
      local line = Instance.new("Frame")
      line.Name = "Line"
      line.BackgroundColor3 = T.BorderSubtle
      line.BackgroundTransparency = 0.30
      line.BorderSizePixel = 0
      line.AnchorPoint = Vector2.new(0, 0.5)
      line.Position = UDim2.new(0, 0, 0.5, 0)
      line.Size = UDim2.new(1, 0, 0, 1)
      T.BindRole(line, "BackgroundColor3", "BorderSubtle")
      line.Parent = wrap
    end
    return wrap
  end

  Build.Label = function(text, opts)
    return T.CreateText(nil, {
      Text = text or "",
      Size = (opts and opts.Size) or T.Sizes.Control,
      FontRole = (opts and opts.FontRole) or "Body",
      Color = (opts and opts.Color) or ((opts and opts.Muted) and T.TextMuted or T.TextSecondary),
      Align = (opts and opts.Align) or Enum.TextXAlignment.Left,
      Wrap = (opts == nil) or (opts.Wrap ~= false),
    })
  end

  Build.Bar = function()
    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.BackgroundColor3 = T.BgRail
    bar.BackgroundTransparency = 0.02
    bar.BorderSizePixel = 0
    bar.Size = UDim2.new(1, 0, 0, 40)
    bar.ZIndex = 96
    T.BindRole(bar, "BackgroundColor3", "BgRail")

    local dot = Instance.new("Frame")
    dot.Name = "AccentDot"
    dot.BackgroundColor3 = T.Accent
    dot.BorderSizePixel = 0
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 12, 0.5, 0)
    dot.Size = UDim2.fromOffset(8, 8)
    dot.ZIndex = 97
    T.ApplyCorner(dot, 999)
    dot.Parent = bar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "TitleLabel"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Title")
    titleLbl.Text = ""
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(28, 0)
    titleLbl.Size = UDim2.new(1, -76, 1, 0)
    titleLbl.ZIndex = 97
    titleLbl.Parent = bar

    local sep = Instance.new("Frame")
    sep.Name = "BottomRule"
    sep.BackgroundColor3 = T.BorderSubtle
    sep.BackgroundTransparency = 0.15
    sep.BorderSizePixel = 0
    sep.Position = UDim2.new(0, 0, 1, -1)
    sep.Size = UDim2.new(1, 0, 0, 1)
    sep.ZIndex = 97
    T.BindRole(sep, "BackgroundColor3", "BorderSubtle")
    sep.Parent = bar

    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Name = "Collapse"
    collapseBtn.AutoButtonColor = false
    collapseBtn.BackgroundTransparency = 1
    collapseBtn.Text = ""
    collapseBtn.Size = UDim2.fromOffset(26, 26)
    collapseBtn.Position = UDim2.new(1, -66, 0, 7)
    collapseBtn.ZIndex = 98
    collapseBtn.Parent = bar
    local chevImg = Icons.Create(collapseBtn, "chevron_right", 13, T.TextSecondary, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 99,
    })
    chevImg.Rotation = 90

    return bar, titleLbl, collapseBtn, dot, sep, chevImg
  end

  Build.Modal = function()
    local modal = Instance.new("Frame")
    modal.Name = "DeckModal"
    modal.Active = true
    modal.ClipsDescendants = true
    modal.ZIndex = 95
    T.ApplySurface(modal, "popover", { Radius = T.Radius.Modal })

    local body = Instance.new("Frame")
    body.Name = "Body"
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.Position = UDim2.new(0, 10, 0, 44)
    body.Size = UDim2.new(1, -20, 1, -90)
    body.ZIndex = 96
    body.Parent = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Scroll"
    scroll.Active = true
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.CanvasSize = UDim2.fromOffset(0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pcall(function() scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = T.Border
    scroll.ScrollBarImageTransparency = 0.2
    scroll.ZIndex = 96
    T.ApplyPadding(scroll, 4, 6, 8, 2)
    local sLay = Instance.new("UIListLayout")
    sLay.SortOrder = Enum.SortOrder.LayoutOrder
    sLay.Padding = UDim.new(0, 5)
    sLay.Parent = scroll
    scroll.Parent = body

    local searchBox = Instance.new("TextBox")
    searchBox.Name = "TextBox"
    searchBox.LayoutOrder = -100
    searchBox.ClearTextOnFocus = false
    T.ApplyFont(searchBox, "Body")
    searchBox.Text = ""
    searchBox.PlaceholderText = "Search..."
    searchBox.PlaceholderColor3 = T.TextMuted
    searchBox.TextColor3 = T.TextPrimary
    searchBox.TextSize = 12
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.Size = UDim2.new(1, 0, 0, 30)
    searchBox.ZIndex = 97
    T.ApplySurface(searchBox, "input", { Radius = 8 })
    T.ApplyPadding(searchBox, 0, 10, 0, 10)
    searchBox.Parent = scroll

    local footer = Instance.new("Frame")
    footer.Name = "Footer"
    footer.BackgroundTransparency = 1
    footer.Position = UDim2.new(0, 10, 1, -42)
    footer.Size = UDim2.new(1, -20, 0, 34)
    footer.ZIndex = 96
    footer.Parent = modal

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "DoneButton"
    closeBtn.AutoButtonColor = false
    closeBtn.BorderSizePixel = 0
    T.ApplyFont(closeBtn, "Title")
    closeBtn.Text = "Done"
    closeBtn.TextColor3 = T.TextOnAccent
    closeBtn.TextSize = 13
    closeBtn.BackgroundColor3 = T.Accent
    closeBtn.Size = UDim2.fromScale(1, 1)
    closeBtn.ZIndex = 97
    T.ApplyCorner(closeBtn, 9)
    if Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { closeBtn, T.Accent })
      table.insert(Atlas.UI.Elements.uicolor, { closeBtn, T.TextOnAccent, role = "onAccent", prop = "TextColor3" })
    end
    closeBtn.Parent = footer

    return modal, body, scroll, searchBox, closeBtn
  end

  -- --------------------------------------------------------------------------
  -- 3. Drag Header Helper (_R[162] — Safe-Inset Clamped!)
  -- --------------------------------------------------------------------------
  local function attachHeaderDrag(headerFrame, targetWindow)
    local startMouse, startPos = nil, nil
    return T.BindDrag(headerFrame, nil, {
      onStart = function(pos)
        startMouse = pos
        startPos = targetWindow.Position
      end,
      onMove = function(curPos)
        if not startMouse or not startPos or not curPos then return end
        local delta = curPos - startMouse
        local vp = getViewportSize()
        local topSafe, _, botSafe = getSafeInsets()
        local w = (targetWindow.AbsoluteSize and targetWindow.AbsoluteSize.X > 0) and targetWindow.AbsoluteSize.X or targetWindow.Size.X.Offset
        local nx = math.clamp(startPos.X.Offset + delta.X, -math.max(0, w - 80), math.max(16, vp.X - 80))
        local ny = math.clamp(startPos.Y.Offset + delta.Y, topSafe + 2, math.max(topSafe + 24, vp.Y - botSafe - 40))
        targetWindow.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
      end,
    })
  end
  Atlas.UI._attachHeaderDrag = attachHeaderDrag

  _R[162] = function(parentWin, titleText, onToggleExpand, skipAccent)
    local bar, titleLbl, collapseBtn, dot, _, chevImg = Build.Bar()
    titleLbl.Text = tostring(titleText or "")
    bar.Parent = parentWin
    local dragZone = Instance.new("Frame")
    dragZone.Name = "DragZone"
    dragZone.BackgroundTransparency = 1
    dragZone.Size = UDim2.fromScale(1, 1)
    dragZone.ZIndex = 96
    dragZone.Parent = bar
    attachHeaderDrag(dragZone, parentWin)

    local expanded = true
    collapseBtn.MouseButton1Click:Connect(function()
      expanded = not expanded
      if chevImg then
        T.Tween(chevImg, FAST_TWEEN, { Rotation = expanded and 90 or 0 })
      end
      if type(onToggleExpand) == "function" then
        onToggleExpand(expanded)
      end
    end)
    if not skipAccent and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { dot, T.Accent })
    end
    return bar, titleLbl, collapseBtn
  end

  -- --------------------------------------------------------------------------
  -- 4. Floating Matte Console Window (Atlas.UI.Console)
  -- --------------------------------------------------------------------------
  local vp = getViewportSize()
  local topSafe, rightSafe, botSafe, leftSafe = getSafeInsets()
  local isDesktop = (_R[82] == true) or (vp.X >= 840 and vp.Y >= 500)
  _R[82] = _G.desktop or isDesktop
  isDesktop = (_R[82] == true)

  local availW = math.max(300, vp.X - leftSafe - rightSafe)
  local availH = math.max(220, vp.Y - topSafe - botSafe)

  local consoleW = isDesktop and 500 or math.min(440, math.max(300, math.floor(availW * 0.86)))
  local consoleH = isDesktop and 300 or math.min(230, math.max(166, math.floor(availH * 0.62)))
  consoleW = math.min(consoleW, math.max(260, math.floor(availW - 8)))
  consoleH = math.min(consoleH, math.max(160, math.floor(availH - 8)))
  local consoleMinSz = Vector2.new(math.min(360, consoleW), math.min(190, consoleH))
  local consoleCurSz = Vector2.new(consoleW, consoleH)
  _R[75] = consoleMinSz
  _R[76] = consoleCurSz

  local cPosX = math.clamp(math.floor(vp.X - rightSafe - consoleW - 6), leftSafe + 4, math.max(leftSafe + 4, math.floor(vp.X - rightSafe - consoleW - 4)))
  local cPosY = math.clamp(math.floor(vp.Y - botSafe - consoleH - 6), topSafe + 4, math.max(topSafe + 4, math.floor(vp.Y - botSafe - consoleH - 4)))

  local oldConsoleShadow = findChild(Atlas.UI.ScreenGui, "ConsoleShadow")
  if oldConsoleShadow then pcall(function() oldConsoleShadow:Destroy() end) end
  local consoleShadow = Instance.new("Frame")
  consoleShadow.Name = "ConsoleShadow"
  consoleShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
  consoleShadow.BackgroundTransparency = 0.52
  consoleShadow.BorderSizePixel = 0
  consoleShadow.Position = UDim2.fromOffset(cPosX - 5, cPosY - 1)
  consoleShadow.Size = UDim2.fromOffset(consoleW + 10, consoleH + 10)
  consoleShadow.Visible = false
  consoleShadow.ZIndex = 39
  T.ApplyCorner(consoleShadow, 16)
  consoleShadow.Parent = Atlas.UI.ScreenGui
  Atlas.UI._consoleShadow = consoleShadow

  local oldConsole = findChild(Atlas.UI.ScreenGui, "AtlasConsole")
  if oldConsole then pcall(function() oldConsole:Destroy() end) end
  local consoleFrame = Instance.new("Frame")
  consoleFrame.Name = "AtlasConsole"
  consoleFrame.Active = true
  consoleFrame.ClipsDescendants = true
  consoleFrame.Position = UDim2.fromOffset(cPosX, cPosY)
  consoleFrame.Size = UDim2.fromOffset(consoleW, consoleH)
  consoleFrame.Visible = false
  consoleFrame.ZIndex = 40
  T.ApplySurface(consoleFrame, "window", { Radius = 13 })
  consoleFrame.Parent = Atlas.UI.ScreenGui

  local function syncConsoleShadow()
    if not (consoleShadow and consoleShadow.Parent and consoleFrame) then return end
    local p, s = consoleFrame.Position, consoleFrame.Size
    local uis = consoleFrame:FindFirstChild("UIScale")
    local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
    consoleShadow.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset - 5 * sc), p.Y.Scale, math.floor(p.Y.Offset - 1 * sc))
    consoleShadow.Size = UDim2.new(s.X.Scale, math.floor(s.X.Offset * sc + 10 * sc), s.Y.Scale, math.floor(s.Y.Offset * sc + 10 * sc))
    consoleShadow.Visible = consoleFrame.Visible
    local cc = findChild(consoleShadow, nil, "UICorner")
    if cc then cc.CornerRadius = UDim.new(0, math.floor(16 * sc)) end
  end
  Atlas.UI._syncConsoleShadow = syncConsoleShadow
  pcall(function()
    consoleFrame:GetPropertyChangedSignal("Position"):Connect(syncConsoleShadow)
    consoleFrame:GetPropertyChangedSignal("Size"):Connect(syncConsoleShadow)
    consoleFrame:GetPropertyChangedSignal("Visible"):Connect(syncConsoleShadow)
  end)

  -- Console Header (38px matte dock header)
  local consoleBar = Instance.new("Frame")
  consoleBar.Name = "Header"
  consoleBar.BackgroundColor3 = T.BgRail
  consoleBar.BackgroundTransparency = 0.02
  consoleBar.BorderSizePixel = 0
  consoleBar.Size = UDim2.new(1, 0, 0, 38)
  consoleBar.ZIndex = 41
  T.BindRole(consoleBar, "BackgroundColor3", "BgRail")
  consoleBar.Parent = consoleFrame
  attachHeaderDrag(consoleBar, consoleFrame)

  local cRule = Instance.new("Frame")
  cRule.Name = "Rule"
  cRule.BackgroundColor3 = T.BorderSubtle
  cRule.BackgroundTransparency = 0.2
  cRule.BorderSizePixel = 0
  cRule.Position = UDim2.new(0, 0, 1, -1)
  cRule.Size = UDim2.new(1, 0, 0, 1)
  cRule.ZIndex = 42
  T.BindRole(cRule, "BackgroundColor3", "BorderSubtle")
  cRule.Parent = consoleBar

  local cTermBadge, cTermIco = Icons.Create(consoleBar, "terminal", 12, T.TextOnAccent, {
    Badge = true,
    BadgePadding = 5,
    Radius = 7,
    BadgeBg = T.Accent,
  })
  cTermBadge.AnchorPoint = Vector2.new(0, 0.5)
  cTermBadge.Position = UDim2.new(0, 8, 0.5, 0)
  cTermBadge.ZIndex = 42
  table.insert(Atlas.UI.Elements.uicolor, { cTermBadge, T.Accent })
  table.insert(Atlas.UI.Elements.uicolor, { cTermIco, T.TextOnAccent, role = "onAccent", prop = "ImageColor3" })

  local cTitle = Instance.new("TextLabel")
  cTitle.Name = "Title"
  cTitle.BackgroundTransparency = 1
  T.ApplyFont(cTitle, "Title")
  cTitle.Text = "LOGS"
  cTitle.TextColor3 = T.TextPrimary
  cTitle.TextSize = 12
  cTitle.TextXAlignment = Enum.TextXAlignment.Left
  cTitle.Position = UDim2.fromOffset(36, 0)
  cTitle.Size = UDim2.new(0, 48, 1, 0)
  cTitle.ZIndex = 42
  cTitle.Parent = consoleBar

  local activeFilter = "ALL"
  local activeEntries = {}
  local filterBtns = {}
  local filterStrip = Instance.new("Frame")
  filterStrip.Name = "Filters"
  filterStrip.BackgroundTransparency = 1
  filterStrip.AnchorPoint = Vector2.new(0, 0.5)
  filterStrip.Position = UDim2.new(0, 86, 0.5, 0)
  filterStrip.Size = UDim2.fromOffset(170, 22)
  filterStrip.ZIndex = 42
  filterStrip.Parent = consoleBar
  local fLay = Instance.new("UIListLayout")
  fLay.FillDirection = Enum.FillDirection.Horizontal
  fLay.VerticalAlignment = Enum.VerticalAlignment.Center
  fLay.Padding = UDim.new(0, 4)
  fLay.Parent = filterStrip

  local function refreshConsoleFilterButtons()
    for key, rec in pairs(filterBtns) do
      local isAct = (activeFilter == key)
      rec.btn.BackgroundColor3 = isAct and T.Accent or T.BgSurface
      rec.btn.BackgroundTransparency = isAct and 0.02 or 0.12
      rec.btn.TextColor3 = isAct and T.TextOnAccent or T.TextSecondary
      if rec.stroke then
        rec.stroke.Color = isAct and T.Accent or T.BorderSubtle
        rec.stroke.Transparency = isAct and 0.15 or 0.45
      end
    end
  end
  Atlas.UI._refreshConsoleFilters = refreshConsoleFilterButtons

  local function applyConsoleFilter(key)
    activeFilter = key or "ALL"
    for _, entry in ipairs(activeEntries) do
      if entry and entry.label then
        entry.label.Visible = (activeFilter == "ALL") or (entry.level == activeFilter)
      end
    end
    refreshConsoleFilterButtons()
  end

  for idx, spec in ipairs({
    { key = "ALL",   label = "ALL",  w = 32 },
    { key = "Info",  label = "INFO", w = 38 },
    { key = "Warn",  label = "WARN", w = 42 },
    { key = "Error", label = "ERR",  w = 34 },
  }) do
    local fb = Instance.new("TextButton")
    fb.Name = "Filter_" .. spec.key
    fb.LayoutOrder = idx
    fb.AutoButtonColor = false
    fb.BorderSizePixel = 0
    T.ApplyFont(fb, "Mono")
    fb.Text = spec.label
    fb.TextSize = 10
    fb.Size = UDim2.fromOffset(spec.w, 20)
    fb.ZIndex = 43
    T.ApplyCorner(fb, 6)
    local fs = T.ApplyStroke(fb, T.BorderSubtle, 1, 0.45)
    fb.Parent = filterStrip
    filterBtns[spec.key] = { btn = fb, stroke = fs }
    fb.MouseButton1Click:Connect(function()
      applyConsoleFilter(spec.key)
    end)
  end
  refreshConsoleFilterButtons()

  local function makeHeaderIconBtn(parent, name, iconKey, posXFromRight, zIdx, onClick)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, posXFromRight, 0.5, 0)
    btn.Size = UDim2.fromOffset(26, 26)
    btn.ZIndex = zIdx
    T.ApplySurface(btn, "pill", { Radius = 7 })
    local ico = Icons.Create(btn, iconKey, 13, T.TextSecondary, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = zIdx + 1,
    })
    pcall(function()
      btn.MouseEnter:Connect(function()
        T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgHover })
        ico.ImageColor3 = T.TextPrimary
      end)
      btn.MouseLeave:Connect(function()
        T.Tween(btn, FAST_TWEEN, { BackgroundColor3 = T.BgSurface })
        ico.ImageColor3 = T.TextSecondary
      end)
    end)
    if type(onClick) == "function" then
      btn.MouseButton1Click:Connect(onClick)
    end
    btn.Parent = parent
    return btn, ico
  end

  local clearBtn = makeHeaderIconBtn(consoleBar, "ClearBtn", "trash", -38, 43)
  makeHeaderIconBtn(consoleBar, "CloseBtn", "close", -8, 43, function()
    consoleFrame.Visible = false
    if Atlas.Config and Atlas.Config.misc then Atlas.Config.misc.console = false end
    local dbgCon = Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console
    if dbgCon and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, dbgCon, false, true)
    end
    if Atlas.UI._syncConsoleButton then pcall(Atlas.UI._syncConsoleButton) end
  end)

  local consoleScroll = Instance.new("ScrollingFrame")
  consoleScroll.Name = "ConsoleScroll"
  consoleScroll.Active = true
  consoleScroll.BackgroundColor3 = T.BgInput
  consoleScroll.BackgroundTransparency = 0.04
  consoleScroll.BorderSizePixel = 0
  consoleScroll.Position = UDim2.new(0, 7, 0, 43)
  consoleScroll.Size = UDim2.new(1, -14, 1, -78)
  consoleScroll.CanvasSize = UDim2.fromOffset(0, 0)
  consoleScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  consoleScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  pcall(function() consoleScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
  consoleScroll.ScrollBarThickness = 4
  consoleScroll.ScrollBarImageColor3 = T.Border
  consoleScroll.ScrollBarImageTransparency = 0.2
  consoleScroll.ZIndex = 41
  T.ApplyCorner(consoleScroll, 8)
  T.ApplyPadding(consoleScroll, 6, 7, 6, 7)
  T.BindRole(consoleScroll, "BackgroundColor3", "BgInput")
  local cScrollLay = Instance.new("UIListLayout")
  cScrollLay.SortOrder = Enum.SortOrder.LayoutOrder
  cScrollLay.Padding = UDim.new(0, 3)
  cScrollLay.Parent = consoleScroll
  consoleScroll.Parent = consoleFrame

  local statusBar = Instance.new("Frame")
  statusBar.Name = "StatusBar"
  statusBar.Position = UDim2.new(0, 7, 1, -30)
  statusBar.Size = UDim2.new(1, -14, 0, 24)
  statusBar.ZIndex = 42
  T.ApplySurface(statusBar, "subcard", { Radius = 7 })
  statusBar.Parent = consoleFrame

  local liveDotHalo = Instance.new("Frame")
  liveDotHalo.Name = "DotHalo"
  liveDotHalo.BackgroundColor3 = T.Success
  liveDotHalo.BackgroundTransparency = 0.65
  liveDotHalo.BorderSizePixel = 0
  liveDotHalo.AnchorPoint = Vector2.new(0, 0.5)
  liveDotHalo.Position = UDim2.new(0, 6, 0.5, 0)
  liveDotHalo.Size = UDim2.fromOffset(11, 11)
  liveDotHalo.ZIndex = 43
  T.ApplyCorner(liveDotHalo, 999)
  liveDotHalo.Parent = statusBar

  local liveDot = Instance.new("Frame")
  liveDot.Name = "Dot"
  liveDot.BackgroundColor3 = T.Success
  liveDot.BorderSizePixel = 0
  liveDot.AnchorPoint = Vector2.new(0.5, 0.5)
  liveDot.Position = UDim2.fromScale(0.5, 0.5)
  liveDot.Size = UDim2.fromOffset(6, 6)
  liveDot.ZIndex = 44
  T.ApplyCorner(liveDot, 999)
  liveDot.Parent = liveDotHalo

  local statusLabel = Instance.new("TextLabel")
  statusLabel.Name = "StatusLabel"
  statusLabel.BackgroundTransparency = 1
  T.ApplyFont(statusLabel, "Mono")
  statusLabel.RichText = true
  statusLabel.Text = '<font color="#94A3B8"><b>[IDLE]</b></font> Waiting for task...'
  statusLabel.TextColor3 = T.TextPrimary
  statusLabel.TextSize = 10
  statusLabel.TextXAlignment = Enum.TextXAlignment.Left
  statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
  statusLabel.Position = UDim2.fromOffset(22, 0)
  statusLabel.Size = UDim2.new(1, -110, 1, 0)
  statusLabel.ZIndex = 43
  statusLabel.Parent = statusBar

  local goalLabel = Instance.new("TextLabel")
  goalLabel.Name = "GoalLabel"
  goalLabel.BackgroundTransparency = 1
  T.ApplyFont(goalLabel, "Mono")
  goalLabel.Text = "Ready"
  goalLabel.TextColor3 = T.TextMuted
  goalLabel.TextSize = 10
  goalLabel.TextXAlignment = Enum.TextXAlignment.Right
  goalLabel.TextTruncate = Enum.TextTruncate.AtEnd
  goalLabel.AnchorPoint = Vector2.new(1, 0.5)
  goalLabel.Position = UDim2.new(1, -16, 0.5, 0)
  goalLabel.Size = UDim2.fromOffset(82, 16)
  goalLabel.ZIndex = 43
  goalLabel.Parent = statusBar

  local cResize = Instance.new("Frame")
  cResize.Name = "Resize"
  cResize.BackgroundTransparency = 1
  cResize.Position = UDim2.new(1, -20, 1, -20)
  cResize.Size = UDim2.fromOffset(20, 20)
  cResize.ZIndex = 46
  cResize.Parent = consoleFrame
  local crStart, crSize = nil, nil
  T.BindDrag(cResize, nil, {
    onStart = function(pos)
      crStart = pos
      crSize = Vector2.new(consoleFrame.Size.X.Offset, consoleFrame.Size.Y.Offset)
    end,
    onMove = function(pos)
      if not crStart or not crSize or not pos then return end
      local curVp = getViewportSize()
      local tsI, rsI, bsI, lsI = getSafeInsets()
      local nw = math.clamp(math.floor(crSize.X + (pos.X - crStart.X)), consoleMinSz.X, math.max(consoleMinSz.X, curVp.X - lsI - rsI - 8))
      local nh = math.clamp(math.floor(crSize.Y + (pos.Y - crStart.Y)), consoleMinSz.Y, math.max(consoleMinSz.Y, curVp.Y - tsI - bsI - 8))
      consoleFrame.Size = UDim2.fromOffset(nw, nh)
      consoleCurSz = Vector2.new(nw, nh)
      _R[76] = consoleCurSz
    end,
  })

  -- Pooled Console Line Engine + File/Webhook/Dashboard Loggers
  local MAX_CONSOLE_LINES = 220
  local MAX_WEBHOOK_BUFFER = 60
  local MAX_DASHBOARD_BUFFER = 160
  local labelPool = {}
  local webhookBuffer = {}
  local dashboardBuffer = {}
  local dashboardLastFlush = nil
  local consoleLineSeq = 0
  local statusText = ""
  local statusPersist = false
  local statusStopped = false
  local liveActionText = ""
  local liveActionCat = nil

  local function acquireLabel()
    local lbl = table.remove(labelPool)
    if lbl then return lbl end
    lbl = Instance.new("TextLabel")
    lbl.Name = "ConsoleLine"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "MonoReg")
    lbl.TextColor3 = T.TextPrimary
    lbl.TextSize = T.Sizes.ConsoleLine
    lbl.TextWrapped = true
    lbl.RichText = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.Size = UDim2.new(1, -6, 0, 0)
    lbl.ZIndex = 42
    return lbl
  end

  local function recycleLabel(lbl)
    if not lbl then return end
    lbl.Parent = nil
    lbl.Visible = false
    if #labelPool < 80 then
      table.insert(labelPool, lbl)
    else
      pcall(function() lbl:Destroy() end)
    end
  end

  local function resolveCategoryColor(cat)
    if cat == "farm" then return T.Success
    elseif cat == "combat" then return T.Danger
    elseif cat == "move" or cat == "convert" then return T.Cyan
    elseif cat == "prog" then return T.Warning
    end
    return T.Accent
  end

  Atlas.UI.Console = Atlas.UI.Console or {}
  Atlas.UI.Console.main = consoleFrame
  Atlas.UI.Console.scroll = consoleScroll
  Atlas.UI.Console.statusBar = statusBar
  Atlas.UI.Console.statusLabel = statusLabel
  Atlas.UI.Console.goalLabel = goalLabel
  Atlas.UI.Console.setFilter = applyConsoleFilter

  local function refreshLiveStatusBanner()
    local primaryText = (liveActionText and liveActionText ~= "") and liveActionText or statusText
    local isPaused = statusStopped or (Atlas.State and Atlas.State.IsRunning == nil)
    if isPaused then
      statusLabel.Text = '<font color="#F43F5E"><b>[STOPPED]</b></font> Automation paused'
      liveDot.BackgroundColor3 = T.Danger
      liveDotHalo.BackgroundColor3 = T.Danger
      goalLabel.Text = "Paused"
      if Atlas.UI.SetStatusPill then
        pcall(Atlas.UI.SetStatusPill, "STOPPED", T.Danger, T.DangerSoft)
      end
    elseif primaryText and primaryText ~= "" then
      local ac = resolveCategoryColor(liveActionCat)
      local accentHex = string.format("#%02X%02X%02X", math.round(ac.R * 255), math.round(ac.G * 255), math.round(ac.B * 255))
      statusLabel.Text = '<font color="' .. accentHex .. '"><b>[LIVE]</b></font> ' .. escapeRichText(primaryText)
      liveDot.BackgroundColor3 = ac
      liveDotHalo.BackgroundColor3 = ac
      if liveActionText ~= "" and statusText ~= "" and liveActionText ~= statusText then
        goalLabel.Text = statusText
      elseif Atlas.State and type(Atlas.State.CurrentField) == "string" and Atlas.State.CurrentField ~= "" then
        goalLabel.Text = Atlas.State.CurrentField
      else
        goalLabel.Text = "Active"
      end
      if Atlas.UI.SetStatusPill then
        local pillTxt = (Atlas.State and type(Atlas.State.CurrentField) == "string" and Atlas.State.CurrentField ~= "")
          and tostring(Atlas.State.CurrentField)
          or "RUNNING"
        pcall(Atlas.UI.SetStatusPill, pillTxt, T.Success, T.SuccessSoft)
      end
    else
      statusLabel.Text = '<font color="#94A3B8"><b>[IDLE]</b></font> Waiting for task...'
      liveDot.BackgroundColor3 = T.TextMuted
      liveDotHalo.BackgroundColor3 = T.TextMuted
      goalLabel.Text = "Ready"
      if Atlas.UI.SetStatusPill then
        pcall(Atlas.UI.SetStatusPill, "READY", T.AccentSoft, T.AccentDim)
      end
    end
  end
  Atlas.UI.Console._refreshStatus = refreshLiveStatusBanner

  Atlas.UI.Console.setLiveAction = function(actionText, category)
    local clean = (type(actionText) == "string") and (string.match(actionText, "^%s*(.-)%s*$") or "") or ""
    if statusStopped and clean ~= "" and Atlas.State and not Atlas.State.IsRunning then
      return
    end
    if Atlas.State then Atlas.State.LiveActionText = clean end
    if clean == liveActionText and category == liveActionCat then return end
    liveActionText = clean
    liveActionCat = category
    if clean ~= "" and (not Atlas.State or Atlas.State.IsRunning) then
      statusStopped = false
    end
    refreshLiveStatusBanner()
  end

  Atlas.UI.Console.clearLiveAction = function(onlyIfMatches)
    if onlyIfMatches ~= nil and liveActionText ~= onlyIfMatches then return end
    if liveActionText == "" and liveActionCat == nil then return end
    liveActionText = ""
    liveActionCat = nil
    if Atlas.State then Atlas.State.LiveActionText = "" end
    refreshLiveStatusBanner()
  end

  Atlas.UI.Console.clear = function()
    for _, entry in ipairs(activeEntries) do
      if entry and entry.label then recycleLabel(entry.label) end
    end
    table.clear(activeEntries)
    if consoleScroll and consoleScroll.Parent then
      consoleScroll.CanvasPosition = Vector2.new(0, 0)
    end
  end
  clearBtn.MouseButton1Click:Connect(Atlas.UI.Console.clear)

  local sessionLogPath = "atlas1/session.log"
  local logHeader = "=== Atlas BSS session start " .. tostring(os.date("%Y-%m-%d %X")) .. " ===\n"
  local logQueue = {}
  local logTail = { logHeader }
  local logTailBytes = #logHeader
  local logFileBytes = #logHeader
  local MAX_LOG_BYTES = 262144
  local TRIM_LOG_BYTES = 65536
  local MAX_LOG_LINE_BYTES = 4096
  local MAX_LOG_QUEUE = 200

  pcall(function()
    if type(isfolder) == "function" and not isfolder("atlas1") and type(makefolder) == "function" then
      makefolder("atlas1")
    end
    if type(writefile) == "function" then
      writefile(sessionLogPath, logHeader)
    end
  end)

  local function flushFileLog()
    if #logQueue == 0 then return end
    local chunk = table.concat(logQueue)
    table.clear(logQueue)
    local okFlush = pcall(function()
      if type(isfolder) == "function" and not isfolder("atlas1") and type(makefolder) == "function" then
        makefolder("atlas1")
      end
      if type(appendfile) == "function" then
        if (logFileBytes + #chunk) > MAX_LOG_BYTES and type(writefile) == "function" then
          local trimmed = table.concat(logTail)
          writefile(sessionLogPath, trimmed)
          logFileBytes = #trimmed
        else
          appendfile(sessionLogPath, chunk)
          logFileBytes = logFileBytes + #chunk
        end
      elseif type(writefile) == "function" then
        local out = table.concat(logTail)
        writefile(sessionLogPath, out)
        logFileBytes = #out
      end
    end)
    if not okFlush then logFileBytes = MAX_LOG_BYTES + 1 end
  end
  Atlas.UI.Console.flushFileLog = flushFileLog

  if Atlas.ThreadManager and Atlas.ThreadManager.Add then
    Atlas.ThreadManager:Add("filelog", function()
      while Atlas.State and Atlas.State.SyncCounter ~= nil do
        task.wait(2)
        flushFileLog()
      end
    end)
  end

  Atlas.UI.Console.fileLog = function(level, ...)
    local line = "[" .. tostring(os.date("%X")) .. "] [" .. tostring(level or "Info") .. "] " .. formatVarargs(...) .. "\n"
    if #line > MAX_LOG_LINE_BYTES then
      line = string.sub(line, 1, MAX_LOG_LINE_BYTES - 4) .. "...\n"
    end
    if #logQueue >= MAX_LOG_QUEUE then table.remove(logQueue, 1) end
    table.insert(logQueue, line)
    table.insert(logTail, line)
    logTailBytes = logTailBytes + #line
    while logTailBytes > TRIM_LOG_BYTES and #logTail > 1 do
      local removed = table.remove(logTail, 1)
      logTailBytes = logTailBytes - #removed
    end
    if level == "Error" or #logQueue >= 40 then flushFileLog() end
  end

  local LEVEL_BADGE_HEX = {
    Info  = { badge = "#38BDF8", tag = "INFO", text = "#F8FAFC" },
    Warn  = { badge = "#FBBF24", tag = "WARN", text = "#FDE68A" },
    Error = { badge = "#F43F5E", tag = "ERR ", text = "#FECDD3" },
  }

  Atlas.UI.Console.print = function(levelArg, textColorArg, ...)
    if not (consoleScroll and consoleScroll.Parent) then return end
    local levelStr = tostring(levelArg or "Info")
    local textColor = textColorArg or T.TextPrimary
    local msg = formatVarargs(...)
    local contentY = getListContentY(consoleScroll)
    local absY = getAbsY(consoleScroll)
    local wasPinned = (consoleScroll.CanvasPosition.Y + absY) >= (contentY - 24)
    local tsStr = tostring(os.date("%X"))
    local plainPrefix = "[" .. tsStr .. "] [" .. levelStr .. "] "
    local badgeStyle = LEVEL_BADGE_HEX[levelStr] or LEVEL_BADGE_HEX.Info
    local richPrefix = '<font color="#94A3B8">[' .. tsStr .. ']</font> <font color="' .. badgeStyle.badge .. '"><b>' .. badgeStyle.tag .. '</b></font>  '
    local lines = string.split(msg, "\n")
    local whCfg = Atlas.Config and Atlas.Config.webhook
    local gates = Atlas.State and Atlas.State.Gates

    for idx, lineText in ipairs(lines) do
      local lbl = acquireLabel()
      consoleLineSeq = consoleLineSeq + 1
      lbl.Name = "ConsoleLine_" .. tostring(consoleLineSeq)
      lbl.TextColor3 = textColor
      lbl.LayoutOrder = consoleLineSeq
      local escaped = escapeRichText(lineText)
      lbl.Text = (idx == 1)
        and (richPrefix .. '<font color="' .. badgeStyle.text .. '">' .. escaped .. "</font>")
        or ('<font color="' .. badgeStyle.text .. '">' .. escaped .. "</font>")
      lbl.Visible = (activeFilter == "ALL") or (activeFilter == levelStr)
      lbl.Parent = consoleScroll
      local plainLine = (idx == 1) and (plainPrefix .. lineText) or lineText
      table.insert(activeEntries, { label = lbl, level = levelStr, plain = plainLine })

      local isDisconnected = gates and gates.disconnect
      if not isDisconnected and whCfg and whCfg.enabled and whCfg.console and type(whCfg.url) == "string" and whCfg.url ~= "" then
        if #webhookBuffer >= MAX_WEBHOOK_BUFFER then table.remove(webhookBuffer, 1) end
        table.insert(webhookBuffer, plainLine)
        local nowWh = os.clock()
        if #webhookBuffer >= 20 or (Atlas.State and Atlas.State._consoleWhLastFlush and (nowWh - Atlas.State._consoleWhLastFlush) >= 30) or (not (Atlas.State and Atlas.State._consoleWhLastFlush) and #webhookBuffer >= 5) then
          if Atlas.State then Atlas.State._consoleWhLastFlush = nowWh end
          local chunk = table.clone(webhookBuffer)
          table.clear(webhookBuffer)
          if Atlas.State and type(Atlas.State.SyncCounter) == "number" and Atlas.ThreadManager and Atlas.ThreadManager.Add then
            Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
            Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
              if Atlas.Webhooks and Atlas.Webhooks.Send then
                Atlas.Webhooks.Send("Atlas Console", "```" .. table.concat(chunk, "\n") .. "```", true)
              end
            end)
          end
        end
      end
      if not isDisconnected and whCfg and whCfg.dashboard and type(whCfg.key) == "string" and whCfg.key ~= "" and gates and gates.dashboard then
        local okIso, isoDate = pcall(function() return DateTime.now():ToIsoDate() end)
        if #dashboardBuffer >= MAX_DASHBOARD_BUFFER then table.remove(dashboardBuffer, 1) end
        table.insert(dashboardBuffer, { lineText, levelStr, okIso and isoDate or tostring(os.date("!%Y-%m-%dT%H:%M:%SZ")) })
        if not dashboardLastFlush or (os.clock() - dashboardLastFlush) >= 40 or #dashboardBuffer >= 100 then
          local batch = table.clone(dashboardBuffer)
          table.clear(dashboardBuffer)
          dashboardLastFlush = os.clock()
          local payload = table.create(#batch)
          for bIdx, item in ipairs(batch) do
            local lvl = (item[2] == "Warn" and "warning") or (item[2] == "Error" and "error") or "info"
            payload[bIdx] = { timestamp = item[3], log_level = lvl, content = item[1] }
          end
          if Atlas.State and type(Atlas.State.SyncCounter) == "number" and Atlas.ThreadManager and Atlas.ThreadManager.Add then
            Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
            local apiKey = whCfg.key
            local uid = tostring((Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.UserId) or 0)
            Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
              if not (Atlas.Services and Atlas.Services.HttpService and Atlas.Utils and Atlas.Utils.HttpRequest) then return end
              Atlas.Utils.HttpRequest({
                Method = "POST",
                Url = "https://api.gumtune.net/logs/batch_new",
                Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = apiKey },
                Body = Atlas.Services.HttpService:JSONEncode({ roblox_account_id = uid, logs = payload }),
              }, "Failed to send logs to dashboard:")
            end)
          end
        end
      end

      if #activeEntries > MAX_CONSOLE_LINES then
        local oldest = table.remove(activeEntries, 1)
        recycleLabel(oldest.label)
      end
    end

    if wasPinned then
      local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
      consoleScroll.CanvasPosition = Vector2.new(0, maxY)
    end
  end

  Atlas.UI.Console.status = function(skipPersist, ...)
    local text = string.match(formatVarargs(...), "^%s*(.-)%s*$") or ""
    if Atlas.State then
      Atlas.State.LastStatusText = text
      if string.sub(text, 1, 9) == "AutoProg:" or string.sub(text, 1, 17) == "Auto Progression:" then
        local clean = text:gsub("^AutoProg:%s*", ""):gsub("^Auto Progression:%s*", "")
        if clean ~= "" and not string.find(clean, "no getupvalue", 1, true) then
          Atlas.State.LastAutoProgAction = clean
        end
      end
    end
    if text == "" then
      if statusPersist and statusText ~= "" then Atlas.UI.Console.log(statusText) end
      statusPersist = false
      statusText = ""
      liveActionText = ""
      liveActionCat = nil
      if Atlas.State then Atlas.State.LiveActionText = "" end
      refreshLiveStatusBanner()
      return
    end
    if statusStopped and Atlas.State and not Atlas.State.IsRunning then return end
    if not Atlas.State or Atlas.State.IsRunning then statusStopped = false end
    if statusText == text then
      if not skipPersist then
        liveActionText = ""
        liveActionCat = nil
        if Atlas.State then Atlas.State.LiveActionText = "" end
      end
      refreshLiveStatusBanner()
      return
    end
    if not skipPersist then
      Atlas.UI.Console.log(text)
    else
      pcall(Atlas.UI.Console.fileLog, "Status", text)
    end
    statusPersist = false
    statusText = text
    liveActionText = ""
    liveActionCat = nil
    if Atlas.State then Atlas.State.LiveActionText = "" end
    refreshLiveStatusBanner()
  end

  Atlas.UI.Console.log = function(...)
    pcall(Atlas.UI.Console.fileLog, "Info", ...)
    Atlas.UI.Console.print("Info", T.TextPrimary, ...)
  end

  Atlas.UI.Console.warn = function(...)
    pcall(Atlas.UI.Console.fileLog, "Warn", ...)
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      local msg = formatVarargs(...)
      if not string.find(msg, "^%[Telemetry%]") then
        pcall(Atlas.Telemetry.Emit, "console_warn", "warn", { msg = msg }, "cwarn:" .. string.sub(msg, 1, 96))
      end
    end
    Atlas.UI.Console.print("Warn", T.Warning, ...)
  end

  Atlas.UI.Console.error = function(...)
    pcall(Atlas.UI.Console.fileLog, "Error", ...)
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      local msg = formatVarargs(...)
      if not string.find(msg, "^%[Telemetry%]") then
        pcall(Atlas.Telemetry.Emit, "console_error", "error", { msg = msg }, "cerr:" .. string.sub(msg, 1, 96))
      end
    end
    Atlas.UI.Console.print("Error", T.Danger, ...)
  end

  pcall(function()
    consoleFrame:GetPropertyChangedSignal("Visible"):Connect(function()
      if consoleFrame.Visible then
        refreshLiveStatusBanner()
        local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
        consoleScroll.CanvasPosition = Vector2.new(0, maxY)
      end
    end)
  end)

  -- --------------------------------------------------------------------------
  -- 5. Atlas Deck v5 Main Window Shell
  --    Fixed Compact Left 6-Hub Icon Dock (58px/68px) + Single 38px Top Bar
  --    Strictly clamped inside mobile safe area (clears notch + Android nav bar!)
  -- --------------------------------------------------------------------------
  Atlas.UI._userScale = Atlas.UI._userScale or 1

  local mainFrame = _R[6] or Atlas.UI.MainFrame
  if not mainFrame then
    mainFrame = Instance.new("ImageLabel")
    mainFrame.Visible = false
    mainFrame.Parent = Atlas.UI.ScreenGui
    _R[6] = mainFrame
    Atlas.UI.MainFrame = mainFrame
  end
  for _, ch in ipairs(mainFrame:GetChildren()) do
    pcall(function() ch:Destroy() end)
  end

  local mainW, mainH, minW, minH
  if isDesktop then
    mainW = math.min(880, math.max(660, math.floor(availW * 0.72)))
    mainH = math.min(560, math.max(420, math.floor(availH * 0.80)))
    minW, minH = 520, 340
  else
    mainW = math.min(720, math.max(328, math.floor(availW - 8)))
    mainH = math.min(390, math.max(256, math.floor(availH - 8)))
    minW, minH = math.min(328, mainW), math.min(248, mainH)
  end
  local posX = math.clamp(math.floor(leftSafe + (availW - mainW) * 0.5), leftSafe + 2, math.max(leftSafe + 2, math.floor(vp.X - rightSafe - mainW - 2)))
  local posY = math.clamp(math.floor(topSafe + (availH - mainH) * 0.5), topSafe + 2, math.max(topSafe + 2, math.floor(vp.Y - botSafe - mainH - 2)))

  _R[88] = Vector2.new(minW, minH)
  _R[89] = Vector2.new(mainW, mainH)

  local DOCK_W = isDesktop and 66 or 56
  local HEADER_H = 38
  Atlas.UI._dockWidth = DOCK_W
  Atlas.UI._headerHeight = HEADER_H

  mainFrame.Name = "AtlasDeckWindow"
  mainFrame.Active = true
  mainFrame.ClipsDescendants = true
  mainFrame.Image = ""
  mainFrame.ScaleType = Enum.ScaleType.Crop
  mainFrame.Position = UDim2.fromOffset(posX, posY)
  mainFrame.Size = UDim2.fromOffset(mainW, mainH)
  mainFrame.ZIndex = 2
  T.ApplySurface(mainFrame, "window", { Radius = T.Radius.Window })

  -- Optional Custom Background Wallpaper
  local bgImage = Instance.new("ImageLabel")
  bgImage.Name = "BackgroundImage"
  bgImage.BackgroundTransparency = 1
  bgImage.Image = ""
  bgImage.ImageTransparency = 0.25
  bgImage.ScaleType = Enum.ScaleType.Crop
  bgImage.Size = UDim2.fromScale(1, 1)
  bgImage.Visible = false
  bgImage.ZIndex = 1
  T.ApplyCorner(bgImage, T.Radius.Window)
  bgImage.Parent = mainFrame
  Atlas.UI.BackgroundImage = bgImage

  -- Clean Elevation Shadow
  local oldS1 = findChild(Atlas.UI.ScreenGui, "WindowShadow")
  if oldS1 then pcall(function() oldS1:Destroy() end) end
  local oldS2 = findChild(Atlas.UI.ScreenGui, "WindowShadowOuter")
  if oldS2 then pcall(function() oldS2:Destroy() end) end

  local winShadow = Instance.new("Frame")
  winShadow.Name = "WindowShadow"
  winShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
  winShadow.BackgroundTransparency = 0.48
  winShadow.BorderSizePixel = 0
  winShadow.Position = UDim2.fromOffset(posX - 6, posY - 2)
  winShadow.Size = UDim2.fromOffset(mainW + 12, mainH + 12)
  winShadow.Visible = mainFrame.Visible
  winShadow.ZIndex = 1
  T.ApplyCorner(winShadow, 18)
  winShadow.Parent = Atlas.UI.ScreenGui
  Atlas.UI._windowShadow = winShadow

  local function syncWindowShadow()
    if not (winShadow and winShadow.Parent and mainFrame) then return end
    local p, s = mainFrame.Position, mainFrame.Size
    local uis = mainFrame:FindFirstChild("UIScale")
    local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
    winShadow.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset - 6 * sc), p.Y.Scale, math.floor(p.Y.Offset - 2 * sc))
    winShadow.Size = UDim2.new(s.X.Scale, math.floor(s.X.Offset * sc + 12 * sc), s.Y.Scale, math.floor(s.Y.Offset * sc + 12 * sc))
    winShadow.Visible = mainFrame.Visible
    local c1 = findChild(winShadow, nil, "UICorner")
    if c1 then c1.CornerRadius = UDim.new(0, math.floor(18 * sc)) end
  end
  Atlas.UI._syncWindowShadow = syncWindowShadow
  pcall(function()
    mainFrame:GetPropertyChangedSignal("Position"):Connect(syncWindowShadow)
    mainFrame:GetPropertyChangedSignal("Size"):Connect(syncWindowShadow)
    mainFrame:GetPropertyChangedSignal("Visible"):Connect(syncWindowShadow)
  end)

  -- Dedicated OverlayLayer (ZIndex = 180) inside ScreenGui for Floating Pickers & Tooltips
  local oldOverlay = findChild(Atlas.UI.ScreenGui, "AtlasOverlayLayer")
  if oldOverlay then pcall(function() oldOverlay:Destroy() end) end
  local overlayLayer = Instance.new("Frame")
  overlayLayer.Name = "AtlasOverlayLayer"
  overlayLayer.BackgroundTransparency = 1
  overlayLayer.BorderSizePixel = 0
  overlayLayer.Size = UDim2.fromScale(1, 1)
  overlayLayer.ZIndex = 180
  overlayLayer.Parent = Atlas.UI.ScreenGui
  Atlas.UI._overlayLayer = overlayLayer

  -- ==========================================================================
  -- LEFT COMPACT 6-HUB ICON DOCK (Always visible, zero horizontal clipping!)
  -- ==========================================================================
  local leftDock = Instance.new("Frame")
  leftDock.Name = "LeftDock"
  leftDock.BackgroundColor3 = T.BgRail
  leftDock.BackgroundTransparency = 0.02
  leftDock.BorderSizePixel = 0
  leftDock.Position = UDim2.fromOffset(0, 0)
  leftDock.Size = UDim2.new(0, DOCK_W, 1, 0)
  leftDock.ZIndex = 5
  T.BindRole(leftDock, "BackgroundColor3", "BgRail")
  leftDock.Parent = mainFrame
  Atlas.UI._leftDock = leftDock
  Atlas.UI._navRail = leftDock

  local dockRule = Instance.new("Frame")
  dockRule.Name = "DockRule"
  dockRule.BackgroundColor3 = T.BorderSubtle
  dockRule.BackgroundTransparency = 0.15
  dockRule.BorderSizePixel = 0
  dockRule.Position = UDim2.new(1, -1, 0, 0)
  dockRule.Size = UDim2.new(0, 1, 1, 0)
  dockRule.ZIndex = 6
  T.BindRole(dockRule, "BackgroundColor3", "BorderSubtle")
  dockRule.Parent = leftDock

  -- Brand Emblem at Top of Dock (Draggable too!)
  local brandWrap = Instance.new("Frame")
  brandWrap.Name = "BrandHeader"
  brandWrap.BackgroundTransparency = 1
  brandWrap.Size = UDim2.new(1, 0, 0, HEADER_H)
  brandWrap.ZIndex = 6
  brandWrap.Parent = leftDock
  attachHeaderDrag(brandWrap, mainFrame)

  local brandTile = Instance.new("Frame")
  brandTile.Name = "BrandTile"
  brandTile.BackgroundColor3 = T.Accent
  brandTile.BorderSizePixel = 0
  brandTile.AnchorPoint = Vector2.new(0.5, 0.5)
  brandTile.Position = UDim2.fromScale(0.5, 0.5)
  brandTile.Size = UDim2.fromOffset(28, 28)
  brandTile.ZIndex = 7
  T.ApplyCorner(brandTile, 8)
  table.insert(Atlas.UI.Elements.uicolor, { brandTile, T.Accent })
  brandTile.Parent = brandWrap

  local brandIco = Icons.Create(brandTile, "hexagon", 16, T.TextOnAccent, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 8,
  })
  table.insert(Atlas.UI.Elements.uicolor, { brandIco, T.TextOnAccent, role = "onAccent", prop = "ImageColor3" })

  local dockScroll = Instance.new("ScrollingFrame")
  dockScroll.Name = "HubDockScroll"
  dockScroll.Active = true
  dockScroll.BackgroundTransparency = 1
  dockScroll.BorderSizePixel = 0
  dockScroll.Position = UDim2.new(0, 0, 0, HEADER_H + 2)
  dockScroll.Size = UDim2.new(1, -1, 1, -(HEADER_H + 4))
  dockScroll.CanvasSize = UDim2.fromOffset(0, 0)
  dockScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  dockScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  pcall(function() dockScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
  dockScroll.ScrollBarThickness = 0
  dockScroll.ZIndex = 6
  T.ApplyPadding(dockScroll, 3, 5, 6, 5)
  local dockLay = Instance.new("UIListLayout")
  dockLay.FillDirection = Enum.FillDirection.Vertical
  dockLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
  dockLay.SortOrder = Enum.SortOrder.LayoutOrder
  dockLay.Padding = UDim.new(0, 4)
  dockLay.Parent = dockScroll
  dockScroll.Parent = leftDock
  Atlas.UI._navScroll = dockScroll
  _R[87] = dockScroll

  -- ==========================================================================
  -- SINGLE SLIM 38px TOP HEADER (Right of Dock)
  -- ==========================================================================
  local topBar = Instance.new("Frame")
  topBar.Name = "TopBar"
  topBar.BackgroundColor3 = T.BgRail
  topBar.BackgroundTransparency = 0.02
  topBar.BorderSizePixel = 0
  topBar.Position = UDim2.fromOffset(DOCK_W, 0)
  topBar.Size = UDim2.new(1, -DOCK_W, 0, HEADER_H)
  topBar.ZIndex = 5
  T.BindRole(topBar, "BackgroundColor3", "BgRail")
  topBar.Parent = mainFrame
  Atlas.UI._topBar = topBar
  attachHeaderDrag(topBar, mainFrame)

  local topBarRule = Instance.new("Frame")
  topBarRule.Name = "Rule"
  topBarRule.BackgroundColor3 = T.BorderSubtle
  topBarRule.BackgroundTransparency = 0.15
  topBarRule.BorderSizePixel = 0
  topBarRule.Position = UDim2.new(0, 0, 1, -1)
  topBarRule.Size = UDim2.new(1, 0, 0, 1)
  topBarRule.ZIndex = 6
  T.BindRole(topBarRule, "BackgroundColor3", "BorderSubtle")
  topBarRule.Parent = topBar

  -- Brand / Active Hub Title (ExtraBold!)
  local winTitle = Instance.new("TextLabel")
  winTitle.Name = "TitleLabel"
  winTitle.BackgroundTransparency = 1
  T.ApplyFont(winTitle, "Title")
  winTitle.Text = "ATLAS"
  winTitle.TextColor3 = T.TextPrimary
  winTitle.TextSize = T.Sizes.WindowTitle
  winTitle.TextXAlignment = Enum.TextXAlignment.Left
  winTitle.TextTruncate = Enum.TextTruncate.AtEnd
  winTitle.AutomaticSize = Enum.AutomaticSize.X
  winTitle.Position = UDim2.fromOffset(10, 0)
  winTitle.Size = UDim2.fromOffset(0, HEADER_H)
  winTitle.ZIndex = 6
  winTitle.Parent = topBar
  Atlas.UI.TitleLabel = winTitle
  Atlas.UI._winTitle = winTitle

  local customTitlePrefix = "ATLAS"
  Atlas.UI.SetTitle = function(newTitle)
    local clean = (type(newTitle) == "string" and newTitle ~= "") and newTitle or "ATLAS"
    customTitlePrefix = clean
    winTitle.Text = clean
  end

  -- Compact Live Status Pill right next to Title
  local statusPill = Instance.new("Frame")
  statusPill.Name = "StatusPill"
  statusPill.BackgroundColor3 = T.SuccessSoft
  statusPill.BackgroundTransparency = 0.04
  statusPill.BorderSizePixel = 0
  statusPill.AnchorPoint = Vector2.new(0, 0.5)
  statusPill.Position = UDim2.new(0, 82, 0.5, 0)
  statusPill.AutomaticSize = Enum.AutomaticSize.X
  statusPill.Size = UDim2.fromOffset(0, 22)
  statusPill.Visible = (mainW >= 420)
  statusPill.ZIndex = 6
  T.ApplyCorner(statusPill, 999)
  T.ApplyPadding(statusPill, 0, 8, 0, 7)
  local spStroke = T.ApplyStroke(statusPill, T.Success, 1, 0.35)
  statusPill.Parent = topBar
  Atlas.UI._statusPill = statusPill

  local spDot = Instance.new("Frame")
  spDot.Name = "Dot"
  spDot.BackgroundColor3 = T.Success
  spDot.BorderSizePixel = 0
  spDot.AnchorPoint = Vector2.new(0, 0.5)
  spDot.Position = UDim2.new(0, 0, 0.5, 0)
  spDot.Size = UDim2.fromOffset(6, 6)
  spDot.ZIndex = 7
  T.ApplyCorner(spDot, 999)
  spDot.Parent = statusPill

  local spLbl = Instance.new("TextLabel")
  spLbl.Name = "Label"
  spLbl.BackgroundTransparency = 1
  T.ApplyFont(spLbl, "Mono")
  spLbl.Text = "READY"
  spLbl.TextColor3 = T.Success
  spLbl.TextSize = 10
  spLbl.TextTruncate = Enum.TextTruncate.AtEnd
  spLbl.AutomaticSize = Enum.AutomaticSize.X
  spLbl.Position = UDim2.fromOffset(9, 0)
  spLbl.Size = UDim2.fromOffset(0, 22)
  spLbl.ZIndex = 7
  local spMax = Instance.new("UISizeConstraint")
  spMax.MaxSize = Vector2.new(isDesktop and 165 or 118, 22)
  spMax.Parent = spLbl
  spLbl.Parent = statusPill
  Atlas.UI._statusPillLabel = spLbl

  Atlas.UI.SetStatusPill = function(text, fgCol, bgCol)
    if not (statusPill and spLbl) then return end
    local fg = fgCol or T.Success
    local bg = bgCol or T.SuccessSoft
    spLbl.Text = tostring(text or "READY")
    spLbl.TextColor3 = fg
    spDot.BackgroundColor3 = fg
    statusPill.BackgroundColor3 = bg
    if spStroke then spStroke.Color = fg end
    if Atlas.UI._mobileStatusDot then
      Atlas.UI._mobileStatusDot.BackgroundColor3 = fg
    end
  end

  Atlas.UI.SetHubBanner = function(hubName)
    if not winTitle then return end
    local prefix = (customTitlePrefix and customTitlePrefix ~= "" and customTitlePrefix ~= "Atlas" and customTitlePrefix ~= "ATLAS")
      and customTitlePrefix or nil
    winTitle.Text = prefix and (prefix .. " / " .. string.upper(tostring(hubName or ""))) or string.upper(tostring(hubName or "ATLAS"))
    if statusPill then
      local titleW = math.max(58, (winTitle.TextBounds and winTitle.TextBounds.X or (#winTitle.Text * 9)) + 16)
      statusPill.Position = UDim2.new(0, math.min(titleW, 138), 0.5, 0)
    end
  end

  -- Compact Global Search Input in Top Header
  local searchBox = Instance.new("Frame")
  searchBox.Name = "SearchBox"
  searchBox.AnchorPoint = Vector2.new(1, 0.5)
  searchBox.Position = UDim2.new(1, -104, 0.5, 0)
  searchBox.Size = UDim2.fromOffset(isDesktop and 180 or 126, 26)
  searchBox.Visible = (mainW >= 470)
  searchBox.ZIndex = 6
  T.ApplySurface(searchBox, "input", { Radius = 7 })
  searchBox.Parent = topBar
  Atlas.UI._searchBox = searchBox

  Icons.Create(searchBox, "search", 12, T.TextMuted, {
    Name = "SearchIcon",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 7, 0.5, 0),
    ZIndex = 7,
  })

  local searchInput = Instance.new("TextBox")
  searchInput.Name = "SearchInput"
  searchInput.BackgroundTransparency = 1
  searchInput.BorderSizePixel = 0
  searchInput.ClearTextOnFocus = false
  T.ApplyFont(searchInput, "Body")
  searchInput.Text = ""
  searchInput.PlaceholderText = isDesktop and "Search settings..." or "Search..."
  searchInput.PlaceholderColor3 = T.TextMuted
  searchInput.TextColor3 = T.TextPrimary
  searchInput.TextSize = 11
  searchInput.TextXAlignment = Enum.TextXAlignment.Left
  searchInput.TextTruncate = Enum.TextTruncate.AtEnd
  searchInput.Position = UDim2.fromOffset(24, 0)
  searchInput.Size = UDim2.new(1, -44, 1, 0)
  searchInput.ZIndex = 7
  searchInput.Parent = searchBox
  Atlas.UI._searchInput = searchInput

  local clearSearchBtn = Instance.new("TextButton")
  clearSearchBtn.Name = "ClearSearch"
  clearSearchBtn.AutoButtonColor = false
  clearSearchBtn.BackgroundTransparency = 1
  clearSearchBtn.Text = ""
  clearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
  clearSearchBtn.Position = UDim2.new(1, -3, 0.5, 0)
  clearSearchBtn.Size = UDim2.fromOffset(20, 20)
  clearSearchBtn.Visible = false
  clearSearchBtn.ZIndex = 8
  Icons.Create(clearSearchBtn, "close", 10, T.TextMuted, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 9,
  })
  clearSearchBtn.Parent = searchBox
  Atlas.UI._clearSearchBtn = clearSearchBtn

  -- Header Right Action Buttons: Console, Minimize, Hide
  local consoleBtn, consoleBtnIco = makeHeaderIconBtn(topBar, "ConsoleToggleBtn", "terminal", -70, 7, function()
    local nextVis = not consoleFrame.Visible
    consoleFrame.Visible = nextVis
    if Atlas.Config and Atlas.Config.misc then Atlas.Config.misc.console = nextVis end
    local dbgCon = Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console
    if dbgCon and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, dbgCon, nextVis, true)
    end
    if Atlas.UI._syncConsoleButton then pcall(Atlas.UI._syncConsoleButton) end
  end)
  local consoleBtnStroke = findChild(consoleBtn, nil, "UIStroke")
  Atlas.UI._syncConsoleButton = function()
    local on = consoleFrame.Visible == true
    consoleBtn.BackgroundColor3 = on and T.Accent or T.BgSurface
    consoleBtnIco.ImageColor3 = on and T.TextOnAccent or T.TextSecondary
    if consoleBtnStroke then
      consoleBtnStroke.Color = on and T.Accent or T.Border
    end
  end

  local minBtn, minIco = makeHeaderIconBtn(topBar, "MinimizeBtn", "minus", -39, 7)
  Atlas.UI._minimizeBtn = minBtn
  Atlas.UI._minimizeIcon = minIco
  Atlas.UI._isMinimized = false

  local function toggleMenuVisibility()
    if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then return end
    local nextVis = not Atlas.UI.MainFrame.Visible
    Atlas.UI.MainFrame.Visible = nextVis
    if not nextVis and Atlas.UI._closeActivePopover then
      pcall(Atlas.UI._closeActivePopover)
    end
    if nextVis and type(Atlas.UI.MainFrame) == "userdata" then
      pcall(function()
        local targetSc = (type(Atlas.UI._userScale) == "number" and Atlas.UI._userScale >= 0.8 and Atlas.UI._userScale <= 2) and Atlas.UI._userScale or 1
        local sc = Atlas.UI.MainFrame:FindFirstChild("UIScale")
        if not sc then
          sc = Instance.new("UIScale")
          sc.Parent = Atlas.UI.MainFrame
          sc:GetPropertyChangedSignal("Scale"):Connect(syncWindowShadow)
        end
        sc.Scale = targetSc * 0.96
        T.Tween(sc, SMOOTH_TWEEN, { Scale = targetSc })
      end)
    end
    syncWindowShadow()
  end
  Atlas.UI.ToggleMenu = toggleMenuVisibility

  makeHeaderIconBtn(topBar, "CloseBtn", "close", -8, 7, toggleMenuVisibility)

  -- ==========================================================================
  -- CONTENT HOST (Right of LeftDock, directly under 38px TopBar!)
  -- ==========================================================================
  local contentHost = Instance.new("Frame")
  contentHost.Name = "ContentHost"
  contentHost.BackgroundTransparency = 1
  contentHost.BorderSizePixel = 0
  contentHost.ClipsDescendants = true
  contentHost.Position = UDim2.new(0, DOCK_W + 7, 0, HEADER_H + 5)
  contentHost.Size = UDim2.new(1, -(DOCK_W + 14), 1, -(HEADER_H + 10))
  contentHost.ZIndex = 3
  contentHost.Parent = mainFrame
  Atlas.UI._contentHost = contentHost

  -- --------------------------------------------------------------------------
  -- 6. Chunky Draggable Mobile Toggle Capsule & Hotkey Listener
  -- --------------------------------------------------------------------------
  do
    local oldMob = findChild(Atlas.UI.ScreenGui, "AtlasMobileToggle")
    if oldMob then pcall(function() oldMob:Destroy() end) end

    local mobBtn = Instance.new("TextButton")
    mobBtn.Name = "AtlasMobileToggle"
    mobBtn.AutoButtonColor = false
    mobBtn.Text = ""
    mobBtn.AnchorPoint = Vector2.new(0, 0)
    mobBtn.Position = UDim2.fromOffset(leftSafe + 4, math.max(52, topSafe + 10))
    mobBtn.Size = UDim2.fromOffset(46, 46)
    mobBtn.ZIndex = 120
    mobBtn.Visible = (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.mobiletoggle == true) or (not isDesktop)
    T.ApplySurface(mobBtn, "window", { Radius = 14 })
    local mRim = T.ApplyStroke(mobBtn, T.Accent, 2, 0.10)
    table.insert(Atlas.UI.Elements.uicolor, { mRim, T.Accent, role = "stroke" })
    mobBtn.Parent = Atlas.UI.ScreenGui
    Atlas.UI.MobileToggleButton = mobBtn

    local mIco = Icons.Create(mobBtn, "hexagon", 22, T.Accent, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 122,
    })
    table.insert(Atlas.UI.Elements.uicolor, { mIco, T.Accent, prop = "ImageColor3" })

    local mDot = Instance.new("Frame")
    mDot.Name = "LiveDot"
    mDot.BackgroundColor3 = T.Success
    mDot.BorderSizePixel = 0
    mDot.Position = UDim2.new(1, -11, 0, 5)
    mDot.Size = UDim2.fromOffset(7, 7)
    mDot.ZIndex = 123
    T.ApplyCorner(mDot, 999)
    mDot.Parent = mobBtn
    Atlas.UI._mobileStatusDot = mDot

    local mStartPos, mStartBtn, mDragged, lastFire = nil, nil, false, 0
    T.BindDrag(mobBtn, nil, {
      onStart = function(pos)
        mStartPos = pos
        mStartBtn = mobBtn.Position
        mDragged = false
      end,
      onMove = function(pos)
        if not mStartPos or not mStartBtn or not pos then return end
        local d = pos - mStartPos
        if d.Magnitude > 8 then mDragged = true end
        if mDragged then
          local cvp = getViewportSize()
          local tsI, rsI, bsI, lsI = getSafeInsets()
          local nx = math.clamp(mStartBtn.X.Offset + d.X, lsI + 2, math.max(lsI + 2, cvp.X - rsI - 50))
          local ny = math.clamp(mStartBtn.Y.Offset + d.Y, tsI + 4, math.max(tsI + 20, cvp.Y - bsI - 50))
          mobBtn.Position = UDim2.fromOffset(nx, ny)
        end
      end,
      onEnd = function()
        if not mDragged then
          local now = os.clock()
          if (now - lastFire) >= 0.18 then
            lastFire = now
            toggleMenuVisibility()
          end
        end
        mStartPos = nil
        mDragged = false
      end,
    })
  end

  if Atlas.Services and Atlas.Services.UserInputService and Atlas.Services.UserInputService.InputBegan then
    local keyConn = Atlas.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
      if gameProcessed or not input then return end
      if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then return end
      if Atlas.State and Atlas.State.CapturingMenuKey then return end
      local keyName = Atlas.Config.vars and Atlas.Config.vars.menukey
      if type(keyName) ~= "string" or keyName == "" then keyName = "RightControl" end
      local okKc, targetKc = pcall(function() return Enum.KeyCode[keyName] end)
      if okKc and targetKc and input.KeyCode == targetKc then
        toggleMenuVisibility()
      end
    end)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
      Atlas.ConnectionManager:Add("menukey_toggle", keyConn)
    end
  end

  refreshLiveStatusBanner()
end
