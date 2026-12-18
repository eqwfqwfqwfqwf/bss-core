-- ============================================================================
-- Atlas BSS :: features/autofarm.lua
-- Core autofarm helpers, field buffs/materials, EquipGear, main farm runner,
-- sprouts, puffshrooms & field modes
-- ============================================================================

local M = {}

local NORMAL_BUFFS = {
  "Gumdrops",
  "Stinger",
  "Enzymes",
  "Glue",
  "Oil",
  "Snowflake",
  "Blue Extract",
  "Red Extract",
  "Jelly Beans",
  "Cloud Vial",
  "Tropical Drink",
  "Purple Potion",
  "Super Smoothie",
}

local DRIVE_BUFFS = {
  "Blue Drive",
  "Red Drive",
  "White Drive",
  "Glitched Drive",
}

local SPROUT_RARITY_BY_COLOR = {
  ["Sage green"] = 1,
  ["Light grey metallic"] = 2,
  ["Medium blue"] = 3,
  Alder = 4,
}

local SPROUT_RARITY_NAMES = {
  "Basic",
  "Rare",
  "Moon",
  "Gummy",
  "Epic+",
}

local PUFF_RARITY_BY_NAME = {
  Common = 1,
  Rare = 2,
  Epic = 3,
  Legendary = 4,
  Mythic = 5,
}

local PUFF_RARITY_NAMES = {
  [1] = "Common",
  [2] = "Rare",
  [3] = "Epic",
  [4] = "Legendary",
  [5] = "Mythic",
}

local PUFF_TIME_FILL_COLOR = Color3.new(0.615686297416687, 0.4470588266849518, 0.2862745225429535)

local FIELD_TIEBREAK_BONUS = {
  ["Pepper Patch"] = 3,
  ["Coconut Field"] = 3,
  ["Pine Tree Forest"] = 3,
  ["Rose Field"] = 2,
  ["Strawberry Field"] = 1,
}

local function isFieldBlockedByBoss(Atlas, fieldName)
  local isMonsterReady = Atlas.Features and Atlas.Features.IsMonsterReady
  if fieldName == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail") then
    return true
  end
  if fieldName == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab") then
    return true
  end
  if fieldName == "Mountain Top Field" and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo then
    return true
  end
  return false
end

local function parsePuffTimeSec(text)
  if type(text) ~= "string" then
    return 0
  end
  local _, colonCount = string.gsub(text, ":", "")
  if colonCount == 1 then
    local mins, secs = string.match(text, "(%d+):(%d+)")
    local total = 0
    if mins then
      total = total + (tonumber(mins) or 0) * 60
    end
    if secs then
      total = total + (tonumber(secs) or 0)
    end
    return total
  end
  if colonCount > 0 or string.find(text, "s", 1, true) then
    local secs = string.match(text, "%d+")
    return secs and (tonumber(secs) or 0) or 0
  end
  return 0
end

local function extractPuffInfo(model)
  local puffballTop = model:WaitForChild("Puffball Top", 2)
  if not puffballTop then return nil end
  local attachment = puffballTop:WaitForChild("Attachment", 2)
  if not attachment then return nil end
  local gui = attachment:WaitForChild("Gui", 2)
  if not gui then return nil end
  local nameRow = gui:WaitForChild("NameRow", 2)
  if not nameRow then return nil end
  local puffballStem = model:WaitForChild("Puffball Stem", 2)
  if not puffballStem then return nil end

  local timeLabel = nil
  for _, child in pairs(gui:GetChildren()) do
    if child.Name == "BarRow" then
      local bar = child:WaitForChild("Bar", 2)
      if not bar then return nil end
      local numLabel = bar:WaitForChild("NumberLabel", 2)
      if not numLabel then return nil end
      local fillBar = bar:FindFirstChild("FillBar")
      if fillBar and fillBar.BackgroundColor3 then
        local c = fillBar.BackgroundColor3
        local dr = (c.R or 0) - PUFF_TIME_FILL_COLOR.R
        local dg = (c.G or 0) - PUFF_TIME_FILL_COLOR.G
        local db = (c.B or 0) - PUFF_TIME_FILL_COLOR.B
        if (dr * dr + dg * dg + db * db) <= 0.02 then
          timeLabel = numLabel
          break
        end
      end
    end
  end
  if not timeLabel then return nil end

  local nameLabel = nameRow:FindFirstChild("TextLabel")
  if not nameLabel then return nil end
  local text = nameLabel.Text
  local rarityName = string.match(text, "(%a*)%s+Puffshroom") or "Common"
  local rarity = PUFF_RARITY_BY_NAME[rarityName] or 1
  local level = tonumber(string.match(text, "Lvl (%d+)")) or 1
  return puffballStem, timeLabel, rarity, level
end

function M.initBuffs(Atlas)
  local _R = Atlas._R
  Atlas.Features.IsFieldBlockedByBoss = function(fieldName)
    return isFieldBlockedByBoss(Atlas, fieldName)
  end

  local function getServerNow()
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local okS, st = pcall(workspace.GetServerTimeNow, workspace)
      if okS and type(st) == "number" and st > 0 then
        return st
      end
    end
    return os.time()
  end

  local POTION_COVERS = {
    ["Red Extract"] = { "Purple Potion", "Super Smoothie" },
    ["Blue Extract"] = { "Purple Potion", "Super Smoothie" },
    ["Glue"] = { "Purple Potion", "Super Smoothie" },
    ["Enzymes"] = { "Super Smoothie" },
    ["Oil"] = { "Super Smoothie" },
    ["Tropical Drink"] = { "Super Smoothie" },
    ["Purple Potion"] = { "Super Smoothie" },
  }

  local function isMaterialBuffActive(itemName)
    local getBuff = Atlas.GameModules and Atlas.GameModules.BuffTile and Atlas.GameModules.BuffTile.GetBuffInfo
    if type(getBuff) ~= "function" then
      return false
    end
    if itemName == "Cloud Vial" then
      return (Atlas.ClientStatCache(getBuff, "Cloud Boost") or Atlas.ClientStatCache(getBuff, "Cloud Boost+")) ~= nil
    end
    local buffName = (itemName == "Snowflake") and "Cool Breeze" or itemName
    if Atlas.ClientStatCache(getBuff, buffName) then
      return true
    end
    local covers = POTION_COVERS[itemName]
    if covers then
      for _, cov in ipairs(covers) do
        if Atlas.ClientStatCache(getBuff, cov) then
          return true
        end
      end
    end
    return false
  end

  local function isMaterialCooldownReady(itemName, activeTimes, intervalSec, srvNow, nowClock)
    local localCds = Atlas.State and Atlas.State._localMaterialCooldowns
    local localAt = localCds and localCds[itemName]
    if localAt and (nowClock - localAt) <= intervalSec then
      return false
    end
    local lastUsed = activeTimes[itemName]
    if lastUsed and (srvNow - lastUsed) <= intervalSec then
      return false
    end
    return true
  end

  local function shouldUseBuff(itemName, activeTimes, isSeconds, intervalVal, useOnTimer, usePop, useScorch, useGummy, srvNow, nowClock)
    local unit = isSeconds and 1 or 60
    local interval = (intervalVal or 15) * unit
    local cooldownReady = isMaterialCooldownReady(itemName, activeTimes, interval, srvNow, nowClock)

    if useOnTimer and cooldownReady then
      if itemName ~= "Gumdrops" and itemName ~= "Stinger" and itemName ~= "Jelly Beans" and isMaterialBuffActive(itemName) then
        return nil
      end
      return true
    end
    if itemName == "Stinger" or not (usePop or useScorch or useGummy) then
      return nil
    end
    if not cooldownReady then
      return nil
    end
    if not isMaterialBuffActive(itemName) then
      return true
    end
    return nil
  end

  local function lookupRbcMaterialEntry(materials2, roundNum, itemName)
    if type(materials2) ~= "table" then
      return nil
    end
    for k, v in pairs(materials2) do
      if type(v) == "table" then
        if string.find(k, "Round ", 1, true) then
          local n = tonumber(string.match(k, "%d+"))
          if n and n >= 1 and n <= 25 and roundNum == n then
            return v[itemName]
          end
        elseif string.find(k, "-", 1, true) then
          local dashPos = string.find(k, "-", 1, true)
          local startR = tonumber(string.match(k, "%d+"))
          local endR = tonumber(string.match(k, "%d+", dashPos + 1))
          if startR and endR and startR >= 1 and endR <= 25 and startR < endR then
            if roundNum and roundNum >= startR and roundNum <= endR then
              local entry = v[itemName]
              if entry then
                return entry
              end
            end
          end
        else
          for tok in string.gmatch(k, "%d+") do
            local n = tonumber(tok)
            if n and n >= 1 and n <= 25 and roundNum == n then
              local entry = v[itemName]
              if entry then
                return entry
              end
              break
            end
          end
        end
      end
    end
    return nil
  end

  local _lastUseBuffsAt = 0

  Atlas.Features.UseBuffs = function(ctx, stats, isPostRound)
    ctx = ctx or {}
    local nowClock = os.clock()
    local urgentCtx = (ctx.Gumdrops == true or ctx.Stingers == true or ctx.StarSaw == true or ctx.Enzymes == true or ctx.Oil == true or ctx.RBC == true or isPostRound == true)
    if not urgentCtx and (nowClock - _lastUseBuffsAt) < 0.25 then
      return
    end
    _lastUseBuffsAt = nowClock
    if not stats then
      stats = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
    end
    if type(stats) ~= "table" then
      return
    end
    local srvNow = getServerNow()
    if Atlas.State and not Atlas.State._localMaterialCooldowns then
      Atlas.State._localMaterialCooldowns = {}
    end
    local activeTimes = stats.PlayerActiveTimes or {}
    local popStar = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura")
    local scorchStar = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")
    local gummyStar = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura")
    local hasAnyStarAura = popStar or scorchStar or gummyStar

    local lists = { NORMAL_BUFFS }
    if ctx.RBC then
      table.insert(lists, DRIVE_BUFFS)
    end

    local function fireMaterial(itemName)
      Atlas.UI.Console.log("Using material:", itemName)
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = itemName })
      activeTimes[itemName] = srvNow
      if Atlas.State and Atlas.State._localMaterialCooldowns then
        Atlas.State._localMaterialCooldowns[itemName] = os.clock()
      end
    end

    for _, list in ipairs(lists) do
      for _, itemName in ipairs(list) do
        local eggKey = string.gsub(itemName, " ", "")
        local count = stats.Eggs and stats.Eggs[eggKey]
        if count and count > 0 then
          local isSeconds = (itemName == "Gumdrops" or itemName == "Snowflake" or itemName == "Stinger")
          local useGumdrops = false
          if itemName == "Gumdrops" and (ctx.Gumdrops or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Unlimited Gumdrops")) then
            useGumdrops = isMaterialCooldownReady(itemName, activeTimes, 2.5, srvNow, nowClock)
          end

          if ctx.RBC then
            local isDrive = string.find(itemName, "Drive", 1, true) ~= nil
            local rbcEntry = nil
            if not ctx.Skip and Atlas.Config.rbc.materials and Atlas.Config.rbc.materials2 then
              rbcEntry = lookupRbcMaterialEntry(Atlas.Config.rbc.materials2, ctx.Round, itemName)
            end

            local driveQuestMissed = false
            local skipItem = false
            if rbcEntry then
              local questFilter = rbcEntry[2]
              local hasFilter = (type(questFilter) == "table" and next(questFilter) ~= nil)
              local matchedQuest = not hasFilter
              if hasFilter then
                for qKey in pairs(questFilter) do
                  if ctx.Quests and ctx.Quests[qKey] then
                    matchedQuest = true
                    break
                  end
                end
              end
              if not matchedQuest then
                if isDrive then
                  driveQuestMissed = true
                else
                  skipItem = true
                end
              end
            end

            if useGumdrops then
              fireMaterial(itemName)
            elseif not skipItem then
              if isDrive then
                if rbcEntry and rbcEntry[1] and (isPostRound or not rbcEntry[3]) then
                  local driveCount = stats.Eggs and stats.Eggs[eggKey]
                  if driveCount and driveCount ~= 0 then
                    local allowDrive = (not driveQuestMissed) or (isPostRound and rbcEntry[4] and driveCount == 5)
                    if allowDrive and not (rbcEntry[6] and type(rbcEntry[7]) == "number" and (driveCount - 1) < rbcEntry[7]) then
                      local activeDrive = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, itemName)
                      if activeDrive and isPostRound and rbcEntry[5] then
                        task.wait(0.5)
                        Atlas.Player.ResetCharacter(15)
                        return
                      end
                      if not activeDrive then
                        fireMaterial(itemName)
                      end
                    end
                  end
                end
              else
                if itemName == "Stinger"
                  and rbcEntry and rbcEntry[1] and rbcEntry[4]
                  and hasAnyStarAura
                  and stats.Abilities and stats.Abilities["Star Saw"]
                  and isMaterialCooldownReady(itemName, activeTimes, 10, srvNow, nowClock) then
                  fireMaterial(itemName)
                elseif rbcEntry and rbcEntry[1] then
                  if itemName == "Stinger" then
                    if shouldUseBuff(itemName, activeTimes, isSeconds, 29, rbcEntry[3], nil, nil, nil, srvNow, nowClock) then
                      fireMaterial(itemName)
                    end
                  else
                    if shouldUseBuff(
                      itemName,
                      activeTimes,
                      isSeconds,
                      rbcEntry[3],
                      rbcEntry[4],
                      rbcEntry[5] and popStar,
                      rbcEntry[6] and scorchStar,
                      rbcEntry[7] and gummyStar,
                      srvNow,
                      nowClock
                    ) then
                      fireMaterial(itemName)
                    end
                  end
                end
              end
            end
          else
            local matEntry = Atlas.Config.toys.materials2 and Atlas.Config.toys.materials2[itemName]
            if useGumdrops then
              fireMaterial(itemName)
            else
              local fired = false
              -- Decouple toys.materials from toys.enabled so material buffs work even when toys tab is off
              local toysMatOn = Atlas.Config.toys and Atlas.Config.toys.materials
              if itemName == "Stinger" then
                local wantStarSaw = ctx.StarSaw
                  or (toysMatOn and matEntry and matEntry[1] and matEntry[4] and hasAnyStarAura)
                if wantStarSaw and stats.Abilities and stats.Abilities["Star Saw"]
                  and isMaterialCooldownReady(itemName, activeTimes, 10, srvNow, nowClock) then
                  fireMaterial(itemName)
                  fired = true
                elseif ctx.Stingers and isMaterialCooldownReady(itemName, activeTimes, 29, srvNow, nowClock) then
                  fireMaterial(itemName)
                  fired = true
                end
              elseif itemName == "Enzymes" and ctx.Enzymes and isMaterialCooldownReady(itemName, activeTimes, 600, srvNow, nowClock) then
                fireMaterial(itemName)
                fired = true
              elseif itemName == "Oil" and ctx.Oil and isMaterialCooldownReady(itemName, activeTimes, 600, srvNow, nowClock) then
                fireMaterial(itemName)
                fired = true
              end

              if not fired and not ctx.Skip and toysMatOn and matEntry and matEntry[1] then
                if shouldUseBuff(
                  itemName,
                  activeTimes,
                  isSeconds,
                  matEntry[2],
                  matEntry[3],
                  matEntry[4] and popStar,
                  matEntry[5] and scorchStar,
                  matEntry[6] and gummyStar,
                  srvNow,
                  nowClock
                ) then
                  fireMaterial(itemName)
                end
              end
            end
          end
        end
      end
    end
  end

  Atlas.Movement.SpecialActions["Glue Dispenser"] = function(ctx, destPos)
    if not (ctx and destPos and Atlas.Player and Atlas.Player.HRP) then
      return
    end
    if (Atlas.Player.HRP.Position - destPos).Magnitude > 500 then
      local toysFolder = workspace:FindFirstChild("Toys")
      local gbc = toysFolder and toysFolder:FindFirstChild("Gummy Bee Claimer")
      local gbcPlat = gbc and gbc:FindFirstChild("Platform")
      if not gbcPlat then
        return
      end
      if not Atlas.Movement.WalkTo(ctx, gbcPlat.Position + Vector3.new(-2, 0, 8), "Gummy Bee Claimer", nil, true) then
        return
      end
      if not (Atlas.State.Trackers.gummybee and (os.clock() - Atlas.State.Trackers.gummybee) <= 2) then
        local gumLast = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "PlayerActiveTimes", "Gumdrops" })
        local gumWaitStart = os.clock()
        while not (ctx.cancelled or (os.clock() - gumWaitStart) > 5 or not (gumLast and os.time() - gumLast < 2)) do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        task.wait(0.2)
        Atlas.Movement.DeployGlider(ctx)
        if ctx.cancelled then
          return
        end
        Atlas.Movement.JumpHelper()
        local jumpStart = os.clock()
        while not ctx.cancelled and (os.clock() - jumpStart) < 1 do
          local gb = Atlas.State.Trackers.gummybee
          if gb and (os.clock() - gb) <= 2 then
            break
          end
          Atlas.Services.RunService.Heartbeat:Wait()
        end
        if ctx.cancelled then
          return
        end
      end
      Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Gumdrops" })
      local tpStart = os.clock()
      while not ctx.cancelled and (os.clock() - tpStart) < 4 and Atlas.Player and Atlas.Player.HRP and (Atlas.Player.HRP.Position - destPos).Magnitude > 500 do
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if ctx.cancelled or not (Atlas.Player and Atlas.Player.HRP) then
        return
      end
      if (Atlas.Player.HRP.Position - destPos).Magnitude > 500 then
        return
      end
      Atlas.Movement.DeployGlider(ctx)
      if ctx.cancelled then
        return
      end
    end

    if not (Atlas.Player and Atlas.Player.HRP and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      return
    end
    local walkStart = os.clock()
    local prevPos = Atlas.Player.HRP.Position
    local stuckTime = 0
    local stuckFrames = 0
    while true do
      if ctx.cancelled or not (Atlas.Player and Atlas.Player.HRP and Atlas.Player.IsAlive()) or (os.clock() - walkStart) > 8 then
        Atlas.Movement.SafeMove(0, 0)
        return
      end
      if (Atlas.Player.HRP.Position - destPos).Magnitude < 8 then
        Atlas.Movement.SafeMove(0, 0)
        return true
      end
      Atlas.Movement.SafeMove(destPos.X - Atlas.Player.HRP.Position.X, destPos.Z - Atlas.Player.HRP.Position.Z)
      local dt = math.min(Atlas.Services.RunService.PreRender:Wait() or 0.016, 0.1)
      if (os.clock() - walkStart) > 0.2 then
        if Atlas.Player.HRP and (Atlas.Player.HRP.Position - prevPos).Magnitude < 0.1 then
          stuckTime = stuckTime + dt
          stuckFrames = stuckFrames + 1
          if stuckTime > 0.4 and stuckFrames >= 4 then
            Atlas.Movement.SafeMove(0, 0)
            return
          end
        else
          prevPos = Atlas.Player.HRP and Atlas.Player.HRP.Position or prevPos
          stuckTime = 0
          stuckFrames = 0
        end
      else
        prevPos = Atlas.Player.HRP and Atlas.Player.HRP.Position or prevPos
        stuckTime = 0
        stuckFrames = 0
      end
    end
  end

  local function resetFaceState()
    if Atlas.State.FarmHighlight then
      pcall(function() Atlas.State.FarmHighlight:Destroy() end)
      Atlas.State.FarmHighlight = nil
    end
    Atlas.State.DigPaused = nil
    Atlas.Movement.ShiftLockHelper(false)
    if Atlas.Player and Atlas.Player.Humanoid then
      Atlas.Player.Humanoid.AutoRotate = true
    end
  end

  -- _R[110] is called by ui/tabs/farming.lua to toggle the face-target thread
  _R[110] = function(enable)
    local faceCfg = Atlas.Config.face
    if enable then
      if Atlas.ThreadManager:Get("face") then
        return
      end
      Atlas.ThreadManager:Add("face", function()
        local afCfg = Atlas.Config.autofarm
        local notFarmSince = nil
        local lastMethod = nil
        while Atlas.Services.RunService.Heartbeat:Wait() do
          local isFarmingNow = afCfg.enabled and Atlas.State.IsRunning and Atlas.TaskManager and Atlas.TaskManager.status == "farm"
          if not isFarmingNow then
            if not (afCfg.enabled and Atlas.State.IsRunning) then
              notFarmSince = nil
              resetFaceState()
            else
              local nowT = os.clock()
              notFarmSince = notFarmSince or nowT
              if (nowT - notFarmSince) > 0.25 then
                resetFaceState()
              end
            end
            continue
          end
          notFarmSince = nil

          local hrp = Atlas.Player and Atlas.Player.HRP
          if not hrp then
            Atlas.State.DigPaused = nil
            continue
          end

          local hrpPos = hrp.Position
          local curField = Atlas.Movement.RawHelper(hrpPos)
          local targetPos = nil

          if not curField or curField ~= Atlas.State.CurrentField then
            Atlas.State.DigPaused = nil
          else
            -- Category 1: Bubbles (gold bubbles prioritized over regular bubbles)
            if faceCfg.gbubbles or faceCfg.bubbles then
              local bubbles = Atlas.State.Trackers.bubble
              local bestGold, bestGoldDist = nil, -1
              local bestReg, bestRegDist = nil, -1
              for key, entry in pairs(bubbles) do
                local bPos = entry and entry.Position
                if not bPos then
                  bubbles[key] = nil
                else
                  if not entry.Field then
                    entry.Field = Atlas.Movement.RawHelper(bPos)
                    if not entry.Field then
                      bubbles[key] = nil
                    end
                  end
                  if entry.Field == curField then
                    local dx = bPos.X - hrpPos.X
                    local dz = bPos.Z - hrpPos.Z
                    local distSq = dx * dx + dz * dz
                    if distSq > 36 then
                      if faceCfg.gbubbles and entry.Gold and distSq > bestGoldDist then
                        bestGold = bPos
                        bestGoldDist = distSq
                      elseif faceCfg.bubbles and distSq > bestRegDist then
                        bestReg = bPos
                        bestRegDist = distSq
                      end
                    end
                  end
                end
              end
              targetPos = bestGold or bestReg
            end

            -- Category 2: Balloons (during Tidal Surge; gold balloons prioritized)
            if not targetPos and (faceCfg.balloons or faceCfg.gballoons)
              and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Tidal Surge") then
              hrp = Atlas.Player and Atlas.Player.HRP
              if not hrp then
                continue
              end
              hrpPos = hrp.Position
              local balloons = Atlas.State.Trackers.balloon
              local bestGoldB, bestGoldBDist = nil, -1
              local bestRegB, bestRegBDist = nil, -1
              for key, entry in pairs(balloons) do
                if not (entry and entry.Body and entry.Body.Parent) then
                  balloons[key] = nil
                else
                  local bPos = entry.Body.Position
                  if not bPos then
                    balloons[key] = nil
                  else
                    local bField = entry.Field
                    local liveBF = Atlas.Movement.RawHelper(bPos)
                    if not liveBF and entry.Root and entry.Root.Parent and entry.Root.Position then
                      liveBF = Atlas.Movement.RawHelper(entry.Root.Position)
                    end
                    if liveBF then
                      entry.Field = liveBF
                      bField = liveBF
                    elseif not bField and not (entry.AddedAt and (os.clock() - entry.AddedAt) < 3.0) then
                      balloons[key] = nil
                    end
                    if bField == curField then
                      local isGold = entry.Body.BrickColor and entry.Body.BrickColor.Name == "Gold"
                      local dx = bPos.X - hrpPos.X
                      local dz = bPos.Z - hrpPos.Z
                      local distSq = dx * dx + dz * dz
                      if distSq > 25 then
                        if faceCfg.gballoons and isGold and distSq > bestGoldBDist then
                          bestGoldB = bPos
                          bestGoldBDist = distSq
                        elseif faceCfg.balloons and distSq > bestRegBDist then
                          bestRegB = bPos
                          bestRegBDist = distSq
                        end
                      end
                    end
                  end
                end
              end
              targetPos = bestGoldB or bestRegB
            elseif not (Atlas.Player and Atlas.Player.HRP) then
              continue
            end

            -- Category 3: Blooms (nearest in field)
            if not targetPos and faceCfg.blooms then
              local blooms = Atlas.State.Trackers.bloom
              local bestBloomDist = math.huge
              for key, entry in pairs(blooms) do
                local bPos = entry and entry.Position
                if not bPos then
                  blooms[key] = nil
                else
                  if not entry.Field then
                    entry.Field = Atlas.Movement.RawHelper(bPos)
                    if not entry.Field then
                      blooms[key] = nil
                    end
                  end
                  if entry.Field == curField then
                    local dx = bPos.X - hrpPos.X
                    local dz = bPos.Z - hrpPos.Z
                    local distSq = dx * dx + dz * dz
                    if distSq > 36 and distSq < bestBloomDist then
                      targetPos = bPos
                      bestBloomDist = distSq
                    end
                  end
                end
              end
            end

            -- Category 4: Fires (nearest active non-dark flame)
            if faceCfg.fires and faceCfg.refresh then
              local flames = Atlas.State.Trackers.flame
              local hasHealthyFlame = nil
              local bestFireDist = math.huge
              for fPos, entry in pairs(flames) do
                if entry.Active and not entry.Dark then
                  if not entry.Field then
                    entry.Field = Atlas.Movement.RawHelper(fPos)
                    if not entry.Field then
                      flames[fPos] = nil
                    end
                  end
                  if entry.Field == curField then
                    local remaining = entry.End - os.clock()
                    local dx = fPos.X - hrpPos.X
                    local dz = fPos.Z - hrpPos.Z
                    local distSq = dx * dx + dz * dz
                    if remaining > 3 and distSq < 900 then
                      hasHealthyFlame = true
                    end
                    if not targetPos and distSq > 25 and distSq < bestFireDist then
                      targetPos = fPos
                      bestFireDist = distSq
                    end
                  end
                end
              end
              Atlas.State.DigPaused = hasHealthyFlame
            elseif faceCfg.fires then
              Atlas.State.DigPaused = nil
              if not targetPos then
                local flames = Atlas.State.Trackers.flame
                local bestFireDist = math.huge
                for fPos, entry in pairs(flames) do
                  if entry.Active and not entry.Dark then
                    if not entry.Field then
                      entry.Field = Atlas.Movement.RawHelper(fPos)
                      if not entry.Field then
                        flames[fPos] = nil
                      end
                    end
                    if entry.Field == curField then
                      local dx = fPos.X - hrpPos.X
                      local dz = fPos.Z - hrpPos.Z
                      local distSq = dx * dx + dz * dz
                      if distSq > 25 and distSq < bestFireDist then
                        targetPos = fPos
                        bestFireDist = distSq
                      end
                    end
                  end
                end
              end
            else
              Atlas.State.DigPaused = nil
            end

            if not targetPos and faceCfg.center and Atlas.State.CurrentFieldPos then
              local cPos = Atlas.State.CurrentFieldPos
              local dx = cPos.X - hrpPos.X
              local dz = cPos.Z - hrpPos.Z
              if (dx * dx + dz * dz) > 36 then
                targetPos = cPos
              end
            end

            -- Category 6: Static cardinal Shift Lock direction when enabled and no dynamic target won
            if not targetPos and faceCfg.shiftlock then
              local dir = faceCfg.direction or "North"
              local offset = (dir == "East" and Vector3.new(25, 0, 0))
                or (dir == "South" and Vector3.new(0, 0, 25))
                or (dir == "West" and Vector3.new(-25, 0, 0))
                or Vector3.new(0, 0, -25)
              targetPos = hrpPos + offset
            end
          end

          local uis = Atlas.Services and Atlas.Services.UserInputService
          local touchOnly = uis and uis.TouchEnabled and not uis.KeyboardEnabled
          local useShiftLock = (faceCfg.method ~= "BodyGyro" and not touchOnly)
          local curMethod = useShiftLock and "ShiftLock" or "BodyGyro"
          if lastMethod and lastMethod ~= curMethod then
            resetFaceState()
          end
          lastMethod = curMethod

          if useShiftLock then
            if targetPos then
              Atlas.Movement.ShiftLockHelper(true)
              local cam = workspace.CurrentCamera
              if cam then
                local cp = cam.CFrame.Position
                local tgt = Vector3.new(targetPos.X, cp.Y - 30, targetPos.Z)
                if (tgt - cp).Magnitude > 0.25 then
                  cam.CFrame = CFrame.lookAt(cp, tgt)
                end
              end
            else
              Atlas.Movement.ShiftLockHelper(false)
            end
          else
            local gyro = Atlas.State.FarmHighlight
            local curHrp = Atlas.Player and Atlas.Player.HRP
            if not (gyro and curHrp and gyro.Parent == curHrp) then
              if gyro then
                pcall(function() gyro:Destroy() end)
              end
              Atlas.State.FarmHighlight = nil
              if curHrp then
                gyro = Instance.new("BodyGyro")
                Atlas.State.FarmHighlight = gyro
                gyro.D = 500
                gyro.P = 3000
                gyro.Parent = curHrp
              else
                gyro = nil
              end
            end

            if gyro then
              if targetPos and gyro.Parent and curHrp then
                local hp = curHrp.Position
                local dx, dz = targetPos.X - hp.X, targetPos.Z - hp.Z
                if (dx * dx + dz * dz) > 6.25 then
                  if Atlas.Player.Humanoid then
                    Atlas.Player.Humanoid.AutoRotate = false
                  end
                  gyro.MaxTorque = Vector3.new(0, 400000, 0)
                  gyro.CFrame = CFrame.lookAt(hp, Vector3.new(targetPos.X, hp.Y, targetPos.Z))
                else
                  gyro.MaxTorque = Vector3.new(0, 0, 0)
                  if Atlas.Player.Humanoid then
                    Atlas.Player.Humanoid.AutoRotate = true
                  end
                end
              else
                if gyro.Parent then
                  pcall(function() gyro.MaxTorque = Vector3.new(0, 0, 0) end)
                end
                if Atlas.Player and Atlas.Player.Humanoid then
                  Atlas.Player.Humanoid.AutoRotate = true
                end
              end
            end
          end
        end
      end)
      return
    end

    if not (faceCfg.balloons or faceCfg.gballoons or faceCfg.bubbles or faceCfg.gbubbles or faceCfg.blooms or faceCfg.center or faceCfg.fires or faceCfg.shiftlock) then
      Atlas.ThreadManager:Cancel("face")
      resetFaceState()
    end
  end
end

function M.initRunner(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn) return _RT.isFunctionHooked(Atlas, fn) end

  local _gearEquipBackoff = {}

  local function isHatLikeName(itemName)
    if type(itemName) ~= "string" or itemName == "" then
      return false
    end
    return string.find(itemName, "Mask", 1, true) ~= nil
      or string.find(itemName, "Hat", 1, true) ~= nil
      or string.find(itemName, "Helmet", 1, true) ~= nil
  end

  local function tableHasString(tbl, target)
    if type(tbl) ~= "table" then
      return false
    end
    for _, v in ipairs(tbl) do
      if v == target then
        return true
      end
    end
    return false
  end

  local function getStatsSafe()
    if not (Atlas.ClientStatCache and Atlas.GameModules and Atlas.GameModules.ClientStatCache and Atlas.GameModules.ClientStatCache.Get) then
      return nil
    end
    local ok, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if ok and type(stats) == "table" then
      return stats
    end
    return nil
  end

  Atlas.Features.IsGearOnBackoff = function(itemName)
    if type(itemName) ~= "string" or itemName == "" then
      return false
    end
    return (_gearEquipBackoff[itemName] or 0) > os.clock()
  end

  Atlas.Features.ClearGearBackoff = function(itemName)
    if itemName == nil then
      table.clear(_gearEquipBackoff)
    elseif type(itemName) == "string" then
      _gearEquipBackoff[itemName] = nil
    end
  end

  -- Authoritative equipped-gear check that works identically on PC and Mobile
  -- (does not rely solely on Character child models which can be absent under streaming/antilag).
  Atlas.Features.IsGearEquipped = function(itemName)
    if type(itemName) ~= "string" or itemName == "" then
      return false
    end
    local stats = getStatsSafe()
    if type(stats) == "table" then
      if stats.EquippedCollector == itemName
        or stats.EquippedParachute == itemName
        or stats.EquippedSprinkler == itemName then
        return true
      end
      local eqAcc = stats.EquippedAccessories
      if type(eqAcc) == "table" then
        if eqAcc.Hat == itemName then
          return true
        end
        for _, v in pairs(eqAcc) do
          if v == itemName then
            return true
          end
        end
        -- When authoritative Hat stat is populated, trust it for Mask/Hat/Helmet checks
        if isHatLikeName(itemName) and type(eqAcc.Hat) == "string" and eqAcc.Hat ~= "" then
          return false
        end
      end
      if type(stats.EquippedCollector) == "string" and stats.EquippedCollector ~= ""
        and tableHasString(stats.Collectors, itemName) then
        return false
      end
    end
    local char = Atlas.Player and Atlas.Player.Character
    if char and char:FindFirstChild(itemName) ~= nil then
      return true
    end
    return false
  end

  Atlas.Features.OwnsGear = function(itemName)
    if type(itemName) ~= "string" or itemName == "" then
      return false
    end
    local stats = getStatsSafe()
    if type(stats) == "table" then
      if tableHasString(stats.Accessories, itemName)
        or tableHasString(stats.Collectors, itemName)
        or tableHasString(stats.Parachutes, itemName)
        or tableHasString(stats.Sprinklers, itemName) then
        return true
      end
    end
    local okA, acc = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Accessories")
    if okA and tableHasString(acc, itemName) then
      return true
    end
    local okC, col = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Collectors")
    if okC and tableHasString(col, itemName) then
      return true
    end
    return false
  end

  -- On-demand mask switch API (PC & Mobile). Pass maskName to request a switch, or nil/"" to return to Default Mask.
  Atlas.Features.RequestMask = function(maskName, opts)
    if not Atlas.State then
      return false
    end
    if maskName == nil or maskName == "" then
      Atlas.State.RequestedMask = nil
      Atlas.State._requestedMaskOneShot = nil
      if Atlas.State.Timers and Atlas.State.Timers.mask then
        pcall(Atlas.State.Timers.mask)
      end
      return true
    end
    if type(maskName) ~= "string" then
      return false
    end
    if not (opts and opts.force) and not Atlas.Features.OwnsGear(maskName) then
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
        Atlas.UI.Console.warn("[Mask]", "Cannot switch to " .. maskName .. " (not owned)")
      end
      return false
    end
    Atlas.State.RequestedMask = maskName
    Atlas.State._requestedMaskOneShot = (opts and opts.oneShot == true) or nil
    _gearEquipBackoff[maskName] = nil
    if Atlas.State.Timers and Atlas.State.Timers.mask then
      pcall(Atlas.State.Timers.mask)
    end
    return true
  end

  Atlas.Features.EquipGear = function(ctx, itemName, silent)
    if type(itemName) ~= "string" or itemName == "" then
      return
    end
    if Atlas.Features.IsGearEquipped(itemName) then
      _gearEquipBackoff[itemName] = nil
      return
    end
    if Atlas.Features.IsGearOnBackoff(itemName) then
      return true
    end

    local stats = getStatsSafe()
    local isAccessory = isHatLikeName(itemName)
    if not isAccessory and type(stats) == "table" and tableHasString(stats.Accessories, itemName) and not tableHasString(stats.Collectors, itemName) then
      isAccessory = true
    end
    local statListKey = isAccessory and "Accessories" or "Collectors"
    local category = isAccessory and "Accessory" or "Collector"

    local owned = false
    if type(stats) == "table" and tableHasString(stats[statListKey], itemName) then
      owned = true
    else
      local ownedGear = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, statListKey)
      owned = tableHasString(ownedGear, itemName)
    end
    if not owned then
      return
    end

    if not silent then
      Atlas.UI.Console.status(nil, "Equiping", itemName)
    end

    local apCfg = Atlas.Config and Atlas.Config.autoprog
    local apWalkLock = (apCfg and apCfg.enabled == true and apCfg.movement_mode == "Walk")
    local char = Atlas.Player and Atlas.Player.Character
    local hasGlider = Atlas.Features.IsGearEquipped("Glider")
      or (type(stats) == "table" and stats.EquippedParachute == "Glider")
      or (char and char:FindFirstChild("Glider") ~= nil)
    local varsCfg = Atlas.Config and Atlas.Config.vars
    local prevMove = varsCfg and varsCfg.movement or nil
    local usedTempTween = false
    if varsCfg and prevMove ~= "Tween" and not apWalkLock
      and (itemName == "Demon Mask" or itemName == "Diamond Mask") then
      varsCfg.movement = "Tween"
      usedTempTween = true
      if Atlas.Movement and type(Atlas.Movement.SetHazardCanTouch) == "function" then
        Atlas.Movement.SetHazardCanTouch(false)
      end
    end

    local function finishEquip(ret)
      if usedTempTween and varsCfg then
        varsCfg.movement = prevMove
        if prevMove == "Walk" and Atlas.Movement and type(Atlas.Movement.SetHazardCanTouch) == "function" then
          Atlas.Movement.SetHazardCanTouch(true)
        end
      end
      return ret
    end

    local okRun, runRet = pcall(function()
      local shops = Atlas.Data.Shops
      local ELEVATED_SHOPS = {
        ["Diamond Mask"] = true,
        ["Gummy Mask"] = true,
        ["Demon Mask"] = true,
        ["Petal Wand"] = true,
      }
      local arrived = false
      for attempt = 1, 4 do
        if ctx and ctx.cancelled then
          return true
        end
        if attempt >= 2 and ELEVATED_SHOPS[itemName] and varsCfg and varsCfg.movement ~= "Tween" and not apWalkLock then
          varsCfg.movement = "Tween"
          usedTempTween = true
          if Atlas.Movement and type(Atlas.Movement.SetHazardCanTouch) == "function" then
            Atlas.Movement.SetHazardCanTouch(false)
          end
        end
        if itemName == "Gummy Mask" or itemName == "Gummyballer" then
          arrived = Atlas.Movement.SpecialActions["Glue Dispenser"](ctx, shops.GummyBearShop) == true
        elseif itemName == "Bubble Mask" or itemName == "Tide Popper" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.BlueHQ, itemName) == true
        elseif itemName == "Fire Mask" or itemName == "Dark Scythe" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.RedHQ, itemName) == true
        elseif itemName == "Diamond Mask" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.DiamondMaskShop, itemName) == true
        elseif itemName == "Demon Mask" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.LavaShop, itemName) == true
        elseif itemName == "Honey Mask" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.MasterRoomShop, itemName) == true
        elseif itemName == "Beekeeper's Mask" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.Mountaintop, itemName) == true
        elseif itemName == "Propeller Hat" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.ProShop, itemName) == true
        elseif itemName == "Helmet" then
          arrived = Atlas.Movement.WalkTo(ctx, shops.BasicShop, itemName) == true
        elseif itemName == "Petal Wand" then
          arrived = Atlas.Movement.WalkTo(ctx, shops["Petal Shop"], itemName) == true
        else
          local helpers = Atlas.Features and Atlas.Features.ProgHelpers
          if helpers and type(helpers.ensureShopItemIndex) == "function" then
            pcall(helpers.ensureShopItemIndex)
          end
          local shopMap = Atlas.Data and Atlas.Data.ShopItems and Atlas.Data.ShopItems.shopitems
          local shopName = type(shopMap) == "table" and shopMap[itemName] or nil
          local shopPos = shopName and shops and shops[shopName] or nil
          if shopPos and Atlas.Movement.WalkTo(ctx, shopPos, itemName) then
            arrived = true
          end
        end
        if arrived then
          break
        end
        if attempt == 4 then
          _gearEquipBackoff[itemName] = os.clock() + 30
          return true
        end
      end

      local function invokeEquipOnce()
        local okEq, eqRes = pcall(function()
          return Atlas.Events.ItemPackageEvent:InvokeServer("Equip", { Type = itemName, Category = category })
        end)
        local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
        local function syncCache()
          if csc and type(csc.Update) == "function" then
            if not pcall(Atlas.ClientStatCache, csc.Update, csc) then
              pcall(Atlas.ClientStatCache, csc.Update)
            end
          end
        end
        if okEq and eqRes then
          for _ = 1, 4 do
            task.wait(0.08)
            syncCache()
            if Atlas.Features.IsGearEquipped(itemName) then
              break
            end
          end
          return true
        end
        task.wait(0.12)
        syncCache()
        if Atlas.Features.IsGearEquipped(itemName) then
          return true
        end
        return false
      end

      task.wait(0.10)
      local equippedOk = invokeEquipOnce()
      if not equippedOk and not (ctx and ctx.cancelled) then
        task.wait(0.15)
        equippedOk = invokeEquipOnce()
      end
      if equippedOk then
        _gearEquipBackoff[itemName] = nil
        if isAccessory and itemName ~= "Honey Mask" and Atlas.State then
          Atlas.State._honeyMaskConvertMode = nil
          Atlas.State._honeyMaskConvertUntil = nil
          Atlas.State._honeyMaskEquippedAt = nil
        end
        return nil
      else
        _gearEquipBackoff[itemName] = os.clock() + 30
        Atlas.UI.Console.error("Failed to equip", itemName)
        return true
      end
    end)
    if not okRun then
      _gearEquipBackoff[itemName] = os.clock() + 30
      return finishEquip(true)
    end
    return finishEquip(runRet)
  end

  Atlas.Features.CheckDemonMask = function(ctx, mobName)
    local combatCfg = Atlas.Config and Atlas.Config.combat
    local varsCfg = Atlas.Config and Atlas.Config.vars
    local apCfg = Atlas.Config and Atlas.Config.autoprog
    local apWalkLock = (apCfg and apCfg.enabled == true and apCfg.movement_mode == "Walk")
    local canUseDemon = (varsCfg and varsCfg.movement == "Tween") or (not apWalkLock)
    if canUseDemon
      and combatCfg and combatCfg.demonmask and combatCfg.dmwhitelist and combatCfg.dmwhitelist[mobName]
      and Atlas.Features.OwnsGear("Demon Mask")
      and not Atlas.Features.IsGearEquipped("Demon Mask")
      and not Atlas.Features.IsGearOnBackoff("Demon Mask")
      and Atlas.Features.EquipGear(ctx, "Demon Mask", true) then
      return true
    end
    return nil
  end

  local _stallAnchorX, _stallAnchorY, _stallAnchorZ = nil, nil, nil
  local _stallAnchorAt = 0
  local _stallLastLogAt = 0

  local function resetStallDiag()
    _stallAnchorX = nil
    _stallAnchorY = nil
    _stallAnchorZ = nil
    _stallAnchorAt = 0
    _stallLastLogAt = 0
  end

  local function emitStallDiag(dur, t1Name, t2Name, movedOverride)
    local now = os.clock()
    if now - _stallLastLogAt < 5 then
      return false
    end
    _stallLastLogAt = now
    local hrp = Atlas.Player and Atlas.Player.HRP
    local curField = Atlas.State and Atlas.State.CurrentField
    local inField = false
    if hrp and curField and Atlas.Movement and Atlas.Movement.RawHelper then
      inField = (Atlas.Movement.RawHelper(hrp.Position) == curField)
    end
    local frozen = (Atlas.Modules and Atlas.Modules.CameraTools and Atlas.Modules.CameraTools.PlayerFrozen == true) or false
    local posStr = hrp and string.format("(%.0f,%.0f,%.0f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "(nil)"
    local extra = movedOverride and string.format(" moved=%.2f", movedOverride) or ""
    local msg = string.format(
      "%.1fs still on %s | t1=%s t2=%s | frozen=%s | inField=%s | pos=%s%s",
      dur, tostring(curField or "nil"), tostring(t1Name or "none"), tostring(t2Name or "none"),
      tostring(frozen), tostring(inField), posStr, extra
    )
    if Atlas.UI and Atlas.UI.Console then
      if Atlas.UI.Console.warn then
        pcall(Atlas.UI.Console.warn, "[StallDiag]", msg)
      elseif Atlas.UI.Console.fileLog then
        pcall(Atlas.UI.Console.fileLog, "StallDiag", msg)
      end
    end
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      pcall(Atlas.Telemetry.Emit, "stall_diag", "warn", {
        dur = math.floor(dur * 10) / 10,
        field = tostring(curField or "nil"),
        t1 = tostring(t1Name or "none"),
        t2 = tostring(t2Name or "none"),
        frozen = frozen,
        inField = inField,
        pos = hrp and hrp.Position or nil,
        moved = movedOverride and (math.floor(movedOverride * 100) / 100) or nil,
      }, "stall:" .. tostring(t1Name) .. ":" .. tostring(t2Name))
    end
    return true
  end

  local function checkStallDiag(t1Override, t2Override, taskDur, taskMoved)
    if not Atlas.State or not Atlas.State.IsRunning
      or not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.enabled)
      or not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
      resetStallDiag()
      return false
    end
    local t1Name = t1Override or (Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name)
    if not t1Name and Atlas.State and Atlas.State.FieldSession and Atlas.State.FieldSession.lastTask then
      t1Name = "none(last=" .. tostring(Atlas.State.FieldSession.lastTask) .. ")"
    end
    local t2Name = t2Override or (Atlas.TaskManager and Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name)
    local st = Atlas.TaskManager and Atlas.TaskManager.status
    if st == "convert" or t1Name == "convert" or t2Name == "convert"
      or (t2Name == "avoidmobs" and (not taskDur or taskDur < 15)) then
      resetStallDiag()
      return false
    end
    local isCombatHold = (t1Name == "vicious" or t1Name == "mondo" or t1Name == "crab"
      or t2Name == "avoidvicious" or t2Name == "avoidmondo" or t2Name == "avoidsnail" or t2Name == "avoidaphid")
    local minStallDur = (t1Name == "stumpsnail") and 30.0
      or (isCombatHold and 10.0)
      or ((t1Name == "antchallenge") and 45.0)
      or 1.8
    local hrp = Atlas.Player.HRP
    if not hrp then
      resetStallDiag()
      return false
    end
    local pos = hrp.Position
    local px, py, pz = pos.X, pos.Y, pos.Z
    local now = os.clock()
    if taskDur and taskDur >= minStallDur and taskMoved and taskMoved < 2.0 then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return emitStallDiag(taskDur, t1Name, t2Name, taskMoved)
    end
    if not _stallAnchorX then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return false
    end
    local dx = px - _stallAnchorX
    local dy = py - _stallAnchorY
    local dz = pz - _stallAnchorZ
    if dx * dx + dy * dy + dz * dz >= 2.25 then
      _stallAnchorX, _stallAnchorY, _stallAnchorZ = px, py, pz
      _stallAnchorAt = now
      return false
    end
    local stillDur = now - _stallAnchorAt
    if stillDur >= minStallDur then
      return emitStallDiag(stillDur, t1Name, t2Name, nil)
    end
    return false
  end

  Atlas.Features.CheckStallDiag = checkStallDiag
  Atlas.Features.ResetStallDiag = resetStallDiag

  -- === FieldSession Tracker, Dwell Info & Anti-Bounce Watchdog ===
  local NON_BOUNCE_TASKS = {
    convert = true,
    vicious = true,
    windy = true,
    mondo = true,
    sprouts = true,
    puffshrooms = true,
    rare = true,
    crab = true,
    tunnelbear = true,
    kingbeetle = true,
    claimquests = true,
    menus = true,
    rbc = true,
    rbcstart = true,
    antchallenge = true,
    ["Ant Challenge"] = true,
  }

  local function ensureFieldSession()
    local fs = Atlas.State and Atlas.State.FieldSession
    if not fs then
      fs = {
        field = nil,
        enteredAt = 0,
        onField = false,
        lastLeftAt = 0,
        lastTask = nil,
        shortVisitTimestamps = {},
        elevatedDwellUntil = 0,
        bounceCount = 0,
        lastBounceLogAt = 0,
      }
      if Atlas.State then
        Atlas.State.FieldSession = fs
      end
    end
    return fs
  end

  local NON_FARM_ENTRY_TASKS = {
    mobs = true,
    vicious = true,
    windy = true,
    mondo = true,
    sprouts = true,
    puffshrooms = true,
    rare = true,
    crab = true,
    tunnelbear = true,
    kingbeetle = true,
    antchallenge = true,
    ["Ant Challenge"] = true,
    planters = true,
    toys = true,
    boostersmaintain = true,
    claimquests = true,
    rbc = true,
    rbcstart = true,
    hiddenstickers = true,
    badges = true,
    convert = true,
  }

  local function markFieldEntered(fieldName, nowT, entryTask)
    if not fieldName then return end
    local fs = ensureFieldSession()
    local now = nowT or os.clock()
    fs.outsideSince = nil
    if (not fs.onField) or fs.field ~= fieldName then
      fs.field = fieldName
      fs.enteredAt = now
      fs.onField = true
      fs.enteredByTask = entryTask
    elseif entryTask and fs.enteredByTask and NON_FARM_ENTRY_TASKS[fs.enteredByTask] and not NON_FARM_ENTRY_TASKS[entryTask] then
      fs.enteredAt = now
      fs.enteredByTask = entryTask
    end
  end

  local function recordFieldExit(interrupterTask, nowT)
    local fs = ensureFieldSession()
    if not fs.onField then return end
    local now = nowT or os.clock()
    local prevField = fs.field
    local prevEntryTask = fs.enteredByTask
    local dwellSec = math.max(0, now - (fs.enteredAt or now))
    fs.onField = false
    fs.outsideSince = nil
    fs.enteredByTask = nil
    fs.lastLeftAt = now

    local tName = tostring(interrupterTask or fs.lastTask or "")
    local alive = not (Atlas.Player and Atlas.Player.IsAlive) or Atlas.Player.IsAlive()
    local sameFieldFarmer = (tName == "setfield" and Atlas.State and Atlas.State.CurrentField == prevField)
    if not alive or prevField == nil or sameFieldFarmer or NON_BOUNCE_TASKS[tName] or (prevEntryTask and NON_FARM_ENTRY_TASKS[prevEntryTask]) then
      return
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp.CoreStats
    local pol = cs and cs.Pollen and tonumber(cs.Pollen.Value) or 0
    local cap = cs and cs.Capacity and tonumber(cs.Capacity.Value) or 0
    if cap > 0 and (pol / cap) >= 0.85 then
      return
    end

    if dwellSec < 8 then
      local list = fs.shortVisitTimestamps or {}
      local kept = {}
      for _, ts in ipairs(list) do
        if (now - ts) <= 120 then
          table.insert(kept, ts)
        end
      end
      table.insert(kept, now)
      fs.shortVisitTimestamps = kept
      fs.bounceCount = (fs.bounceCount or 0) + 1
      if (now - (fs.lastBounceLogAt or 0)) >= 3 then
        fs.lastBounceLogAt = now
        local msg = string.format("Left %s after %.1fs -> interrupted by %s (%d/3)", tostring(prevField), dwellSec, tName ~= "" and tName or "unknown", #kept)
        if Atlas.UI and Atlas.UI.Console then
          if Atlas.UI.Console.warn then
            pcall(Atlas.UI.Console.warn, "[AntiBounce]", msg)
          elseif Atlas.UI.Console.fileLog then
            pcall(Atlas.UI.Console.fileLog, "AntiBounce", msg)
          end
        end
        if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
          pcall(Atlas.Telemetry.Emit, "anti_bounce", "warn", {
            field = tostring(prevField),
            dwellSec = math.floor(dwellSec * 10) / 10,
            interrupter = tName ~= "" and tName or "unknown",
            recentCount = #kept,
            totalBounces = fs.bounceCount,
          }, "bounce:" .. tostring(prevField) .. ":" .. tostring(tName))
        end
      end
      if #kept >= 3 and now >= (fs.elevatedDwellUntil or 0) then
        fs.elevatedDwellUntil = now + 180
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
          pcall(Atlas.UI.Console.warn, "[AntiBounce]", "Elevated field dwell lock (75s for 180s) after 3 rapid bounces")
        end
      end
    end
  end

  local function getFieldDwellInfo(nowT)
    local fs = ensureFieldSession()
    local now = nowT or os.clock()
    local minDwell = (now < (fs.elevatedDwellUntil or 0)) and 75 or 45
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp.CoreStats
    local pol = cs and cs.Pollen and tonumber(cs.Pollen.Value) or 0
    local cap = cs and cs.Capacity and tonumber(cs.Capacity.Value) or 0
    local bagPct = (cap > 0) and (pol / cap * 100) or 0

    local curField = Atlas.State and Atlas.State.CurrentField
    local inCurField = false
    if curField and Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper then
      local okRaw, fName = pcall(Atlas.Movement.RawHelper, Atlas.Player.HRP.Position)
      inCurField = (okRaw and fName == curField)
    end
    if inCurField then
      if (not fs.onField) or fs.field ~= curField then
        fs.field = curField
        fs.enteredAt = now
        fs.onField = true
      end
      local dwellSec = math.max(0, now - (fs.enteredAt or now))
      return true, dwellSec, bagPct, minDwell, curField
    end
    return false, 0, bagPct, minDwell, fs.field
  end

  local function shouldDeferRoutineFieldInterrupt(graceSec, nowT)
    if not (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) then
      return false
    end
    local onFieldNow, dwellSec, bagPct, minDwell = getFieldDwellInfo(nowT)
    if not onFieldNow then
      return false
    end
    local limit = graceSec or minDwell
    if minDwell > 45 and graceSec then
      limit = math.max(graceSec, 45)
    end
    return (dwellSec < limit) and (bagPct < 85)
  end

  Atlas.Features.MarkFieldEntered = markFieldEntered
  Atlas.Features.RecordFieldExit = recordFieldExit
  Atlas.Features.GetFieldDwellInfo = getFieldDwellInfo
  Atlas.Features.ShouldDeferRoutineFieldInterrupt = shouldDeferRoutineFieldInterrupt
  ensureFieldSession()

  local function callWithTrace(fn, ...)
    if type(xpcall) ~= "function" then
      return pcall(fn, ...)
    end
    local args = table.pack(...)
    local tbOut = nil
    local ok, res = xpcall(function()
      return fn(table.unpack(args, 1, args.n))
    end, function(err)
      if type(debug) == "table" and type(debug.traceback) == "function" then
        tbOut = debug.traceback(tostring(err), 2)
      end
      return err
    end)
    return ok, res, tbOut
  end

  local function reportTaskError(taskLabel, errMsg, traceback)
    if Atlas.Telemetry and type(Atlas.Telemetry.RecordError) == "function" then
      pcall(Atlas.Telemetry.RecordError, taskLabel, errMsg, traceback)
    end
    if Atlas.Net and Atlas.Net.MainSocket then
      Atlas.State.SyncCounter = Atlas.State.SyncCounter + 1
      Atlas.ThreadManager:Add(Atlas.State.SyncCounter, function()
        if Atlas.Net and Atlas.Net.MainSocket then
          pcall(function()
            Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({
              type = "error",
              message = errMsg,
              task = taskLabel,
              v = Atlas.Version or "",
            }))
          end)
        end
      end)
    end
  end

  Atlas.Features.SetTaskContext = function(callerName, overrides)
    if not (Atlas.TaskManager and Atlas.TaskManager.context) then
      return
    end
    local ctxTbl = Atlas.TaskManager.context
    local savedCtx = {}
    for ck, cv in pairs(ctxTbl) do
      savedCtx[ck] = cv
    end
    local function exitCtx(retVal)
      local wasCancelled = ctxTbl.cancelled
      table.clear(ctxTbl)
      for ck, cv in pairs(savedCtx) do
        ctxTbl[ck] = cv
      end
      if wasCancelled then
        ctxTbl.cancelled = true
      end
      return retVal
    end

    if overrides then
      local keepCancelled = ctxTbl.cancelled
      table.clear(ctxTbl)
      if keepCancelled then
        ctxTbl.cancelled = true
      end
      for k, v in pairs(overrides) do
        ctxTbl[k] = v
      end
    end

    for _, item in ipairs(Atlas.TaskManager.fallback) do
      if not Atlas.Config then
        return exitCtx()
      end
      if not item.taskname or Atlas.TaskManager.tasks[item.taskname] then
        local skipped = false
        if item.skipconditions then
          for _, cond in ipairs(item.skipconditions) do
            if ctxTbl[cond] then
              skipped = true
              break
            end
          end
        end
        if not skipped then
          if Atlas.TaskManager.priority and Atlas.TaskManager.priority.combococonut
            and Atlas.TaskManager.priority.combococonut <= item.priority then
            Atlas.TaskManager.status = "farm"
          end
          if ctxTbl.cancelled or not Atlas.State.IsRunning or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
            return exitCtx(true)
          end
          ctxTbl.cancelled2 = nil
          local origPrio2 = item.priority
          local t2Start = os.clock()
          local t2Pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
          Atlas.TaskManager.task2 = item
          local ok, res, tb2 = callWithTrace(item.fn, ctxTbl)
          item.priority = origPrio2
          local t2Dur = os.clock() - t2Start
          local t2Moved = (t2Pos and Atlas.Player and Atlas.Player.HRP) and (Atlas.Player.HRP.Position - t2Pos).Magnitude or nil
          checkStallDiag(callerName, (t2Dur >= 0.05) and (item and item.name) or nil, t2Dur, t2Moved)
          if Atlas.TaskManager then
            Atlas.TaskManager.task2 = nil
          end

          if ok then
            if res then
              return exitCtx(true)
            end
          else
            if item and item.name == "convert" and Atlas.State then
              Atlas.State._honeyMaskConvertMode = nil
              Atlas.State._honeyMaskConvertUntil = nil
              Atlas.State._honeyMaskEquippedAt = nil
            end
            if Atlas.UI.Console then
              Atlas.UI.Console.error(res)
              reportTaskError(tostring(callerName) .. "." .. tostring(item and item.name), res, tb2)
            else
              reportTaskError(tostring(callerName) .. "." .. tostring(item and item.name), res, tb2)
            end
          end
        end
      end
    end
    return exitCtx()
  end

  Atlas.ThreadManager:Add("farm", function()
    local camTools = Atlas.Modules.CameraTools
    local afCfg = Atlas.Config.autofarm
    local tm = Atlas.TaskManager
    local _lastFarmState, _lastActiveTask, _frozenSince, _lastLoopStatus

    local function logFarmState(state)
      if state ~= _lastFarmState then
        _lastFarmState = state
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
          Atlas.UI.Console.fileLog("Farm", state)
        end
      end
    end

    while Atlas.Services.RunService.Heartbeat:Wait() do
      _lastLoopStatus = tm.status

      if not Atlas.State.IsRunning then
        tm.status = nil
        resetStallDiag()
        logFarmState("idle: IsRunning=false (Stop Everything ON)")
        continue
      end
      if not afCfg.enabled then
        tm.status = nil
        resetStallDiag()
        logFarmState("idle: autofarm.enabled=false")
        continue
      end
      if not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        tm.status = nil
        resetStallDiag()
        logFarmState("idle: Humanoid dead/missing")
        if Atlas.Player.WaitForAliveCharacter then
          Atlas.Player.WaitForAliveCharacter(15)
        end
        task.wait(0.25)
        continue
      end

      local isProg = (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) or (Atlas.Config.toys and Atlas.Config.toys.prog)
      logFarmState("active: field1=" .. tostring(afCfg.field1) .. " prog=" .. tostring(isProg))

      if camTools and camTools.PlayerFrozen then
        if not _frozenSince then
          _frozenSince = os.clock()
        else
          local fDur = os.clock() - _frozenSince
          local hasMenu = false
          local refs = Atlas.State and Atlas.State.GuiRefs
          if refs and refs.Dialog and refs.Dialog.Visible then hasMenu = true end
          if refs and refs.MinigameLayer and refs.MinigameLayer.Visible then hasMenu = true end
          local lp = Atlas.Player and Atlas.Player.LocalPlayer
          local pg = lp and lp:FindFirstChild("PlayerGui")
          local sg = pg and pg:FindFirstChild("ScreenGui")
          local rbcGui = sg and (sg:FindFirstChild("RoboBearPrompt") or sg:FindFirstChild("RoboBearGui"))
          if rbcGui and rbcGui.Visible then hasMenu = true end
          if (not hasMenu and fDur > 20) or fDur > 45 then
            if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
              pcall(Atlas.Features.DismissBeePopUp, 0)
            end
            if type(camTools.EnablePlayerMovement) == "function" then
              pcall(Atlas.ClientStatCache, camTools.EnablePlayerMovement)
            end
            pcall(function() camTools.PlayerFrozen = false end)
            if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.warn then
              pcall(Atlas.UI.Console.warn, "[Farm]", "Cleared stuck PlayerFrozen after " .. string.format("%.1fs", fDur))
            end
            if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
              pcall(Atlas.Telemetry.Emit, "player_frozen_cleared", "warn", {
                dur = math.floor(fDur * 10) / 10,
                hasMenu = hasMenu,
                field = Atlas.State and Atlas.State.CurrentField or nil,
              })
            end
            _frozenSince = nil
          end
        end
      else
        _frozenSince = nil
      end

      local nowT = os.clock()
      local ft = Atlas.State.FarmTelemetry
      if not ft then
        ft = {
          startTime = nowT,
          lastTick = nowT,
          fieldTime = 0,
          travelTime = 0,
          convertTime = 0,
          stuckAborts = 0,
          pollenPrev = nil,
          pollenRate = 0,
          smoothFieldStreak = 0,
        }
        Atlas.State.FarmTelemetry = ft
      end
      local dt = math.min(math.max(nowT - (ft.lastTick or nowT), 0), 2)
      ft.lastTick = nowT
      local curStatus = tm.status or _lastLoopStatus
      local task1Name = tm.task1 and tm.task1.name
      local isConverting = (curStatus == "convert") or (task1Name == "convert")
      local curField = Atlas.State.CurrentField
      local inCurField = curField and Atlas.Player and Atlas.Player.HRP and Atlas.Movement and Atlas.Movement.RawHelper
        and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == curField
      local onFieldNow = (not isConverting) and inCurField and (curStatus == "farm" or (Atlas.State.IsRunning and afCfg.enabled))
      if isConverting then
        if Atlas.State.FieldSession and Atlas.State.FieldSession.onField then
          recordFieldExit("convert", nowT)
        end
        ft.convertTime = ft.convertTime + dt
        ft.smoothFieldStreak = 0
        resetStallDiag()
      elseif onFieldNow then
        markFieldEntered(curField, nowT, task1Name or _lastActiveTask)
        ft.fieldTime = ft.fieldTime + dt
        ft.smoothFieldStreak = (ft.smoothFieldStreak or 0) + dt
        if ft.smoothFieldStreak >= 20 then
          ft.unstuckResets = 0
          ft.smoothFieldStreak = 0
        end
        checkStallDiag()
      else
        local fsNow = Atlas.State.FieldSession
        if fsNow and fsNow.onField then
          local sameFieldEdgeSlip = (curField ~= nil and curField == fsNow.field)
            and (task1Name == nil or task1Name == "setfield" or task1Name == "quests")
          if sameFieldEdgeSlip then
            if not fsNow.outsideSince then
              fsNow.outsideSince = nowT
            end
            if (nowT - fsNow.outsideSince) >= 2.0 then
              recordFieldExit(task1Name or _lastActiveTask, nowT)
            end
          else
            recordFieldExit(task1Name or _lastActiveTask, nowT)
          end
        end
        ft.travelTime = ft.travelTime + dt
        ft.smoothFieldStreak = 0
      end

      local lpObj = Atlas.Player and Atlas.Player.LocalPlayer
      local csObj = lpObj and (lpObj:FindFirstChild("CoreStats") or (type(lpObj) == "table" and lpObj.CoreStats or nil))
      local polObj = csObj and (csObj:FindFirstChild("Pollen") or (type(csObj) == "table" and csObj.Pollen or nil))
      local curPollen = polObj and polObj.Value
      if type(curPollen) == "number" then
        if ft.pollenPrev ~= nil and dt > 0 then
          local dPollen = curPollen - ft.pollenPrev
          if dPollen > 0 then
            local instRate = dPollen / dt
            ft.pollenRate = (ft.pollenRate and ft.pollenRate > 0) and (ft.pollenRate * 0.7 + instRate * 0.3) or instRate
          elseif not onFieldNow then
            ft.pollenRate = (ft.pollenRate or 0) * 0.92
          end
        end
        ft.pollenPrev = curPollen
      end

      local FIELD_SELECTOR_TASKS = {
        setfield = true,
        quests = true,
        planterfield = true,
        boostedfield = true,
        fieldwinds = true,
        guiding = true,
        gummybeacon = true,
        follow = true,
        sparkles = true,
        badges = true,
        combococonutfield = true,
        interrupt = true,
        graphstatus1 = true,
      }
      table.clear(tm.context)
      local farmTaskName, farmTaskItem = nil, nil
      for _, taskItem in ipairs(tm.queue) do
        if not Atlas.Config then
          return
        end
        if not Atlas.State.IsRunning or not afCfg.enabled or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
          tm.status = nil
          if (not Atlas.State.IsRunning or not afCfg.enabled) and Atlas.State.LastStatusText and Atlas.State.LastStatusText ~= "" and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
            pcall(Atlas.UI.Console.status, true)
          end
          break
        end
        if (not taskItem.taskname or tm.tasks[taskItem.taskname])
          and not (camTools and camTools.PlayerFrozen and taskItem.name ~= "menus") then
          local skipped = false
          if taskItem.skipconditions then
            for _, cond in ipairs(taskItem.skipconditions) do
              if tm.context[cond] then
                skipped = true
                break
              end
            end
          end
          if not skipped then
            tm.context.cancelled = nil
            tm.task2 = nil
            local origPrio1 = taskItem.priority
            local origName1 = taskItem.name
            local t1Pos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
            tm.task1 = taskItem
            local taskStartedAt = os.clock()
            local ok, res, tb1 = callWithTrace(taskItem.fn, tm.context)
            local ranName1 = (taskItem and taskItem.name) or origName1
            taskItem.priority = origPrio1
            taskItem.name = origName1
            tm.task1 = nil
            if ok and res ~= nil and res ~= "farm" and not FIELD_SELECTOR_TASKS[origName1] and tm.status == "farm" then
              tm.status = nil
            end

            local taskDt = os.clock() - taskStartedAt
            local taskMoved = (t1Pos and Atlas.Player and Atlas.Player.HRP) and (Atlas.Player.HRP.Position - t1Pos).Magnitude or nil
            if ranName1 == "convert" then
              resetStallDiag()
            elseif ranName1 ~= "antchallenge" and taskDt >= 1.8 and t1Pos and Atlas.Player and Atlas.Player.HRP
              and Atlas.State.CurrentField and Atlas.Movement and Atlas.Movement.RawHelper
              and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == Atlas.State.CurrentField then
              checkStallDiag(ranName1, nil, taskDt, taskMoved)
            end
            if taskDt > 1.5 and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
              Atlas.UI.Console.fileLog("TaskSlow", tostring(ranName1) .. " took " .. string.format("%.2fs", taskDt))
            end
            if ok and (res ~= nil or tm.context.cancelled or taskDt >= 1.5) and Atlas.Telemetry and type(Atlas.Telemetry.RecordTaskTransition) == "function" then
              pcall(Atlas.Telemetry.RecordTaskTransition, {
                name = ranName1,
                res = res,
                dur = taskDt,
                moved = taskMoved,
                cancelled = tm.context.cancelled == true,
                field = Atlas.State and Atlas.State.CurrentField or nil,
              })
            end
            if ok and res ~= nil and (taskItem and taskItem.name) ~= _lastActiveTask then
              _lastActiveTask = taskItem and taskItem.name
              if res ~= "farm" then
                ensureFieldSession().lastTask = _lastActiveTask
              end
              if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.fileLog then
                Atlas.UI.Console.fileLog("Task", "active: " .. tostring(_lastActiveTask) .. " -> " .. tostring(res))
              end
            elseif ok and res ~= nil and res ~= "farm" and taskItem and taskItem.name then
              ensureFieldSession().lastTask = taskItem.name
            end

            if ok then
              if res then
                if res == "farm" then
                  farmTaskName = taskItem.name
                  farmTaskItem = taskItem
                else
                  tm.status = nil
                  if Atlas.State then
                    Atlas.State._statusNeedsFarmRefresh = true
                  end
                  if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.clearLiveAction then
                    pcall(Atlas.UI.Console.clearLiveAction)
                  end
                end
                break
              elseif tm.context.cancelled then
                tm.status = nil
                if Atlas.State then
                  Atlas.State._statusNeedsFarmRefresh = true
                end
                if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.clearLiveAction then
                  pcall(Atlas.UI.Console.clearLiveAction)
                end
                break
              end
            else
              tm.status = nil
              if Atlas.State then
                Atlas.State._statusNeedsFarmRefresh = true
              end
              if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.clearLiveAction then
                pcall(Atlas.UI.Console.clearLiveAction)
              end
              if Atlas.UI.Console then
                Atlas.UI.Console.error("[Task:" .. tostring(taskItem and taskItem.name) .. "]", res)
              end
              reportTaskError(tostring(taskItem and taskItem.name), res, tb1)
            end
          end
        end
      end

      if farmTaskName and Atlas.State.IsRunning and afCfg.enabled and Atlas.Player.IsAlive and Atlas.Player.IsAlive() then
        local needStatusRefresh = (not Atlas.State.LastStatusText or Atlas.State.LastStatusText == "")
          or (Atlas.State._statusNeedsFarmRefresh == true)
        if needStatusRefresh and Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
          Atlas.State._statusNeedsFarmRefresh = nil
          local restoredGoal = nil
          if farmTaskName == "quests" and Atlas.State.Quests and type(Atlas.State.Quests.CurrentLabel) == "string" and Atlas.State.Quests.CurrentLabel ~= "" then
            restoredGoal = Atlas.State.Quests.CurrentLabel
          elseif Atlas.State._farmGoalByTask and type(Atlas.State._farmGoalByTask[farmTaskName]) == "string" and Atlas.State._farmGoalByTask[farmTaskName] ~= "" then
            restoredGoal = Atlas.State._farmGoalByTask[farmTaskName]
          elseif Atlas.State.CurrentField then
            restoredGoal = "Farming " .. tostring(Atlas.State.CurrentField)
          end
          if restoredGoal then
            pcall(Atlas.UI.Console.status, true, restoredGoal)
          end
        end
        if farmTaskName ~= "quests" and Atlas.State and Atlas.State.Quests and type(Atlas.State.Quests.tasks) == "table" then
          local savedPuff = Atlas.State.Quests.tasks.puffshrooms
          Atlas.State.Quests.tasks = savedPuff and { puffshrooms = savedPuff } or {}
          if Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled
            and Atlas.State.CurrentField
            and Atlas.Features and type(Atlas.Features.ApplyCoProgressQuestHelpers) == "function" then
            pcall(Atlas.Features.ApplyCoProgressQuestHelpers, tm.context, Atlas.State.CurrentField)
          end
        end
        local savedPrio = farmTaskItem and farmTaskItem.priority
        local savedName = farmTaskItem and farmTaskItem.name
        tm.task1 = farmTaskItem
        local okFarm, farmErr, tbFarm = callWithTrace(Atlas.Features.SetTaskContext, farmTaskName)
        if farmTaskItem then
          farmTaskItem.priority = savedPrio
          farmTaskItem.name = savedName
        end
        tm.task1 = nil
        if not okFarm then
          if Atlas.UI and Atlas.UI.Console then
            Atlas.UI.Console.error("[Farm:" .. tostring(farmTaskName) .. "]", farmErr)
          end
          reportTaskError(tostring(farmTaskName), farmErr, tbFarm)
        end
      else
        tm.status = nil
      end
    end
  end)

  -- === Task: graphstatus1 ===
  Atlas.TaskManager:Add("graphstatus1", function()
    if Atlas.Webhooks and Atlas.Webhooks.hourstart and Atlas.Webhooks.graph and Atlas.Webhooks.graph.status_changes then
      if Atlas.Webhooks.laststatus ~= 3 then
        Atlas.Webhooks.graph.status_changes[tostring(os.time() - Atlas.Webhooks.hourstart)] = 3
        Atlas.Webhooks.laststatus = 3
      end
    end
  end, nil, "graphstatus1")

  -- Populate shared RoboBearPrompt & Ant Field state consumed by rbc.lua (do NOT clobber _R[6]/_R[11] used by UI!)
  do
    local pg = Atlas.Player.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Atlas.Player.LocalPlayer:WaitForChild("PlayerGui", 15)
    local sg = pg and (pg:FindFirstChild("ScreenGui") or pg:WaitForChild("ScreenGui", 15))
    local rbp = sg and (sg:FindFirstChild("RoboBearPrompt") or sg:WaitForChild("RoboBearPrompt", 10))
    local mf = rbp and (rbp:FindFirstChild("MainFrame") or rbp:WaitForChild("MainFrame", 5))
    local rbpBox = mf and (mf:FindFirstChild("Box") or mf:WaitForChild("Box", 5))
    Atlas.State.GuiRefs = Atlas.State.GuiRefs or {}
    Atlas.State.GuiRefs.RBC = {
      gui = rbp,
      box = rbpBox,
      startRoundBtn = rbpBox and rbpBox:FindFirstChild("StartRoundButton") or nil,
      questScreen = rbpBox and rbpBox:FindFirstChild("QuestSelectScreen") or nil,
      beeScreen = rbpBox and rbpBox:FindFirstChild("BeeSelectScreen") or nil,
      upgradeScreen = rbpBox and rbpBox:FindFirstChild("UpgradeSelectScreen") or nil,
      endScreen = rbpBox and rbpBox:FindFirstChild("EndScreen") or nil,
    }
  end

  Atlas.ConnectionManager.rbc = function(enable)
    local evStart = Atlas.Events and Atlas.Events.RoboBearRoundStart
    local evEnd = Atlas.Events and Atlas.Events.RoboBearRoundEnd
    local c1 = evStart and evStart.OnClientEvent and _RT.getConnections(evStart.OnClientEvent) or {}
    local c2 = evEnd and evEnd.OnClientEvent and _RT.getConnections(evEnd.OnClientEvent) or {}
    local startFn = type(c1[1]) == "table" and type(c1[1].Function) == "function" and c1[1].Function or nil
    local endFn = type(c2[1]) == "table" and type(c2[1].Function) == "function" and c2[1].Function or nil

    local function attachRbcEvFallback(active)
      if active then
        if not Atlas.ConnectionManager:Get("rbc_start_fb") and evStart and evStart.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_start_fb", evStart.OnClientEvent:Connect(function()
            if Atlas.TaskManager then
              Atlas.TaskManager.tasks.rbc = true
              if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
            end
          end))
        end
        if not Atlas.ConnectionManager:Get("rbc_end_fb") and evEnd and evEnd.OnClientEvent then
          Atlas.ConnectionManager:Add("rbc_end_fb", evEnd.OnClientEvent:Connect(function()
            if Atlas.TaskManager then
              Atlas.TaskManager.tasks.rbc = nil
              if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
            end
          end))
        end
      else
        Atlas.ConnectionManager:Cancel("rbc_start_fb")
        Atlas.ConnectionManager:Cancel("rbc_end_fb")
      end
    end

    if not (startFn and endFn and _RT.hasHookFunction()) then
      attachRbcEvFallback(enable)
      return
    end
    if enable and not isfunctionhooked(startFn) then
      local origStart, origEnd
      local wrapStart = function(...)
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.rbc = true
          if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
        end
        if origStart then
          return origStart(...)
        end
      end
      local wrapEnd = function(...)
        if Atlas.TaskManager then
          Atlas.TaskManager.tasks.rbc = nil
          if Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
        end
        if origEnd then
          return origEnd(...)
        end
      end
      local ok1, old1 = pcall(hookfunction, startFn, newcclosure(wrapStart))
      if ok1 and type(old1) == "function" then origStart = old1 else ok1 = false end
      local ok2, old2 = false, nil
      if ok1 then
        ok2, old2 = pcall(hookfunction, endFn, newcclosure(wrapEnd))
        if ok2 and type(old2) == "function" then origEnd = old2 else ok2 = false end
      end
      if ok1 and ok2 then
        Atlas.State.Session[startFn] = origStart
        Atlas.State.Session[endFn] = origEnd
      else
        if ok1 then _RT.restoreFunction(Atlas, startFn) end
        if ok2 then _RT.restoreFunction(Atlas, endFn) end
        attachRbcEvFallback(true)
      end
    elseif not enable then
      if isfunctionhooked(startFn) then
        _RT.restoreFunction(Atlas, startFn)
        _RT.restoreFunction(Atlas, endFn)
      end
      attachRbcEvFallback(false)
    end
  end

  _R[18] = Atlas.State.GuiRefs.MinigameLayer
  _R[19] = Atlas.State.GuiRefs.Dialog
  local fzInit = workspace:FindFirstChild("FlowerZones")
  local antField = fzInit and fzInit:FindFirstChild("Ant Field") or nil
  Atlas.State.AntFieldMin = nil
  Atlas.State.AntFieldMax = nil
  if antField and antField.Position and antField.Size and antField.Position.Magnitude > 5 then
    local half = (antField.Size + Vector3.new(3, 30, 9)) * 0.5
    local center = antField.Position + Vector3.new(-2, 0, 0)
    Atlas.State.AntFieldMin = center - half
    Atlas.State.AntFieldMax = center + half
  end
  if Atlas.Movement then
    Atlas.Movement.IsInAntField = function(pos)
      local aMin = Atlas.State and Atlas.State.AntFieldMin
      local aMax = Atlas.State and Atlas.State.AntFieldMax
      if not (pos and aMin and aMax) then
        return false
      end
      return pos.X >= aMin.X and pos.X <= aMax.X
        and pos.Y >= aMin.Y and pos.Y <= aMax.Y
        and pos.Z >= aMin.Z and pos.Z <= aMax.Z
    end
  end
end

function M.registerSproutsAndPuffs(Atlas)
  local sproutLooting = false
  local puffLooting = false
  local farmSprout

  local function countSprouts()
    local n = 0
    for _ in pairs(Atlas.State.Trackers.sprout) do
      n = n + 1
    end
    return n
  end

  local function isPlantTimeAllowed()
    local spCfg = Atlas.Config.sprouts
    if not spCfg.plantday and not spCfg.plantnight then
      return true
    end
    local ct = Atlas.Services.Lighting.ClockTime
    if spCfg.plantnight and (ct >= 19 or ct <= 5) then
      return true
    end
    if spCfg.plantday and ct < 19 and ct > 5 then
      return true
    end
    return false
  end

  local function canPlantSproutInField(fieldName)
    local spCfg = Atlas.Config.sprouts
    if not (spCfg.plant and Atlas.Config.autofarm.field1 == fieldName and spCfg.amount and spCfg.left > 0) then
      return false
    end
    if isFieldBlockedByBoss(Atlas, fieldName) then
      return false
    end
    return isPlantTimeAllowed()
  end

  local function pickBestSprout(ctx)
    local anySeen = nil
    local bestObj, bestInfo, bestDistSq = nil, nil, nil
    local spCfg = Atlas.Config.sprouts
    local field1 = Atlas.Config.autofarm.field1

    for obj, info in pairs(Atlas.State.Trackers.sprout) do
      if ctx.cancelled then
        return true
      end
      if not obj or not obj.Parent or type(info) ~= "table" then
        Atlas.State.Trackers.sprout[obj] = nil
      else
        anySeen = true
        local field = info.Field
        local rarity = info.Rarity
        local blocked = (not field)
          or (field ~= field1 and spCfg.fieldsbl and spCfg.fieldsbl[field])
          or isFieldBlockedByBoss(Atlas, field)

        if not blocked then
          local allowed = (field == field1)
          if not allowed and spCfg.enabled then
            local rbl = spCfg.raritybl
            if not rbl then
              allowed = true
            else
              local rarityName = SPROUT_RARITY_NAMES[rarity]
              allowed = (rarityName == nil) or not rbl[rarityName]
            end
          end

          if allowed and Atlas.Player and Atlas.Player.HRP and obj and obj.Parent then
            local dx = obj.Position.X - Atlas.Player.HRP.Position.X
            local dz = obj.Position.Z - Atlas.Player.HRP.Position.Z
            local distSq = dx * dx + dz * dz
            if not bestObj or rarity > bestInfo.Rarity or (rarity == bestInfo.Rarity and distSq < bestDistSq) then
              bestObj = obj
              bestInfo = info
              bestDistSq = distSq
            end
          end
        end
      end
    end
    return anySeen, bestObj, bestInfo
  end

  Atlas.State.Timers.sprouts = function()
    local enabled = Atlas.Config.sprouts.enabled or Atlas.Config.sprouts.plant
    if not enabled then
      Atlas.ConnectionManager:Cancel("sprouts")
      Atlas.ConnectionManager:Cancel("sprouts2")
      Atlas.ThreadManager:Cancel("sprouts")
      Atlas.State.Trackers.sprout = {}
      Atlas.State.Trackers.sproutold = nil
      Atlas.TaskManager:Cancel("sprouts", false, Atlas.TaskManager.task1, "cancelled", true)
      if Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "sprouts" then
        Atlas.TaskManager.context.cancelled = true
      end
      return
    end

    if not Atlas.ConnectionManager:Get("sprouts") then
      local sprouts = workspace:FindFirstChild("Sprouts")
      if not sprouts then
        return
      end
      Atlas.ConnectionManager:Add("sprouts", sprouts.ChildAdded:Connect(function(child)
        if not child or child.Name ~= "Sprout" or not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout) then
          return
        end
        if Atlas.TaskManager then Atlas.TaskManager.tasks.sprouts = true end
        local rarity = (child.BrickColor and SPROUT_RARITY_BY_COLOR[child.BrickColor.Name]) or 5
        Atlas.State.Trackers.sprout[child] = { Rarity = rarity, Field = Atlas.Movement.RawHelper(child.Position) }
        if not sproutLooting and Atlas.TaskManager and Atlas.TaskManager.task1 then
          local t1 = Atlas.TaskManager.task1
          local spField = Atlas.State.Trackers.sprout[child] and Atlas.State.Trackers.sprout[child].Field
          local spCfg = Atlas.Config and Atlas.Config.sprouts
          local rarName = SPROUT_RARITY_NAMES[rarity]
          local spEligible = spField ~= nil
            and (Atlas.State.FieldTokens and Atlas.State.FieldTokens[spField])
            and not isFieldBlockedByBoss(Atlas, spField)
            and not (spCfg and spCfg.fieldsbl and spCfg.fieldsbl[spField])
            and not (spCfg and spCfg.raritybl and rarName and spCfg.raritybl[rarName])
          local isConvertingHive = (Atlas.TaskManager.status == "convert")
            or (Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name == "convert")
          if spEligible and not isConvertingHive then
            if (t1.name ~= "sprouts" or not Atlas.State.Trackers.sproutold) and Atlas.TaskManager.priority.sprouts < t1.priority then
              if Atlas.TaskManager.context then
                Atlas.TaskManager.context.cancelled = true
                Atlas.State._lastCancelReason = "sprouts"
              end
            elseif t1.name == "sprouts" and Atlas.State.Trackers.sproutold and Atlas.State.Trackers.sproutold[2] and Atlas.State.Trackers.sproutold[2].Rarity < rarity then
              Atlas.State.Trackers.sproutold = nil
              if Atlas.TaskManager.context then
                Atlas.TaskManager.context.cancelled = true
                Atlas.State._lastCancelReason = "sprouts_upgrade"
              end
            end
          end
        end
      end))
      Atlas.ConnectionManager:Add("sprouts2", sprouts.ChildRemoved:Connect(function(child)
        if child and child.Name == "Sprout" and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout then
          Atlas.State.Trackers.sprout[child] = nil
        end
      end))
      Atlas.ThreadManager:Add("sprouts", function()
        if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.sprout) then
          return
        end
        for _, item in ipairs(sprouts:GetChildren()) do
          if item and item.Parent and item.Name == "Sprout" then
            local rarity = (item.BrickColor and SPROUT_RARITY_BY_COLOR[item.BrickColor.Name]) or 5
            Atlas.State.Trackers.sprout[item] = { Rarity = rarity, Field = Atlas.Movement.RawHelper(item.Position) }
            if Atlas.TaskManager then
              Atlas.TaskManager:Cancel("sprouts", true, Atlas.TaskManager.task1, "cancelled", true)
            end
          end
        end
      end)
    end

    Atlas.State.Trackers.sproutold = nil
    if Atlas.Config.sprouts.plant then
      Atlas.TaskManager.tasks.sprouts = true
    end
    Atlas.TaskManager:Cancel("sprouts", Atlas.TaskManager.tasks.sprouts, Atlas.TaskManager.task1, "cancelled")
  end

  farmSprout = function(ctx, sproutObj, target, isChained)
    if Atlas.Player and Atlas.Player.HRP
      and (Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop).Magnitude < 500
      and not Atlas.Movement.TalkToNPC(ctx) then
      return true
    end
    Atlas.Movement.GetFieldAtPos(target.Field)

    while not ctx.cancelled and sproutObj and sproutObj.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
      Atlas.Features.SetTaskContext("sprouts")
    end
    if ctx.cancelled then
      return true
    end

    sproutLooting = true
    if Atlas.TaskManager and Atlas.TaskManager.task1 then
      Atlas.TaskManager.task1.priority = 0
    end

    local function finishLoot()
      sproutLooting = false
      if Atlas.TaskManager and Atlas.TaskManager.task1 then
        Atlas.TaskManager.task1.priority = Atlas.TaskManager.priority.sprouts
      end
    end

    local nextSproutObj, nextSproutInfo = nil, nil
    local okLoot, lootErr = pcall(function()
      local lootStart = os.clock()
      local lastTokenAt = nil
      local plantedAnother = nil
      local lootOpts = {
        loot = true,
        ignoreflower = true,
        ignoreconvert = true,
        ignoremask = true,
        ignoremats = true,
        ignorestatus = true,
      }

      while (os.clock() - lootStart) < 20 and Atlas.Services.RunService.Heartbeat:Wait() do
        if not (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.Health > 0) then
          break
        end
        if not Atlas.State.IsRunning or not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.enabled) then
          break
        end
        if ctx.cancelled then
          return
        end

        local wantCollect = (Atlas.Config.sprouts.collect ~= false)
        if wantCollect then
          if Atlas.Features.SetTaskContext("sprouts", lootOpts) then
            lastTokenAt = os.clock()
          end
          if lastTokenAt and (os.clock() - lastTokenAt) > 1 then
            return
          end
          if not lastTokenAt and not plantedAnother and (os.clock() - lootStart) > 4.5 then
            return
          end
        end

        if plantedAnother then
          for obj, info in pairs(Atlas.State.Trackers.sprout) do
            if info.Field == target.Field then
              nextSproutObj = obj
              nextSproutInfo = info
              return
            end
          end
        end

        if canPlantSproutInField(target.Field) then
          local existsInField = false
          for _, info in pairs(Atlas.State.Trackers.sprout) do
            if info.Field == target.Field then
              existsInField = true
              break
            end
          end
          if not existsInField then
            local stats = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
            if type(stats) == "table" then
              local lastBean = stats.PlayerActiveTimes and stats.PlayerActiveTimes["Magic Bean"]
              local beans = stats.Eggs and stats.Eggs.MagicBean
              if beans and beans > 0 and (not lastBean or (os.time() - lastBean) > 5) then
                local spCfg = Atlas.Config.sprouts
                local prevSpCnt = countSprouts()
                Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Magic Bean" })
                if type(stats.PlayerActiveTimes) == "table" then
                  stats.PlayerActiveTimes["Magic Bean"] = os.time()
                end
                local spWait = os.clock()
                while not ctx.cancelled and countSprouts() <= prevSpCnt and (os.clock() - spWait) < 2 do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
                if countSprouts() > prevSpCnt then
                  spCfg.left = math.max(0, (spCfg.left or 0) - 1)
                  Atlas.Utils.SaveConfig()
                  if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.sproutsleft then
                    Atlas.UI.Elements.farming.sproutsleft.Text = "Amount Left: " .. tostring(spCfg.left)
                  end
                  if Atlas.Webhooks and Atlas.Webhooks.stats then
                    Atlas.Webhooks.stats["Total Sprouts"] = (Atlas.Webhooks.stats["Total Sprouts"] or 0) + 1
                  end
                  Atlas.UI.Console.log("Planting sprout in", target.Field)
                  lootStart = os.clock()
                  lastTokenAt = nil
                  plantedAnother = true
                elseif not wantCollect then
                  return
                end
              elseif not wantCollect then
                return
              end
            elseif not wantCollect then
              return
            end
          end
        elseif not wantCollect and not plantedAnother then
          return
        end
      end
    end)

    finishLoot()
    if not okLoot then
      error(lootErr, 0)
    end
    if nextSproutObj and nextSproutInfo then
      Atlas.State.Trackers.sproutold = { nextSproutObj, nextSproutInfo }
      Atlas.UI.Console.status(nil, "Farming", SPROUT_RARITY_NAMES[nextSproutInfo.Rarity], "Sprout in", nextSproutInfo.Field)
      return farmSprout(ctx, nextSproutObj, nextSproutInfo, true)
    end
    return true
  end

  local function plantSprout(ctx)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp then
      return
    end
    local prevCount = countSprouts()
    local field1 = Atlas.Config.autofarm.field1
    local inField = Atlas.Movement.RawHelper(hrp.Position) == field1
    local stats = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
    if type(stats) ~= "table" or not (stats.Eggs and stats.Eggs.MagicBean and stats.Eggs.MagicBean > 0) then
      Atlas.State.Trackers._nextSproutPlantCheck = os.clock() + 30
      return
    end

    Atlas.UI.Console.status(nil, "Planting sprout in", field1)
    Atlas.Movement.GetFieldAtPos(field1)
    if not inField then
      if (hrp.Position - Atlas.Data.Shops.GummyBearShop).Magnitude < 500 and not Atlas.Movement.TalkToNPC(ctx) then
        return true
      end
      local arrived = (Atlas.Config.vars.movement == "Tween" and Atlas.Movement.TweenTo(ctx, Atlas.State.CurrentFieldPos))
        or (Atlas.Config.vars.movement ~= "Tween" and Atlas.Movement.FindPath(ctx, Atlas.State.CurrentFieldPos, field1))
      if not arrived then
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= field1 then
        return true
      end
    end

    local lastBean = stats.PlayerActiveTimes and stats.PlayerActiveTimes["Magic Bean"]
    if lastBean and os.time() - lastBean < 5 then
      local waitStart = os.clock()
      while not ctx.cancelled and (os.clock() - waitStart) < 5 and Atlas.Services.RunService.Heartbeat:Wait() do
      end
      if ctx.cancelled or countSprouts() > prevCount then
        return true
      end
    end

    local spCfg = Atlas.Config.sprouts
    Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Magic Bean" })
    if type(stats.PlayerActiveTimes) == "table" then
      stats.PlayerActiveTimes["Magic Bean"] = os.time()
    end
    local spawnWait = os.clock()
    while not ctx.cancelled and countSprouts() <= prevCount and (os.clock() - spawnWait) < 2 do
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    if countSprouts() > prevCount then
      if type(spCfg.left) == "number" then
        spCfg.left = math.max(0, spCfg.left - 1)
      end
      Atlas.Utils.SaveConfig()
      if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.farming and Atlas.UI.Elements.farming.sproutsleft then
        Atlas.UI.Elements.farming.sproutsleft.Text = "Amount Left: " .. tostring(spCfg.left or 0)
      end
      return true
    end
    if ctx.cancelled then
      return true
    end
    return nil
  end

  -- === Task: sprouts ===
  Atlas.TaskManager:Add("sprouts", function(ctx)
    local prev = Atlas.State.Trackers.sproutold
    if prev then
      if prev[1] and prev[1].Parent then
        return farmSprout(ctx, prev[1], prev[2])
      end
      Atlas.State.Trackers.sproutold = nil
    end

    local anySeen, bestObj, bestInfo = pickBestSprout(ctx)
    if ctx.cancelled then
      return true
    end
    if bestInfo then
      Atlas.State.Trackers.sproutold = { bestObj, bestInfo }
      if Atlas.Webhooks and Atlas.Webhooks.stats then
        Atlas.Webhooks.stats["Total Sprouts"] = (Atlas.Webhooks.stats["Total Sprouts"] or 0) + 1
      end
      Atlas.UI.Console.status(nil, "Farming", SPROUT_RARITY_NAMES[bestInfo.Rarity], "Sprout in", bestInfo.Field)
      return farmSprout(ctx, bestObj, bestInfo)
    end

    local spCfg = Atlas.Config.sprouts
    local wantsPlant = spCfg and spCfg.plant and (tonumber(spCfg.left) or 0) > 0
    if wantsPlant then
      local nowT = os.clock()
      local nextChk = Atlas.State.Trackers._nextSproutPlantCheck or 0
      if nowT >= nextChk then
        if canPlantSproutInField(Atlas.Config.autofarm.field1) then
          return plantSprout(ctx)
        else
          Atlas.State.Trackers._nextSproutPlantCheck = nowT + 5
        end
      end
      return nil
    end
    if not anySeen then
      Atlas.TaskManager.tasks.sprouts = nil
    end
    return nil
  end, nil, "sprouts")

  local function matchesQuestPuffField(qPuff, fieldName)
    if qPuff == true then
      return true
    end
    if type(qPuff) == "string" then
      return qPuff == fieldName
    end
    if type(qPuff) == "table" then
      return fieldName ~= nil and qPuff[fieldName] == true
    end
    return false
  end

  local function matchesQuestPuffEntry(fieldName, rarityNum, levelNum)
    local aq = Atlas.Config and Atlas.Config.autoquest
    if not (aq and aq.enabled and aq.puffshrooms) then
      return false
    end
    local qList = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.puffshrooms
    if type(qList) == "table" and #qList > 0 then
      for _, q in ipairs(qList) do
        if type(q) == "table" then
          local fOk = (not q.Field or q.Field == fieldName)
          local rMin = (type(q.Rarity) == "string" and PUFF_RARITY_BY_NAME[q.Rarity]) or (type(q.Rarity) == "number" and q.Rarity) or nil
          local rOk = (not rMin) or ((tonumber(rarityNum) or 1) >= rMin)
          local lOk = (not q.MinLevel) or ((tonumber(levelNum) or 1) >= (tonumber(q.MinLevel) or 1))
          if fOk and rOk and lOk then
            return true
          end
        end
      end
      return false
    end
    local qPuff = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.puffshrooms or nil
    return matchesQuestPuffField(qPuff, fieldName)
  end

  local function pickBestPuff(ctx, questOnly)
    local puffs = Atlas.State.Trackers.puffshroom
    local pCfg = Atlas.Config.puffshrooms
    local anySeen = nil
    local bestObj, bestInfo, bestIsPrio, bestDistSq = nil, nil, nil, nil
    local minRarity = PUFF_RARITY_BY_NAME[pCfg.rarity] or 1

    for obj, info in pairs(puffs) do
      if ctx.cancelled then
        return true
      end
      if not obj or not obj.Parent or type(info) ~= "table" or not info.timeleft then
        puffs[obj] = nil
      else
        local okPt, pText = pcall(function() return info.timeleft.Text end)
        if not okPt or type(pText) ~= "string" then
          puffs[obj] = nil
        else
          anySeen = true
          if not info.Field then
            info.Field = Atlas.Movement.RawHelper(info.Position)
            if not info.Field then
              puffs[obj] = nil
            end
          end
          local timeSec = parsePuffTimeSec(pText)
          local questMinTime = math.min(tonumber(pCfg.mintime) or 15, 10)
          local questMaxLvl = math.max(tonumber(pCfg.max) or 16, 15)
          local isQuestMatch = info.Field ~= nil and matchesQuestPuffEntry(info.Field, info.rarity, info.level)
          local passQuest = isQuestMatch and timeSec >= questMinTime and (info.level or 1) <= questMaxLvl
          local pRarName = PUFF_RARITY_NAMES[info.rarity]
          local passFarm = (not questOnly)
            and timeSec >= (pCfg.mintime or 0)
            and (info.level or 1) <= (pCfg.max or 25)
            and (info.level or 1) >= (pCfg.min or 1)
            and not (pCfg.fieldsbl and pCfg.fieldsbl[info.Field])
            and not (pCfg.raritybl and pRarName and pCfg.raritybl[pRarName])
            and (info.rarity or 1) >= minRarity
          if info.Field
            and (passQuest or passFarm)
            and not isFieldBlockedByBoss(Atlas, info.Field)
            and Atlas.Player and Atlas.Player.HRP and info.Position then
              local dx = info.Position.X - Atlas.Player.HRP.Position.X
              local dz = info.Position.Z - Atlas.Player.HRP.Position.Z
              local distSq = dx * dx + dz * dz
              local isPrio = isQuestMatch or (pCfg.priorityfields and pCfg.priorityfields[info.Field])

              local isBetter = false
              if not bestObj then
                isBetter = true
              elseif info.rarity > bestInfo.rarity then
                isBetter = true
              elseif info.rarity == bestInfo.rarity then
                if isPrio and not bestIsPrio then
                  isBetter = true
                elseif not (bestIsPrio and not isPrio) then
                  if pCfg.highlvlpriority then
                    isBetter = (info.level > bestInfo.level) or (info.level == bestInfo.level and distSq < bestDistSq)
                  else
                    isBetter = distSq < bestDistSq
                  end
                end
              end
              if isBetter then
                bestObj = obj
                bestInfo = info
                bestIsPrio = isPrio
                bestDistSq = distSq
              end
            end
        end
      end
    end

    if bestObj then
      return anySeen, bestObj, bestInfo
    end

    local qPuff = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.tasks and Atlas.State.Quests.tasks.puffshrooms or nil
    local spores = Atlas.State.Trackers.puffshroomspore
    for posKey, info in pairs(spores) do
      if ctx.cancelled then
        return true
      end
      if not info.Field then
        info.Field = Atlas.Movement.RawHelper(posKey)
        if not info.Field then
          spores[posKey] = nil
          anySeen = true
        end
      end
      local allowedSporeField = questOnly and matchesQuestPuffField(qPuff, info.Field)
        or (not questOnly and not (pCfg.fieldsbl and pCfg.fieldsbl[info.Field]))
      if info.Field
        and allowedSporeField
        and not isFieldBlockedByBoss(Atlas, info.Field)
        and Atlas.Player and Atlas.Player.HRP then
        local dx = posKey.X - Atlas.Player.HRP.Position.X
        local dz = posKey.Z - Atlas.Player.HRP.Position.Z
        local distSq = dx * dx + dz * dz
        anySeen = true
        if not bestObj or distSq < bestDistSq then
          bestObj = posKey
          bestInfo = info
          bestDistSq = distSq
        end
      end
    end

    return anySeen, bestObj, bestInfo, true
  end

  Atlas.State.Timers.puffshrooms = function()
    local aqCfg = Atlas.Config.autoquest
    local enabled = (Atlas.Config.puffshrooms and Atlas.Config.puffshrooms.enabled)
      or (aqCfg and aqCfg.enabled and aqCfg.puffshrooms)
    if not enabled then
      Atlas.ConnectionManager:Cancel("puffshrooms")
      Atlas.ConnectionManager:Cancel("puffshrooms2")
      Atlas.ThreadManager:Cancel("puffshrooms")
      Atlas.State.Trackers.puffshroom = {}
      Atlas.State.Trackers.puffold = nil
      Atlas.TaskManager:Cancel("puffshrooms", enabled, Atlas.TaskManager.task1, "cancelled", true)
      return
    end

    if not Atlas.ConnectionManager:Get("puffshrooms") then
      local happenings = workspace:FindFirstChild("Happenings")
      local puffshrooms = happenings and happenings:FindFirstChild("Puffshrooms")
      if not puffshrooms then
        return
      end

      local function isPuffEligibleNow(entryObj)
        if not entryObj or not entryObj.Position then
          return false
        end
        local fieldName = entryObj.Field or (Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(entryObj.Position))
        entryObj.Field = fieldName
        if not fieldName or not (Atlas.State.FieldTokens and Atlas.State.FieldTokens[fieldName]) then
          return false
        end
        if isFieldBlockedByBoss(Atlas, fieldName) then
          return false
        end
        local pCfg = Atlas.Config and Atlas.Config.puffshrooms
        local matchesQuest = matchesQuestPuffEntry(fieldName, entryObj.rarity, entryObj.level)
        local wantFarm = (pCfg and pCfg.enabled == true)
        if wantFarm and pCfg.maintain then
          local okB, bStart, bStack = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, "Puffshroom Blessing")
          if okB and bStart and (tonumber(bStack) or 0) >= 100 and (os.time() - bStart) < 7500 then
            wantFarm = false
          end
        end
        local okT, tText = pcall(function() return entryObj.timeleft and entryObj.timeleft.Text end)
        local timeSec = (okT and type(tText) == "string") and parsePuffTimeSec(tText) or 999
        local questMaxLvl = math.max(tonumber(pCfg and pCfg.max) or 16, 15)
        if matchesQuest and timeSec >= math.min(tonumber(pCfg and pCfg.mintime) or 15, 10) and (entryObj.level or 1) <= questMaxLvl then
          return true
        end
        if not wantFarm then
          return false
        end
        local minRar = PUFF_RARITY_BY_NAME[pCfg.rarity] or 1
        local pRarName = PUFF_RARITY_NAMES[entryObj.rarity]
        if pCfg.fieldsbl and pCfg.fieldsbl[fieldName] then return false end
        if pCfg.raritybl and pRarName and pCfg.raritybl[pRarName] then return false end
        if (entryObj.rarity or 1) < minRar then return false end
        if timeSec < (pCfg.mintime or 0) then return false end
        if (entryObj.level or 1) < (pCfg.min or 1) or (entryObj.level or 1) > (pCfg.max or 25) then return false end
        return true
      end

      Atlas.ConnectionManager:Add("puffshrooms", puffshrooms.ChildAdded:Connect(function(child)
        local stem, timeLabel, rarity, level = extractPuffInfo(child)
        if not stem or not child or not child.Parent or not stem.Parent then
          return
        end
        if not (Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom) then
          return
        end
        local entry = { Position = stem.Position, timeleft = timeLabel, rarity = rarity, level = level }
        Atlas.State.Trackers.puffshroom[child] = entry
        if not isPuffEligibleNow(entry) then
          if not entry.Field then
            Atlas.State.Trackers.puffshroom[child] = nil
          end
          return
        end
        if Atlas.TaskManager then Atlas.TaskManager.tasks.puffshrooms = true end

        if puffLooting or not (Atlas.TaskManager and Atlas.TaskManager.task1) then
          return
        end
        local t1 = Atlas.TaskManager.task1
        local isConvertingHive = (Atlas.TaskManager.status == "convert")
          or (Atlas.TaskManager.task2 and Atlas.TaskManager.task2.name == "convert")
        if isConvertingHive then
          return
        end
        if (t1.name ~= "puffshrooms" or not Atlas.State.Trackers.puffold)
          and Atlas.TaskManager.priority.puffshrooms < t1.priority then
          Atlas.TaskManager.context.cancelled = true
          Atlas.State._lastCancelReason = "puffshrooms"
          return
        end
        if t1.name == "puffshrooms" and Atlas.State.Trackers.puffold
          and Atlas.State.Trackers.puffold[2] and Atlas.State.Trackers.puffold[2].rarity < rarity then
          Atlas.State.Trackers.puffold = nil
          Atlas.TaskManager.context.cancelled = true
          Atlas.State._lastCancelReason = "puffshrooms_upgrade"
        end
      end))

      Atlas.ConnectionManager:Add("puffshrooms2", puffshrooms.ChildRemoved:Connect(function(child)
        if Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.puffshroom then
          Atlas.State.Trackers.puffshroom[child] = nil
        end
      end))

      Atlas.ThreadManager:Add("puffshrooms", function()
        for _, item in ipairs(puffshrooms:GetChildren()) do
          local stem, timeLabel, rarity, level = extractPuffInfo(item)
          if stem then
            if not Atlas.State.Trackers then
              return
            end
            if item and item.Parent and stem.Parent and Atlas.State.Trackers.puffshroom then
              local entry = {
                Position = stem.Position,
                timeleft = timeLabel,
                rarity = rarity,
                level = level,
              }
              Atlas.State.Trackers.puffshroom[item] = entry
              if isPuffEligibleNow(entry) and Atlas.TaskManager then
                Atlas.TaskManager:Cancel("puffshrooms", true, Atlas.TaskManager.task1, "cancelled", true)
              end
            end
          end
        end
      end)
    end

    Atlas.State.Trackers.puffold = nil
    Atlas.TaskManager:Cancel("puffshrooms", enabled, Atlas.TaskManager.task1, "cancelled", true)
  end

  local function farmPuff(ctx, puffObj, target)
    Atlas.UI.Console.status(nil, "Farming lvl", target.level, string.lower(PUFF_RARITY_NAMES[target.rarity] or "unknown"), "puffshroom in", target.Field)
    if target.Field ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(target.Field, true)
    end
    if Atlas.Player and Atlas.Player.HRP
      and (Atlas.Player.HRP.Position - Atlas.Data.Shops.GummyBearShop).Magnitude < 500
      and not Atlas.Movement.TalkToNPC(ctx) then
      return true
    end

    local hive = Atlas.Player and Atlas.Player.Hive
    if not hive then
      local lpH = Atlas.Player and Atlas.Player.LocalPlayer
      local hcObj = lpH and lpH:FindFirstChild("Honeycomb")
      hive = hcObj and hcObj.Value or nil
      if hive and Atlas.Player then
        Atlas.Player.Hive = hive
      end
    end
    local okPh, isHiveConv = pcall(function()
      local p = hive and ((type(hive.FindFirstChild) == "function" and hive:FindFirstChild("Phase")) or hive.Phase)
      local v = p and p.Value
      return type(v) == "string" and v ~= "" and v ~= "Idle"
    end)
    local convRes = Atlas.Features.ConvertPollen(ctx, true, okPh and isHiveConv == true)
    if convRes == "restart" then
      return true
    elseif convRes == "balloon" or convRes == "honey" then
      for _, fbTask in ipairs((Atlas.TaskManager and Atlas.TaskManager.fallback) or {}) do
        if fbTask and fbTask.name == "convert" and type(fbTask.fn) == "function" then
          local prevT2 = Atlas.TaskManager.task2
          Atlas.TaskManager.task2 = fbTask
          pcall(fbTask.fn, ctx)
          Atlas.TaskManager.task2 = prevT2
          break
        end
      end
      if ctx.cancelled then
        return true
      end
    end
    local inTargetField = (Atlas.Player and Atlas.Player.HRP and Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) == target.Field)
    if not inTargetField then
      local arrived = (Atlas.Config.vars.movement == "Tween" and Atlas.Movement.TweenTo(ctx, target.Position - Vector3.new(0, 4, 0)))
        or (Atlas.Config.vars.movement ~= "Tween" and Atlas.Movement.FindPath(ctx, target.Position, target.Field))
      if not arrived then
        return true
      end
      if not (Atlas.Player and Atlas.Player.HRP) or Atlas.Movement.RawHelper(Atlas.Player.HRP.Position) ~= target.Field then
        return true
      end
    end

    local farmOpts = { onesprinkler = true, origin = target.Position, range = 25 }
    while not ctx.cancelled and puffObj and puffObj.Parent and Atlas.Services.RunService.Heartbeat:Wait() do
      Atlas.Features.SetTaskContext("puffshrooms", farmOpts)
    end

    puffLooting = true
    local okLoot, lootErr = pcall(function()
      local lootStart = os.clock()
      local lastTokenAt = nil
      local lootOpts = {
        origin = target.Position,
        range = 25,
        loot = true,
        loot2 = true,
        ignoreprio = true,
        ignoreflower = true,
        ignoreconvert = true,
        ignoremask = true,
        ignoremats = true,
        ignorestatus = true,
      }
      while not ctx.cancelled and (os.clock() - lootStart) < 4 and Atlas.Services.RunService.Heartbeat:Wait() do
        if Atlas.Features.SetTaskContext("puffshrooms", lootOpts) then
          lastTokenAt = os.clock()
        end
        if lastTokenAt and (os.clock() - lastTokenAt) > 0.25 then
          break
        end
      end

      if not ctx.cancelled then
        local prioTask = nil
        for _, fbTask in ipairs(Atlas.TaskManager.fallback) do
          if fbTask.name == "prioritytoken" then
            prioTask = fbTask
            break
          end
        end
        local prioStart = os.clock()
        while not ctx.cancelled and (os.clock() - prioStart) < 4 and Atlas.Services.RunService.Heartbeat:Wait() do
          local gotPrio = nil
          if prioTask and type(prioTask.fn) == "function" then
            Atlas.TaskManager.context.cancelled2 = nil
            Atlas.TaskManager.task2 = prioTask
            local okP2, resP2 = pcall(prioTask.fn, Atlas.TaskManager.context, true)
            gotPrio = okP2 and resP2 or nil
            Atlas.TaskManager.task2 = nil
          end
          if not gotPrio then
            break
          end
        end
      end
    end)
    puffLooting = false
    if not okLoot then
      error(lootErr, 0)
    end
    return true
  end

  -- === Task: puffshrooms ===
  Atlas.TaskManager:Add("puffshrooms", function(ctx)
    local prev = Atlas.State.Trackers.puffold
    if prev then
      if prev[1] and prev[1].Parent then
        return farmPuff(ctx, prev[1], prev[2])
      end
      Atlas.State.Trackers.puffold = nil
    end

    local quests = Atlas.State and Atlas.State.Quests
    local qTasks = quests and quests.tasks
    local aqCfg = Atlas.Config.autoquest
    if aqCfg and aqCfg.enabled and aqCfg.puffshrooms and quests and qTasks then
      if (os.clock() - (quests.lastcheck or 0)) > 0.25 then
        quests:Refresh()
      end
      local qList = quests.puffshrooms
      if type(qList) == "table" and #qList > 0 then
        local fieldSet, anyField = {}, false
        for _, item in ipairs(qList) do
          if item and item.Field then
            fieldSet[item.Field] = true
          else
            anyField = true
          end
        end
        qTasks.puffshrooms = anyField and true or (next(fieldSet) and fieldSet or nil)
      else
        qTasks.puffshrooms = nil
      end
    elseif qTasks then
      qTasks.puffshrooms = nil
    end

    local wantFarmPuff = Atlas.Config.puffshrooms and Atlas.Config.puffshrooms.enabled
    local wantQuestPuff = aqCfg and aqCfg.enabled and aqCfg.puffshrooms and qTasks and qTasks.puffshrooms
    if not (wantFarmPuff or wantQuestPuff) then
      Atlas.TaskManager.tasks.puffshrooms = nil
      return
    end
    if wantFarmPuff and Atlas.Config.puffshrooms.maintain then
      local startTime, stack = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Puffshroom Blessing")
      if startTime and (tonumber(stack) or 0) >= 100 and (os.time() - startTime) < 7500 then
        wantFarmPuff = false
        if not wantQuestPuff then
          Atlas.TaskManager.tasks.puffshrooms = nil
          return
        end
      end
    end

    local anySeen, bestObj, bestInfo, isSpore = pickBestPuff(ctx, not wantFarmPuff)
    if ctx.cancelled then
      return true
    end
    if bestInfo then
      if isSpore then
        Atlas.Movement.GetFieldAtPos(bestInfo.Field, true)
        return "farm"
      end
      Atlas.State.Trackers.puffold = { bestObj, bestInfo }
      return farmPuff(ctx, bestObj, bestInfo)
    end
    if not anySeen then
      Atlas.TaskManager.tasks.puffshrooms = nil
    end
    return nil
  end, nil, "puffshrooms")

  -- === Task: interrupt ===
  Atlas.TaskManager:Add("interrupt", function(ctx)
    local hrp = Atlas.Player and Atlas.Player.HRP
    if not hrp or Atlas.Movement.RawHelper(hrp.Position) ~= Atlas.State.CurrentField then
      return
    end
    local afCfg = Atlas.Config.autofarm
    if (afCfg.scorching and ((Atlas.State.Trackers.scorching and Atlas.State.Trackers.scorching >= 26)
      or Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Scorching Star Aura")))
      or (afCfg.pop and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Pop Star Aura"))
      or (afCfg.gummy and Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Gummy Star Aura")) then
      if Atlas.State.CurrentField and Atlas.State.CurrentFieldPos
        and (hrp.Position - Atlas.State.CurrentFieldPos).Magnitude < 200 then
        ctx.passive = true
        return
      end
      local sp = Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
      if sp and sp.Value and (hrp.Position - sp.Value.Position).Magnitude < 50 then
        ctx.passive = true
        return
      end
    end
    if not Atlas.Config.toys.interrupt then
      ctx.nointerrupt = true
    end
  end)
end

function M.registerFieldModes(Atlas)
  -- === Task: combococonutfield ===
  Atlas.TaskManager:Add("combococonutfield", function(ctx)
    if not (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.combococonuts and Atlas.Config.autofarm.combofield) then
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.combococonutfield = nil
      end
      return nil
    end
    local combos = Atlas.State.Trackers.combococonut
    local bestField, bestDistSq = nil, nil
    local found = false
    local fz = workspace:FindFirstChild("FlowerZones")

    for posKey, info in pairs(combos) do
      if ctx.cancelled then
        return true
      end
      if not info.Field then
        info.Field = Atlas.Movement.RawHelper(posKey)
        if not info.Field then
          combos[posKey] = nil
        end
      end
      if info.Field then
        found = true
        if Atlas.State.FieldTokens and Atlas.State.FieldTokens[info.Field] and not isFieldBlockedByBoss(Atlas, info.Field) then
          local zone = fz and fz:FindFirstChild(info.Field)
          local hrp = Atlas.Player and Atlas.Player.HRP
          if zone and hrp then
            local dx = zone.Position.X - hrp.Position.X
            local dz = zone.Position.Z - hrp.Position.Z
            local distSq = dx * dx + dz * dz
            if not bestField or distSq < bestDistSq then
              bestField = info.Field
              bestDistSq = distSq
            end
          elseif not bestField then
            bestField = info.Field
            bestDistSq = math.huge
          end
        end
      end
    end

    if bestField then
      if bestField ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(bestField)
      end
      ctx.combofield = true
      return "farm"
    end
    if not found then
      Atlas.TaskManager.tasks.combococonutfield = nil
    end
    return nil
  end, nil, "combococonutfield")

  -- === Task: follow ===
  Atlas.TaskManager:Add("follow", function(ctx)
    if not (Atlas.State.Gates.followfield and Atlas.State.Gates.following) then
      local followTarget = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.follow
      local targetChar = (type(followTarget) == "string" and followTarget ~= "") and workspace:FindFirstChild(followTarget) or nil
      local followHrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
      if followHrp then
        local fieldName = Atlas.Movement.RawHelper(followHrp.Position)
        if fieldName and fieldName ~= Atlas.State.Gates.followfield then
          if not (Atlas.Config.misc.followfieldsbl and Atlas.Config.misc.followfieldsbl[fieldName]) then
            Atlas.State.Gates.followfield = fieldName
          end
        end
      end
    end
    if Atlas.State.Gates.followfield then
      if Atlas.Config.misc.sprinkleronly and Atlas.State.Trackers.sprinklers == Atlas.State.Gates.followfield then
        ctx.ignoresprinklers = true
        return
      end
      if Atlas.State.Gates.followfield ~= Atlas.State.CurrentField then
        Atlas.Movement.GetFieldAtPos(Atlas.State.Gates.followfield)
      end
      Atlas.UI.Console.status(true, "Following player in", Atlas.State.Gates.followfield)
      return "farm"
    end
    return nil
  end, nil, "follow")

  -- === Task: sparkles (cross-field Sparkles hunter when Farm Leaves + Sparkles Any Field is enabled) ===
  Atlas.TaskManager:Add("sparkles", function(ctx)
    local afCfg = Atlas.Config and Atlas.Config.autofarm
    if not (afCfg and afCfg.leaves and afCfg.sparklesany ~= false) then
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.sparkles = nil
      end
      return nil
    end

    local leavesTrk = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.leaves
    local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}
    local curField = Atlas.State and Atlas.State.CurrentField
    local hrpPos = Atlas.Player and Atlas.Player.HRP and Atlas.Player.HRP.Position
    local nowClock = os.clock()

    local counts = {}
    local nearestSq = {}
    local curCount = 0
    if type(leavesTrk) == "table" then
      for lk, info in pairs(leavesTrk) do
        local deadPart = (type(info) == "table" and info.Particle and (not info.Particle.Parent or info.Particle.Enabled == false))
        if not (lk and lk.Parent) or type(info) ~= "table" or deadPart then
          leavesTrk[lk] = nil
        elseif info.Kind == "Sparkles"
          and (not info.AddedAt or (nowClock - info.AddedAt) <= 55)
          and not Atlas.Movement.IsRecentlyReached(leavesTrk, lk) then
          local pos = lk.Position
          local fName = info.Field or (pos and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(pos))
          if fName and not info.Field then
            info.Field = fName
          end
          if fName and fName ~= "Ant Field" and fieldTokens[fName] and not isFieldBlockedByBoss(Atlas, fName) then
            counts[fName] = (counts[fName] or 0) + 1
            if fName == curField then
              curCount = curCount + 1
            end
            if hrpPos and pos then
              local dx, dz = pos.X - hrpPos.X, pos.Z - hrpPos.Z
              local dSq = dx * dx + dz * dz
              if not nearestSq[fName] or dSq < nearestSq[fName] then
                nearestSq[fName] = dSq
              end
            end
          end
        end
      end
    end

    local chosenField = nil
    if curField and curCount > 0 then
      chosenField = curField
    else
      local bestCnt, bestDist = 0, math.huge
      for fName, cnt in pairs(counts) do
        local d = nearestSq[fName] or math.huge
        if cnt > bestCnt or (cnt == bestCnt and d < bestDist) or (cnt == bestCnt and d == bestDist and (not chosenField or fName < chosenField)) then
          chosenField = fName
          bestCnt = cnt
          bestDist = d
        end
      end
    end

    if chosenField and Atlas.Features and Atlas.Features.QuestDirector
      and type(Atlas.Features.QuestDirector.ShouldYieldFieldMode) == "function"
      and Atlas.Features.QuestDirector.ShouldYieldFieldMode("sparkles", chosenField, counts[chosenField] or 1) then
      chosenField = nil
    end

    if chosenField then
      if chosenField ~= curField then
        Atlas.Movement.GetFieldAtPos(chosenField, true)
      end
      ctx.ignoresprinklers = true
      local spLabel = "Farming Sparkles in " .. chosenField
      Atlas.State._farmGoalByTask = Atlas.State._farmGoalByTask or {}
      Atlas.State._farmGoalByTask.sparkles = spLabel
      if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.status then
        Atlas.UI.Console.status(true, spLabel)
      end
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.leaves = true
      end
      return "farm"
    end

    -- Stay briefly on the field after popping the last Sparkle so dropped resources get looted before switching back!
    local lootUntil = Atlas.State and Atlas.State._sparkleLootUntil
    local lootPos = Atlas.State and Atlas.State._sparkleLootPos
    local lootField = Atlas.State and Atlas.State._sparkleLootField
    if lootUntil and nowClock <= lootUntil and lootPos and lootField and lootField == curField
      and Atlas.State.Trackers and Atlas.State.Trackers.field and Atlas.State.Trackers.field[lootField] then
      local fb = Atlas.State.Trackers.field[lootField]
      local hasDrop = false
      local rSq = 324 -- 18 studs
      for _, bName in ipairs({ "priotoken", "priotokenloot", "tokenlink", "token", "treattoken" }) do
        local tbl = fb[bName]
        if tbl then
          for tid, tpos in pairs(tbl) do
            if tpos and tpos.X and not Atlas.Movement.IsRecentlyReached(tbl, tid) then
              local dx, dz = tpos.X - lootPos.X, tpos.Z - lootPos.Z
              if (dx * dx + dz * dz) <= rSq then
                hasDrop = true
                break
              end
            end
          end
        end
        if hasDrop then break end
      end
      if hasDrop then
        ctx.ignoresprinklers = true
        ctx.ignoreflower = true
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.setLiveAction then
          pcall(Atlas.UI.Console.setLiveAction, "Looting Sparkle Drops (" .. lootField .. ")", "farm")
        end
        return "farm"
      end
    end

    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.sparkles = nil
    end
    return nil
  end, nil, "sparkles")

  local function isActiveQuestField(fieldName)
    if not fieldName then return false end
    local q = Atlas.State and Atlas.State.Quests
    if type(q) ~= "table" then return false end
    if q.Current and q.Current.Field == fieldName then
      return true
    end
    if type(q.list) == "table" then
      for _, qItem in ipairs(q.list) do
        if type(qItem) == "table" and qItem.Field == fieldName then
          return true
        end
      end
    end
    return false
  end

  local function fieldTieBreakBonus(fieldName)
    if fieldName == Atlas.Config.autofarm.field1 then
      return 4
    end
    return FIELD_TIEBREAK_BONUS[fieldName] or 0
  end

  Atlas.Features.PickBestField = function(a, b)
    local scoreA = (tonumber(a.combo) or 0) + (isActiveQuestField(a.field) and 0.75 or 0)
    local scoreB = (tonumber(b.combo) or 0) + (isActiveQuestField(b.field) and 0.75 or 0)
    if math.abs(scoreA - scoreB) < 0.001 then
      scoreA = scoreA + fieldTieBreakBonus(a.field)
      scoreB = scoreB + fieldTieBreakBonus(b.field)
    end
    return scoreA > scoreB
  end

  -- === Task: boostedfield ===
  Atlas.TaskManager:Add("boostedfield", function()
    if not Atlas.Config.toys.enabled then
      return
    end
    local candidates = {}
    local bl = Atlas.Config.boosters.fieldsbl
    for fieldName in pairs(Atlas.State.FieldTokens) do
      if not (bl and bl[fieldName]) and not isFieldBlockedByBoss(Atlas, fieldName) then
        local startTime, combo = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, fieldName .. " Boost")
        if combo and Atlas.Config.boosters.min <= combo then
          table.insert(candidates, { field = fieldName, combo = combo, start = startTime })
        end
      end
    end
    table.sort(candidates, Atlas.Features.PickBestField)
    local best = candidates[1]
    if best and Atlas.Features and Atlas.Features.QuestDirector
      and Atlas.Features.QuestDirector.ShouldYieldBoostedField
      and Atlas.Features.QuestDirector.ShouldYieldBoostedField(best.field, best.combo) then
      best = nil
    end
    if not best then
      return
    end
    if best.field ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(best.field, true)
    end
    Atlas.UI.Console.status(true, "Farming", best.field, "with +" .. best.combo * 100, "% pollen")
    return "farm"
  end, nil, "boostedfield")

  -- === Task: fieldwinds ===
  Atlas.TaskManager:Add("fieldwinds", function()
    if not Atlas.Config.toys.enabled then
      return
    end
    local candidates = {}
    local bl = Atlas.Config.toys.windsfieldsbl
    for fieldName in pairs(Atlas.State.FieldTokens) do
      if not (bl and bl[fieldName]) and not isFieldBlockedByBoss(Atlas, fieldName) then
        local startTime, combo = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, fieldName .. " Winds")
        if combo then
          table.insert(candidates, { field = fieldName, combo = combo, start = startTime })
        end
      end
    end
    table.sort(candidates, Atlas.Features.PickBestField)
    local best = candidates[1]
    if best and Atlas.Features and Atlas.Features.QuestDirector
      and type(Atlas.Features.QuestDirector.ShouldYieldFieldMode) == "function"
      and Atlas.Features.QuestDirector.ShouldYieldFieldMode("fieldwinds", best.field, best.combo) then
      best = nil
    end
    if not best then
      return
    end
    if best.field ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(best.field, true)
    end
    Atlas.UI.Console.status(true, "Farming", best.field, "with", best.combo .. "x winds")
    return "farm"
  end, nil, "fieldwinds")

  -- === Task: guiding ===
  Atlas.TaskManager:Add("guiding", function(ctx)
    local guidings = Atlas.State.Trackers.guiding
    local bestField, bestDistSq = nil, nil
    local bl = Atlas.Config.autofarm.guidingfieldsbl

    for obj, info in pairs(guidings) do
      if ctx.cancelled then
        return true
      end
      if not obj or not obj.Parent then
        guidings[obj] = nil
      else
        local pos = obj.Position
        if not info.Field then
          info.Field = Atlas.Movement.RawHelper(pos)
          if not info.Field then
            guidings[obj] = nil
          end
        end
        if info.Field and not (bl and bl[info.Field]) and not isFieldBlockedByBoss(Atlas, info.Field) then
          local hrp = Atlas.Player and Atlas.Player.HRP
          if hrp then
            local dx = pos.X - hrp.Position.X
            local dz = pos.Z - hrp.Position.Z
            local distSq = dx * dx + dz * dz
            if not bestField or distSq < bestDistSq then
              bestField = info.Field
              bestDistSq = distSq
            end
          end
        end
      end
    end

    if bestField and Atlas.Features and Atlas.Features.QuestDirector
      and type(Atlas.Features.QuestDirector.ShouldYieldFieldMode) == "function"
      and Atlas.Features.QuestDirector.ShouldYieldFieldMode("guiding", bestField, 1) then
      bestField = nil
    end
    if not bestField then
      return
    end
    if bestField ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(bestField, true)
    end
    Atlas.UI.Console.status(true, "Farming guiding star in", bestField)
    return "farm"
  end, nil, "guiding")

  -- === Task: gummybeacon ===
  Atlas.TaskManager:Add("gummybeacon", function()
    local fieldName = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.gummybeacon
    if not fieldName or (Atlas.Config.beesmas and Atlas.Config.beesmas.gummybeacon3 and Atlas.Config.beesmas.gummybeacon3[fieldName]) then
      if Atlas.TaskManager then Atlas.TaskManager.tasks.gummybeacon = nil end
      return
    end
    if fieldName ~= Atlas.State.CurrentField then
      Atlas.Movement.GetFieldAtPos(fieldName, true)
    end
    Atlas.UI.Console.status(true, "Farming gummy siege in", fieldName)
    return "farm"
  end, nil, "gummybeacon")
end

return M
