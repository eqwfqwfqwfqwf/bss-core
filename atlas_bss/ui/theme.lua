-- ============================================================================
-- Atlas BSS :: ui/theme.lua
-- Atlas Deck UI v5 — Ground-Up Compact Bento Design System
-- (6 Cohesive Matte Bento Palettes, WCAG 2.1 Contrast Solver,
--  5 Chunky Bold FontFace Packs, Device Safe-Area Insets & Verified Icon Kit)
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
  -- 1. Safe Instance, Viewport & Mobile Safe-Area Helpers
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
    return vp.X < 840 or vp.Y < 500
  end
  T.IsTouchDevice = isTouchOnlyDevice

  -- Returns top, right, bottom, left safe margins clearing notches, Roblox topbar & Android nav bar
  local function getSafeInsets()
    local topI, rightI, botI, leftI = 8, 8, 12, 8
    local vp = getViewportSize()
    local touch = isTouchOnlyDevice()
    pcall(function()
      local gs = Atlas.Services and Atlas.Services.GetService and Atlas.Services.GetService("GuiService")
      if gs then
        if type(gs.GetGuiInset) == "function" then
          local tl, br = gs:GetGuiInset()
          if tl and type(tl.Y) == "number" and tl.Y > 0 then
            topI = math.max(topI, math.ceil(tl.Y))
          end
          if tl and type(tl.X) == "number" and tl.X > 0 then
            leftI = math.max(leftI, math.ceil(tl.X))
          end
          if br and type(br.Y) == "number" and br.Y > 0 then
            botI = math.max(botI, math.ceil(br.Y))
          end
          if br and type(br.X) == "number" and br.X > 0 then
            rightI = math.max(rightI, math.ceil(br.X))
          end
        end
        if type(gs.GetInsetArea) == "function" and Enum and Enum.ScreenInsets then
          local okN, rNone = pcall(gs.GetInsetArea, gs, Enum.ScreenInsets.None)
          local okD, rDev = pcall(gs.GetInsetArea, gs, Enum.ScreenInsets.DeviceSafeInsets)
          if okN and okD and rNone and rDev and rNone.Min and rDev.Min and rNone.Max and rDev.Max then
            leftI  = math.max(leftI,  math.ceil(math.max(0, rDev.Min.X - rNone.Min.X)))
            rightI = math.max(rightI, math.ceil(math.max(0, rNone.Max.X - rDev.Max.X)))
            botI   = math.max(botI,   math.ceil(math.max(0, rNone.Max.Y - rDev.Max.Y)))
          end
        end
      end
    end)
    -- Guarantee Android gesture / 3-button nav bar clearance even when OEM reports 0 bottom inset
    if touch or vp.Y <= 520 then
      botI = math.max(botI, 42)
      topI = math.max(topI, 10)
      leftI = math.max(leftI, 10)
      rightI = math.max(rightI, 10)
    else
      botI = math.max(botI, 14)
    end
    return topI, rightI, botI, leftI
  end
  T.GetSafeInsets = getSafeInsets

  local function getSafeTopInset()
    local topI = getSafeInsets()
    return topI
  end
  T.GetSafeTopInset = getSafeTopInset

  local function getSafeBottomInset()
    local _, _, botI = getSafeInsets()
    return botI
  end
  T.GetSafeBottomInset = getSafeBottomInset

  -- --------------------------------------------------------------------------
  -- 2. WCAG 2.1 Contrast Math & 6 Cohesive Matte Bento Palettes
  -- --------------------------------------------------------------------------
  local function linearizeChannel(c)
    if c <= 0.03928 then
      return c / 12.92
    end
    return ((c + 0.055) / 1.055) ^ 2.4
  end

  local function relativeLuminance(col)
    return 0.2126 * linearizeChannel(col.R)
      + 0.7152 * linearizeChannel(col.G)
      + 0.0722 * linearizeChannel(col.B)
  end

  local function contrastRatio(c1, c2)
    local l1 = relativeLuminance(c1)
    local l2 = relativeLuminance(c2)
    if l1 < l2 then
      l1, l2 = l2, l1
    end
    return (l1 + 0.05) / (l2 + 0.05)
  end
  T.ContrastRatio = contrastRatio

  local INK_DARK = Color3.fromRGB(14, 15, 20)
  local INK_WHITE = Color3.fromRGB(255, 255, 255)

  local function pickBestOnAccent(colA, colB)
    local mid = colB and colA:Lerp(colB, 0.5) or colA
    local crDarkA = contrastRatio(colA, INK_DARK)
    local crDarkM = contrastRatio(mid, INK_DARK)
    local crWhiteA = contrastRatio(colA, INK_WHITE)
    local crWhiteM = contrastRatio(mid, INK_WHITE)
    local minDark = math.min(crDarkA, crDarkM)
    local minWhite = math.min(crWhiteA, crWhiteM)
    if minDark >= minWhite then
      return INK_DARK
    end
    return INK_WHITE
  end
  T.PickBestOnAccent = pickBestOnAccent

  T.Presets = {
    ["Honey Carbon"] = {
      Tag          = "SIGNATURE",
      BgBase       = Color3.fromRGB(13, 14, 18),
      BgRail       = Color3.fromRGB(19, 21, 28),
      BgCard       = Color3.fromRGB(25, 28, 37),
      BgSubCard    = Color3.fromRGB(32, 36, 48),
      BgSurface    = Color3.fromRGB(40, 45, 60),
      BgHover      = Color3.fromRGB(52, 59, 78),
      BgInput      = Color3.fromRGB(16, 18, 24),
      Border       = Color3.fromRGB(58, 66, 88),
      BorderSubtle = Color3.fromRGB(39, 45, 61),
      GlassRim     = Color3.fromRGB(253, 211, 77),
      Accent       = Color3.fromRGB(245, 158, 11),
      Accent2      = Color3.fromRGB(251, 191, 36),
      WindowAlpha  = 0.03,
      CardAlpha    = 0.02,
    },
    ["Midnight Cobalt"] = {
      Tag          = "CRISP BLUE",
      BgBase       = Color3.fromRGB(11, 15, 26),
      BgRail       = Color3.fromRGB(16, 22, 38),
      BgCard       = Color3.fromRGB(22, 30, 49),
      BgSubCard    = Color3.fromRGB(29, 39, 63),
      BgSurface    = Color3.fromRGB(37, 49, 78),
      BgHover      = Color3.fromRGB(48, 63, 98),
      BgInput      = Color3.fromRGB(13, 18, 31),
      Border       = Color3.fromRGB(56, 74, 112),
      BorderSubtle = Color3.fromRGB(37, 49, 76),
      GlassRim     = Color3.fromRGB(147, 197, 253),
      Accent       = Color3.fromRGB(56, 189, 248),
      Accent2      = Color3.fromRGB(125, 211, 252),
      WindowAlpha  = 0.03,
      CardAlpha    = 0.02,
    },
    ["Matcha Jade"] = {
      Tag          = "MINT DARK",
      BgBase       = Color3.fromRGB(11, 18, 16),
      BgRail       = Color3.fromRGB(16, 26, 23),
      BgCard       = Color3.fromRGB(22, 35, 31),
      BgSubCard    = Color3.fromRGB(29, 45, 40),
      BgSurface    = Color3.fromRGB(37, 57, 51),
      BgHover      = Color3.fromRGB(48, 73, 65),
      BgInput      = Color3.fromRGB(13, 21, 18),
      Border       = Color3.fromRGB(54, 86, 76),
      BorderSubtle = Color3.fromRGB(36, 58, 51),
      GlassRim     = Color3.fromRGB(110, 231, 183),
      Accent       = Color3.fromRGB(16, 185, 129),
      Accent2      = Color3.fromRGB(52, 211, 153),
      WindowAlpha  = 0.03,
      CardAlpha    = 0.02,
    },
    ["Royal Plum"] = {
      Tag          = "VIOLET",
      BgBase       = Color3.fromRGB(15, 12, 24),
      BgRail       = Color3.fromRGB(22, 17, 36),
      BgCard       = Color3.fromRGB(30, 24, 48),
      BgSubCard    = Color3.fromRGB(38, 31, 61),
      BgSurface    = Color3.fromRGB(48, 40, 77),
      BgHover      = Color3.fromRGB(61, 51, 97),
      BgInput      = Color3.fromRGB(18, 14, 29),
      Border       = Color3.fromRGB(76, 63, 118),
      BorderSubtle = Color3.fromRGB(50, 41, 80),
      GlassRim     = Color3.fromRGB(196, 181, 253),
      Accent       = Color3.fromRGB(124, 58, 237),
      Accent2      = Color3.fromRGB(109, 40, 217),
      WindowAlpha  = 0.03,
      CardAlpha    = 0.02,
    },
    ["Crimson Forge"] = {
      Tag          = "RUBY",
      BgBase       = Color3.fromRGB(19, 12, 15),
      BgRail       = Color3.fromRGB(28, 17, 22),
      BgCard       = Color3.fromRGB(37, 23, 29),
      BgSubCard    = Color3.fromRGB(47, 30, 38),
      BgSurface    = Color3.fromRGB(59, 38, 48),
      BgHover      = Color3.fromRGB(75, 48, 61),
      BgInput      = Color3.fromRGB(22, 14, 18),
      Border       = Color3.fromRGB(98, 60, 76),
      BorderSubtle = Color3.fromRGB(64, 40, 50),
      GlassRim     = Color3.fromRGB(253, 164, 175),
      Accent       = Color3.fromRGB(202, 24, 62),
      Accent2      = Color3.fromRGB(185, 20, 56),
      WindowAlpha  = 0.03,
      CardAlpha    = 0.02,
    },
    ["Pure Obsidian"] = {
      Tag          = "MONO PRO",
      BgBase       = Color3.fromRGB(10, 11, 14),
      BgRail       = Color3.fromRGB(17, 19, 24),
      BgCard       = Color3.fromRGB(24, 27, 34),
      BgSubCard    = Color3.fromRGB(32, 36, 46),
      BgSurface    = Color3.fromRGB(41, 47, 59),
      BgHover      = Color3.fromRGB(54, 61, 77),
      BgInput      = Color3.fromRGB(13, 15, 20),
      Border       = Color3.fromRGB(68, 76, 94),
      BorderSubtle = Color3.fromRGB(44, 50, 64),
      GlassRim     = Color3.fromRGB(226, 232, 240),
      Accent       = Color3.fromRGB(241, 245, 249),
      Accent2      = Color3.fromRGB(203, 213, 225),
      WindowAlpha  = 0.02,
      CardAlpha    = 0.02,
    },
  }

  T.PresetOrder = {
    "Honey Carbon",
    "Midnight Cobalt",
    "Matcha Jade",
    "Royal Plum",
    "Crimson Forge",
    "Pure Obsidian",
  }

  -- Smooth automatic upgrade from v3/v4 presets -> new v5 cohesive defaults
  local LEGACY_PRESET_MAP = {
    ["Frosted Slate"]  = "Honey Carbon",
    ["Obsidian Honey"] = "Honey Carbon",
    ["Amber Glass"]    = "Honey Carbon",
    ["Amber Espresso"] = "Honey Carbon",
    ["Arctic Mist"]    = "Midnight Cobalt",
    ["Midnight Cyan"]  = "Midnight Cobalt",
    ["Emerald Glass"]  = "Matcha Jade",
    ["Emerald Slate"]  = "Matcha Jade",
    ["Aurora Violet"]  = "Royal Plum",
    ["Royal Amethyst"] = "Royal Plum",
    ["Sakura Frost"]   = "Royal Plum",
    ["Sakura Dusk"]    = "Royal Plum",
    ["Rose Quartz"]    = "Crimson Forge",
    ["Crimson Velvet"] = "Crimson Forge",
    ["Carbon Mono"]    = "Pure Obsidian",
    ["Nordic Mono"]    = "Pure Obsidian",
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
    return "Honey Carbon"
  end

  local function computeDerivedAccent(accentCol, accent2Col)
    local h, s, v = Color3.toHSV(accentCol)
    local soft = Color3.fromHSV(h, math.clamp(s * 0.55, 0, 1), math.clamp(math.max(v, 0.94) + 0.05, 0, 1))
    local dark = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.62, 0.16, 0.78))
    local dim  = Color3.fromHSV(h, math.clamp(s * 0.70, 0, 0.80), 0.23)
    local secondary = accent2Col or Color3.fromHSV((h + 0.04) % 1, math.clamp(s * 0.92, 0.10, 1), math.clamp(math.min(1, v + 0.06), 0.55, 1))
    local onAccent = pickBestOnAccent(accentCol, secondary)
    return soft, dark, dim, onAccent, secondary
  end

  T.ActivePreset = "Honey Carbon"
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
    T.WindowAlpha  = p.WindowAlpha or 0.03
    T.CardAlpha    = p.CardAlpha or 0.02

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

    -- Crisp high-contrast semantic tokens (harmonized across all 6 matte palettes)
    T.Cyan          = Color3.fromRGB(56, 189, 248)
    T.Success       = Color3.fromRGB(34, 197, 94)
    T.SuccessSoft   = Color3.fromRGB(16, 48, 30)
    T.Danger        = Color3.fromRGB(244, 63, 94)
    T.DangerSoft    = Color3.fromRGB(62, 20, 31)
    T.Warning       = Color3.fromRGB(251, 191, 36)
    T.WarningSoft   = Color3.fromRGB(56, 42, 16)
    T.InfoSoft      = Color3.fromRGB(16, 44, 66)
    T.TextPrimary   = Color3.fromRGB(248, 250, 252)
    T.TextSecondary = Color3.fromRGB(203, 213, 225)
    T.TextMuted     = Color3.fromRGB(148, 163, 184)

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
      OverlayBg     = Color3.fromRGB(5, 6, 10),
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
  hydratePaletteTokens("Honey Carbon", nil)

  -- --------------------------------------------------------------------------
  -- 3. 5 Chunky Bold Roblox-Native FontFace Packs (Context7 Engine API verified)
  --    Every role uses SemiBold / Bold / ExtraBold / Heavy for crisp phone readability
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
    local enumVal = Enum.Font.BuilderSansBold
    pcall(function()
      if fallbackEnumName and Enum.Font[fallbackEnumName] then
        enumVal = Enum.Font[fallbackEnumName]
      elseif Enum.Font[familyName] then
        enumVal = Enum.Font[familyName]
      else
        enumVal = Enum.Font.BuilderSansBold
      end
    end)
    local face = nil
    pcall(function()
      if type(Font) == "table" or type(Font) == "userdata" then
        local w = WEIGHT_MAP[weightKey or "Bold"] or Enum.FontWeight.Bold
        face = Font.new("rbxasset://fonts/families/" .. tostring(familyName) .. ".json", w, Enum.FontStyle.Normal)
      end
    end)
    return face, enumVal
  end

  T.FontPacks = {
    ["Heavy Sans"] = {
      Preview = "ATLAS 123 • ExtraBold Modern",
      Display = { "Montserrat", "Heavy",     "BuilderSansExtraBold" },
      Title   = { "Montserrat", "ExtraBold", "BuilderSansExtraBold" },
      Heading = { "Montserrat", "Bold",      "BuilderSansBold" },
      Medium  = { "Montserrat", "Bold",      "BuilderSansBold" },
      Body    = { "Montserrat", "SemiBold",  "BuilderSansBold" },
      Mono    = { "RobotoMono", "Bold",      "RobotoMono" },
      MonoReg = { "RobotoMono", "SemiBold",  "RobotoMono" },
    },
    ["Builder Bold"] = {
      Preview = "ATLAS 123 • Roblox Heavy",
      Display = { "BuilderExtended", "ExtraBold", "BuilderSansExtraBold" },
      Title   = { "BuilderSans",     "ExtraBold", "BuilderSansExtraBold" },
      Heading = { "BuilderSans",     "Bold",      "BuilderSansBold" },
      Medium  = { "BuilderSans",     "Bold",      "BuilderSansBold" },
      Body    = { "BuilderSans",     "SemiBold",  "BuilderSansBold" },
      Mono    = { "BuilderMono",     "Bold",      "RobotoMono" },
      MonoReg = { "BuilderMono",     "Bold",      "RobotoMono" },
    },
    ["Chunky Round"] = {
      Preview = "ATLAS 123 • Thick Rounded",
      Display = { "FredokaOne", "Regular",   "FredokaOne" },
      Title   = { "FredokaOne", "Regular",   "FredokaOne" },
      Heading = { "Nunito",     "ExtraBold", "BuilderSansExtraBold" },
      Medium  = { "Nunito",     "Bold",      "BuilderSansBold" },
      Body    = { "Nunito",     "Bold",      "BuilderSansBold" },
      Mono    = { "RobotoMono", "Bold",      "RobotoMono" },
      MonoReg = { "RobotoMono", "SemiBold",  "RobotoMono" },
    },
    ["Bold Humanist"] = {
      Preview = "ATLAS 123 • Punchy Clean",
      Display = { "Ubuntu", "Bold",     "Ubuntu" },
      Title   = { "Ubuntu", "Bold",     "Ubuntu" },
      Heading = { "Ubuntu", "Bold",     "Ubuntu" },
      Medium  = { "Ubuntu", "Bold",     "Ubuntu" },
      Body    = { "Ubuntu", "SemiBold", "Ubuntu" },
      Mono    = { "RobotoMono", "Bold", "RobotoMono" },
      MonoReg = { "RobotoMono", "Bold", "RobotoMono" },
    },
    ["Impact Mono"] = {
      Preview = "ATLAS 123 • Tactical Bold",
      Display = { "BuilderMono", "Bold", "RobotoMono" },
      Title   = { "BuilderMono", "Bold", "RobotoMono" },
      Heading = { "BuilderMono", "Bold", "RobotoMono" },
      Medium  = { "RobotoMono",  "Bold", "RobotoMono" },
      Body    = { "RobotoMono",  "Bold", "RobotoMono" },
      Mono    = { "BuilderMono", "Bold", "RobotoMono" },
      MonoReg = { "RobotoMono",  "Bold", "RobotoMono" },
    },
  }

  T.FontPackOrder = {
    "Heavy Sans",
    "Builder Bold",
    "Chunky Round",
    "Bold Humanist",
    "Impact Mono",
  }

  local LEGACY_FONT_MAP = {
    ["Vision Sans"]     = "Heavy Sans",
    ["Studio Modern"]   = "Heavy Sans",
    ["Luxury Sans"]     = "Heavy Sans",
    ["Builder Studio"]  = "Builder Bold",
    ["Soft Glass"]      = "Chunky Round",
    ["Soft Rounded"]    = "Chunky Round",
    ["Editorial Clean"] = "Bold Humanist",
    ["Tech Humanist"]   = "Bold Humanist",
    ["Aero Tech"]       = "Impact Mono",
    ["Clean Geometric"] = "Impact Mono",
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
    return "Heavy Sans"
  end

  T.ActiveFontPack = "Heavy Sans"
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
  rebuildFontPackTables("Heavy Sans")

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

  -- Compact, crisp mobile-first typography scale (every size reads clean & chunky)
  T.Sizes = {
    WindowTitle   = 15,
    HeroMetric    = 19,
    SectionHeader = 12,
    CardHeader    = 11,
    NavItem       = 10,
    SubTab        = 11,
    Control       = 12,
    Caption       = 10,
    Badge         = 10,
    ConsoleLine   = 11,
  }

  T.Radius = {
    Window  = 14,
    Modal   = 14,
    Card    = 11,
    SubCard = 9,
    Control = 8,
    Pill    = 999,
    Chip    = 8,
  }

  -- --------------------------------------------------------------------------
  -- 4. Reactive Role, Surface & Animation Helpers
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
      local ok, tw = pcall(ts.Create, ts, obj, info or TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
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
    c.CornerRadius = UDim.new(0, tonumber(px) or 9)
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
    s.Transparency = tonumber(transparency) or 0.30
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

  T.ApplyRimStroke = function(obj, topCol, botCol, thickness, trans, rot)
    if not obj then return nil end
    local s = T.ApplyStroke(obj, botCol or T.Border, thickness or 1, trans or 0.25)
    if not botCol then
      T.BindRole(s, "Color", "Border")
    end
    return s
  end

  T.ApplyTopSpec = function()
    return nil
  end

  -- Matte Bento Surface Builder (clean high-contrast surfaces, zero muddy blur haze)
  T.ApplySurface = function(obj, tier, opts)
    if not obj then return obj end
    opts = opts or {}
    local tName = tier or "card"
    local role = "BgCard"
    local alpha = 0.02
    local radius = T.Radius.Card
    local strokeAlpha = 0.35
    local strokeRole = "BorderSubtle"

    if tName == "window" then
      role = "BgBase"; alpha = T.WindowAlpha or 0.03; radius = T.Radius.Window; strokeAlpha = 0.16; strokeRole = "Border"
    elseif tName == "chrome" or tName == "dock" then
      role = "BgRail"; alpha = 0.02; radius = T.Radius.Card; strokeAlpha = 0.35; strokeRole = "BorderSubtle"
    elseif tName == "card" then
      role = "BgCard"; alpha = T.CardAlpha or 0.02; radius = T.Radius.Card; strokeAlpha = 0.30; strokeRole = "BorderSubtle"
    elseif tName == "subcard" then
      role = "BgSubCard"; alpha = 0.04; radius = T.Radius.SubCard; strokeAlpha = 0.38; strokeRole = "BorderSubtle"
    elseif tName == "pill" then
      role = "BgSurface"; alpha = 0.04; radius = T.Radius.Control; strokeAlpha = 0.32; strokeRole = "Border"
    elseif tName == "input" then
      role = "BgInput"; alpha = 0.02; radius = T.Radius.Control; strokeAlpha = 0.28; strokeRole = "Border"
    elseif tName == "popover" then
      role = "BgBase"; alpha = 0.01; radius = 12; strokeAlpha = 0.12; strokeRole = "Border"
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

    if not opts.NoStroke then
      local st = T.ApplyStroke(obj, opts.Border or T[strokeRole] or T.Border, opts.StrokeThickness or 1, opts.StrokeAlpha or strokeAlpha)
      if not opts.Border then
        T.BindRole(st, "Color", strokeRole)
      end
    end
    return obj
  end

  -- Backwards-compatible alias for modals & existing callers
  T.ApplyGlass = T.ApplySurface

  T.ApplyCardStyle = function(frame, opts)
    opts = opts or {}
    T.ApplySurface(frame, opts.Tier or "subcard", {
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

  Icons.Create = function(parent, iconKey, sizePx, color3, opts)
    opts = opts or {}
    local sz = tonumber(sizePx) or 14
    local imgId = Icons.Get(iconKey, "")
    if opts.Badge then
      local pad = tonumber(opts.BadgePadding) or 5
      local boxSz = sz + pad * 2
      local badge = Instance.new("Frame")
      badge.Name = opts.Name or "IconBadge"
      badge.BackgroundColor3 = opts.BadgeBg or T.BgSurface
      badge.BackgroundTransparency = opts.BadgeAlpha or 0.04
      badge.BorderSizePixel = 0
      badge.Size = UDim2.fromOffset(boxSz, boxSz)
      if opts.Position then badge.Position = opts.Position end
      if opts.AnchorPoint then badge.AnchorPoint = opts.AnchorPoint end
      if opts.Order then badge.LayoutOrder = opts.Order end
      if opts.ZIndex then badge.ZIndex = opts.ZIndex end
      T.ApplyCorner(badge, opts.Radius or 7)
      local ico = Instance.new("ImageLabel")
      ico.Name = "Icon"
      ico.BackgroundTransparency = 1
      ico.BorderSizePixel = 0
      ico.AnchorPoint = Vector2.new(0.5, 0.5)
      ico.Position = UDim2.fromScale(0.5, 0.5)
      ico.Size = UDim2.fromOffset(sz, sz)
      ico.Image = imgId
      ico.ImageColor3 = color3 or T.TextPrimary
      ico.ScaleType = Enum.ScaleType.Fit
      if opts.ZIndex then ico.ZIndex = opts.ZIndex + 1 end
      ico.Parent = badge
      if parent then badge.Parent = parent end
      return badge, ico
    end
    local ico = Instance.new("ImageLabel")
    ico.Name = opts.Name or "Icon"
    ico.BackgroundTransparency = 1
    ico.BorderSizePixel = 0
    ico.Size = UDim2.fromOffset(sz, sz)
    if opts.Position then ico.Position = opts.Position end
    if opts.AnchorPoint then ico.AnchorPoint = opts.AnchorPoint end
    if opts.Order then ico.LayoutOrder = opts.Order end
    if opts.ZIndex then ico.ZIndex = opts.ZIndex end
    ico.Image = imgId
    ico.ImageColor3 = color3 or T.TextPrimary
    ico.ScaleType = Enum.ScaleType.Fit
    if parent then ico.Parent = parent end
    return ico
  end

  Atlas.UI.Icons = Icons
  return
end
