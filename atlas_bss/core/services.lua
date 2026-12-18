-- ============================================================================
-- Atlas BSS :: core/services.lua
-- PlaceId verification, LoadingScreen wait, Roblox Services, TaskManager, ScreenGui & Toast Notifications
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime

  local coreGui, now, starterGui, loadingScreenGui
  _R[177] = 153244236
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
    local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 10)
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
        local hasChar = Atlas.Player.LocalPlayer.Character ~= nil
        if sgReady and (sgReady:FindFirstChild("MeterHUD") or sgReady:FindFirstChild("NPC") or hasChar or #sgReady:GetChildren() > 0) then
          break
        end
        if (os.clock() - loadStart) >= 5 then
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
                if Atlas.State then
                  Atlas.State._lastCancelReason = tostring(p2 or "unknown")
                end
              end
              return
            end
            if p4.name == p2 then
              p1.context[p5] = true
              if Atlas.State then
                Atlas.State._lastCancelReason = tostring(p2 or "unknown")
              end
            end
          end
          return
        end,
      }
      do
        local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 8)
        local sg = pg and (pg:FindFirstChild("ScreenGui") or pg:WaitForChild("ScreenGui", 5))
        local needWait = sg ~= nil and (#sg:GetChildren() < 3)
        local mgLayer = sg and (sg:FindFirstChild("MinigameLayer") or (needWait and sg:WaitForChild("MinigameLayer", 1.5)) or nil)
        local npcDlg = sg and (sg:FindFirstChild("NPC") or (needWait and sg:WaitForChild("NPC", 1.5)) or nil)
        Atlas.State.GuiRefs = { MinigameLayer = mgLayer, Dialog = npcDlg }
        if sg and (not mgLayer or not npcDlg) then
          local childConn = nil
          local okConn, connRes = pcall(function()
            return sg.ChildAdded:Connect(function(ch)
              local refs = Atlas.State and Atlas.State.GuiRefs
              if not refs or not ch then
                if childConn then pcall(childConn.Disconnect, childConn); childConn = nil end
                return
              end
              if ch.Name == "MinigameLayer" and not refs.MinigameLayer then
                refs.MinigameLayer = ch
              elseif ch.Name == "NPC" and not refs.Dialog then
                refs.Dialog = ch
              end
              if refs.MinigameLayer and refs.Dialog and childConn then
                local c = childConn
                childConn = nil
                pcall(c.Disconnect, c)
                if Atlas.ConnectionManager and Atlas.ConnectionManager.list and Atlas.ConnectionManager.list.guirefs_lazy == c then
                  Atlas.ConnectionManager.list.guirefs_lazy = nil
                end
              end
            end)
          end)
          if okConn and connRes then
            childConn = connRes
            if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
              Atlas.ConnectionManager:Add("guirefs_lazy", childConn)
            else
              Atlas.State._pendingGuiRefsConn = childConn
            end
          end
        end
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
      Atlas.UI.MainFrame = nil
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
      Atlas.Net.MainSocket = nil
      Atlas.Net.DashboardSocket = nil
      if _G.atlas then
        local oldGui = _G.atlas
        pcall(function() oldGui:Destroy() end)
        now = os.clock()
        while _G.atlas == oldGui and os.clock() - now < 1.5 do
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
        Atlas.UI.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
      end)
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
      do
        local earlyGui = Atlas.UI.ScreenGui
        local okEarly, earlyConn = pcall(function()
          return earlyGui.Destroying:Connect(function()
            if Atlas.State and Atlas.State._fullUnloadRan then
              return
            end
            if Atlas.Telemetry and type(Atlas.Telemetry.Shutdown) == "function" then
              pcall(Atlas.Telemetry.Shutdown)
            end
            if Atlas.State then
              Atlas.State.IsRunning = nil
              Atlas.State.SyncCounter = nil
            end
            if Atlas.TaskManager and Atlas.TaskManager.context then
              Atlas.TaskManager.context.cancelled = true
              Atlas.TaskManager.context.cancelled2 = true
            end
            if Atlas.ConnectionManager and Atlas.ConnectionManager.Clear then
              pcall(Atlas.ConnectionManager.Clear, Atlas.ConnectionManager)
            end
            if Atlas.ThreadManager and Atlas.ThreadManager.Clear then
              pcall(Atlas.ThreadManager.Clear, Atlas.ThreadManager)
            end
            if Atlas.State and type(Atlas.State.Session) == "table" and Atlas.Runtime and Atlas.Runtime.restoreFunction then
              local toRestore = {}
              for fn in pairs(Atlas.State.Session) do
                if type(fn) == "function" then
                  table.insert(toRestore, fn)
                end
              end
              for _, fn in ipairs(toRestore) do
                pcall(Atlas.Runtime.restoreFunction, Atlas, fn)
              end
            end
            if _G.atlas == earlyGui then
              _G.atlas = nil
            end
          end)
        end)
        if okEarly and earlyConn and Atlas.State then
          Atlas.State._earlyUnloadConn = earlyConn
        end
      end
      Atlas.UI.Controls = {}
      Atlas.UI.Console = {}
      Atlas.UI.Templates = {}
      Atlas.UI.ActiveBeeSelect = nil

      -- Base Honey Carbon Atlas Deck v5 fallback palette (full reactive system loads in ui/theme.lua)
      Atlas.UI.Theme = Atlas.UI.Theme or {
        BgBase        = Color3.fromRGB(13, 14, 18),
        BgRail        = Color3.fromRGB(19, 21, 28),
        BgCard        = Color3.fromRGB(25, 28, 37),
        BgSubCard     = Color3.fromRGB(32, 36, 48),
        BgSurface     = Color3.fromRGB(40, 45, 60),
        BgHover       = Color3.fromRGB(50, 57, 76),
        BgInput       = Color3.fromRGB(17, 19, 25),
        Border        = Color3.fromRGB(55, 62, 84),
        BorderSubtle  = Color3.fromRGB(39, 44, 60),
        BorderActive  = Color3.fromRGB(245, 158, 11),
        Accent        = Color3.fromRGB(245, 158, 11),
        Accent2       = Color3.fromRGB(251, 191, 36),
        AccentSoft    = Color3.fromRGB(253, 211, 77),
        AccentDark    = Color3.fromRGB(180, 83, 9),
        AccentDim     = Color3.fromRGB(54, 39, 15),
        Cyan          = Color3.fromRGB(56, 189, 248),
        Success       = Color3.fromRGB(34, 197, 94),
        SuccessSoft   = Color3.fromRGB(15, 46, 28),
        Danger        = Color3.fromRGB(244, 63, 94),
        DangerSoft    = Color3.fromRGB(60, 19, 29),
        Warning       = Color3.fromRGB(251, 191, 36),
        WarningSoft   = Color3.fromRGB(56, 42, 16),
        InfoSoft      = Color3.fromRGB(16, 42, 64),
        TextPrimary   = Color3.fromRGB(248, 250, 252),
        TextSecondary = Color3.fromRGB(203, 213, 225),
        TextMuted     = Color3.fromRGB(148, 163, 184),
        TextOnAccent  = Color3.fromRGB(20, 15, 5),
      }

      do
        local MAX_TOASTS = 4
        local TOAST_DURATION = 4.2
        local TOAST_MAX_WIDTH = 336
        local toastStack = nil
        local activeToasts = {}
        local toastSeq = 0
        local TWEEN_IN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local TWEEN_OUT = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        local function getToastWidth()
          local vpW = 1280
          pcall(function()
            local sg = Atlas.UI and Atlas.UI.ScreenGui
            if sg and sg.AbsoluteSize and sg.AbsoluteSize.X > 0 then
              vpW = sg.AbsoluteSize.X
            elseif workspace and workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X > 0 then
              vpW = workspace.CurrentCamera.ViewportSize.X
            end
          end)
          return math.clamp(math.floor(vpW - 24), 240, TOAST_MAX_WIDTH)
        end

        local function getToastSafeTop()
          local T = Atlas.UI and Atlas.UI.Theme
          if T and type(T.GetSafeTopInset) == "function" then
            local ok, v = pcall(T.GetSafeTopInset)
            if ok and type(v) == "number" and v > 0 then
              return v + 10
            end
          end
          return 14
        end

        local function getToastStack()
          local tw = getToastWidth()
          local safeTop = getToastSafeTop()
          if toastStack and toastStack.Parent == Atlas.UI.ScreenGui then
            toastStack.Position = UDim2.new(1, -14, 0, safeTop)
            toastStack.Size = UDim2.fromOffset(tw + 8, 420)
            return toastStack, tw
          end
          if not (Atlas.UI and Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.Parent) then
            return nil, tw
          end
          local holder = Instance.new("Frame")
          holder.Name = "AtlasToastStack"
          holder.AnchorPoint = Vector2.new(1, 0)
          holder.Position = UDim2.new(1, -14, 0, safeTop)
          holder.Size = UDim2.fromOffset(tw + 8, 420)
          holder.BackgroundTransparency = 1
          holder.BorderSizePixel = 0
          holder.ZIndex = 200
          local lay = Instance.new("UIListLayout")
          lay.SortOrder = Enum.SortOrder.LayoutOrder
          lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
          lay.VerticalAlignment = Enum.VerticalAlignment.Top
          lay.Padding = UDim.new(0, 8)
          lay.Parent = holder
          local okP = pcall(function()
            holder.Parent = Atlas.UI.ScreenGui
          end)
          if not okP then
            pcall(function() holder:Destroy() end)
            return nil, tw
          end
          toastStack = holder
          return holder, tw
        end

        local function pickToastStyle(titleLower, opts)
          local T = Atlas.UI.Theme
          local kind = type(opts) == "table" and opts.Type or (type(opts) == "string" and opts or nil)
          if kind == "danger" or kind == "error" then
            return T.Danger, T.DangerSoft, "rbxassetid://10747383819"
          elseif kind == "warn" or kind == "warning" then
            return T.Warning, T.WarningSoft, "rbxassetid://10709753149"
          elseif kind == "success" then
            return T.Success, T.SuccessSoft, "rbxassetid://10709790387"
          elseif kind == "info" or kind == "cyan" then
            return T.Cyan, T.InfoSoft, "rbxassetid://10723415903"
          end
          if string.find(titleLower, "error", 1, true)
            or string.find(titleLower, "fail", 1, true)
            or string.find(titleLower, "stop", 1, true)
            or string.find(titleLower, "danger", 1, true)
          then
            return T.Danger, T.DangerSoft, "rbxassetid://10747383819"
          elseif string.find(titleLower, "warn", 1, true) then
            return T.Warning, T.WarningSoft, "rbxassetid://10709753149"
          elseif string.find(titleLower, "success", 1, true)
            or string.find(titleLower, "loaded", 1, true)
            or string.find(titleLower, "saved", 1, true)
            or string.find(titleLower, "copied", 1, true)
            or string.find(titleLower, "applied", 1, true)
          then
            return T.Success, T.SuccessSoft, "rbxassetid://10709790387"
          end
          return T.Accent, T.AccentDim, "rbxassetid://10709775704"
        end

        local function removeToastEntry(entry, immediate)
          if not entry or entry.dismissed then
            return
          end
          entry.dismissed = true
          for idx = #activeToasts, 1, -1 do
            if activeToasts[idx] == entry then
              table.remove(activeToasts, idx)
              break
            end
          end
          local wrap = entry.wrapper
          local card = entry.card
          if not wrap then
            return
          end
          if immediate or not card or not card.Parent then
            pcall(function() wrap:Destroy() end)
            return
          end
          pcall(function()
            local ts = Atlas.Services and Atlas.Services.TweenService
            if ts and type(card) == "userdata" then
              ts:Create(wrap, TWEEN_OUT, { Size = UDim2.fromOffset(wrap.Size.X.Offset, 0) }):Play()
              ts:Create(card, TWEEN_OUT, {
                Position = UDim2.fromOffset(36, 0),
                BackgroundTransparency = 1,
              }):Play()
              for _, desc in ipairs(card:GetDescendants()) do
                local cn = desc.ClassName
                if cn == "TextLabel" or cn == "TextButton" then
                  ts:Create(desc, TWEEN_OUT, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
                elseif cn == "ImageLabel" then
                  ts:Create(desc, TWEEN_OUT, { ImageTransparency = 1 }):Play()
                elseif cn == "UIStroke" then
                  ts:Create(desc, TWEEN_OUT, { Transparency = 1 }):Play()
                elseif cn == "Frame" then
                  ts:Create(desc, TWEEN_OUT, { BackgroundTransparency = 1 }):Play()
                end
              end
            end
          end)
          task.delay(0.22, function()
            if wrap and wrap.Parent then
              pcall(function() wrap:Destroy() end)
            end
          end)
        end

        Atlas.UI.Notify = function(p1, p2, opts)
          local titleStr = tostring(p1 or "Notification")
          local bodyStr = tostring(p2 or "")
          local flatBody, lineCount = string.gsub(bodyStr, "\n", " ")
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.log then
            pcall(Atlas.UI.Console.log, titleStr .. ":", flatBody)
          end
          local stack, toastW = getToastStack()
          if not stack then
            return
          end

          for idx = #activeToasts, 1, -1 do
            local e = activeToasts[idx]
            if not e or not e.wrapper or not e.wrapper.Parent then
              table.remove(activeToasts, idx)
            end
          end
          while #activeToasts >= MAX_TOASTS do
            removeToastEntry(activeToasts[1], true)
          end

          local T = Atlas.UI.Theme
          local accentCol, badgeBg, iconUrl = pickToastStyle(string.lower(titleStr), opts)
          local duration = (type(opts) == "table" and tonumber(opts.Duration)) or TOAST_DURATION
          duration = math.clamp(duration, 1.5, 15)

          local textAreaW = math.max(150, toastW - 62)
          local bodyLines = math.max(1, (lineCount or 0) + 1)
          if #bodyStr > 38 then
            bodyLines = math.max(bodyLines, math.ceil(#bodyStr / 36))
          end
          local okSz, measured = pcall(function()
            return Atlas.Services.TextService:GetTextSize(bodyStr, 13, (T.Fonts and T.Fonts.Body) or Enum.Font.BuilderSans, Vector2.new(textAreaW, 140))
          end)
          local bodyH = (okSz and measured and measured.Y > 0)
            and math.clamp(measured.Y + 6, 20, 124)
            or math.clamp(bodyLines * 18 + 4, 20, 124)
          if bodyStr == "" then
            bodyH = 0
          end
          local cardH = (bodyH > 0) and (40 + bodyH + 12) or 48

          toastSeq = toastSeq + 1
          local wrapper = Instance.new("Frame")
          wrapper.Name = "Toast_" .. tostring(toastSeq)
          wrapper.BackgroundTransparency = 1
          wrapper.BorderSizePixel = 0
          wrapper.ClipsDescendants = false
          wrapper.LayoutOrder = toastSeq
          wrapper.Size = UDim2.fromOffset(toastW, cardH)
          wrapper.ZIndex = 201

          local tShadow = Instance.new("Frame")
          tShadow.Name = "ToastShadow"
          tShadow.BackgroundColor3 = Color3.fromRGB(2, 4, 9)
          tShadow.BackgroundTransparency = 0.56
          tShadow.BorderSizePixel = 0
          tShadow.Position = UDim2.fromOffset(-3, 2)
          tShadow.Size = UDim2.new(1, 6, 1, 4)
          tShadow.ZIndex = 201
          local tsCorner = Instance.new("UICorner")
          tsCorner.CornerRadius = UDim.new(0, 13)
          tsCorner.Parent = tShadow
          tShadow.Parent = wrapper

          local card = Instance.new("Frame")
          card.Name = "Card"
          card.BackgroundColor3 = T.BgCard or T.BgBase
          card.BackgroundTransparency = 0.02
          card.BorderSizePixel = 0
          card.ClipsDescendants = true
          local isLiveRoblox = (type(card) == "userdata")
          if isLiveRoblox then
            card.Position = UDim2.fromOffset(32, 0)
          else
            card.Position = UDim2.fromOffset(0, 0)
          end
          card.Size = UDim2.fromOffset(toastW, cardH)
          card.ZIndex = 202
          card.Parent = wrapper

          local corner = Instance.new("UICorner")
          corner.CornerRadius = UDim.new(0, 11)
          corner.Parent = card

          local stroke = Instance.new("UIStroke")
          stroke.Color = Color3.new(1, 1, 1)
          stroke.Thickness = 1
          stroke.Transparency = 0.22
          pcall(function() stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
          pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
          stroke.Parent = card
          local rimGrad = nil
          pcall(function()
            rimGrad = Instance.new("UIGradient")
            rimGrad.Color = ColorSequence.new({
              ColorSequenceKeypoint.new(0, accentCol),
              ColorSequenceKeypoint.new(0.45, T.Border),
              ColorSequenceKeypoint.new(1, T.Border),
            })
            rimGrad.Rotation = 135
            rimGrad.Parent = stroke
          end)

          -- Subtle neutral multiplicative top sheen
          local grad = Instance.new("UIGradient")
          grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(234, 234, 234)),
          })
          grad.Rotation = 90
          grad.Parent = card

          local strip = Instance.new("Frame")
          strip.Name = "AccentStrip"
          strip.BackgroundColor3 = accentCol
          strip.BorderSizePixel = 0
          strip.Position = UDim2.fromOffset(7, 10)
          strip.Size = UDim2.new(0, 3, 1, -22)
          strip.ZIndex = 203
          strip.Parent = card
          local stripCorner = Instance.new("UICorner")
          stripCorner.CornerRadius = UDim.new(0, 2)
          stripCorner.Parent = strip

          local iconTile = Instance.new("Frame")
          iconTile.Name = "IconTile"
          iconTile.BackgroundColor3 = badgeBg or T.BgSurface
          iconTile.BorderSizePixel = 0
          iconTile.Position = UDim2.fromOffset(17, 11)
          iconTile.Size = UDim2.fromOffset(24, 24)
          iconTile.ZIndex = 203
          iconTile.Parent = card
          local itCorner = Instance.new("UICorner")
          itCorner.CornerRadius = UDim.new(0, 7)
          itCorner.Parent = iconTile
          local itStroke = Instance.new("UIStroke")
          itStroke.Color = accentCol
          itStroke.Thickness = 1
          itStroke.Transparency = 0.55
          pcall(function() itStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
          pcall(function() itStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
          itStroke.Parent = iconTile
          local itImg = Instance.new("ImageLabel")
          itImg.Name = "Icon"
          itImg.BackgroundTransparency = 1
          itImg.Image = iconUrl
          itImg.ImageColor3 = accentCol
          itImg.AnchorPoint = Vector2.new(0.5, 0.5)
          itImg.Position = UDim2.fromScale(0.5, 0.5)
          itImg.Size = UDim2.fromOffset(13, 13)
          itImg.ZIndex = 204
          itImg.Parent = iconTile

          local titleLbl = Instance.new("TextLabel")
          titleLbl.Name = "Title"
          titleLbl.BackgroundTransparency = 1
          if type(T.ApplyFont) == "function" then
            T.ApplyFont(titleLbl, "Title")
          else
            pcall(function() titleLbl.Font = Enum.Font.BuilderSansExtraBold end)
            pcall(function()
              if type(Font) == "table" or type(Font) == "userdata" then
                titleLbl.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
              end
            end)
          end
          titleLbl.TextColor3 = T.TextPrimary
          titleLbl.TextSize = 14
          titleLbl.TextXAlignment = Enum.TextXAlignment.Left
          titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
          titleLbl.Text = titleStr
          titleLbl.Position = UDim2.fromOffset(48, 12)
          titleLbl.Size = UDim2.new(1, -80, 0, 20)
          titleLbl.ZIndex = 203
          titleLbl.Parent = card

          local closeHit = (Atlas._R and Atlas._R[82] == true) and 30 or 36
          local closeBtn = Instance.new("TextButton")
          closeBtn.Name = "Dismiss"
          closeBtn.AutoButtonColor = false
          closeBtn.BackgroundColor3 = T.BgHover
          closeBtn.BackgroundTransparency = 1
          closeBtn.BorderSizePixel = 0
          if type(T.ApplyFont) == "function" then
            T.ApplyFont(closeBtn, "Body")
          else
            pcall(function() closeBtn.Font = Enum.Font.BuilderSans end)
          end
          closeBtn.Text = ""
          closeBtn.Position = UDim2.new(1, -(closeHit + 6), 0, math.max(4, math.floor(22 - closeHit * 0.5)))
          closeBtn.Size = UDim2.fromOffset(closeHit, closeHit)
          closeBtn.ZIndex = 204
          local cbCorner = Instance.new("UICorner")
          cbCorner.CornerRadius = UDim.new(0, 7)
          cbCorner.Parent = closeBtn
          local closeIco = Instance.new("ImageLabel")
          closeIco.Name = "Icon"
          closeIco.BackgroundTransparency = 1
          closeIco.Image = "rbxassetid://10747384394"
          closeIco.ImageColor3 = T.TextSecondary
          closeIco.AnchorPoint = Vector2.new(0.5, 0.5)
          closeIco.Position = UDim2.fromScale(0.5, 0.5)
          closeIco.Size = UDim2.fromOffset(12, 12)
          closeIco.ZIndex = 205
          closeIco.Parent = closeBtn
          closeBtn.Parent = card

          local entry = {
            wrapper = wrapper,
            card = card,
            rimGrad = rimGrad,
            strip = strip,
            iconTile = iconTile,
            itStroke = itStroke,
            itImg = itImg,
            progress = nil,
            isAccentKind = (accentCol == T.Accent),
            dismissed = false,
          }
          pcall(function()
            closeBtn.MouseEnter:Connect(function()
              if entry.dismissed then return end
              closeBtn.BackgroundTransparency = 0.35
              closeIco.ImageColor3 = T.TextPrimary
            end)
            closeBtn.MouseLeave:Connect(function()
              if entry.dismissed then return end
              closeBtn.BackgroundTransparency = 1
              closeIco.ImageColor3 = T.TextSecondary
            end)
          end)

          if bodyH > 0 then
            local bodyLbl = Instance.new("TextLabel")
            bodyLbl.Name = "Body"
            bodyLbl.BackgroundTransparency = 1
            if type(T.ApplyFont) == "function" then
              T.ApplyFont(bodyLbl, "Body")
            else
              pcall(function() bodyLbl.Font = Enum.Font.BuilderSansBold end)
              pcall(function()
                if type(Font) == "table" or type(Font) == "userdata" then
                  bodyLbl.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
                end
              end)
            end
            bodyLbl.TextColor3 = T.TextSecondary
            bodyLbl.TextSize = 13
            bodyLbl.TextWrapped = true
            bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
            bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
            bodyLbl.AutomaticSize = Enum.AutomaticSize.Y
            bodyLbl.Text = bodyStr
            bodyLbl.Position = UDim2.fromOffset(48, 35)
            bodyLbl.Size = UDim2.new(1, -60, 0, bodyH)
            bodyLbl.ZIndex = 203
            bodyLbl.Parent = card
            -- Auto-expand card height on live Roblox when wider FontFace (e.g. Montserrat) wraps an extra line
            pcall(function()
              if type(bodyLbl.GetPropertyChangedSignal) == "function" then
                bodyLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                  if entry.dismissed then return end
                  local bh = bodyLbl.AbsoluteSize and bodyLbl.AbsoluteSize.Y or 0
                  if bh > bodyH then
                    local nh = math.min(180, math.ceil(40 + bh + 12))
                    card.Size = UDim2.fromOffset(toastW, nh)
                    wrapper.Size = UDim2.fromOffset(toastW, nh)
                  end
                end)
              end
            end)
          end

          local progress = Instance.new("Frame")
          progress.Name = "TimerBar"
          progress.BackgroundColor3 = accentCol
          progress.BackgroundTransparency = 0.15
          progress.BorderSizePixel = 0
          progress.Position = UDim2.new(0, 10, 1, -3)
          progress.Size = UDim2.new(1, -20, 0, 2)
          progress.ZIndex = 203
          progress.Parent = card
          local pbCorner = Instance.new("UICorner")
          pbCorner.CornerRadius = UDim.new(0, 1)
          pbCorner.Parent = progress

          entry.progress = progress
          closeBtn.MouseButton1Click:Connect(function()
            removeToastEntry(entry, false)
          end)

          local okParent = pcall(function()
            wrapper.Parent = stack
          end)
          if not okParent then
            pcall(function() wrapper:Destroy() end)
            return
          end
          table.insert(activeToasts, entry)

          if isLiveRoblox then
            pcall(function()
              local ts = Atlas.Services and Atlas.Services.TweenService
              if ts then
                ts:Create(card, TWEEN_IN, { Position = UDim2.fromOffset(0, 0) }):Play()
                ts:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
              end
            end)
          end

          task.delay(duration, function()
            removeToastEntry(entry, false)
          end)
        end

        Atlas.UI._refreshVisibleToasts = function()
          local T = Atlas.UI and Atlas.UI.Theme
          if not T then return end
          for _, e in ipairs(activeToasts) do
            if e and not e.dismissed and e.card and e.card.Parent then
              pcall(function()
                e.card.BackgroundColor3 = T.BgCard
                if e.isAccentKind then
                  if e.strip then e.strip.BackgroundColor3 = T.Accent end
                  if e.iconTile then e.iconTile.BackgroundColor3 = T.AccentDim end
                  if e.itStroke then e.itStroke.Color = T.Accent end
                  if e.itImg then e.itImg.ImageColor3 = T.Accent end
                  if e.progress then e.progress.BackgroundColor3 = T.Accent end
                  if e.rimGrad then
                    e.rimGrad.Color = ColorSequence.new({
                      ColorSequenceKeypoint.new(0, T.Accent),
                      ColorSequenceKeypoint.new(0.45, T.Border),
                      ColorSequenceKeypoint.new(1, T.Border),
                    })
                  end
                elseif e.rimGrad and e.strip then
                  e.rimGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, e.strip.BackgroundColor3),
                    ColorSequenceKeypoint.new(0.45, T.Border),
                    ColorSequenceKeypoint.new(1, T.Border),
                  })
                end
              end)
            end
          end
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
        Atlas.Player.SyncCharacter()
        local oldChar = Atlas.Player.Character
        local dur = timeoutSec or 15
        if Atlas.State then
          Atlas.State._intentionalReset = os.clock() + dur + 3
        end
        if Atlas.Player.Humanoid and Atlas.Player.Humanoid.Parent and Atlas.Player.Humanoid.Health > 0 then
          pcall(function() Atlas.Player.Humanoid.Health = 0 end)
        end
        local ok = Atlas.Player.WaitForAliveCharacter(dur, oldChar)
        if ok then
          task.wait(0.5)
        end
        if Atlas.State then
          Atlas.State._intentionalReset = nil
        end
        return ok
      end
      local initChar = Atlas.Player.LocalPlayer.Character
      if initChar then
        Atlas.Player.Character = initChar
        Atlas.Player.SyncCharacter(initChar)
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
