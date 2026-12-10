-- ============================================================================
-- Atlas BSS :: features/rbc.lua
-- Robo Bear Challenge (quest/bee/upgrade rerollers, cog upgrades, round runner & challenge starter)
-- ============================================================================

local M = {}

local function safeStatCall(Atlas, fn, ...)
  if type(fn) ~= "function" then
    return false, nil
  end
  return pcall(Atlas.ClientStatCache, fn, ...)
end

local function resolveDialogGui(Atlas)
  local ref = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
  if ref and ref.Parent then
    return ref
  end
  local r19 = Atlas._R and Atlas._R[19]
  if r19 and r19.Parent then
    if Atlas.State then
      Atlas.State.GuiRefs = Atlas.State.GuiRefs or {}
      Atlas.State.GuiRefs.Dialog = r19
    end
    return r19
  end
  local lp = Atlas.Player and Atlas.Player.LocalPlayer
  local pg = lp and lp:FindFirstChild("PlayerGui")
  local sg = pg and pg:FindFirstChild("ScreenGui")
  local found = sg and sg:FindFirstChild("NPC")
  if found and Atlas.State then
    Atlas.State.GuiRefs = Atlas.State.GuiRefs or {}
    Atlas.State.GuiRefs.Dialog = found
  end
  return found
end

function M.initCore(Atlas)
  local _R = Atlas._R
  local rbcRefs = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.RBC or {}
  local antFieldMin = Atlas.State and Atlas.State.AntFieldMin
  local antFieldMax = Atlas.State and Atlas.State.AntFieldMax
  local rbpGui = rbcRefs.gui
  local rbpBox = rbcRefs.box
  local startRoundBtn = rbcRefs.startRoundBtn
  local questScreen = rbcRefs.questScreen
  local beeScreen = rbcRefs.beeScreen
  local upgradeScreen = rbcRefs.upgradeScreen
  local endScreen = rbcRefs.endScreen
  local minigameLayer = _R[18]

  local function resolveRoboBearPrompt()
    if rbpGui and rbpGui.Parent and rbpBox and rbpBox.Parent then
      return rbpGui
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local found = sg and sg:FindFirstChild("RoboBearPrompt")
    if found then
      rbpGui = found
      local mf = found:FindFirstChild("MainFrame")
      rbpBox = mf and mf:FindFirstChild("Box") or nil
      if rbpBox then
        startRoundBtn = rbpBox:FindFirstChild("StartRoundButton")
        questScreen = rbpBox:FindFirstChild("QuestSelectScreen")
        beeScreen = rbpBox:FindFirstChild("BeeSelectScreen")
        upgradeScreen = rbpBox:FindFirstChild("UpgradeSelectScreen")
        endScreen = rbpBox:FindFirstChild("EndScreen")
      end
      Atlas.State.GuiRefs = Atlas.State.GuiRefs or {}
      Atlas.State.GuiRefs.RBC = {
        gui = rbpGui,
        box = rbpBox,
        startRoundBtn = startRoundBtn,
        questScreen = questScreen,
        beeScreen = beeScreen,
        upgradeScreen = upgradeScreen,
        endScreen = endScreen,
      }
    end
    return rbpGui
  end

  local function resolveMinigameLayer()
    if minigameLayer and minigameLayer.Parent then
      return minigameLayer
    end
    local ref = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.MinigameLayer
    if ref and ref.Parent then
      minigameLayer = ref
      return minigameLayer
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local found = sg and sg:FindFirstChild("MinigameLayer")
    if found then
      minigameLayer = found
      if Atlas.State and Atlas.State.GuiRefs then
        Atlas.State.GuiRefs.MinigameLayer = found
      end
    end
    return minigameLayer
  end

  local function waitDebounce(ctx, key, screenObj, delaySec)
    local rbcData = Atlas.Data and Atlas.Data.RBCData
    if not rbcData then
      return false
    end
    local waitUntil = rbcData[key]
    if type(waitUntil) == "number" and os.clock() < waitUntil then
      while not ctx.cancelled and screenObj and screenObj.Visible and os.clock() < waitUntil do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if ctx.cancelled then
        return true
      end
    end
    rbcData[key] = os.clock() + delaySec
    return false
  end

  local function scoreQuestTask(taskObj)
    if type(taskObj) ~= "table" then
      return 0
    end
    if taskObj.Type == "Convert Pollen" then
      return -25
    end
    local preset = tostring((Atlas.Config.rbc and Atlas.Config.rbc.preset) or "Red")
    local trackers = Atlas.State and Atlas.State.Trackers or {}
    local presetMap = trackers[string.lower(preset) .. "fieldsmap"]
    if taskObj.Color == preset or (taskObj.Zone and type(presetMap) == "table" and presetMap[taskObj.Zone]) then
      return 2
    end
    local whiteMap = trackers.whitefieldsmap
    if taskObj.Color == "White" or (taskObj.Zone and type(whiteMap) == "table" and whiteMap[taskObj.Zone]) then
      return 1
    end
    if preset == "Blue" then
      local redMap = trackers.redfieldsmap
      if taskObj.Color == "Red" or (taskObj.Zone and type(redMap) == "table" and redMap[taskObj.Zone]) then
        return -1
      end
    elseif preset == "Red" then
      local blueMap = trackers.bluefieldsmap
      if taskObj.Color == "Blue" or (taskObj.Zone and type(blueMap) == "table" and blueMap[taskObj.Zone]) then
        return -1
      end
    end
    if taskObj.Color or taskObj.Zone then
      return 0
    end
    if taskObj.Type == "Collect Goo" or taskObj.Type == "Make Honey" or taskObj.Type == "Collect Pollen" then
      return 8
    end
    return 0
  end

  local function handleQuestSelect(ctx, stats, challenge)
    if waitDebounce(ctx, "questselect", questScreen, 0.3) then
      return
    end
    local opts = type(challenge) == "table" and challenge.ActiveQuestOptions
    if type(opts) ~= "table" or #opts == 0 then
      return
    end

    local quests = {}
    local hasConvertOption = false
    for idx, q in ipairs(opts) do
      if type(q) == "table" then
        local descParts = {}
        local tasks = type(q.Tasks) == "table" and q.Tasks or {}
        for _, t in ipairs(tasks) do
          if type(t) == "table" then
            if t.Type == "Convert Pollen" then
              hasConvertOption = true
            end
            local okD, desc = safeStatCall(Atlas, Atlas.Modules.Quests.GetTaskDescription, stats, t)
            if okD and desc ~= nil then
              table.insert(descParts, tostring(desc))
            end
          end
        end
        Atlas.UI.Console.log("Quest", idx, "(" .. tostring(q.Reward or 0), "cogs):", table.concat(descParts, ", "))
        table.insert(quests, { index = idx, reward = tonumber(q.Reward) or 0, tasks = tasks })
      end
    end

    if #quests == 0 then
      return
    end

    local rerollBtn = rbpBox and rbpBox:FindFirstChild("RerollButton")
    local rbcCfg = Atlas.Config.rbc
    local curRound = tonumber(challenge.Round) or 1

    local function hasConvertTask(q)
      for _, t in ipairs(q.tasks) do
        if t.Type == "Convert Pollen" then
          return true
        end
      end
      return false
    end

    if rbcCfg.rerollquests and curRound >= (tonumber(rbcCfg.rerollquestsmin) or 10)
      and rerollBtn and rerollBtn.Visible and rerollBtn.BackgroundTransparency == 0 then
      local preset = tostring(rbcCfg.preset or "Red")
      local trackers = Atlas.State and Atlas.State.Trackers or {}
      local presetMap = trackers[string.lower(preset) .. "fieldsmap"]
      local whiteMap = trackers.whitefieldsmap
      local allBad = true
      for _, q in ipairs(quests) do
        local qHasConvert = hasConvertTask(q)
        if not (qHasConvert and not rbcCfg.cogconvert) then
          for _, t in ipairs(q.tasks) do
            local isGood = false
            if t.Type == "Convert Pollen" and rbcCfg.cogconvert then
              isGood = true
            elseif not t.Color and not t.Zone and (t.Type == "Collect Goo" or t.Type == "Make Honey" or t.Type == "Collect Pollen") then
              isGood = true
            elseif t.Color == preset or (t.Zone and type(presetMap) == "table" and presetMap[t.Zone]) then
              isGood = true
            elseif t.Color == "White" or (t.Zone and type(whiteMap) == "table" and whiteMap[t.Zone]) then
              isGood = true
            end
            if isGood then
              allBad = false
              break
            end
          end
        end
        if not allBad then
          break
        end
      end
      local shouldReroll = allBad

      if shouldReroll then
        if waitDebounce(ctx, "reroll", questScreen, 0.3) then
          return
        end
        Atlas.UI.Console.log("Rerolling Quests")
        local txtObj = rerollBtn:FindFirstChild("Text1")
        local prevText = txtObj and txtObj.Text or nil
        local startClock = os.clock()
        Atlas.Events.RoboBearReroll:FireServer()
        while not ctx.cancelled and questScreen and questScreen.Visible and os.clock() - startClock < 2 do
          if txtObj and prevText ~= nil and txtObj.Text ~= prevText then
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return true
      end
    end

    local function totalTaskScore(q)
      local s = 0
      for _, t in ipairs(q.tasks) do
        s = s + scoreQuestTask(t)
      end
      return s
    end

    local preferHighestCog = rbcCfg.highestcog and curRound <= (tonumber(rbcCfg.highestcogmax) or 9)
    table.sort(quests, function(a, b)
      if not rbcCfg.cogconvert then
        local aConv, bConv = hasConvertTask(a), hasConvertTask(b)
        if aConv ~= bConv then
          return not aConv
        end
      end
      if preferHighestCog then
        if rbcCfg.cogconvert or not (hasConvertTask(a) or hasConvertTask(b)) then
          if a.reward ~= b.reward then
            return a.reward > b.reward
          end
        end
      end
      local sa = totalTaskScore(a)
      local sb = totalTaskScore(b)
      if sa ~= sb then
        return sa > sb
      end
      if a.reward ~= b.reward then
        return a.reward > b.reward
      end
      return a.index < b.index
    end)

    local chosen = quests[1]
    local startClock = os.clock()
    Atlas.UI.Console.log("Picked Quest", chosen.index)
    Atlas.Events.RoboBearQuestSelect:FireServer(chosen.index)
    while not ctx.cancelled and questScreen and questScreen.Visible and os.clock() - startClock < 2 do
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    return true
  end

  local function handleBeeSelect(ctx, stats, challenge)
    if waitDebounce(ctx, "beeselect", beeScreen, 0.3) then
      return
    end
    local honeycomb = type(stats) == "table" and stats.Honeycomb
    if type(honeycomb) ~= "table" or type(challenge) ~= "table" then
      return
    end

    local rbcCfg = Atlas.Config.rbc
    local rbcData = Atlas.Data.RBCData
    local curRound = tonumber(challenge.Round) or 1
    local rerollBtn = rbpBox and rbpBox:FindFirstChild("RerollButton")

    -- Reroll bees until Digital Bee appears in ActiveBees (up to rerollbeesmax per round)
    if rbcCfg.rerollbees and rerollBtn and rerollBtn.Visible and rerollBtn.BackgroundTransparency == 0 then
      local curRerolls = (rbcData.reroll_bees_round == curRound) and (tonumber(rbcData.rerollbees) or 0) or 0
      if curRerolls < (tonumber(rbcCfg.rerollbeesmax) or 0) then
        local hasDigital = false
        if type(challenge.ActiveBees) == "table" then
          for colKey, rowMap in pairs(challenge.ActiveBees) do
            if type(rowMap) == "table" and type(honeycomb[colKey]) == "table" then
              for rowKey in pairs(rowMap) do
                local cell = honeycomb[colKey][rowKey]
                if type(cell) == "table" and cell.Type == "Digital" then
                  hasDigital = true
                  break
                end
              end
            end
            if hasDigital then
              break
            end
          end
        end
        if not hasDigital and type(challenge.ActiveBeeOptions) == "table" then
          for _, coord in ipairs(challenge.ActiveBeeOptions) do
            if type(coord) == "table" and coord[1] ~= nil and coord[2] ~= nil then
              local colTbl = honeycomb["x" .. tostring(coord[1])]
              local optBee = type(colTbl) == "table" and colTbl["y" .. tostring(coord[2])] or nil
              if type(optBee) == "table" and optBee.Type == "Digital" then
                hasDigital = true
                break
              end
            end
          end
        end
        if not hasDigital then
          if waitDebounce(ctx, "rerollbees", beeScreen, 0.3) then
            return
          end
          rbcData.rerollbees = curRerolls + 1
          rbcData.reroll_bees_round = curRound
          local txtObj = rerollBtn:FindFirstChild("Text1")
          local prevText = txtObj and txtObj.Text or nil
          local startClock = os.clock()
          Atlas.Events.RoboBearReroll:FireServer()
          while not ctx.cancelled and beeScreen and beeScreen.Visible and os.clock() - startClock < 2 do
            if txtObj and prevText ~= nil and txtObj.Text ~= prevText then
              break
            end
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          return true
        end
      end
    end

    local beeOpts = challenge.ActiveBeeOptions
    if type(beeOpts) ~= "table" or #beeOpts == 0 then
      return
    end

    local presetBees = rbcData[string.lower(tostring(rbcCfg.preset or "Red")) .. "bees"]
    local bestBee = nil
    for idx, coord in ipairs(beeOpts) do
      if type(coord) == "table" and coord[1] ~= nil and coord[2] ~= nil then
        local colTbl = honeycomb["x" .. tostring(coord[1])]
        local bee = type(colTbl) == "table" and colTbl["y" .. tostring(coord[2])] or nil
        if type(bee) == "table" then
          local isMutated = type(bee.Mutas) == "table" and next(bee.Mutas) ~= nil
          local hasBeequip = type(bee.Equips) == "table" and bee.Equips[1] ~= nil
          local prio = 100
          if bee.Type == "Digital" then
            prio = 0
          else
            local custom = (type(rbcCfg.beepriority) == "table") and rbcCfg.beepriority[bee.Type] or nil
            if type(custom) == "table" and curRound >= (tonumber(custom[2]) or 0) and custom[1] then
              prio = custom[1]
            elseif type(presetBees) == "table" and presetBees[bee.Type] then
              prio = presetBees[bee.Type]
            end
          end

          local isGifted = false
          if type(bee.Traits) == "table" then
            for _, tr in ipairs(bee.Traits) do
              if tr == "Gifted" then
                isGifted = true
                break
              end
            end
          end
          local lvl = tonumber(bee.Lvl) or 0

          local isBetter = false
          if not bestBee then
            isBetter = true
          elseif prio < bestBee.priority then
            isBetter = true
          elseif prio == bestBee.priority then
            if isGifted ~= bestBee.gifted then
              isBetter = isGifted
            elseif hasBeequip ~= bestBee.beequip then
              isBetter = hasBeequip
            elseif isMutated ~= bestBee.mutated then
              isBetter = isMutated
            elseif lvl > bestBee.lvl then
              isBetter = true
            end
          end

          if isBetter then
            bestBee = {
              index = idx,
              priority = prio,
              beequip = hasBeequip,
              mutated = isMutated,
              gifted = isGifted,
              lvl = lvl,
            }
          end
        end
      end
    end

    local mf = rbpGui and rbpGui:FindFirstChild("MainFrame")
    local activeTxt = mf and mf:FindFirstChild("ActiveBeesTxt")
    local prevTxt = activeTxt and activeTxt.Text or nil
    local startClock = os.clock()
    Atlas.Events.RoboBearBeeSelect:FireServer(bestBee and bestBee.index or 1)
    while not ctx.cancelled and beeScreen and beeScreen.Visible and os.clock() - startClock < 2 do
      if activeTxt and prevTxt ~= nil and activeTxt.Text ~= prevTxt then
        break
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    return true
  end

  local function handleUpgradeSelect(ctx, stats, challenge)
    local opts = type(challenge) == "table" and challenge.ActiveUpgradeOptions
    if type(opts) ~= "table" then
      return
    end
    local activeUpgrades = type(challenge.ActiveUpgrades) == "table" and challenge.ActiveUpgrades or {}
    local curCogs = (type(stats) == "table" and type(stats.Eggs) == "table" and tonumber(stats.Eggs.Cog)) or 0
    local rbcCfg = Atlas.Config.rbc
    local rbcData = Atlas.Data.RBCData
    local curRound = tonumber(challenge.Round) or 1
    local canReroll = true

    for idx, opt in ipairs(opts) do
      if opt ~= "None" and type(opt) == "table" then
        local upgName = opt[1]
        local upgCost = tonumber(opt[2]) or 0
        local isLocked = opt[3] == true

        local isCogUpgrade = rbcCfg.cogupgrades and rbcData.cogupgrades[upgName]
        local nextLvl = 1
        for _, owned in ipairs(activeUpgrades) do
          if type(owned) == "table" and owned[1] == upgName then
            nextLvl = (tonumber(owned[2]) or 0) + 1
            break
          end
        end

        local wantBuy = isCogUpgrade == true
        if not wantBuy and rbcCfg.upgrades and type(rbcCfg.upgrades2) == "table" then
          local rule = rbcCfg.upgrades2[upgName]
          if type(rule) == "table" and rule[1] and nextLvl <= (tonumber(rule[3]) or 0) then
            local roundBl = type(rule[4]) == "table" and rule[4] or nil
            if not (roundBl and roundBl["Round " .. tostring(curRound)]) then
              if curCogs < upgCost and rule[2] and not isLocked then
                if waitDebounce(ctx, "upgradelock", upgradeScreen, 0.3) then
                  return true
                end
                opt[3] = true
                local lockFrame = upgradeScreen and upgradeScreen:FindFirstChild("LockFrame")
                local lockBtn = lockFrame and lockFrame:FindFirstChild("Button" .. tostring(idx))
                if lockBtn then
                  lockBtn.ImageTransparency = 0
                end
                Atlas.Events.RoboBearUpgradeLock:FireServer(idx, true)
              end
              wantBuy = true
            end
          end
        end

        if wantBuy and curCogs < upgCost then
          canReroll = false
        end

        if wantBuy and curCogs >= upgCost then
          if waitDebounce(ctx, "upgradeselect", upgradeScreen, 0.3) then
            return true
          end
          local startClock = os.clock()
          Atlas.Events.RoboBearUpgradeSelect:FireServer(idx)
          Atlas.UI.Console.log("Upgrading", upgName, "to level", nextLvl)
          while not ctx.cancelled and upgradeScreen and upgradeScreen.Visible and os.clock() - startClock < 2 do
            local okO, liveOpts = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get, nil, { "RoboChallenges", "ActiveChallenge", "ActiveUpgradeOptions" })
            if not okO or type(liveOpts) ~= "table" or liveOpts[idx] == "None" then
              break
            end
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          return true
        end
      end
    end

    local rerollBtn = rbpBox and rbpBox:FindFirstChild("RerollButton")
    if canReroll and rbcCfg.rerollupgrades and rerollBtn and rerollBtn.Visible and rerollBtn.BackgroundTransparency == 0 then
      local curRerolls = (rbcData.reroll_upgrades_round == curRound) and (tonumber(rbcData.reroll_upgrades) or 0) or 0
      if curRerolls < (tonumber(rbcCfg.rerollupgradesmax) or 0) then
        if waitDebounce(ctx, "rerollupgrades", upgradeScreen, 0.3) then
          return
        end
        Atlas.UI.Console.log("Rerolling Upgrades")
        rbcData.reroll_upgrades = curRerolls + 1
        rbcData.reroll_upgrades_round = curRound
        local txtObj = rerollBtn:FindFirstChild("Text1")
        local prevText = txtObj and txtObj.Text or nil
        local startClock = os.clock()
        Atlas.Events.RoboBearReroll:FireServer()
        while not ctx.cancelled and upgradeScreen and upgradeScreen.Visible and os.clock() - startClock < 2 do
          if txtObj and prevText ~= nil and txtObj.Text ~= prevText then
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        return true
      end
    end
    return
  end

  -- === Task: menus ===
  local task_Menus = function(ctx)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return
    end
    if not (antFieldMin and antFieldMax) then
      antFieldMin = Atlas.State and Atlas.State.AntFieldMin
      antFieldMax = Atlas.State and Atlas.State.AntFieldMax
      if not (antFieldMin and antFieldMax) then
        local fz = workspace and workspace:FindFirstChild("FlowerZones")
        local af = fz and fz:FindFirstChild("Ant Field")
        if af and af.Position and af.Size and af.Position.Magnitude > 5 then
          local half = (af.Size + Vector3.new(3, 30, 9)) * 0.5
          local center = af.Position + Vector3.new(-2, 0, 0)
          antFieldMin = center - half
          antFieldMax = center + half
          if Atlas.State then
            Atlas.State.AntFieldMin = antFieldMin
            Atlas.State.AntFieldMax = antFieldMax
          end
        end
      end
    end
    local pos = hrp.Position
    if antFieldMin and antFieldMax
      and pos.X >= antFieldMin.X and pos.X <= antFieldMax.X
      and pos.Y >= antFieldMin.Y and pos.Y <= antFieldMax.Y
      and pos.Z >= antFieldMin.Z and pos.Z <= antFieldMax.Z
      and Atlas.Features.DoAntChallenge
      and Atlas.Features.DoAntChallenge(ctx, antFieldMin, antFieldMax) then
      return true
    end

    resolveRoboBearPrompt()
    if rbpGui and rbpGui.Visible then
      if Atlas.Config.rbc and Atlas.Config.rbc.enabled then
        Atlas.UI.Console.status(true, "RBC: Selecting prompt")
        local menuLoopStart = os.clock()
        local lastProgressClock = menuLoopStart
        local lastScreenSig = ""
        while not ctx.cancelled and rbpGui.Visible and Atlas.Services.RunService.Heartbeat:Wait() do
          local isEndScreen = endScreen and endScreen.Visible
          local qVis = questScreen and questScreen.Visible
          local bVis = beeScreen and beeScreen.Visible
          local uVis = upgradeScreen and upgradeScreen.Visible
          local sVis = startRoundBtn and startRoundBtn.Visible
          local sig = tostring(isEndScreen) .. "|" .. tostring(qVis) .. "|" .. tostring(bVis) .. "|" .. tostring(uVis) .. "|" .. tostring(sVis)
          local nowClock = os.clock()
          if sig ~= lastScreenSig then
            lastScreenSig = sig
            lastProgressClock = nowClock
          elseif (nowClock - lastProgressClock) > 20 or (nowClock - menuLoopStart) > 60 then
            Atlas.UI.Console.warn("RBC prompt stuck for >20s; closing prompt box")
            safeStatCall(Atlas, Atlas.Modules.RoboBearGuiClose)
            pcall(function() rbpGui.Visible = false end)
            if rbpBox then
              pcall(function() rbpBox.Visible = false end)
            end
            break
          end

          local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
          local challenge = okS and type(stats) == "table" and type(stats.RoboChallenges) == "table" and stats.RoboChallenges.ActiveChallenge or nil
          if challenge then
            if qVis then
              if handleQuestSelect(ctx, stats, challenge) then
                lastProgressClock = os.clock()
                continue
              end
            elseif bVis then
              if handleBeeSelect(ctx, stats, challenge) then
                lastProgressClock = os.clock()
                continue
              end
            elseif uVis then
              if (Atlas.Config.rbc.cogupgrades or Atlas.Config.rbc.upgrades or Atlas.Config.rbc.rerollupgrades) and handleUpgradeSelect(ctx, stats, challenge) then
                lastProgressClock = os.clock()
                continue
              end
            end
          end

          if sVis then
            local rbcCfg = Atlas.Config.rbc
            if not isEndScreen and rbcCfg and rbcCfg.disableround and type(challenge) == "table" then
              local finished = tonumber(challenge.FinishedRound) or 0
              if finished + 1 >= (tonumber(rbcCfg.minround) or 15) then
                Atlas.UI.Console.log("RBC: Reached disable round limit; closing prompt and disabling Auto RBC")
                safeStatCall(Atlas, Atlas.Modules.RoboBearGuiClose)
                pcall(function() rbpGui.Visible = false end)
                local rbcEl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.rbc and Atlas.UI.Elements.rbc.enabled
                if rbcEl and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                  pcall(Atlas.UI.Controls.ToggleSwitch, rbcEl, false)
                else
                  rbcCfg.enabled = false
                end
                break
              end
            end
            local rbcData = Atlas.Data.RBCData
            if type(rbcData.starttime) == "number" then
              local dt = os.clock() - rbcData.starttime
              if dt < 0.25 then
                task.wait(0.25 - dt)
              end
            end
            local fireStart = os.clock()
            rbcData.starttime = fireStart
            local evName = isEndScreen and "RoboBearClaimRewards" or "RoboBearRoundStart"
            local ev = Atlas.Events and Atlas.Events[evName]
            if ev and ev.FireServer then
              pcall(ev.FireServer, ev)
            end
            if isEndScreen then
              safeStatCall(Atlas, Atlas.Modules.RoboBearGuiClose)
            end
            while not ctx.cancelled and rbpGui.Visible and os.clock() - fireStart < 2 do
              Atlas.Services.RunService.Heartbeat:Wait()
            end
            if ctx.cancelled then
              return true
            end
          end
        end
        if ctx.cancelled then
          return true
        end
      else
        task.wait(0.25)
        return true
      end
    end

    local curDialogGui = resolveDialogGui(Atlas)
    if curDialogGui and curDialogGui.Visible then
      Atlas.State.Quests.Current = nil
      Atlas.State.Quests.lastcheck = 0
      local closedDialog = Atlas.State.Quests.Dialog(ctx, curDialogGui)
      task.wait(0.25)
      safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Update)
      if Atlas.State.Quests and type(Atlas.State.Quests.ResetNpcBackoff) == "function" then
        pcall(Atlas.State.Quests.ResetNpcBackoff)
      end
      if Atlas.Features and type(Atlas.Features.WakePlanters) == "function" then
        pcall(Atlas.Features.WakePlanters)
      end
      if Atlas.Features and Atlas.Features.AutoProg and Atlas.Features.AutoProg.OnQuestStateChanged then
        pcall(Atlas.Features.AutoProg.OnQuestStateChanged)
      end
      if closedDialog then
        return true
      end
    end

    local curMinigameLayer = resolveMinigameLayer()
    if curMinigameLayer and curMinigameLayer.Visible and Atlas.Features.MemoryMatch then
      for _, child in ipairs(curMinigameLayer:GetChildren()) do
        local guiGrid = child:FindFirstChild("GuiGrid")
        local okPos, yScale = pcall(function() return child.Position.Y.Scale end)
        if guiGrid and okPos and yScale ~= 1 then
          local chancesFrame = child:FindFirstChild("ChancesFrame")
          local countLbl = chancesFrame and chancesFrame:FindFirstChild("CountLabel")
          if countLbl and countLbl.Text ~= "0" then
            for _, item in ipairs(guiGrid:GetChildren()) do
              if item:FindFirstChild("MemoryMatchGuiSlot") then
                local mmSlots = {}
                for _, slotChild in ipairs(item:GetChildren()) do
                  if slotChild and slotChild.Name == "MemoryMatchGuiSlot" then
                    table.insert(mmSlots, slotChild)
                  end
                end
                if #mmSlots > 0 and Atlas.Features.MemoryMatch:Do(ctx, child, mmSlots) then
                  return true
                else
                  break
                end
              end
            end
          end
        end
      end
    end
    return
  end
  Atlas.TaskManager:Add("menus", task_Menus)

  Atlas.Data.RBCData = {
    bluebees = {
      Windy = 1,
      Bear = 2,
      Tabby = 3,
      Vicious = 4,
      Cobalt = 5,
      Basic = 6,
      Cool = 7,
      Fuzzy = 8,
      Music = 9,
      Rage = 10,
      Commander = 11,
      Frosty = 12,
      Bubble = 13,
      Tadpole = 14,
      Looker = 15,
      Ninja = 16,
      Bomber = 17,
      Buoyant = 18,
      Bucko = 19,
      Bumble = 20,
      Shocked = 21,
      Gummy = 22,
      Puppy = 23,
    },
    redbees = {
      Vicious = 1,
      Bear = 2,
      Tabby = 3,
      Photon = 4,
      Festive = 5,
      Crimson = 6,
      Basic = 7,
      Riley = 8,
      Rad = 9,
      Brave = 10,
      Commander = 11,
      Carpenter = 12,
      Precise = 13,
      Spicy = 14,
      Vector = 15,
      Fuzzy = 16,
    },
    whitebees = {
      Tabby = 1,
      Bear = 2,
      Photon = 3,
      Gummy = 4,
      Vector = 5,
    },
    cogupgrades = {
      Botnet = true,
      Credit = true,
      RAM = true,
      Subscribe = true,
      beeBay = true,
      ["Stack Overflow"] = true,
    },
  }

  local function computeTasksProgress(tasks, stats)
    local out = {}
    if type(tasks) ~= "table" then
      return out
    end
    for idx, t in ipairs(tasks) do
      local tDef = type(t) == "table" and Atlas.Modules.TaskTypes and Atlas.Modules.TaskTypes[t.Type]
      if type(tDef) == "table" and type(tDef.GetStat) == "function" then
        local okVal, curVal = safeStatCall(Atlas, tDef.GetStat, t, stats)
        local startVal = tonumber(t.StartValue) or 0
        local delta = math.max(0, (okVal and tonumber(curVal) or 0) - startVal)
        local amt = tonumber(t.Amount) or 0
        local ratio = amt > 0 and math.min(1, delta / amt) or 1
        out[idx] = ratio
      else
        out[idx] = 1
      end
    end
    return out
  end

  local function addLineAvoid(avoidMap, pStart, pEnd, step)
    if not pStart or not pEnd or type(step) ~= "number" or step <= 0 then
      return
    end
    local diff = pEnd - pStart
    local dist = diff.Magnitude
    if dist < step then
      return
    end
    local unit = diff.Unit
    for i = 1, math.floor(dist / step) - 1 do
      avoidMap[pStart + unit * (i * step)] = 15
    end
  end

  -- === Task: rbc ===
  local task_Rbc = function(ctx)
    local okInit, initStats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    local challenge = okInit and type(initStats) == "table" and type(initStats.RoboChallenges) == "table" and initStats.RoboChallenges.ActiveChallenge or nil
    if not challenge or challenge.RoundState == "Complete" or challenge.RoundState == "Lost" then
      Atlas.TaskManager.tasks.rbc = nil
      return
    end

    local rbcCfg = Atlas.Config.rbc
    if rbcCfg.quitround and (tonumber(challenge.Round) or 0) >= (tonumber(rbcCfg.minround) or 15) then
      local quitStart = os.clock()
      Atlas.Events.RoboBearRoundEnd:FireServer(true)
      while not ctx.cancelled and os.clock() - quitStart < 4 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      Atlas.TaskManager.tasks.rbc = nil
      return true
    end

    local toysTask, stackerTask, boostersTask, convertTask = nil, nil, nil, nil
    for _, t in ipairs(Atlas.TaskManager.queue or {}) do
      if t.name == "toys" then
        toysTask = t
      elseif t.name == "stacker" then
        stackerTask = t
      elseif t.name == "boostersmaintain" then
        boostersTask = t
      end
    end
    for _, t in ipairs(Atlas.TaskManager.fallback or {}) do
      if t.name == "convert" then
        convertTask = t
        break
      end
    end

    local activeQuest = challenge.ActiveQuest
    if type(activeQuest) ~= "table" or type(activeQuest.Tasks) ~= "table" then
      return
    end
    local questTasks = activeQuest.Tasks
    local honeycomb = type(initStats.Honeycomb) == "table" and initStats.Honeycomb or {}
    local hasDigitalBee = false
    if type(challenge.ActiveBees) == "table" then
      for colKey, rowMap in pairs(challenge.ActiveBees) do
        if type(rowMap) == "table" and type(honeycomb[colKey]) == "table" then
          for rowKey in pairs(rowMap) do
            local cell = honeycomb[colKey][rowKey]
            if type(cell) == "table" and cell.Type == "Digital" then
              hasDigitalBee = true
              break
            end
          end
        end
        if hasDigitalBee then
          break
        end
      end
    end

    local farmOpts = { ignoremats = true, ignoremask = true }
    local targetMob = nil
    local mobDeadClock = nil
    local isGoldCog = nil
    local mobPos = nil
    local trackers = Atlas.State and Atlas.State.Trackers or {}
    local equipGear = Atlas.Features.EquipGear

    local lastStatPollAt = 0
    local cachedStats = initStats
    local cachedChal = challenge
    local cachedProgress = nil
    local lastBuffUseAt = 0
    local lastRbcBoostAt = 0

    while not ctx.cancelled and Atlas.Services.RunService.Heartbeat:Wait() do
      local nowLoop = os.clock()
      local roundNumNow = tonumber(challenge.Round) or 0
      if stackerTask and stackerTask.fn then
        if rbcCfg.stacker then
          if roundNumNow >= (tonumber(rbcCfg.stackerround) or 20)
            and stackerTask.fn(Atlas.TaskManager.context, true) then
            return true
          end
        elseif Atlas.Config.toys and Atlas.Config.toys.enabled and Atlas.Config.toys.stacker then
          if stackerTask.fn(Atlas.TaskManager.context, true) then
            return true
          end
        end
      end
      if Atlas.Config.toys and Atlas.Config.toys.enabled and Atlas.Config.toys.wealthclock
        and toysTask and toysTask.fn and toysTask.fn(Atlas.TaskManager.context, true) then
        return true
      end

      if challenge.Round == 10 or challenge.Round == 20 then
        local redMask = rbcCfg.redmask
        if rbcCfg.mask and (tonumber(challenge.Round) or 0) >= (tonumber(rbcCfg.maskmin) or 5)
          and redMask
          and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear(redMask))
          and not (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped(redMask))
          and not (Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff(redMask))
          and equipGear and equipGear(ctx, redMask) then
          return true
        end
      end

      if not cachedProgress or (nowLoop - lastStatPollAt) >= 0.2 then
        lastStatPollAt = nowLoop
        local okS, freshStats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
        cachedStats = okS and freshStats or nil
        cachedChal = type(cachedStats) == "table" and type(cachedStats.RoboChallenges) == "table" and cachedStats.RoboChallenges.ActiveChallenge or nil
        if not cachedChal or cachedChal.RoundState == "Complete" or cachedChal.RoundState == "Lost" then
          Atlas.TaskManager.tasks.rbc = nil
          return
        end
        cachedProgress = computeTasksProgress(questTasks, cachedStats)
      end

      local curStats = cachedStats
      local liveChal = cachedChal
      local progress = cachedProgress
      local gooTasks = {}

      if targetMob and not targetMob.Alive then
        if not mobDeadClock then
          mobDeadClock = os.clock()
        end
        local clearDelay = isGoldCog and 5 or 1
        if os.clock() - mobDeadClock > clearDelay then
          targetMob = nil
        end
      end

      local matContext = rbcCfg.materials and { RBC = true, Round = liveChal.Round, Quests = {} } or nil
      local hasIncomplete = false
      local needCogmower = false
      local desiredColor = nil
      local desiredField = nil

      for idx, t in ipairs(questTasks) do
        if (progress[idx] or 0) < 1 then
          hasIncomplete = true
          if matContext then
            if t.Type == "Defeat Monsters" then
              if t.MonsterType == "Cogmower" then
                matContext.Quests["Kill Cogmowers"] = true
              elseif t.MonsterType == "Mechsquito" then
                matContext.Quests["Kill Mechsquitos"] = true
              elseif t.MonsterType == "Mega Mechsquito" then
                matContext.Quests["Kill Mega Mechsquitos"] = true
              end
            elseif t.Type == "Collect Goo" then
              matContext.Quests.Honey = true
              matContext.Quests.Goo = true
            elseif (t.Type == "Make Honey" or t.Type == "Collect Pollen") and not t.Color and not t.Zone then
              matContext.Quests.Honey = true
            end
          end

          if t.Type == "Collect Goo" then
            table.insert(gooTasks, t)
          end
          if t.Type == "Convert Pollen" then
            local lp = Atlas.Player and Atlas.Player.LocalPlayer
            local cs = lp and lp:FindFirstChild("CoreStats")
            local pol = cs and cs:FindFirstChild("Pollen") and cs.Pollen.Value or 0
            local cap = cs and cs:FindFirstChild("Capacity") and cs.Capacity.Value or 0
            local ratio = cap > 0 and (pol / cap) or 0
            local convThresh = (rbcCfg.preset == "Blue") and 0.5 or 0.25
            if (pol > (tonumber(t.Amount) or 0) or ratio > convThresh) and convertTask and convertTask.fn then
              if convertTask.fn(ctx, true) then
                return true
              end
            end
          elseif t.Type == "Defeat Monsters" then
            if t.MonsterType == "Cogmower" then
              needCogmower = true
            end
          elseif t.Color or t.Zone then
            if t.Color == rbcCfg.preset then
              desiredColor = { t.Color, 1 }
            elseif t.Color == "White" then
              if not desiredColor or desiredColor[2] > 2 then
                desiredColor = { t.Color, 2 }
              end
            elseif t.Color and not desiredColor then
              desiredColor = { t.Color, 3 }
            end
            if t.Zone then
              local presetFields = trackers[string.lower(tostring(rbcCfg.preset or "Red")) .. "fieldsmap"]
              if type(presetFields) == "table" and presetFields[t.Zone] then
                desiredField = { t.Zone, 1 }
              elseif type(trackers.whitefieldsmap) == "table" and trackers.whitefieldsmap[t.Zone] then
                if not desiredField or desiredField[2] > 2 then
                  desiredField = { t.Zone, 2 }
                end
              elseif not desiredField then
                desiredField = { t.Zone, 3 }
              end
            end
          end
        end
      end

      if not hasIncomplete then
        Atlas.TaskManager.tasks.rbc = nil
        return true
      end

      -- Target gold cogmower or regular cogmower
      if not targetMob then
        if rbcCfg.goldcog and (tonumber(liveChal.Round) or 0) <= (tonumber(rbcCfg.goldcogmax) or 6) then
          for _, gc in pairs(trackers.goldcog or {}) do
            local gcField = gc.Pos and Atlas.Movement.RawHelper(gc.Pos)
            if gcField and Atlas.State.FieldTokens and Atlas.State.FieldTokens[gcField] then
              isGoldCog = true
              mobDeadClock = nil
              targetMob = gc
              break
            end
          end
        end
        if not targetMob and needCogmower then
          local hrp = Atlas.Player and Atlas.Player.HRP
          local closestMob, closestDistSq = nil, nil
          for _, cm in pairs(trackers.cog or {}) do
            local cmField = cm.Pos and Atlas.Movement.RawHelper(cm.Pos)
            if cmField and Atlas.State.FieldTokens and Atlas.State.FieldTokens[cmField] and hrp then
              local dx = cm.Pos.X - hrp.Position.X
              local dz = cm.Pos.Z - hrp.Position.Z
              local dSq = dx * dx + dz * dz
              if not closestMob or dSq < closestDistSq then
                closestMob = cm
                closestDistSq = dSq
              end
            end
          end
          if closestMob then
            mobDeadClock = nil
            isGoldCog = nil
            targetMob = closestMob
          end
        end
      end

      if targetMob then
        if targetMob.Pos then
          mobPos = targetMob.Pos
        end
        local mobField = mobPos and Atlas.Movement.RawHelper(mobPos)
        if mobField then
          Atlas.UI.Console.status(true, "Killing", isGoldCog and "gold cogmower" or "cogmower", "in", mobField)
          desiredField = { mobField, 1 }
        end
      end

      farmOpts.origin = targetMob and mobPos or nil
      farmOpts.range = (targetMob and mobPos) and 44 or nil

      if not desiredField then
        local colorKey = (desiredColor and desiredColor[1]) or rbcCfg.preset or "Blue"
        local lowCol = string.lower(tostring(colorKey))
        local bestF = nil
        if rbcCfg.homepage and type(liveChal.ActiveUpgrades) == "table" then
          local hpLvl = 0
          for _, ownedUpg in ipairs(liveChal.ActiveUpgrades) do
            if type(ownedUpg) == "table" and ownedUpg[1] == "Homepage" then
              hpLvl = tonumber(ownedUpg[2]) or 0
              break
            end
          end
          if hpLvl >= (tonumber(rbcCfg.homepagemin) or 1) then
            local hpField = (lowCol == "red" and "Mushroom Field")
              or (lowCol == "blue" and "Blue Flower Field")
              or "Sunflower Field"
            if Atlas.State and Atlas.State.FieldTokens and Atlas.State.FieldTokens[hpField] then
              bestF = hpField
            end
          end
        end
        if not bestF then
          bestF = rbcCfg["best" .. lowCol .. "field"]
        end
        if type(bestF) ~= "string" then
          local fList = trackers[lowCol .. "fields"]
          bestF = (type(fList) == "table" and fList[1]) or "Rose Field"
        end
        desiredField = { bestF, 4 }
      end

      local liveRoundForBoost = tonumber(liveChal.Round) or roundNumNow
      if rbcCfg.boosters and liveRoundForBoost >= (tonumber(rbcCfg.boostersround) or 1)
        and boostersTask and boostersTask.fn and (nowLoop - lastRbcBoostAt) >= 5 then
        lastRbcBoostAt = nowLoop
        if boostersTask.fn(Atlas.TaskManager.context, true, desiredField[1]) then
          return true
        end
      end

      if matContext then
        if desiredColor then
          if desiredColor[1] == "Blue" then
            matContext.Quests["Blue Pollen"] = true
          elseif desiredColor[1] == "Red" then
            matContext.Quests["Red Pollen"] = true
          elseif desiredColor[1] == "White" then
            matContext.Quests["White Pollen"] = true
          end
        else
          local df = desiredField[1]
          if trackers.bluefieldsmap and trackers.bluefieldsmap[df] then
            matContext.Quests["Blue Pollen"] = true
          elseif trackers.redfieldsmap and trackers.redfieldsmap[df] then
            matContext.Quests["Red Pollen"] = true
          elseif trackers.whitefieldsmap and trackers.whitefieldsmap[df] then
            matContext.Quests["White Pollen"] = true
          end
        end
      end

      local needGooHere = false
      for _, gt in ipairs(gooTasks) do
        if (not gt.Color and not gt.Zone)
          or (gt.Color and desiredColor and gt.Color == desiredColor[1])
          or (gt.Zone and gt.Zone == desiredField[1]) then
          needGooHere = true
          break
        end
      end

      if not targetMob and (rbcCfg.mask or rbcCfg.tool) then
        local gearColor = nil
        if desiredColor then
          gearColor = string.lower(desiredColor[1])
        elseif desiredField[1] == "Mountain Top Field" then
          if rbcCfg.preset == "Red" or rbcCfg.preset == "Blue" then
            gearColor = string.lower(rbcCfg.preset)
          end
        end
        if not gearColor then
          if trackers.redfieldsmap and trackers.redfieldsmap[desiredField[1]] then
            gearColor = "red"
          elseif trackers.bluefieldsmap and trackers.bluefieldsmap[desiredField[1]] then
            gearColor = "blue"
          else
            gearColor = "white"
          end
        end
        local liveRoundNum = tonumber(liveChal.Round) or 1
        local ownsGear = Atlas.Features and Atlas.Features.OwnsGear
        local isGearEq = Atlas.Features and Atlas.Features.IsGearEquipped
        local isGearBackoff = Atlas.Features and Atlas.Features.IsGearOnBackoff
        if liveRoundNum ~= 10 and liveRoundNum ~= 20 and rbcCfg.mask and liveRoundNum >= (tonumber(rbcCfg.maskmin) or 5) then
          local maskName = rbcCfg[gearColor .. "mask"]
          if maskName and Atlas.Player.Character and not Atlas.Player.Character:FindFirstChild(maskName)
            and (not isGearEq or not isGearEq(maskName))
            and (not ownsGear or ownsGear(maskName))
            and (not isGearBackoff or not isGearBackoff(maskName))
            and equipGear and equipGear(ctx, maskName) then
            return true
          end
        end
        if rbcCfg.tool and liveRoundNum >= (tonumber(rbcCfg.toolmin) or 4) then
          local toolName = rbcCfg[gearColor .. "tool"]
          if toolName and Atlas.Player.Character and not Atlas.Player.Character:FindFirstChild(toolName)
            and (not isGearEq or not isGearEq(toolName))
            and (not ownsGear or ownsGear(toolName))
            and (not isGearBackoff or not isGearBackoff(toolName))
            and equipGear and equipGear(ctx, toolName) then
            return true
          end
        end
      end

      local avoidMap = {}
      for aKey, aRad in pairs(trackers.avoid or {}) do
        avoidMap[aKey] = aRad
      end
      for entityType, entitySet in pairs(Atlas.Modules.FlyingEntities or {}) do
        if type(entitySet) == "table" and next(entitySet) then
          if entityType == "Mechsquito" then
            local hrp = Atlas.Player and Atlas.Player.HRP
            if hrp then
              avoidMap[hrp.Position] = 10
            end
            if matContext then
              matContext.Quests["Field Mechsquitos"] = true
            end
          elseif entityType ~= "Bee" then
            if matContext then
              if entityType == "Cogmower" then
                matContext.Quests["Field Cogmowers"] = true
              elseif entityType == "Mega Mechsquito" then
                matContext.Quests["Field Mega Mechsquitos"] = true
              elseif entityType == "Cogturret" then
                matContext.Quests["Field Cogturrets"] = true
              end
            end
            for ent in pairs(entitySet) do
              if type(ent) == "table" and ent.Alive and ent.Pos and Atlas.Movement.RawHelper(ent.Pos) == desiredField[1] then
                local avoidKey = ent.Part or ent.Pos
                if avoidKey then
                  avoidMap[avoidKey] = 15
                end
                if ent.Moving and ent.PosNext then
                  addLineAvoid(avoidMap, ent.Pos, ent.PosNext, 10)
                end
              end
            end
          end
        end
      end
      for saw in pairs(trackers.cogsaw or {}) do
        if type(saw) == "table" and saw.Start and saw.EndPos then
          addLineAvoid(avoidMap, saw.Start, saw.EndPos, 10)
        end
      end

      if desiredField[1] ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(desiredField[1], true)
      end
      if not targetMob then
        local suffix = desiredColor and (" " .. desiredColor[1] .. " Pollen") or (needGooHere and " Goo in" or "")
        Atlas.UI.Console.status(true, "RBC: Farming" .. suffix, desiredField[1])
      end

      farmOpts.avoid = next(avoidMap) and avoidMap or nil
      Atlas.Features.SetTaskContext("rbc", farmOpts)
      local wantGooGumdrops = needGooHere and (rbcCfg.goomethod == "Gumdrops")
      if (matContext or wantGooGumdrops) and (nowLoop - lastBuffUseAt) >= 0.2 then
        lastBuffUseAt = nowLoop
        local buffOpts = matContext or { Skip = true }
        buffOpts.Gumdrops = wantGooGumdrops or nil
        if type(Atlas.Features.UseBuffs) == "function" then
          Atlas.Features.UseBuffs(buffOpts, curStats, hasDigitalBee)
        end
      end
    end
    return true
  end
  Atlas.TaskManager:Add("rbc", task_Rbc, nil, "rbc")
  return
end

function M.registerStart(Atlas)
  Atlas.State.RBCNextCheck = nil

  Atlas.State.Timers.rbcstart = function()
    Atlas.State.RBCNextCheck = nil
    Atlas.TaskManager:Cancel("rbcstart", Atlas.Config.rbc.enabled, Atlas.TaskManager.task1, "cancelled", true)
    return
  end

  Atlas.Features.CheckRBCStart = function(statsArg, chalArg)
    local stats = statsArg
    if type(stats) ~= "table" then
      local okS, resS = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
      if not okS or type(resS) ~= "table" then
        return
      end
      stats = resS
    end
    local chal = chalArg
    if chal == nil and type(stats.RoboChallenges) == "table" then
      chal = stats.RoboChallenges.ActiveChallenge
    end

    local beeCount = tonumber(Atlas.Player and Atlas.Player.BeeCount) or 0
    if beeCount < 25 then
      return
    end
    local okReq, hasRobo1 = safeStatCall(Atlas, Atlas.Modules.StatReqs, stats, { Type = "Completed Quests", Name = "Robo1" })
    if not (okReq and hasRobo1) then
      return
    end

    local rbcCfg = Atlas.Config.rbc
    if type(chal) == "table" then
      if chal.RoundState == "Running" then
        return true
      end
      if rbcCfg.disableround then
        local finished = tonumber(chal.FinishedRound) or 0
        if finished + 1 >= (tonumber(rbcCfg.minround) or 15) then
          local rbcEl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.rbc and Atlas.UI.Elements.rbc.enabled
          if rbcEl and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
            pcall(Atlas.UI.Controls.ToggleSwitch, rbcEl, false)
          else
            rbcCfg.enabled = false
          end
          return false
        end
      end
      return true
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    if (tonumber(eggs.RoboPass) or 0) > 0 then
      return true
    end
    if beeCount >= 30 and rbcCfg.buypass and (tonumber(eggs.Ticket) or 0) >= 50 then
      local passCdMin = tonumber(rbcCfg.passcooldown) or 0
      if passCdMin == 0 or not Atlas.Data.RBCData.pass or (os.clock() - Atlas.Data.RBCData.pass > passCdMin * 60) then
        return "buy"
      end
    end
    return
  end

  -- === Task: rbcstart ===
  local task_Rbcstart = function(ctx)
    if Atlas.State.RBCNextCheck and os.clock() < Atlas.State.RBCNextCheck then
      return
    end
    local okS, stats = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      Atlas.State.RBCNextCheck = os.clock() + 30
      return
    end
    local chal = type(stats.RoboChallenges) == "table" and stats.RoboChallenges.ActiveChallenge or nil
    if type(chal) == "table" and chal.RoundState == "Running" then
      Atlas.TaskManager.tasks.rbc = true
      return true
    end

    local startStatus = Atlas.Features.CheckRBCStart(stats, chal)
    if not startStatus then
      Atlas.State.RBCNextCheck = os.clock() + 300
      return
    end

    if startStatus == "buy" then
      local toys = workspace and workspace:FindFirstChild("Toys")
      local disp = toys and toys:FindFirstChild("Robo Pass Dispenser")
      local dispPlat = disp and disp:FindFirstChild("Platform")
      if not dispPlat then
        Atlas.State.RBCNextCheck = os.clock() + 60
        return
      end
      local toyRes = Atlas.Features.DoToy(ctx, { Name = "Robo Pass Dispenser", Position = dispPlat.Position })
      if toyRes == "skip" or toyRes == "failed" then
        Atlas.State.RBCNextCheck = os.clock() + 45
        return
      elseif toyRes then
        return true
      end
      local gotPass = false
      local waitStart = os.clock()
      while not ctx.cancelled and os.clock() - waitStart < 4 do
        local okP, passes = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "RoboPass" })
        if okP and (tonumber(passes) or 0) > 0 then
          Atlas.Data.RBCData.pass = os.clock()
          gotPass = true
          break
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if not gotPass and not ctx.cancelled then
        Atlas.State.RBCNextCheck = os.clock() + 45
        return
      end
      return true
    end

    local rbcCfg = Atlas.Config.rbc
    local presetLower = string.lower(tostring(rbcCfg.preset or "Red"))
    local equipGear = Atlas.Features.EquipGear
    local nextRoundNum = (type(chal) == "table" and ((tonumber(chal.Round) or 0) + 1)) or 1

    if rbcCfg.mask and nextRoundNum >= (tonumber(rbcCfg.maskmin) or 5) then
      local maskName = rbcCfg[presetLower .. "mask"]
      if maskName
        and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear(maskName))
        and not (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped(maskName))
        and not (Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff(maskName))
        and equipGear and equipGear(ctx, maskName) then
        return true
      end
    end
    if rbcCfg.tool and nextRoundNum >= (tonumber(rbcCfg.toolmin) or 4) then
      local toolName = rbcCfg[presetLower .. "tool"]
      if toolName
        and (not Atlas.Features.OwnsGear or Atlas.Features.OwnsGear(toolName))
        and not (Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped(toolName))
        and not (Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff(toolName))
        and equipGear and equipGear(ctx, toolName) then
        return true
      end
    end

    -- Maintain 10x Precision before starting round if configured
    local precMin = tonumber(rbcCfg.precisemin) or 5
    if rbcCfg.precise and (precMin == 1 or nextRoundNum >= precMin) then
      local okP, precStart, precStacks = safeStatCall(Atlas, Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
      local curStacks = okP and tonumber(precStacks) or 0
      local curStart = okP and tonumber(precStart) or nil
      local function isPrecStale()
        return curStacks < 10 or (curStart ~= nil and (os.time() - curStart) > 30)
      end
      if isPrecStale() then
        Atlas.UI.Console.status(true, "Maintaining 10x Precision")
        Atlas.Movement.GetFieldAtPos("Rose Field")
        local startClock = os.clock()
        local precOpts = { ignoremask = true, ignoremats = true }
        while not ctx.cancelled and os.clock() - startClock < 90 and isPrecStale() and Atlas.Services.RunService.Heartbeat:Wait() do
          Atlas.Features.SetTaskContext("rbcstart", precOpts)
          local ok2, stStart2, st2 = safeStatCall(Atlas, Atlas.GameModules.BuffTile.GetBuffInfo, "Precision")
          curStacks = ok2 and tonumber(st2) or 0
          curStart = ok2 and tonumber(stStart2) or nil
        end
        if ctx.cancelled then
          return true
        end
      end
    end

    -- Buy drives at Digital Bee Shop if >= 50 Cogs
    local buyDrives = type(rbcCfg.buydrives) == "table" and rbcCfg.buydrives or nil
    local curCogs = type(stats.Eggs) == "table" and tonumber(stats.Eggs.Cog) or 0
    if buyDrives and curCogs >= 50 then
      local highestRound = type(stats.RoboChallenges) == "table" and tonumber(stats.RoboChallenges.HighestRound) or 0
      while not ctx.cancelled and curCogs >= 50 and Atlas.Services.RunService.Heartbeat:Wait() do
        local bestChoice = nil
        for dName, enabled in pairs(buyDrives) do
          if enabled then
            local amt = type(stats.Eggs) == "table" and tonumber(stats.Eggs[tostring(dName) .. "Drive"]) or 0
            if amt < 5 then
              local eligible = (dName ~= "Glitched") or (curCogs >= 100 and highestRound > 14)
              if eligible then
                local candPkg = { Category = "Bundle", Type = "Robo Bear " .. tostring(dName) .. " Drive", Amount = 1 }
                if Atlas.Modules:CanPurchase(candPkg, stats) then
                  if not bestChoice then
                    bestChoice = { drive = dName, amount = amt, pkg = candPkg }
                  elseif dName ~= "Glitched" and (bestChoice.drive == "Glitched" or amt < bestChoice.amount) then
                    bestChoice = { drive = dName, amount = amt, pkg = candPkg }
                  end
                end
              end
            end
          end
        end
        if not bestChoice then
          break
        end
        local pkg = bestChoice.pkg
        local shopPos = Atlas.Data and Atlas.Data.Shops and Atlas.Data.Shops.DigitalBeeShop
        if not shopPos then
          break
        end
        Atlas.UI.Console.status(nil, "Buying", bestChoice.drive, "Drive")
        if not Atlas.Movement.WalkTo(ctx, shopPos, "Digital Bee Shop") then
          if ctx and ctx.cancelled then return true end
          Atlas.State.RBCNextCheck = os.clock() + 30
          return
        end
        task.wait(0.25)
        Atlas.UI.Console.status(true, "Buying", bestChoice.drive, "Drive")
        local okBuy, resBuy = pcall(function()
          return Atlas.Events.ItemPackageEvent:InvokeServer("Purchase", pkg)
        end)
        if okBuy and resBuy then
          task.wait(0.25)
          local okU, updated = safeStatCall(Atlas, Atlas.GameModules.ClientStatCache.Update)
          if okU and type(updated) == "table" then
            stats = updated
            curCogs = type(stats.Eggs) == "table" and tonumber(stats.Eggs.Cog) or 0
          else
            break
          end
        else
          Atlas.UI.Console.error("Failed to buy", bestChoice.drive)
          break
        end
      end
    end

    local roboDef = Atlas.Modules.NPCTypes and Atlas.Modules.NPCTypes["Robo Bear"]
    local roboModel = type(roboDef) == "table" and roboDef.Model or nil
    local roboPlat = roboModel and roboModel:FindFirstChild("Platform")
    if not roboPlat then
      Atlas.State.RBCNextCheck = os.clock() + 60
      return
    end
    if type(chal) == "table" then
      Atlas.UI.Console.status(nil, "Starting RBC Round", (tonumber(chal.Round) or 0) + 1)
    else
      Atlas.UI.Console.status(nil, "Starting Robo Bear Challenge")
    end
    if not Atlas.Movement.WalkTo(ctx, roboPlat.Position, "Robo Bear") then
      if ctx and ctx.cancelled then return true end
      Atlas.State.RBCNextCheck = os.clock() + 30
      return
    end
    if Atlas.State and Atlas.State.Quests then
      Atlas.State.Quests.rbc = os.clock()
    end
    safeStatCall(Atlas, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, roboModel)
    local dlg = resolveDialogGui(Atlas)
    local openStart = os.clock()
    while not ctx.cancelled and (not dlg or not dlg.Visible) and os.clock() - openStart < 2 do
      Atlas.Services.RunService.Heartbeat:Wait()
      dlg = resolveDialogGui(Atlas)
    end
    if ctx.cancelled then
      if (not Atlas.State or not Atlas.State.IsRunning) and Atlas.State and Atlas.State.Quests then
        Atlas.State.Quests.rbc = nil
      end
      return true
    end
    if dlg and dlg.Visible then
      if Atlas.State and Atlas.State.Quests then
        Atlas.State.Quests.rbc = os.clock()
      end
      task.wait(0.2)
      return true
    end
    if Atlas.State and Atlas.State.Quests then
      Atlas.State.Quests.rbc = nil
    end
    Atlas.UI.Console.error("Failed to open Robo Bear dialog")
    Atlas.State.RBCNextCheck = os.clock() + 30
    return
  end
  Atlas.TaskManager:Add("rbcstart", task_Rbcstart, nil, "rbcstart")
  return
end

return M
