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
local saveGen = 0
local inHook = false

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
  local capChecks = {
    { "hookmetamethod", hookmetamethod },
    { "getnamecallmethod", getnamecallmethod },
    { "newcclosure", newcclosure },
    { "hookfunction", hookfunction },
    { "debug.getupvalue", type(debug) == "table" and debug.getupvalue or nil },
    { "getupvalue", getupvalue },
    { "getconstants", getconstants },
    { "getgc", getgc },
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
    local btMod = bqFolder and bqFolder:FindFirstChild("BeequipTypes")
    if btMod then
      local okBT, bt = pcall(require, btMod)
      local typesTbl = okBT and bt or nil
      if type(bt) == "table" and type(bt.GetTypes) == "function" then
        local okG, resG = pcall(bt.GetTypes)
        if okG and type(resG) == "table" then
          typesTbl = resG
        end
      end
      if type(typesTbl) == "table" then
        local keys = {}
        for k in pairs(typesTbl) do
          table.insert(keys, tostring(k))
        end
        table.sort(keys)
        table.insert(lines, string.format("-- BeequipTypes (%d entries) --", #keys))
        local summary = {}
        for _, k in ipairs(keys) do
          local v = typesTbl[k]
          local disp = (type(v) == "table" and v.DisplayName) or "?"
          table.insert(summary, k .. "=" .. tostring(disp))
        end
        table.insert(lines, "summary: " .. table.concat(summary, ", "))
        local fullSample = {}
        for idx = 1, math.min(#keys, 5) do
          fullSample[keys[idx]] = typesTbl[keys[idx]]
        end
        table.insert(lines, "sampleDefs(5): " .. serialize(fullSample, 0, 4))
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

    -- Optional decompile scan if executor supports decompile()
    if type(decompile) == "function" then
      local matchedLines = {}
      local function scanContainer(container)
        if not container then return end
        for _, desc in ipairs(container:GetDescendants()) do
          if #matchedLines >= 40 then break end
          if desc:IsA("ModuleScript") or desc:IsA("LocalScript") then
            local okD, src = pcall(decompile, desc)
            if okD and type(src) == "string" then
              local lnNo = 0
              for line in string.gmatch(src, "[^\r\n]+") do
                lnNo += 1
                if string.find(line, "BeequipEvent") or string.find(line, "FireServer") or string.find(line, "InvokeServer")
                  or string.find(line, "Equip") or string.find(line, "Unequip") then
                  table.insert(matchedLines, string.format("[%s:%d] %s", desc:GetFullName(), lnNo, clampStr(line, 140)))
                  if #matchedLines >= 40 then break end
                end
              end
            end
          end
        end
      end
      scanContainer(bqFolder)
      scanContainer(bqGui)
      table.insert(lines, "-- Decompile Scan (Beequips / BeequipMenus, max 40 lines) --")
      if #matchedLines > 0 then
        for _, ml in ipairs(matchedLines) do
          table.insert(lines, ml)
        end
      else
        table.insert(lines, "(no matches or empty decompile)")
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
  statusLbl.Text = string.format("BSS Spy | hook=%s | cap=%d | diff=%d", hookMode, #spyEntries, dCount)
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
  cleanup = cleanup,
}

-- Auto-run initial snapshot + save + clipboard on startup
saveAndCopy(false)
