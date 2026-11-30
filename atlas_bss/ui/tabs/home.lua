-- ============================================================================
-- Atlas BSS :: ui/tabs/home.lua
-- UI Tab 1: Home (Uptime, Server Uptime, Session Honey, Honey Per Hour, Stop Everything)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  local section, tab, tabBtn, onStopEverything, homeUI
  homeUI = {}
  Atlas.UI.Elements.home = homeUI
  tab, tabBtn = Atlas.UI.AddTab("Home", bit32.bxor(0 --[[vm_key_Dp]], 738949815), "rbxassetid://10723415903", nil, true)
  _R[5] = tabBtn

  -- Section: Home
  section = Atlas.UI.AddSection("Home", tab)
  homeUI.uptime = Atlas.UI.AddLabel("Uptime: 00:00:00", section)
  homeUI.server_uptime = Atlas.UI.AddLabel("Server Uptime: 00:00:00", section)
  Atlas.UI.AddDivider(section)
  homeUI.session_honey = Atlas.UI.AddLabel("Session Honey: 0?", section)
  homeUI.honey_per_hour = Atlas.UI.AddLabel("Honey Per Hour: 0?", section)
  homeUI.pollen_per_sec = Atlas.UI.AddLabel("Pollen/s: 0/s", section)
  homeUI.farm_efficiency = Atlas.UI.AddLabel("Field 0% | Travel 0% | Conv 0% | Stuck 0", section)
  onStopEverything = function(p1)
    local v1
    v1 = not p1
    if p1 then
      v1 = nil
    end
    Atlas.State.IsRunning = v1
    if p1 then
      Atlas.TaskManager.context.cancelled = true
    end
    if homeUI.quick_hud_btn then
      homeUI.quick_hud_btn.Text = Atlas.State.IsRunning and "PAUSE" or "PLAY"
    end
    return
  end
  homeUI.stop_everything = Atlas.UI.AddToggle("Stop Everything", section, onStopEverything)
  Atlas.UI.Controls.ToggleFolder(section, true)

  if Atlas.UI.ScreenGui then
    local quickFrame = Instance.new("Frame")
    quickFrame.Name = "AtlasQuickHud"
    quickFrame.Active = true
    quickFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
    quickFrame.BackgroundTransparency = 0.15
    quickFrame.BorderSizePixel = 0
    quickFrame.Position = UDim2.new(0, 10, 0, 52)
    quickFrame.Size = UDim2.fromOffset(198, 28)
    quickFrame.Parent = Atlas.UI.ScreenGui
    local qCorner = Instance.new("UICorner")
    qCorner.CornerRadius = UDim.new(0, 6)
    qCorner.Parent = quickFrame

    local qDrag = Instance.new("UIDragDetector")
    qDrag.Parent = quickFrame
    local dragStart, dragOrigin
    qDrag.DragStart:Connect(function(pt)
      dragStart = pt
      dragOrigin = quickFrame.Position
    end)
    qDrag.DragContinue:Connect(function(pt)
      if dragStart and dragOrigin then
        local d = pt - dragStart
        quickFrame.Position = UDim2.fromOffset(dragOrigin.X.Offset + d.X, dragOrigin.Y.Offset + d.Y)
      end
    end)

    local quickBtn = Instance.new("TextButton")
    quickBtn.Name = "QuickToggle"
    quickBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 165)
    quickBtn.BorderSizePixel = 0
    quickBtn.Font = Enum.Font.GothamBold
    quickBtn.Position = UDim2.fromOffset(4, 3)
    quickBtn.Size = UDim2.fromOffset(54, 22)
    quickBtn.Text = Atlas.State.IsRunning and "PAUSE" or "PLAY"
    quickBtn.TextColor3 = Color3.new(1, 1, 1)
    quickBtn.TextSize = 11
    quickBtn.Parent = quickFrame
    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 4)
    bCorner.Parent = quickBtn

    local quickLbl = Instance.new("TextLabel")
    quickLbl.Name = "QuickTelemetry"
    quickLbl.BackgroundTransparency = 1
    quickLbl.Font = Enum.Font.Gotham
    quickLbl.Position = UDim2.fromOffset(63, 3)
    quickLbl.Size = UDim2.fromOffset(131, 22)
    quickLbl.Text = "F:0% T:0% S:0"
    quickLbl.TextColor3 = Color3.fromRGB(220, 230, 245)
    quickLbl.TextSize = 11
    quickLbl.TextXAlignment = Enum.TextXAlignment.Left
    quickLbl.Parent = quickFrame

    quickBtn.MouseButton1Click:Connect(function()
      if homeUI.stop_everything and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
        Atlas.UI.Controls.ToggleSwitch(homeUI.stop_everything, Atlas.State.IsRunning == true)
      else
        local willStop = (Atlas.State.IsRunning == true)
        onStopEverything(willStop)
      end
    end)

    homeUI.quick_hud = quickFrame
    homeUI.quick_hud_btn = quickBtn
    homeUI.quick_hud_label = quickLbl
    Atlas.UI.QuickHud = quickFrame
  end
  return
end
