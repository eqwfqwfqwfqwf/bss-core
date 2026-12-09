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
              end
              return
            end
            if p4.name == p2 then
              p1.context[p5] = true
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

      -- Base Obsidian Honey Studio palette (enriched with full helpers in ui/console.lua & ui/library.lua)
      Atlas.UI.Theme = Atlas.UI.Theme or {
        BgBase        = Color3.fromRGB(12, 14, 20),
        BgRail        = Color3.fromRGB(15, 18, 26),
        BgCard        = Color3.fromRGB(19, 22, 32),
        BgSurface     = Color3.fromRGB(26, 31, 46),
        BgHover       = Color3.fromRGB(32, 39, 58),
        BgInput       = Color3.fromRGB(11, 13, 19),
        Border        = Color3.fromRGB(38, 45, 66),
        BorderActive  = Color3.fromRGB(245, 166, 35),
        Accent        = Color3.fromRGB(245, 166, 35),
        AccentSoft    = Color3.fromRGB(255, 184, 77),
        AccentDark    = Color3.fromRGB(186, 122, 22),
        AccentDim     = Color3.fromRGB(48, 36, 18),
        Cyan          = Color3.fromRGB(56, 189, 248),
        Success       = Color3.fromRGB(52, 211, 153),
        SuccessSoft   = Color3.fromRGB(18, 48, 40),
        Danger        = Color3.fromRGB(251, 113, 133),
        DangerSoft    = Color3.fromRGB(54, 22, 30),
        Warning       = Color3.fromRGB(251, 191, 36),
        WarningSoft   = Color3.fromRGB(52, 40, 18),
        InfoSoft      = Color3.fromRGB(18, 38, 56),
        TextPrimary   = Color3.fromRGB(243, 245, 249),
        TextSecondary = Color3.fromRGB(139, 149, 167),
        TextMuted     = Color3.fromRGB(92, 102, 122),
        TextOnAccent  = Color3.fromRGB(14, 16, 22),
      }

      do
        local MAX_TOASTS = 4
        local TOAST_DURATION = 4.2
        local TOAST_WIDTH = 332
        local toastStack = nil
        local activeToasts = {}
        local toastSeq = 0
        local TWEEN_IN = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local TWEEN_OUT = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        local function getToastStack()
          if toastStack and toastStack.Parent == Atlas.UI.ScreenGui then
            return toastStack
          end
          if not (Atlas.UI and Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.Parent) then
            return nil
          end
          local holder = Instance.new("Frame")
          holder.Name = "AtlasToastStack"
          holder.AnchorPoint = Vector2.new(1, 0)
          holder.Position = UDim2.new(1, -16, 0, 16)
          holder.Size = UDim2.fromOffset(TOAST_WIDTH + 8, 420)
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
            return nil
          end
          toastStack = holder
          return holder
        end

        local function pickToastAccent(titleLower, opts)
          local T = Atlas.UI.Theme
          local kind = type(opts) == "table" and opts.Type or (type(opts) == "string" and opts or nil)
          if kind == "danger" or kind == "error" then
            return T.Danger
          elseif kind == "warn" or kind == "warning" then
            return T.Warning
          elseif kind == "success" then
            return T.Success
          elseif kind == "info" or kind == "cyan" then
            return T.Cyan
          end
          if string.find(titleLower, "error", 1, true)
            or string.find(titleLower, "fail", 1, true)
            or string.find(titleLower, "stop", 1, true)
            or string.find(titleLower, "danger", 1, true)
          then
            return T.Danger
          elseif string.find(titleLower, "warn", 1, true) then
            return T.Warning
          elseif string.find(titleLower, "success", 1, true)
            or string.find(titleLower, "loaded", 1, true)
            or string.find(titleLower, "saved", 1, true)
            or string.find(titleLower, "copied", 1, true)
          then
            return T.Success
          end
          return T.Accent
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
            if ts then
              ts:Create(card, TWEEN_OUT, {
                Position = UDim2.fromOffset(36, 0),
                BackgroundTransparency = 1,
              }):Play()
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
          local stack = getToastStack()
          if not stack then
            return
          end

          -- Prune any externally destroyed entries and enforce stack cap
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
          local accentCol = pickToastAccent(string.lower(titleStr), opts)
          local duration = (type(opts) == "table" and tonumber(opts.Duration)) or TOAST_DURATION
          duration = math.clamp(duration, 1.5, 15)

          local bodyLines = math.max(1, (lineCount or 0) + 1)
          if #bodyStr > 44 then
            bodyLines = math.max(bodyLines, math.ceil(#bodyStr / 42))
          end
          local okSz, measured = pcall(function()
            return Atlas.Services.TextService:GetTextSize(bodyStr, 13, (T.Fonts and T.Fonts.Body) or Enum.Font.BuilderSans, Vector2.new(TOAST_WIDTH - 36, 140))
          end)
          local bodyH = (okSz and measured and measured.Y > 0)
            and math.clamp(measured.Y + 6, 20, 124)
            or math.clamp(bodyLines * 18 + 4, 20, 124)
          if bodyStr == "" then
            bodyH = 0
          end
          local cardH = (bodyH > 0) and (40 + bodyH + 10) or 46

          toastSeq = toastSeq + 1
          local wrapper = Instance.new("Frame")
          wrapper.Name = "Toast_" .. tostring(toastSeq)
          wrapper.BackgroundTransparency = 1
          wrapper.BorderSizePixel = 0
          wrapper.LayoutOrder = toastSeq
          wrapper.Size = UDim2.fromOffset(TOAST_WIDTH, cardH)
          wrapper.ZIndex = 201

          local card = Instance.new("Frame")
          card.Name = "Card"
          card.BackgroundColor3 = T.BgCard
          card.BackgroundTransparency = 0.04
          card.BorderSizePixel = 0
          card.ClipsDescendants = true
          local isLiveRoblox = (type(card) == "userdata")
          if isLiveRoblox then
            card.Position = UDim2.fromOffset(32, 0)
          else
            card.Position = UDim2.fromOffset(0, 0)
          end
          card.Size = UDim2.fromOffset(TOAST_WIDTH, cardH)
          card.ZIndex = 202
          card.Parent = wrapper

          local corner = Instance.new("UICorner")
          corner.CornerRadius = UDim.new(0, 10)
          corner.Parent = card

          local stroke = Instance.new("UIStroke")
          stroke.Color = T.Border
          stroke.Thickness = 1
          stroke.Transparency = 0.2
          pcall(function() stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
          pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
          stroke.Parent = card

          local grad = Instance.new("UIGradient")
          grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 28, 42)),
            ColorSequenceKeypoint.new(1, T.BgCard),
          })
          grad.Rotation = 90
          grad.Parent = card

          local strip = Instance.new("Frame")
          strip.Name = "AccentStrip"
          strip.BackgroundColor3 = accentCol
          strip.BorderSizePixel = 0
          strip.Position = UDim2.fromOffset(8, 9)
          strip.Size = UDim2.new(0, 3, 1, -20)
          strip.ZIndex = 203
          strip.Parent = card
          local stripCorner = Instance.new("UICorner")
          stripCorner.CornerRadius = UDim.new(0, 2)
          stripCorner.Parent = strip

          local titleLbl = Instance.new("TextLabel")
          titleLbl.Name = "Title"
          titleLbl.BackgroundTransparency = 1
          if type(T.ApplyFont) == "function" then
            T.ApplyFont(titleLbl, "Heading")
          else
            pcall(function() titleLbl.Font = Enum.Font.BuilderSansBold end)
            pcall(function() titleLbl.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold) end)
          end
          titleLbl.TextColor3 = T.TextPrimary
          titleLbl.TextSize = 14
          titleLbl.TextXAlignment = Enum.TextXAlignment.Left
          titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
          titleLbl.Text = titleStr
          titleLbl.Position = UDim2.fromOffset(19, 10)
          titleLbl.Size = UDim2.new(1, -50, 0, 20)
          titleLbl.ZIndex = 203
          titleLbl.Parent = card

          local closeBtn = Instance.new("TextButton")
          closeBtn.Name = "Dismiss"
          closeBtn.AutoButtonColor = false
          closeBtn.BackgroundTransparency = 1
          closeBtn.BorderSizePixel = 0
          if type(T.ApplyFont) == "function" then
            T.ApplyFont(closeBtn, "Body")
          else
            pcall(function() closeBtn.Font = Enum.Font.BuilderSans end)
          end
          closeBtn.Text = ""
          closeBtn.Position = UDim2.new(1, -28, 0, 8)
          closeBtn.Size = UDim2.fromOffset(22, 22)
          closeBtn.ZIndex = 204
          local closeIco = Instance.new("ImageLabel")
          closeIco.Name = "Icon"
          closeIco.BackgroundTransparency = 1
          closeIco.Image = "rbxassetid://10747384394"
          closeIco.ImageColor3 = T.TextSecondary
          closeIco.AnchorPoint = Vector2.new(0.5, 0.5)
          closeIco.Position = UDim2.fromScale(0.5, 0.5)
          closeIco.Size = UDim2.fromOffset(13, 13)
          closeIco.ZIndex = 205
          closeIco.Parent = closeBtn
          closeBtn.Parent = card

          if bodyH > 0 then
            local bodyLbl = Instance.new("TextLabel")
            bodyLbl.Name = "Body"
            bodyLbl.BackgroundTransparency = 1
            if type(T.ApplyFont) == "function" then
              T.ApplyFont(bodyLbl, "Body")
            else
              pcall(function() bodyLbl.Font = Enum.Font.BuilderSans end)
              pcall(function() bodyLbl.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular) end)
            end
            bodyLbl.TextColor3 = T.TextSecondary
            bodyLbl.TextSize = 13
            bodyLbl.TextWrapped = true
            bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
            bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
            bodyLbl.Text = bodyStr
            bodyLbl.Position = UDim2.fromOffset(19, 34)
            bodyLbl.Size = UDim2.new(1, -32, 0, bodyH)
            bodyLbl.ZIndex = 203
            bodyLbl.Parent = card
          end

          local progress = Instance.new("Frame")
          progress.Name = "TimerBar"
          progress.BackgroundColor3 = accentCol
          progress.BackgroundTransparency = 0.2
          progress.BorderSizePixel = 0
          progress.Position = UDim2.new(0, 10, 1, -3)
          progress.Size = UDim2.new(1, -20, 0, 2)
          progress.ZIndex = 203
          progress.Parent = card

          local entry = { wrapper = wrapper, card = card, dismissed = false }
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
