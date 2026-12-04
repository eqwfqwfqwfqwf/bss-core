-- ============================================================================
-- Atlas BSS :: ui/tabs/debug.lua
-- UI Tab 10: Debug, Auto Rejoin & Detected Features
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv, _prepGenIter = _RT._toU32, _RT._openUpv, _RT._closeUpv, _RT._prepGenIter
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end

  local tab, tabBtn, v14, section, v18, onFarmMultipleFields, autofarmCfg, antilagCfg, detectedCfg, v31, onRaresList, assistCfg
  local debugUI
  debugUI = {}
  Atlas.UI.Elements.debug = debugUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("Debug", _toU32(0 --[[vm_key_m]] + 3288245511), "rbxassetid://10709782845", true)
  autofarmCfg = Atlas.Config.autofarm
  _R[19] = Atlas.Config.misc
  assistCfg = Atlas.Config.assist
  antilagCfg = Atlas.Config.antilag
  detectedCfg = Atlas.Config.detected

  -- Section: Debug
  _R[7] = Atlas.UI.AddSection("Debug", tab)
  _R[8] = Atlas.UI.Elements.farming
  do
    local anonApplied = false
    v18 = function(p1)
      local myHive = Atlas.Player and Atlas.Player.Hive
      local disp = myHive and myHive:FindFirstChild("Display")
      local gui = disp and disp:FindFirstChild("Gui")
      local frm = gui and gui:FindFirstChild("Frame")
      local ownerLbl = frm and frm:FindFirstChild("OwnerName")
      local curText = ownerLbl and tostring(ownerLbl.Text or "") or ""
      local isCurrentlyAnon = anonApplied or (string.sub(curText, 1, 5) == "Atlas")
      local honeycombs = workspace:FindFirstChild("Honeycombs")
      local platforms = workspace:FindFirstChild("HivePlatforms")
      if p1 then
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
    end
  end
  debugUI.anonymous = Atlas.UI.AddToggle("Anonymous Mode", _R[7], v18, _R[19], "anonymous", { Tooltip = "This hides names at hives and\nalerts (client side)" })
  onFarmMultipleFields = (function(_c1_1)
    return function(p1)
      if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" then
        if Atlas.TaskManager.context then
          Atlas.TaskManager.context.cancelled = true
        end
      end
      if not (_c1_1 and _c1_1.field1 and _c1_1.field2 and _c1_1.field3 and _c1_1.fieldinterval) then
        return
      end
      local isVisible = _c1_1.field2.Instance.Visible
      local field1Name = tostring((Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or "")
      if p1 then
        if isVisible then
          return
        end
        _c1_1.field1.Button.Text = "   Field 1: " .. field1Name
        _c1_1.field1.Text = "Field 1"
        _c1_1.field2.Instance.Visible = true
        _c1_1.field3.Instance.Visible = true
        _c1_1.fieldinterval.Instance.Visible = true
        Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
      elseif isVisible then
        _c1_1.field1.Button.Text = "   Field: " .. field1Name
        _c1_1.field1.Text = "Field"
        _c1_1.field2.Instance.Visible = false
        _c1_1.field3.Instance.Visible = false
        _c1_1.fieldinterval.Instance.Visible = false
        Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
      end
    end
  end)(_R[8])
  debugUI.multiplefields = Atlas.UI.AddToggle("Farm Multiple Fields", _R[7], onFarmMultipleFields, autofarmCfg, "multiplefields")
  v18 = function(p1)
    local btn = Atlas.UI.ScreenGui and Atlas.UI.ScreenGui:FindFirstChild("ImageButton")
    if btn then
      btn.Visible = (p1 == true)
    end
  end
  debugUI.mobiletoggle = Atlas.UI.AddToggle("Mobile Toggle Button", _R[7], v18, _R[19], "mobiletoggle")
  v18 = function(p1)
    if Atlas.UI.Console and Atlas.UI.Console.main then
      Atlas.UI.Console.main.Visible = (p1 == true)
    end
  end
  debugUI.console = Atlas.UI.AddToggle("Show Atlas Console", _R[7], v18, _R[19], "console")
  _R[9] = nil
  v18 = (function(_u1_1, _c1_2)
    return function(p1)
      if p1 then
        local ts = _u1_1[1][_u1_1[2]]
        if not (ts and (os.clock() - ts) <= 5) then
          _u1_1[1][_u1_1[2]] = os.clock()
          Atlas.UI.Controls.ToggleSwitch(_c1_2.autorejoin, false, true)
          Atlas.UI.Notify("Auto Rejoin", "If you join a vip from a link you will rejoin a\npublic server.\nAre you sure you want to enable it?")
          return
        end
        _u1_1[1][_u1_1[2]] = nil
      end
    end
  end)(_openUpv(_uv, _R, 9), debugUI)
  debugUI.autorejoin = Atlas.UI.AddToggle("Auto Rejoin", _R[7], v18, _R[19], "autorejoin")
  Atlas.UI.Controls.ToggleFolder(_R[7], true)
  _closeUpv(_uv, _R, 9)

  -- Section: Anti Lag
  section = Atlas.UI.AddSection("Anti Lag", tab, v14)
  debugUI.tokens = Atlas.UI.AddToggle("Hide Tokens", section, nil, antilagCfg, "tokens")
  debugUI.honeytokens = Atlas.UI.AddToggle("Only Hide Honey Tokens", section, nil, antilagCfg, "honeytokens", { Icon = "rbxassetid://10709812485" })
  debugUI.particles = Atlas.UI.AddToggle("Hide Particles", section, nil, antilagCfg, "particles")
  debugUI.particlesbl = Atlas.UI.AddDropdown("Hidden Particles", section, {
    "Precise Targets",
    "Combo Coconuts",
    "Coconuts",
    "Bubbles",
    "Showers",
    "Star Saw",
  }, nil, nil, antilagCfg, "particlesbl", { Multiple = true, Blacklist = true, Width = 250 })
  debugUI.dupedtokens = Atlas.UI.AddToggle("Hide Duped Tokens", section, Atlas.ConnectionManager.duped, antilagCfg, "dupedtokens")
  debugUI.blooms = Atlas.UI.AddToggle("Hide Blooms", section, Atlas.ConnectionManager.blooms, antilagCfg, "blooms")
  debugUI.marks = Atlas.UI.AddToggle("Hide Marks", section, Atlas.ConnectionManager.marks, antilagCfg, "marks")
  _R[16] = function(p1)
    if Atlas.ConnectionManager and Atlas.ConnectionManager.rbcmobs then
      Atlas.ConnectionManager.rbcmobs(p1)
    end
    if not p1 then
      Atlas.ConnectionManager:Cancel("bees")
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
        if child and child.Parent then
          pcall(function() child:Destroy() end)
        end
      end))
    end
    pcall(function()
      local mod = require(Atlas.Services.ReplicatedStorage.LocalAnimation.LocalBees)
      if type(mod) == "table" and type(mod.UpdateAppearance) == "function" and not isfunctionhooked(mod.UpdateAppearance) then
        hookfunction(mod.UpdateAppearance, function() end)
      end
    end)
  end
  debugUI.bees = Atlas.UI.AddToggle("Hide Bees", section, _R[16], antilagCfg, "bees")
  _R[16] = function(p1)
    if p1 then
      local flowers = workspace:FindFirstChild("Flowers")
      if flowers then
        flowers:Destroy()
      end
      pcall(function()
        local mod = require(Atlas.Services.ReplicatedStorage.LocalFlowerTools)
        if type(mod) == "table" and type(mod.UpdateFieldBoostParticles) == "function" and not isfunctionhooked(mod.UpdateFieldBoostParticles) then
          hookfunction(mod.UpdateFieldBoostParticles, function() end)
        end
      end)
    end
  end
  debugUI.flowers = Atlas.UI.AddToggle("Hide Flowers", section, _R[16], antilagCfg, "flowers")
  _R[16] = function(p1)
    if p1 then
      local balloons = workspace:FindFirstChild("Balloons")
      local fieldBalloons = balloons and balloons:FindFirstChild("FieldBalloons")
      if fieldBalloons then
        fieldBalloons:Destroy()
      end
    end
  end
  debugUI.balloons = Atlas.UI.AddToggle("Destroy Balloons", section, _R[16], antilagCfg, "balloons")
  do
    local PART_CLASSES = {
      BasePart = true,
      Part = true,
      WedgePart = true,
      TrussPart = true,
      UnionOperation = true,
      SpawnLocation = true,
    }
    _R[16] = function(p1)
      if p1 then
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
      antilagCfg.textures = p1
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
    end
  end
  debugUI.textures = Atlas.UI.AddToggle("Destroy Textures", section, _R[16])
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
    _R[16] = function(p1)
      if not p1 then
        return
      end
      if type(getconnections) == "function" and Atlas.Events and Atlas.Events.LocalAmuletEvent then
        local okConn, conns = pcall(getconnections, Atlas.Events.LocalAmuletEvent.OnClientEvent)
        local fn = okConn and type(conns) == "table" and conns[1] and conns[1].Function or nil
        if type(fn) == "function" and not isfunctionhooked(fn) then
          pcall(hookfunction, fn, function() end)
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
      if type(removelinks) == "table" and Atlas.Data and Atlas.Data.NavPositions and Atlas.Data.NavNodes then
        for _, nodeName in ipairs(removelinks) do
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
    end
  end
  debugUI.decorations = Atlas.UI.AddToggle("Destroy Decorations", section, _R[16], antilagCfg, "decorations")
  _R[7] = nil
  _R[16] = (function(_u1_1)
    return function(p1)
      pcall(function()
        Atlas.Services.RunService:Set3dRenderingEnabled(not p1)
      end)
      if p1 and not _u1_1[1][_u1_1[2]] then
        local cover = Instance.new("Frame")
        cover.Size = UDim2.new(1, 0, 1, 0)
        cover.BackgroundColor3 = Color3.new(0, 0, 0)
        cover.BorderSizePixel = 0
        cover.ZIndex = 0
        cover.Parent = Atlas.UI.ScreenGui
        _u1_1[1][_u1_1[2]] = cover
      elseif not p1 and _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]]:Destroy()
        _u1_1[1][_u1_1[2]] = nil
      end
    end
  end)(_openUpv(_uv, _R, 7))
  debugUI.rendering = Atlas.UI.AddToggle("Disable 3D Rendering", section, _R[16], antilagCfg, "norender")
  local _hidePlayerConns = {}
  _R[16] = function(p1)
    if not p1 then
      Atlas.ConnectionManager:Cancel("antilagplayers")
      Atlas.ConnectionManager:Cancel("antilagplayers_rem")
      for plr, key in pairs(_hidePlayerConns) do
        Atlas.ConnectionManager:Cancel(key)
        _hidePlayerConns[plr] = nil
      end
      return
    end
    if Atlas.ConnectionManager:Get("antilagplayers") then
      return
    end
    local function unhookOtherPlayer(plr)
      local key = _hidePlayerConns[plr]
      if key then
        Atlas.ConnectionManager:Cancel(key)
        _hidePlayerConns[plr] = nil
      end
    end
    local function hookOtherPlayer(plr)
      if not plr or plr == Atlas.Player.LocalPlayer then
        return
      end
      unhookOtherPlayer(plr)
      if plr.Character then
        pcall(function() plr.Character:Destroy() end)
      end
      Atlas.State.SyncCounter = (Atlas.State.SyncCounter or 0) + 1
      local cKey = "hideplr_" .. tostring(Atlas.State.SyncCounter)
      _hidePlayerConns[plr] = cKey
      Atlas.ConnectionManager:Add(cKey, plr.CharacterAdded:Connect(function(ch)
        if ch then
          pcall(function() ch:Destroy() end)
        end
      end))
    end
    for _, item in ipairs(Atlas.Services.Players:GetPlayers()) do
      hookOtherPlayer(item)
    end
    Atlas.ConnectionManager:Add("antilagplayers", Atlas.Services.Players.PlayerAdded:Connect(hookOtherPlayer))
    if Atlas.Services.Players.PlayerRemoving then
      Atlas.ConnectionManager:Add("antilagplayers_rem", Atlas.Services.Players.PlayerRemoving:Connect(unhookOtherPlayer))
    end
  end
  debugUI.players = Atlas.UI.AddToggle("Hide Other Players", section, _R[16], antilagCfg, "players")
  _R[16] = function(p1)
    local pgui = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
    local sg = pgui and pgui:FindFirstChild("ScreenGui")
    if sg then
      sg.Enabled = not p1
    end
  end
  debugUI.bssui = Atlas.UI.AddToggle("Hide BSS UI", section, _R[16], antilagCfg, "bssui")
  _R[16] = function(p1)
    if p1 and not Atlas.ConnectionManager:Get("antilag") then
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
    elseif not p1 and Atlas.ConnectionManager:Get("antilag") then
      Atlas.ConnectionManager:Cancel("antilag")
    end
  end
  debugUI.main = Atlas.UI.AddToggle("Anti Lag", section, _R[16], antilagCfg, "main")
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end
  _closeUpv(_uv, _R, 7)

  -- Section: Detected Features
  _R[7] = Atlas.UI.AddSection("Detected Features", tab)
  Atlas.UI.AddLabel("Use this at your own risk", _R[7])
  _R[21] = nil
  local function makeDetectedConfirm(title, getToggleRef, onDisable)
    local confirmTs = nil
    return function(p1)
      if p1 then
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
  _R[8] = nil
  _R[8] = Atlas.UI.AddToggle("Fast Shower Tween", _R[7], makeDetectedConfirm("Fast Shower Tween", function() return _R[8] end), detectedCfg, "fastshower")
  _R[9] = nil
  _R[9] = Atlas.UI.AddToggle("Fast Coconut Tween", _R[7], makeDetectedConfirm("Fast Coconut Tween", function() return _R[9] end), detectedCfg, "fastcoconut")
  _R[19] = nil
  _R[19] = Atlas.UI.AddToggle("Fast Combo Coconut Tween", _R[7], makeDetectedConfirm("Fast Combo Coconut Tween", function() return _R[19] end), detectedCfg, "fastcombococonut")
  _R[20] = nil
  _R[20] = Atlas.UI.AddToggle("Teleport To Rares", _R[7], makeDetectedConfirm("Teleport To Rares", function() return _R[20] end, function()
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.rare = nil
    end
  end), detectedCfg, "tprare")
  debugUI.fastshower = _R[8]
  debugUI.fastcoconut = _R[9]
  debugUI.fastcombococonut = _R[19]
  debugUI.tprare = _R[20]
  v31 = {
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
  onRaresList = (function(_c1_1)
    return function(p1)
      local rares = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.rares
      if type(rares) ~= "table" then
        return
      end
      local tbl = type(p1) == "table" and p1 or nil
      for k, v in pairs(_c1_1) do
        rares[v] = (tbl and tbl[k]) and true or nil
      end
    end
  end)(v31)
  debugUI.rares = Atlas.UI.AddDropdown("Rares List", _R[7], v31, true, onRaresList, detectedCfg, "rares", { Multiple = true })

  -- Section: Boost Assist
  _R[7] = Atlas.UI.AddSection("Boost Assist", tab)
  section = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 then
        if Atlas.ThreadManager:Get("boostassist") then
          return
        end
        Atlas.ThreadManager:Add("boostassist", function()
          local v11 = Atlas.Config.autofarm
          local v13 = { name = "boostassist", priority = 100 }
          local v15, v16 = nil, nil
          for _, v in ipairs((Atlas.TaskManager and Atlas.TaskManager.fallback) or {}) do
            if v.name == "combococonut" then
              v15 = v
            elseif v.name == "showers" then
              v16 = v
            end
          end
          while Atlas.State and Atlas.State.SyncCounter ~= nil and Atlas.Services.RunService.Heartbeat:Wait() do
            if not Atlas.State.IsRunning or (v11 and v11.enabled) then
              continue
            end
            if Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive() and Atlas.Player.HRP then
              Atlas.State.CurrentFieldPos = Atlas.Player.HRP.Position
              Atlas.State.CurrentField = Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
              if Atlas.State.CurrentField then
                local tasks = {}
                if _c1_1.combococonuts and v15 then
                  table.insert(tasks, v15)
                end
                if _c1_1.showers and v16 then
                  table.insert(tasks, v16)
                end
                if #tasks == 0 then
                  Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, false)
                  return
                end
                for _, item in ipairs(tasks) do
                  if not Atlas.Config then
                    return
                  end
                  Atlas.TaskManager.task1 = v13
                  Atlas.TaskManager.task2 = v13
                  Atlas.TaskManager.context.cancelled = nil
                  Atlas.TaskManager.context.cancelled2 = nil
                  if item.fn and item.fn(Atlas.TaskManager.context, true) then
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
    end
  end)(assistCfg, debugUI)
  debugUI.enabled = Atlas.UI.AddToggle("Enabled", _R[7], section, assistCfg, "enabled")
  debugUI.combococonuts = Atlas.UI.AddToggle("Farm Combo Coconuts", _R[7], nil, assistCfg, "combococonuts")
  _R[16] = assistCfg
  debugUI.showers = Atlas.UI.AddToggle("Farm Showers", _R[7], nil, _R[16], "showers")
  _closeUpv(_uv, _R, 89)
  _closeUpv(_uv, _R, 76)
  _closeUpv(_uv, _R, 77)
  _closeUpv(_uv, _R, 78)
  _closeUpv(_uv, _R, 79)
  _G.loading = nil
  _R[6] = built
  return
end
