-- ============================================================================
-- Atlas BSS :: ui/tabs/config.lua
-- UI Tab 10: Config (Movement, Presets & Security, Obsidian Honey UI Settings, Menu Key, Credits)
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

  local T = (Atlas.UI and Atlas.UI.Theme) or {}
  local TC = (type(T.Colors) == "table") and T.Colors or {}
  local function th(flatKey, fallback, colorsKey)
    return T[flatKey] or (colorsKey and TC[colorsKey]) or fallback
  end

  local C_SURFACE  = th("BgSurface",   Color3.fromRGB(26, 31, 46),    "SurfaceBg")
  local C_BORDER   = th("Border",      Color3.fromRGB(38, 45, 66),    "Border")
  local C_ACCENT   = th("Accent",      Color3.fromRGB(245, 166, 35),  "Accent")
  local C_TEXT_PRI = th("TextPrimary", Color3.fromRGB(243, 245, 249), "TextPrimary")
  local C_TEXT_SEC = th("TextSecondary", Color3.fromRGB(139, 149, 167), "TextSecondary")

  local configUI = {}
  Atlas.UI.Elements.config = configUI

  local leftCol, _, rightCol = Atlas.UI.AddTab("Config", 10, "rbxassetid://10734950309", true)
  local isDesktop = (rightCol ~= nil) or (Atlas._R and Atlas._R[82])
  local varsCfg = Atlas.Config.vars

  -- === Left Column: Movement ===
  local moveSec = Atlas.UI.AddSection("Movement", leftCol)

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
  end, varsCfg, "movement", { Width = 250 })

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
        while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(0.1) do
          local hum = Atlas.Player and Atlas.Player.Humanoid
          if Atlas.State.IsRunning and hum then
            local baseWs = tonumber(varsCfg.walkspeed)
            if baseWs then
              if varsCfg.smartws and varsCfg.outsidefield and Atlas.TaskManager and Atlas.TaskManager.status ~= "farm" then
                local targetWs = tonumber(varsCfg.walkspeed2) or baseWs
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
  end, varsCfg, "wsenabled")

  configUI.smartws = Atlas.UI.AddToggle("Smart Walk Speed", moveSec, function(enabled)
    local nextLabel = enabled and "Minimum Walk Speed" or "Walk Speed"
    if configUI.walkspeed then
      if configUI.walkspeed.Text and type(configUI.walkspeed.Text) ~= "string" then
        pcall(function() configUI.walkspeed.Text.Text = "   " .. nextLabel end)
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

  configUI.outsidefield = Atlas.UI.AddToggle("Max Speed Outside Of Field", moveSec, nil, varsCfg, "outsidefield", { Icon = "rbxassetid://10709812485" })
  configUI.smartcombo = Atlas.UI.AddToggle("Combo Coconuts", moveSec, nil, varsCfg, "smartcombo", { Icon = "rbxassetid://10709812485" })
  configUI.smartcoconut = Atlas.UI.AddToggle("Coconuts", moveSec, nil, varsCfg, "smartcoconut", { Icon = "rbxassetid://10709812485" })
  configUI.smartshower = Atlas.UI.AddToggle("Showers", moveSec, nil, varsCfg, "smartshower", { Icon = "rbxassetid://10709812485" })
  configUI.walkspeed = Atlas.UI.AddSlider("Walk Speed", moveSec, nil, 30, 90, varsCfg, "walkspeed", { Left = true })
  configUI.walkspeed2 = Atlas.UI.AddSlider("Maximum Walk Speed", moveSec, nil, 30, 90, varsCfg, "walkspeed2", { Left = true, Decimal = true })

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

  Atlas.UI.AddLabel("Speeds above 70 and 8 are not recommended", moveSec)
  Atlas.UI.AddLabel("If your character is sliding change it", moveSec)
  Atlas.UI.Controls.ToggleFolder(moveSec, true)

  -- === Right Column: Settings (Config Presets) ===
  local settingsSec = Atlas.UI.AddSection("Settings", leftCol, rightCol)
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

  Atlas.UI.AddButton("Export Config To Clipboard", settingsSec, function()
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
  end)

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
  end)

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
  end)

  Atlas.UI.AddDivider(settingsSec, 10)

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
  end, nil, nil, { Clear = true, Size = 200 })

  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(settingsSec, true)
  end

  -- === Left Column: User Interface ===
  local uiSec = Atlas.UI.AddSection("User Interface", leftCol)

  configUI.title = Atlas.UI.AddTextBox("Window Title", 0, uiSec, function(rawTitle)
    local titleStr = tostring(rawTitle or "")
    if titleStr == "" then
      titleStr = "Atlas v1.2"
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
  end, varsCfg, "title", { Size = 200 })

  local hasCustomBackground = false
  local activeAccentColor = C_ACCENT

  local function applyAccentToRegistry(colArg)
    local effectiveCol = colArg or C_ACCENT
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

    if Atlas.UI and type(Atlas.UI.Templates) == "table" then
      for k, v in pairs(Atlas.UI.Templates) do
        if type(k) == "string" and string.find(k, "Tab", 1, true) and (type(v) == "table" or type(v) == "userdata") then
          local okF, innerF = pcall(function() return v:FindFirstChild("Frame") end)
          if okF and innerF then
            for _, child in ipairs(innerF:GetChildren()) do
              if child.Name == "Frame" then
                pcall(function() child.BackgroundTransparency = hasBg and 0.4 or 1 end)
              end
            end
          end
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
  end, varsCfg, "background", { Size = 200 })

  configUI.scale = Atlas.UI.AddTextBox("Window Scale", 0, uiSec, function(rawScale)
    local scaleVal = tonumber(rawScale)
    if not scaleVal or scaleVal ~= scaleVal or math.abs(scaleVal) == math.huge then
      scaleVal = 1
    end
    scaleVal = math.clamp(scaleVal, 0.8, 2)
    if Atlas.UI.MainFrame then
      local uiScale = Atlas.UI.MainFrame:FindFirstChild("UIScale")
      if not uiScale then
        uiScale = Instance.new("UIScale")
        uiScale.Parent = Atlas.UI.MainFrame
      end
      uiScale.Scale = scaleVal
    end
    if Atlas.UI.Console and Atlas.UI.Console.main then
      local uiScale2 = Atlas.UI.Console.main:FindFirstChild("UIScale")
      if not uiScale2 then
        uiScale2 = Instance.new("UIScale")
        uiScale2.Parent = Atlas.UI.Console.main
      end
      uiScale2.Scale = scaleVal
    end
  end, varsCfg, "scale", { Size = 200, Number = true, Clear = true })

  configUI.color = Atlas.UI.AddColorPicker(0, "Configure Color", uiSec, applyAccentToRegistry, varsCfg, "color")

  -- Obsidian Honey Studio Menu Toggle Keybind Row
  do
    local rightInset = -10
    if uiSec.Box then
      local okP, off = pcall(function()
        local pad = uiSec.Box:FindFirstChildOfClass("UIPadding")
        return pad and pad.PaddingRight and pad.PaddingRight.Offset
      end)
      if okP and type(off) == "number" and off > 0 then
        rightInset = 0
      end
    end

    local mkRow = Instance.new("Frame")
    mkRow.Name = "MenuKeyRow"
    mkRow.BackgroundTransparency = 1
    mkRow.BorderSizePixel = 0
    mkRow.LayoutOrder = 999
    mkRow.Size = UDim2.new(1, rightInset, 0, 26)
    mkRow.Parent = uiSec.Box

    local mkLbl = Instance.new("TextLabel")
    mkLbl.Name = "Title"
    mkLbl.BackgroundTransparency = 1
    mkLbl.Font = Enum.Font.GothamMedium
    mkLbl.Text = "Menu Toggle Key"
    mkLbl.TextColor3 = C_TEXT_SEC
    mkLbl.TextSize = 12
    mkLbl.TextXAlignment = Enum.TextXAlignment.Left
    mkLbl.Position = UDim2.new(0, 0, 0, 0)
    mkLbl.Size = UDim2.new(1, -142, 1, 0)
    mkLbl.Parent = mkRow

    local mkBtn = Instance.new("TextButton")
    mkBtn.Name = "MenuKeyButton"
    mkBtn.AutoButtonColor = false
    mkBtn.BackgroundColor3 = C_SURFACE
    mkBtn.BorderSizePixel = 0
    mkBtn.Font = Enum.Font.RobotoMono
    mkBtn.TextColor3 = C_TEXT_PRI
    mkBtn.TextSize = 11
    mkBtn.Position = UDim2.new(1, -136, 0, 1)
    mkBtn.Size = UDim2.new(0, 136, 0, 24)
    mkBtn.Parent = mkRow

    local mkCorner = Instance.new("UICorner")
    mkCorner.CornerRadius = UDim.new(0, 6)
    mkCorner.Parent = mkBtn

    local mkStroke = Instance.new("UIStroke")
    mkStroke.Color = C_BORDER
    mkStroke.Thickness = 1
    mkStroke.Transparency = 0.2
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
      mkBtn.BackgroundColor3 = C_SURFACE
      mkBtn.TextColor3 = C_TEXT_PRI
      mkStroke.Color = C_BORDER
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
      mkBtn.BackgroundColor3 = Color3.fromRGB(48, 36, 18)
      mkBtn.TextColor3 = C_ACCENT
      mkStroke.Color = C_ACCENT
      captureConn = Atlas.Services.UserInputService.InputBegan:Connect(function(input)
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
    Atlas.ThreadManager:Add("rainbow", function()
      while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait() do
        local rate = tonumber(_G.rainbow)
        if not rate then
          return
        end
        applyAccentToRegistry(Color3.fromHSV((os.clock() * rate) % 1, 1, 1))
      end
    end)
  end

  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(uiSec, true)
  end

  -- === Right Column: Credits ===
  local creditsSec = Atlas.UI.AddSection("Credits", leftCol, rightCol)
  Atlas.UI.AddLabel("Script by chris12089", creditsSec)
  Atlas.UI.AddLabel("Dashboard by rosegoldisntgay", creditsSec)
  Atlas.UI.AddLabel("Thanks to everyone who donated!", creditsSec)
  Atlas.UI.AddButton("Copy Discord", creditsSec, function()
    if type(setclipboard) == "function" then
      pcall(setclipboard, "discord.gg/atlasbss")
    end
    Atlas.UI.Notify("Discord", "Copied the invite! (discord.gg/atlasbss)")
  end)
  if isDesktop then
    Atlas.UI.Controls.ToggleFolder(creditsSec, true)
  end
end
