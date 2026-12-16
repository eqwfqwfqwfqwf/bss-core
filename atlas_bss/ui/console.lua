-- ============================================================================
-- Atlas BSS :: ui/console.lua
-- Obsidian Honey Studio v3 — Roblox-Native Visual Craft Design System
-- (5 Live Roblox FontFace Packs, 8 Curated Studio Themes, 55+ Verified Lucide
--  & BSS Icons, Gradient Rim Lighting, Glass Specular Highlights, Tactile
--  Widgets 2.0, UICorner-Safe Shell & Floating NavRail, Studio Console)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  -- --------------------------------------------------------------------------
  -- Safe Helpers
  -- --------------------------------------------------------------------------
  local function resolveEnumFont(name, fallbackName)
    local ok, f = pcall(function() return Enum.Font[name] end)
    if ok and f ~= nil then
      return f
    end
    local ok2, f2 = pcall(function() return Enum.Font[fallbackName or "BuilderSans"] end)
    if ok2 and f2 ~= nil then
      return f2
    end
    return Enum.Font.SourceSans
  end

  local function makeFontFace(familyName, weightName, fallbackEnum)
    local face = nil
    if type(Font) == "table" or type(Font) == "userdata" then
      local ok, f = pcall(function()
        local w = (Enum and Enum.FontWeight and Enum.FontWeight[weightName]) or Enum.FontWeight.Regular
        return Font.new("rbxasset://fonts/families/" .. familyName .. ".json", w, Enum.FontStyle.Normal)
      end)
      if ok and f ~= nil then
        face = f
      end
    end
    return face, resolveEnumFont(fallbackEnum, "BuilderSans")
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
  -- 1. Obsidian Honey Studio v2 Design System (Atlas.UI.Theme)
  -- --------------------------------------------------------------------------
  local T = Atlas.UI.Theme or {}
  Atlas.UI.Theme = T
  T.FindChild = findDirectChild

  -- Layered dark elevation palette (Obsidian Honey default)
  T.BgBase        = Color3.fromRGB(10, 13, 20)   -- #0A0D14 Window obsidian canvas
  T.BgRail        = Color3.fromRGB(16, 20, 31)   -- #10141F Floating inset sidebar
  T.BgCard        = Color3.fromRGB(18, 23, 35)   -- #121723 Bento section & KPI cards
  T.BgSubCard     = Color3.fromRGB(22, 28, 42)   -- #161C2A Nested KPI / studio sub-cards
  T.BgSurface     = Color3.fromRGB(26, 33, 49)   -- #1A2131 Buttons, tracks, pills
  T.BgHover       = Color3.fromRGB(34, 43, 64)   -- #222B40 Interactive hover state
  T.BgInput       = Color3.fromRGB(11, 14, 23)   -- #0B0E17 Recessed inputs, console, tracks
  T.Border        = Color3.fromRGB(35, 43, 64)   -- #232B40 Crisp inner hairline stroke
  T.BorderSubtle  = Color3.fromRGB(26, 33, 51)   -- #1A2133 Subtle dividers
  T.BorderActive  = Color3.fromRGB(245, 166, 35) -- #F5A623 Focused/active honey rim
  T.Accent        = Color3.fromRGB(245, 166, 35) -- #F5A623 Warm Honey Gold
  T.AccentSoft    = Color3.fromRGB(255, 189, 89) -- #FFBD59 Bright Honey Highlight
  T.AccentDark    = Color3.fromRGB(191, 125, 22) -- #BF7D16 Deep Amber
  T.AccentDim     = Color3.fromRGB(46, 35, 18)   -- #2E2312 Tinted honey badge fill
  T.Cyan          = Color3.fromRGB(56, 189, 248) -- #38BDF8 Sky telemetry accent
  T.Success       = Color3.fromRGB(52, 211, 153) -- #34D399 Emerald running/ok
  T.SuccessSoft   = Color3.fromRGB(16, 46, 38)
  T.Danger        = Color3.fromRGB(251, 113, 133)-- #FB7185 Rose danger/stop
  T.DangerSoft    = Color3.fromRGB(52, 20, 29)
  T.Warning       = Color3.fromRGB(251, 191, 36) -- #FBBF24 Amber warning
  T.WarningSoft   = Color3.fromRGB(50, 39, 17)
  T.InfoSoft      = Color3.fromRGB(16, 38, 56)
  T.TextPrimary   = Color3.fromRGB(244, 246, 250)-- #F4F6FA Crisp primary text
  T.TextSecondary = Color3.fromRGB(168, 179, 200)-- #A8B3C8 High-readability secondary text
  T.TextMuted     = Color3.fromRGB(132, 145, 171)-- #8491AB WCAG-AA (>=5.3:1) muted caption/placeholder
  T.TextOnAccent  = Color3.fromRGB(12, 15, 22)   -- #0C0F16 High-contrast text on Honey button

  T.Colors = {
    WindowBg      = T.BgBase,
    TopBarBg      = Color3.fromRGB(13, 17, 26),
    SidebarBg     = T.BgRail,
    CardBg        = T.BgCard,
    CardBgAlt     = T.BgSubCard,
    SurfaceBg     = T.BgSurface,
    InputBg       = T.BgInput,
    HoverBg       = T.BgHover,
    ActiveRowBg   = Color3.fromRGB(28, 35, 52),
    OverlayBg     = Color3.fromRGB(5, 7, 11),
    Border        = T.Border,
    BorderSubtle  = T.BorderSubtle,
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

  -- 8 Curated Studio Theme Presets (all WCAG-AA verified)
  T.Presets = {
    ["Obsidian Honey"] = {
      BgBase = Color3.fromRGB(10, 13, 20), BgRail = Color3.fromRGB(16, 20, 31),
      BgCard = Color3.fromRGB(18, 23, 35), BgSubCard = Color3.fromRGB(22, 28, 42),
      BgSurface = Color3.fromRGB(26, 33, 49), BgHover = Color3.fromRGB(34, 43, 64),
      BgInput = Color3.fromRGB(11, 14, 23), Border = Color3.fromRGB(35, 43, 64),
      BorderSubtle = Color3.fromRGB(26, 33, 51), Accent = Color3.fromRGB(245, 166, 35),
    },
    ["Midnight Cyan"] = {
      BgBase = Color3.fromRGB(9, 13, 22), BgRail = Color3.fromRGB(14, 20, 34),
      BgCard = Color3.fromRGB(17, 24, 41), BgSubCard = Color3.fromRGB(21, 30, 50),
      BgSurface = Color3.fromRGB(24, 34, 56), BgHover = Color3.fromRGB(32, 45, 72),
      BgInput = Color3.fromRGB(10, 14, 24), Border = Color3.fromRGB(33, 46, 74),
      BorderSubtle = Color3.fromRGB(23, 34, 56), Accent = Color3.fromRGB(56, 189, 248),
    },
    ["Emerald Slate"] = {
      BgBase = Color3.fromRGB(10, 16, 18), BgRail = Color3.fromRGB(15, 24, 27),
      BgCard = Color3.fromRGB(18, 29, 33), BgSubCard = Color3.fromRGB(22, 35, 40),
      BgSurface = Color3.fromRGB(25, 39, 45), BgHover = Color3.fromRGB(33, 51, 58),
      BgInput = Color3.fromRGB(11, 17, 19), Border = Color3.fromRGB(34, 52, 59),
      BorderSubtle = Color3.fromRGB(24, 38, 44), Accent = Color3.fromRGB(52, 211, 153),
    },
    ["Crimson Velvet"] = {
      BgBase = Color3.fromRGB(17, 11, 16), BgRail = Color3.fromRGB(24, 16, 23),
      BgCard = Color3.fromRGB(30, 20, 29), BgSubCard = Color3.fromRGB(37, 24, 36),
      BgSurface = Color3.fromRGB(43, 28, 42), BgHover = Color3.fromRGB(55, 36, 54),
      BgInput = Color3.fromRGB(18, 12, 17), Border = Color3.fromRGB(62, 41, 60),
      BorderSubtle = Color3.fromRGB(46, 30, 45), Accent = Color3.fromRGB(251, 113, 133),
    },
    ["Nordic Mono"] = {
      BgBase = Color3.fromRGB(13, 15, 18), BgRail = Color3.fromRGB(19, 22, 27),
      BgCard = Color3.fromRGB(23, 27, 34), BgSubCard = Color3.fromRGB(28, 33, 41),
      BgSurface = Color3.fromRGB(33, 39, 49), BgHover = Color3.fromRGB(43, 50, 63),
      BgInput = Color3.fromRGB(14, 17, 21), Border = Color3.fromRGB(46, 54, 68),
      BorderSubtle = Color3.fromRGB(33, 39, 50), Accent = Color3.fromRGB(148, 163, 184),
    },
    ["Royal Amethyst"] = {
      BgBase = Color3.fromRGB(12, 11, 23), BgRail = Color3.fromRGB(18, 16, 34),
      BgCard = Color3.fromRGB(22, 20, 42), BgSubCard = Color3.fromRGB(28, 25, 52),
      BgSurface = Color3.fromRGB(34, 30, 62), BgHover = Color3.fromRGB(45, 40, 80),
      BgInput = Color3.fromRGB(13, 12, 25), Border = Color3.fromRGB(52, 46, 88),
      BorderSubtle = Color3.fromRGB(37, 33, 66), Accent = Color3.fromRGB(167, 139, 250),
    },
    ["Sakura Dusk"] = {
      BgBase = Color3.fromRGB(20, 14, 22), BgRail = Color3.fromRGB(28, 19, 31),
      BgCard = Color3.fromRGB(34, 23, 38), BgSubCard = Color3.fromRGB(42, 28, 47),
      BgSurface = Color3.fromRGB(50, 34, 56), BgHover = Color3.fromRGB(64, 44, 72),
      BgInput = Color3.fromRGB(21, 15, 24), Border = Color3.fromRGB(72, 49, 80),
      BorderSubtle = Color3.fromRGB(54, 37, 61), Accent = Color3.fromRGB(244, 114, 182),
    },
    ["Amber Espresso"] = {
      BgBase = Color3.fromRGB(18, 15, 12), BgRail = Color3.fromRGB(26, 21, 17),
      BgCard = Color3.fromRGB(32, 26, 21), BgSubCard = Color3.fromRGB(40, 32, 26),
      BgSurface = Color3.fromRGB(48, 39, 31), BgHover = Color3.fromRGB(62, 50, 40),
      BgInput = Color3.fromRGB(19, 16, 13), Border = Color3.fromRGB(72, 58, 46),
      BorderSubtle = Color3.fromRGB(53, 43, 34), Accent = Color3.fromRGB(251, 146, 60),
    },
  }
  T.PresetOrder = {
    "Obsidian Honey", "Midnight Cyan", "Emerald Slate", "Crimson Velvet",
    "Nordic Mono", "Royal Amethyst", "Sakura Dusk", "Amber Espresso",
  }
  T.ActivePreset = "Obsidian Honey"

  -- 5 Curated Roblox-Native Font Packs (Context7 Engine API verified — zero deprecated Gotham)
  T.FontPacks = {
    ["Studio Modern"] = {
      Display = { "BuilderExtended", "Bold",     "BuilderSansExtraBold" },
      Title   = { "BuilderSans",     "Bold",     "BuilderSansBold" },
      Heading = { "BuilderSans",     "SemiBold", "BuilderSansBold" },
      Medium  = { "BuilderSans",     "Medium",   "BuilderSansMedium" },
      Body    = { "BuilderSans",     "Regular",  "BuilderSans" },
      Mono    = { "BuilderMono",     "Bold",     "RobotoMono" },
      MonoReg = { "BuilderMono",     "Regular",  "RobotoMono" },
    },
    ["Luxury Sans"] = {
      Display = { "Montserrat", "ExtraBold", "BuilderSansExtraBold" },
      Title   = { "Montserrat", "Bold",      "BuilderSansBold" },
      Heading = { "Montserrat", "SemiBold",  "BuilderSansBold" },
      Medium  = { "Montserrat", "Medium",    "BuilderSansMedium" },
      Body    = { "Montserrat", "Regular",   "BuilderSans" },
      Mono    = { "RobotoMono", "Medium",    "RobotoMono" },
      MonoReg = { "RobotoMono", "Regular",   "RobotoMono" },
    },
    ["Soft Rounded"] = {
      Display = { "Nunito",      "ExtraBold", "Nunito" },
      Title   = { "Nunito",      "Bold",      "Nunito" },
      Heading = { "Nunito",      "SemiBold",  "Nunito" },
      Medium  = { "Nunito",      "Medium",    "Nunito" },
      Body    = { "Nunito",      "Regular",   "Nunito" },
      Mono    = { "BuilderMono", "Bold",      "RobotoMono" },
      MonoReg = { "BuilderMono", "Regular",   "RobotoMono" },
    },
    ["Tech Humanist"] = {
      Display = { "Ubuntu",      "Bold",    "Ubuntu" },
      Title   = { "Ubuntu",      "Bold",    "Ubuntu" },
      Heading = { "Ubuntu",      "Medium",  "Ubuntu" },
      Medium  = { "Ubuntu",      "Medium",  "Ubuntu" },
      Body    = { "Ubuntu",      "Regular", "Ubuntu" },
      Mono    = { "Inconsolata", "Bold",    "Code" },
      MonoReg = { "Inconsolata", "Regular", "Code" },
    },
    ["Clean Geometric"] = {
      Display = { "JosefinSans", "Bold",     "JosefinSans" },
      Title   = { "JosefinSans", "Bold",     "JosefinSans" },
      Heading = { "JosefinSans", "SemiBold", "JosefinSans" },
      Medium  = { "JosefinSans", "Medium",   "JosefinSans" },
      Body    = { "JosefinSans", "Regular",  "JosefinSans" },
      Mono    = { "RobotoMono",  "Medium",   "RobotoMono" },
      MonoReg = { "RobotoMono",  "Regular",  "RobotoMono" },
    },
  }
  T.FontPackOrder = { "Studio Modern", "Luxury Sans", "Soft Rounded", "Tech Humanist", "Clean Geometric" }
  T.ActiveFontPack = "Studio Modern"
  T._fontBindings = T._fontBindings or setmetatable({}, { __mode = "k" })

  T.FontFaces = {}
  T.Fonts = {}

  local function rebuildFontPackTables(packName)
    local pack = T.FontPacks[packName] or T.FontPacks["Studio Modern"]
    local resolvedName = T.FontPacks[packName] and packName or "Studio Modern"
    T.ActiveFontPack = resolvedName
    local roles = { "Display", "Title", "Heading", "Medium", "Body", "Mono", "MonoReg" }
    for _, role in ipairs(roles) do
      local spec = pack[role] or pack.Body
      local face, enumF = makeFontFace(spec[1], spec[2], spec[3])
      T.FontFaces[role] = face
      T.Fonts[role] = enumF
    end
    T.FontFaces.SemiBold = T.FontFaces.Heading
    T.Fonts.SemiBold = T.Fonts.Heading
  end
  rebuildFontPackTables("Studio Modern")

  local function assignFontRole(guiObj, roleKey)
    local key = roleKey or "Body"
    local enumF = T.Fonts[key] or T.Fonts.Body
    local faceF = T.FontFaces[key] or T.FontFaces.Body
    pcall(function() guiObj.Font = enumF end)
    if faceF ~= nil then
      pcall(function() guiObj.FontFace = faceF end)
    end
  end

  T.ApplyFont = function(guiObj, roleKey)
    if not guiObj then return guiObj end
    local key = roleKey or "Body"
    T._fontBindings[guiObj] = key
    assignFontRole(guiObj, key)
    return guiObj
  end

  T.ApplyFontPack = function(packName)
    if type(packName) ~= "string" or not T.FontPacks[packName] then
      return false
    end
    rebuildFontPackTables(packName)
    for guiObj, roleKey in pairs(T._fontBindings) do
      if guiObj and not (T._destroyedInsts and T._destroyedInsts[guiObj]) then
        assignFontRole(guiObj, roleKey)
      end
    end
    return true
  end

  -- True Roblox-Native Legible Type Scale (all clean integers >= 11px)
  T.Sizes = {
    WindowTitle   = 16,
    HeroMetric    = 20,
    SectionHeader = 14,
    CardHeader    = 12,
    Control       = 13,
    Label         = 13,
    SubLabel      = 12,
    Badge         = 11,
    Tiny          = 11,
    NavItem       = 13,
    ConsoleLine   = 13,
  }

  T.Radius = {
    Window  = 14,
    Rail    = 10,
    Section = 10,
    Card    = 8,
    Control = 8,
    Small   = 6,
    Pill    = UDim.new(1, 0),
  }

  -- Smooth Tween helper: animates on live Roblox userdata Instances, snaps cleanly on offline mocks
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

  T.ApplyStroke = function(inst, color, thickness, transparency)
    if not inst then return nil end
    local s = findDirectChild(inst, nil, "UIStroke") or Instance.new("UIStroke")
    s.Color = color or T.Border
    s.Thickness = tonumber(thickness) or 1
    s.Transparency = (transparency ~= nil) and transparency or 0.25
    pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    s.Parent = inst
    return s
  end

  T.ApplyGradient = function(inst, topColor, bottomColor, rotation)
    if not inst then return nil end
    local g = findDirectChild(inst, nil, "UIGradient") or Instance.new("UIGradient")
    g.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, topColor or Color3.fromRGB(255, 255, 255)),
      ColorSequenceKeypoint.new(1, bottomColor or Color3.fromRGB(234, 234, 234)),
    })
    g.Rotation = tonumber(rotation) or 90
    g.Parent = inst
    return g
  end

  -- Luminous Gradient Rim-Lighting Stroke (UIStroke + child UIGradient — Context7 Engine API verified)
  T.ApplyRimStroke = function(inst, accentCol, borderCol, thickness, transparency, rotation)
    if not inst then return nil, nil end
    local s = findDirectChild(inst, nil, "UIStroke") or Instance.new("UIStroke")
    s.Color = Color3.new(1, 1, 1)
    s.Thickness = tonumber(thickness) or 1
    s.Transparency = (transparency ~= nil) and transparency or 0.16
    pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    s.Parent = inst
    local g = findDirectChild(s, nil, "UIGradient") or Instance.new("UIGradient")
    local ac = accentCol or T.Accent
    local bc = borderCol or T.Border
    g.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, ac),
      ColorSequenceKeypoint.new(0.38, bc),
      ColorSequenceKeypoint.new(1, bc),
    })
    g.Rotation = tonumber(rotation) or 135
    g.Parent = s
    if not accentCol and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { g, T.Accent, role = "rimGrad" })
    end
    return s, g
  end

  -- Subtle 1px Top Glass Specular Catchlight (only attach to non-UIListLayout containers)
  T.ApplyTopSpec = function(parent, transparency, insetPx, zIndex)
    if not parent then return nil end
    local existing = findDirectChild(parent, "TopSpecHighlight", "Frame")
    if existing then return existing end
    local inset = tonumber(insetPx) or 16
    local spec = Instance.new("Frame")
    spec.Name = "TopSpecHighlight"
    spec.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    spec.BackgroundTransparency = (transparency ~= nil) and transparency or 0.90
    spec.BorderSizePixel = 0
    spec.Position = UDim2.new(0, inset, 0, 1)
    spec.Size = UDim2.new(1, -inset * 2, 0, 1)
    spec.ZIndex = tonumber(zIndex) or 3
    if type(NumberSequence) == "table" or type(NumberSequence) == "userdata" then
      pcall(function()
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
          NumberSequenceKeypoint.new(0, 1),
          NumberSequenceKeypoint.new(0.25, 0.15),
          NumberSequenceKeypoint.new(0.5, 0),
          NumberSequenceKeypoint.new(0.75, 0.15),
          NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = spec
      end)
    end
    spec.Parent = parent
    return spec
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
    local function readRawGuiInset()
      local inset = Vector2.new(0, 0)
      pcall(function()
        local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
        if gs and type(gs.GetGuiInset) == "function" then
          local okI, topL = pcall(gs.GetGuiInset, gs)
          if okI and topL then inset = topL end
        end
      end)
      return inset
    end
    -- Normalize BOTH UIDragDetector and UIS fallback into GuiBase2d.AbsolutePosition (CoreUISafeInsets) space:
    -- UIDragDetector delivers viewport-space coords (AbsolutePosition + GuiInset); UIS InputObject.Position is already in AbsolutePosition space.
    if drag then
      local function toAbsSpace(pos)
        if not pos then return pos end
        local ins = readRawGuiInset()
        return Vector2.new(pos.X - ins.X, pos.Y - ins.Y)
      end
      if type(cbs.onStart) == "function" then
        pcall(function() drag.DragStart:Connect(function(pos) cbs.onStart(toAbsSpace(pos)) end) end)
      end
      if type(cbs.onMove) == "function" then
        pcall(function() drag.DragContinue:Connect(function(pos) cbs.onMove(toAbsSpace(pos)) end) end)
      end
      if type(cbs.onEnd) == "function" then
        pcall(function() drag.DragEnd:Connect(function(pos) cbs.onEnd(toAbsSpace(pos)) end) end)
      end
      return
    end
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if not uis then return end
    local dragging = false
    local activeInput = nil
    local moveConn = nil
    local endConn = nil
    local function detachDragConns(fireEnd, endPos)
      dragging = false
      activeInput = nil
      if moveConn then pcall(function() moveConn:Disconnect() end); moveConn = nil end
      if endConn then pcall(function() endConn:Disconnect() end); endConn = nil end
      if fireEnd and type(cbs.onEnd) == "function" then
        cbs.onEnd(endPos)
      end
    end
    pcall(function()
      handle.InputBegan:Connect(function(inp)
        if not inp then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
          detachDragConns(false)
          dragging = true
          activeInput = inp
          local p = Vector2.new(inp.Position.X, inp.Position.Y)
          moveConn = uis.InputChanged:Connect(function(mInp)
            if not dragging or not mInp then return end
            if not handle.Parent then
              detachDragConns(true, p)
              return
            end
            local mut = mInp.UserInputType
            if mut == Enum.UserInputType.MouseMovement or (mut == Enum.UserInputType.Touch and mInp == activeInput) then
              local mp = Vector2.new(mInp.Position.X, mInp.Position.Y)
              if type(cbs.onMove) == "function" then cbs.onMove(mp) end
            end
          end)
          endConn = uis.InputEnded:Connect(function(eInp)
            if not dragging or not eInp then return end
            local eut = eInp.UserInputType
            if eInp == activeInput or (activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1 and eut == Enum.UserInputType.MouseButton1) then
              local ep = Vector2.new(eInp.Position.X, eInp.Position.Y)
              detachDragConns(true, ep)
            end
          end)
          if type(cbs.onStart) == "function" then cbs.onStart(p) end
        end
      end)
      if handle.Destroying then
        pcall(function()
          handle.Destroying:Connect(function()
            if dragging then detachDragConns(true) else detachDragConns(false) end
          end)
        end)
      end
      if handle.AncestryChanged then
        pcall(function()
          handle.AncestryChanged:Connect(function(_, par)
            if par == nil then
              if dragging then detachDragConns(true) else detachDragConns(false) end
            end
          end)
        end)
      end
    end)
  end

  local function getSafeTopInset()
    local sg = Atlas.UI and Atlas.UI.ScreenGui
    local ignoreIns = sg and (sg.IgnoreGuiInset == true or (Enum and Enum.ScreenInsets and sg.ScreenInsets == Enum.ScreenInsets.None))
    if not ignoreIns then
      return 0
    end
    local okG, gs = pcall(function()
      return Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
    end)
    if okG and gs and type(gs.GetGuiInset) == "function" then
      local okI, topLeft = pcall(gs.GetGuiInset, gs)
      if okI and topLeft and type(topLeft.Y) == "number" and topLeft.Y > 0 then
        return math.floor(topLeft.Y)
      end
    end
    return 0
  end
  T.GetSafeTopInset = getSafeTopInset

  T._destroyedInsts = T._destroyedInsts or setmetatable({}, { __mode = "k" })
  T.MarkDestroyed = function(inst)
    if inst then
      T._destroyedInsts[inst] = true
    end
  end

  local function hasCustomColor(inst)
    if not inst then return false end
    local ok, val = pcall(function()
      return type(inst.GetAttribute) == "function" and inst:GetAttribute("CustomColor") == true
    end)
    return ok and val == true
  end

  T._roleBindings = T._roleBindings or {}
  T.BindRole = function(inst, prop, tokenKey, toggleObj)
    if inst and prop and tokenKey then
      table.insert(T._roleBindings, { inst, prop, tokenKey, toggleObj })
    end
    return inst
  end

  T.ApplyCardStyle = function(frame, opts)
    if not frame then return frame end
    opts = opts or {}
    local bgCol = opts.Bg or T.BgSubCard
    frame.BackgroundColor3 = bgCol
    frame.BorderSizePixel = 0
    local bgRole = opts.BgRole
    if not bgRole then
      if not opts.Bg or opts.Bg == T.BgSubCard then
        bgRole = "BgSubCard"
      elseif opts.Bg == T.BgCard then
        bgRole = "BgCard"
      elseif opts.Bg == T.BgInput then
        bgRole = "BgInput"
      elseif opts.Bg == T.BgSurface then
        bgRole = "BgSurface"
      elseif opts.Bg == T.BgBase then
        bgRole = "BgBase"
      elseif opts.Bg == T.BgRail then
        bgRole = "BgRail"
      end
    end
    if bgRole then
      T.BindRole(frame, "BackgroundColor3", bgRole)
    end
    T.ApplyCorner(frame, opts.Radius or T.Radius.Card)
    local st = T.ApplyStroke(frame, opts.Border or T.Border, opts.StrokeThickness or 1, opts.StrokeTransparency or 0.25)
    if st then
      local borderRole = opts.BorderRole
      if not borderRole then
        if not opts.Border or opts.Border == T.Border then
          borderRole = "Border"
        elseif opts.Border == T.BorderSubtle then
          borderRole = "BorderSubtle"
        end
      end
      if borderRole then
        T.BindRole(st, "Color", borderRole)
      end
    end
    if opts.Gradient then
      -- Light neutral multiplicative top-to-bottom sheen stays clean across both cool and warm Studio themes
      T.ApplyGradient(
        frame,
        opts.GradientTop or Color3.fromRGB(255, 255, 255),
        opts.GradientBottom or Color3.fromRGB(234, 234, 234),
        opts.GradientRotation or 90
      )
    end
    if opts.Padding then
      local p = tonumber(opts.Padding) or 10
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
      lay.Padding = UDim.new(0, tonumber(opts.LayoutPadding) or 6)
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

  T.CreateBadge = function(parent, text, variantOrBg, textColor, width, fontRole)
    local bg, fg, strokeCol = T.BgSurface, T.TextSecondary, T.Border
    local variantKey = (type(variantOrBg) == "string") and string.lower(variantOrBg) or nil
    if variantKey and BADGE_VARIANTS[variantKey] then
      bg, fg, strokeCol = BADGE_VARIANTS[variantKey]()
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
    b.ClipsDescendants = true
    T.ApplyFont(b, fontRole or "Heading")
    b.Text = tostring(text or "")
    b.TextColor3 = fg
    b.TextSize = T.Sizes.Badge
    b.TextXAlignment = Enum.TextXAlignment.Center
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.Position = UDim2.new(1, -w, 0.5, -10)
    b.Size = UDim2.fromOffset(w, 20)
    T.ApplyCorner(b, 6)
    local bStroke = T.ApplyStroke(b, strokeCol, 1, 0.5)
    if variantKey == "neutral" or variantOrBg == nil then
      T.BindRole(b, "BackgroundColor3", "BgSurface")
      if bStroke then T.BindRole(bStroke, "Color", "Border") end
    elseif (variantKey == "accent" or variantKey == "gold") and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { b, T.AccentDim, role = "dim" })
      if not textColor then
        table.insert(Atlas.UI.Elements.uicolor, { b, T.Accent, prop = "TextColor3" })
      end
      if bStroke then
        table.insert(Atlas.UI.Elements.uicolor, { bStroke, T.Accent, role = "stroke" })
      end
    end
    if parent then b.Parent = parent end
    return b
  end

  T.CreateProgressBar = function(parent, opts)
    opts = opts or {}
    local h = tonumber(opts.Height) or 8
    local track = Instance.new("Frame")
    track.Name = opts.Name or "ProgressTrack"
    track.BackgroundColor3 = opts.TrackColor or T.BgInput
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.LayoutOrder = opts.Order or 0
    track.Size = UDim2.new(1, 0, 0, h)
    T.ApplyCorner(track, math.max(3, math.floor(h / 2)))
    if not opts.TrackColor then
      T.BindRole(track, "BackgroundColor3", "BgInput")
    end
    if parent then track.Parent = track.Parent or parent end

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.BackgroundColor3 = opts.Color or T.Accent
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    T.ApplyCorner(fill, math.max(3, math.floor(h / 2)))
    T.ApplyGradient(fill, Color3.fromRGB(255, 255, 255), Color3.fromRGB(232, 232, 232), 0)
    if not opts.Color and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { fill, T.Accent })
    end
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
    lbl.Size = UDim2.new(1, 0, 0, tonumber(opts.Height) or 18)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    if opts.FontRole then
      T.ApplyFont(lbl, opts.FontRole)
    elseif opts.Font then
      if opts.Font == T.Fonts.Title then
        T.ApplyFont(lbl, "Title")
      elseif opts.Font == T.Fonts.Heading then
        T.ApplyFont(lbl, "Heading")
      elseif opts.Font == T.Fonts.Mono then
        T.ApplyFont(lbl, "Mono")
      elseif opts.Font == T.Fonts.Body then
        T.ApplyFont(lbl, "Body")
      else
        pcall(function() lbl.Font = opts.Font end)
        if type(Font) == "table" or type(Font) == "userdata" then
          pcall(function() lbl.FontFace = Font.fromEnum(opts.Font) end)
        end
      end
    else
      T.ApplyFont(lbl, "Medium")
    end
    lbl.TextSize = math.max(11, math.floor((tonumber(opts.Size) or T.Sizes.Label) + 0.5))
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
    card.Size = UDim2.new(1, 0, 0, tonumber(opts.Height) or 68)
    card.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyCardStyle(card, {
      Bg = opts.Bg or T.BgSubCard,
      Border = opts.Border or T.Border,
      Radius = T.Radius.Card,
      Padding = 10,
      LayoutPadding = 6,
      Gradient = (opts.Gradient ~= false),
    })
    if parent then card.Parent = parent end

    local hdr = Instance.new("Frame")
    hdr.Name = "HeaderRow"
    hdr.BackgroundTransparency = 1
    hdr.BorderSizePixel = 0
    hdr.LayoutOrder = 1
    hdr.Size = UDim2.new(1, 0, 0, 22)
    hdr.Parent = card

    local icoPill = Instance.new("Frame")
    icoPill.Name = "IconPill"
    icoPill.BackgroundColor3 = T.BgSurface
    icoPill.BorderSizePixel = 0
    icoPill.Position = UDim2.fromOffset(0, 0)
    icoPill.Size = UDim2.fromOffset(22, 22)
    T.ApplyCorner(icoPill, 6)
    local ipStroke = T.ApplyStroke(icoPill, T.Border, 1, 0.55)
    T.BindRole(icoPill, "BackgroundColor3", "BgSurface")
    if ipStroke then T.BindRole(ipStroke, "Color", "Border") end
    icoPill.Parent = hdr

    local ico = Instance.new("ImageLabel")
    ico.Name = "Icon"
    ico.BackgroundTransparency = 1
    ico.Image = tostring(opts.Icon or "")
    ico.ImageColor3 = opts.IconTint or T.Accent
    ico.AnchorPoint = Vector2.new(0.5, 0.5)
    ico.Position = UDim2.fromScale(0.5, 0.5)
    ico.Size = UDim2.fromOffset(14, 14)
    ico.Parent = icoPill
    if (not opts.IconTint or opts.IconTint == T.Accent) and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { ico, T.Accent, prop = "ImageColor3" })
    elseif opts.IconTint == T.AccentSoft and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { ico, T.AccentSoft, role = "soft", prop = "ImageColor3" })
    end

    local badgeW = opts.BadgeText and (tonumber(opts.BadgeWidth) or 84) or 0
    local reservedRight = (badgeW > 0) and (badgeW + 8) or 0
    local title = Instance.new("TextLabel")
    title.Name = "HeaderTitle"
    title.BackgroundTransparency = 1
    T.ApplyFont(title, "Heading")
    title.Text = tostring(opts.Title or "")
    title.TextColor3 = T.TextSecondary
    title.TextSize = T.Sizes.Tiny
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Position = UDim2.fromOffset(28, 0)
    title.Size = UDim2.new(1, -(28 + reservedRight), 1, 0)
    title.Parent = hdr

    local badge = nil
    if opts.BadgeText then
      badge = T.CreateBadge(hdr, opts.BadgeText, opts.BadgeVariant or "neutral", opts.BadgeTextColor, badgeW, opts.BadgeFontRole)
    end
    return card, hdr, ico, badge
  end

  local function linearChannel(c)
    if c <= 0.03928 then
      return c / 12.92
    end
    return ((c + 0.055) / 1.055) ^ 2.4
  end

  local function computeTextOnAccent(col)
    -- WCAG 2.1 true linearized relative luminance (>= 0.179 guarantees >= 4.5:1 AA contrast for ALL RGB colors)
    local relLum = (0.2126 * linearChannel(col.R)) + (0.7152 * linearChannel(col.G)) + (0.0722 * linearChannel(col.B))
    if relLum >= 0.179 then
      return Color3.fromRGB(12, 15, 22)
    end
    return Color3.fromRGB(244, 246, 250)
  end

  local function deriveAccentShades(col)
    local h, s, v = col:ToHSV()
    local soft = Color3.fromHSV(h, math.max(0, s * 0.72), math.min(1, v * 1.12))
    local dark = Color3.fromHSV(h, math.min(1, s * 1.05), math.max(0.18, v * 0.74))
    local dim = Color3.fromHSV(h, math.min(1, s * 0.75), math.max(0.12, math.min(0.24, v * 0.22)))
    return soft, dark, dim
  end

  T.SetAccentColor = function(newColor)
    local presetDef = T.Presets and T.Presets[T.ActivePreset]
    local fallbackAccent = (presetDef and presetDef.Accent) or Color3.fromRGB(245, 166, 35)
    local col = newColor or fallbackAccent
    local soft, dark, dim = deriveAccentShades(col)
    local onAccent = computeTextOnAccent(col)
    T.Accent = col
    T.AccentSoft = soft
    T.AccentDark = dark
    T.AccentDim = dim
    T.BorderActive = col
    T.TextOnAccent = onAccent
    T.Colors.Accent = col
    T.Colors.AccentBright = soft
    T.Colors.AccentDark = dark
    T.Colors.AccentSoft = dim
    T.Colors.AccentText = onAccent
    T.Colors.BorderFocus = col
    T.Colors.BorderActive = col
    _R[81] = col

    local uiColorList = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor
    if type(uiColorList) == "table" then
      local writeIdx = 0
      for i = 1, #uiColorList do
        local entry = uiColorList[i]
        local inst = type(entry) == "table" and entry[1] or nil
        if inst and not T._destroyedInsts[inst] then
          writeIdx = writeIdx + 1
          if writeIdx ~= i then
            uiColorList[writeIdx] = entry
          end
          if not hasCustomColor(inst) then
            local role = entry.role
            local prop = entry.prop
            local isToggleOff = (entry.toggleObj and not entry.toggleObj.Toggled)
            if role == "dim" then
              pcall(function() inst[prop or "BackgroundColor3"] = dim end)
            elseif role == "soft" then
              pcall(function() inst[prop or "TextColor3"] = soft end)
            elseif role == "textOnAccent" then
              pcall(function() inst[prop or "TextColor3"] = onAccent end)
            elseif role == "accentGrad" then
              pcall(function()
                inst.Color = ColorSequence.new({
                  ColorSequenceKeypoint.new(0, dark),
                  ColorSequenceKeypoint.new(1, soft),
                })
              end)
            elseif role == "rimGrad" then
              pcall(function()
                inst.Color = ColorSequence.new({
                  ColorSequenceKeypoint.new(0, col),
                  ColorSequenceKeypoint.new(0.38, T.Border),
                  ColorSequenceKeypoint.new(1, T.Border),
                })
              end)
            elseif role == "stroke" then
              if not isToggleOff then
                pcall(function() inst.Color = col end)
              end
            elseif prop then
              pcall(function() inst[prop] = col end)
            elseif not entry[3] then
              if not isToggleOff then
                pcall(function() inst.BackgroundColor3 = col end)
              end
            end
          end
        end
      end
      for j = writeIdx + 1, #uiColorList do
        uiColorList[j] = nil
      end
    end
    if Atlas.UI then
      if type(Atlas.UI._syncConsoleButton) == "function" then
        pcall(Atlas.UI._syncConsoleButton)
      end
      if type(Atlas.UI._refreshConsoleFilters) == "function" then
        pcall(Atlas.UI._refreshConsoleFilters)
      end
      if type(Atlas.UI._refreshActiveTab) == "function" then
        pcall(Atlas.UI._refreshActiveTab)
      end
      if type(Atlas.UI._refreshDropdownSelectionColors) == "function" then
        pcall(Atlas.UI._refreshDropdownSelectionColors)
      end
      if type(Atlas.UI._refreshVisibleToasts) == "function" then
        pcall(Atlas.UI._refreshVisibleToasts)
      end
      if Atlas.UI.Console and type(Atlas.UI.Console._refreshStatus) == "function" then
        pcall(Atlas.UI.Console._refreshStatus)
      end
    end
  end

  T.ApplyPreset = function(presetName)
    local p = T.Presets[presetName]
    if not p then return false end
    T.ActivePreset = presetName
    T.BgBase = p.BgBase
    T.BgRail = p.BgRail
    T.BgCard = p.BgCard
    T.BgSubCard = p.BgSubCard
    T.BgSurface = p.BgSurface
    T.BgHover = p.BgHover
    T.BgInput = p.BgInput
    T.Border = p.Border
    T.BorderSubtle = p.BorderSubtle or p.Border
    T.Colors.WindowBg = p.BgBase
    T.Colors.TopBarBg = p.BgBase:Lerp(p.BgRail, 0.45)
    T.Colors.SidebarBg = p.BgRail
    T.Colors.CardBg = p.BgCard
    T.Colors.CardBgAlt = p.BgSubCard
    T.Colors.SurfaceBg = p.BgSurface
    T.Colors.HoverBg = p.BgHover
    T.Colors.ActiveRowBg = p.BgSurface:Lerp(p.BgHover, 0.4)
    T.Colors.InputBg = p.BgInput
    T.Colors.Border = p.Border
    T.Colors.BorderSubtle = T.BorderSubtle

    if type(T._roleBindings) == "table" then
      local wIdx = 0
      for i = 1, #T._roleBindings do
        local b = T._roleBindings[i]
        local inst = b and b[1]
        if inst and not T._destroyedInsts[inst] then
          wIdx = wIdx + 1
          if wIdx ~= i then T._roleBindings[wIdx] = b end
          if not hasCustomColor(inst) then
            local col = T[b[3]]
            if col ~= nil then
              if not (b[4] and b[4].Toggled) then
                pcall(function() inst[b[2]] = col end)
              end
            end
          end
        end
      end
      for j = wIdx + 1, #T._roleBindings do
        T._roleBindings[j] = nil
      end
    end

    if Atlas.UI then
      if Atlas.UI.MainFrame then pcall(function() Atlas.UI.MainFrame.BackgroundColor3 = p.BgBase end) end
      if Atlas.UI._navRail then pcall(function() Atlas.UI._navRail.BackgroundColor3 = p.BgRail end) end
      if Atlas.UI.Console and Atlas.UI.Console.main then pcall(function() Atlas.UI.Console.main.BackgroundColor3 = p.BgInput end) end
      if type(Atlas.UI.Sections) == "table" then
        for _, sec in ipairs(Atlas.UI.Sections) do
          if sec and sec.Instance then
            pcall(function() sec.Instance.BackgroundColor3 = p.BgCard end)
          end
        end
      end
      if type(Atlas.UI._refreshThemeSwatches) == "function" then
        pcall(Atlas.UI._refreshThemeSwatches, presetName)
      end
    end
    T.SetAccentColor(p.Accent)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console._refreshStatus) == "function" then
      pcall(Atlas.UI.Console._refreshStatus)
    end
    return true
  end

  _R[81] = T.Accent

  -- --------------------------------------------------------------------------
  -- 2. Verified Lucide (dawid-scripts/Fluent Tarmac) & BSS Icon Registry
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
    ["Pepper Patch"]       = "rbxassetid://3835712489",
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
      -- Navigation tabs (all verified against Fluent src/Icons.lua)
      home          = "rbxassetid://10723407389", -- lucide-home
      progression   = "rbxassetid://10747363465", -- lucide-trending-up
      farming       = "rbxassetid://10723377305", -- lucide-flower-2
      combat        = "rbxassetid://10734975692", -- lucide-swords
      quests        = "rbxassetid://10734943448", -- lucide-scroll
      planters      = "rbxassetid://10734965572", -- lucide-sprout
      toys          = "rbxassetid://10734909540", -- lucide-package
      rbc           = "rbxassetid://10709782230", -- lucide-bot
      webhook       = "rbxassetid://10723404337", -- lucide-globe
      config        = "rbxassetid://10734950309", -- lucide-settings
      debug         = "rbxassetid://10709782845", -- lucide-bug
      -- Chrome & Widget Vector Icons (zero Unicode tofu!)
      search        = "rbxassetid://10734943674", -- lucide-search
      chevron_right = "rbxassetid://10709791437", -- lucide-chevron-right
      chevron_down  = "rbxassetid://10709790948", -- lucide-chevron-down
      close         = "rbxassetid://10747384394", -- lucide-x
      minus         = "rbxassetid://10734896206", -- lucide-minus
      plus          = "rbxassetid://10734924532", -- lucide-plus
      terminal      = "rbxassetid://10734982144", -- lucide-terminal
      check         = "rbxassetid://10709790644", -- lucide-check
      star          = "rbxassetid://10734966248", -- lucide-star
      shield        = "rbxassetid://10734951847", -- lucide-shield
      compass       = "rbxassetid://10709811445", -- lucide-compass
      coins         = "rbxassetid://10709811110", -- lucide-coins
      trophy        = "rbxassetid://10747363809", -- lucide-trophy
      gauge         = "rbxassetid://10723395708", -- lucide-gauge
      activity      = "rbxassetid://10709752035", -- lucide-activity
      target        = "rbxassetid://10734977012", -- lucide-target
      hexagon       = "rbxassetid://10723407092", -- lucide-hexagon
      layers        = "rbxassetid://10723424505", -- lucide-layers
      info          = "rbxassetid://10723415903", -- lucide-info
      palette       = "rbxassetid://10734910430", -- lucide-palette
      keyboard      = "rbxassetid://10723416765", -- lucide-keyboard
      trash         = "rbxassetid://10747362241", -- lucide-trash-2
      refresh       = "rbxassetid://10734933222", -- lucide-refresh-cw
      power         = "rbxassetid://10734930466", -- lucide-power
      -- Extended Verified Lucide Icons (Studio v3 — sections, cards, toasts, widgets)
      sparkles      = "rbxassetid://10747376349", -- lucide-wand-2
      wand          = "rbxassetid://10747376565", -- lucide-wand
      flame         = "rbxassetid://10723376114", -- lucide-flame
      clock         = "rbxassetid://10709805144", -- lucide-clock
      award         = "rbxassetid://10709769406", -- lucide-award
      gift          = "rbxassetid://10723396402", -- lucide-gift
      bell          = "rbxassetid://10709775704", -- lucide-bell
      sliders       = "rbxassetid://10734963400", -- lucide-sliders
      sliders_h     = "rbxassetid://10734963191", -- lucide-sliders-horizontal
      eye           = "rbxassetid://10723346959", -- lucide-eye
      skull         = "rbxassetid://10734962068", -- lucide-skull
      crown         = "rbxassetid://10709818626", -- lucide-crown
      heart         = "rbxassetid://10723406885", -- lucide-heart
      droplet       = "rbxassetid://10723344432", -- lucide-droplet
      wind          = "rbxassetid://10747382750", -- lucide-wind
      cloud         = "rbxassetid://10709806740", -- lucide-cloud
      box           = "rbxassetid://10709782497", -- lucide-box
      check_circle  = "rbxassetid://10709790387", -- lucide-check-circle
      alert_triangle= "rbxassetid://10709753149", -- lucide-alert-triangle
      x_circle      = "rbxassetid://10747383819", -- lucide-x-circle
      copy          = "rbxassetid://10709812159", -- lucide-copy
      font_type     = "rbxassetid://10747364761", -- lucide-type
      sun           = "rbxassetid://10734974297", -- lucide-sun
      moon          = "rbxassetid://10734897102", -- lucide-moon
      download      = "rbxassetid://10723344270", -- lucide-download
      upload        = "rbxassetid://10747366434", -- lucide-upload
      save          = "rbxassetid://10734941499", -- lucide-save
      folder        = "rbxassetid://10723387563", -- lucide-folder
      cpu           = "rbxassetid://10709813383", -- lucide-cpu
      send          = "rbxassetid://10734943902", -- lucide-send
      link          = "rbxassetid://10723426722", -- lucide-link
      shield_alert  = "rbxassetid://10734951173", -- lucide-shield-alert
      radio         = "rbxassetid://10734931596", -- lucide-radio
      subitem       = "rbxassetid://10709812485",
      none          = "rbxassetid://10747384394",
      Fields        = fieldIcons,
      Planters      = planterIcons,
      Drives        = driveIcons,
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
      local pad = tonumber(opts.BadgePadding) or 5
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
    if opts.AnchorPoint then img.AnchorPoint = opts.AnchorPoint end
    if opts.Position then img.Position = opts.Position end
    if opts.ZIndex then img.ZIndex = opts.ZIndex end
    if parent then img.Parent = parent end
    return img
  end

  Icons.CreateGlyphBadge = function(parent, keyOrGlyph, size, bgColor, iconColor)
    local px = tonumber(size) or 24
    local tile = Instance.new("Frame")
    tile.Name = "IconBadge"
    tile.BackgroundColor3 = bgColor or T.AccentDim
    tile.BorderSizePixel = 0
    tile.Size = UDim2.fromOffset(px, px)
    T.ApplyCorner(tile, math.max(5, math.floor(px * 0.28)))
    T.ApplyStroke(tile, iconColor or T.Accent, 1, 0.5)
    local icoUrl = Icons.Get(keyOrGlyph, Icons.Ids.hexagon)
    local ico = Instance.new("ImageLabel")
    ico.Name = "Icon"
    ico.BackgroundTransparency = 1
    ico.Image = icoUrl
    ico.ImageColor3 = iconColor or T.Accent
    ico.AnchorPoint = Vector2.new(0.5, 0.5)
    ico.Position = UDim2.fromScale(0.5, 0.5)
    ico.Size = UDim2.fromOffset(math.max(12, math.floor(px * 0.58)), math.max(12, math.floor(px * 0.58)))
    ico.Parent = tile
    if parent then tile.Parent = parent end
    return tile
  end

  Atlas.UI.Icons = Icons

  -- Preload core Lucide UI icons asynchronously on live Roblox so icons render with zero pop-in
  if type(task) == "table" and type(task.spawn) == "function" then
    task.spawn(function()
      pcall(function()
        local cp = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("ContentProvider")
        if not cp or type(cp.PreloadAsync) ~= "function" then return end
        local list = {}
        for _, v in pairs(Icons.Ids) do
          if type(v) == "string" and string.sub(v, 1, 13) == "rbxassetid://" then
            table.insert(list, v)
          end
        end
        table.insert(list, "rbxassetid://102199950536953")
        if #list > 0 then
          cp:PreloadAsync(list)
        end
      end)
    end)
  end

  -- --------------------------------------------------------------------------
  -- 2b. Unified High-Craft Components Kit (Atlas.UI.Components)
  -- --------------------------------------------------------------------------
  local C = {}
  Atlas.UI.Components = C
  C.CreateCard = T.CreateStatCard
  C.CreateBadge = T.CreateBadge
  C.CreateProgressBar = T.CreateProgressBar
  C.CreateText = T.CreateText

  C.CreateKpiTile = function(parent, opts)
    opts = opts or {}
    local tile = Instance.new("Frame")
    tile.Name = opts.Name or "KpiTile"
    tile.LayoutOrder = opts.Order or 0
    tile.Size = opts.Size or UDim2.new(1, 0, 0, tonumber(opts.Height) or 76)
    tile.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyCardStyle(tile, {
      Bg = opts.Bg or T.BgSubCard,
      Border = opts.Border or T.Border,
      Radius = T.Radius.Card,
      Padding = 10,
      LayoutPadding = 6,
      Gradient = (opts.Gradient ~= false),
    })
    if parent then tile.Parent = parent end

    local hdr = Instance.new("Frame")
    hdr.Name = "HeaderRow"
    hdr.BackgroundTransparency = 1
    hdr.BorderSizePixel = 0
    hdr.LayoutOrder = 1
    hdr.Size = UDim2.new(1, 0, 0, 20)
    hdr.Parent = tile

    local icoPill = Instance.new("Frame")
    icoPill.Name = "IconPill"
    icoPill.BackgroundColor3 = T.BgSurface
    icoPill.BorderSizePixel = 0
    icoPill.Size = UDim2.fromOffset(20, 20)
    T.ApplyCorner(icoPill, 6)
    local ipStroke = T.ApplyStroke(icoPill, T.Border, 1, 0.55)
    T.BindRole(icoPill, "BackgroundColor3", "BgSurface")
    if ipStroke then T.BindRole(ipStroke, "Color", "Border") end
    icoPill.Parent = hdr

    local kpiIco = Icons.Create(icoPill, opts.Icon or "coins", 12, opts.IconTint or T.Accent, {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
    })
    if (not opts.IconTint or opts.IconTint == T.Accent) and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { kpiIco, T.Accent, prop = "ImageColor3" })
    elseif opts.IconTint == T.AccentSoft and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { kpiIco, T.AccentSoft, role = "soft", prop = "ImageColor3" })
    end

    local kicker = Instance.new("TextLabel")
    kicker.Name = "Kicker"
    kicker.BackgroundTransparency = 1
    T.ApplyFont(kicker, "Heading")
    kicker.Text = string.upper(tostring(opts.Title or "METRIC"))
    kicker.TextColor3 = T.TextSecondary
    kicker.TextSize = 11
    kicker.TextXAlignment = Enum.TextXAlignment.Left
    kicker.TextTruncate = Enum.TextTruncate.AtEnd
    kicker.Position = UDim2.fromOffset(26, 0)
    kicker.Size = UDim2.new(1, -26, 1, 0)
    kicker.Parent = hdr

    local valLbl = Instance.new("TextLabel")
    valLbl.Name = "MetricValue"
    valLbl.BackgroundTransparency = 1
    valLbl.BorderSizePixel = 0
    valLbl.LayoutOrder = 2
    valLbl.Size = UDim2.new(1, 0, 0, 24)
    valLbl.AutomaticSize = Enum.AutomaticSize.Y
    T.ApplyFont(valLbl, opts.FontRole or (opts.Mono and "Mono" or "Display"))
    valLbl.TextSize = tonumber(opts.ValueSize) or (opts.Mono and 18 or 20)
    valLbl.TextColor3 = opts.ValueColor or T.TextPrimary
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.TextTruncate = Enum.TextTruncate.AtEnd
    valLbl.Text = tostring(opts.InitialValue or "0")
    if opts.ValueColor == T.AccentSoft and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { valLbl, T.AccentSoft, role = "soft", prop = "TextColor3" })
    elseif opts.ValueColor == T.Accent and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { valLbl, T.Accent, prop = "TextColor3" })
    end
    if opts.RawValue ~= false then
      pcall(function()
        if type(valLbl.SetAttribute) == "function" then
          valLbl:SetAttribute("RawValue", true)
        end
      end)
    end
    valLbl.Parent = tile

    local subLbl = nil
    if opts.SubInitial ~= nil then
      subLbl = Instance.new("TextLabel")
      subLbl.Name = "MetricSub"
      subLbl.BackgroundTransparency = 1
      subLbl.BorderSizePixel = 0
      subLbl.LayoutOrder = 3
      subLbl.Size = UDim2.new(1, 0, 0, 15)
      subLbl.AutomaticSize = Enum.AutomaticSize.Y
      T.ApplyFont(subLbl, "MonoReg")
      subLbl.TextSize = 11
      subLbl.TextColor3 = T.TextMuted
      subLbl.TextXAlignment = Enum.TextXAlignment.Left
      subLbl.TextTruncate = Enum.TextTruncate.AtEnd
      subLbl.Text = tostring(opts.SubInitial)
      if opts.SubRawValue then
        pcall(function()
          if type(subLbl.SetAttribute) == "function" then
            subLbl:SetAttribute("RawValue", true)
          end
        end)
      end
      subLbl.Parent = tile
    end
    return tile, valLbl, subLbl
  end

  C.CreateSegmentedBar = function(parent, segments, opts)
    opts = opts or {}
    local h = tonumber(opts.Height) or 8
    local segRadius = math.max(3, math.floor(h / 2))
    local track = Instance.new("Frame")
    track.Name = opts.Name or "EffTrack"
    track.BackgroundColor3 = T.BgInput
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.LayoutOrder = opts.Order or 2
    track.Size = UDim2.new(1, 0, 0, h)
    T.ApplyCorner(track, segRadius)
    T.BindRole(track, "BackgroundColor3", "BgInput")
    if parent then track.Parent = parent end

    local segFrames = {}
    for _, spec in ipairs(segments or {}) do
      local f = Instance.new("Frame")
      f.Name = spec.name or "Seg"
      f.BackgroundColor3 = spec.color or T.Accent
      f.BorderSizePixel = 0
      f.Position = UDim2.new(0, 0, 0, 0)
      f.Size = UDim2.new(0, 0, 1, 0)
      T.ApplyCorner(f, segRadius)
      f.Parent = track
      segFrames[spec.key or spec.name] = f
    end

    local legendRow = nil
    if opts.ShowLegend then
      legendRow = Instance.new("Frame")
      legendRow.Name = "LegendRow"
      legendRow.BackgroundTransparency = 1
      legendRow.BorderSizePixel = 0
      legendRow.LayoutOrder = (opts.Order or 2) + 1
      legendRow.Size = UDim2.new(1, 0, 0, 16)
      if parent then legendRow.Parent = parent end
      local legLay = Instance.new("UIListLayout")
      legLay.FillDirection = Enum.FillDirection.Horizontal
      legLay.VerticalAlignment = Enum.VerticalAlignment.Center
      legLay.SortOrder = Enum.SortOrder.LayoutOrder
      legLay.Padding = UDim.new(0, 12)
      legLay.Parent = legendRow

      for idx, spec in ipairs(segments or {}) do
        local item = Instance.new("Frame")
        item.Name = "Legend_" .. tostring(spec.label or idx)
        item.BackgroundTransparency = 1
        item.BorderSizePixel = 0
        item.LayoutOrder = idx
        item.AutomaticSize = Enum.AutomaticSize.X
        item.Size = UDim2.new(0, 0, 1, 0)
        item.Parent = legendRow

        local dot = Instance.new("Frame")
        dot.Name = "Swatch"
        dot.BackgroundColor3 = spec.color or T.Accent
        dot.BorderSizePixel = 0
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.Position = UDim2.new(0, 0, 0.5, 0)
        dot.Size = UDim2.fromOffset(8, 8)
        T.ApplyCorner(dot, 3)
        if (spec.useAccent or spec.color == T.Accent) and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
          table.insert(Atlas.UI.Elements.uicolor, { dot, T.Accent })
        end
        dot.Parent = item

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.BackgroundTransparency = 1
        T.ApplyFont(lbl, "Heading")
        lbl.Text = tostring(spec.label or "")
        lbl.TextColor3 = T.TextSecondary
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.Position = UDim2.fromOffset(12, 0)
        lbl.Size = UDim2.new(0, 0, 1, 0)
        lbl.Parent = item
      end
    end

    return track, segFrames, legendRow
  end

  C.CreateShortcutRow = function(parent, order, badgeText, badgeTint, badgeBg, descText, onClick)
    local isClickable = (type(onClick) == "function")
    local row = Instance.new(isClickable and "TextButton" or "Frame")
    row.Name = "ShortcutRow_" .. tostring(order)
    if isClickable then
      row.AutoButtonColor = false
      row.Text = ""
      T.ApplyFont(row, "Body")
    end
    row.BackgroundColor3 = T.BgHover
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.LayoutOrder = order or 1
    row.Size = UDim2.new(1, 0, 0, isClickable and 26 or 24)
    T.ApplyCorner(row, 6)
    T.BindRole(row, "BackgroundColor3", "BgHover")
    if parent then row.Parent = parent end

    local cap = Instance.new("TextLabel")
    cap.Name = "Keycap"
    cap.BackgroundColor3 = badgeBg or T.BgSurface
    cap.BorderSizePixel = 0
    T.ApplyFont(cap, "Mono")
    cap.Text = tostring(badgeText or "")
    cap.TextColor3 = badgeTint or T.Accent
    cap.TextSize = 11
    cap.TextXAlignment = Enum.TextXAlignment.Center
    cap.AnchorPoint = Vector2.new(0, 0.5)
    cap.Position = UDim2.new(0, 2, 0.5, 0)
    cap.Size = UDim2.fromOffset(92, 20)
    T.ApplyCorner(cap, 5)
    local capStroke = T.ApplyStroke(cap, badgeTint or T.Border, 1, 0.55)
    if (not badgeTint or badgeTint == T.Accent) and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { cap, T.AccentDim, role = "dim" })
      table.insert(Atlas.UI.Elements.uicolor, { cap, T.Accent, prop = "TextColor3" })
      if capStroke then table.insert(Atlas.UI.Elements.uicolor, { capStroke, T.Accent, role = "stroke" }) end
    end
    cap.Parent = row

    local desc = Instance.new("TextLabel")
    desc.Name = "Desc"
    desc.BackgroundTransparency = 1
    T.ApplyFont(desc, "Body")
    desc.Text = tostring(descText or "")
    desc.TextColor3 = T.TextSecondary
    desc.TextSize = 12
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextTruncate = Enum.TextTruncate.AtEnd
    desc.Position = UDim2.fromOffset(100, 0)
    desc.Size = UDim2.new(1, isClickable and -120 or -102, 1, 0)
    desc.Parent = row

    if isClickable then
      local chev = Icons.Create(row, "chevron_right", 12, T.TextMuted, {
        Name = "ShortcutArrow",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
      })
      local useDynamicAccent = (not badgeTint or badgeTint == T.Accent)
      local rowHover = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
      row.MouseEnter:Connect(function()
        if Atlas.Services and Atlas.Services.UserInputService and not Atlas.Services.UserInputService.MouseEnabled then return end
        T.Tween(row, rowHover, { BackgroundTransparency = 0.55 })
        desc.TextColor3 = T.TextPrimary
        if chev then chev.ImageColor3 = useDynamicAccent and T.Accent or badgeTint end
      end)
      row.MouseLeave:Connect(function()
        T.Tween(row, rowHover, { BackgroundTransparency = 1 })
        desc.TextColor3 = T.TextSecondary
        if chev then chev.ImageColor3 = T.TextMuted end
      end)
      row.MouseButton1Click:Connect(function()
        row.BackgroundTransparency = 1
        desc.TextColor3 = T.TextSecondary
        if chev then chev.ImageColor3 = T.TextMuted end
        onClick()
      end)
    end
    return row, cap, desc
  end

  -- --------------------------------------------------------------------------
  -- 3. Direct Instance Builders (Zero Square-Corner Poke-Through, Zero Tofu)
  -- --------------------------------------------------------------------------
  local Build = {}
  Atlas.UI._build = Build

  function Build.Bar()
    -- Transparent header bar: never pokes square corners outside parent's UICorner(14)
    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.BackgroundTransparency = 1
    bar.BorderSizePixel = 0
    bar.Size = UDim2.new(1, 0, 0, 46)
    bar.ZIndex = 98

    local dot = Instance.new("Frame")
    dot.Name = "AccentDot"
    dot.BackgroundColor3 = T.Accent
    dot.BorderSizePixel = 0
    dot.Position = UDim2.fromOffset(16, 19)
    dot.Size = UDim2.fromOffset(8, 8)
    dot.ZIndex = 99
    T.ApplyCorner(dot, 4)
    dot.Parent = bar

    local lbl = Instance.new("TextLabel")
    lbl.Name = "TextLabel"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Heading")
    lbl.TextColor3 = T.TextPrimary
    lbl.TextSize = 15
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(32, 0)
    lbl.Size = UDim2.new(1, -82, 1, 0)
    lbl.ZIndex = 99
    lbl.Parent = bar

    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Name = "CollapseBtn"
    collapseBtn.AutoButtonColor = false
    collapseBtn.BackgroundTransparency = 1
    collapseBtn.BorderSizePixel = 0
    T.ApplyFont(collapseBtn, "Body")
    collapseBtn.Text = ""
    collapseBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    collapseBtn.Position = UDim2.new(1, -24, 0.5, 0)
    collapseBtn.Size = UDim2.fromOffset(26, 26)
    collapseBtn.ZIndex = 99
    collapseBtn.Parent = bar

    local chevImg = Icons.Create(collapseBtn, "chevron_right", 14, T.TextSecondary, {
      Name = "ChevronIcon",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 100,
    })
    chevImg.Rotation = 90

    local div = Instance.new("Frame")
    div.Name = "Frame"
    div.BackgroundColor3 = T.Border
    div.BackgroundTransparency = 0.3
    div.BorderSizePixel = 0
    div.Position = UDim2.new(0, 12, 1, -1)
    div.Size = UDim2.new(1, -24, 0, 1)
    div.ZIndex = 99
    T.BindRole(div, "BackgroundColor3", "Border")
    div.Parent = bar

    return bar, lbl, collapseBtn, dot, div, chevImg
  end

  function Build.TabButton()
    local btn = Instance.new("TextButton")
    btn.Name = "TabButton"
    btn.AutoButtonColor = false
    btn.BackgroundColor3 = T.BgSurface
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.ClipsDescendants = true
    T.ApplyFont(btn, "Medium")
    btn.Text = ""
    btn.TextColor3 = T.TextSecondary
    btn.TextSize = T.Sizes.NavItem
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Size = UDim2.new(1, 0, 0, 31)
    btn.ZIndex = 3
    T.ApplyCorner(btn, T.Radius.Control)

    local stroke = Instance.new("UIStroke")
    stroke.Name = "ActiveStroke"
    stroke.Color = T.BorderActive
    stroke.Thickness = 1
    stroke.Transparency = 1
    pcall(function() stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    stroke.Parent = btn

    local activeBar = Instance.new("Frame")
    activeBar.Name = "ActiveBar"
    activeBar.BackgroundColor3 = T.Accent
    activeBar.BorderSizePixel = 0
    activeBar.Position = UDim2.new(0, 3, 0.5, -9)
    activeBar.Size = UDim2.fromOffset(3, 18)
    activeBar.Visible = false
    activeBar.ZIndex = 4
    T.ApplyCorner(activeBar, 2)
    activeBar.Parent = btn

    local tabGrad = Instance.new("UIGradient")
    tabGrad.Name = "ActiveSheen"
    tabGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 236, 236)),
    })
    tabGrad.Rotation = 0
    tabGrad.Parent = btn

    local ico = Instance.new("ImageLabel")
    ico.Name = "ImageLabel"
    ico.BackgroundTransparency = 1
    ico.ImageColor3 = T.TextSecondary
    ico.Position = UDim2.fromOffset(12, 7)
    ico.Size = UDim2.fromOffset(16, 16)
    ico.ZIndex = 4
    ico.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Medium")
    lbl.Text = ""
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.NavItem
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(36, 0)
    lbl.Size = UDim2.new(1, -42, 1, 0)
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
    scroll.ScrollBarThickness = (_R[82] == true) and 4 or 6
    scroll.ScrollBarImageColor3 = T.TextMuted
    scroll.ScrollBarImageTransparency = 0.55
    T.BindRole(scroll, "ScrollBarImageColor3", "TextMuted")
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
    scroll.Position = UDim2.new(0, 8, 0, 6)
    scroll.Size = UDim2.new(1, -16, 1, -12)

    -- Generous padding keeps every SectionCard UIStroke completely unclipped
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 16)
    pad.PaddingLeft = UDim.new(0, 4)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = scroll

    local inner = Instance.new("Frame")
    inner.Name = "Frame"
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.AutomaticSize = Enum.AutomaticSize.Y
    inner.Size = UDim2.new(1, 0, 0, 0)
    inner.Parent = scroll

    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 12)
    list.Parent = inner

    -- Explicit CanvasSize sync alongside AutomaticCanvasSize for rock-solid live Roblox scrolling
    pcall(function()
      if type(list.GetPropertyChangedSignal) == "function" then
        local sig = list:GetPropertyChangedSignal("AbsoluteContentSize")
        if sig then
          sig:Connect(function()
            local cy = list.AbsoluteContentSize and list.AbsoluteContentSize.Y or 0
            if type(cy) == "number" then
              scroll.CanvasSize = UDim2.new(0, 0, 0, cy > 0 and math.ceil(cy + 28) or 0)
            end
          end)
        end
      end
    end)

    return scroll, inner
  end

  function Build.SectionCard()
    -- 38px header + 1px divider + 8px padTop + 10px padBot - 6px trailing = 51 + sum(h + 6) = 57 + AbsoluteContentSize.Y
    local card = Instance.new("Frame")
    card.Name = "SectionCard"
    card.BackgroundColor3 = T.BgCard
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Size = UDim2.new(1, 0, 0, 38)
    T.ApplyCorner(card, T.Radius.Section)
    local cardStroke = T.ApplyStroke(card, T.Border, 1, 0.25)
    T.BindRole(card, "BackgroundColor3", "BgCard")
    T.BindRole(cardStroke, "Color", "Border")
    T.ApplyTopSpec(card, 0.91, 14, 3)

    -- Transparent header button with rounded inset hover fill: ZERO square corners poking through UICorner(10)!
    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "TextButton"
    headerBtn.AutoButtonColor = false
    headerBtn.BackgroundColor3 = T.BgHover
    headerBtn.BackgroundTransparency = 1
    headerBtn.BorderSizePixel = 0
    T.ApplyFont(headerBtn, "Heading")
    headerBtn.Text = ""
    headerBtn.TextColor3 = T.TextPrimary
    headerBtn.TextSize = T.Sizes.SectionHeader
    headerBtn.TextXAlignment = Enum.TextXAlignment.Left
    headerBtn.Size = UDim2.new(1, 0, 0, 38)
    headerBtn.Parent = card

    local hoverFill = Instance.new("Frame")
    hoverFill.Name = "HoverFill"
    hoverFill.BackgroundColor3 = T.BgHover
    hoverFill.BackgroundTransparency = 1
    hoverFill.BorderSizePixel = 0
    hoverFill.Position = UDim2.fromOffset(3, 3)
    hoverFill.Size = UDim2.new(1, -6, 1, -6)
    T.ApplyCorner(hoverFill, 7)
    T.BindRole(hoverFill, "BackgroundColor3", "BgHover")
    hoverFill.Parent = headerBtn

    local accentDot = Instance.new("Frame")
    accentDot.Name = "AccentDot"
    accentDot.BackgroundColor3 = T.Accent
    accentDot.BorderSizePixel = 0
    accentDot.Position = UDim2.fromOffset(14, 15)
    accentDot.Size = UDim2.fromOffset(7, 7)
    accentDot.ZIndex = 2
    T.ApplyCorner(accentDot, 4)
    accentDot.Parent = headerBtn

    local iconTile = Instance.new("Frame")
    iconTile.Name = "HeaderIconTile"
    iconTile.BackgroundColor3 = T.AccentDim
    iconTile.BorderSizePixel = 0
    iconTile.Position = UDim2.fromOffset(10, 8)
    iconTile.Size = UDim2.fromOffset(22, 22)
    iconTile.Visible = false
    iconTile.ZIndex = 2
    T.ApplyCorner(iconTile, 6)
    local iconTileStroke = T.ApplyStroke(iconTile, T.Accent, 1, 0.52)
    iconTile.Parent = headerBtn

    local iconImg = Icons.Create(iconTile, "layers", 13, T.Accent, {
      Name = "Icon",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 3,
    })

    local headerTitle = Instance.new("TextLabel")
    headerTitle.Name = "HeaderTitle"
    headerTitle.BackgroundTransparency = 1
    T.ApplyFont(headerTitle, "Heading")
    headerTitle.Text = ""
    headerTitle.TextColor3 = T.TextPrimary
    headerTitle.TextSize = T.Sizes.SectionHeader
    headerTitle.TextXAlignment = Enum.TextXAlignment.Left
    headerTitle.TextTruncate = Enum.TextTruncate.AtEnd
    headerTitle.Position = UDim2.fromOffset(29, 0)
    headerTitle.Size = UDim2.new(1, -62, 1, 0)
    headerTitle.ZIndex = 2
    headerTitle.Parent = headerBtn

    local chevron = Icons.Create(headerBtn, "chevron_right", 15, T.TextSecondary, {
      Name = "ImageLabel",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(1, -20, 0.5, 0),
      ZIndex = 2,
    })
    chevron.Rotation = 0

    local divider = Instance.new("Frame")
    divider.Name = "Frame"
    divider.BackgroundColor3 = T.Border
    divider.BackgroundTransparency = 0.32
    divider.BorderSizePixel = 0
    divider.Position = UDim2.new(0, 12, 0, 38)
    divider.Size = UDim2.new(1, -24, 0, 1)
    divider.Visible = false
    T.BindRole(divider, "BackgroundColor3", "Border")
    divider.Parent = card

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundColor3 = T.BgCard
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ClipsDescendants = true
    box.Position = UDim2.new(0, 0, 0, 39)
    box.Size = UDim2.new(1, 0, 1, -39)
    box.Parent = card

    local boxList = Instance.new("UIListLayout")
    boxList.SortOrder = Enum.SortOrder.LayoutOrder
    boxList.Padding = UDim.new(0, 6)
    boxList.Parent = box

    local boxPad = Instance.new("UIPadding")
    boxPad.PaddingTop = UDim.new(0, 8)
    boxPad.PaddingBottom = UDim.new(0, 10)
    boxPad.PaddingLeft = UDim.new(0, 12)
    boxPad.PaddingRight = UDim.new(0, 12)
    boxPad.Parent = box

    return card, headerBtn, accentDot, headerTitle, chevron, divider, box, hoverFill, iconTile, iconImg, iconTileStroke
  end

  function Build.Divider()
    local sep = Instance.new("Frame")
    sep.Name = "Divider"
    sep.BackgroundTransparency = 1
    sep.BorderSizePixel = 0
    sep.Size = UDim2.new(1, 0, 0, 12)
    local line = Instance.new("Frame")
    line.Name = "Rule"
    line.BackgroundColor3 = T.Border
    line.BackgroundTransparency = 0.42
    line.BorderSizePixel = 0
    line.AnchorPoint = Vector2.new(0, 0.5)
    line.Position = UDim2.new(0, 0, 0.5, 0)
    line.Size = UDim2.new(1, 0, 0, 1)
    T.BindRole(line, "BackgroundColor3", "Border")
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
    T.ApplyFont(btn, "Heading")
    btn.TextColor3 = T.TextPrimary
    btn.TextSize = T.Sizes.Control
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.Size = UDim2.new(1, 0, 0, 36)
    T.ApplyCorner(btn, T.Radius.Control)
    local stroke = T.ApplyStroke(btn, T.Border, 1, 0.25)
    return btn, stroke
  end

  function Build.Label()
    local lbl = Instance.new("TextLabel")
    lbl.Name = "Label"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Body")
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.Label
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, 0, 0, 20)
    return lbl
  end

  function Build.Toggle()
    local row = Instance.new("Frame")
    row.Name = "ToggleRow"
    row.BackgroundColor3 = T.BgHover
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 36)
    T.ApplyCorner(row, T.Radius.Small)
    T.BindRole(row, "BackgroundColor3", "BgHover")

    local lbl = Instance.new("TextLabel")
    lbl.Name = "Title"
    lbl.BackgroundTransparency = 1
    T.ApplyFont(lbl, "Medium")
    lbl.Text = ""
    lbl.TextColor3 = T.TextSecondary
    lbl.TextSize = T.Sizes.Control
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Position = UDim2.fromOffset(6, 0)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Parent = row

    local track = Instance.new("TextButton")
    track.Name = "TextButton"
    track.AutoButtonColor = false
    track.BackgroundColor3 = T.BgInput
    track.BorderSizePixel = 0
    T.ApplyFont(track, "Heading")
    track.Text = ""
    track.TextColor3 = T.TextPrimary
    track.TextSize = 12
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -4, 0.5, 0)
    track.Size = UDim2.fromOffset(44, 24)
    T.ApplyCorner(track, 12)
    local stroke = T.ApplyStroke(track, T.Border, 1, 0.22)
    -- Light neutral multiplicative gel sheen preserves pure warm and cool accents without olive shift
    T.ApplyGradient(track, Color3.fromRGB(255, 255, 255), Color3.fromRGB(234, 234, 234), 135)
    track.Parent = row

    local checkMark = Icons.Create(track, "check", 10, T.TextOnAccent, {
      Name = "CheckMark",
      AnchorPoint = Vector2.new(0, 0.5),
      Position = UDim2.new(0, 7, 0.5, 0),
      ZIndex = 2,
    })
    checkMark.Visible = false

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = T.TextSecondary
    knob.BorderSizePixel = 0
    knob.Position = UDim2.new(0, 12, 0.5, 0)
    knob.Size = UDim2.fromOffset(18, 18)
    knob.ZIndex = 3
    T.ApplyCorner(knob, 9)
    local knobStroke = T.ApplyStroke(knob, T.BgBase, 1, 0.48)
    if knobStroke then T.BindRole(knobStroke, "Color", "BgBase") end
    knob.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "Hitbox"
    hitbox.AutoButtonColor = false
    hitbox.BackgroundTransparency = 1
    hitbox.BorderSizePixel = 0
    T.ApplyFont(hitbox, "Body")
    hitbox.Text = ""
    hitbox.Size = UDim2.new(1, -50, 1, 0)
    hitbox.ZIndex = 2
    hitbox.Parent = row

    return row, track, knob, lbl, hitbox, stroke, checkMark
  end

  function Build.TextBox()
    local box = Instance.new("Frame")
    box.Name = "TextBoxContainer"
    box.BackgroundColor3 = T.BgInput
    box.BorderSizePixel = 0
    box.Size = UDim2.new(1, 0, 0, 36)
    T.ApplyCorner(box, T.Radius.Control)
    local stroke = T.ApplyStroke(box, T.Border, 1, 0.22)
    T.BindRole(box, "BackgroundColor3", "BgInput")
    T.BindRole(stroke, "Color", "Border")

    local tb = Instance.new("TextBox")
    tb.Name = "TextBox"
    tb.BackgroundTransparency = 1
    tb.ClearTextOnFocus = false
    tb.ClipsDescendants = true
    T.ApplyFont(tb, "Body")
    tb.MultiLine = false
    tb.PlaceholderColor3 = T.TextMuted
    tb.TextColor3 = T.TextPrimary
    tb.TextSize = T.Sizes.Control
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Text = ""
    tb.Position = UDim2.fromOffset(12, 0)
    tb.Size = UDim2.new(1, -24, 1, 0)
    tb.Parent = box

    return box, tb, stroke
  end

  function Build.Dropdown()
    local root = Instance.new("Frame")
    root.Name = "Dropdown"
    root.BackgroundTransparency = 1
    root.BorderSizePixel = 0
    root.ClipsDescendants = true
    root.Size = UDim2.new(1, 0, 0, 36)

    local trigger = Instance.new("TextButton")
    trigger.Name = "TextButton"
    trigger.AutoButtonColor = false
    trigger.BackgroundColor3 = T.BgInput
    trigger.BorderSizePixel = 0
    T.ApplyFont(trigger, "Medium")
    trigger.TextColor3 = T.TextPrimary
    trigger.TextSize = T.Sizes.Control
    trigger.TextXAlignment = Enum.TextXAlignment.Left
    trigger.TextTruncate = Enum.TextTruncate.AtEnd
    trigger.Size = UDim2.new(1, 0, 0, 36)
    T.ApplyCorner(trigger, T.Radius.Control)
    local triggerStroke = T.ApplyStroke(trigger, T.Border, 1, 0.22)
    T.BindRole(trigger, "BackgroundColor3", "BgInput")
    T.BindRole(triggerStroke, "Color", "Border")
    -- Proper UIPadding instead of space-prefix hacks
    local trigPad = Instance.new("UIPadding")
    trigPad.Name = "TriggerPadding"
    trigPad.PaddingLeft = UDim.new(0, 12)
    trigPad.PaddingRight = UDim.new(0, 34)
    trigPad.Parent = trigger
    trigger.Parent = root

    local chev = Icons.Create(root, "chevron_right", 14, T.TextSecondary, {
      Name = "ImageLabel",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(1, -18, 0, 18),
      ZIndex = 3,
    })
    chev.Rotation = 0

    local drawer = Instance.new("Frame")
    drawer.Name = "Frame"
    drawer.BackgroundColor3 = T.BgInput
    drawer.BorderSizePixel = 0
    drawer.ClipsDescendants = true
    drawer.Position = UDim2.new(0, 0, 0, 40)
    drawer.Size = UDim2.new(1, 0, 1, -40)
    drawer.Visible = false
    T.ApplyCorner(drawer, T.Radius.Control)
    local drawerStroke = T.ApplyStroke(drawer, T.Border, 1, 0.22)
    T.BindRole(drawer, "BackgroundColor3", "BgInput")
    T.BindRole(drawerStroke, "Color", "Border")
    drawer.Parent = root

    local searchRow = Instance.new("Frame")
    searchRow.Name = "SearchRow"
    searchRow.BackgroundColor3 = T.BgSubCard
    searchRow.BorderSizePixel = 0
    searchRow.Position = UDim2.fromOffset(6, 6)
    searchRow.Size = UDim2.new(1, -12, 0, 30)
    searchRow.Visible = false
    T.ApplyCorner(searchRow, 6)
    local searchRowStroke = T.ApplyStroke(searchRow, T.Border, 1, 0.3)
    T.BindRole(searchRow, "BackgroundColor3", "BgSubCard")
    if searchRowStroke then T.BindRole(searchRowStroke, "Color", "Border") end
    searchRow.Parent = drawer

    Icons.Create(searchRow, "search", 13, T.TextMuted, {
      Name = "SearchIcon",
      AnchorPoint = Vector2.new(0, 0.5),
      Position = UDim2.new(0, 9, 0.5, 0),
    })

    local searchTb = Instance.new("TextBox")
    searchTb.Name = "SearchInput"
    searchTb.BackgroundTransparency = 1
    searchTb.ClearTextOnFocus = false
    searchTb.ClipsDescendants = true
    T.ApplyFont(searchTb, "Body")
    searchTb.PlaceholderText = "Filter options..."
    searchTb.PlaceholderColor3 = T.TextMuted
    searchTb.TextColor3 = T.TextPrimary
    searchTb.TextSize = 12
    searchTb.TextXAlignment = Enum.TextXAlignment.Left
    searchTb.Text = ""
    searchTb.Position = UDim2.fromOffset(28, 0)
    searchTb.Size = UDim2.new(1, -36, 1, 0)
    searchTb.Parent = searchRow
    pcall(function()
      searchTb.Focused:Connect(function()
        if searchRowStroke then searchRowStroke.Color = T.BorderActive; searchRowStroke.Transparency = 0.05 end
      end)
      searchTb.FocusLost:Connect(function()
        if searchRowStroke then searchRowStroke.Color = T.Border; searchRowStroke.Transparency = 0.3 end
      end)
    end)

    local listScroll = Instance.new("ScrollingFrame")
    listScroll.Name = "ScrollingFrame"
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.BackgroundTransparency = 1
    listScroll.BorderSizePixel = 0
    listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    listScroll.ScrollBarThickness = (_R[82] == true) and 4 or 6
    listScroll.ScrollBarImageColor3 = T.TextMuted
    listScroll.ScrollBarImageTransparency = 0.55
    T.BindRole(listScroll, "ScrollBarImageColor3", "TextMuted")
    listScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    listScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    listScroll.Position = UDim2.new(0, 4, 0, 4)
    listScroll.Size = UDim2.new(1, -8, 1, -8)
    listScroll.ZIndex = 2
    listScroll.Parent = drawer

    local listLay = Instance.new("UIListLayout")
    listLay.SortOrder = Enum.SortOrder.LayoutOrder
    listLay.Padding = UDim.new(0, 3)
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
    T.ApplyFont(item, "Medium")
    item.TextColor3 = T.TextSecondary
    item.TextSize = T.Sizes.Control
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.TextTruncate = Enum.TextTruncate.AtEnd
    item.Size = UDim2.new(1, 0, 0, 30)
    item.ZIndex = 2
    T.ApplyCorner(item, 6)

    local pad = Instance.new("UIPadding")
    pad.Name = "ItemPadding"
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 32)
    pad.Parent = item

    local checkBadge = Instance.new("Frame")
    checkBadge.Name = "CheckBadge"
    checkBadge.BackgroundColor3 = T.AccentDim
    checkBadge.BorderSizePixel = 0
    checkBadge.AnchorPoint = Vector2.new(1, 0.5)
    checkBadge.Position = UDim2.new(1, 24, 0.5, 0) -- inside padded button right edge (adjusted below)
    checkBadge.Size = UDim2.fromOffset(20, 18)
    checkBadge.Visible = false
    checkBadge.ZIndex = 3
    T.ApplyCorner(checkBadge, 5)
    local cbStroke = T.ApplyStroke(checkBadge, T.Accent, 1, 0.5)
    -- NOTE: UIPadding affects child layout inside TextButton, so keep Right offset compensated
    checkBadge.Position = UDim2.new(1, 26, 0.5, 0)
    local cbIco = Icons.Create(checkBadge, "check", 12, T.Accent, {
      Name = "CheckIcon",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 4,
    })
    checkBadge.Parent = item
    if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { checkBadge, T.AccentDim, role = "dim" })
      table.insert(Atlas.UI.Elements.uicolor, { cbIco, T.Accent, prop = "ImageColor3" })
      if cbStroke then table.insert(Atlas.UI.Elements.uicolor, { cbStroke, T.Accent, role = "stroke" }) end
    end

    return item, checkBadge, pad
  end

  function Build.Slider()
    local root = Instance.new("Frame")
    root.Name = "Slider"
    root.BackgroundColor3 = T.BgSubCard
    root.BackgroundTransparency = 0.25
    root.BorderSizePixel = 0
    root.Size = UDim2.new(1, 0, 0, 54)
    T.ApplyCorner(root, T.Radius.Control)
    local cardStroke = T.ApplyStroke(root, T.Border, 1, 0.3)
    T.BindRole(root, "BackgroundColor3", "BgSubCard")
    if cardStroke then T.BindRole(cardStroke, "Color", "Border") end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "TextLabel"
    titleLbl.BackgroundTransparency = 1
    T.ApplyFont(titleLbl, "Medium")
    titleLbl.Text = ""
    titleLbl.TextColor3 = T.TextPrimary
    titleLbl.TextSize = T.Sizes.Control
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Position = UDim2.fromOffset(11, 6)
    titleLbl.Size = UDim2.new(1, -76, 0, 18)
    titleLbl.Parent = root

    local valPill = Instance.new("TextLabel")
    valPill.Name = "Value"
    valPill.BackgroundColor3 = T.BgInput
    valPill.BorderSizePixel = 0
    T.ApplyFont(valPill, "Mono")
    valPill.Text = "0"
    valPill.TextColor3 = T.AccentSoft
    valPill.TextSize = 12
    valPill.TextXAlignment = Enum.TextXAlignment.Center
    valPill.Position = UDim2.new(1, -62, 0, 6)
    valPill.Size = UDim2.fromOffset(52, 18)
    T.ApplyCorner(valPill, 5)
    local valStroke = T.ApplyStroke(valPill, T.Border, 1, 0.3)
    T.BindRole(valPill, "BackgroundColor3", "BgInput")
    if valStroke then T.BindRole(valStroke, "Color", "Border") end
    valPill.Parent = root

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.BackgroundColor3 = T.BgInput
    track.BorderSizePixel = 0
    track.Position = UDim2.new(0, 14, 0, 38)
    track.Size = UDim2.new(1, -28, 0, 6)
    T.ApplyCorner(track, 3)
    T.BindRole(track, "BackgroundColor3", "BgInput")
    track.Parent = root

    local fill = Instance.new("Frame")
    fill.Name = "Frame"
    fill.BackgroundColor3 = Color3.new(1, 1, 1)
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.ZIndex = 1
    T.ApplyCorner(fill, 3)
    local fillGrad = T.ApplyGradient(fill, T.AccentDark, T.AccentSoft, 0)
    fill.Parent = track

    local thumbHalo = Instance.new("Frame")
    thumbHalo.Name = "ThumbHalo"
    thumbHalo.AnchorPoint = Vector2.new(0.5, 0.5)
    thumbHalo.BackgroundColor3 = T.Accent
    thumbHalo.BackgroundTransparency = 1
    thumbHalo.BorderSizePixel = 0
    thumbHalo.Position = UDim2.new(0, 0, 0.5, 0)
    thumbHalo.Size = UDim2.fromOffset(22, 22)
    thumbHalo.ZIndex = 2
    T.ApplyCorner(thumbHalo, 11)
    thumbHalo.Parent = track

    local thumb = Instance.new("Frame")
    thumb.Name = "Thumb"
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.BorderSizePixel = 0
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.Size = UDim2.fromOffset(14, 14)
    thumb.ZIndex = 3
    T.ApplyCorner(thumb, 7)
    local thumbStroke = T.ApplyStroke(thumb, T.Accent, 2, 0.08)
    thumb.Parent = track

    local hitbox = Instance.new("TextButton")
    hitbox.Name = "TextButton"
    hitbox.BackgroundTransparency = 1
    hitbox.BorderSizePixel = 0
    T.ApplyFont(hitbox, "Body")
    hitbox.Text = ""
    hitbox.Position = UDim2.new(0, 6, 0, 20)
    hitbox.Size = UDim2.new(1, -12, 0, 34)
    hitbox.ZIndex = 4
    hitbox.Parent = root

    local drag = T.CreateDragDetector(hitbox, true, false)

    return root, titleLbl, valPill, track, fill, thumb, thumbStroke, hitbox, drag, fillGrad, thumbHalo, cardStroke, valStroke
  end

  function Build.Modal()
    local modal = Instance.new("Frame")
    modal.Name = "AtlasModal"
    modal.Active = true
    modal.BackgroundColor3 = T.BgBase
    modal.BackgroundTransparency = 0.02
    modal.BorderSizePixel = 0
    modal.ClipsDescendants = true
    modal.Position = UDim2.new(0.5, -230, 0.5, -260)
    modal.Size = UDim2.fromOffset(460, 520)
    modal.ZIndex = 95
    T.ApplyCorner(modal, T.Radius.Window)
    T.ApplyRimStroke(modal, nil, nil, 1, 0.14, 135)
    T.ApplyTopSpec(modal, 0.88, 22, 99)
    T.BindRole(modal, "BackgroundColor3", "BgBase")

    local body = Instance.new("Frame")
    body.Name = "Frame"
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ClipsDescendants = true
    body.Position = UDim2.new(0, 0, 0, 46)
    body.Size = UDim2.new(1, 0, 1, -46)
    body.ZIndex = 96
    body.Parent = modal

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "ScrollingFrame"
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollBarThickness = (_R[82] == true) and 4 or 6
    scroll.ScrollBarImageColor3 = T.TextMuted
    scroll.ScrollBarImageTransparency = 0.55
    T.BindRole(scroll, "ScrollBarImageColor3", "TextMuted")
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    scroll.Position = UDim2.new(0, 0, 0, 0)
    scroll.Size = UDim2.new(1, 0, 1, -54)
    scroll.ZIndex = 96
    scroll.Parent = body

    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
    lay.Padding = UDim.new(0, 8)
    lay.Parent = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 16)
    pad.PaddingRight = UDim.new(0, 16)
    pad.PaddingTop = UDim.new(0, 14)
    pad.PaddingBottom = UDim.new(0, 18)
    pad.Parent = scroll

    local searchTb = Instance.new("TextBox")
    searchTb.Name = "TextBox"
    searchTb.BackgroundColor3 = T.BgInput
    searchTb.BorderSizePixel = 0
    searchTb.ClipsDescendants = true
    T.ApplyFont(searchTb, "Body")
    searchTb.TextColor3 = T.TextPrimary
    searchTb.PlaceholderColor3 = T.TextMuted
    searchTb.TextSize = T.Sizes.Control
    searchTb.PlaceholderText = "Search..."
    searchTb.Text = ""
    searchTb.ClearTextOnFocus = false
    searchTb.LayoutOrder = -100
    searchTb.Size = UDim2.new(1, 0, 0, 36)
    searchTb.ZIndex = 97
    T.ApplyCorner(searchTb, T.Radius.Control)
    local mSearchStroke = T.ApplyStroke(searchTb, T.Border, 1, 0.22)
    T.BindRole(searchTb, "BackgroundColor3", "BgInput")
    if mSearchStroke then T.BindRole(mSearchStroke, "Color", "Border") end
    pcall(function()
      searchTb.Focused:Connect(function()
        if mSearchStroke then mSearchStroke.Color = T.BorderActive; mSearchStroke.Transparency = 0 end
      end)
      searchTb.FocusLost:Connect(function()
        if mSearchStroke then mSearchStroke.Color = T.Border; mSearchStroke.Transparency = 0.22 end
      end)
    end)
    local sPad = Instance.new("UIPadding")
    sPad.PaddingLeft = UDim.new(0, 12)
    sPad.PaddingRight = UDim.new(0, 12)
    sPad.Parent = searchTb
    searchTb.Parent = scroll

    local footerDiv = Instance.new("Frame")
    footerDiv.Name = "FooterDivider"
    footerDiv.BackgroundColor3 = T.Border
    footerDiv.BackgroundTransparency = 0.3
    footerDiv.BorderSizePixel = 0
    footerDiv.Position = UDim2.new(0, 12, 1, -54)
    footerDiv.Size = UDim2.new(1, -24, 0, 1)
    footerDiv.ZIndex = 97
    T.BindRole(footerDiv, "BackgroundColor3", "Border")
    footerDiv.Parent = body

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.AutoButtonColor = false
    closeBtn.BackgroundColor3 = T.BgSurface
    closeBtn.BorderSizePixel = 0
    T.ApplyFont(closeBtn, "Heading")
    closeBtn.Text = "Close"
    closeBtn.TextColor3 = T.TextPrimary
    closeBtn.TextSize = T.Sizes.Control
    closeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    closeBtn.Position = UDim2.new(0.5, 0, 1, -27)
    closeBtn.Size = UDim2.fromOffset(116, 34)
    closeBtn.ZIndex = 98
    T.ApplyCorner(closeBtn, T.Radius.Control)
    local closeStroke = T.ApplyStroke(closeBtn, T.Border, 1, 0.22)
    T.BindRole(closeBtn, "BackgroundColor3", "BgSurface")
    if closeStroke then T.BindRole(closeStroke, "Color", "Border") end
    pcall(function()
      local hv = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
      closeBtn.MouseEnter:Connect(function()
        T.Tween(closeBtn, hv, { BackgroundColor3 = T.BgHover })
        if closeStroke then closeStroke.Color = T.BorderActive; closeStroke.Transparency = 0.3 end
      end)
      closeBtn.MouseLeave:Connect(function()
        T.Tween(closeBtn, hv, { BackgroundColor3 = T.BgSurface })
        if closeStroke then closeStroke.Color = T.Border; closeStroke.Transparency = 0.22 end
      end)
    end)
    closeBtn.Parent = body

    return modal, body, scroll, searchTb, closeBtn, lay
  end

  function Build.ColorWheel()
    local cp = Instance.new("Frame")
    cp.Name = "ColorWheel"
    cp.BackgroundTransparency = 1
    cp.BorderSizePixel = 0
    cp.Size = UDim2.fromOffset(180, 180)

    local drag = T.CreateDragDetector(cp, false, false)

    local wheel = Instance.new("ImageLabel")
    wheel.Name = "ImageLabel"
    wheel.BackgroundColor3 = T.BgSurface
    wheel.BackgroundTransparency = 0.85
    wheel.BorderSizePixel = 0
    wheel.Image = "rbxassetid://102199950536953"
    wheel.ScaleType = Enum.ScaleType.Fit
    wheel.Size = UDim2.fromScale(1, 1)
    T.ApplyCorner(wheel, 90)
    T.ApplyStroke(wheel, T.Border, 1, 0.35)
    wheel.Parent = cp

    -- Pure Roblox-native vector crosshair ring (crisp at all DPIs, zero external decal dependency)
    local cursor = Instance.new("Frame")
    cursor.Name = "ImageLabel"
    cursor.AnchorPoint = Vector2.new(0.5, 0.5)
    cursor.BackgroundColor3 = Color3.fromRGB(12, 15, 22)
    cursor.BackgroundTransparency = 0.72
    cursor.BorderSizePixel = 0
    cursor.Position = UDim2.fromScale(0.5, 0.5)
    cursor.Size = UDim2.fromOffset(16, 16)
    T.ApplyCorner(cursor, 8)
    T.ApplyStroke(cursor, Color3.fromRGB(255, 255, 255), 2, 0)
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
    T.ApplyFont(line, "MonoReg")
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
        local topMin = getSafeTopInset() + 6
        local w = (targetWindow.AbsoluteSize and targetWindow.AbsoluteSize.X > 0) and targetWindow.AbsoluteSize.X or targetWindow.Size.X.Offset
        local nx = math.clamp(startPos.X.Offset + delta.X, -math.max(0, w - 80), math.max(16, vp.X - 80))
        local ny = math.clamp(startPos.Y.Offset + delta.Y, topMin, math.max(topMin + 32, vp.Y - 48))
        targetWindow.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
      end,
    })
    return drag
  end
  Atlas.UI._attachHeaderDrag = attachHeaderDrag

  _R[162] = function(parentWin, titleText, onToggleExpand, skipAccent)
    local bar, titleLbl, collapseBtn, dot, _, chevImg = Build.Bar()
    titleLbl.Text = tostring(titleText or "")
    bar.Parent = parentWin
    local dragZone = Instance.new("Frame")
    dragZone.Name = "DragZone"
    dragZone.BackgroundTransparency = 1
    dragZone.BorderSizePixel = 0
    dragZone.Size = UDim2.fromScale(1, 1)
    dragZone.ZIndex = 4
    dragZone.Parent = bar
    attachHeaderDrag(dragZone, parentWin)

    local expanded = true
    collapseBtn.MouseButton1Click:Connect(function()
      expanded = not expanded
      if chevImg then
        T.Tween(chevImg, BAR_TWEEN, { Rotation = expanded and 90 or 0 })
      end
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
  -- 5. Redesigned Studio Console Window (UICorner-Safe Transparent Header + Lucide Icons)
  -- --------------------------------------------------------------------------
  local isDesktop = (_R[82] == true)
  local vp = getViewportSize()

  local consoleW = isDesktop and 500 or math.min(460, math.max(334, math.floor(vp.X * 0.86)))
  local consoleH = isDesktop and 320 or math.min(250, math.max(170, math.floor(vp.Y * 0.56)))
  consoleW = math.min(consoleW, math.max(270, math.floor(vp.X - 24)))
  consoleH = math.min(consoleH, math.max(170, math.floor(vp.Y - 48)))
  local consoleMinSz = Vector2.new(math.min(isDesktop and 400 or 334, consoleW), math.min(isDesktop and 220 or 170, consoleH))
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
  local safeTop = getSafeTopInset()
  local cPosX = math.clamp(math.floor(vp.X - consoleW - 18), 8, math.max(8, math.floor(vp.X - consoleW - 8)))
  local cPosY = math.clamp(math.floor(vp.Y - consoleH - 18), math.max(40, safeTop + 6), math.max(math.max(40, safeTop + 6), math.floor(vp.Y - consoleH - 8)))
  consoleFrame.Position = UDim2.fromOffset(cPosX, cPosY)
  consoleFrame.Size = UDim2.fromOffset(consoleW, consoleH)
  consoleFrame.Visible = false
  consoleFrame.ZIndex = 40
  T.ApplyCorner(consoleFrame, 12)
  T.ApplyRimStroke(consoleFrame, nil, nil, 1, 0.16, 135)
  T.ApplyTopSpec(consoleFrame, 0.90, 18, 45)
  T.BindRole(consoleFrame, "BackgroundColor3", "BgInput")

  -- Subtle elevation shadow behind floating Console so it separates crisply over MainFrame cards
  local oldConsoleShadow = findDirectChild(Atlas.UI.ScreenGui, "ConsoleShadow")
  if oldConsoleShadow then pcall(function() oldConsoleShadow:Destroy() end) end
  local consoleShadow = Instance.new("Frame")
  consoleShadow.Name = "ConsoleShadow"
  consoleShadow.BackgroundColor3 = Color3.fromRGB(2, 4, 9)
  consoleShadow.BackgroundTransparency = 0.52
  consoleShadow.BorderSizePixel = 0
  consoleShadow.Position = UDim2.fromOffset(cPosX - 6, cPosY - 2)
  consoleShadow.Size = UDim2.fromOffset(consoleW + 12, consoleH + 12)
  consoleShadow.Visible = false
  consoleShadow.ZIndex = 39
  T.ApplyCorner(consoleShadow, 15)
  consoleShadow.Parent = Atlas.UI.ScreenGui
  Atlas.UI._consoleShadow = consoleShadow

  local function syncConsoleShadow()
    if not (consoleShadow and consoleShadow.Parent and consoleFrame) then return end
    local p = consoleFrame.Position
    local s = consoleFrame.Size
    local uis = consoleFrame:FindFirstChild("UIScale")
    local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
    consoleShadow.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset - 6 * sc), p.Y.Scale, math.floor(p.Y.Offset - 2 * sc))
    consoleShadow.Size = UDim2.new(s.X.Scale, math.floor(s.X.Offset * sc + 12 * sc), s.Y.Scale, math.floor(s.Y.Offset * sc + 12 * sc))
    consoleShadow.Visible = consoleFrame.Visible
    local cCorner = findDirectChild(consoleShadow, nil, "UICorner")
    if cCorner then cCorner.CornerRadius = UDim.new(0, math.floor(15 * sc)) end
  end
  Atlas.UI._syncConsoleShadow = syncConsoleShadow
  pcall(function()
    if type(consoleFrame.GetPropertyChangedSignal) == "function" then
      consoleFrame:GetPropertyChangedSignal("Position"):Connect(syncConsoleShadow)
      consoleFrame:GetPropertyChangedSignal("Size"):Connect(syncConsoleShadow)
      consoleFrame:GetPropertyChangedSignal("Visible"):Connect(syncConsoleShadow)
    end
  end)

  -- Transparent 44px Header Bar (zero square-corner poke-through!)
  local consoleBar = Instance.new("Frame")
  consoleBar.Name = "Bar"
  consoleBar.BackgroundTransparency = 1
  consoleBar.BorderSizePixel = 0
  consoleBar.Size = UDim2.new(1, 0, 0, 44)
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
  consoleDiv.BackgroundTransparency = 0.3
  consoleDiv.BorderSizePixel = 0
  consoleDiv.Position = UDim2.new(0, 12, 1, -1)
  consoleDiv.Size = UDim2.new(1, -24, 0, 1)
  consoleDiv.ZIndex = 43
  T.BindRole(consoleDiv, "BackgroundColor3", "Border")
  consoleDiv.Parent = consoleBar

  local consoleBadge = Instance.new("Frame")
  consoleBadge.Name = "Glyph"
  consoleBadge.BackgroundColor3 = T.AccentDim
  consoleBadge.BorderSizePixel = 0
  consoleBadge.Position = UDim2.fromOffset(12, 9)
  consoleBadge.Size = UDim2.fromOffset(26, 26)
  consoleBadge.ZIndex = 43
  T.ApplyCorner(consoleBadge, 7)
  local cBadgeStroke = T.ApplyStroke(consoleBadge, T.Accent, 1, 0.5)
  consoleBadge.Parent = consoleBar
  local cBadgeIcon = Icons.Create(consoleBadge, "terminal", 14, T.Accent, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 44,
  })
  table.insert(Atlas.UI.Elements.uicolor, { consoleBadge, T.AccentDim, role = "dim" })
  table.insert(Atlas.UI.Elements.uicolor, { cBadgeIcon, T.Accent, prop = "ImageColor3" })
  if cBadgeStroke then table.insert(Atlas.UI.Elements.uicolor, { cBadgeStroke, T.Accent, role = "stroke" }) end

  local consoleTitle = Instance.new("TextLabel")
  consoleTitle.Name = "TextLabel"
  consoleTitle.BackgroundTransparency = 1
  T.ApplyFont(consoleTitle, "Heading")
  consoleTitle.Text = "Console"
  consoleTitle.TextColor3 = T.TextPrimary
  consoleTitle.TextSize = 14
  consoleTitle.TextXAlignment = Enum.TextXAlignment.Left
  consoleTitle.Position = UDim2.fromOffset(46, 0)
  consoleTitle.Size = UDim2.fromOffset(96, 44)
  consoleTitle.Visible = (consoleW >= 435)
  consoleTitle.ZIndex = 43
  consoleTitle.Parent = consoleBar

  -- Level Filter Pills: ALL / INFO / WARN / ERR
  local activeFilter = "ALL"
  local filterButtons = {}
  local filterStrokes = {}
  local compactConsole = (consoleW < 330)
  local filterSpecs = compactConsole and {
    { key = "ALL",   label = "ALL",  w = 30, xOff = -232, isAccent = true },
    { key = "Info",  label = "INF",  w = 32, xOff = -198, bg = T.InfoSoft,    fg = T.Cyan },
    { key = "Warn",  label = "WRN",  w = 34, xOff = -162, bg = T.WarningSoft, fg = T.Warning },
    { key = "Error", label = "ERR",  w = 30, xOff = -124, bg = T.DangerSoft,  fg = T.Danger },
  } or {
    { key = "ALL",   label = "ALL",  w = 38, xOff = -286, isAccent = true },
    { key = "Info",  label = "INFO", w = 42, xOff = -244, bg = T.InfoSoft,    fg = T.Cyan },
    { key = "Warn",  label = "WARN", w = 48, xOff = -198, bg = T.WarningSoft, fg = T.Warning },
    { key = "Error", label = "ERR",  w = 38, xOff = -146, bg = T.DangerSoft,  fg = T.Danger },
  }
  if consoleW < 292 then
    consoleBadge.Visible = false
  end

  local activeEntries = {}
  local labelPool = {}
  local consoleLineSeq = 0
  local statusText = ""
  local statusPersist = false
  local statusStopped = false
  local liveActionText = ""
  local liveActionCat = nil
  local dashboardBuffer = {}
  local dashboardLastFlush = os.clock()
  local webhookBuffer = {}

  local function refreshFilterButtons()
    for _, spec in ipairs(filterSpecs) do
      local btn = filterButtons[spec.key]
      local st = filterStrokes[spec.key]
      if btn then
        local on = (activeFilter == spec.key)
        local bgCol = spec.isAccent and T.AccentDim or spec.bg
        local fgCol = spec.isAccent and T.Accent or spec.fg
        btn.BackgroundColor3 = on and bgCol or T.BgSurface
        btn.TextColor3 = on and fgCol or T.TextSecondary
        if st then
          st.Color = on and fgCol or T.Border
          st.Transparency = on and 0.35 or 0.45
        end
      end
    end
  end
  Atlas.UI._refreshConsoleFilters = refreshFilterButtons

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

  local CONSOLE_HOVER_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

  for _, spec in ipairs(filterSpecs) do
    local fBtn = Instance.new("TextButton")
    fBtn.Name = "Filter_" .. spec.label
    fBtn.AutoButtonColor = false
    fBtn.BackgroundColor3 = T.BgSurface
    fBtn.BorderSizePixel = 0
    T.ApplyFont(fBtn, "Heading")
    fBtn.Text = spec.label
    fBtn.TextColor3 = T.TextSecondary
    fBtn.TextSize = 11
    fBtn.Position = UDim2.new(1, spec.xOff, 0, 10)
    fBtn.Size = UDim2.fromOffset(spec.w, 24)
    fBtn.ZIndex = 43
    T.ApplyCorner(fBtn, 6)
    filterStrokes[spec.key] = T.ApplyStroke(fBtn, T.Border, 1, 0.45)
    fBtn.Parent = consoleBar
    filterButtons[spec.key] = fBtn
    fBtn.MouseEnter:Connect(function()
      if activeFilter ~= spec.key then
        T.Tween(fBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.BgHover })
        fBtn.TextColor3 = T.TextPrimary
      end
    end)
    fBtn.MouseLeave:Connect(function()
      if activeFilter ~= spec.key then
        T.Tween(fBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.BgSurface })
        fBtn.TextColor3 = T.TextSecondary
      end
    end)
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
  T.ApplyFont(clearBtn, "Heading")
  clearBtn.Text = "Clear"
  clearBtn.TextColor3 = T.TextSecondary
  clearBtn.TextSize = 11
  clearBtn.Position = UDim2.new(1, compactConsole and -90 or -98, 0, 10)
  clearBtn.Size = UDim2.fromOffset(compactConsole and 46 or 52, 24)
  clearBtn.ZIndex = 43
  T.ApplyCorner(clearBtn, 6)
  local clearStroke = T.ApplyStroke(clearBtn, T.Border, 1, 0.3)
  T.BindRole(clearBtn, "BackgroundColor3", "BgSurface")
  if clearStroke then T.BindRole(clearStroke, "Color", "Border") end
  clearBtn.Parent = consoleBar
  clearBtn.MouseEnter:Connect(function()
    T.Tween(clearBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.BgHover })
    clearBtn.TextColor3 = T.TextPrimary
    if clearStroke then clearStroke.Color = T.BorderActive end
  end)
  clearBtn.MouseLeave:Connect(function()
    T.Tween(clearBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.BgSurface })
    clearBtn.TextColor3 = T.TextSecondary
    if clearStroke then clearStroke.Color = T.Border end
  end)

  local closeConsoleBtn = Instance.new("TextButton")
  closeConsoleBtn.Name = "CloseBtn"
  closeConsoleBtn.AutoButtonColor = false
  closeConsoleBtn.BackgroundColor3 = T.BgSurface
  closeConsoleBtn.BorderSizePixel = 0
  T.ApplyFont(closeConsoleBtn, "Body")
  closeConsoleBtn.Text = ""
  closeConsoleBtn.Position = UDim2.new(1, -38, 0, 10)
  closeConsoleBtn.Size = UDim2.fromOffset(26, 24)
  closeConsoleBtn.ZIndex = 43
  T.ApplyCorner(closeConsoleBtn, 6)
  local closeConsoleStroke = T.ApplyStroke(closeConsoleBtn, T.Border, 1, 0.3)
  T.BindRole(closeConsoleBtn, "BackgroundColor3", "BgSurface")
  if closeConsoleStroke then T.BindRole(closeConsoleStroke, "Color", "Border") end
  local closeConsoleIco = Icons.Create(closeConsoleBtn, "close", 13, T.TextSecondary, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 44,
  })
  closeConsoleBtn.Parent = consoleBar
  closeConsoleBtn.MouseEnter:Connect(function()
    T.Tween(closeConsoleBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.DangerSoft })
    if closeConsoleIco then closeConsoleIco.ImageColor3 = T.Danger end
    if closeConsoleStroke then closeConsoleStroke.Color = T.Danger end
  end)
  closeConsoleBtn.MouseLeave:Connect(function()
    T.Tween(closeConsoleBtn, CONSOLE_HOVER_TWEEN, { BackgroundColor3 = T.BgSurface })
    if closeConsoleIco then closeConsoleIco.ImageColor3 = T.TextSecondary end
    if closeConsoleStroke then closeConsoleStroke.Color = T.Border end
  end)
  closeConsoleBtn.MouseButton1Click:Connect(function()
    consoleFrame.Visible = false
    if Atlas.Config and Atlas.Config.misc then
      Atlas.Config.misc.console = false
    end
    if Atlas.UI.Elements and Atlas.UI.Elements.debug and Atlas.UI.Elements.debug.console and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.debug.console, false, true)
    elseif Atlas.Utils and Atlas.Utils.SaveConfig then
      pcall(Atlas.Utils.SaveConfig)
    end
    if Atlas.UI._syncConsoleButton then
      Atlas.UI._syncConsoleButton()
    end
  end)

  -- Pinned 2-Line Live Current-Action Banner (Row 1: exact current action, Row 2: active goal/context)
  local liveStatusBar = Instance.new("Frame")
  liveStatusBar.Name = "LiveStatusBar"
  liveStatusBar.Active = false
  liveStatusBar.BackgroundColor3 = T.BgSubCard
  liveStatusBar.BorderSizePixel = 0
  liveStatusBar.ClipsDescendants = true
  liveStatusBar.Position = UDim2.new(0, 10, 0, 48)
  liveStatusBar.Size = UDim2.new(1, -20, 0, 42)
  liveStatusBar.ZIndex = 42
  T.ApplyCorner(liveStatusBar, 6)
  local liveStatusStroke = T.ApplyStroke(liveStatusBar, T.Border, 1, 0.35)
  T.BindRole(liveStatusBar, "BackgroundColor3", "BgSubCard")
  if liveStatusStroke then T.BindRole(liveStatusStroke, "Color", "Border") end
  liveStatusBar.Parent = consoleFrame

  local liveDotHalo = Instance.new("Frame")
  liveDotHalo.Name = "LiveDotHalo"
  liveDotHalo.BackgroundColor3 = T.TextMuted
  liveDotHalo.BackgroundTransparency = 0.78
  liveDotHalo.BorderSizePixel = 0
  liveDotHalo.Position = UDim2.new(0, 6, 0, 6)
  liveDotHalo.Size = UDim2.fromOffset(12, 12)
  liveDotHalo.ZIndex = 42
  T.ApplyCorner(liveDotHalo, UDim.new(1, 0))
  liveDotHalo.Parent = liveStatusBar

  local liveDot = Instance.new("Frame")
  liveDot.Name = "LiveDot"
  liveDot.BackgroundColor3 = T.TextMuted
  liveDot.BorderSizePixel = 0
  liveDot.Position = UDim2.new(0, 9, 0, 9)
  liveDot.Size = UDim2.fromOffset(6, 6)
  liveDot.ZIndex = 43
  T.ApplyCorner(liveDot, UDim.new(1, 0))
  liveDot.Parent = liveStatusBar

  local statusLabel = Instance.new("TextLabel")
  statusLabel.Name = "LiveActionLabel"
  statusLabel.Active = false
  statusLabel.Selectable = false
  statusLabel.BackgroundTransparency = 1
  statusLabel.LayoutOrder = 2147483647
  T.ApplyFont(statusLabel, "Mono")
  statusLabel.TextSize = 12
  statusLabel.TextColor3 = T.TextPrimary
  statusLabel.TextXAlignment = Enum.TextXAlignment.Left
  statusLabel.TextYAlignment = Enum.TextYAlignment.Center
  statusLabel.TextWrapped = false
  statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
  statusLabel.RichText = true
  statusLabel.Position = UDim2.new(0, 21, 0, 2)
  statusLabel.Size = UDim2.new(1, -28, 0, 20)
  statusLabel.ZIndex = 43
  statusLabel.Text = '<font color="#8491AB"><b>[IDLE]</b></font> Waiting for task...'
  statusLabel.Parent = liveStatusBar

  local goalLabel = Instance.new("TextLabel")
  goalLabel.Name = "LiveGoalLabel"
  goalLabel.Active = false
  goalLabel.Selectable = false
  goalLabel.BackgroundTransparency = 1
  T.ApplyFont(goalLabel, "Body")
  goalLabel.TextSize = 11
  goalLabel.TextColor3 = T.TextMuted
  goalLabel.TextXAlignment = Enum.TextXAlignment.Left
  goalLabel.TextYAlignment = Enum.TextYAlignment.Center
  goalLabel.TextWrapped = false
  goalLabel.TextTruncate = Enum.TextTruncate.AtEnd
  goalLabel.RichText = false
  goalLabel.Position = UDim2.new(0, 21, 0, 22)
  goalLabel.Size = UDim2.new(1, -28, 0, 17)
  goalLabel.ZIndex = 43
  goalLabel.Text = "Ready"
  goalLabel.Parent = liveStatusBar

  Atlas.UI.Console.statusBar = liveStatusBar
  Atlas.UI.Console.statusLabel = statusLabel
  Atlas.UI.Console.goalLabel = goalLabel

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
  consoleScroll.ScrollBarThickness = isDesktop and 5 or 7
  consoleScroll.ScrollBarImageColor3 = T.TextMuted
  consoleScroll.ScrollBarImageTransparency = 0.55
  T.BindRole(consoleScroll, "ScrollBarImageColor3", "TextMuted")
  consoleScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  consoleScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
  consoleScroll.Position = UDim2.new(0, 10, 0, 94)
  consoleScroll.Size = UDim2.new(1, -20, 1, -102)
  consoleScroll.ZIndex = 41
  consoleScroll.Parent = consoleFrame
  Atlas.UI.Console.scroll = consoleScroll

  local consoleList = Instance.new("UIListLayout")
  consoleList.Name = "UIListLayout"
  consoleList.SortOrder = Enum.SortOrder.LayoutOrder
  consoleList.Padding = UDim.new(0, 4)
  consoleList.Parent = consoleScroll

  local consolePad = Instance.new("UIPadding")
  consolePad.PaddingRight = UDim.new(0, 4)
  consolePad.PaddingBottom = UDim.new(0, 10)
  consolePad.Parent = consoleScroll

  local cResizeHit = isDesktop and 18 or 28
  local consoleResize = Instance.new("Frame")
  consoleResize.Name = "Resize"
  consoleResize.BackgroundTransparency = 1
  consoleResize.BorderSizePixel = 0
  consoleResize.ZIndex = 45
  consoleResize.Position = UDim2.new(1, -cResizeHit, 1, -cResizeHit)
  consoleResize.Size = UDim2.fromOffset(cResizeHit, cResizeHit)
  consoleResize.Parent = consoleFrame
  local cGripOff = cResizeHit - 18
  for rIdx, off in ipairs({ { 11 + cGripOff, 11 + cGripOff }, { 6 + cGripOff, 11 + cGripOff }, { 11 + cGripOff, 6 + cGripOff } }) do
    local rDot = Instance.new("Frame")
    rDot.Name = "Grip_" .. rIdx
    rDot.BackgroundColor3 = T.TextMuted
    rDot.BackgroundTransparency = 0.3
    rDot.BorderSizePixel = 0
    rDot.Position = UDim2.fromOffset(off[1], off[2])
    rDot.Size = UDim2.fromOffset(3, 3)
    rDot.ZIndex = 46
    T.ApplyCorner(rDot, 2)
    rDot.Parent = consoleResize
  end
  local cResizeDrag = T.CreateDragDetector(consoleResize, false, false)
  local cResizeMouseStart = nil
  local cResizeSizeStart = nil
  T.BindDrag(consoleResize, cResizeDrag, {
    onStart = function(pos)
      cResizeMouseStart = pos
      cResizeSizeStart = Vector2.new(consoleFrame.Size.X.Offset, consoleFrame.Size.Y.Offset)
    end,
    onMove = function(pos)
      if not pos or not cResizeMouseStart or not cResizeSizeStart then return end
      local uis = consoleFrame:FindFirstChild("UIScale")
      local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
      local curVp = getViewportSize()
      local maxW = math.max(220, math.floor((curVp.X - 16) / sc))
      local maxH = math.max(150, math.floor((curVp.Y - 24) / sc))
      local minW = math.min(consoleMinSz.X, maxW)
      local minH = math.min(consoleMinSz.Y, maxH)
      local w = math.clamp(math.floor(cResizeSizeStart.X + (pos.X - cResizeMouseStart.X) / sc), minW, maxW)
      local h = math.clamp(math.floor(cResizeSizeStart.Y + (pos.Y - cResizeMouseStart.Y) / sc), minH, maxH)
      consoleFrame.Size = UDim2.fromOffset(w, h)
      consoleTitle.Visible = (w >= 435)
      consoleCurSz = Vector2.new(w, h)
      _R[76] = consoleCurSz
    end,
  })

  consoleFrame.Parent = Atlas.UI.ScreenGui
  Atlas.UI.Console.main = consoleFrame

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
    T.ApplyFont(lbl, "MonoReg")
    lbl.Visible = true
    lbl.RichText = true
    lbl.TextWrapped = true
    lbl.ZIndex = 42
    return lbl
  end

  local function resolveCategoryColor(cat)
    if cat == "move" then return T.Cyan or Color3.fromRGB(56, 189, 248) end
    if cat == "convert" then return T.Success or Color3.fromRGB(52, 211, 153) end
    if cat == "combat" then return T.Danger or Color3.fromRGB(251, 113, 133) end
    if cat == "quest" then return T.Warning or Color3.fromRGB(251, 191, 36) end
    if cat == "prog" then return Color3.fromRGB(167, 139, 250) end
    return T.Accent or Color3.fromRGB(245, 166, 35)
  end

  local function refreshLiveStatusBanner()
    if not (statusLabel and statusLabel.Parent) then
      return
    end
    statusLabel.Visible = true
    statusLabel.RichText = true
    statusLabel.LayoutOrder = 2147483647
    local primaryText = (liveActionText and liveActionText ~= "") and liveActionText or statusText
    if statusStopped then
      statusLabel.Text = '<font color="#FB7185"><b>[STOPPED]</b></font> Automation paused'
      liveDot.BackgroundColor3 = T.Danger
      liveDotHalo.BackgroundColor3 = T.Danger
      if goalLabel and goalLabel.Parent then
        goalLabel.Text = "Paused"
      end
    elseif primaryText and primaryText ~= "" then
      local ac = resolveCategoryColor(liveActionCat)
      local accentHex = string.format("#%02X%02X%02X", math.round(ac.R * 255), math.round(ac.G * 255), math.round(ac.B * 255))
      statusLabel.Text = '<font color="' .. accentHex .. '"><b>[LIVE]</b></font> ' .. escapeRichText(primaryText)
      liveDot.BackgroundColor3 = ac
      liveDotHalo.BackgroundColor3 = ac
      if goalLabel and goalLabel.Parent then
        if liveActionText ~= "" and statusText ~= "" and liveActionText ~= statusText then
          goalLabel.Text = "Goal: " .. statusText
        elseif Atlas.State and type(Atlas.State.CurrentField) == "string" and Atlas.State.CurrentField ~= ""
          and not string.find(primaryText, Atlas.State.CurrentField, 1, true) then
          goalLabel.Text = "Field: " .. Atlas.State.CurrentField
        else
          goalLabel.Text = "Active"
        end
      end
    else
      statusLabel.Text = '<font color="#8491AB"><b>[IDLE]</b></font> Waiting for task...'
      liveDot.BackgroundColor3 = T.TextMuted
      liveDotHalo.BackgroundColor3 = T.TextMuted
      if goalLabel and goalLabel.Parent then
        goalLabel.Text = "Ready"
      end
    end
  end
  Atlas.UI.Console._refreshStatus = refreshLiveStatusBanner

  Atlas.UI.Console.setLiveAction = function(actionText, category)
    local clean = (type(actionText) == "string") and (string.match(actionText, "^%s*(.-)%s*$") or "") or ""
    if statusStopped and clean ~= "" and Atlas.State and not Atlas.State.IsRunning then
      return
    end
    if Atlas.State then
      Atlas.State.LiveActionText = clean
    end
    if clean == liveActionText and category == liveActionCat then
      return
    end
    liveActionText = clean
    liveActionCat = category
    if clean ~= "" and (not Atlas.State or Atlas.State.IsRunning) then
      statusStopped = false
    end
    refreshLiveStatusBanner()
  end

  Atlas.UI.Console.clearLiveAction = function(onlyIfMatches)
    if onlyIfMatches ~= nil and liveActionText ~= onlyIfMatches then
      return
    end
    if liveActionText == "" and liveActionCat == nil then
      return
    end
    liveActionText = ""
    liveActionCat = nil
    if Atlas.State then
      Atlas.State.LiveActionText = ""
    end
    refreshLiveStatusBanner()
  end

  pcall(function()
    consoleFrame:GetPropertyChangedSignal("Visible"):Connect(function()
      if consoleFrame.Visible then
        refreshLiveStatusBanner()
        if consoleScroll and consoleScroll.Parent and consoleScroll.CanvasPosition.Y <= 2 then
          local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
          consoleScroll.CanvasPosition = Vector2.new(0, maxY)
        end
      end
    end)
  end)

  Atlas.UI.Console.clear = function()
    for _, entry in ipairs(activeEntries) do
      if entry and entry.label then
        recycleLabel(entry.label)
      end
    end
    table.clear(activeEntries)
    if consoleScroll and consoleScroll.Parent then
      consoleScroll.CanvasPosition = Vector2.new(0, 0)
    end
  end

  clearBtn.MouseButton1Click:Connect(function()
    Atlas.UI.Console.clear()
  end)

  Atlas.UI.Console.status = function(skipPersist, ...)
    local text = formatVarargs(...)
    text = string.match(text, "^%s*(.-)%s*$") or ""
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
      if statusPersist and statusText and statusText ~= "" then
        Atlas.UI.Console.log(statusText)
      end
      statusPersist = false
      statusText = ""
      liveActionText = ""
      liveActionCat = nil
      if Atlas.State then
        Atlas.State.LiveActionText = ""
      end
      refreshLiveStatusBanner()
      return
    end

    if statusStopped and Atlas.State and not Atlas.State.IsRunning then
      return
    end
    if not Atlas.State or Atlas.State.IsRunning then
      statusStopped = false
    end
    if statusText == text then
      if not skipPersist then
        liveActionText = ""
        liveActionCat = nil
        if Atlas.State then
          Atlas.State.LiveActionText = ""
        end
      end
      refreshLiveStatusBanner()
      return
    end

    -- Log persistent milestone actions IMMEDIATELY when they start (instead of delayed until the next task overwrites them)
    if not skipPersist then
      Atlas.UI.Console.log(text)
      statusPersist = false
    else
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
        pcall(Atlas.UI.Console.fileLog, "Status", text)
      end
      statusPersist = false
    end

    statusText = text
    liveActionText = ""
    liveActionCat = nil
    if Atlas.State then
      Atlas.State.LiveActionText = ""
    end
    refreshLiveStatusBanner()
  end

  local LEVEL_BADGE_HEX = {
    Info  = { badge = "#38BDF8", tag = "INFO", text = "#F4F6FA" },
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
    local richPrefix = '<font color="#8491AB">[' .. tsStr .. ']</font> <font color="' .. badgeStyle.badge .. '"><b>' .. badgeStyle.tag .. '</b></font>  '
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
      table.insert(activeEntries, {
        label = lbl,
        level = levelStr,
        plain = plainLine,
      })

      local isDisconnected = gates and gates.disconnect
      if not isDisconnected and whCfg and whCfg.enabled and whCfg.console and type(whCfg.url) == "string" and whCfg.url ~= "" then
        if #webhookBuffer >= MAX_WEBHOOK_BUFFER then
          table.remove(webhookBuffer, 1)
        end
        table.insert(webhookBuffer, plainLine)
        local nowWh = os.clock()
        if #webhookBuffer >= 20 or (Atlas.State and Atlas.State._consoleWhLastFlush and (nowWh - Atlas.State._consoleWhLastFlush) >= 30) or (not (Atlas.State and Atlas.State._consoleWhLastFlush) and #webhookBuffer >= 5) then
          if Atlas.State then
            Atlas.State._consoleWhLastFlush = nowWh
          end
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
        recycleLabel(oldest.label)
      end
    end

    if wasPinned then
      local maxY = math.max(0, getListContentY(consoleScroll) - getAbsY(consoleScroll))
      consoleScroll.CanvasPosition = Vector2.new(0, maxY)
    end
  end

  -- Session File Logger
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

  -- --------------------------------------------------------------------------
  -- 6. Floating Hex Mobile Toggle Button & Menu Toggle Keybind
  -- --------------------------------------------------------------------------
  Atlas.UI._userScale = Atlas.UI._userScale or 1

  local function toggleMenuVisibility()
    if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then
      return
    end
    local nextVis = not Atlas.UI.MainFrame.Visible
    Atlas.UI.MainFrame.Visible = nextVis
    if nextVis and type(Atlas.UI.MainFrame) == "userdata" then
      pcall(function()
        local targetSc = (type(Atlas.UI._userScale) == "number" and Atlas.UI._userScale >= 0.8 and Atlas.UI._userScale <= 2) and Atlas.UI._userScale or 1
        local sc = Atlas.UI.MainFrame:FindFirstChild("UIScale")
        if not sc then
          sc = Instance.new("UIScale")
          sc.Parent = Atlas.UI.MainFrame
          if type(sc.GetPropertyChangedSignal) == "function" then
            sc:GetPropertyChangedSignal("Scale"):Connect(function()
              if Atlas.UI._syncWindowShadow then pcall(Atlas.UI._syncWindowShadow) end
            end)
          end
        end
        sc.Scale = targetSc * 0.96
        T.Tween(sc, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = targetSc })
      end)
    end
    if Atlas.UI._syncWindowShadow then
      pcall(Atlas.UI._syncWindowShadow)
    else
      if Atlas.UI._windowShadow then pcall(function() Atlas.UI._windowShadow.Visible = nextVis end) end
      if Atlas.UI._windowShadowOuter then pcall(function() Atlas.UI._windowShadowOuter.Visible = nextVis end) end
    end
    if Atlas.Config.misc and Atlas.Config.misc.console and Atlas.UI.Console and Atlas.UI.Console.main then
      Atlas.UI.Console.main.Visible = nextVis
      if Atlas.UI._syncConsoleShadow then pcall(Atlas.UI._syncConsoleShadow) end
    end
    if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] then
      pcall(function()
        local actModal = Atlas.UI.ActiveBeeSelect[1]
        actModal.Visible = nextVis
        local mMeta = Atlas.UI._modalMeta and Atlas.UI._modalMeta[actModal]
        if mMeta and mMeta.backdrop then
          mMeta.backdrop.Visible = nextVis
        end
      end)
    end
  end
  Atlas.UI.ToggleMenu = toggleMenuVisibility

  do
    local mobileSafeTop = getSafeTopInset()
    local mobileBtn = Instance.new("ImageButton")
    mobileBtn.Name = "ImageButton"
    mobileBtn.AutoButtonColor = false
    mobileBtn.BackgroundColor3 = T.BgBase
    mobileBtn.BackgroundTransparency = 0.04
    mobileBtn.BorderSizePixel = 0
    mobileBtn.Image = ""
    mobileBtn.Position = UDim2.new(1, -64, 0, mobileSafeTop + 14)
    mobileBtn.Size = UDim2.fromOffset(50, 50)
    mobileBtn.ZIndex = 120
    mobileBtn.Visible = (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.mobiletoggle == true) or false
    T.ApplyCorner(mobileBtn, 14)
    local mStroke = T.ApplyStroke(mobileBtn, T.Accent, 1.5, 0.18)
    T.ApplyGradient(mobileBtn, Color3.fromRGB(255, 255, 255), Color3.fromRGB(234, 234, 234), 135)
    T.BindRole(mobileBtn, "BackgroundColor3", "BgBase")
    Atlas.UI.MobileToggleButton = mobileBtn

    local hexIcon = Icons.Create(mobileBtn, "hexagon", 24, T.Accent, {
      Name = "HexIcon",
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.fromScale(0.5, 0.5),
      ZIndex = 121,
    })

    local hexGlyph = Instance.new("TextLabel")
    hexGlyph.Name = "HexCenter"
    hexGlyph.BackgroundTransparency = 1
    T.ApplyFont(hexGlyph, "Display")
    hexGlyph.Text = "A"
    hexGlyph.TextColor3 = T.AccentSoft
    hexGlyph.TextSize = 11
    hexGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
    hexGlyph.Position = UDim2.fromScale(0.5, 0.5)
    hexGlyph.Size = UDim2.fromOffset(14, 14)
    hexGlyph.ZIndex = 122
    hexGlyph.Parent = mobileBtn

    pcall(function()
      local hv = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
      mobileBtn.MouseEnter:Connect(function()
        T.Tween(mobileBtn, hv, { BackgroundColor3 = T.BgSubCard })
        if mStroke then mStroke.Transparency = 0.04 end
      end)
      mobileBtn.MouseLeave:Connect(function()
        T.Tween(mobileBtn, hv, { BackgroundColor3 = T.BgBase })
        if mStroke then mStroke.Transparency = 0.18 end
      end)
    end)

    table.insert(Atlas.UI.Elements.uicolor, { hexIcon, T.Accent, prop = "ImageColor3" })
    table.insert(Atlas.UI.Elements.uicolor, { hexGlyph, T.AccentSoft, role = "soft", prop = "TextColor3" })
    if mStroke then
      table.insert(Atlas.UI.Elements.uicolor, { mStroke, T.Accent, role = "stroke" })
    end

    local lastMobileToggleAt = 0
    local function fireMobileToggle()
      local now = os.clock()
      if (now - lastMobileToggleAt) < 0.15 then return end
      lastMobileToggleAt = now
      toggleMenuVisibility()
    end

    local mDrag = T.CreateDragDetector(mobileBtn, false, true)
    if mDrag then
      pcall(function()
        if Atlas.UI and Atlas.UI.ScreenGui then
          mDrag.BoundingUI = Atlas.UI.ScreenGui
        end
      end)
      local mStartPos = nil
      local mDragged = false
      mDrag.DragStart:Connect(function(pos)
        mStartPos = pos
        mDragged = false
      end)
      pcall(function()
        mDrag.DragContinue:Connect(function(pos)
          if mStartPos and pos and (pos - mStartPos).Magnitude >= 12 then
            mDragged = true
          end
        end)
      end)
      mDrag.DragEnd:Connect(function(endPos)
        local minSafeY = getSafeTopInset() + 6
        local vpNow = getViewportSize()
        local absP = mobileBtn.AbsolutePosition
        if absP and absP.Y < minSafeY then
          mobileBtn.Position = UDim2.fromOffset(math.clamp(math.floor(absP.X), 4, math.max(4, math.floor(vpNow.X) - 54)), minSafeY)
        end
        if not mDragged and endPos and mStartPos and (endPos - mStartPos).Magnitude < 12 then
          fireMobileToggle()
        end
        mStartPos = nil
      end)
      -- Crisp quick taps on Mobile often fire Activated/MouseButton1Click without crossing UIDragDetector's drag threshold
      mobileBtn.MouseButton1Click:Connect(function()
        if not mDragged then
          fireMobileToggle()
        end
        mDragged = false
      end)
    else
      local mStartMouse, mStartBtnPos, mMoved = nil, nil, false
      T.BindDrag(mobileBtn, nil, {
        onStart = function(pos)
          mStartMouse = pos
          local ap = mobileBtn.AbsolutePosition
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
          mStartBtnPos = Vector2.new((ap and ap.X or 12) + ins.X, (ap and ap.Y or 120) + ins.Y)
          mMoved = false
        end,
        onMove = function(pos)
          if not mStartMouse or not mStartBtnPos or not pos then return end
          local delta = pos - mStartMouse
          if delta.Magnitude >= 12 then mMoved = true end
          local vpNow = (Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.AbsoluteSize) or Vector2.new(800, 480)
          local minSafeY = math.max(36, getSafeTopInset() + 6)
          local nx = math.clamp(math.floor(mStartBtnPos.X + delta.X), 4, math.max(4, math.floor(vpNow.X) - 54))
          local ny = math.clamp(math.floor(mStartBtnPos.Y + delta.Y), minSafeY, math.max(minSafeY, math.floor(vpNow.Y) - 54))
          mobileBtn.Position = UDim2.fromOffset(nx, ny)
        end,
        onEnd = function()
          if not mMoved then
            fireMobileToggle()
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
  -- 7. Main Window Shell (Obsidian Honey Studio v2: 860x560, 54px Transparent Header,
  --    186px Floating Inset NavRail, Soft Outer Shadow, Zero Corner Poke-Through)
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
  local winSafeTop = getSafeTopInset()
  if isDesktop then
    mainW = math.min(860, math.max(640, math.floor(vp.X - 32)))
    mainH = math.min(560, math.max(420, math.floor(vp.Y - math.max(48, winSafeTop + 24))))
    minW = math.min(640, mainW)
    minH = math.min(400, mainH)
  else
    mainW = math.min(660, math.max(330, math.floor(vp.X * 0.94)))
    mainH = math.min(440, math.max(250, math.floor((vp.Y - winSafeTop) * 0.86)))
    minW = math.min(330, mainW)
    minH = math.min(250, mainH)
  end
  local mainPosX = math.clamp(math.floor((vp.X - mainW) * 0.5), 8, math.max(8, math.floor(vp.X - mainW - 8)))
  local minMainY = math.max(16, winSafeTop + 6)
  local mainPosY = math.clamp(math.floor(winSafeTop + ((vp.Y - winSafeTop) - mainH) * 0.5), minMainY, math.max(minMainY, math.floor(vp.Y - mainH - 8)))

  -- 2-layer soft outer elevation shadow behind MainFrame (pure rounded geometry, zero external texture artifacts)
  local oldShadow = findDirectChild(Atlas.UI.ScreenGui, "WindowShadow")
  if oldShadow then pcall(function() oldShadow:Destroy() end) end
  local oldShadowOuter = findDirectChild(Atlas.UI.ScreenGui, "WindowShadowOuter")
  if oldShadowOuter then pcall(function() oldShadowOuter:Destroy() end) end

  local winShadowOuter = Instance.new("Frame")
  winShadowOuter.Name = "WindowShadowOuter"
  winShadowOuter.BackgroundColor3 = Color3.fromRGB(2, 4, 9)
  winShadowOuter.BackgroundTransparency = 0.80
  winShadowOuter.BorderSizePixel = 0
  winShadowOuter.Position = UDim2.fromOffset(mainPosX - 12, mainPosY - 4)
  winShadowOuter.Size = UDim2.fromOffset(mainW + 24, mainH + 22)
  winShadowOuter.Visible = mainFrame.Visible
  winShadowOuter.ZIndex = 0
  T.ApplyCorner(winShadowOuter, 22)
  winShadowOuter.Parent = Atlas.UI.ScreenGui
  Atlas.UI._windowShadowOuter = winShadowOuter

  local winShadow = Instance.new("Frame")
  winShadow.Name = "WindowShadow"
  winShadow.BackgroundColor3 = Color3.fromRGB(2, 4, 8)
  winShadow.BackgroundTransparency = 0.56
  winShadow.BorderSizePixel = 0
  winShadow.Position = UDim2.fromOffset(mainPosX - 5, mainPosY - 1)
  winShadow.Size = UDim2.fromOffset(mainW + 10, mainH + 10)
  winShadow.Visible = mainFrame.Visible
  winShadow.ZIndex = 0
  T.ApplyCorner(winShadow, 17)
  winShadow.Parent = Atlas.UI.ScreenGui
  Atlas.UI._windowShadow = winShadow

  local function syncShadow()
    if not (winShadow and winShadow.Parent and mainFrame) then return end
    local p = mainFrame.Position
    local s = mainFrame.Size
    local uis = mainFrame:FindFirstChild("UIScale")
    local sc = (uis and type(uis.Scale) == "number" and uis.Scale > 0) and uis.Scale or 1
    winShadow.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset - 5 * sc), p.Y.Scale, math.floor(p.Y.Offset - 1 * sc))
    winShadow.Size = UDim2.new(s.X.Scale, math.floor(s.X.Offset * sc + 10 * sc), s.Y.Scale, math.floor(s.Y.Offset * sc + 10 * sc))
    winShadow.Visible = mainFrame.Visible
    local wsC = findDirectChild(winShadow, nil, "UICorner")
    if wsC then wsC.CornerRadius = UDim.new(0, math.floor(17 * sc)) end
    if winShadowOuter and winShadowOuter.Parent then
      winShadowOuter.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset - 12 * sc), p.Y.Scale, math.floor(p.Y.Offset - 4 * sc))
      winShadowOuter.Size = UDim2.new(s.X.Scale, math.floor(s.X.Offset * sc + 24 * sc), s.Y.Scale, math.floor(s.Y.Offset * sc + 22 * sc))
      winShadowOuter.Visible = mainFrame.Visible
      local wsoC = findDirectChild(winShadowOuter, nil, "UICorner")
      if wsoC then wsoC.CornerRadius = UDim.new(0, math.floor(22 * sc)) end
    end
  end
  Atlas.UI._syncWindowShadow = syncShadow
  pcall(function()
    if type(mainFrame.GetPropertyChangedSignal) == "function" then
      mainFrame:GetPropertyChangedSignal("Position"):Connect(syncShadow)
      mainFrame:GetPropertyChangedSignal("Size"):Connect(syncShadow)
      mainFrame:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
    end
  end)

  mainFrame.Name = "AtlasStudioWindow"
  mainFrame.Active = true
  mainFrame.BackgroundColor3 = T.BgBase
  mainFrame.BackgroundTransparency = 0.03
  mainFrame.BorderSizePixel = 0
  mainFrame.ClipsDescendants = true
  mainFrame.Image = ""
  mainFrame.ScaleType = Enum.ScaleType.Crop
  mainFrame.Position = UDim2.fromOffset(mainPosX, mainPosY)
  mainFrame.Size = UDim2.fromOffset(mainW, mainH)
  mainFrame.ZIndex = 1
  syncShadow()

  T.ApplyCorner(mainFrame, T.Radius.Window)
  T.ApplyRimStroke(mainFrame, nil, nil, 1, 0.14, 135)

  -- Background image dim scrim (named "Frame" for config.lua Window Background compatibility; rounded to prevent UICorner poke-through)
  local bgScrim = Instance.new("Frame")
  bgScrim.Name = "Frame"
  bgScrim.BackgroundColor3 = T.BgBase
  bgScrim.BackgroundTransparency = 1
  bgScrim.BorderSizePixel = 0
  bgScrim.Size = UDim2.fromScale(1, 1)
  bgScrim.ZIndex = 0
  T.ApplyCorner(bgScrim, T.Radius.Window)
  T.BindRole(bgScrim, "BackgroundColor3", "BgBase")
  bgScrim.Parent = mainFrame

  -- Inset Top Ambient Honey Hairline (inset 20px from both ends so it NEVER pokes outside UICorner(14)!)
  local ambientGlow = Instance.new("Frame")
  ambientGlow.Name = "AmbientTopGlow"
  ambientGlow.BackgroundColor3 = T.Accent
  ambientGlow.BorderSizePixel = 0
  ambientGlow.Position = UDim2.new(0, 20, 0, 0)
  ambientGlow.Size = UDim2.new(1, -40, 0, 2)
  ambientGlow.ZIndex = 6
  ambientGlow.Parent = mainFrame
  pcall(function()
    local glowGrad = Instance.new("UIGradient")
    glowGrad.Transparency = NumberSequence.new({
      NumberSequenceKeypoint.new(0, 1),
      NumberSequenceKeypoint.new(0.2, 0.25),
      NumberSequenceKeypoint.new(0.5, 0),
      NumberSequenceKeypoint.new(0.8, 0.25),
      NumberSequenceKeypoint.new(1, 1),
    })
    glowGrad.Parent = ambientGlow
  end)
  table.insert(Atlas.UI.Elements.uicolor, { ambientGlow, T.Accent })

  -- 54px Transparent Top Header Bar (named "Bar" + title child "TextLabel" for config.lua compatibility)
  local topBar = Instance.new("Frame")
  topBar.Name = "Bar"
  topBar.BackgroundTransparency = 1
  topBar.BorderSizePixel = 0
  topBar.Position = UDim2.new(0, 0, 0, 0)
  topBar.Size = UDim2.new(1, 0, 0, 54)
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
  topDivider.BackgroundTransparency = 0.32
  topDivider.BorderSizePixel = 0
  topDivider.Position = UDim2.new(0, 12, 1, -1)
  topDivider.Size = UDim2.new(1, -24, 0, 1)
  topDivider.ZIndex = 5
  T.BindRole(topDivider, "BackgroundColor3", "Border")
  topDivider.Parent = topBar

  -- Left Brand Emblem (32x32 Geometric Honeycomb Tile)
  local emblem = Instance.new("Frame")
  emblem.Name = "Emblem"
  emblem.BackgroundColor3 = T.AccentDim
  emblem.BorderSizePixel = 0
  emblem.Position = UDim2.fromOffset(14, 11)
  emblem.Size = UDim2.fromOffset(32, 32)
  emblem.ZIndex = 5
  T.ApplyCorner(emblem, 9)
  local embStroke = T.ApplyStroke(emblem, T.Accent, 1, 0.35)
  emblem.Parent = topBar

  local embIcon = Icons.Create(emblem, "hexagon", 18, T.Accent, {
    Name = "HexIcon",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 6,
  })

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
  T.ApplyFont(winTitle, "Display")
  winTitle.Text = "Atlas v1.2"
  winTitle.TextColor3 = T.TextPrimary
  winTitle.TextSize = T.Sizes.WindowTitle
  winTitle.TextXAlignment = Enum.TextXAlignment.Left
  winTitle.TextTruncate = Enum.TextTruncate.AtEnd
  winTitle.Position = UDim2.fromOffset(54, 8)
  winTitle.Size = (isDesktop or mainW >= 460) and UDim2.fromOffset(132, 20) or UDim2.new(1, -224, 0, 20)
  winTitle.ZIndex = 5
  winTitle.Parent = topBar

  local winSub = Instance.new("TextLabel")
  winSub.Name = "SubTitle"
  winSub.BackgroundTransparency = 1
  T.ApplyFont(winSub, "Heading")
  winSub.Text = "HONEY STUDIO"
  winSub.TextColor3 = T.TextMuted
  winSub.TextSize = 11
  winSub.TextXAlignment = Enum.TextXAlignment.Left
  winSub.TextTruncate = Enum.TextTruncate.AtEnd
  winSub.Position = UDim2.fromOffset(54, 29)
  winSub.Size = (isDesktop or mainW >= 460) and UDim2.fromOffset(132, 14) or UDim2.new(1, -224, 0, 14)
  winSub.ZIndex = 5
  winSub.Parent = topBar

  -- Live Status Pill (ACTIVE / IDLE / STOPPED)
  local statusPill = Instance.new("Frame")
  statusPill.Name = "StatusPill"
  statusPill.BackgroundColor3 = T.SuccessSoft
  statusPill.BorderSizePixel = 0
  statusPill.Position = UDim2.fromOffset(196, 15)
  statusPill.Size = UDim2.fromOffset(86, 24)
  statusPill.Visible = (mainW >= 460)
  statusPill.ZIndex = 5
  T.ApplyCorner(statusPill, 12)
  local statusStroke = T.ApplyStroke(statusPill, T.Success, 1, 0.45)
  statusPill.Parent = topBar

  local statusDot = Instance.new("Frame")
  statusDot.Name = "Dot"
  statusDot.BackgroundColor3 = T.Success
  statusDot.BorderSizePixel = 0
  statusDot.Position = UDim2.fromOffset(10, 9)
  statusDot.Size = UDim2.fromOffset(6, 6)
  statusDot.ZIndex = 6
  T.ApplyCorner(statusDot, 3)
  statusDot.Parent = statusPill

  local statusPillLbl = Instance.new("TextLabel")
  statusPillLbl.Name = "Label"
  statusPillLbl.BackgroundTransparency = 1
  T.ApplyFont(statusPillLbl, "Heading")
  statusPillLbl.Text = "ACTIVE"
  statusPillLbl.TextColor3 = T.Success
  statusPillLbl.TextSize = 11
  statusPillLbl.TextXAlignment = Enum.TextXAlignment.Left
  statusPillLbl.Position = UDim2.fromOffset(22, 0)
  statusPillLbl.Size = UDim2.new(1, -26, 1, 0)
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
    if mode == "STOPPED" then
      statusStopped = true
      statusPersist = false
      statusText = ""
      liveActionText = ""
      liveActionCat = nil
      if Atlas.State then
        Atlas.State.LastStatusText = ""
        Atlas.State.LiveActionText = ""
      end
      refreshLiveStatusBanner()
    elseif mode == "IDLE" then
      statusStopped = false
      if statusText == "" then
        refreshLiveStatusBanner()
      end
    else
      statusStopped = false
      refreshLiveStatusBanner()
    end
  end

  -- Center Live Search / Filter Box with verified Lucide Search Icon (Active prevents click-through to topDragZone)
  local searchBox = Instance.new("Frame")
  searchBox.Name = "SearchBox"
  searchBox.Active = true
  searchBox.BackgroundColor3 = T.BgInput
  searchBox.BorderSizePixel = 0
  searchBox.Position = UDim2.new(0, 294, 0, 10)
  searchBox.Size = UDim2.new(1, -468, 0, 34)
  searchBox.Visible = (mainW >= 620)
  searchBox.ZIndex = 5
  T.ApplyCorner(searchBox, 9)
  local searchStroke = T.ApplyStroke(searchBox, T.Border, 1, 0.22)
  T.BindRole(searchBox, "BackgroundColor3", "BgInput")
  T.BindRole(searchStroke, "Color", "Border")
  searchBox.Parent = topBar

  Icons.Create(searchBox, "search", 14, T.TextMuted, {
    Name = "SearchIcon",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 11, 0.5, 0),
    ZIndex = 6,
  })

  local searchInput = Instance.new("TextBox")
  searchInput.Name = "SearchInput"
  searchInput.BackgroundTransparency = 1
  searchInput.ClearTextOnFocus = false
  searchInput.ClipsDescendants = true
  T.ApplyFont(searchInput, "Body")
  searchInput.PlaceholderText = (mainW >= 740) and "Search controls & sections..." or "Search..."
  searchInput.PlaceholderColor3 = T.TextMuted
  searchInput.TextColor3 = T.TextPrimary
  searchInput.TextSize = T.Sizes.Control
  searchInput.TextXAlignment = Enum.TextXAlignment.Left
  searchInput.Text = ""
  searchInput.Position = UDim2.fromOffset(32, 0)
  searchInput.Size = UDim2.new(1, -38, 1, 0)
  searchInput.ZIndex = 6
  searchInput.Parent = searchBox
  pcall(function()
    searchBox.InputBegan:Connect(function(inp)
      if inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
        pcall(function() searchInput:CaptureFocus() end)
      end
    end)
  end)

  local clearSearchBtn = Instance.new("TextButton")
  clearSearchBtn.Name = "ClearSearch"
  clearSearchBtn.AutoButtonColor = false
  clearSearchBtn.BackgroundTransparency = 1
  clearSearchBtn.BorderSizePixel = 0
  T.ApplyFont(clearSearchBtn, "Body")
  clearSearchBtn.Text = ""
  clearSearchBtn.Position = UDim2.new(1, -28, 0, 5)
  clearSearchBtn.Size = UDim2.fromOffset(24, 24)
  clearSearchBtn.Visible = false
  clearSearchBtn.ZIndex = 6
  Icons.Create(clearSearchBtn, "close", 13, T.TextSecondary, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 7,
  })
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
      searchStroke.Transparency = 0.22
    end
  end)
  clearSearchBtn.MouseButton1Click:Connect(function()
    searchInput.Text = ""
  end)

  -- Right Header Action Buttons (Lucide Vector Icons, 34px tall)
  local consoleToggleBtn = Instance.new("TextButton")
  consoleToggleBtn.Name = "ConsoleBtn"
  consoleToggleBtn.AutoButtonColor = false
  consoleToggleBtn.BackgroundColor3 = T.BgSurface
  consoleToggleBtn.BorderSizePixel = 0
  T.ApplyFont(consoleToggleBtn, "Body")
  consoleToggleBtn.Text = ""
  consoleToggleBtn.Position = UDim2.new(1, -162, 0, 10)
  consoleToggleBtn.Size = UDim2.fromOffset(70, 34)
  consoleToggleBtn.ZIndex = 5
  T.ApplyCorner(consoleToggleBtn, 9)
  local consoleToggleStroke = T.ApplyStroke(consoleToggleBtn, T.Border, 1, 0.25)
  consoleToggleBtn.Parent = topBar

  local consoleBtnIco = Icons.Create(consoleToggleBtn, "terminal", 14, T.TextSecondary, {
    Name = "Icon",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 10, 0.5, 0),
    ZIndex = 6,
  })
  local consoleBtnLbl = Instance.new("TextLabel")
  consoleBtnLbl.Name = "Label"
  consoleBtnLbl.BackgroundTransparency = 1
  T.ApplyFont(consoleBtnLbl, "Heading")
  consoleBtnLbl.Text = "LOG"
  consoleBtnLbl.TextColor3 = T.TextSecondary
  consoleBtnLbl.TextSize = 11
  consoleBtnLbl.TextXAlignment = Enum.TextXAlignment.Left
  consoleBtnLbl.Position = UDim2.fromOffset(30, 0)
  consoleBtnLbl.Size = UDim2.new(1, -34, 1, 0)
  consoleBtnLbl.ZIndex = 6
  consoleBtnLbl.Parent = consoleToggleBtn

  local function syncConsoleBtnState()
    local isOpen = (consoleFrame and consoleFrame.Visible == true)
    consoleToggleBtn.BackgroundColor3 = isOpen and T.AccentDim or T.BgSurface
    consoleBtnLbl.TextColor3 = isOpen and T.Accent or T.TextSecondary
    consoleBtnIco.ImageColor3 = isOpen and T.Accent or T.TextSecondary
    if consoleToggleStroke then
      consoleToggleStroke.Color = isOpen and T.Accent or T.Border
      consoleToggleStroke.Transparency = isOpen and 0.35 or 0.25
    end
  end
  Atlas.UI._syncConsoleButton = syncConsoleBtnState

  local TOP_HOVER_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

  consoleToggleBtn.MouseEnter:Connect(function()
    if not (consoleFrame and consoleFrame.Visible) then
      T.Tween(consoleToggleBtn, TOP_HOVER_TWEEN, { BackgroundColor3 = T.BgHover })
      consoleBtnLbl.TextColor3 = T.TextPrimary
      consoleBtnIco.ImageColor3 = T.TextPrimary
      if consoleToggleStroke then consoleToggleStroke.Color = T.BorderActive; consoleToggleStroke.Transparency = 0.35 end
    end
  end)
  consoleToggleBtn.MouseLeave:Connect(function()
    syncConsoleBtnState()
  end)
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
  T.ApplyFont(minimizeBtn, "Body")
  minimizeBtn.Text = ""
  minimizeBtn.Position = UDim2.new(1, -84, 0, 10)
  minimizeBtn.Size = UDim2.fromOffset(34, 34)
  minimizeBtn.ZIndex = 5
  T.ApplyCorner(minimizeBtn, 9)
  local minStroke = T.ApplyStroke(minimizeBtn, T.Border, 1, 0.25)
  T.BindRole(minimizeBtn, "BackgroundColor3", "BgSurface")
  if minStroke then T.BindRole(minStroke, "Color", "Border") end
  local minIco = Icons.Create(minimizeBtn, "minus", 14, T.TextSecondary, {
    Name = "Icon",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 6,
  })
  minimizeBtn.Parent = topBar
  Atlas.UI._minimizeIcon = minIco
  minimizeBtn.MouseEnter:Connect(function()
    T.Tween(minimizeBtn, TOP_HOVER_TWEEN, { BackgroundColor3 = T.BgHover })
    minIco.ImageColor3 = T.TextPrimary
    if minStroke then minStroke.Color = T.BorderActive; minStroke.Transparency = 0.35 end
  end)
  minimizeBtn.MouseLeave:Connect(function()
    T.Tween(minimizeBtn, TOP_HOVER_TWEEN, { BackgroundColor3 = T.BgSurface })
    minIco.ImageColor3 = T.TextSecondary
    if minStroke then minStroke.Color = T.Border; minStroke.Transparency = 0.25 end
  end)

  local closeWinBtn = Instance.new("TextButton")
  closeWinBtn.Name = "CloseBtn"
  closeWinBtn.AutoButtonColor = false
  closeWinBtn.BackgroundColor3 = T.BgSurface
  closeWinBtn.BorderSizePixel = 0
  T.ApplyFont(closeWinBtn, "Body")
  closeWinBtn.Text = ""
  closeWinBtn.Position = UDim2.new(1, -44, 0, 10)
  closeWinBtn.Size = UDim2.fromOffset(34, 34)
  closeWinBtn.ZIndex = 5
  T.ApplyCorner(closeWinBtn, 9)
  local closeWinStroke = T.ApplyStroke(closeWinBtn, T.Border, 1, 0.25)
  T.BindRole(closeWinBtn, "BackgroundColor3", "BgSurface")
  if closeWinStroke then T.BindRole(closeWinStroke, "Color", "Border") end
  local closeIco = Icons.Create(closeWinBtn, "close", 14, T.TextSecondary, {
    Name = "Icon",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    ZIndex = 6,
  })
  closeWinBtn.Parent = topBar

  closeWinBtn.MouseEnter:Connect(function()
    T.Tween(closeWinBtn, TOP_HOVER_TWEEN, { BackgroundColor3 = T.DangerSoft })
    closeIco.ImageColor3 = T.Danger
    if closeWinStroke then closeWinStroke.Color = T.Danger end
  end)
  closeWinBtn.MouseLeave:Connect(function()
    T.Tween(closeWinBtn, TOP_HOVER_TWEEN, { BackgroundColor3 = T.BgSurface })
    closeIco.ImageColor3 = T.TextSecondary
    if closeWinStroke then closeWinStroke.Color = T.Border end
  end)
  closeWinBtn.MouseButton1Click:Connect(function()
    toggleMenuVisibility()
  end)

  -- Floating Inset Left Nav Rail (186px desktop, 144px mobile landscape, 48px compact icon-only rail on narrow portrait < 520px)
  local isIconOnlyRail = (not isDesktop) and (mainW < 520)
  local railWidth = isDesktop and 186 or (isIconOnlyRail and 48 or 144)
  local navRail = Instance.new("Frame")
  navRail.Name = "NavRail"
  navRail.BackgroundColor3 = T.BgRail
  navRail.BorderSizePixel = 0
  navRail.ClipsDescendants = true
  navRail.Position = UDim2.new(0, 10, 0, 62)
  navRail.Size = UDim2.new(0, railWidth, 1, -72)
  navRail.ZIndex = 2
  T.ApplyCorner(navRail, T.Radius.Rail)
  local navRailStroke = T.ApplyStroke(navRail, T.BorderSubtle, 1, 0.25)
  T.BindRole(navRail, "BackgroundColor3", "BgRail")
  if navRailStroke then T.BindRole(navRailStroke, "Color", "BorderSubtle") end
  T.ApplyTopSpec(navRail, 0.92, isIconOnlyRail and 10 or 14, 3)
  navRail.Parent = mainFrame

  local navScroll = Instance.new("ScrollingFrame")
  navScroll.Name = "NavScroll"
  navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  navScroll.BackgroundTransparency = 1
  navScroll.BorderSizePixel = 0
  navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
  navScroll.ScrollBarThickness = isIconOnlyRail and 0 or 3
  navScroll.ScrollBarImageColor3 = T.TextMuted
  navScroll.ScrollBarImageTransparency = 0.55
  T.BindRole(navScroll, "ScrollBarImageColor3", "TextMuted")
  navScroll.ScrollingDirection = Enum.ScrollingDirection.Y
  navScroll.Position = UDim2.new(0, 0, 0, 0)
  navScroll.Size = UDim2.new(1, 0, 1, 0)
  navScroll.ZIndex = 2
  navScroll.Parent = navRail
  _R[87] = navScroll

  local navPad = Instance.new("UIPadding")
  navPad.PaddingTop = UDim.new(0, 6)
  navPad.PaddingBottom = UDim.new(0, 6)
  navPad.PaddingLeft = UDim.new(0, isDesktop and 8 or (isIconOnlyRail and 4 or 6))
  navPad.PaddingRight = UDim.new(0, isDesktop and 8 or (isIconOnlyRail and 4 or 6))
  navPad.Parent = navScroll

  local navList = Instance.new("UIListLayout")
  navList.SortOrder = Enum.SortOrder.LayoutOrder
  navList.Padding = UDim.new(0, 2)
  navList.Parent = navScroll

  -- Responsive Bento Content Canvas Host (sits cleanly to the right of floating NavRail)
  local hostOffset = railWidth + 18
  local contentHost = Instance.new("Frame")
  contentHost.Name = "ContentHost"
  contentHost.BackgroundTransparency = 1
  contentHost.BorderSizePixel = 0
  contentHost.ClipsDescendants = true
  contentHost.Position = UDim2.new(0, hostOffset, 0, 56)
  contentHost.Size = UDim2.new(1, -hostOffset, 1, -56)
  contentHost.ZIndex = 1
  contentHost.Parent = mainFrame

  -- Store sizing & shell refs for library.lua
  _R[88] = Vector2.new(minW, minH)
  _R[89] = Vector2.new(mainW, mainH)
  Atlas.UI._topBar = topBar
  Atlas.UI._winTitle = winTitle
  Atlas.UI._winSub = winSub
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
  Atlas.UI._isIconOnlyRail = isIconOnlyRail
  Atlas.UI._isMinimized = false
  return
end
