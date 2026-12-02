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
  do
    local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 15)
    local loadStart = os.clock()
    while pg and (os.clock() - loadStart) < 20 do
      loadingScreenGui = pg:FindFirstChild("LoadingScreenGui")
      if loadingScreenGui then
        local loadMsg = loadingScreenGui:FindFirstChild("LoadingMessage")
        if loadMsg and loadMsg.Visible then
          Atlas.Services.RunService.Heartbeat:Wait()
          continue
        end
        break
      else
        local sgReady = pg:FindFirstChild("ScreenGui")
        if sgReady and (sgReady:FindFirstChild("MeterHUD") or sgReady:FindFirstChild("NPC")) then
          break
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
    end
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
          local suppressProgCancel = (Atlas.State and Atlas.State.AutoProgSuppressCancel == true and p4 and p4.name == "progression" and p2 ~= "progression")
          if p6 then
            v2 = p1.tasks
            if p3 then
              v4 = p3
            else
              v4 = nil
            end
            v2[p2] = v4
            if suppressProgCancel then
              return
            end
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
            if suppressProgCancel then
              return
            end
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
      do
        local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 15)
        local sg = pg and (pg:FindFirstChild("ScreenGui") or pg:WaitForChild("ScreenGui", 15))
        local mgLayer = sg and (sg:FindFirstChild("MinigameLayer") or sg:WaitForChild("MinigameLayer", 10))
        local npcDlg = sg and (sg:FindFirstChild("NPC") or sg:WaitForChild("NPC", 10))
        Atlas.State.GuiRefs = { MinigameLayer = mgLayer, Dialog = npcDlg }
      end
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
      Atlas.UI.ScreenGui.ResetOnSpawn = false
      Atlas.UI.ScreenGui.DisplayOrder = 10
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
            pcall(function() _u1_1[1][_u1_1[2]]:Destroy() end)
            _u1_1[1][_u1_1[2]] = nil
          end
          local titleStr = tostring(p1 or "")
          local bodyStr = tostring(p2 or "")
          uIPadding, v2 = string.gsub(bodyStr, "\n", " ")
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
            pcall(Atlas.UI.Console.log, titleStr .. ":", uIPadding)
          end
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
          v4 = (v2 >= 1) and 270 or 250
          local boxHeight = (v2 <= 0) and 64 or math.min(64 + v2 * 20, 160)
          icon.Size = uIPadding(v4, boxHeight)
          uIPadding = Instance.new("UIPadding")
          uIPadding.PaddingLeft = UDim.new(0, 7)
          uIPadding.Parent = icon
          label2 = Instance.new("TextLabel")
          label2.BackgroundTransparency = 1
          label2.Font = Enum.Font.GothamBold
          label2.TextColor3 = Color3.new(1, 1, 1)
          label2.TextSize = 14
          label2.TextXAlignment = Enum.TextXAlignment.Left
          label2.Text = titleStr
          label2.Position = UDim2.fromOffset(10, 7.5)
          label2.Size = UDim2.new(0, v4 - 20, 0, 20)
          label2.Parent = icon
          label = Instance.new("TextLabel")
          label.BackgroundTransparency = 1
          label.Font = Enum.Font.GothamSemibold
          label.TextColor3 = Color3.new(1, 1, 1)
          label.TextSize = 13
          label.TextWrapped = true
          label.TextXAlignment = Enum.TextXAlignment.Left
          label.TextYAlignment = Enum.TextYAlignment.Top
          label.Text = bodyStr
          label.Position = UDim2.fromOffset(10, 32)
          label.Size = UDim2.new(0, v4 - 20, 0, boxHeight - 38)
          label.Parent = icon
          _u1_1[1][_u1_1[2]] = icon
          icon.Parent = Atlas.UI.ScreenGui
          v3 = function()
            if icon and icon.Parent then
              pcall(function() icon:Destroy() end)
            end
            if _u1_1[1][_u1_1[2]] == icon then
              _u1_1[1][_u1_1[2]] = nil
            end
            return
          end
          task.delay(4, v3)
          return
        end
      end)(_openUpv(_uv, _R, 6))
      _closeUpv(_uv, _R, 6)
      Atlas.UI.Notify = coreGui
      Atlas.UI.Elements = { uicolor = {} }
      Atlas.Player.SyncCharacter = function(char)
        local lp = Atlas.Player and Atlas.Player.LocalPlayer
        local c = char or (lp and lp.Character)
        if not c or not c.Parent then
          return nil, nil, nil
        end
        Atlas.Player.Character = c
        local hum = c:FindFirstChildOfClass("Humanoid") or c:FindFirstChild("Humanoid")
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if hum then
          Atlas.Player.Humanoid = hum
        end
        if hrp then
          Atlas.Player.HRP = hrp
          if not (Atlas.State and Atlas.State.InTween) then
            local ap = hrp:FindFirstChild("AlignPosition")
            if ap then pcall(function() ap:Destroy() end) end
            local ao = hrp:FindFirstChild("AlignOrientation")
            if ao then pcall(function() ao:Destroy() end) end
          end
        end
        return c, hum, hrp
      end
      Atlas.Player.IsAlive = function()
        local lp = Atlas.Player and Atlas.Player.LocalPlayer
        local liveChar = lp and lp.Character
        if liveChar and liveChar.Parent then
          if Atlas.Player.Character ~= liveChar
            or not Atlas.Player.Humanoid or Atlas.Player.Humanoid.Parent ~= liveChar
            or not Atlas.Player.HRP or Atlas.Player.HRP.Parent ~= liveChar then
            Atlas.Player.SyncCharacter(liveChar)
          end
        end
        local hum = Atlas.Player.Humanoid
        local hrp = Atlas.Player.HRP
        return hum ~= nil and hrp ~= nil and hum.Parent ~= nil and hrp.Parent ~= nil and hum.Health > 0
      end
      Atlas.Player.WaitForAliveCharacter = function(timeoutSec, avoidChar)
        local maxWait = tonumber(timeoutSec) or 15
        local deadline = os.clock() + maxWait
        local lp = Atlas.Player and Atlas.Player.LocalPlayer
        if not lp then
          return false
        end
        while os.clock() < deadline do
          if not Atlas.State or Atlas.State.SyncCounter == nil then
            return false
          end
          local c = lp.Character
          if c and c.Parent and (not avoidChar or c ~= avoidChar) then
            local _, hum, hrp = Atlas.Player.SyncCharacter(c)
            if hum and hrp and hum.Parent == c and hrp.Parent == c and hum.Health > 0 then
              return true
            end
          end
          task.wait(0.1)
        end
        local c = lp.Character
        if c and c.Parent then
          local _, hum, hrp = Atlas.Player.SyncCharacter(c)
          return hum ~= nil and hrp ~= nil and hum.Health > 0
        end
        return false
      end
      Atlas.Player.ResetCharacter = function(timeoutSec)
        local oldChar = Atlas.Player.Character
        if Atlas.Player.Humanoid and Atlas.Player.Humanoid.Parent and Atlas.Player.Humanoid.Health > 0 then
          pcall(function() Atlas.Player.Humanoid.Health = 0 end)
        end
        local ok = Atlas.Player.WaitForAliveCharacter(timeoutSec or 15, oldChar)
        if ok then
          task.wait(0.5)
        end
        return ok
      end
      _R[6] = Atlas.Player.LocalPlayer.Character
      if _R[6] then
        Atlas.Player.Character = _R[6]
        Atlas.Player.SyncCharacter(_R[6])
        return
      else
        Atlas.Player.WaitForAliveCharacter(20)
        return
      end
    end
  else
    return "__ATLAS_STOP__", loadstring(game:HttpGet(Atlas.Runtime.GetUrl("hivehub.lua")))()
  end
end
