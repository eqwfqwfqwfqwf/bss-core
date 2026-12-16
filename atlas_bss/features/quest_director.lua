-- ============================================================================
-- Atlas BSS :: features/quest_director.lua
-- Multi-Quest Synergy Engine: scores all accessible fields across simultaneous
-- active bears, integrates field boosts/winds/planters/fruit drops, prevents
-- boostedfield hijacking, and drives dynamic autofarm/mob/goo overrides.
-- ============================================================================

return function(Atlas)
  Atlas.Features = Atlas.Features or {}
  Atlas.State = Atlas.State or {}

  local QD = {}
  Atlas.Features.QuestDirector = QD

  -- Static BSS field metadata (17 playable flower fields)
  local FIELD_META = {
    ["Dandelion Field"]   = { zone = 0,  baseYield = 1.0, colors = { White = 0.85, Blue = 0.08, Red = 0.07 }, fruit = nil,            mobs = {} },
    ["Sunflower Field"]   = { zone = 0,  baseYield = 1.1, colors = { White = 0.60, Red = 0.20, Blue = 0.20 }, fruit = "SunflowerSeed", mobs = {} },
    ["Mushroom Field"]    = { zone = 0,  baseYield = 1.1, colors = { Red = 0.70, White = 0.30 },              fruit = "Strawberry",    mobs = { Ladybug = true } },
    ["Blue Flower Field"] = { zone = 0,  baseYield = 1.1, colors = { Blue = 0.75, White = 0.25 },             fruit = "Blueberry",     mobs = { ["Rhino Beetle"] = true } },
    ["Clover Field"]      = { zone = 0,  baseYield = 1.25,colors = { White = 0.34, Red = 0.33, Blue = 0.33 }, fruit = nil,             mobs = { Ladybug = true, ["Rhino Beetle"] = true } },
    ["Spider Field"]      = { zone = 5,  baseYield = 1.65,colors = { White = 1.00 },                          fruit = nil,             mobs = { Spider = true } },
    ["Strawberry Field"]  = { zone = 5,  baseYield = 1.65,colors = { Red = 0.80, White = 0.20 },              fruit = "Strawberry",    mobs = { Ladybug = true } },
    ["Bamboo Field"]      = { zone = 5,  baseYield = 1.65,colors = { Blue = 0.80, White = 0.20 },             fruit = "Blueberry",     mobs = { ["Rhino Beetle"] = true } },
    ["Pineapple Patch"]   = { zone = 10, baseYield = 2.05,colors = { White = 0.75, Blue = 0.13, Red = 0.12 }, fruit = "Pineapple",     mobs = { Mantis = true, ["Rhino Beetle"] = true } },
    ["Stump Field"]       = { zone = 10, baseYield = 2.50,colors = { Blue = 0.75, White = 0.15, Red = 0.10 }, fruit = "Blueberry",     mobs = { ["Stump Snail"] = true } },
    ["Cactus Field"]      = { zone = 15, baseYield = 2.25,colors = { Red = 0.45, Blue = 0.45, White = 0.10 }, fruit = "SunflowerSeed", mobs = { Werewolf = true } },
    ["Pumpkin Patch"]     = { zone = 15, baseYield = 2.35,colors = { White = 0.70, Red = 0.15, Blue = 0.15 }, fruit = "SunflowerSeed", mobs = { Werewolf = true } },
    ["Pine Tree Forest"]  = { zone = 15, baseYield = 2.85,colors = { Blue = 0.90, White = 0.10 },             fruit = "Blueberry",     mobs = { Mantis = true, Werewolf = true } },
    ["Rose Field"]        = { zone = 15, baseYield = 2.60,colors = { Red = 0.85, White = 0.15 },              fruit = "Strawberry",    mobs = { Scorpion = true } },
    ["Mountain Top Field"]= { zone = 25, baseYield = 2.85,colors = { Red = 0.50, Blue = 0.50 },               fruit = nil,             mobs = { ["Mondo Chick"] = true } },
    ["Coconut Field"]     = { zone = 35, baseYield = 3.25,colors = { White = 0.70, Red = 0.15, Blue = 0.15 }, fruit = "Coconut",       mobs = { ["Coconut Crab"] = true } },
    ["Pepper Patch"]      = { zone = 35, baseYield = 3.40,colors = { Red = 0.90, White = 0.10 },              fruit = "Strawberry",    mobs = {} },
  }
  QD.FieldMeta = FIELD_META

  local MOB_CONFIG_MAP = {
    ["Ladybug"] = "ladybug",
    ["Rhino Beetle"] = "beetle",
    ["Spider"] = "spider",
    ["Mantis"] = "mantis",
    ["Scorpion"] = "scorpion",
    ["Werewolf"] = "werewolf",
    ["King Beetle"] = "kingbeetle",
    ["Tunnel Bear"] = "tunnelbear",
    ["Vicious Bee"] = "vicious",
    ["Gifted Vicious Bee"] = "vicious",
    ["Ant"] = "ant",
    ["Fire Ant"] = "ant",
    ["Army Ant"] = "ant",
    ["Flying Ant"] = "ant",
    ["Giant Ant"] = "ant",
  }

  local state = {
    lastField = nil,
    lastSwitchAt = 0,
    snapshot = nil,
  }

  function QD.Reset()
    state.lastField = nil
    state.lastSwitchAt = 0
    state.snapshot = nil
    Atlas.State.QuestDirector = nil
  end

  function QD.GetSnapshot()
    return state.snapshot or Atlas.State.QuestDirector
  end

  local function resolveBearWeight(weights, npc)
    if type(weights) ~= "table" or type(npc) ~= "string" then
      return 1.0
    end
    local w = weights[npc]
    if w ~= nil then
      return w
    end
    if string.find(npc, "Bee Bear", 1, true) then
      return weights["Bee Bear"] or 1.0
    end
    if string.find(npc, "Gummy Bear", 1, true) then
      return weights["Gummy Bear"] or 1.0
    end
    return 1.0
  end

  function QD.GetBearWeights(stage, color, opts)
    local isRed = (color == "Red")
    local st = tonumber(stage) or 1
    local doBeesmas = false
    local translators = 0
    if type(opts) == "table" then
      if opts.do_beesmas ~= nil then
        doBeesmas = (opts.do_beesmas == true)
      elseif type(opts.progCfg) == "table" then
        doBeesmas = (opts.progCfg.do_beesmas == true)
      end
      translators = tonumber(opts.translators) or 0
    end
    return {
      ["Spirit Bear"] = (st >= 5) and 3.0 or 2.6,
      ["Science Bear"] = (translators < 3) and 2.5 or 1.4,
      ["Mother Bear"] = 2.4,
      ["Black Bear"] = 2.1,
      ["Panda Bear"] = 1.8,
      ["Onett"] = 1.75,
      ["Dapper Bear"] = 1.65,
      ["Bucko Bee"] = isRed and 0.95 or 1.55,
      ["Riley Bee"] = isRed and 1.55 or 0.95,
      ["Polar Bear"] = 1.25,
      ["Brown Bear"] = 1.0,
      ["Honey Bee"] = 0.9,
      ["Bee Bear"] = doBeesmas and 2.2 or 0.5,
      ["Gummy Bear"] = 1.4,
      ["Stick Bug"] = 1.3,
    }
  end

  local function safeGetBuffStacks(buffName)
    if not (Atlas.GameModules and Atlas.GameModules.BuffTile and type(Atlas.GameModules.BuffTile.GetBuffInfo) == "function") then
      return 0
    end
    local ok, _, stacks = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, buffName)
    if ok and type(stacks) == "number" and stacks > 0 then
      return stacks
    end
    return 0
  end

  local function getActivePlanterFields(stats)
    local out = {}
    if Atlas.Features and type(Atlas.Features.GetActivePlanters) == "function"
      and Atlas.Movement and type(Atlas.Movement.RawHelper) == "function" then
      local okP, activeP = pcall(Atlas.Features.GetActivePlanters)
      if okP and type(activeP) == "table" then
        for _, p in pairs(activeP) do
          if type(p) == "table" and p.IsMine and p.Pos and p.Active ~= false and not p.Collected then
            local okF, z = pcall(Atlas.Movement.RawHelper, p.Pos)
            if okF and type(z) == "string" and FIELD_META[z] then
              out[z] = true
            end
          end
        end
      end
    end
    if type(stats) ~= "table" then
      return out
    end
    local planters = stats.Planters or (type(stats.Data) == "table" and stats.Data.Planters)
    if type(planters) == "table" then
      for _, p in pairs(planters) do
        if type(p) == "table" then
          local z = p.Zone or p.Field
          if type(z) == "string" and FIELD_META[z] then
            out[z] = true
          end
        end
      end
    end
    return out
  end

  local function normalizeColor(c)
    if type(c) ~= "string" then
      return nil
    end
    local lc = string.lower(c)
    if lc == "blue" then return "Blue" end
    if lc == "red" then return "Red" end
    if lc == "white" then return "White" end
    return nil
  end

  -- Scan ALL active quests simultaneously from stats.Quests.Active (or fallback Atlas.State.Quests.list)
  function QD.Scan(stats, opts)
    local tasks = {}
    local activeBears = {}
    local needs = {
      needHoneyTokens = false,
      needGoo = false,
      needBubbles = false,
      needFlames = false,
      needMarks = false,
      needSparkles = false,
      needLeaves = false,
      needWindy = false,
      needShareBeans = false,
      needSprout = false,
      needMondo = false,
      needMM = false,
      needAnt = false,
      needPuffshrooms = false,
      needMobs = {},
      needMotherLevel = nil,
      motherLevelReqs = {},
      needRageTokens = false,
      activeBearCount = 0,
      activeBears = activeBears,
    }

    -- Cache hive bee entries once per Scan to avoid O(tasks * cells) rescanning
    local hiveBees = nil
    local function countHiveBeesAtLevel(reqLvl, reqType)
      if hiveBees == nil then
        hiveBees = {}
        local hc = type(stats) == "table" and stats.Honeycomb
        if type(hc) == "table" then
          for _, col in pairs(hc) do
            if type(col) == "table" then
              for _, cell in pairs(col) do
                if type(cell) == "table" and type(cell.Type) == "string" then
                  table.insert(hiveBees, { type = cell.Type, lvl = tonumber(cell.Lvl) or 1 })
                end
              end
            end
          end
        end
      end
      local n = 0
      for _, b in ipairs(hiveBees) do
        if b.lvl >= reqLvl and (reqType == nil or b.type == reqType) then
          n = n + 1
        end
      end
      return n
    end

    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local active = type(stats) == "table" and type(stats.Quests) == "table" and stats.Quests.Active
    local allowXmas = not (type(opts) == "table" and opts.do_beesmas == false)
    local checkAqCfg = (type(opts) == "table" and type(opts.checkAutoQuestCfg) == "table") and opts.checkAutoQuestCfg or nil
    local allowedNpcs = (type(opts) == "table" and type(opts.allowedNpcs) == "table") and opts.allowedNpcs or nil

    if type(active) == "table" and type(qTypes) == "table" then
      local qMod = Atlas.Modules and Atlas.Modules.Quests
      local hasQProg = type(qMod) == "table" and type(qMod.Progress) == "function"
      local checkNpcFn = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.CheckNpc
      for _, qEntry in ipairs(active) do
        local qName = type(qEntry) == "table" and qEntry.Name
        local qDef = qName and qTypes[qName]
        local npcOk = true
        if type(qDef) == "table" and type(qDef.NPC) == "string" then
          if allowedNpcs then
            npcOk = allowedNpcs[qDef.NPC] == true
              or (string.find(qDef.NPC, "Bee Bear", 1, true) and allowedNpcs["Bee Bear"] == true)
              or (string.find(qDef.NPC, "Gummy Bear", 1, true) and allowedNpcs["Gummy Bear"] == true)
          elseif checkAqCfg and type(checkNpcFn) == "function" then
            npcOk = checkNpcFn(qDef.NPC, checkAqCfg, qDef) and true or false
          end
        end
        if type(qDef) == "table" and type(qDef.Tasks) == "table" and not qDef.Hidden and npcOk and (allowXmas or qDef.Theme ~= "Xmas") then
          local npc = qDef.NPC or "Unknown"
          local tProg = type(qEntry.Tasks) == "table" and qEntry.Tasks or {}
          local liveProg = nil
          if hasQProg then
            local okLP, resLP = pcall(Atlas.ClientStatCache, qMod.Progress, nil, qDef.Name or qName, stats)
            if okLP and type(resLP) == "table" then
              liveProg = resLP
            end
          end
          local hasIncomplete = false
          for i, tDef in ipairs(qDef.Tasks) do
            if type(tDef) == "table" then
              local rawNeeded = tDef.Amount
              if type(rawNeeded) == "function" then
                local okA, resA = pcall(Atlas.ClientStatCache, rawNeeded, stats)
                rawNeeded = okA and resA or nil
              end
              local needed = tonumber(rawNeeded) or tonumber(tDef.Count) or 1
              local prog = 0
              local pctOverride = nil
              local lpEntry = type(liveProg) == "table" and liveProg[i]
              if type(lpEntry) == "table" and type(lpEntry[1]) == "number" then
                pctOverride = math.clamp(lpEntry[1], 0, 1)
                if type(lpEntry[3]) == "number" and lpEntry[3] > 0 then
                  needed = lpEntry[3]
                end
                if type(lpEntry[2]) == "number" then
                  prog = lpEntry[2]
                else
                  prog = pctOverride * needed
                end
              else
                local rawP = tProg[i]
                if type(rawP) == "number" then
                  prog = rawP
                elseif type(rawP) == "table" then
                  prog = tonumber(rawP[1] or rawP.Amount or rawP.Progress) or 0
                end
              end
              local tType = tostring(tDef.Type or "")
              local rawDesc = tDef.Description or tDef.Desc
              if type(rawDesc) == "function" then
                local okD, resD = pcall(Atlas.ClientStatCache, rawDesc, stats)
                rawDesc = okD and resD or ""
              end
              local desc = tostring(rawDesc or "")
              local isBeeLvl = (tType == "Have Bees" and tonumber(tDef.Level) ~= nil)
                or tType == "Bees To Level"
                or tType == "Raise Bees"
              local reqBeeType = type(tDef.BeeType) == "string" and tDef.BeeType or nil
              if isBeeLvl then
                local reqLvl = tonumber(tDef.Level) or tonumber(string.match(desc, "Level (%d+)")) or 0
                if reqLvl > 0 then
                  local liveHave = countHiveBeesAtLevel(reqLvl, reqBeeType)
                  if liveHave > prog then
                    prog = liveHave
                  end
                end
              end
              local taskDone = (pctOverride ~= nil) and (pctOverride >= 1) or (prog >= needed)
              if not taskDone then
                hasIncomplete = true
                local rem = math.max(0, needed - prog)
                local pct = pctOverride or ((needed > 0) and math.clamp(prog / needed, 0, 1) or 0)
                local rawZone = (type(tDef.Zone) == "string" and tDef.Zone ~= "") and tDef.Zone or nil
                local zone = (rawZone and FIELD_META[rawZone]) and rawZone or nil
                local color = normalizeColor(tDef.Color)
                local monster = type(tDef.MonsterType) == "string" and tDef.MonsterType or nil
                local monsters = nil
                if type(tDef.MonsterTypes) == "table" then
                  for _, mName in ipairs(tDef.MonsterTypes) do
                    if type(mName) == "string" then
                      monsters = monsters or {}
                      table.insert(monsters, mName)
                      if not monster then
                        monster = mName
                      end
                    end
                  end
                end
                local tagStr = type(tDef.Tag) == "string" and tDef.Tag
                  or (type(tDef.Source) == "string" and tDef.Source or nil)
                local tokenType = type(tDef.TokenType) == "string" and tDef.TokenType
                  or (type(tDef.AbilityType) == "string" and tDef.AbilityType or tagStr)
                local tagLow = string.lower(tostring(tagStr or tokenType or ""))
                local descLow = string.lower(tostring(desc or ""))
                local isGoo = (tType == "Collect Goo")
                local isPollen = (tType == "Collect Pollen")
                local isHoneyTok = (tType == "Collect Tokens" and (tokenType == "Honey" or string.find(descLow, "honey token", 1, true) ~= nil))
                local isSparkle = (tType == "Collect Tokens" and (tagLow == "sparkles" or tagLow == "sparkle" or string.find(descLow, "sparkle", 1, true) ~= nil))
                local isLeaf = (tType == "Collect Tokens" and not isSparkle and (tagLow == "leaves" or tagLow == "leaf" or string.find(descLow, "from leaves", 1, true) ~= nil or string.find(descLow, "leaf", 1, true) ~= nil))
                local isMob = (tType == "Defeat Monsters")
                local isBubble = (tType == "Pop Bubbles" or string.find(desc, "Bubble", 1, true) ~= nil)
                local isFlame = (tType == "Spawn Flames" or tType == "Collect Flames" or string.find(desc, "Flame", 1, true) ~= nil)
                local isMark = (tagStr == "Mark" or string.find(desc, "Mark", 1, true) ~= nil)
                local isRage = (tagStr == "Rage" or tokenType == "Rage" or string.find(desc, "Rage Token", 1, true) ~= nil)
                local isDuped = (tType == "Collect Tokens" and (tagStr == "Duped Ability" or string.find(descLow, "duped", 1, true) ~= nil))
                local isBloom = (tType == "Have Total" and type(tDef.Tag) == "table" and tDef.Tag[1] == "Petals")
                local isShareBeans = (tType == "Share Jelly Beans")
                local isPuff = (tType == "Defeat Puffshrooms") or (tType == "Collect Tokens" and string.find(tagLow, "puffshroom", 1, true) ~= nil)
                local isMM = (tType == "Match Pairs") or (tType == "Collect Tokens" and string.find(tagLow, "memory match", 1, true) ~= nil)
                local isSprout = (tType == "Collect Tokens" and (string.find(tagLow, "sprout", 1, true) ~= nil or string.find(descLow, "from sprout", 1, true) ~= nil))
                local isWindy = (isMob and (monster == "Windy Bee" or monster == "Wild Windy Bee"))
                  or (tType == "Collect Tokens" and (string.find(tagLow, "windy", 1, true) ~= nil or string.find(descLow, "windy bee", 1, true) ~= nil))
                local isMondo = (isMob and monster == "Mondo Chick")
                  or (tType == "Collect Tokens" and (string.find(tagLow, "mondo", 1, true) ~= nil or string.find(descLow, "mondo chick", 1, true) ~= nil))
                local isAnt = (rawZone == "Ant Field")
                if not isAnt and isMob then
                  if monster and string.find(monster, "Ant", 1, true) then
                    isAnt = true
                  elseif monsters then
                    for _, mn in ipairs(monsters) do
                      if string.find(mn, "Ant", 1, true) then isAnt = true break end
                    end
                  end
                end
                local fruitType = nil
                if tType == "Collect Tokens" then
                  if tagLow == "sunflowerseed" or string.find(descLow, "sunflower seed", 1, true) then
                    fruitType = "SunflowerSeed"
                  elseif tagLow == "blueberry" or string.find(descLow, "blueberr", 1, true) then
                    fruitType = "Blueberry"
                  elseif tagLow == "strawberry" or string.find(descLow, "strawberr", 1, true) then
                    fruitType = "Strawberry"
                  elseif tagLow == "pineapple" or string.find(descLow, "pineapple", 1, true) then
                    fruitType = "Pineapple"
                  elseif tagLow == "coconut" or string.find(descLow, "coconut", 1, true) then
                    fruitType = "Coconut"
                  end
                end
                local isAbility = (tType == "Collect Tokens") and (not isHoneyTok and not isSparkle and not isLeaf and not isDuped and not fruitType)
                  and (string.find(descLow, "inspire", 1, true) ~= nil
                    or string.find(descLow, "boost", 1, true) ~= nil
                    or string.find(descLow, "bomb", 1, true) ~= nil
                    or string.find(descLow, "focus", 1, true) ~= nil
                    or string.find(descLow, "haste", 1, true) ~= nil
                    or string.find(descLow, "token link", 1, true) ~= nil
                    or string.find(descLow, "melody", 1, true) ~= nil
                    or string.find(descLow, "ability", 1, true) ~= nil)
                if isDuped and not zone and Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.corruptedfield then
                  local cf = Atlas.State.Trackers.corruptedfield
                  if FIELD_META[cf] then zone = cf end
                end
                if isBloom and not zone and type(tDef.Tag) == "table" then
                  local bt3, bt4 = tDef.Tag[3], tDef.Tag[4]
                  if (bt3 == "In" or bt3 == "InByColor") and type(bt4) == "string" and FIELD_META[bt4] then
                    zone = bt4
                  elseif type(bt3) == "string" and not color then
                    color = normalizeColor(bt3)
                  end
                end

                if isGoo then needs.needGoo = true end
                if isHoneyTok then needs.needHoneyTokens = true end
                if isSparkle then needs.needSparkles = true end
                if isLeaf or fruitType ~= nil then needs.needLeaves = true end
                if isBubble then needs.needBubbles = true end
                if isFlame then needs.needFlames = true end
                if isMark then needs.needMarks = true end
                if isRage then needs.needRageTokens = true end
                if isWindy then needs.needWindy = true end
                if isShareBeans then needs.needShareBeans = true end
                if isSprout then needs.needSprout = true end
                if isMondo then needs.needMondo = true end
                if isMM then needs.needMM = true end
                if isAnt then needs.needAnt = true end
                if isPuff then needs.needPuffshrooms = true end
                if isMob then
                  if monsters then
                    for _, mName in ipairs(monsters) do
                      local cfgKey = MOB_CONFIG_MAP[mName]
                      if cfgKey then
                        needs.needMobs[cfgKey] = true
                      end
                    end
                  elseif monster then
                    local cfgKey = MOB_CONFIG_MAP[monster]
                    if cfgKey then
                      needs.needMobs[cfgKey] = true
                    end
                  end
                end
                if isBeeLvl then
                  local reqLvl = tonumber(tDef.Level) or tonumber(string.match(desc, "Level (%d+)")) or 0
                  local reqCnt = needed
                  if reqLvl > 0 and prog < reqCnt then
                    table.insert(needs.motherLevelReqs, {
                      level = reqLvl,
                      count = reqCnt,
                      have = prog,
                      missing = math.max(1, reqCnt - prog),
                      npc = npc,
                      quest = qName,
                    })
                  end
                end

                table.insert(tasks, {
                  npc = npc,
                  title = qName,
                  type = tType,
                  field = zone,
                  rawZone = rawZone,
                  color = color,
                  monster = monster,
                  monsters = monsters,
                  token = tokenType,
                  needed = needed,
                  progress = prog,
                  remaining = rem,
                  pct = pct,
                  isGoo = isGoo,
                  isPollen = isPollen,
                  isMob = isMob,
                  isHoneyToken = isHoneyTok,
                  isSparkle = isSparkle,
                  isLeaf = isLeaf,
                  isBubble = isBubble,
                  isFlame = isFlame,
                  isMark = isMark,
                  isDuped = isDuped,
                  isBloom = isBloom,
                  fruit = fruitType,
                  isAbility = isAbility,
                })
              end
            end
          end
          if hasIncomplete and not activeBears[npc] then
            activeBears[npc] = true
            needs.activeBearCount = needs.activeBearCount + 1
          end
        end
      end
    elseif type(Atlas.State.Quests) == "table" and type(Atlas.State.Quests.list) == "table" then
      -- Fallback when QuestTypes is unavailable in lightweight harnesses
      for _, it in ipairs(Atlas.State.Quests.list) do
        if type(it) == "table" then
          local npc = it.NPC or "Unknown"
          local needed = tonumber(it.Amount) or 1
          local prog = tonumber(it.Progress) or 0
          local rem = math.max(1, needed - prog)
          local pct = (needed > 0) and math.clamp(prog / needed, 0, 1) or 0
          local isGoo = (it.Type == "Goo")
          if isGoo then needs.needGoo = true end
          if not activeBears[npc] then
            activeBears[npc] = true
            needs.activeBearCount = needs.activeBearCount + 1
          end
          table.insert(tasks, {
            npc = npc,
            title = it.Title or "",
            type = it.Type or "Farm",
            field = (type(it.Field) == "string" and FIELD_META[it.Field]) and it.Field or nil,
            color = normalizeColor(it.Color),
            needed = needed,
            progress = prog,
            remaining = rem,
            pct = pct,
            isGoo = isGoo,
            isPollen = (it.Type == "Farm"),
            isMob = false,
          })
        end
      end
    end

    if #needs.motherLevelReqs > 0 then
      table.sort(needs.motherLevelReqs, function(a, b)
        if a.level ~= b.level then
          return a.level < b.level
        end
        return (a.missing or 1) < (b.missing or 1)
      end)
      needs.needMotherLevel = needs.motherLevelReqs[1]
    end

    return {
      tasks = tasks,
      needs = needs,
    }
  end

  -- Check if a single task is advanced by farming fieldName
  -- Returns (matchWeight, isFieldSpecific)
  local function taskMatchWeight(task, fieldName, meta)
    if task.field then
      if task.field == fieldName then
        return 1.0, true
      end
      return 0, false
    end
    if task.rawZone then
      return 0, false
    end
    if task.isMob then
      if meta.mobs then
        if task.monsters then
          for _, mName in ipairs(task.monsters) do
            if meta.mobs[mName] then
              return 0.75, true
            end
          end
        elseif task.monster and meta.mobs[task.monster] then
          return 0.75, true
        end
      end
      return 0, false
    end
    if task.isDuped then
      if task.field and task.field == fieldName then
        return 1.0, true
      end
      return 0, false
    end
    if task.isBloom then
      if task.field and task.field == fieldName then
        return 0.95, true
      end
    end
    if task.fruit then
      if meta.fruit and meta.fruit == task.fruit then
        return 0.90, true
      end
      return 0, false
    end
    if task.color then
      local cShare = meta.colors and meta.colors[task.color] or 0
      if cShare >= 0.45 then
        return cShare, true
      elseif cShare >= 0.20 then
        return cShare * 0.60, false
      end
      return 0, false
    end
    if task.isPollen or task.isGoo then
      return 0.60 * math.clamp((meta.baseYield or 1.0) / 2.2, 0.45, 1.35), false
    end
    if task.isSparkle or task.isLeaf then
      local leavesTrk = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.leaves
      if type(leavesTrk) == "table" then
        local wantKind = task.isSparkle and "Sparkles" or "LeafBurst"
        local ttl = task.isSparkle and 60 or 15
        local nowClk = os.clock()
        local isRecent = Atlas.Movement and Atlas.Movement.IsRecentlyReached
        for lk, lv in pairs(leavesTrk) do
          if lk and lk.Parent and type(lv) == "table"
            and ((not lv.Particle) or (lv.Particle.Parent and lv.Particle.Enabled ~= false))
            and ((not lv.AddedAt) or ((nowClk - lv.AddedAt) <= ttl))
            and not (isRecent and isRecent(leavesTrk, lk))
            and (lv.Kind == wantKind or lv.Kind == nil) then
            local lf = lv.Field or (lk.Position and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(lk.Position))
            if lf == fieldName then
              return 0.95, true
            end
          end
        end
      end
      return 0.35, false
    end
    if task.isHoneyToken or task.isBubble or task.isFlame or task.isMark or task.isAbility then
      return 0.35, false
    end
    return 0, false
  end

  -- Score all accessible fields across ALL active quests simultaneously
  function QD.ScoreFields(scan, ctxInfo)
    ctxInfo = ctxInfo or {}
    if type(scan) == "table" and scan.tasks == nil and scan.Quests ~= nil then
      ctxInfo.stats = ctxInfo.stats or scan
      scan = QD.Scan(scan)
    end
    scan = type(scan) == "table" and scan or { tasks = {}, needs = {} }
    local beeCount = tonumber(ctxInfo.beeCount) or (Atlas.Player and Atlas.Player.BeeCount) or 0
    local color = ctxInfo.color or "Blue"
    local stage = tonumber(ctxInfo.stage) or 1
    local mode = ctxInfo.mode or "QUEST_SYNERGY"
    local now = tonumber(ctxInfo.now) or os.clock()
    local wantedFruits = type(ctxInfo.wantedFruits) == "table" and ctxInfo.wantedFruits or {}
    local planterFields = type(ctxInfo.planterFields) == "table" and ctxInfo.planterFields or getActivePlanterFields(ctxInfo.stats)
    local activeBoosts = type(ctxInfo.activeBoosts) == "table" and ctxInfo.activeBoosts or nil
    local activeWinds = type(ctxInfo.activeWinds) == "table" and ctxInfo.activeWinds or nil
    local snailAlive = ctxInfo.snailAlive
    if snailAlive == nil and Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" then
      snailAlive = Atlas.Features.IsMonsterReady("StumpSnail") == true
    end
    local crabAlive = ctxInfo.crabAlive
    if crabAlive == nil and Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" then
      crabAlive = Atlas.Features.IsMonsterReady("CoconutCrab") == true
    end
    local mondoAlive = ctxInfo.mondoAlive
    if mondoAlive == nil then
      local mObj = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo
      mondoAlive = (mObj ~= nil and (mObj == true or mObj.Parent ~= nil))
    end
    local farmSnail = (ctxInfo.farmSnail ~= nil) and (ctxInfo.farmSnail == true)
      or (type(ctxInfo.progCfg) == "table" and ctxInfo.progCfg.farm_snail == true)
    local weights = QD.GetBearWeights(stage, color, ctxInfo)

    local scores = {}
    local bestField, bestScore, bestInfo = nil, -1, nil

    for fieldName, meta in pairs(FIELD_META) do
      local accessible = (meta.zone <= beeCount)
      if accessible and fieldName == "Stump Field" and snailAlive then
        accessible = false
      end
      if accessible and fieldName == "Coconut Field" and crabAlive then
        accessible = false
      end
      if accessible and fieldName == "Mountain Top Field" and mondoAlive then
        accessible = false
      end

      if accessible then
        local rawSum = 0
        local bearsMap = {}
        local specBearsMap = {}
        local bearList = {}
        local specBearCount = 0
        local taskCount = 0
        local topTaskPct = 0

        for _, t in ipairs(scan.tasks or {}) do
          local matchW, isSpec = taskMatchWeight(t, fieldName, meta)
          if matchW > 0 then
            local tNpc = type(t.npc) == "string" and t.npc or "Unknown"
            local tPct = tonumber(t.pct) or 0
            local tRem = tonumber(t.remaining) or 0
            local bW = resolveBearWeight(weights, tNpc)
            local urgency = 1.0
            if tPct >= 0.80 then
              urgency = 1.60
            elseif tPct >= 0.50 then
              urgency = 1.25
            end
            -- Unit-aware quick-finish nudge (percentage-based + unit-scaled remaining instead of raw <= 25000)
            local quickBonus = 1.0
            if tPct >= 0.70 then
              quickBonus = 1.15
            elseif (t.isPollen or t.isGoo) and tRem > 0 and tRem <= 50000 then
              quickBonus = 1.12
            elseif (not t.isPollen and not t.isGoo) and tRem > 0 and tRem <= 15 then
              quickBonus = 1.15
            end
            rawSum = rawSum + (bW * urgency * quickBonus * matchW)
            taskCount = taskCount + 1
            if tPct > topTaskPct then
              topTaskPct = tPct
            end
            if not bearsMap[tNpc] then
              bearsMap[tNpc] = true
              table.insert(bearList, tNpc)
            end
            if isSpec and not specBearsMap[tNpc] then
              specBearsMap[tNpc] = true
              specBearCount = specBearCount + 1
            end
          end
        end

        local nBears = #bearList
        local boostStacks = 0
        local windStacks = 0
        local buffCache = Atlas.State and Atlas.State._qdBuffCache
        if ctxInfo.now == nil and Atlas.State then
          local clkNow = os.clock()
          if type(buffCache) ~= "table" or (clkNow - (buffCache.ts or 0)) >= 5 then
            buffCache = { ts = clkNow, vals = {} }
            Atlas.State._qdBuffCache = buffCache
          end
        else
          buffCache = nil
        end
        local function getCachedBuffStacks(bName)
          if buffCache then
            local cached = buffCache.vals[bName]
            if cached ~= nil then
              return cached
            end
            local v = safeGetBuffStacks(bName)
            buffCache.vals[bName] = v
            return v
          end
          return safeGetBuffStacks(bName)
        end
        if activeBoosts then
          boostStacks = tonumber(activeBoosts[fieldName]) or 0
        elseif nBears > 0 then
          boostStacks = getCachedBuffStacks(fieldName .. " Boost")
        end
        if activeWinds then
          windStacks = tonumber(activeWinds[fieldName]) or 0
        elseif nBears > 0 then
          windStacks = getCachedBuffStacks(fieldName .. " Winds")
        end

        local synergyMult = 1.0 + 0.35 * math.max(0, nBears - 1)
        local boostMult = 1.0 + 0.30 * boostStacks + 0.15 * windStacks
        local planterMult = planterFields[fieldName] and 1.20 or 1.0
        local fruitMult = (mode == "MAT_HARVEST" and meta.fruit and wantedFruits[meta.fruit]) and 1.25 or 1.0
        local yieldMult = 1.0
        if mode == "HONEY_SPRINT" or mode == "ZONE_RUSH" then
          yieldMult = 0.65 + 0.25 * (meta.baseYield or 1.0)
          local ownShare = meta.colors and meta.colors[color] or 0
          if ownShare >= 0.70 then
            yieldMult = yieldMult * 1.15
          end
        else
          yieldMult = 0.85 + 0.08 * (meta.baseYield or 1.0)
        end

        local finalScore = rawSum * synergyMult * boostMult * planterMult * fruitMult * yieldMult
        table.sort(bearList)

        local info = {
          field = fieldName,
          score = finalScore,
          rawSum = rawSum,
          bears = bearList,
          bearCount = nBears,
          specificBearCount = specBearCount,
          taskCount = taskCount,
          topTaskPct = topTaskPct,
          boostStacks = boostStacks,
          windStacks = windStacks,
          hasPlanter = planterFields[fieldName] == true,
          fruitBonus = fruitMult > 1.0,
        }
        scores[fieldName] = info

        if nBears > 0 and (finalScore > bestScore or (finalScore == bestScore and (bestField == nil or fieldName < bestField))) then
          bestScore = finalScore
          bestField = fieldName
          bestInfo = info
        end
      end
    end

    -- On-Field Commitment Lock: while actively farming a field with unfinished quest tasks (< minDwell), NEVER bounce away!
    local fs = Atlas.State and Atlas.State.FieldSession
    local fsOnField, fsField, fsDwell, fsMinDwell = false, nil, 0, 45
    if Atlas.Features and type(Atlas.Features.GetFieldDwellInfo) == "function" then
      local okD, onF, dSec, _, mDw, curF = pcall(Atlas.Features.GetFieldDwellInfo, now)
      if okD and onF and curF then
        fsOnField = true
        fsField = curF
        fsDwell = dSec or 0
        fsMinDwell = mDw or 45
      end
    elseif fs and fs.onField and fs.field then
      fsOnField = true
      fsField = fs.field
      fsDwell = math.max(0, now - (fs.enteredAt or now))
    end

    if bestField and fsOnField and fsField and fsField ~= bestField and fsDwell < fsMinDwell then
      local curInfo = scores[fsField]
      local curHasSpec = curInfo and (curInfo.specificBearCount or 0) > 0
      local bestHasSpec = bestInfo and (bestInfo.specificBearCount or 0) > 0
      if curInfo and curInfo.bearCount > 0 and (curHasSpec or not bestHasSpec) then
        bestField = fsField
        bestScore = curInfo.score
        bestInfo = curInfo
      end
    end

    -- Hysteresis (1.18x / 120s anchored to actual field entry) to prevent field thrashing
    if bestField and state.lastField and state.lastField ~= bestField then
      local prevInfo = scores[state.lastField]
      local prevHasSpec = prevInfo and (prevInfo.specificBearCount or 0) > 0
      local bestHasSpec = bestInfo and (bestInfo.specificBearCount or 0) > 0
      local anchorAt = state.lastSwitchAt or 0
      if fsOnField and fsField == state.lastField and fs and (fs.enteredAt or 0) > anchorAt then
        anchorAt = fs.enteredAt
      end
      if prevInfo and prevInfo.bearCount > 0 and (prevHasSpec or not bestHasSpec) and (now - anchorAt) < 120 then
        if bestScore < prevInfo.score * 1.18 then
          bestField = state.lastField
          bestScore = prevInfo.score
          bestInfo = prevInfo
        end
      end
    end

    if bestField and bestField ~= state.lastField then
      state.lastField = bestField
      state.lastSwitchAt = now
    elseif not bestField then
      state.lastField = nil
    end

    local reason = "No active quest fields"
    if bestInfo then
      local parts = {}
      if bestInfo.bearCount >= 2 then
        table.insert(parts, tostring(bestInfo.bearCount) .. " bears stacked (" .. table.concat(bestInfo.bears, ", ") .. ")")
      elseif bestInfo.bearCount == 1 then
        table.insert(parts, bestInfo.bears[1])
      end
      if bestInfo.topTaskPct >= 0.80 then
        table.insert(parts, "finishing " .. tostring(math.floor(bestInfo.topTaskPct * 100)) .. "%")
      end
      if bestInfo.boostStacks > 0 then
        table.insert(parts, "+" .. tostring(bestInfo.boostStacks * 100) .. "% boost")
      end
      if bestInfo.hasPlanter then
        table.insert(parts, "2x planter")
      end
      if bestInfo.fruitBonus then
        table.insert(parts, "mat fruit")
      end
      reason = table.concat(parts, " | ")
    end

    local snap = {
      bestField = bestField,
      bestScore = bestScore > 0 and bestScore or 0,
      stackedBears = bestInfo and bestInfo.bears or {},
      stackedCount = bestInfo and bestInfo.bearCount or 0,
      taskCount = bestInfo and bestInfo.taskCount or 0,
      reason = reason,
      needs = scan.needs,
      fieldScores = scores,
      mode = mode,
      updatedAt = now,
    }
    state.snapshot = snap
    if not ctxInfo.noPublish then
      Atlas.State.QuestDirector = snap
    end
    return snap
  end

  -- Determine best color fields for autoquest so Color-Pollen tasks land on the synergy field
  function QD.ResolveBestColorFields(snap, beeCount, color)
    local bc = tonumber(beeCount) or 0
    local crabAlive = (Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" and Atlas.Features.IsMonsterReady("CoconutCrab") == true) or false
    local blueDef = (bc >= 15 and "Pine Tree Forest") or (bc >= 5 and "Bamboo Field") or "Blue Flower Field"
    local redDef = (bc >= 35 and "Pepper Patch") or (bc >= 15 and "Rose Field") or (bc >= 5 and "Strawberry Field") or "Mushroom Field"
    local whiteDef = (bc >= 35 and not crabAlive and "Coconut Field") or (bc >= 15 and "Pumpkin Patch") or (bc >= 10 and "Pineapple Patch") or (bc >= 5 and "Spider Field") or "Dandelion Field"

    local bf = snap and snap.bestField
    local snailAlive = (Atlas.Features and type(Atlas.Features.IsMonsterReady) == "function" and Atlas.Features.IsMonsterReady("StumpSnail") == true) or false
    if bf == "Stump Field" and snailAlive then
      bf = nil
    end
    local meta = bf and FIELD_META[bf]
    if meta and meta.colors then
      if (meta.colors.Blue or 0) >= 0.45 and bf ~= "Stump Field" then blueDef = bf end
      if (meta.colors.Red or 0) >= 0.45 then redDef = bf end
      if (meta.colors.White or 0) >= 0.45 then whiteDef = bf end
    end
    return blueDef, redDef, whiteDef
  end

  -- H4 fix: decide whether autofarm's boostedfield (#31) should yield to quests (#37) / badges (#38)
  function QD.ShouldYieldBoostedField(fieldName, combo)
    local apOn = (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true)
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled == true)
    if not apOn and not aqOn then
      return false
    end
    local dir = Atlas.State.ProgDirector
    if apOn and type(dir) == "table" and dir.needGateBadges == true then
      return true
    end
    -- Protect newly entered quest/farm field from low-stack (<3x) random boost hijack
    if Atlas.Features and type(Atlas.Features.GetFieldDwellInfo) == "function" then
      local okD, onF, dSec, bagPct, mDw, curF = pcall(Atlas.Features.GetFieldDwellInfo)
      if okD and onF and curF and curF ~= fieldName and (dSec or 0) < (mDw or 45) and (bagPct or 0) < 85 and (tonumber(combo) or 0) < 3 then
        return true
      end
    end
    local snap = state.snapshot or Atlas.State.QuestDirector
    if not snap or (snap.stackedCount or 0) == 0 then
      return false
    end
    local mode = (apOn and type(dir) == "table" and dir.mode) or snap.mode or "QUEST_SYNERGY"
    -- In pure honey modes, farm strong boosts freely
    if apOn and (mode == "HONEY_SPRINT" or mode == "ZONE_RUSH" or mode == "HIVE_BUILD" or mode == "GOAL_FARM") then
      return false
    end
    -- If the boosted field is the winning quest field OR advances a specific field/color/mob quest, farm it!
    if fieldName == snap.bestField then
      return false
    end
    local fInfo = snap.fieldScores and snap.fieldScores[fieldName]
    if fInfo and (fInfo.specificBearCount or 0) > 0 then
      return false
    end
    -- Otherwise in QUEST_SYNERGY / MAT_HARVEST / standalone AutoQuest, do not let a random 1-2x boost on a non-quest field hijack quests
    if (tonumber(combo) or 0) < 3 then
      return true
    end
    return false
  end

  -- Decide whether secondary field modes (fieldwinds / guiding / sparkles) should yield during active quest dwell
  function QD.ShouldYieldFieldMode(modeName, fieldName, stack)
    local apOn = (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true)
    local aqOn = (Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled == true)
    if not apOn and not aqOn then
      return false
    end
    local snap = state.snapshot or Atlas.State.QuestDirector
    if not snap or (snap.stackedCount or 0) == 0 then
      return false
    end
    if modeName == "sparkles" and snap.needs and snap.needs.needSparkles == true then
      return false
    end
    if fieldName == snap.bestField then
      return false
    end
    local fInfo = snap.fieldScores and snap.fieldScores[fieldName]
    if fInfo and (fInfo.specificBearCount or 0) > 0 then
      return false
    end
    if Atlas.Features and type(Atlas.Features.GetFieldDwellInfo) == "function" then
      local okD, onF, dSec, bagPct, mDw, curF = pcall(Atlas.Features.GetFieldDwellInfo)
      if okD and onF and curF and curF ~= fieldName and (dSec or 0) < (mDw or 45) and (bagPct or 0) < 85 then
        local curInfo = snap.fieldScores and snap.fieldScores[curF]
        if curInfo and (curInfo.specificBearCount or 0) > 0 then
          if modeName == "fieldwinds" and (tonumber(stack) or 0) < 5 then
            return true
          elseif modeName == "guiding" then
            return true
          elseif modeName == "sparkles" and (tonumber(stack) or 1) <= 1 then
            return true
          end
        end
      end
    end
    return false
  end

  -- Order quests.lua's farmable task list so tasks aligned with QuestDirector.bestField run first
  function QD.OrderQuestList(list, cfg, opts)
    if type(list) ~= "table" or #list <= 1 then
      return
    end
    local snap = state.snapshot or Atlas.State.QuestDirector
    local bestField = snap and snap.bestField
    local bestMeta = bestField and FIELD_META[bestField]
    local dir = Atlas.State.ProgDirector
    local apOn = (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true)
    local weightCtx = {}
    if type(Atlas.Config and Atlas.Config.autoprog) == "table" then
      for k, v in pairs(Atlas.Config.autoprog) do weightCtx[k] = v end
    end
    if type(opts) == "table" then
      for k, v in pairs(opts) do weightCtx[k] = v end
    end
    local weights = QD.GetBearWeights(dir and dir.stage or 1, (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.hive_color) or "Blue", weightCtx)

    local maxBearPrio = 0
    local useManualBearPrio = (not apOn) and type(cfg) == "table" and cfg.bearpriority == true and type(cfg.bearpriority2) == "table"
    if useManualBearPrio then
      for _, bp in pairs(cfg.bearpriority2) do
        if type(bp) == "table" and bp[1] and type(bp[2]) == "number" and bp[2] > maxBearPrio then
          maxBearPrio = bp[2]
        end
      end
    end
    local function lookupManualBearWeight(npcName)
      if not useManualBearPrio or type(npcName) ~= "string" then return nil end
      local bpMap = cfg.bearpriority2
      local entry = bpMap[npcName]
        or (string.find(npcName, "Bee Bear", 1, true) and bpMap["Bee Bear"])
        or (string.find(npcName, "Gummy Bear", 1, true) and bpMap["Gummy Bear"])
        or nil
      if type(entry) == "table" and entry[1] and type(entry[2]) == "number" then
        return (maxBearPrio + 1 - entry[2]) * 100
      end
      return nil
    end

    local stickField, stickMeta = nil, nil
    if Atlas.Features and type(Atlas.Features.GetFieldDwellInfo) == "function" then
      local okD, onF, dSec, _, mDw, curF = pcall(Atlas.Features.GetFieldDwellInfo)
      if okD and onF and curF and (dSec or 0) < (mDw or 45) then
        stickField = curF
        stickMeta = FIELD_META[curF]
      end
    end

    local hasLiveSparkles = false
    do
      local leavesTrk = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.leaves
      if type(leavesTrk) == "table" then
        local nowClk = os.clock()
        local isRec = Atlas.Movement and Atlas.Movement.IsRecentlyReached
        for k, info in pairs(leavesTrk) do
          if k and k.Parent and type(info) == "table" and info.Kind == "Sparkles" then
            local pAlive = (not info.Particle) or (info.Particle.Parent and info.Particle.Enabled ~= false)
            local fresh = (not info.AddedAt) or ((nowClk - info.AddedAt) <= 60)
            if pAlive and fresh and not (isRec and isRec(leavesTrk, k)) then
              hasLiveSparkles = true
              break
            end
          end
        end
      end
    end

    local function taskScore(t)
      local manualW = lookupManualBearWeight(t.NPC)
      local s = manualW or (resolveBearWeight(weights, t.NPC) * 10)
      local tCol = normalizeColor(t.Color)
      local isAnyFlowerEvt = (not t.Field and not tCol and (t.NeedSparkles or t.NeedLeaves))
      local isGenericAnyToken = (t.Type == "Tokens" and not t.Field and not tCol and not t.NeedSparkles and not t.NeedLeaves)
      if t.Type == "Duped" then s = s + 320 end
      if t.Type == "Goo" then s = s + 6 end
      if t.NeedSparkles and hasLiveSparkles then s = s + 120 end
      if t.Type2 == "Field" and t.Field then s = s + 70 end
      if type(cfg) == "table" and cfg.xmasprio and t.Theme == "Xmas" then
        s = s + 10
      end
      if stickField and stickMeta then
        if t.Field == stickField then
          s = s + 150
        elseif not t.Field and tCol and (stickMeta.colors[tCol] or 0) >= 0.45 then
          s = s + 110
        elseif not t.Field and not tCol and (t.Type == "Farm" or t.Type == "Goo" or t.Type == "Tokens" or t.Type == "Bubbles" or t.Type == "Flames") then
          -- Never let an Any-field generic token or flower-event task hijack dwell from concrete field tasks
          s = s + (isGenericAnyToken and 15 or (isAnyFlowerEvt and 30 or 90))
        end
      end
      if bestField and bestMeta then
        if t.Field == bestField then
          s = s + 100
        elseif not t.Field and tCol and (bestMeta.colors[tCol] or 0) >= 0.45 then
          s = s + 80
        elseif not t.Field and not tCol and (t.Type == "Farm" or t.Type == "Goo" or t.Type == "Tokens" or t.Type == "Bubbles" or t.Type == "Flames") then
          s = s + (isGenericAnyToken and 10 or (isAnyFlowerEvt and 25 or 60))
        end
      end
      if t.Type2 == "Field" then s = s + 2 elseif t.Type2 == "Color" then s = s + 1 elseif t.Type == "Tokens" then s = s - 2 end
      return s
    end

    local scoreCache = {}
    local remCache = {}
    for _, t in ipairs(list) do
      scoreCache[t] = taskScore(t)
      local amt = tonumber(t.Amount) or 0
      local prog = tonumber(t.Progress) or 0
      remCache[t] = math.max(0, amt - prog)
    end

    table.sort(list, function(a, b)
      local sa, sb = scoreCache[a] or 0, scoreCache[b] or 0
      if sa ~= sb then
        return sa > sb
      end
      local ra, rb = remCache[a] or 0, remCache[b] or 0
      if ra ~= rb then
        return ra < rb
      end
      return tostring(a.Title or "") < tostring(b.Title or "")
    end)
  end

  return QD
end
