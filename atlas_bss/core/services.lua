-- ============================================================================
-- Atlas BSS :: core/services.lua
-- PlaceId verification, LoadingScreen wait, Roblox Services, TaskManager, ScreenGui & core state
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas, ...)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv = _RT._openUpv, _RT._closeUpv

  local coreGui, now, starterGui, loadingScreenGui
  _R[6] = table.pack(...)
  _R[177] = bit32.bxor(153244236, 0)
  while not game:IsLoaded() do
    task.wait()
  end
  Atlas.Services.GetService = function(p1)
    local packed
    packed = table.pack(game:GetService(p1))
    return _RT.cloneRef(packed[1])
  end
  pcall(Atlas.Services.GetService, "VirtualInputManager")
  Atlas.Services.ReplicatedStorage = Atlas.Services.GetService("ReplicatedStorage")
  Atlas.Services.UserInputService = Atlas.Services.GetService("UserInputService")
  Atlas.Services.TeleportService = Atlas.Services.GetService("TeleportService")
  Atlas.Services.TweenService = Atlas.Services.GetService("TweenService")
  Atlas.Services.HttpService = Atlas.Services.GetService("HttpService")
  Atlas.Services.VirtualUser = Atlas.Services.GetService("VirtualUser")
  Atlas.Services.TextService = Atlas.Services.GetService("TextService")
  starterGui = Atlas.Services.GetService("StarterGui")
  Atlas.Services.RunService = Atlas.Services.GetService("RunService")
  Atlas.Services.Lighting = Atlas.Services.GetService("Lighting")
  Atlas.Services.Players = Atlas.Services.GetService("Players")
  Atlas.Player.LocalPlayer = Atlas.Services.Players.LocalPlayer
  while true do
    loadingScreenGui = Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("LoadingScreenGui")
    _R[6] = not loadingScreenGui
    if loadingScreenGui then
      if Atlas.Player.LocalPlayer.PlayerGui.LoadingScreenGui.LoadingMessage.Visible then
        Atlas.Services.RunService.Heartbeat:Wait()
        continue
      end
    elseif _R[6] then
      Atlas.Services.RunService.Heartbeat:Wait()
      continue
    end
    break
  end
  Atlas.Runtime.GetUrl = function(p1, p2)
    local v1
    if p1 ~= "rewrite.lua" and p1 ~= "hivehub.lua" then
      if p2 then
        if _G.websocketurl then
          v1 = _G.websocketurl .. "/" .. p1
          if v1 then
            return v1
          end
        end
        return "ws://88.99.190.15:8080/" .. p1
      else
        if _G.weburl then
          v1 = _G.weburl .. "/" .. p1
          if v1 then
            return v1
          end
        end
        return "https://chris12089.github.io/atlas/" .. p1
      end
    else
      if _G.githuburl then
        v1 = _G.githuburl .. "/" .. p1
        if v1 then
          return v1
        end
      end
      return "https://raw.githubusercontent.com/Chris12089/atlasbss/main/" .. p1
    end
  end
  if game.PlaceId ~= 15579077077 then
    if game.PlaceId ~= 1537690962 then
      return "__ATLAS_STOP__", starterGui:SetCore("SendNotification", { Title = "Warning", Text = "You're not in Bee Swarm Simulator.", Duration = 5 })
    else
      _R[72] = game.PlaceId
      Atlas.TaskManager = {
        queue = {},
        fallback = {},
        context = {},
        tasks = {},
        priority = {},
        lastpriority = 0,
        Add = function(p1, p2, p3, p4, p5, p6)
          local v9
          if p4 then
            p4 = "fallback"
          else
            p4 = "queue"
          end
          v9 = p1.lastpriority + 1
          p1.priority[p2] = v9
          p1.lastpriority = v9
          table.insert(p1[p4], {
            name = p2,
            taskname = p5,
            skipconditions = p6,
            priority = v9,
            fn = p3,
          })
          p3 = function(p1, p2)
            return p1.priority < p2.priority
          end
          table.sort(p1[p4], p3)
          return
        end,
        Cancel = function(p1, p2, p3, p4, p5, p6)
          local v2, v4
          if p6 then
            v2 = p1.tasks
            if p3 then
              v4 = p3
            else
              v4 = nil
            end
            v2[p2] = v4
            if p4 then
              if not p1.context[p5] then
                if p3 then
                  if p1.priority[p2] <= p4.priority then
                    p1.context[p5] = true
                    return
                  elseif p3 then
                    return
                  end
                end
                if not (p4.name ~= p2 or p1.priority[p2] ~= p4.priority) then
                  p1.context[p5] = true
                  return
                end
              end
            end
            return
          else
            if p4 then
              if not p1.context[p5] then
                if p3 then
                  if p1.priority[p2] <= p4.priority then
                    p1.context[p5] = true
                    return
                  elseif p3 then
                    return
                  end
                end
                if not (p4.name ~= p2 or p1.priority[p2] ~= p4.priority) then
                  p1.context[p5] = true
                  return
                end
              end
            end
            return
          end
        end,
      }
      Atlas.State.GuiRefs = { MinigameLayer = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.MinigameLayer, Dialog = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.NPC }
      Atlas.State.Gates = {}
      Atlas.State.Timers = {}
      Atlas.State.Session = {}
      Atlas.State.IsRunning = nil
      Atlas.State.SessionStartTime = nil
      Atlas.State.SessionStartHoney = nil
      Atlas.Player.BeeCount = nil
      Atlas.State.DigPaused = nil
      Atlas.State.FarmHighlight = nil
      Atlas.UI.MainFrame = _R[5]
      Atlas.ConfigApply = nil
      Atlas.Movement.TalkToNPC = nil
      Atlas.Features.ConvertPollen = nil
      Atlas.Features.DoToy = nil
      Atlas.Features.DoAntChallenge = nil
      Atlas.Features.PickBestField = nil
      Atlas.Data.RBCData = nil
      Atlas.Features.CheckRBCStart = nil
      Atlas.Webhooks = nil
      Atlas.State.SyncCounter = 0
      Atlas.Net.MainSocket = _R[5]
      Atlas.Net.DashboardSocket = nil
      if _G.atlas then
        local oldGui = _G.atlas
        pcall(function() oldGui:Destroy() end)
        now = os.clock()
        while _G.atlas == oldGui and os.clock() - now < 3 do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if _G.atlas == oldGui then
          _G.atlas = nil
        end
      end
      Atlas.UI.ScreenGui = Instance.new("ScreenGui")
      Atlas.UI.ScreenGui.DisplayOrder = -1
      Atlas.UI.ScreenGui.ScreenInsets = Enum.ScreenInsets.None
      coreGui = nil
      if type(gethui) == "function" then
        local okHui, resHui = pcall(gethui)
        if okHui and resHui then
          coreGui = resHui
        end
      end
      if not coreGui then
        local okCg, resCg = pcall(Atlas.Services.GetService, "CoreGui")
        if okCg and resCg then
          coreGui = resCg
        end
      end
      if not coreGui and Atlas.Player.LocalPlayer then
        coreGui = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui")
      end
      if not pcall(function() Atlas.UI.ScreenGui.Parent = coreGui end) and Atlas.Player.LocalPlayer then
        local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then
          Atlas.UI.ScreenGui.Parent = pg
        end
      end
      _G.atlas = Atlas.UI.ScreenGui
      Atlas.UI.Controls = {}
      Atlas.UI.Console = {}
      Atlas.UI.Templates = {}
      Atlas.UI.ActiveBeeSelect = nil
      _R[6] = nil
      coreGui = (function(_u1_1)
        return function(p1, p2)
          local uIPadding, v2, v3, v4, label, icon, label2
          if _u1_1[1][_u1_1[2]] then
            _u1_1[1][_u1_1[2]]:Destroy()
          end
          uIPadding, v2 = string.gsub(p2, "\n", " ")
          Atlas.UI.Console.log(p1 .. ":", uIPadding)
          icon = Instance.new("ImageLabel")
          icon.BackgroundTransparency = 1
          icon.AnchorPoint = Vector2.new(1, 1)
          icon.SliceCenter = Rect.new(512, 512, 512, 512)
          icon.ScaleType = Enum.ScaleType.Slice
          icon.Image = "rbxassetid://11942813307"
          icon.ImageColor3 = Color3.new(0.003921568859368563, 0.003921568859368563, 0.003921568859368563)
          icon.ImageTransparency = 0.3
          icon.Position = UDim2.new(1, -8, 1, -8)
          uIPadding = UDim2.fromOffset
          if v2 ~= 2 then
            v4 = 250
          else
            v4 = 270
          end
          label = v2 == 2
          if label then
            label = 80
          end
          icon.Size = uIPadding(v4, label)
          uIPadding = Instance.new("UIPadding")
          uIPadding.PaddingLeft = UDim.new(0, 7)
          uIPadding.Parent = icon
          label2 = Instance.new("TextLabel")
          label2.BackgroundTransparency = 1
          label2.Font = Enum.Font.GothamBold
          label2.TextColor3 = Color3.new(1, 1, 1)
          label2.TextSize = 14
          label2.TextXAlignment = Enum.TextXAlignment.Left
          label2.Text = p1
          label2.Position = UDim2.fromOffset(10, 7.5)
          label2.Size = UDim2.new(0, 230, 0, 20)
          label2.Parent = icon
          label = Instance.new("TextLabel")
          label.BackgroundTransparency = 1
          label.Font = Enum.Font.GothamSemibold
          label.TextColor3 = Color3.new(1, 1, 1)
          label.TextSize = 13
          label.TextXAlignment = Enum.TextXAlignment.Left
          label.Text = p2
          label.Position = UDim2.fromOffset(10, 37.5)
          label.Size = UDim2.new(0, 230, 0, 20)
          label.Parent = icon
          _u1_1[1][_u1_1[2]] = icon
          icon.Parent = Atlas.UI.ScreenGui
          v3 = function()
            icon:Destroy()
            return
          end
          task.delay(4, v3)
          return
        end
      end)(_openUpv(_uv, _R, 6))
      _closeUpv(_uv, _R, 6)
      Atlas.UI.Notify = coreGui
      Atlas.UI.Elements = { uicolor = {} }
      _R[6] = Atlas.Player.LocalPlayer.Character
      if _R[6] then
        Atlas.Player.Character = _R[6]
        return
      else
        Atlas.Player.Character = Atlas.Player.LocalPlayer.CharacterAdded:Wait()
        return
      end
    end
  else
    return "__ATLAS_STOP__", loadstring(game:HttpGet(Atlas.Runtime.GetUrl("hivehub.lua")))()
  end
end
