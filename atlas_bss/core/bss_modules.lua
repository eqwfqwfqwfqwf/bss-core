-- ============================================================================
-- Atlas BSS :: core/bss_modules.lua
-- All 63 Bee Swarm Simulator ReplicatedStorage requires, FormatNumber, HttpRequest, DeepCopy & Managers
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local function getUpv(fn, idx)
    if _RT and _RT.getUpvalue then
      return _RT.getUpvalue(fn, idx)
    end
    if type(debug) == "table" and type(debug.getupvalue) == "function" then
      local ok, res = pcall(debug.getupvalue, fn, idx)
      if ok then return res end
    end
    return nil
  end
  local function safeGetUpv(fn, idx)
    local v = getUpv(fn, idx)
    return v ~= nil and v or {}
  end
  local function safeModTable(upvFn, upvIdx, fallbackFn, mod)
    local v = getUpv(upvFn, upvIdx)
    if type(v) == "table" and (next(v) ~= nil or getmetatable(v) ~= nil) then
      return v
    end
    if type(fallbackFn) == "function" then
      local ok, res = pcall(fallbackFn)
      if ok and type(res) == "table" and (next(res) ~= nil or mod == nil) then
        return res
      end
      if mod ~= nil then
        local ok2, res2 = pcall(fallbackFn, mod)
        if ok2 and type(res2) == "table" then
          return res2
        end
      end
      if ok and type(res) == "table" then
        return res
      end
    end
    return {}
  end
  local function safeModProxy(upvFn, upvIdx, getterFn, mod)
    local v = getUpv(upvFn, upvIdx)
    if type(v) == "table" and (next(v) ~= nil or getmetatable(v) ~= nil) then
      return v
    end
    if type(getterFn) ~= "function" then
      return {}
    end
    return setmetatable({}, {
      __index = function(self, k)
        if k == nil then
          return nil
        end
        local ok, res = pcall(getterFn, k)
        if ok and res ~= nil then
          rawset(self, k, res)
          return res
        end
        if mod ~= nil then
          local ok2, res2 = pcall(getterFn, mod, k)
          if ok2 and res2 ~= nil then
            rawset(self, k, res2)
            return res2
          end
        end
        return nil
      end,
    })
  end
  local function safeMod(mod, methodName, idx, isProxy)
    local fn = type(mod) == "table" and mod[methodName] or nil
    if isProxy then
      return safeModProxy(fn, idx, fn, mod)
    end
    return safeModTable(fn, idx, fn, mod)
  end
  local function safeLvlToBond(beeStatsMod)
    local fn = type(beeStatsMod) == "table" and beeStatsMod.LvlToTotalBond or nil
    local v = getUpv(fn, 1)
    if type(v) == "table" and next(v) ~= nil then
      return v
    end
    local tbl = {}
    if type(fn) == "function" then
      for lvl = 1, 25 do
        local ok, res = pcall(fn, lvl)
        if not (ok and type(res) == "number") and beeStatsMod ~= nil then
          ok, res = pcall(fn, beeStatsMod, lvl)
        end
        if ok and type(res) == "number" then
          tbl[lvl] = res
        end
      end
    end
    return tbl
  end
  local function safeReq(getter)
    local ok, res = pcall(getter)
    if ok then
      return res
    end
    return nil
  end
  local function safeField(tbl, key)
    if type(tbl) == "table" then
      return tbl[key]
    end
    return nil
  end

  local v7
  if Atlas.Player.WaitForAliveCharacter and not (Atlas.Player.Character and Atlas.Player.Character:FindFirstChild("Humanoid") and Atlas.Player.Character:FindFirstChild("HumanoidRootPart")) then
    Atlas.Player.WaitForAliveCharacter(15)
  end
  if Atlas.Player.Character then
    Atlas.Player.Humanoid = Atlas.Player.Character:FindFirstChild("Humanoid") or Atlas.Player.Character:WaitForChild("Humanoid", 15)
    Atlas.Player.HRP = Atlas.Player.Character:FindFirstChild("HumanoidRootPart") or Atlas.Player.Character:WaitForChild("HumanoidRootPart", 15)
  end
  local NUM_SUFFIXES = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }
  Atlas.Utils.FormatNumber = function(p1)
    if type(p1) ~= "number" or p1 ~= p1 then
      return "0"
    end
    if p1 == math.huge then
      return "inf"
    elseif p1 == -math.huge then
      return "-inf"
    end
    local rounded = math.round(p1)
    if rounded == 0 then
      return "0"
    end
    local isNeg = rounded < 0
    local mag = math.abs(rounded)
    if mag < 1000 then
      return isNeg and ("-" .. tostring(mag)) or tostring(mag)
    end
    local idx = 0
    local maxIdx = #NUM_SUFFIXES
    while mag >= 1000 and idx < maxIdx do
      idx = idx + 1
      mag = mag / 1000
    end
    local trimmed = math.floor(mag * 100) / 100
    local out = trimmed .. (NUM_SUFFIXES[idx] or "?")
    return isNeg and ("-" .. out) or out
  end
  Atlas.Utils.WaitUntil = function(p1, p2)
    if type(p1) ~= "table" then
      return nil
    end
    for i = #p1, 1, -1 do
      if p1[i] == p2 then
        return true
      end
    end
    return nil
  end
  local function logConsoleError(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.error) == "function" then
      pcall(Atlas.UI.Console.error, ...)
    end
  end
  Atlas.Utils.HttpRequestRaw = function(p1)
    if type(p1) ~= "table" or type(p1.Url) ~= "string" then
      return { ok = false, status = 0, body = nil, headers = nil, err = "Invalid request payload" }
    end
    local url = p1.Url
    if string.find(url, "[%c]") or not (string.sub(url, 1, 8) == "https://" or string.sub(url, 1, 7) == "http://") then
      return { ok = false, status = 0, body = nil, headers = nil, err = "Blocked invalid URL scheme" }
    end
    local reqFn = request or http_request or (type(syn) == "table" and syn.request) or (type(http) == "table" and http.request)
    if type(reqFn) ~= "function" then
      return { ok = false, status = 0, body = nil, headers = nil, err = "No HTTP request function available" }
    end
    local ok, resp = pcall(reqFn, p1)
    if not ok then
      return { ok = false, status = 0, body = nil, headers = nil, err = tostring(resp) }
    end
    if type(resp) ~= "table" then
      return { ok = false, status = 0, body = nil, headers = nil, err = "Non-table HTTP response" }
    end
    local status = tonumber(resp.StatusCode) or 0
    local isSuccess = (resp.Success == true and status >= 200 and status < 300)
      or (resp.Success == nil and status >= 200 and status < 300)
    return {
      ok = isSuccess,
      status = status,
      body = resp.Body,
      headers = resp.Headers,
      err = isSuccess and nil or tostring(resp.StatusMessage or resp.Body or ("HTTP " .. tostring(status))),
    }
  end

  Atlas.Utils.HttpRequest = function(p1, p2)
    if type(p1) ~= "table" or type(p1.Url) ~= "string" then
      logConsoleError(p2 or "[HttpRequest]", "Invalid request payload")
      return nil
    end
    local url = p1.Url
    if string.find(url, "[%c]") or not (string.sub(url, 1, 8) == "https://" or string.sub(url, 1, 7) == "http://") then
      logConsoleError(p2 or "[HttpRequest]", "Blocked invalid URL scheme")
      return nil
    end
    local reqFn = request or http_request or (type(syn) == "table" and syn.request) or (type(http) == "table" and http.request)
    if type(reqFn) ~= "function" then
      logConsoleError(p2 or "[HttpRequest]", "No HTTP request function available")
      return nil
    end
    local ok, resp = pcall(reqFn, p1)
    if not ok then
      logConsoleError(resp)
      return nil
    end
    if type(resp) ~= "table" then
      return nil
    end
    if resp.Success and (resp.StatusCode == 200 or resp.StatusCode == 204) then
      return resp.Body, resp.StatusCode
    end
    if p2 then
      local headers = type(resp.Headers) == "table" and resp.Headers or nil
      local ct = headers and (headers["Content-Type"] or headers["content-type"])
      if type(ct) == "string" and string.find(ct, "text/html", 1, true) then
        logConsoleError(p2, resp.StatusCode)
      else
        logConsoleError(p2, resp.StatusCode, "-", resp.Body or resp.StatusMessage)
      end
    end
    return nil
  end
  local function deepCopyImpl(src, seen)
    if type(src) ~= "table" then
      return src
    end
    if seen[src] then
      return seen[src]
    end
    local copy = {}
    seen[src] = copy
    for k, v in pairs(src) do
      copy[k] = (type(v) == "table") and deepCopyImpl(v, seen) or v
    end
    return copy
  end
  Atlas.Utils.DeepCopy = function(p1)
    if type(p1) ~= "table" then
      return p1
    end
    return deepCopyImpl(p1, {})
  end
  Atlas.ThreadManager = {
    list = {},
    Add = function(p1, p2, p3, ...)
      if type(p3) ~= "function" then
        return
      end
      if p2 ~= nil and p1.list[p2] then
        p1:Cancel(p2)
      end
      local finished = false
      local spawnedCo = nil
      local function runner(...)
        local selfCo = coroutine.running()
        spawnedCo = selfCo
        if p2 ~= nil then
          p1.list[p2] = selfCo
        end
        local ok, res = pcall(p3, ...)
        finished = true
        if p2 ~= nil and p1.list[p2] == selfCo then
          p1.list[p2] = nil
        end
        if p2 == "farm" and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
          pcall(Atlas.UI.Console.fileLog, "Farm", "farm thread ended: ok=" .. tostring(ok) .. " err=" .. tostring(res))
        end
        if not ok then
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
            pcall(Atlas.UI.Console.error, res)
          else
            warn(res)
          end
        end
      end
      local co = task.spawn(runner, ...)
      if p2 ~= nil and not finished and co and (type(co) ~= "thread" or coroutine.status(co) ~= "dead") then
        if p1.list[p2] == nil or p1.list[p2] == spawnedCo then
          p1.list[p2] = co
        end
      end
    end,
    Get = function(p1, p2)
      if p2 == nil then
        return nil
      end
      return p1.list[p2]
    end,
    Cancel = function(p1, p2)
      if p2 == nil then
        return
      end
      local co = p1.list[p2]
      if co then
        p1.list[p2] = nil
        pcall(task.cancel, co)
      end
    end,
    Clear = function(p1)
      local keys = {}
      for k in pairs(p1.list) do
        table.insert(keys, k)
      end
      for _, k in ipairs(keys) do
        p1:Cancel(k)
      end
    end,
  }
  Atlas.ConnectionManager = {
    list = {},
    Add = function(p1, p2, p3)
      if p2 == nil then
        return
      end
      local prev = p1.list[p2]
      if prev and prev ~= p3 then
        pcall(prev.Disconnect, prev)
      end
      p1.list[p2] = p3
    end,
    Get = function(p1, p2)
      if p2 == nil then
        return nil
      end
      return p1.list[p2]
    end,
  }
  _R[73] = bit32.bxor(_R[177], 417982608)
  Atlas.ConnectionManager.Cancel = function(p1, p2)
    if p2 == nil then
      return
    end
    local conn = p1.list[p2]
    if conn then
      p1.list[p2] = nil
      pcall(conn.Disconnect, conn)
    end
  end
  Atlas.ConnectionManager.Clear = function(p1)
    local keys = {}
    for k in pairs(p1.list) do
      table.insert(keys, k)
    end
    for _, k in ipairs(keys) do
      p1:Cancel(k)
    end
  end
  if Atlas.State and Atlas.State._pendingGuiRefsConn then
    Atlas.ConnectionManager:Add("guirefs_lazy", Atlas.State._pendingGuiRefsConn)
    Atlas.State._pendingGuiRefsConn = nil
  end
  local rs = Atlas.Services.ReplicatedStorage
  local _bqTypesMod = safeReq(function() return require(rs.Beequips.BeequipTypes) end)
  local _hivesMod = safeReq(function() return require(rs.Activatables.Hives) end)
  local _toysMod = safeReq(function() return require(rs.Activatables.Toys) end)
  local _npcsMod = safeReq(function() return require(rs.NPCs) end)
  local _questsMod = safeReq(function() return require(rs.Quests) end)
  local _amuletsMod = safeReq(function() return require(rs.Amulets) end)
  local _beeMutMod = safeReq(function() return require(rs.BeeStats.BeeMutations) end)
  local _flyingEntMod = safeReq(function() return require(rs.LocalFlyingEntity) end)
  local _npcTypesTbl = safeMod(_npcsMod, "Get", 1, true)
  if type(_npcTypesTbl) == "table" and next(_npcTypesTbl) == nil and getmetatable(_npcTypesTbl) ~= nil then
    -- Pre-seed NPCTypes on mobile/Android executors lacking debug.getupvalue so pairs(NPCTypes) works
    local npcsFolder = workspace and workspace:FindFirstChild("NPCs")
    if npcsFolder and type(npcsFolder.GetChildren) == "function" then
      local okCh, children = pcall(npcsFolder.GetChildren, npcsFolder)
      if okCh and type(children) == "table" then
        for _, ch in ipairs(children) do
          if ch and type(ch.Name) == "string" then
            local _ = _npcTypesTbl[ch.Name]
          end
        end
      end
    end
    for _, knownNpc in ipairs({
      "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear", "Gummy Bear", "Gummy Bear 2",
      "Honey Bee", "Mother Bear", "Onett", "Panda Bear", "Polar Bear", "Riley Bee",
      "Robo Bear", "Science Bear", "Spirit Bear", "Stick Bug", "Wind Shrine", "Bubble Bee Man 6", "Bee Bear"
    }) do
      local _ = _npcTypesTbl[knownNpc]
    end
  end
  Atlas.Modules = {
    Hives = safeField(_hivesMod, "ButtonEffect"),
    HivesText = safeField(_hivesMod, "ButtonText"),
    NPCsButton = safeField(safeReq(function() return require(rs.Activatables.NPCs) end), "ButtonEffect"),
    Shops = safeField(safeReq(function() return require(rs.Activatables.Shops) end), "ButtonEffect"),
    Toys = safeField(_toysMod, "ButtonEffect"),
    LocalCollect = safeField(safeReq(function() return require(rs.Collectors.LocalCollect) end), "Run"),
    StatModifiers = safeReq(function() return require(rs.StatModifiers) end),
    StatTools = safeReq(function() return require(rs.StatTools) end),
    StatReqs = safeField(safeReq(function() return require(rs.StatReqs) end), "Check"),
    StickerStack = safeReq(function() return require(rs.StickerStack) end),
    StickerStackMachine = safeReq(function() return require(rs.StickerStack.StickerStackMachine) end),
    CyclingShopTools = safeReq(function() return require(rs.ShopTools.CyclingShopTools) end),
    Badges = safeReq(function() return require(rs.Badges) end),
    NPCs = _npcsMod,
    Quests = _questsMod,
    ItemPackages = safeReq(function() return require(rs.ItemPackages) end),
    GateManager = safeField(safeReq(function() return require(rs.GateManager) end), "UpdateGateColors"),
    RoboBearGuiClose = safeField(safeReq(function() return require(rs.Gui.RoboBearGui) end), "ClosePromptBox"),
    CameraTools = safeReq(function() return require(rs.CameraTools) end),
    CameraCutScenes = safeField(safeReq(function() return require(rs.CameraTools.CameraCutScenes) end), "ZoomDisplay"),
    MemoryMatch = safeField(safeReq(function() return require(rs.Gui.MemoryMatch) end), "RegisterTileSelected"),
    MemoryMatchManager = safeField(safeReq(function() return require(rs.MemoryMatchManager) end), "SetActiveGame"),
    RewardsPopUp = safeReq(function() return require(rs.Gui.RewardsPopUp) end),
    Amulets = safeField(_amuletsMod, "ModsDescription"),
    BeeMutations = safeField(_beeMutMod, "Description"),
    Buffs = safeReq(function() return require(rs.Buffs) end),
    RBCUpgradeTypes = safeMod(safeReq(function() return require(rs.RBCUpgrades) end), "GetUpgrades", 2),
    MemoryMatchGameTypes = safeReq(function() return require(rs.MemoryMatchGameTypes) end),
    WaxTypes = safeMod(safeReq(function() return require(rs.WaxTypes) end), "ByID", 1, true),
    BlenderRecipes = safeMod(safeReq(function() return require(rs.BlenderRecipes) end), "Get", 1, true),
    StickerTypes = safeMod(safeReq(function() return require(rs.Stickers.StickerTypes) end), "GetTypes", 1),
    CosmeticTypes = safeMod(safeReq(function() return require(rs.CosmeticTypes) end), "GetTypes", 1),
    AmuletTypes = safeMod(_amuletsMod, "GetTypeDef", 1, true),
    NPCTypes = _npcTypesTbl,
    QuestTypes = safeMod(_questsMod, "Get", 1, true),
    TaskTypes = safeMod(_questsMod, "GetTaskTypes", 1),
    FlyingEntities = safeGetUpv(safeField(_flyingEntMod, "Destroy"), 3),
    FlyingEntitiesRaw = safeGetUpv(safeField(_flyingEntMod, "new"), 1),
    PlanterTypes = safeMod(safeReq(function() return require(rs.PlanterTypes) end), "GetTypes", 1),
    MonsterTypes = safeMod(safeReq(function() return require(rs.MonsterTypes) end), "GetTypes", 1),
    LvlToBond = safeLvlToBond(safeReq(function() return require(rs.BeeStats) end)),
    HiddenStickers = safeGetUpv(safeField(safeReq(function() return require(rs.Stickers.HiddenStickers) end), "ClientInit"), 1),
    BeeMutationTypes = safeMod(_beeMutMod, "GetMutationTypes", 1),
    BeeStatModsTypes = safeMod(safeReq(function() return require(rs.BeeStats.BeeStatMods) end), "GetTypes", 1),
    BeequipTypes = safeMod(_bqTypesMod, "GetTypes", 1),
    EggTypes = safeMod(safeReq(function() return require(rs.EggTypes) end), "GetTypes", 1),
    BeeTypes = safeMod(safeReq(function() return require(rs.BeeTypes) end), "GetTypes", 1),
  }
  Atlas.GameModules.ClientStatCache = safeReq(function() return require(rs.ClientStatCache) end)
  Atlas.GameModules.BuffTile = safeReq(function() return require(rs.Gui.TileDisplay.BuffTile) end)
  Atlas.GameModules.ClientMonsterTools = safeReq(function() return require(rs.ClientMonsterTools) end)
  Atlas.GameModules.CheckNearbyPlanters = safeField(safeReq(function() return require(rs.LocalPlanters) end), "CheckForNearbyHarvestablePlanters")
  Atlas.GameModules.ToyButtonText = safeField(_toysMod, "ButtonText")
  Atlas.GameModules.BeequipTypesMod = _bqTypesMod
  do
    local modCE = safeReq(function() return require(rs.Beequips.BeequipCaseEntry) end)
    if type(modCE) == "table" then
      Atlas.GameModules.BeequipCaseEntry = modCE
    end
    local modBF = safeReq(function() return require(rs.Beequips.BeequipFile) end)
    if type(modBF) == "table" then
      Atlas.GameModules.BeequipFile = modBF
    end
    local modBQ = safeReq(function() return require(rs.Beequips) end)
    if type(modBQ) == "table" then
      Atlas.GameModules.BeequipsMod = modBQ
    end
  end
  do
    local okBm, isBm = pcall(function()
      local rf = Atlas.Services.GetService("ReplicatedFirst")
      local bmVal = rf and (rf:FindFirstChild("IsBeesmas") or rf.IsBeesmas)
      return bmVal and bmVal.Value == true
    end)
    Atlas.State.IsBeesmas = (okBm and isBm == true) or false
  end
  local function describeClientStatCaller(fn)
    local fnDesc = tostring(fn)
    if type(fn) == "function" and type(debug) == "table" and type(debug.info) == "function" then
      local okF, s, l, n = pcall(debug.info, fn, "sln")
      if okF and s then
        fnDesc = string.format("%s:%s (%s)", tostring(s), tostring(l), tostring(n or "?"))
      end
    end
    local callerDesc = "?"
    if type(debug) == "table" and type(debug.info) == "function" then
      local okSelf, selfSrc = pcall(debug.info, 2, "s")
      local fallbackDesc
      for lvl = 4, 10 do
        local okC, s, l, n = pcall(debug.info, lvl, "sln")
        if not okC or not s then
          break
        end
        if s ~= "[C]" then
          local desc = string.format("%s:%s (%s)", tostring(s), tostring(l), tostring(n or "?"))
          if not fallbackDesc then
            fallbackDesc = desc
          end
          if (not okSelf or s ~= selfSrc) and not string.find(tostring(s), "core/bss_modules.lua", 1, true) then
            callerDesc = desc
            break
          end
        end
      end
      if callerDesc == "?" and fallbackDesc then
        callerDesc = fallbackDesc
      end
    end
    return fnDesc, callerDesc
  end
  Atlas.Events = rs.Events
  v7 = function(p1, ...)
    if not Atlas.State or Atlas.State.SyncCounter == nil then
      return nil
    end
    local callArgs = table.pack(...)
    local v9, v10, v12, v14
    Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
    v14 = Atlas.State.SyncCounter
    local function v3()
      if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local okId, curId = pcall(getthreadidentity)
        if okId and type(curId) == "number" and curId < 7 then
          pcall(setthreadidentity, 8)
        end
      end
      local packed = table.pack(pcall(p1, table.unpack(callArgs, 1, callArgs.n)))
      v9 = packed[1]
      v10 = v9 and packed or packed[2]
      v12 = true
      if Atlas.ThreadManager and Atlas.ThreadManager.list and Atlas.ThreadManager.list[v14] == coroutine.running() then
        Atlas.ThreadManager.list[v14] = nil
      end
    end
    local co = task.spawn(v3)
    if not v12 then
      if Atlas.ThreadManager and Atlas.ThreadManager.list then
        Atlas.ThreadManager.list[v14] = co
      end
      local cscStart = os.clock()
      while not v12 do
        if not Atlas.State or Atlas.State.SyncCounter == nil or not Atlas.ThreadManager then
          if type(co) == "thread" then
            pcall(task.cancel, co)
          end
          return nil
        end
        if type(co) == "thread" and coroutine.status(co) == "dead" then
          Atlas.ThreadManager.list[v14] = nil
          local fnDesc, callerDesc = describeClientStatCaller(p1)
          local msg = "[Atlas.ClientStatCache] child thread died (Script timeout/cancel) calling " .. fnDesc .. " from " .. callerDesc
          warn(msg)
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
            pcall(Atlas.UI.Console.error, msg)
          end
          error(msg)
        end
        if (os.clock() - cscStart) > 15 then
          if type(co) == "thread" then
            pcall(task.cancel, co)
          end
          Atlas.ThreadManager.list[v14] = nil
          local fnDesc, callerDesc = describeClientStatCaller(p1)
          local msg = "[Atlas.ClientStatCache] timeout (>15s) calling " .. fnDesc .. " from " .. callerDesc
          warn(msg)
          if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
            pcall(Atlas.Telemetry.Emit, "csc_timeout", "error", { fn = fnDesc, caller = callerDesc }, "csc:" .. tostring(fnDesc))
          end
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
            pcall(Atlas.UI.Console.warn, msg)
          end
          error(msg)
        end
        task.wait()
      end
      if Atlas.ThreadManager and Atlas.ThreadManager.list then
        Atlas.ThreadManager.list[v14] = nil
      end
    end
    if not v9 then
      error(v10)
    end
    if type(v10) == "table" then
      return table.unpack(v10, 2, v10.n)
    end
    return v10
  end
  Atlas.ClientStatCache = (_RT and _RT.newCClosure) and _RT.newCClosure(v7) or (type(newcclosure) == "function" and newcclosure(v7) or v7)
  local hasIntrospect = (_RT and _RT.hasGetUpvalue and _RT.hasGetUpvalue()) or type(getconnections) == "function" or type(get_signal_cons) == "function"
  for _ = 1, 5 do
    local cscMod = Atlas.GameModules.ClientStatCache
    local okUpd, updRes = false, nil
    if cscMod and type(cscMod.Update) == "function" then
      okUpd, updRes = pcall(Atlas.ClientStatCache, cscMod.Update, cscMod)
      if not (okUpd and updRes) then
        okUpd, updRes = pcall(Atlas.ClientStatCache, cscMod.Update)
      end
    end
    if okUpd and updRes then
      if not hasIntrospect then
        break
      end
      local plantersReady = (not (_RT and _RT.hasGetUpvalue and _RT.hasGetUpvalue()))
        or type(getUpv(Atlas.GameModules.CheckNearbyPlanters, 1)) == "table"
      local hasDlgConn = true
      if type(getconnections) == "function" or type(get_signal_cons) == "function" then
        hasDlgConn = false
        local _dlg = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
        local _btnOv = _dlg and _dlg:FindFirstChild("ButtonOverlay")
        if _btnOv then
          local okSig, clickSig = pcall(function() return _btnOv.MouseButton1Click end)
          if okSig and clickSig then
            local dlgConns = _RT and _RT.getConnections and _RT.getConnections(clickSig) or {}
            hasDlgConn = type(dlgConns) == "table" and dlgConns[1] ~= nil and dlgConns[1].Function ~= nil
          end
        end
      end
      if plantersReady and hasDlgConn then
        break
      end
    end
    task.wait(0.1)
  end
  return
end
