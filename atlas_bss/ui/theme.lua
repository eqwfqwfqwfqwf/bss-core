-- ============================================================================
-- Atlas BSS :: ui/theme.lua
-- Atlas Glass UI v4 — Liquid Glass / Frosted Slate Design System
-- (8 Frosted Glass Palettes, 5 Roblox-Native FontFace Packs, Glass Rim/Sheen
--  Primitives, Reactive Role Engine, Touch/Desktop Drag & Verified Icon Kit)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R
  Atlas.UI = Atlas.UI or {}
  Atlas.UI.Elements = Atlas.UI.Elements or {}
  Atlas.UI.Elements.uicolor = Atlas.UI.Elements.uicolor or {}
  Atlas.UI.Controls = Atlas.UI.Controls or {}
  Atlas.UI.Templates = Atlas.UI.Templates or {}
  Atlas.UI.Sections = Atlas.UI.Sections or {}

  local T = Atlas.UI.Theme or {}
  Atlas.UI.Theme = T

  -- --------------------------------------------------------------------------
  -- 1. Safe Instance & Viewport Helpers
  -- --------------------------------------------------------------------------
  local function findDirectChild(parent, name, className)
    if not parent then
      return nil
    end
    local ok, children = pcall(function()
      return parent:GetChildren()
    end)
    if not ok or type(children) ~= "table" then
      return nil
    end
    for _, ch in ipairs(children) do
      if (not name or ch.Name == name) and (not className or ch.ClassName == className) then
        return ch
      end
    end
    return nil
  end
  T.FindChild = findDirectChild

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
  T.GetViewportSize = getViewportSize

  local function getSafeTopInset()
    local topInset = 0
    pcall(function()
      local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
      if gs and type(gs.GetGuiInset) == "function" then
        local tl = gs:GetGuiInset()
        if tl and type(tl.Y) == "number" and tl.Y > 0 then
          topInset = math.ceil(tl.Y)
        end
      end
    end)
    return topInset
  end
  T.GetSafeTopInset = getSafeTopInset

  local function isTouchOnlyDevice()
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if uis then
      local ok, res = pcall(function()
        return uis.TouchEnabled and not uis.KeyboardEnabled
      end)
      if ok then
        return res == true
      end
    end
    local vp = getViewportSize()
    return vp.X < 760
  end
  T.IsTouchDevice = isTouchOnlyDevice

  -- --------------------------------------------------------------------------
  -- 2. Liquid Glass / Frosted Slate Color Tokens & 8 Curated Glass Presets
  -- --------------------------------------------------------------------------
  T.Presets = {
    ["Frosted Slate"] = {
      BgBase       = Color3.fromRGB(13, 19, 31),
      BgRail       = Color3.fromRGB(18, 26, 42),
      BgCard       = Color3.fromRGB(23, 33, 52),
      BgSubCard    = Color3.fromRGB(29, 41, 64),
      BgSurface    = Color3.fromRGB(36, 51, 78),
      BgHover      = Color3.fromRGB(48, 66, 99),
      BgInput      = Color3.fromRGB(10, 15, 25),
      Border       = Color3.fromRGB(69, 92, 130),
      BorderSubtle = Color3.fromRGB(45, 62, 92),
      GlassRim     = Color3.fromRGB(165, 198, 245),
      Accent       = Color3.fromRGB(56, 189, 248),
      Accent2      = Color3.fromRGB(99, 102, 241),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
    ["Aurora Violet"] = {
      BgBase       = Color3.fromRGB(15, 13, 29),
      BgRail       = Color3.fromRGB(22, 19, 42),
      BgCard       = Color3.fromRGB(28, 24, 54),
      BgSubCard    = Color3.fromRGB(36, 31, 68),
      BgSurface    = Color3.fromRGB(45, 39, 84),
      BgHover      = Color3.fromRGB(59, 51, 108),
      BgInput      = Color3.fromRGB(11, 10, 22),
      Border       = Color3.fromRGB(85, 76, 140),
      BorderSubtle = Color3.fromRGB(56, 50, 96),
      GlassRim     = Color3.fromRGB(196, 181, 253),
      Accent       = Color3.fromRGB(129, 140, 248),
      Accent2      = Color3.fromRGB(192, 132, 252),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
    ["Arctic Mist"] = {
      BgBase       = Color3.fromRGB(17, 26, 40),
      BgRail       = Color3.fromRGB(23, 35, 54),
      BgCard       = Color3.fromRGB(30, 45, 68),
      BgSubCard    = Color3.fromRGB(37, 55, 82),
      BgSurface    = Color3.fromRGB(45, 66, 98),
      BgHover      = Color3.fromRGB(58, 83, 120),
      BgInput      = Color3.fromRGB(13, 21, 33),
      Border       = Color3.fromRGB(88, 118, 160),
      BorderSubtle = Color3.fromRGB(56, 78, 110),
      GlassRim     = Color3.fromRGB(191, 219, 254),
      Accent       = Color3.fromRGB(96, 165, 250),
      Accent2      = Color3.fromRGB(56, 189, 248),
      WindowAlpha  = 0.10,
      CardAlpha    = 0.20,
    },
    ["Emerald Glass"] = {
      BgBase       = Color3.fromRGB(11, 21, 22),
      BgRail       = Color3.fromRGB(16, 30, 32),
      BgCard       = Color3.fromRGB(20, 38, 40),
      BgSubCard    = Color3.fromRGB(26, 48, 50),
      BgSurface    = Color3.fromRGB(33, 59, 62),
      BgHover      = Color3.fromRGB(43, 76, 80),
      BgInput      = Color3.fromRGB(8, 16, 17),
      Border       = Color3.fromRGB(62, 106, 108),
      BorderSubtle = Color3.fromRGB(40, 72, 74),
      GlassRim     = Color3.fromRGB(167, 243, 208),
      Accent       = Color3.fromRGB(52, 211, 153),
      Accent2      = Color3.fromRGB(6, 182, 212),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
    ["Rose Quartz"] = {
      BgBase       = Color3.fromRGB(23, 14, 22),
      BgRail       = Color3.fromRGB(32, 20, 31),
      BgCard       = Color3.fromRGB(40, 25, 39),
      BgSubCard    = Color3.fromRGB(50, 32, 49),
      BgSurface    = Color3.fromRGB(61, 39, 60),
      BgHover      = Color3.fromRGB(78, 50, 77),
      BgInput      = Color3.fromRGB(18, 11, 18),
      Border       = Color3.fromRGB(114, 72, 108),
      BorderSubtle = Color3.fromRGB(78, 49, 75),
      GlassRim     = Color3.fromRGB(253, 164, 175),
      Accent       = Color3.fromRGB(251, 113, 133),
      Accent2      = Color3.fromRGB(244, 114, 182),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
    ["Carbon Mono"] = {
      BgBase       = Color3.fromRGB(12, 14, 18),
      BgRail       = Color3.fromRGB(18, 20, 26),
      BgCard       = Color3.fromRGB(24, 27, 34),
      BgSubCard    = Color3.fromRGB(30, 34, 43),
      BgSurface    = Color3.fromRGB(38, 43, 54),
      BgHover      = Color3.fromRGB(50, 56, 70),
      BgInput      = Color3.fromRGB(9, 10, 14),
      Border       = Color3.fromRGB(76, 84, 102),
      BorderSubtle = Color3.fromRGB(48, 54, 68),
      GlassRim     = Color3.fromRGB(203, 213, 225),
      Accent       = Color3.fromRGB(226, 232, 240),
      Accent2      = Color3.fromRGB(148, 163, 184),
      WindowAlpha  = 0.07,
      CardAlpha    = 0.16,
    },
    ["Amber Glass"] = {
      BgBase       = Color3.fromRGB(21, 17, 13),
      BgRail       = Color3.fromRGB(30, 24, 18),
      BgCard       = Color3.fromRGB(38, 30, 22),
      BgSubCard    = Color3.fromRGB(47, 38, 28),
      BgSurface    = Color3.fromRGB(58, 46, 34),
      BgHover      = Color3.fromRGB(74, 59, 44),
      BgInput      = Color3.fromRGB(16, 13, 10),
      Border       = Color3.fromRGB(108, 86, 62),
      BorderSubtle = Color3.fromRGB(72, 58, 42),
      GlassRim     = Color3.fromRGB(253, 211, 138),
      Accent       = Color3.fromRGB(245, 166, 35),
      Accent2      = Color3.fromRGB(251, 146, 60),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
    ["Sakura Frost"] = {
      BgBase       = Color3.fromRGB(24, 16, 28),
      BgRail       = Color3.fromRGB(34, 22, 40),
      BgCard       = Color3.fromRGB(43, 29, 50),
      BgSubCard    = Color3.fromRGB(54, 36, 63),
      BgSurface    = Color3.fromRGB(66, 44, 77),
      BgHover      = Color3.fromRGB(84, 56, 98),
      BgInput      = Color3.fromRGB(19, 12, 22),
      Border       = Color3.fromRGB(118, 82, 136),
      BorderSubtle = Color3.fromRGB(82, 56, 95),
      GlassRim     = Color3.fromRGB(245, 208, 254),
      Accent       = Color3.fromRGB(244, 114, 182),
      Accent2      = Color3.fromRGB(167, 139, 250),
      WindowAlpha  = 0.08,
      CardAlpha    = 0.18,
    },
  }

  T.PresetOrder = {
    "Frosted Slate",
    "Aurora Violet",
    "Arctic Mist",
    "Emerald Glass",
    "Rose Quartz",
    "Carbon Mono",
    "Amber Glass",
    "Sakura Frost",
  }

  local LEGACY_PRESET_MAP = {
    ["Obsidian Honey"] = "Frosted Slate",
    ["Midnight Cyan"]  = "Arctic Mist",
    ["Emerald Slate"]  = "Emerald Glass",
    ["Crimson Velvet"] = "Rose Quartz",
    ["Nordic Mono"]    = "Carbon Mono",
    ["Royal Amethyst"] = "Aurora Violet",
    ["Sakura Dusk"]    = "Sakura Frost",
    ["Amber Espresso"] = "Amber Glass",
  }

  T.ResolvePreset = function(name)
    if type(name) == "string" and name ~= "" then
      if T.Presets[name] then
        return name
      end
      if LEGACY_PRESET_MAP[name] and T.Presets[LEGACY_PRESET_MAP[name]] then
        return LEGACY_PRESET_MAP[name]
      end
    end
    return "Frosted Slate"
  end

  local function computeDerivedAccent(accentCol, accent2Col)
    local h, s, v = Color3.toHSV(accentCol)
    local soft = Color3.fromHSV(h, math.clamp(s * 0.65, 0, 1), math.clamp(math.max(v, 0.92) + 0.06, 0, 1))
    local dark = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.65, 0.15, 0.8))
    local dim  = Color3.fromHSV(h, math.clamp(s * 0.72, 0, 0.85), 0.24)
    local lum = accentCol.R * 0.299 + accentCol.G * 0.587 + accentCol.B * 0.114
    local onAccent = (lum > 0.58) and Color3.fromRGB(10, 15, 24) or Color3.fromRGB(248, 250, 252)
    local secondary = accent2Col or Color3.fromHSV((h + 0.08) % 1, math.clamp(s, 0.35, 1), math.clamp(v, 0.75, 1))
    return soft, dark, dim, onAccent, secondary
  end

  -- Initialize active palette fields from Frosted Slate
  T.ActivePreset = "Frosted Slate"
  local function hydratePaletteTokens(presetName, customAccent)
    local resolved = T.ResolvePreset(presetName)
    local p = T.Presets[resolved]
    T.ActivePreset = resolved
    T.BgBase       = p.BgBase
    T.BgRail       = p.BgRail
    T.BgCard       = p.BgCard
    T.BgSubCard    = p.BgSubCard
    T.BgSurface    = p.BgSurface
    T.BgHover      = p.BgHover
    T.BgInput      = p.BgInput
    T.Border       = p.Border
    T.BorderSubtle = p.BorderSubtle
    T.GlassRim     = p.GlassRim
    T.WindowAlpha  = p.WindowAlpha or 0.08
    T.CardAlpha    = p.CardAlpha or 0.18

    local acc = customAccent or p.Accent
    local acc2 = customAccent and nil or p.Accent2
    local soft, dark, dim, onAcc, secAcc = computeDerivedAccent(acc, acc2)
    T.Accent        = acc
    T.Accent2       = secAcc
    T.AccentSoft    = soft
    T.AccentDark    = dark
    T.AccentDim     = dim
    T.BorderActive  = acc
    T.TextOnAccent  = onAcc

    -- Semantic status palette (high-contrast WCAG-AA on dark frosted glass)
    T.Cyan          = Color3.fromRGB(56, 189, 248)
    T.Success       = Color3.fromRGB(52, 211, 153)
    T.SuccessSoft   = Color3.fromRGB(16, 48, 42)
    T.Danger        = Color3.fromRGB(251, 113, 133)
    T.DangerSoft    = Color3.fromRGB(56, 22, 34)
    T.Warning       = Color3.fromRGB(251, 191, 36)
    T.WarningSoft   = Color3.fromRGB(54, 41, 18)
    T.InfoSoft      = Color3.fromRGB(18, 44, 68)
    T.TextPrimary   = Color3.fromRGB(248, 250, 252)
    T.TextSecondary = Color3.fromRGB(184, 199, 221)
    T.TextMuted     = Color3.fromRGB(134, 152, 182)

    T.Colors = {
      WindowBg      = T.BgBase,
      TopBarBg      = T.BgRail,
      SidebarBg     = T.BgRail,
      CardBg        = T.BgCard,
      CardBgAlt     = T.BgSubCard,
      SurfaceBg     = T.BgSurface,
      InputBg       = T.BgInput,
      HoverBg       = T.BgHover,
      ActiveRowBg   = T.BgSurface,
      OverlayBg     = Color3.fromRGB(4, 7, 13),
      Border        = T.Border,
      BorderSubtle  = T.BorderSubtle,
      BorderFocus   = T.BorderActive,
      BorderActive  = T.BorderActive,
      Accent        = T.Accent,
      Accent2       = T.Accent2,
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
    _R[81] = T.Accent
  end
  hydratePaletteTokens("Frosted Slate", nil)

  -- --------------------------------------------------------------------------
  -- 3. 5 Modern Roblox-Native FontFace Packs (Context7 Engine API verified)
  -- --------------------------------------------------------------------------
  local WEIGHT_MAP = {
    Thin       = Enum.FontWeight.Thin,
    ExtraLight = Enum.FontWeight.ExtraLight,
    Light      = Enum.FontWeight.Light,
    Regular    = Enum.FontWeight.Regular,
    Medium     = Enum.FontWeight.Medium,
    SemiBold   = Enum.FontWeight.SemiBold,
    Bold       = Enum.FontWeight.Bold,
    ExtraBold  = Enum.FontWeight.ExtraBold,
    Heavy      = Enum.FontWeight.Heavy,
  }

  local function makeFontFace(familyName, weightKey, fallbackEnumName)
    local enumVal = Enum.Font.BuilderSans
    pcall(function()
      if fallbackEnumName and Enum.Font[fallbackEnumName] then
        enumVal = Enum.Font[fallbackEnumName]
      elseif Enum.Font[familyName] then
        enumVal = Enum.Font[familyName]
      end
    end)
    local face = nil
    pcall(function()
      if type(Font) == "table" or type(Font) == "userdata" then
        local w = WEIGHT_MAP[weightKey or "Regular"] or Enum.FontWeight.Regular
        face = Font.new("rbxasset://fonts/families/" .. tostring(familyName) .. ".json", w, Enum.FontStyle.Normal)
      end
    end)
    return face, enumVal
  end

  T.FontPacks = {
    ["Vision Sans"] = {
      Preview = "Aa 123 • Crisp VisionOS Sans",
      Display = { "Montserrat", "ExtraBold", "BuilderSansExtraBold" },
      Title   = { "Montserrat", "Bold",      "BuilderSansBold" },
      Heading = { "Montserrat", "SemiBold",  "BuilderSansBold" },
      Medium  = { "Montserrat", "Medium",    "BuilderSansMedium" },
      Body    = { "Montserrat", "Regular",   "BuilderSans" },
      Mono    = { "RobotoMono", "Bold",      "RobotoMono" },
      MonoReg = { "RobotoMono", "Regular",   "RobotoMono" },
    },
    ["Builder Studio"] = {
      Preview = "Aa 123 • Roblox Native Pro",
      Display = { "BuilderExtended", "Bold",     "BuilderSansExtraBold" },
      Title   = { "BuilderSans",     "Bold",     "BuilderSansBold" },
      Heading = { "BuilderSans",     "SemiBold", "BuilderSansBold" },
      Medium  = { "BuilderSans",     "Medium",   "BuilderSansMedium" },
      Body    = { "BuilderSans",     "Regular",  "BuilderSans" },
      Mono    = { "BuilderMono",     "Bold",     "RobotoMono" },
      MonoReg = { "BuilderMono",     "Regular",  "RobotoMono" },
    },
    ["Soft Glass"] = {
      Preview = "Aa 123 • Rounded Friendly",
      Display = { "Nunito",     "ExtraBold", "Nunito" },
      Title   = { "Nunito",     "Bold",      "Nunito" },
      Heading = { "Nunito",     "SemiBold",  "Nunito" },
      Medium  = { "Nunito",     "Medium",    "Nunito" },
      Body    = { "Nunito",     "Regular",   "Nunito" },
      Mono    = { "RobotoMono", "Bold",      "RobotoMono" },
      MonoReg = { "RobotoMono", "Regular",   "RobotoMono" },
    },
    ["Aero Tech"] = {
      Preview = "Aa 123 • Precision Geometric",
      Display = { "Jura",        "Bold",     "Jura" },
      Title   = { "Jura",        "Bold",     "Jura" },
      Heading = { "Jura",        "SemiBold", "Jura" },
      Medium  = { "Jura",        "Medium",   "Jura" },
      Body    = { "Jura",        "Regular",  "Jura" },
      Mono    = { "Inconsolata", "Bold",     "Code" },
      MonoReg = { "Inconsolata", "Regular",  "Code" },
    },
    ["Editorial Clean"] = {
      Preview = "Aa 123 • Humanist Legible",
      Display = { "Ubuntu",     "Bold",    "Ubuntu" },
      Title   = { "Ubuntu",     "Bold",    "Ubuntu" },
      Heading = { "Ubuntu",     "Medium",  "Ubuntu" },
      Medium  = { "Ubuntu",     "Medium",  "Ubuntu" },
      Body    = { "Ubuntu",     "Regular", "Ubuntu" },
      Mono    = { "RobotoMono", "Bold",    "RobotoMono" },
      MonoReg = { "RobotoMono", "Regular", "RobotoMono" },
    },
  }

  T.FontPackOrder = {
    "Vision Sans",
    "Builder Studio",
    "Soft Glass",
    "Aero Tech",
    "Editorial Clean",
  }

  local LEGACY_FONT_MAP = {
    ["Studio Modern"]   = "Vision Sans",
    ["Luxury Sans"]     = "Vision Sans",
    ["Soft Rounded"]    = "Soft Glass",
    ["Tech Humanist"]   = "Editorial Clean",
    ["Clean Geometric"] = "Aero Tech",
  }

  T.ResolveFontPack = function(name)
    if type(name) == "string" and name ~= "" then
      if T.FontPacks[name] then
        return name
      end
      if LEGACY_FONT_MAP[name] and T.FontPacks[LEGACY_FONT_MAP[name]] then
        return LEGACY_FONT_MAP[name]
      end
    end
    return "Vision Sans"
  end

  T.ActiveFontPack = "Vision Sans"
  T._fontBindings = T._fontBindings or setmetatable({}, { __mode = "k" })
  T._destroyedInsts = T._destroyedInsts or setmetatable({}, { __mode = "k" })
  T._roleBindings = T._roleBindings or {}
  T._accentGradients = T._accentGradients or setmetatable({}, { __mode = "k" })
  T._themeListeners = T._themeListeners or {}
  T.FontFaces = {}
  T.Fonts = {}

  local function rebuildFontPackTables(packName)
    local resolved = T.ResolveFontPack(packName)
    local pack = T.FontPacks[resolved]
    T.ActiveFontPack = resolved
    for _, role in ipairs({ "Display", "Title", "Heading", "Medium", "Body", "Mono", "MonoReg" }) do
      local spec = pack[role] or pack.Body
      local face, enumF = makeFontFace(spec[1], spec[2], spec[3])
      T.FontFaces[role] = face
      T.Fonts[role] = enumF
    end
    T.FontFaces.SemiBold = T.FontFaces.Heading
    T.Fonts.SemiBold = T.Fonts.Heading
  end
  rebuildFontPackTables("Vision Sans")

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
    local resolved = T.ResolveFontPack(packName)
    rebuildFontPackTables(resolved)
    for guiObj, roleKey in pairs(T._fontBindings) do
      if guiObj and not T._destroyedInsts[guiObj] then
        assignFontRole(guiObj, roleKey)
      end
    end
    if type(Atlas.UI._refreshFontCards) == "function" then
      pcall(Atlas.UI._refreshFontCards, resolved)
    end
    return true
  end

  T.Sizes = {
    WindowTitle   = 15,
    HeroMetric    = 21,
    SectionHeader = 13,
    CardHeader    = 11,
    NavItem       = 12,
    SubTab        = 12,
    Control       = 13,
    Caption       = 11,
    Badge         = 11,
    ConsoleLine   = 12,
  }

  T.Radius = {
    Window  = 16,
    Modal   = 16,
    Card    = 12,
    SubCard = 10,
    Control = 9,
    Pill    = 999,
    Chip    = 8,
  }

  -- --------------------------------------------------------------------------
  -- 4. Reactive Role & Accent Engine
  -- --------------------------------------------------------------------------
  T.MarkDestroyed = function(inst)
    if inst then
      T._destroyedInsts[inst] = true
    end
  end

  T.BindRole = function(inst, prop, roleName)
    if not inst or not prop or not roleName then
      return inst
    end
    table.insert(T._roleBindings, { inst, prop, roleName })
    return inst
  end

  T.OnThemeChanged = function(fn)
    if type(fn) == "function" then
      table.insert(T._themeListeners, fn)
    end
  end

  T.Tween = function(obj, info, props)
    if not obj or not props then
      return nil
    end
    local ts = Atlas.Services and Atlas.Services.TweenService
    if ts and type(ts.Create) == "function" then
      local ok, tw = pcall(ts.Create, ts, obj, info or TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
      if ok and tw then
        pcall(function() tw:Play() end)
        return tw
      end
    end
    for k, v in pairs(props) do
      pcall(function() obj[k] = v end)
    end
    return nil
  end

  T.ApplyCorner = function(obj, px)
    if not obj then return nil end
    local c = findDirectChild(obj, nil, "UICorner") or Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, tonumber(px) or 10)
    c.Parent = obj
    return c
  end

  T.ApplyPadding = function(obj, t, r, b, l)
    if not obj then return nil end
    local p = findDirectChild(obj, nil, "UIPadding") or Instance.new("UIPadding")
    local top = tonumber(t) or 0
    local right = tonumber(r) or top
    local bottom = tonumber(b) or top
    local left = tonumber(l) or right
    p.PaddingTop = UDim.new(0, top)
    p.PaddingRight = UDim.new(0, right)
    p.PaddingBottom = UDim.new(0, bottom)
    p.PaddingLeft = UDim.new(0, left)
    p.Parent = obj
    return p
  end

  T.ApplyStroke = function(obj, color, thickness, transparency)
    if not obj then return nil end
    local s = findDirectChild(obj, nil, "UIStroke") or Instance.new("UIStroke")
    s.Color = color or T.Border
    s.Thickness = tonumber(thickness) or 1
    s.Transparency = tonumber(transparency) or 0.45
    pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    s.Parent = obj
    return s
  end

  T.ApplyGradient = function(obj, colTop, colBot, rotation, transSeq)
    if not obj then return nil end
    local g = findDirectChild(obj, nil, "UIGradient") or Instance.new("UIGradient")
    if colTop and colBot then
      g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, colTop),
        ColorSequenceKeypoint.new(1, colBot),
      })
    end
    g.Rotation = tonumber(rotation) or 90
    if transSeq then
      g.Transparency = transSeq
    end
    g.Parent = obj
    return g
  end

  T.ApplyAccentGradient = function(obj, rotation)
    if not obj then return nil end
    local g = T.ApplyGradient(obj, T.Accent, T.Accent2, rotation or 0)
    if g then
      T._accentGradients[g] = true
    end
    return g
  end

  -- Liquid Glass Rim Stroke: light catches top-left glass edge, fades softly toward bottom-right
  T.ApplyRimStroke = function(obj, topCol, botCol, thickness, trans, rot)
    if not obj then return nil end
    local s = T.ApplyStroke(obj, Color3.fromRGB(255, 255, 255), thickness or 1, trans or 0.32)
    local g = findDirectChild(s, "RimGradient", "UIGradient") or Instance.new("UIGradient")
    g.Name = "RimGradient"
    g.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, topCol or T.GlassRim),
      ColorSequenceKeypoint.new(0.45, botCol or T.Border),
      ColorSequenceKeypoint.new(1, botCol or T.BorderSubtle),
    })
    g.Transparency = NumberSequence.new({
      NumberSequenceKeypoint.new(0, 0.08),
      NumberSequenceKeypoint.new(0.45, 0.45),
      NumberSequenceKeypoint.new(1, 0.65),
    })
    g.Rotation = tonumber(rot) or 135
    g.Parent = s
    if not topCol and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { g, T.GlassRim, role = "glassRim" })
    end
    return s, g
  end

  -- Top specular sheen line (1px luminous glass reflection along upper edge)
  T.ApplyTopSpec = function(obj, alpha, margin, zIdx)
    if not obj then return nil end
    local old = findDirectChild(obj, "GlassSpecular", "Frame")
    if old then pcall(function() old:Destroy() end) end
    local m = tonumber(margin) or 14
    local line = Instance.new("Frame")
    line.Name = "GlassSpecular"
    line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    line.BackgroundTransparency = tonumber(alpha) or 0.72
    line.BorderSizePixel = 0
    line.Position = UDim2.new(0, m, 0, 0)
    line.Size = UDim2.new(1, -(m * 2), 0, 1)
    line.ZIndex = tonumber(zIdx) or ((obj.ZIndex or 1) + 2)
    local g = Instance.new("UIGradient")
    g.Transparency = NumberSequence.new({
      NumberSequenceKeypoint.new(0, 1),
      NumberSequenceKeypoint.new(0.25, 0.15),
      NumberSequenceKeypoint.new(0.5, 0),
      NumberSequenceKeypoint.new(0.75, 0.15),
      NumberSequenceKeypoint.new(1, 1),
    })
    g.Parent = line
    line.Parent = obj
    return line
  end

  -- Unified Liquid Glass Surface Builder (tiers: "window", "chrome", "card", "subcard", "pill", "input", "popover")
  T.ApplyGlass = function(obj, tier, opts)
    if not obj then return obj end
    opts = opts or {}
    local tName = tier or "card"
    local role = "BgCard"
    local alpha = T.CardAlpha or 0.18
    local radius = T.Radius.Card
    local strokeAlpha = 0.42
    local withRim = false
    local withSpec = false

    if tName == "window" then
      role = "BgBase"; alpha = T.WindowAlpha or 0.08; radius = T.Radius.Window; strokeAlpha = 0.22; withRim = true; withSpec = true
    elseif tName == "chrome" then
      role = "BgRail"; alpha = 0.16; radius = T.Radius.Card; strokeAlpha = 0.48
    elseif tName == "card" then
      role = "BgCard"; alpha = T.CardAlpha or 0.18; radius = T.Radius.Card; strokeAlpha = 0.44; withRim = true; withSpec = true
    elseif tName == "subcard" then
      role = "BgSubCard"; alpha = 0.22; radius = T.Radius.SubCard; strokeAlpha = 0.52
    elseif tName == "pill" then
      role = "BgSurface"; alpha = 0.26; radius = T.Radius.Control; strokeAlpha = 0.52
    elseif tName == "input" then
      role = "BgInput"; alpha = 0.14; radius = T.Radius.Control; strokeAlpha = 0.45
    elseif tName == "popover" then
      role = "BgBase"; alpha = 0.04; radius = 12; strokeAlpha = 0.18; withRim = true; withSpec = true
    end

    if opts.Alpha ~= nil then alpha = opts.Alpha end
    if opts.Radius ~= nil then radius = opts.Radius end

    obj.BackgroundColor3 = opts.Bg or T[role] or T.BgCard
    obj.BackgroundTransparency = alpha
    obj.BorderSizePixel = 0
    if not opts.Bg then
      T.BindRole(obj, "BackgroundColor3", role)
    end
    T.ApplyCorner(obj, radius)

    if withRim and not opts.NoStroke then
      T.ApplyRimStroke(obj, opts.RimTop, opts.RimBot, opts.StrokeThickness or 1, strokeAlpha, opts.RimRot or 145)
    elseif not opts.NoStroke then
      local st = T.ApplyStroke(obj, opts.Border or T.Border, opts.StrokeThickness or 1, opts.StrokeAlpha or strokeAlpha)
      if not opts.Border then
        T.BindRole(st, "Color", "Border")
      end
    end

    if not opts.NoSheen then
      T.ApplyGradient(obj, Color3.fromRGB(255, 255, 255), Color3.fromRGB(218, 228, 244), 105)
    end
    if withSpec and not opts.NoSpec then
      T.ApplyTopSpec(obj, (tName == "window" or tName == "popover") and 0.62 or 0.78, math.max(10, radius), (obj.ZIndex or 1) + 2)
    end
    return obj
  end

  -- Legacy compatibility helper for modals/cards
  T.ApplyCardStyle = function(frame, opts)
    opts = opts or {}
    T.ApplyGlass(frame, opts.Tier or "subcard", {
      Bg = opts.Bg,
      Border = opts.Border,
      Radius = opts.Radius or T.Radius.SubCard,
      Alpha = opts.Alpha,
    })
    if opts.Padding then
      T.ApplyPadding(frame, opts.Padding)
    end
    if opts.LayoutPadding ~= nil then
      local lay = findDirectChild(frame, nil, "UIListLayout") or Instance.new("UIListLayout")
      lay.SortOrder = Enum.SortOrder.LayoutOrder
      lay.Padding = UDim.new(0, opts.LayoutPadding)
      lay.Parent = frame
    end
    return frame
  end

  T.CreateText = function(parent, opts)
    opts = opts or {}
    local lbl = Instance.new("TextLabel")
    lbl.Name = opts.Name or "Text"
    lbl.BackgroundTransparency = 1
    lbl.BorderSizePixel = 0
    T.ApplyFont(lbl, opts.FontRole or "Body")
    lbl.Text = tostring(opts.Text or "")
    lbl.TextColor3 = opts.Color or T.TextPrimary
    lbl.TextSize = tonumber(opts.Size) or T.Sizes.Control
    lbl.TextXAlignment = opts.Align or Enum.TextXAlignment.Left
    lbl.TextYAlignment = opts.VAlign or Enum.TextYAlignment.Center
    lbl.TextWrapped = (opts.Wrap ~= false)
    if opts.Truncate then
      lbl.TextWrapped = false
      lbl.TextTruncate = Enum.TextTruncate.AtEnd
    end
    if opts.RichText then lbl.RichText = true end
    if opts.Order then lbl.LayoutOrder = opts.Order end
    if opts.Height then
      lbl.Size = UDim2.new(1, 0, 0, opts.Height)
    else
      lbl.AutomaticSize = Enum.AutomaticSize.Y
      lbl.Size = UDim2.new(1, 0, 0, 0)
    end
    if parent then lbl.Parent = parent end
    return lbl
  end

  local function refreshAllBoundColors(isCustomAccent)
    -- 1. Update role-bound surfaces & borders
    local aliveRoles = {}
    for _, b in ipairs(T._roleBindings) do
      local inst, prop, role = b[1], b[2], b[3]
      if inst and not T._destroyedInsts[inst] then
        local okP, par = pcall(function() return inst.Parent end)
        if okP and par ~= nil then
          table.insert(aliveRoles, b)
          local col = T[role]
          if col ~= nil then
            local okAttr, custom = pcall(function() return inst:GetAttribute("CustomColor") end)
            if not (okAttr and custom == true) then
              pcall(function() inst[prop] = col end)
            end
          end
        end
      end
    end
    T._roleBindings = aliveRoles

    -- 2. Update accent-bound elements in Atlas.UI.Elements.uicolor
    local uiColors = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor
    if type(uiColors) == "table" then
      for i = #uiColors, 1, -1 do
        local entry = uiColors[i]
        local inst = entry and entry[1]
        if not inst or T._destroyedInsts[inst] then
          table.remove(uiColors, i)
        else
          local okP, par = pcall(function() return inst.Parent end)
          if not okP or par == nil then
            table.remove(uiColors, i)
          else
            local role = entry.role
            local prop = entry.prop
            if role == "glassRim" or role == "rimGrad" then
              pcall(function()
                inst.Color = ColorSequence.new({
                  ColorSequenceKeypoint.new(0, isCustomAccent and T.AccentSoft or T.GlassRim),
                  ColorSequenceKeypoint.new(0.45, T.Border),
                  ColorSequenceKeypoint.new(1, T.BorderSubtle),
                })
              end)
            elseif role == "dim" then
              pcall(function() inst[prop or "BackgroundColor3"] = T.AccentDim end)
            elseif role == "soft" then
              pcall(function() inst[prop or "TextColor3"] = T.AccentSoft end)
            elseif role == "onAccent" then
              pcall(function() inst[prop or "TextColor3"] = T.TextOnAccent end)
            elseif role == "stroke" then
              pcall(function() inst.Color = T.Accent end)
            else
              local targetProp = (type(prop) == "string" and prop) or (type(entry[2]) == "string" and entry[2]) or "BackgroundColor3"
              pcall(function() inst[targetProp] = T.Accent end)
            end
          end
        end
      end
    end

    -- 3. Update dual-stop accent gradients
    for grad in pairs(T._accentGradients) do
      if grad and not T._destroyedInsts[grad] then
        pcall(function()
          grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.Accent),
            ColorSequenceKeypoint.new(1, T.Accent2),
          })
        end)
      end
    end

    -- 4. Notify listeners & chrome refreshers
    for _, fn in ipairs(T._themeListeners) do
      pcall(fn, T.ActivePreset)
    end
    if Atlas.UI then
      for _, hookName in ipairs({
        "_refreshActiveTab",
        "_refreshConsoleFilters",
        "_syncConsoleButton",
        "_refreshVisibleToasts",
        "_refreshThemeSwatches",
        "_refreshDropdownSelectionColors",
      }) do
        if type(Atlas.UI[hookName]) == "function" then
          pcall(Atlas.UI[hookName], T.ActivePreset)
        end
      end
      if Atlas.UI.Console and type(Atlas.UI.Console._refreshStatus) == "function" then
        pcall(Atlas.UI.Console._refreshStatus)
      end
    end
  end

  T.SetAccentColor = function(colArg)
    local custom = (typeof and typeof(colArg) == "Color3") and colArg or nil
    hydratePaletteTokens(T.ActivePreset, custom)
    refreshAllBoundColors(custom ~= nil)
    return true
  end

  T.ApplyPreset = function(presetName)
    local resolved = T.ResolvePreset(presetName)
    hydratePaletteTokens(resolved, nil)
    refreshAllBoundColors(false)
    return true
  end

  -- --------------------------------------------------------------------------
  -- 5. Unified Touch & Mouse Drag Engine (Works on Delta Mobile + PC)
  -- --------------------------------------------------------------------------
  T.CreateDragDetector = function(targetObj, _resp, _enabled)
    return targetObj
  end

  T.BindDrag = function(targetObj, _detector, handlers)
    if not targetObj or type(handlers) ~= "table" then
      return nil
    end
    local uis = Atlas.Services and Atlas.Services.UserInputService
    if not uis then
      return nil
    end
    local dragging = false
    local activeInput = nil
    local cStart = targetObj.InputBegan:Connect(function(inp)
      if not inp then return end
      local ut = inp.UserInputType
      if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then
        return
      end
      dragging = true
      activeInput = inp
      local pos = Vector2.new(inp.Position.X, inp.Position.Y)
      if type(handlers.onStart) == "function" then
        pcall(handlers.onStart, pos, inp)
      end
    end)
    local cMove = uis.InputChanged:Connect(function(inp)
      if not dragging or not inp then return end
      local ut = inp.UserInputType
      if ut == Enum.UserInputType.MouseMovement or (ut == Enum.UserInputType.Touch and inp == activeInput) then
        local pos = Vector2.new(inp.Position.X, inp.Position.Y)
        if type(handlers.onMove) == "function" then
          pcall(handlers.onMove, pos, inp)
        end
      end
    end)
    local cEnd = uis.InputEnded:Connect(function(inp)
      if not dragging or not inp then return end
      local ut = inp.UserInputType
      if ut == Enum.UserInputType.MouseButton1 or (ut == Enum.UserInputType.Touch and (not activeInput or inp == activeInput)) then
        dragging = false
        activeInput = nil
        local pos = Vector2.new(inp.Position.X, inp.Position.Y)
        if type(handlers.onEnd) == "function" then
          pcall(handlers.onEnd, pos, inp)
        end
      end
    end)
    pcall(function()
      targetObj.Destroying:Connect(function()
        pcall(function() cStart:Disconnect() end)
        pcall(function() cMove:Disconnect() end)
        pcall(function() cEnd:Disconnect() end)
      end)
    end)
    return { cStart, cMove, cEnd }
  end

  -- --------------------------------------------------------------------------
  -- 6. Verified Lucide & Bee Swarm Simulator Icon Registry (+ _R[84..86])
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
    ["Paper Planter"]         = "rbxassetid://8310368347",
    ["Ticket Planter"]        = "rbxassetid://8346910600",
    ["Sticker Planter"]       = "rbxassetid://15742519363",
    ["Festive Planter"]       = "rbxassetid://8310370747",
    ["Plastic Planter"]       = "rbxassetid://8284642158",
    ["Candy Planter"]         = "rbxassetid://8284643507",
    ["Red Clay Planter"]      = "rbxassetid://8284644329",
    ["Blue Clay Planter"]     = "rbxassetid://8284645953",
    ["Tacky Planter"]         = "rbxassetid://8284648621",
    ["Pesticide Planter"]     = "rbxassetid://8284650236",
    ["Petal Planter"]         = "rbxassetid://8284657454",
    ["Heat-Treated Planter"]  = "rbxassetid://8284652694",
    ["Hydroponic Planter"]    = "rbxassetid://8284655951",
    ["The Planter Of Plenty"] = "rbxassetid://8310373847",
    None                      = "rbxassetid://10747384394",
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
      home           = "rbxassetid://10723407389",
      progression    = "rbxassetid://10747363465",
      farming        = "rbxassetid://10723377305",
      combat         = "rbxassetid://10734975692",
      quests         = "rbxassetid://10734943448",
      planters       = "rbxassetid://10734965572",
      toys           = "rbxassetid://10734909540",
      rbc            = "rbxassetid://10709782230",
      webhook        = "rbxassetid://10723404337",
      config         = "rbxassetid://10734950309",
      debug          = "rbxassetid://10709782845",
      search         = "rbxassetid://10734943674",
      chevron_right  = "rbxassetid://10709791437",
      chevron_down   = "rbxassetid://10709790948",
      close          = "rbxassetid://10747384394",
      minus          = "rbxassetid://10734896206",
      plus           = "rbxassetid://10734924532",
      terminal       = "rbxassetid://10734982144",
      check          = "rbxassetid://10709790644",
      star           = "rbxassetid://10734966248",
      shield         = "rbxassetid://10734951847",
      compass        = "rbxassetid://10709811445",
      coins          = "rbxassetid://10709811110",
      trophy         = "rbxassetid://10747363809",
      gauge          = "rbxassetid://10723395708",
      activity       = "rbxassetid://10709752035",
      target         = "rbxassetid://10734977012",
      hexagon        = "rbxassetid://10723407092",
      layers         = "rbxassetid://10723424505",
      info           = "rbxassetid://10723415903",
      palette        = "rbxassetid://10734910430",
      keyboard       = "rbxassetid://10723416765",
      trash          = "rbxassetid://10747362241",
      refresh        = "rbxassetid://10734933222",
      power          = "rbxassetid://10734930466",
      sparkles       = "rbxassetid://10747376349",
      wand           = "rbxassetid://10747376565",
      flame          = "rbxassetid://10723376114",
      clock          = "rbxassetid://10709805144",
      award          = "rbxassetid://10709769406",
      gift           = "rbxassetid://10723396402",
      bell           = "rbxassetid://10709775704",
      sliders        = "rbxassetid://10734963400",
      sliders_h      = "rbxassetid://10734963191",
      eye            = "rbxassetid://10723346959",
      skull          = "rbxassetid://10734962068",
      crown          = "rbxassetid://10709818626",
      heart          = "rbxassetid://10723406885",
      droplet        = "rbxassetid://10723344432",
      wind           = "rbxassetid://10747382750",
      cloud          = "rbxassetid://10709806740",
      box            = "rbxassetid://10709782497",
      check_circle   = "rbxassetid://10709790387",
      alert_triangle = "rbxassetid://10709753149",
      x_circle       = "rbxassetid://10747383819",
      copy           = "rbxassetid://10709812159",
      font_type      = "rbxassetid://10747364761",
      sun            = "rbxassetid://10734974297",
      moon           = "rbxassetid://10734897102",
      download       = "rbxassetid://10723344270",
      upload         = "rbxassetid://10747366434",
      save           = "rbxassetid://10734941499",
      folder         = "rbxassetid://10723387563",
      cpu            = "rbxassetid://10709813383",
      send           = "rbxassetid://10734943902",
      link           = "rbxassetid://10723426722",
      shield_alert   = "rbxassetid://10734951173",
      radio          = "rbxassetid://10734931596",
      subitem        = "rbxassetid://10709812485",
      none           = "rbxassetid://10747384394",
      Fields         = fieldIcons,
      Planters       = planterIcons,
      Drives         = driveIcons,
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
      tile.BackgroundTransparency = opts.BadgeAlpha or 0.15
      tile.BorderSizePixel = 0
      tile.Size = UDim2.fromOffset(px + pad * 2, px + pad * 2)
      T.ApplyCorner(tile, opts.Radius or 8)
      T.ApplyStroke(tile, opts.BadgeBorder or (color or T.Accent), 1, 0.48)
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
    local px = tonumber(size) or 26
    local tile = Instance.new("Frame")
    tile.Name = "IconBadge"
    tile.BackgroundColor3 = bgColor or T.AccentDim
    tile.BackgroundTransparency = 0.15
    tile.BorderSizePixel = 0
    tile.Size = UDim2.fromOffset(px, px)
    T.ApplyCorner(tile, math.max(6, math.floor(px * 0.3)))
    T.ApplyStroke(tile, iconColor or T.Accent, 1, 0.48)
    local icoUrl = Icons.Get(keyOrGlyph, Icons.Ids.hexagon)
    local ico = Instance.new("ImageLabel")
    ico.Name = "Icon"
    ico.BackgroundTransparency = 1
    ico.Image = icoUrl
    ico.ImageColor3 = iconColor or T.Accent
    ico.AnchorPoint = Vector2.new(0.5, 0.5)
    ico.Position = UDim2.fromScale(0.5, 0.5)
    ico.Size = UDim2.fromOffset(math.max(12, math.floor(px * 0.56)), math.max(12, math.floor(px * 0.56)))
    ico.Parent = tile
    if parent then tile.Parent = parent end
    return tile
  end

  Atlas.UI.Icons = Icons

  -- Preload vector icons asynchronously so zero pop-in occurs in Roblox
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
        if #list > 0 then
          cp:PreloadAsync(list)
        end
      end)
    end)
  end
end
