-- ============================================================================
-- Atlas BSS :: ui/tabs/config.lua
-- UI Tab 9: Config (Movement, Tween Speed, Walk Speed, UI Theme/Colors, Presets, Credits)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv = _RT._toU32, _RT._openUpv, _RT._closeUpv

  local RESERVED_CONFIG_NAMES = {
    default = true,
    autoprog = true,
    manual_backup = true,
    session = true,
  }
  local WINDOWS_DEVICE_NAMES = {
    con = true, prn = true, aux = true, nul = true,
    com1 = true, com2 = true, com3 = true, com4 = true, com5 = true, com6 = true, com7 = true, com8 = true, com9 = true,
    lpt1 = true, lpt2 = true, lpt3 = true, lpt4 = true, lpt5 = true, lpt6 = true, lpt7 = true, lpt8 = true, lpt9 = true,
  }
  local ALLOWED_BG_EXTS = {
    png = true, jpg = true, jpeg = true, webp = true, bmp = true, gif = true,
  }

  local function sanitizeConfigName(raw, allowReserved)
    if type(raw) ~= "string" then
      return nil, "Invalid config name"
    end
    local name = string.match(raw, "^%s*(.-)%s*$")
    if not name or name == "" then
      return nil, "Invalid config name"
    end
    if #name > 50 then
      return nil, "Config name too long"
    end
    if string.find(name, "..", 1, true)
      or string.find(name, "[/\\:%*%?\"<>|%z\1-\31\127]")
      or string.sub(name, 1, 1) == "."
      or string.sub(name, -1) == "."
      or not string.match(name, "^[A-Za-z0-9 _%-()%.]+$")
    then
      return nil, "Invalid config name"
    end
    local lower = string.lower(name)
    local baseLower = string.match(lower, "^([^%.]+)") or lower
    if WINDOWS_DEVICE_NAMES[baseLower] then
      return nil, "Invalid config name"
    end
    if not allowReserved then
      if RESERVED_CONFIG_NAMES[lower] or string.sub(lower, -5) == ".json" then
        return nil, "Invalid config name"
      end
    end
    return name, nil
  end

  local function sanitizeUsername(raw)
    if type(raw) ~= "string" then
      return nil
    end
    local name = string.match(raw, "^%s*(.-)%s*$")
    if not name or #name < 1 or #name > 32 then
      return nil
    end
    if not string.match(name, "^[A-Za-z0-9_]+$") then
      return nil
    end
    return name
  end

  local function safeEnsureConfigDir()
    if type(isfolder) == "function" and type(makefolder) == "function" then
      local okF, exists = pcall(isfolder, "atlas1")
      if okF and not exists then
        pcall(makefolder, "atlas1")
      end
    end
  end

  local function safeIsFile(path)
    if type(isfile) ~= "function" then
      return false
    end
    local ok, res = pcall(isfile, path)
    return ok and res == true
  end

  local function safeReadFile(path)
    if type(readfile) ~= "function" then
      return nil, "Filesystem read unavailable"
    end
    local ok, data = pcall(readfile, path)
    if not ok or type(data) ~= "string" then
      return nil, type(data) == "string" and data or "Failed to read file"
    end
    return data, nil
  end

  local function safeWriteFile(path, content)
    if type(writefile) ~= "function" then
      return false, "Filesystem write unavailable"
    end
    safeEnsureConfigDir()
    local ok, err = pcall(writefile, path, content)
    if not ok then
      return false, type(err) == "string" and err or "Failed to write file"
    end
    return true, nil
  end

  local function safeDelFile(path)
    if type(delfile) ~= "function" then
      return false, "Filesystem delete unavailable"
    end
    local ok, err = pcall(delfile, path)
    if not ok then
      return false, type(err) == "string" and err or "Failed to delete file"
    end
    return true, nil
  end

  local function nextPresetName()
    local idx = 1
    while safeIsFile("atlas1/Preset " .. idx .. ".json") and idx < 10000 do
      idx = idx + 1
    end
    return "Preset " .. idx
  end

  local tab, tabBtn, v14, v17, v19, v20, v21, varsCfg, v27, onCreateConfig, configUI, v171
  configUI = {}
  Atlas.UI.Elements.config = configUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("Config", _toU32(0 --[[vm_key_Dp]] - 3763998119), "rbxassetid://10734950309", true)
  varsCfg = Atlas.Config.vars

  -- Section: Movement
  _R[7] = Atlas.UI.AddSection("Movement", tab)
  v21 = (function(_c1_1, _c1_2)
    local function setHazardCanTouch(canTouch)
      pcall(function()
        local decos = workspace:FindFirstChild("Decorations")
        local hall = decos and decos:FindFirstChild("Diamond Mask Hall")
        if hall then
          for _, item in ipairs(hall:GetChildren()) do
            if item:FindFirstChild("TouchInterest") then
              item.CanTouch = canTouch
            end
          end
        end
        local retro = workspace:FindFirstChild("RetroEvent")
        local portal = retro and retro:FindFirstChild("RetroChallengePortal")
        local trig = portal and portal:FindFirstChild("Trigger")
        if trig then
          trig.CanTouch = canTouch
        end
        local zone30 = decos and decos:FindFirstChild("30BeeZone")
        local pit = zone30 and zone30:FindFirstChild("Pit")
        if pit then
          pit.CanTouch = canTouch
        end
      end)
    end
    return function(p1, p2)
      if Atlas.State and Atlas.State.IsRunning and not Atlas.State.AutoProgSuppressCancel and p2 ~= p1 then
        if Atlas.TaskManager and Atlas.TaskManager.context then
          Atlas.TaskManager.context.cancelled = true
        end
      end
      local isWalk = (p1 == "Walk")
      if _c1_1.cannon and _c1_1.cannon.Instance then
        _c1_1.cannon.Instance.Visible = isWalk
      end
      if _c1_1.jumpshortcuts and _c1_1.jumpshortcuts.Instance then
        _c1_1.jumpshortcuts.Instance.Visible = isWalk
      end
      if _c1_1.tweenspeed and _c1_1.tweenspeed.Instance then
        _c1_1.tweenspeed.Instance.Visible = not isWalk
      end
      Atlas.UI.Controls.RefreshFolder(_c1_2)
      pcall(function() UserSettings().GameSettings.TouchCameraMovementMode = Enum.TouchCameraMovementMode.Classic end)
      local gate15 = workspace:FindFirstChild("Gates") and workspace.Gates:FindFirstChild("15 Bee Gate")
      if gate15 then
        local gFrame = gate15:FindFirstChild("Frame")
        if gFrame then
          gFrame.CanCollide = false
        end
      end
      if p1 == "Tween" then
        setHazardCanTouch(false)
      elseif p2 == "Tween" and p1 == "Walk" then
        setHazardCanTouch(true)
      end
    end
  end)(configUI, _R[7])
  configUI.movement = Atlas.UI.AddDropdown("Movement", _R[7], { "Tween", "Walk" }, nil, v21, varsCfg, "movement", { Width = 250 })
  _R[8] = nil
  v21 = (function(_u1_1)
    return function(p1)
      local navPortals = Atlas.Data and Atlas.Data.NavPortals
      local navNodes = Atlas.Data and Atlas.Data.NavNodes
      if type(navPortals) ~= "table" or type(navNodes) ~= "table" then
        return
      end
      if p1 and not _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = true
        for k, v in pairs(navPortals) do
          if type(navNodes[k]) == "table" and type(v) == "table" then
            for k3, v3 in pairs(v) do
              navNodes[k][k3] = v3
            end
          end
        end
      elseif not p1 and _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = nil
        for k2, v2 in pairs(navPortals) do
          if type(navNodes[k2]) == "table" and type(v2) == "table" then
            for k4 in pairs(v2) do
              navNodes[k2][k4] = nil
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 8))
  configUI.cannon = Atlas.UI.AddToggle("Use Red Cannon", _R[7], v21, varsCfg, "cannon")
  _R[9] = nil
  v21 = (function(_u1_1, _c1_2)
    return function(p1)
      local navNodes = Atlas.Data and Atlas.Data.NavNodes
      local jumpMap = _R[115]
      if p1 then
        if _u1_1[1][_u1_1[2]] then
          return
        end
        if not (Atlas.Player and Atlas.Player.Humanoid) or Atlas.Player.Humanoid.JumpPower < 75 then
          Atlas.UI.Controls.ToggleSwitch(_c1_2.jumpshortcuts, false)
          Atlas.UI.Notify("Jump Shortcuts", "Your jump power is too low")
          return
        end
        _u1_1[1][_u1_1[2]] = true
        if type(jumpMap) == "table" and type(navNodes) == "table" then
          for k, v in pairs(jumpMap) do
            if type(navNodes[k]) == "table" and type(v) == "table" then
              for k2, v2 in pairs(v) do
                navNodes[k][k2] = v2
              end
            end
          end
        end
        return
      end
      if _u1_1[1][_u1_1[2]] then
        _u1_1[1][_u1_1[2]] = nil
        if type(jumpMap) == "table" and type(navNodes) == "table" then
          for k3, v3 in pairs(jumpMap) do
            if type(navNodes[k3]) == "table" and type(v3) == "table" then
              for k4 in pairs(v3) do
                navNodes[k3][k4] = nil
              end
            end
          end
        end
      end
    end
  end)(_openUpv(_uv, _R, 9), configUI)
  configUI.jumpshortcuts = Atlas.UI.AddToggle("Use Jump Shortcuts", _R[7], v21, varsCfg, "jumpshortcuts")
  v21 = (function(_c1_1)
    return function(p1)
      if p1 then
        if Atlas.ThreadManager:Get("walkspeed") then
          return
        end
        Atlas.ThreadManager:Add("walkspeed", function()
          while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(0.1) do
            local hum = Atlas.Player and Atlas.Player.Humanoid
            if Atlas.State.IsRunning and hum then
              local baseWs = tonumber(_c1_1.walkspeed)
              if baseWs then
                if _c1_1.smartws and _c1_1.outsidefield and Atlas.TaskManager and Atlas.TaskManager.status ~= "farm" then
                  local targetWs = tonumber(_c1_1.walkspeed2) or baseWs
                  if hum.WalkSpeed < targetWs then
                    hum.WalkSpeed = targetWs
                  end
                elseif hum.WalkSpeed < baseWs then
                  hum.WalkSpeed = baseWs
                end
              end
            end
          end
        end)
        return
      end
      Atlas.ThreadManager:Cancel("walkspeed")
    end
  end)(varsCfg)
  configUI.wsenabled = Atlas.UI.AddToggle("Enable Walk Speed", _R[7], v21, varsCfg, "wsenabled")
  v21 = (function(_c1_1, _c1_2)
    return function(p1)
      if _c1_1.walkspeed and _c1_1.walkspeed.Text then
        _c1_1.walkspeed.Text.Text = "   " .. (p1 and "Minimum Walk Speed" or "Walk Speed")
      end
      if _c1_1.walkspeed2 and _c1_1.walkspeed2.Instance then _c1_1.walkspeed2.Instance.Visible = p1 end
      if _c1_1.outsidefield and _c1_1.outsidefield.Instance then _c1_1.outsidefield.Instance.Visible = p1 end
      if _c1_1.smartcombo and _c1_1.smartcombo.Instance then _c1_1.smartcombo.Instance.Visible = p1 end
      if _c1_1.smartcoconut and _c1_1.smartcoconut.Instance then _c1_1.smartcoconut.Instance.Visible = p1 end
      if _c1_1.smartshower and _c1_1.smartshower.Instance then _c1_1.smartshower.Instance.Visible = p1 end
      Atlas.UI.Controls.RefreshFolder(_c1_2)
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
    local speed = tonumber(p1)
    if not speed then
      return
    end
    local alignPosition = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP:FindFirstChild("AlignPosition")
    if alignPosition then
      alignPosition.MaxVelocity = speed * 10
    end
  end
  v21 = _G.unlocktween and 40 or 12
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
      local clean = sanitizeConfigName(p1, true)
      if clean then
        _u1_1[1][_u1_1[2]] = clean
      end
    end
  end)(_openUpv(_uv, _R, 8))
  _R[16] = Atlas.UI.AddDropdown("Selected Config", _R[15], nil, nil, v21)
  configUI.config = _R[16]
  v27 = (function(_u1_1)
    return function(p1)
      local cleanUser = sanitizeUsername(p1)
      if not cleanUser then
        Atlas.UI.Notify("Config", "Invalid username")
        return
      end
      local selName = sanitizeConfigName(_u1_1[1][_u1_1[2]], true)
      if not selName or not safeIsFile("atlas1/" .. selName .. ".json") then
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
      local okW, errW = safeWriteFile("atlas1-" .. cleanUser .. ".json", selName .. ".json")
      if okW then
        Atlas.UI.Notify("Config", "Set autoload for " .. cleanUser .. " to " .. selName)
      else
        Atlas.UI.Notify("Config Error", errW or "Failed to save autoload")
      end
    end
  end)(_openUpv(_uv, _R, 8))
  v17 = bit32.bnot(bit32.bxor(_R[5], 30383050))
  v19 = bit32.bnot(_R[73])
  Atlas.UI.AddTextBox("Autoload For Username", _toU32(_toU32(bit32.band(bit32.band(bit32.band(670181040, 4294967295), 65535) * bit32.band(bit32.band(4294967295, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(670181040, 4294967295), 65535) * bit32.rshift(bit32.band(4294967295, 4294967295), 16) + bit32.rshift(bit32.band(670181040, 4294967295), 16) * bit32.band(bit32.band(4294967295, 4294967295), 65535), 65535), 16), 4294967295)) + (_toU32(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * bit32.band(bit32.band(_R[5], 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * bit32.rshift(bit32.band(_R[5], 4294967295), 16) + bit32.rshift(bit32.band(2147483648, 4294967295), 16) * bit32.band(bit32.band(_R[5], 4294967295), 65535), 65535), 16), 4294967295)) + _toU32(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * 39882 + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483648, 4294967295), 65535) * 463 + bit32.rshift(bit32.band(2147483648, 4294967295), 16) * 39882, 65535), 16), 4294967295))) + (_toU32(bit32.band(bit32.band(bit32.band(2147483647, 4294967295), 65535) * bit32.band(bit32.band(v17, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(2147483647, 4294967295), 65535) * bit32.rshift(bit32.band(v17, 4294967295), 16) + bit32.rshift(bit32.band(2147483647, 4294967295), 16) * bit32.band(bit32.band(v17, 4294967295), 65535), 65535), 16), 4294967295)) + (_toU32(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.band(bit32.band(_R[73], 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.rshift(bit32.band(_R[73], 4294967295), 16) + bit32.rshift(bit32.band(1477302609, 4294967295), 16) * bit32.band(bit32.band(_R[73], 4294967295), 65535), 65535), 16), 4294967295)) + _toU32(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.band(bit32.band(v19, 4294967295), 65535) + bit32.lshift(bit32.band(bit32.band(bit32.band(1477302609, 4294967295), 65535) * bit32.rshift(bit32.band(v19, 4294967295), 16) + bit32.rshift(bit32.band(1477302609, 4294967295), 16) * bit32.band(bit32.band(v19, 4294967295), 65535), 65535), 16), 4294967295))))), _R[15], v27, nil, nil, { Clear = true, Size = 200 })
  v27 = (function(_u1_1, _c1_2, _c1_3)
    return function(p1)
      local newName, nameErr = sanitizeConfigName(p1, false)
      if not newName then
        Atlas.UI.Notify("Config", nameErr or "Invalid config name")
        return
      end
      local oldName = sanitizeConfigName(_u1_1[1][_u1_1[2]], false)
      if not oldName then
        Atlas.UI.Notify("Config", "Cannot rename this config")
        return
      end
      if string.lower(newName) == string.lower(oldName) then
        Atlas.UI.Notify("Config", "Config already has that name")
        return
      end
      local oldPath = "atlas1/" .. oldName .. ".json"
      local newPath = "atlas1/" .. newName .. ".json"
      if not safeIsFile(oldPath) then
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
      if safeIsFile(newPath) then
        Atlas.UI.Notify("Config", "A config with that name already exists")
        return
      end
      local rawData, readErr = safeReadFile(oldPath)
      if not rawData then
        Atlas.UI.Notify("Config Error", readErr or "Failed to read config")
        return
      end
      local okW, writeErr = safeWriteFile(newPath, rawData)
      if not okW then
        Atlas.UI.Notify("Config Error", writeErr or "Failed to rename config")
        return
      end
      safeDelFile(oldPath)
      Atlas.UI.Controls.ToggleDropdown(_c1_2, _c1_3, false)
      Atlas.UI.Controls.RemoveDropdownItem(_c1_2, oldName)
      Atlas.UI.Controls.AddDropdownItem(_c1_2, _c1_3, newName)
      if Atlas.State.ConfigName == oldName then
        Atlas.State.ConfigName = newName
        local lpName = Atlas.Player and Atlas.Player.LocalPlayer and sanitizeUsername(Atlas.Player.LocalPlayer.Name)
        if lpName then
          safeWriteFile("atlas1-" .. lpName .. ".json", newName .. ".json")
        end
      end
      _u1_1[1][_u1_1[2]] = newName
      Atlas.UI.Controls.SetDropdown(_c1_2, newName)
      Atlas.UI.Notify("Config", "Renamed config to " .. newName)
    end
  end)(_openUpv(_uv, _R, 8), _R[16], _R[15])
  Atlas.UI.AddTextBox("Rename Config", bit32.bxor(_R[1], 2350035167), _R[15], v27, nil, nil, { Clear = true, Size = 200 })
  v20 = (function(_u1_1)
    return function()
      local selName = sanitizeConfigName(_u1_1[1][_u1_1[2]], true)
      if not selName or not safeIsFile("atlas1/" .. selName .. ".json") then
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
      local rawData, readErr = safeReadFile("atlas1/" .. selName .. ".json")
      if not rawData then
        Atlas.UI.Notify("Config Error", readErr or "Failed to read config")
        return
      end
      local ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, rawData)
      if not ok or type(res) ~= "table" then
        Atlas.UI.Notify("Config Error", (not ok and type(res) == "string") and res or "Failed to load config")
        return
      end
      if type(res.webhook) == "table" then
        table.clear(res.webhook)
      end
      if type(res.detected) == "table" then
        table.clear(res.detected)
      end
      if type(res.toys) == "table" then
        res.toys.stickers1 = false
        res.toys.stickers2 = false
      end
      local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, res)
      if not okEnc or type(encoded) ~= "string" then
        Atlas.UI.Notify("Config Error", "Failed to encode config")
        return
      end
      if type(setclipboard) ~= "function" then
        Atlas.UI.Notify("Config Error", "Clipboard is not available")
        return
      end
      local okClip = pcall(setclipboard, encoded)
      if okClip then
        Atlas.UI.Notify("Config", "Exported config " .. selName .. " to clipboard")
      else
        Atlas.UI.Notify("Config Error", "Failed to copy config to clipboard")
      end
    end
  end)(_openUpv(_uv, _R, 8))
  Atlas.UI.AddButton("Export Config To Clipboard", _R[15], v20)
  v20 = (function(_u1_1, _u1_2, _c1_3, _c1_4)
    return function()
      local selName = sanitizeConfigName(_u1_1[1][_u1_1[2]], false)
      if not selName then
        Atlas.UI.Notify("Config", "Cannot delete this config")
        return
      end
      local path = "atlas1/" .. selName .. ".json"
      if not safeIsFile(path) then
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
      if Atlas.State.ConfigName == selName then
        Atlas.UI.Notify("Config", "Cannot delete currently loaded config")
        return
      end
      local pending = _u1_2[1][_u1_2[2]]
      if type(pending) == "table" and pending.name == selName and (os.clock() - pending.ts) <= 5 then
        _u1_2[1][_u1_2[2]] = nil
        local okDel, delErr = safeDelFile(path)
        if not okDel then
          Atlas.UI.Notify("Config Error", delErr or "Failed to delete config")
          return
        end
        Atlas.UI.Controls.ToggleDropdown(_c1_3, _c1_4, false)
        Atlas.UI.Controls.RemoveDropdownItem(_c1_3, selName)
        Atlas.UI.Notify("Config", "Deleted config " .. selName)
        Atlas.UI.Controls.SetDropdown(_c1_3, Atlas.State.ConfigName)
      else
        _u1_2[1][_u1_2[2]] = { name = selName, ts = os.clock() }
        Atlas.UI.Notify("Config Warning", "Are you sure you want to delete\nconfig " .. selName .. "?")
      end
    end
  end)(_openUpv(_uv, _R, 8), _openUpv(_uv, _R, 7), _R[16], _R[15])
  Atlas.UI.AddButton("Delete Config", _R[15], v20)
  v20 = (function(_u1_1)
    return function()
      local selName = sanitizeConfigName(_u1_1[1][_u1_1[2]], true)
      if not selName or not safeIsFile("atlas1/" .. selName .. ".json") then
        Atlas.UI.Notify("Config", "Config not found")
        return
      end
      if Atlas.State.ConfigName == selName then
        Atlas.UI.Notify("Config", "Config " .. selName .. " is already loaded")
        return
      end
      local targetFile = selName .. ".json"
      local defRaw, defReadErr = safeReadFile("atlas1/default.json")
      if not defRaw then
        Atlas.UI.Notify("Config Error", defReadErr or "Failed to load default config")
        return
      end
      local okDef, resDef = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, defRaw)
      if not okDef or type(resDef) ~= "table" then
        Atlas.UI.Notify("Config Error", (not okDef and type(resDef) == "string") and resDef or "Failed to load default config")
        return
      end
      local cfgRaw, cfgReadErr = safeReadFile("atlas1/" .. targetFile)
      if not cfgRaw then
        Atlas.UI.Notify("Config Error", cfgReadErr or "Failed to load config")
        return
      end
      local okCfg, resCfg = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, cfgRaw)
      if not okCfg or type(resCfg) ~= "table" then
        Atlas.UI.Notify("Config Error", (not okCfg and type(resCfg) == "string") and resCfg or "Failed to load config")
        return
      end
      if Atlas.State.AutoProgLocked or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
        if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.Disable then
          pcall(Atlas.Features.AutoProg.Disable, true)
        end
        Atlas.State.AutoProgLocked = false
        if Atlas.Config.autoprog then
          Atlas.Config.autoprog.enabled = false
        end
      end
      Atlas.Utils.MergeConfig(resDef)
      Atlas.Utils.MergeConfig(resCfg)
      Atlas.State.ConfigName = selName
      local lpName = Atlas.Player and Atlas.Player.LocalPlayer and sanitizeUsername(Atlas.Player.LocalPlayer.Name)
      if lpName then
        safeWriteFile("atlas1-" .. lpName .. ".json", targetFile)
      end
      local okApply, resApply = pcall(Atlas.ConfigApply, Atlas.UI.Elements)
      if okApply then
        Atlas.UI.Notify("Config", "Loaded config " .. selName)
      else
        Atlas.UI.Notify("Config Error", type(resApply) == "string" and resApply or "Failed to load config")
      end
    end
  end)(_openUpv(_uv, _R, 8))
  Atlas.UI.AddButton("Load Config", _R[15], v20)
  Atlas.UI.AddDivider(_R[15], 10)
  onCreateConfig = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 == "Blue" then
        Atlas.UI.Notify("Config", "Blue config is currently unavailable")
        return
      elseif p1 == "Red" then
        Atlas.UI.Notify("Config", "Red config is currently unavailable")
        return
      elseif p1 ~= "Default" then
        return
      end
      local defRaw = safeReadFile("atlas1/default.json")
      if not defRaw then
        local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config)
        if okEnc and type(encoded) == "string" then
          defRaw = encoded
        else
          Atlas.UI.Notify("Config Error", "Default config template not found")
          return
        end
      end
      local presetName = nextPresetName()
      local okW, errW = safeWriteFile("atlas1/" .. presetName .. ".json", defRaw)
      if not okW then
        Atlas.UI.Notify("Config Error", errW or "Failed to create config")
        return
      end
      Atlas.UI.Controls.AddDropdownItem(_c1_1, _c1_2, presetName)
      Atlas.UI.Notify("Config", "Created config " .. presetName)
    end
  end)(_R[16], _R[15])
  Atlas.UI.AddDropdown("Create Config", _R[15], { "Default", "Blue", "Red" }, nil, onCreateConfig, nil, nil, { Clear = true })
  v27 = (function(_c1_1, _c1_2)
    return function(p1)
      if type(p1) ~= "string" or p1 == "" or #p1 > 524288 or not string.find(p1, "{", 1, true) or not string.find(p1, "}", 1, true) then
        Atlas.UI.Notify("Config", "Invalid config data")
        return
      end
      local ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, p1)
      if not ok or type(res) ~= "table" or #res > 0 then
        if not ok then
          warn(res)
        end
        Atlas.UI.Notify("Config Error", "Failed to import config")
        return
      end
      res.webhook = nil
      res.detected = nil
      if type(res.toys) == "table" then
        res.toys.stickers1 = nil
        res.toys.stickers2 = nil
      end
      local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, res)
      if not okEnc or type(encoded) ~= "string" then
        Atlas.UI.Notify("Config Error", "Failed to import config")
        return
      end
      local presetName = nextPresetName()
      local okW, errW = safeWriteFile("atlas1/" .. presetName .. ".json", encoded)
      if not okW then
        Atlas.UI.Notify("Config Error", errW or "Failed to save imported config")
        return
      end
      Atlas.UI.Controls.AddDropdownItem(_c1_1, _c1_2, presetName)
      Atlas.UI.Notify("Config", "Imported config as " .. presetName)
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
    if Atlas.UI.MainFrame and Atlas.UI.MainFrame:FindFirstChild("Bar") and Atlas.UI.MainFrame.Bar:FindFirstChild("TextLabel") then
      Atlas.UI.MainFrame.Bar.TextLabel.Text = tostring(p1 or "")
    end
  end
  configUI.title = Atlas.UI.AddTextBox("Window Title", 0 --[[vm_key_m]] - 1274325993, _R[7], v21, varsCfg, "title", { Size = 200 })
  _R[15] = nil
  _R[16] = Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
  v21 = (function(_u1_1, _u1_2)
    return function(p1)
      local src = type(p1) == "string" and string.match(p1, "^%s*(.-)%s*$") or ""
      local imgUri = ""
      if src ~= "" then
        if string.match(src, "^https?://") then
          if Atlas.Utils and Atlas.Utils.HttpRequest then
            local body = Atlas.Utils.HttpRequest({ Method = "GET", Url = src }, "Failed to download image:")
            if type(body) == "string" and #body > 0 and #body <= 10485760 then
              local bgPath = "atlas1/bg_temp.png"
              if safeWriteFile(bgPath, body) and type(getcustomasset) == "function" then
                local okA, asset = pcall(getcustomasset, bgPath)
                if okA and type(asset) == "string" then
                  imgUri = asset
                end
              end
            end
          end
        elseif string.match(src, "^rbxassetid://%d+$") or string.match(src, "^rbxthumb://") or string.match(src, "^rbxasset://") then
          imgUri = src
        elseif string.find(src, ".", 1, true) then
          local hasBad = string.find(src, "..", 1, true)
            or string.find(src, "[/\\:%*%?\"<>|%z\1-\31\127]")
          local ext = string.match(src, "%.([A-Za-z0-9]+)$")
          if not hasBad and ext and ALLOWED_BG_EXTS[string.lower(ext)] and safeIsFile(src) and type(getcustomasset) == "function" then
            local okA, asset = pcall(getcustomasset, src)
            if okA and type(asset) == "string" then
              imgUri = asset
            end
          elseif hasBad then
            Atlas.UI.Notify("Config", "Invalid background image path")
          end
        end
      end
      if Atlas.UI.MainFrame then
        Atlas.UI.MainFrame.Image = imgUri
        if Atlas.UI.MainFrame:FindFirstChild("Frame") then
          Atlas.UI.MainFrame.Frame.BackgroundTransparency = (imgUri ~= "") and 0.5 or 1
        end
      end
      local hasBg = (imgUri ~= "")
      _u1_1[1][_u1_1[2]] = hasBg
      for k, v in pairs(Atlas.UI.Templates) do
        if type(k) == "string" and string.find(k, "Tab", 1, true) and type(v) == "table" and v.Frame then
          for _, v3 in ipairs(v.Frame:GetChildren()) do
            if v3.Name == "Frame" then
              v3.BackgroundTransparency = hasBg and 0.4 or 1
            end
          end
        end
      end
      for _, item in ipairs(Atlas.UI.Elements.uicolor) do
        if item and item[3] and item[1] and item[1].Parent ~= nil then
          item[1].BackgroundColor3 = (hasBg and _u1_2[1][_u1_2[2]]) or item[2]
        end
      end
    end
  end)(_openUpv(_uv, _R, 15), _openUpv(_uv, _R, 16))
  configUI.background = Atlas.UI.AddTextBox("Window Background", bit32.bxor(_R[5], 30383050), _R[7], v21, varsCfg, "background", { Size = 200 })
  v21 = function(p1)
    local scaleVal = tonumber(p1)
    if not scaleVal or scaleVal ~= scaleVal or math.abs(scaleVal) == math.huge then
      scaleVal = 1
    end
    scaleVal = math.clamp(scaleVal, 0.8, 2)
    if Atlas.UI.MainFrame then
      local uIScale = Atlas.UI.MainFrame:FindFirstChild("UIScale")
      if not uIScale then
        uIScale = Instance.new("UIScale")
        uIScale.Parent = Atlas.UI.MainFrame
      end
      uIScale.Scale = scaleVal
    end
    if Atlas.UI.Console and Atlas.UI.Console.main then
      local uIScale2 = Atlas.UI.Console.main:FindFirstChild("UIScale")
      if not uIScale2 then
        uIScale2 = Instance.new("UIScale")
        uIScale2.Parent = Atlas.UI.Console.main
      end
      uIScale2.Scale = scaleVal
    end
  end
  configUI.scale = Atlas.UI.AddTextBox("Window Scale", bit32.bxor(_R[1], 2350035167), _R[7], v21, varsCfg, "scale", { Size = 200, Number = true, Clear = true })
  v21 = (function(_u1_1, _u1_2)
    return function(p1)
      local col = p1 or Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)
      _u1_1[1][_u1_1[2]] = col
      for _, item in ipairs(Atlas.UI.Elements.uicolor) do
        if item and item[1] and item[1].Parent ~= nil then
          if not item[3] or _u1_2[1][_u1_2[2]] then
            item[1].BackgroundColor3 = col
          end
        end
      end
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
  if type(_G.rainbow) == "number" then
    Atlas.ThreadManager:Cancel("rainbow")
    v171 = (function(_u1_1, _u1_2)
      return function()
        while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait() do
          local rate = tonumber(_G.rainbow)
          if not rate then
            return
          end
          local col = Color3.fromHSV((os.clock() * rate) % 1, 1, 1)
          _u1_1[1][_u1_1[2]] = col
          for _, item in ipairs(Atlas.UI.Elements.uicolor) do
            if item and item[1] and item[1].Parent ~= nil then
              if not item[3] or _u1_2[1][_u1_2[2]] then
                item[1].BackgroundColor3 = col
              end
            end
          end
        end
      end
    end)(_openUpv(_uv, _R, 16), _openUpv(_uv, _R, 15))
    Atlas.ThreadManager:Add("rainbow", v171)
  end
  if _R[82] then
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
    if type(setclipboard) == "function" then
      pcall(setclipboard, "discord.gg/atlasbss")
    end
    Atlas.UI.Notify("Discord", "Copied the invite! (discord.gg/atlasbss)")
  end
  Atlas.UI.AddButton("Copy Discord", _R[15], _R[16])
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(_R[15], true)
  end
end
