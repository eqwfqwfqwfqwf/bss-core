-- ============================================================================
-- Atlas BSS :: core/runtime.lua
-- Shared runtime helpers and Atlas context table
-- ============================================================================

local Runtime = {}

function Runtime._toU32(x)
  if type(x) ~= "number" then return 0 end
  local r = x % 4294967296
  if r ~= r then return 0 end
  return r - r % 1
end

function Runtime._mul32(a, b)
  if type(a) ~= "number" or type(b) ~= "number" then return 0 end
  local ua, ub = bit32.band(a, 0xFFFFFFFF), bit32.band(b, 0xFFFFFFFF)
  local al, ah = bit32.band(ua, 0xFFFF), bit32.rshift(ua, 16)
  local bl, bh = bit32.band(ub, 0xFFFF), bit32.rshift(ub, 16)
  local p = bit32.band(al * bl + bit32.lshift(bit32.band(al * bh + ah * bl, 0xFFFF), 16), 0xFFFFFFFF)
  local r = p % 4294967296
  if r ~= r then return 0 end
  return r - r % 1
end

function Runtime._openUpv(uv, R, slot)
  local c = uv[slot]
  if not c then
    c = { R, slot }
    uv[slot] = c
  end
  return c
end

function Runtime._closeUpv(uv, R, slot)
  local c = uv[slot]
  if c then
    c[3] = R[slot]
    c[1] = c
    c[2] = 3
    uv[slot] = nil
  end
end

function Runtime._newCell(v)
  local c = { nil, 3, v }
  c[1] = c
  return c
end

function Runtime._prepGenIter(iter, state, ctrl)
  if type(iter) == "table" then
    local mt = getmetatable(iter)
    if type(mt) == "table" and type(mt.__iter) == "function" then
      local i, s, c = mt.__iter(iter)
      return { kind = "gen", iter = i, state = s, ctrl = c }
    end
    return { kind = "gen", iter = next, state = iter, ctrl = nil }
  end
  return { kind = "gen", iter = iter, state = state, ctrl = ctrl }
end

Runtime._D = {}
Runtime._UNDEF_UPV = {}

function Runtime.cloneRef(obj)
  if type(cloneref) == "function" then
    local ok, res = pcall(cloneref, obj)
    if ok and res ~= nil then
      return res
    end
  end
  return obj
end

function Runtime.newCClosure(fn)
  if type(fn) == "function" and type(newcclosure) == "function" then
    local ok, res = pcall(newcclosure, fn)
    if ok and type(res) == "function" then
      return res
    end
  end
  return fn
end

function Runtime.getUpvalue(fn, idx)
  if type(fn) ~= "function" or type(idx) ~= "number" then
    return nil
  end
  if type(debug) == "table" and type(debug.getupvalue) == "function" then
    local ok, res = pcall(debug.getupvalue, fn, idx)
    if ok then
      return res
    end
  end
  if type(getupvalue) == "function" then
    local ok, res = pcall(getupvalue, fn, idx)
    if ok then
      return res
    end
  end
  if type(debug) == "table" and type(debug.getupvalues) == "function" then
    local ok, tbl = pcall(debug.getupvalues, fn)
    if ok and type(tbl) == "table" then
      return tbl[idx]
    end
  end
  if type(getupvalues) == "function" then
    local ok, tbl = pcall(getupvalues, fn)
    if ok and type(tbl) == "table" then
      return tbl[idx]
    end
  end
  return nil
end

function Runtime.hasGetUpvalue()
  return (type(debug) == "table" and (type(debug.getupvalue) == "function" or type(debug.getupvalues) == "function"))
    or type(getupvalue) == "function"
    or type(getupvalues) == "function"
end

function Runtime.isFunctionHooked(Atlas, fn)
  if fn == nil then
    return false
  end
  if type(isfunctionhooked) == "function" then
    local ok, res = pcall(isfunctionhooked, fn)
    if ok then
      return res == true
    end
  end
  return (Atlas and Atlas.State and Atlas.State.Session and Atlas.State.Session[fn] ~= nil) or false
end

function Runtime.hookFunction(orig, rep)
  if type(orig) == "function" and type(rep) == "function" and type(hookfunction) == "function" then
    local ok, res = pcall(hookfunction, orig, rep)
    if ok and type(res) == "function" then
      return res
    end
  end
  return nil
end

function Runtime.restoreFunction(Atlas, fn)
  if type(fn) ~= "function" then
    return false
  end
  local session = Atlas and Atlas.State and Atlas.State.Session
  local restored = false
  if type(restorefunction) == "function" then
    local ok = pcall(restorefunction, fn)
    if ok then
      restored = true
    end
  end
  if not restored and session and type(session[fn]) == "function" and type(hookfunction) == "function" then
    local ok = pcall(hookfunction, fn, session[fn])
    if ok then
      restored = true
    end
  end
  if restored and session then
    session[fn] = nil
  end
  return restored
end

function Runtime.hasHookFunction()
  return type(hookfunction) == "function"
end

function Runtime.getConnections(sig)
  if sig == nil then
    return {}
  end
  local fn = type(getconnections) == "function" and getconnections
    or (type(get_signal_cons) == "function" and get_signal_cons)
    or nil
  if not fn then
    return {}
  end
  local ok, conns = pcall(fn, sig)
  if ok and type(conns) == "table" then
    return conns
  end
  return {}
end

local function safeReadProp(obj, key)
  local ok, val = pcall(function()
    return obj[key]
  end)
  if ok then
    return val
  end
  return nil
end

function Runtime.fireSignal(sig, ...)
  if sig == nil then
    return false
  end
  if type(firesignal) == "function" then
    local ok = pcall(firesignal, sig, ...)
    if ok then
      return true
    end
  end
  local conns = Runtime.getConnections(sig)
  local fired = false
  for _, c in ipairs(conns) do
    if type(c) == "table" or type(c) == "userdata" then
      local connActive = safeReadProp(c, "Connected")
      if connActive ~= false then
        local okFire = false
        local fireMethod = safeReadProp(c, "Fire")
        if type(fireMethod) == "function" then
          okFire = pcall(fireMethod, c, ...)
        else
          local fnProp = safeReadProp(c, "Function")
          if type(fnProp) == "function" then
            okFire = pcall(fnProp, ...)
          end
        end
        if okFire then
          fired = true
        end
      end
    end
  end
  return fired
end

function Runtime.clickButton(btn, containerToClose, waitSec, alsoDoneFn, nonBlocking)
  if btn == nil then
    return false
  end
  local asyncDispatch = (nonBlocking == true) or (type(alsoDoneFn) == "function")

  local hadParent = false
  if containerToClose ~= nil then
    local okP, pVal = pcall(function()
      return containerToClose.Parent
    end)
    hadParent = (okP and pVal ~= nil)
  end

  local function isContainerClosed()
    if containerToClose == nil then
      return false
    end
    local ok, closed = pcall(function()
      if hadParent and containerToClose.Parent == nil then
        return true
      end
      if type(containerToClose.IsA) == "function" and containerToClose:IsA("LayerCollector") then
        return containerToClose.Enabled == false
      end
      return containerToClose.Visible == false
    end)
    return ok and closed == true
  end

  local function isClosed()
    if type(alsoDoneFn) == "function" then
      local okDone, resDone = pcall(alsoDoneFn)
      if okDone and resDone == true then
        return true
      end
    end
    return isContainerClosed()
  end

  if isContainerClosed() then
    return true
  end

  local function waitClosed(maxWait)
    if containerToClose == nil and type(alsoDoneFn) ~= "function" then
      return false
    end
    if isClosed() then
      return true
    end
    local limit = tonumber(maxWait) or 0.2
    local deadline = os.clock() + limit
    while os.clock() < deadline do
      task.wait(0.05)
      if isClosed() then
        return true
      end
    end
    return isClosed()
  end

  local function getSignal(name)
    local okS, sig = pcall(function()
      return btn[name]
    end)
    if not okS or sig == nil then
      return nil
    end
    if type(typeof) == "function" then
      local okT, t = pcall(typeof, sig)
      if okT and t == "RBXScriptSignal" then
        return sig
      end
    end
    if type(sig) == "table" and rawget(sig, "_props") == nil and rawget(sig, "_children") == nil and type(sig.Connect) == "function" then
      return sig
    end
    return nil
  end

  local hasConnIntrospect = (type(getconnections) == "function" or type(get_signal_cons) == "function")
  local sawAnyActiveConn = false

  local function collectActiveConns(sig)
    if not hasConnIntrospect or sig == nil then
      return nil
    end
    local conns = Runtime.getConnections(sig)
    local active = {}
    for _, c in ipairs(conns) do
      if type(c) == "table" or type(c) == "userdata" then
        local connActive = safeReadProp(c, "Connected")
        if connActive ~= false then
          table.insert(active, c)
        end
      end
    end
    if #active > 0 then
      sawAnyActiveConn = true
    end
    return active
  end

  local isBlindClick = (containerToClose == nil and type(alsoDoneFn) ~= "function")

  local function fireOneSignal(sig, requireActiveConns)
    if sig == nil then
      return false
    end
    local activeConns = collectActiveConns(sig)
    if requireActiveConns and activeConns ~= nil and #activeConns == 0 then
      return false
    end
    local fired = false
    if type(firesignal) == "function" and (not isBlindClick or not (activeConns and #activeConns > 0)) then
      local okF
      if asyncDispatch and type(task) == "table" and type(task.spawn) == "function" then
        okF = pcall(task.spawn, pcall, firesignal, sig)
      else
        okF = pcall(firesignal, sig)
      end
      if okF then
        fired = true
        if isClosed() then
          return true
        end
        if isBlindClick then
          return true
        end
        if waitClosed(math.min(tonumber(waitSec) or 0.25, 0.15)) then
          return true
        end
        -- Container remained open after firesignal (e.g. stubbed mobile firesignal): fall through to activeConns
      end
    end
    if activeConns then
      for _, c in ipairs(activeConns) do
        local okFire = false
        local fireMethod = safeReadProp(c, "Fire")
        if type(fireMethod) == "function" then
          if asyncDispatch and type(task) == "table" and type(task.spawn) == "function" then
            okFire = pcall(task.spawn, pcall, fireMethod, c)
          else
            okFire = pcall(fireMethod, c)
          end
          if okFire then
            fired = true
          end
          if isClosed() or (not isBlindClick and waitClosed(0.08)) then
            return true
          end
        end
        if not okFire or (not isBlindClick and not isClosed()) then
          local fnProp = safeReadProp(c, "Function")
          if type(fnProp) == "function" then
            local okFn
            if asyncDispatch and type(task) == "table" and type(task.spawn) == "function" then
              okFn = pcall(task.spawn, pcall, fnProp)
            else
              okFn = pcall(fnProp)
            end
            if okFn then
              fired = true
            end
            if isClosed() or (not isBlindClick and waitClosed(0.08)) then
              return true
            end
          end
        end
      end
    end
    if fired and not isBlindClick then
      waitClosed(math.min(tonumber(waitSec) or 0.25, 0.15))
    end
    return fired
  end

  -- Phase 1: Roblox button signals (MouseButton1Click, Activated, TouchTap, Down/Up)
  local clickSig = getSignal("MouseButton1Click")
  local actSig = getSignal("Activated")
  local tapSig = getSignal("TouchTap")
  local downSig = getSignal("MouseButton1Down")
  local upSig = getSignal("MouseButton1Up")

  local function runSignalPass(requireActive)
    local anyFired = false
    if clickSig then
      local f = fireOneSignal(clickSig, requireActive)
      if f then anyFired = true end
      if isClosed() or (isBlindClick and f) then
        return true
      end
    end
    if actSig then
      local f = fireOneSignal(actSig, requireActive)
      if f then anyFired = true end
      if isClosed() or (isBlindClick and f) then
        return true
      end
    end
    if tapSig then
      local f = fireOneSignal(tapSig, requireActive)
      if f then anyFired = true end
      if isClosed() or (isBlindClick and f) then
        return true
      end
    end
    if downSig or upSig then
      local f1 = downSig and fireOneSignal(downSig, requireActive) or false
      local f2 = upSig and fireOneSignal(upSig, requireActive) or false
      if f1 or f2 then anyFired = true end
      if isClosed() or (isBlindClick and (f1 or f2)) then
        return true
      end
    end
    return anyFired
  end

  if hasConnIntrospect then
    if runSignalPass(true) then
      if isClosed() or isBlindClick then
        return true
      end
    end
    if not sawAnyActiveConn and type(firesignal) == "function" then
      if runSignalPass(false) then
        if isClosed() or isBlindClick then
          return true
        end
      end
    end
  else
    if runSignalPass(false) then
      if isClosed() or isBlindClick then
        return true
      end
    end
  end

  if not isBlindClick and waitClosed(math.min(tonumber(waitSec) or 0.25, 0.15)) then
    return true
  end

  -- Phase 2: Engine-native VirtualInputManager mouse/tap click with GuiInset
  local okVim, vim = pcall(function()
    return game:GetService("VirtualInputManager")
  end)
  local okGuiSvc, guiSvc = pcall(function()
    return game:GetService("GuiService")
  end)
  local sendMouseBtn = (okVim and vim) and safeReadProp(vim, "SendMouseButtonEvent") or nil
  if type(sendMouseBtn) == "function" then
    local pos = safeReadProp(btn, "AbsolutePosition")
    local size = safeReadProp(btn, "AbsoluteSize")
    if pos and size and type(pos.X) == "number" and type(pos.Y) == "number" and type(size.X) == "number" and type(size.Y) == "number" and size.X > 0 and size.Y > 0 then
      -- In Roblox, GuiBase2d.AbsolutePosition is always offset by -GuiInset even when
      -- ScreenGui.IgnoreGuiInset == true or ScreenInsets == Enum.ScreenInsets.None,
      -- so VIM screen coordinates must always add GuiService:GetGuiInset().
      local insetX, insetY = 0, 0
      local getInset = (okGuiSvc and guiSvc) and safeReadProp(guiSvc, "GetGuiInset") or nil
      if type(getInset) == "function" then
        local okIn, topLeft = pcall(getInset, guiSvc)
        if okIn and topLeft and type(topLeft.X) == "number" and type(topLeft.Y) == "number" then
          insetX, insetY = topLeft.X, topLeft.Y
        end
      end
      local cx = math.floor(pos.X + size.X * 0.5 + insetX)
      local cy = math.floor(pos.Y + size.Y * 0.5 + insetY)
      local sendMouseMove = safeReadProp(vim, "SendMouseMoveEvent")
      if type(sendMouseMove) == "function" then
        pcall(sendMouseMove, vim, cx, cy, game)
      end
      pcall(sendMouseBtn, vim, cx, cy, 0, true, game, 0)
      task.wait(0.05)
      pcall(sendMouseBtn, vim, cx, cy, 0, false, game, 0)
      if isBlindClick then
        return true
      end
      if waitClosed(0.15) then
        return true
      end
      -- Mobile touchscreen fallback: SendTouchEvent Begin(0) -> End(2)
      local sendTouch = safeReadProp(vim, "SendTouchEvent")
      if type(sendTouch) == "function" then
        pcall(sendTouch, vim, 1, 0, cx, cy)
        task.wait(0.05)
        pcall(sendTouch, vim, 1, 2, cx, cy)
        if waitClosed(0.15) then
          return true
        end
      end
    end
  end

  -- Phase 3: Engine-native GuiService.SelectedObject + Return key
  local sendKeyEvt = (okVim and vim) and safeReadProp(vim, "SendKeyEvent") or nil
  if okGuiSvc and guiSvc and type(sendKeyEvt) == "function" and Enum and Enum.KeyCode and Enum.KeyCode.Return then
    local okPrev, prevSel = pcall(function()
      return guiSvc.SelectedObject
    end)
    pcall(function()
      guiSvc.SelectedObject = btn
    end)
    pcall(sendKeyEvt, vim, true, Enum.KeyCode.Return, false, game)
    task.wait(0.05)
    pcall(sendKeyEvt, vim, false, Enum.KeyCode.Return, false, game)
    pcall(function()
      guiSvc.SelectedObject = okPrev and prevSel or nil
    end)
    if isBlindClick then
      return true
    end
    if waitClosed(tonumber(waitSec) or 0.2) then
      return true
    end
  end

  return isClosed()
end

-- Execute game-side BindableFunction/callback at LocalScript identity (2) inside a timeout-guarded
-- coroutine so game modules (e.g. RewardsSidePopUp via QuestListener) never hit identity-8 require errors.
function Runtime.invokeAsClient(fn, ...)
  if type(fn) ~= "function" then
    return false, "not a function"
  end
  local getIdFn = (type(getthreadidentity) == "function" and getthreadidentity)
    or (type(getidentity) == "function" and getidentity)
    or (type(syn) == "table" and type(syn.get_thread_identity) == "function" and syn.get_thread_identity)
    or nil
  local setIdFn = (type(setthreadidentity) == "function" and setthreadidentity)
    or (type(setidentity) == "function" and setidentity)
    or (type(syn) == "table" and type(syn.set_thread_identity) == "function" and syn.set_thread_identity)
    or nil
  local callArgs = table.pack(...)
  local done = false
  local okRes, valRes = false, nil
  local function runner()
    local prevId = nil
    if setIdFn then
      if getIdFn then
        local okId, curId = pcall(getIdFn)
        if okId and type(curId) == "number" then
          prevId = curId
        end
      end
      if prevId == nil or prevId ~= 2 then
        pcall(setIdFn, 2)
      end
    end
    okRes, valRes = pcall(fn, table.unpack(callArgs, 1, callArgs.n))
    if setIdFn and prevId ~= nil and prevId ~= 2 then
      pcall(setIdFn, prevId)
    end
    done = true
  end
  if type(task) == "table" and type(task.spawn) == "function" then
    local co = task.spawn(runner)
    local deadline = ((type(os) == "table" and type(os.clock) == "function") and os.clock() or 0) + 4.0
    while not done do
      if type(co) == "thread" and coroutine.status(co) == "dead" then
        break
      end
      if type(os) == "table" and type(os.clock) == "function" and os.clock() >= deadline then
        if type(co) == "thread" and type(task.cancel) == "function" then
          pcall(task.cancel, co)
        end
        break
      end
      if type(task.wait) == "function" then
        task.wait(0.03)
      else
        break
      end
    end
  else
    runner()
  end
  return okRes, valRes
end

local function createAtlasContext()
  return {
    Runtime = Runtime,
    Services = {},
    Player = {},
    Modules = {},
    GameModules = {},
    Data = {},
    State = {},
    Config = {},
    Movement = {},
    Utils = {},
    Features = {},
    Webhooks = {},
    Net = {},
    UI = {},
    _R = {},
    _uv = {},
  }
end

return {
  Runtime = Runtime,
  createContext = createAtlasContext,
}
