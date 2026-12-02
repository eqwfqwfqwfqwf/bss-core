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
  local function safeModTable(upvFn, upvIdx, fallbackFn)
    local v = getUpv(upvFn, upvIdx)
    if type(v) == "table" and (next(v) ~= nil or getmetatable(v) ~= nil) then
      return v
    end
    if type(fallbackFn) == "function" then
      local ok, res = pcall(fallbackFn)
      if ok and type(res) == "table" then
        return res
      end
    end
    return {}
  end
  local function safeModProxy(upvFn, upvIdx, getterFn)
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
        return nil
      end,
    })
  end
  local function safeMod(mod, methodName, idx, isProxy)
    local fn = type(mod) == "table" and mod[methodName] or nil
    if isProxy then
      return safeModProxy(fn, idx, fn)
    end
    return safeModTable(fn, idx, fn)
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
        if ok and type(res) == "number" then
          tbl[lvl] = res
        end
      end
    end
    return tbl
  end

  local v7, v8
  if Atlas.Player.WaitForAliveCharacter and not (Atlas.Player.Character and Atlas.Player.Character:FindFirstChild("Humanoid") and Atlas.Player.Character:FindFirstChild("HumanoidRootPart")) then
    Atlas.Player.WaitForAliveCharacter(15)
  end
  if Atlas.Player.Character then
    Atlas.Player.Humanoid = Atlas.Player.Character:FindFirstChild("Humanoid") or Atlas.Player.Character:WaitForChild("Humanoid", 15)
    Atlas.Player.HRP = Atlas.Player.Character:FindFirstChild("HumanoidRootPart") or Atlas.Player.Character:WaitForChild("HumanoidRootPart", 15)
  end
  Atlas.Utils.FormatNumber = function(p1)
    local v4, v5, v6, v7, v16, v18
    v4 = math.round(p1)
    if v4 ~= 0 then
      v16 = v4 < 0
      v18 = math.abs(v4)
      if v18 < 1000 then
        return tostring(v18)
      else
        v4 = {
          "k",
          "M",
          "B",
          "T",
          "Qd",
          "Qn",
          "Sx",
          "Sp",
          "O",
          "N",
        }
        v5 = 0
        v6 = ""
        if 999 < v18 then
          while true do
            v5 = v5 + 1
            v18 = v18 / 1000
            v7 = math.floor(v18 * 100) / 100
            p1 = v4[v5]
            if not p1 then
              p1 = "?"
            end
            v6 = v7 .. p1
            if 999 < v18 then
              continue
            end
            break
          end
        end
        if v16 then
          v4 = "-" .. v6
          if v4 then
            return v4
          end
        end
        return v6
      end
    else
      return "0"
    end
  end
  Atlas.Utils.WaitUntil = function(p1, p2)
    local i
    for i = #p1, 1, -1 do
      if p1[i] == p2 then
        return true
      end
    end
    return
  end
  Atlas.Utils.HttpRequest = function(p1, p2)
    local v1, v2, v3, v5, v21, v22
    v1 = pcall
    v2 = request
    if not v2 then
      v2 = http_request
    end
    v21, v22 = v1(v2, p1)
    if v21 then
      if v22 then
        if v22.Success then
          if v22.StatusCode ~= 200 then
            if v22.StatusCode == 204 then
              if v21 then
                if v22 then
                  return v22.Body, v22.StatusCode
                else
                  return
                end
              else
                Atlas.UI.Console.error(v22)
                return
              end
            end
          elseif v21 then
            if v22 then
              return v22.Body, v22.StatusCode
            else
              return
            end
          else
            Atlas.UI.Console.error(v22)
            return
          end
        end
        if p2 then
          if v22.Headers and (v22.Headers["Content-Type"] and string.find(v22.Headers["Content-Type"], "text/html", 1, true)) then
            if p2 then
              Atlas.UI.Console.error(p2, v22.StatusCode)
              return
            end
          else
            v1 = Atlas.UI.Console.error
            v3 = v22.StatusCode
            v5 = v22.Body
            if not v5 then
              v5 = v22.StatusMessage
            end
            v1(p2, v3, "-", v5)
            return
          end
        end
        return
      end
      if v21 then
        if v22 then
          return v22.Body, v22.StatusCode
        else
          return
        end
      end
    end
    Atlas.UI.Console.error(v22)
    return
  end
  Atlas.Utils.DeepCopy = function(p1)
    local k, v, v5
    v5 = {}
    for k, v in pairs(p1) do
      if type(v) ~= "table" then
        v5[k] = v
      else
        v5[k] = Atlas.Utils.DeepCopy(v)
      end
    end
    return v5
  end
  Atlas.ThreadManager = {
    list = {},
    Add = function(p1, p2, p3)
      local v2, v3
      if p2 ~= nil and p1.list[p2] then
        p1:Cancel(p2)
      end
      v3 = function(...)
        local selfCo = coroutine.running()
        local varargs = table.pack(...)
        local ok, res
        ok, res = pcall(p3, table.unpack(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n))
        if p1.list[p2] == selfCo then
          p1.list[p2] = nil
        end
        if p2 == "farm" and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
          Atlas.UI.Console.fileLog("Farm", "farm thread ended: ok=" .. tostring(ok) .. " err=" .. tostring(res))
        end
        if ok then
          return
        else
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
            Atlas.UI.Console.error(res)
          else
            warn(res)
          end
          return
        end
      end
      v2 = task.spawn(v3)
      if v2 then
        if coroutine.status(v2) ~= "dead" then
          p1.list[p2] = v2
          return
        else
          return
        end
      else
        return
      end
    end,
    Get = function(p1, p2)
      return p1.list[p2]
    end,
    Cancel = function(p1, p2)
      local v1, v4
      v1 = p1.list[p2]
      if v1 then
        v4 = function()
          task.cancel(v1)
          return
        end
        pcall(v4)
        p1.list[p2] = nil
        return
      else
        return
      end
    end,
  }
  Atlas.ConnectionManager = {
    list = {},
    Add = function(p1, p2, p3)
      local v1, v4
      v1 = p1.list[p2]
      if v1 and v1 ~= p3 then
        v4 = function()
          v1:Disconnect()
          return
        end
        pcall(v4)
      end
      p1.list[p2] = p3
      return
    end,
    Get = function(p1, p2)
      return p1.list[p2]
    end,
  }
  _R[73] = bit32.bxor(_R[177], 417982608)
  Atlas.ConnectionManager.Cancel = function(p1, p2)
    local v1, v5
    v1 = p1.list[p2]
    if v1 then
      v5 = function()
        v1:Disconnect()
        return
      end
      pcall(v5)
      p1.list[p2] = nil
      return
    else
      return
    end
  end
  local _bqTypesMod = require(Atlas.Services.ReplicatedStorage.Beequips.BeequipTypes)
  Atlas.Modules = {
    Hives = require(Atlas.Services.ReplicatedStorage.Activatables.Hives).ButtonEffect,
    HivesText = require(Atlas.Services.ReplicatedStorage.Activatables.Hives).ButtonText,
    NPCsButton = require(Atlas.Services.ReplicatedStorage.Activatables.NPCs).ButtonEffect,
    Shops = require(Atlas.Services.ReplicatedStorage.Activatables.Shops).ButtonEffect,
    Toys = require(Atlas.Services.ReplicatedStorage.Activatables.Toys).ButtonEffect,
    LocalCollect = require(Atlas.Services.ReplicatedStorage.Collectors.LocalCollect).Run,
    StatModifiers = require(Atlas.Services.ReplicatedStorage.StatModifiers),
    StatTools = require(Atlas.Services.ReplicatedStorage.StatTools),
    StatReqs = require(Atlas.Services.ReplicatedStorage.StatReqs).Check,
    StickerStack = require(Atlas.Services.ReplicatedStorage.StickerStack),
    StickerStackMachine = require(Atlas.Services.ReplicatedStorage.StickerStack.StickerStackMachine),
    CyclingShopTools = require(Atlas.Services.ReplicatedStorage.ShopTools.CyclingShopTools),
    Badges = require(Atlas.Services.ReplicatedStorage.Badges),
    NPCs = require(Atlas.Services.ReplicatedStorage.NPCs),
    Quests = require(Atlas.Services.ReplicatedStorage.Quests),
    ItemPackages = require(Atlas.Services.ReplicatedStorage.ItemPackages),
    GateManager = require(Atlas.Services.ReplicatedStorage.GateManager).UpdateGateColors,
    RoboBearGuiClose = require(Atlas.Services.ReplicatedStorage.Gui.RoboBearGui).ClosePromptBox,
    CameraTools = require(Atlas.Services.ReplicatedStorage.CameraTools),
    CameraCutScenes = require(Atlas.Services.ReplicatedStorage.CameraTools.CameraCutScenes).ZoomDisplay,
    MemoryMatch = require(Atlas.Services.ReplicatedStorage.Gui.MemoryMatch).RegisterTileSelected,
    MemoryMatchManager = require(Atlas.Services.ReplicatedStorage.MemoryMatchManager).SetActiveGame,
    RewardsPopUp = require(Atlas.Services.ReplicatedStorage.Gui.RewardsPopUp),
    Amulets = require(Atlas.Services.ReplicatedStorage.Amulets).ModsDescription,
    BeeMutations = require(Atlas.Services.ReplicatedStorage.BeeStats.BeeMutations).Description,
    Buffs = require(Atlas.Services.ReplicatedStorage.Buffs),
    RBCUpgradeTypes = safeMod(require(Atlas.Services.ReplicatedStorage.RBCUpgrades), "GetUpgrades", 2),
    MemoryMatchGameTypes = require(Atlas.Services.ReplicatedStorage.MemoryMatchGameTypes),
    WaxTypes = safeMod(require(Atlas.Services.ReplicatedStorage.WaxTypes), "ByID", 1, true),
    BlenderRecipes = safeMod(require(Atlas.Services.ReplicatedStorage.BlenderRecipes), "Get", 1, true),
    StickerTypes = safeMod(require(Atlas.Services.ReplicatedStorage.Stickers.StickerTypes), "GetTypes", 1),
    CosmeticTypes = safeMod(require(Atlas.Services.ReplicatedStorage.CosmeticTypes), "GetTypes", 1),
    AmuletTypes = safeMod(require(Atlas.Services.ReplicatedStorage.Amulets), "GetTypeDef", 1, true),
    NPCTypes = safeMod(require(Atlas.Services.ReplicatedStorage.NPCs), "Get", 1, true),
    QuestTypes = safeMod(require(Atlas.Services.ReplicatedStorage.Quests), "Get", 1, true),
    TaskTypes = safeMod(require(Atlas.Services.ReplicatedStorage.Quests), "GetTaskTypes", 1),
    FlyingEntities = safeGetUpv(require(Atlas.Services.ReplicatedStorage.LocalFlyingEntity).Destroy, 3),
    FlyingEntitiesRaw = safeGetUpv(require(Atlas.Services.ReplicatedStorage.LocalFlyingEntity).new, 1),
    PlanterTypes = safeMod(require(Atlas.Services.ReplicatedStorage.PlanterTypes), "GetTypes", 1),
    MonsterTypes = safeMod(require(Atlas.Services.ReplicatedStorage.MonsterTypes), "GetTypes", 1),
    LvlToBond = safeLvlToBond(require(Atlas.Services.ReplicatedStorage.BeeStats)),
    HiddenStickers = safeGetUpv(require(Atlas.Services.ReplicatedStorage.Stickers.HiddenStickers).ClientInit, 1),
    BeeMutationTypes = safeMod(require(Atlas.Services.ReplicatedStorage.BeeStats.BeeMutations), "GetMutationTypes", 1),
    BeeStatModsTypes = safeMod(require(Atlas.Services.ReplicatedStorage.BeeStats.BeeStatMods), "GetTypes", 1),
    BeequipTypes = safeMod(_bqTypesMod, "GetTypes", 1),
    EggTypes = safeMod(require(Atlas.Services.ReplicatedStorage.EggTypes), "GetTypes", 1),
    BeeTypes = safeMod(require(Atlas.Services.ReplicatedStorage.BeeTypes), "GetTypes", 1),
  }
  Atlas.GameModules.ClientStatCache = require(Atlas.Services.ReplicatedStorage.ClientStatCache)
  Atlas.GameModules.BuffTile = require(Atlas.Services.ReplicatedStorage.Gui.TileDisplay.BuffTile)
  Atlas.GameModules.ClientMonsterTools = require(Atlas.Services.ReplicatedStorage.ClientMonsterTools)
  Atlas.GameModules.CheckNearbyPlanters = require(Atlas.Services.ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
  Atlas.GameModules.ToyButtonText = require(Atlas.Services.ReplicatedStorage.Activatables.Toys).ButtonText
  Atlas.GameModules.BeequipTypesMod = _bqTypesMod
  do
    local okCE, modCE = pcall(function()
      return require(Atlas.Services.ReplicatedStorage.Beequips.BeequipCaseEntry)
    end)
    if okCE and type(modCE) == "table" then
      Atlas.GameModules.BeequipCaseEntry = modCE
    end
    local okBF, modBF = pcall(function()
      return require(Atlas.Services.ReplicatedStorage.Beequips.BeequipFile)
    end)
    if okBF and type(modBF) == "table" then
      Atlas.GameModules.BeequipFile = modBF
    end
    local okBQ, modBQ = pcall(function()
      return require(Atlas.Services.ReplicatedStorage.Beequips)
    end)
    if okBQ and type(modBQ) == "table" then
      Atlas.GameModules.BeequipsMod = modBQ
    end
  end
  Atlas.State.IsBeesmas = Atlas.Services.GetService("ReplicatedFirst").IsBeesmas.Value
  Atlas.Events = Atlas.Services.ReplicatedStorage.Events
  v7 = function(p1, ...)
    local callArgs = table.pack(...)
    local v9, v10, v12, v14
    Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
    v14 = Atlas.State.SyncCounter
    local function describeCaller()
      local fnDesc = tostring(p1)
      if type(p1) == "function" and type(debug) == "table" and type(debug.info) == "function" then
        local okF, s, l, n = pcall(debug.info, p1, "sln")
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
    local function v3(...)
      local innerArgs = table.pack(...)
      if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
        local okId, curId = pcall(getthreadidentity)
        if okId and type(curId) == "number" and curId < 7 then
          pcall(setthreadidentity, 8)
        end
      end
      local packed = table.pack(pcall(p1, table.unpack(innerArgs, 1, innerArgs.n)))
      v9 = packed[1]
      if v9 then
        v10 = table.pack(table.unpack(packed, 2, packed.n))
      else
        v10 = packed[2]
      end
      v12 = true
    end
    local co = task.spawn(v3, table.unpack(callArgs, 1, callArgs.n))
    if not v12 then
      Atlas.ThreadManager.list[v14] = co
      local cscStart = os.clock()
      while not v12 do
        if not Atlas.State or not Atlas.State.SyncCounter or not Atlas.ThreadManager then
          return
        end
        if type(co) == "thread" and coroutine.status(co) == "dead" then
          Atlas.ThreadManager.list[v14] = nil
          local fnDesc, callerDesc = describeCaller()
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
          local fnDesc, callerDesc = describeCaller()
          local msg = "[Atlas.ClientStatCache] timeout (>15s) calling " .. fnDesc .. " from " .. callerDesc
          warn(msg)
          if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
            pcall(Atlas.UI.Console.warn, msg)
          end
          error(msg)
        end
        task.wait()
      end
      if Atlas.ThreadManager then
        Atlas.ThreadManager.list[v14] = nil
      end
    end
    if not v9 then
      error(v10)
    end
    if type(v10) == "table" then
      return table.unpack(v10, 1, v10.n)
    end
    return v10
  end
  Atlas.ClientStatCache = (_RT and _RT.newCClosure) and _RT.newCClosure(v7) or (type(newcclosure) == "function" and newcclosure(v7) or v7)
  v7 = 0
  if v7 < 5 then
    while true do
      v8 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Update)
      if v8 then
        v8 = type(getUpv(Atlas.GameModules.CheckNearbyPlanters, 1)) == "table"
        local _dlg = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
        local _btnOv = _dlg and _dlg:FindFirstChild("ButtonOverlay")
        local okDlg, dlgConns = false, nil
        if _btnOv then
          okDlg, dlgConns = pcall(getconnections, _btnOv.MouseButton1Click)
        end
        local hasDlgConn = okDlg and type(dlgConns) == "table" and dlgConns[1] and dlgConns[1].Function ~= nil
        if not (v8 and hasDlgConn) then
          task.wait(0.1)
          v7 = v7 + 1
          if v7 < 5 then
            continue
          end
        end
      else
        task.wait(0.1)
        v7 = v7 + 1
        if v7 < 5 then
          continue
        end
      end
      break
    end
  end
  return
end
