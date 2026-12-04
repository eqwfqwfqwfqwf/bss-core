-- ============================================================================
-- Atlas BSS :: ui/console.lua
-- Obsidian Honey Studio Design System (Theme, Icons, Builders, Window Shell,
-- Nav Rail, Templates, Studio Console, Mobile Hex Toggle & Menu Toggle Keybind)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  -- --------------------------------------------------------------------------
  -- Safe Helpers (Zero Auto-Vivifying FindFirstChild Side Effects)
  -- --------------------------------------------------------------------------
  local function resolveFont(name, fallbackName)
    local ok, f = pcall(function() return Enum.Font[name] end)
    if ok and f ~= nil then
      return f
    end
    local ok2, f2 = pcall(function() return Enum.Font[fallbackName or "Gotham"] end)
    if ok2 and f2 ~= nil then
      return f2
    end
    return Enum.Font.Gotham
  end

  local function findDirectChild(parent, name, className)
    if not parent then return nil end
    local ok, children = pcall(function() return parent:GetChildren() end)
    if not ok or type(children) ~= "table" then return nil end
    for _, ch in ipairs(children) do
      if (not name or ch.Name == name) and (not className or ch.ClassName == className) then
        return ch
      end
    end
    return nil
  end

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

  -- --------------------------------------------------------------------------
  -- 1. Obsidian Honey Studio Design System (Atlas.UI.Theme)
  -- --------------------------------------------------------------------------
  local T = Atlas.UI.Theme or {}
  Atlas.UI.Theme = T
  T.FindChild = findDirectChild

  -- Canonical flat palette tokens (exposed directly on Atlas.UI.Theme)
  T.BgBase        = Color3.fromRGB(12, 14, 20)
  T.BgRail        = Color3.fromRGB(15, 18, 26)
  T.BgCard        = Color3.fromRGB(19, 22, 32)
  T.BgSurface     = Color3.fromRGB(26, 31, 46)
  T.BgHover       = Color3.fromRGB(32, 39, 58)
  T.BgInput       = Color3.fromRGB(11, 13, 19)
  T.Border        = Color3.fromRGB(38, 45, 66)
  T.BorderActive  = Color3.fromRGB(245, 166, 35)
  T.Accent        = Color3.fromRGB(245, 166, 35)
  T.AccentSoft    = Color3.fromRGB(255, 184, 77)
  T.AccentDark    = Color3.fromRGB(186, 122, 22)
  T.AccentDim     = Color3.fromRGB(48, 36, 18)
  T.Cyan          = Color3.fromRGB(56, 189, 248)
  T.Success       = Color3.fromRGB(52, 211, 153)
  T.SuccessSoft   = Color3.fromRGB(18, 48, 40)
  T.Danger        = Color3.fromRGB(251, 113, 133)
  T.DangerSoft    = Color3.fromRGB(54, 22, 30)
  T.Warning       = Color3.fromRGB(251, 191, 36)
  T.WarningSoft   = Color3.fromRGB(52, 40, 18)
  T.InfoSoft      = Color3.fromRGB(18, 38, 56)
  T.TextPrimary   = Color3.fromRGB(243, 245, 249)
  T.TextSecondary = Color3.fromRGB(139, 149, 167)
  T.TextMuted     = Color3.fromRGB(92, 102, 122)
  T.TextOnAccent  = Color3.fromRGB(14, 16, 22)

  -- Structured Colors table (Audit19 B2 + tab-builder parity)
  T.Colors = {
    WindowBg      = T.BgBase,
    TopBarBg      = Color3.fromRGB(14, 17, 25),
    SidebarBg     = T.BgRail,
    CardBg        = T.BgCard,
    CardBgAlt     = Color3.fromRGB(23, 27, 40),
    SurfaceBg     = T.BgSurface,
    InputBg       = T.BgInput,
    HoverBg       = T.BgHover,
    ActiveRowBg   = Color3.fromRGB(30, 36, 52),
    OverlayBg     = Color3.fromRGB(6, 8, 12),
    Border        = T.Border,
    BorderSubtle  = Color3.fromRGB(28, 34, 50),
    BorderFocus   = T.BorderActive,
    BorderActive  = T.BorderActive,
    Accent        = T.Accent,
    AccentBright  = T.AccentSoft,
    AccentDark    = T.AccentDark,
    AccentSoft    = T.AccentDim,
    AccentText    = T.TextOnAccent,
    Cyan          = T.Cyan,
    Info          = T.Cyan,
    InfoSoft      = T.InfoSoft,
    Success       = T.Success,
    Emerald       = T.Success,
    SuccessSoft   = T.SuccessSoft,
    Danger        = T.Danger,
    DangerSoft    = T.DangerSoft,
    Warning       = T.Warning,
    WarningSoft   = T.WarningSoft,
    TextPrimary   = T.TextPrimary,
    TextSecondary = T.TextSecondary,
    TextMuted     = T.TextMuted,
  }

  T.Fonts = {
    Title    = resolveFont("GothamBold", "Gotham"),
    Heading  = resolveFont("GothamBold", "Gotham"),
    SemiBold = resolveFont("GothamSemibold", "GothamBold"),
    Medium   = resolveFont("GothamMedium", "Gotham"),
    Body     = resolveFont("Gotham", "SourceSans"),
    Mono     = resolveFont("RobotoMono", "Code"),
  }

  T.Sizes = {
    WindowTitle   = 14,
    SectionHeader = 12,
    CardHeader    = 11,
    Label         = 12,
    SubLabel      = 11,
    Badge         = 10,
    Tiny          = 10,
    NavItem       = 12,
    ConsoleLine   = 12,
  }

  T.Radius = {
    Window  = 14,
    Section = 10,
    Card    = 10,
    Control = 8,
    Small   = 6,
    Pill    = UDim.new(1, 0),
  }

  -- Smooth Tween helper: animates on real Roblox userdata Instances, snaps cleanly on offline mock tables
  T.Tween = function(inst, tweenInfo, props)
    if not inst or type(props) ~= "table" then
      return nil
    end
    if type(inst) == "userdata" and Atlas.Services and Atlas.Services.TweenService then
      local ok, tw = pcall(function()
        local t = Atlas.Services.TweenService:Create(inst, tweenInfo, props)
        t:Play()
        return t
      end)
      if ok then
        return tw
      end
    end
    for k, v in pairs(props) do
      pcall(function() inst[k] = v end)
    end
    return nil
  end

  T.ApplyCorner = function(inst, radius)
    if not inst then return nil end
    local c = findDirectChild(inst, nil, "UICorner") or Instance.new("UICorner")
    local isUDim = (type(typeof) == "function" and typeof(radius) == "UDim")
      or (type(radius) == "table" and radius.Scale ~= nil)
    if isUDim then
      c.CornerRadius = radius
    else
      c.CornerRadius = UDim.new(0, tonumber(radius) or T.Radius.Control)
    end
    c.Parent = inst
    return c
  end

  T.CreateDragDetector = function(parent, isLine, useDefaultStyle)
    if not parent then return nil end
    local existing = findDirectChild(parent, nil, "UIDragDetector")
    if existing then return existing end
    local ok, drag = pcall(Instance.new, "UIDragDetector")
    if not ok or not drag then
      return nil
    end
    if not useDefaultStyle then
      pcall(function() drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset end)
    end
    if isLine then
      pcall(function() drag.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine end)
    end
    local okP = pcall(function() drag.Parent = parent end)
    if not okP then
      pcall(function() drag:Destroy() end)
      return nil
    end
    return drag
  end

  T.BindDrag = function(handle, drag, cbs)
    if not handle or type(cbs) ~= "table" then return end
    if drag then
      if type(cbs.onStart) == "function" then
        pcall(function() drag.DragStart:Connect(cbs.onStart) end)
      end
      if type(cbs.onMove) == "function" then
        pcall(function() drag.DragContinue:Connect(cbs.onMove) end)
      end
      if type(cbs.onEnd) == "function" then
        pcall(function() drag.DragEnd:Connect(cbs.onEnd) end)
      end
      return
    end
    -- Graceful UserInputService fallback when UIDragDetector is unavailable
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if not uis then return end
    local dragging = false
    local activeInput = nil
    pcall(function()
      handle.InputBegan:Connect(function(inp)
        if not inp then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
          dragging = true
          activeInput = inp
          local p = Vector2.new(inp.Position.X, inp.Position.Y)
          if type(cbs.onStart) == "function" then cbs.onStart(p) end
        end
      end)
      local c1 = uis.InputChanged:Connect(function(inp)
        if not dragging or not inp then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
          local p = Vector2.new(inp.Position.X, inp.Position.Y)
          if type(cbs.onMove) == "function" then cbs.onMove(p) end
        end
      end)
      local c2 = uis.InputEnded:Connect(function(inp)
        if not dragging or not inp then return end
        local ut = inp.UserInputType
        if inp == activeInput or ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
          dragging = false
          activeInput = nil
          local p = Vector2.new(inp.Position.X, inp.Position.Y)
          if type(cbs.onEnd) == "function" then cbs.onEnd(p) end
        end
      end)
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Add and Atlas.State then
        Atlas.State.SyncCounter = (Atlas.State.SyncCounter or 0) + 1
        Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, c1)
        Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
        Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, c2)
      end
    end)
  end

  T.ApplyStroke = function(inst, color, thickness, transparency)
    if not inst then return nil end
    local s = findDirectChild(inst, nil, "UIStroke") or Instance.new("UIStroke")
    s.Color = color or T.Border
    s.Thickness = tonumber(thickness) or 1
    s.Transparency = (transparency ~= nil) and transparency or 0.2
    pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    s.Parent = inst
    return s
  end

  T.ApplyGradient = function(inst, topColor, bottomColor, rotation)
    if not inst then return nil end
    local g = findDirectChild(inst, nil, "UIGradient") or Instance.new("UIGradient")
    g.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, topColor or T.Colors.CardBgAlt),
      ColorSequenceKeypoint.new(1, bottomColor or T.BgCard),
    })
    g.Rotation = tonumber(rotation) or 90
    g.Parent = inst
    return g
  end

  T.ApplyCardStyle = function(frame, opts)
    if not frame then return frame end
    opts = opts or {}
    frame.BackgroundColor3 = opts.Bg or T.BgCard
    frame.BorderSizePixel = 0
    T.ApplyCorner(frame, opts.Radius or T.Radius.Card)
    T.ApplyStroke(frame, opts.Border or T.Border, opts.StrokeThickness or 1, opts.StrokeTransparency or 0.22)
    if opts.Gradient then
      T.ApplyGradient(frame, opts.GradientTop or T.Colors.CardBgAlt, opts.GradientBottom or (opts.Bg or T.BgCard), opts.GradientRotation or 90)
    end
    if opts.Padding then
      local p = tonumber(opts.Padding) or 8
      local pad = findDirectChild(frame, nil, "UIPadding") or Instance.new("UIPadding")
      pad.PaddingTop = UDim.new(0, p)
      pad.PaddingBottom = UDim.new(0, p)
      pad.PaddingLeft = UDim.new(0, p)
      pad.PaddingRight = UDim.new(0, p)
      pad.Parent = frame
    end
    if opts.LayoutPadding ~= nil then
      local lay = findDirectChild(frame, nil, "UIListLayout") or Instance.new("UIListLayout")
      lay.SortOrder = Enum.SortOrder.LayoutOrder
      lay.Padding = UDim.new(0, tonumber(opts.LayoutPadding) or 4)
      lay.Parent = frame
    end
    return frame
  end

  local BADGE_VARIANTS = {
    gold    = function() return T.AccentDim, T.Accent, T.Accent end,
    accent  = function() return T.AccentDim, T.Accent, T.Accent end,
    success = function() return T.SuccessSoft, T.Success, T.Success end,
    danger  = function() return T.DangerSoft, T.Danger, T.Danger end,
    info    = function() return T.InfoSoft, T.Cyan, T.Cyan end,
    warning = function() return T.WarningSoft, T.Warning, T.Warning end,
    neutral = function() return T.BgSurface, T.TextSecondary, T.Border end,
  }

  T.CreateBadge = function(parent, text, variantOrBg, textColor, width)
    local bg, fg, strokeCol = T.BgSurface, T.TextSecondary, T.Border
    if type(variantOrBg) == "string" and BADGE_VARIANTS[string.lower(variantOrBg)] then
      bg, fg, strokeCol = BADGE_VARIANTS[string.lower(variantOrBg)]()
    elseif variantOrBg ~= nil then
      bg = variantOrBg
      fg = textColor or T.TextPrimary
      strokeCol = bg
    end
    if textColor then fg = textColor end
    local w = tonumber(width) or 84
    local b = Instance.new("TextLabel")
    b.Name = "Badge"
    b.BackgroundColor3 = bg
    b.BorderSizePixel = 0
    b.Font = T.Fonts.Heading
    b.Text = tostring(text or "")
    b.TextColor3 = fg
    b.TextSize = T.Sizes.Badge
    b.TextXAlignment = Enum.TextXAlignment.Center
    b.Position = UDim2.new(1, -w, 0, 0)
    b.Size = UDim2.fromOffset(w, 18)
    T.ApplyCorner(b, 6)
    T.ApplyStroke(b, strokeCol, 1, 0.55)
    if parent then b.Parent = parent end
    return b
  end

  T.CreateProgressBar = function(parent, opts)
    opts = opts or {}
    local h = tonumber(opts.Height) or 6
    local track = Instance.new("Frame")
    track.Name = opts.Name or "ProgressTrack"
    track.BackgroundColor3 = opts.TrackColor or T.BgInput
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.LayoutOrder = opts.Order or 0
    track.Size = UDim2.new(1, 0, 0, h)
    T.ApplyCorner(track, math.max(3, math.floor(h / 2)))
    if parent then track.Parent = parent end

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.BackgroundColor3 = opts.Color or T.Accent
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    T.ApplyCorner(fill, math.max(3, math.floor(h / 2)))
    fill.Parent = track
    return track, fill
  end

  T.CreateText = function(parent, opts)
    opts = opts or {}
    local lbl = Instance.new("TextLabel")
    lbl.Name = opts.Name or "Text"
    lbl.BackgroundTransparency = 1
    lbl.BorderSizePixel = 0
    lbl.LayoutOrder = opts.Order or 0
    lbl.Size = UDim2.new(1, 0, 0, tonumber(opts.Height) or 16)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.Font = opts.Font or T.Fonts.Medium
    lbl.TextSize = tonumber(opts.Size) or T.Sizes.Label
    lbl.TextColor3 = opts.Color or T.TextPrimary
    lbl.TextXAlignment = opts.Align or Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.TextWrapped = (opts.Wrapped ~= false)
    lbl.RichText = (opts.RichText == true)
    lbl.Text = tostring(opts.Text or "")
    if parent then lbl.Parent = parent end
    return lbl
  end

  T.CreateStatCard = function(parent, opts)
    opts = opts or {}
    local card = Instance.new("Frame")
    card.Name = opts.Name or "StatCard"
    card.LayoutOrder = opts.Order or 0
    card.Size = UDim2.new(1, 0, 0, tonumber(opts.Height) or 60)
    card.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyCardStyle(card, {
      Bg = opts.Bg or T.BgCard,
      Border = opts.Border or T.Border,
      Radius = T.Radius.Card,
      Padding = 10,
      LayoutPadding = 5,
    })
    if parent then card.Parent = parent end

    local hdr = Instance.new("Frame")
    hdr.Name = "HeaderRow"
    hdr.BackgroundTransparency = 1
    hdr.BorderSizePixel = 0
    hdr.LayoutOrder = 1
    hdr.Size = UDim2.new(1, 0, 0, 18)
    hdr.Parent = card

    local ico = Instance.new("ImageLabel")
    ico.Name = "Icon"
    ico.BackgroundTransparency = 1
    ico.Image = tostring(opts.Icon or "")
    ico.ImageColor3 = opts.IconTint or T.Accent
    ico.Position = UDim2.fromOffset(0, 2)
    ico.Size = UDim2.fromOffset(14, 14)
    ico.Parent = hdr

    local title = Instance.new("TextLabel")
    title.Name = "HeaderTitle"
    title.BackgroundTransparency = 1
    title.Font = T.Fonts.Heading
    title.Text = tostring(opts.Title or "")
    title.TextColor3 = T.TextSecondary
    title.TextSize = T.Sizes.Tiny
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Position = UDim2.fromOffset(20, 0)
    title.Size = UDim2.new(1, -(opts.BadgeText and ((opts.BadgeWidth or 84) + 26) or 24), 1, 0)
    title.Parent = hdr

    local badge = nil
    if opts.BadgeText then
      badge = T.CreateBadge(hdr, opts.BadgeText, opts.BadgeVariant or "neutral", nil, opts.BadgeWidth)
    end
    return card, hdr, ico, badge
  end

  local function deriveAccentShades(col)
    local h, s, v = col:ToHSV()
    local soft = Color3.fromHSV(h, math.max(0, s * 0.78), math.min(1, v * 1.12))
    local dark = Color3.fromHSV(h, math.min(1, s * 1.05), math.max(0.18, v * 0.72))
    local dim = Color3.fromHSV(h, math.min(1, s * 0.75), math.max(0.12, math.min(0.24, v * 0.22)))
    return soft, dark, dim
  end

  T.SetAccentColor = function(newColor)
    local col = newColor or Color3.fromRGB(245, 166, 35)
    local soft, dark, dim = deriveAccentShades(col)
    T.Accent = col
    T.AccentSoft = soft
    T.AccentDark = dark
    T.AccentDim = dim
    T.BorderActive = col
    T.Colors.Accent = col
    T.Colors.AccentBright = soft
    T.Colors.AccentDark = dark
    T.Colors.AccentSoft = dim
    T.Colors.BorderFocus = col
    T.Colors.BorderActive = col
    _R[81] = col

    local uiColorList = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor
    if type(uiColorList) == "table" then
      for _, entry in ipairs(uiColorList) do
        if type(entry) == "table" and entry[1] then
          local inst = entry[1]
          local role = entry.role
          local prop = entry.prop
          if role == "dim" then
            pcall(function() inst[prop or "BackgroundColor3"] = dim end)
          elseif role == "soft" then
            pcall(function() inst[prop or "TextColor3"] = soft end)
          elseif role == "stroke" then
            pcall(function() inst.Color = col end)
          elseif prop then
            pcall(function() inst[prop] = col end)
          elseif not entry[3] then
            local isToggleOff = (entry.toggleObj and not entry.toggleObj.Toggled)
            if not isToggleOff then
              pcall(function() inst.BackgroundColor3 = col end)
            end
          end
        end
      end
    end
  end

  _R[81] = T.Accent

  -- --------------------------------------------------------------------------
  -- 2. Verified BSS & Lucide Icon Registry (Atlas.UI.Icons + _R[84..86])
  -- --------------------------------------------------------------------------
  local fieldIcons = {
    ["Dandelion Field"]    = "rbxassetid://2908769047",
    ["Sunflower Field"]    = "rbxassetid://2908769405",
    ["Mushroom Field"]     = "rbxassetid://2908769124",
    ["Clover Field"]       = "rbxassetid://2908768973",
    ["Blue Flower Field"]  = "rbxassetid://2908768899",
    ["Bamboo Field"]       = "rbxassetid://2908768829",
    ["Spider Field"]       = "rbxassetid://2908769301",
    ["Strawberry Field"]   = "rbxassetid://2908769330",
    ["Pineapple Patch"]    = "rbxassetid://2908769153",
    ["Stump Field"]        = "rbxassetid://2908769372",
    ["Cactus Field"]       = "rbxassetid://2908768937",
    ["Pumpkin Patch"]      = "rbxassetid://2908769220",
    ["Pine Tree Forest"]   = "rbxassetid://2908769190",
    ["Rose Field"]         = "rbxassetid://2908818982",
    ["Mountain Top Field"] = "rbxassetid://2908769086",
    ["Coconut Field"]      = "rbxassetid://2908769010",
    ["Pepper Patch"]       = "http://www.roblox.com/asset/?id=3835712489",
    None                   = "rbxassetid://10747384394",
  }

  local planterIcons = {
    ["Paper Planter"]        = "rbxassetid://8310368347",
    ["Ticket Planter"]       = "rbxassetid://8346910600",
    ["Sticker Planter"]      = "rbxassetid://15742519363",
    ["Festive Planter"]      = "rbxassetid://8310370747",
    ["Plastic Planter"]      = "rbxassetid://8284642158",
    ["Candy Planter"]        = "rbxassetid://8284643507",
    ["Red Clay Planter"]     = "rbxassetid://8284644329",
    ["Blue Clay Planter"]    = "rbxassetid://8284645953",
    ["Tacky Planter"]        = "rbxassetid://8284648621",
    ["Pesticide Planter"]    = "rbxassetid://8284650236",
    ["Petal Planter"]        = "rbxassetid://8284657454",
    ["Heat-Treated Planter"] = "rbxassetid://8284652694",
    ["Hydroponic Planter"]   = "rbxassetid://8284655951",
    ["The Planter Of Plenty"]= "rbxassetid://8310373847",
    None                     = "rbxassetid://10747384394",
  }

  local driveIcons = {
    Blue     = "rbxassetid://11782096305",
    Red      = "rbxassetid://11782094454",
    White    = "rbxassetid://11782092199",
    Glitched = "rbxassetid://11782097887",
  }

  _R[84] = fieldIcons
  _R[85] = planterIcons
  _R[86] = driveIcons

  local Icons = {
    Ids = {
      home        = "rbxassetid://10723415903",
      progression = "rbxassetid://10747363465",
      farming     = "rbxassetid://10723407389",
      combat      = "rbxassetid://10734975692",
      quests      = "rbxassetid://10709781824",
      planters    = "rbxassetid://10747362748",
      toys        = "rbxassetid://10747361919",
      rbc         = "rbxassetid://113324128574355",
      webhook     = "rbxassetid://10723426722",
      config      = "rbxassetid://10734950309",
      debug       = "rbxassetid://10709782845",
      trophy      = "rbxassetid://10747363809",
      activity    = "rbxassetid://10709752035",
      target      = "rbxassetid://10734977012",
      hexagon     = "rbxassetid://10723407092",
      coins       = "rbxassetid://10709811110",
      layers      = "rbxassetid://10723424505",
      gauge       = "rbxassetid://10723395708",
      info        = "rbxassetid://10723415903",
      subitem     = "rbxassetid://10709812485",
      none        = "rbxassetid://10747384394",
      logo        = "rbxassetid://120901539385431",
      check       = "rbxassetid://11478378840",
      Fields      = fieldIcons,
      Planters    = planterIcons,
      Drives      = driveIcons,
    },
  }

  Icons.Get = function(key, fallback)
    if type(key) ~= "string" then
      return fallback or ""
    end
    if string.find(key, "://", 1, true) then
      return key
    end
    local lower = string.lower(key)
    local found = Icons.Ids[lower] or Icons.Ids[key]
    if type(found) == "string" then
      return found
    end
    return fallback or ""
  end

  Icons.Create = function(parent, keyOrUrl, size, color, opts)
    opts = opts or {}
    local px = tonumber(size) or 16
    local url = Icons.Get(keyOrUrl, "")
    if opts.Badge then
      local pad = tonumber(opts.BadgePadding) or 6
      local tile = Instance.new("Frame")
      tile.Name = opts.Name or "IconTile"
      tile.BackgroundColor3 = opts.BadgeBg or T.AccentDim
      tile.BorderSizePixel = 0
      tile.Size = UDim2.fromOffset(px + pad * 2, px + pad * 2)
      T.ApplyCorner(tile, opts.Radius or 6)
      T.ApplyStroke(tile, opts.BadgeBorder or (color or T.Accent), 1, 0.5)
      local img = Instance.new("ImageLabel")
      img.Name = "Icon"
      img.BackgroundTransparency = 1
      img.Image = url
      img.ImageColor3 = color or T.Accent
      img.AnchorPoint = Vector2.new(0.5, 0.5)
      img.Position = UDim2.fromScale(0.5, 0.5)
      img.Size = UDim2.fromOffset(px, px)
      img.Parent = tile
      if parent then tile.Parent = parent end
      return tile, img
    end
    local img = Instance.new("ImageLabel")
    img.Name = opts.Name or "Icon"
    img.BackgroundTransparency = 1
    img.Image = url
    img.ImageColor3 = color or T.TextSecondary
    img.Size = UDim2.fromOffset(px, px)
    if opts.Position then img.Position = opts.Position end
    if parent then img.Parent = parent end
    return img
  end

  Icons.CreateGlyphBadge = function(parent, glyph, size, bgColor, textColor)
    local px = tonumber(size) or 22
    local tile = Instance.new("TextLabel")
    tile.Name = "GlyphBadge"
    tile.BackgroundColor3 = bgColor or T.AccentDim
    tile.BorderSizePixel = 0
    tile.Font = T.Fonts.Heading
    tile.Text = tostring(glyph or "⬡")
    tile.TextColor3 = textColor or T.Accent
    tile.TextSize = math.max(10, math.floor(px * 0.58))
    tile.TextXAlignment = Enum.TextXAlignment.Center
    tile.TextYAlignment = Enum.TextYAlignment.Center
    tile.Size = UDim2.fromOffset(px, px)
    T.ApplyCorner(tile, math.max(4, math.floor(px * 0.28)))
    T.ApplyStroke(tile, textColor or T.Accent, 1, 0.55)
    if parent then tile.Parent = parent end
    return tile
  end

  Atlas.UI.Icons = Icons

  -- --------------------------------------------------------------------------
  -- 3. Direct Instance Builders (Zero Shallow-Clone Dependency) + Templates
  -- --------------------------------------------------------------------------
  local Build = {}
  Atlas.UI._build = Build

  function Build.Bar()
    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.BackgroundColor3 = T.Colors.TopBarBg
    bar.BorderSizePixel = 0
    bar.Size = UDim2.new(1, 0, 0, 40)
    bar.ZIndex = 4

    local dot = Instance.new("Frame")
    dot.Name = "AccentDot"
    dot.BackgroundColor3 = T.Accent
    dot.BorderSizePixel = 0
    dot.Position = UDim2.fromOffset(14, 16)
    dot.Size = UDim2.fromOffset(8, 8)
    dot.ZIndex = 5
    T.ApplyCorner(dot, 4)
    dot.Parent = bar

    local lbl = Instance.new("TextLabel")
    lbl.Name = "TextLabel"
    lbl.BackgroundTransparency = 1
    lbl.Font = T.Fonts.Heading
    lbl.TextColor3 = T.TextPrimary
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(30, 0)
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.ZIndex = 5
    lbl.Parent = bar

    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Name = "CollapseBtn"
    collapseBtn.AutoButtonColor = false
    collapseBtn.BackgroundTransparency = 1
    collapseBtn.BorderSizePixel = 0
    collapseBtn.Font = T.Fonts.Heading
    collapseBtn.Text = "›"
    collapseBtn.TextColor3 = T.TextSecondary
    collapseBtn.TextSize = 16
    collapseBtn.Rotation = 90
    collapseBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    collapseBtn.Position = UDim2.new(1, -22, 0.5, 0)
    collapseBtn.Size = UDim2.fromOffset(24, 24)
    collapseBtn.ZIndex = 5
    collapseBtn.Parent = bar

    local div = Instance.new("Frame")
    div.Name = "Frame"
    div.BackgroundColor3 = T.Border
    div.BackgroundTransparency = 0.25
    div.BorderSizePixel = 0
    div.Position = UDim2.new(0, 0, 1, -1)
    div.Size = UDim2.new(1, 0, 0, 1)
    div.ZIndex = 5
    div.Parent = bar

    return bar, lbl, collapseBtn, dot, div
  end

  function Build.TabButton()
    local btn = Instance.new("TextButton")
    btn.Name = "TabButton"
    btn.AutoButtonColor = false
    btn.BackgroundColor3 = T.BgSurface
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.ClipsDescendants = true
    btn.Font = T.Fonts.Medium
    btn.Text = ""
    btn.TextColor3 = T.TextSecondary
    btn.TextSize = T.Sizes.NavItem
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.ZIndex = 3
    T.ApplyCorner(btn, T.Radius.Control)

    local stroke = Instance.new("UIStroke")
    stroke.Name = "ActiveStroke"
    stroke.Color = T.BorderActive
    stroke.Thickness = 1
    stroke.Transparency = 1
    pcall(function() stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    stroke.Parent = btn

    local activeBar = Instance.new("Frame")
    activeBar.Name = "ActiveBar"
    activeBar.BackgroundColor3 = T.Accent
    activeBar.BorderSizePixel = 0
    activeBar.Position = UDim2.new(0, 2, 0.5, -9)
    activeBar.Size = UDim2.fromOffset(3, 18)
    activeBar.Visible = false
    activeBar.ZIndex = 4
    T.ApplyCorner(activeBar, 2)
    activeBar.Parent = btn

    local ico = Instance.new("ImageLabel")
    ico.Name = "ImageLabel"
    ico.BackgroundTransparency = 1
    ico.ImageColor3 = T.TextSecondary
    ico.Position = UDim2.fromOffset(10, 7)
    ico.Size = UDim2.fromOffset(16, 16)
    ico.ZIndex = 4
    ico.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.BackgroundTransparency = 1
    lbl.Font = T.Fonts.Medium
    lbl.Text = ""
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.NavItem
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(31, 0)
    lbl.Size = UDim2.new(1, -35, 1, 0)
    lbl.ZIndex = 4
    lbl.Parent = btn

    return btn, activeBar, stroke, ico, lbl
  end

  function Build.TabColumn()
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "TabColumn"
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ClipsDescendants = true
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = T.Border
    scroll.ScrollBarImageTransparency = 0.2
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
    scroll.Position = UDim2.new(0, 12, 0, 10)
    scroll.Size = UDim2.new(1, -24, 1, -20)

    local pad = Instance.new("UIPadding")
    pad.PaddingBottom = UDim.new(0, 12)
    pad.Parent = scroll

    local inner = Instance.new("Frame")
    inner.Name = "Frame"
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.AutomaticSize = Enum.AutomaticSize.Y
    inner.Size = UDim2.new(1, -6, 0, 0)
    inner.Parent = scroll

    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 10)
    list.Parent = inner

    return scroll, inner
  end

  function Build.SectionCard()
    -- 30px header + 1px divider + 5px top + 5px bottom - 4px trailing = exact 37 + sum(h+4) height math
    local card = Instance.new("Frame")
    card.Name = "SectionCard"
    card.BackgroundColor3 = T.BgCard
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Size = UDim2.new(1, 0, 0, 30)
    T.ApplyCorner(card, T.Radius.Section)
    T.ApplyStroke(card, T.Border, 1, 0.2)

    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "TextButton"
    headerBtn.AutoButtonColor = false
    headerBtn.BackgroundColor3 = T.Colors.CardBgAlt
    headerBtn.BorderSizePixel = 0
    headerBtn.Font = T.Fonts.Heading
    headerBtn.Text = ""
    headerBtn.TextColor3 = T.TextPrimary
    headerBtn.TextSize = T.Sizes.SectionHeader
    headerBtn.TextXAlignment = Enum.TextXAlignment.Left
    headerBtn.Size = UDim2.new(1, 0, 0, 30)
    headerBtn.Parent = card

    local accentDot = Instance.new("Frame")
    accentDot.Name = "AccentDot"
    accentDot.BackgroundColor3 = T.Accent
    accentDot.BorderSizePixel = 0
    accentDot.Position = UDim2.fromOffset(11, 12)
    accentDot.Size = UDim2.fromOffset(6, 6)
    T.ApplyCorner(accentDot, 3)
    accentDot.Parent = headerBtn

    local headerTitle = Instance.new("TextLabel")
    headerTitle.Name = "HeaderTitle"
    headerTitle.BackgroundTransparency = 1
    headerTitle.Font = T.Fonts.Heading
    headerTitle.Text = ""
    headerTitle.TextColor3 = T.TextPrimary
    headerTitle.TextSize = T.Sizes.SectionHeader
    headerTitle.TextXAlignment = Enum.TextXAlignment.Left
    headerTitle.TextTruncate = Enum.TextTruncate.AtEnd
    headerTitle.Position = UDim2.fromOffset(24, 0)
    headerTitle.Size = UDim2.new(1, -50, 1, 0)
    headerTitle.Parent = headerBtn

    local chevron = Instance.new("TextLabel")
    chevron.Name = "ImageLabel"
    chevron.BackgroundTransparency = 1
    chevron.Font = T.Fonts.Heading
    chevron.Text = "›"
    chevron.TextColor3 = T.TextSecondary
    chevron.TextSize = 15
    chevron.Rotation = 0
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    chevron.Position = UDim2.new(1, -16, 0.5, 0)
    chevron.Size = UDim2.fromOffset(18, 18)
    chevron.Parent = headerBtn

    local divider = Instance.new("Frame")
    divider.Name = "Frame"
    divider.BackgroundColor3 = T.Border
    divider.BackgroundTransparency = 0.25
    divider.BorderSizePixel = 0
    divider.Position = UDim2.new(0, 0, 0, 30)
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Visible = false
    divider.Parent = card

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundColor3 = T.BgCard
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ClipsDescendants = true
    box.Position = UDim2.new(0, 0, 0, 31)
    box.Size = UDim2.new(1, 0, 1, -31)
    box.Parent = card

    local boxList = Instance.new("UIListLayout")
    boxList.SortOrder = Enum.SortOrder.LayoutOrder
    boxList.Padding = UDim.new(0, 4)
    boxList.Parent = box

    local boxPad = Instance.new("UIPadding")
    boxPad.PaddingTop = UDim.new(0, 5)
    boxPad.PaddingBottom = UDim.new(0, 5)
    boxPad.PaddingLeft = UDim.new(0, 10)
    boxPad.PaddingRight = UDim.new(0, 10)
    boxPad.Parent = box

    return card, headerBtn, accentDot, headerTitle, chevron, divider, box
  end

  function Build.Divider()
    local sep = Instance.new("Frame")
    sep.Name = "Divider"
    sep.BackgroundTransparency = 1
    sep.BorderSizePixel = 0
    sep.Size = UDim2.new(1, 0, 0, 10)
    local line = Instance.new("Frame")
    line.Name = "Rule"
    line.BackgroundColor3 = T.Border
    line.BackgroundTransparency = 0.4
    line.BorderSizePixel = 0
    line.AnchorPoint = Vector2.new(0, 0.5)
    line.Position = UDim2.new(0, 0, 0.5, 0)
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Parent = sep
    return sep, line
  end

  function Build.Button()
    local btn = Instance.new("TextButton")
    btn.Name = "Button"
    btn.AutoButtonColor = false
    btn.BackgroundColor3 = T.BgSurface
    btn.BorderSizePixel = 0
    btn.ClipsDescendants = true
    btn.Font = T.Fonts.Heading
    btn.TextColor3 = T.TextPrimary
    btn.TextSize = 12
    btn.Size = UDim2.new(1, 0, 0, 30)
    T.ApplyCorner(btn, T.Radius.Control)
    local stroke = T.ApplyStroke(btn, T.Border, 1, 0.22)
    return btn, stroke
  end

  function Build.Label()
    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.BackgroundTransparency = 1
    lbl.Font = T.Fonts.Medium
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, 0, 0, 18)
    return lbl
  end

  function Build.Toggle()
    local row = Instance.new("Frame")
    row.Name = "ToggleRow"
    row.BackgroundColor3 = T.BgHover
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 28)
    T.ApplyCorner(row, T.Radius.Small)

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Title"
    lbl.BackgroundTransparency = 1
    lbl.Font = T.Fonts.Medium
    lbl.Text = ""
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(4, 0)
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Parent = row

    local track = Instance.new("TextButton")
    track.Name = "TextButton"
    track.AutoButtonColor = false
    track.BackgroundColor3 = T.BgSurface
    track.BorderSizePixel = 0
    track.Font = T.Fonts.Heading
    track.Text = ""
    track.TextColor3 = T.TextPrimary
    track.TextSize = 12
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -2, 0.5, 0)
    track.Size = UDim2.fromOffset(38, 20)
    T.ApplyCorner(track, 10)
    local stroke = T.ApplyStroke(track, T.Border, 1, 0.22)
    track.Parent = row

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.BackgroundColor3 = T.TextSecondary
    knob.BorderSizePixel = 0
    knob.Position = UDim2.fromOffset(3, 3)
    knob.Size = UDim2.fromOffset(14, 14)
    T.ApplyCorner(knob, 7)
    knob.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "Hitbox"
    hitbox.AutoButtonColor = false
    hitbox.BackgroundTransparency = 1
    hitbox.BorderSizePixel = 0
    hitbox.Text = ""
    hitbox.Size = UDim2.new(1, -44, 1, 0)
    hitbox.ZIndex = 2
    hitbox.Parent = row

    return row, track, knob, lbl, hitbox, stroke
  end

  function Build.TextBox()
    local box = Instance.new("Frame")
    box.Name = "TextBoxContainer"
    box.BackgroundColor3 = T.BgInput
    box.BorderSizePixel = 0
    box.Size = UDim2.new(1, 0, 0, 30)
    T.ApplyCorner(box, T.Radius.Control)
    local stroke = T.ApplyStroke(box, T.Border, 1, 0.2)

    local tb = Instance.new("TextBox")
    tb.Name = "TextBox"
    tb.BackgroundTransparency = 1
    tb.ClearTextOnFocus = false
    tb.Font = T.Fonts.Body
    tb.MultiLine = false
    tb.PlaceholderColor3 = T.TextMuted
    tb.TextColor3 = T.TextPrimary
    tb.TextSize = 12
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Text = ""
    tb.Position = UDim2.fromOffset(10, 0)
    tb.Size = UDim2.new(1, -20, 1, 0)
    tb.Parent = box

    return box, tb, stroke
  end

  function Build.Dropdown()
    local root = Instance.new("Frame")
    root.Name = "Dropdown"
    root.BackgroundTransparency = 1
    root.BorderSizePixel = 0
    root.ClipsDescendants = true
    root.Size = UDim2.new(1, 0, 0, 30)

    local trigger = Instance.new("TextButton")
    trigger.Name = "TextButton"
    trigger.AutoButtonColor = false
    trigger.BackgroundColor3 = T.BgInput
    trigger.BorderSizePixel = 0
    trigger.Font = T.Fonts.Medium
    trigger.TextColor3 = T.TextPrimary
    trigger.TextSize = 12
    trigger.TextXAlignment = Enum.TextXAlignment.Left
    trigger.TextTruncate = Enum.TextTruncate.AtEnd
    trigger.Size = UDim2.new(1, 0, 0, 30)
    T.ApplyCorner(trigger, T.Radius.Control)
    local triggerStroke = T.ApplyStroke(trigger, T.Border, 1, 0.22)
    local trigPad = Instance.new("UIPadding")
    trigPad.Name = "TriggerPadding"
    trigPad.PaddingRight = UDim.new(0, 28)
    trigPad.Parent = trigger
    trigger.Parent = root

    local chev = Instance.new("TextLabel")
    chev.Name = "ImageLabel"
    chev.BackgroundTransparency = 1
    chev.Font = T.Fonts.Heading
    chev.Text = "›"
    chev.TextColor3 = T.TextSecondary
    chev.TextSize = 15
    chev.Rotation = 0
    chev.AnchorPoint = Vector2.new(0.5, 0.5)
    chev.Position = UDim2.new(1, -14, 0, 15)
    chev.Size = UDim2.fromOffset(16, 16)
    chev.ZIndex = 3
    chev.Parent = root

    local drawer = Instance.new("Frame")
    drawer.Name = "Frame"
    drawer.BackgroundColor3 = Color3.fromRGB(16, 19, 28)
    drawer.BorderSizePixel = 0
    drawer.ClipsDescendants = true
    drawer.Position = UDim2.new(0, 0, 0, 34)
    drawer.Size = UDim2.new(1, 0, 1, -34)
    drawer.Visible = false
    T.ApplyCorner(drawer, T.Radius.Control)
    T.ApplyStroke(drawer, T.Border, 1, 0.2)
    drawer.Parent = root

    local searchRow = Instance.new("Frame")
    searchRow.Name = "SearchRow"
    searchRow.BackgroundColor3 = T.BgInput
    searchRow.BorderSizePixel = 0
    searchRow.Position = UDim2.fromOffset(6, 6)
    searchRow.Size = UDim2.new(1, -12, 0, 24)
    searchRow.Visible = false
    T.ApplyCorner(searchRow, 6)
    T.ApplyStroke(searchRow, T.Border, 1, 0.3)
    searchRow.Parent = drawer

    local searchTb = Instance.new("TextBox")
    searchTb.Name = "SearchInput"
    searchTb.BackgroundTransparency = 1
    searchTb.ClearTextOnFocus = false
    searchTb.Font = T.Fonts.Body
    searchTb.PlaceholderText = "Search options..."
    searchTb.PlaceholderColor3 = T.TextMuted
    searchTb.TextColor3 = T.TextPrimary
    searchTb.TextSize = 11
    searchTb.TextXAlignment = Enum.TextXAlignment.Left
    searchTb.Text = ""
    searchTb.Position = UDim2.fromOffset(8, 0)
    searchTb.Size = UDim2.new(1, -16, 1, 0)
    searchTb.Parent = searchRow

    local listScroll = Instance.new("ScrollingFrame")
    listScroll.Name = "ScrollingFrame"
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    listScroll.ScrollBarThickness = 3
    listScroll.ScrollBarImageColor3 = T.Border
    listScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    listScroll.Position = UDim2.new(0, 4, 0, 4)
    listScroll.Size = UDim2.new(1, -8, 1, -8)
    listScroll.ZIndex = 2
    listScroll.Parent = drawer

    local listLay = Instance.new("UIListLayout")
    listLay.SortOrder = Enum.SortOrder.LayoutOrder
    listLay.Padding = UDim.new(0, 2)
    listLay.Parent = listScroll

    return root, trigger, triggerStroke, chev, drawer, searchRow, searchTb, listScroll
  end

  function Build.DropdownItem()
    local item = Instance.new("TextButton")
    item.Name = "DropdownItem"
    item.AutoButtonColor = false
    item.BackgroundColor3 = T.BgHover
    item.BackgroundTransparency = 1
    item.BorderSizePixel = 0
    item.Font = T.Fonts.Medium
    item.TextColor3 = T.TextSecondary
    item.TextSize = 12
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.TextTruncate = Enum.TextTruncate.AtEnd
    item.Size = UDim2.new(1, 0, 0, 24)
    item.ZIndex = 2
    T.ApplyCorner(item, 6)

    local checkBadge = Instance.new("TextLabel")
    checkBadge.Name = "CheckBadge"
    checkBadge.BackgroundColor3 = T.AccentDim
    checkBadge.BorderSizePixel = 0
    checkBadge.Font = T.Fonts.Heading
    checkBadge.Text = "✓"
    checkBadge.TextColor3 = T.Accent
    checkBadge.TextSize = 11
    checkBadge.AnchorPoint = Vector2.new(1, 0.5)
    checkBadge.Position = UDim2.new(1, -6, 0.5, 0)
    checkBadge.Size = UDim2.fromOffset(18, 16)
    checkBadge.Visible = false
    checkBadge.ZIndex = 3
    T.ApplyCorner(checkBadge, 4)
    checkBadge.Parent = item

    return item, checkBadge
  end

  function Build.Slider()
    local root = Instance.new("Frame")
    root.Name = "Slider"
    root.BackgroundColor3 = T.BgSurface
    root.BackgroundTransparency = 0.45
    root.BorderSizePixel = 0
    root.Size = UDim2.new(1, 0, 0, 38)
    T.ApplyCorner(root, T.Radius.Control)
    T.ApplyStroke(root, T.Border, 1, 0.35)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "TextLabel"
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = T.Fonts.Medium
    titleLbl.Text = ""
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = 12
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(9, 4)
    titleLbl.Size = UDim2.new(1, -66, 0, 16)
    titleLbl.Parent = root

    local valPill = Instance.new("TextLabel")
    valPill.Name = "Value"
    valPill.BackgroundColor3 = T.BgInput
    valPill.BorderSizePixel = 0
    valPill.Font = T.Fonts.Mono
    valPill.Text = "0"
    valPill.TextColor3 = T.AccentSoft
    valPill.TextSize = 11
    valPill.TextXAlignment = Enum.TextXAlignment.Center
    valPill.Position = UDim2.new(1, -54, 0, 4)
    valPill.Size = UDim2.fromOffset(46, 16)
    T.ApplyCorner(valPill, 4)
    T.ApplyStroke(valPill, T.Border, 1, 0.3)
    valPill.Parent = root

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.BackgroundColor3 = T.BgInput
    track.BorderSizePixel = 0
    track.Position = UDim2.new(0, 10, 0, 26)
    track.Size = UDim2.new(1, -20, 0, 5)
    T.ApplyCorner(track, 3)
    track.Parent = root

    local fill = Instance.new("Frame")
    fill.Name = "Frame"
    fill.BackgroundColor3 = T.Accent
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    T.ApplyCorner(fill, 3)
    T.ApplyGradient(fill, T.AccentDark, T.AccentSoft, 0)
    fill.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = "Thumb"
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.Size = UDim2.fromOffset(12, 12)
    thumb.ZIndex = 2
    T.ApplyCorner(thumb, 6)
    local thumbStroke = T.ApplyStroke(thumb, T.Accent, 2, 0.1)
    thumb.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "TextButton"
    hitbox.BackgroundTransparency = 1
    hitbox.BorderSizePixel = 0
    hitbox.Text = ""
    hitbox.Position = UDim2.new(0, 6, 0, 16)
    hitbox.Size = UDim2.new(1, -12, 0, 22)
    hitbox.ZIndex = 3
    hitbox.Parent = root

    local drag = T.CreateDragDetector(hitbox, true, false)

    return root, titleLbl, valPill, track, fill, thumb, thumbStroke, hitbox, drag
  end

  function Build.Modal()
    local modal = Instance.new("Frame")
    modal.Name = "AtlasModal"
    modal.Active = true
    modal.BackgroundColor3 = T.BgBase
    modal.BorderSizePixel = 0
    modal.ClipsDescendants = true
    modal.Position = UDim2.new(0.5, -210, 0.5, -240)
    modal.Size = UDim2.fromOffset(420, 480)
    modal.ZIndex = 95
    T.ApplyCorner(modal, T.Radius.Window)
    T.ApplyStroke(modal, T.Border, 1.2, 0.12)

    local body = Instance.new("Frame")
    body.Name = "Frame"
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.Position = UDim2.new(0, 0, 0, 40)
    body.Size = UDim2.new(1, 0, 1, -40)
    body.ZIndex = 96
    body.Parent = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "ScrollingFrame"
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = T.Border
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.Position = UDim2.new(0, 0, 0, 0)
    scroll.Size = UDim2.new(1, 0, 1, -48)
    scroll.ZIndex = 96
    scroll.Parent = body

    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
    lay.Padding = UDim.new(0, 6)
    lay.Parent = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 14)
    pad.PaddingRight = UDim.new(0, 14)
    pad.PaddingTop = UDim.new(0, 12)
    pad.PaddingBottom = UDim.new(0, 16)
    pad.Parent = scroll

    local searchTb = Instance.new("TextBox")
    searchTb.Name = "TextBox"
    searchTb.BackgroundColor3 = T.BgInput
    searchTb.BorderSizePixel = 0
    searchTb.Font = T.Fonts.Body
    searchTb.TextColor3 = T.TextPrimary
    searchTb.PlaceholderColor3 = T.TextMuted
    searchTb.TextSize = 12
    searchTb.PlaceholderText = "Search..."
    searchTb.Text = ""
    searchTb.ClearTextOnFocus = false
    searchTb.LayoutOrder = -100
    searchTb.Size = UDim2.new(1, 0, 0, 30)
    searchTb.ZIndex = 97
    T.ApplyCorner(searchTb, T.Radius.Control)
    T.ApplyStroke(searchTb, T.Border, 1, 0.22)
    local sPad = Instance.new("UIPadding")
    sPad.PaddingLeft = UDim.new(0, 10)
    sPad.PaddingRight = UDim.new(0, 10)
    sPad.Parent = searchTb
    searchTb.Parent = scroll

    local footerDiv = Instance.new("Frame")
    footerDiv.Name = "FooterDivider"
    footerDiv.BackgroundColor3 = T.Border
    footerDiv.BackgroundTransparency = 0.25
    footerDiv.BorderSizePixel = 0
    footerDiv.Position = UDim2.new(0, 0, 1, -48)
    footerDiv.Size = UDim2.new(1, 0, 0, 1)
    footerDiv.ZIndex = 97
    footerDiv.Parent = body

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.AutoButtonColor = false
    closeBtn.BackgroundColor3 = T.BgSurface
    closeBtn.BorderSizePixel = 0
    closeBtn.Font = T.Fonts.Heading
    closeBtn.Text = "Close"
    closeBtn.TextColor3 = T.TextPrimary
    closeBtn.TextSize = 12
    closeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    closeBtn.Position = UDim2.new(0.5, 0, 1, -24)
    closeBtn.Size = UDim2.fromOffset(104, 30)
    closeBtn.ZIndex = 98
    T.ApplyCorner(closeBtn, T.Radius.Control)
    T.ApplyStroke(closeBtn, T.Border, 1, 0.2)
    closeBtn.Parent = body

    return modal, body, scroll, searchTb, closeBtn, lay
  end

  function Build.ColorWheel()
    local cp = Instance.new("Frame")
    cp.Name = "ColorWheel"
    cp.BackgroundTransparency = 1
    cp.BorderSizePixel = 0
    cp.Size = UDim2.fromOffset(172, 172)

    local drag = T.CreateDragDetector(cp, false, false)

    local wheel = Instance.new("ImageLabel")
    wheel.Name = "ImageLabel"
    wheel.BackgroundTransparency = 1
    wheel.Image = "rbxassetid://102199950536953"
    wheel.Size = UDim2.fromScale(1, 1)
    wheel.Parent = cp

    local cursor = Instance.new("ImageLabel")
    cursor.Name = "ImageLabel"
    cursor.AnchorPoint = Vector2.new(0.5, 0.5)
    cursor.BackgroundTransparency = 1
    cursor.Image = "rbxassetid://93079291196574"
    cursor.Position = UDim2.fromScale(0.5, 0.5)
    cursor.Size = UDim2.fromOffset(18, 18)
    cursor.Parent = wheel

    return cp, drag, wheel, cursor
  end

  -- Populate Atlas.UI.Templates.* for full API & test compatibility
  Atlas.UI.Templates.bar          = Build.Bar()
  Atlas.UI.Templates.tabbutton    = Build.TabButton()
  Atlas.UI.Templates.tab          = Build.TabColumn()
  Atlas.UI.Templates.folder       = Build.SectionCard()
  Atlas.UI.Templates.ha           = Build.Divider()
  Atlas.UI.Templates.button       = Build.Button()
  Atlas.UI.Templates.label        = Build.Label()
  Atlas.UI.Templates.switch       = Build.Toggle()
  Atlas.UI.Templates.textbox      = Build.TextBox()
  Atlas.UI.Templates.dropdown     = Build.Dropdown()
  Atlas.UI.Templates.dropdownitem = Build.DropdownItem()
  Atlas.UI.Templates.slider       = Build.Slider()
  Atlas.UI.Templates.modal        = Build.Modal()
  Atlas.UI.Templates.colorpicker  = Build.ColorWheel()

  -- Console line template (Audit15 C2 & Audit20 T6d invariants preserved)
  do
    local line = Instance.new("TextLabel")
    line.Name = "ConsoleLine"
    line.Active = false
    line.Selectable = false
    line.BackgroundTransparency = 1
    line.Font = T.Fonts.Mono
    line.TextColor3 = T.TextPrimary
    line.TextSize = T.Sizes.ConsoleLine
    line.TextWrapped = true
    line.RichText = true
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.TextYAlignment = Enum.TextYAlignment.Top
    line.AutomaticSize = Enum.AutomaticSize.Y
    line.Size = UDim2.new(1, -12, 0, 0)
    line.ZIndex = 42
    Atlas.UI.Templates.console = line
  end

  -- --------------------------------------------------------------------------
  -- 4. Drag Header Helper (_R[162] — used by Console & Modals)
  -- --------------------------------------------------------------------------
  local BAR_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

  local function attachHeaderDrag(headerFrame, targetWindow)
    local drag = T.CreateDragDetector(headerFrame, false, false)
    local startMouse = nil
    local startPos = nil
    T.BindDrag(headerFrame, drag, {
      onStart = function(pos)
        startMouse = pos
        startPos = targetWindow.Position
      end,
      onMove = function(curPos)
        if not startMouse or not startPos or not curPos then
          return
        end
        local delta = curPos - startMouse
        local vp = getViewportSize()
        local w = (targetWindow.AbsoluteSize and targetWindow.AbsoluteSize.X > 0) and targetWindow.AbsoluteSize.X or targetWindow.Size.X.Offset
        local nx = math.clamp(startPos.X.Offset + delta.X, -math.max(0, w - 80), math.max(16, vp.X - 80))
        local ny = math.clamp(startPos.Y.Offset + delta.Y, 4, math.max(36, vp.Y - 48))
        targetWindow.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
      end,
    })
    return drag
  end
  Atlas.UI._attachHeaderDrag = attachHeaderDrag

  _R[162] = function(parentWin, titleText, onToggleExpand, skipAccent)
    local bar, titleLbl, collapseBtn, dot = Build.Bar()
    titleLbl.Text = tostring(titleText or "")
    bar.Parent = parentWin
    attachHeaderDrag(bar, parentWin)

    local expanded = true
    collapseBtn.MouseButton1Click:Connect(function()
      expanded = not expanded
      T.Tween(collapseBtn, BAR_TWEEN, { Rotation = expanded and 90 or 0 })
      if type(onToggleExpand) == "function" then
        onToggleExpand(expanded)
      end
    end)
    if not skipAccent and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { dot, T.Accent })
    end
    return bar, titleLbl, collapseBtn
  end

  -- --------------------------------------------------------------------------
  -- 5. Redesigned Studio Console Window (Dark #0B0D13 Terminal + Filter Pills)
  -- --------------------------------------------------------------------------
  local isDesktop = (_R[82] == true)
  local vp = getViewportSize()

  local consoleMinSz = Vector2.new(isDesktop and 380 or 260, isDesktop and 200 or 160)
  local consoleW = isDesktop and 468 or math.min(440, math.max(260, math.floor(vp.X * 0.84)))
  local consoleH = isDesktop and 300 or math.min(240, math.max(170, math.floor(vp.Y * 0.54)))
  consoleW = math.min(consoleW, math.max(260, math.floor(vp.X - 24)))
  consoleH = math.min(consoleH, math.max(160, math.floor(vp.Y - 48)))
  local consoleCurSz = Vector2.new(consoleW, consoleH)
  _R[75] = consoleMinSz
  _R[76] = consoleCurSz

  local consoleFrame = Instance.new("Frame")
  consoleFrame.Name = "AtlasConsole"
  consoleFrame.Active = true
  consoleFrame.BackgroundColor3 = T.BgInput
  consoleFrame.BackgroundTransparency = 0.03
  consoleFrame.BorderSizePixel = 0
  consoleFrame.ClipsDescendants = true
  local cPosX = math.clamp(math.floor(vp.X - consoleW - 18), 8, math.max(8, math.floor(vp.X - consoleW - 8)))
  local cPosY = math.clamp(math.floor(vp.Y - consoleH - 18), 40, math.max(40, math.floor(vp.Y - consoleH - 8)))
  consoleFrame.Position = UDim2.fromOffset(cPosX, cPosY)
  consoleFrame.Size = UDim2.fromOffset(consoleW, consoleH)
  consoleFrame.Visible = false
  consoleFrame.ZIndex = 40
  T.ApplyCorner(consoleFrame, 12)
  T.ApplyStroke(consoleFrame, T.Border, 1, 0.18)

  -- Console 38px Header Bar
  local consoleBar = Instance.new("Frame")
  consoleBar.Name = "Bar"
  consoleBar.BackgroundColor3 = T.Colors.TopBarBg
  consoleBar.BorderSizePixel = 0
  consoleBar.Size = UDim2.new(1, 0, 0, 38)
  consoleBar.ZIndex = 42
  consoleBar.Parent = consoleFrame
  local consoleDragZone = Instance.new("Frame")
  consoleDragZone.Name = "DragZone"
  consoleDragZone.BackgroundTransparency = 1
  consoleDragZone.BorderSizePixel = 0
  consoleDragZone.Size = UDim2.fromScale(1, 1)
  consoleDragZone.ZIndex = 42
  consoleDragZone.Parent = consoleBar
  attachHeaderDrag(consoleDragZone, consoleFrame)

  local consoleDiv = Instance.new("Frame")
  consoleDiv.Name = "Divider"
  consoleDiv.BackgroundColor3 = T.Border
  consoleDiv.BackgroundTransparency = 0.25
  consoleDiv.BorderSizePixel = 0
  consoleDiv.Position = UDim2.new(0, 0, 1, -1)
  consoleDiv.Size = UDim2.new(1, 0, 0, 1)
  consoleDiv.ZIndex = 43
  consoleDiv.Parent = consoleBar

  local consoleGlyph = Instance.new("TextLabel")
  consoleGlyph.Name = "Glyph"
  consoleGlyph.BackgroundColor3 = T.AccentDim
  consoleGlyph.BorderSizePixel = 0
  consoleGlyph.Font = T.Fonts.Mono
  consoleGlyph.Text = ">_"
  consoleGlyph.TextColor3 = T.Accent
  consoleGlyph.TextSize = 11
  consoleGlyph.Position = UDim2.fromOffset(10, 8)
  consoleGlyph.Size = UDim2.fromOffset(22, 22)
  consoleGlyph.ZIndex = 43
  T.ApplyCorner(consoleGlyph, 6)
  T.ApplyStroke(consoleGlyph, T.Accent, 1, 0.5)
  consoleGlyph.Parent = consoleBar
  table.insert(Atlas.UI.Elements.uicolor, { consoleGlyph, T.Accent, prop = "TextColor3" })

  local consoleTitle = Instance.new("TextLabel")
  consoleTitle.Name = "TextLabel"
  consoleTitle.BackgroundTransparency = 1
  consoleTitle.Font = T.Fonts.Heading
  consoleTitle.Text = "Studio Console"
  consoleTitle.TextColor3 = T.TextPrimary
  consoleTitle.TextSize = 13
  consoleTitle.TextXAlignment = Enum.TextXAlignment.Left
  consoleTitle.Position = UDim2.fromOffset(38, 0)
  consoleTitle.Size = UDim2.fromOffset(110, 38)
  consoleTitle.ZIndex = 43
  consoleTitle.Parent = consoleBar

  -- Level Filter Pills: ALL / INFO / WARN / ERR
  local activeFilter = "ALL"
  local filterButtons = {}
  local filterStrokes = {}
  local filterSpecs = {
    { key = "ALL",   label = "ALL",  w = 34, xOff = -256, bg = T.AccentDim,   fg = T.Accent },
    { key = "Info",  label = "INFO", w = 38, xOff = -218, bg = T.InfoSoft,    fg = T.Cyan },
    { key = "Warn",  label = "WARN", w = 44, xOff = -176, bg = T.WarningSoft, fg = T.Warning },
    { key = "Error", label = "ERR",  w = 34, xOff = -128, bg = T.DangerSoft,  fg = T.Danger },
  }

    local activeEntries = {}
  local labelPool = {}
  local consoleLineSeq = 0
  local statusLabel = nil
  local statusText = nil
  local statusPersist = false
  local dashboardBuffer = {}
  local dashboardLastFlush = os.clock()
  local webhookBuffer = {}

  local function refreshFilterButtons()
    for _, spec in ipairs(filterSpecs) do
      local btn = filterButtons[spec.key]
      local st = filterStrokes[spec.key]
      if btn then
        local on = (activeFilter == spec.key)
        btn.BackgroundColor3 = on and spec.bg or T.BgSurface
        btn.TextColor3 = on and spec.fg or T.TextSecondary
        if st then
          st.Color = on and spec.fg or T.Border
          st.Transparency = on and 0.35 or 0.45
        end
      end
    end
  end

  local function applyConsoleFilter(mode)
    activeFilter = mode or "ALL"
    refreshFilterButtons()
    for _, entry in ipairs(activeEntries) do
      if entry and entry.label then
        entry.label.Visible = (activeFilter == "ALL") or (entry.level == activeFilter)
      end
    end
  end
  Atlas.UI.Console.setFilter = applyConsoleFilter

  for _, spec in ipairs(filterSpecs) do
    local fBtn = Instance.new("TextButton")
    fBtn.Name = "Filter_" .. spec.label
    fBtn.AutoButtonColor = false
    fBtn.BackgroundColor3 = T.BgSurface
    fBtn.BorderSizePixel = 0
    fBtn.Font = T.Fonts.Heading
    fBtn.Text = spec.label
    fBtn.TextColor3 = T.TextSecondary
    fBtn.TextSize = 10
    fBtn.Position = UDim2.new(1, spec.xOff, 0, 8)
    fBtn.Size = UDim2.fromOffset(spec.w, 22)
    fBtn.ZIndex = 43
    T.ApplyCorner(fBtn, 6)
    filterStrokes[spec.key] = T.ApplyStroke(fBtn, T.Border, 1, 0.45)
    fBtn.Parent = consoleBar
    filterButtons[spec.key] = fBtn
    fBtn.MouseButton1Click:Connect(function()
      applyConsoleFilter(spec.key)
    end)
  end
  refreshFilterButtons()

  local clearBtn = Instance.new("TextButton")
  clearBtn.Name = "ClearBtn"
  clearBtn.AutoButtonColor = false
  clearBtn.BackgroundColor3 = T.BgSurface
  clearBtn.BorderSizePixel = 0
  clearBtn.Font = T.Fonts.Heading
  clearBtn.Text = "Clear"
  clearBtn.TextColor3 = T.TextSecondary
  clearBtn.TextSize = 11
  clearBtn.Position = UDim2.new(1, -84, 0, 8)
  clearBtn.Size = UDim2.fromOffset(46, 22)
  clearBtn.ZIndex = 43
  T.ApplyCorner(clearBtn, 6)
  T.ApplyStroke(clearBtn, T.Border, 1, 0.3)
  clearBtn.Parent = consoleBar

  local closeConsoleBtn = Instance.new("TextButton")
  closeConsoleBtn.Name = "CloseBtn"
  closeConsoleBtn.AutoButtonColor = false
  closeConsoleBtn.BackgroundColor3 = T.BgSurface
  closeConsoleBtn.BorderSizePixel = 0
  closeConsoleBtn.Font = T.Fonts.Heading
  closeConsoleBtn.Text = "×"
  closeConsoleBtn.TextColor3 = T.TextSecondary
  closeConsoleBtn.TextSize = 14
  closeConsoleBtn.Position = UDim2.new(1, -32, 0, 8)
  closeConsoleBtn.Size = UDim2.fromOffset(22, 22)
  closeConsoleBtn.ZIndex = 43
  T.ApplyCorner(closeConsoleBtn, 6)
  T.ApplyStroke(closeConsoleBtn, T.Border, 1, 0.3)
  closeConsoleBtn.Parent = consoleBar
  closeConsoleBtn.MouseButton1Click:Connect(function()
    consoleFrame.Visible = false
    if Atlas.Config and Atlas.Config.misc then
      Atlas.Config.misc.console = false
    end
    if Atlas.UI._syncConsoleButton then
      Atlas.UI._syncConsoleButton()
    end
  end)

  -- Console ScrollingFrame (Audit15 C1 invariants preserved 100%)
  local consoleScroll = Instance.new("ScrollingFrame")
  consoleScroll.Name = "ConsoleScroll"
  consoleScroll.Active = true
  consoleScroll.Selectable = false
  consoleScroll.ScrollingEnabled = true
  consoleScroll.ClipsDescendants = true
  consoleScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  consoleScroll.BackgroundTransparency = 1
  consoleScroll.BorderSizePixel = 0
  consoleScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
  consoleScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
  consoleScroll.ScrollBarThickness = isDesktop and 5 or 9
  consoleScroll.ScrollBarImageColor3 = T.Border
  consoleScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  consoleScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
  consoleScroll.Position = UDim2.new(0, 8, 0, 44)
  consoleScroll.Size = UDim2.new(1, -16, 1, -52)
  consoleScroll.ZIndex = 41
  consoleScroll.Parent = consoleFrame
  Atlas.UI.Console.scroll = consoleScroll

  local consoleList = Instance.new("UIListLayout")
  consoleList.Name = "UIListLayout"
  consoleList.SortOrder = Enum.SortOrder.LayoutOrder
  consoleList.Padding = UDim.new(0, 3)
  consoleList.Parent = consoleScroll

  local consolePad = Instance.new("UIPadding")
  consolePad.PaddingRight = UDim.new(0, 4)
  consolePad.PaddingBottom = UDim.new(0, 10)
  consolePad.Parent = consoleScroll

  -- Console Resize Handle
  local consoleResize = Instance.new("Frame")
  consoleResize.Name = "Resize"
  consoleResize.BackgroundTransparency = 1
  consoleResize.BorderSizePixel = 0
  consoleResize.ZIndex = 45
  consoleResize.Position = UDim2.new(1, -18, 1, -18)
  consoleResize.Size = UDim2.fromOffset(18, 18)
  consoleResize.Parent = consoleFrame
  local cResizeDrag = T.CreateDragDetector(consoleResize, false, false)
  local cResizeStart = nil
  T.BindDrag(consoleResize, cResizeDrag, {
    onStart = function()
      cResizeStart = consoleFrame.Position
    end,
    onMove = function(pos)
      if not pos or not cResizeStart then return end
      local w = math.max(pos.X - cResizeStart.X.Offset, consoleMinSz.X)
      local h = math.max(pos.Y - cResizeStart.Y.Offset, consoleMinSz.Y)
      consoleFrame.Size = UDim2.fromOffset(w, h)
      consoleCurSz = Vector2.new(w, h)
      _R[76] = consoleCurSz
    end,
  })

  consoleFrame.Parent = Atlas.UI.ScreenGui
  Atlas.UI.Console.main = consoleFrame

  -- Bounded Ring Buffer (120) + Label Pool (120) + Dashboard (200) + Webhook (50)
  local MAX_CONSOLE_LINES = 120
  local MAX_CONSOLE_POOL = 120
  local MAX_DASHBOARD_BUFFER = 200
  local MAX_WEBHOOK_BUFFER = 50

  local function formatVarargs(...)
    local n = select("#", ...)
    local parts = table.create(n)
    for i = 1, n do
      parts[i] = tostring(select(i, ...))
    end
    return table.concat(parts, " ")
  end

  local function escapeRichText(str)
    return (tostring(str or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
  end

  local function getListContentY(sf)
    local layout = sf and sf:FindFirstChild("UIListLayout")
    if layout and layout.AbsoluteContentSize and type(layout.AbsoluteContentSize.Y) == "number" then
      return layout.AbsoluteContentSize.Y
    end
    return 0
  end

  local function getAbsY(sf)
    if sf and sf.AbsoluteSize and type(sf.AbsoluteSize.Y) == "number" then
      return sf.AbsoluteSize.Y
    end
    return 0
  end

  local function recycleLabel(lbl)
    if not lbl then return end
    lbl.Parent = nil
    if #labelPool < MAX_CONSOLE_POOL then
      table.insert(labelPool, lbl)
    else
      pcall(function() lbl:Destroy() end)
    end
  end

  local function acquireLabel()
    local lbl = table.remove(labelPool)
    if not lbl then
      lbl = Atlas.UI.Templates.console:Clone()
    end
    return lbl
  end

  Atlas.UI.Console.clear = function()
    for _, entry in ipairs(activeEntries) do
      if entry and entry.label then
        recycleLabel(entry.label)
      end
    end
    table.clear(activeEntries)
  end

  clearBtn.MouseButton1Click:Connect(function()
    Atlas.UI.Console.clear()
  end)

  Atlas.UI.Console.status = function(skipPersist, ...)
    local text = formatVarargs(...)
    if Atlas.State then
      Atlas.State.LastStatusText = text
      if string.sub(text, 1, 9) == "AutoProg:" or string.sub(text, 1, 17) == "Auto Progression:" then
        local clean = text:gsub("^AutoProg:%s*", ""):gsub("^Auto Progression:%s*", "")
        if clean ~= "" and not string.find(clean, "no getupvalue", 1, true) then
          Atlas.State.LastAutoProgAction = clean
        end
      end
    end
    if not (consoleScroll and consoleScroll.Parent) then
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
        pcall(Atlas.UI.Console.fileLog, "Status", text)
      end
      return
    end
    if statusLabel then
      if statusText == text then
        return
      end
      local contentY = getListContentY(consoleScroll)
      local absY = getAbsY(consoleScroll)
      local wasPinned = (consoleScroll.CanvasPosition.Y + absY) >= (contentY - 24)
      if statusPersist then
        Atlas.UI.Console.log(statusText)
      elseif Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
        pcall(Atlas.UI.Console.fileLog, "Status", text)
      end
      statusLabel.RichText = true
      statusLabel.Text = '<font color="#F5A623"><b>●</b></font> ' .. escapeRichText(text)
      statusLabel.TextWrapped = true
      statusLabel.AutomaticSize = Enum.AutomaticSize.Y
      statusLabel.Size = UDim2.new(1, -12, 0, 0)
      statusPersist = not skipPersist
      statusText = text
      if wasPinned then
        local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
        consoleScroll.CanvasPosition = Vector2.new(0, maxY)
      end
    else
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
        pcall(Atlas.UI.Console.fileLog, "Status", text)
      end
      local contentY = getListContentY(consoleScroll)
      local absY = getAbsY(consoleScroll)
      local wasPinned = (consoleScroll.CanvasPosition.Y + absY) >= (contentY - 24)
      local lbl = acquireLabel()
      lbl.Active = false
      lbl.Selectable = false
      lbl.LayoutOrder = 2
      lbl.TextColor3 = T.TextPrimary
      lbl.TextWrapped = true
      lbl.RichText = true
      lbl.AutomaticSize = Enum.AutomaticSize.Y
      lbl.Size = UDim2.new(1, -12, 0, 0)
      lbl.Text = '<font color="#F5A623"><b>●</b></font> ' .. escapeRichText(text)
      lbl.Parent = consoleScroll
      statusPersist = not skipPersist
      statusLabel = lbl
      statusText = text
      if wasPinned then
        local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
        consoleScroll.CanvasPosition = Vector2.new(0, maxY)
      end
    end
  end

  local LEVEL_BADGE_HEX = {
    Info  = { badge = "#38BDF8", tag = "INFO", text = "#F3F5F9" },
    Warn  = { badge = "#FBBF24", tag = "WARN", text = "#FDE68A" },
    Error = { badge = "#FB7185", tag = "ERR ", text = "#FECDD3" },
  }

  Atlas.UI.Console.print = function(levelArg, textColorArg, ...)
    if not (consoleScroll and consoleScroll.Parent) then
      return
    end
    local levelStr = tostring(levelArg or "Info")
    local textColor = textColorArg or T.TextPrimary
    local msg = formatVarargs(...)
    local contentY = getListContentY(consoleScroll)
    local absY = getAbsY(consoleScroll)
    local wasPinned = (consoleScroll.CanvasPosition.Y + absY) >= (contentY - 24)
    local tsStr = tostring(os.date("%X"))
    local plainPrefix = "[" .. tsStr .. "] [" .. levelStr .. "] "
    local badgeStyle = LEVEL_BADGE_HEX[levelStr] or LEVEL_BADGE_HEX.Info
    local richPrefix = '<font color="#8B95A7">[' .. tsStr .. ']</font> <font color="' .. badgeStyle.badge .. '"><b>' .. badgeStyle.tag .. '</b></font>  '
    local lines = string.split(msg, "\n")
    local whCfg = Atlas.Config and Atlas.Config.webhook
    local gates = Atlas.State and Atlas.State.Gates

    for idx, lineText in ipairs(lines) do
      local lbl = acquireLabel()
      consoleLineSeq = consoleLineSeq + 1
      lbl.Name = "ConsoleLine_" .. tostring(consoleLineSeq)
      lbl.Font = T.Fonts.Mono
      lbl.TextSize = T.Sizes.ConsoleLine
      lbl.TextColor3 = textColor
      lbl.BackgroundTransparency = 1
      lbl.Active = false
      lbl.Selectable = false
      lbl.LayoutOrder = 1
      lbl.TextWrapped = true
      lbl.RichText = true
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.TextYAlignment = Enum.TextYAlignment.Top
      lbl.AutomaticSize = Enum.AutomaticSize.Y
      lbl.Size = UDim2.new(1, -12, 0, 0)
      local escaped = escapeRichText(lineText)
      lbl.Text = (idx == 1)
        and (richPrefix .. '<font color="' .. badgeStyle.text .. '">' .. escaped .. "</font>")
        or ('<font color="' .. badgeStyle.text .. '">' .. escaped .. "</font>")
      lbl.Visible = (activeFilter == "ALL") or (activeFilter == levelStr)
      lbl.Parent = consoleScroll
      table.insert(activeEntries, {
        label = lbl,
        level = levelStr,
        plain = (idx == 1) and (plainPrefix .. lineText) or lineText,
      })

      local isDisconnected = gates and gates.disconnect
      if not isDisconnected and whCfg and whCfg.dashboard and type(whCfg.key) == "string" and whCfg.key ~= "" and gates and gates.dashboard then
        local okIso, isoDate = pcall(function()
          return DateTime.now():ToIsoDate()
        end)
        if #dashboardBuffer >= MAX_DASHBOARD_BUFFER then
          table.remove(dashboardBuffer, 1)
        end
        table.insert(dashboardBuffer, { lineText, levelStr, okIso and isoDate or tostring(os.date("!%Y-%m-%dT%H:%M:%SZ")) })
        if not dashboardLastFlush or (os.clock() - dashboardLastFlush) >= 40 or #dashboardBuffer >= 100 then
          local batch = table.clone(dashboardBuffer)
          table.clear(dashboardBuffer)
          dashboardLastFlush = os.clock()
          local payload = table.create(#batch)
          for bIdx, item in ipairs(batch) do
            local lvl = "info"
            if item[2] == "Warn" then
              lvl = "warning"
            elseif item[2] == "Error" then
              lvl = "error"
            end
            payload[bIdx] = {
              timestamp = item[3],
              log_level = lvl,
              content = item[1],
            }
          end
          if Atlas.State and type(Atlas.State.SyncCounter) == "number" and Atlas.ThreadManager and Atlas.ThreadManager.Add then
            Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
            local apiKey = whCfg.key
            local uid = tostring((Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.UserId) or 0)
            Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
              if not (Atlas.Services and Atlas.Services.HttpService and Atlas.Utils and Atlas.Utils.HttpRequest) then
                return
              end
              local req = {
                Method = "POST",
                Url = "https://api.gumtune.net/logs/batch_new",
                Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = apiKey },
                Body = Atlas.Services.HttpService:JSONEncode({ roblox_account_id = uid, logs = payload }),
              }
              Atlas.Utils.HttpRequest(req, "Failed to send logs to dashboard:")
            end)
          end
        end
      end

      if #activeEntries > MAX_CONSOLE_LINES then
        local oldest = table.remove(activeEntries, 1)
        if not isDisconnected and whCfg and whCfg.enabled and whCfg.console and type(whCfg.url) == "string" and whCfg.url ~= "" then
          if #webhookBuffer >= MAX_WEBHOOK_BUFFER then
            table.remove(webhookBuffer, 1)
          end
          table.insert(webhookBuffer, oldest.plain or (oldest.label and oldest.label.Text) or "")
          if #webhookBuffer >= 20 then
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
        recycleLabel(oldest.label)
      end
    end

    if wasPinned then
      local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
      consoleScroll.CanvasPosition = Vector2.new(0, maxY)
    end
  end

  -- Session File Logger (bounded tail + periodic flush)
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
    if #logQueue == 0 then
      return
    end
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
    if not okFlush then
      logFileBytes = MAX_LOG_BYTES + 1
    end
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
    if #logQueue >= MAX_LOG_QUEUE then
      table.remove(logQueue, 1)
    end
    table.insert(logQueue, line)
    table.insert(logTail, line)
    logTailBytes = logTailBytes + #line
    while logTailBytes > TRIM_LOG_BYTES and #logTail > 1 do
      local removed = table.remove(logTail, 1)
      logTailBytes = logTailBytes - #removed
    end
    if level == "Error" or #logQueue >= 40 then
      flushFileLog()
    end
  end

  Atlas.UI.Console.log = function(...)
    pcall(Atlas.UI.Console.fileLog, "Info", ...)
    Atlas.UI.Console.print("Info", T.TextPrimary, ...)
  end

  Atlas.UI.Console.warn = function(...)
    pcall(Atlas.UI.Console.fileLog, "Warn", ...)
    Atlas.UI.Console.print("Warn", T.Warning, ...)
  end

  Atlas.UI.Console.error = function(...)
    pcall(Atlas.UI.Console.fileLog, "Error", ...)
    Atlas.UI.Console.print("Error", T.Danger, ...)
  end

  -- --------------------------------------------------------------------------
  -- 6. Redesigned Draggable Floating Hex Mobile Toggle Button & Menu Keybind
  -- --------------------------------------------------------------------------
  local function toggleMenuVisibility()
    if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then
      return
    end
    Atlas.UI.MainFrame.Visible = not Atlas.UI.MainFrame.Visible
    if Atlas.Config.misc and Atlas.Config.misc.console and Atlas.UI.Console and Atlas.UI.Console.main then
      Atlas.UI.Console.main.Visible = Atlas.UI.MainFrame.Visible
    end
    if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] then
      pcall(function()
        Atlas.UI.ActiveBeeSelect[1].Visible = Atlas.UI.MainFrame.Visible
        if Atlas.UI.ActiveBeeSelect[1]._backdrop then
          Atlas.UI.ActiveBeeSelect[1]._backdrop.Visible = Atlas.UI.MainFrame.Visible
        end
      end)
    end
  end
  Atlas.UI.ToggleMenu = toggleMenuVisibility

  -- Direct ImageButton child of ScreenGui named "ImageButton" (exact contract for debug.lua & Android tests)
  do
    local mobileBtn = Instance.new("ImageButton")
    mobileBtn.Name = "ImageButton"
    mobileBtn.AutoButtonColor = false
    mobileBtn.BackgroundColor3 = T.BgBase
    mobileBtn.BackgroundTransparency = 0.06
    mobileBtn.BorderSizePixel = 0
    mobileBtn.Image = ""
    mobileBtn.Position = UDim2.new(0, 12, 1, -60)
    mobileBtn.Size = UDim2.fromOffset(48, 48)
    mobileBtn.ZIndex = 120
    mobileBtn.Visible = (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.mobiletoggle == true) or false
    T.ApplyCorner(mobileBtn, 14)
    local mStroke = T.ApplyStroke(mobileBtn, T.Accent, 1.5, 0.2)
    T.ApplyGradient(mobileBtn, T.Colors.CardBgAlt, T.BgBase, 135)

    local hexIcon = Instance.new("ImageLabel")
    hexIcon.Name = "HexIcon"
    hexIcon.BackgroundTransparency = 1
    hexIcon.Image = Icons.Ids.hexagon
    hexIcon.ImageColor3 = T.Accent
    hexIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    hexIcon.Position = UDim2.fromScale(0.5, 0.5)
    hexIcon.Size = UDim2.fromOffset(24, 24)
    hexIcon.ZIndex = 121
    hexIcon.Parent = mobileBtn

    local hexGlyph = Instance.new("TextLabel")
    hexGlyph.Name = "HexCenter"
    hexGlyph.BackgroundTransparency = 1
    hexGlyph.Font = T.Fonts.Heading
    hexGlyph.Text = "A"
    hexGlyph.TextColor3 = T.AccentSoft
    hexGlyph.TextSize = 11
    hexGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
    hexGlyph.Position = UDim2.fromScale(0.5, 0.5)
    hexGlyph.Size = UDim2.fromOffset(14, 14)
    hexGlyph.ZIndex = 122
    hexGlyph.Parent = mobileBtn

    table.insert(Atlas.UI.Elements.uicolor, { hexIcon, T.Accent, prop = "ImageColor3" })
    if mStroke then
      table.insert(Atlas.UI.Elements.uicolor, { mStroke, T.Accent, role = "stroke" })
    end

    local mDrag = T.CreateDragDetector(mobileBtn, false, true)
    if mDrag then
      local mStartPos = nil
      mDrag.DragStart:Connect(function(pos)
        mStartPos = pos
      end)
      mDrag.DragEnd:Connect(function(endPos)
        if not endPos or not mStartPos then
          return
        end
        if (endPos - mStartPos).Magnitude < 6 then
          toggleMenuVisibility()
        end
      end)
    else
      local mStartMouse, mStartBtnPos, mMoved = nil, nil, false
      T.BindDrag(mobileBtn, nil, {
        onStart = function(pos)
          mStartMouse = pos
          mStartBtnPos = mobileBtn.Position
          mMoved = false
        end,
        onMove = function(pos)
          if not mStartMouse or not mStartBtnPos or not pos then return end
          local delta = pos - mStartMouse
          if delta.Magnitude >= 6 then mMoved = true end
          mobileBtn.Position = UDim2.new(mStartBtnPos.X.Scale, mStartBtnPos.X.Offset + delta.X, mStartBtnPos.Y.Scale, mStartBtnPos.Y.Offset + delta.Y)
        end,
        onEnd = function()
          if not mMoved then
            toggleMenuVisibility()
          end
        end,
      })
    end
    mobileBtn.Parent = Atlas.UI.ScreenGui
  end

  if Atlas.Services.UserInputService.KeyboardEnabled then
    Atlas.ConnectionManager:Add("keybind", Atlas.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
      if gameProcessed or not input then return end
      if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then return end
      if Atlas.State and Atlas.State.CapturingMenuKey then return end
      local keyName = Atlas.Config.vars and Atlas.Config.vars.menukey
      if type(keyName) ~= "string" or keyName == "" then
        keyName = "RightControl"
      end
      local okKey, targetKey = pcall(function() return Enum.KeyCode[keyName] end)
      if not okKey or not targetKey then
        targetKey = Enum.KeyCode.RightControl
      end
      local matched = (input.KeyCode == targetKey)
      if not matched and keyName == "RightControl" then
        matched = (input.KeyCode == Enum.KeyCode.Semicolon)
      end
      if matched then
        toggleMenuVisibility()
      end
    end))
  end

  -- --------------------------------------------------------------------------
  -- 7. Rebuild Main Window Shell (Obsidian Honey Studio: 780x510, 48px Header, 172px Nav Rail)
  -- --------------------------------------------------------------------------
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
    mainW = math.min(780, math.max(580, math.floor(vp.X - 32)))
    mainH = math.min(510, math.max(380, math.floor(vp.Y - 48)))
    minW = math.min(580, mainW)
    minH = math.min(360, mainH)
  else
    mainW = math.min(620, math.max(320, math.floor(vp.X * 0.94)))
    mainH = math.min(420, math.max(240, math.floor(vp.Y * 0.84)))
    minW = math.min(320, mainW)
    minH = math.min(240, mainH)
  end
  local mainPosX = math.clamp(math.floor((vp.X - mainW) * 0.5), 8, math.max(8, math.floor(vp.X - mainW - 8)))
  local mainPosY = math.clamp(math.floor((vp.Y - mainH) * 0.5), 16, math.max(16, math.floor(vp.Y - mainH - 8)))

  mainFrame.Name = "AtlasStudioWindow"
  mainFrame.Active = true
  mainFrame.BackgroundColor3 = T.BgBase
  mainFrame.BackgroundTransparency = 0
  mainFrame.BorderSizePixel = 0
  mainFrame.ClipsDescendants = true
  mainFrame.Image = ""
  mainFrame.ScaleType = Enum.ScaleType.Crop
  mainFrame.Position = UDim2.fromOffset(mainPosX, mainPosY)
  mainFrame.Size = UDim2.fromOffset(mainW, mainH)
  mainFrame.ZIndex = 1

  T.ApplyCorner(mainFrame, T.Radius.Window)
  local outerStroke = T.ApplyStroke(mainFrame, Color3.fromRGB(54, 64, 92), 1.25, 0.12)
  if outerStroke then
    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, T.Accent),
      ColorSequenceKeypoint.new(0.28, T.Border),
      ColorSequenceKeypoint.new(0.75, T.Border),
      ColorSequenceKeypoint.new(1, T.Cyan),
    })
    strokeGrad.Rotation = 35
    strokeGrad.Parent = outerStroke
  end

  -- Background image dim scrim (named "Frame" for config.lua Window Background compatibility)
  local bgScrim = Instance.new("Frame")
  bgScrim.Name = "Frame"
  bgScrim.BackgroundColor3 = T.BgBase
  bgScrim.BackgroundTransparency = 1
  bgScrim.BorderSizePixel = 0
  bgScrim.Size = UDim2.fromScale(1, 1)
  bgScrim.ZIndex = 0
  bgScrim.Parent = mainFrame

  -- Subtle Top Ambient Honey Glow Hairline
  local ambientGlow = Instance.new("Frame")
  ambientGlow.Name = "AmbientTopGlow"
  ambientGlow.BackgroundColor3 = T.Accent
  ambientGlow.BorderSizePixel = 0
  ambientGlow.Position = UDim2.new(0, 0, 0, 0)
  ambientGlow.Size = UDim2.new(1, 0, 0, 2)
  ambientGlow.ZIndex = 6
  ambientGlow.Parent = mainFrame
  local glowGrad = Instance.new("UIGradient")
  glowGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, T.BgBase),
    ColorSequenceKeypoint.new(0.18, T.Accent),
    ColorSequenceKeypoint.new(0.5, T.AccentSoft),
    ColorSequenceKeypoint.new(0.82, T.Accent),
    ColorSequenceKeypoint.new(1, T.BgBase),
  })
  glowGrad.Parent = ambientGlow
  table.insert(Atlas.UI.Elements.uicolor, { ambientGlow, T.Accent })

  -- 48px Studio Top Header Bar (named "Bar" + title child "TextLabel" for config.lua Window Title compatibility)
  local topBar = Instance.new("Frame")
  topBar.Name = "Bar"
  topBar.BackgroundColor3 = T.Colors.TopBarBg
  topBar.BorderSizePixel = 0
  topBar.Position = UDim2.new(0, 0, 0, 0)
  topBar.Size = UDim2.new(1, 0, 0, 48)
  topBar.ZIndex = 4
  topBar.Parent = mainFrame
  local topDragZone = Instance.new("Frame")
  topDragZone.Name = "DragZone"
  topDragZone.BackgroundTransparency = 1
  topDragZone.BorderSizePixel = 0
  topDragZone.Size = UDim2.fromScale(1, 1)
  topDragZone.ZIndex = 4
  topDragZone.Parent = topBar
  attachHeaderDrag(topDragZone, mainFrame)

  local topDivider = Instance.new("Frame")
  topDivider.Name = "BottomDivider"
  topDivider.BackgroundColor3 = T.Border
  topDivider.BackgroundTransparency = 0.2
  topDivider.BorderSizePixel = 0
  topDivider.Position = UDim2.new(0, 0, 1, -1)
  topDivider.Size = UDim2.new(1, 0, 0, 1)
  topDivider.ZIndex = 5
  topDivider.Parent = topBar

  -- Left Brand Emblem (Geometric Honeycomb Tile)
  local emblem = Instance.new("Frame")
  emblem.Name = "Emblem"
  emblem.BackgroundColor3 = T.AccentDim
  emblem.BorderSizePixel = 0
  emblem.Position = UDim2.fromOffset(14, 10)
  emblem.Size = UDim2.fromOffset(28, 28)
  emblem.ZIndex = 5
  T.ApplyCorner(emblem, 8)
  local embStroke = T.ApplyStroke(emblem, T.Accent, 1, 0.35)
  emblem.Parent = topBar

  local embIcon = Instance.new("ImageLabel")
  embIcon.Name = "HexIcon"
  embIcon.BackgroundTransparency = 1
  embIcon.Image = Icons.Ids.hexagon
  embIcon.ImageColor3 = T.Accent
  embIcon.AnchorPoint = Vector2.new(0.5, 0.5)
  embIcon.Position = UDim2.fromScale(0.5, 0.5)
  embIcon.Size = UDim2.fromOffset(16, 16)
  embIcon.ZIndex = 6
  embIcon.Parent = emblem

  local embDot = Instance.new("Frame")
  embDot.Name = "CoreDot"
  embDot.AnchorPoint = Vector2.new(0.5, 0.5)
  embDot.BackgroundColor3 = T.AccentSoft
  embDot.BorderSizePixel = 0
  embDot.Position = UDim2.fromScale(0.5, 0.5)
  embDot.Size = UDim2.fromOffset(5, 5)
  embDot.ZIndex = 7
  T.ApplyCorner(embDot, 3)
  embDot.Parent = emblem

  table.insert(Atlas.UI.Elements.uicolor, { emblem, T.AccentDim, role = "dim" })
  table.insert(Atlas.UI.Elements.uicolor, { embIcon, T.Accent, prop = "ImageColor3" })
  table.insert(Atlas.UI.Elements.uicolor, { embDot, T.AccentSoft, role = "soft", prop = "BackgroundColor3" })
  if embStroke then
    table.insert(Atlas.UI.Elements.uicolor, { embStroke, T.Accent, role = "stroke" })
  end

  -- Customizable Title (MUST be named "TextLabel" directly under Bar for config.lua)
  local winTitle = Instance.new("TextLabel")
  winTitle.Name = "TextLabel"
  winTitle.BackgroundTransparency = 1
  winTitle.Font = T.Fonts.Title
  winTitle.Text = "Atlas v1.2"
  winTitle.TextColor3 = T.TextPrimary
  winTitle.TextSize = 14
  winTitle.TextXAlignment = Enum.TextXAlignment.Left
  winTitle.TextTruncate = Enum.TextTruncate.AtEnd
  winTitle.Position = UDim2.fromOffset(50, 8)
  winTitle.Size = UDim2.fromOffset(122, 18)
  winTitle.ZIndex = 5
  winTitle.Parent = topBar

  local winSub = Instance.new("TextLabel")
  winSub.Name = "SubTitle"
  winSub.BackgroundTransparency = 1
  winSub.Font = T.Fonts.Heading
  winSub.Text = "HONEY STUDIO"
  winSub.TextColor3 = T.TextSecondary
  winSub.TextSize = 9
  winSub.TextXAlignment = Enum.TextXAlignment.Left
  winSub.Position = UDim2.fromOffset(50, 27)
  winSub.Size = UDim2.fromOffset(122, 12)
  winSub.ZIndex = 5
  winSub.Parent = topBar

  -- Live Status Pill (ACTIVE / IDLE / STOPPED)
  local statusPill = Instance.new("Frame")
  statusPill.Name = "StatusPill"
  statusPill.BackgroundColor3 = T.SuccessSoft
  statusPill.BorderSizePixel = 0
  statusPill.Position = UDim2.fromOffset(180, 13)
  statusPill.Size = UDim2.fromOffset(78, 22)
  statusPill.ZIndex = 5
  T.ApplyCorner(statusPill, 11)
  local statusStroke = T.ApplyStroke(statusPill, T.Success, 1, 0.45)
  statusPill.Parent = topBar

  local statusDot = Instance.new("Frame")
  statusDot.Name = "Dot"
  statusDot.BackgroundColor3 = T.Success
  statusDot.BorderSizePixel = 0
  statusDot.Position = UDim2.fromOffset(9, 8)
  statusDot.Size = UDim2.fromOffset(6, 6)
  statusDot.ZIndex = 6
  T.ApplyCorner(statusDot, 3)
  statusDot.Parent = statusPill

  local statusPillLbl = Instance.new("TextLabel")
  statusPillLbl.Name = "Label"
  statusPillLbl.BackgroundTransparency = 1
  statusPillLbl.Font = T.Fonts.Heading
  statusPillLbl.Text = "ACTIVE"
  statusPillLbl.TextColor3 = T.Success
  statusPillLbl.TextSize = 10
  statusPillLbl.TextXAlignment = Enum.TextXAlignment.Left
  statusPillLbl.Position = UDim2.fromOffset(20, 0)
  statusPillLbl.Size = UDim2.new(1, -24, 1, 0)
  statusPillLbl.ZIndex = 6
  statusPillLbl.Parent = statusPill

  Atlas.UI.SetStatusPill = function(stateName)
    local mode = string.upper(tostring(stateName or "ACTIVE"))
    local bg, fg = T.SuccessSoft, T.Success
    if mode == "STOPPED" then
      bg, fg = T.DangerSoft, T.Danger
    elseif mode == "IDLE" then
      bg, fg = T.WarningSoft, T.Warning
    else
      mode = "ACTIVE"
    end
    statusPill.BackgroundColor3 = bg
    statusDot.BackgroundColor3 = fg
    statusPillLbl.Text = mode
    statusPillLbl.TextColor3 = fg
    if statusStroke then
      statusStroke.Color = fg
    end
  end

  -- Center Live Search / Filter Box
  local searchBox = Instance.new("Frame")
  searchBox.Name = "SearchBox"
  searchBox.BackgroundColor3 = T.BgInput
  searchBox.BorderSizePixel = 0
  searchBox.Position = UDim2.new(0, 270, 0, 9)
  searchBox.Size = UDim2.new(1, -414, 0, 30)
  searchBox.Visible = (mainW >= 520)
  searchBox.ZIndex = 5
  T.ApplyCorner(searchBox, T.Radius.Control)
  local searchStroke = T.ApplyStroke(searchBox, T.Border, 1, 0.2)
  searchBox.Parent = topBar

  local searchIcon = Instance.new("TextLabel")
  searchIcon.Name = "SearchGlyph"
  searchIcon.BackgroundTransparency = 1
  searchIcon.Font = T.Fonts.Heading
  searchIcon.Text = "⌕"
  searchIcon.TextColor3 = T.TextSecondary
  searchIcon.TextSize = 14
  searchIcon.Position = UDim2.fromOffset(9, 0)
  searchIcon.Size = UDim2.fromOffset(16, 30)
  searchIcon.ZIndex = 6
  searchIcon.Parent = searchBox

  local searchInput = Instance.new("TextBox")
  searchInput.Name = "SearchInput"
  searchInput.BackgroundTransparency = 1
  searchInput.ClearTextOnFocus = false
  searchInput.Font = T.Fonts.Body
  searchInput.PlaceholderText = "Search controls & sections..."
  searchInput.PlaceholderColor3 = T.TextMuted
  searchInput.TextColor3 = T.TextPrimary
  searchInput.TextSize = 12
  searchInput.TextXAlignment = Enum.TextXAlignment.Left
  searchInput.Text = ""
  searchInput.Position = UDim2.fromOffset(28, 0)
  searchInput.Size = UDim2.new(1, -54, 1, 0)
  searchInput.ZIndex = 6
  searchInput.Parent = searchBox

  local clearSearchBtn = Instance.new("TextButton")
  clearSearchBtn.Name = "ClearSearch"
  clearSearchBtn.AutoButtonColor = false
  clearSearchBtn.BackgroundTransparency = 1
  clearSearchBtn.BorderSizePixel = 0
  clearSearchBtn.Font = T.Fonts.Heading
  clearSearchBtn.Text = "×"
  clearSearchBtn.TextColor3 = T.TextSecondary
  clearSearchBtn.TextSize = 14
  clearSearchBtn.Position = UDim2.new(1, -24, 0, 5)
  clearSearchBtn.Size = UDim2.fromOffset(20, 20)
  clearSearchBtn.Visible = false
  clearSearchBtn.ZIndex = 6
  clearSearchBtn.Parent = searchBox

  searchInput.Focused:Connect(function()
    if searchStroke then
      searchStroke.Color = T.BorderActive
      searchStroke.Thickness = 1.3
      searchStroke.Transparency = 0
    end
  end)
  searchInput.FocusLost:Connect(function()
    if searchStroke then
      searchStroke.Color = T.Border
      searchStroke.Thickness = 1
      searchStroke.Transparency = 0.2
    end
  end)
  clearSearchBtn.MouseButton1Click:Connect(function()
    searchInput.Text = ""
  end)

  -- Right Header Action Pills: Console Toggle, Minimize, Close/Hide
  local consoleToggleBtn = Instance.new("TextButton")
  consoleToggleBtn.Name = "ConsoleBtn"
  consoleToggleBtn.AutoButtonColor = false
  consoleToggleBtn.BackgroundColor3 = T.BgSurface
  consoleToggleBtn.BorderSizePixel = 0
  consoleToggleBtn.Font = T.Fonts.Mono
  consoleToggleBtn.Text = ">_ LOG"
  consoleToggleBtn.TextColor3 = T.TextSecondary
  consoleToggleBtn.TextSize = 11
  consoleToggleBtn.Position = UDim2.new(1, -134, 0, 9)
  consoleToggleBtn.Size = UDim2.fromOffset(56, 30)
  consoleToggleBtn.ZIndex = 5
  T.ApplyCorner(consoleToggleBtn, T.Radius.Control)
  local consoleToggleStroke = T.ApplyStroke(consoleToggleBtn, T.Border, 1, 0.25)
  consoleToggleBtn.Parent = topBar

  local function syncConsoleBtnState()
    local isOpen = (consoleFrame and consoleFrame.Visible == true)
    consoleToggleBtn.BackgroundColor3 = isOpen and T.AccentDim or T.BgSurface
    consoleToggleBtn.TextColor3 = isOpen and T.Accent or T.TextSecondary
    if consoleToggleStroke then
      consoleToggleStroke.Color = isOpen and T.Accent or T.Border
      consoleToggleStroke.Transparency = isOpen and 0.35 or 0.25
    end
  end
  Atlas.UI._syncConsoleButton = syncConsoleBtnState

  consoleToggleBtn.MouseButton1Click:Connect(function()
    local nextVis = not consoleFrame.Visible
    consoleFrame.Visible = nextVis
    if Atlas.Config and Atlas.Config.misc then
      Atlas.Config.misc.console = nextVis
    end
    if Atlas.UI.Elements and Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console then
      pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.debug.console, nextVis, true)
    end
    syncConsoleBtnState()
  end)

  local minimizeBtn = Instance.new("TextButton")
  minimizeBtn.Name = "MinimizeBtn"
  minimizeBtn.AutoButtonColor = false
  minimizeBtn.BackgroundColor3 = T.BgSurface
  minimizeBtn.BorderSizePixel = 0
  minimizeBtn.Font = T.Fonts.Heading
  minimizeBtn.Text = "—"
  minimizeBtn.TextColor3 = T.TextSecondary
  minimizeBtn.TextSize = 12
  minimizeBtn.Position = UDim2.new(1, -72, 0, 9)
  minimizeBtn.Size = UDim2.fromOffset(30, 30)
  minimizeBtn.ZIndex = 5
  T.ApplyCorner(minimizeBtn, T.Radius.Control)
  T.ApplyStroke(minimizeBtn, T.Border, 1, 0.25)
  minimizeBtn.Parent = topBar

  local closeWinBtn = Instance.new("TextButton")
  closeWinBtn.Name = "CloseBtn"
  closeWinBtn.AutoButtonColor = false
  closeWinBtn.BackgroundColor3 = T.BgSurface
  closeWinBtn.BorderSizePixel = 0
  closeWinBtn.Font = T.Fonts.Heading
  closeWinBtn.Text = "×"
  closeWinBtn.TextColor3 = T.TextSecondary
  closeWinBtn.TextSize = 15
  closeWinBtn.Position = UDim2.new(1, -36, 0, 9)
  closeWinBtn.Size = UDim2.fromOffset(30, 30)
  closeWinBtn.ZIndex = 5
  T.ApplyCorner(closeWinBtn, T.Radius.Control)
  local closeWinStroke = T.ApplyStroke(closeWinBtn, T.Border, 1, 0.25)
  closeWinBtn.Parent = topBar

  closeWinBtn.MouseEnter:Connect(function()
    closeWinBtn.BackgroundColor3 = T.DangerSoft
    closeWinBtn.TextColor3 = T.Danger
    if closeWinStroke then closeWinStroke.Color = T.Danger end
  end)
  closeWinBtn.MouseLeave:Connect(function()
    closeWinBtn.BackgroundColor3 = T.BgSurface
    closeWinBtn.TextColor3 = T.TextSecondary
    if closeWinStroke then closeWinStroke.Color = T.Border end
  end)
  closeWinBtn.MouseButton1Click:Connect(function()
    toggleMenuVisibility()
  end)

  -- 172px Left Categorized Nav Rail (136px on narrow mobile screens)
  local railWidth = isDesktop and 172 or 136
  local navRail = Instance.new("Frame")
  navRail.Name = "NavRail"
  navRail.BackgroundColor3 = T.BgRail
  navRail.BorderSizePixel = 0
  navRail.ClipsDescendants = true
  navRail.Position = UDim2.new(0, 0, 0, 48)
  navRail.Size = UDim2.new(0, railWidth, 1, -48)
  navRail.ZIndex = 2
  navRail.Parent = mainFrame

  local railDivider = Instance.new("Frame")
  railDivider.Name = "RightDivider"
  railDivider.BackgroundColor3 = T.Border
  railDivider.BackgroundTransparency = 0.22
  railDivider.BorderSizePixel = 0
  railDivider.Position = UDim2.new(1, -1, 0, 0)
  railDivider.Size = UDim2.new(0, 1, 1, 0)
  railDivider.ZIndex = 3
  railDivider.Parent = navRail

  local navScroll = Instance.new("ScrollingFrame")
  navScroll.Name = "NavScroll"
  navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  navScroll.BackgroundTransparency = 1
  navScroll.BorderSizePixel = 0
  navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
  navScroll.ScrollBarThickness = 2
  navScroll.ScrollBarImageColor3 = T.Border
  navScroll.ScrollBarImageTransparency = 0.35
  navScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  navScroll.Position = UDim2.new(0, 0, 0, 0)
  navScroll.Size = UDim2.new(1, -1, 1, 0)
  navScroll.ZIndex = 2
  navScroll.Parent = navRail
  _R[87] = navScroll

  local navPad = Instance.new("UIPadding")
  navPad.PaddingTop = UDim.new(0, 6)
  navPad.PaddingBottom = UDim.new(0, 6)
  navPad.PaddingLeft = UDim.new(0, isDesktop and 8 or 6)
  navPad.PaddingRight = UDim.new(0, isDesktop and 8 or 6)
  navPad.Parent = navScroll

  local navList = Instance.new("UIListLayout")
  navList.SortOrder = Enum.SortOrder.LayoutOrder
  navList.Padding = UDim.new(0, 2)
  navList.Parent = navScroll

  -- Responsive Bento Content Canvas Host
  local contentHost = Instance.new("Frame")
  contentHost.Name = "ContentHost"
  contentHost.BackgroundTransparency = 1
  contentHost.BorderSizePixel = 0
  contentHost.ClipsDescendants = true
  contentHost.Position = UDim2.new(0, railWidth, 0, 48)
  contentHost.Size = UDim2.new(1, -railWidth, 1, -48)
  contentHost.ZIndex = 1
  contentHost.Parent = mainFrame

  -- Store sizing & shell refs for library.lua
  _R[88] = Vector2.new(minW, minH)
  _R[89] = Vector2.new(mainW, mainH)
  Atlas.UI._topBar = topBar
  Atlas.UI._winTitle = winTitle
  Atlas.UI._statusPill = statusPill
  Atlas.UI._statusPillLabel = statusPillLbl
  Atlas.UI._navRail = navRail
  Atlas.UI._navScroll = navScroll
  Atlas.UI._navPad = navPad
  Atlas.UI._contentHost = contentHost
  Atlas.UI._searchBox = searchBox
  Atlas.UI._searchInput = searchInput
  Atlas.UI._clearSearchBtn = clearSearchBtn
  Atlas.UI._minimizeBtn = minimizeBtn
  Atlas.UI._railWidth = railWidth
  Atlas.UI._isMinimized = false
  return
end
