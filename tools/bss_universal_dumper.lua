-- ============================================================================
-- BSS Universal Zero-Touch Diagnostic Dumper (PC & Mobile / Android)
-- Self-contained: drop & execute with ZERO user interaction required.
-- Collects executor capabilities, remotes, Activatables/Toys/Blender/Amulet
-- protocols, live PlayerGui trees, ClientStatCache (incl. BlenderState timing),
-- Gadgets/Sprinklers/Monsters, navigation reachability, and live script state.
-- Outputs:
--   bss_dumps/dump_<PC|Mobile>_<timestamp>.json
--   bss_dumps/dump_latest.json
--   bss_dumps/dump_latest.txt
-- ============================================================================

local startClock = os.clock()
local startTime = os.time()

local function safeCall(fn, ...)
  if type(fn) ~= "function" then
    return false, "not a function"
  end
  return pcall(fn, ...)
end

local function safeGetService(name)
  local ok, svc = pcall(function() return game:GetService(name) end)
  return ok and svc or nil
end

local Players = safeGetService("Players")
local ReplicatedStorage = safeGetService("ReplicatedStorage")
local UserInputService = safeGetService("UserInputService")
local HttpService = safeGetService("HttpService")
local GuiService = safeGetService("GuiService")
local CoreGui = safeGetService("CoreGui")
local LocalPlayer = Players and Players.LocalPlayer

-- === Safe JSON Encoder (handles mixed keys, NaN/Inf, Vector3/CFrame/Instance) ===
local function roundNum(n)
  if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
    return 0
  end
  return math.floor(n * 100 + 0.5) / 100
end

local function vec3Tbl(v)
  if typeof and typeof(v) == "Vector3" then
    return { x = roundNum(v.X), y = roundNum(v.Y), z = roundNum(v.Z) }
  elseif type(v) == "table" and type(v.X) == "number" and type(v.Y) == "number" and type(v.Z) == "number" then
    return { x = roundNum(v.X), y = roundNum(v.Y), z = roundNum(v.Z) }
  end
  return nil
end

local function vec2Tbl(v)
  if typeof and typeof(v) == "Vector2" then
    return { x = roundNum(v.X), y = roundNum(v.Y) }
  elseif type(v) == "table" and type(v.X) == "number" and type(v.Y) == "number" then
    return { x = roundNum(v.X), y = roundNum(v.Y) }
  end
  return nil
end

local function sanitize(val, depth, seen)
  depth = depth or 0
  seen = seen or {}
  local t = type(val)
  if val == nil or t == "boolean" then
    return val
  elseif t == "number" then
    if val ~= val or val == math.huge or val == -math.huge then
      return tostring(val)
    end
    return val
  elseif t == "string" then
    if #val > 26000 then
      return string.sub(val, 1, 26000) .. "...<truncated>"
    end
    return val
  elseif t == "table" then
    if depth >= 8 then
      return "<max_depth>"
    end
    if seen[val] then
      return "<cycle>"
    end
    seen[val] = true
    local isArr = true
    local maxIdx = 0
    local cnt = 0
    for k in pairs(val) do
      cnt = cnt + 1
      if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then
        isArr = false
      else
        if k > maxIdx then maxIdx = k end
      end
      if cnt > 250 then break end
    end
    if isArr and maxIdx > 0 and maxIdx == cnt then
      local out = {}
      local lim = math.min(maxIdx, 200)
      for i = 1, lim do
        out[i] = sanitize(val[i], depth + 1, seen)
      end
      if maxIdx > lim then
        out[lim + 1] = "<+" .. tostring(maxIdx - lim) .. " items>"
      end
      seen[val] = nil
      return out
    else
      local out = {}
      local n = 0
      for k, v in pairs(val) do
        n = n + 1
        if n > 180 then
          out["__truncated__"] = "more keys omitted"
          break
        end
        out[tostring(k)] = sanitize(v, depth + 1, seen)
      end
      seen[val] = nil
      return out
    end
  else
    local v3 = vec3Tbl(val)
    if v3 then return v3 end
    local v2 = vec2Tbl(val)
    if v2 then return v2 end
    local okName, full = pcall(function() return val:GetFullName() end)
    if okName and type(full) == "string" then
      return "<" .. tostring(val.ClassName or "Instance") .. ":" .. full .. ">"
    end
    return "<" .. t .. ":" .. tostring(val) .. ">"
  end
end

local function jsonEscape(s)
  return (tostring(s)
    :gsub("\\", "\\\\")
    :gsub("\"", "\\\"")
    :gsub("\r", "\\r")
    :gsub("\n", "\\n")
    :gsub("\t", "\\t")
    :gsub("[%z\1-\31]", function(c) return string.format("\\u%04x", string.byte(c)) end))
end

local function encodeJsonFallback(v)
  local t = type(v)
  if v == nil then return "null" end
  if t == "boolean" then return v and "true" or "false" end
  if t == "number" then
    if v ~= v or v == math.huge or v == -math.huge then return "0" end
    return tostring(v)
  end
  if t == "string" then return "\"" .. jsonEscape(v) .. "\"" end
  if t == "table" then
    local n = #v
    local isArr = true
    local total = 0
    for k in pairs(v) do
      total = total + 1
      if type(k) ~= "number" or k < 1 or k > n or k % 1 ~= 0 then
        isArr = false
      end
    end
    if isArr and total == n then
      local parts = {}
      for i = 1, n do parts[i] = encodeJsonFallback(v[i]) end
      return "[" .. table.concat(parts, ",") .. "]"
    else
      local keys = {}
      for k in pairs(v) do table.insert(keys, tostring(k)) end
      table.sort(keys)
      local parts = {}
      for _, k in ipairs(keys) do
        local rawVal = v[k]
        if rawVal == nil then rawVal = v[tonumber(k)] end
        table.insert(parts, "\"" .. jsonEscape(k) .. "\":" .. encodeJsonFallback(rawVal))
      end
      return "{" .. table.concat(parts, ",") .. "}"
    end
  end
  return "\"" .. jsonEscape(tostring(v)) .. "\""
end

local function encodeJson(tbl)
  local clean = sanitize(tbl, 0, {})
  if HttpService and type(HttpService.JSONEncode) == "function" then
    local ok, res = pcall(HttpService.JSONEncode, HttpService, clean)
    if ok and type(res) == "string" and #res > 2 then
      return res
    end
  end
  return encodeJsonFallback(clean)
end

-- === Safe Introspection Wrappers ===
local getUpvaluesFn = (type(debug) == "table" and type(debug.getupvalues) == "function" and debug.getupvalues)
  or (type(getupvalues) == "function" and getupvalues) or nil
local getConstantsFn = (type(debug) == "table" and type(debug.getconstants) == "function" and debug.getconstants)
  or (type(getconstants) == "function" and getconstants) or nil
local getProtosFn = (type(debug) == "table" and type(debug.getprotos) == "function" and debug.getprotos)
  or (type(getprotos) == "function" and getprotos) or nil
local decompileFn = (type(decompile) == "function" and decompile) or nil
local getConnsFn = (type(getconnections) == "function" and getconnections) or nil

local function getConnCount(sig)
  if not getConnsFn or not sig then return -1 end
  local ok, list = pcall(getConnsFn, sig)
  if ok and type(list) == "table" then
    return #list
  end
  return -1
end

local function inspectFunction(fn, maxDepth)
  maxDepth = maxDepth or 1
  if type(fn) ~= "function" then return nil end
  local info = {}
  if getConstantsFn then
    local okC, consts = pcall(getConstantsFn, fn)
    if okC and type(consts) == "table" then
      local outC = {}
      for _, c in pairs(consts) do
        local ct = type(c)
        if ct == "string" or ct == "number" or ct == "boolean" then
          table.insert(outC, c)
          if #outC >= 60 then break end
        end
      end
      info.constants = outC
    end
  end
  if getUpvaluesFn then
    local okU, upvs = pcall(getUpvaluesFn, fn)
    if okU and type(upvs) == "table" then
      local outU = {}
      local n = 0
      for idx, uv in pairs(upvs) do
        n = n + 1
        if n > 30 then break end
        local ut = type(uv)
        if ut == "string" or ut == "number" or ut == "boolean" then
          outU[tostring(idx)] = uv
        elseif ut == "table" then
          local keys = {}
          local kc = 0
          for k in pairs(uv) do
            kc = kc + 1
            if kc <= 12 then table.insert(keys, tostring(k)) end
          end
          outU[tostring(idx)] = { _type = "table", count = kc, sampleKeys = keys }
        else
          outU[tostring(idx)] = sanitize(uv, 4, {})
        end
      end
      info.upvalues = outU
    end
  end
  if getProtosFn and maxDepth > 0 then
    local okP, protos = pcall(getProtosFn, fn)
    if okP and type(protos) == "table" then
      info.protoCount = #protos
      local pList = {}
      for i = 1, math.min(#protos, 8) do
        if type(protos[i]) == "function" then
          pList[i] = inspectFunction(protos[i], maxDepth - 1)
        end
      end
      info.protos = pList
    end
  end
  return info
end

local dump = {
  meta = {
    tool = "BSS Universal Zero-Touch Dumper",
    version = "1.1",
    timestamp = startTime,
    errors = {},
  },
}

local function runSection(name, fn)
  local ok, res = pcall(fn)
  if ok then
    dump[name] = res
  else
    dump[name] = { _error = tostring(res) }
    table.insert(dump.meta.errors, name .. ": " .. tostring(res))
  end
end

-- ============================================================================
-- 1. Platform & Executor Capability Matrix
-- ============================================================================
runSection("env", function()
  local touch = UserInputService and UserInputService.TouchEnabled == true or false
  local kb = UserInputService and UserInputService.KeyboardEnabled == true or false
  local mouse = UserInputService and UserInputService.MouseEnabled == true or false
  local gamepad = UserInputService and UserInputService.GamepadEnabled == true or false
  local platform = (touch and not kb) and "Mobile" or ((touch and kb) and "Hybrid" or "PC")

  local execName = "Unknown"
  if type(identifyexecutor) == "function" then
    local okE, n, v = pcall(identifyexecutor)
    if okE and n then execName = tostring(n) .. (v and (" " .. tostring(v)) or "") end
  elseif type(getexecutorname) == "function" then
    local okE, n = pcall(getexecutorname)
    if okE and n then execName = tostring(n) end
  end

  local vpSize = nil
  pcall(function()
    local cam = workspace.CurrentCamera
    if cam then vpSize = vec2Tbl(cam.ViewportSize) end
  end)

  local guiInset = nil
  pcall(function()
    if GuiService and type(GuiService.GetGuiInset) == "function" then
      local tl = GuiService:GetGuiInset()
      guiInset = vec2Tbl(tl)
    end
  end)

  local hrpPos = nil
  pcall(function()
    local ch = LocalPlayer and LocalPlayer.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp then hrpPos = vec3Tbl(hrp.Position) end
  end)

  return {
    platform = platform,
    touchEnabled = touch,
    keyboardEnabled = kb,
    mouseEnabled = mouse,
    gamepadEnabled = gamepad,
    executor = execName,
    placeId = game and game.PlaceId or 0,
    jobId = game and game.JobId or "",
    viewportSize = vpSize,
    guiInset = guiInset,
    playerName = LocalPlayer and LocalPlayer.Name or "Unknown",
    hrpPos = hrpPos,
    capabilities = {
      writefile = type(writefile) == "function",
      appendfile = type(appendfile) == "function",
      readfile = type(readfile) == "function",
      isfile = type(isfile) == "function",
      isfolder = type(isfolder) == "function",
      makefolder = type(makefolder) == "function",
      listfiles = type(listfiles) == "function",
      setclipboard = type(setclipboard) == "function" or type(toclipboard) == "function",
      gethui = type(gethui) == "function",
      cloneref = type(cloneref) == "function",
      firesignal = type(firesignal) == "function",
      getconnections = getConnsFn ~= nil,
      hookfunction = type(hookfunction) == "function",
      hookmetamethod = type(hookmetamethod) == "function",
      newcclosure = type(newcclosure) == "function",
      getgc = type(getgc) == "function",
      debug_getupvalue = type(debug) == "table" and type(debug.getupvalue) == "function",
      getupvalues = getUpvaluesFn ~= nil,
      getconstants = getConstantsFn ~= nil,
      getprotos = getProtosFn ~= nil,
      decompile = decompileFn ~= nil,
      VirtualInputManager = safeGetService("VirtualInputManager") ~= nil,
      GuiService = GuiService ~= nil,
    },
  }
end)

-- ============================================================================
-- 2. All ReplicatedStorage.Events & Remotes
-- ============================================================================
runSection("remotes", function()
  local list = {}
  local keyChecks = {}
  local watched = {
    "ToyEvent", "BlenderCommand", "ClientAcceptAmulet", "ItemPackageEvent",
    "BeequipEvent", "PlayerActivesCommand", "ConstructHiveCellFromEgg",
    "ClaimHive", "PromoCodeEvent", "ServerOfferReward", "ServerMonsterEvent",
    "PlayerHiveCommand", "Activatables",
  }
  for _, w in ipairs(watched) do keyChecks[w] = false end

  local eventsFolder = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Events")
  if eventsFolder then
    local okC, children = pcall(function() return eventsFolder:GetChildren() end)
    if okC and type(children) == "table" then
      for _, ch in ipairs(children) do
        local n = ch.Name
        local cls = ch.ClassName
        local okF, full = pcall(function() return ch:GetFullName() end)
        table.insert(list, { name = n, className = cls, path = okF and full or n })
        if keyChecks[n] ~= nil then keyChecks[n] = cls end
      end
    end
  end
  table.sort(list, function(a, b) return tostring(a.name) < tostring(b.name) end)
  return {
    count = #list,
    keyChecks = keyChecks,
    events = list,
  }
end)

-- ============================================================================
-- 3. Deep Activatables, Toys, Moon/Star Amulet Generators, and Blender Dump
-- ============================================================================
runSection("toys_and_modules", function()
  local out = {
    activatableNames = {},
    modules = {},
    keyToys = {},
    allToyNames = {},
  }

  local toyButtonTextFn = nil
  pcall(function()
    local mod = ReplicatedStorage and ReplicatedStorage:FindFirstChild("ToyButtonText")
    if not mod then
      local gui = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Gui")
      mod = gui and gui:FindFirstChild("ToyButtonText")
    end
    if mod then
      local loaded = require(mod)
      if type(loaded) == "function" then
        toyButtonTextFn = loaded
      elseif type(loaded) == "table" and type(loaded.Get) == "function" then
        toyButtonTextFn = loaded.Get
      end
    end
  end)
  if not toyButtonTextFn and _G.__ATLAS and _G.__ATLAS.GameModules and type(_G.__ATLAS.GameModules.ToyButtonText) == "function" then
    toyButtonTextFn = _G.__ATLAS.GameModules.ToyButtonText
  end

  local function inspectModuleInstance(inst, label)
    if not inst then return end
    local entry = {
      name = inst.Name,
      className = inst.ClassName,
    }
    pcall(function() entry.path = inst:GetFullName() end)
    if inst.ClassName == "ModuleScript" then
      local okR, modVal = pcall(require, inst)
      entry.required = okR
      if okR then
        if type(modVal) == "function" then
          entry.exportType = "function"
          entry.fnInfo = inspectFunction(modVal, 1)
        elseif type(modVal) == "table" then
          entry.exportType = "table"
          local exports = {}
          local fnDetails = {}
          for k, v in pairs(modVal) do
            exports[tostring(k)] = type(v)
            if type(v) == "function" and (k == "ButtonEffect" or k == "ButtonText" or k == "Activate" or k == "Claim" or k == "Open" or k == "Get" or k == "OnClick") then
              fnDetails[tostring(k)] = inspectFunction(v, 1)
            end
          end
          entry.exports = exports
          if next(fnDetails) ~= nil then
            entry.fnDetails = fnDetails
          end
        else
          entry.exportType = type(modVal)
        end
      else
        entry.requireError = tostring(modVal)
      end
    end
    if decompileFn then
      local okD, src = pcall(decompileFn, inst)
      if okD and type(src) == "string" and #src > 0 then
        entry.decompiledSnippet = (#src > 25000) and (string.sub(src, 1, 25000) .. "\n-- <truncated>") or src
      end
    end
    out.modules[label or inst.Name] = entry
  end

  local actFolder = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Activatables")
  if actFolder then
    local okC, ch = pcall(function() return actFolder:GetChildren() end)
    if okC and type(ch) == "table" then
      for _, inst in ipairs(ch) do
        table.insert(out.activatableNames, inst.Name)
        if inst.Name == "Toys" or inst.Name == "Shops" or inst.Name == "Hives" or inst.Name == "NPCs" or string.find(string.lower(inst.Name), "blender", 1, true) then
          inspectModuleInstance(inst, "Activatables." .. inst.Name)
        end
      end
    end
  end

  -- Inspect BlenderRecipes, StatTools, ToyButtonText, Amulets, QuestionBox, and Blender ClientEffect
  if ReplicatedStorage then
    for _, fixedName in ipairs({ "BlenderRecipes", "StatTools", "ToyButtonText", "Amulets", "AmuletTypes" }) do
      local m = ReplicatedStorage:FindFirstChild(fixedName)
      if m then inspectModuleInstance(m, fixedName) end
    end
    local guiF = ReplicatedStorage:FindFirstChild("Gui")
    if guiF then
      local qb = guiF:FindFirstChild("QuestionBox")
      if qb then inspectModuleInstance(qb, "Gui.QuestionBox") end
    end
    local okDesc, desc = pcall(function() return ReplicatedStorage:GetDescendants() end)
    if okDesc and type(desc) == "table" then
      local inspected = 0
      for _, obj in ipairs(desc) do
        if (obj.ClassName == "ModuleScript" or obj.ClassName == "LocalScript") and inspected < 18 then
          local low = string.lower(obj.Name)
          if string.find(low, "blender", 1, true) or string.find(low, "rewardspopup", 1, true)
             or string.find(low, "activatebutton", 1, true) or string.find(low, "moonamulet", 1, true)
             or string.find(low, "questionbox", 1, true) then
            local key = obj.Name
            if not out.modules[key] then
              inspectModuleInstance(obj, key)
              inspected = inspected + 1
            end
          end
        end
      end
    end
  end
  pcall(function()
    local tFolder = workspace and workspace:FindFirstChild("Toys")
    local bToy = tFolder and tFolder:FindFirstChild("Blender")
    local bCli = bToy and bToy:FindFirstChild("ClientEffect")
    if bCli then inspectModuleInstance(bCli, "Blender.ClientEffect") end
  end)

  -- Inspect workspace.Toys
  local keyToySet = {
    ["Moon Amulet Generator"] = true,
    ["Blender"] = true,
    ["Bronze Star Amulet Generator"] = true,
    ["Silver Star Amulet Generator"] = true,
    ["Gold Star Amulet Generator"] = true,
    ["Diamond Star Amulet Generator"] = true,
    ["Supreme Star Amulet Generator"] = true,
    ["Wind Shrine"] = true,
    ["Ant Pass Dispenser"] = true,
    ["Free Ant Pass Dispenser"] = true,
    ["Sticker Stack"] = true,
    ["Wealth Clock"] = true,
    ["Ticket Dispenser"] = true,
  }

  local hrp = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  local toysFolder = workspace and workspace:FindFirstChild("Toys")
  if toysFolder then
    local okT, children = pcall(function() return toysFolder:GetChildren() end)
    if okT and type(children) == "table" then
      for _, toy in ipairs(children) do
        table.insert(out.allToyNames, toy.Name)
        if keyToySet[toy.Name] or string.find(toy.Name, "Amulet", 1, true) or string.find(toy.Name, "Blender", 1, true) then
          local plat = toy:FindFirstChild("Platform")
          local tInfo = {
            name = toy.Name,
            className = toy.ClassName,
            hasPlatform = plat ~= nil,
            platformPos = plat and vec3Tbl(plat.Position) or nil,
            platformSize = plat and vec3Tbl(plat.Size) or nil,
            distFromPlayer = (plat and hrp) and roundNum((plat.Position - hrp.Position).Magnitude) or nil,
            children = {},
            attributes = {},
          }
          pcall(function()
            if type(toy.GetAttributes) == "function" then
              tInfo.attributes = sanitize(toy:GetAttributes(), 2, {})
            end
          end)
          pcall(function()
            for _, c in ipairs(toy:GetChildren()) do
              local item = { name = c.Name, className = c.ClassName }
              if c.ClassName == "StringValue" or c.ClassName == "NumberValue" or c.ClassName == "IntValue" or c.ClassName == "BoolValue" then
                item.value = c.Value
              end
              table.insert(tInfo.children, item)
            end
          end)
          if toyButtonTextFn and LocalPlayer then
            local okB, bTxt, bCol = pcall(toyButtonTextFn, LocalPlayer, toy)
            tInfo.toyButtonTextOk = okB
            if okB then
              tInfo.toyButtonText = tostring(bTxt)
              tInfo.toyButtonColor = tostring(bCol)
            else
              tInfo.toyButtonError = tostring(bTxt)
            end
          end
          out.keyToys[toy.Name] = tInfo
        end
      end
    end
  end
  table.sort(out.allToyNames)
  return out
end)

-- ============================================================================
-- 4. Active PlayerGui Tree & Interactive Controls
-- ============================================================================
runSection("player_gui", function()
  local out = { topLevel = {}, interesting = {} }
  local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
  local sg = pg and pg:FindFirstChild("ScreenGui")
  if not sg then
    out.note = "PlayerGui.ScreenGui not found"
    return out
  end

  local function readGuiNode(obj)
    local rec = {
      name = obj.Name,
      className = obj.ClassName,
    }
    pcall(function() rec.path = obj:GetFullName() end)
    pcall(function() rec.visible = obj.Visible end)
    pcall(function()
      if type(obj.Text) == "string" and #obj.Text > 0 then
        rec.text = (#obj.Text > 160) and string.sub(obj.Text, 1, 160) or obj.Text
      end
    end)
    pcall(function() rec.absPos = vec2Tbl(obj.AbsolutePosition) end)
    pcall(function() rec.absSize = vec2Tbl(obj.AbsoluteSize) end)
    if obj.ClassName == "TextButton" or obj.ClassName == "ImageButton" then
      rec.conns = {
        MouseButton1Click = getConnCount(obj.MouseButton1Click),
        Activated = getConnCount(obj.Activated),
        MouseButton1Down = getConnCount(obj.MouseButton1Down),
      }
    end
    return rec
  end

  local okTop, topCh = pcall(function() return sg:GetChildren() end)
  if okTop and type(topCh) == "table" then
    for _, ch in ipairs(topCh) do
      table.insert(out.topLevel, readGuiNode(ch))
    end
  end

  local interestPats = { "activatebutton", "rewardspopup", "blender", "amulet", "questionbox", "claim", "accept", "keep", "replace", "dialog" }
  local okDesc, desc = pcall(function() return sg:GetDescendants() end)
  if okDesc and type(desc) == "table" then
    for _, obj in ipairs(desc) do
      local low = string.lower(obj.Name)
      local fullLow = ""
      pcall(function() fullLow = string.lower(obj:GetFullName()) end)
      local matched = false
      for _, pat in ipairs(interestPats) do
        if string.find(low, pat, 1, true) or string.find(fullLow, "blender", 1, true) or string.find(fullLow, "rewardspopup", 1, true) or string.find(fullLow, "activatebutton", 1, true) then
          matched = true
          break
        end
      end
      if matched then
        table.insert(out.interesting, readGuiNode(obj))
        if #out.interesting >= 120 then break end
      end
    end
  end

  return out
end)

-- ============================================================================
-- 5. Live ClientStatCache Snapshot (incl. exact BlenderState timing fields!)
-- ============================================================================
runSection("stats", function()
  local csc = nil
  pcall(function()
    local mod = ReplicatedStorage and ReplicatedStorage:FindFirstChild("ClientStatCache")
    if mod then csc = require(mod) end
  end)
  if not csc and _G.__ATLAS and _G.__ATLAS.GameModules then
    csc = _G.__ATLAS.GameModules.ClientStatCache
  end
  if type(csc) ~= "table" or type(csc.Get) ~= "function" then
    return { _note = "ClientStatCache unavailable" }
  end

  local okS, st = pcall(function() return csc:Get() end)
  if not okS or type(st) ~= "table" then
    okS, st = pcall(csc.Get)
  end
  if not okS or type(st) ~= "table" then
    return { _error = "ClientStatCache.Get failed: " .. tostring(st) }
  end

  -- CoreStats from Player if available
  local core = {}
  pcall(function()
    local cs = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
    if cs then
      for _, c in ipairs(cs:GetChildren()) do
        if c.Value ~= nil then core[c.Name] = c.Value end
      end
    end
  end)

  -- BlenderState & exact timing verification
  local statToolsPlaytime = nil
  pcall(function()
    local stMod = ReplicatedStorage and ReplicatedStorage:FindFirstChild("StatTools")
    local loaded = stMod and require(stMod)
    if type(loaded) == "table" and type(loaded.GetTotalPlaytime) == "function" then
      statToolsPlaytime = loaded.GetTotalPlaytime(st, true)
    end
  end)
  local blenderInfo = {
    BlenderState = sanitize(st.BlenderState, 2, {}),
    PlaytimeAtLoad = st.PlaytimeAtLoad,
    PlayTime = st.PlayTime,
    OfflineTime = st.OfflineTime,
    OfflineProgressTime = st.OfflineProgressTime,
    LoadTime = st.LoadTime,
    StatTools_GetTotalPlaytime = statToolsPlaytime,
    Totals_Playtime = type(st.Totals) == "table" and st.Totals.Playtime or nil,
    os_time = os.time(),
  }
  if type(st.BlenderState) == "table" and st.BlenderState.Recipe then
    local startT = tonumber(st.BlenderState.StartTime) or 0
    local offT = tonumber(st.OfflineProgressTime) or tonumber(st.OfflineTime) or 0
    local loadT = tonumber(st.LoadTime) or os.time()
    blenderInfo.computedElapsed = {
      formula_StatTools = (type(statToolsPlaytime) == "number") and (statToolsPlaytime - startT) or nil,
      formula_PlaytimeAtLoad = (tonumber(st.PlaytimeAtLoad) or 0) + offT + (os.time() - loadT) - startT,
      formula_PlayTime = (tonumber(st.PlayTime) or 0) - startT,
      formula_Epoch = os.time() - startT,
    }
  end

  -- Key Eggs / Crafting / Progression currencies
  local keyEggs = {}
  local eggWatch = {
    "Ticket", "MoonCharm", "Stinger", "Gumdrops", "RoyalJelly", "Treat", "StarTreat",
    "Basic", "Silver", "Gold", "Diamond", "Mythic", "Star", "GiftedSilver", "GiftedGold",
    "BlueExtract", "RedExtract", "Oil", "Enzymes", "Glue", "TropicalDrink", "Glitter",
    "SoftWax", "HardWax", "CausticWax", "SwirledWax", "Micro-Converter", "AntPass",
    "Blueberry", "Strawberry", "Pineapple", "SunflowerSeed", "Bitterberry", "Neonberry",
    "MagicBean", "CloudVial", "FieldDice", "SmoothDice", "LoadedDice", "SpiritPetal",
  }
  if type(st.Eggs) == "table" then
    for _, k in ipairs(eggWatch) do
      if st.Eggs[k] ~= nil then keyEggs[k] = st.Eggs[k] end
    end
  end

  -- Hive summary (real BSS Honeycomb stores bee type in cell.Type, legacy/mock may use cell.BT)
  local hiveSummary = { beeCount = 0, levelSum = 0, minLevel = 999, giftedCount = 0, bees = {} }
  if type(st.Honeycomb) == "table" then
    for _, col in pairs(st.Honeycomb) do
      if type(col) == "table" then
        for _, cell in pairs(col) do
          local bt = type(cell) == "table" and (cell.Type or cell.BT) or nil
          if type(bt) == "string" and bt ~= "" then
            hiveSummary.beeCount = hiveSummary.beeCount + 1
            local lv = tonumber(cell.Lvl) or 1
            hiveSummary.levelSum = hiveSummary.levelSum + lv
            if lv < hiveSummary.minLevel then hiveSummary.minLevel = lv end
            if cell.Gifted or cell.G then hiveSummary.giftedCount = hiveSummary.giftedCount + 1 end
            hiveSummary.bees[bt] = (hiveSummary.bees[bt] or 0) + 1
          end
        end
      end
    end
  end
  hiveSummary.avgLevel = hiveSummary.beeCount > 0 and roundNum(hiveSummary.levelSum / hiveSummary.beeCount) or 0
  if hiveSummary.beeCount == 0 then hiveSummary.minLevel = 0 end

  -- Active quests
  local activeQuests = {}
  if type(st.Quests) == "table" and type(st.Quests.Active) == "table" then
    for _, q in ipairs(st.Quests.Active) do
      if type(q) == "table" and q.Name then
        table.insert(activeQuests, q.Name)
      end
    end
  end

  -- Beequips summary
  local bqSummary = {}
  if type(st.Beequips) == "table" then
    for k, v in pairs(st.Beequips) do
      if type(v) == "table" then
        local c = 0
        for _ in pairs(v) do c = c + 1 end
        bqSummary[tostring(k)] = c
      end
    end
  end

  return {
    coreStats = core,
    blender = blenderInfo,
    amulets = sanitize(st.Amulets, 2, {}),
    incomingAmulets = sanitize(st.IncomingAmulets, 2, {}),
    discGiftTypes = sanitize(st.DiscGiftTypes, 2, {}),
    unlockedCells = st.UnlockedCells,
    equipped = sanitize(st.Equipped or st.EquippedAccessories, 2, {}),
    eggs = keyEggs,
    hive = hiveSummary,
    activeQuests = activeQuests,
    beequipsCounts = bqSummary,
    plantersCount = type(st.Planters) == "table" and #st.Planters or 0,
    monsterTimesCount = (function()
      local c = 0
      if type(st.MonsterTimes) == "table" then for _ in pairs(st.MonsterTimes) do c = c + 1 end end
      return c
    end)(),
    topLevelStatKeys = (function()
      local ks = {}
      for k in pairs(st) do table.insert(ks, tostring(k)) end
      table.sort(ks)
      return ks
    end)(),
  }
end)

-- ============================================================================
-- 6. World: Gadgets (Sprinklers!), FlowerZones, Live Monsters, Collectibles
-- ============================================================================
runSection("world", function()
  local out = { gadgets = {}, flowerZones = {}, monsters = {}, collectiblesCount = 0 }

  local gadgets = workspace and workspace:FindFirstChild("Gadgets")
  if gadgets then
    local okG, ch = pcall(function() return gadgets:GetChildren() end)
    if okG and type(ch) == "table" then
      for _, g in ipairs(ch) do
        local rec = { name = g.Name, className = g.ClassName, children = {} }
        pcall(function()
          if g.PrimaryPart then rec.pos = vec3Tbl(g.PrimaryPart.Position)
          elseif g.Position then rec.pos = vec3Tbl(g.Position) end
        end)
        pcall(function()
          if type(g.GetAttributes) == "function" then rec.attributes = sanitize(g:GetAttributes(), 2, {}) end
        end)
        pcall(function()
          for _, c in ipairs(g:GetChildren()) do
            local ci = { name = c.Name, className = c.ClassName }
            if c.ClassName == "StringValue" or c.ClassName == "NumberValue" or c.ClassName == "IntValue" or c.ClassName == "BoolValue" then
              ci.value = c.Value
            elseif c.ClassName == "ObjectValue" then
              ci.value = c.Value and tostring(c.Value.Name) or nil
            end
            table.insert(rec.children, ci)
          end
        end)
        table.insert(out.gadgets, rec)
        if #out.gadgets >= 40 then break end
      end
    end
  end

  local fz = workspace and workspace:FindFirstChild("FlowerZones")
  if fz then
    local okF, ch = pcall(function() return fz:GetChildren() end)
    if okF and type(ch) == "table" then
      for _, f in ipairs(ch) do
        out.flowerZones[f.Name] = {
          pos = vec3Tbl(f.Position),
          size = vec3Tbl(f.Size),
        }
      end
    end
  end

  local mons = workspace and workspace:FindFirstChild("Monsters")
  if mons then
    local okM, ch = pcall(function() return mons:GetChildren() end)
    if okM and type(ch) == "table" then
      for _, m in ipairs(ch) do
        local mHrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        local tgt = m:FindFirstChild("Target")
        local home = m:FindFirstChild("Home")
        table.insert(out.monsters, {
          name = m.Name,
          pos = mHrp and vec3Tbl(mHrp.Position) or nil,
          target = (tgt and tgt.Value) and tostring(tgt.Value.Name) or nil,
          home = (home and home.Value) and tostring(home.Value.Name) or nil,
        })
        if #out.monsters >= 40 then break end
      end
    end
  end

  local coll = workspace and workspace:FindFirstChild("Collectibles")
  if coll then
    pcall(function() out.collectiblesCount = #coll:GetChildren() end)
  end

  return out
end)

-- ============================================================================
-- 7. Navigation Reachability Matrix (Zero Character Movement!)
-- ============================================================================
runSection("nav_reachability", function()
  local atlas = _G.__ATLAS
  local navPos = atlas and atlas.Data and atlas.Data.NavPositions
  local hasNav = (type(navPos) == "table" and next(navPos) ~= nil)

  local function nearestNodeInfo(pos)
    if not (hasNav and pos) then return nil end
    local bestId, bestDist, bestDY = nil, math.huge, 0
    for id, np in pairs(navPos) do
      local d = (np - pos).Magnitude
      if d < bestDist then
        bestDist = d
        bestId = id
        bestDY = pos.Y - np.Y
      end
    end
    return {
      nodeId = bestId,
      dist3D = roundNum(bestDist),
      deltaY = roundNum(bestDY),
      status = (bestDist > 25 or math.abs(bestDY) > 15) and "SKY_OR_OFFGRAPH" or "GROUND_OK",
    }
  end

  local points = {}
  local function probe(label, pos)
    if not pos then return end
    local row = { pos = vec3Tbl(pos) }
    if hasNav then
      row.nav = nearestNodeInfo(pos)
    else
      row.status = (pos.Y > 95) and "HIGH_ELEVATION" or "NORMAL"
    end
    points[label] = row
  end

  pcall(function()
    local hrp = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then probe("PlayerHRP", hrp.Position) end
  end)
  pcall(function()
    if LocalPlayer and LocalPlayer.SpawnPos and LocalPlayer.SpawnPos.Value then
      probe("HiveSpawn", LocalPlayer.SpawnPos.Value.Position)
    end
  end)

  local toysFolder = workspace and workspace:FindFirstChild("Toys")
  if toysFolder then
    for _, tName in ipairs({
      "Moon Amulet Generator", "Blender",
      "Bronze Star Amulet Generator", "Silver Star Amulet Generator",
      "Gold Star Amulet Generator", "Diamond Star Amulet Generator", "Supreme Star Amulet Generator",
      "Wind Shrine", "Ant Pass Dispenser", "Sticker Stack",
    }) do
      local toy = toysFolder:FindFirstChild(tName)
      local plat = toy and toy:FindFirstChild("Platform")
      if plat then probe("Toy:" .. tName, plat.Position) end
    end
  end

  if atlas and atlas.Data and type(atlas.Data.Shops) == "table" then
    for sName, sPos in pairs(atlas.Data.Shops) do
      if typeof and typeof(sPos) == "Vector3" or (type(sPos) == "table" and sPos.X) then
        probe("Shop:" .. tostring(sName), sPos)
      end
    end
  end

  return {
    hasNavGraph = hasNav,
    points = points,
  }
end)

-- ============================================================================
-- 8. Live Script State Snapshot (if loaded)
-- ============================================================================
runSection("live_script", function()
  local a = _G.__ATLAS
  if type(a) ~= "table" then
    return { loaded = false }
  end

  local logTail = {}
  if type(isfile) == "function" and type(readfile) == "function" then
    local okF, exists = pcall(isfile, "atlas1/session.log")
    if okF and exists then
      local okR, raw = pcall(readfile, "atlas1/session.log")
      if okR and type(raw) == "string" then
        local lines = {}
        for line in string.gmatch(raw, "[^\r\n]+") do
          table.insert(lines, line)
        end
        local startIdx = math.max(1, #lines - 39)
        for i = startIdx, #lines do
          table.insert(logTail, lines[i])
        end
      end
    end
  end

  return {
    loaded = true,
    isRunning = a.State and a.State.IsRunning,
    currentField = a.State and a.State.CurrentField,
    lastStatusText = a.State and a.State.LastStatusText,
    lastAutoProgAction = a.State and a.State.LastAutoProgAction,
    farmTelemetry = sanitize(a.State and a.State.FarmTelemetry, 2, {}),
    taskStatus = a.TaskManager and a.TaskManager.status,
    task1 = a.TaskManager and a.TaskManager.task1 and a.TaskManager.task1.name or nil,
    task2 = a.TaskManager and a.TaskManager.task2 and a.TaskManager.task2.name or nil,
    configVars = sanitize(a.Config and a.Config.vars, 2, {}),
    configAutofarm = sanitize(a.Config and a.Config.autofarm, 2, {}),
    configAutoprog = sanitize(a.Config and a.Config.autoprog, 2, {}),
    configCombat = sanitize(a.Config and a.Config.combat, 2, {}),
    sessionLogTail = logTail,
  }
end)

dump.meta.durationSec = roundNum(os.clock() - startClock)

-- ============================================================================
-- 9. Format Human-Readable TXT + Write Files + Clipboard + 4s Toast Banner
-- ============================================================================
local platformTag = (dump.env and dump.env.platform) or "Unknown"
local jsonPath = "bss_dumps/dump_" .. platformTag .. "_" .. tostring(startTime) .. ".json"
local latestJsonPath = "bss_dumps/dump_latest.json"
local latestTxtPath = "bss_dumps/dump_latest.txt"

local function buildReadableSummary()
  local lines = {}
  local function add(s) table.insert(lines, tostring(s)) end
  add("============================================================")
  add("BSS UNIVERSAL DIAGNOSTIC DUMP (" .. platformTag .. ")")
  add("Timestamp: " .. tostring(startTime) .. " | Duration: " .. tostring(dump.meta.durationSec) .. "s | Errors: " .. tostring(#dump.meta.errors))
  add("============================================================")
  if dump.env and not dump.env._error then
    add(string.format("Executor: %s | Touch=%s KB=%s Mouse=%s",
      tostring(dump.env.executor), tostring(dump.env.touchEnabled), tostring(dump.env.keyboardEnabled), tostring(dump.env.mouseEnabled)))
    local capYes, capNo = {}, {}
    for k, v in pairs(dump.env.capabilities or {}) do
      table.insert(v and capYes or capNo, k)
    end
    table.sort(capYes); table.sort(capNo)
    add("Caps ON : " .. table.concat(capYes, ", "))
    add("Caps OFF: " .. table.concat(capNo, ", "))
  end

  if dump.remotes and dump.remotes.keyChecks then
    local rc = {}
    for k, v in pairs(dump.remotes.keyChecks) do
      table.insert(rc, k .. "=" .. tostring(v))
    end
    table.sort(rc)
    add("\n--- REMOTES (" .. tostring(dump.remotes.count or 0) .. ") ---")
    add(table.concat(rc, " | "))
  end

  if dump.stats and dump.stats.blender then
    local b = dump.stats.blender
    add("\n--- BLENDER STATE & TIMING ---")
    add("BlenderState: " .. encodeJson(b.BlenderState))
    add(string.format("PlaytimeAtLoad=%s | OfflineProgressTime=%s | LoadTime=%s | Totals.Playtime=%s | os.time=%s",
      tostring(b.PlaytimeAtLoad), tostring(b.OfflineProgressTime), tostring(b.LoadTime), tostring(b.Totals_Playtime), tostring(b.os_time)))
    if b.computedElapsed then
      add("Computed Elapsed: " .. encodeJson(b.computedElapsed))
    end
  end

  if dump.toys_and_modules and dump.toys_and_modules.keyToys then
    add("\n--- KEY TOYS (AMULETS / BLENDER / SHRINE) ---")
    local tNames = {}
    for k in pairs(dump.toys_and_modules.keyToys) do table.insert(tNames, k) end
    table.sort(tNames)
    for _, k in ipairs(tNames) do
      local t = dump.toys_and_modules.keyToys[k]
      local p = t.platformPos and string.format("(%.1f, %.1f, %.1f)", t.platformPos.x, t.platformPos.y, t.platformPos.z) or "no-plat"
      add(string.format("  %-32s pos=%-22s dist=%-6s btn=%q col=%s",
        k, p, tostring(t.distFromPlayer or "?"), tostring(t.toyButtonText or ""), tostring(t.toyButtonColor or "")))
    end
  end

  if dump.nav_reachability and dump.nav_reachability.points then
    add("\n--- NAV REACHABILITY (OFF-GRAPH / SKY PLATFORMS) ---")
    local pNames = {}
    for k in pairs(dump.nav_reachability.points) do table.insert(pNames, k) end
    table.sort(pNames)
    for _, k in ipairs(pNames) do
      local row = dump.nav_reachability.points[k]
      if row.nav then
        add(string.format("  %-34s [%s] dist3D=%s dY=%s", k, tostring(row.nav.status), tostring(row.nav.dist3D), tostring(row.nav.deltaY)))
      else
        add(string.format("  %-34s [%s] y=%s", k, tostring(row.status), tostring(row.pos and row.pos.y or "?")))
      end
    end
  end

  if dump.world then
    add(string.format("\n--- WORLD: Gadgets=%d | Monsters=%d | Collectibles=%d ---",
      #(dump.world.gadgets or {}), #(dump.world.monsters or {}), tonumber(dump.world.collectiblesCount) or 0))
    for _, g in ipairs(dump.world.gadgets or {}) do
      add("  Gadget: " .. tostring(g.name) .. " (" .. tostring(g.className) .. ") attrs=" .. encodeJson(g.attributes or {}) .. " kids=" .. encodeJson(g.children or {}))
    end
  end

  if dump.player_gui and dump.player_gui.interesting then
    add("\n--- PLAYERGUI INTERESTING NODES (" .. tostring(#dump.player_gui.interesting) .. ") ---")
    for i = 1, math.min(#dump.player_gui.interesting, 40) do
      local n = dump.player_gui.interesting[i]
      add(string.format("  %s [%s] vis=%s txt=%q conns=%s",
        tostring(n.path or n.name), tostring(n.className), tostring(n.visible), tostring(n.text or ""), encodeJson(n.conns or {})))
    end
  end

  if dump.live_script and dump.live_script.loaded then
    add("\n--- LIVE SCRIPT STATE ---")
    add(string.format("Running=%s | Field=%s | Status=%q | t1=%s t2=%s",
      tostring(dump.live_script.isRunning), tostring(dump.live_script.currentField),
      tostring(dump.live_script.lastStatusText or ""), tostring(dump.live_script.task1), tostring(dump.live_script.task2)))
    add("Telemetry: " .. encodeJson(dump.live_script.farmTelemetry))
  end

  if #dump.meta.errors > 0 then
    add("\n--- SECTION ERRORS ---")
    for _, e in ipairs(dump.meta.errors) do add("  " .. e) end
  end

  return table.concat(lines, "\n")
end

local jsonStr = encodeJson(dump)
local txtStr = buildReadableSummary()

local savedFiles = {}
if type(writefile) == "function" then
  if type(makefolder) == "function" then
    local needDir = true
    if type(isfolder) == "function" then
      local okF, ex = pcall(isfolder, "bss_dumps")
      if okF and ex then needDir = false end
    end
    if needDir then pcall(makefolder, "bss_dumps") end
  end
  local ok1 = pcall(writefile, jsonPath, jsonStr)
  if ok1 then table.insert(savedFiles, jsonPath) end
  local ok2 = pcall(writefile, latestJsonPath, jsonStr)
  if ok2 then table.insert(savedFiles, latestJsonPath) end
  local ok3 = pcall(writefile, latestTxtPath, txtStr)
  if ok3 then table.insert(savedFiles, latestTxtPath) end
end

local clipFn = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or nil
if clipFn then
  if #savedFiles > 0 then
    pcall(clipFn, txtStr)
  else
    pcall(clipFn, jsonStr)
  end
end

print("[BSS Dumper] Done in " .. tostring(dump.meta.durationSec) .. "s | Platform=" .. platformTag
  .. " | Saved=" .. (#savedFiles > 0 and table.concat(savedFiles, ", ") or "clipboard-only")
  .. " | JSON=" .. tostring(#jsonStr) .. "B | TXT=" .. tostring(#txtStr) .. "B")

-- 4-second auto-dismissing visual toast banner (PC & Mobile friendly, zero leftover threads)
pcall(function()
  local parentGui = nil
  if type(gethui) == "function" then
    local okH, h = pcall(gethui)
    if okH and h then parentGui = h end
  end
  if not parentGui then parentGui = CoreGui end
  if not parentGui and LocalPlayer then parentGui = LocalPlayer:FindFirstChild("PlayerGui") end
  if not parentGui then return end

  local sg = Instance.new("ScreenGui")
  sg.Name = "BSSUniversalDumpToast"
  sg.ResetOnSpawn = false
  sg.Parent = parentGui

  local frame = Instance.new("Frame")
  frame.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
  frame.BorderSizePixel = 0
  frame.AnchorPoint = Vector2.new(0.5, 0)
  frame.Position = UDim2.new(0.5, 0, 0, 18)
  frame.Size = UDim2.fromOffset(320, 52)
  frame.Parent = sg
  local cr = Instance.new("UICorner")
  cr.CornerRadius = UDim.new(0, 8)
  cr.Parent = frame
  local st = Instance.new("UIStroke")
  st.Color = Color3.fromRGB(72, 206, 130)
  st.Thickness = 1.5
  st.Parent = frame

  local lbl = Instance.new("TextLabel")
  lbl.BackgroundTransparency = 1
  lbl.Font = Enum.Font.GothamBold
  lbl.TextSize = 12
  lbl.TextColor3 = Color3.fromRGB(235, 245, 255)
  lbl.TextWrapped = true
  lbl.Position = UDim2.fromOffset(10, 6)
  lbl.Size = UDim2.new(1, -20, 1, -12)
  lbl.Text = string.format("BSS Dump Saved (%s • %.1fs)\n%s",
    platformTag, dump.meta.durationSec or 0,
    #savedFiles > 0 and latestTxtPath or "Copied to clipboard")
  lbl.Parent = frame

  if type(task) == "table" and type(task.delay) == "function" then
    task.delay(4, function()
      pcall(function() sg:Destroy() end)
    end)
  else
    pcall(function() sg:Destroy() end)
  end
end)

return dump
