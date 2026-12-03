-- ============================================================================
-- Atlas BSS :: features/world_trackers.lua
-- Live workspace & RemoteEvent trackers (tokens, bubbles, flames, precise marks, balloons, clouds, blooms, stars, stickers)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _newCell, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._newCell, _RT._prepGenIter
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end
  local getupvalue = _RT.getUpvalue

  local v6, v8, v11, v12, v13, v14, v15, v16, v143, v144, v145, v149
  local function getConnFn(signal)
    local ok, conns = pcall(getconnections, signal)
    if ok and type(conns) == "table" and conns[1] and type(conns[1].Function) == "function" then
      return conns[1].Function
    end
    return nil
  end
  Atlas.Features.AmuletUtils = {
    Modifier = function(p1, p2)
      if string.find(p1, "+Passive:") then
        return "+Passive:"
      elseif string.find(p1, "-%d*%%") then
        return "-%"
      elseif string.find(p1, "%%") then
        return "+%"
      elseif p2 ~= "Add" then
        if string.find(p1, "+") then
          return "+"
        else
          return "x"
        end
      else
        return "+"
      end
    end,
  }
  Atlas.Features.AmuletUtils.ShouldReplace = (function(_c1_1)
    return function(p1, p2, p3)
      local v1, v, v3, k, v2, v6, v8, i, item, v11, v13, v14
      local k2, v4, k3, v5, v30, k4, v7, i2, item2
      v1, v, v3 = pairs(p1)
      i = nil
      for v1, v in v1, v, v3 do
        if v1 ~= "Type" then
          for k, v2 in pairs(v) do
            v8 = k ~= "Amount"
            if v8 and v2[1] then
              i = true
            else
              continue
            end
            break
          end
        end
      end
      if i then
        v2 = {}
        v13 = Atlas.Modules.AmuletTypes[p2]
        if p3 then
          for i, item in ipairs(p3[1].Mods) do
            v1 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item)
            table.insert(v2, v1)
          end
        else
          for p3 in string.gmatch(Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp.AmuletFrame.InfoNew.Text, "[^\r\n]+") do
            table.insert(v2, p3)
          end
        end
        for k2, v4 in pairs(p1) do
          if k2 ~= "Type" then
            v6 = v13.Mods
            v1 = table.pack(string.sub(k2, 2))
            i = v6[tonumber(table.unpack(v1, 1, v1.n))]
            if i then
              i = i.Select
              if not i then
                i = 1
              end
            else
              i = 1
            end
            if type(i) == "function" then
              i = 2
            end
            k3, v5, v30 = pairs(v4)
            v1 = 0
            item = 0
            for k3, v5 in k3, v5, v30 do
              if k3 ~= "Amount" then
                if v5[1] then
                  v1 = v1 + 1
                  if v5[2] then
                    item = item + 1
                  end
                end
              end
            end
            if i < item then
              Atlas.UI.Notify("Auto " .. p2, "Required mods exceed pool amount")
              return "disable"
            elseif 0 < v1 then
              if not (i < v1) then
                i = v1
              end
              k3, v5, v30 = pairs(v4)
              v11 = 0
              v14 = 0
              for k4, v7 in k3, v5, v30 do
                if k4 ~= "Amount" then
                  if v7[1] then
                    for i2, item2 in ipairs(v2) do
                      if string.match(item2, "%s(.+)") ~= string.match(k4, "%s(.+)") or _c1_1.Modifier(item2) ~= _c1_1.Modifier(k4) then
                        continue
                      else
                        v = string.match(string.gsub(item2, ",", ""), "([x+%-]?%d+%.?%d*)(%%?) (.+)")
                        if v then
                          v1 = table.pack(string.sub(v, 2))
                          v1 = tonumber(table.unpack(v1, 1, v1.n))
                          if not v1 then
                            v1 = tonumber(v)
                          end
                          if v7[3] <= v1 then
                            if v7[2] then
                              v11 = v11 + 1
                            end
                            v14 = v14 + 1
                          else
                            continue
                          end
                        elseif string.match(item2, "%+Passive: (.+)") then
                          if v7[2] then
                            v11 = v11 + 1
                          end
                          v14 = v14 + 1
                        else
                          continue
                        end
                      end
                      break
                    end
                    if v14 ~= i or v11 ~= item then
                      continue
                    end
                  else
                    continue
                  end
                else
                  continue
                end
                break
              end
              if v14 ~= i then
                return
              elseif v11 ~= item then
                return
              end
            end
          end
        end
        return true
      else
        Atlas.UI.Console.status(true)
        Atlas.UI.Notify("Auto " .. p2, "No mods configured")
        return "disable"
      end
    end
  end)(Atlas.Features.AmuletUtils)
  Atlas.Features.AmuletUtils.ResolvePopupChoice = function(want, rewardPayload, popupRef)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    if not popupRef and sg then
      popupRef = sg:FindFirstChild("RewardsPopUp")
    end

    local function isPopupVisible()
      if not popupRef then
        return false
      end
      local okV, vNow = pcall(function()
        return popupRef.Visible == true
      end)
      return okV and vNow == true
    end

    local function closePopupSilently()
      if Atlas.Modules and type(Atlas.Modules.RewardsPopUp) == "table" then
        for _, fnName in ipairs({ "Close", "Hide", "ClosePopUp" }) do
          local fn = Atlas.Modules.RewardsPopUp[fnName]
          if type(fn) == "function" then
            pcall(fn)
          end
        end
      end
      if popupRef then
        pcall(function() popupRef.Visible = false end)
        task.defer(function()
          if popupRef then
            pcall(function() popupRef.Visible = false end)
          end
        end)
      end
    end

    -- Resolve amulet payload (from argument, fresh ServerOfferReward, or ClientStatCache.IncomingAmulets)
    local am = (type(rewardPayload) == "table" and type(rewardPayload[1]) == "table" and rewardPayload[1]) or nil
    if not am then
      local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
      if type(lastOff) == "table" and (os.clock() - (lastOff.time or 0)) < 15 and type(lastOff.data) == "table" and type(lastOff.data[1]) == "table" then
        local af = popupRef and popupRef:FindFirstChild("AmuletFrame")
        local titleObj = af and af:FindFirstChild("Title")
        local titleTxt = titleObj and titleObj.Text
        if type(titleTxt) ~= "string" or titleTxt == "" or (type(lastOff.type) == "string" and string.find(titleTxt, lastOff.type, 1, true)) then
          am = lastOff.data[1]
        end
      end
    end
    if not am and Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Get) == "function" then
      local okInc, inc = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "IncomingAmulets")
      if okInc and type(inc) == "table" then
        for _, entry in pairs(inc) do
          if type(entry) == "table" and type(entry.Type) == "string" then
            am = entry
            break
          end
        end
      end
    end

    -- 1. REMOTE-FIRST HEADLESS PATH (Zero QuestionBox "Equip Yes/No", zero 0.5s click lock, PC + Mobile)
    local acceptedViaRemote = false
    local handledViaRemote = false
    if type(am) == "table" and type(am.Type) == "string" then
      local def = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[am.Type]
      local group = (type(def) == "table" and type(def.Group) == "string") and def.Group or nil
      if not group then
        pcall(function()
          local amMod = require(Atlas.Services.ReplicatedStorage.Amulets)
          if type(amMod) == "table" and type(amMod.GetGroup) == "function" then
            local g = amMod.GetGroup(am.Type)
            if type(g) == "string" and #g > 0 then group = g end
          end
        end)
      end

      local function getRemoteEv(evName)
        if not Atlas.Events then return nil end
        local okD, direct = pcall(function() return Atlas.Events[evName] end)
        if okD and direct ~= nil and type(direct.FireServer) == "function" then
          return direct
        end
        if type(Atlas.Events.FindFirstChild) == "function" then
          local okF, found = pcall(Atlas.Events.FindFirstChild, Atlas.Events, evName)
          if okF and found ~= nil and type(found.FireServer) == "function" then
            return found
          end
        end
        return nil
      end

      if group then
        if want == true then
          local desc = nil
          if Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
            local okD, d = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, am)
            if okD and type(d) == "string" then
              desc = d
            end
          end
          if type(desc) ~= "string" or #desc == 0 then
            pcall(function()
              local af = popupRef and popupRef:FindFirstChild("AmuletFrame")
              local infoNew = af and af:FindFirstChild("InfoNew")
              if infoNew and type(infoNew.Text) == "string" and #infoNew.Text > 0 then
                desc = infoNew.Text
              end
            end)
          end
          local accEv = getRemoteEv("ClientAcceptAmulet")
          if type(desc) == "string" and accEv then
            local okFire = pcall(accEv.FireServer, accEv, group, am.Type, desc)
            if okFire then
              acceptedViaRemote = true
              handledViaRemote = true
            end
          end
        else
          local rejEv = getRemoteEv("ClientRejectAmulet")
          if rejEv then
            local okFire = pcall(rejEv.FireServer, rejEv, group, am.Type)
            if okFire then
              handledViaRemote = true
            end
          end
        end
      end
    end

    if handledViaRemote then
      closePopupSilently()
      return true, acceptedViaRemote
    end

    -- 2. FALLBACK UI PATH (only when no payload / remote unavailable — respects BSS 0.5s debounce & QuestionBox)
    if rewardPayload ~= nil and popupRef and not isPopupVisible() then
      local waitStart = os.clock()
      while (os.clock() - waitStart) < 2.5 do
        task.wait(0.05)
        if isPopupVisible() then
          break
        end
      end
    end

    if isPopupVisible() then
      -- Live RewardsPopUp ignores clicks for 0.5s after Show() (if tick() - u16 < 0.5 then return end)
      local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
      if type(lastOff) == "table" and type(lastOff.time) == "number" then
        local rem = 0.55 - (os.clock() - lastOff.time)
        if rem > 0 and rem <= 0.6 then
          task.wait(rem)
        end
      end

      local btn = want and popupRef:FindFirstChild("YesButton") or popupRef:FindFirstChild("NoButton")
      if btn then
        if Atlas.State then
          Atlas.State._autoAcceptingAmulet = (want == true)
        end
        local function tryClickQuestionBoxYes()
          if want ~= true or not sg then return end
          local qBox = sg:FindFirstChild("QuestionBox")
          if qBox and qBox.Visible == true then
            local qYes = qBox:FindFirstChild("YesButton", true)
            if qYes and Atlas.Runtime and Atlas.Runtime.clickButton then
              pcall(Atlas.Runtime.clickButton, qYes, qBox, 0.25)
            end
          end
        end
        if Atlas.Runtime and Atlas.Runtime.clickButton then
          Atlas.Runtime.clickButton(btn, popupRef, 0.25)
          tryClickQuestionBoxYes()
          if isPopupVisible() then
            task.wait(0.3)
            Atlas.Runtime.clickButton(btn, popupRef, 0.25)
            tryClickQuestionBoxYes()
          end
        elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
          Atlas.Runtime.fireSignal(btn.MouseButton1Click)
          tryClickQuestionBoxYes()
        end
        if Atlas.State then
          Atlas.State._autoAcceptingAmulet = nil
        end
      end
    end

    -- Close/hide stuck popup ONLY if rejecting OR if we actually accepted via ClientAcceptAmulet
    if isPopupVisible() and (want == false or acceptedViaRemote == true) then
      closePopupSilently()
    end

    return (not isPopupVisible()), acceptedViaRemote
  end
  Atlas.Features.DismissBeePopUp = function(waitUpToSec)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui"))
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local beePopUp = sg and sg:FindFirstChild("BeePopUp")
    if not beePopUp then
      return false
    end
    local okF, isF = pcall(beePopUp.IsA, beePopUp, "Frame")
    if not (okF and isF) then
      return false
    end

    local function isPopVis()
      local okV, v = pcall(function()
        return beePopUp.Visible == true
      end)
      return okV and v == true
    end

    if not isPopVis() and type(waitUpToSec) == "number" and waitUpToSec > 0 then
      local deadline = os.clock() + waitUpToSec
      while os.clock() < deadline do
        task.wait(0.05)
        if isPopVis() then
          break
        end
      end
    end

    if not isPopVis() then
      return false
    end

    local function clickChildBtn(name)
      local btn = beePopUp:FindFirstChild(name)
      if not btn then
        return false
      end
      local okTB, isTB = pcall(btn.IsA, btn, "TextButton")
      local okIB, isIB = false, false
      if not (okTB and isTB) then
        okIB, isIB = pcall(btn.IsA, btn, "ImageButton")
      end
      local okGB, isGB = false, false
      if not ((okTB and isTB) or (okIB and isIB)) then
        okGB, isGB = pcall(btn.IsA, btn, "GuiButton")
      end
      if not ((okTB and isTB) or (okIB and isIB) or (okGB and isGB)) then
        return false
      end
      if Atlas.Runtime and Atlas.Runtime.clickButton then
        Atlas.Runtime.clickButton(btn, beePopUp, 0.2)
      elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
        Atlas.Runtime.fireSignal(btn.MouseButton1Click)
      end
      return not isPopVis()
    end

    if clickChildBtn("CloseButton") then
      return true
    end
    if clickChildBtn("CloseOverlay") then
      return true
    end
    if isPopVis() then
      pcall(function()
        beePopUp.Visible = false
      end)
    end
    return not isPopVis()
  end
  do
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui"))
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local beePopUp = sg and sg:FindFirstChild("BeePopUp")
    local okF, isF = false, false
    if beePopUp then
      okF, isF = pcall(beePopUp.IsA, beePopUp, "Frame")
    end
    if okF and isF and type(beePopUp.GetPropertyChangedSignal) == "function" and Atlas.ConnectionManager then
      local lastAutoClose = 0
      Atlas.ConnectionManager:Add("beepopup_auto", beePopUp:GetPropertyChangedSignal("Visible"):Connect(function()
        local okV, vis = pcall(function()
          return beePopUp.Visible == true
        end)
        if not (okV and vis) then
          return
        end
        if not (Atlas.State and Atlas.State.IsRunning) then
          return
        end
        local apActive = Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled
        local hiveActive = Atlas.Config and Atlas.Config.hive and (Atlas.Config.hive.rj or Atlas.Config.hive.giftedbasic or Atlas.Config.hive.mutations)
        local t1Name = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
        local taskActive = (t1Name == "progression" or t1Name == "hive")
        if not (apActive or hiveActive or taskActive) then
          return
        end
        local now = os.clock()
        if (now - lastAutoClose) < 0.2 then
          return
        end
        lastAutoClose = now
        local function doDismiss()
          if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
            pcall(Atlas.Features.DismissBeePopUp, 0)
          end
        end
        if type(task) == "table" and type(task.delay) == "function" then
          task.delay(0.15, doDismiss)
        elseif type(task) == "table" and type(task.spawn) == "function" then
          task.spawn(doDismiss)
        else
          doDismiss()
        end
      end))
    end
  end
  _R[111] = function(p1)
    local v1
    Atlas.ThreadManager:Cancel("discard")
    if p1 then
      if Atlas.Config.toys.stickers2 then
        v1 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Stickers")
        p1 = function()
          local i, item, i2, item2, v13
          i2 = {}
          item = i2
          item[1] = "Book"
          item[2] = "Inbox"
          for i, item in ipairs(i2) do
            for i2, item2 in ipairs(v1[item]) do
              if Atlas.Config then
                v13 = Atlas.ClientStatCache(item2.GetTypeName, item2)
                if v13 and not string.find(v13, "Star Sign", 1, true) and not string.find(v13, "Cub Skin", 1, true) and not string.find(v13, "Hive Skin", 1, true) and Atlas.Config.toys.stickers2[v13] then
                  Atlas.UI.Console.log("Discarding", v13)
                  Atlas.Events.StickerDiscard:FireServer(item2)
                  task.wait(0.25)
                end
              else
                return
              end
            end
          end
          return
        end
        Atlas.ThreadManager:Add("discard", p1)
        return
      else
        return
      end
    else
      return
    end
  end
  Atlas.Features.IsMonsterReady = function(p1)
    local v2, v20
    if p1 ~= "CoconutCrab" and p1 ~= "StumpSnail" and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.mobNoAggroUntil) == "table" then
      local untilT = Atlas.State.Trackers.mobNoAggroUntil[p1]
      if type(untilT) == "number" then
        if os.clock() < untilT then
          return
        else
          Atlas.State.Trackers.mobNoAggroUntil[p1] = nil
        end
      end
    end
    v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientMonsterTools.GetSpawnerCooldown, p1)
    if v2 then
      v20 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "MonsterTimes", p1 })
      if v20 then
        if v2 < os.time() - v20 then
          return true
        else
          return
        end
      else
        return true
      end
    else
      return
    end
  end
  Atlas.Features.MemoryMatch = {
    blacklist = {},
    map = {
      Basic = "Memory Match",
      BadgeGuild = "Mega Memory Match",
      Night = "Night Memory Match",
      ["35Zone"] = "Extreme Memory Match",
      Winter = "Winter Memory Match",
    },
    Get = function(p1, p2, p3, p4, p5)
      local v1, v2, k, v, v5, v7, v8, v12, v13, textCount, v35
      local _forStack = {}
      local _pc = 18
      while _pc do
        if _pc <= 83 then
          if _pc <= 65 then
            if _pc <= 53 then
              if _pc <= 51 then
                if _pc <= 18 then
                  k, v, v5 = ipairs(p1)
                  v12 = 0
                  v7 = nil
                  table.insert(_forStack, _prepGenIter(k, v, v5))
                  _pc = 124
                else
                  v1 = p4 == textCount
                  _pc = 128
                end
              else
                v2 = {}
                v35 = v2
                v35[1] = v
                v35[2] = k
                return v12, v7, v2
              end
            else
              if _pc <= 59 then
                v7 = {}
                v35 = v7
                v35[1] = v
                v35[2] = k
                _pc = 124
              else
                v1 = p3 == v8
                _pc = 129
              end
            end
          else
            if _pc <= 77 then
              if _pc <= 71 then
                if _pc <= 67 then
                  if v13.ObjBorder.Visible then
                    _pc = 77
                  else
                    _pc = 124
                  end
                else
                  v1 = not p5
                  if p5 then
                    _pc = 67
                  else
                    _pc = 79
                  end
                end
              else
                v12 = v12 + 1
                if v7 then
                  _pc = 53
                else
                  _pc = 59
                end
              end
            else
              if _pc <= 79 then
                if v1 then
                  _pc = 77
                else
                  _pc = 124
                end
              else
                v13 = v.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
                textCount = v13.ObjContent.ObjImage:FindFirstChild("TextCount")
                if textCount then
                  _pc = 112
                else
                  _pc = 119
                end
              end
            end
          end
        else
          if _pc <= 124 then
            if _pc <= 119 then
              if _pc <= 112 then
                if _pc <= 95 then
                  v8 = string.match(v13.ObjContent.ObjImage.Image, "%d+")
                  v1 = p3 ~= "3690982763"
                  if v1 then
                    _pc = 65
                  else
                    _pc = 124
                  end
                else
                  v8 = string.gsub(v13.ObjContent.ObjImage.TextCount.Text, "x", "")
                  textCount = tonumber(v8)
                  _pc = 127
                end
              else
                textCount = 1
                _pc = 95
              end
            else
              if _pc <= 122 then
                return v12, v7, v2
              else
                v2 = nil
                _pc = 125
              end
            end
          else
            if _pc <= 127 then
              if _pc <= 126 then
                if _pc <= 125 then
                  local _lf = _forStack[#_forStack]
                  local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                  if _gv0 ~= nil then
                    _lf.ctrl = _gv0
                    k = _gv0
                    v = _gv1
                    _pc = 126
                  else
                    _pc = 122
                  end
                else
                  if p2[k] then
                    _pc = 124
                  else
                    _pc = 83
                  end
                end
              else
                if textCount then
                  _pc = 95
                else
                  _pc = 119
                end
              end
            else
              if _pc <= 128 then
                if v1 then
                  _pc = 71
                else
                  _pc = 124
                end
              else
                if v1 then
                  _pc = 51
                else
                  _pc = 124
                end
              end
            end
          end
        end
      end
    end,
    Do = function(p1, ctx, p3, p4, p5)
      local countLbl = p3 and p3.ChancesFrame and p3.ChancesFrame.CountLabel
      local slots = (type(p4) == "table") and p4 or {}
      if #slots == 0 or (countLbl and tostring(countLbl.Text) == "0") then
        return
      end

      local mmMgr = Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.Modules and Atlas.Modules.MemoryMatchManager
        and Atlas.Runtime.getUpvalue(Atlas.Modules.MemoryMatchManager, 2)
      local hasGrid = (type(mmMgr) == "table" and mmMgr.Grid ~= nil)
      local canUiClick = (not hasGrid) and (type(firesignal) == "function")
      if not hasGrid and not canUiClick then
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
          Atlas.UI.Console.error("Active memory match game is nil")
        end
        return
      end

      if hasGrid then
        local waitStart = os.clock()
        while not ctx.cancelled and not mmMgr.Grid.InputActive and (os.clock() - waitStart < 4) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if ctx.cancelled then
          return true
        end
      end

      local function readTile(slotObj)
        local okTile, tile = pcall(function()
          return slotObj.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
        end)
        if not okTile or not tile then
          return nil, nil, nil
        end
        local img
        local okImg, rawImg = pcall(function() return tile.ObjContent.ObjImage.Image end)
        if okImg and rawImg then
          img = string.match(tostring(rawImg), "%d+")
        end
        local cnt = 1
        pcall(function()
          local tc = tile.ObjContent.ObjImage:FindFirstChild("TextCount")
          if tc and tc.Text then
            local numStr = string.gsub(tostring(tc.Text), "x", "")
            cnt = tonumber(numStr) or 1
          end
        end)
        return img, cnt, tile
      end

      local function isBorderVisible(tile)
        if not tile then return false end
        local ok, vis = pcall(function() return tile.ObjBorder and tile.ObjBorder.Visible end)
        return ok and vis == true
      end

      local seenTiles = {}
      local function recordSlot(idx, slotObj)
        local img, cnt, tile = readTile(slotObj)
        if img and img ~= "3690982763" then
          seenTiles[idx] = { img = img, count = cnt }
        end
        return img, cnt, tile
      end

      local function clickTile(idx, slotObj)
        if hasGrid then
          local tStart = os.clock()
          Atlas.ClientStatCache(Atlas.Modules.MemoryMatch, mmMgr, Atlas.ClientStatCache(mmMgr.Grid.GetTileAtIndex, mmMgr.Grid, idx))
          while not ctx.cancelled and not mmMgr.Grid.InputActive and not mmMgr.Finished and (os.clock() - tStart < 2) do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
        else
          local btn = slotObj and (
            (type(slotObj.FindFirstChildWhichIsA) == "function" and slotObj:FindFirstChildWhichIsA("GuiButton", true))
            or (type(slotObj.FindFirstChild) == "function" and (slotObj:FindFirstChild("TextButton", true) or slotObj:FindFirstChild("ImageButton", true)))
          )
          if btn then
            if btn.MouseButton1Click then pcall(firesignal, btn.MouseButton1Click) end
            if btn.Activated then pcall(firesignal, btn.Activated) end
          end
          local tStart = os.clock()
          while not ctx.cancelled and (os.clock() - tStart < 0.35) do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
        end
        if ctx.cancelled then
          return true
        end
        recordSlot(idx, slotObj)
        return false
      end

      local matched = {}
      local bl = (type(p1) == "table" and type(p1.blacklist) == "table") and p1.blacklist or {}

      -- Initial scan of currently visible cards.
      for idx, slotObj in ipairs(slots) do
        local img, cnt = recordSlot(idx, slotObj)
        if img and img ~= "3690982763" then
          local nMatch, mA, mB = p1.Get(slots, matched, img, cnt, true)
          if nMatch == 2 and mA and mB then
            matched[mA[2]] = true
            matched[mB[2]] = true
            seenTiles[mA[2]] = nil
            seenTiles[mB[2]] = nil
          end
        end
      end

      local step = 0
      while not ctx.cancelled and step < 30 do
        if countLbl and tostring(countLbl.Text) == "0" then
          return
        end
        if #slots == 0 then
          return
        end
        step += 1

        -- Refresh any currently face-up unmatched cards into persistent seenTiles memory.
        for idx, slotObj in ipairs(slots) do
          if not matched[idx] then
            recordSlot(idx, slotObj)
          end
        end

        -- Search remembered tiles for a matching pair (prefer non-blacklisted unless final chance "1").
        local pairA, pairB
        local allowBlacklisted = countLbl and tostring(countLbl.Text) == "1"
        for pass = 1, (allowBlacklisted and 2 or 1) do
          local byKey = {}
          for idx, info in pairs(seenTiles) do
            if not matched[idx] and slots[idx] and info and info.img then
              if pass == 2 or not bl[info.img] then
                local key = tostring(info.img) .. "#" .. tostring(info.count or 1)
                local firstIdx = byKey[key]
                if firstIdx and firstIdx ~= idx then
                  pairA, pairB = firstIdx, idx
                  break
                else
                  byKey[key] = idx
                end
              end
            end
          end
          if pairA then break end
        end

        if pairA and pairB then
          local _, _, tileA = readTile(slots[pairA])
          local _, _, tileB = readTile(slots[pairB])
          if not isBorderVisible(tileA) then
            if clickTile(pairA, slots[pairA]) then return true end
            task.wait(0.15)
          end
          if not isBorderVisible(tileB) then
            if clickTile(pairB, slots[pairB]) then return true end
            task.wait(0.15)
          end
          matched[pairA] = true
          matched[pairB] = true
          seenTiles[pairA] = nil
          seenTiles[pairB] = nil
        else
          -- Deterministic 3-tier fallback: (1) unseen tile, (2) non-blacklisted seen tile, (3) any unmatched tile.
          local pickIdx
          for idx = 1, #slots do
            if not matched[idx] and not seenTiles[idx] then
              pickIdx = idx
              break
            end
          end
          if not pickIdx then
            for idx = 1, #slots do
              if not matched[idx] and seenTiles[idx] and not bl[seenTiles[idx].img] then
                pickIdx = idx
                break
              end
            end
          end
          if not pickIdx then
            for idx = 1, #slots do
              if not matched[idx] then
                pickIdx = idx
                break
              end
            end
          end
          if not pickIdx then
            return
          end
          if clickTile(pickIdx, slots[pickIdx]) then
            return true
          end
          task.wait(0.15)
        end
      end
      return
    end,
  }
  Atlas.State.Trackers = {
    tokensmap = {},
    field = {},
    rare = {},
    precise = {},
    precisegroup = {},
    collected = {},
    mark = {},
    precisemark = {},
    balloon = {},
    bloom = {},
    bubble = {},
    cloud = {},
    shower = {},
    sprout = {},
    flame = {},
    fuzzbomb = {},
    guiding = {},
    crabcoconut = {},
    combococonut = {},
    coconut = {},
    dupedtokens = {},
    dupedsmiley = {},
    dupedbear = {},
    puffshroom = {},
    puffshroomspore = {},
    leaves = {},
    antfire = {},
    avoid = {},
    cogsaw = {},
    rbcmap = {},
    goldcog = {},
    cog = {},
    cogturret = {},
    mech = {},
    megamech = {},
    partycog = {},
    partycogturret = {},
    partymech = {},
    partymegamech = {},
    mob = {},
    killtimes = {},
    cococrab = {},
    kingbeetle = {},
    stumpsnail = {},
    tunnelbear = {},
    aphid = {},
    stickbug = {},
    snowbear = {},
    windymob = {},
    commando = {},
    vicious = {},
    viciousgifted = {},
    viciousSpikes = {},
    viciousIgnored = {},
    viciousBackoff = {},
  }
  Atlas.State.WorldObjects = {
    autofarm = {
      ["11804999942"] = true,
      ["2319083910"] = true,
      ["1674871631"] = true,
      ["5877939956"] = true,
      ["2000457501"] = true,
      ["1104415222"] = true,
      ["1472425802"] = true,
      ["1472580249"] = true,
      ["1472532912"] = true,
      ["2032949183"] = true,
      ["1472491940"] = true,
      ["1489734171"] = true,
      ["1837410537"] = true,
      ["2652364563"] = true,
      ["2652424740"] = true,
      ["6077288982"] = true,
    },
    duped = { ["2000457501"] = true, ["1104415222"] = true, ["6077288982"] = true },
  }
  _R[7] = {
    ["1471848094"] = true,
    ["1471849394"] = true,
    ["1471850677"] = true,
    ["4520739302"] = true,
    ["1987253833"] = true,
    ["1987257040"] = true,
    ["1987255318"] = true,
    ["6134473023"] = true,
    ["8277780065"] = true,
    ["8277781666"] = true,
    ["8277783113"] = true,
    ["8310376128"] = true,
    ["2319943273"] = true,
    ["2495935291"] = true,
    ["2495936060"] = true,
    ["4483267595"] = true,
    ["4483236276"] = true,
    ["3030569073"] = true,
    ["2028603146"] = true,
    ["2545746569"] = true,
    ["2529092020"] = true,
    ["2504978518"] = true,
    ["2584584968"] = true,
    ["2542899798"] = true,
    ["8054996680"] = true,
    ["3027672238"] = true,
    ["6299503651"] = true,
    ["2306224708"] = true,
    ["1674871631"] = true,
  }
  Atlas.State.WorldObjects.sprout = _R[7]
  Atlas.State.WorldObjects.rares = { ["8310376128"] = true }
  Atlas.State.WorldObjects.dupedmap = {
    ["rbxassetid://1472425802"] = "dupedbear",
    ["rbxassetid://1472580249"] = "dupedbear",
    ["rbxassetid://1472532912"] = "dupedbear",
    ["rbxassetid://2032949183"] = "dupedbear",
    ["rbxassetid://1472491940"] = "dupedbear",
    ["rbxassetid://1489734171"] = "dupedbear",
    ["rbxassetid://1837410537"] = "dupedbear",
    ["rbxassetid://5877939956"] = "dupedsmiley",
  }
  Atlas.State.WorldObjects.morphs = {
    "Brown Bear Morph",
    "Black Bear Morph",
    "Polar Bear Morph",
    "Panda Bear Morph",
    "Gummy Bear Morph",
    "Mother Bear Morph",
    "Science Bear Morph",
  }
  v143 = function()
    local k, v, v4, k2, v2, v7, k3, v3, k4, v5, k5, v6
    local k6, v8, k7, v9, k8, k9, v10, k10, v11, k11, v12, v39
    local now
    while Atlas.State.Trackers do
      now = os.clock()
      k, v, v4 = pairs(Atlas.State.Trackers.flame)
      v39 = nil
      for k, v in k, v, v4 do
        if v.End <= now then
          Atlas.State.Trackers.flame[k] = nil
        elseif v.End - 1 <= now then
          v.Active = false
          v7 = v.End - now
          if v39 then
            v39 = math.min(v39, v7)
            if not v39 then
              v39 = v7
            end
          else
            v39 = v7
          end
        else
          v7 = v.End - now - 1
          if v39 then
            v39 = math.min(v39, v7)
            if not v39 then
              v39 = v7
            end
          else
            v39 = v7
          end
        end
      end
      for k2, v2 in pairs(Atlas.State.Trackers.tokensmap) do
        k = v2[5]
        if k <= now then
          v4 = v2[2]
          k3 = v2[3]
          v3 = v2[4]
          v = Atlas.State.Trackers.field[v2[1]]
          Atlas.State.Trackers.tokensmap[k2] = nil
          if v then
            if v4 and v[v4] then
              v[v4][k2] = nil
            end
            if k3 and v[k3] then
              v[k3][k2] = nil
            end
          end
          if v3 and Atlas.State.Trackers[v3] then
            Atlas.State.Trackers[v3][k2] = nil
          end
        else
          v4 = k - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k3, v3 in pairs(Atlas.State.Trackers.precise) do
        if v3.End <= now then
          Atlas.State.Trackers.precise[k3] = nil
          Atlas.State.Trackers.precisegroup[k3] = nil
          Atlas.State.Trackers.collected[k3] = nil
        else
          v4 = v3.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k4, v5 in pairs(Atlas.State.Trackers.shower) do
        if v5.End <= now then
          Atlas.State.Trackers.shower[k4] = nil
        else
          v4 = v5.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k5, v6 in pairs(Atlas.State.Trackers.crabcoconut) do
        if v6.End <= now then
          Atlas.State.Trackers.crabcoconut[k5] = nil
        else
          v4 = v6.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k6, v8 in pairs(Atlas.State.Trackers.combococonut) do
        if v8.End <= now then
          Atlas.State.Trackers.combococonut[k6] = nil
        else
          v4 = v8.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k7, v9 in pairs(Atlas.State.Trackers.coconut) do
        if v9.End <= now then
          Atlas.State.Trackers.coconut[k7] = nil
        else
          v4 = v9.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k8 in pairs(Atlas.State.Trackers.cogsaw) do
        if k8.End <= now then
          Atlas.State.Trackers.cogsaw[k8] = nil
        else
          v4 = k8.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k9, v10 in pairs(Atlas.State.Trackers.puffshroomspore) do
        if v10.End <= now then
          Atlas.State.Trackers.puffshroomspore[k9] = nil
        else
          v4 = v10.End - now
          if v39 then
            v39 = math.min(v39, v4)
            if not v39 then
              v39 = v4
            end
          else
            v39 = v4
          end
        end
      end
      for k10, v11 in pairs(Atlas.State.Trackers.field) do
        for k11, v12 in pairs(v11.petal) do
          if v12 <= now then
            v11.petal[k11] = nil
          else
            v4 = v12 - now
            if v39 then
              v39 = math.min(v39, v4)
              if not v39 then
                v39 = v4
              end
            else
              v39 = v4
            end
          end
        end
      end
      if Atlas.State.Trackers.leaves then
        for lk, lv in pairs(Atlas.State.Trackers.leaves) do
          if not lk or not lk.Parent or (type(lv) == "table" and lv.AddedAt and (now - lv.AddedAt) > 12) then
            Atlas.State.Trackers.leaves[lk] = nil
          end
        end
      end
      if Atlas.State.Trackers.balloon then
        for bk, bv in pairs(Atlas.State.Trackers.balloon) do
          if not bk or not bk.Parent or type(bv) ~= "table" or not bv.Body or not bv.Body.Parent then
            Atlas.State.Trackers.balloon[bk] = nil
          end
        end
      end
      if Atlas.State.Trackers.mark then
        for mk, mv in pairs(Atlas.State.Trackers.mark) do
          if type(mv) ~= "table" or (mv.AddedAt and (now - mv.AddedAt) > 60) then
            Atlas.State.Trackers.mark[mk] = nil
            if Atlas.State.Trackers.precisemark then
              Atlas.State.Trackers.precisemark[mk] = nil
            end
          end
        end
      end
      k = Atlas.TaskManager.tasks.xflame
      if k then
        if k <= now then
          Atlas.TaskManager.tasks.xflame = nil
          if v39 then
            task.wait(math.clamp(v39, 0.05, 1))
          else
            task.wait(1)
          end
        else
          v4 = k - now
          if v39 then
            v39 = math.min(v39, v4)
            if v39 then
              task.wait(math.clamp(v39, 0.05, 1))
            else
              v39 = v4
              if v39 then
                task.wait(math.clamp(v39, 0.05, 1))
              else
                task.wait(1)
              end
            end
          else
            v39 = v4
            if v39 then
              task.wait(math.clamp(v39, 0.05, 1))
            else
              task.wait(1)
            end
          end
        end
      elseif v39 then
        task.wait(math.clamp(v39, 0.05, 1))
      else
        task.wait(1)
      end
    end
    return
  end
  Atlas.ThreadManager:Add("items", v143)
  Atlas.Features.RefreshFieldData = function()
    local v4, item, i, item2, v9, i2, item3, i3, item4, i4, item5, i5
    local item6, k, i6, item7, v29, v, v33, v34, v35, v37, v38
    i6 = workspace.FlowerZones
    v33 = Atlas.Config.autoquest
    v34 = Atlas.Config.rbc
    v35 = {}
    v37 = {}
    v38 = {}
    item3 = {}
    item = item3
    item[1] = "Blue Flower Field"
    item[2] = "Clover Field"
    item[3] = "Dandelion Field"
    item[4] = "Sunflower Field"
    item[5] = "Mushroom Field"
    for v4, item in ipairs(item3) do
      Atlas.State.FieldTokens[item] = true
      if item ~= "Clover Field" then
        v29 = i6[item]:FindFirstChild("ColorGroup")
        if v29 then
          if v29.Value == "Blue" then
            v35[item] = 0
          elseif v29 then
            if v29.Value ~= "Red" then
              v38[item] = 0
            else
              v37[item] = 0
            end
          else
            v38[item] = 0
          end
        else
          v38[item] = 0
        end
      end
    end
    if 5 <= Atlas.Player.BeeCount then
      v4 = {}
      item2 = v4
      item2[1] = "Bamboo Field"
      item2[2] = "Spider Field"
      item2[3] = "Strawberry Field"
      for i, item2 in ipairs(v4) do
        Atlas.State.FieldTokens[item2] = true
        v29 = i6[item2]:FindFirstChild("ColorGroup")
        if v29 then
          if v29.Value == "Blue" then
            v35[item2] = 5
          elseif v29 then
            if v29.Value ~= "Red" then
              v38[item2] = 5
            else
              v37[item2] = 5
            end
          else
            v38[item2] = 5
          end
        else
          v38[item2] = 5
        end
      end
    end
    if 10 <= Atlas.Player.BeeCount then
      v4 = {}
      item3 = v4
      item3[1] = "Pineapple Patch"
      item3[2] = "Stump Field"
      for i2, item3 in ipairs(v4) do
        Atlas.State.FieldTokens[item3] = true
        v29 = i6[item3]:FindFirstChild("ColorGroup")
        if v29 then
          if v29.Value == "Blue" then
            v35[item3] = 10
          elseif v29 then
            if v29.Value ~= "Red" then
              v38[item3] = 10
            else
              v37[item3] = 10
            end
          else
            v38[item3] = 10
          end
        else
          v38[item3] = 10
        end
      end
    end
    if 15 <= Atlas.Player.BeeCount then
      v4 = {}
      item4 = v4
      item4[1] = "Pine Tree Forest"
      item4[2] = "Rose Field"
      item4[3] = "Cactus Field"
      item4[4] = "Pumpkin Patch"
      for i3, item4 in ipairs(v4) do
        Atlas.State.FieldTokens[item4] = true
        if item4 ~= "Cactus Field" then
          v29 = i6[item4]:FindFirstChild("ColorGroup")
          if v29 then
            if v29.Value == "Blue" then
              v35[item4] = 15
            elseif v29 then
              if v29.Value ~= "Red" then
                v38[item4] = 15
              else
                v37[item4] = 15
              end
            else
              v38[item4] = 15
            end
          else
            v38[item4] = 15
          end
        end
      end
    end
    if 25 <= Atlas.Player.BeeCount then
      v4 = {}
      item5 = v4
      item5[1] = "Mountain Top Field"
      for i4, item5 in ipairs(v4) do
        Atlas.State.FieldTokens[item5] = true
      end
    end
    if 35 <= Atlas.Player.BeeCount then
      v4 = {}
      item6 = v4
      item6[1] = "Coconut Field"
      item6[2] = "Pepper Patch"
      for i5, item6 in ipairs(v4) do
        Atlas.State.FieldTokens[item6] = true
        v29 = i6[item6]:FindFirstChild("ColorGroup")
        if v29 then
          if v29.Value == "Blue" then
            v35[item6] = 35
          elseif v29 then
            if v29.Value ~= "Red" then
              v38[item6] = 35
            else
              v37[item6] = 35
            end
          else
            v38[item6] = 35
          end
        else
          v38[item6] = 35
        end
      end
    end
    v4 = Atlas.State.Trackers
    Atlas.Data.FieldBounds = {}
    v4.field = {
      none = {
        token = {},
        bufftoken = {},
        priotoken = {},
        priotokenloot = {},
        treattoken = {},
        tokenlink = {},
        petal = {},
      },
    }
    for k in pairs(Atlas.State.FieldTokens) do
      v9 = i6[k]
      v4 = v9.Size
      v4 = Vector3.new(v4.X * 0.5 + 5, v4.Y * 0.5 + 100, v4.Z * 0.5 + 5)
      if k ~= "Clover Field" then
        if k ~= "Blue Flower Field" then
          if k ~= "Stump Field" then
            if k == "Pepper Patch" then
              v4 = v4 + Vector3.new(0, 0, 10)
            end
          else
            v4 = v4 - Vector3.new(10, 0, 10)
          end
        else
          v4 = v4 - Vector3.new(0, 0, 5)
        end
      else
        v4 = v4 - Vector3.new(5, 0, 0)
      end
      table.insert(Atlas.Data.FieldBounds, { name = k, min = v9.Position - v4, max = v9.Position + v4 })
      Atlas.State.Trackers.field[k] = {
        token = {},
        bufftoken = {},
        priotoken = {},
        priotokenloot = {},
        treattoken = {},
        tokenlink = {},
        petal = {},
      }
    end
    v4 = {}
    item7 = v4
    item7[1] = "blue"
    item7[2] = "red"
    item7[3] = "white"
    for i6, item7 in ipairs(v4) do
      item = item7 == "blue"
      if item then
        item = v35
        if not item then
          item = item7 == "red"
          if item then
            item = v37
            if not item then
              item = v38
            end
          else
            item = v38
          end
        end
      else
        item = item7 == "red"
        if item then
          item = v37
          if not item then
            item = v38
          end
        else
          item = v38
        end
      end
      Atlas.State.Trackers[item7 .. "fieldsmap"] = item
      i = {}
      for v29, v in pairs(item) do
        table.insert(i, { name = v29, bees = v })
      end
      item = function(p1, p2)
        return p1.bees > p2.bees
      end
      table.sort(i, item)
      v9 = {}
      for v4 = #i, 1, -1 do
        table.insert(v9, i[v4].name)
      end
      Atlas.State.Trackers[item7 .. "fields"] = v9
      v4 = v33["best" .. item7 .. "field"]
      item = not v4
      if v4 then
        if not Atlas.State.FieldTokens[v33["best" .. item7 .. "field"]] then
          v33["best" .. item7 .. "field"] = i[1].name
        end
      elseif item then
        v33["best" .. item7 .. "field"] = i[1].name
      end
      v4 = v34["best" .. item7 .. "field"]
      item = not v4
      if v4 then
        if not Atlas.State.FieldTokens[v34["best" .. item7 .. "field"]] then
          v34["best" .. item7 .. "field"] = i[1].name
        end
      elseif item then
        v34["best" .. item7 .. "field"] = i[1].name
      end
    end
    return
  end
  Atlas.Features.RefreshFieldData()
  do
    local function hasFieldBound(name)
      if type(Atlas.Data.FieldBounds) ~= "table" then
        return false
      end
      for _, b in ipairs(Atlas.Data.FieldBounds) do
        if b.name == name then
          return true
        end
      end
      return false
    end

    local function countHiveCells(stats)
      if type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
        return 0
      end
      local n = 0
      for _, col in pairs(stats.Honeycomb) do
        if type(col) == "table" then
          for _, cell in pairs(col) do
            if type(cell) == "table" and cell.Type then
              n = n + 1
            end
          end
        end
      end
      return n
    end

    Atlas.Features.SyncBeeCountAndFields = function(stats, refreshDropdowns)
      if type(stats) ~= "table" and Atlas.GameModules and Atlas.GameModules.ClientStatCache and Atlas.GameModules.ClientStatCache.Get then
        local okS, resS = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okS and type(resS) == "table" then
          stats = resS
        end
      end
      local count = Atlas.Player.BeeCount or 0
      if type(stats) == "table" then
        if Atlas.Modules and Atlas.Modules.StatTools and Atlas.Modules.StatTools.CountBees then
          local okC, cVal = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.CountBees, stats)
          if okC and type(cVal) == "number" and cVal > count then
            count = cVal
          end
        end
        local hCount = countHiveCells(stats)
        if hCount > count then
          count = hCount
        end
      end
      local boundsEmpty = (type(Atlas.Data.FieldBounds) ~= "table" or #Atlas.Data.FieldBounds == 0)
      if count > (Atlas.Player.BeeCount or 0) or boundsEmpty then
        Atlas.Player.BeeCount = count
        Atlas.Features.RefreshFieldData()
        if refreshDropdowns ~= false and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.fields and Atlas.UI.Controls then
          local sorted = {}
          for k in pairs(Atlas.State.FieldTokens) do
            table.insert(sorted, k)
          end
          table.sort(sorted)
          for _, entry in ipairs(Atlas.UI.Elements.fields) do
            local dd, sec = entry[1], entry[2]
            if dd and Atlas.UI.Controls.RemoveAllDropdownItems and Atlas.UI.Controls.AddDropdownItem then
              pcall(Atlas.ClientStatCache, Atlas.UI.Controls.RemoveAllDropdownItems, dd)
              if dd.Options and dd.Options.Start then
                pcall(Atlas.ClientStatCache, Atlas.UI.Controls.AddDropdownItem, dd, sec, dd.Options.Start)
              end
              for _, fname in ipairs(sorted) do
                pcall(Atlas.ClientStatCache, Atlas.UI.Controls.AddDropdownItem, dd, sec, fname)
              end
            end
          end
        end
      end
      return Atlas.Player.BeeCount or 0
    end

    Atlas.Features.EnsureFieldTracked = function(fieldName)
      if type(fieldName) ~= "string" or fieldName == "" or fieldName == "None" then
        return false
      end
      if hasFieldBound(fieldName) and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[fieldName] then
        return true
      end
      pcall(Atlas.Features.SyncBeeCountAndFields)
      if hasFieldBound(fieldName) and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[fieldName] then
        return true
      end
      local fz = workspace:FindFirstChild("FlowerZones")
      local zone = fz and fz:FindFirstChild(fieldName)
      if zone and zone.Size and zone.Position then
        local sz = zone.Size
        local half = Vector3.new(sz.X * 0.5 + 5, sz.Y * 0.5 + 100, sz.Z * 0.5 + 5)
        if fieldName == "Clover Field" then
          half = half - Vector3.new(5, 0, 0)
        elseif fieldName == "Blue Flower Field" then
          half = half - Vector3.new(0, 0, 5)
        elseif fieldName == "Stump Field" then
          half = half - Vector3.new(10, 0, 10)
        elseif fieldName == "Pepper Patch" then
          half = half + Vector3.new(0, 0, 10)
        end
        if type(Atlas.Data.FieldBounds) ~= "table" then
          Atlas.Data.FieldBounds = {}
        end
        if not hasFieldBound(fieldName) then
          table.insert(Atlas.Data.FieldBounds, { name = fieldName, min = zone.Position - half, max = zone.Position + half })
        end
        if fieldName ~= "Ant Field" then
          Atlas.State.FieldTokens[fieldName] = true
        end
        if Atlas.State.Trackers and Atlas.State.Trackers.field and not Atlas.State.Trackers.field[fieldName] then
          Atlas.State.Trackers.field[fieldName] = {
            token = {},
            bufftoken = {},
            priotoken = {},
            priotokenloot = {},
            treattoken = {},
            tokenlink = {},
            petal = {},
          }
        end
        return true
      end
      return hasFieldBound(fieldName)
    end
  end
  do
    local onAlertPost = (function(_c1_2)
      return function(p1)
        local i, item
        if p1 ~= "The Gummy Bee wants Gumdrops" then
          if string.find(p1, "+1", 1, true) and string.find(p1, "Sticker", 1, true) then
            if not (Atlas.State.Gates.disconnect or not (Atlas.Config.webhook.enabled and (Atlas.Config.webhook.stickers and Atlas.Config.webhook.url ~= ""))) then
              Atlas.Webhooks.Send("Collected Sticker", string.gsub(p1, "%(Sent To Sticker Inbox%)", "") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
            end
            if Atlas.Config.toys.discard then
              if Atlas.Config.toys.stickers2 then
                _c1_2(true)
              end
              return
            else
              return
            end
          elseif Atlas.Config.toys.printer and string.find(p1, "...and got a", 1, true) then
            item = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.Menus
            i = item.Children.Eggs.Content
            task.wait(1)
            if i:FindFirstChild("EggRows") then
              if Atlas.Runtime.clickButton then
                Atlas.Runtime.clickButton(item.ChildTabs["Eggs Tab"])
              else
                Atlas.ClientStatCache(Atlas.Runtime.fireSignal, item.ChildTabs["Eggs Tab"].MouseButton1Click)
              end
              return
            else
              return
            end
          else
            if Atlas.Config.beesmas.gummybeacon and string.find(p1, "Sights set on", 1, true) then
              i = string.gsub(string.sub(p1, 32), "!\"", "")
              if Atlas.State.FieldTokens[i] then
                Atlas.State.Trackers.gummybeacon = i
                Atlas.TaskManager:Cancel("gummybeacon", true, Atlas.TaskManager.task1, "cancelled", true)
                task.wait(62)
                if Atlas.State.Trackers and not (Atlas.State.Trackers.gummybeacon ~= i) then
                  Atlas.State.Trackers.gummybeacon = nil
                  Atlas.TaskManager.tasks.gummybeacon = nil
                  return
                end
              end
            end
            return
          end
        else
          Atlas.State.Trackers.gummybee = os.clock()
          return
        end
      end
    end)(_R[111])
    local alertHooked = false
    _R[7] = getConnFn(Atlas.Events.ReceiveAlert.OnClientEvent)
    if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
      _R[9] = _R[5]
      v8 = (function(_u1_1, _c1_post)
        return function(p1, p2, p3, p4)
          local i, item, packed
          if Atlas.Config.misc.anonymous then
            p1 = string.gsub(string.gsub(string.gsub(string.gsub(p1, Atlas.Player.LocalPlayer.Name .. "'s", "Your"), Atlas.Player.LocalPlayer.DisplayName .. "'s", "Your"), Atlas.Player.LocalPlayer.Name, "You"), Atlas.Player.LocalPlayer.DisplayName, "You")
            packed = table.pack(Atlas.Services.Players:GetPlayers())
            for i, item in ipairs(table.unpack(packed, 1, packed.n)) do
              if item ~= Atlas.Player.LocalPlayer then
                p1 = string.gsub(string.gsub(p1, item.Name, "Someone"), item.DisplayName, "Someone")
              end
            end
          end
          _u1_1[1][_u1_1[2]](p1, p2, p3, p4)
          _c1_post(p1)
        end
      end)(_openUpv(_uv, _R, 9), onAlertPost)
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
        alertHooked = true
      end
      _closeUpv(_uv, _R, 9)
    end
    if not alertHooked and Atlas.Events and Atlas.Events.ReceiveAlert and Atlas.Events.ReceiveAlert.OnClientEvent then
      Atlas.ConnectionManager:Add("receivealert_fb", Atlas.Events.ReceiveAlert.OnClientEvent:Connect(function(p1)
        task.spawn(onAlertPost, p1)
      end))
    end
  end
  Atlas.ConnectionManager.alerts = function(p1)
    local v11
    if p1 then
      if Atlas.ConnectionManager:Get("alert") then
        if p1 then
          return
        end
      else
        v11 = function(p1)
          local v3, k, text
          local _forStack = {}
          local _pc = 1
          while _pc do
            if _pc <= 40 then
              if _pc <= 17 then
                if _pc <= 13 then
                  if _pc <= 1 then
                    Atlas.Services.RunService.Heartbeat:Wait()
                    text = p1.Text
                    if string.find(text, "Science Bear", 1, true) and (string.find(text, "I've managed to corrupt", 1, true) or (string.find(text, "It seems I was able to corrupt", 1, true) or string.find(text, "Ah ha! My device is glitching out", 1, true))) then
                      _pc = 40
                    else
                      _pc = 13
                    end
                  else
                    return
                  end
                else
                  Atlas.State.Trackers.corruptedfield = v3
                  task.wait(240)
                  if Atlas.State.Trackers then
                    _pc = 61
                  else
                    _pc = 13
                  end
                end
              else
                if _pc <= 38 then
                  table.remove(_forStack)
                  if v3 then
                    _pc = 17
                  else
                    _pc = 13
                  end
                else
                  do local _i, _s, _c = pairs(Atlas.State.FieldTokens); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                  _pc = 52
                end
              end
            else
              if _pc <= 54 then
                if _pc <= 53 then
                  if _pc <= 52 then
                    v3 = nil
                    _pc = 53
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      _pc = 54
                    else
                      _pc = 38
                    end
                  end
                else
                  if string.find(text, k, 1, true) then
                    _pc = 63
                  else
                    _pc = 52
                  end
                end
              else
                if _pc <= 61 then
                  Atlas.State.Trackers.corruptedfield = nil
                  return
                else
                  v3 = k
                  _pc = 38
                end
              end
            end
          end
        end
        Atlas.ConnectionManager:Add("alert", Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.Alerts.ChildAdded:Connect(v11))
        return
      end
    end
    Atlas.ConnectionManager:Cancel("alert")
    return
  end
  _R[7] = getConnFn(Atlas.Events.ServerOfferReward.OnClientEvent)
  v6 = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp
  do
    local popupRef = v6
    v11 = function(payload)
      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        return Atlas.Features.AmuletUtils.ResolvePopupChoice(false, payload, popupRef)
      end
      if Atlas.Runtime and Atlas.Runtime.clickButton then
        return Atlas.Runtime.clickButton(popupRef.NoButton, popupRef, 0.25)
      end
      return Atlas.Runtime.fireSignal(popupRef.NoButton.MouseButton1Click)
    end
    v12 = function(payload)
      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        return Atlas.Features.AmuletUtils.ResolvePopupChoice(true, payload, popupRef)
      end
      if Atlas.Runtime and Atlas.Runtime.clickButton then
        return Atlas.Runtime.clickButton(popupRef.YesButton, popupRef, 0.25)
      end
      return Atlas.Runtime.fireSignal(popupRef.YesButton.MouseButton1Click)
    end
  end
  v13 = (function(_c1_1, _c1_2, _c1_3)
    return function(p1)
      local i, item, v4, v5, v10, v11, v12, v13
      if type(p1) ~= "table" or type(p1[1]) ~= "table" or type(p1[1].Type) ~= "string" then
        return
      end
      if Atlas.State and Atlas.State.Trackers then
        Atlas.State.Trackers.lastOfferedReward = {
          data = p1,
          type = p1[1].Type,
          time = os.clock(),
        }
      end
      if Atlas.State.IsRunning and (Atlas.Config.autofarm.enabled or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled)) then
        v13 = p1[1].Type
        if Atlas.TaskManager.task1 and not (Atlas.TaskManager.task1.name ~= "amulet") and not (v13 ~= "Moon Amulet" and not string.find(v13, "Star Amulet", 1, true)) then
          i = Atlas.ClientStatCache
          v11 = _c1_1.ShouldReplace
          if v13 ~= "Moon Amulet" then
            v12 = Atlas.Config.amulet.star
          else
            v12 = Atlas.Config.amulet.moon
            if not v12 then
              v12 = Atlas.Config.amulet.star
            end
          end
          v10 = i(v11, v12, v13, p1)
          if v10 ~= "disable" then
            if not v10 then
              Atlas.State.Trackers[v13] = os.clock()
            end
          else
            i = Atlas.UI.Controls.ToggleSwitch
            if v13 ~= "Moon Amulet" then
              v4 = Atlas.UI.Elements.toys.staramulet
            else
              v4 = Atlas.UI.Elements.toys.moonamulet
              if not v4 then
                v4 = Atlas.UI.Elements.toys.staramulet
              end
            end
            i(v4, false)
          end
          return
        else
          v11 = {}
          item = v11
          item[1] = { "ant", "Ant Amulet", Atlas.UI.Elements.combat.antamulet }
          item[2] = { "cog", "Cog Amulet", Atlas.UI.Elements.rbc.amulet }
          item[3] = { "kb", "King Beetle Amulet", Atlas.UI.Elements.combat.kbamulet }
          item[4] = { "snail", "Shell Amulet", Atlas.UI.Elements.combat.snailamulet }
          item[5] = { "stickbug", "Stick Bug Amulet", nil }
          for i, item in ipairs(v11) do
            if string.find(v13, item[2], 1, true) then
              v12 = Atlas.Config.amulet[item[1] .. "2"]
              if Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Config.autoprog.auto_amulets and item[1] ~= "cog" then
                local okSt, st = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
                local ams = (okSt and type(st) == "table" and type(st.Amulets) == "table") and st.Amulets or {}
                local want = false
                local rank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
                local function tierUpgrade(curEntry, pat)
                  if curEntry == nil then
                    return true
                  end
                  local newTier = string.match(tostring(v13), pat) or string.match(tostring(v13), "^(%w+)")
                  local oldType = type(curEntry) == "table" and (curEntry.Type or curEntry.Tier) or nil
                  local oldTier = type(oldType) == "string" and (string.match(oldType, "^(%w+)") or oldType) or nil
                  return (rank[newTier] or 0) > (rank[oldTier] or 0)
                end
                if item[1] == "ant" then
                  want = tierUpgrade(ams.Ant, "^(%w+)%s+Ant Amulet")
                elseif item[1] == "kb" then
                  want = (ams.KingBeetle == nil)
                elseif item[1] == "snail" then
                  want = tierUpgrade(ams.Shell, "^(%w+)%s+Shell Amulet")
                elseif item[1] == "stickbug" then
                  want = tierUpgrade(ams.StickBug, "^(%w+)%s+Stick Bug Amulet")
                end
                Atlas.ClientStatCache(want and (_c1_3 or _c1_2) or _c1_2, p1)
                return
              elseif v12 and Atlas.Config.amulet[item[1]] then
                if Atlas.Config.amulet[item[1] .. "old"] then
                  Atlas.ClientStatCache(_c1_2, p1)
                  return
                elseif v12.P1 and v12.Type then
                  v10 = Atlas.ClientStatCache(_c1_1.ShouldReplace, v12, v13, p1)
                  if v10 ~= "disable" then
                    Atlas.ClientStatCache((v10 and (_c1_3 or _c1_2)) or _c1_2, p1)
                  else
                    if item[3] then Atlas.UI.Controls.ToggleSwitch(item[3], false) end
                  end
                  return
                else
                  if item[3] then Atlas.UI.Controls.ToggleSwitch(item[3], false) end
                  return
                end
              else
                return
              end
            end
          end
          return
        end
      else
        return
      end
    end
  end)(Atlas.Features.AmuletUtils, v11, v12)
  do
    local rewardHooked = false
    if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
      _R[9] = nil
      v8 = (function(_u1_1, _c1_2)
        return function(D, S, B)
          local E, U, X = D, S, B
          _u1_1[1][_u1_1[2]](E, U, X)
          _c1_2(E)
        end
      end)(_openUpv(_uv, _R, 9), v13)
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
        rewardHooked = true
      end
      _closeUpv(_uv, _R, 9)
    end
    if not rewardHooked and Atlas.Events and Atlas.Events.ServerOfferReward and Atlas.Events.ServerOfferReward.OnClientEvent then
      local rewardHandler = v13
      Atlas.ConnectionManager:Add("offerreward_fb", Atlas.Events.ServerOfferReward.OnClientEvent:Connect(function(E)
        task.spawn(rewardHandler, E)
      end))
    end
  end
  v6 = function(D)
    local B, Q = D
    local D = B:WaitForChild("PlayerName", 2)
    if D then
      Q = D
      if Q.Value ~= Atlas.Player.LocalPlayer.Name then
        return
      else
        D = B:WaitForChild("BalloonBody", 2)
        if D then
          Q = D
          Atlas.State.Trackers.balloon[B] = { Body = Q }
          return
        else
          return
        end
      end
    else
      return
    end
  end
  Atlas.ConnectionManager.balloons = (function(_c1_1)
    return function(p1)
      local fieldBalloons, v25
      if p1 then
        if Atlas.ConnectionManager:Get("balloons") then
          if p1 then
            return
          end
        else
          fieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
          if not fieldBalloons then
            return
          else
            Atlas.ConnectionManager:Add("balloons", fieldBalloons.ChildAdded:Connect(_c1_1))
            v25 = function(D)
              local S = D
              Atlas.State.Trackers.balloon[S] = nil
            end
            Atlas.ConnectionManager:Add("balloons2", fieldBalloons.ChildRemoved:Connect(v25))
            v25 = function()
              local B = ipairs
              for _, b in B(fieldBalloons:GetChildren()) do
                _c1_1(b)
              end
            end
            Atlas.ThreadManager:Add("balloons", v25)
            return
          end
        end
      end
      if not (Atlas.Config.autofarm.balloons or (Atlas.Config.face.balloons or Atlas.Config.face.gballoons)) then
        Atlas.ConnectionManager:Cancel("balloons")
        Atlas.ConnectionManager:Cancel("balloons2")
        Atlas.State.Trackers.balloon = {}
      end
      return
    end
  end)(v6)
  v11 = {
    ["Black Bear"] = true,
    ["Mother Bear"] = true,
    ["Panda Bear"] = true,
    ["Science Bear"] = true,
    ["Dapper Bear"] = true,
    ["Spirit Bear"] = true,
  }
  v12 = (function(_c1_1)
    return function(p1, p2)
      local i, item, v4, v6, v8, v10, name
      task.wait(0.5)
      i = Atlas.Webhooks.stats
      i["Quests Done"] = i["Quests Done"] + 1
      i = p1 == "CompleteQuest"
      if i then
        i = Atlas.Modules.QuestTypes[p2]
        if p1 ~= "CompleteQuest" then
          name = p2
        elseif i then
          name = i.DisplayName
          if not name then
            name = p2
          end
        else
          name = p2
        end
      elseif p1 ~= "CompleteQuest" then
        name = p2
      elseif i then
        name = i.DisplayName
        if not name then
          name = p2
        end
      else
        name = p2
      end
      if p1 == "CompleteQuest" and i then
        i = i.NPC
        if i then
          p2 = i
        end
      end
      v6 = p1 == "CompleteQuestFromPool"
      if v6 then
        v6 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Totals", "QuestPoolCounts", p2 })
        if p1 ~= "CompleteQuestFromPool" then
          if _c1_1[p2] then
            for i, item in ipairs(Atlas.Modules.NPCTypes[p2].Events) do
              if item.Quest ~= name then
                continue
              else
                v6 = i
              end
              break
            end
          end
        else
          i = Atlas.Modules.QuestTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Quests", "PoolLastQuests", p2 })]
          name = i.DisplayName
          if not name then
            name = i.Name
          end
        end
      elseif p1 ~= "CompleteQuestFromPool" then
        if _c1_1[p2] then
          for i, item in ipairs(Atlas.Modules.NPCTypes[p2].Events) do
            if item.Quest ~= name then
              continue
            else
              v6 = i
            end
            break
          end
        end
      else
        i = Atlas.Modules.QuestTypes[Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Quests", "PoolLastQuests", p2 })]
        name = i.DisplayName
        if not name then
          name = i.Name
        end
      end
      v4 = nil
      if p2 == "Polar Bear" then
        i, item = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Polar Power")
        v4 = item
      end
      v8 = Atlas.Webhooks.Send
      if p1 ~= "CompleteQuestFromPool" or not name then
        name = p2 .. ": " .. name
      end
      if p2 == "Polar Bear" then
        if not v4 then
          v4 = 0
        end
        v10 = "Polar Power: " .. v4 .. " <:PolarPower:1290695100439072798>\n"
        if not v10 then
          if v6 then
            v10 = "Total " .. string.gsub(p2, "Bear 2", "Bear") .. " Quests: " .. v6 .. "\n"
            if not v10 then
              v10 = ""
            end
          else
            v10 = ""
          end
        end
      elseif v6 then
        v10 = "Total " .. string.gsub(p2, "Bear 2", "Bear") .. " Quests: " .. v6 .. "\n"
        if not v10 then
          v10 = ""
        end
      else
        v10 = ""
      end
      v8(name, v10 .. "Timestamp: <t:" .. os.time() .. ":R>")
      return
    end
  end)(v11)
  _R[7] = require(Atlas.Events).ClientCall
  if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
    _R[9] = _R[5]
    v8 = (function(_c1_1, _u1_2)
      return function(...)
        local varargs = table.pack(...)
        local i, item, v6, i2, item2, k, v11, i3, item3, v15, i4, item4
        local i5, item5, v24, v25, v26, v32, v34, v35
        i = {}
        table.move(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n, 1, i)
        v24 = i[1]
        v25 = i[2]
        if v24 ~= "CompleteQuest" and v24 ~= "CompleteQuestFromPool" or not Atlas.State.Gates or (Atlas.State.Gates.disconnect or not (Atlas.Config.webhook.enabled and Atlas.Config.webhook.questdone)) then
          if v24 ~= "ConstructHiveCellFromEgg" then
            if v24 == "PlanterModelCollect" then
              i = Atlas.Webhooks.stats
              i["Total Planters"] = i["Total Planters"] + 1
            end
            return _u1_2[1][_u1_2[2]](table.unpack(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n))
          end
        elseif Atlas.Config.webhook.url ~= "" then
          Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
          v35 = function()
              _c1_1(v24, v25)
              return
            end
          Atlas.ThreadManager:Add(Atlas.State.SyncCounter, v35)
          return _u1_2[1][_u1_2[2]](table.unpack(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n))
        elseif v24 ~= "ConstructHiveCellFromEgg" then
          if v24 == "PlanterModelCollect" then
            i = Atlas.Webhooks.stats
            i["Total Planters"] = i["Total Planters"] + 1
          end
          return _u1_2[1][_u1_2[2]](table.unpack(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n))
        end
        v26 = table.pack(_u1_2[1][_u1_2[2]](table.unpack(table.pack(table.unpack(varargs, 1, varargs.n)), 1, (table.pack(table.unpack(varargs, 1, varargs.n))).n)))
        item = v26[1]
        i3 = v26[3]
        i2 = v26[4]
        item2 = v26[5]
        if v26[2] then
          i5 = Atlas.Player.BeeCount
          v34 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          v34.Eggs[i[4]] = item
          v34.Honeycomb = i3
          v34.DiscoveredBees = i2
          v34.Totals.EggUses = item2
          Atlas.ClientStatCache(Atlas.Modules.GateManager)
          v32 = Atlas.ClientStatCache(Atlas.Modules.StatTools.CountBees, v34)
          if not v32 then
            v32 = 0
          end
          Atlas.Player.BeeCount = v32
          Atlas.Features.RefreshFieldData()
          Atlas.State.Gates.gates = {}
          if Atlas.Movement and Atlas.Movement.ClearCannonLocks then
            Atlas.Movement.ClearCannonLocks()
          end
          Atlas.State.Trackers.giftedbasicnextwake = nil
          Atlas.State.Trackers.mutationsnextwake = nil
          Atlas.State.Trackers.rjnextwake = nil
          v11 = {}
          item = v11
          item[1] = "Red HQ"
          item[2] = "Blue HQ"
          item[3] = "Dapper Shop"
          item[4] = "Badge Guild"
          item[5] = "Ace Room"
          for i, item in ipairs(v11) do
            if Atlas.ClientStatCache(Atlas.Modules.StatReqs, v34, require(workspace.Toys[item].HideRequirements)) then
              Atlas.State.Gates.gates[string.gsub(item, " ", "")] = true
            end
          end
          if Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[2] and Atlas.UI.ActiveBeeSelect[3] == "Select Position" then
            Atlas.ClientStatCache(Atlas.UI.ActiveBeeSelect[2], Atlas.UI.ActiveBeeSelect[1], Atlas.Config.hive, "bee", i3)
          end
          if Atlas.Player.BeeCount % 5 ~= 0 then
            if i5 < 15 then
              if 15 <= Atlas.Player.BeeCount then
                i = {}
                item3 = i
                item3[1] = "quests"
                item3[2] = "rbc"
                for i3, item3 in ipairs(i) do
                  Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item3].bestbluefield, "Pine Tree Forest")
                  Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item3].bestredfield, "Rose Field")
                end
              elseif i5 < 5 and 5 <= Atlas.Player.BeeCount then
                i = {}
                item5 = i
                item5[1] = "quests"
                  item5[2] = "rbc"
                for i5, item5 in ipairs(i) do
                  Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestbluefield, "Bamboo Field")
                  Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestredfield, "Strawberry Field")
                  Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestwhitefield, "Spider Field")
                end
              end
            elseif i5 < 5 and 5 <= Atlas.Player.BeeCount then
              i = {}
              item5 = i
              item5[1] = "quests"
                item5[2] = "rbc"
              for i5, item5 in ipairs(i) do
                Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestbluefield, "Bamboo Field")
                Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestredfield, "Strawberry Field")
                Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestwhitefield, "Spider Field")
              end
            end
          else
            for i2, item2 in ipairs(Atlas.UI.Elements.fields) do
              v15 = item2[1]
              i3 = item2[2]
              Atlas.ClientStatCache(Atlas.UI.Controls.RemoveAllDropdownItems, v15)
              if v15.Options and v15.Options.Start then
                Atlas.ClientStatCache(Atlas.UI.Controls.AddDropdownItem, v15, i3, v15.Options.Start)
              end
              v6 = {}
              for k in pairs(Atlas.State.FieldTokens) do
                table.insert(v6, k)
              end
              table.sort(v6)
              for i4, item4 in ipairs(v6) do
                Atlas.ClientStatCache(Atlas.UI.Controls.AddDropdownItem, v15, i3, item4)
              end
            end
            do
              local _subInit_1 = if i5 < 15 then 128 else 296
              local _forStack_1 = {}
              local _pc_1 = _subInit_1
              while _pc_1 and _pc_1 ~= 168 do
                if _pc_1 <= 170 then
                  if _pc_1 <= 128 then
                    if _pc_1 <= 37 then
                      if _pc_1 <= 16 then
                        Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item3].bestbluefield, "Pine Tree Forest")
                        Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item3].bestredfield, "Rose Field")
                        _pc_1 = 37
                      else
                        local _lf = _forStack_1[#_forStack_1]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i3 = _gv0
                          item3 = _gv1
                          _pc_1 = 16
                        else
                          _pc_1 = 157
                        end
                      end
                    else
                      if 15 <= Atlas.Player.BeeCount then
                        _pc_1 = 170
                      else
                        _pc_1 = 296
                      end
                    end
                  else
                    if _pc_1 <= 157 then
                      table.remove(_forStack_1)
                      _pc_1 = 168
                    else
                      i = {}
                      item3 = i
                      item3[1] = "quests"
                      item3[2] = "rbc"
                      do local _i, _s, _c = ipairs(i); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 37
                    end
                  end
                else
                  if _pc_1 <= 286 then
                    if _pc_1 <= 282 then
                      if _pc_1 <= 263 then
                        Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestbluefield, "Bamboo Field")
                        Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestredfield, "Strawberry Field")
                        Atlas.ClientStatCache(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements[item5].bestwhitefield, "Spider Field")
                        _pc_1 = 286
                      else
                        table.remove(_forStack_1)
                        _pc_1 = 168
                      end
                    else
                      local _lf = _forStack_1[#_forStack_1]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i5 = _gv0
                        item5 = _gv1
                        _pc_1 = 263
                      else
                        _pc_1 = 282
                      end
                    end
                  else
                    if _pc_1 <= 287 then
                      i = {}
                      item5 = i
                      item5[1] = "quests"
                      item5[2] = "rbc"
                      do local _i, _s, _c = ipairs(i); table.insert(_forStack_1, _prepGenIter(_i, _s, _c)) end
                      _pc_1 = 286
                    else
                      if i5 < 5 and 5 <= Atlas.Player.BeeCount then
                        _pc_1 = 287
                      else
                        _pc_1 = 168
                      end
                    end
                  end
                end
              end
            end
          end
        end
        return unpack(v26)
      end
    end)(v12, _openUpv(_uv, _R, 9))
    do
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
      end
    end
    _closeUpv(_uv, _R, 9)
  end
  v6 = function(D)
    local Q, E, U = D
    local D = Q:WaitForChild("Plane", 2)
    if D then
      E = D
      if Atlas.State.Trackers then
        D = Atlas.Movement.RawHelper(E.Position)
        if D then
          U = D
          Atlas.TaskManager.tasks.clouds = true
          if Atlas.TaskManager.task2 then
            if Atlas.TaskManager.context.avoid then
              Atlas.State.Trackers.cloud[Q] = { Plane = E, Field = U }
            else
              if U == Atlas.State.CurrentField and Atlas.TaskManager.priority.clouds < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
              end
              Atlas.State.Trackers.cloud[Q] = { Plane = E, Field = U }
            end
            return
          end
          Atlas.State.Trackers.cloud[Q] = { Plane = E, Field = U }
        end
      end
    end
  end
  Atlas.ConnectionManager.clouds = (function(_c1_1)
    return function(p1)
      local clouds, v25
      if p1 then
        if Atlas.ConnectionManager:Get("clouds") then
          if p1 then
            return
          end
        else
          clouds = workspace:FindFirstChild("Clouds")
          if not clouds then
            return
          else
            Atlas.ConnectionManager:Add("clouds", clouds.ChildAdded:Connect(_c1_1))
            v25 = function(D)
              local S = D
              Atlas.State.Trackers.cloud[S] = nil
            end
            Atlas.ConnectionManager:Add("clouds2", clouds.ChildRemoved:Connect(v25))
            v25 = function()
              local B = ipairs
              for _, b in B(clouds:GetChildren()) do
                _c1_1(b)
              end
            end
            Atlas.ThreadManager:Add("clouds", v25)
            return
          end
        end
      end
      Atlas.ConnectionManager:Cancel("clouds")
      Atlas.ConnectionManager:Cancel("clouds2")
      Atlas.State.Trackers.cloud = {}
      return
    end
  end)(v6)
  v6 = clear_teleport_queue
  if v6 then
    _R[7] = v6
  else
    v6 = clearteleportqueue
    if v6 then
      _R[7] = v6
    else
      _R[7] = clearqueueonteleport
    end
  end
  v6 = queue_on_teleport
  if v6 then
    v8 = v6
  else
    v6 = queueonteleport
    if v6 then
      v8 = v6
    else
      v8 = queueteleport
    end
  end
  local function buildRejoinPayload()
    if type(Atlas.RemoteBase) == "string" and #Atlas.RemoteBase > 0 then
      return string.format("loadstring(game:HttpGet(%q))(%q)", Atlas.RemoteBase .. "/init.lua", Atlas.RemoteBase)
    end
    local baseDir = (type(Atlas.BaseDir) == "string" and #Atlas.BaseDir > 0) and Atlas.BaseDir or "bss/atlas_bss"
    return string.format(
      "local p=%q; local f=(type(loadfile)=='function' and loadfile(p)) or (type(readfile)=='function' and loadstring(readfile(p))); if f then f(%q) end",
      baseDir .. "/init.lua",
      baseDir
    )
  end
  v6 = Atlas.Services.GetService("GuiService").ErrorMessageChanged
  v143 = (function(_c1_1, _c1_2)
    return function(p1)
      local v1, v36
      if p1 ~= "DisconnectClientRequest" and not Atlas.State.Gates.disconnect and (Atlas.Config.webhook.enabled and Atlas.Config.webhook.disconnect and Atlas.Config.webhook.url ~= "" or Atlas.Config.webhook.dashboard and (Atlas.Config.webhook.key ~= "" and Atlas.State.Gates.dashboard)) then
        Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
        v36 = function()
          local v1_2, v2, v3, v4, v5, v8
          if Atlas.Config.webhook.enabled and Atlas.Config.webhook.disconnect and Atlas.Config.webhook.url ~= "" then
            v5 = {
              Method = "POST",
              Url = Atlas.Config.webhook.url,
              Headers = { ["Content-Type"] = "application/json" },
            }
            v4 = Atlas.Services.HttpService
            v2 = v4
            v4 = v4.JSONEncode
            v3 = { username = "Atlas BSS", avatar_url = Atlas.Runtime.GetUrl("icon.png") }
            if Atlas.Config.webhook.disconnectid then
              v8 = "<@" .. Atlas.Config.webhook.disconnectid .. "> " .. p1
              if not v8 then
                v8 = p1
              end
            else
              v8 = p1
            end
            v3.content = v8
            v5.Body = v4(v2, v3)
            Atlas.Utils.HttpRequest(v5)
          end
          if Atlas.Config.webhook.dashboard then
            if Atlas.Config.webhook.key ~= "" and Atlas.State.Gates.dashboard then
              v8 = {
                Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                Method = "POST",
                Url = "https://api.gumtune.net/logs/batch_new",
              }
              v4 = Atlas.Services.HttpService
              v3 = v4
              v1_2 = v4.JSONEncode
              v4 = {
                roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId),
                logs = {
                  { log_level = "error", content = "Kick message: " .. p1 },
                },
              }
              v8.Body = v1_2(v3, v4)
              Atlas.Utils.HttpRequest(v8)
            end
            return
          else
            return
          end
        end
        Atlas.ThreadManager:Add(Atlas.State.SyncCounter, v36)
      end
      Atlas.State.IsRunning = nil
      Atlas.State.Gates.disconnect = true
      Atlas.TaskManager.context.cancelled = true
      v1 = Atlas.Webhooks.stats
      v1.Disconnects = v1.Disconnects + 1
      if Atlas.Config.misc.autorejoin then
        pcall(function() Atlas.Services.TeleportService:TeleportCancel() end)
        if _c1_1 then
          pcall(_c1_1)
        end
        if _c1_2 then
          pcall(_c1_2, buildRejoinPayload())
        end
        pcall(function() Atlas.Services.TeleportService:Teleport(game.PlaceId, Atlas.Player.LocalPlayer) end)
        return
      else
        return
      end
    end
  end)(_R[7], v8)
  Atlas.Features.SoftRejoin = (function(_c1_1, _c1_2)
    return function(reason)
      if not (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.autorejoin) then
        return false
      end
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
        Atlas.UI.Console.warn("[Rejoin]", tostring(reason or "SoftRejoin triggered"))
      end
      Atlas.State.IsRunning = nil
      Atlas.State.Gates.disconnect = true
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
      pcall(function() Atlas.Services.TeleportService:TeleportCancel() end)
      if _c1_1 then
        pcall(_c1_1)
      end
      if _c1_2 then
        pcall(_c1_2, buildRejoinPayload())
      end
      pcall(function() Atlas.Services.TeleportService:Teleport(game.PlaceId, Atlas.Player.LocalPlayer) end)
      return true
    end
  end)(_R[7], v8)
  Atlas.ConnectionManager:Add("disconnect", v6:Connect(v143))
  v143 = (function(_c1_1, _c1_2)
    return function()
      if not (Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.autorejoin) then
        return
      end
      task.wait(3)
      pcall(function() Atlas.Services.TeleportService:TeleportCancel() end)
      if _c1_1 then
        pcall(_c1_1)
      end
      if _c1_2 then
        pcall(_c1_2, buildRejoinPayload())
      end
      pcall(function() Atlas.Services.TeleportService:Teleport(game.PlaceId, Atlas.Player.LocalPlayer) end)
      return
    end
  end)(_R[7], v8)
  Atlas.ConnectionManager:Add("reconnect", Atlas.Services.TeleportService.TeleportInitFailed:Connect(v143))
  v11 = { ["Coconut Crab (Lvl 12)"] = Atlas.State.Trackers.cococrab, ["King Beetle (Lvl 7)"] = Atlas.State.Trackers.kingbeetle, ["Stump Snail (Lvl 6)"] = Atlas.State.Trackers.stumpsnail, ["Tunnel Bear (Lvl 9)"] = Atlas.State.Trackers.tunnelbear }
  v12 = {
    Aphid = Atlas.State.Trackers.aphid,
    Stick = Atlas.State.Trackers.stickbug,
    Snowbear = Atlas.State.Trackers.snowbear,
    ["Windy Bee"] = Atlas.State.Trackers.windymob,
    ["Commando Chick"] = Atlas.State.Trackers.commando,
    ["Gifted Vicious"] = Atlas.State.Trackers.viciousgifted,
    Vicious = Atlas.State.Trackers.vicious,
  }
  v13 = {
    Ladybug = true,
    ["Rhino Beetle"] = true,
    Spider = true,
    Mantis = true,
    Scorpion = true,
    Werewolf = true,
  }
  v14 = {
    ["Stump Snail"] = true,
    ["Mondo Chick"] = true,
    ["King Beetle"] = true,
    ["Coconut Crab"] = true,
    ["Commando Chick"] = true,
    Snowbear = true,
    ["Tunnel Bear"] = true,
  }
  local VICIOUS_FIELD_META = {
    ["Clover Field"]       = { reqBees = 0,  minLvl = 1,  maxLvl = 3 },
    ["Spider Field"]       = { reqBees = 5,  minLvl = 4,  maxLvl = 5 },
    ["Cactus Field"]       = { reqBees = 15, minLvl = 6,  maxLvl = 8 },
    ["Rose Field"]         = { reqBees = 15, minLvl = 6,  maxLvl = 8 },
    ["Mountain Top Field"] = { reqBees = 25, minLvl = 8,  maxLvl = 10 },
    ["Pepper Patch"]       = { reqBees = 35, minLvl = 10, maxLvl = 12 },
  }

  local ViciousUtils = {}
  ViciousUtils.FieldMeta = VICIOUS_FIELD_META

  function ViciousUtils.ResolveField(pos)
    if not pos then
      return nil
    end
    if Atlas.Movement and Atlas.Movement.RawHelper then
      local direct = Atlas.Movement.RawHelper(pos)
      if direct then
        return direct
      end
    end
    local zones = workspace and workspace:FindFirstChild("FlowerZones")
    if not zones then
      return nil
    end
    local bestName, bestDist = nil, 95
    for _, z in ipairs(zones:GetChildren()) do
      if z:IsA("BasePart") or (z.Position ~= nil and z.Size ~= nil) then
        local dx = pos.X - z.Position.X
        local dz = pos.Z - z.Position.Z
        local halfX = z.Size.X * 0.5
        local halfZ = z.Size.Z * 0.5
        local ex = math.max(0, math.abs(dx) - halfX)
        local ez = math.max(0, math.abs(dz) - halfZ)
        local edgeDist = math.sqrt(ex * ex + ez * ez)
        if edgeDist < bestDist and math.abs(pos.Y - z.Position.Y) <= 120 then
          bestDist = edgeDist
          bestName = z.Name
        end
      end
    end
    return bestName
  end

  function ViciousUtils.IsFieldUnlocked(fieldName)
    if type(fieldName) ~= "string" then
      return false
    end
    local meta = VICIOUS_FIELD_META[fieldName]
    local beeCount = (Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0
    if meta then
      return beeCount >= meta.reqBees
    end
    if Atlas.State and Atlas.State.FieldTokens and Atlas.State.FieldTokens[fieldName] ~= nil then
      return true
    end
    return false
  end

  function ViciousUtils.CheckDailyAllow(isGifted, isThorn)
    local cfg = Atlas.Config and Atlas.Config.combat
    if not cfg or not cfg.viciousdaily then
      return true
    end
    local okT, dailyTs = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "SystemTimes", "DailyVStingers" })
    if not okT or type(dailyTs) ~= "number" or (os.time() - dailyTs) > 86400 then
      return true
    end
    if isGifted or isThorn then
      return (cfg.viciousignore == true) or (cfg.viciousgifted == true)
    end
    return false
  end

  function ViciousUtils.MatchesLiveTarget(model, info)
    local cfg = Atlas.Config and Atlas.Config.combat
    if not cfg or not cfg.vicious or type(info) ~= "table" then
      return false
    end
    if not model or not model.Parent or not info.root then
      return false
    end
    if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.viciousIgnored and Atlas.State.Trackers.viciousIgnored[model] then
      return false
    end
    if not ViciousUtils.IsFieldUnlocked(info.field) then
      return false
    end
    local minL = tonumber(cfg.viciousmin) or 1
    local maxL = tonumber(cfg.viciousmax) or 12
    if minL > maxL then minL, maxL = maxL, minL end
    local lvl = tonumber(info.lvl) or 1
    if lvl < minL or lvl > maxL then
      return false
    end
    if cfg.viciousgifted and not info.gifted then
      return false
    end
    return ViciousUtils.CheckDailyAllow(info.gifted == true, false)
  end

  function ViciousUtils.MatchesThornTarget(thModel, info)
    local cfg = Atlas.Config and Atlas.Config.combat
    if not cfg or not cfg.vicious or type(info) ~= "table" then
      return false
    end
    local part = info.part
    if not thModel or not thModel.Parent or not part or not part.Parent then
      return false
    end
    local okP, tr, pos = pcall(function() return part.Transparency, part.Position end)
    if not okP or (tonumber(tr) or 1) >= 0.85 or not pos or pos.Y <= -20 or pos.Y >= 260 then
      return false
    end
    local trk = Atlas.State and Atlas.State.Trackers
    if trk and trk.viciousBackoff and (trk.viciousBackoff[thModel] or 0) > os.clock() then
      return false
    end
    local field = info.field or ViciousUtils.ResolveField(pos)
    if not field then
      return false
    end
    info.field = field
    info.pos = pos
    if not ViciousUtils.IsFieldUnlocked(field) then
      return false
    end
    local minL = tonumber(cfg.viciousmin) or 1
    local maxL = tonumber(cfg.viciousmax) or 12
    if minL > maxL then minL, maxL = maxL, minL end
    local meta = VICIOUS_FIELD_META[field]
    if meta and (meta.minLvl > maxL or meta.maxLvl < minL) then
      return false
    end
    return ViciousUtils.CheckDailyAllow(false, true)
  end

  function ViciousUtils.HasActionableTarget()
    local cfg = Atlas.Config and Atlas.Config.combat
    local trk = Atlas.State and Atlas.State.Trackers
    if not cfg or not cfg.vicious or not trk then
      return false
    end
    for _, tbl in ipairs({ trk.viciousgifted, trk.vicious }) do
      if type(tbl) == "table" then
        for m, info in pairs(tbl) do
          if not m or not m.Parent then
            tbl[m] = nil
          elseif ViciousUtils.MatchesLiveTarget(m, info) then
            return true
          end
        end
      end
    end
    if type(trk.viciousSpikes) == "table" then
      for th, info in pairs(trk.viciousSpikes) do
        if not th or not th.Parent then
          trk.viciousSpikes[th] = nil
        elseif ViciousUtils.MatchesThornTarget(th, info) then
          return true
        end
      end
    end
    return false
  end

  function ViciousUtils.SyncTask(cancelNow)
    local active = ViciousUtils.HasActionableTarget()
    if active then
      Atlas.TaskManager.tasks.vicious = true
      if cancelNow and Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("vicious", true, Atlas.TaskManager.task1, "cancelled", true)
      end
    elseif cancelNow and Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("vicious", nil, Atlas.TaskManager.task1, "cancelled", true)
    else
      Atlas.TaskManager.tasks.vicious = nil
    end
    return active
  end

  Atlas.Features.ViciousUtils = ViciousUtils

  v143 = (function(_c1_1, _c1_2)
    return function(p1)
      local target, k, v4, v7, name, hrp
      name = p1.Name
      target = _c1_1[name]
      if target then
        if name == "Stump Snail (Lvl 6)" then
          Atlas.TaskManager.tasks.avoidsnail = true
        end
        target[p1] = true
        return
      elseif name ~= "Mondo Chick (Lvl 8)" then
        local mTypeObj = p1:FindFirstChild("MonsterType")
        local mTypeVal = (mTypeObj and type(mTypeObj.Value) == "string") and mTypeObj.Value or ""
        local isGiftedVicious = (mTypeVal == "Gifted Vicious Bee") or (string.find(name, "Gifted Vicious", 1, true) ~= nil)
        local isVicious = isGiftedVicious or (mTypeVal == "Vicious Bee") or (string.find(name, "Vicious", 1, true) ~= nil)
        if isVicious then
          hrp = p1:WaitForChild("HumanoidRootPart", 2) or p1.PrimaryPart or p1:FindFirstChildWhichIsA("BasePart", true)
          if hrp then
            v7 = ViciousUtils.ResolveField(hrp.Position)
            if v7 then
              local dest = isGiftedVicious and Atlas.State.Trackers.viciousgifted or Atlas.State.Trackers.vicious
              local lvl = tonumber(string.match(p1.Name, "%d+")) or 1
              dest[p1] = { gifted = isGiftedVicious, lvl = lvl, field = v7, root = hrp }
              Atlas.TaskManager.tasks.avoidvicious = true
              Atlas.State.Trackers.viciousold = nil
              ViciousUtils.SyncTask(true)
            end
          end
          return
        end
        for k, v4 in pairs(_c1_2) do
          if k ~= "Vicious" and k ~= "Gifted Vicious" and string.find(name, k, 1, true) then
            if k ~= "Aphid" then
              v4[p1] = true
              return
            elseif Atlas.Config.combat.aphid then
              hrp = p1:WaitForChild("HumanoidRootPart", 2)
              if hrp then
                target = Atlas.Movement.RawHelper(hrp.Position)
                if target then
                  Atlas.TaskManager.tasks.avoidaphid = true
                  Atlas.State.Trackers.aphidold = nil
                  v4[p1] = { field = target, root = hrp }
                  return
                else
                  return
                end
              else
                return
              end
            else
              return
            end
          end
        end
        Atlas.State.Trackers.mob[p1] = true
        if Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge"
          and type(name) == "string" and string.find(name, "Ant", 1, true)
          and not (Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name == "sprinklers") then
          Atlas.TaskManager.context.cancelled2 = true
        end
        if Atlas.Config.combat.avoidmobs and (string.find(name, "Ladybug", 1, true) or (string.find(name, "Rhino", 1, true) or not (name ~= "Spider (Lvl 4)" and not string.find(name, "Mantis", 1, true) and not (string.find(name, "Scorpion", 1, true) or not (name ~= "Werewolf (Lvl 7)"))))) then
          local function isMobRelevant(mobObj)
            local mHrp = mobObj:FindFirstChild("HumanoidRootPart") or mobObj.PrimaryPart
            if not mHrp or not mHrp.Position then
              return true
            end
            local curF = Atlas.State and Atlas.State.CurrentField
            if curF and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(mHrp.Position) == curF then
              return true
            end
            local pHrp = Atlas.Player and Atlas.Player.HRP
            if pHrp and pHrp.Position then
              return (mHrp.Position - pHrp.Position).Magnitude <= 55
            end
            return true
          end
          v4 = os.clock()
          target = p1:FindFirstChild("Target")
          while true do
            if os.clock() - v4 < 1 then
              if target then
                if target.Value and not (target.Value.Name ~= Atlas.Player.LocalPlayer.Name) and isMobRelevant(p1) then
                  Atlas.TaskManager:Cancel("avoidmobs", true, Atlas.TaskManager.task2, "cancelled2", true)
                end
              else
                Atlas.Services.RunService.Heartbeat:Wait()
                target = p1:FindFirstChild("Target")
                continue
              end
            elseif target then
              if target.Value and not (target.Value.Name ~= Atlas.Player.LocalPlayer.Name) and isMobRelevant(p1) then
                Atlas.TaskManager:Cancel("avoidmobs", true, Atlas.TaskManager.task2, "cancelled2", true)
              end
            end
            return
          end
        else
          return
        end
      else
        Atlas.State.Trackers.mondo = p1
        Atlas.TaskManager.tasks.avoidmondo = true
        if Atlas.TaskManager.task1 and Atlas.TaskManager.tasks.mondo
          and Atlas.TaskManager.task1.name ~= "antchallenge"
          and (not Atlas.TaskManager.priority or not Atlas.TaskManager.priority.mondo or not Atlas.TaskManager.task1.priority or Atlas.TaskManager.priority.mondo < Atlas.TaskManager.task1.priority) then
          Atlas.TaskManager.context.cancelled = true
        elseif Atlas.TaskManager.task2 and Atlas.TaskManager.tasks.avoidmondo and Atlas.State.CurrentField == "Mountain Top Field" then
          Atlas.TaskManager.context.cancelled2 = true
        end
        return
      end
    end
  end)(v11, v12)
  Atlas.ConnectionManager:Add("monsters", workspace.Monsters.ChildAdded:Connect(v143))
  v149 = (function(_c1_1, _c1_2)
    return function(p1)
      local v4, k, v, name
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mob then
        Atlas.State.Trackers.mob[p1] = nil
      end
      name = p1.Name
      v4 = _c1_1[name]
      if v4 then
        v4[p1] = nil
        return
      elseif name ~= "Mondo Chick (Lvl 8)" then
        if Atlas.State and Atlas.State.Trackers then
          if Atlas.State.Trackers.vicious and Atlas.State.Trackers.vicious[p1] then
            Atlas.State.Trackers.vicious[p1] = nil
          end
          if Atlas.State.Trackers.viciousgifted and Atlas.State.Trackers.viciousgifted[p1] then
            Atlas.State.Trackers.viciousgifted[p1] = nil
          end
          if Atlas.State.Trackers.viciousIgnored then
            Atlas.State.Trackers.viciousIgnored[p1] = nil
          end
          if Atlas.State.Trackers.viciousold and Atlas.State.Trackers.viciousold[1] == p1 then
            Atlas.State.Trackers.viciousold = nil
          end
          if not next(Atlas.State.Trackers.vicious) and not next(Atlas.State.Trackers.viciousgifted) then
            Atlas.TaskManager.tasks.avoidvicious = nil
          end
        end
        for k, v in pairs(_c1_2) do
          if k ~= "Vicious" and k ~= "Gifted Vicious" and string.find(name, k, 1, true) then
            v[p1] = nil
            if k == "Aphid" then
              if not next(Atlas.State.Trackers.aphid) then
                Atlas.TaskManager.tasks.avoidaphid = nil
              end
            end
            return
          end
        end
        Atlas.State.Trackers.mob[p1] = nil
        return
      else
        Atlas.State.Trackers.mondo = nil
        Atlas.TaskManager.tasks.avoidmondo = nil
        return
      end
    end
  end)(v11, v12)
  Atlas.ConnectionManager:Add("monsters2", workspace.Monsters.ChildRemoved:Connect(v149))
  v149 = (function(_c1_1)
    return function()
      local i, item, packed
      packed = table.pack(workspace.Monsters:GetChildren())
      for i, item in ipairs(table.unpack(packed, 1, packed.n)) do
        _c1_1(item)
      end
      return
    end
  end)(v143)
  Atlas.ThreadManager:Add("monsters", v149)
  _R[7] = getConnFn(Atlas.Events.ServerMonsterEvent.OnClientEvent)
  if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
    _R[9] = _R[5]
    v8 = (function(_u1_3)
      return function(p1)
        if type(p1) ~= "table" or p1.Action ~= "Damage" or not (Atlas.Config.antilag.main or Atlas.Config.antilag.particles) then
          _u1_3[1][_u1_3[2]](p1)
        end
        return
      end
    end)(_openUpv(_uv, _R, 9))
    do
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
      end
    end
    _closeUpv(_uv, _R, 9)
  end
  do
    local bugMap, bossMap = v13, v14
    local function onServerMonsterKill(p1)
      if type(p1) ~= "table" or p1.Action ~= "Kill" then
        return
      end
      if Atlas.Webhooks and Atlas.Webhooks.stats then
        local mType = p1.MonsterType
        local amt = p1.Amount or 1
        if mType and bugMap[mType] then
          Atlas.Webhooks.stats["Total Bug Kills"] = (Atlas.Webhooks.stats["Total Bug Kills"] or 0) + amt
        elseif mType and bossMap[mType] then
          Atlas.Webhooks.stats["Total Boss Kills"] = (Atlas.Webhooks.stats["Total Boss Kills"] or 0) + amt
        elseif mType == "Windy Bee" then
          Atlas.Webhooks.stats["Total Windy Kills"] = (Atlas.Webhooks.stats["Total Windy Kills"] or 0) + amt
        elseif type(mType) == "string" and string.find(mType, "Vicious Bee", 1, true) then
          Atlas.Webhooks.stats["Total Vicious Kills"] = (Atlas.Webhooks.stats["Total Vicious Kills"] or 0) + amt
        end
      end
      if Atlas.State.Trackers and Atlas.State.Trackers.killtimes then
        local sp = p1.Spawner
        local spName = (type(sp) == "string" and sp)
          or (typeof and typeof(sp) == "Instance" and sp.Name)
          or (type(sp) == "table" and type(sp.Name) == "string" and sp.Name)
          or nil
        if spName then
          Atlas.State.Trackers.killtimes[spName] = os.time()
        end
      end
    end
    if Atlas.Events and Atlas.Events.ServerMonsterEvent and Atlas.Events.ServerMonsterEvent.OnClientEvent then
      Atlas.ConnectionManager:Add("servermonsterevent_kill", Atlas.Events.ServerMonsterEvent.OnClientEvent:Connect(onServerMonsterKill))
    end
  end
  _R[7] = Atlas.Modules.CameraTools.DisablePlayerMovement
  if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
    _R[9] = _R[5]
    v8 = (function(_u1_1)
      return function()
        Atlas.TaskManager.context.cancelled = true
        _u1_1[1][_u1_1[2]]()
        return
      end
    end)(_openUpv(_uv, _R, 9))
    do
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
      end
    end
    _closeUpv(_uv, _R, 9)
  end
  v11 = {
    AquaWave = true,
    BeamShot = true,
    BeesmasLightsFallingStar = true,
    Bubble = true,
    BubbleBloatCollect = true,
    CCRocket = true,
    CCRocketCrosshairs = true,
    CCRocketCrosshairsOld = true,
    DiamondDrain = true,
    EggShield = true,
    FallingCoal = true,
    FallingCoconut = true,
    FallingSnowflake = true,
    FallingStar = true,
    FieldRectPulses = true,
    GoldenRake = true,
    GummyStar = true,
    Gummyball = true,
    HoneyHammer = true,
    InspireStar = true,
    JellyBeanToss = true,
    KickableCoconut = true,
    KickedComboCoconut = true,
    LocalFlames = true,
    MechsquitoShot = true,
    MythicMeteor = true,
    OrbExplode = true,
    PartyPopper = true,
    PetalShuriken = true,
    PluckedPetal = true,
    PopStar = true,
    PorcelainDipperAbility = true,
    PuffshroomSporeThrow = true,
    RectPulse = true,
    RingPulse = true,
    ScorchingStar = true,
    SnowballThrow = true,
    SnowflakeBreeze = true,
    SpotlightBeam = true,
    StarSaw = true,
    StarShowerGuide = true,
    StickerTokenBeam = true,
    SweepArch = true,
    Triangulate = true,
    WaterRipple = true,
  }
  v12 = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
  }
  _R[7] = getConnFn(Atlas.Events.LocalFX.OnClientEvent)
  v13 = Atlas.Config.autoquest
  v14 = Atlas.Config.autofarm
  v6 = (function(_c1_1)
    return function(p1, p2)
      if not (p1.Target ~= Atlas.Player.LocalPlayer or not _c1_1.showers) then
        Atlas.State.Trackers.shower[p1.Pos] = { Start = p2, End = p2 + 2 }
        Atlas.TaskManager.tasks.showers = true
        if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.showers < Atlas.TaskManager.task2.priority then
          Atlas.TaskManager.context.cancelled2 = true
          return
        end
      end
      return
    end
  end)(v14)
  v15 = { FallingStar = v6, BeesmasLightsFallingStar = v6 }
  v16 = function(p1, p2)
    local v1, v3
    if p1 ~= "PrecisionPopUp" then
      if p1 ~= "LocalTargetPracticeBeam" then
        if p1 ~= "Bubble" then
          if p1 ~= "FallingStar" then
            if p1 ~= "BeesmasLightsFallingStar" then
              if p1 ~= "FallingCoconut" or not (p2.Friendly and not (p2.Radius ~= 13)) then
                return
              else
                v3 = p2.Combo
                if v3 then
                  v3 = "Combo Coconuts"
                end
                return v3
              end
            else
              v1 = p2.Target == Atlas.Player.LocalPlayer
              if v1 then
                return "Showers"
              else
                return v1
              end
            end
          else
            v1 = p2.Target == Atlas.Player.LocalPlayer
            if v1 then
              return "Showers"
            else
              return v1
            end
          end
        else
          return "Bubbles"
        end
      else
        v1 = p2.Action
        if (v1 ~= "Make" or p2.Player ~= Atlas.Player.LocalPlayer) and v1 ~= "Touch" then
          v1 = v1 == "TurnPurple"
          if not v1 then
            return v1
          end
        end
        return "Precise Targets"
      end
    else
      v1 = p2.Player == Atlas.Player.LocalPlayer
      if v1 then
        return "Precise Targets"
      else
        return v1
      end
    end
  end
  v15.LocalTargetPracticeBeam = (function(_c1_1)
    return function(p1, p2)
      local v2, v5, v6
      if _c1_1.precise or (_c1_1.precisemark or Atlas.Config.convert.precisestand) then
        if p1.Action ~= "Make" or not (p1.Player == Atlas.Player.LocalPlayer) then
          if p1.Action == "Touch" then
            v2 = Atlas.State.Trackers.precise[p1.ID]
            if v2 then
              v2.Touched = true
              if v2.Field == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.priority.precise < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
                return
              end
            end
          end
          return
        else
          v2 = p1.Pos
          v5 = Atlas.Movement.RawHelper(v2)
          if v5 then
            v6 = { Field = v5, Position = v2, End = p2 + 2.5, Mark = p1.Mark }
            v2 = p1.ID
            Atlas.State.Trackers.precise[v2] = v6
            Atlas.State.Trackers.precisegroup[v2] = p1.FEID
            Atlas.TaskManager.tasks.precise = true
            if v5 == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.priority.preciseavoid < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
            return
          else
            return
          end
        end
      else
        return
      end
    end
  end)(v14)
  v15.CogSawProjectile = function(p1, p2)
    Atlas.State.Trackers.cogsaw[{ Start = p1.Pos1, EndPos = p1.Pos2, End = p2 + (p1.EndTime - workspace.ServerTime.Value) }] = true
    if not Atlas.TaskManager or Atlas.TaskManager.status ~= "farm" or not Atlas.TaskManager.task1 or Atlas.TaskManager.task1.name ~= "rbc" then
      return
    else
      Atlas.TaskManager.context.cancelled2 = true
      return
    end
  end
  v15.PluckedPetal = (function(_c1_1, _c1_2)
    return function(p1, p2)
      if (_c1_1.petals or _c1_1.blooms or _c1_2.petals) and Atlas.State.FieldTokens[p1.ZoneName] then
        Atlas.State.Trackers.field[p1.ZoneName].petal[p1.GoalPos] = p2 + p1.Duration
        Atlas.TaskManager.tasks.petals = true
        if p1.ZoneName == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.priority.petals < Atlas.TaskManager.task2.priority then
          Atlas.TaskManager.context.cancelled2 = true
          return
        end
      end
      return
    end
  end)(v14, v13)
  v15.FallingCoconut = (function(_c1_1)
    return function(p1, p2)
      local v6, v4
      if p1.Target ~= Atlas.Player.LocalPlayer and not p1.Combo then
        return
      elseif p1.Radius ~= 20 then
        if not (p1.Radius ~= 13 or not p1.Friendly) then
          if p1.Combo and _c1_1.combococonuts then
            if Atlas.Config.detected.fastcombococonut and p1.Points < 30 then
              v6 = function()
                  if Atlas.TaskManager and _c1_1.combococonuts then
                    Atlas.TaskManager.tasks.combococonut = true
                    if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.combococonut < Atlas.TaskManager.task2.priority then
                      Atlas.TaskManager.context.cancelled2 = true
                      return
                    end
                  end
                  return
                end
              task.delay(p1.Dur - 1.5, v6)
            end
            Atlas.State.Trackers.combococonut[p1.Pos] = { End = p2 + p1.Dur, Points = p1.Points }
            Atlas.TaskManager.tasks.combococonut = true
            if _c1_1.combofield then
              Atlas.TaskManager.tasks.combococonutfield = true
              if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.combococonutfield < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
              end
            elseif Atlas.TaskManager.task2 and Atlas.TaskManager.priority.combococonut < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
            return
          elseif _c1_1.coconuts then
            Atlas.State.Trackers.coconut[p1.Pos] = { Start = p2, End = p2 + p1.Dur }
            Atlas.TaskManager.tasks.coconuts = true
            if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.coconuts < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
            return
          end
        end
        return
      else
        Atlas.State.Trackers.crabcoconut[p1.Pos] = { Start = p2, End = p2 + p1.FallDuration }
        if Atlas.TaskManager.status ~= "farm" then
          return
        else
          Atlas.TaskManager.context.cancelled2 = true
          return
        end
      end
    end
  end)(v14)
  v15.Bubble = (function(_c1_1)
    return function(p1)
      local v1
      if p1.Action == "Spawn" then
        v1 = _c1_1.bubbles
        if not v1 then
          v1 = _c1_1.pop
          if not v1 then
            v1 = Atlas.Config.face.bubbles
            if not v1 then
              v1 = Atlas.Config.face.gbubbles
              if not v1 then
                if p1.Action ~= "Pop" then
                  return
                else
                  Atlas.State.Trackers.bubble[p1.ID] = nil
                  return
                end
              end
            end
          end
        end
        local bField = p1.Pos and Atlas.Movement.RawHelper(p1.Pos)
        Atlas.State.Trackers.bubble[p1.ID] = { Position = p1.Pos, Gold = p1.Gold, Field = bField }
        Atlas.TaskManager.tasks.bubbles = true
        if bField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid then
          if Atlas.TaskManager.priority.bubbles < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
          return
        else
          return
        end
      end
      if p1.Action ~= "Pop" then
        return
      else
        Atlas.State.Trackers.bubble[p1.ID] = nil
        return
      end
    end
  end)(v14)
  v15.LocalFlames = (function(_c1_1)
    return function(p1, p2)
      local v1, v7, v9
      if p1.A ~= "N" then
        return
      else
        if p1.PID ~= Atlas.Player.LocalPlayer.UserId or not (_c1_1.flames or _c1_1.scorching or Atlas.Config.face.fires) then
          return
        else
          v7 = p1.P
          v9 = Atlas.State.Trackers.flame[v7]
          v1 = p2 + math.min(p1.T, 12)
          if v9 then
            v9.Active = true
            v9.Dark = p1.D
            v9.End = v1
            return
          else
            local flField = v7 and Atlas.Movement.RawHelper(v7)
            Atlas.State.Trackers.flame[v7] = { Position = v7, End = v1, Dark = p1.D, Active = true, Field = flField }
            Atlas.TaskManager.tasks.flames = true
            if flField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid and Atlas.TaskManager.priority.flames < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
            return
          end
        end
      end
    end
  end)(v14)
  v15.PuffshroomSporeThrow = (function(_c1_1, _c1_2)
    return function(p1, p2)
      local k, v, v4, text, v7, v9, v12, v21, v22
      v9 = Atlas.Config.puffshrooms
      if v9.enabled then
        for k, v in pairs(Atlas.State.Trackers.puffshroom) do
          if not (v.Position.X ~= p1.Start.X or v.Position.Z ~= p1.Start.Z) then
            text = v.timeleft.Text
            v21, v22 = string.gsub(text, ":", "")
            v4 = v22
            if 0 < v4 then
              if v4 ~= 1 then
                v7 = string.match(text, "%d+")
                v4 = nil
              else
                v21, v22 = string.match(text, "(%d+):(%d+)")
                v4 = v21
                v7 = v22
              end
              v12 = 0
              if v4 then
                v12 = 0 + tonumber(v4) * 60
                if v7 then
                  v12 = v12 + tonumber(v7)
                end
              elseif v7 then
                v12 = v12 + tonumber(v7)
              end
            else
              v12 = 0
              if string.find(text, "s", 1, true) then
                v7 = string.match(text, "%d+")
                v4 = nil
                v12 = 0
                if v4 then
                  v12 = 0 + tonumber(v4) * 60
                  if v7 then
                    v12 = v12 + tonumber(v7)
                  end
                elseif v7 then
                  v12 = v12 + tonumber(v7)
                end
              end
            end
            if v12 < v9.mintime then
              return
            elseif v9.max < v.level then
              return
            elseif v.level < v9.min then
              return
            else
              if not v.Field then
                v.Field = Atlas.Movement.RawHelper(v.Position)
                if not v.Field then
                  Atlas.State.Trackers.puffshroom[k] = nil
                  return
                end
              end
              if not (v9.fieldsbl and v9.fieldsbl[v.Field]) then
                if v.rarity < _c1_1[v9.rarity] then
                  return
                elseif (v.Field ~= "Stump Field" or not _c1_2("StumpSnail")) and (v.Field ~= "Coconut Field" or not _c1_2("CoconutCrab")) and (v.Field ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo) then
                  Atlas.State.Trackers.puffshroomspore[p1.End] = { End = p2 + (math.pow(((p1.End - p1.Start)).magnitude, 0.7) / 6 + 0.2) }
                  Atlas.TaskManager.tasks.puffshrooms = true
                  if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.puffshrooms < Atlas.TaskManager.task1.priority then
                    Atlas.TaskManager.context.cancelled = true
                    return
                  end
                end
              end
              break
            end
          end
        end
        return
      else
        return
      end
    end
  end)(v12, Atlas.Features.IsMonsterReady)
  do
    local fxHooked = false
    if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
      _R[9] = nil
      v8 = (function(_c1_1, _c1_2, _c1_3, _u1_4)
        return function(p1, p2)
          local v2, v22
          v2 = _c1_1[p1]
          if v2 then
            v2(p2, os.clock())
          end
          v22 = _c1_2(p1, p2)
          if Atlas.Config.antilag.particles then
            if _c1_3[p1] then
              if v22 and Atlas.Config.antilag.particlesbl and Atlas.Config.antilag.particlesbl[v22] then
                return _u1_4[1][_u1_4[2]](p1, p2)
              else
                return
              end
            else
              return _u1_4[1][_u1_4[2]](p1, p2)
            end
          else
            return _u1_4[1][_u1_4[2]](p1, p2)
          end
        end
      end)(v15, v16, v11, _openUpv(_uv, _R, 9))
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
        fxHooked = true
      end
      _closeUpv(_uv, _R, 9)
    end
    if not fxHooked and Atlas.Events and Atlas.Events.LocalFX and Atlas.Events.LocalFX.OnClientEvent then
      local fxHandlers = v15
      Atlas.ConnectionManager:Add("localfx_fb", Atlas.Events.LocalFX.OnClientEvent:Connect(function(p1, p2)
        local fn = fxHandlers[p1]
        if fn then
          fn(p2, os.clock())
        end
      end))
    end
  end
  _R[7] = os.clock() - 10
  local _wdAvoidKeys = {}
  local function isViciousWarningDisk(part)
    if not part or part.Name ~= "WarningDisk" then
      return false
    end
    local sz = part.Size
    local sx = sz and sz.X
    return type(sx) == "number" and sx >= 7.5 and sx <= 12.5
  end
  v149 = (function(_u1_1)
    return function(part)
      local name, plane
      name = part.Name
      if not isViciousWarningDisk(part) then
        if name ~= "Guiding Star" then
          if not (name ~= "DustBunnyInstance" or not Atlas.Config.autofarm.fuzzbombs) then
            plane = part:WaitForChild("Plane", 2)
            if plane and Atlas.State.Trackers then
              name = Atlas.Movement.RawHelper(plane.Position)
              if name then
                Atlas.TaskManager.tasks.fuzzbombs = true
                if name == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not (Atlas.TaskManager.context.avoid or not (Atlas.TaskManager.priority.fuzzbombs < Atlas.TaskManager.task2.priority)) then
                  Atlas.TaskManager.context.cancelled2 = true
                end
                Atlas.State.Trackers.fuzzbomb[part] = { Plane = plane, Field = name }
                return
              end
            end
          end
          return
        else
          Atlas.State.Trackers.guiding[part] = {}
          Atlas.TaskManager:Cancel("guiding", Atlas.Config.autofarm.guiding, Atlas.TaskManager.task1, "cancelled", true)
          return
        end
      else
        local posKey = part.Position
        local avoidR = math.max(10.5, (part.Size and part.Size.X or 10) * 0.5 + 5.5)
        _wdAvoidKeys[part] = posKey
        Atlas.State.Trackers.avoid[posKey] = avoidR
        -- Safety TTL in case ChildRemoved is ever missed on StreamingEnabled / network drop
        task.delay(8, function()
          if _wdAvoidKeys[part] == posKey then
            _wdAvoidKeys[part] = nil
            if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.avoid then
              Atlas.State.Trackers.avoid[posKey] = nil
            end
          end
        end)
        local wdField = Atlas.Movement.RawHelper(posKey)
        local hrp = Atlas.Player and Atlas.Player.HRP
        local directDanger = false
        if hrp and hrp.Position and math.abs(hrp.Position.Y - posKey.Y) < 28 then
          local dx, dz = hrp.Position.X - posKey.X, hrp.Position.Z - posKey.Z
          directDanger = (dx * dx + dz * dz) <= ((avoidR + 3.0) * (avoidR + 3.0))
        end
        local inActiveTask = Atlas.TaskManager and (Atlas.TaskManager.status == "farm" or Atlas.TaskManager.task2 ~= nil)
        if inActiveTask and Atlas.TaskManager.context then
          if directDanger then
            -- ZERO throttle when a spike spawns directly under/next to the player!
            _u1_1[1][_u1_1[2]] = os.clock()
            Atlas.TaskManager.context.cancelled2 = true
            return
          elseif wdField == Atlas.State.CurrentField and 0.25 < os.clock() - _u1_1[1][_u1_1[2]] then
            _u1_1[1][_u1_1[2]] = os.clock()
            Atlas.TaskManager.context.cancelled2 = true
            return
          end
        end
        return
      end
    end
  end)(_openUpv(_uv, _R, 7))
  Atlas.ConnectionManager:Add("particles", workspace.Particles.ChildAdded:Connect(v149))
  v149 = function(D)
    local S = D
    local savedKey = _wdAvoidKeys[S]
    if savedKey or isViciousWarningDisk(S) then
      local keyToClear = savedKey or S.Position
      _wdAvoidKeys[S] = nil
      task.wait(2.2)
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.avoid then
        Atlas.State.Trackers.avoid[keyToClear] = nil
      end
    else
      local B = S.Name
      if B == "Guiding Star" then
        Atlas.State.Trackers.guiding[S] = nil
      else
        if B == "DustBunnyInstance" then
          Atlas.State.Trackers.fuzzbomb[S] = nil
        end
      end
    end
  end
  Atlas.ConnectionManager:Add("particles2", workspace.Particles.ChildRemoved:Connect(v149))
  do
    local wtConns = {}
    local function trackWaitingThorn(th)
      if not th or not th.Parent or not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      local part = (th:IsA("BasePart") or th:IsA("Part")) and th or th:FindFirstChildWhichIsA("BasePart", true) or th:FindFirstChildWhichIsA("Part", true)
      if not part then
        return
      end
      local function evaluateThorn()
        if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.viciousSpikes) then
          if wtConns[th] then
            pcall(function() wtConns[th]:Disconnect() end)
            wtConns[th] = nil
          end
          return
        end
        if not th.Parent or not part.Parent then
          Atlas.State.Trackers.viciousSpikes[th] = nil
          return
        end
        local okP, tr, pos = pcall(function() return part.Transparency, part.Position end)
        if not okP or not pos then
          return
        end
        if (tonumber(tr) or 1) < 0.85 and pos.Y > -20 and pos.Y < 260 then
          local fld = ViciousUtils.ResolveField(pos)
          if fld then
            Atlas.State.Trackers.viciousSpikes[th] = { model = th, part = part, field = fld, pos = pos }
            ViciousUtils.SyncTask(true)
          end
        else
          Atlas.State.Trackers.viciousSpikes[th] = nil
        end
      end
      evaluateThorn()
      if not wtConns[th] and type(part.GetPropertyChangedSignal) == "function" then
        local okSig, sig = pcall(function() return part:GetPropertyChangedSignal("Transparency") end)
        if okSig and sig and type(sig.Connect) == "function" then
          local conn = sig:Connect(evaluateThorn)
          wtConns[th] = conn
          if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
            Atlas.ConnectionManager:Add("vicious_wt_" .. tostring(th), conn)
          end
        end
      end
    end

    local function untrackWaitingThorn(th)
      if wtConns[th] then
        pcall(function() wtConns[th]:Disconnect() end)
        wtConns[th] = nil
      end
      if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
        Atlas.ConnectionManager:Cancel("vicious_wt_" .. tostring(th))
      end
      if Atlas.State and Atlas.State.Trackers then
        if Atlas.State.Trackers.viciousSpikes then
          Atlas.State.Trackers.viciousSpikes[th] = nil
        end
        if Atlas.State.Trackers.viciousBackoff then
          Atlas.State.Trackers.viciousBackoff[th] = nil
        end
      end
    end

    local boundWTs = nil
    local function bindWTsFolder(folder)
      if not folder or folder == boundWTs then
        return
      end
      boundWTs = folder
      Atlas.ConnectionManager:Add("vicious_wts_add", folder.ChildAdded:Connect(trackWaitingThorn))
      Atlas.ConnectionManager:Add("vicious_wts_rem", folder.ChildRemoved:Connect(untrackWaitingThorn))
      for _, th in ipairs(folder:GetChildren()) do
        trackWaitingThorn(th)
      end
    end

    local particlesFolder = workspace:FindFirstChild("Particles")
    if particlesFolder then
      local existingWTs = particlesFolder:FindFirstChild("WTs")
      if existingWTs then
        bindWTsFolder(existingWTs)
      end
      Atlas.ConnectionManager:Add("vicious_wts_folder", particlesFolder.ChildAdded:Connect(function(child)
        if child and child.Name == "WTs" then
          bindWTsFolder(child)
        end
      end))
    end
  end
  _closeUpv(_uv, _R, 7)
  Atlas.ConnectionManager.rbcmobs = function(p1)
    local i, item, v3, i2, item2, v7, v8, v12, v13, v14, v15, v16
    local v17, v35, name, v18, v20, v21, v22
    v12 = getConnFn(Atlas.Events.FlyingEntityMove.OnClientEvent)
    v13 = getConnFn(Atlas.Events.FlyingEntityMoveToPart.OnClientEvent)
    v14 = getConnFn(Atlas.Events.FlyingEntityCreate.OnClientEvent)
    v15 = getConnFn(Atlas.Events.FlyingEntityDestroy.OnClientEvent)
    if not (v12 and v13 and v14 and v15 and _RT.hasHookFunction()) then
      return
    end
    v16 = require(Atlas.Services.ReplicatedStorage.LocalFlyingEntity).new
    if p1 then
      do
        local _subInit = if isfunctionhooked(v12) then 186 else 219
        local _forStack = {}
        local _pc = _subInit
        while _pc and _pc ~= 356 do
          if _pc <= 84 then
            if _pc <= 62 then
              if _pc <= 55 then
                if _pc <= 46 then
                  if _pc <= 44 then
                    if _pc <= 42 then
                      v35 = "partymech"
                      if v35 then
                        _pc = 119
                      else
                        _pc = 46
                      end
                    else
                      v35 = v7
                      if v35 then
                        _pc = 119
                      else
                        _pc = 46
                      end
                    end
                  else
                    v35 = "mech"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 112
                    end
                  end
                else
                  if _pc <= 49 then
                    if v7 then
                      _pc = 80
                    else
                      _pc = 82
                    end
                  else
                    v35 = v7
                    if v35 then
                      _pc = 119
                    else
                      _pc = 59
                    end
                  end
                end
              else
                if _pc <= 59 then
                  if _pc <= 57 then
                    v35 = "partycogturret"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 59
                    end
                  else
                    v35 = "cogturret"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 84
                    end
                  end
                else
                  if _pc <= 61 then
                    if v7 then
                      _pc = 57
                    else
                      _pc = 55
                    end
                  else
                    v35 = string.find(name, "Cogturret")
                    if v35 then
                      _pc = 61
                    else
                      _pc = 84
                    end
                  end
                end
              end
            else
              if _pc <= 77 then
                if _pc <= 73 then
                  if _pc <= 69 then
                    v35 = "cog"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 62
                    end
                  else
                    v35 = "partymegamech"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 78
                    end
                  end
                else
                  if _pc <= 75 then
                    v35 = v7
                    if v35 then
                      _pc = 119
                    else
                      _pc = 78
                    end
                  else
                    if v7 then
                      _pc = 73
                    else
                      _pc = 75
                    end
                  end
                end
              else
                if _pc <= 80 then
                  if _pc <= 78 then
                    v35 = "megamech"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 145
                    end
                  else
                    v35 = "partycog"
                    if v35 then
                      _pc = 119
                    else
                      _pc = 69
                    end
                  end
                else
                  if _pc <= 82 then
                    v35 = v7
                    if v35 then
                      _pc = 119
                    else
                      _pc = 69
                    end
                  else
                    v35 = string.find(name, "Mechsquito")
                    if v35 then
                      _pc = 95
                    else
                      _pc = 112
                    end
                  end
                end
              end
            end
          else
            if _pc <= 145 then
              if _pc <= 112 then
                if _pc <= 95 then
                  if _pc <= 92 then
                    if _pc <= 90 then
                      v8 = "goldcog"
                      _pc = 405
                    else
                      if v8 then
                        _pc = 90
                      else
                        _pc = 49
                      end
                    end
                  else
                    if v7 then
                      _pc = 42
                    else
                      _pc = 44
                    end
                  end
                else
                  if _pc <= 98 then
                    v35 = v8
                    if v35 then
                      _pc = 119
                    else
                      _pc = 69
                    end
                  else
                    v35 = string.find(name, "Mega Mechsquito")
                    if v35 then
                      _pc = 77
                    else
                      _pc = 145
                    end
                  end
                end
              else
                if _pc <= 128 then
                  if _pc <= 119 then
                    v7 = item2.Entity
                    Atlas.State.Trackers[v35][v7.ID] = v7
                    Atlas.State.Trackers.rbcmap[v7.ID] = v35
                    _pc = 145
                  else
                    table.remove(_forStack)
                    return
                  end
                else
                  if _pc <= 135 then
                    v8 = getupvalue(require(Atlas.Services.ReplicatedStorage.LocalAnimation[item]).Init, 1)
                    if v8 then
                      _pc = 158
                    else
                      _pc = 165
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i2 = _gv0
                      item2 = _gv1
                      _pc = 149
                    else
                      _pc = 162
                    end
                  end
                end
              end
            else
              if _pc <= 165 then
                if _pc <= 158 then
                  if _pc <= 149 then
                    name = item2.Model.Name
                    v7 = string.find(name, "Party")
                    v8 = string.find(name, "Gold")
                    v35 = string.find(name, "Cogmower")
                    if v35 then
                      _pc = 92
                    else
                      _pc = 62
                    end
                  else
                    do local _i, _s, _c = ipairs(v8); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 145
                  end
                else
                  if _pc <= 162 then
                    table.remove(_forStack)
                    _pc = 165
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 135
                    else
                      _pc = 128
                    end
                  end
                end
              else
                if _pc <= 219 then
                  if _pc <= 186 then
                    if p1 then
                      _pc = 270
                    else
                      _pc = 356
                    end
                  else
                    v17 = os.clock() - 10
                    v3 = function(p1, p2, p3)
                      local v9
                      v9 = Atlas.Modules.FlyingEntitiesRaw[p1]
                      if v9 and (v9.TypeName ~= "Bee" or not Atlas.Config.antilag.bees) then
                        v9:MoveTo(p2, p3)
                        if 1 < os.clock() - v17 and not (v9.TypeName ~= "Cogmower" and v9.TypeName ~= "Cogturret") and Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" then
                          v17 = os.clock()
                          Atlas.TaskManager.context.cancelled2 = true
                          return
                        end
                      end
                      return
                    end
                    hookfunction(v12, newcclosure(v3))
                    v3 = function(p1, p2, p3, p4, p5, p6, p7, p8)
                      local v2
                      v2 = Atlas.Modules.FlyingEntitiesRaw[p1]
                      if v2 and (v2.TypeName ~= "Bee" or not Atlas.Config.antilag.bees) then
                        if 1 < os.clock() - v17 and not (v2.TypeName ~= "Cogmower" and v2.TypeName ~= "Cogturret") and Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" then
                          v17 = os.clock()
                          Atlas.TaskManager.context.cancelled2 = true
                          Atlas.ClientStatCache(Atlas.UI.Console.log, 2, v2.TypeName, p2, p3, p4, p5, p6, p7, p8)
                        end
                        v2:MoveToPart(p2, p3, p4, p5, p6, p7, p8)
                        return
                      else
                        return
                      end
                    end
                    hookfunction(v13, newcclosure(v3))
                    v3 = function(p1, p2, p3, p4)
                      local v2, v3, v4, v27
                      v27 = v16(p1, p2, p3, p4)
                      v2 = p4.TypeName
                      if v2 ~= "Bee" then
                        v3 = p4.ClientParams
                        if v2 ~= "Cogmower" then
                          if v2 ~= "Cogturret" then
                            if v2 ~= "Mechsquito" then
                              v4 = v2 == "Mega Mechsquito"
                              if v4 then
                                if v3 then
                                  if v3.Party then
                                    v4 = "partymegamech"
                                    if v4 then
                                      Atlas.State.Trackers[v4][p1] = v27
                                      Atlas.State.Trackers.rbcmap[p1] = v4
                                      return
                                    end
                                  else
                                    v4 = "megamech"
                                    if v4 then
                                      Atlas.State.Trackers[v4][p1] = v27
                                      Atlas.State.Trackers.rbcmap[p1] = v4
                                      return
                                    end
                                  end
                                else
                                  v4 = "megamech"
                                  if v4 then
                                    Atlas.State.Trackers[v4][p1] = v27
                                    Atlas.State.Trackers.rbcmap[p1] = v4
                                    return
                                  end
                                end
                              end
                              return
                            elseif v3 then
                              if v3.Party then
                                v4 = "partymech"
                                if v4 then
                                  Atlas.State.Trackers[v4][p1] = v27
                                  Atlas.State.Trackers.rbcmap[p1] = v4
                                  return
                                else
                                  return
                                end
                              else
                                v4 = "mech"
                                if v4 then
                                  Atlas.State.Trackers[v4][p1] = v27
                                  Atlas.State.Trackers.rbcmap[p1] = v4
                                  return
                                else
                                  return
                                end
                              end
                            else
                              v4 = "mech"
                              if v4 then
                                Atlas.State.Trackers[v4][p1] = v27
                                Atlas.State.Trackers.rbcmap[p1] = v4
                                return
                              else
                                return
                              end
                            end
                          elseif v3 and v3.Party then
                            v4 = "partycogturret"
                            if v4 then
                              Atlas.State.Trackers[v4][p1] = v27
                              Atlas.State.Trackers.rbcmap[p1] = v4
                              return
                            else
                              return
                            end
                          else
                            v4 = "cogturret"
                            if v4 then
                              Atlas.State.Trackers[v4][p1] = v27
                              Atlas.State.Trackers.rbcmap[p1] = v4
                              return
                            else
                              return
                            end
                          end
                        else
                          if v3 then
                            if v3.Gold then
                              v4 = "goldcog"
                              if v4 then
                                Atlas.State.Trackers[v4][p1] = v27
                                Atlas.State.Trackers.rbcmap[p1] = v4
                                return
                              else
                                return
                              end
                            elseif v3.Party then
                              v4 = "partycog"
                              if v4 then
                                Atlas.State.Trackers[v4][p1] = v27
                                Atlas.State.Trackers.rbcmap[p1] = v4
                                return
                              else
                                return
                              end
                            end
                          end
                          v4 = "cog"
                          if v4 then
                            Atlas.State.Trackers[v4][p1] = v27
                            Atlas.State.Trackers.rbcmap[p1] = v4
                            return
                          else
                            return
                          end
                        end
                      else
                        return
                      end
                    end
                    hookfunction(v14, newcclosure(v3))
                    v3 = function(p1)
                      local v1, v3
                      v3 = Atlas.Modules.FlyingEntitiesRaw[p1]
                      if v3 then
                        if v3.TypeName ~= "Bee" then
                          v1 = Atlas.State.Trackers.rbcmap[p1]
                          if v1 then
                            Atlas.State.Trackers[v1][p1] = nil
                            Atlas.State.Trackers.rbcmap[p1] = nil
                          end
                        end
                        v3:Destroy()
                        return
                      else
                        return
                      end
                    end
                    hookfunction(v15, newcclosure(v3))
                    Atlas.State.Session[v12] = true
                    Atlas.State.Session[v13] = true
                    Atlas.State.Session[v14] = true
                    Atlas.State.Session[v15] = true
                    v7 = {}
                    item = v7
                    item[1] = "LocalCogmowers"
                    item[2] = "LocalCogturrets"
                    item[3] = "LocalMechsquitos"
                    item[4] = "LocalMegaMechsquitos"
                    do local _i, _s, _c = ipairs(v7); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 165
                  end
                else
                  if _pc <= 270 then
                    return
                  else
                    if v8 then
                      _pc = 98
                    else
                      _pc = 49
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
    if Atlas.Config.rbc.enabled or Atlas.Config.antilag.bees or not isfunctionhooked(v12) then
      return
    else
      pcall(restorefunction, v12)
      pcall(restorefunction, v13)
      pcall(restorefunction, v14)
      pcall(restorefunction, v15)
      Atlas.State.Session[v12] = nil
      Atlas.State.Session[v13] = nil
      Atlas.State.Session[v14] = nil
      Atlas.State.Session[v15] = nil
      Atlas.State.Trackers.rbcmap = {}
      Atlas.State.Trackers.goldcog = {}
      Atlas.State.Trackers.cog = {}
      Atlas.State.Trackers.cogturret = {}
      Atlas.State.Trackers.mech = {}
      Atlas.State.Trackers.megamech = {}
      Atlas.State.Trackers.partycog = {}
      Atlas.State.Trackers.partycogturret = {}
      Atlas.State.Trackers.partymech = {}
      Atlas.State.Trackers.partymegamech = {}
      return
    end
  end
  v11 = {
    ["1629649299"] = "Focus",
    ["1472256444"] = "Baby Love",
    ["4097473201"] = "Dark Heat",
    ["253828517"] = "Melody",
    ["4528208186"] = "Flame Fuel",
    ["8173559749"] = "Precision",
    ["1442859163"] = "Red Boost",
    ["1442863423"] = "Blue Boost",
    ["65867881"] = "Haste",
  }
  _R[7] = getConnFn(Atlas.Events.CollectibleEvent.OnClientEvent)
  v12 = Atlas.Config.antilag
  do
    local handleCollectible = (function(_c1_1)
      return function(p1, p2)
        local v1, now, v3, v4, v5, v6, v7, v8, v10
        if p1 == "Collect" then
          v1 = Atlas.State.Trackers and Atlas.State.Trackers.tokensmap and Atlas.State.Trackers.tokensmap[p2.ID]
          if v1 then
            now = v1[1]
            v3 = v1[2]
            v4 = v1[3]
            v1 = v1[4]
            now = Atlas.State.Trackers.field and Atlas.State.Trackers.field[now]
            Atlas.State.Trackers.tokensmap[p2.ID] = nil
            if now then
              if v3 and now[v3] then
                now[v3][p2.ID] = nil
              end
              if v4 and now[v4] then
                now[v4][p2.ID] = nil
              end
            end
            if v1 and Atlas.State.Trackers[v1] then
              Atlas.State.Trackers[v1][p2.ID] = nil
            end
          end
        elseif p1 == "Spawn" and p2 and p2.Dur then
          v6 = p2.Pos
          v7 = Atlas.Movement.RawHelper(v6)
          if not v7 or not (Atlas.State.Trackers.field and Atlas.State.Trackers.field[v7]) then
            v7 = "none"
          end
          v1 = string.match(tostring(p2.Icon or ""), "%d+")
          now = Atlas.State.Trackers.field[v7] or Atlas.State.Trackers.field.none
          if v1 ~= "1629547638" then
            if v1 ~= "1472135114" and v1 ~= "2028574353" then
              if Atlas.Config.detected.tprare and (Atlas.State.WorldObjects.rares[v1] or p2.Rainbow and Atlas.State.WorldObjects.rares.Sticker) then
                Atlas.State.Trackers.rare[p2.ID] = v6
                Atlas.TaskManager.tasks.rare = true
                v3 = nil
                v4 = nil
                v5 = "rare"
                if Atlas.TaskManager.task1 and Atlas.TaskManager.priority.rare < Atlas.TaskManager.task1.priority then
                  Atlas.TaskManager.context.cancelled = true
                end
              elseif p2.Rainbow then
                now.priotoken[p2.ID] = v6
                now.priotokenloot[p2.ID] = v6
                v3 = "priotoken"
                v4 = "priotokenloot"
                v5 = nil
              elseif Atlas.State.WorldObjects.autofarm[v1] then
                now.priotoken[p2.ID] = v6
                v3 = "priotoken"
                v4 = nil
                v5 = nil
              elseif _c1_1[v1] then
                now.bufftoken[p2.ID] = { Position = v6, Buff = _c1_1[v1] }
                v3 = "bufftoken"
                v4 = nil
                v5 = nil
              elseif Atlas.State.WorldObjects.sprout[v1] then
                now.priotokenloot[p2.ID] = v6
                v3 = "priotokenloot"
                v4 = nil
                v5 = nil
              else
                now.token[p2.ID] = v6
                v3 = "token"
                v4 = nil
                v5 = nil
              end
            else
              now.treattoken[p2.ID] = v6
              v3 = "treattoken"
              v4 = nil
              v5 = nil
            end
          else
            now.tokenlink[p2.ID] = v6
            v3 = "tokenlink"
            v4 = nil
            v5 = nil
          end
          v8 = Atlas.State.Trackers.tokensmap
          v10 = p2.ID
          now = os.clock()
          v8[v10] = { v7, v3, v4, v5, now + p2.Dur }
        end
      end
    end)(v11)
    local collHooked = false
    if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
      _R[9] = _R[5]
      v8 = (function(_c1_handle, _c1_2, _u1_3)
        return function(p1, p2)
          _c1_handle(p1, p2)
          if p1 == "Collect" then
            return _u1_3[1][_u1_3[2]](p1, p2)
          elseif p1 == "Spawn" and p2 and p2.Dur then
            if _c1_2.tokens then
              if _c1_2.honeytokens and p2.Icon ~= "rbxassetid://1472135114" then
                return _u1_3[1][_u1_3[2]](p1, p2)
              else
                return
              end
            else
              return _u1_3[1][_u1_3[2]](p1, p2)
            end
          end
        end
      end)(handleCollectible, v12, _openUpv(_uv, _R, 9))
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
        collHooked = true
      end
      _closeUpv(_uv, _R, 9)
    end
    if not collHooked and Atlas.Events and Atlas.Events.CollectibleEvent and Atlas.Events.CollectibleEvent.OnClientEvent then
      Atlas.ConnectionManager:Add("collectible_fb", Atlas.Events.CollectibleEvent.OnClientEvent:Connect(handleCollectible))
    end
  end
  Atlas.ConnectionManager.blooms = function(p1)
    local _cv1 = _newCell(nil)
    local _cv3 = _newCell(nil)
    local _cv4 = _newCell(nil)
    local v2, v6, v7, v8, v9, v10, v11, v12, v13, v15, v16, v18
    v2 = getConnFn(Atlas.Events.PoppablePlant_Spawn.OnClientEvent)
    v6 = getConnFn(Atlas.Events.PoppablePlant_Update.OnClientEvent)
    v8 = getConnFn(Atlas.Events.PoppablePlant_Remove.OnClientEvent)
    v10 = Atlas.Config.autofarm
    v11 = Atlas.Config.autoquest
    v12 = Atlas.Config.antilag
    v13 = Atlas.Config.face
    if not (v2 and v6 and v8 and _RT.hasHookFunction()) then
      if p1 and (v10.blooms or v11.nearblooms or v13.blooms or v12.blooms) then
        if not Atlas.ConnectionManager:Get("bloom_spawn_fb") and Atlas.Events.PoppablePlant_Spawn and Atlas.Events.PoppablePlant_Spawn.OnClientEvent then
          Atlas.ConnectionManager:Add("bloom_spawn_fb", Atlas.Events.PoppablePlant_Spawn.OnClientEvent:Connect(function(ev)
            local blField = ev and ev.Pos and Atlas.Movement.RawHelper(ev.Pos)
            if v10.blooms or v11.nearblooms or v13.blooms then
              Atlas.State.Trackers.bloom[ev.ID] = { Position = ev.Pos, Field = blField }
            end
            if v10.blooms then
              Atlas.TaskManager.tasks.blooms = true
              if blField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid and Atlas.TaskManager.priority.blooms < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
              end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("bloom_remove_fb") and Atlas.Events.PoppablePlant_Remove and Atlas.Events.PoppablePlant_Remove.OnClientEvent then
          Atlas.ConnectionManager:Add("bloom_remove_fb", Atlas.Events.PoppablePlant_Remove.OnClientEvent:Connect(function(id)
            Atlas.State.Trackers.bloom[id] = nil
          end))
        end
      elseif not (v10.blooms or v11.nearblooms or v13.blooms or v12.blooms) then
        Atlas.TaskManager.tasks.blooms = nil
        Atlas.ConnectionManager:Cancel("bloom_spawn_fb")
        Atlas.ConnectionManager:Cancel("bloom_remove_fb")
        Atlas.State.Trackers.bloom = {}
      end
      return
    end
    if v10.blooms then
      if not p1 then
        if v10.blooms or v11.nearblooms or v13.blooms or v12.blooms or not isfunctionhooked(v2) then
          return
        else
          pcall(restorefunction, v2)
          pcall(restorefunction, v6)
          pcall(restorefunction, v8)
          Atlas.State.Session[v2] = nil
          Atlas.State.Session[v6] = nil
          Atlas.State.Session[v8] = nil
          Atlas.State.Trackers.bloom = {}
          return
        end
      end
    elseif v11.nearblooms then
      if not p1 then
        if v10.blooms or v11.nearblooms or v13.blooms or v12.blooms or not isfunctionhooked(v2) then
          return
        else
          pcall(restorefunction, v2)
          pcall(restorefunction, v6)
          pcall(restorefunction, v8)
          Atlas.State.Session[v2] = nil
          Atlas.State.Session[v6] = nil
          Atlas.State.Session[v8] = nil
          Atlas.State.Trackers.bloom = {}
          return
        end
      end
    else
      Atlas.TaskManager.tasks.blooms = nil
      if Atlas.Config.face.blooms then
        if not p1 then
          if v10.blooms or v11.nearblooms or v13.blooms or v12.blooms or not isfunctionhooked(v2) then
            return
          else
            pcall(restorefunction, v2)
            pcall(restorefunction, v6)
            pcall(restorefunction, v8)
            Atlas.State.Session[v2] = nil
            Atlas.State.Session[v6] = nil
            Atlas.State.Session[v8] = nil
            Atlas.State.Trackers.bloom = {}
            return
          end
        end
      else
        _cv4[3] = {}
        Atlas.State.Trackers.bloom = _cv4[3]
        if not p1 then
          if v10.blooms or v11.nearblooms or v13.blooms or v12.blooms or not isfunctionhooked(v2) then
            return
          else
            pcall(restorefunction, v2)
            pcall(restorefunction, v6)
            pcall(restorefunction, v8)
            Atlas.State.Session[v2] = nil
            Atlas.State.Session[v6] = nil
            Atlas.State.Session[v8] = nil
            Atlas.State.Trackers.bloom = {}
            return
          end
        end
      end
    end
    if isfunctionhooked(v2) then
      if not p1 then
        if not (v10.blooms or v11.nearblooms or v13.blooms or v12.blooms or not isfunctionhooked(v2)) then
          pcall(restorefunction, v2)
          pcall(restorefunction, v6)
          pcall(restorefunction, v8)
          Atlas.State.Session[v2] = nil
          Atlas.State.Session[v6] = nil
          Atlas.State.Session[v8] = nil
          Atlas.State.Trackers.bloom = {}
          return
        end
      end
      return
    else
      _cv4[3] = nil
      _cv3[3] = (function(_u2_1)
        return function(p1)
          local blField = p1 and p1.Pos and Atlas.Movement.RawHelper(p1.Pos)
          if v10.blooms or (v11.nearblooms or v13.blooms) then
            Atlas.State.Trackers.bloom[p1.ID] = { Position = p1.Pos, Field = blField }
          end
          if v10.blooms then
            Atlas.TaskManager.tasks.blooms = true
            if blField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid and Atlas.TaskManager.priority.blooms < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
          end
          if v12.blooms then
            return
          else
            return _u2_1[3](p1)
          end
        end
      end)(_cv4)
      _cv4[3] = hookfunction(v2, newcclosure(_cv3[3]))
      _cv1[3] = nil
      v7 = (function(_u2_1)
        return function(p1, p2)
          if v12.blooms then
            return
          else
            return _u2_1[3](p1, p2)
          end
        end
      end)(_cv1)
      _cv1[3] = hookfunction(v6, newcclosure(v7))
      _cv3[3] = nil
      v9 = (function(_u2_1)
        return function(p1)
          Atlas.State.Trackers.bloom[p1] = nil
          return _u2_1[3](p1)
        end
      end)(_cv3)
      _cv3[3] = hookfunction(v8, newcclosure(v9))
      Atlas.State.Session[v2] = true
      Atlas.State.Session[v6] = true
      Atlas.State.Session[v8] = true
      _cv4 = _newCell(_cv4[3])
      _cv1 = _newCell(_cv1[3])
      _cv3 = _newCell(_cv3[3])
      return
    end
  end
  Atlas.ConnectionManager.duped = function(p1)
    local _cv1 = _newCell(nil)
    local _cv3 = _newCell(nil)
    local _cv5 = _newCell(nil)
    local _cv7 = _newCell(nil)
    local v2, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v19
    local v21
    v2 = getConnFn(Atlas.Events.DupedTokenCreate.OnClientEvent)
    v8 = getConnFn(Atlas.Events.DupedTokenDestroy.OnClientEvent)
    v10 = getConnFn(Atlas.Events.DupedTokenCharge.OnClientEvent)
    v12 = getConnFn(Atlas.Events.DupedTokenUncharge.OnClientEvent)
    v14 = Atlas.Config.autofarm
    v15 = Atlas.Config.autoquest
    if not (v2 and v8 and v10 and v12 and _RT.hasHookFunction()) then
      if p1 and (v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens) then
        if not Atlas.ConnectionManager:Get("duped_create_fb") and Atlas.Events.DupedTokenCreate and Atlas.Events.DupedTokenCreate.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_create_fb", Atlas.Events.DupedTokenCreate.OnClientEvent:Connect(function(ev)
            if v14.dupedtokens or v15.dupedtokens then
              local dField = ev and ev.Pos and Atlas.Movement.RawHelper(ev.Pos)
              local tData = { Position = ev.Pos, Icon = ev.Icon, Start = os.clock(), Field = dField }
              local bucket = Atlas.State.WorldObjects.dupedmap[ev.Icon] or "dupedtokens"
              Atlas.State.Trackers[bucket][ev.ID] = tData
              Atlas.TaskManager.tasks[bucket] = true
              if dField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid and Atlas.TaskManager.priority[bucket] < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
              end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_destroy_fb") and Atlas.Events.DupedTokenDestroy and Atlas.Events.DupedTokenDestroy.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_destroy_fb", Atlas.Events.DupedTokenDestroy.OnClientEvent:Connect(function(id)
            Atlas.State.Trackers.dupedbear[id] = nil
            Atlas.State.Trackers.dupedsmiley[id] = nil
            Atlas.State.Trackers.dupedtokens[id] = nil
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_charge_fb") and Atlas.Events.DupedTokenCharge and Atlas.Events.DupedTokenCharge.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_charge_fb", Atlas.Events.DupedTokenCharge.OnClientEvent:Connect(function(id)
            local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
            if obj then obj.ChargeStart = os.clock() end
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_uncharge_fb") and Atlas.Events.DupedTokenUncharge and Atlas.Events.DupedTokenUncharge.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_uncharge_fb", Atlas.Events.DupedTokenUncharge.OnClientEvent:Connect(function(id)
            local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
            if obj then obj.ChargeStart = nil end
          end))
        end
      elseif not (v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens) then
        Atlas.TaskManager.tasks.dupedsmiley = nil
        Atlas.TaskManager.tasks.dupedbear = nil
        Atlas.TaskManager.tasks.dupedtokens = nil
        Atlas.ConnectionManager:Cancel("duped_create_fb")
        Atlas.ConnectionManager:Cancel("duped_destroy_fb")
        Atlas.ConnectionManager:Cancel("duped_charge_fb")
        Atlas.ConnectionManager:Cancel("duped_uncharge_fb")
        Atlas.State.Trackers.dupedbear = {}
        Atlas.State.Trackers.dupedsmiley = {}
        Atlas.State.Trackers.dupedtokens = {}
      end
      return
    end
    if v14.dupedtokens then
      if not p1 then
        if v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens or not isfunctionhooked(v2) then
          return
        else
          pcall(restorefunction, v2)
          pcall(restorefunction, v8)
          pcall(restorefunction, v10)
          pcall(restorefunction, v12)
          Atlas.State.Session[v2] = v13
          Atlas.State.Session[v8] = nil
          Atlas.State.Session[v10] = nil
          Atlas.State.Session[v12] = nil
          Atlas.State.Trackers.dupedbear = {}
          Atlas.State.Trackers.dupedsmiley = {}
          Atlas.State.Trackers.dupedtokens = {}
          return
        end
      end
    elseif v15.dupedtokens then
      if not p1 then
        if v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens or not isfunctionhooked(v2) then
          return
        else
          pcall(restorefunction, v2)
          pcall(restorefunction, v8)
          pcall(restorefunction, v10)
          pcall(restorefunction, v12)
          Atlas.State.Session[v2] = v13
          Atlas.State.Session[v8] = nil
          Atlas.State.Session[v10] = nil
          Atlas.State.Session[v12] = nil
          Atlas.State.Trackers.dupedbear = {}
          Atlas.State.Trackers.dupedsmiley = {}
          Atlas.State.Trackers.dupedtokens = {}
          return
        end
      end
    else
      Atlas.TaskManager.tasks.dupedsmiley = nil
      Atlas.TaskManager.tasks.dupedbear = v13
      Atlas.TaskManager.tasks.dupedtokens = nil
      if not p1 then
        if v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens or not isfunctionhooked(v2) then
          return
        else
          pcall(restorefunction, v2)
          pcall(restorefunction, v8)
          pcall(restorefunction, v10)
          pcall(restorefunction, v12)
          Atlas.State.Session[v2] = v13
          Atlas.State.Session[v8] = nil
          Atlas.State.Session[v10] = nil
          Atlas.State.Session[v12] = nil
          Atlas.State.Trackers.dupedbear = {}
          Atlas.State.Trackers.dupedsmiley = {}
          Atlas.State.Trackers.dupedtokens = {}
          return
        end
      end
    end
    if isfunctionhooked(v2) then
      if not p1 then
        if not (v14.dupedtokens or v15.dupedtokens or Atlas.Config.antilag.dupedtokens or not isfunctionhooked(v2)) then
          pcall(restorefunction, v2)
          pcall(restorefunction, v8)
          pcall(restorefunction, v10)
          pcall(restorefunction, v12)
          Atlas.State.Session[v2] = v13
          Atlas.State.Session[v8] = nil
          Atlas.State.Session[v10] = nil
          Atlas.State.Session[v12] = nil
          Atlas.State.Trackers.dupedbear = {}
          Atlas.State.Trackers.dupedsmiley = {}
          Atlas.State.Trackers.dupedtokens = {}
          return
        end
      end
      return
    else
      _cv5[3] = nil
      _cv3[3] = (function(_u2_1)
        return function(p1)
          local v1, v2
          if v14.dupedtokens or v15.dupedtokens then
            local dField = p1 and p1.Pos and Atlas.Movement.RawHelper(p1.Pos)
            v1 = { Position = p1.Pos, Icon = p1.Icon, Start = os.clock(), Field = dField }
            v2 = Atlas.State.WorldObjects.dupedmap[p1.Icon]
            if not v2 then
              v2 = "dupedtokens"
            end
            Atlas.State.Trackers[v2][p1.ID] = v1
            Atlas.TaskManager.tasks[v2] = true
            if dField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and not Atlas.TaskManager.context.avoid and Atlas.TaskManager.priority[v2] < Atlas.TaskManager.task2.priority then
              Atlas.TaskManager.context.cancelled2 = true
            end
          end
          if Atlas.Config.antilag.dupedtokens then
            return
          else
            return _u2_1[3](p1)
          end
        end
      end)(_cv5)
      _cv5[3] = hookfunction(v2, newcclosure(_cv3[3]))
      _cv1[3] = nil
      v9 = (function(_u2_1)
        return function(p1, p2)
          Atlas.State.Trackers.dupedbear[p1] = nil
          Atlas.State.Trackers.dupedsmiley[p1] = nil
          Atlas.State.Trackers.dupedtokens[p1] = nil
          return _u2_1[3](p1, p2)
        end
      end)(_cv1)
      _cv1[3] = hookfunction(v8, newcclosure(v9))
      _cv3[3] = nil
      v11 = (function(_u2_1)
        return function(p1)
          local v2
          v2 = Atlas.State.Trackers.dupedtokens[p1]
          if v2 then
            v2.ChargeStart = os.clock()
          else
            v2 = Atlas.State.Trackers.dupedsmiley[p1]
            if v2 then
              v2.ChargeStart = os.clock()
            else
              v2 = Atlas.State.Trackers.dupedbear[p1]
              if v2 then
                v2.ChargeStart = os.clock()
              end
            end
          end
          if Atlas.Config.antilag.dupedtokens then
            return
          else
            return _u2_1[3](p1)
          end
        end
      end)(_cv3)
      _cv3[3] = hookfunction(v10, newcclosure(v11))
      _cv7[3] = nil
      v13 = (function(_u2_1)
        return function(p1)
          local v1
          v1 = Atlas.State.Trackers.dupedtokens[p1]
          if v1 then
            v1.ChargeStart = nil
          else
            v1 = Atlas.State.Trackers.dupedsmiley[p1]
            if v1 then
              v1.ChargeStart = nil
            else
              v1 = Atlas.State.Trackers.dupedbear[p1]
              if v1 then
                v1.ChargeStart = nil
              end
            end
          end
          if Atlas.Config.antilag.dupedtokens then
            return
          else
            return _u2_1[3](p1)
          end
        end
      end)(_cv7)
      _cv7[3] = hookfunction(v12, newcclosure(v13))
      Atlas.State.Session[v2] = true
      Atlas.State.Session[v8] = true
      Atlas.State.Session[v10] = true
      Atlas.State.Session[v12] = true
      _cv5 = _newCell(_cv5[3])
      _cv1 = _newCell(_cv1[3])
      _cv3 = _newCell(_cv3[3])
      _cv7 = _newCell(_cv7[3])
      return
    end
  end
  Atlas.ConnectionManager.flowers = function(p1)
    local flowers, v13, v17
    v17 = Atlas.Config.autofarm
    if p1 then
      if Atlas.ConnectionManager:Get("flowers") then
        if p1 then
          return
        end
      else
        flowers = workspace:FindFirstChild("Flowers")
        if flowers then
          v13 = function(D)
            local Q, E, U = D
            D = Q.Name
            local I = D == "LeafBurst"
            if I then
              E, U = D, I
            else
              E = D
              U = E == "Sparkles"
            end
            if U then
              U = v17.leaves
            end
            if U then
              local lfPar = Q.Parent
              local lfField = lfPar and lfPar.Position and Atlas.Movement.RawHelper(lfPar.Position)
              Atlas.State.Trackers.leaves[lfPar] = { AddedAt = os.clock(), Field = lfField }
              if lfField == Atlas.State.CurrentField and Atlas.TaskManager.task2 then
                if not (Atlas.TaskManager.context.avoid) then
                  if Atlas.TaskManager.priority.leaves < Atlas.TaskManager.task2.priority then
                    Atlas.TaskManager.context.cancelled2 = true
                  end
                end
              end
            else
              if E == "FireParticles" then
                Atlas.State.Trackers.antfire[Q.Parent] = true
              end
            end
          end
          Atlas.ConnectionManager:Add("flowers", flowers.DescendantAdded:Connect(v13))
          v13 = function(D)
            local S, B = D
            D = S.Name
            if D == "LeafBurst" then
              Atlas.State.Trackers.leaves[S.Parent] = nil
            else
              B = D
              if B == "Sparkles" then
                Atlas.State.Trackers.leaves[S.Parent] = nil
              else
                if B == "FireParticles" then
                  Atlas.State.Trackers.antfire[S.Parent] = nil
                end
              end
            end
          end
          Atlas.ConnectionManager:Add("flowers2", flowers.DescendantRemoving:Connect(v13))
          return
        else
          return
        end
      end
    end
    if Atlas.Config.autofarm.leaves or Atlas.Config.autoquest.ants then
      return
    else
      Atlas.ConnectionManager:Cancel("flowers")
      Atlas.ConnectionManager:Cancel("flowers2")
      Atlas.State.Trackers.leaves = {}
      Atlas.State.Trackers.antfire = {}
      return
    end
  end
  Atlas.ConnectionManager.hiddenstickers = function(p1)
    local _cv7 = _newCell(nil)
    local v9, v11
    v11 = getConnFn(Atlas.Events.HiddenStickerEvent.OnClientEvent)
    if not (v11 and _RT.hasHookFunction()) then
      if p1 then
        if not Atlas.ConnectionManager:Get("hiddenstickers_fb") and Atlas.Events.HiddenStickerEvent and Atlas.Events.HiddenStickerEvent.OnClientEvent then
          Atlas.ConnectionManager:Add("hiddenstickers_fb", Atlas.Events.HiddenStickerEvent.OnClientEvent:Connect(function(ev)
            if ev and ev.CFrame and Atlas.Config.toys.hiddenstickers then
              Atlas.TaskManager:Cancel("hiddenstickers", true, Atlas.TaskManager.task1, "cancelled", true)
            end
          end))
        end
      elseif not Atlas.Config.antilag.hiddenstickers then
        Atlas.ConnectionManager:Cancel("hiddenstickers_fb")
      end
      return
    end
    if p1 then
      if isfunctionhooked(v11) then
        if p1 then
          return
        end
      else
        _cv7[3] = nil
        p1 = (function(_u2_1)
          return function(p1)
            _u2_1[3](p1)
            if p1.CFrame and Atlas.Config.toys.hiddenstickers then
              Atlas.TaskManager:Cancel("hiddenstickers", true, Atlas.TaskManager.task1, "cancelled", true)
              return
            else
              return
            end
          end
        end)(_cv7)
        _cv7[3] = hookfunction(v11, newcclosure(p1))
        Atlas.State.Session[v11] = true
        _cv7 = _newCell(_cv7[3])
        return
      end
    end
    if Atlas.Config.antilag.hiddenstickers or not isfunctionhooked(v11) then
      return
    else
      pcall(restorefunction, v11)
      Atlas.State.Session[v11] = v9
      return
    end
  end
  v145 = Atlas.ConnectionManager
  v144 = Atlas.ConnectionManager.Add
  v6 = Atlas.Services.GetService("LogService").MessageOut
  v149 = function(p1, p2)
    if p2 ~= Enum.MessageType.MessageError or not Atlas.Net.MainSocket or not string.find(p1, "Luraph Script:", 1, true) then
      return
    else
      Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "error", message = p1, v = built }))
      return
    end
  end
  v144(v145, "logs", v6:Connect(v149))
  Atlas.ConnectionManager.marks = function(p1)
    local _cv6 = _newCell(nil)
    local v3, v4, v11
    v3 = getConnFn(Atlas.Events.StationEvent.OnClientEvent)
    v11 = Atlas.Config.autofarm
    if not (v3 and _RT.hasHookFunction()) then
      if p1 and (v11.precisemark or v11.dupedtokens or v11.marks or Atlas.Config.antilag.marks) then
        if not Atlas.ConnectionManager:Get("marks_fb") and Atlas.Events.StationEvent and Atlas.Events.StationEvent.OnClientEvent then
          Atlas.ConnectionManager:Add("marks_fb", Atlas.Events.StationEvent.OnClientEvent:Connect(function(ev, act)
            if act == "Spawn" and type(ev) == "table" and ev.Model and (v11.precisemark or v11.dupedtokens or v11.marks) then
              local basePart = ev.Model:FindFirstChild("Base")
              if basePart then
                Atlas.State.Trackers.mark[ev.Id] = { Position = basePart.Position, Radius = ev.Radius or 10, AddedAt = os.clock() }
                task.spawn(function()
                  local sign = ev.Model and ev.Model:WaitForChild("Sign", 1)
                  local decal = sign and sign:FindFirstChild("FrontDecal")
                  if Atlas.State.Trackers and decal and decal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
                    Atlas.State.Trackers.precisemark[ev.Id] = true
                  end
                end)
              end
            elseif act == "AnimDestroy" and type(ev) == "table" then
              Atlas.State.Trackers.precisemark[ev.Id] = nil
              Atlas.State.Trackers.mark[ev.Id] = nil
            end
          end))
        end
      elseif not (v11.precisemark or v11.dupedtokens or v11.marks or Atlas.Config.antilag.marks) then
        Atlas.ConnectionManager:Cancel("marks_fb")
        Atlas.State.Trackers.precisemark = {}
        Atlas.State.Trackers.mark = {}
      end
      return
    end
    if p1 then
      if isfunctionhooked(v3) then
        if p1 then
          return
        end
      else
        _cv6[3] = v4
        v4 = (function(_u2_1)
          return function(p1, p2)
            local sign
            if p2 ~= "Spawn" or not (v11.precisemark or (v11.dupedtokens or v11.marks)) then
              if p2 ~= "AnimDestroy" then
                if p2 ~= "AnimDestroy" then
                  if Atlas.Config.antilag.marks then
                    return
                  else
                    return _u2_1[3](p1, p2)
                  end
                else
                  return _u2_1[3](p1, p2)
                end
              else
                Atlas.State.Trackers.precisemark[p1.Id] = nil
                Atlas.State.Trackers.mark[p1.Id] = sign
                if p2 ~= "AnimDestroy" then
                  if Atlas.Config.antilag.marks then
                    return
                  else
                    return _u2_1[3](p1, p2)
                  end
                else
                  return _u2_1[3](p1, p2)
                end
              end
            else
              local basePart = p1 and p1.Model and p1.Model:FindFirstChild("Base")
              if basePart then
                Atlas.State.Trackers.mark[p1.Id] = { Position = basePart.Position, Radius = p1.Radius or 10, AddedAt = os.clock() }
              end
              if not Atlas.Config.antilag.marks then
                _u2_1[3](p1, p2)
              end
              sign = p1 and p1.Model and p1.Model:WaitForChild("Sign", 1)
              local decal = sign and sign:FindFirstChild("FrontDecal")
              if Atlas.State.Trackers and decal and decal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
                Atlas.State.Trackers.precisemark[p1.Id] = true
                return
              else
                return
              end
            end
          end
        end)(_cv6)
        _cv6[3] = hookfunction(v3, newcclosure(v4))
        Atlas.State.Session[v3] = true
        _cv6 = _newCell(_cv6[3])
        return
      end
    end
    if v11.precisemark or (v11.dupedtokens or v11.marks or Atlas.Config.antilag.marks or not isfunctionhooked(v3)) then
      return
    else
      pcall(restorefunction, v3)
      Atlas.State.Session[v3] = nil
      Atlas.State.Trackers.precisemark = {}
      Atlas.State.Trackers.mark = {}
      return
    end
  end
  Atlas.ConnectionManager.passives = function(p1)
    local _cv6 = _newCell(nil)
    local v3, v4
    v3 = getConnFn(Atlas.Events.PlayerAbilityEvent.OnClientEvent)
    if not (v3 and _RT.hasHookFunction()) then
      if p1 then
        if not Atlas.ConnectionManager:Get("passives_fb") and Atlas.Events.PlayerAbilityEvent and Atlas.Events.PlayerAbilityEvent.OnClientEvent then
          Atlas.ConnectionManager:Add("passives_fb", Atlas.Events.PlayerAbilityEvent.OnClientEvent:Connect(function(ev)
            if type(ev) ~= "table" then return end
            for k, v in pairs(ev) do
              if k == "X-Flame" then
                if v.Action == "Use" then
                  Atlas.State.Trackers.xflame = nil
                  Atlas.TaskManager.tasks.xflame = os.clock() + 12
                  if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.xflame < Atlas.TaskManager.task2.priority then
                    Atlas.TaskManager.context.cancelled2 = true
                  end
                elseif v.Action == "Update" then
                  Atlas.State.Trackers.xflame = v.Values and v.Values[1]
                elseif v.Action == "Remove" then
                  Atlas.State.Trackers.xflame = nil
                end
              elseif k == "Scorching Star" then
                if v.Action == "Update" then
                  Atlas.State.Trackers.scorching = v.Values and v.Values[1]
                elseif v.Action == "Remove" or v.Action == "Use" then
                  Atlas.State.Trackers.scorching = nil
                end
              end
            end
          end))
        end
      else
        Atlas.ConnectionManager:Cancel("passives_fb")
        Atlas.State.Trackers.xflame = nil
        Atlas.State.Trackers.scorching = nil
      end
      return
    end
    if p1 then
      if isfunctionhooked(v3) then
        if p1 then
          return
        end
      else
        _cv6[3] = v4
        v4 = (function(_u2_1)
          return function(p1)
            local k, v
            for k, v in pairs(p1) do
              if k ~= "X-Flame" then
                if k == "Scorching Star" then
                  if v.Action ~= "Update" then
                    if v.Action ~= "Remove" then
                      if v.Action == "Use" then
                        Atlas.State.Trackers.scorching = nil
                      end
                    else
                      Atlas.State.Trackers.scorching = nil
                    end
                  else
                    Atlas.State.Trackers.scorching = v.Values[1]
                  end
                end
              elseif v.Action ~= "Use" then
                if v.Action ~= "Update" then
                  if v.Action == "Remove" then
                    Atlas.State.Trackers.xflame = nil
                  end
                else
                  Atlas.State.Trackers.xflame = v.Values[1]
                end
              else
                Atlas.State.Trackers.xflame = nil
                Atlas.TaskManager.tasks.xflame = os.clock() + 12
                if Atlas.TaskManager.task2 and Atlas.TaskManager.priority.xflame < Atlas.TaskManager.task2.priority then
                  Atlas.TaskManager.context.cancelled2 = true
                end
              end
            end
            return _u2_1[3](p1)
          end
        end)(_cv6)
        _cv6[3] = hookfunction(v3, newcclosure(v4))
        Atlas.State.Session[v3] = true
        _cv6 = _newCell(_cv6[3])
        return
      end
    end
    if isfunctionhooked(v3) then
      pcall(restorefunction, v3)
      Atlas.State.Session[v3] = nil
      Atlas.State.Trackers.xflame = nil
      Atlas.State.Trackers.scorching = nil
      return
    else
      return
    end
  end
  _R[7] = require(game.ReplicatedStorage.Gui.QuestionBox).Ask
  if _R[7] and _RT.hasHookFunction() and not isfunctionhooked(_R[7]) then
    _R[9] = _R[5]
    v8 = (function(_u1_1)
      return function(p1, p2)
        if p1 == "Equip the new amulet?" then
          if Atlas.State and (Atlas.State._autoAcceptingAmulet == true
            or (Atlas.State.IsRunning and (Atlas.Config.autofarm.enabled or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled))
              and Atlas.TaskManager and Atlas.TaskManager.task1
              and (Atlas.TaskManager.task1.name == "amulet" or Atlas.TaskManager.task1.name == "progression" or Atlas.TaskManager.task1.name == "autoprog"))) then
            return true
          end
          return _u1_1[1][_u1_1[2]](p1, p2)
        elseif p1 ~= "Spend 500 billion honey to guarantee 2 passive abilities?" then
          return _u1_1[1][_u1_1[2]](p1, p2)
        elseif Atlas.State.IsRunning then
          if Atlas.Config.autofarm.enabled or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
            if Atlas.TaskManager.task1 then
              if Atlas.TaskManager.task1.name ~= "amulet" and Atlas.TaskManager.task1.name ~= "progression" and Atlas.TaskManager.task1.name ~= "autoprog" then
                return _u1_1[1][_u1_1[2]](p1, p2)
              elseif Atlas.Config.amulet.rolldouble then
                return true
              else
                return false
              end
            else
              return _u1_1[1][_u1_1[2]](p1, p2)
            end
          else
            return _u1_1[1][_u1_1[2]](p1, p2)
          end
        else
          return _u1_1[1][_u1_1[2]](p1, p2)
        end
      end
    end)(_openUpv(_uv, _R, 9))
    do
      local okH, oldH = pcall(hookfunction, _R[7], newcclosure(v8))
      if okH and type(oldH) == "function" then
        _R[9] = oldH
        Atlas.State.Session[_R[7]] = true
      end
    end
    _closeUpv(_uv, _R, 9)
  end
  -- Headless popup suppression hooks (only active while Atlas.State._headlessAmuletUntil or _suppressBlenderGui is set)
  if _RT.hasHookFunction() then
    local rpMod = Atlas.Modules and Atlas.Modules.RewardsPopUp
    if type(rpMod) == "table" and type(rpMod.Show) == "function" and not isfunctionhooked(rpMod.Show) then
      local origShow
      origShow = nil
      local showWrap = function(...)
        if Atlas.State and Atlas.State._headlessAmuletUntil and os.clock() < Atlas.State._headlessAmuletUntil then
          return
        end
        return origShow(...)
      end
      local okS, oldS = pcall(hookfunction, rpMod.Show, newcclosure(showWrap))
      if okS and type(oldS) == "function" then
        origShow = oldS
        Atlas.State.Session[rpMod.Show] = true
      end
    end
    local okBG, bgMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BlenderGui) end)
    if okBG and type(bgMod) == "table" then
      Atlas.Modules.BlenderGui = bgMod
      if type(bgMod.Open) == "function" and not isfunctionhooked(bgMod.Open) then
        local origOpen
        origOpen = nil
        local openWrap = function(...)
          if Atlas.State and Atlas.State._suppressBlenderGui == true then
            return
          end
          return origOpen(...)
        end
        local okO, oldO = pcall(hookfunction, bgMod.Open, newcclosure(openWrap))
        if okO and type(oldO) == "function" then
          origOpen = oldO
          Atlas.State.Session[bgMod.Open] = true
        end
      end
    end
  end
  v149 = function()
    Atlas.UI.ScreenGui.Enabled = false
  end
  Atlas.ConnectionManager:Add("robloxmenu", Atlas.Services.GetService("GuiService").MenuOpened:Connect(v149))
  v149 = function()
    Atlas.UI.ScreenGui.Enabled = true
  end
  Atlas.ConnectionManager:Add("robloxmenu2", Atlas.Services.GetService("GuiService").MenuClosed:Connect(v149))
  v149 = function(p1)
    if p1.Name ~= "Macroware" then
      return
    else
      Atlas.Movement.MoveInField = nil
      Atlas.UI.ScreenGui:Destroy()
      return
    end
  end
  _R[7] = {}
  local okCg, cgInst = pcall(Atlas.Services.GetService, "CoreGui")
  if okCg and cgInst then
    local okConn, connCg = pcall(function() return cgInst.DescendantAdded:Connect(v149) end)
    if okConn and connCg then
      Atlas.ConnectionManager:Add("scripts", connCg)
      table.insert(_R[7], cgInst)
    end
  end
  if type(gethui) == "function" then
    local okHui, resHui = pcall(gethui)
    if okHui and resHui then
      table.insert(_R[7], resHui)
      local okHConn, connH = pcall(function() return resHui.ChildAdded:Connect(v149) end)
      if okHConn and connH then
        Atlas.ConnectionManager:Add("scripts_hui", connH)
      end
    end
  end
  for _f_12, _f_13 in ipairs(_R[7]) do
    v12 = _f_12
    v13 = _f_13
    local okFc, foundMw = pcall(function() return v13:FindFirstChild("Macroware") end)
    if okFc and foundMw then
      Atlas.Movement.MoveInField = _R[5]
      Atlas.UI.ScreenGui:Destroy()
    end
  end
  return
end
