-- ============================================================================
-- BSS Standalone Beequip RemoteSpy & Live Metrics Collector (Mobile-Safe)
-- ============================================================================
-- Works standalone OR alongside the main BSS script.
-- Safe on Android/mobile executors (pcall guards on all executor APIs).

if type(_G.__BSS_METRICS_SPY_CLEANUP) == "function" then
  pcall(_G.__BSS_METRICS_SPY_CLEANUP)
end

local typeOf = typeof or type

local function safeService(name)
  local ok, svc = pcall(function() return game:GetService(name) end)
  return ok and svc or nil
end

local Players = safeService("Players")
local ReplicatedStorage = safeService("ReplicatedStorage")
local UserInputService = safeService("UserInputService")
local CoreGui = safeService("CoreGui")
local HttpService = safeService("HttpService")
local RunService = safeService("RunService")
local LocalPlayer = Players and Players.LocalPlayer

local spyActive = true
local connections = {}
local screenGui = nil
local statusLbl = nil
local copyBtn = nil
local diffBtn = nil
local viewModal = nil
local viewBox = nil
local dumpCache = ""
local spyEntries = {}
local MAX_SPY_ENTRIES = 40
local hookMode = "none"
local autoHits = 0
local saveGen = 0
local inHook = false

local function pickFn(...)
  for idx = 1, select("#", ...) do
    local candidate = select(idx, ...)
    if type(candidate) == "function" then
      return candidate
    end
  end
  return nil
end

local function getExecApis()
  local dbg = type(debug) == "table" and debug or nil
  return {
    getconstants = pickFn(getconstants, dbg and dbg.getconstants),
    getprotos = pickFn(getprotos, dbg and dbg.getprotos),
    getupvalues = pickFn(getupvalues, dbg and dbg.getupvalues),
    getupvalue = pickFn(getupvalue, dbg and dbg.getupvalue),
    getscriptbytecode = pickFn(getscriptbytecode, dumpstring),
    getscriptclosure = pickFn(getscriptclosure),
    iscclosure = pickFn(iscclosure),
    getfenv = pickFn(getfenv),
    getgc = pickFn(getgc),
    decompile = pickFn(decompile),
  }
end

local WATCH_EXACT = {
  ItemPackageEvent = true,
  BlenderCommand = true,
  HiveCommand = true,
  PlanterModelCollect = true,
  PlayerActivesCommand = true,
  ToyEvent = true,
}

local function shouldCaptureRemoteName(name)
  if type(name) ~= "string" then return false end
  if string.find(string.lower(name), "beequip", 1, true) then
    return true
  end
  return WATCH_EXACT[name] == true
end

local function clampStr(s, maxLen)
  s = tostring(s)
  if #s > maxLen then
    return string.sub(s, 1, maxLen) .. "...(" .. #s .. "ch)"
  end
  return s
end

local function fmtNum(n)
  if type(n) ~= "number" then return tostring(n) end
  if n ~= n then return "nan" end
  if n == math.huge then return "inf" end
  if n == -math.huge then return "-inf" end
  if math.floor(n) == n then return tostring(n) end
  return string.format("%.2f", n)
end

local function isVector3Like(v)
  local t = typeOf(v)
  if t == "Vector3" then return true end
  if type(v) == "table" and getmetatable(v) ~= nil and rawget(v, "_children") == nil then
    return type(v.X) == "number" and type(v.Y) == "number" and type(v.Z) == "number" and rawget(v, "LookVector") == nil
  end
  return false
end

local function isCFrameLike(v)
  local t = typeOf(v)
  if t == "CFrame" then return true end
  if type(v) == "table" and getmetatable(v) ~= nil and rawget(v, "LookVector") ~= nil and rawget(v, "Position") ~= nil then
    return true
  end
  return false
end

local function isInstanceLike(v)
  local t = typeOf(v)
  if t == "Instance" then return true end
  if type(v) == "table" and rawget(v, "_children") ~= nil and rawget(v, "_props") ~= nil then
    return true
  end
  return false
end

local function serialize(val, depth, maxDepth, seen)
  depth = depth or 0
  maxDepth = maxDepth or 5
  seen = seen or {}

  if val == nil then return "nil" end
  local vt = type(val)
  if vt == "boolean" then return val and "true" or "false" end
  if vt == "number" then return fmtNum(val) end
  if vt == "string" then
    return string.format("%q", clampStr(val, 160))
  end
  if vt == "function" then
    if type(debug) == "table" and type(debug.info) == "function" then
      local ok, s, l, n = pcall(debug.info, val, "sln")
      if ok and s then
        return string.format("<fn %s:%s (%s)>", tostring(s), tostring(l), tostring(n or "?"))
      end
    end
    return "<fn>"
  end
  if isVector3Like(val) then
    return string.format("V3(%s,%s,%s)", fmtNum(val.X), fmtNum(val.Y), fmtNum(val.Z))
  end
  if isCFrameLike(val) then
    local p = val.Position
    return string.format("CF(%s,%s,%s)", fmtNum(p.X), fmtNum(p.Y), fmtNum(p.Z))
  end
  if isInstanceLike(val) then
    local okC, cls = pcall(function() return val.ClassName end)
    local okN, fn = pcall(function() return val:GetFullName() end)
    return string.format("<%s:%s>", tostring(okC and cls or "Inst"), clampStr(okN and fn or tostring(val), 120))
  end
  if vt ~= "table" then
    return "<" .. tostring(typeOf(val)) .. ":" .. clampStr(tostring(val), 64) .. ">"
  end
  if seen[val] then
    return "<cycle>"
  end
  if depth >= maxDepth then
    return "{...maxDepth}"
  end

  seen[val] = true
  local keys = {}
  local count = 0
  for k in pairs(val) do
    count += 1
    if count <= 60 then
      table.insert(keys, k)
    end
  end
  table.sort(keys, function(a, b)
    local ta, tb = type(a), type(b)
    if ta == tb and (ta == "number" or ta == "string") then
      return a < b
    end
    return tostring(a) < tostring(b)
  end)

  local pad = string.rep("  ", depth)
  local innerPad = string.rep("  ", depth + 1)
  local parts = {}
  local limit = math.min(#keys, 60)
  for idx = 1, limit do
    local k = keys[idx]
    local keyStr = (type(k) == "string" and string.match(k, "^[%a_][%w_]*$")) and k or ("[" .. serialize(k, depth + 1, maxDepth, seen) .. "]")
    table.insert(parts, innerPad .. keyStr .. " = " .. serialize(val[k], depth + 1, maxDepth, seen))
  end
  if count > limit then
    table.insert(parts, innerPad .. string.format("-- ... +%d more keys", count - limit))
  end
  seen[val] = nil

  if #parts == 0 then
    return "{}"
  end
  return "{\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "}"
end

local function flatSerialize(val)
  local s = serialize(val, 0, 4, {})
  s = string.gsub(s, "%s*\n%s*", " ")
  return s
end

local function getStatsSafe()
  local atlas = type(_G) == "table" and _G.__ATLAS
  if type(atlas) == "table" and type(atlas.ClientStatCache) == "function" and atlas.GameModules and atlas.GameModules.ClientStatCache and atlas.GameModules.ClientStatCache.Get then
    local okA, stA = pcall(atlas.ClientStatCache, atlas.GameModules.ClientStatCache.Get)
    if okA and type(stA) == "table" then
      return stA, nil
    end
  end
  if not ReplicatedStorage then return nil, "ReplicatedStorage missing" end
  if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
    local okId, curId = pcall(getthreadidentity)
    if okId and type(curId) == "number" and curId < 7 then
      pcall(setthreadidentity, 8)
    end
  end
  local okMod, csc = pcall(function() return require(ReplicatedStorage:FindFirstChild("ClientStatCache") or ReplicatedStorage.ClientStatCache) end)
  if not okMod or not csc then
    return nil, "ClientStatCache require failed: " .. tostring(csc)
  end
  local okGet, stats = pcall(function()
    if type(csc.Get) == "function" then
      local r = csc.Get()
      if type(r) ~= "table" then
        r = csc:Get()
      end
      return r
    elseif type(csc) == "function" then
      return csc()
    end
    return nil
  end)
  if not okGet or type(stats) ~= "table" then
    return nil, "ClientStatCache.Get() failed: " .. tostring(stats)
  end
  return stats, nil
end

local function extractBeequipHoneycomb(stats)
  local found = {}
  local samples = {}
  local sampleCount = 0
  if type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
    return found, samples
  end
  for colKey, colTbl in pairs(stats.Honeycomb) do
    if type(colTbl) == "table" then
      for rowKey, cell in pairs(colTbl) do
        if type(cell) == "table" then
          local cellKey = tostring(colKey) .. "." .. tostring(rowKey)
          if sampleCount < 3 then
            sampleCount += 1
            samples[cellKey] = cell
          end
          local hasBq = false
          for fk, fv in pairs(cell) do
            local low = string.lower(tostring(fk))
            if string.find(low, "beequip", 1, true) or string.find(low, "equip", 1, true) or string.find(low, "bq", 1, true) then
              hasBq = true
              break
            elseif type(fv) == "table" and fk ~= "Traits" and fk ~= "Mutations" and (fv.T ~= nil or fv.Q ~= nil or fv.IDs ~= nil) then
              hasBq = true
              break
            end
          end
          if hasBq then
            found[cellKey] = cell
          end
        end
      end
    end
  end
  return found, samples
end

local function cloneShallowSnapVal(v, depth)
  depth = depth or 0
  if type(v) ~= "table" or depth >= 4 then
    return tostring(v)
  end
  local out = {}
  local cnt = 0
  for k, sub in pairs(v) do
    cnt += 1
    if cnt > 80 then break end
    out[tostring(k)] = cloneShallowSnapVal(sub, depth + 1)
  end
  return out
end

local function takeBeequipSnapshot()
  local stats, err = getStatsSafe()
  if not stats then
    return { _error = err }
  end
  local snap = {
    Equipped = {},
    Storage = {},
    Case = {},
    Inbox = {},
    HoneycombBQ = {},
  }
  if type(stats.Beequips) == "table" then
    for _, sec in ipairs({ "Equipped", "Storage", "Case", "Inbox" }) do
      local tbl = stats.Beequips[sec]
      if type(tbl) == "table" then
        for k, v in pairs(tbl) do
          snap[sec][tostring(k)] = flatSerialize(v)
        end
      end
    end
  end
  local hcFound = extractBeequipHoneycomb(stats)
  for k, cell in pairs(hcFound) do
    snap.HoneycombBQ[k] = flatSerialize(cell)
  end
  return snap
end

local function computeSnapshotDiff(beforeS, afterS)
  if not beforeS then return { "(no before snapshot)" } end
  if not afterS then return { "(no after snapshot)" } end
  if beforeS._error or afterS._error then
    return { "Error reading stats: before=" .. tostring(beforeS._error) .. " after=" .. tostring(afterS._error) }
  end
  local diffs = {}
  for _, sec in ipairs({ "Equipped", "Storage", "Case", "Inbox", "HoneycombBQ" }) do
    local bTbl = beforeS[sec] or {}
    local aTbl = afterS[sec] or {}
    local seenK = {}
    for k, av in pairs(aTbl) do
      seenK[k] = true
      local bv = bTbl[k]
      if bv == nil then
        table.insert(diffs, string.format("+ %s[%s] = %s", sec, k, av))
      elseif bv ~= av then
        table.insert(diffs, string.format("~ %s[%s]:\n    OLD: %s\n    NEW: %s", sec, k, bv, av))
      end
    end
    for k, bv in pairs(bTbl) do
      if not seenK[k] then
        table.insert(diffs, string.format("- %s[%s] (was %s)", sec, k, bv))
      end
    end
  end
  return diffs
end

local beforeSnap = takeBeequipSnapshot()
local afterSnap = nil

local function buildEnvSection()
  local lines = { "=== [ENV] ===" }
  local execName, execVer = "unknown", "?"
  if type(identifyexecutor) == "function" then
    local okE, n, v = pcall(identifyexecutor)
    if okE then
      execName = tostring(n or "unknown")
      execVer = tostring(v or "?")
    end
  end
  table.insert(lines, "executor = " .. execName .. " (" .. execVer .. ")")

  local touch = UserInputService and UserInputService.TouchEnabled
  local kbd = UserInputService and UserInputService.KeyboardEnabled
  local mouse = UserInputService and UserInputService.MouseEnabled
  local cam = workspace and workspace.CurrentCamera
  local vp = cam and cam.ViewportSize
  table.insert(lines, string.format("platform = Touch=%s Keyboard=%s Mouse=%s Viewport=%s",
    tostring(touch), tostring(kbd), tostring(mouse), vp and (fmtNum(vp.X) .. "x" .. fmtNum(vp.Y)) or "?"))

  local caps = {}
  local dbg = type(debug) == "table" and debug or nil
  local capChecks = {
    { "hookmetamethod", hookmetamethod },
    { "getnamecallmethod", getnamecallmethod },
    { "newcclosure", newcclosure },
    { "hookfunction", hookfunction },
    { "debug.getupvalue", dbg and dbg.getupvalue or nil },
    { "getupvalue", getupvalue },
    { "getupvalues", getupvalues },
    { "debug.getupvalues", dbg and dbg.getupvalues or nil },
    { "getconstants", getconstants },
    { "debug.getconstants", dbg and dbg.getconstants or nil },
    { "getprotos", getprotos },
    { "debug.getprotos", dbg and dbg.getprotos or nil },
    { "getgc", getgc },
    { "iscclosure", iscclosure },
    { "getscriptbytecode", getscriptbytecode },
    { "getscriptclosure", getscriptclosure },
    { "getfenv", getfenv },
    { "firesignal", firesignal },
    { "fireclickdetector", fireclickdetector },
    { "getconnections", getconnections },
    { "setclipboard", setclipboard },
    { "writefile", writefile },
    { "decompile", decompile },
  }
  for _, c in ipairs(capChecks) do
    table.insert(caps, c[1] .. "=" .. tostring(type(c[2]) == "function"))
  end
  table.insert(lines, "caps = " .. table.concat(caps, ", "))
  table.insert(lines, "spyHookMode = " .. hookMode)
  table.insert(lines, string.format("game = PlaceId=%s JobId=%s UserId=%s",
    tostring(game.PlaceId), tostring(game.JobId), tostring(LocalPlayer and LocalPlayer.UserId)))

  local char = LocalPlayer and LocalPlayer.Character
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local sp = LocalPlayer and LocalPlayer:FindFirstChild("SpawnPos")
  local spVal = sp and sp.Value
  table.insert(lines, "HRP.Position = " .. (hrp and serialize(hrp.Position) or "nil"))
  table.insert(lines, "SpawnPos = " .. (spVal and serialize(spVal) or "nil"))

  local cs = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
  if cs then
    local parts = {}
    for _, sn in ipairs({ "Honey", "Pollen", "Capacity", "Tickets" }) do
      local obj = cs:FindFirstChild(sn)
      table.insert(parts, sn .. "=" .. tostring(obj and obj.Value or "nil"))
    end
    table.insert(lines, "CoreStats = " .. table.concat(parts, " "))
  end
  return table.concat(lines, "\n")
end

local function buildProtocolAutoSection()
  autoHits = 0
  local apis = getExecApis()
  local lines = { "=== [BEEQUIP_PROTOCOL_AUTO] ===" }

  local candList = {}
  local candSeen = {}
  local requireSafeSet = {}

  local function getNameSafe(inst)
    local ok, full = pcall(function() return inst:GetFullName() end)
    return ok and tostring(full) or tostring(inst)
  end

  local function isScriptObj(inst)
    if not isInstanceLike(inst) then return false end
    local ok, res = pcall(function()
      return inst:IsA("ModuleScript") or inst:IsA("LocalScript")
    end)
    if ok and res then return true end
    local okC, cls = pcall(function() return inst.ClassName end)
    return okC and (cls == "ModuleScript" or cls == "LocalScript")
  end

  local function isModuleObj(inst)
    if not isInstanceLike(inst) then return false end
    local ok, res = pcall(function() return inst:IsA("ModuleScript") end)
    if ok then return res == true end
    local okC, cls = pcall(function() return inst.ClassName end)
    return okC and cls == "ModuleScript"
  end

  local function isStaticDataScript(inst)
    local nm = getNameSafe(inst)
    local okN, rawName = pcall(function() return inst.Name end)
    local shortName = okN and tostring(rawName) or ""
    return string.find(nm, "BeequipTypes", 1, true) ~= nil
      or string.find(nm, "BeequipTypeDefs", 1, true) ~= nil
      or string.find(shortName, "BeequipTypes", 1, true) ~= nil
      or string.find(shortName, "BeequipTypeDefs", 1, true) ~= nil
  end

  local function addCandidateScript(inst, markRequireSafe)
    if not isScriptObj(inst) or isStaticDataScript(inst) then return false end
    if markRequireSafe and isModuleObj(inst) then
      requireSafeSet[inst] = true
    end
    if candSeen[inst] then return false end
    candSeen[inst] = true
    table.insert(candList, inst)
    return true
  end

  local function nameMatchesHints(str, hints)
    if type(str) ~= "string" then return false end
    local low = string.lower(str)
    for _, h in ipairs(hints) do
      if string.find(low, h, 1, true) then
        return true
      end
    end
    return false
  end

  local function getDescendantsSafe(container)
    if not container then return {} end
    local ok, descs = pcall(function() return container:GetDescendants() end)
    if ok and type(descs) == "table" then
      return descs
    end
    local out = {}
    local function walk(node)
      local okCh, chs = pcall(function() return node:GetChildren() end)
      if okCh and type(chs) == "table" then
        for _, ch in ipairs(chs) do
          table.insert(out, ch)
          walk(ch)
        end
      end
    end
    walk(container)
    return out
  end

  local function collectFiltered(container, hints, checkParent, markRequireSafe)
    if not container then return end
    for _, desc in ipairs(getDescendantsSafe(container)) do
      if isScriptObj(desc) then
        if not hints then
          addCandidateScript(desc, markRequireSafe)
        else
          local okN, nm = pcall(function() return desc.Name end)
          local okP, pnm = pcall(function() return desc.Parent and desc.Parent.Name end)
          if (okN and nameMatchesHints(nm, hints)) or (checkParent and okP and nameMatchesHints(pnm, hints)) then
            addCandidateScript(desc, markRequireSafe)
          end
        end
      end
    end
  end

  -- Layer A: Priority BSS controller scripts FIRST, then container discovery
  local bqFolder = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Beequips")
  local rsGui = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Gui")
  local bqMenus = rsGui and rsGui:FindFirstChild("BeequipMenus")
  local rsEvents = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Events")
  local rsAct = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Activatables")

  local function findChildSafe(parent, name)
    if not parent then return nil end
    local ok, ch = pcall(function() return parent:FindFirstChild(name) end)
    return ok and ch or nil
  end

  addCandidateScript(findChildSafe(ReplicatedStorage, "HoneycombTools"), true)
  addCandidateScript(findChildSafe(ReplicatedStorage, "HoneycombFileTools"), true)
  addCandidateScript(findChildSafe(bqMenus, "BeequipInspector"), true)
  addCandidateScript(findChildSafe(rsGui, "BQInspector"), true)
  addCandidateScript(findChildSafe(bqMenus, "BeequipRow"), true)
  addCandidateScript(findChildSafe(bqMenus, "BeequipRowSet"), true)
  addCandidateScript(findChildSafe(bqMenus, "BeequipMenuManager"), true)
  addCandidateScript(bqMenus, true)
  addCandidateScript(findChildSafe(bqFolder, "BeequipHiveView"), true)
  addCandidateScript(bqFolder, true)
  addCandidateScript(findChildSafe(bqFolder, "BeequipCaseEntry"), true)
  addCandidateScript(findChildSafe(bqFolder, "BeequipFile"), true)
  addCandidateScript(rsEvents, true)
  addCandidateScript(findChildSafe(rsAct, "Hives"), false)

  collectFiltered(bqMenus, nil, false, true)
  collectFiltered(bqFolder, nil, false, true)
  collectFiltered(rsGui, { "beequip", "bq", "hive", "tile", "equip", "case", "storage", "wax" }, false, false)

  if ReplicatedStorage then
    local okCh, rsCh = pcall(function() return ReplicatedStorage:GetChildren() end)
    if okCh and type(rsCh) == "table" then
      for _, ch in ipairs(rsCh) do
        if isScriptObj(ch) and nameMatchesHints(ch.Name, { "beequip", "bq", "hive", "honeycomb", "wax" }) then
          addCandidateScript(ch, false)
        end
      end
    end
    for _, subName in ipairs({ "Activatables", "ClientEvents", "ShopTools" }) do
      collectFiltered(ReplicatedStorage:FindFirstChild(subName), { "beequip", "bq", "hive" }, true, false)
    end
  end
  if LocalPlayer then
    collectFiltered(LocalPlayer:FindFirstChild("PlayerScripts"), { "beequip", "bq", "hive", "case", "storage" }, true, false)
    collectFiltered(LocalPlayer:FindFirstChild("PlayerGui"), { "beequip", "bq", "hive", "case", "storage" }, true, false)
  end

  -- Layer B: Safe module exports + Closure/Proto/GC constant introspection
  local seedFuncs = {}
  local exportLines = {}
  for _, inst in ipairs(candList) do
    local full = getNameSafe(inst)
    if requireSafeSet[inst] then
      local okReq, mod = pcall(require, inst)
      if okReq and type(mod) == "table" then
        local expKeys = {}
        for k, v in pairs(mod) do
          table.insert(expKeys, { k = tostring(k), t = typeOf(v), val = v })
        end
        table.sort(expKeys, function(a, b) return a.k < b.k end)
        local keyLabels = {}
        for idx, item in ipairs(expKeys) do
          if idx <= 60 then
            table.insert(keyLabels, item.k .. "(" .. item.t .. ")")
          end
          if type(item.val) == "function" then
            table.insert(seedFuncs, { fn = item.val, tag = full .. "." .. item.k })
          elseif type(item.val) == "table" then
            for k2, v2 in pairs(item.val) do
              if type(v2) == "function" then
                table.insert(seedFuncs, { fn = v2, tag = full .. "." .. item.k .. "." .. tostring(k2) })
              end
            end
          end
        end
        if #expKeys > 60 then
          table.insert(keyLabels, string.format("...+%d more", #expKeys - 60))
        end
        table.insert(exportLines, string.format("  %s -> {%s}", full, table.concat(keyLabels, ", ")))
      elseif okReq and type(mod) == "function" then
        table.insert(exportLines, string.format("  %s -> <function>", full))
        table.insert(seedFuncs, { fn = mod, tag = full })
      else
        table.insert(exportLines, string.format("  %s -> require failed/other (%s)", full, clampStr(tostring(mod), 80)))
      end
    elseif apis.getscriptclosure then
      local okSC, scFn = pcall(apis.getscriptclosure, inst)
      if okSC and type(scFn) == "function" then
        table.insert(seedFuncs, { fn = scFn, tag = full .. ":closure" })
      end
    end
  end

  local netHitLines = {}
  local helperHitLines = {}
  local netHitsCount = 0
  local helperHitsCount = 0
  local MAX_NET_HITS = 100
  local MAX_HELPER_HITS = 20
  local visitedFns = {}

  local function isLuaClosure(fn)
    if type(fn) ~= "function" then return false end
    if apis.iscclosure then
      local okC, isC = pcall(apis.iscclosure, fn)
      if okC and isC then return false end
    end
    if type(debug) == "table" and type(debug.info) == "function" then
      local okS, s = pcall(debug.info, fn, "s")
      if okS and s == "[C]" then return false end
    end
    return true
  end

  local function summarizeUpvalues(fn)
    local items = {}
    if apis.getupvalues then
      local okU, uvs = pcall(apis.getupvalues, fn)
      if okU and type(uvs) == "table" then
        local keys = {}
        for k in pairs(uvs) do table.insert(keys, k) end
        table.sort(keys, function(a, b)
          if type(a) == "number" and type(b) == "number" then return a < b end
          return tostring(a) < tostring(b)
        end)
        for idx = 1, math.min(#keys, 12) do
          local k = keys[idx]
          local v = uvs[k]
          local desc
          if isInstanceLike(v) then
            desc = serialize(v)
          elseif type(v) == "table" then
            local tk = {}
            local c = 0
            for subk in pairs(v) do
              c += 1
              if c <= 6 then table.insert(tk, tostring(subk)) end
            end
            table.sort(tk)
            desc = "table(" .. table.concat(tk, ",") .. (c > 6 and ",..." or "") .. ")"
          elseif type(v) == "string" then
            desc = string.format("%q", clampStr(v, 48))
          else
            desc = clampStr(tostring(v), 48)
          end
          table.insert(items, tostring(k) .. "=" .. desc)
        end
      end
    elseif apis.getupvalue then
      for i = 1, 12 do
        local okU, v = pcall(apis.getupvalue, fn, i)
        if not okU then break end
        if v ~= nil then
          table.insert(items, tostring(i) .. "=" .. (isInstanceLike(v) and serialize(v) or clampStr(tostring(v), 48)))
        end
      end
    end
    return #items > 0 and table.concat(items, "; ") or "none"
  end

  local ACTION_TOKENS = {
    Equip = true, Unequip = true, Discard = true, Move = true, Swap = true,
    Case = true, Storage = true, Hive = true, HiveCell = true, Cell = true,
    Apply = true, Wax = true, BeequipID = true, IDs = true, Slot = true,
    EquipBeequip = true, UnequipBeequip = true, MoveToCase = true, MoveToStorage = true,
    Organize = true, BeequipCommand = true,
  }

  local function classifyConstants(consts, srcOrTag)
    local hasBeequipEvent = false
    local hasFireOrInvoke = false
    local hasClientCall = false
    local hasAnyBeequipStr = false
    local hasActionOrField = false
    local ordered = {}

    local idxKeys = {}
    for k in pairs(consts) do table.insert(idxKeys, k) end
    table.sort(idxKeys, function(a, b)
      if type(a) == "number" and type(b) == "number" then return a < b end
      return tostring(a) < tostring(b)
    end)

    for i = 1, math.min(#idxKeys, 120) do
      local k = idxKeys[i]
      local v = consts[k]
      if type(v) == "string" then
        if string.find(v, "BeequipEvent", 1, true) or string.find(v, "BeequipCommand", 1, true) then
          hasBeequipEvent = true
        end
        if v == "FireServer" or v == "InvokeServer" or string.find(v, "FireServer", 1, true) or string.find(v, "InvokeServer", 1, true) then
          hasFireOrInvoke = true
        end
        if v == "ClientCall" or string.find(v, "ClientCall", 1, true) then
          hasClientCall = true
        end
        local low = string.lower(v)
        if string.find(low, "beequip", 1, true) then
          hasAnyBeequipStr = true
        end
        if ACTION_TOKENS[v] then
          hasActionOrField = true
        else
          for tok in pairs(ACTION_TOKENS) do
            if #tok >= 4 and string.find(v, tok, 1, true) then
              hasActionOrField = true
              break
            end
          end
        end
      end
      if #ordered < 60 then
        local valStr = (type(v) == "string") and string.format("%q", clampStr(v, 80)) or clampStr(tostring(v), 48)
        table.insert(ordered, "[" .. tostring(k) .. "]=" .. valStr)
      end
    end

    if #idxKeys > 60 then
      table.insert(ordered, string.format("...+%d more", #idxKeys - 60))
    end

    local hasNetworkCall = hasFireOrInvoke or hasClientCall
    local scopeLow = string.lower(tostring(srcOrTag or ""))
    local inBqScope = string.find(scopeLow, "beequip", 1, true) ~= nil or string.find(scopeLow, "bq", 1, true) ~= nil
    local inNetScope = inBqScope or string.find(scopeLow, "events", 1, true) ~= nil

    local tier = 0
    if hasBeequipEvent or (hasNetworkCall and (hasAnyBeequipStr or inNetScope)) then
      tier = 1
    elseif inBqScope and hasActionOrField then
      tier = 2
    end
    return tier, ordered, hasNetworkCall
  end

  local function hasBeequipUpvalue(fn)
    local function isBqVal(v)
      if type(v) == "string" then
        return string.find(string.lower(v), "beequip", 1, true) ~= nil
      elseif isInstanceLike(v) then
        local okN, nm = pcall(function() return v.Name end)
        return okN and type(nm) == "string" and string.find(string.lower(nm), "beequip", 1, true) ~= nil
      end
      return false
    end
    if apis.getupvalues then
      local okU, uvs = pcall(apis.getupvalues, fn)
      if okU and type(uvs) == "table" then
        for _, v in pairs(uvs) do
          if isBqVal(v) then return true end
        end
      end
    elseif apis.getupvalue then
      for i = 1, 12 do
        local okU, v = pcall(apis.getupvalue, fn, i)
        if not okU then break end
        if isBqVal(v) then return true end
      end
    end
    return false
  end

  local function inspectClosure(fn, tag, depth, recurseProtos)
    if netHitsCount >= MAX_NET_HITS then return end
    if visitedFns[fn] or not isLuaClosure(fn) then return end
    visitedFns[fn] = true

    local srcStr, lineStr, nameStr = "?", "?", "?"
    if type(debug) == "table" and type(debug.info) == "function" then
      local okI, s, l, n = pcall(debug.info, fn, "sln")
      if okI and s then
        srcStr = tostring(s)
        lineStr = tostring(l or "?")
        nameStr = tostring(n or "?")
      end
    end
    local envScript = nil
    if apis.getfenv then
      local okE, env = pcall(apis.getfenv, fn)
      if okE and type(env) == "table" and isInstanceLike(env.script) then
        envScript = env.script
      end
    end
    local envScriptName = envScript and getNameSafe(envScript) or ""
    local scopeHint = tostring(tag) .. " " .. srcStr .. " " .. envScriptName
    local scopeLow = string.lower(scopeHint)
    local inBeequipScope = string.find(scopeLow, "beequip", 1, true) ~= nil or string.find(scopeLow, "bq", 1, true) ~= nil

    local matchedTier = 0
    if apis.getconstants then
      local okC, consts = pcall(apis.getconstants, fn)
      if okC and type(consts) == "table" then
        local ordered, hasNetworkCall
        matchedTier, ordered, hasNetworkCall = classifyConstants(consts, scopeHint)
        if matchedTier == 0 and hasNetworkCall and hasBeequipUpvalue(fn) then
          matchedTier = 1
        end
        if matchedTier == 1 and netHitsCount < MAX_NET_HITS then
          netHitsCount += 1
          autoHits += 1
          if envScript then
            addCandidateScript(envScript, false)
          end
          table.insert(netHitLines, string.format("  [NET #%02d] tag=%s src=%s:%s fn=%s script=%s",
            netHitsCount, tostring(tag), srcStr, lineStr, nameStr, envScriptName ~= "" and envScriptName or "-"))
          table.insert(netHitLines, "    consts: " .. (#ordered > 0 and table.concat(ordered, ", ") or "(empty)"))
          table.insert(netHitLines, "    upvalues: " .. summarizeUpvalues(fn))
        elseif matchedTier == 2 and helperHitsCount < MAX_HELPER_HITS then
          helperHitsCount += 1
          autoHits += 1
          if envScript then
            addCandidateScript(envScript, false)
          end
          table.insert(helperHitLines, string.format("  [HELPER #%02d] tag=%s src=%s:%s fn=%s script=%s",
            helperHitsCount, tostring(tag), srcStr, lineStr, nameStr, envScriptName ~= "" and envScriptName or "-"))
          table.insert(helperHitLines, "    consts: " .. (#ordered > 0 and table.concat(ordered, ", ") or "(empty)"))
          table.insert(helperHitLines, "    upvalues: " .. summarizeUpvalues(fn))
        end
      end
    end

    if (recurseProtos or matchedTier > 0 or inBeequipScope) and depth < 4 and apis.getprotos then
      local okP, protos = pcall(apis.getprotos, fn)
      if okP and type(protos) == "table" then
        for idx, p in ipairs(protos) do
          if netHitsCount >= MAX_NET_HITS then break end
          inspectClosure(p, tostring(tag) .. ">p" .. tostring(idx), depth + 1, true)
        end
      end
    end
  end

  if apis.getconstants then
    for _, item in ipairs(seedFuncs) do
      if netHitsCount >= MAX_NET_HITS then break end
      inspectClosure(item.fn, item.tag, 0, true)
    end
    if apis.getgc then
      local okG, gcList = pcall(apis.getgc)
      if okG and type(gcList) == "table" then
        local t0 = os.clock()
        local checked = 0
        for _, obj in ipairs(gcList) do
          if netHitsCount >= MAX_NET_HITS or checked >= 15000 then break end
          if (checked % 500 == 0) and (os.clock() - t0 > 2.5) then break end
          if type(obj) == "function" then
            checked += 1
            inspectClosure(obj, "gc", 0, false)
          end
        end
      end
    end
  end

  local protoHitLines = {}
  for _, hl in ipairs(netHitLines) do table.insert(protoHitLines, hl) end
  for _, hl in ipairs(helperHitLines) do table.insert(protoHitLines, hl) end
  local protoHitsCount = netHitsCount + helperHitsCount

  -- Layer C: Two-pass noise-free context decompile scan
  local decLines = {}
  local decWindowsCount = 0
  if apis.decompile then
    local MAX_DEC_LINES = 900
    local HIGH_PATS = { "BeequipEvent", "ClientCall", "FireServer", "InvokeServer", "BeequipCommand", "BuildBeequipEquipEditor" }
    local PASS2_PATS = { "Equip", "Unequip", "Discard", "MoveToCase", "MoveToStorage", "MoveBeequip", "Organize", "ApplyWax", "Inbox" }
    local PASS2_SKIP_SCRIPTS = {
      "BeequipTypes", "BeequipTypeDefs", "GuiBadgeTile", "StickerTile",
      "BuffTile", "PassiveTile", "MemoryMatchGuiTile", "GuiTile", "PAGuiTiles",
    }

    local function matchAnyPat(ln, pats)
      for _, p in ipairs(pats) do
        if string.find(ln, p, 1, true) then return true end
      end
      return false
    end

    local function isPass2SkippedScript(scr)
      local nm = getNameSafe(scr)
      local okN, shortN = pcall(function() return scr.Name end)
      local sName = okN and tostring(shortN) or ""
      for _, skipPat in ipairs(PASS2_SKIP_SCRIPTS) do
        if string.find(nm, skipPat, 1, true) or string.find(sName, skipPat, 1, true) then
          return true
        end
      end
      return sName == "Tiles" or string.sub(nm, -6) == ".Tiles"
    end

    local function mergeIntervals(intervals)
      if #intervals == 0 then return {} end
      table.sort(intervals, function(a, b) return a.s < b.s end)
      local merged = { { s = intervals[1].s, e = intervals[1].e } }
      for i = 2, #intervals do
        local cur = merged[#merged]
        local nxt = intervals[i]
        if nxt.s <= cur.e + 1 then
          if nxt.e > cur.e then cur.e = nxt.e end
        else
          table.insert(merged, { s = nxt.s, e = nxt.e })
        end
      end
      return merged
    end

    local function subtractIntervals(win, covered)
      if not covered or #covered == 0 then return { win } end
      local out = {}
      local curS = win.s
      for _, c in ipairs(covered) do
        if c.e >= curS then
          if c.s > win.e then break end
          if c.s > curS then
            table.insert(out, { s = curS, e = c.s - 1 })
          end
          curS = math.max(curS, c.e + 1)
          if curS > win.e then break end
        end
      end
      if curS <= win.e then
        table.insert(out, { s = curS, e = win.e })
      end
      return out
    end

    local decompCache = {}
    for _, scr in ipairs(candList) do
      if not isStaticDataScript(scr) then
        local okD, src = pcall(apis.decompile, scr)
        if okD and type(src) == "string" and #src > 0 then
          local srcLines = {}
          for ln in string.gmatch(src .. "\n", "(.-)\r?\n") do
            table.insert(srcLines, ln)
          end
          if #srcLines > 0 and srcLines[#srcLines] == "" and string.sub(src, -1) == "\n" then
            table.remove(srcLines)
          end
          if #srcLines > 0 then
            decompCache[scr] = srcLines
          end
        end
      end
    end

    local emittedPass1 = {}
    -- Pass 1: Network dispatch calls across all scripts first
    for _, scr in ipairs(candList) do
      if #decLines >= MAX_DEC_LINES then break end
      local srcLines = decompCache[scr]
      if srcLines then
        local intervals = {}
        for idx, ln in ipairs(srcLines) do
          if string.find(ln, "BuildBeequipEquipEditor", 1, true) then
            table.insert(intervals, { s = math.max(1, idx - 4), e = math.min(#srcLines, idx + 45) })
          elseif matchAnyPat(ln, HIGH_PATS) then
            table.insert(intervals, { s = math.max(1, idx - 8), e = math.min(#srcLines, idx + 20) })
          end
        end
        if #intervals > 0 then
          local merged = mergeIntervals(intervals)
          emittedPass1[scr] = merged
          local full = getNameSafe(scr)
          for _, win in ipairs(merged) do
            if #decLines >= MAX_DEC_LINES then break end
            decWindowsCount += 1
            autoHits += 1
            table.insert(decLines, string.format("  --- [NET:%s] lines %d..%d ---", full, win.s, win.e))
            for lno = win.s, win.e do
              if #decLines >= MAX_DEC_LINES then break end
              table.insert(decLines, string.format("    %4d: %s", lno, clampStr(srcLines[lno], 180)))
            end
          end
        end
      end
    end

    -- Pass 2: Focused Beequip controller actions if budget remains
    for _, scr in ipairs(candList) do
      if #decLines >= MAX_DEC_LINES then break end
      local srcLines = decompCache[scr]
      if srcLines and not isPass2SkippedScript(scr) then
        local intervals = {}
        for idx, ln in ipairs(srcLines) do
          if not string.find(ln, "EquipLimit", 1, true)
            and not string.find(ln, '["Description"]', 1, true)
            and matchAnyPat(ln, PASS2_PATS) then
            table.insert(intervals, { s = math.max(1, idx - 3), e = math.min(#srcLines, idx + 12) })
          end
        end
        if #intervals > 0 then
          local merged = mergeIntervals(intervals)
          local full = getNameSafe(scr)
          for _, win in ipairs(merged) do
            if #decLines >= MAX_DEC_LINES then break end
            for _, subWin in ipairs(subtractIntervals(win, emittedPass1[scr])) do
              if #decLines >= MAX_DEC_LINES then break end
              decWindowsCount += 1
              autoHits += 1
              table.insert(decLines, string.format("  --- [%s] lines %d..%d ---", full, subWin.s, subWin.e))
              for lno = subWin.s, subWin.e do
                if #decLines >= MAX_DEC_LINES then break end
                table.insert(decLines, string.format("    %4d: %s", lno, clampStr(srcLines[lno], 180)))
              end
            end
          end
        end
      end
    end
  end

  -- Layer D: Bytecode printable-string fallback when decompile unavailable/empty
  local bcLines = {}
  local bcHitsCount = 0
  if apis.getscriptbytecode and (not apis.decompile or #decLines < 5) then
    local MAX_BC_LINES = 140
    local BC_ANCHORS = { "BeequipEvent", "FireServer", "InvokeServer", "Equip", "Unequip", "Discard", "BeequipID", "HiveCell", "MoveToCase", "Storage" }
    local function isAnchorTok(tok)
      for _, a in ipairs(BC_ANCHORS) do
        if string.find(tok, a, 1, true) then return true end
      end
      return false
    end
    for _, scr in ipairs(candList) do
      if #bcLines >= MAX_BC_LINES then break end
      local okB, raw = pcall(apis.getscriptbytecode, scr)
      if okB and type(raw) == "string" and #raw > 0 then
        local tokens = {}
        for tok in string.gmatch(raw, "[%w_%-%.]+") do
          if #tok >= 3 and #tok <= 48 then
            table.insert(tokens, tok)
            if #tokens >= 3000 then break end
          end
        end
        local wins = {}
        for idx, tok in ipairs(tokens) do
          if isAnchorTok(tok) then
            table.insert(wins, { s = math.max(1, idx - 10), e = math.min(#tokens, idx + 24) })
          end
        end
        if #wins > 0 then
          table.sort(wins, function(a, b) return a.s < b.s end)
          local merged = { wins[1] }
          for i = 2, #wins do
            local cur = merged[#merged]
            local nxt = wins[i]
            if nxt.s <= cur.e + 1 then
              if nxt.e > cur.e then cur.e = nxt.e end
            else
              table.insert(merged, nxt)
            end
          end
          local full = getNameSafe(scr)
          for _, win in ipairs(merged) do
            if #bcLines >= MAX_BC_LINES then break end
            bcHitsCount += 1
            autoHits += 1
            local slice = {}
            for ti = win.s, win.e do
              table.insert(slice, tokens[ti])
            end
            table.insert(bcLines, string.format("  [%s] tokens[%d..%d]: %s", full, win.s, win.e, clampStr(table.concat(slice, " "), 320)))
          end
        end
      end
    end
  end

  lines[1] = string.format("=== [BEEQUIP_PROTOCOL_AUTO] (autoHits=%d, scripts=%d) ===", autoHits, #candList)
  table.insert(lines, string.format("-- Candidate Scripts (%d) --", #candList))
  if #candList == 0 then
    table.insert(lines, "  (none found)")
  else
    for idx = 1, math.min(#candList, 60) do
      local scr = candList[idx]
      local okC, cls = pcall(function() return scr.ClassName end)
      table.insert(lines, string.format("  %s (%s)", getNameSafe(scr), tostring(okC and cls or "Script")))
    end
  end

  table.insert(lines, string.format("-- Module Exports (Beequips & BeequipMenus, %d) --", #exportLines))
  if #exportLines == 0 then
    table.insert(lines, "  (none)")
  else
    for _, el in ipairs(exportLines) do table.insert(lines, el) end
  end

  table.insert(lines, string.format("-- Closure / Proto / GC Protocol Hits (net=%d, helper=%d) --", netHitsCount, helperHitsCount))
  if not apis.getconstants then
    table.insert(lines, "  (getconstants unavailable on executor)")
  elseif #protoHitLines == 0 then
    table.insert(lines, "  (no matching closures found)")
  else
    for _, pl in ipairs(protoHitLines) do table.insert(lines, pl) end
  end

  table.insert(lines, string.format("-- Decompile Context Scan (%d windows, %d lines) --", decWindowsCount, #decLines))
  if not apis.decompile then
    table.insert(lines, "  (decompile unavailable on executor)")
  elseif #decLines == 0 then
    table.insert(lines, "  (no matching decompile lines)")
  else
    for _, dl in ipairs(decLines) do table.insert(lines, dl) end
  end

  if #bcLines > 0 or (apis.getscriptbytecode and (not apis.decompile or #decLines < 5)) then
    table.insert(lines, string.format("-- Bytecode String Fallback (%d hits, %d lines) --", bcHitsCount, #bcLines))
    if #bcLines == 0 then
      table.insert(lines, "  (no matching bytecode tokens)")
    else
      for _, bl in ipairs(bcLines) do table.insert(lines, bl) end
    end
  end

  return table.concat(lines, "\n")
end

local function buildBeequipsLiveSection()
  local lines = { "=== [BEEQUIPS_LIVE] ===" }
  local stats, err = getStatsSafe()
  if not stats then
    table.insert(lines, "ClientStatCache error: " .. tostring(err))
  else
    table.insert(lines, "-- stats.Beequips --")
    if type(stats.Beequips) == "table" then
      table.insert(lines, serialize(stats.Beequips, 0, 5))
    else
      table.insert(lines, "stats.Beequips = " .. tostring(stats.Beequips))
    end
    for k, v in pairs(stats) do
      if type(k) == "string" and k ~= "Beequips" and string.find(string.lower(k), "beequip", 1, true) then
        table.insert(lines, "stats." .. k .. " = " .. flatSerialize(v))
      end
    end

    local hcFound, hcSamples = extractBeequipHoneycomb(stats)
    table.insert(lines, "-- stats.Honeycomb cells with Beequip data --")
    if next(hcFound) then
      table.insert(lines, serialize(hcFound, 0, 4))
    else
      table.insert(lines, "(none)")
    end
    table.insert(lines, "-- stats.Honeycomb sample baseline cells (up to 3) --")
    table.insert(lines, serialize(hcSamples, 0, 4))
  end

  if ReplicatedStorage then
    local bqFolder = ReplicatedStorage:FindFirstChild("Beequips")
    table.insert(lines, "-- ReplicatedStorage.Beequips children --")
    if bqFolder then
      for _, ch in ipairs(bqFolder:GetChildren()) do
        table.insert(lines, "  " .. ch.Name .. " (" .. tostring(ch.ClassName) .. ")")
      end
    else
      table.insert(lines, "  (missing)")
    end

    local guiFolder = ReplicatedStorage:FindFirstChild("Gui")
    local bqGui = guiFolder and guiFolder:FindFirstChild("BeequipMenus")
    table.insert(lines, "-- ReplicatedStorage.Gui.BeequipMenus children --")
    if bqGui then
      for _, ch in ipairs(bqGui:GetChildren()) do
        table.insert(lines, "  " .. ch.Name .. " (" .. tostring(ch.ClassName) .. ")")
      end
    else
      table.insert(lines, "  (missing)")
    end

    -- BeequipTypes summary + up to 5 full type schemas
    local apis = getExecApis()
    local btMod = bqFolder and bqFolder:FindFirstChild("BeequipTypes")
    if btMod then
      local okBT, bt = pcall(require, btMod)
      local typesTbl = (okBT and type(bt) == "table") and bt or nil
      if type(bt) == "table" and type(bt.GetTypes) == "function" then
        local okG, resG = pcall(bt.GetTypes)
        if okG and type(resG) == "table" and next(resG) ~= nil then
          typesTbl = resG
        elseif apis.getupvalue then
          local okU, resU = pcall(apis.getupvalue, bt.GetTypes, 1)
          if okU and type(resU) == "table" then
            typesTbl = resU
          end
        end
      end
      if type(typesTbl) == "table" then
        local keys = {}
        for k in pairs(typesTbl) do
          if k ~= "GetTypes" then
            table.insert(keys, tostring(k))
          end
        end
        table.sort(keys)
        table.insert(lines, string.format("-- BeequipTypes (%d entries) --", #keys))
        local summary = {}
        for _, k in ipairs(keys) do
          local v = typesTbl[k]
          if type(v) == "table" then
            local extras = {}
            for _, fn in ipairs({ "DisplayName", "Color", "MaxLevel", "Slots", "Equippable", "Reqs", "Requirements" }) do
              if v[fn] ~= nil then
                table.insert(extras, fn .. "=" .. (type(v[fn]) == "table" and flatSerialize(v[fn]) or tostring(v[fn])))
              end
            end
            table.insert(summary, k .. "{" .. (#extras > 0 and table.concat(extras, ",") or "?") .. "}")
          else
            table.insert(summary, k .. "=" .. tostring(v))
          end
        end
        table.insert(lines, "summary: " .. table.concat(summary, " | "))
        local fullSample = {}
        for idx = 1, math.min(#keys, 2) do
          fullSample[keys[idx]] = typesTbl[keys[idx]]
        end
        table.insert(lines, "sampleDefs(2): " .. serialize(fullSample, 0, 4))
      end
    end

    -- BlenderRecipes keys + up to 5 full recipe schemas
    local brMod = ReplicatedStorage:FindFirstChild("BlenderRecipes")
    if brMod then
      local okBR, br = pcall(require, brMod)
      local recipesTbl = nil
      if okBR and type(br) == "table" then
        if type(br.Get) == "function" and apis.getupvalue then
          local okU, resU = pcall(apis.getupvalue, br.Get, 1)
          if okU and type(resU) == "table" and next(resU) ~= nil then
            recipesTbl = resU
          end
        end
        if not recipesTbl then
          local hasDataKey = false
          for k, v in pairs(br) do
            if k ~= "Get" and type(v) == "table" then
              hasDataKey = true
              break
            end
          end
          if hasDataKey then
            recipesTbl = br
          elseif type(br.Get) == "function" then
            recipesTbl = {}
            local known = {
              "Red Extract", "Blue Extract", "Enzymes", "Oil", "Glue",
              "Tropical Drink", "Gumdrops", "Moon Charm", "Glitter",
              "Star Jelly", "Purple Potion", "Soft Wax", "Hard Wax",
              "Swirled Wax", "Caustic Wax", "Super Smoothie", "Turpentine",
            }
            for _, rn in ipairs(known) do
              local okR, def = pcall(br.Get, rn)
              if not okR or def == nil then
                okR, def = pcall(br.Get, br, rn)
              end
              if okR and type(def) == "table" then
                recipesTbl[rn] = def
              end
            end
          end
        end
      end
      if type(recipesTbl) == "table" then
        local brKeys = {}
        for k in pairs(recipesTbl) do
          if k ~= "Get" then
            table.insert(brKeys, tostring(k))
          end
        end
        table.sort(brKeys)
        table.insert(lines, string.format("-- BlenderRecipes (%d entries) --", #brKeys))
        table.insert(lines, "keys: " .. (#brKeys > 0 and table.concat(brKeys, ", ") or "(empty)"))
        local brSample = {}
        for idx = 1, math.min(#brKeys, 5) do
          brSample[brKeys[idx]] = recipesTbl[brKeys[idx]]
        end
        table.insert(lines, "sampleDefs(5): " .. serialize(brSample, 0, 4))
      end
    end

    -- CyclingShopTools.GetCache (Dapper Bear Shop slots)
    local stFolder = ReplicatedStorage:FindFirstChild("ShopTools")
    local cstMod = stFolder and stFolder:FindFirstChild("CyclingShopTools")
    if cstMod then
      local okC, cst = pcall(require, cstMod)
      if okC and type(cst) == "table" and type(cst.GetCache) == "function" then
        local okCache, cache = pcall(cst.GetCache)
        table.insert(lines, "-- CyclingShopTools.GetCache (Dapper Bear Shop) --")
        if okCache and type(cache) == "table" then
          table.insert(lines, serialize(cache, 0, 5))
        else
          table.insert(lines, "GetCache failed: " .. tostring(cache))
        end
      end
    end
  end
  return table.concat(lines, "\n")
end

local function buildRemotesListSection()
  local lines = { "=== [REMOTES_LIST] ===" }
  local evFolder = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Events")
  if not evFolder then
    table.insert(lines, "ReplicatedStorage.Events missing")
    return table.concat(lines, "\n")
  end
  local matches = {}
  local pats = { "Beequip", "Equip", "Hive", "Blender", "Memory", "Planter", "Toy", "Shop", "Item", "Amulet" }
  for _, ch in ipairs(evFolder:GetDescendants()) do
    local name = ch.Name
    for _, pat in ipairs(pats) do
      if string.find(name, pat, 1, true) then
        local okF, full = pcall(function() return ch:GetFullName() end)
        table.insert(matches, string.format("%s (%s) -> %s", name, tostring(ch.ClassName), tostring(okF and full or name)))
        break
      end
    end
  end
  table.sort(matches)
  if #matches == 0 then
    table.insert(lines, "(no matching remotes found)")
  else
    for _, m in ipairs(matches) do
      table.insert(lines, m)
    end
  end
  return table.concat(lines, "\n")
end

local function buildRemoteSpySection()
  local lines = { string.format("=== [REMOTE_SPY] (hook=%s, captured=%d) ===", hookMode, #spyEntries) }
  if #spyEntries == 0 then
    table.insert(lines, "(no captured remote calls yet -- equip/unequip a Beequip on a bee)")
  else
    for idx, entry in ipairs(spyEntries) do
      table.insert(lines, string.format("[%02d] t=%.2f %s:%s(%s)", idx, entry.t, entry.remote, entry.method, entry.args))
    end
  end
  return table.concat(lines, "\n")
end

local function buildBeequipDiffSection()
  local cur = takeBeequipSnapshot()
  afterSnap = cur
  local diffs = computeSnapshotDiff(beforeSnap, cur)
  local lines = { string.format("=== [BEEQUIP_DIFF] (%d changes vs startup) ===", #diffs) }
  if #diffs == 0 then
    table.insert(lines, "(no changes in Equipped/Storage/Case/Inbox/Honeycomb yet)")
  else
    for _, d in ipairs(diffs) do
      table.insert(lines, d)
    end
  end
  return table.concat(lines, "\n")
end

local function buildWorldMetricsSection()
  local lines = { "=== [LIVE_WORLD_METRICS] ===" }
  -- workspace.Gates
  local gatesFolder = workspace and workspace:FindFirstChild("Gates")
  table.insert(lines, "-- workspace.Gates --")
  if gatesFolder then
    local gateLines = {}
    for _, inst in ipairs(gatesFolder:GetDescendants()) do
      local okPart, isP = pcall(function()
        return inst:IsA("BasePart") or inst.ClassName == "Part" or inst.ClassName == "MeshPart"
      end)
      if okPart and isP and inst.Position and inst.Size then
        local pname = inst.Parent and inst.Parent.Name or "?"
        table.insert(gateLines, string.format("  %s (parent=%s, cls=%s) pos=%s size=%s canCollide=%s",
          inst.Name, pname, tostring(inst.ClassName), serialize(inst.Position), serialize(inst.Size), tostring(inst.CanCollide)))
      end
    end
    table.sort(gateLines)
    if #gateLines == 0 then
      table.insert(lines, "  (no gate parts)")
    else
      for _, gl in ipairs(gateLines) do table.insert(lines, gl) end
    end
  else
    table.insert(lines, "  (workspace.Gates missing)")
  end

  -- workspace.FlowerZones
  local fz = workspace and workspace:FindFirstChild("FlowerZones")
  table.insert(lines, "-- workspace.FlowerZones --")
  if fz then
    local fzLines = {}
    for _, f in ipairs(fz:GetChildren()) do
      if f.Position and f.Size then
        local cg = f:FindFirstChild("ColorGroup")
        table.insert(fzLines, string.format("  %s pos=%s size=%s color=%s",
          f.Name, serialize(f.Position), serialize(f.Size), tostring(cg and cg.Value or "?")))
      end
    end
    table.sort(fzLines)
    for _, fl in ipairs(fzLines) do table.insert(lines, fl) end
  else
    table.insert(lines, "  (workspace.FlowerZones missing)")
  end

  -- workspace.Toys (selected platforms)
  local toys = workspace and workspace:FindFirstChild("Toys")
  table.insert(lines, "-- workspace.Toys (key platforms) --")
  if toys then
    local tLines = {}
    for _, t in ipairs(toys:GetChildren()) do
      local n = t.Name
      if n == "Blender" or n == "Red Cannon" or n == "Wealth Clock"
        or string.find(n, "Booster", 1, true)
        or string.find(n, "Dispenser", 1, true)
        or string.find(n, "Memory Match", 1, true) then
        local plat = t:FindFirstChild("Platform")
        table.insert(tLines, string.format("  %s platformPos=%s", n, plat and serialize(plat.Position) or "nil"))
      end
    end
    table.sort(tLines)
    for _, tl in ipairs(tLines) do table.insert(lines, tl) end
  else
    table.insert(lines, "  (workspace.Toys missing)")
  end

  -- Active script session telemetry from _G.__ATLAS if loaded
  local atlas = type(_G) == "table" and _G.__ATLAS
  table.insert(lines, "-- _G.__ATLAS Runtime Metrics --")
  if type(atlas) == "table" then
    local ft = atlas.State and atlas.State.FarmTelemetry
    local beeCount = atlas.Player and atlas.Player.BeeCount
    local curField = atlas.State and atlas.State.CurrentField
    local gates = atlas.State and atlas.State.Gates and atlas.State.Gates.gates
    local cfgAp = atlas.Config and atlas.Config.autoprog
    local cfgVars = atlas.Config and atlas.Config.vars
    local cfgAf = atlas.Config and atlas.Config.autofarm
    table.insert(lines, "BeeCount = " .. tostring(beeCount) .. " | CurrentField = " .. tostring(curField))
    table.insert(lines, "FarmTelemetry = " .. flatSerialize(ft))
    table.insert(lines, "Gates = " .. flatSerialize(gates))
    table.insert(lines, "Config.autoprog = " .. flatSerialize(cfgAp))
    table.insert(lines, "Config.vars = " .. flatSerialize(cfgVars))
    table.insert(lines, "Config.autofarm.marks = " .. tostring(cfgAf and cfgAf.marks) .. " | priority = " .. flatSerialize(cfgAf and cfgAf.priority))
  else
    table.insert(lines, "(_G.__ATLAS not loaded in session)")
  end
  return table.concat(lines, "\n")
end

local function buildFullReport()
  local sections = {
    "=== BSS BEEQUIP & LIVE METRICS DUMP (os.time=" .. tostring(os.time()) .. ") ===",
    buildEnvSection(),
    buildProtocolAutoSection(),
    buildRemoteSpySection(),
    buildBeequipDiffSection(),
    buildBeequipsLiveSection(),
    buildRemotesListSection(),
    buildWorldMetricsSection(),
  }
  dumpCache = table.concat(sections, "\n\n")
  if viewBox then
    viewBox.Text = dumpCache
  end
  return dumpCache
end

local function refreshStatusLabel()
  if not statusLbl then return end
  local dCount = afterSnap and #computeSnapshotDiff(beforeSnap, afterSnap) or 0
  statusLbl.Text = string.format("BSS Spy | auto=%d | hook=%s | cap=%d | diff=%d", autoHits, hookMode, #spyEntries, dCount)
end

local function saveAndCopy(silent)
  local txt = buildFullReport()
  local clipOk = false
  local fileOk = false
  if type(setclipboard) == "function" then
    clipOk = pcall(setclipboard, txt)
  end
  if type(writefile) == "function" then
    fileOk = pcall(writefile, "bss_beequip_metrics_dump.txt", txt)
    if type(isfolder) == "function" then
      local okF, hasBss = pcall(isfolder, "bss")
      if okF and hasBss then
        pcall(writefile, "bss/bss_beequip_metrics_dump.txt", txt)
      end
    end
  end
  refreshStatusLabel()
  if not silent and copyBtn then
    copyBtn.Text = clipOk and ("COPIED (" .. #txt .. ")") or (fileOk and ("SAVED (" .. #txt .. ")") or ("DONE (" .. #txt .. ")"))
  end
  return txt, clipOk, fileOk
end

local function recordSpyCall(remoteObj, method, args)
  if #spyEntries >= MAX_SPY_ENTRIES then
    table.remove(spyEntries, 1)
  end
  local okN, full = pcall(function() return remoteObj:GetFullName() end)
  local formatted = {}
  for idx = 1, #args do
    table.insert(formatted, flatSerialize(args[idx]))
  end
  table.insert(spyEntries, {
    t = os.clock(),
    remote = okN and tostring(full) or tostring(remoteObj),
    method = tostring(method),
    args = table.concat(formatted, ", "),
  })
  refreshStatusLabel()
  saveGen += 1
  local myGen = saveGen
  if type(task) == "table" and type(task.delay) == "function" then
    pcall(task.delay, 1.2, function()
      if spyActive and myGen == saveGen then
        saveAndCopy(true)
      end
    end)
  end
end

-- Install RemoteSpy (__namecall primary, hookfunction fallback)
do
  local wrapClosure = (type(newcclosure) == "function") and newcclosure or function(f) return f end
  local installed = false

  if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
    local origNamecall
    local okHook = pcall(function()
      origNamecall = hookmetamethod(game, "__namecall", wrapClosure(function(self, ...)
        if spyActive and not inHook then
          local okM, method = pcall(getnamecallmethod)
          if okM and (method == "FireServer" or method == "InvokeServer") then
            inHook = true
            local okMatch, remoteName = pcall(function()
              return isInstanceLike(self) and self.Name or nil
            end)
            if okMatch and shouldCaptureRemoteName(remoteName) then
              local packed = { ... }
              pcall(recordSpyCall, self, method, packed)
            end
            inHook = false
          end
        end
        return origNamecall(self, ...)
      end))
    end)
    if okHook and type(origNamecall) == "function" then
      hookMode = "__namecall"
      installed = true
    end
  end

  if not installed and type(hookfunction) == "function" then
    local evFolder = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Events")
    local bqEv = evFolder and evFolder:FindFirstChild("BeequipEvent")
    if bqEv and bqEv.FireServer then
      local origFire
      local okHF = pcall(function()
        origFire = hookfunction(bqEv.FireServer, wrapClosure(function(self, ...)
          if spyActive and not inHook then
            inHook = true
            local packed = { ... }
            pcall(recordSpyCall, self, "FireServer", packed)
            inHook = false
          end
          return origFire(self, ...)
        end))
      end)
      if okHF then
        hookMode = "hookfunction"
        installed = true
      end
    end
  end
end

-- Build compact floating mobile GUI
local function resolveGuiParent()
  if type(gethui) == "function" then
    local ok, h = pcall(gethui)
    if ok and h then return h end
  end
  if CoreGui then return CoreGui end
  return LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
end

local function cleanup()
  spyActive = false
  for _, c in ipairs(connections) do
    pcall(function() c:Disconnect() end)
  end
  connections = {}
  if screenGui then
    pcall(function() screenGui:Destroy() end)
    screenGui = nil
  end
  _G.__BSS_METRICS_SPY = nil
end

_G.__BSS_METRICS_SPY_CLEANUP = cleanup

local guiParent = resolveGuiParent()
if guiParent then
  local sg = Instance.new("ScreenGui")
  sg.Name = "BssBeequipMetricsSpy"
  pcall(function() sg.ResetOnSpawn = false end)
  sg.Parent = guiParent
  screenGui = sg

  local bar = Instance.new("Frame")
  bar.Name = "SpyBar"
  bar.Active = true
  bar.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
  bar.BorderSizePixel = 0
  bar.Position = UDim2.new(0, 12, 0, 92)
  bar.Size = UDim2.fromOffset(316, 66)
  bar.Parent = sg
  pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = bar
  end)

  -- Safe drag support
  local okDrag = pcall(function()
    local drag = Instance.new("UIDragDetector")
    drag.Parent = bar
    local startPt, origPos
    table.insert(connections, drag.DragStart:Connect(function(pt)
      startPt = pt
      origPos = bar.Position
    end))
    table.insert(connections, drag.DragContinue:Connect(function(pt)
      if startPt and origPos then
        local d = pt - startPt
        bar.Position = UDim2.fromOffset(origPos.X.Offset + d.X, origPos.Y.Offset + d.Y)
      end
    end))
  end)
  if not okDrag and UserInputService then
    local dragging, dStart, pStart = false, nil, nil
    table.insert(connections, bar.InputBegan:Connect(function(inp)
      if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dStart = inp.Position
        pStart = bar.Position
      end
    end))
    table.insert(connections, UserInputService.InputChanged:Connect(function(inp)
      if dragging and dStart and pStart and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = inp.Position - dStart
        bar.Position = UDim2.fromOffset(pStart.X.Offset + delta.X, pStart.Y.Offset + delta.Y)
      end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(inp)
      if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
      end
    end))
  end

  local stLbl = Instance.new("TextLabel")
  stLbl.Name = "StatusLabel"
  stLbl.BackgroundTransparency = 1
  stLbl.Font = Enum.Font.GothamBold
  stLbl.Position = UDim2.fromOffset(8, 2)
  stLbl.Size = UDim2.fromOffset(276, 20)
  stLbl.TextColor3 = Color3.fromRGB(235, 240, 250)
  stLbl.TextSize = 11
  stLbl.TextXAlignment = Enum.TextXAlignment.Left
  stLbl.Text = "BSS Spy | starting..."
  stLbl.Parent = bar
  statusLbl = stLbl

  local closeBtn = Instance.new("TextButton")
  closeBtn.Name = "CloseBtn"
  closeBtn.BackgroundColor3 = Color3.fromRGB(170, 45, 50)
  closeBtn.BorderSizePixel = 0
  closeBtn.Font = Enum.Font.GothamBold
  closeBtn.Position = UDim2.fromOffset(290, 3)
  closeBtn.Size = UDim2.fromOffset(22, 18)
  closeBtn.Text = "X"
  closeBtn.TextColor3 = Color3.new(1, 1, 1)
  closeBtn.TextSize = 11
  closeBtn.Parent = bar

  local function makeBtn(name, text, x, w, col)
    local b = Instance.new("TextButton")
    b.Name = name
    b.BackgroundColor3 = col
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.Position = UDim2.fromOffset(x, 26)
    b.Size = UDim2.fromOffset(w, 34)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 12
    b.Parent = bar
    pcall(function()
      local c = Instance.new("UICorner")
      c.CornerRadius = UDim.new(0, 5)
      c.Parent = b
    end)
    return b
  end

  copyBtn = makeBtn("CopySaveBtn", "COPY+SAVE", 6, 134, Color3.fromRGB(45, 110, 195))
  diffBtn = makeBtn("DiffBtn", "DIFF", 146, 78, Color3.fromRGB(60, 140, 85))
  local viewBtn = makeBtn("ViewBtn", "VIEW", 230, 80, Color3.fromRGB(85, 85, 110))

  -- Scrollable read-only viewer modal
  local modal = Instance.new("Frame")
  modal.Name = "ViewerModal"
  modal.Visible = false
  modal.Active = true
  modal.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
  modal.BorderSizePixel = 0
  modal.AnchorPoint = Vector2.new(0.5, 0.5)
  modal.Position = UDim2.fromScale(0.5, 0.52)
  modal.Size = UDim2.fromOffset(390, 260)
  modal.Parent = sg
  pcall(function()
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = modal
  end)
  viewModal = modal

  local mClose = Instance.new("TextButton")
  mClose.Name = "ModalClose"
  mClose.BackgroundColor3 = Color3.fromRGB(170, 45, 50)
  mClose.BorderSizePixel = 0
  mClose.Font = Enum.Font.GothamBold
  mClose.Position = UDim2.fromOffset(358, 4)
  mClose.Size = UDim2.fromOffset(26, 22)
  mClose.Text = "X"
  mClose.TextColor3 = Color3.new(1, 1, 1)
  mClose.TextSize = 12
  mClose.Parent = modal

  local scroll = Instance.new("ScrollingFrame")
  scroll.Name = "DumpScroll"
  scroll.BackgroundTransparency = 1
  scroll.Position = UDim2.fromOffset(6, 30)
  scroll.Size = UDim2.fromOffset(378, 224)
  scroll.CanvasSize = UDim2.new(0, 0, 0, 2400)
  scroll.Parent = modal

  local box = Instance.new("TextBox")
  box.Name = "DumpBox"
  box.BackgroundTransparency = 1
  box.Font = Enum.Font.Code
  box.MultiLine = true
  box.ClearTextOnFocus = false
  box.TextEditable = false
  box.TextWrapped = true
  box.TextXAlignment = Enum.TextXAlignment.Left
  box.TextYAlignment = Enum.TextYAlignment.Top
  box.Size = UDim2.new(1, -8, 0, 2380)
  box.TextColor3 = Color3.fromRGB(220, 230, 240)
  box.TextSize = 11
  box.Text = ""
  box.Parent = scroll
  viewBox = box

  table.insert(connections, copyBtn.MouseButton1Click:Connect(function()
    saveAndCopy(false)
  end))
  table.insert(connections, diffBtn.MouseButton1Click:Connect(function()
    afterSnap = takeBeequipSnapshot()
    local diffs = computeSnapshotDiff(beforeSnap, afterSnap)
    refreshStatusLabel()
    diffBtn.Text = "DIFF (" .. #diffs .. ")"
    saveAndCopy(true)
  end))
  table.insert(connections, viewBtn.MouseButton1Click:Connect(function()
    buildFullReport()
    modal.Visible = not modal.Visible
  end))
  table.insert(connections, mClose.MouseButton1Click:Connect(function()
    modal.Visible = false
  end))
  table.insert(connections, closeBtn.MouseButton1Click:Connect(cleanup))
end

_G.__BSS_METRICS_SPY = {
  buildFullReport = buildFullReport,
  saveAndCopy = saveAndCopy,
  takeDiff = function()
    afterSnap = takeBeequipSnapshot()
    refreshStatusLabel()
    return computeSnapshotDiff(beforeSnap, afterSnap)
  end,
  getSpyEntries = function() return spyEntries end,
  getHookMode = function() return hookMode end,
  getAutoHits = function() return autoHits end,
  cleanup = cleanup,
}

-- Auto-run initial snapshot + save + clipboard on startup
saveAndCopy(false)
