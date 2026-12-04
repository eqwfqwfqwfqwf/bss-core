-- ============================================================================
-- Atlas BSS :: ui/library.lua
-- Atlas v1.2 UI Library (AddTab, AddFolder, AddToggle, AddDropdown, AddSlider, AddButton, AddTextbox, ColorPicker, Amulet UI)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _newCell, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._newCell, _RT._prepGenIter

  local v7, v8, frame, v14, v93, v98, v165
  local MAIN_BAR_TWEEN = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
  local TAB_TWEEN = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
  local RIPPLE_TWEEN = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In)

  local function isInsideContainer(inst, container)
    if not inst or not container then
      return false
    end
    local cur = inst
    for _ = 1, 16 do
      if cur == container then
        return true
      end
      local okP, par = pcall(function() return cur.Parent end)
      if not okP or not par then
        break
      end
      cur = par
    end
    return false
  end

  local function pruneModalResources(modal)
    if not modal then
      return
    end
    if type(Atlas.UI.Sections) == "table" then
      for i = #Atlas.UI.Sections, 1, -1 do
        local sec = Atlas.UI.Sections[i]
        if not sec or not sec.Instance or isInsideContainer(sec.ParentFrame, modal) or isInsideContainer(sec.Instance, modal) then
          if sec then
            if sec.Box then pcall(function() sec.Box:Destroy() end) end
            if sec.Frame then pcall(function() sec.Frame:Destroy() end) end
            if sec._tplBoxKey and Atlas.UI.Templates then Atlas.UI.Templates[sec._tplBoxKey] = nil end
            if sec._tplFrameKey and Atlas.UI.Templates then Atlas.UI.Templates[sec._tplFrameKey] = nil end
          end
          table.remove(Atlas.UI.Sections, i)
        end
      end
    end
    if Atlas.UI.Elements and type(Atlas.UI.Elements.uicolor) == "table" then
      local uiColor = Atlas.UI.Elements.uicolor
      for i = #uiColor, 1, -1 do
        local entry = uiColor[i]
        if not entry or not entry[1] or isInsideContainer(entry[1], modal) then
          table.remove(uiColor, i)
        end
      end
    end
    if Atlas.UI.ScreenGui then
      local tip = Atlas.UI.ScreenGui:FindFirstChild("AtlasStickerTooltip")
      if tip then pcall(function() tip:Destroy() end) end
      local legacyTip = Atlas.UI.ScreenGui:FindFirstChild("TextLabel")
      if legacyTip then pcall(function() legacyTip:Destroy() end) end
    end
  end
  Atlas.UI._pruneModalResources = pruneModalResources

  frame = Instance.new("Frame")
  frame.Name = "Resize"
  frame.BackgroundTransparency = 1
  frame.BorderSizePixel = 0
  frame.Position = UDim2.new(1, -20, 1, -20)
  frame.Size = UDim2.new(0, 20, 0, 20)
  frame.Parent = _R[6]
  frame.ZIndex = 2
  _R[11] = Instance.new("UIDragDetector")
  _R[11].ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
  _R[11].Parent = frame
  _R[12] = _R[5]
  _R[13] = nil
  v14 = _R[11].DragStart
  v8 = v14
  v7 = v14.Connect
  v14 = (function(_u1_1, _c1_2, _u1_3)
    return function(p1)
      _u1_1[1][_u1_1[2]] = p1
      _u1_3[1][_u1_3[2]] = _c1_2.Position
      return
    end
  end)(_openUpv(_uv, _R, 13), _R[6], _openUpv(_uv, _R, 12))
  v7(v8, v14)
  _R[11].DragContinue:Connect((function(_u1_1, _c1_2, _c1_3, _u1_4, _c1_5)
    return function(D)
      local startPos = _u1_1[1][_u1_1[2]]
      if not D or not startPos or not startPos.X or not startPos.Y then
        return
      end
      local w = math.max(D.X - startPos.X.Offset, _c1_2.X)
      local h = math.max(D.Y - startPos.Y.Offset, _c1_2.Y)
      _c1_3.Size = UDim2.fromOffset(w, h)
      _u1_4[1][_u1_4[2]] = Vector2.new(w, h)
      for P, l in pairs(_c1_5) do
        if l and P then
          l.Size = UDim2.fromScale(1, 0)
          Atlas.UI.Controls.RefreshFolder(P, true)
        end
      end
    end
  end)(_openUpv(_uv, _R, 12), _R[88], _R[6], _openUpv(_uv, _R, 89), _R[80]))
  v165 = (function(_c1_1, _c1_2, _u1_3)
    return function(p1)
      _c1_1.Visible = p1
      local curSize = _u1_3[1][_u1_3[2]]
      local targetH = p1 and curSize.Y or 25
      Atlas.Services.TweenService:Create(_c1_2, MAIN_BAR_TWEEN, { Size = UDim2.fromOffset(curSize.X, targetH) }):Play()
    end
  end)(frame, _R[6], _openUpv(_uv, _R, 89))
  _R[162](_R[6], "Atlas v1.2", v165)
  _closeUpv(_uv, _R, 12)
  _closeUpv(_uv, _R, 13)
  Atlas.UI.AddDivider = function(section, p2)
    if not (section and section.Box) then
      return
    end
    local ha = Atlas.UI.Templates.ha:Clone()
    if p2 then
      ha.Size = UDim2.new(1, 0, 0, p2)
    end
    ha.Parent = section.Box
  end
  Atlas.UI.AddLabel = (function(_c1_1, _c1_2, _u1_3)
    return function(p1, section, p3)
      local textStr = tostring(p1 or "")
      local label = Atlas.UI.Templates.label:Clone()
      label.Text = textStr
      label.Size = UDim2.new(1, 0, 0, 17)
      if p3 then
        _c1_1[section] = label
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.TextWrapped = true
        local curW = _u1_3[1][_u1_3[2]] and _u1_3[1][_u1_3[2]].X or 450
        local maxW = math.max(50, (_c1_2 and (curW / 2) or curW) - 47 - 15)
        local okSz, sz = pcall(function()
          return Atlas.Services.TextService:GetTextSize(textStr, 13, Enum.Font.GothamSemibold, Vector2.new(maxW, 40))
        end)
        label.Size = UDim2.new(1, 0, 0, (okSz and sz and sz.Y) or 17)
      end
      label.Parent = section.Box
      return label
    end
  end)(_R[80], _R[82], _openUpv(_uv, _R, 89))
  Atlas.UI.AddTab = (function(_c1_1, _u1_2, _u1_3, _u1_4, _c1_5, _c1_6)
    return function(p1, p2, p3, p4, p5)
      local nameStr = tostring(p1 or "Tab")
      local tabbutton = Atlas.UI.Templates.tabbutton:Clone()
      tabbutton.Name = nameStr .. "TabButton"
      tabbutton.Text = "       " .. nameStr
      tabbutton.ClipsDescendants = true
      if p3 then
        tabbutton.ImageLabel.Image = p3
      end
      local v41 = Atlas.UI.Templates.tab:Clone()
      local v3 = v41.Frame
      Atlas.UI.Templates[nameStr .. "Tab1"] = v41
      local v4 = nil
      local v5 = nil
      if _c1_1 and p4 then
        local tab2 = Atlas.UI.Templates.tab:Clone()
        v4 = tab2.Frame
        Atlas.UI.Templates[nameStr .. "Tab2"] = tab2
        tab2.Position = UDim2.new(0.5, 55, 0, 30)
        v41.Size = UDim2.new(0.5, -54, 1, -30)
        tab2.Size = v41.Size
        v5 = tab2
      end
      tabbutton.MouseEnter:Connect(function()
        if _u1_2[1][_u1_2[2]] ~= tabbutton then
          Atlas.Services.TweenService:Create(tabbutton, TAB_TWEEN, { BackgroundTransparency = 0.9 }):Play()
        end
      end)
      tabbutton.MouseLeave:Connect(function()
        if _u1_2[1][_u1_2[2]] ~= tabbutton then
          Atlas.Services.TweenService:Create(tabbutton, TAB_TWEEN, { BackgroundTransparency = 0.96 }):Play()
        end
      end)
      tabbutton.MouseButton1Click:Connect((function(_c2_1)
        return function()
          if _u1_2[1][_u1_2[2]] == tabbutton then
            return
          end
          local prevTab1 = _u1_3[1][_u1_3[2]]
          if prevTab1 then
            prevTab1.Parent = nil
          end
          local prevTab2 = _u1_4[1][_u1_4[2]]
          if prevTab2 then
            prevTab2.Parent = nil
          end
          local prevBtn = _u1_2[1][_u1_2[2]]
          if prevBtn then
            Atlas.Services.TweenService:Create(prevBtn, TAB_TWEEN, { BackgroundTransparency = 0.96 }):Play()
          end
          Atlas.Services.TweenService:Create(tabbutton, TAB_TWEEN, { BackgroundTransparency = 0.85 }):Play()
          v41.Parent = _c1_5
          _u1_2[1][_u1_2[2]] = tabbutton
          _u1_3[1][_u1_3[2]] = v41
          if _c1_1 and p4 and _c2_1 then
            _c2_1.Parent = _c1_5
            _u1_4[1][_u1_4[2]] = _c2_1
          else
            _u1_4[1][_u1_4[2]] = nil
          end
          if type(task) == "table" and type(task.defer) == "function" then
            task.defer(function()
              if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
                Atlas.UI.Controls.RefreshAllOpenFolders(v3)
                if v4 then
                  Atlas.UI.Controls.RefreshAllOpenFolders(v4)
                end
              end
            end)
          end
        end
      end)(v5))
      if p5 then
        Atlas.Services.TweenService:Create(tabbutton, TAB_TWEEN, { BackgroundTransparency = 0.85 }):Play()
        v41.Parent = _c1_5
        _u1_2[1][_u1_2[2]] = tabbutton
        _u1_3[1][_u1_3[2]] = v41
        if _c1_1 and p4 and v5 then
          v5.Parent = _c1_5
          _u1_4[1][_u1_4[2]] = v5
        else
          _u1_4[1][_u1_4[2]] = nil
        end
      end
      tabbutton.Parent = _c1_6
      return v3, 243088035, v4
    end
  end)(_R[82], _openUpv(_uv, _R, 79), _openUpv(_uv, _R, 77), _openUpv(_uv, _R, 78), _R[6], _R[87])
  Atlas.UI.Sections = Atlas.UI.Sections or {}
  local function measureSectionHeight(section)
    local total = 37
    if not (section and section.Box) then
      return total
    end
    for _, v in ipairs(section.Box:GetChildren()) do
      local cn = v.ClassName
      if cn ~= "UIPadding" and cn ~= "UIListLayout" and cn ~= "UICorner" and cn ~= "UIStroke" and v.Visible then
        local h = (v.AbsoluteSize and type(v.AbsoluteSize.Y) == "number") and v.AbsoluteSize.Y or 0
        if h <= 0 and v.Size and v.Size.Y then
          h = tonumber(v.Size.Y.Offset) or 0
        end
        if h <= 0 then
          h = 20
        end
        total = total + (h + 4)
      end
    end
    return total
  end

  Atlas.UI.AddSection = (function(_c1_1)
    return function(p1, p2, p3)
      local v3, v6, v9, v10, folder, v17, v2
      v10 = { Dropdowns = {} }
      folder = Atlas.UI.Templates.folder:Clone()
      v9 = folder.TextButton
      v3 = folder.Frame
      v17 = folder.Box
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      local boxKey = Atlas.State.SyncCounter
      Atlas.UI.Templates[boxKey] = v17
      v17.Parent = nil
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      local frameKey = Atlas.State.SyncCounter
      Atlas.UI.Templates[frameKey] = v3
      v3.Parent = nil
      table.insert(Atlas.UI.Elements.uicolor, { v3, v3.BackgroundColor3, true })
      table.insert(Atlas.UI.Elements.uicolor, { v9, v9.BackgroundColor3, true })
      v9.Text = "   " .. tostring(p1 or "")
      if _c1_1 then
        if not p3 then
          p3 = p2
        end
      else
        p3 = p2
      end
      folder.Parent = p3
      v6 = function()
        Atlas.UI.Controls.ToggleFolder(v10, not v10.Open, true)
        return
      end
      v9.MouseButton1Click:Connect(v6)
      v10.Instance = folder
      v10.Indicator = v9.ImageLabel
      v10.Frame = v3
      v10.Box = v17
      v10.ParentFrame = p3
      v10._tplBoxKey = boxKey
      v10._tplFrameKey = frameKey
      table.insert(Atlas.UI.Sections, v10)
      return v10
    end
  end)(_R[82])
  Atlas.UI.Controls.RefreshFolder = (function(_c1_1)
    return function(section, instant)
      if not (section and section.Instance and (section.StartSize or section.Open)) then
        return
      end
      if section.Dropdowns then
        for k in pairs(section.Dropdowns) do
          k.Open = false
          if k.Box then k.Box.Size = UDim2.new(1, 0, 1, -20) end
          if k.Objects then k.Objects.CanvasSize = UDim2.new() end
          if k.Instance then k.Instance.Size = UDim2.fromOffset(k.Instance.Size.X.Offset, 20) end
          if k.Indicator then k.Indicator.Rotation = -90 end
        end
      end
      local v9 = measureSectionHeight(section)
      section.StartSize = v9
      local udim = section.Open and UDim2.new(1, 0, 0, v9) or UDim2.new(1, 0, 0, 23)
      if instant then
        section.Instance.Size = udim
        return
      end
      Atlas.Services.TweenService:Create(section.Instance, _c1_1, { Size = udim }):Play()
    end
  end)(_R[10])
  Atlas.UI.Controls.RefreshAllOpenFolders = function(onlyParentFrame)
    if type(Atlas.UI.Sections) ~= "table" then
      return
    end
    for _, sec in ipairs(Atlas.UI.Sections) do
      if sec and sec.Open and not sec.IgnoreTween and sec.Instance and sec.Instance.Parent then
        if (not onlyParentFrame) or sec.ParentFrame == onlyParentFrame then
          pcall(Atlas.UI.Controls.RefreshFolder, sec, true)
        end
      end
    end
  end
  Atlas.UI.Controls.ToggleFolder = (function(_c1_1)
    return function(section, p2, p3)
      if not (section and section.Instance) then
        return
      end
      if p2 and section.OnFirstOpen then
        local firstOpen = section.OnFirstOpen
        section.OnFirstOpen = nil
        if type(firstOpen) == "table" and type(firstOpen[1]) == "function" then
          firstOpen[1](firstOpen[2], firstOpen[3], firstOpen[4], firstOpen[5])
        end
      end
      section.Open = p2
      if section.Frame then section.Frame.Visible = p2 end
      if section.Box then
        section.Box.BackgroundTransparency = p2 and 0.96 or 1
        section.Box.ClipsDescendants = not p2
        -- Parent Box & Frame BEFORE measuring so Roblox resolves AbsoluteSize cleanly (with Offset fallback if layout deferred)
        section.Box.Parent = p2 and section.Instance or nil
      end
      if section.Frame then
        section.Frame.Parent = p2 and section.Instance or nil
      end
      local v17 = 37
      if p2 and not section.IgnoreTween then
        v17 = measureSectionHeight(section)
        section.StartSize = v17
      elseif not section.StartSize then
        v17 = measureSectionHeight(section)
        section.StartSize = v17
      end
      local udim = (p2 and not section.IgnoreTween) and UDim2.new(1, 0, 0, v17) or UDim2.new(1, 0, 0, 23)
      local rot = p2 and 90 or 180
      if p3 then
        Atlas.Services.TweenService:Create(section.Instance, _c1_1, { Size = udim }):Play()
        if section.Indicator then
          Atlas.Services.TweenService:Create(section.Indicator, _c1_1, { Rotation = rot }):Play()
        end
      else
        section.Instance.Size = udim
        if section.Indicator then
          section.Indicator.Rotation = rot
        end
      end
    end
  end)(_R[10])
  Atlas.UI.AddButton = function(p1, section, p3)
    if not (section and section.Box) then
      return
    end
    local labelStr = tostring(p1 or "")
    local button = Atlas.UI.Templates.button:Clone()
    button.Text = labelStr
    local okSz, sz = pcall(function()
      return Atlas.Services.TextService:GetTextSize(labelStr, 13, Enum.Font.GothamBold, Vector2.new(200, 200))
    end)
    button.Size = UDim2.fromOffset(((okSz and sz and sz.X) or 70) + 20, 20)
    button.Parent = section.Box
    table.insert(Atlas.UI.Elements.uicolor, { button, button.BackgroundColor3 })
    button.MouseButton1Click:Connect(function()
      local icon = Instance.new("ImageLabel")
      icon.BackgroundTransparency = 1
      icon.Image = "rbxassetid://266543268"
      icon.ImageTransparency = 0.5
      icon.Parent = button
      local okM, mouse = pcall(function() return Atlas.Player.LocalPlayer:GetMouse() end)
      local mx = (okM and mouse and type(mouse.X) == "number") and mouse.X or (button.AbsolutePosition.X + button.AbsoluteSize.X * 0.5)
      local my = (okM and mouse and type(mouse.Y) == "number") and mouse.Y or (button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5)
      local ax = (icon.AbsolutePosition and type(icon.AbsolutePosition.X) == "number") and icon.AbsolutePosition.X or 0
      local ay = (icon.AbsolutePosition and type(icon.AbsolutePosition.Y) == "number") and icon.AbsolutePosition.Y or 0
      icon.Position = UDim2.fromOffset(mx - ax, my - ay)
      local rippleSize = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 1.5
      pcall(function()
        icon:TweenSizeAndPosition(UDim2.fromOffset(rippleSize, rippleSize), UDim2.new(0.5, -rippleSize / 2, 0.5, -rippleSize / 2), "Out", "Quad", 0.5, false, nil)
      end)
      local tween = Atlas.Services.TweenService:Create(icon, RIPPLE_TWEEN, { ImageTransparency = 1 })
      local cleaned = false
      local function destroyIcon()
        if not cleaned then
          cleaned = true
          pcall(function() icon:Destroy() end)
        end
      end
      if tween and tween.Completed then
        local conn
        conn = tween.Completed:Connect(function()
          if conn then pcall(function() conn:Disconnect() end) end
          destroyIcon()
        end)
      end
      if type(task) == "table" and type(task.delay) == "function" then
        task.delay(0.6, destroyIcon)
      end
      if tween then
        tween:Play()
      end
      if type(p3) == "function" then
        p3()
      end
    end)
  end
  Atlas.UI.AddToggle = function(p1, section, p3, p4, p5, p6, p7)
    if not (section and section.Box) then
      return nil
    end
    local labelStr = tostring(p1 or "")
    local v6 = {}
    local switch = Atlas.UI.Templates.switch:Clone()
    local v3 = switch.TextButton
    local v9 = v3.TextLabel
    if not p7 then
      table.insert(Atlas.UI.Elements.uicolor, { v3, v3.BackgroundColor3 })
    end
    v9.Text = labelStr
    switch.Parent = section.Box
    if p6 then
      if p6.Tooltip then
        local tipBtn = Instance.new("ImageButton")
        tipBtn.AutoButtonColor = false
        tipBtn.BackgroundTransparency = 1
        tipBtn.Image = "rbxassetid://10723415903"
        tipBtn.ImageTransparency = 0.5
        tipBtn.Position = UDim2.new(1, -15, 0, 3)
        tipBtn.Size = UDim2.new(0, 15, 0, 15)
        tipBtn.Parent = switch
        tipBtn.MouseButton1Click:Connect(function()
          Atlas.UI.Notify(labelStr, p6.Tooltip)
        end)
      end
      if p6.Icon then
        local ico = Instance.new("ImageLabel")
        ico.BackgroundTransparency = 1
        ico.Image = p6.Icon
        ico.Position = UDim2.new(0, 5, 0, 5)
        ico.Size = UDim2.new(0, 12, 0, 12)
        ico.Parent = switch
        v3.Position = UDim2.new(0, 22, 0, 0)
      end
    end
    v3.MouseButton1Click:Connect(function()
      Atlas.UI.Controls.ToggleSwitch(v6)
    end)
    v6.Callback = p3
    v6.Value1 = p4
    v6.Value2 = p5
    v6.Options = p6
    v6.Toggled = false
    v6.Instance = switch
    v6.TextButton = v3
    v6.Title = v9
    v6.Text = labelStr
    return v6
  end
  Atlas.UI.Controls.ToggleSwitch = function(p1, p2, p3)
    if not p1 then
      return
    end
    if p2 ~= nil then
      p1.Toggled = not p2
    end
    local opts = p1.Options
    local v8 = p1.Value1
    if not p1.Toggled and opts then
      local blockedMsg = nil
      if opts.Tween and not (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement ~= "Walk") then
        blockedMsg = "Tween must be enabled in config tab"
      elseif opts.FaceFires and not (Atlas.Config and Atlas.Config.face and Atlas.Config.face.fires) then
        blockedMsg = "Face fires must be enabled"
      elseif opts.Cannon and not (Atlas.Config and Atlas.Config.vars and (Atlas.Config.vars.movement ~= "Walk" or Atlas.Config.vars.cannon)) then
        blockedMsg = "You must enable the red cannon"
      elseif opts.Bee and not (Atlas.Config and Atlas.Config.hive and type(Atlas.Config.hive.bee) == "table" and next(Atlas.Config.hive.bee) ~= nil) then
        blockedMsg = "No bee selected"
      elseif opts.Group and not (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.group == true) then
        local inGroup = false
        local grps = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Groups")
        if type(grps) == "table" then
          for gk, gv in pairs(grps) do
            if gv == 3982592 or ((gk == 3982592 or gk == "3982592") and gv) then
              inGroup = true
              break
            end
          end
        end
        if not inGroup then
          blockedMsg = "You must join the bss group"
        end
      end
      if blockedMsg then
        if p1.TextButton then p1.TextButton.Text = "" end
        Atlas.UI.Notify(p1.Text, blockedMsg)
        if v8 and p1.Value2 ~= nil then
          v8[p1.Value2] = false
          Atlas.Utils.SaveConfig()
        end
        return
      end
    end
    local newState = not p1.Toggled
    if p1.TextButton then
      p1.TextButton.Text = newState and utf8.char(10003) or ""
    end
    p1.Toggled = newState
    if v8 and p1.Value2 ~= nil then
      v8[p1.Value2] = newState
      Atlas.Utils.SaveConfig()
    end
    if not p3 and type(p1.Callback) == "function" then
      p1.Callback(newState)
    end
  end
  Atlas.UI.AddTextBox = function(p1, p2, section, p4, p5, p6, p7)
    if not (section and section.Box) then
      return nil
    end
    local textbox = Atlas.UI.Templates.textbox:Clone()
    local v8 = textbox.TextBox
    if p7 and p7.Size then
      textbox.Size = UDim2.fromOffset(p7.Size, 20)
    end
    v8.PlaceholderText = tostring(p1 or "")
    textbox.Parent = section.Box
    v8.FocusLost:Connect(function()
      if p7 and p7.Number then
        local v7 = tonumber(v8.Text)
        if v7 and v7 == v7 and math.abs(v7) ~= math.huge then
          if p5 and p6 ~= nil then
            p5[p6] = v7
            Atlas.Utils.SaveConfig()
          end
          if type(p4) == "function" then
            p4(v7)
          end
          if p7.Clear then
            v8.Text = ""
          end
        else
          v8.Text = ""
        end
      else
        if p5 and p6 ~= nil then
          p5[p6] = v8.Text
          Atlas.Utils.SaveConfig()
        end
        if type(p4) == "function" then
          p4(v8.Text)
        end
        if p7 and p7.Clear then
          v8.Text = ""
        end
      end
    end)
    return {
      Instance = v8,
      Callback = p4,
      Number = p7 and p7.Number or nil,
      Clear = p7 and p7.Clear or nil,
    }
  end
  Atlas.UI.Controls.SetTextBox = function(p1, p2)
    if not (p1 and p1.Instance) then
      return
    end
    if not p2 then
      p2 = ""
    end
    if p1.Number then
      local v1 = tonumber(p2)
      if v1 and v1 == v1 and math.abs(v1) ~= math.huge then
        if not p1.Clear then
          p1.Instance.Text = tostring(p2)
        end
        if type(p1.Callback) == "function" then
          p1.Callback(v1)
        end
      else
        p1.Instance.Text = ""
      end
    else
      local s = tostring(p2)
      if not p1.Clear then
        p1.Instance.Text = s
      end
      if type(p1.Callback) == "function" then
        p1.Callback(s)
      end
    end
  end
  Atlas.UI.AddDropdown = function(p1, section, p3, p4, p5, p6, p7, target)
    if not (section and section.Box) then
      return nil
    end
    local labelStr = tostring(p1 or "")
    local v18 = {}
    local dropdown = Atlas.UI.Templates.dropdown:Clone()
    if target then
      if target.Width then
        dropdown.Size = UDim2.fromOffset(target.Width, 20)
      elseif target.Full then
        dropdown.Size = UDim2.new(1, 0, 0, 20)
      end
    end
    local v4 = dropdown.Frame
    local k2 = v4.ScrollingFrame
    local v17 = dropdown.TextButton
    local v19 = v17.ImageLabel
    v17.Text = "   " .. labelStr
    dropdown.Parent = section.Box
    v17.MouseButton1Click:Connect(function()
      if 0 < v18.ItemCount then
        Atlas.UI.Controls.ToggleDropdown(v18, section, not v18.Open)
      end
    end)
    v18.Options = target
    v18.Callback = p5
    v18.Value1 = p6
    v18.Value2 = p7
    v18.ItemCount = 0
    v18.Items = {}
    v18.Instance = dropdown
    v18.Indicator = v19
    v18.Box = v4
    v18.Objects = k2
    v18.Button = v17
    v18.Text = labelStr
    if target and target.Start then
      Atlas.UI.Controls.AddDropdownItem(v18, section, target.Start)
    end
    if p3 == "Players" then
      for _, plr in ipairs(Atlas.Services.Players:GetPlayers()) do
        if plr ~= Atlas.Player.LocalPlayer and plr.Name then
          Atlas.UI.Controls.AddDropdownItem(v18, section, plr.Name)
        end
      end
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerAdded:Connect(function(plr)
        if plr and plr.Name then
          Atlas.UI.Controls.AddDropdownItem(v18, section, plr.Name)
        end
      end))
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerRemoving:Connect(function(plr)
        if plr and plr.Name then
          Atlas.UI.Controls.RemoveDropdownItem(v18, plr.Name)
        end
      end))
    elseif type(p3) == "table" then
      local items = p3
      if p4 then
        items = {}
        for key in pairs(p3) do
          table.insert(items, key)
        end
        table.sort(items)
      end
      for _, val in ipairs(items) do
        Atlas.UI.Controls.AddDropdownItem(v18, section, val)
      end
    end
    if target and target.Field and Atlas.UI.Elements and Atlas.UI.Elements.fields then
      table.insert(Atlas.UI.Elements.fields, { v18, section })
    end
    if section.Dropdowns then
      section.Dropdowns[v18] = true
    end
    return v18
  end
  v93 = function(p1, p2, p3)
    local hasIcon = p1[3]
    local label = tostring(p2)
    if p3 then
      local txt = "   " .. utf8.char(10003) .. (hasIcon and "      " or " ") .. label
      return txt, hasIcon and 20 or nil
    else
      local txt = (hasIcon and "       " or "   ") .. label
      return txt, hasIcon and 5 or nil
    end
  end
  Atlas.UI.Controls.ToggleDropdown = (function(_c1_1, _c1_2)
    return function(section, p2, p3)
      if not (section and section.Instance) then
        return
      end
      section.Open = p3
      if section.Box then
        section.Box.Size = UDim2.new(1, 0, 1, p3 and -25 or -20)
      end
      local v8 = section.Options
      local v = 0
      if p3 then
        v = (section.ItemCount or 0) * 20 + 5
        if 160 < v then
          if section.Objects then
            section.Objects.CanvasSize = UDim2.new(1, 0, 1, v - 160)
          end
          v = 160
        end
      else
        if section.Objects then
          section.Objects.CanvasSize = UDim2.new()
        end
        v = 0
      end
      local targetSize = (v8 and v8.Full) and UDim2.new(1, 0, 0, v + 20) or UDim2.fromOffset(section.Instance.Size.X.Offset, v + 20)
      Atlas.Services.TweenService:Create(section.Instance, _c1_1, { Size = targetSize }):Play()
      if section.Indicator then
        Atlas.Services.TweenService:Create(section.Indicator, _c1_1, { Rotation = p3 and 90 or -90 }):Play()
      end
      if p2 and not p2.IgnoreTween and p2.Instance and p2.Dropdowns then
        local extraH = 0
        for dd in pairs(p2.Dropdowns) do
          if dd.Open then
            local dh = (dd.ItemCount or 0) * 20 + 5
            if dh > 160 then dh = 160 end
            extraH = extraH + dh
          end
        end
        Atlas.Services.TweenService:Create(p2.Instance, _c1_1, { Size = UDim2.new(1, 0, 0, (p2.StartSize or 37) + extraH) }):Play()
      end
      if p3 or not v8 or not v8.Close then
        return
      end
      local selected = {}
      for k2, entry in pairs(section.Items or {}) do
        if entry[2] then
          selected[k2] = true
          entry[2] = false
          local txt, iconX = _c1_2(entry, k2, false)
          entry[1].Text = txt
          if iconX and entry[3] then
            entry[3].Position = UDim2.new(0, iconX, 0.5, -7.5)
          end
        end
      end
      if type(section.Callback) == "function" then
        section.Callback(selected)
      end
    end
  end)(_R[10], v93)
  Atlas.UI.Controls.AddDropdownItem = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      if not p1 or p3 == nil then
        return
      end
      if p1.Items and p1.Items[p3] then
        Atlas.UI.Controls.RemoveDropdownItem(p1, p3)
      end
      local dropdownitem = Atlas.UI.Templates.dropdownitem:Clone()
      if Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
        table.insert(Atlas.UI.Elements.uicolor, { dropdownitem, dropdownitem.BackgroundColor3 })
      end
      local v10 = p1.Options
      local v11 = p1.Callback
      local v13 = p1.Value1
      local v14 = p1.Value2
      local v3 = v10 and v10.Blacklist or nil
      local v1 = { dropdownitem, v3 }
      p1.Items[p3] = v1
      p1.ItemCount = (p1.ItemCount or 0) + 1
      if v10 and (v10.Field or v10.Planter or v10.Drives) then
        local icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        local img = (v10.Field and _c1_1[p3]) or (v10.Planter and _c1_2[p3]) or (v10.Drives and _c1_3[p3]) or ""
        icon.Image = img
        icon.Position = UDim2.new(0, v3 and 20 or 5, 0.5, -7.5)
        icon.Size = UDim2.new(0, 15, 0, 15)
        icon.Parent = dropdownitem
        icon.ZIndex = 2
        v1[3] = icon
      end
      dropdownitem.Text = _c1_4(v1, p3, v3)
      dropdownitem.Parent = p1.Objects
      dropdownitem.MouseEnter:Connect(function()
        dropdownitem.BackgroundTransparency = 0
      end)
      dropdownitem.MouseLeave:Connect(function()
        dropdownitem.BackgroundTransparency = 1
      end)
      if v10 and v10.Multiple then
        dropdownitem.MouseButton1Click:Connect((function(_c2_1)
          return function()
            local v6 = not v1[2]
            v1[2] = v6
            local txt, iconX = _c1_4(v1, p3, v6)
            dropdownitem.Text = txt
            if iconX and v1[3] then
              v1[3].Position = UDim2.new(0, iconX, 0.5, -7.5)
            end
            if not (v10 and v10.Close) then
              local v9 = {}
              for k, entry in pairs(p1.Items) do
                local checked = entry[2]
                if (_c2_1 and not checked) or (not _c2_1 and checked) then
                  v9[k] = true
                end
              end
              local prev = nil
              if v13 and v14 ~= nil then
                prev = v13[v14]
                v13[v14] = v9
                Atlas.Utils.SaveConfig()
              end
              if type(v11) == "function" then
                v11(v9, prev)
              end
            end
          end
        end)(v3))
      else
        dropdownitem.MouseButton1Click:Connect(function()
          Atlas.UI.Controls.ToggleDropdown(p1, p2, false)
          if not (v10 and v10.Clear) and p1.Button then
            p1.Button.Text = "   " .. p1.Text .. ": " .. tostring(p3)
          end
          local prev = nil
          if v13 and v14 ~= nil then
            prev = v13[v14]
            v13[v14] = p3
            Atlas.Utils.SaveConfig()
          end
          if type(v11) == "function" then
            v11(p3, prev)
          end
        end)
      end
    end
  end)(_R[84], _R[85], _R[86], v93)
  Atlas.UI.Controls.RemoveDropdownItem = function(p1, p2)
    if not (p1 and p1.Items) then
      return
    end
    local v1 = p1.Items[p2]
    if v1 then
      if v1[1] then pcall(function() v1[1]:Destroy() end) end
      p1.Items[p2] = nil
      p1.ItemCount = math.max(0, (p1.ItemCount or 0) - 1)
    end
  end
  Atlas.UI.Controls.RemoveAllDropdownItems = function(p1)
    if not p1 then
      return
    end
    if p1.Items then
      for _, v in pairs(p1.Items) do
        if v[1] then pcall(function() v[1]:Destroy() end) end
      end
    end
    p1.Items = {}
    p1.ItemCount = 0
    p1.Open = false
    if p1.Objects then
      p1.Objects.CanvasSize = UDim2.new()
    end
  end
  Atlas.UI.Controls.SetDropdown = (function(_c1_1)
    return function(p1, p2, p3)
      if not p1 then
        return
      end
      local v2 = p1.Options
      local v8 = p1.Callback
      local v9 = p1.Value1
      local v10 = p1.Value2
      if v2 and v2.Multiple then
        local isBlacklist = v2.Blacklist
        local p2Table = type(p2) == "table" and p2 or nil
        if p2Table then
          for k, val in pairs(p2Table) do
            local checked = isBlacklist and (not val) or val
            local entry = p1.Items[k]
            if entry then
              entry[2] = checked
              local txt, iconX = _c1_1(entry, k, checked)
              entry[1].Text = txt
              if iconX and entry[3] then
                entry[3].Position = UDim2.new(0, iconX, 0.5, -7.5)
              end
            end
          end
        end
        local defaultChecked = isBlacklist and true or nil
        for k2, entry in pairs(p1.Items) do
          if not p2Table or rawget(p2Table, k2) == nil then
            entry[2] = defaultChecked
            local txt, iconX = _c1_1(entry, k2, defaultChecked)
            entry[1].Text = txt
            if iconX and entry[3] then
              entry[3].Position = UDim2.new(0, iconX, 0.5, -7.5)
            end
          end
        end
      else
        if p1.Button then
          if p2 ~= nil and p2 ~= false then
            p1.Button.Text = "   " .. p1.Text .. ": " .. tostring(p2)
          else
            p1.Button.Text = "   " .. p1.Text
          end
        end
      end
      local prev = nil
      if v9 and v10 ~= nil then
        prev = v9[v10]
        v9[v10] = p2
        Atlas.Utils.SaveConfig()
      end
      if type(v8) == "function" and not p3 then
        v8(p2, prev)
      end
    end
  end)(v93)
  Atlas.UI.AddSlider = function(p1, section, p3, p4, p5, p6, p7, p8)
    if not (section and section.Box) then
      return nil
    end
    local v4 = {}
    local v5 = nil
    local v6 = nil
    local slider = Atlas.UI.Templates.slider:Clone()
    slider.Parent = section.Box
    local v9 = slider.Frame
    local val = slider.Value
    local v12 = slider.TextButton.UIDragDetector
    local isLeft = p8 and p8.Left or nil
    local isScale = p8 and p8.Scale or nil
    local isDecimal = p8 and p8.Decimal or nil
    local resStep = p8 and p8.Res or nil
    local v17 = slider.TextLabel
    local titleStr = tostring(p1 or "")
    v17.Text = isLeft and ("   " .. titleStr) or titleStr
    if isLeft then
      v17.TextXAlignment = Enum.TextXAlignment.Left
      v17.Position = UDim2.new(0, 0, 0.5, -10)
    end
    v12.DragStart:Connect(function()
      v5 = slider.AbsolutePosition.X
      v6 = slider.AbsoluteSize.X
    end)
    v12.DragContinue:Connect(function(D)
      if not D or not v5 or not v6 or v6 <= 0 then return end
      local minVal = tonumber(v4.Min) or 0
      local maxVal = tonumber(v4.Max) or minVal
      if maxVal < minVal then maxVal = minVal end
      local clampedPx = math.clamp(D.X - v5, 0, v6)
      local rawVal = minVal + (clampedPx / v6) * (maxVal - minVal)
      v9.Size = isScale and UDim2.new(clampedPx / v6, 0, 0, 20) or UDim2.fromOffset(clampedPx, 20)
      local rounded
      if type(resStep) == "number" and resStep > 0 then
        rounded = math.floor(math.floor(rawVal / resStep) * resStep * 100) / 100
      elseif isDecimal then
        rounded = math.floor(rawVal * 10) / 10
      else
        rounded = math.floor(rawVal)
      end
      rounded = math.clamp(rounded, minVal, maxVal)
      val.Text = tostring(rounded)
      local prev = v4._lastVal
      if p6 and p7 ~= nil then
        prev = p6[p7]
        p6[p7] = rounded
      end
      v4._lastVal = rounded
      if type(p3) == "function" and prev ~= rounded then
        p3(rounded)
      end
    end)
    v12.DragEnd:Connect(function()
      Atlas.Utils.SaveConfig()
    end)
    v4.Options = p8
    v4.Callback = p3
    v4.Value1 = p6
    v4.Value2 = p7
    v4.Min = p4
    v4.Max = p5
    v4.Instance = slider
    v4.Indicator = v9
    v4.Value = val
    v4.Text = v17
    return v4
  end
  Atlas.UI.Controls.SetSlider = (function(_c1_1, _c1_2)
    return function(p1, p2, p3, p4)
      if not p1 then
        return
      end
      local minVal = tonumber(p1.Min) or 0
      local maxVal = tonumber(p1.Max) or minVal
      if maxVal < minVal then
        maxVal = minVal
      end
      local _num = tonumber(p2)
      if _num == nil or _num ~= _num then
        _num = minVal
      end
      local v1 = math.clamp(_num, minVal, maxVal)
      local trackW
      if p4 and p1.Instance and p1.Instance.AbsoluteSize and type(p1.Instance.AbsoluteSize.X) == "number" then
        trackW = p1.Instance.AbsoluteSize.X
      else
        local baseW = (_c1_2 and _c1_2.AbsoluteSize and type(_c1_2.AbsoluteSize.X) == "number") and _c1_2.AbsoluteSize.X or 450
        trackW = _c1_1 and (baseW * 0.5 - 47 - 30) or (baseW - 95 - 30)
      end
      local _span = maxVal - minVal
      local _ratio = (_span > 0) and ((v1 - minVal) / _span) or 0
      if p1.Indicator then
        if p1.Options and p1.Options.Scale then
          p1.Indicator.Size = UDim2.new(_ratio, 0, 0, 20)
        else
          p1.Indicator.Size = UDim2.fromOffset(_ratio * math.max(0, trackW), 20)
        end
      end
      local resStep = p1.Options and p1.Options.Res or nil
      local isDecimal = p1.Options and p1.Options.Decimal or nil
      local rounded
      if type(resStep) == "number" and resStep > 0 then
        rounded = math.floor(math.floor(v1 / resStep) * resStep * 100) / 100
      elseif isDecimal then
        rounded = math.floor(v1 * 10) / 10
      else
        rounded = math.floor(v1)
      end
      rounded = math.clamp(rounded, minVal, maxVal)
      if p1.Value then
        p1.Value.Text = tostring(rounded)
      end
      local prev = p1._lastVal
      if p1.Value1 and p1.Value2 ~= nil then
        prev = p1.Value1[p1.Value2]
        p1.Value1[p1.Value2] = rounded
        Atlas.Utils.SaveConfig()
      end
      p1._lastVal = rounded
      if type(p1.Callback) == "function" and not p3 and prev ~= rounded then
        p1.Callback(rounded)
      end
    end
  end)(_R[82], _R[6])
  Atlas.UI.HSVToColor = function(p1, p2, p3)
    local h = math.clamp(tonumber(p1) or 0, 0, 1)
    local s = math.clamp(tonumber(p2) or 0, 0, 1)
    local v = math.clamp(tonumber(p3) or 0, 0, 1)
    local col = Color3.fromHSV(h, s, v)
    local r = math.round(col.R * 255)
    local g = math.round(col.G * 255)
    local b = math.round(col.B * 255)
    return col, string.format("#%02X%02X%02X", r, g, b), string.format("%d, %d, %d", r, g, b)
  end
  _R[178] = 289485110
  Atlas.UI.AddColorPicker = (function(_c1_1, _c1_2)
    return function(p1, p2, section, p4, p5, p6)
      local v4, button, v3
      button = Atlas.UI.Templates.button:Clone()
      button.Text = p2
      button.Size = UDim2.fromOffset(Atlas.Services.TextService:GetTextSize(p2, 13, Enum.Font.GothamBold, Vector2.new(200, 200)).X + 20, 20)
      button.Parent = section.Box
      table.insert(Atlas.UI.Elements.uicolor, { button, button.BackgroundColor3 })
      v4 = function()
        if Atlas.UI.ActiveBeeSelect then
          local prevModal = Atlas.UI.ActiveBeeSelect[1]
          pruneModalResources(prevModal)
          if prevModal then pcall(function() prevModal:Destroy() end) end
          Atlas.UI.ActiveBeeSelect = nil
        end
        local v14 = Atlas.Services.GetService("GuiService"):GetGuiInset()
        local v16, v18, v19 = 0, 1, 1
        local screenSz = Atlas.UI.ScreenGui.AbsoluteSize
        if not screenSz or screenSz.X <= 0 or screenSz.Y <= 0 then
          local okVp, vp = pcall(function()
            local cam = workspace and workspace.CurrentCamera
            return cam and cam.ViewportSize
          end)
          screenSz = (okVp and vp and vp.X > 0 and vp.Y > 0) and vp or Vector2.new(800, 600)
        end
        local modal = Atlas.UI.Templates.modal:Clone()
        local vec2 = Vector2.new(225, 358)
        local posX = math.clamp(screenSz.X / 2 - 112.5, 4, math.max(4, screenSz.X - vec2.X - 4))
        local posY = math.clamp(0.065 * screenSz.Y, 36, math.max(36, screenSz.Y - vec2.Y - 8))
        modal.Position = UDim2.fromOffset(posX, posY)
        modal.Size = UDim2.new(0, 225, 0, 358)
        local v21 = modal.Frame.ScrollingFrame
        local origSearch = v21:FindFirstChild("TextBox")
        if origSearch then origSearch:Destroy() end
        _c1_1(modal, "Color Picker", function(expanded)
          Atlas.Services.TweenService:Create(modal, MAIN_BAR_TWEEN, {
            Size = UDim2.fromOffset(vec2.X, expanded and vec2.Y or 25),
          }):Play()
        end, true)
        local hexRow = Atlas.UI.Templates.textbox:Clone()
        local v22 = hexRow.TextBox
        v22.PlaceholderText = "Hex"
        hexRow.Parent = v21
        local rgbRow = Atlas.UI.Templates.textbox:Clone()
        local v24 = rgbRow.TextBox
        v24.PlaceholderText = "RGB"
        rgbRow.Parent = v21
        local slider = Atlas.UI.Templates.slider:Clone()
        slider.BackgroundColor3 = Color3.new(1, 1, 1)
        slider.TextButton.UIDragDetector.Parent = slider
        slider.TextButton:Destroy()
        slider.TextLabel:Destroy()
        slider.Value:Destroy()
        local icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Image = "rbxassetid://15702060640"
        icon.Size = UDim2.new(0, 20, 0, 20)
        icon.Parent = slider
        local uIGradient = Instance.new("UIGradient")
        uIGradient.Color = ColorSequence.new({
          ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
          ColorSequenceKeypoint.new(1, Color3.fromHSV(v16, v18, 1)),
        })
        uIGradient.Parent = slider
        slider.Parent = v21
        local spacer1 = Atlas.UI.Templates.ha:Clone()
        spacer1.Size = UDim2.new(1, 0, 0, 12)
        spacer1.Parent = v21
        local colorpicker = Atlas.UI.Templates.colorpicker:Clone()
        local v7 = colorpicker.ImageLabel.ImageLabel
        colorpicker.Parent = v21
        local function applyColor(h, s, v, fromDrag)
          local col, hexStr, rgbStr = _c1_2(h, s, v)
          v22.Text = hexStr
          v24.Text = rgbStr
          if v16 ~= h or v18 ~= s then
            uIGradient.Color = ColorSequence.new({
              ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
              ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
            })
          end
          if not fromDrag then
            icon.Position = UDim2.fromOffset(v * slider.AbsoluteSize.X - icon.AbsoluteSize.X / 2, slider.AbsoluteSize.Y / 2 - icon.AbsoluteSize.Y / 2)
            local ang = h * 2 * math.pi - math.pi
            local rad = s / 2
            v7.Position = UDim2.fromScale(math.cos(ang) * rad + 0.5, math.sin(ang) * rad * -1 + 0.5)
          end
          v16, v18, v19 = h, s, v
          if p5 and p6 ~= nil then
            p5[p6] = { h, s, v }
            if not fromDrag then
              Atlas.Utils.SaveConfig()
            end
          end
          if type(p4) == "function" then
            p4(col)
          end
        end
        colorpicker.UIDragDetector.DragContinue:Connect(function(pos)
          local sz = colorpicker.AbsoluteSize
          if not pos or not sz or sz.X <= 0 or sz.Y <= 0 then
            return
          end
          local rel = ((pos - v14 - colorpicker.AbsolutePosition) / sz - Vector2.new(0.5, 0.5)) * Vector2.new(1, -1)
          local mag = math.min(rel.magnitude, 0.5)
          local unit = (rel.magnitude > 0) and rel.Unit or Vector2.new(0, 0)
          local clamped = unit * mag
          v7.Position = UDim2.fromScale(clamped.X + 0.5, clamped.Y * -1 + 0.5)
          applyColor(math.clamp((math.atan2(clamped.Y, clamped.X) + math.pi) / (2 * math.pi), 0, 1), math.clamp(mag * 2, 0, 1), v19, true)
        end)
        colorpicker.UIDragDetector.DragEnd:Connect(function()
          Atlas.Utils.SaveConfig()
        end)
        slider.UIDragDetector.DragContinue:Connect(function(pos)
          local sw = slider.AbsoluteSize.X
          if not pos or not sw or sw <= 0 then
            return
          end
          local clampedX = math.clamp(pos.X - v14.X - slider.AbsolutePosition.X, 0, sw)
          icon.Position = UDim2.fromOffset(clampedX - icon.AbsoluteSize.X / 2, slider.AbsoluteSize.Y / 2 - icon.AbsoluteSize.Y / 2)
          applyColor(v16, v18, math.clamp(clampedX / sw, 0, 1), true)
        end)
        slider.UIDragDetector.DragEnd:Connect(function()
          Atlas.Utils.SaveConfig()
        end)
        local spacer2 = Atlas.UI.Templates.ha:Clone()
        spacer2.Size = UDim2.new(1, 0, 0, 12)
        spacer2.Parent = v21
        local btnRow = Instance.new("Frame")
        btnRow.BackgroundTransparency = 1
        btnRow.BorderSizePixel = 0
        btnRow.Size = UDim2.new(1, 0, 0, 20)
        btnRow.Parent = v21
        local btnList = Instance.new("UIListLayout")
        btnList.FillDirection = Enum.FillDirection.Horizontal
        btnList.HorizontalAlignment = Enum.HorizontalAlignment.Center
        btnList.Padding = UDim.new(0, 10)
        btnList.Parent = btnRow
        local closeBtn = modal.Frame.Close
        local resetBtn = closeBtn:Clone()
        resetBtn.Text = "Reset"
        resetBtn.Parent = btnRow
        closeBtn.Parent = btnRow
        closeBtn.MouseButton1Click:Connect(function()
          pruneModalResources(modal)
          modal:Destroy()
          if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
            Atlas.UI.ActiveBeeSelect = nil
          end
        end)
        resetBtn.MouseButton1Click:Connect(function()
          applyColor((Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)):ToHSV())
        end)
        v24.FocusLost:Connect(function()
          local rS, gS, bS = v24.Text:match("^(%d+),%s*(%d+),%s*(%d+)$")
          local r, g, b = tonumber(rS), tonumber(gS), tonumber(bS)
          if r and g and b and r <= 255 and g <= 255 and b <= 255 then
            applyColor(Color3.fromRGB(r, g, b):ToHSV())
          else
            local _, _, rgbStr = _c1_2(v16, v18, v19)
            v24.Text = rgbStr
          end
        end)
        v22.FocusLost:Connect(function()
          local hex = v22.Text:match("^#?([a-fA-F0-9]+)$")
          if hex and (#hex == 6 or #hex == 3) then
            if #hex == 3 then
              hex = hex:gsub("(.)", "%1%1")
            end
            local r = tonumber(hex:sub(1, 2), 16)
            local g = tonumber(hex:sub(3, 4), 16)
            local b = tonumber(hex:sub(5, 6), 16)
            if r and g and b then
              applyColor(Color3.fromRGB(r, g, b):ToHSV())
              return
            end
          end
          local _, hexStr = _c1_2(v16, v18, v19)
          v22.Text = hexStr
        end)
        local saved = p5 and p6 ~= nil and p5[p6]
        if type(saved) == "table" and type(saved[1]) == "number" and type(saved[2]) == "number" and type(saved[3]) == "number" then
          applyColor(saved[1], saved[2], saved[3])
        else
          applyColor((Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)):ToHSV())
        end
        Atlas.UI.ActiveBeeSelect = { modal }
        modal.Parent = Atlas.UI.ScreenGui
      end
      button.MouseButton1Click:Connect(v4)
      _R[178] = bit32.bxor(p1, 163710385)
      return p4
    end
  end)(_R[162], Atlas.UI.HSVToColor)
  _R[95] = {}
  _R[96] = function(p1, p2)
    p2.TextBox.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then
        return
      end
      if not p2.Parent then
        return
      end
      local query = string.lower(tostring(p2.TextBox.Text or ""))
      for _, item in ipairs(p1) do
        local matched = (query == "") or (string.find(string.lower(tostring(item[1] or "")), query, 1, true) ~= nil)
        for idx = 2, #item do
          local obj = item[idx]
          if obj then
            obj.Visible = matched
          end
        end
      end
      for _, item in ipairs(p1) do
        local hidFirstSpacer = false
        for idx = 2, #item do
          local obj = item[idx]
          if not obj then
            hidFirstSpacer = true
            break
          elseif obj.Visible then
            obj.Visible = false
            hidFirstSpacer = true
            break
          end
        end
        if hidFirstSpacer then
          break
        end
      end
    end)
  end
  _R[97] = function(p1, p2)
    p2.TextBox.Changed:Connect(function(prop)
      if prop ~= nil and prop ~= "Text" then
        return
      end
      if not p2.Parent then
        return
      end
      local query = string.lower(tostring(p2.TextBox.Text or ""))
      for sec, rows in pairs(p1) do
        if sec and sec.Instance and sec.Instance.Parent then
          for _, item in ipairs(rows) do
            local matched = (query == "") or (string.find(string.lower(tostring(item[1] or "")), query, 1, true) ~= nil)
            for idx = 2, #item do
              local obj = item[idx]
              if obj then
                obj.Visible = matched
              end
            end
          end
          for _, item in ipairs(rows) do
            local hidFirstSpacer = false
            for idx = 2, #item do
              local obj = item[idx]
              if not obj then
                hidFirstSpacer = true
                break
              elseif obj.Visible then
                obj.Visible = false
                hidFirstSpacer = true
                break
              end
            end
            if hidFirstSpacer then
              break
            end
          end
          if not sec.IgnoreTween then
            Atlas.UI.Controls.RefreshFolder(sec)
          end
        end
      end
    end)
  end
  v98 = (function(_c1_1, _c1_2)
    return function(p1, p2, p3, p4)
      if Atlas.UI.ActiveBeeSelect then
        local prevModal = Atlas.UI.ActiveBeeSelect[1]
        pruneModalResources(prevModal)
        if prevModal then pcall(function() prevModal:Destroy() end) end
        Atlas.UI.ActiveBeeSelect = nil
      end
      local screenSz = Atlas.UI.ScreenGui.AbsoluteSize
      if not screenSz or screenSz.X <= 0 or screenSz.Y <= 0 then
        local okVp, vp = pcall(function()
          local cam = workspace and workspace.CurrentCamera
          return cam and cam.ViewportSize
        end)
        screenSz = (okVp and vp and vp.X > 0 and vp.Y > 0) and vp or Vector2.new(800, 600)
      end
      local vec2 = Vector2.new(300, math.max(280, 0.9 * screenSz.Y))
      local v6 = 0.04 * screenSz.Y
      if 675 <= vec2.Y then
        vec2 = Vector2.new(300, (p1 == "Select Position") and 600 or (vec2.Y - 75))
        v6 = 75
      end
      local minSz = Vector2.new(300, 280)
      local curSz = vec2
      if p2 == "Monthly Rewards" then
        curSz = Vector2.new(322, vec2.Y)
        minSz = Vector2.new(322, 280)
      end
      local modal = Atlas.UI.Templates.modal:Clone()
      local posX = math.clamp(screenSz.X / 2 - curSz.X / 2, 4, math.max(4, screenSz.X - curSz.X - 4))
      local posY = math.clamp(v6, 4, math.max(4, screenSz.Y - curSz.Y - 4))
      modal.Position = UDim2.fromOffset(posX, posY)
      modal.Size = UDim2.fromOffset(curSz.X, curSz.Y)
      local v8 = modal.Frame.ScrollingFrame
      modal.Frame.Close.MouseButton1Click:Connect(function()
        pruneModalResources(modal)
        modal:Destroy()
        if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] == modal then
          Atlas.UI.ActiveBeeSelect = nil
        end
      end)
      local resizeFrame = Instance.new("Frame")
      resizeFrame.BackgroundTransparency = 1
      resizeFrame.BorderSizePixel = 0
      resizeFrame.Position = UDim2.new(1, -20, 1, -20)
      resizeFrame.Size = UDim2.new(0, 20, 0, 20)
      resizeFrame.Parent = modal
      local resizeDrag = Instance.new("UIDragDetector")
      resizeDrag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
      resizeDrag.Parent = resizeFrame
      local dragStartPos = nil
      resizeDrag.DragStart:Connect(function()
        dragStartPos = modal.Position
      end)
      resizeDrag.DragContinue:Connect(function(D)
        if not D or not dragStartPos then
          return
        end
        local w = math.max(D.X - dragStartPos.X.Offset, minSz.X)
        local h = math.max(D.Y - dragStartPos.Y.Offset, minSz.Y)
        modal.Size = UDim2.fromOffset(w, h)
        curSz = Vector2.new(w, h)
      end)
      _c1_1(modal, p2, function(expanded)
        resizeFrame.Visible = expanded
        Atlas.Services.TweenService:Create(modal, MAIN_BAR_TWEEN, {
          Size = UDim2.fromOffset(curSz.X, expanded and curSz.Y or 25),
        }):Play()
      end, true)
      if p1 == "Configure Stickers" then
        _c1_2.Stickers(v8, p3, p4)
      elseif p1 == "Select Position" then
        _c1_2.Bee(v8, p3, p4)
      elseif p2 == "Materials" then
        _c1_2.Materials(v8, p3, p4)
      elseif p1 == "Configure Bee Priority" then
        _c1_2.RBCBeePriority(v8, p3, p4)
      elseif p2 == "RBC Materials" then
        _c1_2.RBCMaterials(v8, p3, p4)
      elseif p1 == "Configure Upgrades" then
        _c1_2.RBCUpgrades(v8, p3, p4)
      elseif p1 == "Configure Boosts" then
        _c1_2.SmileyBoosts(v8, p3, p4)
      elseif p1 == "Configure Priority" then
        _c1_2.BearPriority(v8, p3, p4)
      elseif p2 == "Monthly Rewards" then
        _c1_2.Planters(v8, p3, p4)
      elseif p1 == "Beequips To Buy" then
        _c1_2.BeequipBuy(v8, p3, p4)
      elseif p1 == "Configure Delete" then
        _c1_2.BeequipDelete(v8, p3, p4)
      elseif p1 == "Configure Mutations" then
        _c1_2.Mutations(v8, p3, p4)
      elseif p1 == "Configure Amulet" then
        _c1_2.Amulet(v8, p3, p4, p2)
      end
      Atlas.UI.ActiveBeeSelect = { modal, _c1_2.Bee, p1 }
      modal.Parent = Atlas.UI.ScreenGui
    end
  end)(_R[162], _R[95])
  _R[65] = (function(_c1_1)
    return function(p1, p2, section, p4, p5, p6)
      local v5, button, v3
      button = Atlas.UI.Templates.button:Clone()
      button.Text = p1
      button.Size = UDim2.fromOffset(Atlas.Services.TextService:GetTextSize(p1, 13, Enum.Font.GothamBold, Vector2.new(200, 200)).X + 20, 20)
      button.Parent = section.Box
      table.insert(Atlas.UI.Elements.uicolor, { button, button.BackgroundColor3 })
      v5 = function()
        _c1_1(p1, p2, p4, p5)
        return
      end
      button.MouseButton1Click:Connect(v5)
      return
    end
  end)(v98)
  _R[11] = {
    "Blue Drive",
    "Red Drive",
    "White Drive",
    "Glitched Drive",
    "Gumdrops",
    "Stinger",
    "Enzymes",
    "Glue",
    "Oil",
    "Snowflake",
    "Blue Extract",
    "Red Extract",
    "Jelly Beans",
    "Cloud Vial",
    "Tropical Drink",
    "Purple Potion",
    "Super Smoothie",
  }
  _R[99] = {
    Gumdrops = 2,
    Stinger = 0.5,
    Enzymes = 10,
    Glue = 10,
    Oil = 10,
    Snowflake = 3,
    ["Blue Extract"] = 10,
    ["Red Extract"] = 10,
    ["Jelly Beans"] = 1,
    ["Cloud Vial"] = 3,
    ["Tropical Drink"] = 10,
    ["Purple Potion"] = 15,
    ["Super Smoothie"] = 20,
  }
  v8 = function(p1)
    local amuletDef = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[p1]
    if not (amuletDef and type(amuletDef.Mods) == "table") then
      return {}
    end
    local out = {}
    for i, item in ipairs(amuletDef.Mods) do
      if item.Pool then
        local poolOut = {
          Select = (type(item.Select) == "function") and 2 or item.Select,
          Chance = item.Chance,
          Pool = {},
        }
        for _, sub in ipairs(item.Pool) do
          local cp = Atlas.Utils.DeepCopy(sub)
          if cp.RandomizedParams and cp.Params and cp.Params.Color and cp.Type == "BeeAttack" and cp.Op == "Add" then
            cp.Desc = "+1 Bee Attack"
          else
            local origVal = cp.Value
            cp.Value = (type(origVal) == "table") and (origVal[2] or origVal[1]) or origVal
            cp.Desc = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, cp)
            cp.Value = origVal
          end
          table.insert(poolOut.Pool, cp)
        end
        table.insert(out, poolOut)
      elseif i == 1 then
        local cp = Atlas.Utils.DeepCopy(item)
        local origVal = cp.Value
        cp.Value = (type(origVal) == "table") and (origVal[2] or origVal[1]) or origVal
        cp.Desc = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, cp)
        cp.Value = origVal
        table.insert(out, cp)
      end
    end
    return out
  end
  frame = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3, p4, p5, p6, p7, p8)
      local isPassive = type(p3) == "string" and string.find(p3, "Passive", 1, true) ~= nil
      local v2 = p2[p3]
      if type(v2) ~= "table" then
        v2 = if isPassive then { false, false } else { false, false, p4 }
        p2[p3] = v2
      end
      local tgl = _c1_1(p3, p1, nil, v2, 1, nil, true)
      tgl.Instance.Size = UDim2.new(1, 0, 0, 20)
      Atlas.UI.Controls.ToggleSwitch(tgl, v2[1])
      table.insert(p1.Objects, tgl.Instance)
      if p7 then
        local req = _c1_1("Required", p1, nil, v2, 2, nil, true)
        req.Instance.Size = UDim2.new(1, 0, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(req, v2[2])
        table.insert(p1.Objects, req.Instance)
      end
      if not isPassive then
        local sld = _c1_2("Minimum", p1, nil, p4, p5, v2, 3, { Left = true, Res = p6 })
        sld.Instance.Size = UDim2.new(1, 0, 0, 20)
        Atlas.UI.Controls.SetSlider(sld, v2[3], nil, true)
        table.insert(p1.Objects, sld.Instance)
      end
      if p8 then
        local chLbl = _c1_3("Chance: " .. tostring(p8) .. "%", p1)
        table.insert(p1.Objects, chLbl)
      end
    end
  end)(Atlas.UI.AddToggle, Atlas.UI.AddSlider, Atlas.UI.AddLabel)
  _R[12] = (function(_c1_1, _c1_2, _c1_3)
    return function(section, p2, p3, p4)
      for i, item in ipairs(p3 or {}) do
        if p4 and i == 1 then
          local desc1 = tostring(item.Desc or "")
          local tail1 = string.match(desc1, "%s(.+)") or desc1
          p2.P1 = {
            [_c1_1.Modifier(desc1, item.Op) .. " " .. tail1] = { true, true, type(item.Value) == "table" and item.Value[1] or item.Value },
          }
          continue
        end
        if (p4 and i > 2) or (not p4 and i > 1) then
          local sep = Atlas.UI.Templates.ha:Clone()
          sep.Size = UDim2.new(1, 0, 0, 16)
          sep.Parent = section.Box
          table.insert(section.Objects, sep)
        end
        local poolCfg = p2["P" .. i]
        if type(poolCfg) ~= "table" then
          poolCfg = {}
          p2["P" .. i] = poolCfg
        end
        local poolNum = p4 and (i - 1) or i
        local hdr = _c1_2("Pool " .. poolNum, section)
        hdr.TextSize = 14
        table.insert(section.Objects, hdr)
        if item.Pool then
          hdr.Text = "Pool " .. poolNum .. ": " .. tostring(item.Select) .. " Mod(s)"
          for _, sub in ipairs(item.Pool) do
            local desc = tostring(sub.Desc or "")
            local minV = type(sub.Value) == "table" and sub.Value[1] or 0
            local maxV = type(sub.Value) == "table" and (sub.Value[2] or sub.Value[1]) or minV
            local res = sub.Resolution or 0.01
            if string.find(desc, "%", 1, true) then
              minV, maxV, res = minV * 100, maxV * 100, res * 100
            end
            local tail = string.match(desc, "%s(.+)") or desc
            local chancePct = nil
            if sub.Chance and sub.Chance ~= 1 then
              chancePct = math.floor(sub.Chance * 1000) / 10
            elseif item.Chance then
              chancePct = math.floor(item.Chance * 1000) / 10
            end
            local modKey = _c1_1.Modifier(desc, sub.Op) .. " " .. tail
            local showReq = chancePct and (type(item.Select) == "number" and item.Select > 1) or false
            _c1_3(section, poolCfg, modKey, minV, maxV, res, showReq, chancePct)
            task.wait(0.01)
          end
        else
          local desc = tostring(item.Desc or "")
          local minV = type(item.Value) == "table" and item.Value[1] or 0
          local maxV = type(item.Value) == "table" and (item.Value[2] or item.Value[1]) or minV
          local res = item.Resolution or 0.01
          if string.find(desc, "%", 1, true) then
            minV, maxV, res = minV * 100, maxV * 100, res * 100
          end
          local tail = string.match(desc, "%s(.+)") or desc
          local chancePct = (item.Chance and item.Chance ~= 1) and (math.floor(item.Chance * 1000) / 10) or nil
          local modKey = _c1_1.Modifier(desc, item.Op) .. " " .. tail
          _c1_3(section, poolCfg, modKey, minV, maxV, res, chancePct ~= nil, chancePct)
          task.wait(0.01)
        end
      end
    end
  end)(Atlas.Features.AmuletUtils, Atlas.UI.AddLabel, frame)
  _R[95].Amulet = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3, p4)
      local v20 = p2[p3]
      if type(v20) ~= "table" then
        v20 = {}
        p2[p3] = v20
      end
      local tb = p1:FindFirstChild("TextBox")
      if tb then tb:Destroy() end
      p1.UIListLayout.Padding = UDim.new(0, 5)
      local isFixedTier = (string.find(p4, "King Beetle", 1, true) ~= nil) or (string.find(p4, "Moon", 1, true) ~= nil)
      local isStar = string.find(p4, "Star Amulet", 1, true) ~= nil
      if not isFixedTier and not v20.Type then
        v20.Type = "Bronze"
      end
      local fullAmuletName = isFixedTier and p4 or (tostring(v20.Type or "Bronze") .. " " .. p4)
      local v22 = _c1_1(fullAmuletName)
      local v7 = { Box = p1, Objects = {} }
      local lbl1 = _c1_2("You cannot enable more required mods than available in the pool.", v7)
      lbl1.AutomaticSize = Enum.AutomaticSize.Y
      lbl1.TextWrapped = true
      local lbl2 = _c1_2("When more mods are enabled (not required) than available in the pool then it is replaced if all the mods in the amulet are wanted.", v7)
      lbl2.AutomaticSize = Enum.AutomaticSize.Y
      lbl2.TextWrapped = true
      _c1_3(v7, 5)
      local titleLbl = _c1_2(fullAmuletName, v7)
      titleLbl.Font = Enum.Font.GothamBold
      titleLbl.TextSize = 18
      if not isFixedTier then
        local tiers = { "Bronze", "Silver", "Gold", "Diamond" }
        if p4 ~= "Stick Bug Amulet" then
          table.insert(tiers, "Supreme")
        end
        local function onTierChange(newTier, oldTier)
          if newTier == oldTier then
            return
          end
          for _, item in ipairs(v7.Objects) do
            pcall(function() item:Destroy() end)
          end
          v7.Objects = {}
          v20 = { Type = newTier }
          p2[p3] = v20
          titleLbl.Text = tostring(newTier) .. " " .. p4
          v22 = _c1_1(tostring(newTier) .. " " .. p4)
          _c1_5(v7, v20, v22, isStar)
        end
        _c1_4("Amulet Type", v7, tiers, nil, onTierChange, v20, "Type", { Full = true }).Button.Text = "   Amulet Type: " .. tostring(v20.Type)
      end
      _c1_5(v7, v20, v22, isStar)
    end
  end)(v8, Atlas.UI.AddLabel, Atlas.UI.AddDivider, Atlas.UI.AddDropdown, _R[12])
  _R[12] = {
    "Bee Bear",
    "Black Bear",
    "Brown Bear",
    "Bucko Bee",
    "Mother Bear",
    "Onett",
    "Polar Bear",
    "Riley Bee",
    "Science Bear",
    "Spirit Bear",
  }
  if _R[74] then
    table.remove(_R[12], 1)
    return
  else
    return
  end
end
