-- ============================================================================
-- Atlas BSS :: ui/tabs/config.lua
-- UI Tab 10: Config — Atlas Glass UI v4 (Sub-Tabs: Profiles & Import, Movement, Appearance, Credits)
-- ============================================================================

return function(Atlas)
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
    if Atlas.Utils and type(Atlas.Utils.SanitizeConfigName) == "function" then
      local name, err = Atlas.Utils.SanitizeConfigName(raw, allowReserved)
      if not name then
        return nil, err or "Invalid config name"
      end
      return name, nil
    end
    if type(raw) ~= "string" then
      return nil, "Invalid config name"
    end
    local name = string.match(raw, "^%s*(.-)%s*$")
    if not name or name == "" then
      return nil, "Invalid config name"
    end
    if #name > 80 then
      return nil, "Config name too long"
    end
    if string.find(name, "..", 1, true)
      or string.find(name, "[/\\:%*%?\"<>|%z\1-\31\127]")
      or string.sub(name, 1, 1) == "."
      or string.sub(name, -1) == "."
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

  local T = (Atlas.UI and Atlas.UI.Theme) or {}
  local Icons = Atlas.UI and Atlas.UI.Icons

  local configUI = {}
  Atlas.UI.Elements.config = configUI

  local _, tabRec = Atlas.UI.AddTab("Config", 10, (Icons and Icons.Ids and Icons.Ids.config) or "rbxassetid://10734950309", true)
  local profCol1 = tabRec.AddSubTab("Profiles & Import", "folder", true)
  local moveCol1 = tabRec.AddSubTab("Movement", "wind", false)
  local appCol1, appCol2 = tabRec.AddSubTab("Appearance", "palette", false)
  local credCol1 = tabRec.AddSubTab("Credits", "award", false)
  local varsCfg = Atlas.Config.vars

  -- === Sub-Tab 2 (Movement): Movement ===
  local moveSec = Atlas.UI.AddSection("Movement", moveCol1, nil, { Icon = "wind" })

  local function setHazardCanTouch(canTouch)
    if Atlas.Movement and type(Atlas.Movement.SetHazardCanTouch) == "function" then
      Atlas.Movement.SetHazardCanTouch(canTouch)
      return
    end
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

  configUI.movement = Atlas.UI.AddDropdown("Movement", moveSec, { "Tween", "Walk" }, nil, function(newMode, oldMode)
    if Atlas.State and Atlas.State.IsRunning and not Atlas.State.AutoProgSuppressCancel and oldMode ~= newMode then
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
    end
    local isWalk = (newMode == "Walk")
    if configUI.cannon and configUI.cannon.Instance then
      configUI.cannon.Instance.Visible = isWalk
    end
    if configUI.jumpshortcuts and configUI.jumpshortcuts.Instance then
      configUI.jumpshortcuts.Instance.Visible = isWalk
    end
    if configUI.tweenspeed and configUI.tweenspeed.Instance then
      configUI.tweenspeed.Instance.Visible = not isWalk
    end
    Atlas.UI.Controls.RefreshFolder(moveSec)
    pcall(function() UserSettings().GameSettings.TouchCameraMovementMode = Enum.TouchCameraMovementMode.Classic end)
    local gates = workspace:FindFirstChild("Gates")
    local gate15 = gates and gates:FindFirstChild("15 Bee Gate")
    if gate15 then
      local gFrame = gate15:FindFirstChild("Frame")
      if gFrame then
        gFrame.CanCollide = false
      end
    end
    if newMode == "Tween" then
      setHazardCanTouch(false)
    elseif oldMode == "Tween" and newMode == "Walk" then
      setHazardCanTouch(true)
    end
  end, varsCfg, "movement")

  local cannonApplied = false
  configUI.cannon = Atlas.UI.AddToggle("Use Red Cannon", moveSec, function(enabled)
    local navPortals = Atlas.Data and Atlas.Data.NavPortals
    local navNodes = Atlas.Data and Atlas.Data.NavNodes
    if type(navPortals) ~= "table" or type(navNodes) ~= "table" then
      return
    end
    if enabled and not cannonApplied then
      cannonApplied = true
      for nodeId, edges in pairs(navPortals) do
        if type(navNodes[nodeId]) == "table" and type(edges) == "table" then
          for targetId, edgeCost in pairs(edges) do
            navNodes[nodeId][targetId] = edgeCost
          end
        end
      end
    elseif not enabled and cannonApplied then
      cannonApplied = false
      for nodeId, edges in pairs(navPortals) do
        if type(navNodes[nodeId]) == "table" and type(edges) == "table" then
          for targetId in pairs(edges) do
            navNodes[nodeId][targetId] = nil
          end
        end
      end
    end
  end, varsCfg, "cannon")

  local jumpShortcutsApplied = false
  configUI.jumpshortcuts = Atlas.UI.AddToggle("Use Jump Shortcuts", moveSec, function(enabled)
    local navNodes = Atlas.Data and Atlas.Data.NavNodes
    local jumpMap = Atlas._R and Atlas._R[115]
    if enabled then
      if jumpShortcutsApplied then
        return
      end
      if not (Atlas.Player and Atlas.Player.Humanoid) or Atlas.Player.Humanoid.JumpPower < 75 then
        Atlas.UI.Controls.ToggleSwitch(configUI.jumpshortcuts, false)
        Atlas.UI.Notify("Jump Shortcuts", "Your jump power is too low")
        return
      end
      jumpShortcutsApplied = true
      if type(jumpMap) == "table" and type(navNodes) == "table" then
        for nodeId, edges in pairs(jumpMap) do
          if type(navNodes[nodeId]) == "table" and type(edges) == "table" then
            for targetId, edgeCost in pairs(edges) do
              navNodes[nodeId][targetId] = edgeCost
            end
          end
        end
      end
      return
    end
    if jumpShortcutsApplied then
      jumpShortcutsApplied = false
      if type(jumpMap) == "table" and type(navNodes) == "table" then
        for nodeId, edges in pairs(jumpMap) do
          if type(navNodes[nodeId]) == "table" and type(edges) == "table" then
            for targetId in pairs(edges) do
              navNodes[nodeId][targetId] = nil
            end
          end
        end
      end
    end
  end, varsCfg, "jumpshortcuts")

  configUI.wsenabled = Atlas.UI.AddToggle("Enable Walk Speed", moveSec, function(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("walkspeed") then
        return
      end
      Atlas.ThreadManager:Add("walkspeed", function()
        local lastAppliedWs = nil
        local prevTargetWs = nil
        local wasBraked = false
        while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(0.05) do
          local hum = Atlas.Player and Atlas.Player.Humanoid
          if Atlas.State.IsRunning and hum then
            local baseWs = tonumber(varsCfg.walkspeed)
            if baseWs then
              local targetWs = baseWs
              if varsCfg.smartws then
                if varsCfg.outsidefield and Atlas.TaskManager and Atlas.TaskManager.status ~= "farm" then
                  targetWs = tonumber(varsCfg.walkspeed2) or baseWs
                end
                local boostUntil = Atlas.State._smartWsBoostUntil
                local boostTarget = tonumber(Atlas.State._smartWsTarget)
                if boostUntil and boostTarget then
                  if os.clock() < boostUntil then
                    targetWs = math.max(targetWs, boostTarget)
                  else
                    Atlas.State._smartWsBoostUntil = nil
                    Atlas.State._smartWsTarget = nil
                  end
                end
              end
              Atlas.State._targetWalkSpeed = targetWs
              local brakeCap = Atlas.State and Atlas.State._tokenBrakeSpeed
              local isBraked = (type(brakeCap) == "number" and brakeCap > 0 and brakeCap < targetWs)
              local desiredWs = isBraked and brakeCap or targetWs
              local curWs = hum.WalkSpeed
              local shouldApply = (curWs < desiredWs)
                or (isBraked and curWs > desiredWs + 0.05)
                or (prevTargetWs ~= nil and targetWs < prevTargetWs and curWs > desiredWs + 0.05)
                or (wasBraked and not isBraked and math.abs(curWs - desiredWs) > 0.05)
                or (lastAppliedWs and math.abs(curWs - lastAppliedWs) < 0.05 and desiredWs < lastAppliedWs)
              if shouldApply then
                hum.WalkSpeed = desiredWs
                lastAppliedWs = desiredWs
              end
              prevTargetWs = targetWs
              wasBraked = isBraked
            end
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("walkspeed")
  end, varsCfg, "wsenabled")

  configUI.antiglide = Atlas.UI.AddToggle("Anti Glide", moveSec, function(enabled)
    if Atlas.Movement and type(Atlas.Movement.SetAntiGlide) == "function" then
      Atlas.Movement.SetAntiGlide(enabled == true)
    end
  end, varsCfg, "antiglide", { Tooltip = "Eliminates ground sliding/overshoot at high Walk Speed (up to 200)" })

  configUI.smartws = Atlas.UI.AddToggle("Smart Walk Speed", moveSec, function(enabled)
    local nextLabel = enabled and "Minimum Walk Speed" or "Walk Speed"
    if configUI.walkspeed then
      if configUI.walkspeed.Text and type(configUI.walkspeed.Text) ~= "string" then
        pcall(function() configUI.walkspeed.Text.Text = nextLabel end)
      elseif configUI.walkspeed.Title then
        pcall(function() configUI.walkspeed.Title.Text = nextLabel end)
      end
    end
    if configUI.walkspeed2 and configUI.walkspeed2.Instance then configUI.walkspeed2.Instance.Visible = enabled end
    if configUI.outsidefield and configUI.outsidefield.Instance then configUI.outsidefield.Instance.Visible = enabled end
    if configUI.smartcombo and configUI.smartcombo.Instance then configUI.smartcombo.Instance.Visible = enabled end
    if configUI.smartcoconut and configUI.smartcoconut.Instance then configUI.smartcoconut.Instance.Visible = enabled end
    if configUI.smartshower and configUI.smartshower.Instance then configUI.smartshower.Instance.Visible = enabled end
    Atlas.UI.Controls.RefreshFolder(moveSec)
  end, varsCfg, "smartws")

  configUI.outsidefield = Atlas.UI.AddToggle("Max Speed Outside Of Field", moveSec, nil, varsCfg, "outsidefield", { Icon = Icons and Icons.Ids.subitem or "rbxassetid://10709812485" })
  configUI.smartcombo = Atlas.UI.AddToggle("Combo Coconuts", moveSec, nil, varsCfg, "smartcombo", { Icon = Icons and Icons.Ids.subitem or "rbxassetid://10709812485" })
  configUI.smartcoconut = Atlas.UI.AddToggle("Coconuts", moveSec, nil, varsCfg, "smartcoconut", { Icon = Icons and Icons.Ids.subitem or "rbxassetid://10709812485" })
  configUI.smartshower = Atlas.UI.AddToggle("Showers", moveSec, nil, varsCfg, "smartshower", { Icon = Icons and Icons.Ids.subitem or "rbxassetid://10709812485" })
  configUI.walkspeed = Atlas.UI.AddSlider("Walk Speed", moveSec, nil, 30, 200, varsCfg, "walkspeed", { Left = true })
  configUI.walkspeed2 = Atlas.UI.AddSlider("Maximum Walk Speed", moveSec, nil, 30, 200, varsCfg, "walkspeed2", { Left = true, Decimal = true })

  local maxTweenSpeed = _G.unlocktween and 40 or 12
  configUI.tweenspeed = Atlas.UI.AddSlider("Tween Speed", moveSec, function(rawSpeed)
    local speed = tonumber(rawSpeed)
    if not speed then
      return
    end
    local alignPosition = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP:FindFirstChild("AlignPosition")
    if alignPosition then
      alignPosition.MaxVelocity = speed * 10
    end
  end, 6, maxTweenSpeed, varsCfg, "tweenspeed", { Left = true })

  Atlas.UI.AddLabel("Use Anti Glide for high Walk Speeds", moveSec, true, { Muted = true })
  Atlas.UI.AddLabel("Tween speeds above 8 are not recommended", moveSec, true, { Muted = true })

  -- === Sub-Tab 1 (Profiles & Import): Settings (Config Presets) ===
  local settingsSec = Atlas.UI.AddSection("Config Profiles", profCol1, nil, { Icon = "folder" })
  local pendingDelete = nil
  local selectedConfigName = Atlas.State.ConfigName
  configUI.settingsfolder = settingsSec

  local cfgDropdown = Atlas.UI.AddDropdown("Selected Config", settingsSec, nil, nil, function(chosen)
    local clean = sanitizeConfigName(chosen, true)
    if clean then
      selectedConfigName = clean
    end
  end)
  configUI.config = cfgDropdown

  Atlas.UI.AddTextBox("Autoload For Username", 0, settingsSec, function(rawUser)
    local cleanUser = sanitizeUsername(rawUser)
    if not cleanUser then
      Atlas.UI.Notify("Config", "Invalid username")
      return
    end
    local selName = sanitizeConfigName(selectedConfigName, true)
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
  end, nil, nil, { Clear = true, Size = 200 })

  Atlas.UI.AddTextBox("Rename Config", 0, settingsSec, function(rawNewName)
    local newName, nameErr = sanitizeConfigName(rawNewName, false)
    if not newName then
      Atlas.UI.Notify("Config", nameErr or "Invalid config name")
      return
    end
    local oldName = sanitizeConfigName(selectedConfigName, false)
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
    Atlas.UI.Controls.ToggleDropdown(cfgDropdown, settingsSec, false)
    Atlas.UI.Controls.RemoveDropdownItem(cfgDropdown, oldName)
    Atlas.UI.Controls.AddDropdownItem(cfgDropdown, settingsSec, newName)
    if Atlas.State.ConfigName == oldName then
      Atlas.State.ConfigName = newName
      local lpName = Atlas.Player and Atlas.Player.LocalPlayer and sanitizeUsername(Atlas.Player.LocalPlayer.Name)
      if lpName then
        safeWriteFile("atlas1-" .. lpName .. ".json", newName .. ".json")
      end
    end
    selectedConfigName = newName
    Atlas.UI.Controls.SetDropdown(cfgDropdown, newName)
    Atlas.UI.Notify("Config", "Renamed config to " .. newName)
  end, nil, nil, { Clear = true, Size = 200 })

  Atlas.UI.AddButton("Export Config", settingsSec, function()
    local selName = sanitizeConfigName(selectedConfigName, true)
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
  end, { Variant = "secondary", Icon = "copy" })

  Atlas.UI.AddButton("Delete Config", settingsSec, function()
    local selName = sanitizeConfigName(selectedConfigName, false)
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
    if type(pendingDelete) == "table" and pendingDelete.name == selName and (os.clock() - pendingDelete.ts) <= 5 then
      pendingDelete = nil
      local okDel, delErr = safeDelFile(path)
      if not okDel then
        Atlas.UI.Notify("Config Error", delErr or "Failed to delete config")
        return
      end
      Atlas.UI.Controls.ToggleDropdown(cfgDropdown, settingsSec, false)
      Atlas.UI.Controls.RemoveDropdownItem(cfgDropdown, selName)
      Atlas.UI.Notify("Config", "Deleted config " .. selName)
      Atlas.UI.Controls.SetDropdown(cfgDropdown, Atlas.State.ConfigName)
    else
      pendingDelete = { name = selName, ts = os.clock() }
      Atlas.UI.Notify("Config Warning", "Are you sure you want to delete\nconfig " .. selName .. "?")
    end
  end, { Variant = "danger", Icon = "trash" })

  Atlas.UI.AddButton("Load Config", settingsSec, function()
    local selName = sanitizeConfigName(selectedConfigName, true)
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
  end, { Variant = "primary", Icon = "download" })

  Atlas.UI.AddDivider(settingsSec, 22, { Title = "Create & Import" })

  Atlas.UI.AddDropdown("Create Config", settingsSec, { "Default", "Blue", "Red" }, nil, function(presetKind)
    if presetKind == "Blue" then
      Atlas.UI.Notify("Config", "Blue config is currently unavailable")
      return
    elseif presetKind == "Red" then
      Atlas.UI.Notify("Config", "Red config is currently unavailable")
      return
    elseif presetKind ~= "Default" then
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
    Atlas.UI.Controls.AddDropdownItem(cfgDropdown, settingsSec, presetName)
    Atlas.UI.Notify("Config", "Created config " .. presetName)
  end, nil, nil, { Clear = true })

  Atlas.UI.AddTextBox("Import Config", 0, settingsSec, function(rawJson)
    if type(rawJson) ~= "string" or rawJson == "" or #rawJson > 524288 or not string.find(rawJson, "{", 1, true) or not string.find(rawJson, "}", 1, true) then
      Atlas.UI.Notify("Config", "Invalid config data")
      return
    end
    local ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, rawJson)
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
    Atlas.UI.Controls.AddDropdownItem(cfgDropdown, settingsSec, presetName)
    Atlas.UI.Notify("Config", "Imported config as " .. presetName)
  end, nil, nil, { Clear = true })

  -- === Sub-Tab 3 (Appearance, Col 1): Window & Controls ===
  local uiSec = Atlas.UI.AddSection("Window & Controls", appCol1, nil, { Icon = "sliders" })

  configUI.title = Atlas.UI.AddTextBox("Window Title", 0, uiSec, function(rawTitle)
    local titleStr = tostring(rawTitle or "")
    if titleStr == "" then
      titleStr = "Atlas"
    end
    if Atlas.UI and type(Atlas.UI.SetTitle) == "function" then
      pcall(Atlas.UI.SetTitle, titleStr)
      return
    end
    if Atlas.UI and Atlas.UI.TitleLabel then
      pcall(function() Atlas.UI.TitleLabel.Text = titleStr end)
      return
    end
    if Atlas.UI and Atlas.UI.MainFrame then
      local bar = Atlas.UI.MainFrame:FindFirstChild("Bar")
        or Atlas.UI.MainFrame:FindFirstChild("Header")
        or Atlas.UI.MainFrame:FindFirstChild("TopBar")
      local lbl = bar and (bar:FindFirstChild("TitleLabel") or bar:FindFirstChild("Title") or bar:FindFirstChild("TextLabel"))
      if lbl then
        pcall(function() lbl.Text = titleStr end)
      end
    end
  end, varsCfg, "title", { Caption = "Title" })

  local hasCustomBackground = false
  local activeAccentColor = (T and T.Accent) or Color3.fromRGB(245, 166, 35)

  local function applyAccentToRegistry(colArg)
    local curDef = (T and T.Presets and T.Presets[T.ActivePreset] and T.Presets[T.ActivePreset].Accent) or (T and T.Accent) or Color3.fromRGB(245, 166, 35)
    local effectiveCol = colArg or curDef
    activeAccentColor = effectiveCol
    if Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.SetAccentColor) == "function" then
      pcall(Atlas.UI.Theme.SetAccentColor, colArg or nil)
      return
    end
    if not (Atlas.UI and Atlas.UI.Elements and type(Atlas.UI.Elements.uicolor) == "table") then
      return
    end
    for _, item in ipairs(Atlas.UI.Elements.uicolor) do
      if item and item[1] and item[1].Parent ~= nil then
        if not item[3] or hasCustomBackground then
          if type(item[2]) == "string" then
            pcall(function() item[1][item[2]] = effectiveCol end)
          else
            pcall(function() item[1].BackgroundColor3 = effectiveCol end)
          end
        end
      end
    end
  end

  configUI.background = Atlas.UI.AddTextBox("Window Background", 0, uiSec, function(rawSrc)
    local src = type(rawSrc) == "string" and string.match(rawSrc, "^%s*(.-)%s*$") or ""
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

    local hasBg = (imgUri ~= "")
    hasCustomBackground = hasBg
    if Atlas.UI and Atlas.UI.BackgroundImage then
      pcall(function()
        Atlas.UI.BackgroundImage.Image = imgUri
        Atlas.UI.BackgroundImage.Visible = hasBg
      end)
    elseif Atlas.UI and Atlas.UI.MainFrame then
      pcall(function() Atlas.UI.MainFrame.Image = imgUri end)
      local scrim = Atlas.UI.MainFrame:FindFirstChild("Frame")
      if scrim then
        pcall(function() scrim.BackgroundTransparency = hasBg and 0.5 or 1 end)
      end
    end

    if Atlas.UI and type(Atlas.UI.Sections) == "table" then
      for _, sec in ipairs(Atlas.UI.Sections) do
        if sec and sec.Instance and sec.Instance.Parent then
          pcall(function() sec.Instance.BackgroundTransparency = hasBg and 0.32 or (T.CardAlpha or 0.18) end)
        end
      end
    end

    if not (Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.SetAccentColor) == "function") then
      for _, item in ipairs((Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor) or {}) do
        if item and item[3] and item[1] and item[1].Parent ~= nil then
          pcall(function()
            item[1].BackgroundColor3 = (hasBg and activeAccentColor) or item[2]
          end)
        end
      end
    end
  end, varsCfg, "background", { Caption = "Image" })

  configUI.scale = Atlas.UI.AddTextBox("Window Scale", 0, uiSec, function(rawScale)
    local scaleVal = tonumber(rawScale)
    if not scaleVal or scaleVal ~= scaleVal or math.abs(scaleVal) == math.huge then
      scaleVal = 1
    end
    scaleVal = math.clamp(scaleVal, 0.8, 2)
    Atlas.UI._userScale = scaleVal
    if Atlas.UI.MainFrame then
      local uiScale = Atlas.UI.MainFrame:FindFirstChild("UIScale")
      if not uiScale then
        uiScale = Instance.new("UIScale")
        uiScale.Parent = Atlas.UI.MainFrame
      end
      uiScale.Scale = scaleVal
      -- Re-clamp MainFrame inside viewport + safe Topbar inset after scale change
      local cam = workspace.CurrentCamera
      local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
      local safeTop = (T and type(T.GetSafeTopInset) == "function" and T.GetSafeTopInset()) or 0
      local curSz = Atlas.UI.MainFrame.Size
      local scaledW = (curSz and curSz.X.Offset or 760) * scaleVal
      local scaledH = (curSz and curSz.Y.Offset or 480) * scaleVal
      local curPos = Atlas.UI.MainFrame.Position
      local clampedX = math.clamp(curPos.X.Offset, 6, math.max(6, vp.X - scaledW - 6))
      local clampedY = math.clamp(curPos.Y.Offset, safeTop + 6, math.max(safeTop + 6, vp.Y - scaledH - 6))
      Atlas.UI.MainFrame.Position = UDim2.fromOffset(clampedX, clampedY)
    end
    if Atlas.UI.Console and Atlas.UI.Console.main then
      local uiScale2 = Atlas.UI.Console.main:FindFirstChild("UIScale")
      if not uiScale2 then
        uiScale2 = Instance.new("UIScale")
        uiScale2.Parent = Atlas.UI.Console.main
      end
      uiScale2.Scale = scaleVal
    end
    if Atlas.UI and type(Atlas.UI._syncWindowShadow) == "function" then
      pcall(Atlas.UI._syncWindowShadow)
    end
    if Atlas.UI and type(Atlas.UI._syncConsoleShadow) == "function" then
      pcall(Atlas.UI._syncConsoleShadow)
    end
  end, varsCfg, "scale", { Caption = "Scale", Number = true, Clear = true })

  configUI.color = Atlas.UI.AddColorPicker(0, "Custom Accent Color", uiSec, applyAccentToRegistry, varsCfg, "color")

  -- Unified Menu Toggle Keybind Row
  configUI.menukey = Atlas.UI.AddKeybind("Menu Toggle Key", uiSec, varsCfg.menukey or "RightControl", function(newName)
    if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.menukey_badge then
      pcall(function() Atlas.UI.Elements.home.menukey_badge.Text = tostring(newName) end)
    end
    if Atlas.UI and Atlas.UI.Notify then
      pcall(Atlas.UI.Notify, "Menu Toggle Key", "Bound to " .. tostring(newName))
    end
  end, varsCfg, "menukey", { Name = "MenuKeyRow", ButtonName = "MenuKeyButton", LayoutOrder = 999 })

  -- === Sub-Tab 3 (Appearance, Col 2): Liquid Glass Themes & FontFace Packs ===
  local styleSec = Atlas.UI.AddSection("Glass Themes & Typography", appCol1, appCol2, { Icon = "palette", Badge = "8 THEMES", BadgeVariant = "accent", BadgeWidth = 68 })

  local themePresets = (T and type(T.PresetOrder) == "table" and T.PresetOrder)
    or { "Frosted Slate", "Aurora Violet", "Arctic Mist", "Emerald Glass", "Rose Quartz", "Carbon Mono", "Amber Glass", "Sakura Frost" }
  configUI.theme = Atlas.UI.AddDropdown("Glass Theme", styleSec, themePresets, false, function(presetName)
    if T and type(T.ApplyPreset) == "function" and type(presetName) == "string" then
      local resolved = (type(T.ResolvePreset) == "function") and T.ResolvePreset(presetName) or presetName
      varsCfg.color = false
      if T.ApplyPreset(resolved) then
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
        if Atlas.UI and Atlas.UI.Notify then
          pcall(Atlas.UI.Notify, "Glass Theme", "Applied " .. resolved)
        end
      end
    end
  end, varsCfg, "theme")

  -- Interactive 8-Theme Liquid Glass Swatch Grid (4 rows x 2 frosted gradient cards)
  do
    local swatchContainer = Instance.new("Frame")
    swatchContainer.Name = "ThemeSwatches"
    swatchContainer.BackgroundTransparency = 1
    swatchContainer.BorderSizePixel = 0
    swatchContainer.LayoutOrder = (styleSec._nextOrder or 0) + 1
    styleSec._nextOrder = swatchContainer.LayoutOrder
    swatchContainer.Size = UDim2.new(1, 0, 0, 140)
    swatchContainer.Parent = styleSec.Box

    local swatchStrokes, swatchButtons, swatchLabels, swatchChecks = {}, {}, {}, {}
    local function refreshThemeSwatches(activeName)
      local cur = (type(T.ResolvePreset) == "function") and T.ResolvePreset(activeName or T.ActivePreset) or (activeName or T.ActivePreset or "Frosted Slate")
      for pName, st in pairs(swatchStrokes) do
        local pDef = T and T.Presets and T.Presets[pName]
        local isAct = (pName == cur)
        if st then
          st.Color = isAct and ((pDef and pDef.Accent) or T.Accent) or ((pDef and pDef.Border) or T.Border)
          st.Thickness = isAct and 1.6 or 1
          st.Transparency = isAct and 0.05 or 0.42
        end
        local btn = swatchButtons[pName]
        if btn and pDef then
          btn.BackgroundColor3 = isAct and pDef.BgSurface or pDef.BgCard
          btn.BackgroundTransparency = isAct and 0.08 or 0.22
        end
        local lb = swatchLabels[pName]
        if lb then lb.TextColor3 = isAct and T.TextPrimary or T.TextSecondary end
        local chk = swatchChecks[pName]
        if chk then chk.Visible = isAct end
      end
    end
    Atlas.UI._refreshThemeSwatches = refreshThemeSwatches
    configUI.theme_swatches = swatchButtons

    for idx, pName in ipairs(themePresets) do
      local pDef = (T and T.Presets and T.Presets[pName]) or nil
      if pDef and idx <= 8 then
        local rowIdx = math.floor((idx - 1) / 2)
        local colIdx = (idx - 1) % 2
        local chip = Instance.new("TextButton")
        chip.Name = "Swatch_" .. string.gsub(pName, "%s+", "")
        chip.AutoButtonColor = false
        chip.BackgroundColor3 = pDef.BgCard
        chip.BackgroundTransparency = 0.22
        chip.BorderSizePixel = 0
        chip.Text = ""
        chip.Position = UDim2.new(colIdx * 0.5, (colIdx == 1) and 3 or 0, 0, rowIdx * 35)
        chip.Size = UDim2.new(0.5, -3, 0, 30)
        chip.ZIndex = 6
        T.ApplyCorner(chip, 8)
        local cStroke = T.ApplyStroke(chip, pDef.Border, 1, 0.42)
        swatchStrokes[pName] = cStroke
        swatchButtons[pName] = chip

        local dot = Instance.new("Frame")
        dot.Name = "AccentOrb"
        dot.BackgroundColor3 = pDef.Accent
        dot.BorderSizePixel = 0
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.Position = UDim2.new(0, 8, 0.5, 0)
        dot.Size = UDim2.fromOffset(12, 12)
        dot.ZIndex = 7
        T.ApplyCorner(dot, 999)
        T.ApplyGradient(dot, pDef.Accent, pDef.Accent2 or pDef.Accent, 135)
        dot.Parent = chip

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Name"
        lbl.BackgroundTransparency = 1
        T.ApplyFont(lbl, "Heading")
        lbl.Text = pName
        lbl.TextColor3 = T.TextSecondary
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Position = UDim2.fromOffset(25, 0)
        lbl.Size = UDim2.new(1, -44, 1, 0)
        lbl.ZIndex = 7
        lbl.Parent = chip
        swatchLabels[pName] = lbl

        local chk = Icons and Icons.Create and Icons.Create(chip, "check", 12, pDef.Accent, {
          Name = "ActiveCheck",
          AnchorPoint = Vector2.new(1, 0.5),
          Position = UDim2.new(1, -7, 0.5, 0),
          ZIndex = 7,
        }) or nil
        if chk then chk.Visible = false; swatchChecks[pName] = chk end

        chip.MouseButton1Click:Connect(function()
          if configUI.theme then
            Atlas.UI.Controls.SetDropdown(configUI.theme, pName)
          elseif T and type(T.ApplyPreset) == "function" then
            T.ApplyPreset(pName)
          end
        end)
        chip.Parent = swatchContainer
      end
    end
    refreshThemeSwatches(T and T.ActivePreset)
  end

  Atlas.UI.AddDivider(styleSec, 22, { Title = "Typography (FontFace)" })

  local fontPacks = (T and type(T.FontPackOrder) == "table" and T.FontPackOrder)
    or { "Vision Sans", "Builder Studio", "Soft Glass", "Aero Tech", "Editorial Clean" }
  configUI.font = Atlas.UI.AddDropdown("Font Pack", styleSec, fontPacks, false, function(packName)
    if T and type(T.ApplyFontPack) == "function" and type(packName) == "string" then
      local resolved = (type(T.ResolveFontPack) == "function") and T.ResolveFontPack(packName) or packName
      if T.ApplyFontPack(resolved) then
        if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
        if Atlas.UI and Atlas.UI.Notify then
          pcall(Atlas.UI.Notify, "Typography", "Switched FontFace pack to " .. resolved)
        end
      end
    end
  end, varsCfg, "font")

  -- Interactive 5-FontFace Live Preview Cards
  do
    local fontWrap = Instance.new("Frame")
    fontWrap.Name = "FontPreviewCards"
    fontWrap.BackgroundTransparency = 1
    fontWrap.BorderSizePixel = 0
    fontWrap.AutomaticSize = Enum.AutomaticSize.Y
    fontWrap.LayoutOrder = (styleSec._nextOrder or 0) + 1
    styleSec._nextOrder = fontWrap.LayoutOrder
    fontWrap.Size = UDim2.new(1, 0, 0, 0)
    fontWrap.Parent = styleSec.Box
    local fLay = Instance.new("UIListLayout")
    fLay.SortOrder = Enum.SortOrder.LayoutOrder
    fLay.Padding = UDim.new(0, 5)
    fLay.Parent = fontWrap

    local fontCardBtns, fontCardStrokes, fontCardChecks = {}, {}, {}
    local function refreshFontCards(activePack)
      local cur = (type(T.ResolveFontPack) == "function") and T.ResolveFontPack(activePack or T.ActiveFontPack) or (activePack or T.ActiveFontPack or "Vision Sans")
      for pkName, btn in pairs(fontCardBtns) do
        local isAct = (pkName == cur)
        btn.BackgroundColor3 = isAct and T.AccentDim or T.BgSubCard
        btn.BackgroundTransparency = isAct and 0.16 or 0.34
        local st = fontCardStrokes[pkName]
        if st then
          st.Color = isAct and T.Accent or T.BorderSubtle
          st.Transparency = isAct and 0.12 or 0.52
        end
        local ck = fontCardChecks[pkName]
        if ck then ck.Visible = isAct end
      end
    end
    Atlas.UI._refreshFontCards = refreshFontCards
    configUI.font_cards = fontCardBtns

    for idx, pkName in ipairs(fontPacks) do
      local pkDef = T and T.FontPacks and T.FontPacks[pkName]
      if pkDef then
        local card = Instance.new("TextButton")
        card.Name = "FontCard_" .. string.gsub(pkName, "%s+", "")
        card.LayoutOrder = idx
        card.AutoButtonColor = false
        card.Text = ""
        card.Size = UDim2.new(1, 0, 0, 40)
        card.ZIndex = 6
        T.ApplyCorner(card, 8)
        local fSt = T.ApplyStroke(card, T.BorderSubtle, 1, 0.52)
        fontCardBtns[pkName] = card
        fontCardStrokes[pkName] = fSt

        local titleL = Instance.new("TextLabel")
        titleL.BackgroundTransparency = 1
        titleL.Text = pkName
        titleL.TextColor3 = T.TextPrimary
        titleL.TextSize = 12
        titleL.TextXAlignment = Enum.TextXAlignment.Left
        titleL.Position = UDim2.fromOffset(10, 4)
        titleL.Size = UDim2.new(1, -38, 0, 16)
        titleL.ZIndex = 7
        pcall(function()
          if type(Font) == "table" or type(Font) == "userdata" then
            titleL.FontFace = Font.new("rbxasset://fonts/families/" .. tostring(pkDef.Title[1]) .. ".json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
          end
        end)
        titleL.Parent = card

        local sampleL = Instance.new("TextLabel")
        sampleL.BackgroundTransparency = 1
        sampleL.Text = tostring(pkDef.Preview or "Aa 123 • Live Preview")
        sampleL.TextColor3 = T.TextMuted
        sampleL.TextSize = 11
        sampleL.TextXAlignment = Enum.TextXAlignment.Left
        sampleL.TextTruncate = Enum.TextTruncate.AtEnd
        sampleL.Position = UDim2.fromOffset(10, 20)
        sampleL.Size = UDim2.new(1, -38, 0, 16)
        sampleL.ZIndex = 7
        pcall(function()
          if type(Font) == "table" or type(Font) == "userdata" then
            sampleL.FontFace = Font.new("rbxasset://fonts/families/" .. tostring(pkDef.Body[1]) .. ".json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
          end
        end)
        sampleL.Parent = card

        local ck = Icons and Icons.Create and Icons.Create(card, "check", 13, T.AccentSoft, {
          AnchorPoint = Vector2.new(1, 0.5),
          Position = UDim2.new(1, -10, 0.5, 0),
          ZIndex = 7,
        }) or nil
        if ck then ck.Visible = false; fontCardChecks[pkName] = ck end

        card.MouseButton1Click:Connect(function()
          if configUI.font then
            Atlas.UI.Controls.SetDropdown(configUI.font, pkName)
          elseif T and type(T.ApplyFontPack) == "function" then
            T.ApplyFontPack(pkName)
          end
        end)
        card.Parent = fontWrap
      end
    end
    refreshFontCards(T and T.ActiveFontPack)
  end

  if type(_G.rainbow) == "number" then
    Atlas.ThreadManager:Cancel("rainbow")
    Atlas.ThreadManager:Add("rainbow", function()
      while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait() do
        local rate = tonumber(_G.rainbow)
        if not rate then return end
        applyAccentToRegistry(Color3.fromHSV((os.clock() * rate) % 1, 1, 1))
      end
    end)
  end

  -- === Sub-Tab 4 (Credits): Credits ===
  local creditsSec = Atlas.UI.AddSection("Credits", credCol1, nil, {
    Icon = "award",
    Badge = "GLASS v4",
    BadgeVariant = "accent",
    BadgeWidth = 72,
  })
  local C = Atlas.UI and Atlas.UI.Components
  if C and type(C.CreateCard) == "function" then
    local credCard = C.CreateCard(creditsSec.Box, {
      Name = "CreditsCard",
      Order = 1,
      Title = "ATLAS LIQUID GLASS v4",
      Icon = (Icons and Icons.Ids and Icons.Ids.hexagon) or "",
      IconTint = T.Accent,
      Height = 76,
    })
    C.CreateText(credCard, { Order = 2, Text = "Script by chris12089 • Dashboard by rosegoldisntgay", Size = 12, FontRole = "Medium", Color = T.TextPrimary, Height = 18 })
    C.CreateText(credCard, { Order = 3, Text = "Frosted Slate Liquid Glass UI • Thanks to everyone who donated!", Size = 11, FontRole = "Body", Color = T.TextSecondary, Height = 16 })
  else
    Atlas.UI.AddLabel("Script by chris12089", creditsSec, true)
    Atlas.UI.AddLabel("Dashboard by rosegoldisntgay", creditsSec, true)
    Atlas.UI.AddLabel("Thanks to everyone who donated!", creditsSec, true)
  end
  Atlas.UI.AddButton("Copy Discord", creditsSec, function()
    if type(setclipboard) == "function" then
      pcall(setclipboard, "discord.gg/atlasbss")
    end
    Atlas.UI.Notify("Discord", "Copied the invite! (discord.gg/atlasbss)")
  end, { Variant = "ghost", Icon = "copy" })
end
