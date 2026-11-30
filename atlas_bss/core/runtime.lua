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
