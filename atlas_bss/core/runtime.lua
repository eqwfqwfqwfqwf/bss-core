-- ============================================================================
-- Atlas BSS :: core/runtime.lua
-- Shared runtime helpers and Atlas context table
-- ============================================================================

local Runtime = {}

function Runtime._toU32(x)
  local r = x % 4294967296
  if r ~= r then return 0 end
  return r - r % 1
end

function Runtime._mul32(a, b)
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
  return { nil, 3, v }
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
  if type(newcclosure) == "function" then
    return newcclosure(fn)
  end
  return fn
end

function Runtime.getUpvalue(fn, idx)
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
  return nil
end

function Runtime.hasGetUpvalue()
  return (type(debug) == "table" and type(debug.getupvalue) == "function")
    or type(getupvalue) == "function"
end

function Runtime.isFunctionHooked(Atlas, fn)
  if type(isfunctionhooked) == "function" then
    local ok, res = pcall(isfunctionhooked, fn)
    if ok then
      return res == true
    end
  end
  return (Atlas and Atlas.State and Atlas.State.Session and Atlas.State.Session[fn] == true) or false
end

function Runtime.hookFunction(orig, rep)
  if type(hookfunction) == "function" then
    return hookfunction(orig, rep)
  end
  return orig
end

function Runtime.hasHookFunction()
  return type(hookfunction) == "function"
end

function Runtime.getConnections(sig)
  if sig == nil or type(getconnections) ~= "function" then
    return {}
  end
  local ok, conns = pcall(getconnections, sig)
  if ok and type(conns) == "table" then
    return conns
  end
  return {}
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
      local okFire = false
      if type(c.Fire) == "function" then
        okFire = pcall(c.Fire, c, ...)
      elseif type(c.Function) == "function" then
        okFire = pcall(c.Function, ...)
      end
      if okFire then
        fired = true
      end
    end
  end
  return fired
end

function Runtime.clickButton(btn, containerToClose, waitSec)
  if btn == nil then
    return false
  end

  local function isClosed()
    if containerToClose == nil then
      return false
    end
    local ok, closed = pcall(function()
      return containerToClose.Parent == nil or containerToClose.Visible == false
    end)
    return ok and closed == true
  end

  local function waitClosed(maxWait)
    if containerToClose == nil then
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

  local function fireOneSignal(sig)
    if sig == nil then
      return false
    end
    local fired = false
    if type(firesignal) == "function" then
      local okF = pcall(firesignal, sig)
      if okF then
        fired = true
        if isClosed() then
          return true
        end
        if containerToClose == nil then
          return true
        end
        if waitClosed(0.05) then
          return true
        end
      end
    end
    local conns = Runtime.getConnections(sig)
    for _, c in ipairs(conns) do
      if type(c) == "table" or type(c) == "userdata" then
        local okAct, connActive = pcall(function()
          return c.Connected
        end)
        if not (okAct and connActive == false) then
          local okFire = false
          if type(c.Fire) == "function" then
            okFire = pcall(c.Fire, c)
            if okFire then
              fired = true
            end
            if isClosed() then
              return true
            end
          end
          if (not okFire or (containerToClose ~= nil and not isClosed())) and type(c.Function) == "function" then
            local okFn = pcall(c.Function)
            if okFn then
              fired = true
            end
            if isClosed() then
              return true
            end
          end
        end
      end
    end
    return fired
  end

  -- Phase 1: Roblox button signals (MouseButton1Click, Activated, TouchTap, Down/Up)
  local clickSig = getSignal("MouseButton1Click")
  if clickSig then
    local f = fireOneSignal(clickSig)
    if isClosed() or (containerToClose == nil and f) then
      return true
    end
  end

  local actSig = getSignal("Activated")
  if actSig then
    local f = fireOneSignal(actSig)
    if isClosed() or (containerToClose == nil and f) then
      return true
    end
  end

  local tapSig = getSignal("TouchTap")
  if tapSig then
    local f = fireOneSignal(tapSig)
    if isClosed() or (containerToClose == nil and f) then
      return true
    end
  end

  local downSig = getSignal("MouseButton1Down")
  local upSig = getSignal("MouseButton1Up")
  if downSig or upSig then
    local f1 = downSig and fireOneSignal(downSig) or false
    local f2 = upSig and fireOneSignal(upSig) or false
    if isClosed() or (containerToClose == nil and (f1 or f2)) then
      return true
    end
  end

  if containerToClose ~= nil and waitClosed(math.min(tonumber(waitSec) or 0.25, 0.15)) then
    return true
  end

  -- Phase 2: Engine-native VirtualInputManager mouse/tap click with GuiInset
  local okVim, vim = pcall(function()
    return game:GetService("VirtualInputManager")
  end)
  local okGuiSvc, guiSvc = pcall(function()
    return game:GetService("GuiService")
  end)
  if okVim and vim and type(vim.SendMouseButtonEvent) == "function" then
    local okPos, pos = pcall(function()
      return btn.AbsolutePosition
    end)
    local okSz, size = pcall(function()
      return btn.AbsoluteSize
    end)
    if okPos and okSz and pos and size and type(pos.X) == "number" and type(pos.Y) == "number" and type(size.X) == "number" and type(size.Y) == "number" and size.X > 0 and size.Y > 0 then
      local insetX, insetY = 0, 0
      if okGuiSvc and guiSvc and type(guiSvc.GetGuiInset) == "function" then
        local okIn, topLeft = pcall(guiSvc.GetGuiInset, guiSvc)
        if okIn and topLeft and type(topLeft.X) == "number" and type(topLeft.Y) == "number" then
          insetX, insetY = topLeft.X, topLeft.Y
        end
      end
      local cx = math.floor(pos.X + size.X * 0.5 + insetX)
      local cy = math.floor(pos.Y + size.Y * 0.5 + insetY)
      pcall(vim.SendMouseButtonEvent, vim, cx, cy, 0, true, game, 1)
      task.wait(0.05)
      pcall(vim.SendMouseButtonEvent, vim, cx, cy, 0, false, game, 1)
      if containerToClose == nil then
        return true
      end
      if waitClosed(0.15) then
        return true
      end
    end
  end

  -- Phase 3: Engine-native GuiService.SelectedObject + Return key
  if okGuiSvc and guiSvc and okVim and vim and type(vim.SendKeyEvent) == "function" and Enum and Enum.KeyCode and Enum.KeyCode.Return then
    local okPrev, prevSel = pcall(function()
      return guiSvc.SelectedObject
    end)
    pcall(function()
      guiSvc.SelectedObject = btn
    end)
    pcall(vim.SendKeyEvent, vim, true, Enum.KeyCode.Return, false, game)
    task.wait(0.05)
    pcall(vim.SendKeyEvent, vim, false, Enum.KeyCode.Return, false, game)
    pcall(function()
      guiSvc.SelectedObject = okPrev and prevSel or nil
    end)
    if containerToClose == nil then
      return true
    end
    if waitClosed(tonumber(waitSec) or 0.2) then
      return true
    end
  end

  return isClosed()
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
