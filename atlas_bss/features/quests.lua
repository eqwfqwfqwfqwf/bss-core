-- ============================================================================
-- Atlas BSS :: features/quests.lua
-- NPC dialog engine, quest refresh/parser, auto claim quests, quest priority & active quest farming
-- ============================================================================

local M = {}

function M.initCore(Atlas)
  Atlas.State.Quests = {
    tasks = {},
    lastcheck = 0,
    priority = {},
    list = {},
    planters = {},
    puffshrooms = {},
    tools = {
      "Scooper",
      "Rake",
      "Clippers",
      "Magnet",
      "Vacuum",
      "Super-Scooper",
      "Pulsar",
      "Electro-Magnet",
      "Scissors",
      "Honey Dipper",
      "Bubble Wand",
      "Scythe",
      "Golden Rake",
      "Spark Staff",
      "Porcelain Dipper",
      "Petal Wand",
      "Tide Popper",
      "Dark Scythe",
      "Gummyballer",
    },
    petalfields = {
      White = { "Dandelion Field", "Spider Field", "Coconut Field" },
      Red = { "Pepper Patch", "Mushroom Field", "Strawberry Field", "Rose Field" },
      Blue = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field", "Stump Field" },
      Green = { "Cactus Field", "Clover Field" },
      Pink = { "Strawberry Field" },
      Black = { "Cactus Field" },
      Yellow = { "Sunflower Field", "Pineapple Patch" },
      Grey = { "Dandelion Field", "Rose Field", "Pumpkin Patch" },
      Gray = { "Dandelion Field", "Rose Field", "Pumpkin Patch" },
      Cyan = { "Stump Field", "Pumpkin Patch", "Pineapple Patch", "Blue Flower Field" },
      Scarlet = { "Pepper Patch", "Mountain Top Field", "Rose Field" },
      Violet = { "Rose Field", "Clover Field" },
      Merigold = { "Sunflower Field", "Mountain Top Field" },
      Marigold = { "Sunflower Field", "Mountain Top Field" },
    },
  }

  local EXACT_NPC_CFG = {
    ["Mother Bear"] = "motherbear",
    ["Panda Bear"] = "pandabear",
    ["Science Bear"] = "sciencebear",
    ["Dapper Bear"] = "dapperbear",
    ["Onett"] = "onett",
    ["Spirit Bear"] = "spiritbear",
    ["Brown Bear"] = "brownbear",
    ["Bucko Bee"] = "buckobee",
    ["Riley Bee"] = "rileybee",
    ["Honey Bee"] = "honeybee",
    ["Polar Bear"] = "polarbear",
    ["Stick Bug"] = "stickbug",
  }

  Atlas.State.Quests.Dialog = function(ctx, dialogGui)
    if not dialogGui then
      return
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local cam = pg and pg:FindFirstChild("Camera")
    local ctrls = cam and cam:FindFirstChild("Controllers")
    local npcCtrl = ctrls and ctrls:FindFirstChild("NPC")
    local incDialogue = npcCtrl and npcCtrl:FindFirstChild("IncrementDialogue")
    local optFrame = dialogGui:FindFirstChild("OptionFrame")
    local dlgStart = os.clock()

    local rbcAt = Atlas.State.Quests.rbc
    local isRbc = (type(rbcAt) == "number") and ((os.clock() - rbcAt) < 0.1)
    local wantCancel = not isRbc

    if isRbc then
      local tb = dialogGui:FindFirstChild("TextBox")
      local tbTxt = (tb and type(tb.Text) == "string") and tb.Text or ""
      if not string.find(tbTxt, "BEEP", 1, true) and not string.find(tbTxt, "Welcome User", 1, true) then
        if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Elements and Atlas.UI.Elements.rbc and Atlas.UI.Elements.rbc.enabled then
          pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements.rbc.enabled, false)
        end
        wantCancel = true
        isRbc = false
      end
    end

    while (os.clock() - dlgStart) <= 20 do
      if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        return
      end
      if not dialogGui.Visible then
        return
      end
      Atlas.Services.RunService.Heartbeat:Wait()
      if ctx and ctx.cancelled then
        return true
      end
      if optFrame and optFrame.Visible then
        local btn = nil
        local opt1 = optFrame:FindFirstChild("Option1")
        local opt2 = optFrame:FindFirstChild("Option2")
        local opt3 = optFrame:FindFirstChild("Option3")
        if isRbc then
          btn = opt1
          if btn and type(btn.Text) == "string" and string.find(btn.Text, "Present", 1, true) and opt2 and opt2.Visible then
            btn = opt2
          end
        else
          if opt3 and opt3.Visible then
            btn = opt3
          elseif opt2 and opt2.Visible then
            btn = opt2
          else
            btn = opt1
          end
          if wantCancel then
            local okCh, children = pcall(optFrame.GetChildren, optFrame)
            if okCh and type(children) == "table" then
              for _, item in ipairs(children) do
                if item:IsA("TextButton") and item.Visible and type(item.Text) == "string" and string.find(item.Text, "Cancel", 1, true) then
                  btn = item
                  break
                end
              end
            end
          end
        end
        if not btn then
          return
        end
        if Atlas.Runtime and Atlas.Runtime.clickButton then
          pcall(Atlas.Runtime.clickButton, btn, optFrame, 0.15)
        elseif Atlas.Runtime and Atlas.Runtime.fireSignal and btn.MouseButton1Click then
          pcall(Atlas.ClientStatCache, Atlas.Runtime.fireSignal, btn.MouseButton1Click)
        else
          return
        end
      else
        if incDialogue then
          pcall(Atlas.ClientStatCache, incDialogue.Invoke, incDialogue)
        else
          return
        end
      end
    end
  end

  Atlas.State.Quests.CheckNpc = function(npcName, cfg, questDef)
    if type(npcName) ~= "string" or type(cfg) ~= "table" then
      return nil
    end
    local isRepeatable = (type(questDef) == "table" and questDef.Repeatable == true)
    if npcName == "Black Bear" then
      return isRepeatable and cfg.blackbear2 or (not isRepeatable and cfg.blackbear) or nil
    end
    local cfgKey = EXACT_NPC_CFG[npcName]
    if cfgKey then
      return cfg[cfgKey] or nil
    end
    if string.find(npcName, "Gummy Bear", 1, true) then
      return cfg.gummybear or nil
    end
    if string.find(npcName, "Bee Bear", 1, true) then
      return cfg.beebear
    end
    return nil
  end

  local function hasAntMonster(tDef)
    if type(tDef.MonsterType) == "string" and string.find(tDef.MonsterType, "Ant", 1, true) then
      return true
    end
    if type(tDef.MonsterTypes) == "table" then
      for _, m in ipairs(tDef.MonsterTypes) do
        if type(m) == "string" and string.find(m, "Ant", 1, true) then
          return true
        end
      end
    end
    return false
  end

  Atlas.State.Quests.Refresh = function(self)
    local okStats, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    local cfg = (Atlas.Config and Atlas.Config.autoquest) or {}
    local farmList = {}
    local prioList = {}
    local planterList = {}
    local puffList = {}

    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local qMod = Atlas.Modules and Atlas.Modules.Quests
    local activeQuests = (okStats and type(stats) == "table" and type(stats.Quests) == "table") and stats.Quests.Active or nil
    local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}
    local beeCount = (Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0

    if type(activeQuests) == "table" and type(qTypes) == "table" and type(qMod) == "table" and type(qMod.Progress) == "function" then
      for _, item in ipairs(activeQuests) do
        local qName = type(item) == "table" and item.Name or nil
        local qDef = qName and qTypes[qName] or nil
        if type(qDef) == "table" and not qDef.Hidden and type(qDef.NPC) == "string" and type(qDef.Tasks) == "table" then
          local themeOk = (cfg.xmas == true and qDef.Theme == "Xmas") or (qDef.Theme ~= "Xmas")
          if themeOk and self.CheckNpc(qDef.NPC, cfg, qDef) then
            local okP, progList = pcall(Atlas.ClientStatCache, qMod.Progress, nil, qDef.Name or qName, stats)
            if okP and type(progList) == "table" then
              for taskIdx, progEntry in pairs(progList) do
                local pct = (type(progEntry) == "table" and tonumber(progEntry[1])) or 1
                local tDef = qDef.Tasks[taskIdx]
                if pct < 1 and type(tDef) == "table" then
                  local taskType = nil
                  local tt = tDef.Type
                  if cfg.pollen and tt == "Collect Pollen" then
                    taskType = "Farm"
                  elseif cfg.goo and tt == "Collect Goo" then
                    taskType = "Goo"
                  elseif cfg.ants and tt == "Defeat Monsters" and beeCount >= 20 and hasAntMonster(tDef) then
                    taskType = "Ant"
                  elseif cfg.mobs and tt == "Defeat Monsters" then
                    taskType = "Mob"
                  elseif cfg.dupedtokens and tt == "Collect Tokens" and tDef.Tag == "Duped Ability" then
                    taskType = "Duped"
                  elseif cfg.ragetokens and tt == "Collect Tokens" and tDef.Tag == "Rage" then
                    taskType = "Rage"
                  elseif cfg.toys and tt == "Use Toy" then
                    taskType = "Toy"
                  elseif cfg.memorymatch and tt == "Match Pairs" then
                    taskType = "Match"
                  elseif cfg.windshrine and tt == "Donate To Wind Shrine" and beeCount >= 35 then
                    taskType = "Donate"
                  elseif cfg.craft and tt == "Craft Ingredients" then
                    taskType = "Craft"
                  elseif cfg.sharebeans and tt == "Share Jelly Beans" then
                    taskType = "Share"
                  elseif cfg.puffshrooms and tt == "Defeat Puffshrooms" and (not tDef.Zone or fieldTokens[tDef.Zone]) then
                    taskType = "Puffshrooms"
                  elseif (cfg.nearblooms or cfg.petals) and tt == "Have Total" and type(tDef.Tag) == "table" and tDef.Tag[1] == "Petals" then
                    taskType = "Blooms"
                  elseif cfg.rj and tt == "Use Items" and tDef.Item == "RoyalJelly" then
                    taskType = "RJ"
                  elseif cfg.feedbees and tt == "Use Items" and tDef.Item ~= "RoyalJelly" then
                    taskType = "Items"
                  elseif cfg.levelbees and tt == "Have Bees" and tDef.Level then
                    taskType = "Level"
                  elseif cfg.planters and tt == "Collect Tokens" and type(tDef.Tag) == "string" and string.find(tDef.Tag, "Planter", 1, true) then
                    taskType = "Planter Tokens"
                  elseif cfg.planters and tt == "Collect Items" and tDef.Source == "Planter" then
                    taskType = "Planter Items"
                  elseif cfg.planters and tt == "Collect Nectar" and tDef.NectarType then
                    taskType = "Planter Nectar"
                  end

                  if taskType then
                    local rawDesc = tDef.Description or tDef.Desc
                    local desc = nil
                    if type(rawDesc) == "string" then
                      desc = rawDesc
                    elseif type(rawDesc) == "function" then
                      local okD, resD = pcall(Atlas.ClientStatCache, rawDesc, stats)
                      if okD and type(resD) == "string" then
                        desc = resD
                      end
                    end
                    if type(desc) ~= "string" then
                      desc = tostring(tt or "")
                    end

                    local entry = {
                      Type = taskType,
                      Theme = qDef.Theme,
                      Description = desc,
                      Title = qDef.DisplayName or qDef.Name or qName,
                    }

                    if taskType == "Farm" or taskType == "Goo" then
                      if tDef.Zone == "Ant Field" and cfg.ants and beeCount >= 20 then
                        entry.Type = "Ant"
                        table.insert(prioList, entry)
                      elseif cfg.tools and type(tDef.Tag) == "string" and table.find(Atlas.State.Quests.tools, tDef.Tag) then
                        entry.Type = "Tool"
                        entry.Tool = tDef.Tag
                        table.insert(prioList, entry)
                      else
                        local rawAmt = tDef.Amount
                        local amt = rawAmt
                        if type(rawAmt) == "function" then
                          local okA, resA = pcall(Atlas.ClientStatCache, rawAmt, stats)
                          amt = okA and resA or nil
                        end
                        if amt == nil and type(progEntry[3]) == "number" then
                          amt = progEntry[3]
                        end
                        local numAmt = tonumber(amt)
                        local numProg = tonumber(progEntry[2]) or (numAmt and (pct * numAmt)) or 0
                        if tDef.Zone and fieldTokens[tDef.Zone] then
                          entry.Type2 = "Field"
                          entry.Field = tDef.Zone
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        elseif tDef.Color then
                          entry.Type2 = "Color"
                          entry.Color = tDef.Color
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        elseif not tDef.Zone and (taskType == "Goo" or taskType == "Farm") then
                          entry.Type2 = "Any"
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        end
                      end
                    elseif taskType == "Duped" then
                      if Atlas.State.Trackers and Atlas.State.Trackers.corruptedfield then
                        entry.Field = Atlas.State.Trackers.corruptedfield
                        entry.NPC = qDef.NPC
                        table.insert(farmList, entry)
                      end
                    elseif taskType == "Blooms" then
                      local tag = tDef.Tag
                      local bField, bColor = nil, nil
                      if tag[3] == "InByColor" then
                        bField = tag[4]
                        bColor = tag[5]
                      elseif tag[3] == "In" then
                        bField = tag[4]
                      else
                        bColor = tag[3]
                      end
                      if bField then
                        if fieldTokens[bField] then
                          entry.Field = bField
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        end
                      elseif bColor then
                        entry.Color = bColor
                        entry.NPC = qDef.NPC
                        table.insert(farmList, entry)
                      end
                    elseif taskType == "Puffshrooms" then
                      entry.Field = tDef.Zone
                      table.insert(puffList, entry)
                    elseif taskType == "Ant" or taskType == "Rage" or taskType == "Match" then
                      table.insert(prioList, entry)
                    elseif taskType == "Mob" then
                      entry.MonsterType = tDef.MonsterType
                      if type(tDef.MonsterTypes) == "table" then
                        entry.MonsterTypes = tDef.MonsterTypes
                        if not entry.MonsterType then
                          entry.MonsterType = tDef.MonsterTypes[1]
                        end
                      end
                      table.insert(prioList, entry)
                    elseif taskType == "Toy" then
                      entry.Toy = tDef.Toy
                      table.insert(prioList, entry)
                    elseif taskType == "Planter Tokens" then
                      local pField, subCnt = string.gsub(tDef.Tag, "Planter In ", "")
                      if fieldTokens[pField] then
                        entry.Field = pField
                      elseif subCnt == 0 then
                        entry.Planter = tDef.Tag
                      end
                      table.insert(planterList, entry)
                    elseif taskType == "Planter Items" then
                      entry.Item = tDef.Item
                      table.insert(planterList, entry)
                    elseif taskType == "Planter Nectar" then
                      entry.NectarType = tDef.NectarType
                      entry.Progress = progEntry
                      table.insert(planterList, entry)
                    end
                  end
                end
              end
            end
          end
        end
      end
    end

    local maxBearPrio = 0
    if cfg.bearpriority and type(cfg.bearpriority2) == "table" then
      for _, bp in pairs(cfg.bearpriority2) do
        if type(bp) == "table" and bp[1] and type(bp[2]) == "number" and bp[2] > maxBearPrio then
          maxBearPrio = bp[2]
        end
      end
    end

    if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Features and Atlas.Features.QuestDirector and Atlas.Features.QuestDirector.OrderQuestList then
      local qd = Atlas.Features.QuestDirector
      local curSnap = (qd.GetSnapshot and qd.GetSnapshot()) or Atlas.State.QuestDirector
      if qd.ScoreFields and qd.Scan and (not curSnap or (self.lastcheck or 0) == 0 or (os.clock() - (curSnap.updatedAt or 0)) > 5) then
        pcall(function()
          local stNow = (okStats and type(stats) == "table") and stats or nil
          if not stNow then
            local okS, fetched = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
            if okS and type(fetched) == "table" then
              stNow = fetched
            end
          end
          if type(stNow) == "table" then
            local dir = Atlas.State and Atlas.State.ProgDirector
            local apCfg = Atlas.Config.autoprog
            local col = (apCfg and apCfg.hive_color) or "Blue"
            local doBeesmas = (apCfg and apCfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true)
            local scanNow = qd.Scan(stNow, { do_beesmas = doBeesmas })
            local snapNew = qd.ScoreFields(scanNow, {
              stage = (dir and dir.stage) or 1,
              beeCount = beeCount,
              color = col,
              mode = (dir and dir.mode) or "QUEST_SYNERGY",
              stats = stNow,
              progCfg = apCfg,
              do_beesmas = doBeesmas,
              farmSnail = apCfg and apCfg.farm_snail == true,
            })
            if snapNew and qd.ResolveBestColorFields and type(cfg) == "table" then
              local bF, rF, wF = qd.ResolveBestColorFields(snapNew, beeCount, col)
              if bF then cfg.bestbluefield = bF end
              if rF then cfg.bestredfield = rF end
              if wF then cfg.bestwhitefield = wF end
            end
          end
        end)
      end
      qd.OrderQuestList(farmList, cfg)
    else
      table.sort(farmList, function(a, b)
        if self.Current then
          local aCur = (a.Title == self.Current.Title and a.Description == self.Current.Description)
          local bCur = (b.Title == self.Current.Title and b.Description == self.Current.Description)
          if aCur ~= bCur then
            return aCur
          end
        end
        local sa, sb = 0, 0
        if cfg.bearpriority and type(cfg.bearpriority2) == "table" then
          local ba = cfg.bearpriority2[a.NPC]
          if type(ba) == "table" and ba[1] and type(ba[2]) == "number" then
            sa = sa + (maxBearPrio + 1 - ba[2]) * 100
          end
          local bb = cfg.bearpriority2[b.NPC]
          if type(bb) == "table" and bb[1] and type(bb[2]) == "number" then
            sb = sb + (maxBearPrio + 1 - bb[2]) * 100
          end
        end
        if a.Type == "Duped" then
          sa = sa + 20
        elseif a.Type2 == "Field" then
          sa = sa + 2
        elseif a.Type2 == "Color" then
          sa = sa + 1
        end
        if b.Type == "Duped" then
          sb = sb + 20
        elseif b.Type2 == "Field" then
          sb = sb + 2
        elseif b.Type2 == "Color" then
          sb = sb + 1
        end
        if a.Type == "Goo" then sa = sa + 5 end
        if b.Type == "Goo" then sb = sb + 5 end
        if cfg.xmasprio then
          if a.Theme == "Xmas" then sa = sa + 10 end
          if b.Theme == "Xmas" then sb = sb + 10 end
        end
        if sa ~= sb then
          return sa > sb
        end
        local na, nb = tonumber(a.Amount), tonumber(b.Amount)
        if na and nb and na ~= nb then
          return na < nb
        end
        return false
      end)
    end

    table.sort(planterList, function(a, b)
      if a.Type == b.Type then
        return false
      end
      return a.Type == "Planter Items"
    end)

    self.lastcheck = os.clock()
    self.priority = prioList
    self.list = farmList
    self.planters = planterList
    self.puffshrooms = puffList
  end
end

function M.registerClaimQuests(Atlas)
  local npcFailUntil = {}

  local function getQuestDisplayAndPhase(npcName, npcDef, stats)
    if type(npcDef) ~= "table" then
      return nil, nil
    end
    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local npcsMod = Atlas.Modules and Atlas.Modules.NPCs
    if type(npcsMod) ~= "table" then
      return nil, nil
    end

    if type(npcsMod.GetNextEventPhase) == "function" and type(npcDef.Events) == "table" then
      local okN, evIdx, phase = pcall(Atlas.ClientStatCache, npcsMod.GetNextEventPhase, npcName, stats)
      if okN and evIdx ~= nil and (phase == "Start" or phase == "Finish") then
        local ev = npcDef.Events[evIdx]
        if type(ev) == "table" and (ev.Type == "Single Quest" or ev.Type == "Repeat Quest") then
          local qDef = (ev.Quest and type(qTypes) == "table") and qTypes[ev.Quest] or nil
          if type(qDef) == "table" then
            return qDef.DisplayName or qDef.Name, phase
          end
          return qDef, phase
        end
      end
    end

    if type(npcsMod.ResolveOverrideEvent) == "function" then
      local okO, ovEv, ovPhase = pcall(Atlas.ClientStatCache, npcsMod.ResolveOverrideEvent, npcName)
      if okO and type(ovEv) == "table" and ovEv.Type == "Single Quest" and (ovPhase == "Start" or ovPhase == "Finish") then
        local qDef = (ovEv.Quest and type(qTypes) == "table") and qTypes[ovEv.Quest] or nil
        if type(qDef) == "table" then
          return qDef.DisplayName or qDef.Name, ovPhase
        end
        return qDef, ovPhase
      end
    end

    return nil, nil
  end

  local function tryClaimNpc(ctx, stats, npcName)
    local nowClk = os.clock()
    if (npcFailUntil[npcName] or 0) > nowClk then
      return nil
    end
    local npcTypes = Atlas.Modules and Atlas.Modules.NPCTypes
    local npcDef = type(npcTypes) == "table" and npcTypes[npcName] or nil
    if type(npcDef) ~= "table" then
      return nil
    end
    local questTitle, phase = getQuestDisplayAndPhase(npcName, npcDef, stats)
    if not phase then
      return nil
    end
    local model = npcDef.Model
    local platform = model and model:FindFirstChild("Platform")
    if not platform then
      return nil
    end
    if questTitle then
      local verb = (phase == "Start") and "Starting" or "Claiming"
      Atlas.UI.Console.status(nil, "Auto Quest:", verb, questTitle, "from", npcName)
    else
      Atlas.UI.Console.status(nil, "Auto Quest: Claiming", npcName)
    end
    if not Atlas.Movement.WalkTo(ctx, platform.Position, npcName) then
      return true
    end
    pcall(Atlas.ClientStatCache, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, model)
    local t0 = os.clock()
    local dlg = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
    if not dlg then
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      dlg = sg and sg:FindFirstChild("NPC")
    end
    while not (ctx and ctx.cancelled) and (not dlg or not dlg.Visible) and (os.clock() - t0) < 2 do
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    if (ctx and ctx.cancelled) or (dlg and dlg.Visible) then
      npcFailUntil[npcName] = nil
      task.wait(0.2)
      return true
    end
    npcFailUntil[npcName] = os.clock() + 30
    Atlas.UI.Console.error("Failed to open", npcName, "dialog")
    return nil
  end

  local function resolveBeeBearKey()
    if Atlas.State.Quests.beebear then
      return Atlas.State.Quests.beebear
    end
    local npcTypes = Atlas.Modules and Atlas.Modules.NPCTypes
    if type(npcTypes) ~= "table" then
      return nil
    end
    for k, v in pairs(npcTypes) do
      if type(v) == "table" and v.DisplayName == "Bee Bear" and v.Alert then
        Atlas.State.Quests.beebear = k
        return k
      end
    end
    -- Proxy-mode fallback (Android / no debug.getupvalue): probe live workspace NPCs & known Bee Bear keys
    local wsNpcs = workspace and workspace:FindFirstChild("NPCs")
    if wsNpcs then
      local okCh, ch = pcall(wsNpcs.GetChildren, wsNpcs)
      if okCh and type(ch) == "table" then
        for _, obj in ipairs(ch) do
          if type(obj.Name) == "string" and string.find(obj.Name, "Bee Bear", 1, true) then
            local v = npcTypes[obj.Name]
            if type(v) == "table" and v.DisplayName == "Bee Bear" and v.Alert then
              Atlas.State.Quests.beebear = obj.Name
              return obj.Name
            end
          end
        end
      end
    end
    for _, cand in ipairs({ "Bee Bear 2025", "Bee Bear 7", "Bee Bear 6", "Bee Bear" }) do
      local v = npcTypes[cand]
      if type(v) == "table" and v.DisplayName == "Bee Bear" and v.Alert then
        Atlas.State.Quests.beebear = cand
        return cand
      end
    end
    return nil
  end

  -- === Task: claimquests ===
  local function task_Claimquests(ctx)
    if ctx and ctx.nointerrupt then
      local wl = Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Quests) then
        return
      end
    end

    local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okS or type(stats) ~= "table" then
      return
    end
    local claimCfg = Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.claim
    if type(claimCfg) ~= "table" then
      return
    end

    local beeCount = (Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0
    local gates = (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates) or {}

    for bearName, enabled in pairs(claimCfg) do
      if enabled then
        if bearName == "Bee Bear" then
          local bbKey = resolveBeeBearKey()
          if bbKey then
            if tryClaimNpc(ctx, stats, bbKey) then
              return true
            end
          else
            claimCfg[bearName] = nil
            if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Elements and Atlas.UI.Elements.quests and Atlas.UI.Elements.quests.claim then
              pcall(Atlas.UI.Controls.SetDropdown, Atlas.UI.Elements.quests.claim, claimCfg)
            end
          end
        else
          local canReach = false
          if bearName == "Black Bear" or bearName == "Mother Bear" or bearName == "Brown Bear" then
            canReach = true
          elseif bearName == "Panda Bear" then
            canReach = (beeCount >= 5)
          elseif bearName == "Science Bear" then
            canReach = (beeCount >= 10)
          elseif bearName == "Dapper Bear" then
            canReach = (beeCount >= 10) and (gates.DapperShop == true)
          elseif bearName == "Polar Bear" or bearName == "Honey Bee" then
            canReach = (beeCount >= 15)
          elseif bearName == "Bucko Bee" then
            canReach = (gates.BlueHQ == true)
          elseif bearName == "Riley Bee" then
            canReach = (beeCount >= 15) and (gates.RedHQ == true)
          elseif bearName == "Onett" then
            canReach = (beeCount >= 30)
          elseif bearName == "Spirit Bear" then
            canReach = (beeCount >= 35)
          end
          if canReach and tryClaimNpc(ctx, stats, bearName) then
            return true
          end
        end
      end
    end
  end

  Atlas.TaskManager:Add("claimquests", task_Claimquests, nil, "claimquests", { "passive" })
end

function M.registerQuestPriority(Atlas)
  -- Verified against combat.lua and mob_shop_1994.json spawners
  local MOB_SPAWNERS = {
    { spawner = "WerewolfCave",     monster = "Werewolf",     field = "Cactus Field",      reqBees = 15 },
    { spawner = "ForestMantis1",    monster = "Mantis",       field = "Pine Tree Forest",  reqBees = 15 },
    { spawner = "ForestMantis2",    monster = "Mantis",       field = "Pine Tree Forest",  reqBees = 15 },
    { spawner = "RoseBush",         monster = "Scorpion",     field = "Rose Field",        reqBees = 15 },
    { spawner = "RoseBush2",        monster = "Scorpion",     field = "Rose Field",        reqBees = 15 },
    { spawner = "PineappleMantis1", monster = "Mantis",       field = "Pineapple Patch",   reqBees = 10 },
    { spawner = "Spider Cave",      monster = "Spider",       field = "Spider Field",      reqBees = 5  },
    { spawner = "PineappleBeetle",  monster = "Rhino Beetle", field = "Pineapple Patch",   reqBees = 10 },
    { spawner = "Ladybug Bush 2",   monster = "Ladybug",      field = "Strawberry Field",  reqBees = 5  },
    { spawner = "Ladybug Bush 3",   monster = "Ladybug",      field = "Strawberry Field",  reqBees = 5  },
    { spawner = "Rhino Cave 2",     monster = "Rhino Beetle", field = "Bamboo Field",      reqBees = 5  },
    { spawner = "Rhino Cave 3",     monster = "Rhino Beetle", field = "Bamboo Field",      reqBees = 5  },
    { spawner = "MushroomBush",     monster = "Ladybug",      field = "Mushroom Field",    reqBees = 0  },
    { spawner = "Ladybug Bush",     monster = "Ladybug",      field = "Clover Field",      reqBees = 0  },
    { spawner = "Rhino Bush",       monster = "Rhino Beetle", field = "Clover Field",      reqBees = 0  },
    { spawner = "Rhino Cave 1",     monster = "Rhino Beetle", field = "Blue Flower Field", reqBees = 0  },
  }

  local MM_ORDER = {
    "Night Memory Match",
    "Memory Match",
    "Mega Memory Match",
    "Winter Memory Match",
    "Extreme Memory Match",
  }

  local MM_BEE_REQS = {
    ["Memory Match"] = 10,
    ["Mega Memory Match"] = 15,
    ["Winter Memory Match"] = 15,
    ["Night Memory Match"] = 30,
    ["Extreme Memory Match"] = 35,
  }

  local TOY_BEE_REQS = {
    ["Blue Field Booster"] = 0,
    ["Blue Portal"] = 0,
    ["Red Field Booster"] = 15,
    ["Red Portal"] = 15,
    ["Field Booster"] = 25,
    ["Blue Cannon"] = 15,
    ["Yellow Cannon"] = 10,
    ["Red Cannon"] = 0,
  }

  local function monsterMatchesQuest(item, mobName)
    if item.MonsterType == mobName then
      return true
    end
    if type(item.MonsterTypes) == "table" then
      for _, m in ipairs(item.MonsterTypes) do
        if m == mobName then
          return true
        end
      end
    end
    return false
  end

  local isMonsterReady = Atlas.Features.IsMonsterReady
  local checkDemonMask = Atlas.Features.CheckDemonMask

  -- === Task: questspriority ===
  local function task_Questspriority(ctx)
    if (os.clock() - (Atlas.State.Quests.lastcheck or 0)) > 0.25 then
      Atlas.State.Quests:Refresh()
    end

    local prioList = Atlas.State.Quests.priority
    if type(prioList) ~= "table" then
      return
    end
    local beeCount = (Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0
    local shouldDefer = Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt
    local toysFolder = workspace and workspace:FindFirstChild("Toys")

    for _, item in ipairs(prioList) do
      if type(item) ~= "table" then
        continue
      end
      local tType = item.Type
      local titleStr = tostring(item.Title or "")

      if tType == "Ant" then
        if not (shouldDefer and shouldDefer(25)) then
          local antTask = nil
          for _, qTask in ipairs((Atlas.TaskManager and Atlas.TaskManager.queue) or {}) do
            if type(qTask) == "table" and qTask.name == "antchallenge" then
              antTask = qTask
              break
            end
          end
          if antTask and type(antTask.fn) == "function" and antTask.fn(Atlas.TaskManager.context) then
            return true
          end
        end
      elseif tType == "Mob" or tType == "Rage" then
        local isRage = (tType == "Rage")
        local allowSnailRage = not (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled)
          or (beeCount >= 25 and Atlas.Config.autoprog.farm_snail == true)
        if isRage and allowSnailRage and beeCount >= 10 and isMonsterReady and isMonsterReady("StumpSnail") then
          if Atlas.State.Quests.Current ~= item then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting rage tokens from Stump Snail", "(" .. titleStr .. ")")
            Atlas.Movement.GetFieldAtPos("Stump Field")
            Atlas.State.Quests.Current = item
          end
          if checkDemonMask and checkDemonMask(ctx, "Stump Snail") then
            return true
          end
          ctx.ignoremask = true
          ctx.ignoremats = true
          ctx.ignoreavoidmobs = true
          return "farm"
        end

        local chosen = nil
        for _, sp in ipairs(MOB_SPAWNERS) do
          if beeCount >= sp.reqBees and (isRage or monsterMatchesQuest(item, sp.monster)) and isMonsterReady and isMonsterReady(sp.spawner) then
            chosen = sp
            break
          end
        end
        if chosen then
          local deferred = (chosen.field ~= Atlas.State.CurrentField) and shouldDefer and shouldDefer(25)
          if not deferred then
            if Atlas.State.Quests.Current ~= item then
              local prefix = isRage and "Auto Quest: Collecting rage tokens from" or "Auto Quest: Defeating"
              Atlas.UI.Console.status(true, prefix, chosen.monster, "(" .. titleStr .. ")")
              Atlas.State.Quests.Current = item
            end
            Atlas.Movement.GetFieldAtPos(chosen.field)
            if Atlas.Features.KillMob(ctx, { [chosen.spawner] = chosen.monster }, true, true) then
              return true
            end
          end
        end
      elseif tType == "Match" then
        if not (shouldDefer and shouldDefer(25)) and toysFolder then
          for _, mmName in ipairs(MM_ORDER) do
            local reqB = MM_BEE_REQS[mmName]
            if reqB and beeCount >= reqB then
              local okMm = true
              if mmName == "Winter Memory Match" and not Atlas.State.IsBeesmas then
                okMm = false
              elseif mmName == "Night Memory Match" then
                local ct = Atlas.Services and Atlas.Services.Lighting and Atlas.Services.Lighting.ClockTime or 12
                local isNight = (ct >= 19 or ct <= 5)
                local wsOk = (Atlas.Config and Atlas.Config.vars and Atlas.Config.vars.movement == "Tween")
                  or (Atlas.Player and Atlas.Player.Humanoid and Atlas.Player.Humanoid.WalkSpeed <= 50)
                if not (isNight and wsOk) then
                  okMm = false
                end
              end
              if okMm then
                local toyObj = toysFolder:FindFirstChild(mmName)
                local plat = toyObj and toyObj:FindFirstChild("Platform")
                if plat then
                  local okBtn, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
                  if okBtn and btnTxt and btnCol ~= "Red" then
                    if Atlas.Features.DoToy(ctx, { Name = mmName, Position = plat.Position }) then
                      return true
                    end
                  end
                end
              end
            end
          end
        end
      elseif tType == "Toy" and type(item.Toy) == "string" then
        local reqB = TOY_BEE_REQS[item.Toy]
        local canCannon = (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon(item.Toy))
        if reqB and beeCount >= reqB and canCannon and toysFolder then
          local toyObj = toysFolder:FindFirstChild(item.Toy)
          local plat = toyObj and toyObj:FindFirstChild("Platform")
          if plat then
            local okBtn, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
            if okBtn and btnTxt and btnCol ~= "Red" then
              if Atlas.Features.DoToy(ctx, { Name = item.Toy, Position = plat.Position }) then
                return true
              end
              if string.find(item.Toy, "Cannon", 1, true) then
                local t0 = os.clock()
                while not (ctx and ctx.cancelled) and (os.clock() - t0) < 4 do
                  local hrp = Atlas.Player and Atlas.Player.HRP
                  if not hrp or hrp.AssemblyLinearVelocity.Magnitude <= 0.1 then
                    break
                  end
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
              end
            end
          end
        end
      end
    end
  end

  Atlas.TaskManager:Add("questspriority", task_Questspriority, nil, "questspriority", { "passive" })
end

function M.registerQuestFarming(Atlas)
  -- === Task: planterfield ===
  local function task_Planterfield()
    local activePlanters = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
      or Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
    if type(activePlanters) ~= "table" then
      return
    end
    local planterCfg = Atlas.Config and Atlas.Config.planters
    if not planterCfg then
      return
    end
    if planterCfg.method ~= "Nectar" then
      local targetPlanter = planterCfg.manual and planterCfg.manual.planter1 and planterCfg.manual.planter1.planter
      if not targetPlanter then
        return
      end
      local planterMap = Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.planters
      for _, p in ipairs(activePlanters) do
        if type(p) == "table" and p.IsMine and type(p.GrowthPercent) == "number" and p.GrowthPercent < 1 and p.Pos then
          local potName = p.PotModel and p.PotModel.Name or nil
          local pType = p.Type
          local def = planterMap and pType and (planterMap[pType] or (type(pType) == "string" and planterMap[pType .. "Planter"])) or nil
          local dispName = (def and def.DisplayName) or potName
          if (potName and potName == targetPlanter) or (dispName and dispName == targetPlanter) then
            local fieldName = Atlas.Movement.RawHelper(p.Pos)
            if type(fieldName) == "string" and #fieldName > 0 then
              if fieldName ~= Atlas.State.CurrentField then
                Atlas.Movement.GetFieldAtPos(fieldName, true)
              end
              Atlas.UI.Console.status(true, "Farming", fieldName, "(" .. tostring(dispName or targetPlanter) .. ")")
              return "farm"
            end
          end
        end
      end
      return
    else
      for _, p in ipairs(activePlanters) do
        if type(p) == "table" and p.IsMine and type(p.GrowthPercent) == "number" and p.GrowthPercent < 1 and p.Pos then
          local fieldName = Atlas.Movement.RawHelper(p.Pos)
          if type(fieldName) == "string" and #fieldName > 0 then
            if fieldName ~= Atlas.State.CurrentField then
              Atlas.Movement.GetFieldAtPos(fieldName, true)
            end
            Atlas.UI.Console.status(true, "Farming", fieldName, "(" .. tostring(p.Type or "Planter") .. ")")
            return "farm"
          end
        end
      end
      return
    end
  end
  Atlas.TaskManager:Add("planterfield", task_Planterfield, nil, "planterfield")

  Atlas.State.Timers.quests = function()
    local aqCfg = Atlas.Config and Atlas.Config.autoquest or {}
    local enabled = aqCfg.enabled
    local keepOnField = (Atlas.State and Atlas.State.AutoProgSuppressCancel == true)
      and (enabled == true)
      and (Atlas.State.FieldSession and Atlas.State.FieldSession.onField == true)
    if not keepOnField then
      Atlas.State.Quests.Current = nil
    end
    Atlas.State.Quests.lastcheck = 0
    if keepOnField then
      Atlas.TaskManager.tasks.questspriority = true
      Atlas.TaskManager.tasks.quests = true
    else
      Atlas.TaskManager:Cancel("questspriority", enabled, Atlas.TaskManager.task1, "cancelled", true)
      Atlas.TaskManager:Cancel("quests", enabled, Atlas.TaskManager.task1, "cancelled", true)
    end
    if Atlas.ConnectionManager then
      if Atlas.ConnectionManager.duped then Atlas.ConnectionManager.duped(aqCfg.dupedtokens) end
      if Atlas.ConnectionManager.alerts then Atlas.ConnectionManager.alerts(aqCfg.dupedtokens) end
      if Atlas.ConnectionManager.flowers then Atlas.ConnectionManager.flowers(aqCfg.ants) end
    end
    if Atlas.State.Timers then
      if Atlas.State.Timers.puffshrooms then Atlas.State.Timers.puffshrooms() end
      if Atlas.State.Timers.planters then Atlas.State.Timers.planters() end
      if Atlas.State.Timers.petals then Atlas.State.Timers.petals() end
    end
  end

  local isMonsterReady = Atlas.Features.IsMonsterReady

  local function isFieldBlockedByBoss(fieldName)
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

  -- === Task: quests ===
  local function task_Quests(ctx)
    if (os.clock() - (Atlas.State.Quests.lastcheck or 0)) > 0.25 then
      Atlas.State.Quests:Refresh()
    end
    Atlas.State.Quests.tasks = {}
    local cfg = (Atlas.Config and Atlas.Config.autoquest) or {}
    local list = Atlas.State.Quests.list
    if type(list) ~= "table" then
      return
    end
    local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}

    for _, item in ipairs(list) do
      if type(item) ~= "table" then
        continue
      end
      local tType = item.Type
      local titleStr = tostring(item.Title or "")

      if tType == "Farm" or tType == "Goo" then
        local isGoo = (tType == "Goo")
        if item.Field then
          if not isFieldBlockedByBoss(item.Field) then
            if Atlas.State.Quests.Current ~= item then
              Atlas.UI.Console.status(true, "Auto Quest: Collecting", isGoo and "goo" or "pollen", "in", item.Field, "(" .. titleStr .. ")")
              Atlas.Movement.GetFieldAtPos(item.Field, true)
              Atlas.State.Quests.Current = item
            end
            if isGoo and cfg.goomethod == "Gumdrops" then
              ctx.Gumdrops = true
            end
            return "farm"
          end
        elseif item.Color == "Blue" then
          local target = (type(cfg.bestbluefield) == "string" and cfg.bestbluefield) or "Blue Flower Field"
          if target == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail") then
            if fieldTokens["Pine Tree Forest"] then
              target = "Pine Tree Forest"
            elseif fieldTokens["Bamboo Field"] then
              target = "Bamboo Field"
            else
              target = "Blue Flower Field"
            end
          end
          if Atlas.State.Quests.Current ~= item then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting", isGoo and "goo" or "blue pollen", "in", target, "(" .. titleStr .. ")")
            Atlas.Movement.GetFieldAtPos(target, true)
            Atlas.State.Quests.Current = item
          end
          if isGoo and cfg.goomethod == "Gumdrops" then
            ctx.Gumdrops = true
          end
          return "farm"
        elseif item.Color == "Red" then
          local target = (type(cfg.bestredfield) == "string" and cfg.bestredfield) or "Mushroom Field"
          if Atlas.State.Quests.Current ~= item then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting", isGoo and "goo" or "red pollen", "in", target, "(" .. titleStr .. ")")
            Atlas.Movement.GetFieldAtPos(target, true)
            Atlas.State.Quests.Current = item
          end
          if isGoo and cfg.goomethod == "Gumdrops" then
            ctx.Gumdrops = true
          end
          return "farm"
        elseif item.Color == "White" then
          local target = (type(cfg.bestwhitefield) == "string" and cfg.bestwhitefield) or "Dandelion Field"
          if target == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab") then
            if fieldTokens["Pumpkin Patch"] then
              target = "Pumpkin Patch"
            elseif fieldTokens["Pineapple Patch"] then
              target = "Pineapple Patch"
            elseif fieldTokens["Spider Field"] then
              target = "Spider Field"
            else
              target = "Dandelion Field"
            end
          end
          if Atlas.State.Quests.Current ~= item then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting", isGoo and "goo" or "white pollen", "in", target, "(" .. titleStr .. ")")
            Atlas.Movement.GetFieldAtPos(target, true)
            Atlas.State.Quests.Current = item
          end
          if isGoo and cfg.goomethod == "Gumdrops" then
            ctx.Gumdrops = true
          end
          return "farm"
        elseif item.Type2 == "Any" then
          local target = Atlas.State.CurrentField
          if not (type(target) == "string" and fieldTokens[target] and not isFieldBlockedByBoss(target)) then
            target = (type(cfg.bestwhitefield) == "string" and fieldTokens[cfg.bestwhitefield] and not isFieldBlockedByBoss(cfg.bestwhitefield) and cfg.bestwhitefield)
              or (fieldTokens["Dandelion Field"] and "Dandelion Field")
              or next(fieldTokens)
          end
          if target then
            if Atlas.State.Quests.Current ~= item then
              Atlas.UI.Console.status(true, "Auto Quest: Collecting", isGoo and "goo" or "pollen", "in", target, "(" .. titleStr .. ")")
              Atlas.Movement.GetFieldAtPos(target, true)
              Atlas.State.Quests.Current = item
            end
            if isGoo and cfg.goomethod == "Gumdrops" then
              ctx.Gumdrops = true
            end
            return "farm"
          end
        elseif isGoo and cfg.goomethod == "Gumdrops" then
          ctx.Gumdrops = true
        end
      elseif tType == "Duped" then
        if item.Field and not isFieldBlockedByBoss(item.Field) then
          if Atlas.State.Quests.Current ~= item then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting duped tokens in " .. item.Field .. " (" .. titleStr .. ")")
            Atlas.Movement.GetFieldAtPos(item.Field, true)
            Atlas.State.Quests.Current = item
          end
          Atlas.State.Quests.tasks.dupedtokens = true
          return "farm"
        end
      elseif tType == "Blooms" then
        if item.Field then
          if not isFieldBlockedByBoss(item.Field) then
            if Atlas.State.Quests.Current ~= item then
              Atlas.UI.Console.status(true, "Auto Quest: Collecting petals in", item.Field, "(" .. titleStr .. ")")
              Atlas.Movement.GetFieldAtPos(item.Field, true)
              Atlas.State.Quests.Current = item
            end
            if cfg.nearblooms then
              Atlas.State.Quests.tasks.blooms = true
            end
            Atlas.State.Quests.tasks.petals = true
            return "farm"
          end
        elseif item.Color then
          local candidates = Atlas.State.Quests.petalfields[item.Color]
          if type(candidates) == "table" then
            local chosenField = nil
            for _, fName in ipairs(candidates) do
              if fieldTokens[fName] and not isFieldBlockedByBoss(fName) then
                chosenField = fName
                break
              end
            end
            if chosenField then
              if Atlas.State.Quests.Current ~= item then
                Atlas.UI.Console.status(true, "Auto Quest: Collecting", string.lower(tostring(item.Color)) .. " petals in", chosenField, "(" .. titleStr .. ")")
                Atlas.Movement.GetFieldAtPos(chosenField, true)
                Atlas.State.Quests.Current = item
              end
              if cfg.nearblooms then
                Atlas.State.Quests.tasks.blooms = true
              end
              Atlas.State.Quests.tasks.petals = true
              return "farm"
            end
          end
        end
      end
    end
  end

  Atlas.TaskManager:Add("quests", task_Quests, nil, "quests")
end

return M
