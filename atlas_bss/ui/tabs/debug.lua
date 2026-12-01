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
  v18 = (function(_c1_1)
    return function(p1)
      local v1, item, v4, v5, i, v8, v9, i2, item2, circle
      if _c1_1 then
        v8 = _c1_1.Display.Gui.Frame.OwnerName.Text
        if p1 then
          if v8 ~= "Atlas" then
            v5 = table.pack(workspace.Honeycombs:GetChildren())
            for v1, item in ipairs(table.unpack(v5, 1, v5.n)) do
              v9 = item.Display.Gui.Frame.OwnerName
              v4 = table.pack(string.sub(item.Name, 5))
              v9.Text = "Atlas" .. 7 - tonumber(table.unpack(v4, 1, v4.n))
            end
            v1 = table.pack(workspace.HivePlatforms:GetChildren())
            for v4, v5 in ipairs(table.unpack(v1, 1, v1.n)) do
              circle = v5:FindFirstChild("Circle")
              if circle then
                v9 = circle.SurfaceGui.TextLabel
                v1 = table.pack(string.sub(v5.Hive.Value.Name, 5))
                v9.Text = "Atlas" .. 7 - tonumber(table.unpack(v1, 1, v1.n))
              end
            end
            return
          elseif p1 then
            return
          end
        end
        if v8 ~= "Atlas" then
          return
        else
          v1 = table.pack(workspace.Honeycombs:GetChildren())
          for i, v8 in ipairs(table.unpack(v1, 1, v1.n)) do
            v1 = v8.Owner.Value
            item = v8.Display.Gui.Frame.OwnerName
            if v1 then
              v1 = v1.Name
              if not v1 then
                v1 = ""
              end
            else
              v1 = ""
            end
            item.Text = v1
          end
          v1 = table.pack(workspace.HivePlatforms:GetChildren())
          for i2, item2 in ipairs(table.unpack(v1, 1, v1.n)) do
            circle = item2:FindFirstChild("Circle")
            v1 = item2.PlayerRef.Value
            if circle then
              item = circle.SurfaceGui.TextLabel
              if v1 then
                v1 = v1.Name
                if not v1 then
                  v1 = ""
                end
              else
                v1 = ""
              end
              item.Text = v1
            end
          end
          return
        end
      else
        return
      end
    end
  end)(Atlas.Player.Hive)
  debugUI.anonymous = Atlas.UI.AddToggle("Anonymous Mode", _R[7], v18, _R[19], "anonymous", { Tooltip = "This hides names at hives and\nalerts (client side)" })
  onFarmMultipleFields = (function(_c1_1)
    return function(p1)
      if Atlas.TaskManager.task1 then
        if Atlas.TaskManager.task1.name ~= "setfield" then
          if p1 then
            if _c1_1.field2.Instance.Visible then
              if p1 then
                return
              end
            else
              _c1_1.field1.Button.Text = "   Field 1: " .. Atlas.Config.autofarm.field1
              _c1_1.field1.Text = "Field 1"
              _c1_1.field2.Instance.Visible = true
              _c1_1.field3.Instance.Visible = true
              _c1_1.fieldinterval.Instance.Visible = true
              Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
              return
            end
          end
          if _c1_1.field2.Instance.Visible then
            _c1_1.field1.Button.Text = "   Field: " .. Atlas.Config.autofarm.field1
            _c1_1.field1.Text = "Field"
            _c1_1.field2.Instance.Visible = false
            _c1_1.field3.Instance.Visible = false
            _c1_1.fieldinterval.Instance.Visible = false
            Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
            return
          else
            return
          end
        else
          Atlas.TaskManager.context.cancelled = true
          if p1 then
            if _c1_1.field2.Instance.Visible then
              if p1 then
                return
              end
            else
              _c1_1.field1.Button.Text = "   Field 1: " .. Atlas.Config.autofarm.field1
              _c1_1.field1.Text = "Field 1"
              _c1_1.field2.Instance.Visible = true
              _c1_1.field3.Instance.Visible = true
              _c1_1.fieldinterval.Instance.Visible = true
              Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
              return
            end
          end
          if _c1_1.field2.Instance.Visible then
            _c1_1.field1.Button.Text = "   Field: " .. Atlas.Config.autofarm.field1
            _c1_1.field1.Text = "Field"
            _c1_1.field2.Instance.Visible = false
            _c1_1.field3.Instance.Visible = false
            _c1_1.fieldinterval.Instance.Visible = false
            Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
            return
          else
            return
          end
        end
      else
        if p1 then
          if _c1_1.field2.Instance.Visible then
            if p1 then
              return
            end
          else
            _c1_1.field1.Button.Text = "   Field 1: " .. Atlas.Config.autofarm.field1
            _c1_1.field1.Text = "Field 1"
            _c1_1.field2.Instance.Visible = true
            _c1_1.field3.Instance.Visible = true
            _c1_1.fieldinterval.Instance.Visible = true
            Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
            return
          end
        end
        if _c1_1.field2.Instance.Visible then
          _c1_1.field1.Button.Text = "   Field: " .. Atlas.Config.autofarm.field1
          _c1_1.field1.Text = "Field"
          _c1_1.field2.Instance.Visible = false
          _c1_1.field3.Instance.Visible = false
          _c1_1.fieldinterval.Instance.Visible = false
          Atlas.UI.Controls.RefreshFolder(_c1_1.farmingfolder)
          return
        else
          return
        end
      end
    end
  end)(_R[8])
  debugUI.multiplefields = Atlas.UI.AddToggle("Farm Multiple Fields", _R[7], onFarmMultipleFields, autofarmCfg, "multiplefields")
  v18 = function(p1)
    Atlas.UI.ScreenGui.ImageButton.Visible = p1
    return
  end
  debugUI.mobiletoggle = Atlas.UI.AddToggle("Mobile Toggle Button", _R[7], v18, _R[19], "mobiletoggle")
  v18 = function(p1)
    Atlas.UI.Console.main.Visible = p1
    return
  end
  debugUI.console = Atlas.UI.AddToggle("Show Atlas Console", _R[7], v18, _R[19], "console")
  _R[9] = nil
  v18 = (function(_u1_1, _c1_2)
    return function(p1)
      if p1 and not (_u1_1[1][_u1_1[2]] and not (5 < os.clock() - _u1_1[1][_u1_1[2]])) then
        _u1_1[1][_u1_1[2]] = os.clock()
        Atlas.UI.Controls.ToggleSwitch(_c1_2.autorejoin, false, true)
        Atlas.UI.Notify("Auto Rejoin", "If you join a vip from a link you will rejoin a\npublic server.\nAre you sure you want to enable it?")
        return
      else
        return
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
    local v1, v4
    Atlas.ConnectionManager.rbcmobs(p1)
    if p1 and not Atlas.ConnectionManager:Get("bees") then
      workspace.Bees:ClearAllChildren()
      p1 = function(D)
        local S = D
        Atlas.Services.RunService.Heartbeat:Wait()
        S:Destroy()
      end
      Atlas.ConnectionManager:Add("bees", workspace.Bees.ChildAdded:Connect(p1))
      v1 = require(Atlas.Services.ReplicatedStorage.LocalAnimation.LocalBees).UpdateAppearance
      if not isfunctionhooked(v1) then
        v4 = function() end
        hookfunction(v1, v4)
        return
      end
    end
    return
  end
  debugUI.bees = Atlas.UI.AddToggle("Hide Bees", section, _R[16], antilagCfg, "bees")
  _R[16] = function(p1)
    local v5, flowers, v8
    if p1 then
      flowers = workspace:FindFirstChild("Flowers")
      if flowers then
        flowers:Destroy()
      end
      v5 = require(Atlas.Services.ReplicatedStorage.LocalFlowerTools).UpdateFieldBoostParticles
      if not isfunctionhooked(v5) then
        v8 = function() end
        hookfunction(v5, v8)
        return
      end
    end
    return
  end
  debugUI.flowers = Atlas.UI.AddToggle("Hide Flowers", section, _R[16], antilagCfg, "flowers")
  _R[16] = function(p1)
    local fieldBalloons
    if p1 then
      fieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
      if fieldBalloons then
        fieldBalloons:Destroy()
        return
      end
    end
    return
  end
  debugUI.balloons = Atlas.UI.AddToggle("Destroy Balloons", section, _R[16], antilagCfg, "balloons")
  _R[16] = (function(_c1_1, _c1_2)
    return function(p1)
      local i, item, v5, packed, collectibles, v12, v13, v19, v24, v28, v32
      local _forStack = {}
      local _pc = 5
      while _pc do
        if _pc <= 73 then
          if _pc <= 39 then
            if _pc <= 13 then
              if _pc <= 5 then
                if _pc <= 2 then
                  if _pc <= 1 then
                    if v13 then
                      _pc = 73
                    else
                      _pc = 65
                    end
                  else
                    item.Material = Enum.Material.Plastic
                    item.Reflectance = 0
                    _pc = 52
                  end
                else
                  if p1 then
                    _pc = 69
                  else
                    _pc = 34
                  end
                end
              else
                if _pc <= 7 then
                  v13 = v12 == "Texture"
                  _pc = 99
                else
                  if item.CollisionGroup ~= "BoostBallBarrier" then
                    _pc = 2
                  else
                    _pc = 39
                  end
                end
              end
            else
              if _pc <= 31 then
                if _pc <= 16 then
                  v13 = v12 == "Decal"
                  if v13 then
                    _pc = 76
                  else
                    _pc = 7
                  end
                else
                  table.remove(_forStack)
                  _c1_1.textures = p1
                  Atlas.Utils.SaveConfig()
                  return
                end
              else
                if _pc <= 34 then
                  _c1_1.textures = p1
                  Atlas.Utils.SaveConfig()
                  return
                else
                  item:Destroy()
                  _pc = 52
                end
              end
            end
          else
            if _pc <= 61 then
              if _pc <= 52 then
                if _pc <= 49 then
                  v5 = v12 == "UnionOperation"
                  if v5 or v12 == "SpawnLocation" then
                    _pc = 13
                  else
                    _pc = 16
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 98
                  else
                    _pc = 31
                  end
                end
              else
                if _pc <= 57 then
                  if item.Name ~= "PuffshroomSpores" then
                    _pc = 63
                  else
                    _pc = 52
                  end
                else
                  item:Destroy()
                  _pc = 52
                end
              end
            else
              if _pc <= 65 then
                if _pc <= 63 then
                  if item:IsDescendantOf(v24) or (item:IsDescendantOf(v28) or item:IsDescendantOf(v32)) then
                    _pc = 52
                  else
                    _pc = 61
                  end
                else
                  if v12 ~= "ParticleEmitter" then
                    _pc = 52
                  else
                    _pc = 57
                  end
                end
              else
                if _pc <= 69 then
                  collectibles = workspace:FindFirstChild("Collectibles")
                  v24 = workspace.Particles
                  v28 = workspace.Planters
                  v32 = workspace.Sprouts
                  v19 = workspace.Toys
                  packed = table.pack(workspace:GetDescendants())
                  do local _i, _s, _c = ipairs(table.unpack(packed, 1, packed.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 52
                else
                  if not item:IsDescendantOf(v24) then
                    _pc = 95
                  else
                    _pc = 65
                  end
                end
              end
            end
          end
        else
          if _pc <= 92 then
            if _pc <= 83 then
              if _pc <= 79 then
                if _pc <= 76 then
                  v13 = item.Texture ~= "rbxassetid://3581259086"
                  if v13 then
                    _pc = 79
                  else
                    _pc = 65
                  end
                else
                  v13 = not item:IsDescendantOf(v19)
                  if v13 then
                    _pc = 81
                  else
                    _pc = 65
                  end
                end
              else
                if _pc <= 81 then
                  v5 = _c1_2
                  v13 = not v5
                  if v5 then
                    _pc = 83
                  else
                    _pc = 97
                  end
                else
                  v13 = not item:IsDescendantOf(_c1_2)
                  if v13 then
                    _pc = 88
                  else
                    _pc = 65
                  end
                end
              end
            else
              if _pc <= 88 then
                if _pc <= 87 then
                  v5 = v12 == "Part"
                  _pc = 102
                else
                  v13 = not collectibles
                  if collectibles then
                    _pc = 90
                  else
                    _pc = 1
                  end
                end
              else
                if _pc <= 90 then
                  v13 = not item:IsDescendantOf(collectibles)
                  if v13 then
                    _pc = 73
                  else
                    _pc = 65
                  end
                else
                  v5 = v12 == "TrussPart"
                  _pc = 100
                end
              end
            end
          else
            if _pc <= 98 then
              if _pc <= 95 then
                if _pc <= 93 then
                  v5 = v12 == "WedgePart"
                  _pc = 101
                else
                  item:Destroy()
                  _pc = 52
                end
              else
                if _pc <= 97 then
                  if v13 then
                    _pc = 88
                  else
                    _pc = 65
                  end
                else
                  v12 = item.ClassName
                  v5 = v12 == "BasePart"
                  if v5 then
                    _pc = 13
                  else
                    _pc = 87
                  end
                end
              end
            else
              if _pc <= 100 then
                if _pc <= 99 then
                  if v13 then
                    _pc = 76
                  else
                    _pc = 65
                  end
                else
                  if v5 then
                    _pc = 13
                  else
                    _pc = 49
                  end
                end
              else
                if _pc <= 101 then
                  if v5 then
                    _pc = 13
                  else
                    _pc = 92
                  end
                else
                  if v5 then
                    _pc = 13
                  else
                    _pc = 93
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(antilagCfg, Atlas.Player.Hive)
  debugUI.textures = Atlas.UI.AddToggle("Destroy Textures", section, _R[16])
  _R[16] = function(p1)
    local v3, item, v5, i, v7, i2, v10, i3, item2, i4, item3, i5
    local item4, k, v, k2, v35, hiveDeco, v38
    if p1 then
      local okConn, conns = pcall(getconnections, Atlas.Events.LocalAmuletEvent.OnClientEvent)
      v3 = okConn and type(conns) == "table" and conns[1] and conns[1].Function or nil
      if type(v3) == "function" and not isfunctionhooked(v3) then
        v5 = function() end
        hookfunction(v3, v5)
      end
      v35 = workspace:FindFirstChild("Amulets")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Shell Amulets")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Stickbug Amulets")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("BallArrowFolder")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("BoostBalls")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Campsite")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("ClassicMinigame")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Cubs")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Faces")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("FieldDecos")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Frame")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Frogs")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Goo")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Paths")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Invisible Walls")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Leaderboards")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Territories")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("TheGamesEvent")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("TheGames_WideBanners")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Bee Bear Hive")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Noob Bear")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("OnettNPC")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Pro Bear")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Top Bear")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("BuckoAtHQ")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("RileyAtHQ")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Honey")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Lion")
      if v35 then
        v35:Destroy()
      end
      v35 = workspace:FindFirstChild("Map")
      if v35 and v35:FindFirstChild("Fences") then
        v35.Fences:Destroy()
      end
      hiveDeco = workspace:FindFirstChild("HiveDeco")
      if hiveDeco then
        p1 = hiveDeco:FindFirstChild("HiveModels")
        if p1 then
          p1:Destroy()
        end
      end
      p1 = workspace:FindFirstChild("HivePlatforms")
      if p1 then
        v7 = table.pack(p1:GetChildren())
        for v3, item in ipairs(table.unpack(v7, 1, v7.n)) do
          v10 = table.pack(item:GetChildren())
          for i, v7 in ipairs(table.unpack(v10, 1, v10.n)) do
            if v7.Name ~= "Platform" then
              if v7.Name ~= "Hive" then
                if v7.Name ~= "PlayerRef" then
                  v7:Destroy()
                end
              end
            else
              v7.CanCollide = false
            end
          end
        end
      end
      p1 = workspace:FindFirstChild("Decorations")
      if p1 then
        v38 = p1:FindFirstChild("Misc")
        if v38 then
          v3 = table.pack(v38:GetChildren())
          for i2, v10 in ipairs(table.unpack(v3, 1, v3.n)) do
            if string.find(v10.Name, "Blue Flower", 1, true) then
              v10:Destroy()
            elseif v10.Name ~= "Bamboo" then
              if v10.Name ~= "Bush" then
                if v10.Name == "Mushroom" then
                  v10:Destroy()
                end
              else
                v10:Destroy()
              end
            else
              v10:Destroy()
            end
          end
        end
        v38 = p1:FindFirstChild("35ZoneCave")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("BubbleWandChimney")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("TreatBooth")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("Coconut Field")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("Pepper Patch")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("Pine Tree")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("SpiderCave")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("Petal Shop")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("JumpGames")
        if v38 then
          v38:Destroy()
        end
        v38 = p1:FindFirstChild("PEggMaze")
        if v38 then
          v38:Destroy()
        end
        v3 = table.pack(p1:GetChildren())
        for i3, item2 in ipairs(table.unpack(v3, 1, v3.n)) do
          p1 = item2.Name
          v3 = p1 == "ShopWord"
          if v3 then
            item2:Destroy()
          else
            v3 = string.find(p1, "Dandelion", 1, true)
            if v3 then
              item2:Destroy()
            else
              v3 = string.find(p1, "Clover", 1, true)
              if v3 or string.find(p1, "Rose", 1, true) then
                item2:Destroy()
              elseif string.find(p1, "Sign", 1, true) then
                item2:Destroy()
              elseif string.find(p1, "Glider", 1, true) then
                item2:Destroy()
              end
            end
          end
        end
      end
      v3 = table.pack(workspace:GetChildren())
      for i4, item3 in ipairs(table.unpack(v3, 1, v3.n)) do
        if not (item3.ClassName ~= "Part" or item3.CollisionGroup ~= "BoostBallBarrier") then
          item3:Destroy()
        end
      end
      for i5, item4 in ipairs(removelinks) do
        if Atlas.Data.NavPositions[item4] then
          Atlas.Data.NavPositions[item4] = nil
          for k, v in pairs(Atlas.Data.NavNodes) do
            if k ~= item4 then
              for k2 in pairs(v) do
                if k2 == item4 then
                  Atlas.Data.NavNodes[k][k2] = nil
                end
              end
            else
              Atlas.Data.NavNodes[k] = nil
            end
          end
        end
      end
      return
    else
      return
    end
  end
  debugUI.decorations = Atlas.UI.AddToggle("Destroy Decorations", section, _R[16], antilagCfg, "decorations")
  _R[7] = nil
  _R[16] = (function(_u1_1)
    return function(p1)
      Atlas.Services.RunService:Set3dRenderingEnabled(not p1)
      if p1 and not _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = Instance.new("Frame")
        _u1_1[1][_u1_1[2]].Size = UDim2.new(1, 0, 1, 0)
        _u1_1[1][_u1_1[2]].BackgroundColor3 = Color3.new(0, 0, 0)
        _u1_1[1][_u1_1[2]].BorderSizePixel = 0
        _u1_1[1][_u1_1[2]].ZIndex = 0
        _u1_1[1][_u1_1[2]].Parent = Atlas.UI.ScreenGui
        return
      elseif _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]]:Destroy()
        _u1_1[1][_u1_1[2]] = nil
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 7))
  debugUI.rendering = Atlas.UI.AddToggle("Disable 3D Rendering", section, _R[16], antilagCfg, "norender")
  local _hidePlayerConns = {}
  _R[16] = function(p1)
    if not p1 then
      Atlas.ConnectionManager:Cancel("antilagplayers")
      for _, key in ipairs(_hidePlayerConns) do
        Atlas.ConnectionManager:Cancel(key)
      end
      table.clear(_hidePlayerConns)
      return
    end
    if Atlas.ConnectionManager:Get("antilagplayers") then
      return
    end
    local function hookOtherPlayer(plr)
      if not plr or plr == Atlas.Player.LocalPlayer then
        return
      end
      if plr.Character then
        pcall(function() plr.Character:Destroy() end)
      end
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      local cKey = "hideplr_" .. tostring(Atlas.State.SyncCounter)
      table.insert(_hidePlayerConns, cKey)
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
    return
  end
  debugUI.players = Atlas.UI.AddToggle("Hide Other Players", section, _R[16], antilagCfg, "players")
  _R[16] = function(p1)
    Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.Enabled = not p1
    return
  end
  debugUI.bssui = Atlas.UI.AddToggle("Hide BSS UI", section, _R[16], antilagCfg, "bssui")
  _R[16] = function(p1)
    local v1, v5, v3
    if p1 and not Atlas.ConnectionManager:Get("antilag") then
      settings().Rendering.QualityLevel = "Level01"
      v1 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
      if not v1.Settings then
        v5 = {}
        v1.Settings = v5
      end
      v1.Settings.PollenPopUps = false
      Atlas.Events.PlayerSettingsEvent:FireServer("PollenPopUps", false)
      workspace.Terrain.WaterWaveSize = 0
      workspace.Terrain.WaterWaveSpeed = 0
      workspace.Terrain.WaterReflectance = 0
      workspace.Terrain.WaterTransparency = 0
      Atlas.Services.Lighting.GlobalShadows = false
      Atlas.Services.Lighting.FogEnd = math.huge
      Atlas.Services.Lighting.FogStart = math.huge
      Atlas.Services.Lighting.Brightness = 0
      p1 = function()
        Atlas.Services.Lighting.GlobalShadows = false
        Atlas.Services.Lighting.FogEnd = math.huge
        Atlas.Services.Lighting.FogStart = math.huge
        Atlas.Services.Lighting.Brightness = 0
        return
      end
      Atlas.ConnectionManager:Add("antilag", Atlas.Services.Lighting.Changed:Connect(p1))
      return
    elseif not p1 and Atlas.ConnectionManager:Get("antilag") then
      Atlas.ConnectionManager:Cancel("antilag")
      return
    else
      return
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
  _R[8] = nil
  _R[16] = (function(_u1_1, _u1_2)
    return function(p1)
      if p1 and not (_u1_1[1][_u1_1[2]] and not (4 < os.clock() - _u1_1[1][_u1_1[2]])) then
        _u1_1[1][_u1_1[2]] = os.clock()
        Atlas.UI.Controls.ToggleSwitch(_u1_2[1][_u1_2[2]], false, true)
        Atlas.UI.Notify("Fast Shower Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 21), _openUpv(_uv, _R, 8))
  _R[8] = Atlas.UI.AddToggle("Fast Shower Tween", _R[7], _R[16], detectedCfg, "fastshower")
  _R[9] = nil
  _R[16] = (function(_u1_1, _u1_2)
    return function(p1)
      if p1 and not (_u1_1[1][_u1_1[2]] and not (4 < os.clock() - _u1_1[1][_u1_1[2]])) then
        _u1_1[1][_u1_1[2]] = os.clock()
        Atlas.UI.Controls.ToggleSwitch(_u1_2[1][_u1_2[2]], false, true)
        Atlas.UI.Notify("Fast Coconut Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 21), _openUpv(_uv, _R, 9))
  _R[9] = Atlas.UI.AddToggle("Fast Coconut Tween", _R[7], _R[16], detectedCfg, "fastcoconut")
  _R[19] = nil
  _R[16] = (function(_u1_1, _u1_2)
    return function(p1)
      if p1 and not (_u1_1[1][_u1_1[2]] and not (4 < os.clock() - _u1_1[1][_u1_1[2]])) then
        _u1_1[1][_u1_1[2]] = os.clock()
        Atlas.UI.Controls.ToggleSwitch(_u1_2[1][_u1_2[2]], false, true)
        Atlas.UI.Notify("Fast Combo Coconut Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 21), _openUpv(_uv, _R, 19))
  _R[19] = Atlas.UI.AddToggle("Fast Combo Coconut Tween", _R[7], _R[16], detectedCfg, "fastcombococonut")
  _R[20] = nil
  _R[16] = (function(_u1_1, _u1_2)
    return function(p1)
      if p1 then
        if _u1_1[1][_u1_1[2]] and not (4 < os.clock() - _u1_1[1][_u1_1[2]]) then
          if p1 then
            return
          end
        else
          _u1_1[1][_u1_1[2]] = os.clock()
          Atlas.UI.Controls.ToggleSwitch(_u1_2[1][_u1_2[2]], false)
          Atlas.UI.Notify("Teleport To Rares", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
          return
        end
      end
      Atlas.TaskManager.tasks.rare = nil
      return
    end
  end)(_openUpv(_uv, _R, 21), _openUpv(_uv, _R, 20))
  _R[20] = Atlas.UI.AddToggle("Teleport To Rares", _R[7], _R[16], detectedCfg, "tprare")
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
      local k, v, v5, v7
      v7 = Atlas.State.WorldObjects.rares
      for k, v in pairs(_c1_1) do
        if p1 then
          v5 = p1[k]
          if v5 then
            v5 = true
            if not v5 then
              v5 = nil
            end
          else
            v5 = nil
          end
        else
          v5 = p1
          if v5 then
            v5 = true
            if not v5 then
              v5 = nil
            end
          else
            v5 = nil
          end
        end
        v7[v] = v5
      end
      return
    end
  end)(v31)
  debugUI.rares = Atlas.UI.AddDropdown("Rares List", _R[7], v31, true, onRaresList, detectedCfg, "rares", { Multiple = true })
  _closeUpv(_uv, _R, 21)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 9)
  _closeUpv(_uv, _R, 19)
  _closeUpv(_uv, _R, 20)

  -- Section: Boost Assist
  _R[7] = Atlas.UI.AddSection("Boost Assist", tab)
  section = (function(_c1_1, _c1_2)
    return function(p1)
      local v24
      if p1 then
        if Atlas.ThreadManager:Get("boostassist") then
          if p1 then
            return
          end
        else
          v24 = function()
            local k, v, v4, i, item, v11, v13, v15, v16
            v11 = Atlas.Config.autofarm
            v13 = { name = "boostassist", priority = 100 }
            k, v, v4 = ipairs(Atlas.TaskManager.fallback)
            v15 = nil
            v16 = nil
            for k, v in k, v, v4 do
              if v.name ~= "combococonut" then
                if v.name == "showers" then
                  v16 = v
                end
              else
                v15 = v
              end
            end
            while true do
              if Atlas.Services.RunService.Heartbeat:Wait() then
                v = Atlas.State.IsRunning
                if Atlas.State.IsRunning then
                  if v11.enabled then
                    continue
                  end
                elseif not v then
                  continue
                end
                if Atlas.Player.IsAlive and Atlas.Player.IsAlive() then
                  Atlas.State.CurrentFieldPos = Atlas.Player.HRP.Position
                  Atlas.State.CurrentField = Atlas.Movement.RawHelper(Atlas.Player.HRP.Position)
                  if Atlas.State.CurrentField then
                    v = {}
                    if _c1_1.combococonuts then
                      table.insert(v, v15)
                    end
                    if _c1_1.showers then
                      table.insert(v, v16)
                    end
                    if #v ~= 0 then
                      for i, item in ipairs(v) do
                        if Atlas.Config then
                          Atlas.TaskManager.task1 = v13
                          Atlas.TaskManager.task2 = v13
                          Atlas.TaskManager.context.cancelled = nil
                          Atlas.TaskManager.context.cancelled2 = nil
                          if item.fn(Atlas.TaskManager.context, true) then
                            break
                          end
                        else
                          return
                        end
                      end
                    else
                      Atlas.UI.Controls.ToggleSwitch(_c1_2.enabled, false)
                      return
                    end
                  end
                else
                  if Atlas.Player.WaitForAliveCharacter then
                    Atlas.Player.WaitForAliveCharacter(15)
                  end
                  task.wait(0.25)
                end
              else
                return
              end
            end
          end
          Atlas.ThreadManager:Add("boostassist", v24)
          return
        end
      end
      Atlas.ThreadManager:Cancel("boostassist")
      return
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
