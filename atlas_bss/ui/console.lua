-- ============================================================================
-- Atlas BSS :: ui/console.lua
-- UI templates, Atlas Console window & field/planter/drive lookup tables
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _toU32, _openUpv, _closeUpv, _prepGenIter = _RT._toU32, _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v9, drag, v16, v17, frame, v165, v171
  local BAR_TWEEN_INFO = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
  _R[162] = function(p1, p2, p3, p4)
    local bar, v5, v8, v9, v11, v12, v19
    bar = Atlas.UI.Templates.bar:Clone()
    v8 = nil
    v9 = nil
    v11 = bar.ImageButton
    v12 = bar.UIDragDetector
    v5 = bar.Frame
    v19 = true
    if not p4 and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.uicolor then
      table.insert(Atlas.UI.Elements.uicolor, { bar, bar.BackgroundColor3 })
      table.insert(Atlas.UI.Elements.uicolor, { v5, v5.BackgroundColor3 })
    end
    bar.TextLabel.Text = tostring(p2 or "")
    bar.Parent = p1
    v12.DragStart:Connect(function(p1_2)
      v9 = p1_2
      v8 = p1.Position
    end)
    v12.DragContinue:Connect(function(D)
      if not v9 or not v8 or not D then
        return
      end
      local delta = D - v9
      p1.Position = UDim2.new(v8.X.Scale, v8.X.Offset + delta.X, v8.Y.Scale, v8.Y.Offset + delta.Y)
    end)
    v11.MouseButton1Click:Connect(function()
      v19 = not v19
      v5.Visible = v19
      Atlas.Services.TweenService:Create(v11, BAR_TWEEN_INFO, { Rotation = v19 and 90 or 180 }):Play()
      if p3 then
        p3(v19)
      end
    end)
    return
  end
  _R[7] = Instance.new("Frame")
  _R[7].Name = "Bar"
  _R[7].BackgroundColor3 = _R[81]
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, 0, 0, 25)
  Atlas.UI.Templates.bar = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 5)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("UIDragDetector")
  _R[8].ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("TextLabel")
  _R[8].BackgroundTransparency = 1
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(1, 1, 1)
  _R[8].TextSize = 14
  _R[8].TextXAlignment = Enum.TextXAlignment.Left
  _R[8].Position = UDim2.new(0, 10, 0, 0)
  _R[8].Size = UDim2.new(0.5, -10, 0, 25)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("ImageButton")
  _R[8].BackgroundTransparency = 1
  _R[8].Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
  _R[8].Rotation = 90
  _R[8].Position = UDim2.new(1, -25, 0, 3)
  _R[8].Size = UDim2.new(0, 20, 0, 20)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundColor3 = _R[81]
  _R[8].BorderSizePixel = 0
  _R[8].Position = UDim2.new(0, 0, 0.8500000238418579, 0)
  _R[8].Size = UDim2.new(1, 0, 0, 4)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("TextButton")
  _R[7].AutoButtonColor = false
  _R[7].BackgroundColor3 = Color3.new(1, 1, 1)
  _R[7].BackgroundTransparency = 0.96
  _R[7].BorderSizePixel = 0
  _R[7].Font = Enum.Font.GothamBold
  _R[7].TextColor3 = Color3.new(0.929411768913269, 0.929411768913269, 0.929411768913269)
  _R[7].TextSize = 11.5
  _R[7].TextXAlignment = Enum.TextXAlignment.Left
  _R[7].Size = UDim2.new(1, 0, 0, 23)
  Atlas.UI.Templates.tabbutton = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("ImageLabel")
  _R[8].BackgroundTransparency = 1
  _R[8].Position = UDim2.new(0, 5, 0, 5)
  _R[8].Size = UDim2.new(0, 12, 0, 12)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("ScrollingFrame")
  _R[7].AutomaticCanvasSize = Enum.AutomaticSize.Y
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].CanvasSize = UDim2.new()
  _R[7].ScrollBarThickness = 5
  _R[7].ScrollBarImageTransparency = 1
  _R[7].ScrollingDirection = Enum.ScrollingDirection.Y
  _R[7].VerticalScrollBarInset = Enum.ScrollBarInset.None
  _R[7].Position = UDim2.new(0, 109, 0, 30)
  _R[7].Size = UDim2.new(1, -109, 1, -30)
  Atlas.UI.Templates.tab = _R[7]
  _R[8] = Instance.new("UIPadding")
  _R[8].PaddingBottom = UDim.new(0, 5)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundTransparency = 1
  _R[8].BorderSizePixel = 0
  _R[8].Size = UDim2.new(1, -5, 1, 0)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("UIListLayout")
  _R[7].SortOrder = Enum.SortOrder.LayoutOrder
  _R[7].Padding = UDim.new(0, 5)
  _R[7].Parent = _R[8]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundColor3 = Color3.new(0.11764705926179886, 0.11764705926179886, 0.11764705926179886)
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, 0, 0, 23)
  Atlas.UI.Templates.folder = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("TextButton")
  _R[8].AutoButtonColor = false
  _R[8].BackgroundColor3 = Color3.new(0.16470588743686676, 0.16470588743686676, 0.16470588743686676)
  _R[8].BorderSizePixel = 0
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextSize = 13
  _R[8].TextXAlignment = Enum.TextXAlignment.Left
  _R[8].Size = UDim2.new(1, 0, 0, 23)
  _R[8].Parent = _R[7]
  v9 = Instance.new("UICorner")
  v9.CornerRadius = UDim.new(0, 4)
  v9.Parent = _R[8]
  v9 = Instance.new("ImageLabel")
  v9.BackgroundTransparency = 1
  v9.Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
  v9.Rotation = 180
  v9.Position = UDim2.new(1, -25, 0, 1)
  v9.Size = UDim2.new(0, 20, 0, 20)
  v9.Parent = _R[8]
  _R[8] = Instance.new("Frame")
  _R[8].Name = "Box"
  _R[8].BackgroundTransparency = 1
  _R[8].BorderSizePixel = 0
  _R[8].ClipsDescendants = true
  _R[8].Position = UDim2.new(0, 0, 0, 21)
  _R[8].Size = UDim2.new(1, 0, 1, -21)
  _R[8].Parent = _R[7]
  v9 = Instance.new("UICorner")
  v9.CornerRadius = UDim.new(0, 4)
  v9.Parent = _R[8]
  v9 = Instance.new("UIListLayout")
  v9.SortOrder = Enum.SortOrder.LayoutOrder
  v9.Padding = UDim.new(0, 4)
  _R[1] = _toU32(_toU32(_R[1] + _toU32(_R[72])) + _toU32(_R[72]))
  v9.Parent = _R[8]
  v9 = Instance.new("UIPadding")
  v9.PaddingTop = UDim.new(0, 12)
  v9.PaddingLeft = UDim.new(0, 10)
  v9.Parent = _R[8]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundColor3 = Color3.new(0.16470588743686676, 0.16470588743686676, 0.16470588743686676)
  _R[8].BorderSizePixel = 0
  _R[8].Position = UDim2.new(0, 0, 0, 18)
  _R[8].Size = UDim2.new(1, 0, 0, 5)
  _R[8].Visible = false
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, 0, 0, 20)
  Atlas.UI.Templates.ha = _R[7]
  _R[7] = Instance.new("TextButton")
  _R[7].AutoButtonColor = false
  _R[7].BackgroundColor3 = _R[81]
  _R[7].BorderSizePixel = 0
  _R[7].ClipsDescendants = true
  _R[7].Font = Enum.Font.GothamBold
  _R[7].TextColor3 = Color3.new(1, 1, 1)
  _R[7].TextSize = 13
  _R[7].Size = UDim2.new(0, 91, 0, 20)
  Atlas.UI.Templates.button = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("TextLabel")
  _R[7].BackgroundTransparency = 1
  _R[7].Font = Enum.Font.GothamSemibold
  _R[7].TextColor3 = Color3.new(1, 1, 1)
  _R[7].TextSize = 13
  _R[7].TextXAlignment = Enum.TextXAlignment.Left
  Atlas.UI.Templates.label = _R[7]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, -20, 0, 20)
  Atlas.UI.Templates.switch = _R[7]
  _R[8] = Instance.new("TextButton")
  _R[8].AutoButtonColor = false
  _R[8].BackgroundColor3 = _R[81]
  _R[8].BackgroundTransparency = 0.4
  _R[8].BorderSizePixel = 0
  _R[8].Font = Enum.Font.SourceSans
  _R[8].TextColor3 = Color3.new(1, 1, 1)
  _R[8].TextSize = 18
  _R[8].Text = ""
  _R[8].Size = UDim2.new(0, 20, 0, 20)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("UICorner")
  _R[7].CornerRadius = UDim.new(0, 4)
  _R[7].Parent = _R[8]
  _R[7] = Instance.new("TextLabel")
  _R[7].BackgroundTransparency = 1
  _R[7].Font = Enum.Font.GothamSemibold
  _R[7].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[7].TextSize = 13
  _R[7].TextXAlignment = Enum.TextXAlignment.Left
  _R[7].Position = UDim2.new(0, 25, 0, 0)
  _R[7].Size = UDim2.new(0, 0, 0, 20)
  _R[7].Parent = _R[8]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundColor3 = Color3.new(0.20392157137393951, 0.2078431397676468, 0.21960784494876862)
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, -15, 0, 20)
  Atlas.UI.Templates.textbox = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("TextBox")
  _R[8].BackgroundTransparency = 1
  _R[8].ClearTextOnFocus = false
  _R[8].Font = Enum.Font.GothamBold
  _R[8].MultiLine = false
  _R[8].PlaceholderColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextSize = 13
  _R[8].TextXAlignment = Enum.TextXAlignment.Left
  _R[8].Text = ""
  _R[8].Position = UDim2.new(0, 10, 0, 0)
  _R[8].Size = UDim2.new(1, -10, 1, 0)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("Frame")
  _R[7].Name = "Dropdown"
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(0, 200, 0, 20)
  Atlas.UI.Templates.dropdown = _R[7]
  _R[8] = Instance.new("TextButton")
  _R[8].AutoButtonColor = false
  _R[8].BackgroundColor3 = Color3.new(0.20392157137393951, 0.2078431397676468, 0.21960784494876862)
  _R[8].BorderSizePixel = 0
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextSize = 13
  _R[8].TextXAlignment = Enum.TextXAlignment.Left
  _R[8].Size = UDim2.new(1, 0, 0, 20)
  _R[8].Parent = _R[7]
  v9 = Instance.new("UICorner")
  v9.CornerRadius = UDim.new(0, 4)
  v9.Parent = _R[8]
  v9 = Instance.new("ImageLabel")
  v9.BackgroundTransparency = 1
  v9.Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4744658743"
  v9.Rotation = -90
  v9.Position = UDim2.new(1, -20, 0, 3)
  v9.Size = UDim2.new(0, 15, 0, 15)
  v9.Parent = _R[8]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundColor3 = Color3.new(0.20392157137393951, 0.2078431397676468, 0.21960784494876862)
  _R[8].BorderSizePixel = 0
  _R[8].Position = UDim2.new(0, 0, 0, 24)
  _R[8].Size = UDim2.new(1, 0, 1, -20)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("UICorner")
  _R[7].CornerRadius = UDim.new(0, 4)
  _R[7].Parent = _R[8]
  _R[7] = Instance.new("ScrollingFrame")
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].CanvasSize = UDim2.new()
  _R[7].ScrollBarThickness = 6
  _R[7].ScrollingDirection = Enum.ScrollingDirection.Y
  _R[7].Size = UDim2.new(1, 0, 1, 0)
  _R[7].Parent = _R[8]
  _R[7].ZIndex = 2
  _R[8] = Instance.new("UIListLayout")
  _R[8].SortOrder = Enum.SortOrder.LayoutOrder
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("TextButton")
  _R[7].AutoButtonColor = false
  _R[7].BackgroundTransparency = 1
  _R[7].BackgroundColor3 = _R[81]
  _R[7].BorderSizePixel = 0
  _R[7].Font = Enum.Font.GothamBold
  _R[7].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[7].TextSize = 14
  _R[7].TextXAlignment = Enum.TextXAlignment.Left
  _R[7].Size = UDim2.new(1, 0, 0, 20)
  _R[7].ZIndex = 2
  Atlas.UI.Templates.dropdownitem = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundColor3 = Color3.new(0.20392157137393951, 0.2078431397676468, 0.21960784494876862)
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(1, -15, 0, 20)
  Atlas.UI.Templates.slider = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("TextButton")
  _R[8].Transparency = 1
  _R[8].Size = UDim2.new(1, 0, 1, 0)
  _R[8].Parent = _R[7]
  v9 = Instance.new("UIDragDetector")
  v9.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
  v9.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
  v9.Parent = _R[8]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundColor3 = Color3.new(0.2549019753932953, 0.26274511218070984, 0.27843138575553894)
  _R[8].BorderSizePixel = 0
  _R[8].Size = UDim2.new(0, 0, 0, 20)
  _R[8].Parent = _R[7]
  v9 = Instance.new("UICorner")
  v9.CornerRadius = UDim.new(0, 4)
  v9.Parent = _R[8]
  _R[8] = Instance.new("TextLabel")
  _R[8].BackgroundTransparency = 1
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextSize = 13
  _R[8].TextXAlignment = Enum.TextXAlignment.Center
  _R[8].Position = UDim2.new(0.5, 0, 0.5, -10)
  _R[8].Size = UDim2.new(0, 0, 0, 20)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("TextLabel")
  _R[8].Name = "Value"
  _R[8].BackgroundTransparency = 1
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(0.7843137383460999, 0.7843137383460999, 0.7843137383460999)
  _R[8].TextSize = 13
  _R[8].Text = "0"
  _R[8].Position = UDim2.new(1, -45, 0.5, -10)
  _R[8].Size = UDim2.new(0, 45, 0, 20)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("TextLabel")
  _R[7].Active = false
  _R[7].Selectable = false
  _R[7].BackgroundTransparency = 1
  _R[7].Font = Enum.Font.Ubuntu
  _R[7].TextSize = 14
  _R[7].TextWrapped = true
  _R[7].TextXAlignment = Enum.TextXAlignment.Left
  _R[7].TextYAlignment = Enum.TextYAlignment.Top
  _R[7].AutomaticSize = Enum.AutomaticSize.Y
  _R[7].Size = UDim2.new(1, -12, 0, 0)
  Atlas.UI.Templates.console = _R[7]
  _R[7] = Instance.new("Frame")
  _R[7].Active = true
  _R[7].BackgroundColor3 = Color3.new(0.10588235408067703, 0.10588235408067703, 0.11372549086809158)
  _R[7].BorderSizePixel = 0
  _R[7].ClipsDescendants = true
  _R[7].Position = UDim2.new(0.5, -150, 0.05000000074505806, 0)
  _R[7].Size = UDim2.new(0, 300, 0.8999999761581421, 0)
  Atlas.UI.Templates.modal = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("Frame")
  _R[8].BackgroundTransparency = 1
  _R[8].BorderSizePixel = 0
  _R[8].Position = UDim2.new(0, 0, 0, 25)
  _R[8].Size = UDim2.new(1, 0, 1, -25)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("ScrollingFrame")
  _R[7].AutomaticCanvasSize = Enum.AutomaticSize.Y
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].CanvasSize = UDim2.new()
  _R[7].ScrollBarThickness = 6
  _R[7].ScrollingDirection = Enum.ScrollingDirection.Y
  _R[7].Size = UDim2.new(1, 0, 1, 0)
  _R[7].Parent = _R[8]
  v9 = Instance.new("UIListLayout")
  v9.SortOrder = Enum.SortOrder.LayoutOrder
  v9.HorizontalAlignment = Enum.HorizontalAlignment.Center
  v9.Padding = UDim.new(0, 4)
  v9.Parent = _R[7]
  v9 = Instance.new("UIPadding")
  v9.PaddingLeft = UDim.new(0, 10)
  v9.PaddingRight = UDim.new(0, 10)
  v9.PaddingTop = UDim.new(0, 10)
  v9.PaddingBottom = UDim.new(0, 39)
  v9.Parent = _R[7]
  v9 = Instance.new("TextButton")
  v9.Name = "Close"
  v9.AutoButtonColor = false
  v9.BackgroundColor3 = _R[81]
  v9.BorderSizePixel = 0
  v9.Font = Enum.Font.GothamBold
  v9.Text = "Close"
  v9.TextColor3 = Color3.new(1, 1, 1)
  v9.TextSize = 13
  v9.Position = UDim2.new(0.5, -40, 1, -30)
  v9.Size = UDim2.new(0, 80, 0, 20)
  v9.Parent = _R[8]
  v9.ZIndex = 2
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 4)
  _R[8].Parent = v9
  _R[8] = Instance.new("TextBox")
  _R[8].BackgroundColor3 = Color3.new(0.20392157137393951, 0.2078431397676468, 0.21960784494876862)
  _R[8].BorderSizePixel = 0
  _R[8].Font = Enum.Font.GothamBold
  _R[8].TextColor3 = Color3.new(1, 1, 1)
  _R[8].TextSize = 13
  _R[8].PlaceholderText = "Search"
  _R[8].Text = ""
  _R[8].Size = UDim2.new(0, 150, 0, 20)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("UICorner")
  _R[7].CornerRadius = UDim.new(0, 4)
  _R[7].Parent = _R[8]
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Size = UDim2.new(0, 180, 0, 180)
  Atlas.UI.Templates.colorpicker = _R[7]
  _R[8] = Instance.new("UIDragDetector")
  _R[8].ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("ImageLabel")
  _R[8].BackgroundTransparency = 1
  _R[8].Image = "rbxassetid://102199950536953"
  _R[8].Size = UDim2.new(1, 0, 1, 0)
  _R[8].Parent = _R[7]
  _R[7] = Instance.new("ImageLabel")
  _R[7].AnchorPoint = Vector2.new(0.5, 0.5)
  _R[7].BackgroundTransparency = 1
  _R[7].Image = "rbxassetid://93079291196574"
  _R[7].Size = UDim2.new(0, 20, 0, 20)
  _R[7].Parent = _R[8]
  frame = Instance.new("Frame")
  frame.Active = true
  frame.BackgroundColor3 = Color3.new(0.08235294371843338, 0.08627451211214066, 0.09019608050584793)
  frame.BackgroundTransparency = 0.05
  frame.BorderSizePixel = 0
  frame.ClipsDescendants = true
  do
    local initW, initH = _R[76].X, _R[76].Y
    local initX, initY = _R[82] and 775 or 475, 100
    local okVp, vp = pcall(function()
      local cam = workspace and workspace.CurrentCamera
      return cam and cam.ViewportSize
    end)
    if okVp and vp and vp.X > 0 and vp.Y > 0 then
      if not _R[82] then
        initW = math.min(initW, math.max(260, math.floor(vp.X * 0.82)))
        initH = math.min(initH, math.max(170, math.floor(vp.Y * 0.52)))
        _R[76] = Vector2.new(initW, initH)
        _R[75] = Vector2.new(math.min(_R[75].X, initW), math.min(_R[75].Y, initH))
      end
      initX = math.clamp(initX, 8, math.max(8, math.floor(vp.X - initW - 8)))
      initY = math.clamp(initY, 36, math.max(36, math.floor(vp.Y - initH - 8)))
    end
    frame.Position = UDim2.fromOffset(initX, initY)
    frame.Size = UDim2.fromOffset(initW, initH)
  end
  frame.Visible = false
  _R[7] = Instance.new("UICorner")
  _R[7].CornerRadius = UDim.new(0, 5)
  _R[7].Parent = frame
  v9 = Instance.new("ScrollingFrame")
  v9.Active = true
  v9.Selectable = false
  v9.ScrollingEnabled = true
  v9.ClipsDescendants = true
  v9.AutomaticCanvasSize = Enum.AutomaticSize.Y
  v9.BackgroundTransparency = 1
  v9.BorderSizePixel = 0
  v9.CanvasSize = UDim2.new(0, 0, 0, 0)
  v9.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
  v9.ScrollBarThickness = _R[82] and 6 or 10
  v9.ScrollingDirection = Enum.ScrollingDirection.Y
  v9.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
  v9.Position = UDim2.new(0, 5, 0, 30)
  v9.Size = UDim2.new(1, -10, 1, -35)
  v9.Parent = frame
  Atlas.UI.Console.scroll = v9
  _R[7] = Instance.new("UIListLayout")
  _R[7].SortOrder = Enum.SortOrder.LayoutOrder
  _R[7].Padding = UDim.new(0, 4)
  _R[7].Parent = v9
  _R[7] = Instance.new("UIPadding")
  _R[7].PaddingRight = UDim.new(0, 4)
  _R[7].PaddingBottom = UDim.new(0, 10)
  _R[7].Parent = v9
  _R[11] = Instance.new("Frame")
  _R[11].BackgroundTransparency = 1
  _R[11].BorderSizePixel = 0
  _R[11].ZIndex = 3
  _R[11].Position = UDim2.new(1, -20, 1, -20)
  _R[11].Size = UDim2.new(0, 20, 0, 20)
  _R[11].Parent = frame
  drag = Instance.new("UIDragDetector")
  drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
  drag.Parent = _R[11]
  _R[13] = nil
  _R[15] = _R[5]
  v16 = drag.DragStart
  _R[8] = v16
  _R[7] = v16.Connect
  v16 = (function(_u1_1, _c1_2, _u1_3)
    return function(p1)
      _u1_1[1][_u1_1[2]] = p1
      _u1_3[1][_u1_3[2]] = _c1_2.Position
      return
    end
  end)(_openUpv(_uv, _R, 15), frame, _openUpv(_uv, _R, 13))
  _R[7](_R[8], v16)
  drag.DragContinue:Connect((function(_u1_1, _c1_2, _c1_3, _u1_4)
    return function(D)
      local startPos = _u1_1[1][_u1_1[2]]
      if not D or not startPos or not startPos.X or not startPos.Y then
        return
      end
      local w = math.max(D.X - startPos.X.Offset, _c1_2.X)
      local h = math.max(D.Y - startPos.Y.Offset, _c1_2.Y)
      _c1_3.Size = UDim2.fromOffset(w, h)
      _u1_4[1][_u1_4[2]] = Vector2.new(w, h)
    end
  end)(_openUpv(_uv, _R, 13), _R[75], frame, _openUpv(_uv, _R, 76)))
  v165 = (function(_c1_1, _c1_2, _u1_3)
    return function(p1)
      _c1_1.Visible = p1
      local curSize = _u1_3[1][_u1_3[2]]
      local targetH = p1 and curSize.Y or 25
      Atlas.Services.TweenService:Create(_c1_2, BAR_TWEEN_INFO, { Size = UDim2.fromOffset(curSize.X, targetH) }):Play()
    end
  end)(_R[11], frame, _openUpv(_uv, _R, 76))
  _R[162](frame, "Atlas Console", v165)
  _closeUpv(_uv, _R, 13)
  _closeUpv(_uv, _R, 15)
  frame.Parent = Atlas.UI.ScreenGui
  Atlas.UI.Console.main = frame
  _R[7] = _R[5]
  _R[8] = nil
  _R[11] = _R[5]
  drag = {}
  _R[13] = {}
  _R[15] = os.clock()
  v16 = {}
  v17 = {}
  local MAX_CONSOLE_LINES = 120
  local MAX_CONSOLE_POOL = 120
  local MAX_DASHBOARD_BUFFER = 200
  local MAX_WEBHOOK_BUFFER = 50
  local function formatVarargs(...)
    local n = select("#", ...)
    local parts = table.create(n)
    for i = 1, n do
      parts[i] = tostring(select(i, ...))
    end
    return table.concat(parts, " ")
  end
  local function getListContentY(scrollFrame)
    local layout = scrollFrame and scrollFrame:FindFirstChild("UIListLayout")
    if layout and layout.AbsoluteContentSize and type(layout.AbsoluteContentSize.Y) == "number" then
      return layout.AbsoluteContentSize.Y
    end
    return 0
  end
  local function getAbsY(scrollFrame)
    if scrollFrame and scrollFrame.AbsoluteSize and type(scrollFrame.AbsoluteSize.Y) == "number" then
      return scrollFrame.AbsoluteSize.Y
    end
    return 0
  end
  local function recycleLabel(pool, lbl)
    if not lbl then
      return
    end
    lbl.Parent = nil
    if #pool < MAX_CONSOLE_POOL then
      table.insert(pool, lbl)
    else
      pcall(function() lbl:Destroy() end)
    end
  end
  Atlas.UI.Console.clear = (function(_c1_1, _c1_2)
    return function()
      for _, item in ipairs(_c1_1) do
        recycleLabel(_c1_2, item)
      end
      table.clear(_c1_1)
    end
  end)(_R[13], drag)
  Atlas.UI.Console.status = (function(_u1_1, _c1_2, _c1_3, _u1_4, _u1_5)
    return function(p1, ...)
      local text = formatVarargs(...)
      if Atlas.State then
        Atlas.State.LastStatusText = text
        if string.sub(text, 1, 9) == "AutoProg:" or string.sub(text, 1, 17) == "Auto Progression:" then
          local clean = text:gsub("^AutoProg:%s*", ""):gsub("^Auto Progression:%s*", "")
          if clean ~= "" and not string.find(clean, "no getupvalue", 1, true) then
            Atlas.State.LastAutoProgAction = clean
          end
        end
      end
      if not (_c1_2 and _c1_2.Parent) then
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
          pcall(Atlas.UI.Console.fileLog, "Status", text)
        end
        return
      end
      local statusLabel = _u1_1[1][_u1_1[2]]
      if statusLabel then
        if _u1_5[1][_u1_5[2]] == text then
          return
        end
        local contentY = getListContentY(_c1_2)
        local absY = getAbsY(_c1_2)
        local wasPinned = (_c1_2.CanvasPosition.Y + absY) >= (contentY - 24)
        if _u1_4[1][_u1_4[2]] then
          Atlas.UI.Console.log(_u1_5[1][_u1_5[2]])
        elseif Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
          pcall(Atlas.UI.Console.fileLog, "Status", text)
        end
        statusLabel.Text = text
        statusLabel.TextWrapped = true
        statusLabel.AutomaticSize = Enum.AutomaticSize.Y
        statusLabel.Size = UDim2.new(1, -12, 0, 0)
        _u1_4[1][_u1_4[2]] = not p1
        _u1_5[1][_u1_5[2]] = text
        if wasPinned then
          local maxY = math.max(0, getListContentY(_c1_2) - getAbsY(_c1_2))
          _c1_2.CanvasPosition = Vector2.new(0, maxY)
        end
      else
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog and text ~= "" then
          pcall(Atlas.UI.Console.fileLog, "Status", text)
        end
        local contentY = getListContentY(_c1_2)
        local absY = getAbsY(_c1_2)
        local wasPinned = (_c1_2.CanvasPosition.Y + absY) >= (contentY - 24)
        local console = table.remove(_c1_3)
        if not console then
          console = Atlas.UI.Templates.console:Clone()
        end
        console.Active = false
        console.Selectable = false
        console.LayoutOrder = 2
        console.TextColor3 = Color3.new(1, 1, 1)
        console.TextWrapped = true
        console.AutomaticSize = Enum.AutomaticSize.Y
        console.Size = UDim2.new(1, -12, 0, 0)
        console.Text = text
        console.Parent = _c1_2
        _u1_4[1][_u1_4[2]] = not p1
        _u1_1[1][_u1_1[2]] = console
        _u1_5[1][_u1_5[2]] = text
        if wasPinned then
          local maxY = math.max(0, getListContentY(_c1_2) - getAbsY(_c1_2))
          _c1_2.CanvasPosition = Vector2.new(0, maxY)
        end
      end
    end
  end)(_openUpv(_uv, _R, 11), v9, drag, _openUpv(_uv, _R, 8), _openUpv(_uv, _R, 7))
  Atlas.UI.Console.print = (function(_c1_1, _c1_2, _c1_3, _c1_4, _u1_5, _c1_6)
    return function(p1, p2, ...)
      if not (_c1_1 and _c1_1.Parent) then
        return
      end
      local levelStr = tostring(p1 or "Info")
      local textColor = p2 or Color3.new(1, 1, 1)
      local msg = formatVarargs(...)
      local contentY = getListContentY(_c1_1)
      local absY = getAbsY(_c1_1)
      local wasPinned = (_c1_1.CanvasPosition.Y + absY) >= (contentY - 24)
      local prefix = "[" .. tostring(os.date("%X")) .. "] [" .. levelStr .. "] "
      local lines = string.split(msg, "\n")
      local whCfg = Atlas.Config and Atlas.Config.webhook
      local gates = Atlas.State and Atlas.State.Gates

      for idx, lineText in ipairs(lines) do
        local console = table.remove(_c1_2)
        if not console then
          console = Atlas.UI.Templates.console:Clone()
        end
        console.TextColor3 = textColor
        console.Active = false
        console.Selectable = false
        console.LayoutOrder = 1
        console.TextWrapped = true
        console.AutomaticSize = Enum.AutomaticSize.Y
        console.Size = UDim2.new(1, -12, 0, 0)
        console.Text = (idx == 1) and (prefix .. lineText) or lineText
        console.Parent = _c1_1
        table.insert(_c1_3, console)

        local isDisconnected = gates and gates.disconnect
        if not isDisconnected and whCfg and whCfg.dashboard and type(whCfg.key) == "string" and whCfg.key ~= "" and gates and gates.dashboard then
          local okIso, isoDate = pcall(function()
            return DateTime.now():ToIsoDate()
          end)
          if #_c1_4 >= MAX_DASHBOARD_BUFFER then
            table.remove(_c1_4, 1)
          end
          table.insert(_c1_4, { lineText, levelStr, okIso and isoDate or tostring(os.date("!%Y-%m-%dT%H:%M:%SZ")) })
          local lastFlush = _u1_5[1][_u1_5[2]]
          if not lastFlush or (os.clock() - lastFlush) >= 40 or #_c1_4 >= 100 then
            local batch = table.clone(_c1_4)
            table.clear(_c1_4)
            _u1_5[1][_u1_5[2]] = os.clock()
            local payload = table.create(#batch)
            for bIdx, entry in ipairs(batch) do
              local lvl = "info"
              if entry[2] == "Warn" then
                lvl = "warning"
              elseif entry[2] == "Error" then
                lvl = "error"
              end
              payload[bIdx] = {
                timestamp = entry[3],
                log_level = lvl,
                content = entry[1],
              }
            end
            if Atlas.State and type(Atlas.State.SyncCounter) == "number" and Atlas.ThreadManager and Atlas.ThreadManager.Add then
              Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
              local apiKey = whCfg.key
              local uid = tostring((Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.UserId) or 0)
              Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
                if not (Atlas.Services and Atlas.Services.HttpService and Atlas.Utils and Atlas.Utils.HttpRequest) then
                  return
                end
                local req = {
                  Method = "POST",
                  Url = "https://api.gumtune.net/logs/batch_new",
                  Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = apiKey },
                  Body = Atlas.Services.HttpService:JSONEncode({ roblox_account_id = uid, logs = payload }),
                }
                Atlas.Utils.HttpRequest(req, "Failed to send logs to dashboard:")
              end)
            end
          end
        end

        if #_c1_3 > MAX_CONSOLE_LINES then
          local oldest = table.remove(_c1_3, 1)
          if not isDisconnected and whCfg and whCfg.enabled and whCfg.console and type(whCfg.url) == "string" and whCfg.url ~= "" then
            if #_c1_6 >= MAX_WEBHOOK_BUFFER then
              table.remove(_c1_6, 1)
            end
            table.insert(_c1_6, oldest.Text)
            if #_c1_6 >= 20 then
              local chunk = table.clone(_c1_6)
              table.clear(_c1_6)
              if Atlas.State and type(Atlas.State.SyncCounter) == "number" and Atlas.ThreadManager and Atlas.ThreadManager.Add then
                Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
                Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
                  if Atlas.Webhooks and Atlas.Webhooks.Send then
                    Atlas.Webhooks.Send("Atlas Console", "```" .. table.concat(chunk, "\n") .. "```", true)
                  end
                end)
              end
            end
          end
          recycleLabel(_c1_2, oldest)
        end
      end

      if wasPinned then
        local maxY = math.max(0, getListContentY(_c1_1) - getAbsY(_c1_1))
        _c1_1.CanvasPosition = Vector2.new(0, maxY)
      end
    end
  end)(v9, drag, _R[13], v16, _openUpv(_uv, _R, 15), v17)
  local sessionLogPath = "atlas1/session.log"
  local logHeader = "=== Atlas BSS session start " .. tostring(os.date("%Y-%m-%d %X")) .. " ===\n"
  local logQueue = {}
  local logTail = { logHeader }
  local logTailBytes = #logHeader
  local logFileBytes = #logHeader
  local MAX_LOG_BYTES = 262144
  local TRIM_LOG_BYTES = 65536
  local MAX_LOG_LINE_BYTES = 4096
  local MAX_LOG_QUEUE = 200
  pcall(function()
    if type(isfolder) == "function" and not isfolder("atlas1") and type(makefolder) == "function" then
      makefolder("atlas1")
    end
    if type(writefile) == "function" then
      writefile(sessionLogPath, logHeader)
    end
  end)
  local function flushFileLog()
    if #logQueue == 0 then
      return
    end
    local chunk = table.concat(logQueue)
    table.clear(logQueue)
    local okFlush = pcall(function()
      if type(isfolder) == "function" and not isfolder("atlas1") and type(makefolder) == "function" then
        makefolder("atlas1")
      end
      if type(appendfile) == "function" then
        if (logFileBytes + #chunk) > MAX_LOG_BYTES and type(writefile) == "function" then
          local trimmed = table.concat(logTail)
          writefile(sessionLogPath, trimmed)
          logFileBytes = #trimmed
        else
          appendfile(sessionLogPath, chunk)
          logFileBytes = logFileBytes + #chunk
        end
      elseif type(writefile) == "function" then
        local out = table.concat(logTail)
        writefile(sessionLogPath, out)
        logFileBytes = #out
      end
    end)
    if not okFlush then
      -- Reset byte estimate so next successful write recreates cleanly from trimmed tail
      logFileBytes = MAX_LOG_BYTES + 1
    end
  end
  Atlas.UI.Console.flushFileLog = flushFileLog
  if Atlas.ThreadManager and Atlas.ThreadManager.Add then
    Atlas.ThreadManager:Add("filelog", function()
      while Atlas.State and Atlas.State.SyncCounter ~= nil do
        task.wait(2)
        flushFileLog()
      end
    end)
  end
  Atlas.UI.Console.fileLog = function(level, ...)
    local line = "[" .. tostring(os.date("%X")) .. "] [" .. tostring(level or "Info") .. "] " .. formatVarargs(...) .. "\n"
    if #line > MAX_LOG_LINE_BYTES then
      line = string.sub(line, 1, MAX_LOG_LINE_BYTES - 4) .. "...\n"
    end
    if #logQueue >= MAX_LOG_QUEUE then
      table.remove(logQueue, 1)
    end
    table.insert(logQueue, line)
    table.insert(logTail, line)
    logTailBytes = logTailBytes + #line
    while logTailBytes > TRIM_LOG_BYTES and #logTail > 1 do
      local removed = table.remove(logTail, 1)
      logTailBytes = logTailBytes - #removed
    end
    if level == "Error" or #logQueue >= 40 then
      flushFileLog()
    end
  end
  Atlas.UI.Console.log = function(...)
    pcall(Atlas.UI.Console.fileLog, "Info", ...)
    Atlas.UI.Console.print("Info", Color3.new(1, 1, 1), ...)
  end
  Atlas.UI.Console.warn = function(...)
    pcall(Atlas.UI.Console.fileLog, "Warn", ...)
    Atlas.UI.Console.print("Warn", Color3.new(1, 0.9019607901573181, 0.11764705926179886), ...)
  end
  Atlas.UI.Console.error = function(...)
    pcall(Atlas.UI.Console.fileLog, "Error", ...)
    Atlas.UI.Console.print("Error", Color3.new(1, 0, 0), ...)
  end
  _closeUpv(_uv, _R, 7)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 11)
  _closeUpv(_uv, _R, 15)
  _R[7] = Instance.new("ImageButton")
  _R[7].BackgroundTransparency = 1
  _R[7].Image = "rbxasset://textures/ui/TopBar/iconBase.png"
  _R[7].Position = UDim2.new(0.5, -22, 0, 12)
  _R[7].Size = UDim2.new(0, 44, 0, 44)
  _R[7].Visible = (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.mobiletoggle == true) or false
  v9 = Instance.new("UIDragDetector")
  v9.Parent = _R[7]
  _R[8] = Instance.new("UICorner")
  _R[8].CornerRadius = UDim.new(0, 6)
  _R[8].Parent = _R[7]
  _R[8] = Instance.new("ImageLabel")
  _R[8].BackgroundTransparency = 1
  _R[8].Image = "rbxassetid://120901539385431"
  _R[8].Position = UDim2.new(0, 8, 0, 8)
  _R[8].Size = UDim2.new(0, 28, 0, 28)
  _R[8].Parent = _R[7]
  _R[7].Parent = Atlas.UI.ScreenGui
  _R[11] = nil
  drag = v9.DragStart
  _R[8] = drag
  _R[7] = drag.Connect
  drag = (function(_u1_1)
    return function(p1)
      _u1_1[1][_u1_1[2]] = p1
      return
    end
  end)(_openUpv(_uv, _R, 11))
  _R[7](_R[8], drag)
  v9 = v9.DragEnd
  _R[8] = v9
  _R[7] = v9.Connect
  v9 = (function(_u1_1)
    return function(p1)
      local _startPos = _u1_1[1][_u1_1[2]]
      if not p1 or not _startPos or not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then
        return
      end
      if ((p1 - _startPos)).magnitude < 4 then
        Atlas.UI.MainFrame.Visible = not Atlas.UI.MainFrame.Visible
        if Atlas.Config.misc and Atlas.Config.misc.console and Atlas.UI.Console and Atlas.UI.Console.main then
          Atlas.UI.Console.main.Visible = Atlas.UI.MainFrame.Visible
        end
        if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] then
          pcall(function() Atlas.UI.ActiveBeeSelect[1].Visible = Atlas.UI.MainFrame.Visible end)
          return
        end
      end
      return
    end
  end)(_openUpv(_uv, _R, 11))
  _R[7](_R[8], v9)
  if Atlas.Services.UserInputService.KeyboardEnabled then
    v171 = function(p1, p2)
      if p2 or not p1 then return end
      if not (Atlas.UI and Atlas.UI.MainFrame and Atlas.Config) then return end
      if Atlas.State and Atlas.State.CapturingMenuKey then return end
      local keyName = Atlas.Config.vars and Atlas.Config.vars.menukey
      if type(keyName) ~= "string" or keyName == "" then
        keyName = "RightControl"
      end
      local _okKey, targetKey = pcall(function() return Enum.KeyCode[keyName] end)
      if not _okKey or not targetKey then
        targetKey = Enum.KeyCode.RightControl
      end
      local matched = (p1.KeyCode == targetKey)
      if not matched and keyName == "RightControl" then
        matched = (p1.KeyCode == Enum.KeyCode.Semicolon)
      end
      if matched then
        Atlas.UI.MainFrame.Visible = not Atlas.UI.MainFrame.Visible
        if Atlas.Config.misc and Atlas.Config.misc.console and Atlas.UI.Console and Atlas.UI.Console.main then
          Atlas.UI.Console.main.Visible = Atlas.UI.MainFrame.Visible
        end
        if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[1] then
          pcall(function() Atlas.UI.ActiveBeeSelect[1].Visible = Atlas.UI.MainFrame.Visible end)
          return
        end
      end
      return
    end
    Atlas.ConnectionManager:Add("keybind", Atlas.Services.UserInputService.InputBegan:Connect(v171))
  end
  _closeUpv(_uv, _R, 11)
  _R[84] = {
    ["Dandelion Field"] = "rbxassetid://2908769047",
    ["Sunflower Field"] = "rbxassetid://2908769405",
    ["Mushroom Field"] = "rbxassetid://2908769124",
    ["Clover Field"] = "rbxassetid://2908768973",
    ["Blue Flower Field"] = "rbxassetid://2908768899",
    ["Bamboo Field"] = "rbxassetid://2908768829",
    ["Spider Field"] = "rbxassetid://2908769301",
    ["Strawberry Field"] = "rbxassetid://2908769330",
    ["Pineapple Patch"] = "rbxassetid://2908769153",
    ["Stump Field"] = "rbxassetid://2908769372",
    ["Cactus Field"] = "rbxassetid://2908768937",
    ["Pumpkin Patch"] = "rbxassetid://2908769220",
    ["Pine Tree Forest"] = "rbxassetid://2908769190",
    ["Rose Field"] = "rbxassetid://2908818982",
    ["Mountain Top Field"] = "rbxassetid://2908769086",
    ["Coconut Field"] = "rbxassetid://2908769010",
    ["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
    None = "rbxassetid://10747384394",
  }
  _R[85] = {
    ["Paper Planter"] = "rbxassetid://8310368347",
    ["Ticket Planter"] = "rbxassetid://8346910600",
    ["Sticker Planter"] = "rbxassetid://15742519363",
    ["Festive Planter"] = "rbxassetid://8310370747",
    ["Plastic Planter"] = "rbxassetid://8284642158",
    ["Candy Planter"] = "rbxassetid://8284643507",
    ["Red Clay Planter"] = "rbxassetid://8284644329",
    ["Blue Clay Planter"] = "rbxassetid://8284645953",
    ["Tacky Planter"] = "rbxassetid://8284648621",
    ["Pesticide Planter"] = "rbxassetid://8284650236",
    ["Petal Planter"] = "rbxassetid://8284657454",
    ["Heat-Treated Planter"] = "rbxassetid://8284652694",
    ["Hydroponic Planter"] = "rbxassetid://8284655951",
    ["The Planter Of Plenty"] = "rbxassetid://8310373847",
    None = "rbxassetid://10747384394",
  }
  _R[86] = { Blue = "rbxassetid://11782096305", Red = "rbxassetid://11782094454", White = "rbxassetid://11782092199", Glitched = "rbxassetid://11782097887" }
  _R[7] = Instance.new("Frame")
  _R[7].BackgroundColor3 = Color3.new(0.11764705926179886, 0.11764705926179886, 0.11764705926179886)
  _R[7].BackgroundTransparency = 1
  _R[7].BorderSizePixel = 0
  _R[7].Position = UDim2.new(0, 0, 0, 25)
  _R[7].Size = UDim2.new(0, 104, 1, -25)
  _R[7].Parent = _R[6]
  _R[87] = Instance.new("ScrollingFrame")
  _R[87].AutomaticCanvasSize = Enum.AutomaticSize.Y
  _R[87].BackgroundTransparency = 1
  _R[87].BorderSizePixel = 0
  _R[87].CanvasSize = UDim2.new()
  _R[87].ScrollBarThickness = 0
  _R[87].ScrollingDirection = Enum.ScrollingDirection.Y
  _R[87].Position = UDim2.new(0, 5, 0, 5)
  _R[87].Size = UDim2.new(1, 0, 1, 0)
  _R[87].Parent = _R[7]
  _R[8] = Instance.new("UIPadding")
  _R[8].PaddingRight = UDim.new(0, 10)
  _R[8].PaddingBottom = UDim.new(0, 10)
  _R[8].Parent = _R[87]
  _R[8] = Instance.new("UIListLayout")
  _R[8].SortOrder = Enum.SortOrder.LayoutOrder
  _R[8].Padding = UDim.new(0, 4)
  _R[8].Parent = _R[87]
  _R[8] = Vector2.new(450, 280)
  v9 = Vector2.new(450, 280)
  if _R[82] then
    _R[7].BackgroundTransparency = 0
    _R[6].Size = UDim2.new(0, 750, 0, 407)
    _R[8] = Instance.new("UICorner")
    _R[8].CornerRadius = UDim.new(0, 5)
    _R[8].Parent = _R[7]
    _R[88] = Vector2.new(750, 407)
    _R[89] = Vector2.new(750, 407)
    return
  else
    local _curSz = _R[6] and _R[6].Size
    if _curSz and _curSz.X and _curSz.Y and _curSz.X.Offset > 0 and _curSz.Y.Offset > 0 then
      local _clamped = Vector2.new(math.min(_R[8].X, _curSz.X.Offset), math.min(_R[8].Y, _curSz.Y.Offset))
      _R[88] = _clamped
      _R[89] = Vector2.new(_curSz.X.Offset, _curSz.Y.Offset)
    else
      _R[88] = _R[8]
      _R[89] = v9
    end
    return
  end
end
