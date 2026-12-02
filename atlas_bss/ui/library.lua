-- ============================================================================
-- Atlas BSS :: ui/library.lua
-- Atlas v1.2 UI Library (AddTab, AddFolder, AddToggle, AddDropdown, AddSlider, AddButton, AddTextbox, ColorPicker, Amulet UI)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _newCell, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._newCell, _RT._prepGenIter

  local v7, v8, frame, v14, v93, v98, v165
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
  _R[11] = _R[11].DragContinue
  v8 = _R[11]
  v7 = _R[11].Connect
  _R[11] = (function(_u1_1, _c1_2, _c1_3, _u1_4, _c1_5)
    return function(D)
      local X, a, h = D
      local D, Q = X.X - _u1_1[1][_u1_1[2]].X.Offset, X.Y - _u1_1[1][_u1_1[2]].Y.Offset
      local I = D >= _c1_2.X
      if I then
        X, a = D, Q
        h = a >= _c1_2.Y
      else
        X, a, h = D, Q, I
      end
      if h then
        _c1_3.Size = UDim2.fromOffset(X, a)
        _u1_4[1][_u1_4[2]] = Vector2.new(X, a)
      else
        if X >= _c1_2.X then
          _c1_3.Size = UDim2.fromOffset(X, _c1_2.Y)
          _u1_4[1][_u1_4[2]] = Vector2.new(X, _c1_2.Y)
          D = pairs
          for P, l in D(_c1_5) do
            l.Size = UDim2.fromScale(1, 0)
            Atlas.UI.Controls.RefreshFolder(P)
          end
        else
          if a >= _c1_2.Y then
            _c1_3.Size = UDim2.fromOffset(_c1_2.X, a)
            _u1_4[1][_u1_4[2]] = Vector2.new(_c1_2.X, a)
          else
            _c1_3.Size = UDim2.fromOffset(_c1_2.X, _c1_2.Y)
            _u1_4[1][_u1_4[2]] = Vector2.new(_c1_2.X, _c1_2.Y)
          end
          D = pairs
          for P, l in D(_c1_5) do
            l.Size = UDim2.fromScale(1, 0)
            Atlas.UI.Controls.RefreshFolder(P)
          end
        end
        return
      end
      D = pairs
      for P, l in D(_c1_5) do
        l.Size = UDim2.fromScale(1, 0)
        Atlas.UI.Controls.RefreshFolder(P)
      end
    end
  end)(_openUpv(_uv, _R, 12), _R[88], _R[6], _openUpv(_uv, _R, 89), _R[80])
  v7(v8, _R[11])
  v165 = (function(_c1_1, _c1_2, _u1_3)
    return function(p1)
      local v2, v3, v33, v35, v36, v37
      _c1_1.Visible = p1
      v3 = Atlas.Services.TweenService
      v33 = v3
      v2 = v3.Create
      v35 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
      v36 = {}
      if p1 then
        v37 = UDim2.fromOffset(_u1_3[1][_u1_3[2]].X, _u1_3[1][_u1_3[2]].Y)
      else
        v37 = UDim2.fromOffset(_u1_3[1][_u1_3[2]].X, 25)
      end
      v36.Size = v37
      v2(v33, _c1_2, v35, v36):Play()
      return
    end
  end)(frame, _R[6], _openUpv(_uv, _R, 89))
  _R[162](_R[6], "Atlas v1.2", v165)
  _closeUpv(_uv, _R, 12)
  _closeUpv(_uv, _R, 13)
  Atlas.UI.AddDivider = function(section, p2)
    local ha
    ha = Atlas.UI.Templates.ha:Clone()
    if p2 then
      ha.Size = UDim2.new(1, 0, 0, p2)
    end
    ha.Parent = section.Box
    return
  end
  Atlas.UI.AddLabel = (function(_c1_1, _c1_2, _u1_3)
    return function(p1, section, p3)
      local v2, v3, v4, v15, v18, label
      label = Atlas.UI.Templates.label:Clone()
      label.Text = p1
      label.Size = UDim2.new(1, 0, 0, 17)
      if p3 then
        _c1_1[section] = label
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.TextWrapped = true
        v3 = Atlas.Services.TextService
        v15 = v3
        v2 = v3.GetTextSize
        v18 = Enum.Font.GothamSemibold
        v3 = Vector2.new
        if _c1_2 then
          v4 = _u1_3[1][_u1_3[2]].X / 2
          if not v4 then
            v4 = _u1_3[1][_u1_3[2]].X
          end
        else
          v4 = _u1_3[1][_u1_3[2]].X
        end
        label.Size = UDim2.new(1, 0, 0, v2(v15, p1, 13, v18, v3(v4 - 47 - 15, 40)).Y)
      end
      label.Parent = section.Box
      return label
    end
  end)(_R[80], _R[82], _openUpv(_uv, _R, 89))
  Atlas.UI.AddTab = (function(_c1_1, _u1_2, _u1_3, _u1_4, _c1_5, _c1_6)
    return function(p1, p2, p3, p4, p5)
      local tab, v3, v4, v5, v7, v8, v10, v41, v42, tabbutton, v6
      tabbutton = Atlas.UI.Templates.tabbutton:Clone()
      v3 = not p3
      if v3 then
        v4 = nil
        if p4 then
          tab = Atlas.UI.Templates.tab:Clone()
          v4 = tab.Frame
          Atlas.UI.Templates[p1 .. "Tab2"] = tab
          tab.Position = UDim2.new(0.5, 55, 0, 30)
          v41.Size = UDim2.new(0.5, -54, 1, -30)
          tab.Size = v41.Size
          v5 = tab
        else
          v5 = v42
        end
      else
        tabbutton.Name = p1 .. "TabButton"
        tabbutton.Text = "       " .. p1
        tabbutton.ClipsDescendants = true
        tabbutton.ImageLabel.Image = p3
        v41, v42 = Atlas.UI.Templates.tab:Clone()
        v3 = v41.Frame
        Atlas.UI.Templates[p1 .. "Tab1"] = v41
        v4 = nil
        if _c1_1 then
          v4 = nil
          if p4 then
            tab = Atlas.UI.Templates.tab:Clone()
            v4 = tab.Frame
            Atlas.UI.Templates[p1 .. "Tab2"] = tab
            tab.Position = UDim2.new(0.5, 55, 0, 30)
            v41.Size = UDim2.new(0.5, -54, 1, -30)
            tab.Size = v41.Size
            v5 = tab
          else
            v5 = v42
          end
        else
          v5 = v42
        end
      end
      v7 = function()
        if _u1_2[1][_u1_2[2]] ~= tabbutton then
          Atlas.Services.TweenService:Create(tabbutton, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.9 }):Play()
          return
        else
          return
        end
      end
      tabbutton.MouseEnter:Connect(v7)
      v8 = function()
        if _u1_2[1][_u1_2[2]] ~= tabbutton then
          Atlas.Services.TweenService:Create(tabbutton, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.96 }):Play()
          return
        else
          return
        end
      end
      tabbutton.MouseLeave:Connect(v8)
      v10 = (function(_c2_1)
        return function()
          local v8_2, v10
          if _u1_2[1][_u1_2[2]] ~= tabbutton then
            _u1_3[1][_u1_3[2]].Parent = v10
            if _u1_4[1][_u1_4[2]] then
              _u1_4[1][_u1_4[2]].Parent = v8_2
            end
            Atlas.Services.TweenService:Create(_u1_2[1][_u1_2[2]], TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.96 }):Play()
            Atlas.Services.TweenService:Create(tabbutton, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.85 }):Play()
            v41.Parent = _c1_5
            _u1_2[1][_u1_2[2]] = tabbutton
            _u1_3[1][_u1_3[2]] = v41
            if _c1_1 then
              if p4 then
                _c2_1.Parent = _c1_5
                _u1_4[1][_u1_4[2]] = _c2_1
              else
                _u1_4[1][_u1_4[2]] = nil
              end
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
            return
          else
            return
          end
        end
      end)(v5)
      tabbutton.MouseButton1Click:Connect(v10)
      if p5 then
        Atlas.Services.TweenService:Create(tabbutton, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.85 }):Play()
        v41.Parent = _c1_5
        _u1_2[1][_u1_2[2]] = tabbutton
        _u1_3[1][_u1_3[2]] = v41
        if _c1_1 then
          if p4 then
            v5.Parent = _c1_5
            _u1_4[1][_u1_4[2]] = v5
          else
            _u1_4[1][_u1_4[2]] = nil
          end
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
      Atlas.UI.Templates[Atlas.State.SyncCounter] = v17
      v17.Parent = nil
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.UI.Templates[Atlas.State.SyncCounter] = v3
      v3.Parent = nil
      table.insert(Atlas.UI.Elements.uicolor, { v3, v3.BackgroundColor3, true })
      table.insert(Atlas.UI.Elements.uicolor, { v9, v9.BackgroundColor3, true })
      v9.Text = "   " .. p1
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
      table.insert(Atlas.UI.Sections, v10)
      return v10
    end
  end)(_R[82])
  Atlas.UI.Controls.RefreshFolder = (function(_c1_1)
    return function(section, instant)
      local k, udim, v9, v19, v20, v22
      if section and (section.StartSize or section.Open) then
        for k in pairs(section.Dropdowns) do
          k.Open = false
          k.Box.Size = UDim2.new(1, 0, 1, -20)
          k.Objects.CanvasSize = UDim2.new()
          k.Instance.Size = UDim2.fromOffset(k.Instance.Size.X.Offset, 20)
          k.Indicator.Rotation = -90
        end
        v9 = measureSectionHeight(section)
        section.StartSize = v9
        if section.Open then
          udim = UDim2.new(1, 0, 0, v9)
        else
          udim = UDim2.new(1, 0, 0, 23)
        end
        if instant then
          section.Instance.Size = udim
          return
        end
        v19 = Atlas.Services.TweenService
        k = v19.Create
        v20 = section.Instance
        v22 = { Size = udim }
        k(v19, v20, _c1_1, v22):Play()
        return
      else
        return
      end
    end
  end)(_R[10])
  Atlas.UI.Controls.RefreshAllOpenFolders = function(onlyParentFrame)
    if type(Atlas.UI.Sections) ~= "table" then
      return
    end
    for _, sec in ipairs(Atlas.UI.Sections) do
      if sec and sec.Open and not sec.IgnoreTween then
        if (not onlyParentFrame) or sec.ParentFrame == onlyParentFrame then
          pcall(Atlas.UI.Controls.RefreshFolder, sec, true)
        end
      end
    end
  end
  Atlas.UI.Controls.ToggleFolder = (function(_c1_1)
    return function(section, p2, p3)
      local v2, k, v, v12, udim, v17, v20, v21, v23
      if p2 and section.OnFirstOpen then
        v2 = section.OnFirstOpen
        section.OnFirstOpen = v23
        v2[1](v2[2], v2[3], v2[4], v2[5])
      end
      section.Open = p2
      section.Frame.Visible = p2
      v2 = section.Box
      if p2 then
        v = 0.96
      else
        v = 1
      end
      v2.BackgroundTransparency = v
      section.Box.ClipsDescendants = not p2
      -- Parent Box & Frame BEFORE measuring so Roblox resolves AbsoluteSize cleanly (with Offset fallback if layout deferred)
      v2 = section.Box
      if p2 then
        v = section.Instance
        if not v then
          v = nil
        end
      else
        v = nil
      end
      v2.Parent = v
      v2 = section.Frame
      if p2 then
        v = section.Instance
        if not v then
          v = nil
        end
      else
        v = nil
      end
      v2.Parent = v
      v17 = 37
      if p2 and not section.IgnoreTween then
        v17 = measureSectionHeight(section)
        section.StartSize = v17
      elseif not section.StartSize then
        v17 = measureSectionHeight(section)
        section.StartSize = v17
      end
      if p3 then
        v = Atlas.Services.TweenService
        k = v
        v2 = v.Create
        v = section.Instance
        v12 = {}
        if p2 and not section.IgnoreTween then
          udim = UDim2.new(1, 0, 0, v17)
          if not udim then
            udim = UDim2.new(1, 0, 0, 23)
          end
        else
          udim = UDim2.new(1, 0, 0, 23)
        end
        v12.Size = udim
        v2(k, v, _c1_1, v12):Play()
        p3 = Atlas.Services.TweenService
        v20 = p3
        v2 = p3.Create
        v21 = section.Indicator
        v23 = {}
        if p2 then
          k = 90
        else
          k = 180
        end
        v23.Rotation = k
        v2(v20, v21, _c1_1, v23):Play()
        return
      else
        p3 = section.Instance
        if p2 and not section.IgnoreTween then
          udim = UDim2.new(1, 0, 0, v17)
          if not udim then
            udim = UDim2.new(1, 0, 0, 23)
          end
        else
          udim = UDim2.new(1, 0, 0, 23)
        end
        p3.Size = udim
        v2 = section.Indicator
        if p2 then
          p2 = 90
        else
          p2 = 180
        end
        v2.Rotation = p2
        return
      end
    end
  end)(_R[10])
  Atlas.UI.AddButton = function(p1, section, p3)
    local v1, v2, v3, button
    button = Atlas.UI.Templates.button:Clone()
    button.Text = p1
    button.Size = UDim2.fromOffset(Atlas.Services.TextService:GetTextSize(p1, 13, Enum.Font.GothamBold, Vector2.new(200, 200)).X + 20, 20)
    button.Parent = section.Box
    table.insert(Atlas.UI.Elements.uicolor, { button, button.BackgroundColor3 })
    v3 = button.MouseButton1Click
    v2 = v3
    v1 = v3.Connect
    v3 = function()
      local v2, v5, v15, icon
      icon = Instance.new("ImageLabel")
      icon.BackgroundTransparency = 1
      icon.Image = "rbxassetid://266543268"
      icon.ImageTransparency = 0.5
      icon.Parent = button
      local okM, v2 = pcall(function() return Atlas.Player.LocalPlayer:GetMouse() end)
      local mx = (okM and v2 and type(v2.X) == "number") and v2.X or (button.AbsolutePosition.X + button.AbsoluteSize.X * 0.5)
      local my = (okM and v2 and type(v2.Y) == "number") and v2.Y or (button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5)
      local ax = (icon.AbsolutePosition and type(icon.AbsolutePosition.X) == "number") and icon.AbsolutePosition.X or 0
      local ay = (icon.AbsolutePosition and type(icon.AbsolutePosition.Y) == "number") and icon.AbsolutePosition.Y or 0
      icon.Position = UDim2.fromOffset(mx - ax, my - ay)
      if button.AbsoluteSize.Y < button.AbsoluteSize.X then
        v5 = button.AbsoluteSize.X * 1.5
        if not v5 then
          if button.AbsoluteSize.X < button.AbsoluteSize.Y then
            v5 = button.AbsoluteSize.Y * 1.5
            if not v5 then
              if button.AbsoluteSize.X ~= button.AbsoluteSize.Y then
                v5 = 0
              else
                v5 = button.AbsoluteSize.X * 1.5
                if not v5 then
                  v5 = 0
                end
              end
            end
          elseif button.AbsoluteSize.X ~= button.AbsoluteSize.Y then
            v5 = 0
          else
            v5 = button.AbsoluteSize.X * 1.5
            if not v5 then
              v5 = 0
            end
          end
        end
      elseif button.AbsoluteSize.X < button.AbsoluteSize.Y then
        v5 = button.AbsoluteSize.Y * 1.5
        if not v5 then
          if button.AbsoluteSize.X ~= button.AbsoluteSize.Y then
            v5 = 0
          else
            v5 = button.AbsoluteSize.X * 1.5
            if not v5 then
              v5 = 0
            end
          end
        end
      elseif button.AbsoluteSize.X ~= button.AbsoluteSize.Y then
        v5 = 0
      else
        v5 = button.AbsoluteSize.X * 1.5
        if not v5 then
          v5 = 0
        end
      end
      icon:TweenSizeAndPosition(UDim2.fromOffset(v5, v5), UDim2.new(0.5, -v5 / 2, 0.5, -v5 / 2), "Out", "Quad", 0.5, false, nil)
      v15 = Atlas.Services.TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { ImageTransparency = 1 })
      v15:Play()
      p3()
      v15.Completed:Wait()
      icon:Destroy()
      return
    end
    v1(v2, v3)
    return
  end
  Atlas.UI.AddToggle = function(p1, section, p3, p4, p5, p6, p7)
    local v2, v3, v6, switch, v9, v10
    v6 = {}
    switch = Atlas.UI.Templates.switch:Clone()
    v3 = switch.TextButton
    v9 = v3.TextLabel
    if not p7 then
      table.insert(Atlas.UI.Elements.uicolor, { v3, v3.BackgroundColor3 })
    end
    v9.Text = p1
    switch.Parent = section.Box
    if p6 then
      if p6.Tooltip then
        v2 = Instance.new("ImageButton")
        v2.AutoButtonColor = false
        v2.BackgroundTransparency = 1
        v2.Image = "rbxassetid://10723415903"
        v2.ImageTransparency = 0.5
        v2.Position = UDim2.new(1, -15, 0, 3)
        v2.Size = UDim2.new(0, 15, 0, 15)
        v2.Parent = switch
        v10 = function()
          Atlas.UI.Notify(p1, p6.Tooltip)
          return
        end
        v2.MouseButton1Click:Connect(v10)
        if p6 then
          if p6.Icon then
            v2 = Instance.new("ImageLabel")
            v2.BackgroundTransparency = 1
            v2.Image = p6.Icon
            v2.Position = UDim2.new(0, 5, 0, 5)
            v2.Size = UDim2.new(0, 12, 0, 12)
            v2.Parent = switch
            v3.Position = UDim2.new(0, 22, 0, 0)
          end
        end
      elseif p6 then
        if p6.Icon then
          v2 = Instance.new("ImageLabel")
          v2.BackgroundTransparency = 1
          v2.Image = p6.Icon
          v2.Position = UDim2.new(0, 5, 0, 5)
          v2.Size = UDim2.new(0, 12, 0, 12)
          v2.Parent = switch
          v3.Position = UDim2.new(0, 22, 0, 0)
        end
      end
    end
    v10 = function()
      Atlas.UI.Controls.ToggleSwitch(v6)
      return
    end
    v3.MouseButton1Click:Connect(v10)
    v6.Callback = p3
    v6.Value1 = p4
    v6.Value2 = p5
    v6.Options = p6
    v6.Toggled = false
    v6.Instance = switch
    v6.TextButton = v3
    v6.Title = v9
    v6.Text = p1
    return v6
  end
  Atlas.UI.Controls.ToggleSwitch = function(p1, p2, p3)
    local k, v, v4, v5, v8, v9
    if p2 ~= nil then
      p1.Toggled = not p2
    end
    k = p1.Options
    v8 = p1.Value1
    if not (p1.Toggled or not k) then
      if k.Tween and not (Atlas.Config.vars.movement ~= "Walk") then
        if p1.TextButton then p1.TextButton.Text = "" end
        Atlas.UI.Notify(p1.Text, "Tween must be enabled in config tab")
        if v8 then
          v8[p1.Value2] = false
          Atlas.Utils.SaveConfig()
          return
        else
          return
        end
      elseif k.FaceFires and not Atlas.Config.face.fires then
        if p1.TextButton then p1.TextButton.Text = "" end
        Atlas.UI.Notify(p1.Text, "Face fires must be enabled")
        if v8 then
          v8[p1.Value2] = false
          Atlas.Utils.SaveConfig()
          return
        else
          return
        end
      elseif k.Cannon and not (Atlas.Config.vars.movement ~= "Walk" or Atlas.Config.vars.cannon) then
        if p1.TextButton then p1.TextButton.Text = "" end
        Atlas.UI.Notify(p1.Text, "You must enable the red cannon")
        if v8 then
          v8[p1.Value2] = false
          Atlas.Utils.SaveConfig()
          return
        else
          return
        end
      else
        do
          local _subInit = if k.Bee and not (Atlas.Config.hive.bee and next(Atlas.Config.hive.bee)) then 141 else 132
          local _forStack = {}
          local _pc = _subInit
          while _pc and _pc ~= 81 do
            if _pc <= 105 then
              if _pc <= 98 then
                if _pc <= 97 then
                  if _pc <= 90 then
                    Atlas.UI.Notify(p1.Text, "You must join the bss group")
                    v9 = true
                    _pc = 81
                  else
                    v5 = nil
                    _pc = 98
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 108
                  else
                    _pc = 105
                  end
                end
              else
                if _pc <= 100 then
                  v5 = true
                  _pc = 105
                else
                  table.remove(_forStack)
                  v9 = nil
                  if v5 then
                    _pc = 81
                  else
                    _pc = 90
                  end
                end
              end
            else
              if _pc <= 110 then
                if _pc <= 108 then
                  if v == 3982592 or ((k == 3982592 or k == "3982592") and v) then
                    _pc = 100
                  else
                    _pc = 97
                  end
                else
                  do local _grps = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Groups"); local _i, _s, _c = pairs(type(_grps) == "table" and _grps or {}); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 97
                end
              else
                if _pc <= 132 then
                  v9 = nil
                  if k.Group then
                    if Atlas.State and Atlas.State.Gates and Atlas.State.Gates.group == true then
                      _pc = 81
                    else
                      _pc = 110
                    end
                  else
                    _pc = 81
                  end
                else
                  Atlas.UI.Notify(p1.Text, "No bee selected")
                  v9 = true
                  _pc = 81
                end
              end
            end
          end
        end
        if v9 then
          if p1.TextButton then p1.TextButton.Text = "" end
          if v8 then
            v8[p1.Value2] = false
            Atlas.Utils.SaveConfig()
            return
          else
            return
          end
        end
      end
    end
    k = p1.Toggled
    v = not k
    v4 = p1.TextButton
    if k then
      k = ""
    else
      k = utf8.char(10003)
      if not k then
        k = ""
      end
    end
    v4.Text = k
    p1.Toggled = v
    if v8 then
      v8[p1.Value2] = v
      Atlas.Utils.SaveConfig()
      if not p3 then
        k = p1.Callback
        if k then
          k(v)
          return
        end
      end
      return
    else
      if not p3 then
        k = p1.Callback
        if k then
          k(v)
          return
        end
      end
      return
    end
  end
  Atlas.UI.AddTextBox = function(p1, p2, section, p4, p5, p6, p7)
    local v1, v4, textbox, v8, v3
    textbox = Atlas.UI.Templates.textbox:Clone()
    v8 = textbox.TextBox
    if p7 and p7.Size then
      textbox.Size = UDim2.fromOffset(p7.Size, 20)
    end
    v8.PlaceholderText = p1
    textbox.Parent = section.Box
    v4 = function()
      local v7
      if p7 and p7.Number then
        v7 = tonumber(v8.Text)
        if v7 then
          if p5 then
            p5[p6] = v7
            Atlas.Utils.SaveConfig()
          end
          if p4 then
            p4(v7)
          end
          if p7 and p7.Clear then
            v8.Text = ""
            return
          else
            return
          end
        else
          v8.Text = ""
          return
        end
      else
        if p5 then
          p5[p6] = v8.Text
          Atlas.Utils.SaveConfig()
        end
        if p4 then
          p4(v8.Text)
        end
        if p7 and p7.Clear then
          v8.Text = ""
          return
        else
          return
        end
      end
    end
    v8.FocusLost:Connect(v4)
    v1 = { Instance = v8, Callback = p4 }
    if p7 then
      v4 = p7.Number
    else
      v4 = p7
    end
    v1.Number = v4
    if p7 then
      v4 = p7.Clear
    else
      v4 = p7
    end
    v1.Clear = v4
    return v1
  end
  Atlas.UI.Controls.SetTextBox = function(p1, p2)
    local v1
    if not p2 then
      p2 = ""
    end
    if p1.Number then
      v1 = tonumber(p2)
      if v1 then
        if not p1.Clear then
          p1.Instance.Text = p2
        end
        if p1.Callback then
          p1.Callback(v1)
          return
        else
          return
        end
      else
        p1.Instance.Text = ""
        return
      end
    else
      if not p1.Clear then
        p1.Instance.Text = p2
      end
      if p1.Callback then
        p1.Callback(p2)
        return
      else
        return
      end
    end
  end
  Atlas.UI.AddDropdown = function(p1, section, p3, p4, p5, p6, p7, target)
    local k, v, v4, k2, dropdown, v17, v18, v19, v20, v27, v29
    v18 = {}
    dropdown = Atlas.UI.Templates.dropdown:Clone()
    if target then
      if target.Width then
        dropdown.Size = UDim2.fromOffset(target.Width, 20)
      elseif target.Full then
        dropdown.Size = UDim2.new(1, 0, 0, 20)
      end
    end
    v4 = dropdown.Frame
    k2 = v4.ScrollingFrame
    v17 = dropdown.TextButton
    v19 = v17.ImageLabel
    v17.Text = "   " .. p1
    dropdown.Parent = section.Box
    v20 = v17.MouseButton1Click
    v = v20
    k = v20.Connect
    v20 = function()
      if 0 < v18.ItemCount then
        Atlas.UI.Controls.ToggleDropdown(v18, section, not v18.Open)
        return
      else
        return
      end
    end
    k(v, v20)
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
    v18.Text = p1
    if target and target.Start then
      Atlas.UI.Controls.AddDropdownItem(v18, section, target.Start)
      if p3 ~= "Players" then
        if p3 then
          if p4 then
            v = {}
            for k2 in pairs(p3) do
              table.insert(v, k2)
            end
            table.sort(v)
          else
            v = p3
          end
          for p4, p5 in ipairs(v) do
            Atlas.UI.Controls.AddDropdownItem(v18, section, p5)
          end
          if target then
            if target.Field then
              table.insert(Atlas.UI.Elements.fields, { v18, section })
            end
          end
        elseif target then
          if target.Field then
            table.insert(Atlas.UI.Elements.fields, { v18, section })
          end
        end
      else
        for k, v in Atlas.Services.Players:GetPlayers() do
          if v ~= Atlas.Player.LocalPlayer then
            Atlas.UI.Controls.AddDropdownItem(v18, section, v.Name)
          end
        end
        Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
        v27 = function(p1)
          Atlas.UI.Controls.AddDropdownItem(v18, section, p1.Name)
          return
        end
        Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerAdded:Connect(v27))
        Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
        v27 = function(p1)
          Atlas.UI.Controls.RemoveDropdownItem(v18, p1.Name)
          return
        end
        Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerRemoving:Connect(v27))
        if target then
          if target.Field then
            table.insert(Atlas.UI.Elements.fields, { v18, section })
          end
        end
      end
    elseif p3 ~= "Players" then
      if p3 then
        if p4 then
          v = {}
          for k2 in pairs(p3) do
            table.insert(v, k2)
          end
          table.sort(v)
        else
          v = p3
        end
        for p4, p5 in ipairs(v) do
          Atlas.UI.Controls.AddDropdownItem(v18, section, p5)
        end
        if target then
          if target.Field then
            table.insert(Atlas.UI.Elements.fields, { v18, section })
          end
        end
      elseif target then
        if target.Field then
          table.insert(Atlas.UI.Elements.fields, { v18, section })
        end
      end
    else
      for k, v in Atlas.Services.Players:GetPlayers() do
        if v ~= Atlas.Player.LocalPlayer then
          Atlas.UI.Controls.AddDropdownItem(v18, section, v.Name)
        end
      end
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      v27 = function(p1)
          Atlas.UI.Controls.AddDropdownItem(v18, section, p1.Name)
          return
        end
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerAdded:Connect(v27))
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      v27 = function(p1)
          Atlas.UI.Controls.RemoveDropdownItem(v18, p1.Name)
          return
        end
      Atlas.ConnectionManager:Add(Atlas.State.SyncCounter, Atlas.Services.Players.PlayerRemoving:Connect(v27))
      if target then
        if target.Field then
          table.insert(Atlas.UI.Elements.fields, { v18, section })
        end
      end
    end
    if section.Dropdowns then
      section.Dropdowns[v18] = true
      return v18
    else
      return v18
    end
  end
  v93 = function(p1, p2, p3)
    local v2, v3, v4
    v2 = p1[3]
    if v2 then
      v3 = "       "
      if v2 then
        v4 = "      "
        if p3 then
          v4 = "   " .. utf8.char(10003) .. v4 .. p2
          if v4 then
            if v2 then
              if p3 then
                return v4, 20
              else
                return v4, 5
              end
            else
              return v4, v2
            end
          end
        end
        v4 = v3 .. p2
        if v2 then
          if p3 then
            return v4, 20
          else
            return v4, 5
          end
        else
          return v4, v2
        end
      else
        v4 = " "
        if p3 then
          v4 = "   " .. utf8.char(10003) .. v4 .. p2
          if v4 then
            if v2 then
              if p3 then
                return v4, 20
              else
                return v4, 5
              end
            else
              return v4, v2
            end
          end
        end
        v4 = v3 .. p2
        if v2 then
          if p3 then
            return v4, 20
          else
            return v4, 5
          end
        else
          return v4, v2
        end
      end
    else
      v3 = "   "
      if v2 then
        v4 = "      "
        if p3 then
          v4 = "   " .. utf8.char(10003) .. v4 .. p2
          if v4 then
            if v2 then
              if p3 then
                return v4, 20
              else
                return v4, 5
              end
            else
              return v4, v2
            end
          end
        end
        v4 = v3 .. p2
        if v2 then
          if p3 then
            return v4, 20
          else
            return v4, 5
          end
        else
          return v4, v2
        end
      else
        v4 = " "
        if p3 then
          v4 = "   " .. utf8.char(10003) .. v4 .. p2
          if v4 then
            if v2 then
              if p3 then
                return v4, 20
              else
                return v4, 5
              end
            else
              return v4, v2
            end
          end
        end
        v4 = v3 .. p2
        if v2 then
          if p3 then
            return v4, 20
          else
            return v4, 5
          end
        else
          return v4, v2
        end
      end
    end
  end
  Atlas.UI.Controls.ToggleDropdown = (function(_c1_1, _c1_2)
    return function(section, p2, p3)
      local k, v2, v3, v4, v5, k2, v, v8, v29, v30, v32, v33
      local v34, v35, v37
      section.Open = p3
      v = section.Box
      k2 = UDim2.new
      if p3 then
        v5 = -25
      else
        v5 = -20
      end
      v.Size = k2(1, 0, 1, v5)
      v8 = section.Options
      if p3 then
        v = section.ItemCount * 20 + 5
        if 160 < v then
          section.Objects.CanvasSize = UDim2.new(1, 0, 1, v - 160)
          v = 160
        end
      else
        section.Objects.CanvasSize = UDim2.new()
        v = 0
      end
      v2 = Atlas.Services.TweenService
      v29 = v2
      k = v2.Create
      v30 = section.Instance
      v32 = {}
      if v8 and v8.Full then
        v33 = UDim2.new(1, 0, 0, v + 20)
        if not v33 then
          v33 = UDim2.fromOffset(section.Instance.Size.X.Offset, v + 20)
        end
      else
        v33 = UDim2.fromOffset(section.Instance.Size.X.Offset, v + 20)
      end
      v32.Size = v33
      k(v29, v30, _c1_1, v32):Play()
      v2 = Atlas.Services.TweenService
      v34 = v2
      k = v2.Create
      v35 = section.Indicator
      v37 = {}
      if p3 then
        v3 = 90
      else
        v3 = -90
      end
      v37.Rotation = v3
      k(v34, v35, _c1_1, v37):Play()
      if not (p2.IgnoreTween or not p2.Instance) then
        k, v2, v3 = pairs(p2.Dropdowns)
        v4 = 0
        for k in k, v2, v3 do
          if k.Open then
            v5 = k.ItemCount * 20 + 5
            if 160 < v5 then
              v5 = 160
            end
            v4 = v4 + v5
          end
        end
        Atlas.Services.TweenService:Create(p2.Instance, _c1_1, { Size = UDim2.new(1, 0, 0, p2.StartSize + v4) }):Play()
      end
      if p3 or not v8 or not v8.Close then
        return
      else
        v3 = {}
        for k2, v in pairs(section.Items) do
          if v[2] then
            v3[k2] = true
            v[2] = false
            v34, v35 = _c1_2(v, k2, false)
            v[1].Text = v34
            if v35 then
              v[3].Position = UDim2.new(0, v35, 0.5, -7.5)
            end
          end
        end
        section.Callback(v3)
        return
      end
    end
  end)(_R[10], v93)
  Atlas.UI.Controls.AddDropdownItem = (function(_c1_1, _c1_2, _c1_3, _c1_4)
    return function(p1, p2, p3)
      local v1, dropdownitem, v3, v5, v6, v7, v8, v9, v10, v11, v13, v14
      local icon
      dropdownitem = Atlas.UI.Templates.dropdownitem:Clone()
      table.insert(Atlas.UI.Elements.uicolor, { dropdownitem, dropdownitem.BackgroundColor3 })
      v10 = p1.Options
      v11 = p1.Callback
      v13 = p1.Value1
      v14 = p1.Value2
      if v10 then
        v3 = v10.Blacklist
      else
        v3 = v10
      end
      v1 = { dropdownitem, v3 }
      p1.Items[p3] = v1
      p1.ItemCount = p1.ItemCount + 1
      if v10 and (v10.Field or (v10.Planter or v10.Drives)) then
        icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        if v10.Field then
          v5 = _c1_1[p3]
          if not v5 then
            v5 = v10.Planter
            if v5 then
              v5 = _c1_2[p3]
              if not v5 then
                v5 = v10.Drives
                if v5 then
                  v5 = _c1_3[p3]
                end
              end
            else
              v5 = v10.Drives
              if v5 then
                v5 = _c1_3[p3]
              end
            end
          end
        else
          v5 = v10.Planter
          do
            local _subInit = if v5 then 21 else 39
            local _pc = _subInit
            while _pc and _pc ~= 78 do
              if _pc <= 27 then
                if _pc <= 21 then
                  v5 = _c1_2[p3]
                  _pc = 27
                else
                  if v5 then
                    _pc = 78
                  else
                    _pc = 39
                  end
                end
              else
                if _pc <= 39 then
                  v5 = v10.Drives
                  if v5 then
                    _pc = 45
                  else
                    _pc = 78
                  end
                else
                  v5 = _c1_3[p3]
                  _pc = 78
                end
              end
            end
          end
        end
        icon.Image = v5
        v9 = UDim2.new
        if v3 then
          v6 = 20
        else
          v6 = 5
        end
        icon.Position = v9(0, v6, 0.5, -7.5)
        icon.Size = UDim2.new(0, 15, 0, 15)
        icon.Parent = dropdownitem
        icon.ZIndex = 2
        v1[3] = icon
      end
      dropdownitem.Text = _c1_4(v1, p3, v3)
      dropdownitem.Parent = p1.Objects
      v7 = function()
        dropdownitem.BackgroundTransparency = 0
        return
      end
      dropdownitem.MouseEnter:Connect(v7)
      v8 = function()
        dropdownitem.BackgroundTransparency = 1
        return
      end
      dropdownitem.MouseLeave:Connect(v8)
      if v10 and v10.Multiple then
        v9 = (function(_c2_1)
          return function()
            local k, v, v4, v5, v6, v9
            v6 = not v1[2]
            v1[2] = v6
            v, v4 = _c1_4(v1, p3, v6)
            dropdownitem.Text = v
            if v4 then
              v1[3].Position = UDim2.new(0, v4, 0.5, -7.5)
            end
            if not (v10 and v10.Close) then
              v9 = {}
              for k, v in pairs(p1.Items) do
                v5 = v[2]
                if (_c2_1 and not v5) or (not _c2_1 and v5) then
                  v9[k] = true
                end
              end
              v = nil
              if v13 then
                v = v13[v14]
                v13[v14] = v9
                Atlas.Utils.SaveConfig()
              end
              if v11 then
                v11(v9, v)
                return
              end
            end
            return
          end
        end)(v3)
        dropdownitem.MouseButton1Click:Connect(v9)
        return
      else
        v9 = function()
          local v8_2
          Atlas.UI.Controls.ToggleDropdown(p1, p2, false)
          if not (v10 and v10.Clear) then
            p1.Button.Text = "   " .. p1.Text .. ": " .. p3
          end
          v8_2 = nil
          if v13 then
            v8_2 = v13[v14]
            v13[v14] = p3
            Atlas.Utils.SaveConfig()
          end
          if v11 then
            v11(p3, v8_2)
            return
          else
            return
          end
        end
        dropdownitem.MouseButton1Click:Connect(v9)
        return
      end
    end
  end)(_R[84], _R[85], _R[86], v93)
  Atlas.UI.Controls.RemoveDropdownItem = function(p1, p2)
    local v1
    v1 = p1.Items[p2]
    if v1 then
      v1[1]:Destroy()
      p1.Items[p2] = nil
      p1.ItemCount = p1.ItemCount - 1
      return
    else
      return
    end
  end
  Atlas.UI.Controls.RemoveAllDropdownItems = function(p1)
    local k, v
    for k, v in pairs(p1.Items) do
      v[1]:Destroy()
    end
    v = {}
    p1.Items = v
    p1.ItemCount = 0
    return
  end
  Atlas.UI.Controls.SetDropdown = (function(_c1_1)
    return function(p1, p2, p3)
      local v2, v3, k, v, v7, v8, v9, v10, v11, k2, v4, v40
      v2 = p1.Options
      v8 = p1.Callback
      v9 = p1.Value1
      v10 = p1.Value2
      if v2 and v2.Multiple then
        v11 = v2.Blacklist
        if p2 then
          for k, v in pairs(p2) do
            if v11 then
              v = not v
            end
            v3 = p1.Items[k]
            if v3 then
              v3[2] = v
              v4, v40 = _c1_1(v3, k, v)
              v3[1].Text = v4
              if v40 then
                v3[3].Position = UDim2.new(0, v40, 0.5, -7.5)
              end
            end
          end
        end
        for k2, v4 in pairs(p1.Items) do
          v3 = not p2
          if p2 then
            if rawget(p2, k2) == nil then
              if v11 then
                v7 = true
                if not v7 then
                  v7 = nil
                end
              else
                v7 = v11
                if not v7 then
                  v7 = nil
                end
              end
              v3 = p1.Items[k2]
              if v3 then
                v3[2] = v7
                k, v = _c1_1(v3, k2, v7)
                v3[1].Text = k
                if v then
                  v3[3].Position = UDim2.new(0, v, 0.5, -7.5)
                end
              end
            end
          elseif v3 then
            if v11 then
              v7 = true
              if not v7 then
                v7 = nil
              end
            else
              v7 = v11
              if not v7 then
                v7 = nil
              end
            end
            v3 = p1.Items[k2]
            if v3 then
              v3[2] = v7
              k, v = _c1_1(v3, k2, v7)
              v3[1].Text = k
              if v then
                v3[3].Position = UDim2.new(0, v, 0.5, -7.5)
              end
            end
          end
        end
      else
        v2 = p1.Button
        if p2 then
          k = "   " .. p1.Text .. ": " .. p2
          if not k then
            k = "   " .. p1.Text
          end
        else
          k = "   " .. p1.Text
        end
        v2.Text = k
      end
      v3 = nil
      if v9 then
        v3 = v9[v10]
        v9[v10] = p2
        Atlas.Utils.SaveConfig()
        if v8 and not p3 then
          v8(p2, v3)
          return
        else
          return
        end
      elseif v8 and not p3 then
        v8(p2, v3)
        return
      else
        return
      end
    end
  end)(v93)
  Atlas.UI.AddSlider = function(p1, section, p3, p4, p5, p6, p7, p8)
    local v2, v3, v4, v5, v6, slider, v9, val, v12, v13, v14, v15
    local v17, v18, v20
    v4 = {}
    v5 = v18
    v6 = v14
    slider = Atlas.UI.Templates.slider:Clone()
    slider.Parent = section.Box
    v9 = slider.Frame
    val = slider.Value
    v12 = slider.TextButton.UIDragDetector
    if p8 then
      v2 = p8.Left
      if p8 then
        v13 = p8.Scale
        if p8 then
          v14 = p8.Decimal
          if p8 then
            v15 = p8.Res
          else
            v15 = p8
          end
        else
          v14 = p8
          if p8 then
            v15 = p8.Res
          else
            v15 = p8
          end
        end
      else
        v13 = p8
        if p8 then
          v14 = p8.Decimal
          if p8 then
            v15 = p8.Res
          else
            v15 = p8
          end
        else
          v14 = p8
          if p8 then
            v15 = p8.Res
          else
            v15 = p8
          end
        end
      end
    else
      v2 = p8
      if p8 then
        v13 = p8.Scale
        do
          local _subInit = if p8 then 81 else 3
          local _pc = _subInit
          while _pc and _pc ~= 39 do
            if _pc <= 41 then
              if _pc <= 3 then
                v14 = p8
                if p8 then
                  _pc = 41
                else
                  _pc = 50
                end
              else
                v15 = p8.Res
                _pc = 39
              end
            else
              if _pc <= 50 then
                v15 = p8
                _pc = 39
              else
                v14 = p8.Decimal
                if p8 then
                  _pc = 41
                else
                  _pc = 50
                end
              end
            end
          end
        end
      else
        v13 = p8
        do
          local _subInit_1 = if p8 then 81 else 3
          local _pc_1 = _subInit_1
          while _pc_1 and _pc_1 ~= 39 do
            if _pc_1 <= 41 then
              if _pc_1 <= 3 then
                v14 = p8
                if p8 then
                  _pc_1 = 41
                else
                  _pc_1 = 50
                end
              else
                v15 = p8.Res
                _pc_1 = 39
              end
            else
              if _pc_1 <= 50 then
                v15 = p8
                _pc_1 = 39
              else
                v14 = p8.Decimal
                if p8 then
                  _pc_1 = 41
                else
                  _pc_1 = 50
                end
              end
            end
          end
        end
      end
    end
    v17 = slider.TextLabel
    if v2 then
      v18 = "   " .. p1
      if v18 then
        p1 = v18
      end
    end
    v17.Text = p1
    if v2 then
      v17.TextXAlignment = Enum.TextXAlignment.Left
      v17.Position = UDim2.new(0, 0, 0.5, -10)
    end
    v20 = function()
      v5 = slider.AbsolutePosition.X
      v6 = slider.AbsoluteSize.X
      return
    end
    v12.DragStart:Connect(v20)
    v20 = v12.DragContinue
    v3 = v20
    v2 = v20.Connect
    v20 = (function(_c2_1, _c2_2, _c2_3)
      return function(D)
        if not v5 or not v6 or v6 <= 0 then return end
        local p, f, g, Z, y, A = D
        local D, U = math.clamp(p.X - v5, 0, v6)
        local I = v4.Min + D / v6 * (v4.Max - v4.Min)
        if _c2_1 then
          p, f, g, Z, y = D, U, I, v9, "Size"
          A = UDim2.new(p / v6, 0, 0, 20)
        else
          p, f, g, Z, y, A = D, U, I, v9, "Size", _c2_1
        end
        if not (A) then
          A = UDim2.fromOffset(p, 20)
        end
        Z[y] = A
        if _c2_2 then
          p = math.floor(math.floor(g / _c2_2) * _c2_2 * 100) / 100
        else
          p = _c2_2
        end
        if not (p) then
          if _c2_3 then
            p = math.floor(g * 10) / 10
          else
            p = _c2_3
          end
          if p then
            val.Text = p
            if p6 then
              D = p6[p7]
              p6[p7] = p
              f = D
            end
            if p3 then
              if f ~= p then
                p3(p)
              end
            end
            return
          else
            p = math.floor(g)
            val.Text = p
            if p6 then
              D = p6[p7]
              p6[p7] = p
              f = D
            end
            if p3 then
              if f ~= p then
                p3(p)
              end
            end
            return
          end
          D = p6[p7]
          p6[p7] = p
          f = D
          if p3 then
            if f ~= p then
              p3(p)
            end
          end
          return
        end
        val.Text = p
        if p6 then
          D = p6[p7]
          p6[p7] = p
          f = D
        end
        if p3 then
          if f ~= p then
            p3(p)
          end
        end
      end
    end)(v13, v15, v14)
    v2(v3, v20)
    v20 = function()
      Atlas.Utils.SaveConfig()
      return
    end
    v12.DragEnd:Connect(v20)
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
      local v1, v2, v3, v4
      local _num = tonumber(p2)
      if _num == nil then _num = p1.Min end
      v1 = math.clamp(_num, p1.Min, p1.Max)
      if p4 then
        v2 = p1.Instance.AbsoluteSize.X
        if not v2 then
          if _c1_1 then
            v2 = _c1_2.AbsoluteSize.X * 0.5 - 47 - 30
            if not v2 then
              v2 = _c1_2.AbsoluteSize.X - 95 - 30
            end
          else
            v2 = _c1_2.AbsoluteSize.X - 95 - 30
          end
        end
      elseif _c1_1 then
        v2 = _c1_2.AbsoluteSize.X * 0.5 - 47 - 30
        if not v2 then
          v2 = _c1_2.AbsoluteSize.X - 95 - 30
        end
      else
        v2 = _c1_2.AbsoluteSize.X - 95 - 30
      end
      local _span = p1.Max - p1.Min
      local _ratio = (_span > 0) and ((v1 - p1.Min) / _span) or 0
      p1.Indicator.Size = UDim2.fromOffset(_ratio * math.max(0, v2), 20)
      v2 = p1.Options
      if v2 then
        v2 = p1.Options.Res
      end
      v3 = p1.Options
      if v3 then
        v3 = p1.Options.Decimal
        if v2 then
          v2 = math.floor(math.floor(v1 / v2) * v2 * 100) / 100
          if not v2 then
            if v3 then
              v2 = math.floor(v1 * 10) / 10
              if not v2 then
                v2 = math.floor(v1)
              end
            else
              v2 = math.floor(v1)
            end
          end
        elseif v3 then
          v2 = math.floor(v1 * 10) / 10
          if not v2 then
            v2 = math.floor(v1)
          end
        else
          v2 = math.floor(v1)
        end
      else
        do
          local _subInit = if v2 then 112 else 105
          local _pc = _subInit
          while _pc and _pc ~= 19 do
            if _pc <= 105 then
              if _pc <= 14 then
                v2 = math.floor(v1)
                _pc = 19
              else
                if v3 then
                  _pc = 106
                else
                  _pc = 14
                end
              end
            else
              if _pc <= 106 then
                v2 = math.floor(v1 * 10) / 10
                if v2 then
                  _pc = 19
                else
                  _pc = 14
                end
              else
                v2 = math.floor(math.floor(v1 / v2) * v2 * 100) / 100
                if v2 then
                  _pc = 19
                else
                  _pc = 105
                end
              end
            end
          end
        end
      end
      p1.Value.Text = v2
      v3 = p1.Callback
      v1 = p1.Value1
      v4 = nil
      if v1 then
        v4 = v1[p1.Value2]
        v1[p1.Value2] = v2
        Atlas.Utils.SaveConfig()
        if v3 then
          if not p3 then
            if v4 ~= v2 then
              v3(v2)
              return
            else
              return
            end
          end
        end
        return
      else
        if v3 then
          if not p3 then
            if v4 ~= v2 then
              v3(v2)
              return
            else
              return
            end
          end
        end
        return
      end
    end
  end)(_R[82], _R[6])
  Atlas.UI.HSVToColor = function(p1, p2, p3)
    local v4
    v4 = Color3.fromHSV(p1, p2, p3)
    p1 = math.round(v4.R * 255)
    p2 = math.round(v4.G * 255)
    p3 = math.round(v4.B * 255)
    return v4, string.format("#%02X%02X%02X", p1, p2, p3), string.format("%d, %d, %d", p1, p2, p3)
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
        local v2, modal, v4, v5, colorpicker, v7, v8, v11, v12, v14, v16, v18
        local v19, vec2, v21, v22, v24, slider, icon, uIGradient, v31, v9, v10
        if Atlas.UI.ActiveBeeSelect then
          Atlas.UI.ActiveBeeSelect[1]:Destroy()
          Atlas.UI.ActiveBeeSelect = nil
        end
        v14 = Atlas.Services.GetService("GuiService"):GetGuiInset()
        v16 = 0
        v18 = 1
        v19 = 1
        modal = Atlas.UI.Templates.modal:Clone()
        modal.Position = UDim2.fromOffset(Atlas.UI.ScreenGui.AbsoluteSize.X / 2 - 112.5, 0.065 * Atlas.UI.ScreenGui.AbsoluteSize.Y)
        modal.Size = UDim2.new(0, 225, 0, 358)
        vec2 = Vector2.new(225, 358)
        v21 = modal.Frame.ScrollingFrame
        v21.TextBox:Destroy()
        v5 = function(p1)
          local v2, v3, v20, v22, v23, v24
          v3 = Atlas.Services.TweenService
          v20 = v3
          v2 = v3.Create
          v22 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
          v23 = {}
          if p1 then
            v24 = UDim2.fromOffset(vec2.X, vec2.Y)
            if not v24 then
              v24 = UDim2.fromOffset(vec2.X, 25)
            end
          else
            v24 = UDim2.fromOffset(vec2.X, 25)
          end
          v23.Size = v24
          v2(v20, modal, v22, v23):Play()
          return
        end
        _c1_1(modal, "Color Picker", v5, true)
        v2 = Atlas.UI.Templates.textbox:Clone()
        v22 = v2.TextBox
        v22.PlaceholderText = "Hex"
        v2.Parent = v21
        v2 = Atlas.UI.Templates.textbox:Clone()
        v24 = v2.TextBox
        v24.PlaceholderText = "RGB"
        v2.Parent = v21
        slider = Atlas.UI.Templates.slider:Clone()
        slider.BackgroundColor3 = Color3.new(255, 255, 255)
        slider.TextButton.UIDragDetector.Parent = slider
        slider.TextButton:Destroy()
        slider.TextLabel:Destroy()
        slider.Value:Destroy()
        icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Image = "rbxassetid://15702060640"
        icon.Size = UDim2.new(0, 20, 0, 20)
        icon.Parent = slider
        uIGradient = Instance.new("UIGradient")
        v31 = ColorSequence.new
        colorpicker = {}
        v7 = ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0))
        colorpicker[1] = v7
        do local _t = table.pack(ColorSequenceKeypoint.new(1, Color3.fromHSV(v16, v18, 1))); table.move(_t, 1, _t.n, 2, colorpicker) end
        uIGradient.Color = v31(colorpicker)
        uIGradient.Parent = slider
        slider.Parent = v21
        v2 = Atlas.UI.Templates.ha:Clone()
        v2.Size = UDim2.new(1, 0, 0, 12)
        v2.Parent = v21
        colorpicker = Atlas.UI.Templates.colorpicker:Clone()
        v7 = colorpicker.ImageLabel.ImageLabel
        colorpicker.Parent = v21
        v8 = (function(_c3_1)
          return function(p1, p2, p3, p4_3)
            local v2, v3, v4, v7, v9, v21, v22_3, v25
            v2, v3, v4 = _c1_2(p1, p2, p3)
            v7 = v2
            v22.Text = v3
            v24.Text = v4
            if v16 ~= p1 or v18 ~= p2 then
              v22_3 = uIGradient
              v25 = ColorSequence.new
              v21 = {}
              v2 = ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0))
              v9 = v21
              v9[1] = v2
              do local _t = table.pack(ColorSequenceKeypoint.new(1, Color3.fromHSV(p1, p2, 1))); table.move(_t, 1, _t.n, 2, v9) end
              v22_3.Color = v25(v21)
              if not p4_3 then
                icon.Position = UDim2.fromOffset(p3 * slider.AbsoluteSize.X - icon.AbsoluteSize.X / 2, slider.AbsoluteSize.Y / 2 - icon.AbsoluteSize.Y / 2)
                v2 = p1 * 2 * 3.141592653589793 - 3.141592653589793
                v3 = p2 / 2
                _c3_1.Position = UDim2.fromScale(math.cos(v2) * v3 + 0.5, math.sin(v2) * v3 * -1 + 0.5)
              end
            elseif not p4_3 then
              icon.Position = UDim2.fromOffset(p3 * slider.AbsoluteSize.X - icon.AbsoluteSize.X / 2, slider.AbsoluteSize.Y / 2 - icon.AbsoluteSize.Y / 2)
              v2 = p1 * 2 * 3.141592653589793 - 3.141592653589793
              v3 = p2 / 2
              _c3_1.Position = UDim2.fromScale(math.cos(v2) * v3 + 0.5, math.sin(v2) * v3 * -1 + 0.5)
            end
            v16 = p1
            v18 = p2
            v19 = p3
            p5[p6] = { p1, p2, p3 }
            Atlas.Utils.SaveConfig()
            p4(v7)
            return
          end
        end)(v7)
        v2 = colorpicker.UIDragDetector.DragContinue
        v5 = v2
        v4 = v2.Connect
        v2 = (function(_c3_1, _c3_2)
          return function(p1)
            local vec2, v6, v7, v9_3
            v6 = ((p1 - v14 - _c3_1.AbsolutePosition) / _c3_1.AbsoluteSize - Vector2.new(0.5, 0.5)) * Vector2.new(1, -1)
            v7 = math.min(v6.magnitude, 0.5)
            if 0 < v6.magnitude then
              vec2 = v6.Unit
              if not vec2 then
                vec2 = Vector2.new(0, 0)
              end
            else
              vec2 = Vector2.new(0, 0)
            end
            v9_3 = vec2 * v7
            _c3_2.Position = UDim2.fromScale(v9_3.X + 0.5, v9_3.Y * -1 + 0.5)
            v8(math.clamp((math.atan2(v9_3.Y, v9_3.X) + 3.141592653589793) / 6.283185307179586, 0, 1), math.clamp(v7 * 2, 0, 1), v19, true)
            return
          end
        end)(colorpicker, v7)
        v4(v5, v2)
        v2 = slider.UIDragDetector.DragContinue
        v5 = v2
        v4 = v2.Connect
        v2 = function(p1)
          icon.Position = UDim2.fromOffset(math.clamp(p1.X - v14.X - slider.AbsolutePosition.X, 0, slider.AbsoluteSize.X) - icon.AbsoluteSize.X / 2, slider.AbsoluteSize.Y / 2 - icon.AbsoluteSize.Y / 2)
          v8(v16, v18, math.clamp((p1.X - v14.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1), true)
          return
        end
        v4(v5, v2)
        v4 = Atlas.UI.Templates.ha:Clone()
        v4.Size = UDim2.new(1, 0, 0, 12)
        v4.Parent = v21
        v2 = Instance.new("Frame")
        v2.BackgroundTransparency = 1
        v2.BorderSizePixel = 0
        v2.Size = UDim2.new(1, 0, 0, 20)
        v2.Parent = v21
        v4 = Instance.new("UIListLayout")
        v4.FillDirection = Enum.FillDirection.Horizontal
        v4.HorizontalAlignment = Enum.HorizontalAlignment.Center
        v4.Padding = UDim.new(0, 10)
        v4.Parent = v2
        v11 = modal.Frame.Close
        v12 = v11:Clone()
        v12.Text = "Reset"
        v12.Parent = v2
        v11.Parent = v2
        v2 = v11.MouseButton1Click
        v5 = v2
        v4 = v2.Connect
        v2 = function()
          modal:Destroy()
          return
        end
        v4(v5, v2)
        v2 = v12.MouseButton1Click
        v5 = v2
        v4 = v2.Connect
        v2 = function()
          v8((Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)):ToHSV())
          return
        end
        v4(v5, v2)
        v2 = v24.FocusLost
        v5 = v2
        v4 = v2.Connect
        v2 = function()
          local v2, v3, v4, v5, v9, v12
          v2, v3, v4 = v24.Text:match("^(%d+),%s*(%d+),%s*(%d+)$")
          v9 = tonumber(v2)
          v12 = tonumber(v3)
          v5 = tonumber(v4)
          if v9 and (v12 and v5 and v9 <= 255 and v12 <= 255 and v5 <= 255) then
            v8(Color3.fromRGB(v9, v12, v5):ToHSV())
            return
          else
            v2, v3, v4 = _c1_2(v16, v18, v19)
            v24.Text = v4
            return
          end
        end
        v4(v5, v2)
        v2 = v22.FocusLost
        v5 = v2
        v4 = v2.Connect
        v2 = function()
          local v5, v6, v10, v11, v12_3, v13
          v10 = v22.Text:match("^#?([a-fA-F0-9]+)$")
          if v10 and not (#v10 ~= 6 and #v10 ~= 3) then
            if #v10 == 3 then
              v10 = v10:gsub("(.)", "%1%1")
            end
            v11 = tonumber(v10:sub(1, 2), 16)
            v12_3 = tonumber(v10:sub(3, 4), 16)
            v13 = tonumber(v10:sub(5, 6), 16)
            if v11 and v12_3 and v13 then
              v8(Color3.fromRGB(v11, v12_3, v13):ToHSV())
              return
            end
          end
          v5, v6 = _c1_2(v16, v18, v19)
          v22.Text = v6
          return
        end
        v4(v5, v2)
        if p5[p6] then
          v8(unpack(p5[p6]))
        else
          v8((Color3.new(0.16078431904315948, 0.29019609093666077, 0.47843137383461)):ToHSV())
        end
        Atlas.UI.ActiveBeeSelect = { modal }
        modal.Parent = Atlas.UI.ScreenGui
        return
      end
      button.MouseButton1Click:Connect(v4)
      _R[178] = bit32.bxor(p1, 163710385)
      return p4
    end
  end)(_R[162], Atlas.UI.HSVToColor)
  _R[95] = {}
  _R[96] = function(p1, p2)
    local v1, v2, v4
    v4 = p2.TextBox.Changed
    v2 = v4
    v1 = v4.Connect
    v4 = function()
      local i, item, i2, item2, i3, item3, v11, i4, v14, k, v
      local _forStack = {}
      local _pc = 28
      while _pc do
        if _pc <= 63 then
          if _pc <= 47 then
            if _pc <= 34 then
              if _pc <= 7 then
                if _pc <= 3 then
                  v14 = p2.TextBox.Text
                  do local _i, _s, _c = ipairs(p1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 84
                else
                  table.remove(_forStack)
                  do local _i, _s, _c = ipairs(p1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 61
                end
              else
                if _pc <= 28 then
                  if p2.Parent then
                    _pc = 3
                  else
                    _pc = 103
                  end
                else
                  i = true
                  _pc = 51
                end
              end
            else
              if _pc <= 41 then
                if _pc <= 37 then
                  v.Visible = false
                  i = true
                  _pc = 51
                else
                  if v.Visible then
                    _pc = 37
                  else
                    _pc = 53
                  end
                end
              else
                if _pc <= 46 then
                  if v then
                    _pc = 41
                  else
                    _pc = 34
                  end
                else
                  if k ~= 1 then
                    _pc = 46
                  else
                    _pc = 53
                  end
                end
              end
            end
          else
            if _pc <= 57 then
              if _pc <= 53 then
                if _pc <= 51 then
                  table.remove(_forStack)
                  if i then
                    _pc = 62
                  else
                    _pc = 61
                  end
                else
                  i = nil
                  _pc = 56
                end
              else
                if _pc <= 56 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 47
                  else
                    _pc = 51
                  end
                else
                  do local _i, _s, _c = ipairs(v14); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 53
                end
              end
            else
              if _pc <= 62 then
                if _pc <= 61 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i4 = _gv0
                    v14 = _gv1
                    _pc = 57
                  else
                    _pc = 62
                  end
                else
                  return
                end
              else
                v11 = v14 == ""
                if v11 or string.find(string.lower(item[1]), string.lower(v14), 1, true) then
                  _pc = 93
                else
                  _pc = 108
                end
              end
            end
          end
        else
          if _pc <= 99 then
            if _pc <= 88 then
              if _pc <= 85 then
                if _pc <= 84 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 63
                  else
                    _pc = 7
                  end
                else
                  table.remove(_forStack)
                  _pc = 84
                end
              else
                if _pc <= 87 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i2 = _gv0
                    item2 = _gv1
                    _pc = 97
                  else
                    _pc = 85
                  end
                else
                  item2.Visible = true
                  _pc = 87
                end
              end
            else
              if _pc <= 97 then
                if _pc <= 93 then
                  do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 87
                else
                  if i2 ~= 1 then
                    _pc = 99
                  else
                    _pc = 87
                  end
                end
              else
                if item2 then
                  _pc = 88
                else
                  _pc = 87
                end
              end
            end
          else
            if _pc <= 117 then
              if _pc <= 108 then
                if _pc <= 103 then
                  return
                else
                  do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 121
                end
              else
                if _pc <= 115 then
                  table.remove(_forStack)
                  _pc = 84
                else
                  if i3 ~= 1 then
                    _pc = 126
                  else
                    _pc = 121
                  end
                end
              end
            else
              if _pc <= 121 then
                if _pc <= 119 then
                  item3.Visible = false
                  _pc = 121
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i3 = _gv0
                    item3 = _gv1
                    _pc = 117
                  else
                    _pc = 115
                  end
                end
              else
                if item3 then
                  _pc = 119
                else
                  _pc = 121
                end
              end
            end
          end
        end
      end
    end
    v1(v2, v4)
    return
  end
  _R[97] = function(p1, p2)
    local v1, v2, v4
    v4 = p2.TextBox.Changed
    v2 = v4
    v1 = v4.Connect
    v4 = function()
      local k, v, i, item, i2, item2, i3, item3, v14, k2, v17, i4
      local item4, k3, v2
      local _forStack = {}
      local _pc = 39
      while _pc do
        if _pc <= 86 then
          if _pc <= 62 then
            if _pc <= 44 then
              if _pc <= 33 then
                if _pc <= 23 then
                  if _pc <= 12 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 159
                    else
                      _pc = 23
                    end
                  else
                    table.remove(_forStack)
                    do local _i, _s, _c = pairs(p1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 33
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k2 = _gv0
                    v17 = _gv1
                    _pc = 45
                  else
                    _pc = 44
                  end
                end
              else
                if _pc <= 39 then
                  if p2.Parent then
                    _pc = 51
                  else
                    _pc = 58
                  end
                else
                  return
                end
              end
            else
              if _pc <= 51 then
                if _pc <= 45 then
                  do local _i, _s, _c = ipairs(v17); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 62
                else
                  v17 = p2.TextBox.Text
                  do local _i, _s, _c = pairs(p1); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 12
                end
              else
                if _pc <= 58 then
                  return
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i4 = _gv0
                    item4 = _gv1
                    _pc = 70
                  else
                    _pc = 92
                  end
                end
              end
            end
          else
            if _pc <= 74 then
              if _pc <= 69 then
                if _pc <= 66 then
                  if _pc <= 63 then
                    Atlas.UI.Controls.RefreshFolder(k2)
                    _pc = 33
                  else
                    k = nil
                    _pc = 69
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k3 = _gv0
                    v2 = _gv1
                    _pc = 86
                  else
                    _pc = 74
                  end
                end
              else
                if _pc <= 70 then
                  do local _i, _s, _c = ipairs(item4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 66
                else
                  table.remove(_forStack)
                  if k then
                    _pc = 92
                  else
                    _pc = 62
                  end
                end
              end
            else
              if _pc <= 81 then
                if _pc <= 78 then
                  k = true
                  _pc = 74
                else
                  if v2 then
                    _pc = 82
                  else
                    _pc = 78
                  end
                end
              else
                if _pc <= 82 then
                  if v2.Visible then
                    _pc = 88
                  else
                    _pc = 66
                  end
                else
                  if k3 ~= 1 then
                    _pc = 81
                  else
                    _pc = 66
                  end
                end
              end
            end
          end
        else
          if _pc <= 135 then
            if _pc <= 108 then
              if _pc <= 101 then
                if _pc <= 92 then
                  if _pc <= 88 then
                    v2.Visible = false
                    k = true
                    _pc = 74
                  else
                    table.remove(_forStack)
                    if k2.IgnoreTween then
                      _pc = 33
                    else
                      _pc = 63
                    end
                  end
                else
                  if i3 ~= 1 then
                    _pc = 111
                  else
                    _pc = 134
                  end
                end
              else
                if _pc <= 103 then
                  do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 123
                else
                  item3.Visible = false
                  _pc = 134
                end
              end
            else
              if _pc <= 123 then
                if _pc <= 111 then
                  if item3 then
                    _pc = 108
                  else
                    _pc = 134
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i2 = _gv0
                    item2 = _gv1
                    _pc = 145
                  else
                    _pc = 138
                  end
                end
              else
                if _pc <= 134 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i3 = _gv0
                    item3 = _gv1
                    _pc = 101
                  else
                    _pc = 135
                  end
                else
                  table.remove(_forStack)
                  _pc = 147
                end
              end
            end
          else
            if _pc <= 147 then
              if _pc <= 140 then
                if _pc <= 138 then
                  if _pc <= 137 then
                    if item2 then
                      _pc = 140
                    else
                      _pc = 123
                    end
                  else
                    table.remove(_forStack)
                    _pc = 147
                  end
                else
                  item2.Visible = true
                  _pc = 123
                end
              else
                if _pc <= 145 then
                  if i2 ~= 1 then
                    _pc = 137
                  else
                    _pc = 123
                  end
                else
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    i = _gv0
                    item = _gv1
                    _pc = 148
                  else
                    _pc = 156
                  end
                end
              end
            else
              if _pc <= 150 then
                if _pc <= 148 then
                  v14 = v17 == ""
                  if v14 or string.find(string.lower(item[1]), string.lower(v17), 1, true) then
                    _pc = 103
                  else
                    _pc = 150
                  end
                else
                  do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 134
                end
              else
                if _pc <= 156 then
                  table.remove(_forStack)
                  _pc = 12
                else
                  do local _i, _s, _c = ipairs(v); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 147
                end
              end
            end
          end
        end
      end
    end
    v1(v2, v4)
    return
  end
  v98 = (function(_c1_1, _c1_2)
    return function(p1, p2, p3, p4)
      local _cv19 = _newCell(nil)
      local _cv21 = _newCell(nil)
      local v2, v3, v4, v5, v6, modal, v8, v10, vec2, frame, v17, v23
      local v24
      if Atlas.UI.ActiveBeeSelect then
        Atlas.UI.ActiveBeeSelect[1]:Destroy()
        Atlas.UI.ActiveBeeSelect = nil
      end
      vec2 = Vector2.new(300, 0.9 * Atlas.UI.ScreenGui.AbsoluteSize.Y)
      v6 = 0.04 * Atlas.UI.ScreenGui.AbsoluteSize.Y
      if 675 <= vec2.Y then
        v2 = Vector2.new
        if p1 ~= "Select Position" then
          frame = vec2.Y - 75
        else
          frame = 600
        end
        vec2 = v2(300, frame)
        v6 = 75
      end
      v4 = Vector2.new(300, 280)
      if p2 ~= "Monthly Rewards" then
        v10 = vec2
        vec2 = v4
      else
        v10 = Vector2.new(322, vec2.Y)
        vec2 = Vector2.new(322, 280)
      end
      modal = Atlas.UI.Templates.modal:Clone()
      modal.Position = UDim2.fromOffset(Atlas.UI.ScreenGui.AbsoluteSize.X / 2 - v10.X / 2, v6)
      modal.Size = UDim2.fromOffset(v10.X, v10.Y)
      v8 = modal.Frame.ScrollingFrame
      v4 = modal.Frame.Close.MouseButton1Click
      v3 = v4
      v2 = v4.Connect
      v4 = function()
        local textLabel
        modal:Destroy()
        Atlas.UI.ActiveBeeSelect = nil
        textLabel = Atlas.UI.ScreenGui:FindFirstChild("TextLabel")
        if textLabel then
          textLabel:Destroy()
          return
        else
          return
        end
      end
      v2(v3, v4)
      frame = Instance.new("Frame")
      frame.BackgroundTransparency = 1
      frame.BorderSizePixel = 0
      frame.Position = UDim2.new(1, -20, 1, -20)
      frame.Size = UDim2.new(0, 20, 0, 20)
      frame.Parent = modal
      v4 = Instance.new("UIDragDetector")
      v4.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
      v4.Parent = frame
      _cv19[3] = nil
      _cv21[3] = nil
      v5 = v4.DragStart
      v3 = v5
      v2 = v5.Connect
      v5 = (function(_u2_1, _u2_2)
        return function(p1)
          _u2_1[3] = p1
          _u2_2[3] = modal.Position
          return
        end
      end)(_cv21, _cv19)
      v2(v3, v5)
      v4 = v4.DragContinue
      v3 = v4
      v2 = v4.Connect
      v4 = (function(_u2_1, _c2_2)
        return function(D)
          local E, U, X = D
          local a, h = E.X - _u2_1[3].X.Offset, E.Y - _u2_1[3].Y.Offset
          D = a >= _c2_2.X
          if D then
            E, U = a, h
            X = U >= _c2_2.Y
          else
            E, U, X = a, h, D
          end
          if X then
            modal.Size = UDim2.fromOffset(E, U)
            v10 = Vector2.new(E, U)
          else
            if E >= _c2_2.X then
              modal.Size = UDim2.fromOffset(E, _c2_2.Y)
              v10 = Vector2.new(E, _c2_2.Y)
            else
              if U >= _c2_2.Y then
                modal.Size = UDim2.fromOffset(_c2_2.X, U)
                v10 = Vector2.new(_c2_2.X, U)
              else
                modal.Size = UDim2.fromOffset(_c2_2.X, _c2_2.Y)
                v10 = Vector2.new(_c2_2.X, _c2_2.Y)
              end
            end
          end
        end
      end)(_cv19, vec2)
      v2(v3, v4)
      v5 = (function(_c2_1)
        return function(p1)
          local v2, v3, v15, v17, v18, v19
          _c2_1.Visible = p1
          v3 = Atlas.Services.TweenService
          v15 = v3
          v2 = v3.Create
          v17 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
          v18 = {}
          if p1 then
            v19 = UDim2.fromOffset(v10.X, v10.Y)
            if not v19 then
              v19 = UDim2.fromOffset(v10.X, 25)
            end
          else
            v19 = UDim2.fromOffset(v10.X, 25)
          end
          v18.Size = v19
          v2(v15, modal, v17, v18):Play()
          return
        end
      end)(frame)
      _c1_1(modal, p2, v5, true)
      _cv19 = _newCell(_cv19[3])
      _cv21 = _newCell(_cv21[3])
      if p1 ~= "Configure Stickers" then
        if p1 == "Select Position" then
          _c1_2.Bee(v8, p3, p4)
        elseif p2 ~= "Materials" then
          if p1 ~= "Configure Bee Priority" then
            if p2 ~= "RBC Materials" then
              if p1 ~= "Configure Upgrades" then
                if p1 ~= "Configure Boosts" then
                  if p1 ~= "Configure Priority" then
                    if p2 ~= "Monthly Rewards" then
                      if p1 ~= "Beequips To Buy" then
                        if p1 == "Configure Delete" then
                          _c1_2.BeequipDelete(v8, p3, p4)
                        elseif p1 ~= "Configure Mutations" then
                          if p1 == "Configure Amulet" then
                            _c1_2.Amulet(v8, p3, p4, p2)
                          end
                        else
                          _c1_2.Mutations(v8, p3, p4)
                        end
                      else
                        _c1_2.BeequipBuy(v8, p3, p4)
                      end
                    else
                      _c1_2.Planters(v8, p3, p4)
                    end
                  else
                    _c1_2.BearPriority(v8, p3, p4)
                  end
                else
                  _c1_2.SmileyBoosts(v8, p3, p4)
                end
              else
                _c1_2.RBCUpgrades(v8, p3, p4)
              end
            else
              _c1_2.RBCMaterials(v8, p3, p4)
            end
          else
            _c1_2.RBCBeePriority(v8, p3, p4)
          end
        else
          _c1_2.Materials(v8, p3, p4)
        end
      else
        _c1_2.Stickers(v8, p3, p4)
      end
      Atlas.UI.ActiveBeeSelect = { modal, _c1_2.Bee, p1 }
      modal.Parent = Atlas.UI.ScreenGui
      return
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
    local i, item, v5, i2, item2, val, v16, val2
    local _forStack = {}
    local _pc = 158
    while _pc do
      if _pc <= 84 then
        if _pc <= 55 then
          if _pc <= 46 then
            if _pc <= 42 then
              if _pc <= 40 then
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i = _gv0
                  item = _gv1
                  _pc = 98
                else
                  _pc = 54
                end
              else
                item2 = Atlas.Utils.DeepCopy(item)
                val = item2.Value
                i2 = item2.Value[2]
                if i2 then
                  _pc = 143
                else
                  _pc = 124
                end
              end
            else
              local _lf = _forStack[#_forStack]
              local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
              if _gv0 ~= nil then
                _lf.ctrl = _gv0
                i2 = _gv0
                item2 = _gv1
                _pc = 77
              else
                _pc = 113
              end
            end
          else
            if _pc <= 54 then
              if _pc <= 48 then
                v16 = {}
                i2 = type(item.Select) == "function"
                if i2 then
                  _pc = 100
                else
                  _pc = 118
                end
              else
                return p1
              end
            else
              item2.Desc = "+1 Bee Attack"
              _pc = 70
            end
          end
        else
          if _pc <= 70 then
            if _pc <= 63 then
              if _pc <= 60 then
                v5 = item2.Params.Color
                _pc = 160
              else
                val2 = item2.Value
                val = item2.Value[2]
                if val then
                  _pc = 87
                else
                  _pc = 79
                end
              end
            else
              table.insert(v16.Pool, item2)
              _pc = 46
            end
          else
            if _pc <= 79 then
              if _pc <= 77 then
                v5 = item2.RandomizedParams
                if v5 then
                  _pc = 60
                else
                  _pc = 63
                end
              else
                val = item2.Value[1]
                _pc = 87
              end
            else
              v5 = item2.Type == "BeeAttack"
              if v5 and item2.Op == "Add" then
                _pc = 55
              else
                _pc = 63
              end
            end
          end
        end
      else
        if _pc <= 118 then
          if _pc <= 100 then
            if _pc <= 98 then
              if _pc <= 87 then
                item2.Value = val
                val = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item2)
                item2.Value = val2
                item2.Desc = val
                _pc = 70
              else
                if item.Pool then
                  _pc = 48
                else
                  _pc = 122
                end
              end
            else
              i2 = 2
              _pc = 159
            end
          else
            if _pc <= 113 then
              if _pc <= 102 then
                v16.Select = i2
                v16.Chance = item.Chance
                v16.Pool = {}
                do local _i, _s, _c = ipairs(item.Pool); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 46
              else
                table.remove(_forStack)
                table.insert(p1, v16)
                _pc = 40
              end
            else
              i2 = item.Select
              _pc = 102
            end
          end
        else
          if _pc <= 143 then
            if _pc <= 124 then
              if _pc <= 122 then
                if i ~= 1 then
                  _pc = 40
                else
                  _pc = 42
                end
              else
                i2 = item2.Value[1]
                _pc = 143
              end
            else
              item2.Value = i2
              v5 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item2)
              item2.Value = val
              item2.Desc = v5
              table.insert(p1, item2)
              _pc = 40
            end
          else
            if _pc <= 159 then
              if _pc <= 158 then
                i = Atlas.Modules.AmuletTypes[p1]
                p1 = {}
                do local _i, _s, _c = ipairs(i.Mods); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 40
              else
                if i2 then
                  _pc = 102
                else
                  _pc = 118
                end
              end
            else
              if v5 then
                _pc = 84
              else
                _pc = 63
              end
            end
          end
        end
      end
    end
  end
  frame = (function(_c1_1, _c1_2, _c1_3)
    return function(p1, p2, p3, p4, p5, p6, p7, p8)
      local v2, v3, v5, v7
      v2 = p2[p3]
      if not (v2 and not (type(v2) ~= "table")) then
        v2 = {}
        if passive or not p4 then
          v5 = v7
        else
          v5 = p4
        end
        v2[1] = false
        v2[2] = false
        v2[3] = v5
        p2[p3] = v2
      end
      v3 = _c1_1(p3, p1, nil, v2, 1, nil, true)
      v3.Instance.Size = UDim2.new(1, 0, 0, 20)
      Atlas.UI.Controls.ToggleSwitch(v3, v2[1])
      table.insert(p1.Objects, v3.Instance)
      if p7 then
        v3 = _c1_1("Required", p1, nil, v2, 2, nil, true)
        v3.Instance.Size = UDim2.new(1, 0, 0, 20)
        Atlas.UI.Controls.ToggleSwitch(v3, v2[2])
        table.insert(p1.Objects, v3.Instance)
      end
      if string.find(p3, "Passive", 1, true) then
        if p8 then
          v2 = _c1_3("Chance: " .. p8 .. "%", p1)
          table.insert(p1.Objects, v2)
          return
        else
          return
        end
      else
        v3 = _c1_2("Minimum", p1, nil, p4, p5, v2, 3, { Left = true, Res = p6 })
        v3.Instance.Size = UDim2.new(1, 0, 0, 20)
        Atlas.UI.Controls.SetSlider(v3, v2[3], nil, true)
        table.insert(p1.Objects, v3.Instance)
        if p8 then
          v2 = _c1_3("Chance: " .. p8 .. "%", p1)
          table.insert(p1.Objects, v2)
          return
        else
          return
        end
      end
    end
  end)(Atlas.UI.AddToggle, Atlas.UI.AddSlider, Atlas.UI.AddLabel)
  _R[12] = (function(_c1_1, _c1_2, _c1_3)
    return function(section, p2, p3, p4)
      local i, item, v4, item2, v7, v30, v33, v34, v35, v36, v37, v38
      local v39
      local _forStack = {}
      local _pc = 9
      while _pc do
        if _pc <= 180 then
          if _pc <= 101 then
            if _pc <= 51 then
              if _pc <= 35 then
                if _pc <= 31 then
                  if _pc <= 9 then
                    do local _i, _s, _c = ipairs(p3); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 31
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 282
                    else
                      _pc = 283
                    end
                  end
                else
                  if _pc <= 32 then
                    v37 = 0.01
                    _pc = 172
                  else
                    v37 = item.Resolution
                    if v37 then
                      _pc = 172
                    else
                      _pc = 32
                    end
                  end
                end
              else
                if _pc <= 44 then
                  if _pc <= 39 then
                    v35 = item.Value[1]
                    v36 = item.Value[2]
                    if v36 then
                      _pc = 35
                    else
                      _pc = 51
                    end
                  else
                    v30 = _c1_2("Pool " .. item2, section)
                    v30.TextSize = 14
                    table.insert(section.Objects, v30)
                    if item.Pool then
                      _pc = 163
                    else
                      _pc = 39
                    end
                  end
                else
                  v36 = item.Value[1]
                  _pc = 35
                end
              end
            else
              if _pc <= 75 then
                if _pc <= 70 then
                  if _pc <= 62 then
                    v39 = math.floor(item.Chance * 100 * 10) / 10
                    _pc = 91
                  else
                    v37 = 0.01
                    _pc = 75
                  end
                else
                  if _pc <= 73 then
                    v37 = item2.Resolution
                    if v37 then
                      _pc = 75
                    else
                      _pc = 70
                    end
                  else
                    if string.find(item2.Desc, "%", 1, true) then
                      _pc = 140
                    else
                      _pc = 83
                    end
                  end
                end
              else
                if _pc <= 91 then
                  if _pc <= 83 then
                    v7 = string.match(item2.Desc, "%s(.+)")
                    v39 = item2.Chance
                    if v39 then
                      _pc = 136
                    else
                      _pc = 101
                    end
                  else
                    v34 = _c1_1.Modifier(item2.Desc, item2.Op) .. " " .. v7
                    if v39 then
                      _pc = 121
                    else
                      _pc = 110
                    end
                  end
                else
                  v39 = item.Chance
                  if v39 then
                    _pc = 62
                  else
                    _pc = 91
                  end
                end
              end
            end
          else
            if _pc <= 140 then
              if _pc <= 121 then
                if _pc <= 110 then
                  if _pc <= 103 then
                    v36 = item2.Value[1]
                    _pc = 73
                  else
                    v38 = item.Select > 1
                    _pc = 114
                  end
                else
                  if _pc <= 114 then
                    _c1_3(section, v33, v34, v35, v36, v37, v38, v39)
                    task.wait(0.01)
                    _pc = 160
                  else
                    v38 = v39
                    _pc = 114
                  end
                end
              else
                if _pc <= 136 then
                  if _pc <= 129 then
                    v39 = math.floor(item2.Chance * 100 * 10) / 10
                    _pc = 357
                  else
                    v39 = item2.Chance ~= 1
                    _pc = 355
                  end
                else
                  v35 = v35 * 100
                  v36 = v36 * 100
                  v37 = v37 * 100
                  _pc = 83
                end
              end
            else
              if _pc <= 161 then
                if _pc <= 149 then
                  if _pc <= 146 then
                    table.remove(_forStack)
                    _pc = 31
                  else
                    v35 = item2.Value[1]
                    v36 = item2.Value[2]
                    if v36 then
                      _pc = 73
                    else
                      _pc = 103
                    end
                  end
                else
                  if _pc <= 160 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      v4 = _gv0
                      item2 = _gv1
                      _pc = 149
                    else
                      _pc = 146
                    end
                  else
                    item2 = i - 1
                    if item2 then
                      _pc = 44
                    else
                      _pc = 312
                    end
                  end
                end
              else
                if _pc <= 172 then
                  if _pc <= 163 then
                    v30.Text = "Pool " .. item2 .. ": " .. item.Select .. " Mod(s)"
                    do local _i, _s, _c = ipairs(item.Pool); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 160
                  else
                    if string.find(item.Desc, "%", 1, true) then
                      _pc = 237
                    else
                      _pc = 180
                    end
                  end
                else
                  v4 = string.match(item.Desc, "%s(.+)")
                  v39 = item.Chance
                  if v39 then
                    _pc = 198
                  else
                    _pc = 201
                  end
                end
              end
            end
          end
        else
          if _pc <= 298 then
            if _pc <= 237 then
              if _pc <= 215 then
                if _pc <= 198 then
                  if _pc <= 187 then
                    v39 = math.floor(item.Chance * 100 * 10) / 10
                    _pc = 201
                  else
                    v39 = item.Chance ~= 1
                    _pc = 356
                  end
                else
                  if _pc <= 201 then
                    v34 = _c1_1.Modifier(item.Desc, item.Op) .. " " .. v4
                    if v39 then
                      _pc = 215
                    else
                      _pc = 218
                    end
                  else
                    v38 = true
                    _pc = 223
                  end
                end
              else
                if _pc <= 223 then
                  if _pc <= 218 then
                    v38 = v39
                    _pc = 223
                  else
                    _c1_3(section, v33, v34, v35, v36, v37, v38, v39)
                    task.wait(0.01)
                    _pc = 31
                  end
                else
                  v35 = v35 * 100
                  v36 = v36 * 100
                  v37 = v37 * 100
                  _pc = 180
                end
              end
            else
              if _pc <= 282 then
                if _pc <= 251 then
                  if _pc <= 245 then
                    if v4 < i then
                      _pc = 288
                    else
                      _pc = 269
                    end
                  else
                    if 1 < i then
                      _pc = 288
                    else
                      _pc = 269
                    end
                  end
                else
                  if _pc <= 269 then
                    v33 = p2["P" .. i]
                    if v33 then
                      _pc = 301
                    else
                      _pc = 330
                    end
                  else
                    if p4 then
                      _pc = 298
                    else
                      _pc = 348
                    end
                  end
                end
              else
                if _pc <= 288 then
                  if _pc <= 283 then
                    return
                  else
                    v4 = Atlas.UI.Templates.ha:Clone()
                    v4.Size = UDim2.new(1, 0, 0, 16)
                    v4.Parent = section.Box
                    table.insert(section.Objects, v4)
                    _pc = 269
                  end
                else
                  if i == 1 then
                    _pc = 354
                  else
                    _pc = 300
                  end
                end
              end
            end
          else
            if _pc <= 318 then
              if _pc <= 310 then
                if _pc <= 301 then
                  if _pc <= 300 then
                    if p4 then
                      _pc = 318
                    else
                      _pc = 348
                    end
                  else
                    if type(v33) ~= "table" then
                      _pc = 305
                    else
                      _pc = 310
                    end
                  end
                else
                  if _pc <= 305 then
                    v33 = {}
                    p2["P" .. i] = v33
                    if p4 then
                      _pc = 161
                    else
                      _pc = 315
                    end
                  else
                    if p4 then
                      _pc = 161
                    else
                      _pc = 315
                    end
                  end
                end
              else
                if _pc <= 315 then
                  if _pc <= 312 then
                    item2 = i
                    _pc = 44
                  else
                    item2 = p4
                    if item2 then
                      _pc = 44
                    else
                      _pc = 312
                    end
                  end
                else
                  v4 = 2
                  if v4 then
                    _pc = 245
                  else
                    _pc = 251
                  end
                end
              end
            else
              if _pc <= 354 then
                if _pc <= 348 then
                  if _pc <= 330 then
                    v33 = {}
                    p2["P" .. i] = v33
                    if p4 then
                      _pc = 161
                    else
                      _pc = 315
                    end
                  else
                    v4 = p4
                    if v4 then
                      _pc = 245
                    else
                      _pc = 251
                    end
                  end
                else
                  p2.P1 = {
                    [_c1_1.Modifier(item.Desc, item.Op) .. " " .. string.match(item.Desc, "%s(.+)")] = { true, true, item.Value[1] },
                  }
                  _pc = 31
                end
              else
                if _pc <= 356 then
                  if _pc <= 355 then
                    if v39 then
                      _pc = 129
                    else
                      _pc = 101
                    end
                  else
                    if v39 then
                      _pc = 187
                    else
                      _pc = 201
                    end
                  end
                else
                  if v39 then
                    _pc = 91
                  else
                    _pc = 101
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.AmuletUtils, Atlas.UI.AddLabel, frame)
  _R[95].Amulet = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(p1, p2, p3, p4)
      local v3, v4, v5, v6, v7, v8, v10, v20, v22
      v3 = p2[p3]
      if v3 and not (type(v3) ~= "table") then
        v20 = v3
      else
        v3 = {}
        p2[p3] = v3
        v20 = v3
      end
      p1.TextBox:Destroy()
      p1.UIListLayout.Padding = UDim.new(0, 5)
      v3 = string.find(p4, "King Beetle", 1, true)
      if not v3 then
        v3 = string.find(p4, "Moon", 1, true)
      end
      v4 = string.find(p4, "Star Amulet", 1, true)
      if v3 then
        if p4 then
          v5 = p4
        else
          v5 = v20.Type .. " " .. p4
        end
      elseif v20.Type then
        if v3 then
          if p4 then
            v5 = p4
          else
            v5 = v20.Type .. " " .. p4
          end
        else
          v5 = v20.Type .. " " .. p4
        end
      else
        v20.Type = "Bronze"
        do
          local _subInit = if v3 then 23 else 11
          local _pc = _subInit
          while _pc and _pc ~= 96 do
            if _pc <= 23 then
              if _pc <= 11 then
                v5 = v20.Type .. " " .. p4
                _pc = 96
              else
                if p4 then
                  _pc = 75
                else
                  _pc = 11
                end
              end
            else
              v5 = p4
              _pc = 96
            end
          end
        end
      end
      v22 = _c1_1(v5)
      v7 = { Box = p1, Objects = {} }
      v5 = _c1_2("You cannot enable more required mods than available in the pool.", v7)
      v5.AutomaticSize = Enum.AutomaticSize.Y
      v5.TextWrapped = true
      v5 = _c1_2("When more mods are enabled (not required) than available in the pool then it is replaced if all the mods in the amulet are wanted.", v7)
      v5.AutomaticSize = Enum.AutomaticSize.Y
      v5.TextWrapped = true
      _c1_3(v7, 5)
      if v3 and p4 then
        v6 = p4
      else
        v6 = v20.Type .. " " .. p4
      end
      v5 = _c1_2(v6, v7)
      v5.Font = Enum.Font.GothamBold
      v5.TextSize = 18
      if not v3 then
        v8 = { "Bronze", "Silver", "Gold", "Diamond" }
        if p4 ~= "Stick Bug Amulet" then
          table.insert(v8, "Supreme")
        end
        v10 = function(p1_2, p2_2)
          local i, item
          if p1_2 == p2_2 then
            return
          else
            for i, item in ipairs(v7.Objects) do
              item:Destroy()
            end
            v7.Objects = {}
            v20 = { Type = p1_2 }
            p2[p3] = v20
            v22 = _c1_1(p1_2 .. " " .. p4)
            _c1_5(v7, v20, v22, v4)
            return
          end
        end
        _c1_4("Amulet Type", v7, v8, nil, v10, v20, "Type", { Full = true }).Button.Text = "   Amulet Type: " .. v20.Type
      end
      _c1_5(v7, v20, v22, v4)
      return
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
