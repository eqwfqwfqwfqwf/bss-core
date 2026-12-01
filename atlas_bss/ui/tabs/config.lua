-- ============================================================================
-- Atlas BSS :: ui/tabs/config.lua
-- UI Tab 9: Config (Movement, Tween Speed, Walk Speed, UI Theme/Colors, Presets, Credits)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv = _RT._toU32, _RT._openUpv, _RT._closeUpv

  local tab, tabBtn, v14, v17, v19, v20, v21, varsCfg, v27, onCreateConfig, configUI, v171
  configUI = {}
  Atlas.UI.Elements.config = configUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("Config", _toU32(0 --[[vm_key_Dp]] - 3763998119), "rbxassetid://10734950309", true)
  varsCfg = Atlas.Config.vars

  -- Section: Movement
  _R[7] = Atlas.UI.AddSection("Movement", tab)
  v21 = (function(_c1_1, _c1_2)
    return function(p1, p2)
      local v2, v10, v4
      if Atlas.State.IsRunning and not Atlas.State.AutoProgSuppressCancel and p2 ~= p1 then
        Atlas.TaskManager.context.cancelled = true
      end
      v2 = p1 == "Walk"
      _c1_1.cannon.Instance.Visible = v2
      _c1_1.jumpshortcuts.Instance.Visible = v2
      _c1_1.tweenspeed.Instance.Visible = not v2
      Atlas.UI.Controls.RefreshFolder(_c1_2)
      pcall(function() UserSettings().GameSettings.TouchCameraMovementMode = Enum.TouchCameraMovementMode.Classic end)
      v10 = workspace.Gates and workspace.Gates:FindFirstChild("15 Bee Gate")
      if v10 then
        local _gFrame = v10:FindFirstChild("Frame")
        if _gFrame then _gFrame.CanCollide = false end
        if p1 ~= "Tween" then
          if p2 ~= "Tween" or not (p1 == "Walk") then
            return
          else
            p1 = function()
              local i, item, packed
              packed = table.pack(workspace.Decorations["Diamond Mask Hall"]:GetChildren())
              for i, item in ipairs(table.unpack(packed, 1, packed.n)) do
                if item:FindFirstChild("TouchInterest") then
                  item.CanTouch = true
                end
              end
              workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = true
              workspace.Decorations["30BeeZone"].Pit.CanTouch = true
              return
            end
            pcall(p1)
            return
          end
        end
      elseif p1 ~= "Tween" then
        if p2 ~= "Tween" or not (p1 == "Walk") then
          return
        else
          p1 = function()
              local i, item, packed
              packed = table.pack(workspace.Decorations["Diamond Mask Hall"]:GetChildren())
              for i, item in ipairs(table.unpack(packed, 1, packed.n)) do
                if item:FindFirstChild("TouchInterest") then
                  item.CanTouch = true
                end
              end
              workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = true
              workspace.Decorations["30BeeZone"].Pit.CanTouch = true
              return
            end
          pcall(p1)
          return
        end
      end
      v10 = function()
        local i, item, packed
        packed = table.pack(workspace.Decorations["Diamond Mask Hall"]:GetChildren())
        for i, item in ipairs(table.unpack(packed, 1, packed.n)) do
          if item:FindFirstChild("TouchInterest") then
            item.CanTouch = false
          end
        end
        workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = false
        workspace.Decorations["30BeeZone"].Pit.CanTouch = false
        return
      end
      pcall(v10)
      return
    end
  end)(configUI, _R[7])
  configUI.movement = Atlas.UI.AddDropdown("Movement", _R[7], { "Tween", "Walk" }, nil, v21, varsCfg, "movement", { Width = 250 })
  _R[8] = nil
  v21 = (function(_u1_1)
    return function(p1)
      local k, v, v5, k2, v2, k3, v3, k4
      if p1 and not _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = true
        for k, v in pairs(Atlas.Data.NavPortals) do
          for k3, v3 in pairs(v) do
            Atlas.Data.NavNodes[k][k3] = v3
          end
        end
        return
      elseif p1 or not _u1_1[1][_u1_1[2]] then
        return
      else
        _u1_1[1][_u1_1[2]] = k4
        for k2, v2 in pairs(Atlas.Data.NavPortals) do
          for k4 in pairs(v2) do
            Atlas.Data.NavNodes[k2][k4] = v5
          end
        end
        return
      end
    end
  end)(_openUpv(_uv, _R, 8))
  configUI.cannon = Atlas.UI.AddToggle("Use Red Cannon", _R[7], v21, varsCfg, "cannon")
  _R[9] = nil
  v21 = (function(_u1_1, _c1_2)
    return function(p1)
      local k, v, k2, v2, k3, v3, k4
      if p1 then
        if _u1_1[1][_u1_1[2]] then
          if p1 then
            return
          end
        elseif not (Atlas.Player and Atlas.Player.Humanoid) or Atlas.Player.Humanoid.JumpPower < 75 then
          Atlas.UI.Controls.ToggleSwitch(_c1_2.jumpshortcuts, false)
          Atlas.UI.Notify("Jump Shortcuts", "Your jump power is too low")
          return
        else
          _u1_1[1][_u1_1[2]] = true
          for k, v in pairs(_R[115]) do
            for k2, v2 in pairs(v) do
              Atlas.Data.NavNodes[k][k2] = v2
            end
          end
          return
        end
      end
      if _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = nil
        for k3, v3 in pairs(_R[115]) do
          for k4 in pairs(v3) do
            Atlas.Data.NavNodes[k3][k4] = nil
          end
        end
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 9), configUI)
  configUI.jumpshortcuts = Atlas.UI.AddToggle("Use Jump Shortcuts", _R[7], v21, varsCfg, "jumpshortcuts")
  v21 = (function(_c1_1)
    return function(p1)
      local v21
      if p1 then
        if Atlas.ThreadManager:Get("walkspeed") then
          if p1 then
            return
          end
        else
          v21 = function()
            while task.wait(0.1) do
              local hum = Atlas.Player and Atlas.Player.Humanoid
              if Atlas.State.IsRunning and hum then
                if _c1_1.smartws then
                  if _c1_1.outsidefield and Atlas.TaskManager.status ~= "farm" then
                    local targetWs = _c1_1.walkspeed2 or _c1_1.walkspeed
                    if hum.WalkSpeed < targetWs then
                      hum.WalkSpeed = targetWs
                    end
                  else
                    if hum.WalkSpeed < _c1_1.walkspeed then
                      hum.WalkSpeed = _c1_1.walkspeed
                    end
                  end
                else
                  if hum.WalkSpeed < _c1_1.walkspeed then
                    hum.WalkSpeed = _c1_1.walkspeed
                  end
                end
              end
            end
            return
          end
          Atlas.ThreadManager:Add("walkspeed", v21)
          return
        end
      end
      Atlas.ThreadManager:Cancel("walkspeed")
      return
    end
  end)(varsCfg)
  configUI.wsenabled = Atlas.UI.AddToggle("Enable Walk Speed", _R[7], v21, varsCfg, "wsenabled")
  v21 = (function(_c1_1, _c1_2)
    return function(p1)
      local text, v6
      text = _c1_1.walkspeed.Text
      if p1 then
        v6 = "Minimum Walk Speed"
      else
        v6 = "Walk Speed"
      end
      text.Text = "   " .. v6
      _c1_1.walkspeed2.Instance.Visible = p1
      _c1_1.outsidefield.Instance.Visible = p1
      _c1_1.smartcombo.Instance.Visible = p1
      _c1_1.smartcoconut.Instance.Visible = p1
      _c1_1.smartshower.Instance.Visible = p1
      Atlas.UI.Controls.RefreshFolder(_c1_2)
      return
    end
  end)(configUI, _R[7])
  configUI.smartws = Atlas.UI.AddToggle("Smart Walk Speed", _R[7], v21, varsCfg, "smartws")
  configUI.outsidefield = Atlas.UI.AddToggle("Max Speed Outside Of Field", _R[7], nil, varsCfg, "outsidefield", { Icon = "rbxassetid://10709812485" })
  configUI.smartcombo = Atlas.UI.AddToggle("Combo Coconuts", _R[7], nil, varsCfg, "smartcombo", { Icon = "rbxassetid://10709812485" })
  configUI.smartcoconut = Atlas.UI.AddToggle("Coconuts", _R[7], nil, varsCfg, "smartcoconut", { Icon = "rbxassetid://10709812485" })
  configUI.smartshower = Atlas.UI.AddToggle("Showers", _R[7], nil, varsCfg, "smartshower", { Icon = "rbxassetid://10709812485" })
  configUI.walkspeed = Atlas.UI.AddSlider("Walk Speed", _R[7], nil, 30, 90, varsCfg, "walkspeed", { Left = true })
  configUI.walkspeed2 = Atlas.UI.AddSlider("Maximum Walk Speed", _R[7], nil, 30, 90, varsCfg, "walkspeed2", { Left = true, Decimal = true })
  v19 = function(p1)
    local alignPosition
    alignPosition = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP:FindFirstChild("AlignPosition")
    if alignPosition then
      alignPosition.MaxVelocity = p1 * 10
      return
    else
      return
    end
  end
  if _G.unlocktween then
    v21 = 40
  else
    v21 = 12
  end
  configUI.tweenspeed = Atlas.UI.AddSlider("Tween Speed", _R[7], v19, 6, v21, varsCfg, "tweenspeed", { Left = true })
  Atlas.UI.AddLabel("Speeds above 70 and 8 are not recommended", _R[7])
  Atlas.UI.AddLabel("If your character is sliding change it", _R[7])
  Atlas.UI.Controls.ToggleFolder(_R[7], true)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 9)

  -- Section: Settings
  _R[15] = Atlas.UI.AddSection("Settings", tab, v14)
  _R[7] = nil
  _R[8] = Atlas.State.ConfigName
  configUI.settingsfolder = _R[15]
  v21 = (function(_u1_1)
    return function(p1)
      _u1_1[1][_u1_1[2]] = p1
      return
    end
  end)(_openUpv(_uv, _R, 8))
  _R[16] = Atlas.UI.AddDropdown("Selected Config", _R[15], nil, nil, v21)
  configUI.config = _R[16]
  v27 = (function(_u1_1)
    return function(p1)
      if p1 ~= "" then
        writefile("atlas1-" .. p1 .. ".json", _u1_1[1][_u1_1[2]] .. ".json")
        Atlas.UI.Notify("Config", "Set autoload for " .. p1 .. " to " .. _u1_1[1][_u1_1[2]])
        return
      else
        Atlas.UI.Notify("Config", "Invalid username")
        return
      end
    end
  end)(_openUpv(_uv, _R, 8))
  v17 = bit32.bnot(bit32.bxor(_R[5], 30383050))
  v19 = bit32.bnot(_R[73])
  Atlas.UI.AddTextBox("Autoload For Username", _toU32(_toU32(bit32.band(bit32.band(bit32.band(670181040, 4294967295), 65535) * bit32.band(bit32.band(4294967295, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(670181040, 4294967295), 65535) * bit32.rshift(bit32.band(4294967295, 4294967295), 16) + bit32.rshift(bit32.band(670181040, 4294967295), 16) * bit32.band(bit32.band(4294967295, 4294967295), 65535), 65535), 16), 4294967295)) + (_toU32(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * bit32.band(bit32.band(_R[5], 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * bit32.rshift(bit32.band(_R[5], 4294967295), 16) + bit32.rshift(bit32.band(2147483648, 4294967295), 16) * bit32.band(bit32.band(_R[5], 4294967295), 65535), 65535), 16), 4294967295)) + _toU32(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * 39882 + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * 463 + bit32.rshift(bit32.band(2147483648, 4294967295), 16) * 39882, 65535), 16), 4294967295))) + (_toU32(bit32.band(bit32.band(bit32.band(2147483647, 4294967295), 65535) * bit32.band(bit32.band(v17, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483647, 4294967295), 65535) * bit32.rshift(bit32.band(v17, 4294967295), 16) + bit32.rshift(bit32.band(2147483647, 4294967295), 16) * bit32.band(bit32.band(v17, 4294967295), 65535), 65535), 16), 4294967295)) + (_toU32(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.band(bit32.band(_R[73], 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.rshift(bit32.band(_R[73], 4294967295), 16) + bit32.rshift(bit32.band(1477302609, 4294967295), 16) * bit32.band(bit32.band(_R[73], 4294967295), 65535), 65535), 16), 4294967295)) + _toU32(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.band(bit32.band(v19, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.rshift(bit32.band(v19, 4294967295), 16) + bit32.rshift(bit32.band(1477302609, 4294967295), 16) * bit32.band(bit32.band(v19, 4294967295), 65535), 65535), 16), 4294967295))))), _R[15], v27, nil, nil, { Clear = true, Size = 200 })
  v27 = (function(_u1_1, _c1_2, _c1_3)
    return function(p1)
      if p1 ~= "" then
        if string.lower(p1) ~= "default" then
          if 50 < string.len(p1) then
            Atlas.UI.Notify("Config", "Config name too long")
            return
          else
            if isfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json") then
              Atlas.UI.Controls.ToggleDropdown(_c1_2, _c1_3, false)
              Atlas.UI.Controls.RemoveDropdownItem(_c1_2, _u1_1[1][_u1_1[2]])
              Atlas.UI.Controls.AddDropdownItem(_c1_2, _c1_3, p1)
              writefile("atlas1/" .. p1 .. ".json", readfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json"))
              delfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json")
              if Atlas.State.ConfigName == _u1_1[1][_u1_1[2]] then
                Atlas.State.ConfigName = p1
                writefile("atlas1-" .. Atlas.Player.LocalPlayer.Name .. ".json", p1 .. ".json")
              end
              _u1_1[1][_u1_1[2]] = p1
              Atlas.UI.Controls.SetDropdown(_c1_2, p1)
              Atlas.UI.Notify("Config", "Renamed config to " .. p1)
            else
              Atlas.UI.Notify("Config", "Config not found")
            end
            return
          end
        else
          Atlas.UI.Notify("Config", "Invalid config name")
          return
        end
      else
        Atlas.UI.Notify("Config", "Invalid config name")
        return
      end
    end
  end)(_openUpv(_uv, _R, 8), _R[16], _R[15])
  Atlas.UI.AddTextBox("Rename Config", bit32.bxor(_R[1], 2350035167), _R[15], v27, nil, nil, { Clear = true, Size = 200 })
  v20 = (function(_u1_1)
    return function()
      local v5, ok, res
      if isfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json") then
        ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, readfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json"))
        if ok then
          if res.webhook then
            table.clear(res.webhook)
          end
          if res.detected then
            table.clear(res.detected)
          end
          res.toys.stickers1 = false
          res.toys.stickers2 = false
          setclipboard(Atlas.Services.HttpService:JSONEncode(res))
          Atlas.UI.Notify("Config", "Exported config " .. _u1_1[1][_u1_1[2]] .. " to clipboard")
          return
        else
          v5 = Atlas.UI.Notify
          if type(res) ~= "string" or not res then
            res = "Failed to load config"
          end
          v5("Config Error", res)
          return
        end
      else
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
    end
  end)(_openUpv(_uv, _R, 8))
  Atlas.UI.AddButton("Export Config To Clipboard", _R[15], v20)
  v20 = (function(_u1_1, _u1_2, _c1_3, _c1_4)
    return function()
      if isfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json") then
        if Atlas.State.ConfigName ~= _u1_1[1][_u1_1[2]] then
          if _u1_2[1][_u1_2[2]] and not (5 < os.clock() - _u1_2[1][_u1_2[2]]) then
            Atlas.UI.Controls.ToggleDropdown(_c1_3, _c1_4, false)
            Atlas.UI.Controls.RemoveDropdownItem(_c1_3, _u1_1[1][_u1_1[2]])
            delfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json")
            Atlas.UI.Notify("Config", "Deleted config " .. _u1_1[1][_u1_1[2]])
            Atlas.UI.Controls.SetDropdown(_c1_3, Atlas.State.ConfigName)
          else
            _u1_2[1][_u1_2[2]] = os.clock()
            Atlas.UI.Notify("Config Warning", "Are you sure you want to delete\nconfig " .. _u1_1[1][_u1_1[2]] .. "?")
          end
          return
        else
          Atlas.UI.Notify("Config", "Cannot delete currently loaded config")
          return
        end
      else
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
    end
  end)(_openUpv(_uv, _R, 8), _openUpv(_uv, _R, 7), _R[16], _R[15])
  Atlas.UI.AddButton("Delete Config", _R[15], v20)
  v20 = (function(_u1_1)
    return function()
      local ok, res, ok2, res2, ok3, res3, v14
      if isfile("atlas1/" .. _u1_1[1][_u1_1[2]] .. ".json") then
        if Atlas.State.ConfigName ~= _u1_1[1][_u1_1[2]] then
          v14 = _u1_1[1][_u1_1[2]] .. ".json"
          writefile("atlas1-" .. Atlas.Player.LocalPlayer.Name .. ".json", v14)
          ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, readfile("atlas1/default.json"))
          ok2, res2 = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, readfile("atlas1/" .. v14))
          if ok then
            if ok2 then
              if Atlas.State.AutoProgLocked or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
                if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.Disable then
                  pcall(Atlas.Features.AutoProg.Disable, true)
                end
                Atlas.State.AutoProgLocked = false
                if Atlas.Config.autoprog then
                  Atlas.Config.autoprog.enabled = false
                end
              end
              Atlas.Utils.MergeConfig(res)
              Atlas.Utils.MergeConfig(res2)
              Atlas.State.ConfigName = _u1_1[1][_u1_1[2]]
              ok3, res3 = pcall(Atlas.ConfigApply, Atlas.UI.Elements)
              if ok3 then
                Atlas.UI.Notify("Config", "Loaded config " .. _u1_1[1][_u1_1[2]])
              else
                ok = Atlas.UI.Notify
                if type(res3) ~= "string" or not res3 then
                  res3 = "Failed to load config"
                end
                ok("Config Error", res3)
              end
            else
              ok = Atlas.UI.Notify
              if type(res2) ~= "string" or not res2 then
                res2 = "Failed to load config"
              end
              ok("Config Error", res2)
            end
          else
            ok = Atlas.UI.Notify
            if type(res) ~= "string" or not res then
              res = "Failed to load config"
            end
            ok("Config Error", res)
          end
          return
        else
          Atlas.UI.Notify("Config", "Config " .. _u1_1[1][_u1_1[2]] .. " is already loaded")
          return
        end
      else
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
    end
  end)(_openUpv(_uv, _R, 8))
  Atlas.UI.AddButton("Load Config", _R[15], v20)
  Atlas.UI.AddDivider(_R[15], 10)
  onCreateConfig = (function(_c1_1, _c1_2)
    return function(p1)
      local v2, v29, v31
      v29 = "Preset 1.json"
      while isfile("atlas1/" .. v29) do
        v31 = function(p1)
          return tonumber(p1) + 1
        end
        v29 = string.gsub(v29, "%d", v31)
      end
      if p1 ~= "Default" then
        if p1 ~= "Blue" then
          if p1 ~= "Red" then
            v2 = _c1_1
            Atlas.UI.Controls.AddDropdownItem(_c1_1, _c1_2, string.gsub(v29, ".json", ""))
            if v2 then
            end
            Atlas.UI.Notify("Config", "Created config " .. string.gsub(v29, ".json", ""))
            return
          else
            Atlas.UI.Notify("Config", "Red config is currently unavailable")
            return
          end
        else
          Atlas.UI.Notify("Config", "Blue config is currently unavailable")
          return
        end
      else
        writefile("atlas1/" .. v29, readfile("atlas1/default.json"))
        v2 = _c1_1
        Atlas.UI.Controls.AddDropdownItem(_c1_1, _c1_2, string.gsub(v29, ".json", ""))
        if v2 then
        end
        Atlas.UI.Notify("Config", "Created config " .. string.gsub(v29, ".json", ""))
        return
      end
    end
  end)(_R[16], _R[15])
  Atlas.UI.AddDropdown("Create Config", _R[15], { "Default", "Blue", "Red" }, nil, onCreateConfig, nil, nil, { Clear = true })
  v27 = (function(_c1_1, _c1_2)
    return function(p1)
      local v16, ok, res, v23, v25, v3
      if p1 ~= "" and string.find(p1, "{", 1, true) and string.find(p1, "}", 1, true) then
        ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, p1)
        if ok then
          v23 = "Preset 1.json"
          while isfile("atlas1/" .. v23) do
            v25 = function(p1)
              return tonumber(p1) + 1
            end
            v23 = string.gsub(v23, "%d", v25)
          end
          res.webhook = nil
          res.detected = v16
          if res.toys then
            res.toys.stickers1 = nil
          end
          if res.toys then
            res.toys.stickers2 = nil
          end
          writefile("atlas1/" .. v23, Atlas.Services.HttpService:JSONEncode(res))
          Atlas.UI.Controls.AddDropdownItem(_c1_1, _c1_2, string.gsub(v23, ".json", ""))
          Atlas.UI.Notify("Config", "Imported config as " .. string.gsub(v23, ".json", ""))
          return
        else
          warn(res)
          Atlas.UI.Notify("Config Error", "Failed to import config")
          return
        end
      else
        Atlas.UI.Notify("Config", "Invalid config data")
        return
      end
    end
  end)(_R[16], _R[15])
  Atlas.UI.AddTextBox("Import Config", bit32.bxor(0 --[[vm_key_Dp]], 93825387), _R[15], v27, nil, nil, { Clear = true, Size = 200 })
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(_R[15], true)
  end
  _closeUpv(_uv, _R, 7)
  _closeUpv(_uv, _R, 8)

  -- Section: User Interface
  _R[7] = Atlas.UI.AddSection("User Interface", tab)
  v21 = function(p1)
    Atlas.UI.MainFrame.Bar.TextLabel.Text = p1
    return
  end
  configUI.title = Atlas.UI.AddTextBox("Window Title", 0 --[[vm_key_m]] - 1274325993, _R[7], v21, varsCfg, "title", { Size = 200 })
  _R[15] = nil
  _R[16] = Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
  v21 = (function(_u1_1, _u1_2)
    return function(p1)
      local v2, k, v, v5, k2, v3, packed, i, item
      if string.find(p1, "http", 1, true) then
        v2 = Atlas.Utils.HttpRequest({ Method = "GET", Url = p1 }, "Failed to download image:")
        if v2 then
          writefile("temp.png", v2)
          p1 = "temp.png"
        else
          p1 = ""
        end
      end
      if string.find(p1, ".", 1, true) and isfile(p1) then
        p1 = getcustomasset(p1)
      end
      Atlas.UI.MainFrame.Image = p1
      v2 = Atlas.UI.MainFrame.Frame
      if p1 ~= "" then
        v = 0.5
      else
        v = 1
      end
      v2.BackgroundTransparency = v
      _u1_1[1][_u1_1[2]] = p1 ~= ""
      for k, v in pairs(Atlas.UI.Templates) do
        if string.find(k, "Tab", 1, true) then
          packed = table.pack(v.Frame:GetChildren())
          for k2, v3 in pairs(table.unpack(packed, 1, packed.n)) do
            if v3.Name == "Frame" then
              packed = p1 == ""
              if packed then
                packed = 1
                if not packed then
                  packed = 0.4
                end
              else
                packed = 0.4
              end
              v3.BackgroundTransparency = packed
            end
          end
        end
      end
      for i, item in ipairs(Atlas.UI.Elements.uicolor) do
        if item[3] then
          v2 = item[1]
          v5 = _u1_1[1][_u1_1[2]]
          if _u1_1[1][_u1_1[2]] then
            v5 = _u1_2[1][_u1_2[2]]
            if not v5 then
              v5 = item[2]
            end
          elseif not v5 then
            v5 = item[2]
          end
          v2.BackgroundColor3 = v5
        end
      end
      return
    end
  end)(_openUpv(_uv, _R, 15), _openUpv(_uv, _R, 16))
  configUI.background = Atlas.UI.AddTextBox("Window Background", bit32.bxor(_R[5], 30383050), _R[7], v21, varsCfg, "background", { Size = 200 })
  v21 = function(p1)
    local uIScale, uIScale2
    uIScale = Atlas.UI.MainFrame:FindFirstChild("UIScale")
    if not uIScale then
      uIScale = Instance.new("UIScale")
      uIScale.Parent = Atlas.UI.MainFrame
    end
    uIScale2 = Atlas.UI.Console.main:FindFirstChild("UIScale")
    if uIScale2 then
      if 2 < p1 then
        p1 = 2
      elseif p1 < 0.8 then
        p1 = 0.8
      end
    else
      uIScale2 = Instance.new("UIScale")
      uIScale2.Parent = Atlas.UI.Console.main
      if 2 < p1 then
        p1 = 2
      elseif p1 < 0.8 then
        p1 = 0.8
      end
    end
    uIScale.Scale = p1
    uIScale2.Scale = p1
    return
  end
  configUI.scale = Atlas.UI.AddTextBox("Window Scale", bit32.bxor(_R[1], 2350035167), _R[7], v21, varsCfg, "scale", { Size = 200, Number = true, Clear = true })
  v21 = (function(_u1_1, _u1_2)
    return function(p1)
      local item
      if not p1 then
        p1 = Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
      end
      _u1_1[1][_u1_1[2]] = p1
      for p1, item in ipairs(Atlas.UI.Elements.uicolor) do
        if item[3] then
          if _u1_2[1][_u1_2[2]] then
            item[1].BackgroundColor3 = _u1_1[1][_u1_1[2]]
          end
        else
          item[1].BackgroundColor3 = _u1_1[1][_u1_1[2]]
        end
      end
      return
    end
  end)(_openUpv(_uv, _R, 16), _openUpv(_uv, _R, 15))
  configUI.color = Atlas.UI.AddColorPicker(0 --[[vm_key_Dp]] - 974124574, "Configure Color", _R[7], v21, varsCfg, "color")
  do
    local mkRow = Instance.new("Frame")
    mkRow.Name = "MenuKeyRow"
    mkRow.BackgroundTransparency = 1
    mkRow.BorderSizePixel = 0
    mkRow.Size = UDim2.new(1, -20, 0, 22)
    mkRow.Parent = _R[7].Box

    local mkLbl = Instance.new("TextLabel")
    mkLbl.Name = "Title"
    mkLbl.BackgroundTransparency = 1
    mkLbl.Font = Enum.Font.GothamSemibold
    mkLbl.Text = "Menu Toggle Key"
    mkLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    mkLbl.TextSize = 13
    mkLbl.TextXAlignment = Enum.TextXAlignment.Left
    mkLbl.Position = UDim2.new(0, 0, 0, 0)
    mkLbl.Size = UDim2.new(1, -130, 1, 0)
    mkLbl.Parent = mkRow

    local mkBtn = Instance.new("TextButton")
    mkBtn.Name = "MenuKeyButton"
    mkBtn.AutoButtonColor = false
    mkBtn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    mkBtn.BorderSizePixel = 0
    mkBtn.Font = Enum.Font.GothamBold
    mkBtn.TextColor3 = Color3.fromRGB(235, 240, 250)
    mkBtn.TextSize = 11
    mkBtn.Position = UDim2.new(1, -124, 0, 0)
    mkBtn.Size = UDim2.new(0, 124, 0, 22)
    mkBtn.Parent = mkRow
    local mkCorner = Instance.new("UICorner")
    mkCorner.CornerRadius = UDim.new(0, 4)
    mkCorner.Parent = mkBtn
    local mkStroke = Instance.new("UIStroke")
    mkStroke.Color = Color3.fromRGB(75, 95, 135)
    mkStroke.Thickness = 1
    mkStroke.Transparency = 0.45
    mkStroke.Parent = mkBtn

    local captureConn = nil
    local function stopCapture()
      if Atlas.State then
        Atlas.State.CapturingMenuKey = false
      end
      if captureConn then
        pcall(function() captureConn:Disconnect() end)
        captureConn = nil
      end
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
        pcall(function() Atlas.ConnectionManager:Cancel("menukey_capture") end)
      end
    end

    local function setMenuKeyLabel(keyName)
      local clean = (type(keyName) == "string" and keyName ~= "") and keyName or "RightControl"
      mkBtn.Text = "[ " .. clean .. " ]"
      mkBtn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    end

    setMenuKeyLabel(varsCfg.menukey)

    mkBtn.MouseButton1Click:Connect(function()
      if Atlas.State and Atlas.State.CapturingMenuKey then
        stopCapture()
        setMenuKeyLabel(varsCfg.menukey)
        return
      end
      if Atlas.State then
        Atlas.State.CapturingMenuKey = true
      end
      mkBtn.Text = "[ Press any key... ]"
      mkBtn.BackgroundColor3 = Color3.fromRGB(48, 86, 152)
      captureConn = Atlas.Services.UserInputService.InputBegan:Connect(function(input, _gameProcessed)
        if not (Atlas.State and Atlas.State.CapturingMenuKey) then
          stopCapture()
          return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
          return
        end
        if input.KeyCode == Enum.KeyCode.Escape then
          stopCapture()
          setMenuKeyLabel(varsCfg.menukey)
          return
        end
        if input.KeyCode == Enum.KeyCode.Unknown then
          return
        end
        local newName = input.KeyCode.Name
        varsCfg.menukey = newName
        stopCapture()
        setMenuKeyLabel(newName)
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          pcall(Atlas.Utils.SaveConfig)
        end
        if Atlas.UI and Atlas.UI.Notify then
          pcall(Atlas.UI.Notify, "Menu Toggle Key", "Bound to " .. newName)
        end
      end)
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
        Atlas.ConnectionManager:Add("menukey_capture", captureConn)
      end
    end)

    configUI.menukey = {
      Row = mkRow,
      Button = mkBtn,
      SetKey = setMenuKeyLabel,
    }
  end
  if _G.rainbow and not (type(_G.rainbow) ~= "number") then
    Atlas.ThreadManager:Cancel("rainbow")
    v171 = (function(_u1_1, _u1_2)
      return function()
        local i, item
        while task.wait() do
          _u1_1[1][_u1_1[2]] = Color3.fromHSV(os.clock() * _G.rainbow % 1, 1, 1)
          for i, item in ipairs(Atlas.UI.Elements.uicolor) do
            if item[3] then
              if _u1_2[1][_u1_2[2]] then
                item[1].BackgroundColor3 = _u1_1[1][_u1_1[2]]
              end
            else
              item[1].BackgroundColor3 = _u1_1[1][_u1_1[2]]
            end
          end
        end
        return
      end
    end)(_openUpv(_uv, _R, 16), _openUpv(_uv, _R, 15))
    Atlas.ThreadManager:Add("rainbow", v171)
    if _R[82] then
      Atlas.UI.Controls.ToggleFolder(_R[7], true)
    end
  elseif _R[82] then
    Atlas.UI.Controls.ToggleFolder(_R[7], true)
  end
  _closeUpv(_uv, _R, 15)
  _closeUpv(_uv, _R, 16)

  -- Section: Credits
  _R[15] = Atlas.UI.AddSection("Credits", tab, v14)
  Atlas.UI.AddLabel("Script by chris12089", _R[15])
  Atlas.UI.AddLabel("Dashboard by rosegoldisntgay", _R[15])
  Atlas.UI.AddLabel("Thanks to everyone who donated!", _R[15])
  _R[16] = function()
    setclipboard("discord.gg/atlasbss")
    Atlas.UI.Notify("Discord", "Copied the invite! (discord.gg/atlasbss)")
    return
  end
  Atlas.UI.AddButton("Copy Discord", _R[15], _R[16])
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(_R[15], true)
    return
  else
    return
  end
end
