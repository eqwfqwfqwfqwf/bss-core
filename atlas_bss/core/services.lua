-- ============================================================================
-- Atlas BSS :: core/services.lua
-- PlaceId verification, LoadingScreen wait, Roblox Services, TaskManager, ScreenGui & core state
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas, ...)
  local _R, _RT = Atlas._R, Atlas.Runtime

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
  do
    local lpDeadline = os.clock() + 15
    while not Atlas.Services.Players.LocalPlayer and os.clock() < lpDeadline do
      task.wait(0.1)
    end
  end
  Atlas.Player.LocalPlayer = Atlas.Services.Players.LocalPlayer
  if not Atlas.Player.LocalPlayer then
    return "__ATLAS_STOP__"
  end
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
  local function sanitizeUrlSegment(seg)
    local s = tostring(seg or "")
    s = (s:gsub("^/+", ""))
    if string.find(s, "[%c%s\\]") or string.find(s, "..", 1, true) then
      return ""
    end
    return s
  end
  local function isValidOverrideUrl(u, allowWs)
    if type(u) ~= "string" or #u == 0 or #u > 1024 or string.find(u, "[%c%s\\]") then
      return false
    end
    if allowWs then
      return string.sub(u, 1, 6) == "wss://" or string.sub(u, 1, 5) == "ws://"
    end
    if string.sub(u, 1, 8) == "https://" then
      return true
    end
    if string.sub(u, 1, 7) == "http://" then
      local host = string.match(u, "^http://([^/:]+)")
      return host == "localhost" or host == "127.0.0.1"
    end
    return false
  end
  Atlas.Runtime.GetUrl = function(p1, p2)
    local cleanSeg = sanitizeUrlSegment(p1)
    if cleanSeg ~= "rewrite.lua" and cleanSeg ~= "hivehub.lua" then
      if p2 then
        if isValidOverrideUrl(_G.websocketurl, true) then
          return (_G.websocketurl:gsub("/+$", "")) .. "/" .. cleanSeg
        end
        return "ws://88.99.190.15:8080/" .. cleanSeg
      else
        if isValidOverrideUrl(_G.weburl, false) then
          return (_G.weburl:gsub("/+$", "")) .. "/" .. cleanSeg
        end
        return "https://chris12089.github.io/atlas/" .. cleanSeg
      end
    else
      if isValidOverrideUrl(_G.githuburl, false) and string.sub(_G.githuburl, 1, 8) == "https://" then
        return (_G.githuburl:gsub("/+$", "")) .. "/" .. cleanSeg
      end
      return "https://raw.githubusercontent.com/Chris12089/atlasbss/main/" .. cleanSeg
    end
  end
  local function compareTaskPriority(a, b)
    return a.priority < b.priority
  end
  if game.PlaceId ~= 15579077077 then
    if game.PlaceId ~= 1537690962 then
      pcall(starterGui.SetCore, starterGui, "SendNotification", { Title = "Warning", Text = "You're not in Bee Swarm Simulator.", Duration = 5 })
      return "__ATLAS_STOP__"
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
          local bucketName = p4 and "fallback" or "queue"
          local bucket = p1[bucketName]
          local existingPrio = p2 ~= nil and p1.priority[p2] or nil
          if existingPrio then
            for _, entry in ipairs(bucket) do
              if entry.name == p2 then
                entry.fn = p3
                entry.taskname = p5
                entry.skipconditions = p6
                return
              end
            end
          end
          local nextPrio = p1.lastpriority + 1
          p1.priority[p2] = nextPrio
          p1.lastpriority = nextPrio
          table.insert(bucket, {
            name = p2,
            taskname = p5,
            skipconditions = p6,
            priority = nextPrio,
            fn = p3,
          })
          local n = #bucket
          if n > 1 and bucket[n].priority < bucket[n - 1].priority then
            table.sort(bucket, compareTaskPriority)
          end
          return
        end,
        Cancel = function(p1, p2, p3, p4, p5, p6)
          local suppressProgCancel = (Atlas.State and Atlas.State.AutoProgSuppressCancel == true and p4 and p4.name == "progression" and p2 ~= "progression")
          if p6 and p2 ~= nil then
            p1.tasks[p2] = p3 and p3 or nil
          end
          if suppressProgCancel then
            return
          end
          if p4 and p5 ~= nil and p1.context and not p1.context[p5] then
            local reqPrio = p2 ~= nil and p1.priority[p2] or nil
            local curPrio = p4.priority
            if p3 then
              if reqPrio ~= nil and curPrio ~= nil and reqPrio <= curPrio then
                p1.context[p5] = true
              end
              return
            end
            if p4.name == p2 and (reqPrio == nil or curPrio == nil or reqPrio == curPrio) then
              p1.context[p5] = true
            end
          end
          return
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
      pcall(function()
        Atlas.UI.ScreenGui.ScreenInsets = Enum.ScreenInsets.None
      end)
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
      do
        local activeToast = nil
        Atlas.UI.Notify = function(p1, p2)
          if activeToast then
            pcall(function() activeToast:Destroy() end)
            activeToast = nil
          end
          local titleStr = tostring(p1 or "")
          local bodyStr = tostring(p2 or "")
          local flatBody, lineCount = string.gsub(bodyStr, "\n", " ")
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
            pcall(Atlas.UI.Console.log, titleStr .. ":", flatBody)
          end
          if not (Atlas.UI and Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.Parent) then
            return
          end
          local icon = Instance.new("ImageLabel")
          icon.BackgroundTransparency = 1
          icon.AnchorPoint = Vector2.new(1, 1)
          icon.SliceCenter = Rect.new(512, 512, 512, 512)
          icon.ScaleType = Enum.ScaleType.Slice
          icon.Image = "rbxassetid://11942813307"
          icon.ImageColor3 = Color3.new(0.003921568859368563, 0.003921568859368563, 0.003921568859368563)
          icon.ImageTransparency = 0.3
          icon.Position = UDim2.new(1, -8, 1, -8)
          local boxWidth = (lineCount >= 1) and 270 or 250
          local boxHeight = (lineCount <= 0) and 64 or math.min(64 + lineCount * 20, 160)
          icon.Size = UDim2.fromOffset(boxWidth, boxHeight)
          local uiPadding = Instance.new("UIPadding")
          uiPadding.PaddingLeft = UDim.new(0, 7)
          uiPadding.Parent = icon
          local titleLbl = Instance.new("TextLabel")
          titleLbl.BackgroundTransparency = 1
          titleLbl.Font = Enum.Font.GothamBold
          titleLbl.TextColor3 = Color3.new(1, 1, 1)
          titleLbl.TextSize = 14
          titleLbl.TextXAlignment = Enum.TextXAlignment.Left
          titleLbl.Text = titleStr
          titleLbl.Position = UDim2.fromOffset(10, 7.5)
          titleLbl.Size = UDim2.new(0, boxWidth - 20, 0, 20)
          titleLbl.Parent = icon
          local bodyLbl = Instance.new("TextLabel")
          bodyLbl.BackgroundTransparency = 1
          bodyLbl.Font = Enum.Font.GothamSemibold
          bodyLbl.TextColor3 = Color3.new(1, 1, 1)
          bodyLbl.TextSize = 13
          bodyLbl.TextWrapped = true
          bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
          bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
          bodyLbl.Text = bodyStr
          bodyLbl.Position = UDim2.fromOffset(10, 32)
          bodyLbl.Size = UDim2.new(0, boxWidth - 20, 0, boxHeight - 38)
          bodyLbl.Parent = icon
          activeToast = icon
          local okParent = pcall(function()
            icon.Parent = Atlas.UI.ScreenGui
          end)
          if not okParent then
            pcall(function() icon:Destroy() end)
            if activeToast == icon then
              activeToast = nil
            end
            return
          end
          task.delay(4, function()
            if icon and icon.Parent then
              pcall(function() icon:Destroy() end)
            end
            if activeToast == icon then
              activeToast = nil
            end
          end)
        end
      end
      Atlas.UI.Elements = { uicolor = {} }
      Atlas.Player.SyncCharacter = function(char)
        local lp = Atlas.Player and Atlas.Player.LocalPlayer
        local c = char or (lp and lp.Character)
        if not c or not c.Parent then
          return nil, nil, nil
        end
        local changed = (Atlas.Player.Character ~= c)
        Atlas.Player.Character = c
        local hum = c:FindFirstChildOfClass("Humanoid") or c:FindFirstChild("Humanoid")
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if hum or changed then
          Atlas.Player.Humanoid = hum
        end
        if hrp or changed then
          Atlas.Player.HRP = hrp
        end
        if hrp and not (Atlas.State and Atlas.State.InTween) then
          local ap = hrp:FindFirstChild("AlignPosition")
          if ap then pcall(function() ap:Destroy() end) end
          local ao = hrp:FindFirstChild("AlignOrientation")
          if ao then pcall(function() ao:Destroy() end) end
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
        local curChar = Atlas.Player.Character
        local hum = Atlas.Player.Humanoid
        local hrp = Atlas.Player.HRP
        if not curChar or not curChar.Parent or not hum or not hrp then
          return false
        end
        return hum.Parent == curChar and hrp.Parent == curChar and hum.Health > 0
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
          return hum ~= nil and hrp ~= nil and hum.Parent == c and hrp.Parent == c and hum.Health > 0
        end
        return false
      end
      Atlas.Player.ResetCharacter = function(timeoutSec)
        if not (Atlas.Player.Humanoid and Atlas.Player.Humanoid.Parent) then
          Atlas.Player.SyncCharacter()
        end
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
    pcall(starterGui.SetCore, starterGui, "SendNotification", { Title = "Warning", Text = "Hive Hub is not supported in this build.", Duration = 5 })
    return "__ATLAS_STOP__"
  end
end
