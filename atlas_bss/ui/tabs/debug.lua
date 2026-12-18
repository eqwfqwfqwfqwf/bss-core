-- ============================================================================
-- Atlas BSS :: ui/tabs/debug.lua
-- UI Tab 11: Debug — Atlas Glass UI v4 (Sub-Tabs: Diagnostics & Cloud, Anti-Lag, Boost & Detected)
-- ============================================================================

return function(Atlas)
  local _RT = Atlas.Runtime
  local hookfunction = _RT.hookFunction
  local function isfunctionhooked(fn)
    return _RT.isFunctionHooked(Atlas, fn)
  end

  local debugUI = {}
  Atlas.UI.Elements.debug = debugUI

  local T = Atlas.UI.Theme
  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("Debug", 11, Icons.Ids.debug, true)
  local diagCol1, diagCol2 = tabRec.AddSubTab("Diagnostics & Cloud", "debug", true)
  local lagCol1 = tabRec.AddSubTab("Anti-Lag", "cpu", false)
  local bdCol1, bdCol2 = tabRec.AddSubTab("Boost & Detected", "shield_alert", false)

  local autofarmCfg = Atlas.Config.autofarm
  local miscCfg = Atlas.Config.misc
  local assistCfg = Atlas.Config.assist
  local antilagCfg = Atlas.Config.antilag
  local detectedCfg = Atlas.Config.detected

  -- === Sub-Tab 1 (Diagnostics & Cloud, Col 1): Debug ===
  local debugSec = Atlas.UI.AddSection("Debug", diagCol1, nil, { Icon = "debug" })

  do
    local anonApplied = false
    debugUI.anonymous = Atlas.UI.AddToggle("Anonymous Mode", debugSec, function(enabled)
      local myHive = Atlas.Player and Atlas.Player.Hive
      local disp = myHive and myHive:FindFirstChild("Display")
      local gui = disp and disp:FindFirstChild("Gui")
      local frm = gui and gui:FindFirstChild("Frame")
      local ownerLbl = frm and frm:FindFirstChild("OwnerName")
      local curText = ownerLbl and tostring(ownerLbl.Text or "") or ""
      local isCurrentlyAnon = anonApplied or (string.sub(curText, 1, 5) == "Atlas")
      local honeycombs = workspace:FindFirstChild("Honeycombs")
      local platforms = workspace:FindFirstChild("HivePlatforms")

      if enabled then
        if isCurrentlyAnon then
          return
        end
        anonApplied = true
        if honeycombs then
          for _, item in ipairs(honeycombs:GetChildren()) do
            local d = item:FindFirstChild("Display")
            local g = d and d:FindFirstChild("Gui")
            local f = g and g:FindFirstChild("Frame")
            local lbl = f and f:FindFirstChild("OwnerName")
            local hiveNum = tonumber(string.sub(item.Name, 5))
            if lbl and hiveNum then
              lbl.Text = "Atlas" .. tostring(7 - hiveNum)
            end
          end
        end
        if platforms then
          for _, plat in ipairs(platforms:GetChildren()) do
            local circle = plat:FindFirstChild("Circle")
            local sgui = circle and circle:FindFirstChild("SurfaceGui")
            local lbl = sgui and sgui:FindFirstChild("TextLabel")
            local hiveRef = plat:FindFirstChild("Hive")
            local hiveVal = hiveRef and hiveRef.Value
            local hiveNum = hiveVal and tonumber(string.sub(hiveVal.Name, 5))
            if lbl and hiveNum then
              lbl.Text = "Atlas" .. tostring(7 - hiveNum)
            end
          end
        end
        return
      end

      if not isCurrentlyAnon then
        return
      end
      anonApplied = false
      if honeycombs then
        for _, item in ipairs(honeycombs:GetChildren()) do
          local ownerVal = item:FindFirstChild("Owner") and item.Owner.Value
          local d = item:FindFirstChild("Display")
          local g = d and d:FindFirstChild("Gui")
          local f = g and g:FindFirstChild("Frame")
          local lbl = f and f:FindFirstChild("OwnerName")
          if lbl then
            lbl.Text = (ownerVal and ownerVal.Name) or ""
          end
        end
      end
      if platforms then
        for _, plat in ipairs(platforms:GetChildren()) do
          local circle = plat:FindFirstChild("Circle")
          local sgui = circle and circle:FindFirstChild("SurfaceGui")
          local lbl = sgui and sgui:FindFirstChild("TextLabel")
          local pRef = plat:FindFirstChild("PlayerRef")
          local plrVal = pRef and pRef.Value
          if lbl then
            lbl.Text = (plrVal and plrVal.Name) or ""
          end
        end
      end
    end, miscCfg, "anonymous", { Tooltip = "This hides names at hives and\nalerts (client side)" })
  end

  debugUI.multiplefields = Atlas.UI.AddToggle("Farm Multiple Fields", debugSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" then
      if Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
    end
    local farmingUI = Atlas.UI.Elements and Atlas.UI.Elements.farming
    if not (farmingUI and farmingUI.field1 and farmingUI.field2 and farmingUI.field3 and farmingUI.fieldinterval) then
      return
    end
    local isVisible = farmingUI.field2.Instance and farmingUI.field2.Instance.Visible
    local field1Name = tostring((Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or "")
    if enabled then
      if isVisible then
        return
      end
      if farmingUI.field1.TitleLabel then
        pcall(function() farmingUI.field1.TitleLabel.Text = "Field 1" end)
      end
      if farmingUI.field1.Button then
        pcall(function() farmingUI.field1.Button.Text = "Field 1: " .. field1Name end)
      end
      farmingUI.field1.Text = "Field 1"
      if farmingUI.field2.Instance then farmingUI.field2.Instance.Visible = true end
      if farmingUI.field3.Instance then farmingUI.field3.Instance.Visible = true end
      if farmingUI.fieldinterval.Instance then farmingUI.fieldinterval.Instance.Visible = true end
      Atlas.UI.Controls.RefreshFolder(farmingUI.farmingfolder)
    elseif isVisible then
      if farmingUI.field1.TitleLabel then
        pcall(function() farmingUI.field1.TitleLabel.Text = "Field" end)
      end
      if farmingUI.field1.Button then
        pcall(function() farmingUI.field1.Button.Text = "Field: " .. field1Name end)
      end
      farmingUI.field1.Text = "Field"
      if farmingUI.field2.Instance then farmingUI.field2.Instance.Visible = false end
      if farmingUI.field3.Instance then farmingUI.field3.Instance.Visible = false end
      if farmingUI.fieldinterval.Instance then farmingUI.fieldinterval.Instance.Visible = false end
      Atlas.UI.Controls.RefreshFolder(farmingUI.farmingfolder)
    end
  end, autofarmCfg, "multiplefields")

  debugUI.mobiletoggle = Atlas.UI.AddToggle("Mobile Toggle Button", debugSec, function(enabled)
    local btn = (Atlas.UI and Atlas.UI.MobileToggleButton)
      or (Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.mobileToggle)
      or (Atlas.UI and Atlas.UI.ScreenGui and (Atlas.UI.ScreenGui:FindFirstChild("MobileToggle") or Atlas.UI.ScreenGui:FindFirstChild("ImageButton")))
    if btn then
      btn.Visible = (enabled == true)
    end
  end, miscCfg, "mobiletoggle")

  debugUI.console = Atlas.UI.AddToggle("Show Atlas Console", debugSec, function(enabled)
    if Atlas.UI.Console and Atlas.UI.Console.main then
      Atlas.UI.Console.main.Visible = (enabled == true)
    end
    if Atlas.UI and type(Atlas.UI._syncConsoleButton) == "function" then
      pcall(Atlas.UI._syncConsoleButton)
    end
  end, miscCfg, "console")

  local autorejoinConfirmTs = nil
  debugUI.autorejoin = Atlas.UI.AddToggle("Auto Rejoin", debugSec, function(enabled)
    if enabled then
      if not (autorejoinConfirmTs and (os.clock() - autorejoinConfirmTs) <= 5) then
        autorejoinConfirmTs = os.clock()
        Atlas.UI.Controls.ToggleSwitch(debugUI.autorejoin, false, true)
        Atlas.UI.Notify("Auto Rejoin", "If you join a vip from a link you will rejoin a\npublic server.\nAre you sure you want to enable it?")
        return
      end
      autorejoinConfirmTs = nil
    end
  end, miscCfg, "autorejoin")

  -- === Sub-Tab 2 (Anti-Lag): Anti Lag ===
  local antilagSec = Atlas.UI.AddSection("Anti Lag", lagCol1, nil, { Icon = "cpu" })
  debugUI.tokens = Atlas.UI.AddToggle("Hide Tokens", antilagSec, nil, antilagCfg, "tokens")
  debugUI.honeytokens = Atlas.UI.AddToggle("Only Hide Honey Tokens", antilagSec, nil, antilagCfg, "honeytokens", { Icon = Icons.Ids.subitem })
  debugUI.particles = Atlas.UI.AddToggle("Hide Particles", antilagSec, nil, antilagCfg, "particles")
  debugUI.particlesbl = Atlas.UI.AddDropdown("Hidden Particles", antilagSec, {
    "Precise Targets",
    "Combo Coconuts",
    "Coconuts",
    "Bubbles",
    "Showers",
    "Star Saw",
  }, nil, nil, antilagCfg, "particlesbl", { Multiple = true, Blacklist = true })

  debugUI.dupedtokens = Atlas.UI.AddToggle("Hide Duped Tokens", antilagSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.duped then
      Atlas.ConnectionManager.duped(enabled)
    end
  end, antilagCfg, "dupedtokens")
  debugUI.blooms = Atlas.UI.AddToggle("Hide Blooms", antilagSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.blooms then
      Atlas.ConnectionManager.blooms(enabled)
    end
  end, antilagCfg, "blooms")
  debugUI.marks = Atlas.UI.AddToggle("Hide Marks", antilagSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.marks then
      Atlas.ConnectionManager.marks(enabled)
    end
  end, antilagCfg, "marks")

  debugUI.bees = Atlas.UI.AddToggle("Hide Bees", antilagSec, function(enabled)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.rbcmobs then
      Atlas.ConnectionManager.rbcmobs(enabled)
    end
    if not enabled then
      Atlas.ConnectionManager:Cancel("bees")
      pcall(function()
        local mod = require(Atlas.Services.ReplicatedStorage.LocalAnimation.LocalBees)
        if type(mod) == "table" and type(mod.UpdateAppearance) == "function"
          and isfunctionhooked(mod.UpdateAppearance) and Atlas.Runtime and Atlas.Runtime.restoreFunction then
          Atlas.Runtime.restoreFunction(Atlas, mod.UpdateAppearance)
        end
      end)
      return
    end
    if Atlas.ConnectionManager:Get("bees") then
      return
    end
    local beesFolder = workspace:FindFirstChild("Bees")
    if beesFolder then
      beesFolder:ClearAllChildren()
      Atlas.ConnectionManager:Add("bees", beesFolder.ChildAdded:Connect(function(child)
        Atlas.Services.RunService.Heartbeat:Wait()
        if antilagCfg.bees and child and child.Parent then
          pcall(function() child:Destroy() end)
        end
      end))
    end
    pcall(function()
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() then
        local mod = require(Atlas.Services.ReplicatedStorage.LocalAnimation.LocalBees)
        if type(mod) == "table" and type(mod.UpdateAppearance) == "function" and not isfunctionhooked(mod.UpdateAppearance) then
          local orig = hookfunction(mod.UpdateAppearance, function() end)
          if type(orig) == "function" and Atlas.State and Atlas.State.Session then
            Atlas.State.Session[mod.UpdateAppearance] = orig
          end
        end
      end
    end)
  end, antilagCfg, "bees")

  debugUI.flowers = Atlas.UI.AddToggle("Hide Flowers", antilagSec, function(enabled)
    if not enabled then
      return
    end
    local flowers = workspace:FindFirstChild("Flowers")
    if flowers then
      flowers:Destroy()
    end
    pcall(function()
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() then
        local mod = require(Atlas.Services.ReplicatedStorage.LocalFlowerTools)
        if type(mod) == "table" and type(mod.UpdateFieldBoostParticles) == "function" and not isfunctionhooked(mod.UpdateFieldBoostParticles) then
          local orig = hookfunction(mod.UpdateFieldBoostParticles, function() end)
          if type(orig) == "function" and Atlas.State and Atlas.State.Session then
            Atlas.State.Session[mod.UpdateFieldBoostParticles] = orig
          end
        end
      end
    end)
  end, antilagCfg, "flowers")

  debugUI.balloons = Atlas.UI.AddToggle("Destroy Balloons", antilagSec, function(enabled)
    if not enabled then
      return
    end
    local balloons = workspace:FindFirstChild("Balloons")
    local fieldBalloons = balloons and balloons:FindFirstChild("FieldBalloons")
    if fieldBalloons then
      fieldBalloons:Destroy()
    end
  end, antilagCfg, "balloons")

  do
    local PART_CLASSES = {
      BasePart = true,
      Part = true,
      WedgePart = true,
      TrussPart = true,
      UnionOperation = true,
      SpawnLocation = true,
    }
    debugUI.textures = Atlas.UI.AddToggle("Destroy Textures", antilagSec, function(enabled)
      if enabled then
        local collectibles = workspace:FindFirstChild("Collectibles")
        local particles = workspace:FindFirstChild("Particles")
        local planters = workspace:FindFirstChild("Planters")
        local sprouts = workspace:FindFirstChild("Sprouts")
        local toys = workspace:FindFirstChild("Toys")
        local myHive = Atlas.Player and Atlas.Player.Hive
        for _, item in ipairs(workspace:GetDescendants()) do
          local cls = item.ClassName
          if PART_CLASSES[cls] then
            if item.CollisionGroup == "BoostBallBarrier" then
              pcall(function() item:Destroy() end)
            else
              item.Material = Enum.Material.Plastic
              item.Reflectance = 0
            end
          elseif cls == "Decal" or cls == "Texture" then
            if item.Texture ~= "rbxassetid://3581259086"
              and not (toys and item:IsDescendantOf(toys))
              and not (myHive and item:IsDescendantOf(myHive))
              and not (collectibles and item:IsDescendantOf(collectibles))
              and not (particles and item:IsDescendantOf(particles))
            then
              pcall(function() item:Destroy() end)
            end
          elseif cls == "ParticleEmitter" then
            if item.Name ~= "PuffshroomSpores"
              and not (particles and item:IsDescendantOf(particles))
              and not (planters and item:IsDescendantOf(planters))
              and not (sprouts and item:IsDescendantOf(sprouts))
            then
              pcall(function() item:Destroy() end)
            end
          end
        end
      end
      antilagCfg.textures = enabled
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
    end)
  end

  do
    local DESTROY_WS_NAMES = {
      "Amulets", "Shell Amulets", "Stickbug Amulets", "BallArrowFolder",
      "BoostBalls", "Campsite", "ClassicMinigame", "Cubs", "Faces",
      "FieldDecos", "Frame", "Frogs", "Goo", "Paths", "Invisible Walls",
      "Leaderboards", "Territories", "TheGamesEvent", "TheGames_WideBanners",
      "Bee Bear Hive", "Noob Bear", "OnettNPC", "Pro Bear", "Top Bear",
      "BuckoAtHQ", "RileyAtHQ", "Honey", "Lion",
    }
    local DESTROY_DECO_NAMES = {
      "35ZoneCave", "BubbleWandChimney", "TreatBooth", "Coconut Field",
      "Pepper Patch", "Pine Tree", "SpiderCave", "Petal Shop",
      "JumpGames", "PEggMaze",
    }
    debugUI.decorations = Atlas.UI.AddToggle("Destroy Decorations", antilagSec, function(enabled)
      if not enabled then
        return
      end
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() and Atlas.Events and Atlas.Events.LocalAmuletEvent then
        local conns = Atlas.Runtime.getConnections and Atlas.Runtime.getConnections(Atlas.Events.LocalAmuletEvent.OnClientEvent) or {}
        local okFn, fn = pcall(function() return conns[1] and conns[1].Function end)
        if okFn and type(fn) == "function" and not isfunctionhooked(fn) then
          local okH, orig = pcall(hookfunction, fn, function() end)
          if okH and type(orig) == "function" and Atlas.State and Atlas.State.Session then
            Atlas.State.Session[fn] = orig
          end
        end
      end
      for _, wsName in ipairs(DESTROY_WS_NAMES) do
        local obj = workspace:FindFirstChild(wsName)
        if obj then
          obj:Destroy()
        end
      end
      local mapObj = workspace:FindFirstChild("Map")
      local fences = mapObj and mapObj:FindFirstChild("Fences")
      if fences then
        fences:Destroy()
      end
      local hiveDeco = workspace:FindFirstChild("HiveDeco")
      local hiveModels = hiveDeco and hiveDeco:FindFirstChild("HiveModels")
      if hiveModels then
        hiveModels:Destroy()
      end
      local platforms = workspace:FindFirstChild("HivePlatforms")
      if platforms then
        for _, item in ipairs(platforms:GetChildren()) do
          for _, child in ipairs(item:GetChildren()) do
            if child.Name == "Platform" then
              child.CanCollide = false
            elseif child.Name ~= "Hive" and child.Name ~= "PlayerRef" then
              child:Destroy()
            end
          end
        end
      end
      local decos = workspace:FindFirstChild("Decorations")
      if decos then
        local misc = decos:FindFirstChild("Misc")
        if misc then
          for _, mChild in ipairs(misc:GetChildren()) do
            local mName = mChild.Name
            if string.find(mName, "Blue Flower", 1, true) or mName == "Bamboo" or mName == "Bush" or mName == "Mushroom" then
              mChild:Destroy()
            end
          end
        end
        for _, dName in ipairs(DESTROY_DECO_NAMES) do
          local dObj = decos:FindFirstChild(dName)
          if dObj then
            dObj:Destroy()
          end
        end
        for _, child in ipairs(decos:GetChildren()) do
          local cName = child.Name
          if cName == "ShopWord"
            or string.find(cName, "Dandelion", 1, true)
            or string.find(cName, "Clover", 1, true)
            or string.find(cName, "Rose", 1, true)
            or string.find(cName, "Sign", 1, true)
            or string.find(cName, "Glider", 1, true)
          then
            child:Destroy()
          end
        end
      end
      for _, wsChild in ipairs(workspace:GetChildren()) do
        if wsChild.ClassName == "Part" and wsChild.CollisionGroup == "BoostBallBarrier" then
          wsChild:Destroy()
        end
      end
      local rmLinks = (Atlas.Data and Atlas.Data.RemoveLinks) or removelinks
      if type(rmLinks) == "table" and Atlas.Data and Atlas.Data.NavPositions and Atlas.Data.NavNodes then
        for _, nodeName in ipairs(rmLinks) do
          if Atlas.Data.NavPositions[nodeName] then
            Atlas.Data.NavPositions[nodeName] = nil
            for k, v in pairs(Atlas.Data.NavNodes) do
              if k == nodeName then
                Atlas.Data.NavNodes[k] = nil
              elseif type(v) == "table" and v[nodeName] ~= nil then
                v[nodeName] = nil
              end
            end
          end
        end
      end
    end, antilagCfg, "decorations")
  end

  local renderCover = nil
  debugUI.rendering = Atlas.UI.AddToggle("Disable 3D Rendering", antilagSec, function(enabled)
    pcall(function()
      Atlas.Services.RunService:Set3dRenderingEnabled(not enabled)
    end)
    if enabled and not renderCover then
      local cover = Instance.new("Frame")
      cover.Name = "NoRenderCover"
      cover.Position = UDim2.fromOffset(0, -64)
      cover.Size = UDim2.new(1, 0, 1, 64)
      cover.BackgroundColor3 = Color3.fromRGB(6, 8, 12)
      cover.BorderSizePixel = 0
      cover.ZIndex = -10

      local cam = workspace.CurrentCamera
      local vpX = (cam and cam.ViewportSize and cam.ViewportSize.X) or 1280
      local cardW = math.clamp(vpX - 32, 240, 340)
      local recCard = Instance.new("Frame")
      recCard.Name = "RecoveryCard"
      recCard.AnchorPoint = Vector2.new(0.5, 0.5)
      recCard.Position = UDim2.fromScale(0.5, 0.5)
      recCard.Size = UDim2.fromOffset(cardW, 134)
      recCard.AutomaticSize = Enum.AutomaticSize.Y
      recCard.ZIndex = -9
      T.ApplyCardStyle(recCard, {
        Bg = T.BgCard,
        Border = T.Border,
        Radius = T.Radius.Card,
        Padding = 14,
        LayoutPadding = 8,
        Gradient = true,
      })
      recCard.Parent = cover

      local recTitle = Instance.new("TextLabel")
      recTitle.Name = "RecoveryTitle"
      recTitle.BackgroundTransparency = 1
      recTitle.LayoutOrder = 1
      T.ApplyFont(recTitle, "Heading")
      recTitle.Text = "3D Rendering Disabled"
      recTitle.TextColor3 = T.TextPrimary
      recTitle.TextSize = 15
      recTitle.TextXAlignment = Enum.TextXAlignment.Center
      recTitle.Size = UDim2.new(1, 0, 0, 20)
      recTitle.ZIndex = -8
      recTitle.Parent = recCard

      local menuKeyTxt = (Atlas.Config and Atlas.Config.vars and type(Atlas.Config.vars.menukey) == "string" and Atlas.Config.vars.menukey ~= "")
        and Atlas.Config.vars.menukey or "RightControl"
      local hint = Instance.new("TextLabel")
      hint.Name = "RecoveryHint"
      hint.BackgroundTransparency = 1
      hint.LayoutOrder = 2
      T.ApplyFont(hint, "Body")
      hint.Text = "Menu hotkey: " .. menuKeyTxt .. " • Toggle off in Debug → Anti Lag or tap below."
      hint.TextColor3 = T.TextSecondary
      hint.TextSize = 12
      hint.TextWrapped = true
      hint.TextXAlignment = Enum.TextXAlignment.Center
      hint.Size = UDim2.new(1, 0, 0, 32)
      hint.AutomaticSize = Enum.AutomaticSize.Y
      hint.ZIndex = -8
      hint.Parent = recCard

      local restoreBtn = Instance.new("TextButton")
      restoreBtn.Name = "RestoreRenderButton"
      restoreBtn.LayoutOrder = 3
      restoreBtn.AutoButtonColor = false
      restoreBtn.BackgroundColor3 = T.Accent
      restoreBtn.BorderSizePixel = 0
      T.ApplyFont(restoreBtn, "Heading")
      restoreBtn.Text = "Restore 3D Rendering"
      restoreBtn.TextColor3 = T.TextOnAccent
      restoreBtn.TextSize = 13
      restoreBtn.Size = UDim2.new(1, 0, 0, 32)
      restoreBtn.ZIndex = -8
      T.ApplyCorner(restoreBtn, T.Radius.Control)
      restoreBtn.MouseButton1Click:Connect(function()
        if debugUI.rendering and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
          Atlas.UI.Controls.ToggleSwitch(debugUI.rendering, false)
        end
      end)
      restoreBtn.Parent = recCard

      cover.Parent = Atlas.UI.ScreenGui
      renderCover = cover
    elseif not enabled and renderCover then
      if T.MarkDestroyed then
        pcall(T.MarkDestroyed, renderCover)
        pcall(function()
          for _, d in ipairs(renderCover:GetDescendants()) do
            T.MarkDestroyed(d)
          end
        end)
      end
      pcall(function() renderCover:Destroy() end)
      renderCover = nil
    end
  end, antilagCfg, "norender")

  local hidePlayerConns = {}
  local hidePlayerDescConns = {}
  local savedVisualProps = setmetatable({}, { __mode = "k" })

  local HIDE_ENABLE_CLASSES = {
    BillboardGui = true,
    SurfaceGui = true,
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Sparkles = true,
    Fire = true,
    Smoke = true,
    Highlight = true,
  }

  local function applyHiddenVisualToObj(obj, hide)
    if not obj then
      return
    end
    local okCls, cls = pcall(function() return obj.ClassName end)
    if not okCls then
      return
    end
    if obj:IsA("BasePart") then
      pcall(function()
        obj.LocalTransparencyModifier = hide and 1 or 0
        if hide then
          if savedVisualProps[obj] == nil then
            savedVisualProps[obj] = obj.CastShadow
          end
          obj.CastShadow = false
        elseif savedVisualProps[obj] ~= nil then
          obj.CastShadow = savedVisualProps[obj]
          savedVisualProps[obj] = nil
        end
      end)
    elseif cls == "Decal" or cls == "Texture" then
      pcall(function()
        if hide then
          if savedVisualProps[obj] == nil then
            savedVisualProps[obj] = obj.Transparency
          end
          obj.Transparency = 1
        elseif savedVisualProps[obj] ~= nil then
          obj.Transparency = savedVisualProps[obj]
          savedVisualProps[obj] = nil
        end
      end)
    elseif HIDE_ENABLE_CLASSES[cls] then
      pcall(function()
        if hide then
          if savedVisualProps[obj] == nil then
            savedVisualProps[obj] = obj.Enabled
          end
          obj.Enabled = false
        elseif savedVisualProps[obj] ~= nil then
          obj.Enabled = savedVisualProps[obj]
          savedVisualProps[obj] = nil
        end
      end)
    end
  end

  local function setCharacterHiddenVisuals(ch, hide)
    if not ch then
      return
    end
    local okDesc, desc = pcall(ch.GetDescendants, ch)
    if okDesc and type(desc) == "table" then
      for _, d in ipairs(desc) do
        applyHiddenVisualToObj(d, hide)
      end
    end
  end

  debugUI.players = Atlas.UI.AddToggle("Hide Other Players", antilagSec, function(enabled)
    local function unhookOtherPlayer(plr, restoreVis)
      local key = hidePlayerConns[plr]
      if key then
        Atlas.ConnectionManager:Cancel(key)
        hidePlayerConns[plr] = nil
      end
      local dKey = hidePlayerDescConns[plr]
      if dKey then
        Atlas.ConnectionManager:Cancel(dKey)
        hidePlayerDescConns[plr] = nil
      end
      if restoreVis and plr and plr.Character then
        setCharacterHiddenVisuals(plr.Character, false)
      end
    end

    if not enabled then
      Atlas.ConnectionManager:Cancel("antilagplayers")
      Atlas.ConnectionManager:Cancel("antilagplayers_rem")
      for plr in pairs(hidePlayerConns) do
        unhookOtherPlayer(plr, true)
      end
      for _, plr in ipairs(Atlas.Services.Players:GetPlayers()) do
        if plr and plr ~= Atlas.Player.LocalPlayer and plr.Character then
          setCharacterHiddenVisuals(plr.Character, false)
        end
      end
      return
    end
    if Atlas.ConnectionManager:Get("antilagplayers") then
      return
    end
    local function attachCharHide(plr, ch)
      if not ch then
        return
      end
      local oldD = hidePlayerDescConns[plr]
      if oldD then
        Atlas.ConnectionManager:Cancel(oldD)
        hidePlayerDescConns[plr] = nil
      end
      -- Non-destructive hiding via LocalTransparencyModifier keeps HumanoidRootPart intact for Share Jelly Beans!
      setCharacterHiddenVisuals(ch, true)
      Atlas.State.SyncCounter = (Atlas.State.SyncCounter or 0) + 1
      local dKey = "hideplr_desc_" .. tostring(Atlas.State.SyncCounter)
      hidePlayerDescConns[plr] = dKey
      Atlas.ConnectionManager:Add(dKey, ch.DescendantAdded:Connect(function(desc)
        if antilagCfg.players then
          applyHiddenVisualToObj(desc, true)
        end
      end))
    end
    local function hookOtherPlayer(plr)
      if not plr or plr == Atlas.Player.LocalPlayer then
        return
      end
      unhookOtherPlayer(plr, false)
      if plr.Character then
        attachCharHide(plr, plr.Character)
      end
      Atlas.State.SyncCounter = (Atlas.State.SyncCounter or 0) + 1
      local cKey = "hideplr_" .. tostring(Atlas.State.SyncCounter)
      hidePlayerConns[plr] = cKey
      Atlas.ConnectionManager:Add(cKey, plr.CharacterAdded:Connect(function(ch)
        if antilagCfg.players and ch then
          attachCharHide(plr, ch)
        end
      end))
    end
    for _, plr in ipairs(Atlas.Services.Players:GetPlayers()) do
      hookOtherPlayer(plr)
    end
    Atlas.ConnectionManager:Add("antilagplayers", Atlas.Services.Players.PlayerAdded:Connect(hookOtherPlayer))
    if Atlas.Services.Players.PlayerRemoving then
      Atlas.ConnectionManager:Add("antilagplayers_rem", Atlas.Services.Players.PlayerRemoving:Connect(function(plr)
        unhookOtherPlayer(plr, false)
      end))
    end
  end, antilagCfg, "players")

  debugUI.bssui = Atlas.UI.AddToggle("Hide BSS UI", antilagSec, function(enabled)
    local pgui = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
    local sg = pgui and pgui:FindFirstChild("ScreenGui")
    if sg then
      sg.Enabled = not enabled
    end
  end, antilagCfg, "bssui")

  debugUI.main = Atlas.UI.AddToggle("Anti Lag", antilagSec, function(enabled)
    if enabled and not Atlas.ConnectionManager:Get("antilag") then
      pcall(function()
        settings().Rendering.QualityLevel = "Level01"
      end)
      if Atlas.ClientStatCache and Atlas.GameModules and Atlas.GameModules.ClientStatCache then
        local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okS and type(stats) == "table" then
          if type(stats.Settings) ~= "table" then
            stats.Settings = {}
          end
          stats.Settings.PollenPopUps = false
        end
      end
      if Atlas.Events and Atlas.Events.PlayerSettingsEvent then
        pcall(function() Atlas.Events.PlayerSettingsEvent:FireServer("PollenPopUps", false) end)
      end
      local terrain = workspace:FindFirstChildOfClass("Terrain") or workspace.Terrain
      if terrain then
        pcall(function()
          terrain.WaterWaveSize = 0
          terrain.WaterWaveSpeed = 0
          terrain.WaterReflectance = 0
          terrain.WaterTransparency = 0
        end)
      end
      local lighting = Atlas.Services and Atlas.Services.Lighting
      if lighting then
        local function applyLowLighting()
          if lighting.GlobalShadows ~= false then lighting.GlobalShadows = false end
          if lighting.FogEnd ~= math.huge then lighting.FogEnd = math.huge end
          if lighting.FogStart ~= math.huge then lighting.FogStart = math.huge end
          if lighting.Brightness ~= 0 then lighting.Brightness = 0 end
        end
        applyLowLighting()
        Atlas.ConnectionManager:Add("antilag", lighting.Changed:Connect(applyLowLighting))
      end
    elseif not enabled and Atlas.ConnectionManager:Get("antilag") then
      Atlas.ConnectionManager:Cancel("antilag")
    end
  end, antilagCfg, "main")

  -- === Sub-Tab 3 (Boost & Detected, Col 2): Detected Features ===
  local detectedSec = Atlas.UI.AddSection("Detected Features", bdCol1, bdCol2, {
    Icon = "shield_alert",
    Accent = T.Danger,
    Badge = "RISK",
    BadgeVariant = "danger",
    BadgeWidth = 50,
  })
  local riskCard = Instance.new("Frame")
  riskCard.Name = "RiskCallout"
  riskCard.LayoutOrder = 0
  riskCard.Size = UDim2.new(1, 0, 0, 34)
  riskCard.AutomaticSize = Enum.AutomaticSize.Y
  T.ApplyCardStyle(riskCard, {
    Bg = T.DangerSoft,
    Border = T.Danger,
    Radius = 7,
    Padding = 8,
    StrokeTransparency = 0.45,
  })
  local riskRow = Instance.new("Frame")
  riskRow.Name = "RiskRow"
  riskRow.BackgroundTransparency = 1
  riskRow.BorderSizePixel = 0
  riskRow.Size = UDim2.new(1, 0, 0, 16)
  riskRow.AutomaticSize = Enum.AutomaticSize.Y
  riskRow.Parent = riskCard
  if Icons and Icons.Create then
    Icons.Create(riskRow, "alert_triangle", 14, T.Danger, {
      Name = "AlertIcon",
      Position = UDim2.fromOffset(0, 1),
    })
  end
  local riskLbl = Instance.new("TextLabel")
  riskLbl.Name = "RiskText"
  riskLbl.BackgroundTransparency = 1
  T.ApplyFont(riskLbl, "Medium")
  riskLbl.Text = "High detection risk — use these features at your own risk."
  riskLbl.TextColor3 = T.Danger
  riskLbl.TextSize = 11
  riskLbl.TextWrapped = true
  riskLbl.TextXAlignment = Enum.TextXAlignment.Left
  riskLbl.TextYAlignment = Enum.TextYAlignment.Top
  riskLbl.Position = UDim2.fromOffset(20, 0)
  riskLbl.Size = UDim2.new(1, -20, 0, 16)
  riskLbl.AutomaticSize = Enum.AutomaticSize.Y
  riskLbl.Parent = riskRow
  riskCard.Parent = detectedSec.Box

  local function makeDetectedConfirm(title, getToggleRef, onDisable)
    local confirmTs = nil
    return function(enabled)
      if enabled then
        if confirmTs and (os.clock() - confirmTs) <= 4 then
          confirmTs = nil
          return
        end
        confirmTs = os.clock()
        Atlas.UI.Controls.ToggleSwitch(getToggleRef(), false, true)
        Atlas.UI.Notify(title, "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
        return
      end
      if onDisable then
        onDisable()
      end
    end
  end

  local fastShowerToggle, fastCoconutToggle, fastComboToggle, tpRareToggle
  fastShowerToggle = Atlas.UI.AddToggle("Fast Shower Tween", detectedSec, makeDetectedConfirm("Fast Shower Tween", function() return fastShowerToggle end), detectedCfg, "fastshower", { Danger = true })
  fastCoconutToggle = Atlas.UI.AddToggle("Fast Coconut Tween", detectedSec, makeDetectedConfirm("Fast Coconut Tween", function() return fastCoconutToggle end), detectedCfg, "fastcoconut", { Danger = true })
  fastComboToggle = Atlas.UI.AddToggle("Fast Combo Coconut Tween", detectedSec, makeDetectedConfirm("Fast Combo Coconut Tween", function() return fastComboToggle end), detectedCfg, "fastcombococonut", { Danger = true })
  tpRareToggle = Atlas.UI.AddToggle("Teleport To Rares", detectedSec, makeDetectedConfirm("Teleport To Rares", function() return tpRareToggle end, function()
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.rare = nil
    end
  end), detectedCfg, "tprare", { Danger = true })

  debugUI.fastshower = fastShowerToggle
  debugUI.fastcoconut = fastCoconutToggle
  debugUI.fastcombococonut = fastComboToggle
  debugUI.tprare = tpRareToggle

  local RARE_TOKENS = {
    Sticker = "Sticker",
    ["Gold Egg"] = "1471849394",
    ["Diamond Egg"] = "1471850677",
    ["Mythic Egg"] = "4520739302",
    ["Gifted Gold Egg"] = "1987255318",
    ["Gifted Diamond Egg"] = "1987257040",
    ["Gifted Mythic Egg"] = "6134473023",
    ["Star Egg"] = "2007771339",
    ["Gingerbread Bear"] = "6077173317",
    ["Tropical Drink"] = "3835877932",
    ["Marshmallow Bee"] = "3027672238",
    ["Super Smoothie"] = "5144657109",
    ["Purple Potion"] = "4935580111",
    ["Loaded Dice"] = "8055428094",
    ["Caustic Wax"] = "8277781666",
    ["Swirled Wax"] = "8277783113",
    Turpentine = "8310376128",
    Neonberry = "4483267595",
    ["Cloud Vial"] = "3030569073",
    ["Blue Extract"] = "2495936060",
    ["Red Extract"] = "2495935291",
    ["Star Treat"] = "2028603146",
    ["Star Jelly"] = "2319943273",
    ["Magic Bean"] = "2529092020",
    Enzymes = "2584584968",
    Glitter = "2542899798",
    Glue = "2504978518",
    Oil = "2545746569",
  }

  debugUI.rares = Atlas.UI.AddDropdown("Rares List", detectedSec, RARE_TOKENS, true, function(selected)
    local rares = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.rares
    if type(rares) ~= "table" then
      return
    end
    local tbl = type(selected) == "table" and selected or nil
    for rareName, assetId in pairs(RARE_TOKENS) do
      rares[assetId] = (tbl and tbl[rareName]) and true or nil
    end
  end, detectedCfg, "rares", { Multiple = true })

  -- === Sub-Tab 3 (Boost & Detected, Col 1): Boost Assist ===
  local boostSec = Atlas.UI.AddSection("Boost Assist", bdCol1, nil, { Icon = "sparkles" })
  debugUI.enabled = Atlas.UI.AddToggle("Enable Boost Assist", boostSec, function(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("boostassist") then
        return
      end
      Atlas.ThreadManager:Add("boostassist", function()
        local afCfg = Atlas.Config.autofarm
        local assistTaskStub = { name = "boostassist", priority = 100 }
        local comboTask, showerTask = nil, nil
        for _, fbTask in ipairs((Atlas.TaskManager and Atlas.TaskManager.fallback) or {}) do
          if fbTask.name == "combococonut" then
            comboTask = fbTask
          elseif fbTask.name == "showers" then
            showerTask = fbTask
          end
        end
        while Atlas.State and Atlas.State.SyncCounter ~= nil and Atlas.Services.RunService.Heartbeat:Wait() do
          if not Atlas.State.IsRunning or (afCfg and afCfg.enabled) then
            continue
          end
          if Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive() and Atlas.Player.HRP then
            Atlas.State.CurrentFieldPos = Atlas.Player.HRP.Position
            Atlas.State.CurrentField = Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
            if Atlas.State.CurrentField then
              local tasks = {}
              if assistCfg.combococonuts and comboTask then
                table.insert(tasks, comboTask)
              end
              if assistCfg.showers and showerTask then
                table.insert(tasks, showerTask)
              end
              if #tasks == 0 then
                Atlas.UI.Controls.ToggleSwitch(debugUI.enabled, false)
                return
              end
              for _, item in ipairs(tasks) do
                if not Atlas.Config or not Atlas.TaskManager or not Atlas.TaskManager.context then
                  return
                end
                Atlas.TaskManager.task1 = assistTaskStub
                Atlas.TaskManager.task2 = assistTaskStub
                Atlas.TaskManager.context.cancelled = nil
                Atlas.TaskManager.context.cancelled2 = nil
                local okRun, resRun = pcall(item.fn, Atlas.TaskManager.context, true)
                if Atlas.TaskManager then
                  if Atlas.TaskManager.task1 == assistTaskStub then
                    Atlas.TaskManager.task1 = nil
                  end
                  if Atlas.TaskManager.task2 == assistTaskStub then
                    Atlas.TaskManager.task2 = nil
                  end
                end
                if okRun and resRun then
                  break
                end
              end
            end
          else
            if Atlas.Player and Atlas.Player.WaitForAliveCharacter then
              Atlas.Player.WaitForAliveCharacter(15)
            end
            task.wait(0.25)
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("boostassist")
    if Atlas.TaskManager then
      if Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "boostassist" then
        Atlas.TaskManager.task1 = nil
      end
      if Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name == "boostassist" then
        Atlas.TaskManager.task2 = nil
      end
    end
  end, assistCfg, "enabled")

  debugUI.combococonuts = Atlas.UI.AddToggle("Farm Combo Coconuts", boostSec, nil, assistCfg, "combococonuts")
  debugUI.showers = Atlas.UI.AddToggle("Farm Showers", boostSec, nil, assistCfg, "showers")

  -- === Sub-Tab 1 (Diagnostics & Cloud, Col 2): Flight Recorder & Cloud Logs ===
  if Atlas.Telemetry then
    local telSec = Atlas.UI.AddSection("Flight Recorder & Cloud Logs", diagCol1, diagCol2, { Icon = "radio", Badge = "CLOUD", BadgeVariant = "info", BadgeWidth = 58 })
    local telCfg = Atlas.Telemetry.GetConfig and Atlas.Telemetry.GetConfig() or {}
    local telStatusLbl = Atlas.UI.AddLabel("Flight Recorder initializing...", telSec, true, { Muted = true, Size = 12 })

    local function refreshTelStatus(extraNote)
      if not (telStatusLbl and Atlas.Telemetry and type(Atlas.Telemetry.GetStatus) == "function") then
        return
      end
      local st = Atlas.Telemetry.GetStatus()
      local sinkTxt = tostring(st.activeSink or "Local Only")
      local lastTxt = (st.lastUploadOk == true and "Last: OK")
        or (st.lastUploadErr and ("Last: " .. tostring(st.lastUploadErr)) or "Last: idle")
      local line = string.format(
        "Session: %s | Events: %d | Chunks: %d (pending %d)\nSink: %s | %s",
        tostring(st.sessionId),
        tonumber(st.totalEvents) or 0,
        tonumber(st.uploadedChunks) or 0,
        tonumber(st.pendingRemote) or 0,
        sinkTxt,
        lastTxt
      )
      if extraNote and extraNote ~= "" then
        line = line .. "\n" .. tostring(extraNote)
      end
      pcall(function() telStatusLbl.Text = line end)
    end

    local telEnabledToggle = Atlas.UI.AddToggle("Local Flight Recorder (.jsonl)", telSec, function(enabled)
      Atlas.Telemetry.SaveConfig({ enabled = enabled == true })
      refreshTelStatus()
    end, nil, nil, { Tooltip = "Writes structured NDJSON diagnostics to atlas1/telemetry/" })
    if telEnabledToggle and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, telEnabledToggle, telCfg.enabled ~= false, true)
    end

    local telWorkerToggle = Atlas.UI.AddToggle("Auto Cloud Upload (Zero-Config)", telSec, function(enabled)
      Atlas.Telemetry.SaveConfig({ workerEnabled = enabled == true })
      refreshTelStatus()
    end, nil, nil, { Tooltip = "Automatically sends anonymized diagnostic logs to your private Cloudflare KV Worker.\nWorks on phone with zero PAT or setup." })
    if telWorkerToggle and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, telWorkerToggle, telCfg.workerEnabled ~= false, true)
    end

    local telGhToggle = Atlas.UI.AddToggle("Upload to Private GitHub Repo (Optional PAT)", telSec, function(enabled)
      Atlas.Telemetry.SaveConfig({ githubEnabled = enabled == true })
      refreshTelStatus()
    end, nil, nil, { Tooltip = "Uploads immutable JSONL chunks to your private bss-logs repo.\nSettings are stored locally in atlas1/telemetry_github.json (never in presets)." })
    if telGhToggle and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, telGhToggle, telCfg.githubEnabled == true, true)
    end

    local telAnonToggle = Atlas.UI.AddToggle("Anonymize Player Name", telSec, function(enabled)
      Atlas.Telemetry.SaveConfig({ anonymizeUser = enabled == true })
      refreshTelStatus()
    end, nil, nil, { Tooltip = "Replaces your Roblox username with <PLAYER> and hashes UserId in logs." })
    if telAnonToggle and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
      pcall(Atlas.UI.Controls.ToggleSwitch, telAnonToggle, telCfg.anonymizeUser ~= false, true)
    end

    local repoBox = Atlas.UI.AddTextBox("owner/repo (e.g. eqwfqwfqwfqwf/bss-logs)", 0, telSec, function(raw)
      local s = type(raw) == "string" and (string.match(raw, "^%s*(.-)%s*$") or "") or ""
      local ow, rp = string.match(s, "^([%w%-%._]+)/([%w%-%._]+)$")
      if ow and rp then
        Atlas.Telemetry.SaveConfig({ owner = ow, repo = rp })
        refreshTelStatus("Saved repo: " .. ow .. "/" .. rp)
      elseif s ~= "" then
        refreshTelStatus("Invalid repo format; expected owner/repo")
      end
    end, nil, nil, { Caption = "REPO" })
    if repoBox and repoBox.Instance and type(telCfg.owner) == "string" and type(telCfg.repo) == "string" and telCfg.owner ~= "" and telCfg.repo ~= "" then
      pcall(function() repoBox.Instance.Text = telCfg.owner .. "/" .. telCfg.repo end)
    end

    local patBox = Atlas.UI.AddTextBox("Fine-Grained PAT (scoped ONLY to bss-logs)", 0, telSec, function(raw)
      local s = type(raw) == "string" and (string.match(raw, "^%s*(.-)%s*$") or "") or ""
      if s == "" or string.sub(s, 1, 7) == "<saved:" then
        return
      end
      Atlas.Telemetry.SaveConfig({ token = s })
      if patBox and patBox.Instance then
        pcall(function() patBox.Instance.Text = "<saved: " .. string.sub(s, 1, 6) .. "...>" end)
      end
      refreshTelStatus("PAT saved locally to atlas1/telemetry_github.json")
    end, nil, nil, { Caption = "PAT" })
    if patBox and patBox.Instance and type(telCfg.token) == "string" and #telCfg.token > 0 then
      pcall(function() patBox.Instance.Text = "<saved: " .. string.sub(telCfg.token, 1, 6) .. "...>" end)
    end

    Atlas.UI.AddButton("Mark Bug Moment (Snapshot + Upload)", telSec, function()
      Atlas.Telemetry.MarkBugMoment("Manual Debug UI marker")
      refreshTelStatus("Marked bug moment & queued upload!")
      if Atlas.UI and Atlas.UI.Notify then
        Atlas.UI.Notify("Flight Recorder", "Bug moment marked with full state snapshot.")
      end
    end, { Variant = "primary" })

    Atlas.UI.AddButton("Upload Logs Now", telSec, function()
      refreshTelStatus("Uploading...")
      task.spawn(function()
        local okU, errU = Atlas.Telemetry.FlushNow("manual_ui")
        refreshTelStatus(okU and "Upload complete!" or ("Upload error: " .. tostring(errU)))
      end)
    end)

    Atlas.UI.AddButton("Test Cloud / GitHub Connection", telSec, function()
      refreshTelStatus("Testing connection...")
      task.spawn(function()
        local okT, msgT = Atlas.Telemetry.TestConnection()
        refreshTelStatus(tostring(msgT))
        if Atlas.UI and Atlas.UI.Notify then
          Atlas.UI.Notify("Telemetry", tostring(msgT))
        end
      end)
    end)

    refreshTelStatus()
    if Atlas.ThreadManager and Atlas.ThreadManager.Add then
      Atlas.ThreadManager:Add("telemetry_ui_status", function()
        while Atlas.State and Atlas.State.SyncCounter ~= nil do
          task.wait(10)
          refreshTelStatus()
        end
      end)
    end
  end

  _G.loading = nil
end
