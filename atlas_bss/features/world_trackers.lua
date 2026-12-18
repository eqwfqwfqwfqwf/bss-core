-- ============================================================================
-- Atlas BSS :: features/world_trackers.lua
-- Live workspace & RemoteEvent trackers (tokens, bubbles, flames, precise marks, balloons, clouds, blooms, stars, stickers)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end
  local getupvalue = _RT.getUpvalue

  local v6, v8, v11, v12, v13, v14, v15, v16, v143, v144, v145, v149
  local function getConnFn(signal)
    local conns = (_RT and _RT.getConnections) and _RT.getConnections(signal) or {}
    for _, c in ipairs(conns) do
      local okF, fn = pcall(function()
        return c and c.Function
      end)
      if okF and type(fn) == "function" then
        return fn
      end
    end
    return nil
  end
  local function cleanModLine(s)
    if type(s) ~= "string" then
      return ""
    end
    local stripped = string.gsub(s, "<[^>]+>", "")
    return string.match(stripped, "^%s*(.-)%s*$") or ""
  end
  local function extractAmuletEntry(payload)
    if type(payload) ~= "table" then
      return nil
    end
    if type(payload.Type) == "string" and string.find(payload.Type, "Amulet", 1, true) then
      return payload
    end
    if type(payload[1]) == "table" and type(payload[1].Type) == "string" and string.find(payload[1].Type, "Amulet", 1, true) then
      return payload[1]
    end
    for _, entry in ipairs(payload) do
      if type(entry) == "table" and type(entry.Type) == "string" and string.find(entry.Type, "Amulet", 1, true) then
        return entry
      end
    end
    if type(payload[1]) == "table" and type(payload[1].Type) == "string" then
      return payload[1]
    end
    return nil
  end
  local function inferAmuletGroup(amType)
    if type(amType) ~= "string" or #amType == 0 then
      return nil
    end
    local low = string.lower(amType)
    if string.find(low, "moon amulet", 1, true) then return "Moon" end
    if string.find(low, "star amulet", 1, true) then return "Star" end
    if string.find(low, "ant amulet", 1, true) then return "Ant" end
    if string.find(low, "king beetle amulet", 1, true) then return "KingBeetle" end
    if string.find(low, "shell amulet", 1, true) then return "Shell" end
    if string.find(low, "stick bug amulet", 1, true) then return "StickBug" end
    if string.find(low, "cog amulet", 1, true) then return "Cog" end
    return nil
  end
  local _popupCloseGen = 0
  local _rewardsVisWatcherTarget = nil
  local function ensureRewardsVisWatcher(popupObj)
    if not popupObj or popupObj == _rewardsVisWatcherTarget then
      return
    end
    if type(popupObj.GetPropertyChangedSignal) ~= "function" then
      return
    end
    local okSig, visSig = pcall(popupObj.GetPropertyChangedSignal, popupObj, "Visible")
    if okSig and visSig and type(visSig.Connect) == "function" then
      local okConn, conn = pcall(visSig.Connect, visSig, function()
        local okV, vNow = pcall(function() return popupObj.Visible == true end)
        if okV and vNow == true and Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers._rewardsPopupShownAt = os.clock()
        end
      end)
      if okConn and conn then
        _rewardsVisWatcherTarget = popupObj
        if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
          Atlas.ConnectionManager:Add("rewardspopup_vis", conn)
        end
      end
    end
  end
  Atlas.Features.AmuletUtils = {
    Modifier = function(p1, p2)
      if type(p1) ~= "string" then
        return ""
      end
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
      if type(p1) ~= "table" then
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
          Atlas.UI.Console.status(true)
        end
        if Atlas.UI and Atlas.UI.Notify then
          Atlas.UI.Notify("Auto " .. tostring(p2), "No mods configured")
        end
        return "disable"
      end
      local v1, v, v3, k, v2, v6, v8, i, item, v11, v13, v14
      local k2, v4, k3, v5, v30, k4, v7, i2, item2
      v1, v, v3 = pairs(p1)
      i = nil
      local isStarAmulet = string.find(tostring(p2 or ""), "Star Amulet", 1, true) ~= nil
      for v1, v in v1, v, v3 do
        if v1 ~= "Type" and not (isStarAmulet and v1 == "P1") and type(v) == "table" then
          for k, v2 in pairs(v) do
            v8 = k ~= "Amount"
            if v8 and type(v2) == "table" and v2[1] then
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
        v13 = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[p2]
        if type(v13) ~= "table" or type(v13.Mods) ~= "table" then
          return
        end
        local amEntry = extractAmuletEntry(p3)
        local modsList = (type(amEntry) == "table" and type(amEntry.Mods) == "table" and amEntry.Mods)
          or (type(p3) == "table" and type(p3[1]) == "table" and type(p3[1].Mods) == "table" and p3[1].Mods)
          or (type(p3) == "table" and type(p3.Mods) == "table" and p3.Mods)
          or nil
        if type(modsList) == "table" then
          local smDesc = Atlas.Modules and Atlas.Modules.StatModifiers and Atlas.Modules.StatModifiers.Description
          if type(smDesc) == "function" then
            for i, item in ipairs(modsList) do
              local okD, descVal = pcall(Atlas.ClientStatCache, smDesc, item)
              v1 = okD and descVal or nil
              local cleaned = cleanModLine(v1)
              if #cleaned > 0 then
                table.insert(v2, cleaned)
              end
            end
          end
        else
          local lp = Atlas.Player and Atlas.Player.LocalPlayer
          local pg = lp and lp:FindFirstChild("PlayerGui")
          local sg = pg and pg:FindFirstChild("ScreenGui")
          local rp = sg and sg:FindFirstChild("RewardsPopUp")
          local af = rp and rp:FindFirstChild("AmuletFrame")
          local infoNew = (af and af:FindFirstChild("InfoNew")) or (rp and rp:FindFirstChild("InfoNew", true))
          local rawText = infoNew and infoNew.Text
          if type(rawText) == "string" then
            for line in string.gmatch(rawText, "[^\r\n]+") do
              local cleaned = cleanModLine(line)
              if #cleaned > 0 then
                table.insert(v2, cleaned)
              end
            end
          end
        end
        for k2, v4 in pairs(p1) do
          if k2 ~= "Type" and type(v4) == "table" then
            v6 = v13.Mods
            i = v6[tonumber(string.sub(tostring(k2), 2))]
            if i then
              i = i.Select
              if not i then
                i = 1
              end
            else
              i = 1
            end
            local isFuncSelect = (type(i) == "function")
            local maxPoolSlots = isFuncSelect and 2 or i
            k3, v5, v30 = pairs(v4)
            v1 = 0
            item = 0
            for k3, v5 in k3, v5, v30 do
              if k3 ~= "Amount" and type(v5) == "table" then
                if v5[1] then
                  v1 = v1 + 1
                  if v5[2] then
                    item = item + 1
                  end
                end
              end
            end
            if maxPoolSlots < item then
              if Atlas.UI and Atlas.UI.Notify then
                Atlas.UI.Notify("Auto " .. tostring(p2), "Required mods exceed pool amount")
              end
              return "disable"
            elseif 0 < v1 then
              if isFuncSelect then
                local wantSlots = math.max(item, (Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.rolldouble) and 2 or 1)
                i = math.min(v1, wantSlots)
              elseif not (i < v1) then
                i = v1
              end
              k3, v5, v30 = pairs(v4)
              v11 = 0
              v14 = 0
              for k4, v7 in k3, v5, v30 do
                if k4 ~= "Amount" and type(v7) == "table" then
                  if v7[1] then
                    local k4Tail = string.match(tostring(k4), "%s(.+)")
                    local k4Mod = _c1_1.Modifier(k4)
                    for i2, item2 in ipairs(v2) do
                      local itemTail = string.match(item2, "%s(.+)")
                      local tailMatches = (itemTail == k4Tail)
                        or (k4Tail == "Bee Attack" and type(itemTail) == "string"
                          and (itemTail == "Red Bee Attack" or itemTail == "Blue Bee Attack" or itemTail == "Colorless Bee Attack"))
                      local itemMod = _c1_1.Modifier(item2)
                      if not tailMatches or itemMod ~= k4Mod then
                        continue
                      else
                        v = string.match(string.gsub(item2, ",", ""), "([x+%-]?%d+%.?%d*)(%%?) (.+)")
                        if v then
                          v1 = tonumber((string.gsub(v, "^[x+]", "")))
                          local cmpOk = false
                          if v1 and type(v7[3]) == "number" then
                            if itemMod == "-%" or itemMod == "-" then
                              cmpOk = math.abs(v7[3]) <= math.abs(v1)
                            else
                              cmpOk = v7[3] <= v1
                            end
                          end
                          if cmpOk then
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
                    if v14 < i or v11 ~= item then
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
              if v14 < i then
                return
              elseif v11 ~= item then
                return
              end
            end
          end
        end
        return true
      else
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
          Atlas.UI.Console.status(true)
        end
        if Atlas.UI and Atlas.UI.Notify then
          Atlas.UI.Notify("Auto " .. tostring(p2), "No mods configured")
        end
        return "disable"
      end
    end
  end)(Atlas.Features.AmuletUtils)
  Atlas.Features.AmuletUtils.ResolvePopupChoice = function(want, rewardPayload, popupRef)
    _popupCloseGen = _popupCloseGen + 1
    local myGen = _popupCloseGen
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local popupAlive = false
    if popupRef then
      local okP, par = pcall(function() return popupRef.Parent end)
      popupAlive = (okP and par ~= nil)
    end
    if (not popupRef or not popupAlive) and sg then
      local freshPop = sg:FindFirstChild("RewardsPopUp")
      if freshPop then
        popupRef = freshPop
      end
    end
    ensureRewardsVisWatcher(popupRef)

    local function isPopupVisible()
      if not popupRef then
        return false
      end
      local okV, vNow = pcall(function()
        return popupRef.Visible == true
      end)
      return okV and vNow == true
    end

    local function getPopupTitleText()
      if not popupRef then return "" end
      local okT, txt = pcall(function()
        local af = popupRef:FindFirstChild("AmuletFrame")
        local titleObj = (af and af:FindFirstChild("Title")) or popupRef:FindFirstChild("Title", true)
        return (titleObj and type(titleObj.Text) == "string") and cleanModLine(titleObj.Text) or ""
      end)
      return (okT and type(txt) == "string") and txt or ""
    end

    local function getPopupInfoText()
      if not popupRef then return "" end
      local okI, txt = pcall(function()
        local af = popupRef:FindFirstChild("AmuletFrame")
        local infoNew = (af and af:FindFirstChild("InfoNew")) or popupRef:FindFirstChild("InfoNew", true)
        if infoNew and type(infoNew.Text) == "string" and #infoNew.Text > 0 then
          local lines = {}
          for line in string.gmatch(infoNew.Text, "[^\r\n]+") do
            local c = cleanModLine(line)
            if #c > 0 then table.insert(lines, c) end
          end
          return table.concat(lines, "\n")
        end
        return ""
      end)
      return (okI and type(txt) == "string") and txt or ""
    end

    local function closePopupSilently(includeLongGuard)
      local closeGen = myGen
      local function doHide()
        if _popupCloseGen ~= closeGen then
          return
        end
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
        end
        if Atlas.Modules and type(Atlas.Modules.CameraTools) == "table" then
          if Atlas.Modules.CameraTools.PlayerFrozen == true then
            pcall(function() Atlas.Modules.CameraTools.PlayerFrozen = false end)
          end
          if type(Atlas.Modules.CameraTools.EnablePlayerMovement) == "function" then
            pcall(Atlas.Modules.CameraTools.EnablePlayerMovement)
          end
        end
      end
      doHide()
      task.defer(doHide)
      if type(task) == "table" and type(task.delay) == "function" then
        task.delay(0.15, doHide)
        task.delay(0.45, doHide)
        if includeLongGuard then
          task.delay(0.9, doHide)
        end
      end
    end

    local function isValidRemoteEvent(ev)
      if ev == nil or type(ev.FireServer) ~= "function" then
        return false
      end
      if type(ev.IsA) == "function" then
        local okIs, isRe = pcall(ev.IsA, ev, "RemoteEvent")
        if okIs and isRe ~= true then
          return false
        end
      end
      return true
    end

    local function getRemoteEv(evName)
      if not Atlas.Events then return nil end
      if type(Atlas.Events.FindFirstChild) == "function" then
        local okF, found = pcall(Atlas.Events.FindFirstChild, Atlas.Events, evName)
        if okF and isValidRemoteEvent(found) then
          return found
        end
        if type(Atlas.Events) == "table" then
          local directTbl = rawget(Atlas.Events, evName)
          if isValidRemoteEvent(directTbl) then
            return directTbl
          end
          local propsTbl = rawget(Atlas.Events, "_props")
          local propEv = type(propsTbl) == "table" and propsTbl[evName] or nil
          if isValidRemoteEvent(propEv) then
            return propEv
          end
        end
        return nil
      end
      local okD, direct = pcall(function() return Atlas.Events[evName] end)
      if okD and isValidRemoteEvent(direct) then
        return direct
      end
      return nil
    end

    local function resolveGroup(amType)
      if type(amType) ~= "string" or #amType == 0 then
        return nil
      end
      local def = Atlas.Modules and Atlas.Modules.AmuletTypes and Atlas.Modules.AmuletTypes[amType]
      if type(def) == "table" and type(def.Group) == "string" and #def.Group > 0 then
        return def.Group
      end
      local group = nil
      pcall(function()
        local amMod = require(Atlas.Services.ReplicatedStorage.Amulets)
        if type(amMod) == "table" and type(amMod.GetGroup) == "function" then
          local g = amMod.GetGroup(amType)
          if type(g) == "string" and #g > 0 then
            group = g
          end
        end
      end)
      return group or inferAmuletGroup(amType)
    end

    local function resolveAcceptDesc(amObj, allowPopupText)
      local desc = nil
      if type(amObj) == "table" and Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
        local okD, d = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, amObj)
        if okD and type(d) == "string" and #d > 0 then
          desc = d
        end
      end
      if (type(desc) ~= "string" or #desc == 0) and type(amObj) == "table" and type(amObj.Mods) == "table"
        and Atlas.Modules and Atlas.Modules.StatModifiers and type(Atlas.Modules.StatModifiers.Description) == "function" then
        local parts = {}
        for _, m in ipairs(amObj.Mods) do
          local okM, md = pcall(Atlas.ClientStatCache, Atlas.Modules.StatModifiers.Description, m)
          if okM and type(md) == "string" and #md > 0 then
            table.insert(parts, md)
          end
        end
        if #parts > 0 then
          desc = table.concat(parts, "\n")
        end
      end
      if (type(desc) ~= "string" or #desc == 0) and allowPopupText and isPopupVisible() then
        local titleTxt = getPopupTitleText()
        local amType = type(amObj) == "table" and amObj.Type or nil
        if titleTxt == "" or not amType or string.find(string.lower(titleTxt), string.lower(amType), 1, true) then
          local uiTxt = getPopupInfoText()
          if #uiTxt > 0 then
            desc = uiTxt
          end
        end
      end
      return (type(desc) == "string" and #desc > 0) and desc or nil
    end

    -- Resolve amulet payload (from argument, fresh unconsumed ServerOfferReward, or ClientStatCache.IncomingAmulets)
    local am = extractAmuletEntry(rewardPayload)
    local usedLastOff = nil
    local visTitleTxt = isPopupVisible() and getPopupTitleText() or ""
    if not am then
      local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
      if type(lastOff) == "table" and lastOff._consumed ~= true and (os.clock() - (lastOff.time or 0)) < 15 then
        local cand = extractAmuletEntry(lastOff.data)
        if cand and type(cand.Type) == "string" then
          if visTitleTxt == "" or string.find(string.lower(visTitleTxt), string.lower(cand.Type), 1, true) then
            am = cand
            usedLastOff = lastOff
          end
        end
      end
    end
    if not am and Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Get) == "function" then
      local okInc, inc = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "IncomingAmulets")
      if okInc and type(inc) == "table" then
        for _, entry in pairs(inc) do
          if type(entry) == "table" and type(entry.Type) == "string" then
            if visTitleTxt == "" or string.find(string.lower(visTitleTxt), string.lower(entry.Type), 1, true) then
              am = entry
              break
            end
          end
        end
      end
    end

    local function markLastOfferConsumed()
      local lastOff = usedLastOff or (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward)
      if type(lastOff) == "table" then
        if usedLastOff == lastOff or (am and type(am.Type) == "string" and lastOff.type == am.Type) then
          lastOff._consumed = true
        end
      end
    end

    -- 1. REMOTE-FIRST PATH (Accept via verified ClientAcceptAmulet; Reject via ClientRejectAmulet if present)
    local acceptedViaRemote = false
    local handledViaRemote = false
    if type(am) == "table" and type(am.Type) == "string" then
      local group = resolveGroup(am.Type)
      if group then
        if want == true then
          local desc = resolveAcceptDesc(am, true)
          local accEv = getRemoteEv("ClientAcceptAmulet")
          if type(desc) == "string" and #desc > 0 and accEv then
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
      markLastOfferConsumed()
      closePopupSilently(true)
      return true, acceptedViaRemote
    end

    -- 2. FALLBACK / LIVE-SKIP UI PATH (respects BSS 0.5s debounce, non-blocking YesButton + QuestionBox, mobile touch/VIM)
    local isSuppressed = Atlas.State and Atlas.State._headlessAmuletUntil and os.clock() < Atlas.State._headlessAmuletUntil
    if rewardPayload ~= nil and popupRef and not isPopupVisible() and not isSuppressed then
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
      local nowClk = os.clock()
      local lastOff = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.lastOfferedReward
      local offTime = (type(lastOff) == "table" and type(lastOff.time) == "number" and (nowClk - lastOff.time) >= 0 and (nowClk - lastOff.time) < 2) and lastOff.time or 0
      local shownAt = (Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers._rewardsPopupShownAt) == "number"
        and (nowClk - Atlas.State.Trackers._rewardsPopupShownAt) >= 0 and (nowClk - Atlas.State.Trackers._rewardsPopupShownAt) < 2)
        and Atlas.State.Trackers._rewardsPopupShownAt or 0
      local refTime = math.max(offTime, shownAt)
      if refTime > 0 then
        local rem = 0.60 - (nowClk - refTime)
        if rem > 0 and rem <= 0.65 then
          task.wait(rem)
        end
      end

      local btnName = want and "YesButton" or "NoButton"
      local btn = popupRef:FindFirstChild(btnName) or popupRef:FindFirstChild(btnName, true)
      if btn then
        -- Wait briefly if reveal tween hasn't made button visible yet
        local okBv, bv = pcall(function() return btn.Visible end)
        if okBv and bv == false then
          local tVis = os.clock()
          while isPopupVisible() and (os.clock() - tVis) < 0.35 do
            task.wait(0.05)
            local okB2, b2 = pcall(function() return btn.Visible end)
            if okB2 and b2 ~= false then
              break
            end
          end
        end

        if Atlas.State and want == true then
          Atlas.State._autoAcceptingAmulet = true
          Atlas.State._autoAcceptingAmuletUntil = os.clock() + 4
        end
        local function getQuestionBox()
          local qb = sg and sg:FindFirstChild("QuestionBox") or nil
          if not qb then return nil end
          if type(qb.IsA) == "function" then
            local okF, isUi = pcall(function()
              return qb:IsA("Frame") or qb:IsA("GuiObject") or qb:IsA("ImageLabel")
            end)
            if okF and isUi ~= true then
              return nil
            end
          end
          return qb
        end
        local function isQuestionBoxOpen()
          if want ~= true then return false end
          local qBox = getQuestionBox()
          if not qBox then return false end
          local okQv, qv = pcall(function() return qBox.Visible == true end)
          return okQv and qv == true
        end
        local function isUnrelatedQuestionBox(qBox)
          local okT, unrelated = pcall(function()
            if type(qBox.GetDescendants) == "function" then
              for _, d in ipairs(qBox:GetDescendants()) do
                if d and type(d.Text) == "string" then
                  if string.find(d.Text, "500 billion", 1, true) or string.find(d.Text, "2 passive", 1, true) then
                    return true
                  end
                end
              end
            end
            return false
          end)
          return okT and unrelated == true
        end
        local function confirmQuestionBox(maxWaitSec)
          if want ~= true then return false end
          local deadline = os.clock() + (tonumber(maxWaitSec) or 0.5)
          while isPopupVisible() and not isQuestionBoxOpen() and os.clock() < deadline do
            task.wait(0.05)
          end
          local qBox = getQuestionBox()
          if qBox and isQuestionBoxOpen() and not isUnrelatedQuestionBox(qBox) then
            local qYes = qBox:FindFirstChild("YesButton", true) or qBox:FindFirstChild("YesButton")
            if qYes then
              for _ = 1, 2 do
                if not isQuestionBoxOpen() then break end
                if Atlas.Runtime and Atlas.Runtime.clickButton then
                  pcall(Atlas.Runtime.clickButton, qYes, qBox, 0.30)
                elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
                  pcall(Atlas.Runtime.fireSignal, qYes.MouseButton1Click)
                end
                if isQuestionBoxOpen() then
                  task.wait(0.15)
                end
              end
              local closeWait = os.clock() + 0.40
              while isPopupVisible() and os.clock() < closeWait do
                task.wait(0.05)
              end
              return true
            end
          end
          return false
        end

        for attempt = 1, 4 do
          if not isPopupVisible() then
            break
          end
          if want == true and isQuestionBoxOpen() then
            confirmQuestionBox(0.1)
          else
            if Atlas.Runtime and Atlas.Runtime.clickButton then
              Atlas.Runtime.clickButton(btn, popupRef, 0.30, want == true and isQuestionBoxOpen or nil)
            elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
              Atlas.Runtime.fireSignal(btn.MouseButton1Click)
            end
            if want == true then
              confirmQuestionBox(0.55)
            end
          end
          if not isPopupVisible() then
            break
          end
          if attempt < 4 then
            task.wait(0.35)
          end
        end

        if Atlas.State then
          Atlas.State._autoAcceptingAmulet = nil
          if not isPopupVisible() then
            Atlas.State._autoAcceptingAmuletUntil = nil
          end
        end
      end
    end

    -- Last-resort accept rescue if UI click failed (e.g. InfoNew finished populating during wait on mobile)
    if isPopupVisible() and want == true and not acceptedViaRemote then
      local rescueType = (type(am) == "table" and type(am.Type) == "string") and am.Type or nil
      if not rescueType then
        local titleNow = getPopupTitleText()
        if inferAmuletGroup(titleNow) then
          rescueType = titleNow
        end
      end
      local rescueGroup = rescueType and resolveGroup(rescueType) or nil
      local rescueDesc = (type(am) == "table" and resolveAcceptDesc(am, true)) or getPopupInfoText()
      local accEv = rescueGroup and getRemoteEv("ClientAcceptAmulet") or nil
      if rescueGroup and rescueType and type(rescueDesc) == "string" and #rescueDesc > 0 and accEv then
        local okFire = pcall(accEv.FireServer, accEv, rescueGroup, rescueType, rescueDesc)
        if okFire then
          acceptedViaRemote = true
        end
      end
    end

    -- Close/hide stuck popup ONLY if rejecting (after UI retries) OR if we actually accepted via ClientAcceptAmulet
    if isPopupVisible() and (want == false or acceptedViaRemote == true) then
      closePopupSilently(acceptedViaRemote == true)
    end

    local closedNow = (not isPopupVisible())
    if closedNow or acceptedViaRemote then
      markLastOfferConsumed()
    end
    return closedNow, acceptedViaRemote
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
    if p1 and Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.stickers2 then
      v1 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Stickers")
      if type(v1) ~= "table" then
        return
      end
      p1 = function()
        local i, item, i2, item2, v13
        i2 = { "Book", "Inbox" }
        for i, item in ipairs(i2) do
          local bucket = v1[item]
          if type(bucket) == "table" then
            for i2, item2 in ipairs(bucket) do
              if Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.stickers2 then
                v13 = type(item2) == "table" and type(item2.GetTypeName) == "function" and Atlas.ClientStatCache(item2.GetTypeName, item2) or nil
                if type(v13) == "string" and not string.find(v13, "Star Sign", 1, true) and not string.find(v13, "Cub Skin", 1, true) and not string.find(v13, "Hive Skin", 1, true) and Atlas.Config.toys.stickers2[v13] then
                  Atlas.UI.Console.log("Discarding", v13)
                  if Atlas.Events and Atlas.Events.StickerDiscard then
                    pcall(Atlas.Events.StickerDiscard.FireServer, Atlas.Events.StickerDiscard, item2)
                  end
                  task.wait(0.25)
                end
              else
                return
              end
            end
          end
        end
        return
      end
      Atlas.ThreadManager:Add("discard", p1)
    end
  end
  local BOSS_BASE_COOLDOWNS = {
    CoconutCrab = 129600,          -- 36h
    TunnelBear = 172800,           -- 48h
    ["King Beetle Cave"] = 86400,  -- 24h
    StumpSnail = 345600,           -- 96h
    ["Commando Chick"] = 1800,     -- 30m
  }

  local BOSS_ALIASES = {
    CoconutCrab = { "CoconutCrab", "Coconut Crab", "CoconutCrabSpawner", "Coconut Crab Spawner" },
    TunnelBear = { "TunnelBear", "Tunnel Bear", "TunnelBearSpawner" },
    ["King Beetle Cave"] = { "King Beetle Cave", "KingBeetle", "King Beetle", "KingBeetleCave" },
    StumpSnail = { "StumpSnail", "Stump Snail", "StumpSnailSpawner" },
    ["Commando Chick"] = { "Commando Chick", "CommandoChick" },
  }

  local BOSS_MONSTER_TYPES = {
    CoconutCrab = "Coconut Crab",
    TunnelBear = "Tunnel Bear",
    ["King Beetle Cave"] = "King Beetle",
    StumpSnail = "Stump Snail",
    ["Commando Chick"] = "Commando Chick",
  }

  local MOB_MONSTER_TYPES = {
    MushroomBush = "Ladybug",
    ["Ladybug Bush"] = "Ladybug",
    ["Ladybug Bush 2"] = "Ladybug",
    ["Ladybug Bush 3"] = "Ladybug",
    ["Rhino Bush"] = "Rhino Beetle",
    ["Rhino Cave 1"] = "Rhino Beetle",
    ["Rhino Cave 2"] = "Rhino Beetle",
    ["Rhino Cave 3"] = "Rhino Beetle",
    PineappleBeetle = "Rhino Beetle",
    ["Spider Cave"] = "Spider",
    PineappleMantis1 = "Mantis",
    ForestMantis1 = "Mantis",
    ForestMantis2 = "Mantis",
    RoseBush = "Scorpion",
    RoseBush2 = "Scorpion",
    WerewolfCave = "Werewolf",
  }

  local MOB_HUNT_BUFFERS = {
    MushroomBush = 15,
    ["Ladybug Bush"] = 15,
    ["Ladybug Bush 2"] = 15,
    ["Ladybug Bush 3"] = 15,
    ["Rhino Bush"] = 15,
    ["Rhino Cave 1"] = 15,
    ["Rhino Cave 2"] = 15,
    ["Rhino Cave 3"] = 15,
    PineappleBeetle = 15,
    ["Spider Cave"] = 75,
    PineappleMantis1 = 50,
    ForestMantis1 = 50,
    ForestMantis2 = 50,
    RoseBush = 50,
    RoseBush2 = 50,
    WerewolfCave = 145,
  }

  local function normalizeBossKey(s)
    if type(s) ~= "string" then
      return ""
    end
    return string.lower((string.gsub(s, "[^%w]", "")))
  end

  local BOSS_CANON_BY_NORM = {}
  for canon, aliases in pairs(BOSS_ALIASES) do
    BOSS_CANON_BY_NORM[normalizeBossKey(canon)] = canon
    for _, a in ipairs(aliases) do
      BOSS_CANON_BY_NORM[normalizeBossKey(a)] = canon
    end
  end

  local function getCanonicalBossKey(spawnerName)
    if type(spawnerName) ~= "string" then
      return nil
    end
    if BOSS_BASE_COOLDOWNS[spawnerName] then
      return spawnerName
    end
    return BOSS_CANON_BY_NORM[normalizeBossKey(spawnerName)]
  end

  local function buildBossCandidateKeys(spawnerName, spInstance)
    local keys = {}
    local seen = {}
    local normSet = {}
    local function addKey(k)
      if type(k) == "string" and #k > 0 and not seen[k] then
        seen[k] = true
        table.insert(keys, k)
        local nk = normalizeBossKey(k)
        if #nk > 0 then
          normSet[nk] = true
        end
      end
    end
    addKey(spawnerName)
    local canon = getCanonicalBossKey(spawnerName)
    if spInstance then
      local okN, spN = pcall(function() return spInstance.Name end)
      if okN and type(spN) == "string" then
        addKey(spN)
      end
      -- Only alias MonsterType for unique boss spawners; regular mobs share MonsterType across multiple spawners
      if canon then
        local okMt, mtObj = pcall(function() return spInstance:FindFirstChild("MonsterType") end)
        if okMt and mtObj then
          local okV, mtV = pcall(function() return mtObj.Value end)
          if okV and type(mtV) == "string" then
            addKey(mtV)
          end
        end
      end
    end
    if canon then
      addKey(canon)
      local aliases = BOSS_ALIASES[canon]
      if type(aliases) == "table" then
        for _, a in ipairs(aliases) do
          addKey(a)
        end
      end
      if BOSS_MONSTER_TYPES[canon] then
        addKey(BOSS_MONSTER_TYPES[canon])
      end
    end
    return keys, normSet, canon
  end

  local function getServerTimeNowSafe()
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local okT, srvT = pcall(workspace.GetServerTimeNow, workspace)
      if okT and type(srvT) == "number" and srvT == srvT and srvT > 1000000000 then
        return srvT
      end
    end
    return os.time()
  end
  Atlas.Features.GetServerTimeNow = getServerTimeNowSafe

  local function parseDurationText(txt)
    if type(txt) ~= "string" or #txt == 0 then
      return nil
    end
    -- Strip HTML/RichText tags (e.g. <font ...>...</font>, <b>...</b>) without eating "< 1m"
    local clean = string.gsub(txt, "</?%a[^>]*>", " ")
    local lower = string.lower(clean)
    -- 1. Nd HH:MM:SS (strict day unit anchor so words like "5 defeats 14:30" never match as days)
    local d4, h4, m4, s4 = string.match(lower, "(%d+)%s*days?%f[%A]%s*(%d+):(%d+):(%d+)")
    if not d4 then
      d4, h4, m4, s4 = string.match(lower, "(%d+)%s*d%f[%A]%s*(%d+):(%d+):(%d+)")
    end
    if d4 then
      local rem = (tonumber(d4) or 0) * 86400 + (tonumber(h4) or 0) * 3600 + (tonumber(m4) or 0) * 60 + (tonumber(s4) or 0)
      return rem > 0 and rem or nil
    end
    -- 2. Nd HH:MM (days + hours:minutes without seconds)
    local d3, h3d, m3d = string.match(lower, "(%d+)%s*days?%f[%A]%s*(%d+):(%d+)")
    if not d3 then
      d3, h3d, m3d = string.match(lower, "(%d+)%s*d%f[%A]%s*(%d+):(%d+)")
    end
    if d3 then
      local rem = (tonumber(d3) or 0) * 86400 + (tonumber(h3d) or 0) * 3600 + (tonumber(m3d) or 0) * 60
      return rem > 0 and rem or nil
    end
    -- 3. HH:MM:SS
    local h3, m3, s3 = string.match(lower, "(%d+):(%d+):(%d+)")
    if h3 then
      local rem = (tonumber(h3) or 0) * 3600 + (tonumber(m3) or 0) * 60 + (tonumber(s3) or 0)
      return rem > 0 and rem or nil
    end
    -- 4. MM:SS
    local m2, s2 = string.match(lower, "(%d+):(%d+)")
    if m2 then
      local rem = (tonumber(m2) or 0) * 60 + (tonumber(s2) or 0)
      return rem > 0 and rem or nil
    end
    -- 5. Sub-minute / sub-hour shorthand ("< 1m", "<1m", "< 1h")
    if string.match(lower, "<%s*1%s*m%f[%A]") then
      return 30
    end
    if string.match(lower, "<%s*1%s*h%f[%A]") then
      return 1800
    end
    -- 6. Unit-letter combinations (BSS TimeString: "1d 11h", "1d 11h 45m", "35h 12m", "22m 10s", "45s", "1 day 11 hrs")
    local matchedAny = false
    local total = 0
    local du = string.match(lower, "(%d+)%s*days?%f[%A]") or string.match(lower, "(%d+)%s*d%f[%A]")
    if du then
      matchedAny = true
      total = total + (tonumber(du) or 0) * 86400
    end
    local hu = string.match(lower, "(%d+)%s*hours?%f[%A]") or string.match(lower, "(%d+)%s*hrs?%f[%A]") or string.match(lower, "(%d+)%s*h%f[%A]")
    if hu then
      matchedAny = true
      total = total + (tonumber(hu) or 0) * 3600
    end
    local mu = string.match(lower, "(%d+)%s*minutes?%f[%A]") or string.match(lower, "(%d+)%s*mins?%f[%A]") or string.match(lower, "(%d+)%s*m%f[%A]")
    if mu then
      matchedAny = true
      total = total + (tonumber(mu) or 0) * 60
    end
    local su = string.match(lower, "(%d+)%s*seconds?%f[%A]") or string.match(lower, "(%d+)%s*secs?%f[%A]") or string.match(lower, "(%d+)%s*s%f[%A]")
    if su then
      matchedAny = true
      total = total + (tonumber(su) or 0)
    end
    if matchedAny then
      return total > 0 and total or nil
    end
    return nil
  end

  local function resolveLiveBossSpawner(spawnerName)
    local spFolder = workspace and workspace:FindFirstChild("MonsterSpawners")
    if not spFolder then
      return nil
    end
    local candKeys, normSet, canon = buildBossCandidateKeys(spawnerName, nil)
    local expectedMtNorm = canon and BOSS_MONSTER_TYPES[canon] and normalizeBossKey(BOSS_MONSTER_TYPES[canon]) or nil
    if type(spFolder.GetChildren) == "function" then
      local okCh, children = pcall(spFolder.GetChildren, spFolder)
      if okCh and type(children) == "table" and #children > 0 then
        -- Pass 1: exact name match
        for _, ch in ipairs(children) do
          local okN, nm = pcall(function() return ch.Name end)
          if okN and nm == spawnerName then
            return ch
          end
        end
        -- Pass 2: alias or normalized name match
        for _, ch in ipairs(children) do
          local okN, nm = pcall(function() return ch.Name end)
          if okN and type(nm) == "string" and normSet[normalizeBossKey(nm)] then
            return ch
          end
        end
        -- Pass 3: MonsterType StringValue match (only inspect existing children via GetChildren)
        if expectedMtNorm then
          for _, ch in ipairs(children) do
            if type(ch.GetChildren) == "function" then
              local okSub, subCh = pcall(ch.GetChildren, ch)
              if okSub and type(subCh) == "table" then
                for _, sc in ipairs(subCh) do
                  local okSn, sn = pcall(function() return sc.Name end)
                  if okSn and sn == "MonsterType" then
                    local okSv, sv = pcall(function() return sc.Value end)
                    if okSv and type(sv) == "string" and normalizeBossKey(sv) == expectedMtNorm then
                      return ch
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
    -- Fallback direct FindFirstChild for exact spawner name
    for _, k in ipairs(candKeys) do
      if k == spawnerName then
        local okF, found = pcall(spFolder.FindFirstChild, spFolder, k)
        if okF and found then
          return found
        end
      end
    end
    return nil
  end

  local function scanSpawnerGui(node, depth, guiDisabled, diagOut)
    if not node or depth > 6 then
      return nil
    end
    local okEn, en = pcall(function() return node.Enabled end)
    local okCls, cls = pcall(function() return node.ClassName end)
    local okName, nm = pcall(function() return node.Name end)
    local isGui = (okCls and (cls == "BillboardGui" or cls == "SurfaceGui" or cls == "ScreenGui"))
      or (okName and type(nm) == "string" and string.find(nm, "Gui", 1, true) ~= nil)
    if isGui and okEn and en == false then
      guiDisabled = true
    end
    local okVis, vis = pcall(function() return node.Visible end)
    if okVis and vis == false then
      guiDisabled = true
    end
    local isLabel = (okCls and cls == "TextLabel")
      or (okName and type(nm) == "string" and (nm == "TimerLabel" or string.find(nm, "Timer", 1, true) ~= nil))
    if isLabel then
      local okTxt, txt = pcall(function() return node.Text end)
      if diagOut and okTxt and type(txt) == "string" and #txt > 0 then
        table.insert(diagOut, tostring(nm) .. "(en=" .. tostring(not guiDisabled) .. ",vis=" .. tostring(vis) .. ",txt=" .. string.gsub(txt, "[\r\n]+", " ") .. ")")
      end
      if not guiDisabled and (not okVis or vis ~= false) and okTxt and type(txt) == "string" and #txt > 0 then
        local rem = parseDurationText(txt)
        if rem and rem > 0 then
          return rem
        end
      end
    end
    if type(node.GetChildren) == "function" then
      local okCh, chList = pcall(node.GetChildren, node)
      if okCh and type(chList) == "table" then
        for _, ch in ipairs(chList) do
          local found = scanSpawnerGui(ch, depth + 1, guiDisabled, diagOut)
          if found and found > 0 then
            return found
          end
        end
      end
    end
    return nil
  end

  local function parseSpawnerTimerLabelSec(spawnerName, spOverride, diagOut)
    local sp = spOverride or resolveLiveBossSpawner(spawnerName)
    if not sp then
      return nil
    end
    local rem = scanSpawnerGui(sp, 0, false, diagOut)
    if rem and rem > 0 then
      return rem
    end
    -- Fallback FindFirstChild("TimerLabel", true) in case a custom spawner exposes recursive lookup without GetChildren
    local okR, lbl = pcall(sp.FindFirstChild, sp, "TimerLabel", true)
    if okR and lbl then
      local okVis, vis = pcall(function() return lbl.Visible end)
      if not okVis or vis ~= false then
        local parentGuiDisabled = false
        local cur = lbl
        for _ = 1, 5 do
          local okP, p = pcall(function() return cur.Parent end)
          if not okP or not p or p == sp then
            break
          end
          cur = p
          local okPv, pVis = pcall(function() return cur.Visible end)
          if okPv and pVis == false then
            parentGuiDisabled = true
            break
          end
          local okPc, pCls = pcall(function() return cur.ClassName end)
          local okPn, pNm = pcall(function() return cur.Name end)
          if (okPc and (pCls == "BillboardGui" or pCls == "SurfaceGui")) or (okPn and pNm == "TimerGui") then
            local okPe, pEn = pcall(function() return cur.Enabled end)
            if okPe and pEn == false then
              parentGuiDisabled = true
            end
            break
          end
        end
        if not parentGuiDisabled then
          local okTxt, txt = pcall(function() return lbl.Text end)
          if okTxt and type(txt) == "string" and #txt > 0 then
            local parsed = parseDurationText(txt)
            if parsed and parsed > 0 then
              return parsed
            end
          end
        end
      end
    end
    return nil
  end

  local lastStatCacheRefreshAt = 0
  Atlas.Features.RefreshClientStatCache = function(minIntervalSec)
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if not csc then
      return false
    end
    local minGap = tonumber(minIntervalSec) or 0
    local nowClk = os.clock()
    if minGap > 0 and lastStatCacheRefreshAt > 0 and (nowClk - lastStatCacheRefreshAt) < minGap then
      return false
    end
    if type(csc.Update) == "function" then
      local ok1, res1 = pcall(Atlas.ClientStatCache, csc.Update, csc)
      if ok1 and res1 ~= nil then
        lastStatCacheRefreshAt = nowClk
        return true
      end
      local ok2, res2 = pcall(Atlas.ClientStatCache, csc.Update)
      if ok2 and res2 ~= nil then
        lastStatCacheRefreshAt = nowClk
        return true
      end
      if ok1 or ok2 then
        lastStatCacheRefreshAt = nowClk
        return true
      end
    end
    if type(csc.UpdateIfOlderThan) == "function" then
      local ok3 = pcall(Atlas.ClientStatCache, csc.UpdateIfOlderThan, csc, 0)
      if ok3 then
        lastStatCacheRefreshAt = nowClk
        return true
      end
      local ok4 = pcall(Atlas.ClientStatCache, csc.UpdateIfOlderThan, nil, 0)
      if ok4 then
        lastStatCacheRefreshAt = nowClk
        return true
      end
    end
    return false
  end

  local function extractTimestampValue(val)
    if type(val) == "number" and val == val and val > 0 then
      if val > 1000000000000 then
        return val / 1000
      end
      return val
    end
    if type(val) == "table" then
      for _, field in ipairs({ "KillTime", "Time", "LastKill", "Timestamp", "time", "timestamp", 1 }) do
        local v = val[field]
        if type(v) == "number" and v == v and v > 0 then
          if v > 1000000000000 then
            return v / 1000
          end
          return v
        end
      end
    end
    return nil
  end

  local function lookupTimestampInMap(tbl, candKeys, normSet)
    if type(tbl) ~= "table" then
      return nil, nil
    end
    for _, k in ipairs(candKeys) do
      local ts = extractTimestampValue(tbl[k])
      if ts then
        return ts, k
      end
    end
    for k, v in pairs(tbl) do
      if type(k) == "string" and normSet[normalizeBossKey(k)] then
        local ts = extractTimestampValue(v)
        if ts then
          return ts, k
        end
      end
    end
    return nil, nil
  end

  local function readFullStatsTableSafe()
    local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
    if not (csc and type(csc.Get) == "function") then
      return nil
    end
    local ok1, st1 = pcall(Atlas.ClientStatCache, csc.Get, csc)
    if ok1 and type(st1) == "table" and type(st1.MonsterTimes) == "table" then
      return st1
    end
    local ok2, st2 = pcall(Atlas.ClientStatCache, csc.Get)
    if ok2 and type(st2) == "table" and type(st2.MonsterTimes) == "table" then
      return st2
    end
    if ok1 and type(st1) == "table" then
      return st1
    end
    if ok2 and type(st2) == "table" then
      return st2
    end
    return nil
  end

  local function readMonsterTimeSafe(spawnerName, statsOverride, spOverride)
    local candKeys, normSet = buildBossCandidateKeys(spawnerName, spOverride)
    local bestTs, bestKey = nil, nil
    local function consider(ts, keyTag)
      if type(ts) == "number" and ts == ts and ts > 0 then
        if not bestTs or ts > bestTs then
          bestTs = ts
          bestKey = keyTag
        end
      end
    end

    local scannedMonsterTimes = false
    if type(statsOverride) == "table" and type(statsOverride.MonsterTimes) == "table" then
      scannedMonsterTimes = true
      local ts, mk = lookupTimestampInMap(statsOverride.MonsterTimes, candKeys, normSet)
      consider(ts, mk)
    end

    if not bestTs then
      local fullStats = readFullStatsTableSafe()
      if type(fullStats) == "table" and type(fullStats.MonsterTimes) == "table" then
        scannedMonsterTimes = true
        local ts, mk = lookupTimestampInMap(fullStats.MonsterTimes, candKeys, normSet)
        consider(ts, mk)
      end
    end

    if not bestTs and not scannedMonsterTimes then
      local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
      if csc and type(csc.Get) == "function" then
        -- Try fetching the MonsterTimes table directly (colon & nil-self & dot forms)
        local mtTbl = nil
        local okM1, m1 = pcall(Atlas.ClientStatCache, csc.Get, csc, "MonsterTimes")
        if okM1 and type(m1) == "table" then
          mtTbl = m1
        else
          local okM2, m2 = pcall(Atlas.ClientStatCache, csc.Get, nil, "MonsterTimes")
          if okM2 and type(m2) == "table" then
            mtTbl = m2
          else
            local okM3, m3 = pcall(Atlas.ClientStatCache, csc.Get, "MonsterTimes")
            if okM3 and type(m3) == "table" then
              mtTbl = m3
            end
          end
        end
        if type(mtTbl) == "table" then
          local ts, mk = lookupTimestampInMap(mtTbl, candKeys, normSet)
          consider(ts, mk)
        end
        if not bestTs then
          for _, k in ipairs(candKeys) do
            local path = { "MonsterTimes", k }
            local ok1, v1 = pcall(Atlas.ClientStatCache, csc.Get, csc, path)
            local ts1 = ok1 and extractTimestampValue(v1) or nil
            if ts1 then
              consider(ts1, k)
              break
            end
            local ok2, v2 = pcall(Atlas.ClientStatCache, csc.Get, nil, path)
            local ts2 = ok2 and extractTimestampValue(v2) or nil
            if ts2 then
              consider(ts2, k)
              break
            end
            local ok3, v3 = pcall(Atlas.ClientStatCache, csc.Get, path)
            local ts3 = ok3 and extractTimestampValue(v3) or nil
            if ts3 then
              consider(ts3, k)
              break
            end
          end
        end
      end
    end

    -- Also check live session ServerMonsterEvent killtimes (catches un-replicated recent kills!)
    if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.killtimes) == "table" then
      local ktTs, ktKey = lookupTimestampInMap(Atlas.State.Trackers.killtimes, candKeys, normSet)
      if ktTs then
        consider(ktTs, "killtimes:" .. tostring(ktKey))
      end
    end

    return bestTs, bestKey
  end

  local function resolveSpawnerEffectiveCooldown(spawnerName, spOverride)
    local gm = Atlas.GameModules
    local cmt = gm and gm.ClientMonsterTools
    local candKeys, _, canon = buildBossCandidateKeys(spawnerName, spOverride)
    local canonBase = canon and BOSS_BASE_COOLDOWNS[canon] or nil
    local minReasonable = canonBase and (canonBase * 0.25) or 0

    local function acceptCd(val)
      return type(val) == "number" and val == val and val > 0 and val >= minReasonable
    end

    if cmt and type(cmt.GetSpawnerCooldown) == "function" then
      for _, k in ipairs(candKeys) do
        local ok1, cd1 = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, k)
        if ok1 and acceptCd(cd1) then
          return cd1
        end
        local ok2, cd2 = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, cmt, k)
        if ok2 and acceptCd(cd2) then
          return cd2
        end
      end
      if spOverride then
        local ok3, cd3 = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, spOverride)
        if ok3 and acceptCd(cd3) then
          return cd3
        end
        local ok4, cd4 = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, cmt, spOverride)
        if ok4 and acceptCd(cd4) then
          return cd4
        end
      end
    end

    local cdr = 0
    if cmt and type(cmt.GetMonsterCooldownReduction) == "function" then
      local okCdr, cdrVal = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction)
      if not (okCdr and type(cdrVal) == "number" and cdrVal == cdrVal and cdrVal >= 0 and cdrVal < 1) then
        okCdr, cdrVal = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction, cmt)
      end
      if okCdr and type(cdrVal) == "number" and cdrVal == cdrVal and cdrVal >= 0 and cdrVal < 1 then
        cdr = cdrVal
      end
    end

    local mTypes = Atlas.Modules and Atlas.Modules.MonsterTypes
    if type(mTypes) == "table" then
      -- Try direct live spawner MonsterType first
      local spObj = spOverride
      if not spObj and cmt and type(cmt.GetSpawner) == "function" then
        for _, k in ipairs(candKeys) do
          local okSp, sp = pcall(Atlas.ClientStatCache, cmt.GetSpawner, k)
          if not (okSp and sp) then
            okSp, sp = pcall(Atlas.ClientStatCache, cmt.GetSpawner, cmt, k)
          end
          if okSp and sp then
            spObj = sp
            break
          end
        end
      end
      if spObj then
        local okMt, mtValObj = pcall(function() return spObj:FindFirstChild("MonsterType") or spObj.MonsterType end)
        local mType = okMt and mtValObj and mtValObj.Value or nil
        local mInfo = mType and mTypes[mType] or nil
        local baseCd = mInfo and mInfo.Stats and mInfo.Stats.RespawnCooldown or nil
        if type(baseCd) == "number" and baseCd == baseCd and baseCd > 0 then
          return baseCd * (1 - cdr)
        end
      end
      if canon and BOSS_MONSTER_TYPES[canon] then
        local mInfo = mTypes[BOSS_MONSTER_TYPES[canon]]
        local baseCd = mInfo and mInfo.Stats and mInfo.Stats.RespawnCooldown or nil
        if type(baseCd) == "number" and baseCd == baseCd and baseCd > 0 then
          return baseCd * (1 - cdr)
        end
      end
      local mobType = MOB_MONSTER_TYPES[spawnerName]
      if mobType and mTypes[mobType] then
        local mInfo = mTypes[mobType]
        local baseCd = mInfo and mInfo.Stats and mInfo.Stats.RespawnCooldown or nil
        if type(baseCd) == "number" and baseCd == baseCd and baseCd > 0 then
          return baseCd * (1 - cdr)
        end
      end
    end

    if type(canonBase) == "number" then
      return canonBase * (1 - cdr)
    end
    return nil
  end

  local function getSpawnerHuntBuffer(spawnerName, cdOpt)
    if type(spawnerName) ~= "string" then
      return 0
    end
    local staticBuf = MOB_HUNT_BUFFERS[spawnerName] or 0
    -- Live 47h telemetry proved ~3.9% server respawn drift across 550+ kills (Spider +60s, Werewolf +122s);
    -- enforce a 4.8% proportional floor for mob spawners so any CDR (with or without Gifted Vicious) is covered.
    if not getCanonicalBossKey(spawnerName) and type(cdOpt) == "number" and cdOpt == cdOpt and cdOpt > 0 then
      return math.max(staticBuf, math.ceil(cdOpt * 0.048))
    end
    return staticBuf
  end
  Atlas.Features.GetSpawnerHuntBuffer = getSpawnerHuntBuffer

  Atlas.Features.GetSpawnerCooldownRemaining = function(spawnerName, statsOverride, opts)
    if type(spawnerName) ~= "string" or spawnerName == "" then
      return nil, nil
    end
    local readyBufferSec = (type(opts) == "table" and tonumber(opts.readyBufferSec)) or 0
    if readyBufferSec < 0 or readyBufferSec ~= readyBufferSec then
      readyBufferSec = 0
    end
    local sp = resolveLiveBossSpawner(spawnerName)
    local guiRem = parseSpawnerTimerLabelSec(spawnerName, sp)
    local lastKill = readMonsterTimeSafe(spawnerName, statsOverride, sp)
    local cd = resolveSpawnerEffectiveCooldown(spawnerName, sp)
    local statRem = nil
    if type(lastKill) == "number" and lastKill == lastKill and lastKill > 0
      and type(cd) == "number" and cd == cd and cd > 0 then
      local nowTs = getServerTimeNowSafe()
      if lastKill > nowTs + 60 and (lastKill - nowTs) <= (cd * 1.25) then
        statRem = math.max(1, (lastKill - nowTs) + readyBufferSec)
      else
        local elapsed = nowTs - lastKill
        local effTarget = cd + readyBufferSec
        if elapsed < effTarget then
          statRem = math.min(effTarget, math.max(1, effTarget - elapsed))
        end
      end
    end
    if guiRem and guiRem > 0 then
      -- "< 1m" parses as a coarse 30s estimate; prefer statRem when it gives a tighter sub-75s reading
      if guiRem == 30 and statRem and statRem > 0 and statRem <= 75 then
        return statRem, "gui+stats"
      end
      local guiPad = (readyBufferSec > 0) and math.min(readyBufferSec, 5) or 0
      return guiRem + guiPad, "gui"
    end
    if statRem and statRem > 0 then
      return statRem, "stats"
    end
    return nil, nil
  end

  Atlas.Features.GetBossCooldownRemaining = function(spawnerName, statsOverride)
    local rem = Atlas.Features.GetSpawnerCooldownRemaining(spawnerName, statsOverride, nil)
    return rem
  end

  Atlas.Features.DebugBossCooldown = function(spawnerName)
    local sp = resolveLiveBossSpawner(spawnerName)
    local spNameStr = "nil"
    if sp then
      local okN, nm = pcall(function() return sp.Name end)
      spNameStr = okN and tostring(nm) or "?"
    end
    local guiDiag = {}
    local guiRem = parseSpawnerTimerLabelSec(spawnerName, sp, guiDiag)
    local fullStats = readFullStatsTableSafe()
    local lastKill, matchedKey = readMonsterTimeSafe(spawnerName, fullStats, sp)
    local cd = resolveSpawnerEffectiveCooldown(spawnerName, sp)
    local srvNow = getServerTimeNowSafe()
    local mtKeys = {}
    if type(fullStats) == "table" and type(fullStats.MonsterTimes) == "table" then
      local n = 0
      for k in pairs(fullStats.MonsterTimes) do
        n = n + 1
        if n <= 6 then
          table.insert(mtKeys, tostring(k))
        end
      end
      if n > 6 then
        table.insert(mtKeys, "+" .. tostring(n - 6))
      end
    end
    local rawCmtCd = "nil"
    local rawCdr = "nil"
    local cmt = Atlas.GameModules and Atlas.GameModules.ClientMonsterTools
    if cmt and type(cmt.GetSpawnerCooldown) == "function" then
      local okC, vC = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, spawnerName)
      if not (okC and type(vC) == "number") then
        okC, vC = pcall(Atlas.ClientStatCache, cmt.GetSpawnerCooldown, cmt, spawnerName)
      end
      rawCmtCd = okC and tostring(vC) or "err"
    end
    if cmt and type(cmt.GetMonsterCooldownReduction) == "function" then
      local okR, vR = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction)
      if not (okR and type(vR) == "number") then
        okR, vR = pcall(Atlas.ClientStatCache, cmt.GetMonsterCooldownReduction, cmt)
      end
      rawCdr = okR and tostring(vR) or "err"
    end
    local ktVal = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.killtimes and Atlas.State.Trackers.killtimes[spawnerName] or nil
    local noAggroUntil = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mobNoAggroUntil and Atlas.State.Trackers.mobNoAggroUntil[spawnerName] or nil
    local noAggroRem = (type(noAggroUntil) == "number" and noAggroUntil > os.clock()) and math.floor(noAggroUntil - os.clock()) or 0
    local wsMobs = {}
    local mFolder = workspace and workspace:FindFirstChild("Monsters")
    if mFolder then
      local okMc, mCh = pcall(mFolder.GetChildren, mFolder)
      if okMc and type(mCh) == "table" then
        for i, m in ipairs(mCh) do
          if i <= 4 then
            local okMn, mn = pcall(function() return m.Name end)
            local okHm, hm = pcall(function()
              local h = m:FindFirstChild("Home")
              return h and h.Value and h.Value.Name or nil
            end)
            table.insert(wsMobs, tostring(okMn and mn or "?") .. (okHm and hm and ("@" .. tostring(hm)) or ""))
          elseif i == 5 then
            table.insert(wsMobs, "+" .. tostring(#mCh - 4))
            break
          end
        end
      end
    end
    return string.format(
      "%s sp=%s guiRem=%s gui=[%s] lk=%s(%s) kt=%s cd=%s(raw=%s,cdr=%s) noAggro=%ds wsMobs=[%s] srv=%d os=%d mtKeys=[%s]",
      tostring(spawnerName),
      spNameStr,
      tostring(guiRem),
      table.concat(guiDiag, ";"),
      tostring(lastKill),
      tostring(matchedKey),
      tostring(ktVal),
      tostring(cd),
      rawCmtCd,
      rawCdr,
      noAggroRem,
      table.concat(wsMobs, ","),
      math.floor(srvNow),
      math.floor(os.time()),
      table.concat(mtKeys, ",")
    )
  end
  Atlas.Features.DebugSpawnerCooldown = Atlas.Features.DebugBossCooldown

  Atlas.Features.GetSpawnerHuntDelay = function(spawnerName, statsOverride, opts)
    if type(spawnerName) ~= "string" or spawnerName == "" then
      return false, 60, "invalid"
    end
    local canon = getCanonicalBossKey(spawnerName)
    local nowClk = os.clock()
    if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.bossMissingUntil) == "table" then
      local bmu = Atlas.State.Trackers.bossMissingUntil
      local fromCd = Atlas.State.Trackers.bossMissingFromServerCd
      local missKey = (type(bmu[spawnerName]) == "number" and spawnerName) or (canon and type(bmu[canon]) == "number" and canon) or nil
      if missKey then
        local missUntil = bmu[missKey]
        if nowClk < missUntil then
          if type(fromCd) == "table" and fromCd[missKey] then
            local dynRem = Atlas.Features.GetSpawnerCooldownRemaining(spawnerName, statsOverride, nil)
            if type(dynRem) == "number" and dynRem > 0 then
              local newUntil = nowClk + dynRem
              if newUntil < missUntil then
                bmu[missKey] = newUntil
              end
              return false, math.max(1, math.min(missUntil, newUntil) - nowClk), "boss_cd"
            else
              bmu[missKey] = nil
              fromCd[missKey] = nil
            end
          else
            return false, math.max(1, missUntil - nowClk), "boss_missing"
          end
        else
          bmu[missKey] = nil
          if type(fromCd) == "table" then
            fromCd[missKey] = nil
          end
        end
      end
    end
    if not canon and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.mobNoAggroUntil) == "table" then
      local untilT = Atlas.State.Trackers.mobNoAggroUntil[spawnerName]
      if type(untilT) == "number" then
        if nowClk < untilT then
          return false, math.max(1, untilT - nowClk), "noaggro"
        else
          Atlas.State.Trackers.mobNoAggroUntil[spawnerName] = nil
        end
      end
    end
    local sp = resolveLiveBossSpawner(spawnerName)
    local effCd = resolveSpawnerEffectiveCooldown(spawnerName, sp)
    local readyBuf = (type(opts) == "table" and opts.readyBufferSec ~= nil) and (tonumber(opts.readyBufferSec) or 0) or getSpawnerHuntBuffer(spawnerName, effCd)
    if not canon and type(effCd) == "number" and effCd == effCd and effCd > 0 and readyBuf > 0 then
      readyBuf = math.max(readyBuf, math.ceil(effCd * 0.048))
    end
    local rem, remSrc = Atlas.Features.GetSpawnerCooldownRemaining(spawnerName, statsOverride, { readyBufferSec = readyBuf })
    if type(rem) == "number" and rem > 0 then
      return false, rem, remSrc or "cooldown"
    end
    if type(effCd) ~= "number" or effCd ~= effCd or effCd <= 0 then
      return false, 60, "no_cd_meta"
    end
    return true, 0, "ready"
  end

  Atlas.Features.IsSpawnerReadyForHunt = function(spawnerName, statsOverride, opts)
    local okReady = Atlas.Features.GetSpawnerHuntDelay(spawnerName, statsOverride, opts)
    return okReady == true
  end

  Atlas.Features.IsMonsterReady = function(p1)
    if type(p1) ~= "string" or p1 == "" then
      return
    end
    local canon = getCanonicalBossKey(p1)
    if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.bossMissingUntil) == "table" then
      local bmu = Atlas.State.Trackers.bossMissingUntil
      local fromCd = Atlas.State.Trackers.bossMissingFromServerCd
      local missKey = (type(bmu[p1]) == "number" and p1) or (canon and type(bmu[canon]) == "number" and canon) or nil
      if missKey then
        local missUntil = bmu[missKey]
        if os.clock() < missUntil then
          if type(fromCd) == "table" and fromCd[missKey] then
            local dynRem = Atlas.Features.GetBossCooldownRemaining(p1)
            if type(dynRem) == "number" and dynRem > 0 then
              local newUntil = os.clock() + dynRem
              if newUntil < missUntil then
                bmu[missKey] = newUntil
              end
              return
            else
              -- Mid-session CDR upgrade (e.g. Gifted Vicious Bee -15%) cleared server cooldown early
              bmu[missKey] = nil
              fromCd[missKey] = nil
            end
          else
            return
          end
        else
          bmu[missKey] = nil
          if type(fromCd) == "table" then
            fromCd[missKey] = nil
          end
        end
      end
    end
    if p1 ~= "CoconutCrab" and p1 ~= "StumpSnail" and canon ~= "CoconutCrab" and canon ~= "StumpSnail"
      and Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.mobNoAggroUntil) == "table" then
      local untilT = Atlas.State.Trackers.mobNoAggroUntil[p1]
      if type(untilT) == "number" then
        if os.clock() < untilT then
          return
        else
          Atlas.State.Trackers.mobNoAggroUntil[p1] = nil
        end
      end
    end
    local bossRem = Atlas.Features.GetBossCooldownRemaining(p1)
    if bossRem and bossRem > 0 then
      return
    end
    local sp = resolveLiveBossSpawner(p1)
    local v2 = resolveSpawnerEffectiveCooldown(p1, sp)
    if v2 then
      local v20 = readMonsterTimeSafe(p1, nil, sp)
      if type(v20) == "number" and v20 > 0 then
        local nowTs = getServerTimeNowSafe()
        if v20 > nowTs + 60 and (v20 - nowTs) <= (v2 * 1.25) then
          return
        end
        if v2 < nowTs - v20 then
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
    Get = function(tiles, matched, targetImg, targetCount, onlyVisible)
      local count = 0
      local firstMatch = nil
      for idx, tile in ipairs(tiles) do
        if not matched[idx] then
          local okCard, cardObj = pcall(function()
            return tile.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
          end)
          if okCard and cardObj then
            local okTc, tcObj = pcall(function()
              return cardObj.ObjContent.ObjImage:FindFirstChild("TextCount")
            end)
            local textCount = 1
            if okTc and tcObj then
              local parsed = tonumber((string.gsub(tcObj.Text, "x", "")))
              if parsed then
                textCount = parsed
              end
            end
            local okImg, imgStr = pcall(function()
              return cardObj.ObjContent.ObjImage.Image
            end)
            local imgId = (okImg and type(imgStr) == "string") and string.match(imgStr, "%d+") or nil
            if targetImg ~= "3690982763" and targetImg == imgId and targetCount == textCount then
              local visOk = not onlyVisible
              if onlyVisible then
                local okVis, vis = pcall(function() return cardObj.ObjBorder.Visible end)
                visOk = okVis and vis == true
              end
              if visOk then
                count = count + 1
                if firstMatch then
                  return count, firstMatch, { tile, idx }
                else
                  firstMatch = { tile, idx }
                end
              end
            end
          end
        end
      end
      return count, firstMatch, nil
    end,
    Do = function(p1, ctx, p3, p4, p5)
      local countLbl = p3 and p3.ChancesFrame and p3.ChancesFrame.CountLabel
      local slots = (type(p4) == "table") and p4 or {}
      if #slots == 0 or (countLbl and tostring(countLbl.Text) == "0") then
        return
      end

      local mmMgr = Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.Modules and Atlas.Modules.MemoryMatchManager
        and Atlas.Runtime.getUpvalue(Atlas.Modules.MemoryMatchManager, 2)
      local hasGrid = (type(mmMgr) == "table" and mmMgr.Grid ~= nil and type(Atlas.Modules and Atlas.Modules.MemoryMatch) == "function")
      local canUiClick = (not hasGrid) and (
        type(firesignal) == "function"
        or (Atlas.Runtime and (type(Atlas.Runtime.clickButton) == "function" or type(Atlas.Runtime.fireSignal) == "function"))
      )
      if not hasGrid and not canUiClick then
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
          Atlas.UI.Console.error("Active memory match game is nil")
        end
        return
      end

      if hasGrid then
        local waitStart = os.clock()
        while not ctx.cancelled and mmMgr.Grid and not mmMgr.Grid.InputActive and (os.clock() - waitStart < 4) do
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
          if mmMgr.Grid and type(mmMgr.Grid.GetTileAtIndex) == "function" then
            Atlas.ClientStatCache(Atlas.Modules.MemoryMatch, mmMgr, Atlas.ClientStatCache(mmMgr.Grid.GetTileAtIndex, mmMgr.Grid, idx))
          end
          while not ctx.cancelled and mmMgr.Grid and not mmMgr.Grid.InputActive and not mmMgr.Finished and (os.clock() - tStart < 2) do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
        else
          local btn = slotObj and (
            (type(slotObj.FindFirstChildWhichIsA) == "function" and slotObj:FindFirstChildWhichIsA("GuiButton", true))
            or (type(slotObj.FindFirstChild) == "function" and (slotObj:FindFirstChild("TextButton", true) or slotObj:FindFirstChild("ImageButton", true)))
          )
          if btn then
            if Atlas.Runtime and type(Atlas.Runtime.clickButton) == "function" then
              pcall(Atlas.Runtime.clickButton, btn, nil, 0.1)
            elseif Atlas.Runtime and type(Atlas.Runtime.fireSignal) == "function" then
              if btn.MouseButton1Click then pcall(Atlas.Runtime.fireSignal, btn.MouseButton1Click) end
              if btn.Activated then pcall(Atlas.Runtime.fireSignal, btn.Activated) end
            elseif type(firesignal) == "function" then
              if btn.MouseButton1Click then pcall(firesignal, btn.MouseButton1Click) end
              if btn.Activated then pcall(firesignal, btn.Activated) end
            end
          end
          local tStart = os.clock()
          while not ctx.cancelled and (os.clock() - tStart < 0.9) do
            local imgNow = readTile(slotObj)
            if imgNow and imgNow ~= "3690982763" then
              break
            end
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
      local hasMatchQuest = false
      if Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled then
        local qPrio = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.priority
        if type(qPrio) == "table" then
          for _, qi in ipairs(qPrio) do
            if type(qi) == "table" and qi.Type == "Match" then
              hasMatchQuest = true
              break
            end
          end
        end
        if not hasMatchQuest and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.specialNeeds and Atlas.State.Quests.specialNeeds.needMM then
          hasMatchQuest = true
        end
        if not hasMatchQuest and Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.needs and Atlas.State.QuestDirector.needs.needMM then
          hasMatchQuest = true
        end
      end
      local bl = (not hasMatchQuest and type(p1) == "table" and type(p1.blacklist) == "table") and p1.blacklist or {}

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

      local function finishMemoryMatch()
        if Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
          pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
        end
        if Atlas.State and Atlas.State.Quests then
          Atlas.State.Quests.lastcheck = 0
        end
      end

      local step = 0
      while not ctx.cancelled and step < 60 do
        if countLbl and tostring(countLbl.Text) == "0" then
          finishMemoryMatch()
          return
        end
        if #slots == 0 then
          finishMemoryMatch()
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

        -- Check if an unmatched tile is already face-up (mid-pair) before clicking a fresh pair
        local openIdx = nil
        for idx, slotObj in ipairs(slots) do
          if not matched[idx] then
            local _, _, tObj = readTile(slotObj)
            if isBorderVisible(tObj) then
              openIdx = idx
              break
            end
          end
        end
        if openIdx and pairA and pairB then
          if openIdx == pairB then
            pairA, pairB = pairB, pairA
          elseif openIdx ~= pairA then
            local openInfo = seenTiles[openIdx]
            local openMatch = nil
            if openInfo and openInfo.img then
              for idx, info in pairs(seenTiles) do
                if idx ~= openIdx and not matched[idx] and slots[idx] and info and info.img == openInfo.img and (info.count or 1) == (openInfo.count or 1) then
                  openMatch = idx
                  break
                end
              end
            end
            if openMatch then
              pairA, pairB = openIdx, openMatch
            else
              pairA, pairB = nil, nil
            end
          end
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
          local imgA, cntA, postTileA = readTile(slots[pairA])
          local imgB, cntB, postTileB = readTile(slots[pairB])
          local bothMatched = (imgA and imgA ~= "3690982763" and imgA == imgB and cntA == cntB)
            or (isBorderVisible(postTileA) and isBorderVisible(postTileB))
          if bothMatched then
            matched[pairA] = true
            matched[pairB] = true
            seenTiles[pairA] = nil
            seenTiles[pairB] = nil
          end
        else
          -- Deterministic 3-tier fallback: (1) unseen tile, (2) non-blacklisted seen tile, (3) any unmatched tile (never re-click openIdx).
          local pickIdx
          for idx = 1, #slots do
            if idx ~= openIdx and not matched[idx] and not seenTiles[idx] then
              pickIdx = idx
              break
            end
          end
          if not pickIdx then
            for idx = 1, #slots do
              if idx ~= openIdx and not matched[idx] and seenTiles[idx] and not bl[seenTiles[idx].img] then
                pickIdx = idx
                break
              end
            end
          end
          if not pickIdx then
            for idx = 1, #slots do
              if idx ~= openIdx and not matched[idx] then
                pickIdx = idx
                break
              end
            end
          end
          if not pickIdx then
            finishMemoryMatch()
            return
          end
          if clickTile(pickIdx, slots[pickIdx]) then
            return true
          end
          local accidentalMatch = false
          if openIdx ~= nil then
            task.wait(0.15)
            local imgO, cntO, postO = readTile(slots[openIdx])
            local imgP, cntP, postP = readTile(slots[pickIdx])
            if imgO and imgO ~= "3690982763" and imgO == imgP and cntO == cntP and isBorderVisible(postO) and isBorderVisible(postP) then
              matched[openIdx] = true
              matched[pickIdx] = true
              seenTiles[openIdx] = nil
              seenTiles[pickIdx] = nil
              accidentalMatch = true
            end
          end
          if not accidentalMatch and not hasGrid and openIdx ~= nil then
            -- Mobile / UI-click path: after completing a 2nd flip of a mismatched turn, wait for BSS flip-back animation (~1.2s)
            local flipWait = os.clock()
            while not ctx.cancelled and (os.clock() - flipWait < 1.3) do
              local _, _, tOpen = readTile(slots[openIdx])
              local _, _, tPick = readTile(slots[pickIdx])
              if not isBorderVisible(tOpen) and not isBorderVisible(tPick) then
                break
              end
              Atlas.Services.RunService.Heartbeat:Wait()
            end
          elseif not accidentalMatch then
            task.wait(0.15)
          end
        end
      end
      finishMemoryMatch()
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
    mobNoAggroUntil = {},
    mobNoAggroStreak = {},
    cococrab = {},
    kingbeetle = {},
    stumpsnail = {},
    tunnelbear = {},
    bossMissingUntil = {},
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
  Atlas.State.WorldObjects.sprout = {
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
    local function minNext(cur, dt)
      if not cur or dt < cur then
        return dt
      end
      return cur
    end
    local instTrackerKeys = {
      "mob", "cococrab", "kingbeetle", "stumpsnail", "tunnelbear",
      "aphid", "stickbug", "snowbear", "windymob", "commando",
      "vicious", "viciousgifted", "viciousIgnored", "viciousSpikes",
      "sprout", "puffshroom", "guiding",
    }
    local planeTrackerKeys = { "cloud", "fuzzbomb" }
    local dupedTrackerKeys = { "dupedtokens", "dupedsmiley", "dupedbear" }
    while Atlas.State and Atlas.State.Trackers do
      local trk = Atlas.State.Trackers
      local now = os.clock()
      local v39 = nil
      for k, v in pairs(trk.flame) do
        if type(v) ~= "table" or not v.End or v.End <= now then
          trk.flame[k] = nil
        elseif v.End - 1 <= now then
          v.Active = false
          v39 = minNext(v39, v.End - now)
        else
          v39 = minNext(v39, v.End - now - 1)
        end
      end
      for k2, v2 in pairs(trk.tokensmap) do
        local exp = type(v2) == "table" and v2[5] or 0
        if exp <= now then
          local v4 = type(v2) == "table" and v2[2] or nil
          local k3 = type(v2) == "table" and v2[3] or nil
          local v3 = type(v2) == "table" and v2[4] or nil
          local fTbl = type(v2) == "table" and trk.field and trk.field[v2[1]] or nil
          trk.tokensmap[k2] = nil
          if fTbl then
            if v4 and fTbl[v4] then
              fTbl[v4][k2] = nil
            end
            if k3 and fTbl[k3] then
              fTbl[k3][k2] = nil
            end
          end
          if v3 and trk[v3] then
            trk[v3][k2] = nil
          end
        else
          v39 = minNext(v39, exp - now)
        end
      end
      for k3, v3 in pairs(trk.precise) do
        if type(v3) ~= "table" or not v3.End or v3.End <= now then
          trk.precise[k3] = nil
          trk.precisegroup[k3] = nil
          trk.collected[k3] = nil
        else
          v39 = minNext(v39, v3.End - now)
        end
      end
      for _, tblName in ipairs({ "shower", "crabcoconut", "combococonut", "coconut", "puffshroomspore" }) do
        local tbl = trk[tblName]
        if tbl then
          for ek, ev in pairs(tbl) do
            if type(ev) ~= "table" or not ev.End or ev.End <= now then
              tbl[ek] = nil
            else
              v39 = minNext(v39, ev.End - now)
            end
          end
        end
      end
      if trk.cogsaw then
        for k8 in pairs(trk.cogsaw) do
          if type(k8) ~= "table" or type(k8.End) ~= "number" or k8.End <= now then
            trk.cogsaw[k8] = nil
          else
            v39 = minNext(v39, k8.End - now)
          end
        end
      end
      if trk.field then
        for _, v11 in pairs(trk.field) do
          if type(v11) == "table" and type(v11.petal) == "table" then
            for k11, v12 in pairs(v11.petal) do
              if type(v12) ~= "number" or v12 <= now then
                v11.petal[k11] = nil
              else
                v39 = minNext(v39, v12 - now)
              end
            end
          end
        end
      end
      if trk.leaves then
        for lk, lv in pairs(trk.leaves) do
          local leafTtl = (type(lv) == "table" and lv.Kind == "Sparkles") and 60 or 15
          local deadPart = (type(lv) == "table" and lv.Particle and (not lv.Particle.Parent or lv.Particle.Enabled == false))
          if not lk or not lk.Parent or deadPart or (type(lv) == "table" and lv.AddedAt and (now - lv.AddedAt) > leafTtl) then
            trk.leaves[lk] = nil
          end
        end
      end
      if trk.antfire then
        for ak, av in pairs(trk.antfire) do
          if not ak or not ak.Parent or (type(av) == "number" and (now - av) > 30) then
            trk.antfire[ak] = nil
          end
        end
      end
      if trk.balloon then
        for bk, bv in pairs(trk.balloon) do
          if not bk or not bk.Parent or type(bv) ~= "table" or not bv.Body or not bv.Body.Parent then
            trk.balloon[bk] = nil
          end
        end
      end
      if trk.mark then
        for mk, mv in pairs(trk.mark) do
          if type(mv) ~= "table" or (mv.Model and not mv.Model.Parent) or (mv.AddedAt and (now - mv.AddedAt) > 60) then
            trk.mark[mk] = nil
            if trk.precisemark then
              trk.precisemark[mk] = nil
            end
          end
        end
      end
      if trk.bubble then
        for bk, bv in pairs(trk.bubble) do
          if type(bv) ~= "table" or (bv.AddedAt and (now - bv.AddedAt) > 10) then
            trk.bubble[bk] = nil
          end
        end
      end
      if trk.bloom then
        for bk, bv in pairs(trk.bloom) do
          if type(bv) ~= "table" or (bv.AddedAt and (now - bv.AddedAt) > 180) then
            trk.bloom[bk] = nil
          end
        end
      end
      for _, dName in ipairs(dupedTrackerKeys) do
        local dTbl = trk[dName]
        if dTbl then
          for dk, dv in pairs(dTbl) do
            if type(dv) ~= "table" or (dv.Start and (now - dv.Start) > 60) then
              dTbl[dk] = nil
            end
          end
        end
      end
      for _, pName in ipairs(planeTrackerKeys) do
        local pTbl = trk[pName]
        if pTbl then
          for pk, pv in pairs(pTbl) do
            if not pk or not pk.Parent or type(pv) ~= "table" or not pv.Plane or not pv.Plane.Parent then
              pTbl[pk] = nil
            end
          end
        end
      end
      for _, iName in ipairs(instTrackerKeys) do
        local iTbl = trk[iName]
        if iTbl then
          for ik in pairs(iTbl) do
            if not ik or not ik.Parent then
              iTbl[ik] = nil
            end
          end
        end
      end
      if trk.viciousBackoff then
        local expiredLiveThorn = false
        for bk, untilT in pairs(trk.viciousBackoff) do
          if not bk or not bk.Parent or type(untilT) ~= "number" or untilT <= now then
            if bk and bk.Parent and type(untilT) == "number" and untilT <= now then
              expiredLiveThorn = true
            end
            trk.viciousBackoff[bk] = nil
          end
        end
        if expiredLiveThorn and Atlas.Features and Atlas.Features.ViciousUtils and type(Atlas.Features.ViciousUtils.SyncTask) == "function" then
          pcall(Atlas.Features.ViciousUtils.SyncTask, true)
        end
      end
      if type(trk.mobNoAggroUntil) == "table" then
        for spk, untilT in pairs(trk.mobNoAggroUntil) do
          if type(untilT) ~= "number" or untilT <= now then
            trk.mobNoAggroUntil[spk] = nil
          end
        end
      end
      if type(trk.mobNoAggroStreak) == "table" then
        for spk, entry in pairs(trk.mobNoAggroStreak) do
          if type(entry) ~= "table" or type(entry.at) ~= "number" or (now - entry.at) > 900 then
            trk.mobNoAggroStreak[spk] = nil
          end
        end
      end
      if trk.mondo and not trk.mondo.Parent then
        trk.mondo = nil
        if Atlas.TaskManager and Atlas.TaskManager.tasks then
          Atlas.TaskManager.tasks.avoidmondo = nil
        end
      end
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        if Atlas.TaskManager.tasks.avoidsnail and trk.stumpsnail and not next(trk.stumpsnail) then
          Atlas.TaskManager.tasks.avoidsnail = nil
        end
        if Atlas.TaskManager.tasks.avoidvicious and trk.vicious and trk.viciousgifted and not next(trk.vicious) and not next(trk.viciousgifted) then
          Atlas.TaskManager.tasks.avoidvicious = nil
        end
        if Atlas.TaskManager.tasks.avoidaphid and trk.aphid and not next(trk.aphid) then
          Atlas.TaskManager.tasks.avoidaphid = nil
        end
      end
      local xf = Atlas.TaskManager and Atlas.TaskManager.tasks and Atlas.TaskManager.tasks.xflame
      if xf then
        if xf <= now then
          Atlas.TaskManager.tasks.xflame = nil
        else
          v39 = minNext(v39, xf - now)
        end
      end
      if trk.rbcmap then
        local rawEnts = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
        for rId, rBucket in pairs(trk.rbcmap) do
          local bTbl = rBucket and trk[rBucket]
          local ent = bTbl and bTbl[rId]
          local dead = (ent == nil) or (type(ent) == "table" and ent.Alive == false) or (type(rawEnts) == "table" and next(rawEnts) ~= nil and rawEnts[rId] ~= ent)
          if dead then
            if bTbl then bTbl[rId] = nil end
            trk.rbcmap[rId] = nil
          end
        end
      end
      if v39 then
        task.wait(math.clamp(v39, 0.05, 1))
      else
        task.wait(1)
      end
    end
    return
  end
  Atlas.ThreadManager:Add("items", v143)
  local function computeFieldBound(fieldName, zone)
    local sz = zone.Size
    local hx = sz.X * 0.5 + 5
    local hz = sz.Z * 0.5 + 5
    if fieldName == "Clover Field" then
      hx = hx - 5
    elseif fieldName == "Blue Flower Field" then
      hz = hz - 5
    elseif fieldName == "Stump Field" then
      hx = hx - 10
      hz = hz - 10
    elseif fieldName == "Pepper Patch" then
      hz = hz + 10
    end
    local pos = zone.Position
    return {
      name = fieldName,
      min = Vector3.new(pos.X - hx, pos.Y - (sz.Y * 0.5 + 8), pos.Z - hz),
      max = Vector3.new(pos.X + hx, pos.Y + (sz.Y * 0.5 + 100), pos.Z + hz),
    }
  end

  local function refreshFieldDropdowns()
    if not (Atlas.UI and Atlas.UI.Elements and type(Atlas.UI.Elements.fields) == "table" and Atlas.UI.Controls) then
      return
    end
    if not (Atlas.UI.Controls.RemoveAllDropdownItems and Atlas.UI.Controls.AddDropdownItem) then
      return
    end
    local sorted = {}
    for k in pairs(Atlas.State.FieldTokens) do
      table.insert(sorted, k)
    end
    table.sort(sorted)
    for _, entry in ipairs(Atlas.UI.Elements.fields) do
      local dd, sec, fColor = entry[1], entry[2], entry[3]
      if dd then
        local srcList = sorted
        if fColor == "blue" and type(Atlas.State.Trackers.bluefields) == "table" then
          srcList = Atlas.State.Trackers.bluefields
        elseif fColor == "red" and type(Atlas.State.Trackers.redfields) == "table" then
          srcList = Atlas.State.Trackers.redfields
        elseif fColor == "white" and type(Atlas.State.Trackers.whitefields) == "table" then
          srcList = Atlas.State.Trackers.whitefields
        end
        pcall(Atlas.ClientStatCache, Atlas.UI.Controls.RemoveAllDropdownItems, dd)
        if dd.Options and dd.Options.Start then
          pcall(Atlas.ClientStatCache, Atlas.UI.Controls.AddDropdownItem, dd, sec, dd.Options.Start)
        end
        for _, fname in ipairs(srcList) do
          pcall(Atlas.ClientStatCache, Atlas.UI.Controls.AddDropdownItem, dd, sec, fname)
        end
        if dd.Value1 and dd.Value2 ~= nil and Atlas.UI.Controls.SetDropdown then
          pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, dd, dd.Value1[dd.Value2], true)
        end
      end
    end
  end

  Atlas.Features.RefreshFieldData = function()
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    if not fz then
      return
    end
    local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
    local v33 = Atlas.Config.autoquest
    local v34 = Atlas.Config.rbc
    local v35, v37, v38 = {}, {}, {}

    local function registerFieldColor(fname, tierBees, skipColor)
      Atlas.State.FieldTokens[fname] = true
      if skipColor then
        return
      end
      local z = fz:FindFirstChild(fname)
      local cg = z and z:FindFirstChild("ColorGroup")
      local val = cg and cg.Value
      if val == "Blue" then
        v35[fname] = tierBees
      elseif val == "Red" then
        v37[fname] = tierBees
      else
        v38[fname] = tierBees
      end
    end

    local tierList = {
      { 0,  { "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" } },
      { 5,  { "Bamboo Field", "Spider Field", "Strawberry Field" } },
      { 10, { "Pineapple Patch", "Stump Field" } },
      { 15, { "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" } },
      { 25, { "Mountain Top Field" } },
      { 35, { "Coconut Field", "Pepper Patch" } },
    }
    local skipColorSet = { ["Clover Field"] = true, ["Cactus Field"] = true, ["Mountain Top Field"] = true }
    for _, tier in ipairs(tierList) do
      if tier[1] <= beeCount then
        for _, fname in ipairs(tier[2]) do
          registerFieldColor(fname, tier[1], skipColorSet[fname] == true)
        end
      end
    end

    local trk = Atlas.State.Trackers
    Atlas.Data.FieldBounds = {}
    local existingFieldMap = (type(trk.field) == "table") and trk.field or {}
    local newFieldMap = {}
    local function ensureFieldBucket(fname)
      local b = existingFieldMap[fname]
      if type(b) == "table" then
        b.token = b.token or {}
        b.bufftoken = b.bufftoken or {}
        b.priotoken = b.priotoken or {}
        b.priotokenloot = b.priotokenloot or {}
        b.treattoken = b.treattoken or {}
        b.tokenlink = b.tokenlink or {}
        b.petal = b.petal or {}
        return b
      end
      return {
        token = {},
        bufftoken = {},
        priotoken = {},
        priotokenloot = {},
        treattoken = {},
        tokenlink = {},
        petal = {},
      }
    end
    newFieldMap.none = ensureFieldBucket("none")
    for k in pairs(Atlas.State.FieldTokens) do
      local zone = fz:FindFirstChild(k)
      if zone and zone.Size and zone.Position then
        table.insert(Atlas.Data.FieldBounds, computeFieldBound(k, zone))
        newFieldMap[k] = ensureFieldBucket(k)
      end
    end
    trk.field = newFieldMap

    local colorMaps = { blue = v35, red = v37, white = v38 }
    for _, colorName in ipairs({ "blue", "red", "white" }) do
      local cmap = colorMaps[colorName]
      trk[colorName .. "fieldsmap"] = cmap
      local list = {}
      for fname, reqBees in pairs(cmap) do
        table.insert(list, { name = fname, bees = reqBees })
      end
      table.sort(list, function(a, b)
        return a.bees > b.bees
      end)
      local asc = {}
      for idx = #list, 1, -1 do
        table.insert(asc, list[idx].name)
      end
      trk[colorName .. "fields"] = asc
      local topName = list[1] and list[1].name
      if colorName == "blue" and topName == "Stump Field" then
        for _, cand in ipairs(list) do
          if cand.name ~= "Stump Field" then
            topName = cand.name
            break
          end
        end
      end
      if topName then
        local qKey = "best" .. colorName .. "field"
        if v33 and (not v33[qKey] or not Atlas.State.FieldTokens[v33[qKey]] or (colorName == "blue" and v33[qKey] == "Stump Field" and topName ~= "Stump Field")) then
          v33[qKey] = topName
        end
        if v34 and (not v34[qKey] or not Atlas.State.FieldTokens[v34[qKey]] or (colorName == "blue" and v34[qKey] == "Stump Field" and topName ~= "Stump Field")) then
          v34[qKey] = topName
        end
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
      local grewBees = count > (Atlas.Player.BeeCount or 0)
      if grewBees or boundsEmpty then
        Atlas.Player.BeeCount = count
        Atlas.Features.RefreshFieldData()
        if refreshDropdowns ~= false then
          refreshFieldDropdowns()
        end
        if grewBees then
          if Atlas.Movement and type(Atlas.Movement.ClearCannonLocks) == "function" then
            pcall(Atlas.Movement.ClearCannonLocks)
          end
          if Atlas.Modules and type(Atlas.Modules.GateManager) == "function" then
            pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
          end
          local helpers = Atlas.Features and Atlas.Features.ProgHelpers
          if helpers and type(helpers.refreshGates) == "function" then
            pcall(helpers.refreshGates, stats)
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
        if type(Atlas.Data.FieldBounds) ~= "table" then
          Atlas.Data.FieldBounds = {}
        end
        if not hasFieldBound(fieldName) then
          table.insert(Atlas.Data.FieldBounds, computeFieldBound(fieldName, zone))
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
    local _beaconGen = 0
    local function escPat(s)
      return string.gsub(tostring(s or ""), "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    end
    local onAlertPost = (function(_c1_2)
      return function(p1)
        if type(p1) ~= "string" or not (Atlas.State and Atlas.Config) then
          return
        end
        local i, item
        if p1 ~= "The Gummy Bee wants Gumdrops" then
          if string.find(p1, "+1", 1, true) and string.find(p1, "Sticker", 1, true) then
            if Atlas.State.Gates and not Atlas.State.Gates.disconnect and Atlas.Config.webhook and Atlas.Config.webhook.enabled and Atlas.Config.webhook.stickers and Atlas.Config.webhook.url ~= "" and Atlas.Webhooks and Atlas.Webhooks.Send then
              Atlas.Webhooks.Send("Collected Sticker", string.gsub(p1, "%(Sent To Sticker Inbox%)", "") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
            end
            if Atlas.Config.toys and Atlas.Config.toys.discard and Atlas.Config.toys.stickers2 then
              _c1_2(true)
            end
            return
          elseif Atlas.Config.toys and Atlas.Config.toys.printer and string.find(p1, "...and got a", 1, true) then
            local lp = Atlas.Player and Atlas.Player.LocalPlayer
            local pg = lp and lp:FindFirstChild("PlayerGui")
            local sg = pg and pg:FindFirstChild("ScreenGui")
            item = sg and sg:FindFirstChild("Menus")
            local ch = item and item:FindFirstChild("Children")
            local eggs = ch and ch:FindFirstChild("Eggs")
            i = eggs and eggs:FindFirstChild("Content")
            if not i then
              return
            end
            task.wait(1)
            local cTabs = item and item:FindFirstChild("ChildTabs")
            local eggsTab = cTabs and cTabs:FindFirstChild("Eggs Tab")
            if i.Parent and i:FindFirstChild("EggRows") and eggsTab then
              if Atlas.Runtime and Atlas.Runtime.clickButton then
                Atlas.Runtime.clickButton(eggsTab)
              elseif Atlas.Runtime and Atlas.Runtime.fireSignal then
                Atlas.ClientStatCache(Atlas.Runtime.fireSignal, eggsTab.MouseButton1Click)
              end
            end
            return
          else
            if Atlas.Config.beesmas and Atlas.Config.beesmas.gummybeacon and string.find(p1, "Sights set on", 1, true) then
              i = string.gsub(string.sub(p1, 32), "!\"", "")
              if Atlas.State.FieldTokens and Atlas.State.FieldTokens[i] and Atlas.State.Trackers and Atlas.TaskManager then
                _beaconGen = _beaconGen + 1
                local myGen = _beaconGen
                Atlas.State.Trackers.gummybeacon = i
                Atlas.TaskManager:Cancel("gummybeacon", true, Atlas.TaskManager.task1, "cancelled", true)
                task.wait(62)
                if _beaconGen == myGen and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.gummybeacon == i then
                  Atlas.State.Trackers.gummybeacon = nil
                  if Atlas.TaskManager and Atlas.TaskManager.tasks then
                    Atlas.TaskManager.tasks.gummybeacon = nil
                  end
                end
              end
            end
            return
          end
        else
          if Atlas.State.Trackers then
            Atlas.State.Trackers.gummybee = os.clock()
          end
          return
        end
      end
    end)(_R[111])
    local alertHooked = false
    local alertTarget = Atlas.Events and Atlas.Events.ReceiveAlert and getConnFn(Atlas.Events.ReceiveAlert.OnClientEvent) or nil
    if alertTarget and _RT.hasHookFunction() and not isfunctionhooked(alertTarget) then
      local origAlert = nil
      local wrapAlert = function(p1, p2, p3, p4)
        if type(p1) == "string" and Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.anonymous and Atlas.Player and Atlas.Player.LocalPlayer then
          local lp = Atlas.Player.LocalPlayer
          local lpName = escPat(lp.Name)
          local lpDisp = escPat(lp.DisplayName)
          p1 = string.gsub(string.gsub(string.gsub(string.gsub(p1, lpName .. "'s", "Your"), lpDisp .. "'s", "Your"), lpName, "You"), lpDisp, "You")
          if Atlas.Services and Atlas.Services.Players then
            for _, item in ipairs(Atlas.Services.Players:GetPlayers()) do
              if item ~= lp then
                p1 = string.gsub(string.gsub(p1, escPat(item.Name), "Someone"), escPat(item.DisplayName), "Someone")
              end
            end
          end
        end
        if origAlert then
          origAlert(p1, p2, p3, p4)
        end
        task.spawn(onAlertPost, p1)
      end
      local okH, oldH = pcall(hookfunction, alertTarget, newcclosure(wrapAlert))
      if okH and type(oldH) == "function" then
        origAlert = oldH
        Atlas.State.Session[alertTarget] = oldH
        alertHooked = true
      end
    end
    if not alertHooked and Atlas.Events and Atlas.Events.ReceiveAlert and Atlas.Events.ReceiveAlert.OnClientEvent then
      Atlas.ConnectionManager:Add("receivealert_fb", Atlas.Events.ReceiveAlert.OnClientEvent:Connect(function(p1)
        task.spawn(onAlertPost, p1)
      end))
    end
  end
  do
    local _corruptGen = 0
    Atlas.ConnectionManager.alerts = function(p1)
      if p1 then
        if Atlas.ConnectionManager:Get("alert") then
          return
        end
        local lp = Atlas.Player and Atlas.Player.LocalPlayer
        local pg = lp and lp:FindFirstChild("PlayerGui")
        local sg = pg and pg:FindFirstChild("ScreenGui")
        local alertsObj = sg and sg:FindFirstChild("Alerts")
        if not alertsObj then
          return
        end
        local function onAlertChild(child)
          Atlas.Services.RunService.Heartbeat:Wait()
          if not child or not child.Parent or not (Atlas.State and Atlas.State.FieldTokens) then
            return
          end
          local okT, text = pcall(function() return child.Text end)
          if not okT or type(text) ~= "string" then
            return
          end
          if string.find(text, "Science Bear", 1, true) and (
            string.find(text, "I've managed to corrupt", 1, true)
            or string.find(text, "It seems I was able to corrupt", 1, true)
            or string.find(text, "Ah ha! My device is glitching out", 1, true)
          ) then
            local foundField = nil
            for k in pairs(Atlas.State.FieldTokens) do
              if string.find(text, k, 1, true) then
                foundField = k
                break
              end
            end
            if foundField and Atlas.State.Trackers then
              _corruptGen = _corruptGen + 1
              local myGen = _corruptGen
              Atlas.State.Trackers.corruptedfield = foundField
              task.wait(240)
              if _corruptGen == myGen and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.corruptedfield == foundField then
                Atlas.State.Trackers.corruptedfield = nil
              end
            end
          end
        end
        Atlas.ConnectionManager:Add("alert", alertsObj.ChildAdded:Connect(onAlertChild))
        return
      end
      Atlas.ConnectionManager:Cancel("alert")
      return
    end
  end
  do
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    v6 = sg and sg:FindFirstChild("RewardsPopUp") or nil
    ensureRewardsVisWatcher(v6)
  end
  do
    local function resolveFreshPopup()
      if v6 then
        local okP, par = pcall(function() return v6.Parent end)
        if okP and par ~= nil then
          return v6
        end
      end
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      v6 = sg and sg:FindFirstChild("RewardsPopUp") or nil
      ensureRewardsVisWatcher(v6)
      return v6
    end
    v11 = function(payload)
      local popupRef = resolveFreshPopup()
      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        return Atlas.Features.AmuletUtils.ResolvePopupChoice(false, payload, popupRef)
      end
      local noBtn = popupRef and (popupRef:FindFirstChild("NoButton") or popupRef:FindFirstChild("NoButton", true))
      if noBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
        return Atlas.Runtime.clickButton(noBtn, popupRef, 0.25)
      end
      return noBtn and Atlas.Runtime.fireSignal(noBtn.MouseButton1Click)
    end
    v12 = function(payload)
      local popupRef = resolveFreshPopup()
      if Atlas.Features.AmuletUtils and type(Atlas.Features.AmuletUtils.ResolvePopupChoice) == "function" then
        return Atlas.Features.AmuletUtils.ResolvePopupChoice(true, payload, popupRef)
      end
      local yesBtn = popupRef and (popupRef:FindFirstChild("YesButton") or popupRef:FindFirstChild("YesButton", true))
      if yesBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
        return Atlas.Runtime.clickButton(yesBtn, popupRef, 0.25)
      end
      return yesBtn and Atlas.Runtime.fireSignal(yesBtn.MouseButton1Click)
    end
  end
  v13 = (function(_c1_1, _c1_2, _c1_3)
    return function(p1)
      local i, item, v4, v5, v10, v11, v12, v13
      local amEntry = extractAmuletEntry(p1)
      if type(amEntry) ~= "table" or type(amEntry.Type) ~= "string" or not (Atlas.State and Atlas.Config) then
        return
      end
      local normPayload = (type(p1) == "table" and p1[1] == amEntry) and p1 or { amEntry }
      if Atlas.State.Trackers then
        local existingOff = Atlas.State.Trackers.lastOfferedReward
        if not (type(existingOff) == "table" and existingOff.data == normPayload and existingOff._consumed ~= true) then
          Atlas.State.Trackers.lastOfferedReward = {
            data = normPayload,
            type = amEntry.Type,
            time = os.clock(),
            _consumed = false,
          }
        end
      end
      if Atlas.State.IsRunning and ((Atlas.Config.autofarm and Atlas.Config.autofarm.enabled) or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled)) then
        v13 = amEntry.Type
        local isMoonOrStar = (v13 == "Moon Amulet" or string.find(v13, "Star Amulet", 1, true) ~= nil)
        if isMoonOrStar then
          -- AutoProg actively owns this roll inside activateAmuletGenerator/resolvePopup: avoid double-handling race
          if Atlas.State._autoProgRollingAmulet == true then
            return
          end
          local amCfg = Atlas.Config.amulet or {}
          local isManualRoller = (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "amulet")
            or (v13 == "Moon Amulet" and amCfg.moonenabled == true)
            or (string.find(v13, "Star Amulet", 1, true) ~= nil and amCfg.starenabled == true)
          if isManualRoller then
            if v13 == "Moon Amulet" then
              v12 = amCfg.moon
            else
              v12 = amCfg.star
            end
            v10 = Atlas.ClientStatCache(_c1_1.ShouldReplace, v12, v13, normPayload)
            local toysUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys
            local toggleCtrl = toysUI and ((v13 == "Moon Amulet") and toysUI.moonamulet or toysUI.staramulet) or nil
            if v10 == "disable" then
              if toggleCtrl and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                Atlas.UI.Controls.ToggleSwitch(toggleCtrl, false)
              end
            elseif v10 == true then
              if Atlas.UI and Atlas.UI.Notify then
                pcall(Atlas.UI.Notify, "Auto " .. tostring(v13), "Matching amulet found — stopped rolling so you can accept it.")
              end
              if toggleCtrl and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                Atlas.UI.Controls.ToggleSwitch(toggleCtrl, false)
              end
            else
              if _c1_2 then
                pcall(_c1_2, normPayload)
              end
              if Atlas.State.Trackers then
                Atlas.State.Trackers[v13] = os.clock()
              end
            end
            return
          elseif Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Config.autoprog.auto_amulets then
            -- Stray Moon/Star Amulet offer while AutoProg is active (e.g. laggy offer after timeout or manual generator tap)
            local okSt, st = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
            local ams = (okSt and type(st) == "table" and type(st.Amulets) == "table") and st.Amulets or {}
            local want = false
            local prof = Atlas.Data and Atlas.Data.AutoProgProfiles
            local descTxt = ""
            if Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
              local okD, d = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, amEntry)
              if okD and type(d) == "string" then
                descTxt = cleanModLine(d)
              end
            end
            if #descTxt == 0 and type(amEntry.Mods) == "table" and Atlas.Modules and Atlas.Modules.StatModifiers and type(Atlas.Modules.StatModifiers.Description) == "function" then
              local parts = {}
              for _, m in ipairs(amEntry.Mods) do
                local okM, md = pcall(Atlas.ClientStatCache, Atlas.Modules.StatModifiers.Description, m)
                if okM and type(md) == "string" and #md > 0 then table.insert(parts, cleanModLine(md)) end
              end
              descTxt = table.concat(parts, "\n")
            end
            if v13 == "Moon Amulet" then
              if ams.Moon == nil then
                want = true
              else
                local curCap = 0
                if Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
                  local okC, cDesc = pcall(Atlas.ClientStatCache, Atlas.Modules.Amulets, ams.Moon)
                  if okC and type(cDesc) == "string" then
                    local cleanCur = string.gsub(cleanModLine(cDesc), ",", "")
                    local nCur = tonumber(string.match(cleanCur, "%+(%d+)%s+Capacity"))
                    if nCur then curCap = math.max(curCap, nCur) end
                  end
                end
                if type(ams.Moon) == "table" and type(ams.Moon.Mods) == "table" then
                  for _, m in pairs(ams.Moon.Mods) do
                    if type(m) == "table" and (m.Type == "Capacity" or (type(m.Desc) == "string" and string.find(m.Desc, "Capacity", 1, true))) then
                      curCap = math.max(curCap, tonumber(m.Value) or tonumber(m.Amount) or 0)
                    end
                  end
                end
                local offerCap = tonumber(string.match(string.gsub(descTxt, ",", ""), "%+(%d+)%s+Capacity"))
                if not offerCap and type(amEntry.Mods) == "table" then
                  for _, m in pairs(amEntry.Mods) do
                    if type(m) == "table" and (m.Type == "Capacity" or (type(m.Desc) == "string" and string.find(m.Desc, "Capacity", 1, true))) then
                      offerCap = math.max(offerCap or 0, tonumber(m.Value) or tonumber(m.Amount) or 0)
                    end
                  end
                end
                if curCap == 0 then
                  want = true
                elseif curCap < 250000 then
                  want = (offerCap ~= nil and offerCap > curCap)
                else
                  local isGood = (prof and type(prof.IsGoodMoonDesc) == "function" and prof.IsGoodMoonDesc(descTxt))
                    or (string.find(descTxt, "Bond From Treats", 1, true) ~= nil
                      or string.find(descTxt, "Honey Per Pollen", 1, true) ~= nil
                      or string.find(descTxt, "Instant Conversion", 1, true) ~= nil)
                  want = (offerCap ~= nil and offerCap >= 250000 and isGood == true)
                end
              end
            else
              local rank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
              local offTier = string.match(v13, "^(%w+)%s+Star Amulet")
              local curStar = ams.Star
              local curTier = type(curStar) == "table" and type(curStar.Type) == "string" and string.match(curStar.Type, "^(%w+)%s+Star Amulet") or nil
              if curStar == nil then
                want = true
              elseif offTier and offTier ~= "Supreme" and (rank[offTier] or 0) > (rank[curTier] or 0) then
                want = true
              elseif offTier == "Supreme" then
                local hiveCol = (Atlas.Config.autoprog and Atlas.Config.autoprog.hive_color) or "Blue"
                local targetP = (hiveCol == "Red") and "Scorching Star" or "Pop Star"
                want = (string.find(descTxt, targetP, 1, true) ~= nil)
              end
            end
            pcall(want and (_c1_3 or _c1_2) or _c1_2, normPayload)
            return
          end
          return
        else
          local combatUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.combat
          local rbcUI = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.rbc
          v11 = {
            { "ant", "Ant Amulet", combatUI and combatUI.antamulet or nil },
            { "cog", "Cog Amulet", rbcUI and rbcUI.amulet or nil },
            { "kb", "King Beetle Amulet", combatUI and combatUI.kbamulet or nil },
            { "snail", "Shell Amulet", combatUI and combatUI.snailamulet or nil },
            { "stickbug", "Stick Bug Amulet", nil },
          }
          for i, item in ipairs(v11) do
            if string.find(v13, item[2], 1, true) then
              v12 = Atlas.Config.amulet and Atlas.Config.amulet[item[1] .. "2"]
              local useAutoProgBoss = Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Config.autoprog.auto_amulets
                and (item[1] ~= "cog" or not (Atlas.Config.amulet and Atlas.Config.amulet.cog))
              if useAutoProgBoss then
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
                elseif item[1] == "cog" then
                  want = tierUpgrade(ams.Cog, "^(%w+)%s+Cog Amulet")
                end
                pcall(want and (_c1_3 or _c1_2) or _c1_2, normPayload)
                return
              elseif Atlas.Config.amulet and Atlas.Config.amulet[item[1]] then
                if Atlas.Config.amulet[item[1] .. "old"] then
                  pcall(_c1_2, normPayload)
                  return
                elseif type(v12) == "table" and v12.P1 and (item[1] == "kb" or v12.Type) then
                  if item[1] ~= "kb" and type(v12.Type) == "string" and v12.Type ~= "" then
                    local tierRank = { Bronze = 1, Silver = 2, Gold = 3, Diamond = 4, Supreme = 5 }
                    local expectedTier = string.match(v12.Type, "^(%w+)") or v12.Type
                    local offeredTier = string.match(tostring(v13), "^(%w+)") or tostring(v13)
                    local expRank = tierRank[expectedTier]
                    local offRank = tierRank[offeredTier]
                    if expRank and offRank then
                      local amKeyMap = { ant = "Ant", cog = "Cog", snail = "Shell", stickbug = "StickBug" }
                      local curRank = 0
                      local okAm, amsNow = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Amulets")
                      local curAm = (okAm and type(amsNow) == "table" and amKeyMap[item[1]]) and amsNow[amKeyMap[item[1]]] or nil
                      if type(curAm) == "table" and type(curAm.Type) == "string" then
                        local curTier = string.match(curAm.Type, "^(%w+)") or curAm.Type
                        curRank = tierRank[curTier] or 0
                      end
                      if curRank > 0 and offRank < curRank then
                        pcall(_c1_2, normPayload)
                        return
                      elseif offRank < expRank then
                        pcall(_c1_2, normPayload)
                        return
                      elseif offRank > expRank and offRank > curRank then
                        -- Strictly higher tier than both configured target and currently equipped amulet
                        pcall(_c1_3 or _c1_2, normPayload)
                        return
                      elseif offRank > expRank and offRank == curRank then
                        -- Offered tier equals equipped higher-tier amulet while config targets lower tier: reject
                        pcall(_c1_2, normPayload)
                        return
                      end
                    else
                      local expectedType = string.find(v12.Type, item[2], 1, true) and v12.Type or (v12.Type .. " " .. item[2])
                      if v13 ~= expectedType then
                        pcall(_c1_2, normPayload)
                        return
                      end
                    end
                  end
                  v10 = Atlas.ClientStatCache(_c1_1.ShouldReplace, v12, v13, normPayload)
                  if v10 ~= "disable" then
                    pcall((v10 and (_c1_3 or _c1_2)) or _c1_2, normPayload)
                  else
                    pcall(_c1_2, normPayload)
                    if item[3] and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                      Atlas.UI.Controls.ToggleSwitch(item[3], false)
                    end
                  end
                  return
                else
                  pcall(_c1_2, normPayload)
                  if item[3] and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                    Atlas.UI.Controls.ToggleSwitch(item[3], false)
                  end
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
    local rewardHandler = v13
    -- Always connect directly on ServerOfferReward.OnClientEvent (PC + Mobile):
    -- avoids hookfunction blocking/yielding inside BSS's own handler and records lastOfferedReward synchronously.
    if Atlas.Events and Atlas.Events.ServerOfferReward and Atlas.Events.ServerOfferReward.OnClientEvent then
      Atlas.ConnectionManager:Add("offerreward_fb", Atlas.Events.ServerOfferReward.OnClientEvent:Connect(function(E)
        local amEntry = extractAmuletEntry(E)
        if amEntry and type(amEntry.Type) == "string" then
          _popupCloseGen = _popupCloseGen + 1
          local normPayload = (type(E) == "table" and E[1] == amEntry) and E or { amEntry }
          if Atlas.State and Atlas.State.Trackers then
            Atlas.State.Trackers.lastOfferedReward = {
              data = normPayload,
              type = amEntry.Type,
              time = os.clock(),
              _consumed = false,
            }
          end
          task.spawn(rewardHandler, normPayload)
        end
      end))
    end
  end
  v6 = function(D)
    local B, Q = D
    if not B or not B.Parent then
      return
    end
    local D = B:WaitForChild("PlayerName", 2)
    if D then
      Q = D
      if not (Atlas.Player and Atlas.Player.LocalPlayer) or Q.Value ~= Atlas.Player.LocalPlayer.Name then
        return
      else
        D = B:WaitForChild("BalloonBody", 2)
        if D and B.Parent and D.Parent and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.balloon then
          local rootPart = B:FindFirstChild("BalloonRoot")
          local bField = (D.Position and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(D.Position) or nil
          if not bField and rootPart and rootPart.Position and Atlas.Movement and Atlas.Movement.RawHelper then
            bField = Atlas.Movement.RawHelper(rootPart.Position)
          end
          Atlas.State.Trackers.balloon[B] = { Body = D, Root = rootPart, Field = bField, AddedAt = os.clock() }
        end
      end
    end
  end
  Atlas.ConnectionManager.balloons = (function(_c1_1)
    return function(p1)
      local fieldBalloons, v25
      if p1 then
        if Atlas.ConnectionManager:Get("balloons") then
          return
        else
          local bFolder = workspace and workspace:FindFirstChild("Balloons")
          fieldBalloons = bFolder and bFolder:FindFirstChild("FieldBalloons")
          if not fieldBalloons then
            return
          else
            Atlas.ConnectionManager:Add("balloons", fieldBalloons.ChildAdded:Connect(_c1_1))
            v25 = function(D)
              if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.balloon then
                Atlas.State.Trackers.balloon[D] = nil
              end
            end
            Atlas.ConnectionManager:Add("balloons2", fieldBalloons.ChildRemoved:Connect(v25))
            v25 = function()
              for _, b in ipairs(fieldBalloons:GetChildren()) do
                task.spawn(_c1_1, b)
              end
            end
            Atlas.ThreadManager:Add("balloons", v25)
            return
          end
        end
      end
      if not (Atlas.Config and ((Atlas.Config.autofarm and Atlas.Config.autofarm.balloons) or (Atlas.Config.face and (Atlas.Config.face.balloons or Atlas.Config.face.gballoons)))) then
        Atlas.ThreadManager:Cancel("balloons")
        Atlas.ConnectionManager:Cancel("balloons")
        Atlas.ConnectionManager:Cancel("balloons2")
        if Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers.balloon = {}
        end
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
      task.wait(0.5)
      if not (Atlas.Webhooks and Atlas.Webhooks.stats and Atlas.Modules) then
        return
      end
      local statsTbl = Atlas.Webhooks.stats
      statsTbl["Quests Done"] = (statsTbl["Quests Done"] or 0) + 1
      local qDef = (p1 == "CompleteQuest") and Atlas.Modules.QuestTypes and Atlas.Modules.QuestTypes[p2] or nil
      local name = (type(qDef) == "table" and qDef.DisplayName) or p2
      if type(qDef) == "table" and qDef.NPC then
        p2 = qDef.NPC
      end
      local v6 = nil
      if p1 == "CompleteQuestFromPool" then
        v6 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Totals", "QuestPoolCounts", p2 })
        local lastQName = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Quests", "PoolLastQuests", p2 })
        local lastQ = lastQName and Atlas.Modules.QuestTypes and Atlas.Modules.QuestTypes[lastQName] or nil
        if type(lastQ) == "table" then
          name = lastQ.DisplayName or lastQ.Name or lastQName
        elseif lastQName then
          name = tostring(lastQName)
        end
      elseif _c1_1[p2] and Atlas.Modules.NPCTypes and Atlas.Modules.NPCTypes[p2] and type(Atlas.Modules.NPCTypes[p2].Events) == "table" then
        for i, item in ipairs(Atlas.Modules.NPCTypes[p2].Events) do
          if type(item) == "table" and item.Quest == name then
            v6 = i
            break
          end
        end
      end
      local v4 = nil
      if p2 == "Polar Bear" then
        local _, stacks = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Polar Power")
        v4 = stacks
      end
      local title = (p1 == "CompleteQuestFromPool" and name) and tostring(name) or (tostring(p2) .. ": " .. tostring(name))
      local v10 = ""
      if p2 == "Polar Bear" then
        v10 = "Polar Power: " .. tostring(v4 or 0) .. " <:PolarPower:1290695100439072798>\n"
      elseif v6 then
        v10 = "Total " .. string.gsub(tostring(p2), "Bear 2", "Bear") .. " Quests: " .. tostring(v6) .. "\n"
      end
      if Atlas.Webhooks and Atlas.Webhooks.Send then
        Atlas.Webhooks.Send(title, v10 .. "Timestamp: <t:" .. os.time() .. ":R>")
      end
    end
  end)(v11)
  do
    local okEvMod, evMod = pcall(require, Atlas.Events)
    local clientCallTarget = (okEvMod and type(evMod) == "table") and evMod.ClientCall or nil
    local questDoneWebhook = v12
    if clientCallTarget and _RT.hasHookFunction() and not isfunctionhooked(clientCallTarget) then
      local origClientCall = nil
      local wrapClientCall = function(...)
        local v24, v25, _, eggArg = ...
        if not origClientCall then
          return
        end
        if not (Atlas.State and Atlas.Config) then
          return origClientCall(...)
        end
        if (v24 == "CompleteQuest" or v24 == "CompleteQuestFromPool")
          and Atlas.State.Gates and not Atlas.State.Gates.disconnect
          and Atlas.Config.webhook and Atlas.Config.webhook.enabled and Atlas.Config.webhook.questdone and Atlas.Config.webhook.url ~= "" then
          if Atlas.State.SyncCounter and Atlas.ThreadManager then
            Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
            Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
              questDoneWebhook(v24, v25)
            end)
          end
          return origClientCall(...)
        end
        if v24 ~= "ConstructHiveCellFromEgg" then
          if v24 == "PlanterModelCollect" and Atlas.Webhooks and Atlas.Webhooks.stats then
            Atlas.Webhooks.stats["Total Planters"] = (Atlas.Webhooks.stats["Total Planters"] or 0) + 1
          end
          return origClientCall(...)
        end
        local v26 = table.pack(origClientCall(...))
        local item, okConstruct, i3, i2, item2 = v26[1], v26[2], v26[3], v26[4], v26[5]
        if okConstruct and Atlas.State and Atlas.State.Trackers then
          local prevBees = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
          local v34 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
          if type(v34) == "table" then
            if type(v34.Eggs) == "table" and eggArg ~= nil then
              v34.Eggs[eggArg] = item
            end
            v34.Honeycomb = i3
            v34.DiscoveredBees = i2
            if type(v34.Totals) == "table" then
              v34.Totals.EggUses = item2
            end
            if Atlas.Modules and Atlas.Modules.GateManager then
              pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
            end
            local v32 = Atlas.Modules and Atlas.Modules.StatTools and Atlas.ClientStatCache(Atlas.Modules.StatTools.CountBees, v34) or 0
            Atlas.Player.BeeCount = tonumber(v32) or 0
            Atlas.Features.RefreshFieldData()
            Atlas.State.Gates.gates = {}
            if Atlas.Movement and Atlas.Movement.ClearCannonLocks then
              Atlas.Movement.ClearCannonLocks()
            end
            Atlas.State.Trackers.giftedbasicnextwake = nil
            Atlas.State.Trackers.mutationsnextwake = nil
            Atlas.State.Trackers.rjnextwake = nil
            local toysFolder = workspace and workspace:FindFirstChild("Toys")
            if toysFolder and Atlas.Modules and Atlas.Modules.StatReqs then
              for _, gateName in ipairs({ "Red HQ", "Blue HQ", "Dapper Shop", "Badge Guild", "Ace Room" }) do
                local gateObj = toysFolder:FindFirstChild(gateName)
                local hideReq = gateObj and gateObj:FindFirstChild("HideRequirements")
                if hideReq then
                  local okReq, reqTbl = pcall(require, hideReq)
                  if okReq and reqTbl and Atlas.ClientStatCache(Atlas.Modules.StatReqs, v34, reqTbl) then
                    Atlas.State.Gates.gates[string.gsub(gateName, " ", "")] = true
                  end
                end
              end
            end
            if Atlas.UI and Atlas.UI.ActiveBeeSelect and Atlas.UI.ActiveBeeSelect[2] and Atlas.UI.ActiveBeeSelect[3] == "Select Position" then
              pcall(Atlas.ClientStatCache, Atlas.UI.ActiveBeeSelect[2], Atlas.UI.ActiveBeeSelect[1], Atlas.Config.hive, "bee", i3)
            end
            local newBees = Atlas.Player.BeeCount or 0
            if newBees % 5 == 0 then
              refreshFieldDropdowns()
            end
            if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Controls and Atlas.UI.Controls.SetDropdown then
              if prevBees < 15 and 15 <= newBees then
                for _, tabKey in ipairs({ "quests", "rbc" }) do
                  local tabEl = Atlas.UI.Elements[tabKey]
                  if tabEl then
                    if tabEl.bestbluefield then pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, tabEl.bestbluefield, "Pine Tree Forest") end
                    if tabEl.bestredfield then pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, tabEl.bestredfield, "Rose Field") end
                  end
                end
              elseif prevBees < 5 and 5 <= newBees then
                for _, tabKey in ipairs({ "quests", "rbc" }) do
                  local tabEl = Atlas.UI.Elements[tabKey]
                  if tabEl then
                    if tabEl.bestbluefield then pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, tabEl.bestbluefield, "Bamboo Field") end
                    if tabEl.bestredfield then pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, tabEl.bestredfield, "Strawberry Field") end
                    if tabEl.bestwhitefield then pcall(Atlas.ClientStatCache, Atlas.UI.Controls.SetDropdown, tabEl.bestwhitefield, "Spider Field") end
                  end
                end
              end
            end
          end
        end
        return table.unpack(v26, 1, v26.n)
      end
      local okH, oldH = pcall(hookfunction, clientCallTarget, newcclosure(wrapClientCall))
      if okH and type(oldH) == "function" then
        origClientCall = oldH
        Atlas.State.Session[clientCallTarget] = oldH
      end
    end
  end
  local _preemptTokenTasks = { token = true, prioritytoken = true, tokenlink = true, leaves = true }
  local function shouldPreemptTask2Early(prioKey)
    local tm = Atlas.TaskManager
    if not (tm and tm.task2 and tm.context and not tm.context.avoid) then
      return false
    end
    local pNew = tm.priority and tm.priority[prioKey]
    if not (pNew and pNew < tm.task2.priority) then
      return false
    end
    if _preemptTokenTasks[tm.task2.name] then
      return false
    end
    return true
  end

  v6 = function(D)
    local Q, E, U = D
    if not Q or not Q.Parent then
      return
    end
    local D = Q:WaitForChild("Plane", 2)
    if D and Q.Parent and D.Parent then
      E = D
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.cloud and Atlas.TaskManager then
        U = (E.Position and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(E.Position) or nil
        Atlas.State.Trackers.cloud[Q] = { Plane = E, Field = U, AddedAt = os.clock() }
        Atlas.TaskManager.tasks.clouds = true
        if U and U == Atlas.State.CurrentField and shouldPreemptTask2Early("clouds") then
          Atlas.TaskManager.context.cancelled2 = true
        end
      end
    end
  end
  Atlas.ConnectionManager.clouds = (function(_c1_1)
    return function(p1)
      local clouds, v25
      if p1 then
        if Atlas.ConnectionManager:Get("clouds") then
          return
        else
          clouds = workspace and workspace:FindFirstChild("Clouds")
          if not clouds then
            return
          else
            Atlas.ConnectionManager:Add("clouds", clouds.ChildAdded:Connect(_c1_1))
            v25 = function(D)
              if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.cloud then
                Atlas.State.Trackers.cloud[D] = nil
              end
            end
            Atlas.ConnectionManager:Add("clouds2", clouds.ChildRemoved:Connect(v25))
            v25 = function()
              for _, b in ipairs(clouds:GetChildren()) do
                task.spawn(_c1_1, b)
              end
            end
            Atlas.ThreadManager:Add("clouds", v25)
            return
          end
        end
      end
      Atlas.ThreadManager:Cancel("clouds")
      Atlas.ConnectionManager:Cancel("clouds")
      Atlas.ConnectionManager:Cancel("clouds2")
      if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.cloud) == "table" then
        table.clear(Atlas.State.Trackers.cloud)
      end
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("clouds", false, Atlas.TaskManager.task2, "cancelled2", true)
      end
      return
    end
  end)(v6)
  local clearTpQueue = clear_teleport_queue or clearteleportqueue or clearqueueonteleport
  local queueOnTp = queue_on_teleport or queueonteleport or queueteleport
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
      if type(p1) ~= "string" or p1 == "" then
        return
      end
      if not (Atlas.State and Atlas.Config) then
        return
      end
      local gates = Atlas.State.Gates
      local wh = Atlas.Config.webhook
      if p1 ~= "DisconnectClientRequest" and gates and not gates.disconnect and wh and ((wh.enabled and wh.disconnect and wh.url ~= "") or (wh.dashboard and wh.key ~= "" and gates.dashboard)) then
        if Atlas.State.SyncCounter and Atlas.ThreadManager then
          Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
          Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
            if not (Atlas.Config and Atlas.Config.webhook and Atlas.Utils and Atlas.Utils.HttpRequest) then
              return
            end
            local w = Atlas.Config.webhook
            if w.enabled and w.disconnect and w.url ~= "" then
              local body = Atlas.Services.HttpService:JSONEncode({
                username = "Atlas BSS",
                avatar_url = Atlas.Runtime.GetUrl("icon.png"),
                content = w.disconnectid and ("<@" .. tostring(w.disconnectid) .. "> " .. p1) or p1,
              })
              pcall(Atlas.Utils.HttpRequest, {
                Method = "POST",
                Url = w.url,
                Headers = { ["Content-Type"] = "application/json" },
                Body = body,
              })
            end
            if w.dashboard and w.key ~= "" and Atlas.State and Atlas.State.Gates and Atlas.State.Gates.dashboard then
              local body = Atlas.Services.HttpService:JSONEncode({
                roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId),
                logs = {
                  { log_level = "error", content = "Kick message: " .. p1 },
                },
              })
              pcall(Atlas.Utils.HttpRequest, {
                Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = w.key },
                Method = "POST",
                Url = "https://api.gumtune.net/logs/batch_new",
                Body = body,
              })
            end
          end)
        end
      end
      Atlas.State.IsRunning = nil
      if gates then
        gates.disconnect = true
      end
      if Atlas.TaskManager and Atlas.TaskManager.context then
        Atlas.TaskManager.context.cancelled = true
      end
      if Atlas.Webhooks and Atlas.Webhooks.stats then
        Atlas.Webhooks.stats.Disconnects = (Atlas.Webhooks.stats.Disconnects or 0) + 1
      end
      if Atlas.Config.misc and Atlas.Config.misc.autorejoin then
        pcall(function() Atlas.Services.TeleportService:TeleportCancel() end)
        if _c1_1 then
          pcall(_c1_1)
        end
        if _c1_2 then
          pcall(_c1_2, buildRejoinPayload())
        end
        pcall(function() Atlas.Services.TeleportService:Teleport(game.PlaceId, Atlas.Player.LocalPlayer) end)
      end
    end
  end)(clearTpQueue, queueOnTp)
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
  end)(clearTpQueue, queueOnTp)
  Atlas.ConnectionManager:Add("disconnect", v6:Connect(v143))
  v143 = (function(_c1_1, _c1_2)
    return function()
      if Atlas.State and Atlas.State._autoHopTeleporting then
        return
      end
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
  end)(clearTpQueue, queueOnTp)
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
      return (cfg.viciousignore == true)
    end
    return false
  end

  function ViciousUtils.MatchesLiveTarget(model, info, allowQuestBypass)
    local cfg = Atlas.Config and Atlas.Config.combat
    local bypass = (allowQuestBypass == true or allowQuestBypass == "gifted")
    if (not bypass and (not cfg or not cfg.vicious)) or type(info) ~= "table" then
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
    if allowQuestBypass == "gifted" then
      return info.gifted == true
    end
    if bypass then
      return true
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

  function ViciousUtils.MatchesThornTarget(thModel, info, allowQuestBypass)
    local cfg = Atlas.Config and Atlas.Config.combat
    local bypass = (allowQuestBypass == true or allowQuestBypass == "gifted")
    if (not bypass and (not cfg or not cfg.vicious)) or type(info) ~= "table" then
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
    if bypass then
      return true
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

  function ViciousUtils.HasActionableTarget(allowQuestBypass)
    local cfg = Atlas.Config and Atlas.Config.combat
    local trk = Atlas.State and Atlas.State.Trackers
    local bypass = (allowQuestBypass == true or allowQuestBypass == "gifted")
    if (not bypass and (not cfg or not cfg.vicious)) or not trk then
      return false
    end
    for _, tbl in ipairs({ trk.viciousgifted, trk.vicious }) do
      if type(tbl) == "table" then
        for m, info in pairs(tbl) do
          if not m or not m.Parent then
            tbl[m] = nil
          elseif ViciousUtils.MatchesLiveTarget(m, info, allowQuestBypass) then
            return true
          end
        end
      end
    end
    if type(trk.viciousSpikes) == "table" then
      for th, info in pairs(trk.viciousSpikes) do
        if not th or not th.Parent then
          trk.viciousSpikes[th] = nil
        elseif ViciousUtils.MatchesThornTarget(th, info, allowQuestBypass) then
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
        local curT1 = Atlas.TaskManager.task1
        if not (curT1 and curT1.name == "vicious") then
          Atlas.TaskManager:Cancel("vicious", true, curT1, "cancelled", true)
        end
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
      if not target and type(name) == "string" then
        if string.find(name, "Coconut Crab", 1, true) then
          target = Atlas.State.Trackers.cococrab
        elseif string.find(name, "King Beetle", 1, true) then
          target = Atlas.State.Trackers.kingbeetle
        elseif string.find(name, "Stump Snail", 1, true) then
          target = Atlas.State.Trackers.stumpsnail
        elseif string.find(name, "Tunnel Bear", 1, true) then
          target = Atlas.State.Trackers.tunnelbear
        end
      end
      if target then
        if name == "Stump Snail (Lvl 6)" or (type(name) == "string" and string.find(name, "Stump Snail", 1, true)) then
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
          if hrp and p1.Parent and hrp.Parent and Atlas.State and Atlas.State.Trackers and Atlas.TaskManager then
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
            if k == "Windy Bee" then
              v4[p1] = true
              local wantW = (Atlas.Config and Atlas.Config.combat and Atlas.Config.combat.windy == true)
                or (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
                  and Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.needs
                  and Atlas.State.QuestDirector.needs.needWindy == true)
              if wantW and Atlas.TaskManager and Atlas.TaskManager.Cancel then
                Atlas.TaskManager:Cancel("windy", true, Atlas.TaskManager.task1, "cancelled", true)
              end
              return
            elseif k ~= "Aphid" then
              v4[p1] = true
              return
            elseif Atlas.Config and Atlas.Config.combat and Atlas.Config.combat.aphid then
              hrp = p1:WaitForChild("HumanoidRootPart", 2)
              if hrp and p1.Parent and hrp.Parent and Atlas.State and Atlas.State.Trackers and Atlas.TaskManager then
                target = Atlas.Movement.RawHelper(hrp.Position)
                if target then
                  Atlas.TaskManager.tasks.avoidaphid = true
                  Atlas.State.Trackers.aphidold = nil
                  v4[p1] = { field = target, root = hrp }
                  return
                end
              end
              return
            else
              return
            end
          end
        end
        if not (Atlas.State and Atlas.State.Trackers and Atlas.TaskManager) then
          return
        end
        Atlas.State.Trackers.mob[p1] = true
        if Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "antchallenge"
          and type(name) == "string" and string.find(name, "Ant", 1, true)
          and not (Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name == "sprinklers") then
          Atlas.TaskManager.context.cancelled2 = true
        end
        if Atlas.Config and Atlas.Config.combat and Atlas.Config.combat.avoidmobs and (string.find(name, "Ladybug", 1, true) or (string.find(name, "Rhino", 1, true) or not (name ~= "Spider (Lvl 4)" and not string.find(name, "Mantis", 1, true) and not (string.find(name, "Scorpion", 1, true) or not (name ~= "Werewolf (Lvl 7)"))))) then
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
          while p1.Parent and Atlas.TaskManager do
            local tgtVal = target and target.Value or nil
            if tgtVal then
              if tgtVal.Name == Atlas.Player.LocalPlayer.Name and isMobRelevant(p1) then
                Atlas.TaskManager:Cancel("avoidmobs", true, Atlas.TaskManager.task2, "cancelled2", true)
              end
              return
            end
            if os.clock() - v4 >= 1 then
              return
            end
            Atlas.Services.RunService.Heartbeat:Wait()
            target = target or p1:FindFirstChild("Target")
          end
        else
          return
        end
      else
        if not (Atlas.State and Atlas.State.Trackers and Atlas.TaskManager) then
          return
        end
        Atlas.State.Trackers.mondo = p1
        Atlas.State.Trackers.mondonextwake = nil
        Atlas.TaskManager.tasks.avoidmondo = true
        if Atlas.TaskManager.task1 and Atlas.TaskManager.tasks.mondo
          and Atlas.TaskManager.task1.name ~= "antchallenge"
          and (not Atlas.TaskManager.priority or not Atlas.TaskManager.priority.mondo or not Atlas.TaskManager.task1.priority or Atlas.TaskManager.priority.mondo < Atlas.TaskManager.task1.priority) then
          Atlas.TaskManager.context.cancelled = true
        elseif Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name ~= "convert" and Atlas.TaskManager.tasks.avoidmondo and Atlas.State.CurrentField == "Mountain Top Field" then
          Atlas.TaskManager.context.cancelled2 = true
        end
        return
      end
    end
  end)(v11, v12)
  local _monstersFolder = workspace and workspace:FindFirstChild("Monsters")
  if _monstersFolder then
    Atlas.ConnectionManager:Add("monsters", _monstersFolder.ChildAdded:Connect(v143))
    local okExM, exMons = pcall(_monstersFolder.GetChildren, _monstersFolder)
    if okExM and type(exMons) == "table" then
      for _, mObj in ipairs(exMons) do
        if mObj and mObj.Parent then
          task.spawn(v143, mObj)
        end
      end
    end
  end
  v149 = (function(_c1_1, _c1_2)
    return function(p1)
      local v4, k, v, name
      if not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      if Atlas.State.Trackers.mob then
        Atlas.State.Trackers.mob[p1] = nil
      end
      name = p1.Name
      v4 = _c1_1[name]
      if not v4 and type(name) == "string" then
        if string.find(name, "Coconut Crab", 1, true) then
          v4 = Atlas.State.Trackers.cococrab
        elseif string.find(name, "King Beetle", 1, true) then
          v4 = Atlas.State.Trackers.kingbeetle
        elseif string.find(name, "Stump Snail", 1, true) then
          v4 = Atlas.State.Trackers.stumpsnail
        elseif string.find(name, "Tunnel Bear", 1, true) then
          v4 = Atlas.State.Trackers.tunnelbear
        end
      end
      if v4 then
        v4[p1] = nil
        if (name == "Stump Snail (Lvl 6)" or (type(name) == "string" and string.find(name, "Stump Snail", 1, true))) and not next(Atlas.State.Trackers.stumpsnail) and Atlas.TaskManager and Atlas.TaskManager.tasks then
          Atlas.TaskManager.tasks.avoidsnail = nil
        end
        return
      elseif name ~= "Mondo Chick (Lvl 8)" then
        local removedVicious = false
        if Atlas.State.Trackers.vicious and Atlas.State.Trackers.vicious[p1] then
          Atlas.State.Trackers.vicious[p1] = nil
          removedVicious = true
        end
        if Atlas.State.Trackers.viciousgifted and Atlas.State.Trackers.viciousgifted[p1] then
          Atlas.State.Trackers.viciousgifted[p1] = nil
          removedVicious = true
        end
        if Atlas.State.Trackers.viciousIgnored then
          Atlas.State.Trackers.viciousIgnored[p1] = nil
        end
        if Atlas.State.Trackers.viciousold and Atlas.State.Trackers.viciousold[1] == p1 then
          Atlas.State.Trackers.viciousold = nil
        end
        if not next(Atlas.State.Trackers.vicious) and not next(Atlas.State.Trackers.viciousgifted) then
          if Atlas.TaskManager and Atlas.TaskManager.tasks then
            Atlas.TaskManager.tasks.avoidvicious = nil
          end
        end
        if removedVicious then
          ViciousUtils.SyncTask(false)
        end
        for k, v in pairs(_c1_2) do
          if k ~= "Vicious" and k ~= "Gifted Vicious" and string.find(name, k, 1, true) then
            v[p1] = nil
            if k == "Aphid" then
              if not next(Atlas.State.Trackers.aphid) and Atlas.TaskManager and Atlas.TaskManager.tasks then
                Atlas.TaskManager.tasks.avoidaphid = nil
              end
            end
            return
          end
        end
        return
      else
        Atlas.State.Trackers.mondo = nil
        if Atlas.TaskManager and Atlas.TaskManager.tasks then
          Atlas.TaskManager.tasks.avoidmondo = nil
        end
        return
      end
    end
  end)(v11, v12)
  if _monstersFolder then
    Atlas.ConnectionManager:Add("monsters2", _monstersFolder.ChildRemoved:Connect(v149))
    v149 = (function(_c1_1)
      return function()
        for _, item in ipairs(_monstersFolder:GetChildren()) do
          _c1_1(item)
        end
        return
      end
    end)(v143)
    Atlas.ThreadManager:Add("monsters", v149)
  end
  do
    local monsterEvTarget = Atlas.Events and Atlas.Events.ServerMonsterEvent and getConnFn(Atlas.Events.ServerMonsterEvent.OnClientEvent) or nil
    if monsterEvTarget and _RT.hasHookFunction() and not isfunctionhooked(monsterEvTarget) then
      local origMonsterEv = nil
      local wrapMonsterEv = function(p1)
        if type(p1) ~= "table" or p1.Action ~= "Damage" or not (Atlas.Config and Atlas.Config.antilag and (Atlas.Config.antilag.main or Atlas.Config.antilag.particles)) then
          if origMonsterEv then
            origMonsterEv(p1)
          end
        end
      end
      local okH, oldH = pcall(hookfunction, monsterEvTarget, newcclosure(wrapMonsterEv))
      if okH and type(oldH) == "function" then
        origMonsterEv = oldH
        Atlas.State.Session[monsterEvTarget] = oldH
      end
    end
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
      if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.killtimes then
        local sp = p1.Spawner
        local spName = (type(sp) == "string" and sp)
          or (typeof and typeof(sp) == "Instance" and sp.Name)
          or (type(sp) == "table" and type(sp.Name) == "string" and sp.Name)
          or nil
        if spName then
          local killTs = (type(p1.KillTime) == "number" and p1.KillTime == p1.KillTime and p1.KillTime > 0) and p1.KillTime or getServerTimeNowSafe()
          Atlas.State.Trackers.killtimes[spName] = killTs
        end
      end
    end
    if Atlas.Events and Atlas.Events.ServerMonsterEvent and Atlas.Events.ServerMonsterEvent.OnClientEvent then
      Atlas.ConnectionManager:Add("servermonsterevent_kill", Atlas.Events.ServerMonsterEvent.OnClientEvent:Connect(onServerMonsterKill))
    end
  end
  do
    local disableMoveTarget = Atlas.Modules and Atlas.Modules.CameraTools and Atlas.Modules.CameraTools.DisablePlayerMovement or nil
    if disableMoveTarget and _RT.hasHookFunction() and not isfunctionhooked(disableMoveTarget) then
      local origDisableMove = nil
      local wrapDisableMove = function()
        if Atlas.TaskManager and Atlas.TaskManager.context and not (Atlas.State and Atlas.State._suppressDialogCancel) then
          Atlas.TaskManager.context.cancelled = true
        end
        if origDisableMove then
          origDisableMove()
        end
      end
      local okH, oldH = pcall(hookfunction, disableMoveTarget, newcclosure(wrapDisableMove))
      if okH and type(oldH) == "function" then
        origDisableMove = oldH
        Atlas.State.Session[disableMoveTarget] = oldH
      end
    end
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
  local localFxTarget = Atlas.Events and Atlas.Events.LocalFX and getConnFn(Atlas.Events.LocalFX.OnClientEvent) or nil
  v13 = Atlas.Config.autoquest
  v14 = Atlas.Config.autofarm
  v6 = (function(_c1_1)
    return function(p1, p2)
      if type(p1) ~= "table" or p1.Pos == nil then
        return
      end
      local wantShowers = (_c1_1 and _c1_1.showers)
        or (Atlas.Config and Atlas.Config.assist and Atlas.Config.assist.enabled and Atlas.Config.assist.showers)
      if p1.Target == (Atlas.Player and Atlas.Player.LocalPlayer) and wantShowers then
        if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.shower then
          Atlas.State.Trackers.shower[p1.Pos] = { Start = p2, End = p2 + 2 }
        end
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.showers = true
          if Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.showers < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      end
    end
  end)(v14)
  v15 = { FallingStar = v6, BeesmasLightsFallingStar = v6 }
  v16 = function(p1, p2)
    if p1 == "Bubble" then
      return "Bubbles"
    end
    if type(p2) ~= "table" then
      return nil
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if p1 == "PrecisionPopUp" then
      return p2.Player == lp and "Precise Targets" or false
    elseif p1 == "LocalTargetPracticeBeam" then
      local act = p2.Action
      if (act == "Make" and p2.Player == lp) or act == "Touch" or act == "TurnPurple" then
        return "Precise Targets"
      end
      return false
    elseif p1 == "FallingStar" or p1 == "BeesmasLightsFallingStar" then
      return p2.Target == lp and "Showers" or false
    elseif p1 == "FallingCoconut" and p2.Friendly and p2.Radius == 13 then
      return p2.Combo and "Combo Coconuts" or "Coconuts"
    elseif p1 == "StarSaw" then
      return "Star Saw"
    end
    return nil
  end
  v15.LocalTargetPracticeBeam = (function(_c1_1)
    return function(p1, p2)
      if type(p1) ~= "table" or not (Atlas.State and Atlas.State.Trackers and Atlas.TaskManager and Atlas.Config) then
        return
      end
      if not ((_c1_1 and (_c1_1.precise or _c1_1.precisemark)) or (Atlas.Config.convert and Atlas.Config.convert.precisestand)) then
        return
      end
      if p1.Action == "Make" and p1.Player == (Atlas.Player and Atlas.Player.LocalPlayer) then
        if p1.Pos == nil or p1.ID == nil then
          return
        end
        local v5 = Atlas.Movement.RawHelper(p1.Pos)
        if v5 then
          Atlas.State.Trackers.precise[p1.ID] = { Field = v5, Position = p1.Pos, End = p2 + 2.5, Mark = p1.Mark }
          Atlas.State.Trackers.precisegroup[p1.ID] = p1.FEID
          Atlas.TaskManager.tasks.precise = true
          if v5 == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.preciseavoid < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      elseif p1.Action == "Touch" and p1.ID ~= nil then
        local v2 = Atlas.State.Trackers.precise[p1.ID]
        if v2 then
          v2.Touched = true
          if v2.Field == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.precise < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      elseif p1.Action == "TurnPurple" and p1.ID ~= nil then
        local v2 = Atlas.State.Trackers.precise[p1.ID]
        if v2 then
          v2.Mark = true
          v2.Purple = true
          if v2.Field == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.preciseavoid < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      end
    end
  end)(v14)
  v15.CogSawProjectile = function(p1, p2)
    if type(p1) ~= "table" or p1.Pos1 == nil or p1.Pos2 == nil then
      return
    end
    local srvObj = workspace:FindFirstChild("ServerTime")
    local dur = 4
    if srvObj and type(p1.EndTime) == "number" then
      local okS, srvVal = pcall(function() return srvObj.Value end)
      if okS and type(srvVal) == "number" then
        dur = math.max(0.5, math.min(20, p1.EndTime - srvVal))
      end
    end
    if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.cogsaw then
      Atlas.State.Trackers.cogsaw[{ Start = p1.Pos1, EndPos = p1.Pos2, End = p2 + dur }] = true
    end
    if Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" and Atlas.TaskManager.context then
      Atlas.TaskManager.context.cancelled2 = true
    end
  end
  v15.PluckedPetal = (function(_c1_1, _c1_2)
    return function(p1, p2)
      if type(p1) ~= "table" or not p1.ZoneName or p1.GoalPos == nil or type(p1.Duration) ~= "number" then
        return
      end
      if not ((_c1_1 and (_c1_1.petals or _c1_1.blooms)) or (_c1_2 and _c1_2.enabled and (_c1_2.petals or _c1_2.nearblooms))) then
        return
      end
      local fBucket = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[p1.ZoneName]
      if Atlas.State.FieldTokens and Atlas.State.FieldTokens[p1.ZoneName] and fBucket and fBucket.petal then
        fBucket.petal[p1.GoalPos] = p2 + p1.Duration
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.petals = true
          if p1.ZoneName == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.petals < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      end
    end
  end)(v14, v13)
  v15.FallingCoconut = (function(_c1_1)
    return function(p1, p2)
      if type(p1) ~= "table" or p1.Pos == nil or not (Atlas.State and Atlas.State.Trackers and Atlas.TaskManager) then
        return
      end
      if p1.Target ~= (Atlas.Player and Atlas.Player.LocalPlayer) and not p1.Combo then
        return
      elseif p1.Radius == 20 then
        local fallDur = type(p1.FallDuration) == "number" and p1.FallDuration or 2.5
        Atlas.State.Trackers.crabcoconut[p1.Pos] = { Start = p2, End = p2 + fallDur }
        if Atlas.TaskManager.status == "farm" and Atlas.TaskManager.context then
          Atlas.TaskManager.context.cancelled2 = true
        end
        return
      elseif p1.Radius == 13 and p1.Friendly then
        local dur = type(p1.Dur) == "number" and p1.Dur or 2.5
        local wantCombo = (_c1_1 and _c1_1.combococonuts)
          or (Atlas.Config and Atlas.Config.assist and Atlas.Config.assist.enabled and Atlas.Config.assist.combococonuts)
        local wantCoconut = (_c1_1 and _c1_1.coconuts)
          or (Atlas.Config and Atlas.Config.convert and Atlas.Config.convert.coconut)
        if p1.Combo and wantCombo then
          local pts = type(p1.Points) == "number" and p1.Points or 0
          if Atlas.Config and Atlas.Config.detected and Atlas.Config.detected.fastcombococonut and pts < 30 then
            task.delay(math.max(0, dur - 1.5), function()
              local stillWantCombo = (_c1_1 and _c1_1.combococonuts)
                or (Atlas.Config and Atlas.Config.assist and Atlas.Config.assist.enabled and Atlas.Config.assist.combococonuts)
              if Atlas.TaskManager and stillWantCombo then
                Atlas.TaskManager.tasks.combococonut = true
                if Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.combococonut < Atlas.TaskManager.task2.priority then
                  Atlas.TaskManager.context.cancelled2 = true
                end
              end
            end)
          end
          Atlas.State.Trackers.combococonut[p1.Pos] = { End = p2 + dur, Points = pts }
          Atlas.TaskManager.tasks.combococonut = true
          if _c1_1 and _c1_1.combofield then
            Atlas.TaskManager.tasks.combococonutfield = true
            if Atlas.TaskManager.task1 and Atlas.TaskManager.context and Atlas.TaskManager.priority.combococonutfield < Atlas.TaskManager.task1.priority then
              Atlas.TaskManager.context.cancelled = true
            end
          elseif Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.combococonut < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        elseif (not p1.Combo) and wantCoconut then
          Atlas.State.Trackers.coconut[p1.Pos] = { Start = p2, End = p2 + dur }
          Atlas.TaskManager.tasks.coconuts = true
          if Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.coconuts < Atlas.TaskManager.task2.priority then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      end
    end
  end)(v14)
  local TOKEN_TASK_NAMES = { token = true, prioritytoken = true, tokenlink = true, leaves = true }
  local function shouldPreemptTask2Routine(prioKey)
    local tm = Atlas.TaskManager
    if not (tm and tm.task2 and tm.context and not tm.context.avoid) then
      return false
    end
    if TOKEN_TASK_NAMES[tm.task2.name] then
      return false
    end
    local incPrio = tm.priority and tm.priority[prioKey]
    return incPrio ~= nil and tm.task2.priority ~= nil and incPrio < tm.task2.priority
  end

  v15.Bubble = (function(_c1_1)
    return function(p1, p2)
      if type(p1) ~= "table" or p1.ID == nil or not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.bubble) then
        return
      end
      if p1.Action == "Spawn" then
        local afLive = (Atlas.Config and Atlas.Config.autofarm) or _c1_1
        local faceCfg = Atlas.Config and Atlas.Config.face
        local aqBub = Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
          and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.bubbles
        local wantFarmBub = (afLive and (afLive.bubbles or afLive.pop)) or aqBub
        local wantFaceBub = faceCfg and (faceCfg.bubbles or faceCfg.gbubbles)
        if not (wantFarmBub or wantFaceBub) then
          return
        end
        if p1.Pos == nil then
          return
        end
        local bField = Atlas.Movement.RawHelper(p1.Pos)
        Atlas.State.Trackers.bubble[p1.ID] = { Position = p1.Pos, Gold = p1.Gold, Field = bField, AddedAt = p2 or os.clock() }
        if wantFarmBub and Atlas.TaskManager then
          Atlas.TaskManager.tasks.bubbles = true
          if bField == Atlas.State.CurrentField and shouldPreemptTask2Routine("bubbles") then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      elseif p1.Action == "Pop" then
        Atlas.State.Trackers.bubble[p1.ID] = nil
      end
    end
  end)(v14)
  v15.LocalFlames = (function(_c1_1)
    return function(p1, p2)
      if type(p1) ~= "table" or p1.A ~= "N" or p1.P == nil or type(p1.T) ~= "number" then
        return
      end
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local afLive = (Atlas.Config and Atlas.Config.autofarm) or _c1_1
      local faceCfg = Atlas.Config and Atlas.Config.face
      local aqFlame = Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
        and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.flames
      local wantFarmFlames = (afLive and (afLive.flames or afLive.scorching)) or aqFlame
      local wantFaceFlames = faceCfg and faceCfg.fires
      if not lp or p1.PID ~= lp.UserId or not (wantFarmFlames or wantFaceFlames) then
        return
      end
      if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.flame) then
        return
      end
      local v7 = p1.P
      local v9 = Atlas.State.Trackers.flame[v7]
      local v1 = p2 + math.min(p1.T, 12)
      if v9 then
        v9.Active = true
        v9.Dark = p1.D
        v9.End = v1
      else
        local flField = Atlas.Movement.RawHelper(v7)
        Atlas.State.Trackers.flame[v7] = { Position = v7, End = v1, Dark = p1.D, Active = true, Field = flField }
        if wantFarmFlames and Atlas.TaskManager then
          Atlas.TaskManager.tasks.flames = true
          if flField == Atlas.State.CurrentField and shouldPreemptTask2Routine("flames") then
            Atlas.TaskManager.context.cancelled2 = true
          end
        end
      end
    end
  end)(v14)
  v15.PuffshroomSporeThrow = (function(_c1_1, _c1_2)
    return function(p1, p2)
      if type(p1) ~= "table" or not p1.Start or not p1.End then
        return
      end
      local v9 = Atlas.Config and Atlas.Config.puffshrooms
      local aq = Atlas.Config and Atlas.Config.autoquest
      local farmPuffOn = v9 and v9.enabled
      local questPuffOn = aq and aq.enabled and aq.puffshrooms
      if not ((farmPuffOn or questPuffOn) and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom) then
        return
      end
      for k, v in pairs(Atlas.State.Trackers.puffshroom) do
        if not k or not k.Parent or type(v) ~= "table" then
          Atlas.State.Trackers.puffshroom[k] = nil
        elseif v.Position and v.Position.X == p1.Start.X and v.Position.Z == p1.Start.Z then
          local passFarmLimits = true
          if farmPuffOn then
            local okT, text = pcall(function() return v.timeleft and v.timeleft.Text end)
            if not okT or type(text) ~= "string" then
              passFarmLimits = false
            else
              local _, colons = string.gsub(text, ":", "")
              local v12 = 0
              if colons == 1 then
                local mStr, sStr = string.match(text, "(%d+):(%d+)")
                v12 = (tonumber(mStr) or 0) * 60 + (tonumber(sStr) or 0)
              elseif colons > 0 or string.find(text, "s", 1, true) then
                v12 = tonumber(string.match(text, "%d+")) or 0
              end
              if v12 < (v9.mintime or 0) then
                passFarmLimits = false
              else
                local lvl = tonumber(v.level) or 0
                if (v9.max and v9.max < lvl) or (v9.min and lvl < v9.min) then
                  passFarmLimits = false
                end
              end
            end
          end
          if not v.Field then
            v.Field = Atlas.Movement.RawHelper(v.Position)
            if not v.Field then
              Atlas.State.Trackers.puffshroom[k] = nil
              return
            end
          end
          local sporeField = (p1 and p1.End and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(p1.End) or v.Field
          local destField = sporeField or v.Field
          if not (destField and Atlas.State.FieldTokens and Atlas.State.FieldTokens[destField]) then
            return
          end
          local aqCfgSp = Atlas.Config and Atlas.Config.autoquest
          local qPuffSp = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.puffshrooms
          local matchesQuestSp = false
          if aqCfgSp and aqCfgSp.enabled and aqCfgSp.puffshrooms and type(qPuffSp) == "table" and #qPuffSp > 0 then
            for _, qp in ipairs(qPuffSp) do
              if type(qp) == "table" then
                local fOk = (not qp.Field or qp.Field == destField)
                local rMin = (type(qp.Rarity) == "string" and _c1_1[qp.Rarity]) or (type(qp.Rarity) == "number" and qp.Rarity) or nil
                local rOk = (not rMin) or ((tonumber(v.rarity) or 1) >= rMin)
                local lOk = (not qp.MinLevel) or ((tonumber(v.level) or 1) >= (tonumber(qp.MinLevel) or 1))
                if fOk and rOk and lOk then
                  matchesQuestSp = true
                  break
                end
              end
            end
          end
          local wantFarmSp = (farmPuffOn == true) and passFarmLimits
          if wantFarmSp and v9.maintain then
            local okB, bStart, bStack = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, "Puffshroom Blessing")
            if okB and bStart and (tonumber(bStack) or 0) >= 100 and (os.time() - bStart) < 7500 then
              wantFarmSp = false
            end
          end
          local passFarmSp = wantFarmSp
            and not (v9.fieldsbl and v9.fieldsbl[destField])
            and (tonumber(v.rarity) or 0) >= (_c1_1[v9.rarity] or 1)
          if passFarmSp or matchesQuestSp then
            if (destField ~= "Stump Field" or not _c1_2("StumpSnail")) and (destField ~= "Coconut Field" or not _c1_2("CoconutCrab")) and (destField ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo) then
              Atlas.State.Trackers.puffshroomspore[p1.End] = { End = p2 + (math.pow((p1.End - p1.Start).magnitude, 0.7) / 6 + 0.2), Field = destField }
              if Atlas.TaskManager then
                Atlas.TaskManager.tasks.puffshrooms = true
                if Atlas.TaskManager.task1 and Atlas.TaskManager.context and Atlas.TaskManager.priority.puffshrooms < Atlas.TaskManager.task1.priority then
                  Atlas.TaskManager.context.cancelled = true
                end
              end
            end
          end
          break
        end
      end
    end
  end)(v12, Atlas.Features.IsMonsterReady)
  do
    local fxHooked = false
    local fxHandlers, fxClassify, fxSuppressSet = v15, v16, v11
    if localFxTarget and _RT.hasHookFunction() and not isfunctionhooked(localFxTarget) then
      local origFx = nil
      local wrapFx = function(p1, p2)
        local h = fxHandlers[p1]
        if h then
          h(p2, os.clock())
        end
        if not origFx then
          return
        end
        local antiCfg = Atlas.Config and Atlas.Config.antilag
        if antiCfg and antiCfg.particles and fxSuppressSet[p1] then
          local tag = fxClassify(p1, p2)
          if tag and antiCfg.particlesbl and antiCfg.particlesbl[tag] then
            return origFx(p1, p2)
          end
          return
        end
        return origFx(p1, p2)
      end
      local okH, oldH = pcall(hookfunction, localFxTarget, newcclosure(wrapFx))
      if okH and type(oldH) == "function" then
        origFx = oldH
        Atlas.State.Session[localFxTarget] = oldH
        fxHooked = true
      end
    end
    if not fxHooked and Atlas.Events and Atlas.Events.LocalFX and Atlas.Events.LocalFX.OnClientEvent then
      Atlas.ConnectionManager:Add("localfx_fb", Atlas.Events.LocalFX.OnClientEvent:Connect(function(p1, p2)
        local fn = fxHandlers[p1]
        if fn then
          fn(p2, os.clock())
        end
      end))
    end
  end
  local lastSpikeCancel = os.clock() - 10
  local _wdAvoidKeys = {}
  local _wdPosGen = {}
  local _wdGenSeq = 0
  local function isViciousWarningDisk(part)
    if not part or part.Name ~= "WarningDisk" then
      return false
    end
    local sz = part.Size
    local sx = sz and sz.X
    return type(sx) == "number" and sx >= 7.5 and sx <= 12.5
  end
  v149 = function(part)
    if not part or not (Atlas.State and Atlas.State.Trackers) then
      return
    end
    local name = part.Name
    if not isViciousWarningDisk(part) then
      if name == "Guiding Star" then
        Atlas.State.Trackers.guiding[part] = {}
        if Atlas.TaskManager and Atlas.Config and Atlas.Config.autofarm then
          Atlas.TaskManager:Cancel("guiding", Atlas.Config.autofarm.guiding, Atlas.TaskManager.task1, "cancelled", true)
        end
      elseif name == "DustBunnyInstance" and Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.fuzzbombs then
        local plane = part:WaitForChild("Plane", 2)
        if plane and plane.Parent and part.Parent and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.fuzzbomb then
          local fName = (plane.Position and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(plane.Position) or nil
          Atlas.State.Trackers.fuzzbomb[part] = { Plane = plane, Field = fName, AddedAt = os.clock() }
          if Atlas.TaskManager then
            Atlas.TaskManager.tasks.fuzzbombs = true
            if fName and fName == Atlas.State.CurrentField and shouldPreemptTask2Routine("fuzzbombs") then
              Atlas.TaskManager.context.cancelled2 = true
            end
          end
        end
      end
      return
    else
      local posKey = part.Position
      if not posKey then
        return
      end
      local avoidR = math.max(10.5, (part.Size and part.Size.X or 10) * 0.5 + 5.5)
      _wdGenSeq = _wdGenSeq + 1
      local myGen = _wdGenSeq
      _wdAvoidKeys[part] = { key = posKey, gen = myGen }
      _wdPosGen[posKey] = myGen
      Atlas.State.Trackers.avoid[posKey] = avoidR
      -- Safety TTL in case ChildRemoved is ever missed on StreamingEnabled / network drop
      task.delay(8, function()
        local rec = _wdAvoidKeys[part]
        if rec and rec.gen == myGen then
          _wdAvoidKeys[part] = nil
          if _wdPosGen[posKey] == myGen then
            _wdPosGen[posKey] = nil
            if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.avoid then
              Atlas.State.Trackers.avoid[posKey] = nil
            end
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
      local t2NameNow = Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name
      if inActiveTask and Atlas.TaskManager.context then
        if directDanger then
          -- ZERO throttle when a spike spawns directly under/next to the player!
          lastSpikeCancel = os.clock()
          Atlas.TaskManager.context.cancelled2 = true
        elseif t2NameNow ~= "convert" and wdField == Atlas.State.CurrentField and 0.25 < os.clock() - lastSpikeCancel then
          lastSpikeCancel = os.clock()
          Atlas.TaskManager.context.cancelled2 = true
        end
      end
    end
  end
  local particlesFolder = workspace:FindFirstChild("Particles")
  if particlesFolder then
    Atlas.ConnectionManager:Add("particles", particlesFolder.ChildAdded:Connect(v149))
  end
  v149 = function(D)
    if not D then
      return
    end
    local S = D
    local savedRec = _wdAvoidKeys[S]
    if savedRec or isViciousWarningDisk(S) then
      local keyToClear = type(savedRec) == "table" and savedRec.key or savedRec
      local myGen = type(savedRec) == "table" and savedRec.gen or nil
      if not keyToClear then
        local okP, pos = pcall(function() return S.Position end)
        if okP then keyToClear = pos end
      end
      _wdAvoidKeys[S] = nil
      if keyToClear then
        task.wait(2.2)
        if (myGen == nil or _wdPosGen[keyToClear] == myGen) then
          if myGen ~= nil then _wdPosGen[keyToClear] = nil end
          if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.avoid then
            Atlas.State.Trackers.avoid[keyToClear] = nil
          end
        end
      end
    elseif Atlas.State and Atlas.State.Trackers then
      local B = S.Name
      if B == "Guiding Star" and Atlas.State.Trackers.guiding then
        Atlas.State.Trackers.guiding[S] = nil
      elseif B == "DustBunnyInstance" and Atlas.State.Trackers.fuzzbomb then
        Atlas.State.Trackers.fuzzbomb[S] = nil
      end
    end
  end
  if particlesFolder then
    Atlas.ConnectionManager:Add("particles2", particlesFolder.ChildRemoved:Connect(v149))
  end
  Atlas.Features.ScanFuzzBombs = function()
    if not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.fuzzbombs) then
      return 0
    end
    local pf = workspace and workspace:FindFirstChild("Particles")
    local fb = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.fuzzbomb
    if not (pf and fb) then
      return 0
    end
    local found = 0
    for _, child in ipairs(pf:GetChildren()) do
      if child and child.Parent and child.Name == "DustBunnyInstance" then
        local plane = child:FindFirstChild("Plane")
        if plane and plane.Parent then
          local fName = (plane.Position and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(plane.Position) or nil
          fb[child] = { Plane = plane, Field = fName, AddedAt = os.clock() }
          found = found + 1
        end
      end
    end
    if found > 0 and Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.fuzzbombs = true
    end
    return found
  end
  do
    local wtConns = {}
    local wtIds = {}
    local wtSeq = 0
    local untrackWaitingThorn
    local function trackWaitingThorn(th)
      if not th or not th.Parent or not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      local part = (th:IsA("BasePart") or th:IsA("Part")) and th or th:FindFirstChildWhichIsA("BasePart", true) or th:FindFirstChildWhichIsA("Part", true)
      if not part then
        if not wtConns[th] and th.DescendantAdded then
          local waitConn
          waitConn = th.DescendantAdded:Connect(function(desc)
            if desc and (desc:IsA("BasePart") or desc:IsA("Part")) then
              if wtConns[th] then
                for _, c in ipairs(wtConns[th]) do
                  pcall(function() c:Disconnect() end)
                end
                wtConns[th] = nil
              end
              if wtIds[th] then
                for _, ck in ipairs(wtIds[th]) do
                  if Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
                    Atlas.ConnectionManager:Cancel(ck)
                  end
                end
                wtIds[th] = nil
              end
              trackWaitingThorn(th)
            end
          end)
          wtConns[th] = { waitConn }
          wtSeq = wtSeq + 1
          local cKey = "vicious_wt_wait_" .. tostring(wtSeq)
          wtIds[th] = { cKey }
          if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
            Atlas.ConnectionManager:Add(cKey, waitConn)
          end
        end
        return
      end
      local function evaluateThorn()
        if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.viciousSpikes) then
          untrackWaitingThorn(th)
          return
        end
        if not th.Parent or not part.Parent then
          untrackWaitingThorn(th)
          return
        end
        local okP, tr, pos = pcall(function() return part.Transparency, part.Position end)
        if not okP or not pos then
          return
        end
        local wasTracked = Atlas.State.Trackers.viciousSpikes[th] ~= nil
        if (tonumber(tr) or 1) < 0.85 and pos.Y > -20 and pos.Y < 260 then
          local fld = ViciousUtils.ResolveField(pos)
          if fld then
            Atlas.State.Trackers.viciousSpikes[th] = { model = th, part = part, field = fld, pos = pos }
            if not wasTracked then
              ViciousUtils.SyncTask(true)
            end
          elseif wasTracked then
            Atlas.State.Trackers.viciousSpikes[th] = nil
            ViciousUtils.SyncTask(false)
          end
        elseif wasTracked then
          Atlas.State.Trackers.viciousSpikes[th] = nil
          ViciousUtils.SyncTask(false)
        end
      end
      evaluateThorn()
      if not wtConns[th] and type(part.GetPropertyChangedSignal) == "function" then
        local conns, keys = {}, {}
        for _, propName in ipairs({ "Transparency", "Position" }) do
          local okSig, sig = pcall(function() return part:GetPropertyChangedSignal(propName) end)
          if okSig and sig and type(sig.Connect) == "function" then
            local conn = sig:Connect(evaluateThorn)
            table.insert(conns, conn)
            wtSeq = wtSeq + 1
            local connKey = "vicious_wt_" .. tostring(wtSeq)
            table.insert(keys, connKey)
            if Atlas.ConnectionManager and Atlas.ConnectionManager.Add then
              Atlas.ConnectionManager:Add(connKey, conn)
            end
          end
        end
        if #conns > 0 then
          wtConns[th] = conns
          wtIds[th] = keys
        end
      end
    end

    untrackWaitingThorn = function(th)
      if wtConns[th] then
        if type(wtConns[th]) == "table" then
          for _, c in ipairs(wtConns[th]) do
            pcall(function() c:Disconnect() end)
          end
        else
          pcall(function() wtConns[th]:Disconnect() end)
        end
        wtConns[th] = nil
      end
      local connKeys = wtIds[th]
      wtIds[th] = nil
      if connKeys and Atlas.ConnectionManager and Atlas.ConnectionManager.Cancel then
        if type(connKeys) == "table" then
          for _, ck in ipairs(connKeys) do
            Atlas.ConnectionManager:Cancel(ck)
          end
        else
          Atlas.ConnectionManager:Cancel(connKeys)
        end
      end
      if Atlas.State and Atlas.State.Trackers then
        local hadSpike = Atlas.State.Trackers.viciousSpikes and Atlas.State.Trackers.viciousSpikes[th] ~= nil
        if Atlas.State.Trackers.viciousSpikes then
          Atlas.State.Trackers.viciousSpikes[th] = nil
        end
        if Atlas.State.Trackers.viciousBackoff then
          Atlas.State.Trackers.viciousBackoff[th] = nil
        end
        if hadSpike then
          ViciousUtils.SyncTask(false)
        end
      end
    end

    local boundWTs = nil
    local function bindWTsFolder(folder)
      if not folder or folder == boundWTs then
        return
      end
      for oldTh in pairs(wtConns) do
        untrackWaitingThorn(oldTh)
      end
      boundWTs = folder
      Atlas.ConnectionManager:Add("vicious_wts_add", folder.ChildAdded:Connect(trackWaitingThorn))
      Atlas.ConnectionManager:Add("vicious_wts_rem", folder.ChildRemoved:Connect(untrackWaitingThorn))
      for _, th in ipairs(folder:GetChildren()) do
        trackWaitingThorn(th)
      end
    end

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
  do
    local function classifyRbcByModelName(name)
      if type(name) ~= "string" then
        return nil
      end
      local isParty = string.find(name, "Party", 1, true) ~= nil
      local isGold = string.find(name, "Gold", 1, true) ~= nil
      if string.find(name, "Cogmower", 1, true) then
        if isGold then return "goldcog" end
        return isParty and "partycog" or "cog"
      elseif string.find(name, "Cogturret", 1, true) then
        return isParty and "partycogturret" or "cogturret"
      elseif string.find(name, "Mega Mechsquito", 1, true) then
        return isParty and "partymegamech" or "megamech"
      elseif string.find(name, "Mechsquito", 1, true) then
        return isParty and "partymech" or "mech"
      end
      return nil
    end

    local function classifyRbcByParams(typeName, clientParams)
      if typeName == "Bee" or type(typeName) ~= "string" then
        return nil
      end
      local isParty = type(clientParams) == "table" and clientParams.Party == true
      local isGold = type(clientParams) == "table" and clientParams.Gold == true
      if typeName == "Cogmower" then
        if isGold then return "goldcog" end
        return isParty and "partycog" or "cog"
      elseif typeName == "Cogturret" then
        return isParty and "partycogturret" or "cogturret"
      elseif typeName == "Mechsquito" then
        return isParty and "partymech" or "mech"
      elseif typeName == "Mega Mechsquito" then
        return isParty and "partymegamech" or "megamech"
      end
      return nil
    end

    local function clearRbcTrackers()
      if not (Atlas.State and Atlas.State.Trackers) then
        return
      end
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
    end

    local function scanExistingRbcMobs()
      if not (_RT and _RT.hasGetUpvalue and _RT.hasGetUpvalue()) or not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      local animFolder = Atlas.Services and Atlas.Services.ReplicatedStorage and Atlas.Services.ReplicatedStorage:FindFirstChild("LocalAnimation")
      if not animFolder then
        return
      end
      local animNames = { "LocalCogmowers", "LocalCogturrets", "LocalMechsquitos", "LocalMegaMechsquitos" }
      for _, animName in ipairs(animNames) do
        local modInst = animFolder:FindFirstChild(animName)
        if modInst then
          local okReq, mod = pcall(require, modInst)
          if okReq and type(mod) == "table" and type(mod.Init) == "function" then
            local okUp, list = pcall(getupvalue, mod.Init, 1)
            if okUp and type(list) == "table" then
              for _, item2 in ipairs(list) do
                if type(item2) == "table" and item2.Model and item2.Entity and item2.Entity.ID ~= nil then
                  local bucket = classifyRbcByModelName(item2.Model.Name)
                  if bucket and Atlas.State.Trackers[bucket] then
                    Atlas.State.Trackers[bucket][item2.Entity.ID] = item2.Entity
                    Atlas.State.Trackers.rbcmap[item2.Entity.ID] = bucket
                  end
                end
              end
            end
          end
        end
      end
    end

    local function attachRbcFallback(enable)
      local ev = Atlas.Events
      if enable then
        local lastCancel = os.clock() - 10
        local function findTrackedEntity(id)
          local raw = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
          local ent = raw and raw[id]
          if ent then
            return ent
          end
          local rmap = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.rbcmap
          local bkt = rmap and rmap[id]
          return (bkt and Atlas.State.Trackers[bkt]) and Atlas.State.Trackers[bkt][id] or nil
        end
        local function onMoveFb(id, destArg)
          local ent = findTrackedEntity(id)
          if ent then
            if ent._synth then
              if typeof and typeof(destArg) == "Vector3" then
                ent.Pos = ent.PosNext or ent.Pos or destArg
                ent.PosNext = destArg
                ent.Moving = true
              elseif typeof and typeof(destArg) == "Instance" then
                local okP, dPos = pcall(function() return destArg.Position end)
                if okP and dPos then
                  -- Do NOT bind destArg (the target, e.g. player HRP) to ent.Part!
                  ent.Pos = ent.PosNext or ent.Pos or dPos
                  ent.PosNext = dPos
                  ent.Moving = true
                end
              end
            end
            if ent.TypeName == "Cogmower" or ent.TypeName == "Cogturret" then
              if os.clock() - lastCancel > 1 and Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" and Atlas.TaskManager.context then
                lastCancel = os.clock()
                Atlas.TaskManager.context.cancelled2 = true
              end
            end
          end
        end
        if not Atlas.ConnectionManager:Get("rbc_move_fb") and ev and ev.FlyingEntityMove and ev.FlyingEntityMove.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_move_fb", ev.FlyingEntityMove.OnClientEvent:Connect(onMoveFb))
        end
        if not Atlas.ConnectionManager:Get("rbc_movepart_fb") and ev and ev.FlyingEntityMoveToPart and ev.FlyingEntityMoveToPart.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_movepart_fb", ev.FlyingEntityMoveToPart.OnClientEvent:Connect(onMoveFb))
        end
        if not Atlas.ConnectionManager:Get("rbc_create_fb") and ev and ev.FlyingEntityCreate and ev.FlyingEntityCreate.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_create_fb", ev.FlyingEntityCreate.OnClientEvent:Connect(function(id, posArg, _, params)
            if type(params) ~= "table" or id == nil then
              return
            end
            local bucket = classifyRbcByParams(params.TypeName, params.ClientParams)
            local tName = params.TypeName
            local function reg()
              if not (Atlas.State and Atlas.State.Trackers) then
                return
              end
              local raw = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
              local ent = raw and raw[id]
              if not ent and tName and tName ~= "Bee" then
                local initPos = (typeof and typeof(posArg) == "Vector3") and posArg or nil
                ent = { ID = id, Pos = initPos, PosNext = initPos, TypeName = tName, Alive = true, Moving = false, _synth = true }
                if type(raw) == "table" then
                  raw[id] = ent
                end
                local fe = Atlas.Modules and Atlas.Modules.FlyingEntities
                if type(fe) == "table" then
                  if type(fe[tName]) ~= "table" then
                    fe[tName] = {}
                  end
                  fe[tName][ent] = true
                end
              end
              if ent and bucket and Atlas.State.Trackers[bucket] then
                Atlas.State.Trackers[bucket][id] = ent
                Atlas.State.Trackers.rbcmap[id] = bucket
              end
            end
            local raw = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
            if raw and raw[id] then
              reg()
            else
              task.defer(reg)
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("rbc_destroy_fb") and ev and ev.FlyingEntityDestroy and ev.FlyingEntityDestroy.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_destroy_fb", ev.FlyingEntityDestroy.OnClientEvent:Connect(function(id)
            local ent = findTrackedEntity(id)
            if ent and ent._synth then
              ent.Alive = false
              local raw = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
              if type(raw) == "table" and raw[id] == ent then
                raw[id] = nil
              end
              local fe = Atlas.Modules and Atlas.Modules.FlyingEntities
              if type(fe) == "table" and ent.TypeName and type(fe[ent.TypeName]) == "table" then
                fe[ent.TypeName][ent] = nil
              end
            end
            if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.rbcmap then
              local bucket = Atlas.State.Trackers.rbcmap[id]
              if bucket and Atlas.State.Trackers[bucket] then
                Atlas.State.Trackers[bucket][id] = nil
              end
              Atlas.State.Trackers.rbcmap[id] = nil
            end
          end))
        end
        scanExistingRbcMobs()
      else
        Atlas.ConnectionManager:Cancel("rbc_move_fb")
        Atlas.ConnectionManager:Cancel("rbc_movepart_fb")
        Atlas.ConnectionManager:Cancel("rbc_create_fb")
        Atlas.ConnectionManager:Cancel("rbc_destroy_fb")
        local rawEnts = Atlas.Modules and Atlas.Modules.FlyingEntitiesRaw
        if type(rawEnts) == "table" then
          for kId, ent in pairs(rawEnts) do
            if type(ent) == "table" and ent._synth then
              ent.Alive = false
              rawEnts[kId] = nil
            end
          end
        end
        local feMap = Atlas.Modules and Atlas.Modules.FlyingEntities
        if type(feMap) == "table" then
          for _, bucketMap in pairs(feMap) do
            if type(bucketMap) == "table" then
              for ent in pairs(bucketMap) do
                if type(ent) == "table" and ent._synth then
                  ent.Alive = false
                  bucketMap[ent] = nil
                end
              end
            end
          end
        end
        clearRbcTrackers()
      end
    end

    Atlas.ConnectionManager.rbcmobs = function(p1)
      local ev = Atlas.Events
      local v12 = ev and ev.FlyingEntityMove and getConnFn(ev.FlyingEntityMove.OnClientEvent) or nil
      local v13 = ev and ev.FlyingEntityMoveToPart and getConnFn(ev.FlyingEntityMoveToPart.OnClientEvent) or nil
      local v14 = ev and ev.FlyingEntityCreate and getConnFn(ev.FlyingEntityCreate.OnClientEvent) or nil
      local v15 = ev and ev.FlyingEntityDestroy and getConnFn(ev.FlyingEntityDestroy.OnClientEvent) or nil
      local keepActive = (Atlas.Config and Atlas.Config.rbc and Atlas.Config.rbc.enabled) or (Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.bees)

      local okLfe, lfeMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.LocalFlyingEntity) end)
      local v16 = okLfe and type(lfeMod) == "table" and type(lfeMod.new) == "function" and lfeMod.new or nil

      if not (v12 and v13 and v14 and v15 and v16 and _RT.hasHookFunction() and _RT.hasGetUpvalue()) then
        if p1 then
          attachRbcFallback(true)
        elseif not keepActive then
          attachRbcFallback(false)
        end
        return
      end

      if p1 then
        if isfunctionhooked(v12) then
          return
        end
        local v17 = os.clock() - 10
        local origMove, origMovePart, origCreate, origDestroy
        local fnMove = function(id, pos, dur)
          if not (Atlas.State and Atlas.Modules and Atlas.Config) then
            if origMove then return origMove(id, pos, dur) end
            return
          end
          local raw = Atlas.Modules.FlyingEntitiesRaw
          local ent = raw and raw[id]
          local hideBees = Atlas.Config.antilag and Atlas.Config.antilag.bees
          if ent and (ent.TypeName ~= "Bee" or not hideBees) then
            ent:MoveTo(pos, dur)
            if 1 < os.clock() - v17 and (ent.TypeName == "Cogmower" or ent.TypeName == "Cogturret") and Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" and Atlas.TaskManager.context then
              v17 = os.clock()
              Atlas.TaskManager.context.cancelled2 = true
            end
          elseif not ent and origMove then
            return origMove(id, pos, dur)
          end
        end
        local fnMovePart = function(id, a2, a3, a4, a5, a6, a7, a8)
          if not (Atlas.State and Atlas.Modules and Atlas.Config) then
            if origMovePart then return origMovePart(id, a2, a3, a4, a5, a6, a7, a8) end
            return
          end
          local raw = Atlas.Modules.FlyingEntitiesRaw
          local ent = raw and raw[id]
          local hideBees = Atlas.Config.antilag and Atlas.Config.antilag.bees
          if ent and (ent.TypeName ~= "Bee" or not hideBees) then
            if 1 < os.clock() - v17 and (ent.TypeName == "Cogmower" or ent.TypeName == "Cogturret") and Atlas.TaskManager and Atlas.TaskManager.status == "farm" and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "rbc" and Atlas.TaskManager.context then
              v17 = os.clock()
              Atlas.TaskManager.context.cancelled2 = true
            end
            ent:MoveToPart(a2, a3, a4, a5, a6, a7, a8)
          elseif not ent and origMovePart then
            return origMovePart(id, a2, a3, a4, a5, a6, a7, a8)
          end
        end
        local fnCreate = function(id, a2, a3, params)
          if not (Atlas.State and Atlas.Modules and Atlas.Config) then
            if origCreate then return origCreate(id, a2, a3, params) end
            return
          end
          local ent = v16(id, a2, a3, params)
          if type(params) == "table" and id ~= nil and Atlas.State.Trackers then
            local bucket = classifyRbcByParams(params.TypeName, params.ClientParams)
            if bucket and Atlas.State.Trackers[bucket] then
              Atlas.State.Trackers[bucket][id] = ent
              Atlas.State.Trackers.rbcmap[id] = bucket
            end
          end
        end
        local fnDestroy = function(id)
          if not (Atlas.State and Atlas.Modules and Atlas.Config) then
            if origDestroy then return origDestroy(id) end
            return
          end
          local raw = Atlas.Modules.FlyingEntitiesRaw
          local ent = raw and raw[id]
          if ent then
            if ent.TypeName ~= "Bee" and Atlas.State.Trackers and Atlas.State.Trackers.rbcmap then
              local bucket = Atlas.State.Trackers.rbcmap[id]
              if bucket and Atlas.State.Trackers[bucket] then
                Atlas.State.Trackers[bucket][id] = nil
              end
              Atlas.State.Trackers.rbcmap[id] = nil
            end
            ent:Destroy()
          elseif origDestroy then
            return origDestroy(id)
          end
        end

        local ok1, r1 = pcall(hookfunction, v12, newcclosure(fnMove))
        ok1 = ok1 and type(r1) == "function"
        if ok1 then origMove = r1; Atlas.State.Session[v12] = r1 end
        local ok2, r2 = false, nil
        if ok1 then ok2, r2 = pcall(hookfunction, v13, newcclosure(fnMovePart)); ok2 = ok2 and type(r2) == "function"; if ok2 then origMovePart = r2; Atlas.State.Session[v13] = r2 end end
        local ok3, r3 = false, nil
        if ok2 then ok3, r3 = pcall(hookfunction, v14, newcclosure(fnCreate)); ok3 = ok3 and type(r3) == "function"; if ok3 then origCreate = r3; Atlas.State.Session[v14] = r3 end end
        local ok4, r4 = false, nil
        if ok3 then ok4, r4 = pcall(hookfunction, v15, newcclosure(fnDestroy)); ok4 = ok4 and type(r4) == "function"; if ok4 then origDestroy = r4; Atlas.State.Session[v15] = r4 end end
        if ok1 and ok2 and ok3 and ok4 then
          scanExistingRbcMobs()
        else
          if ok1 then _RT.restoreFunction(Atlas, v12) end
          if ok2 then _RT.restoreFunction(Atlas, v13) end
          if ok3 then _RT.restoreFunction(Atlas, v14) end
          if ok4 then _RT.restoreFunction(Atlas, v15) end
          attachRbcFallback(true)
        end
        return
      end

      if keepActive then
        return
      end
      if isfunctionhooked(v12) then
        _RT.restoreFunction(Atlas, v12)
        _RT.restoreFunction(Atlas, v13)
        _RT.restoreFunction(Atlas, v14)
        _RT.restoreFunction(Atlas, v15)
      end
      attachRbcFallback(false)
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
  local collectibleTarget = Atlas.Events and Atlas.Events.CollectibleEvent and getConnFn(Atlas.Events.CollectibleEvent.OnClientEvent) or nil
  v12 = Atlas.Config.antilag
  do
    local handleCollectible = (function(_c1_1)
      return function(p1, p2)
        if type(p2) ~= "table" or p2.ID == nil or not (Atlas.State and Atlas.State.Trackers) then
          return
        end
        local v1, now, v3, v4, v5, v6, v7, v8, v10
        if p1 == "Collect" then
          v1 = Atlas.State.Trackers.tokensmap and Atlas.State.Trackers.tokensmap[p2.ID]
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
        elseif p1 == "Spawn" and p2.Pos ~= nil and type(p2.Dur) == "number" then
          local prevEntry = Atlas.State.Trackers.tokensmap and Atlas.State.Trackers.tokensmap[p2.ID]
          if prevEntry then
            local pField = Atlas.State.Trackers.field and Atlas.State.Trackers.field[prevEntry[1]]
            Atlas.State.Trackers.tokensmap[p2.ID] = nil
            if pField then
              if prevEntry[2] and pField[prevEntry[2]] then pField[prevEntry[2]][p2.ID] = nil end
              if prevEntry[3] and pField[prevEntry[3]] then pField[prevEntry[3]][p2.ID] = nil end
            end
            if prevEntry[4] and Atlas.State.Trackers[prevEntry[4]] then
              Atlas.State.Trackers[prevEntry[4]][p2.ID] = nil
            end
          end
          v6 = p2.Pos
          v7 = Atlas.Movement.RawHelper(v6)
          if not v7 and Atlas.State.CurrentField and Atlas.State.CurrentFieldPos
            and Atlas.State.Trackers.field and Atlas.State.Trackers.field[Atlas.State.CurrentField] then
            local cfPos = Atlas.State.CurrentFieldPos
            local cfPart = Atlas.State.CurrentFieldPart
            local cfSz = (cfPart and cfPart.Size) or Atlas.State.CurrentFieldSize
            if cfSz then
              local halfX = cfSz.X * 0.5 + 3.5
              local halfZ = cfSz.Z * 0.5 + 3.5
              if math.abs(v6.X - cfPos.X) <= halfX and math.abs(v6.Z - cfPos.Z) <= halfZ and math.abs(v6.Y - cfPos.Y) <= 24 then
                v7 = Atlas.State.CurrentField
              end
            end
          end
          if not v7 and type(Atlas.Data.FieldBounds) == "table" and Atlas.State.Trackers.field then
            local bestName, bestDistSq = nil, math.huge
            for _, b in ipairs(Atlas.Data.FieldBounds) do
              if b and b.name and Atlas.State.Trackers.field[b.name]
                and v6.X >= (b.min.X - 3.5) and v6.X <= (b.max.X + 3.5)
                and v6.Z >= (b.min.Z - 3.5) and v6.Z <= (b.max.Z + 3.5)
                and v6.Y >= (b.min.Y - 12) and v6.Y <= (b.max.Y + 24) then
                local cx = (b.min.X + b.max.X) * 0.5
                local cz = (b.min.Z + b.max.Z) * 0.5
                local dSq = (v6.X - cx) * (v6.X - cx) + (v6.Z - cz) * (v6.Z - cz)
                if dSq < bestDistSq then
                  bestDistSq = dSq
                  bestName = b.name
                end
              end
            end
            if bestName then
              v7 = bestName
            end
          end
          if not v7 or not (Atlas.State.Trackers.field and Atlas.State.Trackers.field[v7]) then
            v7 = "none"
          end
          v1 = string.match(tostring(p2.Icon or ""), "%d+")
          now = Atlas.State.Trackers.field and (Atlas.State.Trackers.field[v7] or Atlas.State.Trackers.field.none)
          if not now then
            return
          end
          local wo = Atlas.State.WorldObjects or {}
          local isFestiveGiftPrio = (v1 == "1874564120" and Atlas.Config and Atlas.Config.convert and Atlas.Config.convert.festivegift)
          local isExplicitPrio = (wo.autofarm and wo.autofarm[v1]) or isFestiveGiftPrio
          local isExplicitSproutPrio = (wo.sprout and wo.sprout[v1])
          if v1 ~= "1629547638" then
            -- Only Honey Tokens (1472135114) belong to the ignorehoney-gated bucket; Treat Tokens (2028574353) are regular tokens!
            if v1 ~= "1472135114" or isExplicitPrio or isExplicitSproutPrio then
              if Atlas.Config and Atlas.Config.detected and Atlas.Config.detected.tprare and ((wo.rares and wo.rares[v1]) or (p2.Rainbow and wo.rares and wo.rares.Sticker)) then
                Atlas.State.Trackers.rare[p2.ID] = v6
                if Atlas.TaskManager then
                  Atlas.TaskManager.tasks.rare = true
                  if Atlas.TaskManager.task1 and Atlas.TaskManager.context and Atlas.TaskManager.priority.rare < Atlas.TaskManager.task1.priority then
                    Atlas.TaskManager.context.cancelled = true
                    Atlas.State._lastCancelReason = "rare"
                  end
                end
                v3 = nil
                v4 = nil
                v5 = "rare"
              elseif p2.Rainbow then
                now.priotoken[p2.ID] = v6
                now.priotokenloot[p2.ID] = v6
                v3 = "priotoken"
                v4 = "priotokenloot"
                v5 = nil
              elseif isExplicitPrio then
                now.priotoken[p2.ID] = v6
                v3 = "priotoken"
                v4 = nil
                v5 = nil
              elseif _c1_1[v1] then
                now.bufftoken[p2.ID] = { Position = v6, Buff = _c1_1[v1], Icon = v1 }
                v3 = "bufftoken"
                v4 = nil
                v5 = nil
              elseif isExplicitSproutPrio then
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
          if v8 then
            v10 = p2.ID
            v8[v10] = { v7, v3, v4, v5, os.clock() + p2.Dur, v1 }
          end
        end
      end
    end)(v11)
    local _collDedup = {}
    local _collDedupCount = 0
    local function handleCollectibleDedup(p1, p2)
      if type(p2) == "table" and p2.ID ~= nil then
        local key = tostring(p1) .. ":" .. tostring(p2.ID)
        local nowC = os.clock()
        local prevT = _collDedup[key]
        if prevT and (nowC - prevT) < 0.15 then
          return
        end
        if not prevT then
          _collDedupCount = _collDedupCount + 1
          if _collDedupCount > 240 then
            for dk, dt in pairs(_collDedup) do
              if (nowC - dt) >= 0.5 then
                _collDedup[dk] = nil
                _collDedupCount = _collDedupCount - 1
              end
            end
          end
        end
        _collDedup[key] = nowC
      end
      handleCollectible(p1, p2)
    end
    local collHooked = false
    if collectibleTarget and _RT.hasHookFunction() and not isfunctionhooked(collectibleTarget) then
      local origColl = nil
      local wrapColl = function(p1, p2)
        if Atlas.State and Atlas.Config then
          handleCollectibleDedup(p1, p2)
        end
        if not origColl then
          return
        end
        if p1 == "Collect" then
          return origColl(p1, p2)
        elseif p1 == "Spawn" and type(p2) == "table" and p2.Dur then
          local antiLag = Atlas.Config and Atlas.Config.antilag
          if antiLag and antiLag.tokens then
            if antiLag.honeytokens and p2.Icon ~= "rbxassetid://1472135114" then
              return origColl(p1, p2)
            end
            return
          end
          return origColl(p1, p2)
        else
          return origColl(p1, p2)
        end
      end
      local okH, oldH = pcall(hookfunction, collectibleTarget, newcclosure(wrapColl))
      if okH and type(oldH) == "function" then
        origColl = oldH
        Atlas.State.Session[collectibleTarget] = oldH
        collHooked = true
      end
    end
    if Atlas.Events and Atlas.Events.CollectibleEvent and Atlas.Events.CollectibleEvent.OnClientEvent then
      Atlas.ConnectionManager:Add("collectible_fb", Atlas.Events.CollectibleEvent.OnClientEvent:Connect(handleCollectibleDedup))
    end
  end
  Atlas.ConnectionManager.blooms = function(p1)
    local ev = Atlas.Events
    local v2 = ev and ev.PoppablePlant_Spawn and getConnFn(ev.PoppablePlant_Spawn.OnClientEvent) or nil
    local v6 = ev and ev.PoppablePlant_Update and getConnFn(ev.PoppablePlant_Update.OnClientEvent) or nil
    local v8 = ev and ev.PoppablePlant_Remove and getConnFn(ev.PoppablePlant_Remove.OnClientEvent) or nil
    local v10 = Atlas.Config and Atlas.Config.autofarm or {}
    local v11 = Atlas.Config and Atlas.Config.autoquest or {}
    local v12 = Atlas.Config and Atlas.Config.antilag or {}
    local v13 = Atlas.Config and Atlas.Config.face or {}
    local aqBlooms = (v11.enabled == true and v11.nearblooms == true)
    local trackActive = v10.blooms or aqBlooms or v13.blooms
    local anyActive = trackActive or v12.blooms

    local function attachBloomsFallback(enable)
      if enable and anyActive then
        if not Atlas.ConnectionManager:Get("bloom_spawn_fb") and ev and ev.PoppablePlant_Spawn and ev.PoppablePlant_Spawn.OnClientEvent then
          Atlas.ConnectionManager:Add("bloom_spawn_fb", ev.PoppablePlant_Spawn.OnClientEvent:Connect(function(payload)
            if type(payload) ~= "table" or payload.ID == nil or payload.Pos == nil or not (Atlas.State and Atlas.State.Trackers and Atlas.Config) then
              return
            end
            local afB = Atlas.Config.autofarm or {}
            local aqB = Atlas.Config.autoquest or {}
            local fcB = Atlas.Config.face or {}
            local nearOn = (aqB.enabled == true and aqB.nearblooms == true and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.blooms == true)
            local blField = Atlas.Movement.RawHelper(payload.Pos)
            if afB.blooms or nearOn or fcB.blooms then
              Atlas.State.Trackers.bloom[payload.ID] = { Position = payload.Pos, Field = blField, AddedAt = os.clock() }
            end
            if (afB.blooms or nearOn) and Atlas.TaskManager then
              Atlas.TaskManager.tasks.blooms = true
              if blField == Atlas.State.CurrentField and shouldPreemptTask2Routine("blooms") then
                Atlas.TaskManager.context.cancelled2 = true
              end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("bloom_remove_fb") and ev and ev.PoppablePlant_Remove and ev.PoppablePlant_Remove.OnClientEvent then
          Atlas.ConnectionManager:Add("bloom_remove_fb", ev.PoppablePlant_Remove.OnClientEvent:Connect(function(id)
            if id ~= nil and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.bloom then
              Atlas.State.Trackers.bloom[id] = nil
            end
          end))
        end
      elseif not anyActive then
        if Atlas.TaskManager then Atlas.TaskManager.tasks.blooms = nil end
        Atlas.ConnectionManager:Cancel("bloom_spawn_fb")
        Atlas.ConnectionManager:Cancel("bloom_remove_fb")
        if Atlas.State and Atlas.State.Trackers then Atlas.State.Trackers.bloom = {} end
      end
    end

    if not (v10.blooms or aqBlooms) then
      if Atlas.TaskManager then Atlas.TaskManager.tasks.blooms = nil end
      if not v13.blooms and Atlas.State and Atlas.State.Trackers then
        Atlas.State.Trackers.bloom = {}
      end
    end

    if not (v2 and v6 and v8 and _RT.hasHookFunction()) then
      attachBloomsFallback(p1)
      return
    end

    if p1 then
      if isfunctionhooked(v2) then
        return
      end
      local origSpawn, origUpdate, origRemove
      local fnSpawn = function(payload)
        if type(payload) == "table" and payload.ID ~= nil and payload.Pos ~= nil and Atlas.State and Atlas.State.Trackers and Atlas.Config then
          local afB = Atlas.Config.autofarm or {}
          local aqB = Atlas.Config.autoquest or {}
          local fcB = Atlas.Config.face or {}
          local nearOn = (aqB.enabled == true and aqB.nearblooms == true and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.blooms == true)
          local blField = Atlas.Movement.RawHelper(payload.Pos)
          if afB.blooms or nearOn or fcB.blooms then
            Atlas.State.Trackers.bloom[payload.ID] = { Position = payload.Pos, Field = blField, AddedAt = os.clock() }
          end
          if (afB.blooms or nearOn) and Atlas.TaskManager then
            Atlas.TaskManager.tasks.blooms = true
            if blField == Atlas.State.CurrentField and shouldPreemptTask2Routine("blooms") then
              Atlas.TaskManager.context.cancelled2 = true
            end
          end
        end
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.blooms then
          return
        end
        if origSpawn then
          return origSpawn(payload)
        end
      end
      local fnUpdate = function(a1, a2)
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.blooms then
          return
        end
        if origUpdate then
          return origUpdate(a1, a2)
        end
      end
      local fnRemove = function(id)
        if id ~= nil and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.bloom then
          Atlas.State.Trackers.bloom[id] = nil
        end
        if origRemove then
          return origRemove(id)
        end
      end
      local ok1, o1 = pcall(hookfunction, v2, newcclosure(fnSpawn))
      if ok1 and type(o1) == "function" then origSpawn = o1; Atlas.State.Session[v2] = o1 else ok1 = false end
      local ok2, o2 = false, nil
      if ok1 then
        ok2, o2 = pcall(hookfunction, v6, newcclosure(fnUpdate))
        if ok2 and type(o2) == "function" then origUpdate = o2; Atlas.State.Session[v6] = o2 else ok2 = false end
      end
      local ok3, o3 = false, nil
      if ok2 then
        ok3, o3 = pcall(hookfunction, v8, newcclosure(fnRemove))
        if ok3 and type(o3) == "function" then origRemove = o3; Atlas.State.Session[v8] = o3 else ok3 = false end
      end
      if not (ok1 and ok2 and ok3) then
        if ok1 then _RT.restoreFunction(Atlas, v2) end
        if ok2 then _RT.restoreFunction(Atlas, v6) end
        if ok3 then _RT.restoreFunction(Atlas, v8) end
        attachBloomsFallback(true)
      end
      return
    end

    if anyActive then
      return
    end
    if isfunctionhooked(v2) then
      _RT.restoreFunction(Atlas, v2)
      _RT.restoreFunction(Atlas, v6)
      _RT.restoreFunction(Atlas, v8)
    end
    attachBloomsFallback(false)
  end
  Atlas.ConnectionManager.duped = function(p1)
    local ev = Atlas.Events
    local v2 = ev and ev.DupedTokenCreate and getConnFn(ev.DupedTokenCreate.OnClientEvent) or nil
    local v8 = ev and ev.DupedTokenDestroy and getConnFn(ev.DupedTokenDestroy.OnClientEvent) or nil
    local v10 = ev and ev.DupedTokenCharge and getConnFn(ev.DupedTokenCharge.OnClientEvent) or nil
    local v12 = ev and ev.DupedTokenUncharge and getConnFn(ev.DupedTokenUncharge.OnClientEvent) or nil
    local v14 = Atlas.Config and Atlas.Config.autofarm or {}
    local v15 = Atlas.Config and Atlas.Config.autoquest or {}
    local aqDuped = (v15.enabled == true and v15.dupedtokens == true)
    local antiDuped = Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.dupedtokens
    local anyActive = v14.dupedtokens or aqDuped or antiDuped

    local function attachDupedFallback(enable)
      if enable and anyActive then
        if not Atlas.ConnectionManager:Get("duped_create_fb") and ev and ev.DupedTokenCreate and ev.DupedTokenCreate.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_create_fb", ev.DupedTokenCreate.OnClientEvent:Connect(function(payload)
            local afD = Atlas.Config and Atlas.Config.autofarm or {}
            local aqD = Atlas.Config and Atlas.Config.autoquest or {}
            if (afD.dupedtokens or (aqD.enabled == true and aqD.dupedtokens == true)) and type(payload) == "table" and payload.ID ~= nil and Atlas.State and Atlas.State.Trackers then
              local dField = payload.Pos and Atlas.Movement.RawHelper(payload.Pos)
              local tData = { Position = payload.Pos, Icon = payload.Icon, Start = os.clock(), Field = dField }
              local dmap = Atlas.State.WorldObjects and Atlas.State.WorldObjects.dupedmap
              local bucket = (dmap and dmap[payload.Icon]) or "dupedtokens"
              if Atlas.State.Trackers[bucket] then
                Atlas.State.Trackers[bucket][payload.ID] = tData
              end
              if Atlas.TaskManager then
                Atlas.TaskManager.tasks[bucket] = true
                if dField == Atlas.State.CurrentField and shouldPreemptTask2Routine(bucket) then
                  Atlas.TaskManager.context.cancelled2 = true
                end
              end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_destroy_fb") and ev and ev.DupedTokenDestroy and ev.DupedTokenDestroy.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_destroy_fb", ev.DupedTokenDestroy.OnClientEvent:Connect(function(id)
            if id ~= nil and Atlas.State and Atlas.State.Trackers then
              Atlas.State.Trackers.dupedbear[id] = nil
              Atlas.State.Trackers.dupedsmiley[id] = nil
              Atlas.State.Trackers.dupedtokens[id] = nil
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_charge_fb") and ev and ev.DupedTokenCharge and ev.DupedTokenCharge.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_charge_fb", ev.DupedTokenCharge.OnClientEvent:Connect(function(id)
            if id ~= nil and Atlas.State and Atlas.State.Trackers then
              local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
              if obj then obj.ChargeStart = os.clock() end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("duped_uncharge_fb") and ev and ev.DupedTokenUncharge and ev.DupedTokenUncharge.OnClientEvent then
          Atlas.ConnectionManager:Add("duped_uncharge_fb", ev.DupedTokenUncharge.OnClientEvent:Connect(function(id)
            if id ~= nil and Atlas.State and Atlas.State.Trackers then
              local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
              if obj then obj.ChargeStart = nil end
            end
          end))
        end
      elseif not anyActive then
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.dupedsmiley = nil
          Atlas.TaskManager.tasks.dupedbear = nil
          Atlas.TaskManager.tasks.dupedtokens = nil
        end
        Atlas.ConnectionManager:Cancel("duped_create_fb")
        Atlas.ConnectionManager:Cancel("duped_destroy_fb")
        Atlas.ConnectionManager:Cancel("duped_charge_fb")
        Atlas.ConnectionManager:Cancel("duped_uncharge_fb")
        if Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers.dupedbear = {}
          Atlas.State.Trackers.dupedsmiley = {}
          Atlas.State.Trackers.dupedtokens = {}
        end
      end
    end

    if not (v14.dupedtokens or aqDuped) and Atlas.TaskManager then
      Atlas.TaskManager.tasks.dupedsmiley = nil
      Atlas.TaskManager.tasks.dupedbear = nil
      Atlas.TaskManager.tasks.dupedtokens = nil
    end

    if not (v2 and v8 and v10 and v12 and _RT.hasHookFunction()) then
      attachDupedFallback(p1)
      return
    end

    if p1 then
      if isfunctionhooked(v2) then
        return
      end
      local origCreate, origDestroy, origCharge, origUncharge
      local fnCreate = function(payload)
        local afD = Atlas.Config and Atlas.Config.autofarm or {}
        local aqD = Atlas.Config and Atlas.Config.autoquest or {}
        if (afD.dupedtokens or (aqD.enabled == true and aqD.dupedtokens == true)) and type(payload) == "table" and payload.ID ~= nil and Atlas.State and Atlas.State.Trackers then
          local dField = payload.Pos and Atlas.Movement.RawHelper(payload.Pos)
          local tData = { Position = payload.Pos, Icon = payload.Icon, Start = os.clock(), Field = dField }
          local dmap = Atlas.State.WorldObjects and Atlas.State.WorldObjects.dupedmap
          local bucket = (dmap and dmap[payload.Icon]) or "dupedtokens"
          if Atlas.State.Trackers[bucket] then
            Atlas.State.Trackers[bucket][payload.ID] = tData
          end
          if Atlas.TaskManager then
            Atlas.TaskManager.tasks[bucket] = true
            if dField == Atlas.State.CurrentField and shouldPreemptTask2Routine(bucket) then
              Atlas.TaskManager.context.cancelled2 = true
            end
          end
        end
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.dupedtokens then
          return
        end
        if origCreate then
          return origCreate(payload)
        end
      end
      local fnDestroy = function(id, a2)
        if id ~= nil and Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers.dupedbear[id] = nil
          Atlas.State.Trackers.dupedsmiley[id] = nil
          Atlas.State.Trackers.dupedtokens[id] = nil
        end
        if origDestroy then
          return origDestroy(id, a2)
        end
      end
      local fnCharge = function(id)
        if id ~= nil and Atlas.State and Atlas.State.Trackers then
          local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
          if obj then obj.ChargeStart = os.clock() end
        end
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.dupedtokens then
          return
        end
        if origCharge then
          return origCharge(id)
        end
      end
      local fnUncharge = function(id)
        if id ~= nil and Atlas.State and Atlas.State.Trackers then
          local obj = Atlas.State.Trackers.dupedtokens[id] or Atlas.State.Trackers.dupedsmiley[id] or Atlas.State.Trackers.dupedbear[id]
          if obj then obj.ChargeStart = nil end
        end
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.dupedtokens then
          return
        end
        if origUncharge then
          return origUncharge(id)
        end
      end
      local ok1, o1 = pcall(hookfunction, v2, newcclosure(fnCreate))
      if ok1 and type(o1) == "function" then origCreate = o1; Atlas.State.Session[v2] = o1 else ok1 = false end
      local ok2, o2 = false, nil
      if ok1 then
        ok2, o2 = pcall(hookfunction, v8, newcclosure(fnDestroy))
        if ok2 and type(o2) == "function" then origDestroy = o2; Atlas.State.Session[v8] = o2 else ok2 = false end
      end
      local ok3, o3 = false, nil
      if ok2 then
        ok3, o3 = pcall(hookfunction, v10, newcclosure(fnCharge))
        if ok3 and type(o3) == "function" then origCharge = o3; Atlas.State.Session[v10] = o3 else ok3 = false end
      end
      local ok4, o4 = false, nil
      if ok3 then
        ok4, o4 = pcall(hookfunction, v12, newcclosure(fnUncharge))
        if ok4 and type(o4) == "function" then origUncharge = o4; Atlas.State.Session[v12] = o4 else ok4 = false end
      end
      if not (ok1 and ok2 and ok3 and ok4) then
        if ok1 then _RT.restoreFunction(Atlas, v2) end
        if ok2 then _RT.restoreFunction(Atlas, v8) end
        if ok3 then _RT.restoreFunction(Atlas, v10) end
        if ok4 then _RT.restoreFunction(Atlas, v12) end
        attachDupedFallback(true)
      end
      return
    end

    if anyActive then
      return
    end
    if isfunctionhooked(v2) then
      _RT.restoreFunction(Atlas, v2)
      _RT.restoreFunction(Atlas, v8)
      _RT.restoreFunction(Atlas, v10)
      _RT.restoreFunction(Atlas, v12)
    end
    attachDupedFallback(false)
  end
  do
    local lastFlowersScanAt = 0
    local function wantLeavesTracking()
      local af = Atlas.Config and Atlas.Config.autofarm
      if af and af.leaves then
        return true
      end
      local aq = Atlas.Config and Atlas.Config.autoquest
      if aq and aq.enabled then
        if aq.pollen then
          return true
        end
        local qt = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks
        if qt and (qt.sparkles or qt.leaves) then
          return true
        end
      end
      return false
    end

    local function wantLeavesActiveTask()
      local af = Atlas.Config and Atlas.Config.autofarm
      if af and af.leaves then
        return true
      end
      local aq = Atlas.Config and Atlas.Config.autoquest
      if aq and aq.enabled then
        local qt = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks
        if qt and (qt.sparkles or qt.leaves) then
          return true
        end
      end
      return false
    end

    local function trackFlowerEffect(Q, allowCancel)
      if not Q or not (Atlas.State and Atlas.State.Trackers) then
        return false
      end
      local n = Q.Name
      local lfPar = Q.Parent
      if not lfPar then
        return false
      end
      if (n == "LeafBurst" or n == "Sparkles") and wantLeavesTracking() then
        local okEn, isEn = pcall(function() return Q.Enabled end)
        if okEn and isEn == false then
          return false
        end
        local okBp, isBp = pcall(function() return lfPar:IsA("BasePart") or lfPar:IsA("Part") end)
        if not okBp then
          isBp = (lfPar.Position ~= nil)
        end
        if isBp and lfPar.Position then
          local lfField = Atlas.Movement.RawHelper(lfPar.Position)
          local cur = Atlas.State.Trackers.leaves[lfPar]
          if cur and cur.Kind == "Sparkles" and n == "LeafBurst" and cur.Particle and cur.Particle.Parent then
            cur.AddedAt = os.clock()
            if not cur.Field then cur.Field = lfField end
          else
            Atlas.State.Trackers.leaves[lfPar] = { AddedAt = os.clock(), Field = lfField, Kind = n, Particle = Q }
          end
          if Atlas.TaskManager and wantLeavesActiveTask() then
            Atlas.TaskManager.tasks.leaves = true
            if allowCancel and lfField == Atlas.State.CurrentField and Atlas.TaskManager.task2 and Atlas.TaskManager.context and not Atlas.TaskManager.context.avoid then
              if Atlas.TaskManager.priority.leaves < Atlas.TaskManager.task2.priority then
                Atlas.TaskManager.context.cancelled2 = true
              end
            end
          end
          local afSp = Atlas.Config and Atlas.Config.autofarm
          if n == "Sparkles" and afSp and afSp.leaves and afSp.sparklesany ~= false
            and lfField and lfField ~= "Ant Field"
            and Atlas.State.FieldTokens and Atlas.State.FieldTokens[lfField]
            and Atlas.TaskManager then
            local blockedByBoss = false
            if Atlas.Features and type(Atlas.Features.IsFieldBlockedByBoss) == "function" then
              blockedByBoss = Atlas.Features.IsFieldBlockedByBoss(lfField) == true
            else
              local isMR = Atlas.Features and Atlas.Features.IsMonsterReady
              if lfField == "Stump Field" and isMR and isMR("StumpSnail") then
                blockedByBoss = true
              elseif lfField == "Coconut Field" and isMR and isMR("CoconutCrab") then
                blockedByBoss = true
              elseif lfField == "Mountain Top Field" and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo then
                blockedByBoss = true
              end
            end
            if not blockedByBoss then
              Atlas.TaskManager.tasks.sparkles = true
              local t1Name = Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
              if allowCancel and t1Name and t1Name ~= "sparkles"
                and not (t1Name == "stumpsnail" and lfField == "Stump Field")
                and Atlas.TaskManager.context and Atlas.TaskManager.priority.sparkles
                and Atlas.TaskManager.priority.sparkles < Atlas.TaskManager.task1.priority then
                Atlas.TaskManager.context.cancelled = true
              end
            end
          end
          return true
        end
      elseif n == "FireParticles" then
        Atlas.State.Trackers.antfire[lfPar] = os.clock()
        return true
      end
      return false
    end

    local function scanExistingFlowers(force)
      if not wantLeavesTracking() then
        return
      end
      local now = os.clock()
      if not force and (now - lastFlowersScanAt) < 1.5 then
        return
      end
      lastFlowersScanAt = now
      local flowers = workspace and workspace:FindFirstChild("Flowers")
      if not (flowers and flowers.GetDescendants) then
        return
      end
      Atlas.ThreadManager:Add("flowers_scan", function()
        local okD, descList = pcall(flowers.GetDescendants, flowers)
        if not (okD and type(descList) == "table") then
          return
        end
        for idx, d in ipairs(descList) do
          if not (Atlas.State and Atlas.State.Trackers) or not wantLeavesTracking() then
            return
          end
          if d and (d.Name == "Sparkles" or d.Name == "LeafBurst") then
            trackFlowerEffect(d, false)
          end
          if idx % 600 == 0 then
            task.wait()
          end
        end
      end)
    end

    Atlas.Features.ScanFlowerEffects = scanExistingFlowers

    Atlas.ConnectionManager.flowers = function(p1)
      if p1 then
        if Atlas.ConnectionManager:Get("flowers") then
          if wantLeavesTracking() then
            scanExistingFlowers(false)
          end
          return
        end
        local flowers = workspace and workspace:FindFirstChild("Flowers")
        if flowers then
          local onAdd = function(Q)
            if not trackFlowerEffect(Q, true) and Q and wantLeavesTracking() then
              local spChild = Q.FindFirstChild and Q:FindFirstChild("Sparkles") or nil
              if spChild then
                trackFlowerEffect(spChild, true)
              end
              local lfChild = Q.FindFirstChild and Q:FindFirstChild("LeafBurst") or nil
              if lfChild then
                trackFlowerEffect(lfChild, true)
              end
            end
          end
          Atlas.ConnectionManager:Add("flowers", flowers.DescendantAdded:Connect(onAdd))
          local onRem = function(S)
            if not S or not (Atlas.State and Atlas.State.Trackers) then
              return
            end
            local par = S.Parent
            if not par then
              return
            end
            local n = S.Name
            if n == "LeafBurst" or n == "Sparkles" then
              local cur = Atlas.State.Trackers.leaves[par]
              if cur then
                local remSpark = (n ~= "Sparkles") and par:FindFirstChild("Sparkles") or nil
                local remLeaf = (n ~= "LeafBurst") and par:FindFirstChild("LeafBurst") or nil
                if remSpark and remSpark ~= S then
                  cur.Kind = "Sparkles"
                  cur.Particle = remSpark
                elseif remLeaf and remLeaf ~= S then
                  cur.Kind = "LeafBurst"
                  cur.Particle = remLeaf
                elseif not cur.Particle or cur.Particle == S or not cur.Particle.Parent then
                  Atlas.State.Trackers.leaves[par] = nil
                end
              end
            elseif n == "FireParticles" then
              Atlas.State.Trackers.antfire[par] = nil
            end
          end
          Atlas.ConnectionManager:Add("flowers2", flowers.DescendantRemoving:Connect(onRem))
          if wantLeavesTracking() then
            scanExistingFlowers(true)
          end
        end
        return
      end
      local keepLeaves = wantLeavesTracking()
      if not keepLeaves then
        if Atlas.State and Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" then
          table.clear(Atlas.State.Trackers.leaves)
        end
        if Atlas.TaskManager and Atlas.TaskManager.tasks then
          Atlas.TaskManager.tasks.leaves = nil
          Atlas.TaskManager.tasks.sparkles = nil
        end
      end
      local aqAnts = Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.ants
      if keepLeaves or aqAnts or (Atlas.Config and Atlas.Config.combat and Atlas.Config.combat.ant) then
        return
      end
      Atlas.ThreadManager:Cancel("flowers_scan")
      Atlas.ConnectionManager:Cancel("flowers")
      Atlas.ConnectionManager:Cancel("flowers2")
      if Atlas.State and Atlas.State.Trackers then
        Atlas.State.Trackers.leaves = {}
        Atlas.State.Trackers.antfire = {}
      end
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.leaves = nil
      end
    end
  end
  Atlas.ConnectionManager.hiddenstickers = function(p1)
    if p1 and Atlas.State then
      Atlas.State._nextHiddenStickerScan = nil
    end
    local ev = Atlas.Events and Atlas.Events.HiddenStickerEvent
    local v11 = ev and getConnFn(ev.OnClientEvent) or nil
    local keepActive = (Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.hiddenstickers) or (Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.hiddenstickers)

    local function attachHsFallback(enable)
      if enable then
        if not Atlas.ConnectionManager:Get("hiddenstickers_fb") and ev and ev.OnClientEvent then
          Atlas.ConnectionManager:Add("hiddenstickers_fb", ev.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" and payload.CFrame and Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.hiddenstickers and Atlas.TaskManager then
              if Atlas.State then Atlas.State._nextHiddenStickerScan = nil end
              Atlas.TaskManager:Cancel("hiddenstickers", true, Atlas.TaskManager.task1, "cancelled", true)
            end
          end))
        end
      elseif not keepActive then
        Atlas.ConnectionManager:Cancel("hiddenstickers_fb")
      end
    end

    if not (v11 and _RT.hasHookFunction()) then
      attachHsFallback(p1)
      return
    end
    if p1 then
      if isfunctionhooked(v11) then
        return
      end
      local origHs
      local wrapHs = function(payload)
        if origHs then
          origHs(payload)
        end
        if type(payload) == "table" and payload.CFrame and Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.hiddenstickers and Atlas.TaskManager then
          if Atlas.State then Atlas.State._nextHiddenStickerScan = nil end
          Atlas.TaskManager:Cancel("hiddenstickers", true, Atlas.TaskManager.task1, "cancelled", true)
        end
      end
      local okH, oldH = pcall(hookfunction, v11, newcclosure(wrapHs))
      if okH and type(oldH) == "function" then
        origHs = oldH
        Atlas.State.Session[v11] = oldH
      else
        attachHsFallback(true)
      end
      return
    end
    if keepActive then
      return
    end
    if isfunctionhooked(v11) then
      _RT.restoreFunction(Atlas, v11)
    end
    attachHsFallback(false)
  end
  v145 = Atlas.ConnectionManager
  v144 = Atlas.ConnectionManager.Add
  v6 = Atlas.Services.GetService("LogService").MessageOut
  v149 = function(p1, p2)
    if p2 ~= Enum.MessageType.MessageError or type(p1) ~= "string" then
      return
    end
    local isAvatarAssetNoise = string.find(p1, "SurfaceAppearance", 1, true) ~= nil
      or string.find(p1, "PBR textures may not be visible", 1, true) ~= nil
    if not isAvatarAssetNoise and Atlas.Telemetry and type(Atlas.Telemetry.RecordError) == "function" then
      pcall(Atlas.Telemetry.RecordError, "LogService", p1)
    end
    if not (Atlas.Net and Atlas.Net.MainSocket) or not string.find(p1, "Luraph Script:", 1, true) then
      return
    end
    pcall(function()
      Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "error", message = p1, v = Atlas.Version or "" }))
    end)
  end
  v144(v145, "logs", v6:Connect(v149))
  Atlas.ConnectionManager.marks = function(p1)
    local ev = Atlas.Events and Atlas.Events.StationEvent
    local v3 = ev and getConnFn(ev.OnClientEvent) or nil
    local v11 = Atlas.Config and Atlas.Config.autofarm or {}
    local antiMarks = Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.marks
    local aqMarks = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.Config.autoquest.pollen) == true
    local trackActive = v11.precisemark or v11.dupedtokens or v11.marks or aqMarks
    local anyActive = trackActive or antiMarks

    local function onMarkSpawn(payload)
      if type(payload) ~= "table" or payload.Id == nil or not payload.Model or not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      local basePart = payload.Model:FindFirstChild("Base")
      if basePart then
        local mField = (basePart.Position and Atlas.Movement and Atlas.Movement.RawHelper) and Atlas.Movement.RawHelper(basePart.Position) or nil
        Atlas.State.Trackers.mark[payload.Id] = { Position = basePart.Position, Radius = payload.Radius or 10, Field = mField, AddedAt = os.clock(), Model = payload.Model }
        local markId = payload.Id
        local markModel = payload.Model
        task.spawn(function()
          local sign = markModel and markModel.Parent and markModel:WaitForChild("Sign", 1)
          local decal = sign and sign:FindFirstChild("FrontDecal")
          if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mark and Atlas.State.Trackers.mark[markId] and decal and string.find(tostring(decal.Texture or ""), "8173559749", 1, true) then
            Atlas.State.Trackers.precisemark[markId] = true
          end
        end)
      end
    end

    local function attachMarksFallback(enable)
      if enable and anyActive then
        if not Atlas.ConnectionManager:Get("marks_fb") and ev and ev.OnClientEvent then
          Atlas.ConnectionManager:Add("marks_fb", ev.OnClientEvent:Connect(function(payload, act)
            local afM = Atlas.Config and Atlas.Config.autofarm or {}
            local qMarks = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.marks) == true
            if act == "Spawn" and (afM.precisemark or afM.dupedtokens or afM.marks or qMarks) then
              onMarkSpawn(payload)
            elseif act == "AnimDestroy" and type(payload) == "table" and payload.Id ~= nil and Atlas.State and Atlas.State.Trackers then
              Atlas.State.Trackers.precisemark[payload.Id] = nil
              Atlas.State.Trackers.mark[payload.Id] = nil
            end
          end))
        end
      elseif not anyActive then
        Atlas.ConnectionManager:Cancel("marks_fb")
        if Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers.precisemark = {}
          Atlas.State.Trackers.mark = {}
        end
      end
    end

    if not (v3 and _RT.hasHookFunction()) then
      attachMarksFallback(p1)
      return
    end
    if p1 then
      if isfunctionhooked(v3) then
        return
      end
      local origMarks
      local wrapMarks = function(payload, act)
        local afM = Atlas.Config and Atlas.Config.autofarm or {}
        local qMarks = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.marks) == true
        if act == "Spawn" and (afM.precisemark or afM.dupedtokens or afM.marks or qMarks) then
          onMarkSpawn(payload)
          if not (Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.marks) and origMarks then
            return origMarks(payload, act)
          end
          return
        elseif act == "AnimDestroy" then
          if type(payload) == "table" and payload.Id ~= nil and Atlas.State and Atlas.State.Trackers then
            Atlas.State.Trackers.precisemark[payload.Id] = nil
            Atlas.State.Trackers.mark[payload.Id] = nil
          end
          if origMarks then
            return origMarks(payload, act)
          end
          return
        end
        if Atlas.Config and Atlas.Config.antilag and Atlas.Config.antilag.marks then
          return
        end
        if origMarks then
          return origMarks(payload, act)
        end
      end
      local okH, oldH = pcall(hookfunction, v3, newcclosure(wrapMarks))
      if okH and type(oldH) == "function" then
        origMarks = oldH
        Atlas.State.Session[v3] = oldH
      else
        attachMarksFallback(true)
      end
      return
    end
    if anyActive then
      return
    end
    if isfunctionhooked(v3) then
      _RT.restoreFunction(Atlas, v3)
    end
    attachMarksFallback(false)
  end
  Atlas.ConnectionManager.passives = function(p1)
    local ev = Atlas.Events and Atlas.Events.PlayerAbilityEvent
    local v3 = ev and getConnFn(ev.OnClientEvent) or nil

    local function processPassives(payload)
      if type(payload) ~= "table" or not (Atlas.State and Atlas.State.Trackers) then
        return
      end
      for k, v in pairs(payload) do
        if type(v) == "table" then
          if k == "X-Flame" then
            if v.Action == "Use" then
              Atlas.State.Trackers.xflame = nil
              if Atlas.TaskManager then
                Atlas.TaskManager.tasks.xflame = os.clock() + 12
                if Atlas.TaskManager.task2 and Atlas.TaskManager.context and Atlas.TaskManager.priority.xflame < Atlas.TaskManager.task2.priority then
                  Atlas.TaskManager.context.cancelled2 = true
                end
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
      end
    end

    local function attachPassivesFallback(enable)
      local afPass = Atlas.Config and Atlas.Config.autofarm
      if enable then
        if not Atlas.ConnectionManager:Get("passives_fb") and ev and ev.OnClientEvent then
          Atlas.ConnectionManager:Add("passives_fb", ev.OnClientEvent:Connect(processPassives))
        end
      else
        if afPass and (afPass.xflame or afPass.scorching) then
          return
        end
        Atlas.ConnectionManager:Cancel("passives_fb")
        if Atlas.State and Atlas.State.Trackers then
          Atlas.State.Trackers.xflame = nil
          Atlas.State.Trackers.scorching = nil
        end
      end
    end

    if not (v3 and _RT.hasHookFunction()) then
      attachPassivesFallback(p1)
      return
    end
    if p1 then
      if isfunctionhooked(v3) then
        return
      end
      local origPassives
      local wrapPassives = function(payload)
        processPassives(payload)
        if origPassives then
          return origPassives(payload)
        end
      end
      local okH, oldH = pcall(hookfunction, v3, newcclosure(wrapPassives))
      if okH and type(oldH) == "function" then
        origPassives = oldH
        Atlas.State.Session[v3] = oldH
      else
        attachPassivesFallback(true)
      end
      return
    end
    local afPass = Atlas.Config and Atlas.Config.autofarm
    if afPass and (afPass.xflame or afPass.scorching) then
      return
    end
    if isfunctionhooked(v3) then
      _RT.restoreFunction(Atlas, v3)
    end
    attachPassivesFallback(false)
  end
  do
    local okQb, qbAsk = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.QuestionBox).Ask end)
    local qbTarget = okQb and type(qbAsk) == "function" and qbAsk or nil
    if qbTarget and _RT.hasHookFunction() and not isfunctionhooked(qbTarget) then
      local origAsk = nil
      local wrapAsk = function(p1, p2)
        local isAuto = Atlas.State and Atlas.State.IsRunning
          and Atlas.Config and ((Atlas.Config.autofarm and Atlas.Config.autofarm.enabled) or (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled))
          and Atlas.TaskManager and Atlas.TaskManager.task1
          and (Atlas.TaskManager.task1.name == "amulet" or Atlas.TaskManager.task1.name == "progression" or Atlas.TaskManager.task1.name == "autoprog")
        local anyAutoAmulet = Atlas.State and Atlas.State.IsRunning and Atlas.Config and (
          (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Config.autoprog.auto_amulets)
          or (Atlas.Config.amulet and (Atlas.Config.amulet.kb or Atlas.Config.amulet.ant or Atlas.Config.amulet.snail or Atlas.Config.amulet.cog or Atlas.Config.amulet.moonenabled or Atlas.Config.amulet.starenabled))
        )
        local p1Str = type(p1) == "string" and p1 or ""
        if p1Str == "Equip the new amulet?" or string.find(p1Str, "Equip the new amulet", 1, true) then
          if (Atlas.State and (Atlas.State._autoAcceptingAmulet == true
            or (Atlas.State._autoAcceptingAmuletUntil and os.clock() < Atlas.State._autoAcceptingAmuletUntil)))
            or isAuto or anyAutoAmulet then
            return true
          end
        elseif p1Str == "Spend 500 billion honey to guarantee 2 passive abilities?" or string.find(p1Str, "guarantee 2 passive", 1, true) then
          if isAuto then
            local t1Name = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name
            if t1Name == "amulet" then
              return (Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.rolldouble) and true or false
            end
            return false
          end
        end
        if origAsk then
          return origAsk(p1, p2)
        end
      end
      local okH, oldH = pcall(hookfunction, qbTarget, newcclosure(wrapAsk))
      if okH and type(oldH) == "function" then
        origAsk = oldH
        Atlas.State.Session[qbTarget] = oldH
      end
    end
  end
  -- Headless popup suppression hooks (only active while Atlas.State._headlessAmuletUntil or _suppressBlenderGui is set)
  if _RT.hasHookFunction() then
    local rpMod = Atlas.Modules and Atlas.Modules.RewardsPopUp
    if type(rpMod) == "table" and type(rpMod.Show) == "function" and not isfunctionhooked(rpMod.Show) then
      local origShow = nil
      local showWrap = function(...)
        if Atlas.State and Atlas.State._headlessAmuletUntil and os.clock() < Atlas.State._headlessAmuletUntil then
          return
        end
        if origShow then
          return origShow(...)
        end
      end
      local okS, oldS = pcall(hookfunction, rpMod.Show, newcclosure(showWrap))
      if okS and type(oldS) == "function" then
        origShow = oldS
        Atlas.State.Session[rpMod.Show] = oldS
      end
    end
    local okBG, bgMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BlenderGui) end)
    if okBG and type(bgMod) == "table" then
      Atlas.Modules.BlenderGui = bgMod
      if type(bgMod.Open) == "function" and not isfunctionhooked(bgMod.Open) then
        local origOpen = nil
        local openWrap = function(...)
          if Atlas.State and Atlas.State._suppressBlenderGui == true then
            return
          end
          if origOpen then
            return origOpen(...)
          end
        end
        local okO, oldO = pcall(hookfunction, bgMod.Open, newcclosure(openWrap))
        if okO and type(oldO) == "function" then
          origOpen = oldO
          Atlas.State.Session[bgMod.Open] = oldO
        end
      end
    end
  end
  v149 = function()
    if Atlas.UI and Atlas.UI.ScreenGui then
      Atlas.UI.ScreenGui.Enabled = false
    end
  end
  Atlas.ConnectionManager:Add("robloxmenu", Atlas.Services.GetService("GuiService").MenuOpened:Connect(v149))
  v149 = function()
    if Atlas.UI and Atlas.UI.ScreenGui then
      Atlas.UI.ScreenGui.Enabled = true
    end
  end
  Atlas.ConnectionManager:Add("robloxmenu2", Atlas.Services.GetService("GuiService").MenuClosed:Connect(v149))
  v149 = function(p1)
    if not p1 or p1.Name ~= "Macroware" then
      return
    end
    if Atlas.Movement then
      Atlas.Movement.MoveInField = nil
    end
    if Atlas.UI and Atlas.UI.ScreenGui then
      pcall(function() Atlas.UI.ScreenGui:Destroy() end)
    end
  end
  local guiContainers = {}
  local okCg, cgInst = pcall(Atlas.Services.GetService, "CoreGui")
  if okCg and cgInst then
    local okConn, connCg = pcall(function() return cgInst.ChildAdded:Connect(v149) end)
    if okConn and connCg then
      Atlas.ConnectionManager:Add("scripts", connCg)
      table.insert(guiContainers, cgInst)
    end
  end
  if type(gethui) == "function" then
    local okHui, resHui = pcall(gethui)
    if okHui and resHui then
      table.insert(guiContainers, resHui)
      local okHConn, connH = pcall(function() return resHui.ChildAdded:Connect(v149) end)
      if okHConn and connH then
        Atlas.ConnectionManager:Add("scripts_hui", connH)
      end
    end
  end
  for _, container in ipairs(guiContainers) do
    local okFc, foundMw = pcall(function() return container:FindFirstChild("Macroware") end)
    if okFc and foundMw then
      if Atlas.Movement then Atlas.Movement.MoveInField = nil end
      if Atlas.UI and Atlas.UI.ScreenGui then pcall(function() Atlas.UI.ScreenGui:Destroy() end) end
    end
  end
  return
end
