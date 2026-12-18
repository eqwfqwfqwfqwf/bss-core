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
      "Sticker-Seeker",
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

  Atlas.State.Quests.Dialog = function(ctx, dialogGui, opts)
    if type(dialogGui) == "table" and dialogGui.Visible == nil and opts == nil then
      opts = dialogGui
      dialogGui = (Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog)
        or (Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
          and Atlas.Player.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
          and Atlas.Player.LocalPlayer.PlayerGui.ScreenGui:FindFirstChild("NPC"))
        or nil
    end
    if not dialogGui then
      return false
    end
    local allowGiveTranslator = (type(opts) == "table" and opts.allowGiveTranslator == true)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local cam = pg and pg:FindFirstChild("Camera")
    local ctrls = cam and cam:FindFirstChild("Controllers")
    local npcCtrl = ctrls and ctrls:FindFirstChild("NPC")
    local incDialogue = npcCtrl and npcCtrl:FindFirstChild("IncrementDialogue")
    local optFrame = dialogGui:FindFirstChild("OptionFrame")
    local textBox = dialogGui:FindFirstChild("TextBox")
    local dlgStart = os.clock()
    local lastText = (textBox and type(textBox.Text) == "string") and textBox.Text or ""
    local lastProgressAt = dlgStart
    local lastOptVis = (optFrame and optFrame.Visible == true) or false

    local rbcAt = Atlas.State.Quests.rbc
    local isRbc = (type(rbcAt) == "number") and ((os.clock() - rbcAt) < 3.0)
    if isRbc then
      Atlas.State.Quests.rbc = nil
    end
    local wantCancel = false

    local function isDangerousOptionText(txt)
      if type(txt) ~= "string" then
        return false
      end
      local low = string.lower(txt)
      if string.find(low, "present", 1, true) then
        return true
      end
      if string.find(low, "translator", 1, true) and not allowGiveTranslator then
        return true
      end
      if string.find(low, "spirit petal", 1, true) or string.find(low, "give petal", 1, true) or string.find(low, "star treat", 1, true) then
        return true
      end
      return false
    end

    if isRbc then
      local tb = textBox or dialogGui:FindFirstChild("TextBox")
      local waitStart = os.clock()
      local matchedRbc = false
      while (os.clock() - waitStart) < 1.5 and dialogGui.Visible do
        local tbTxt = (tb and type(tb.Text) == "string") and tb.Text or ""
        if string.find(tbTxt, "BEEP", 1, true) or string.find(tbTxt, "Welcome User", 1, true) then
          matchedRbc = true
          break
        end
        if optFrame and optFrame.Visible then
          matchedRbc = true
          break
        end
        Atlas.Services.RunService.Heartbeat:Wait()
      end
      if not matchedRbc then
        isRbc = false
        wantCancel = true
      end
    end

    while (os.clock() - dlgStart) <= 60 do
      if not (Atlas.Player and Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
        return false
      end
      if not dialogGui.Visible then
        if Atlas.State.Quests and type(Atlas.State.Quests.ResetNpcBackoff) == "function" then
          pcall(Atlas.State.Quests.ResetNpcBackoff)
        end
        if Atlas.Features and type(Atlas.Features.WakePlanters) == "function" then
          pcall(Atlas.Features.WakePlanters)
        end
        return true
      end
      Atlas.Services.RunService.Heartbeat:Wait()
      if ctx and ctx.cancelled then
        return true
      end
      local nowDlg = os.clock()
      local curTxt = (textBox and type(textBox.Text) == "string") and textBox.Text or ""
      local curOptVis = (optFrame and optFrame.Visible == true) or false
      if curTxt ~= lastText or curOptVis ~= lastOptVis then
        lastText = curTxt
        lastOptVis = curOptVis
        lastProgressAt = nowDlg
      elseif not curOptVis and (nowDlg - lastProgressAt) >= 5.0 then
        break
      end
      if optFrame and optFrame.Visible then
        local btn = nil
        local opt1 = optFrame:FindFirstChild("Option1")
        local opt2 = optFrame:FindFirstChild("Option2")
        local opt3 = optFrame:FindFirstChild("Option3")
        if isRbc then
          btn = opt1
          if btn and type(btn.Text) == "string" and isDangerousOptionText(btn.Text) and opt2 and opt2.Visible then
            btn = opt2
          end
        else
          local okCh, children = pcall(optFrame.GetChildren, optFrame)
          local cancelBtn, talkBtn, nonPresentBtn, translatorBtn = nil, nil, nil, nil
          if okCh and type(children) == "table" then
            for _, item in ipairs(children) do
              if item:IsA("TextButton") and item.Visible and type(item.Text) == "string" then
                local txt = item.Text
                local txtLow = string.lower(txt)
                local isCanc = string.find(txtLow, "cancel", 1, true) ~= nil
                  or string.find(txtLow, "nevermind", 1, true) ~= nil
                  or string.find(txtLow, "no thanks", 1, true) ~= nil
                local isTrans = string.find(txtLow, "translator", 1, true) ~= nil
                local isDang = isDangerousOptionText(txt)
                if isCanc then
                  cancelBtn = cancelBtn or item
                elseif allowGiveTranslator and isTrans then
                  translatorBtn = translatorBtn or item
                elseif not isDang then
                  if string.find(txtLow, "talk", 1, true) or string.find(txtLow, "quest", 1, true)
                    or string.find(txtLow, "accept", 1, true) or string.find(txtLow, "yes", 1, true)
                    or string.find(txtLow, "sure", 1, true) then
                    talkBtn = talkBtn or item
                  else
                    nonPresentBtn = nonPresentBtn or item
                  end
                end
              end
            end
          end
          if wantCancel and cancelBtn then
            btn = cancelBtn
          elseif allowGiveTranslator and translatorBtn then
            btn = translatorBtn
          else
            btn = talkBtn or nonPresentBtn or cancelBtn
            if not btn then
              for _, candOpt in ipairs({ opt3, opt2, opt1 }) do
                if candOpt and candOpt.Visible and not isDangerousOptionText(candOpt.Text) then
                  btn = candOpt
                  break
                end
              end
            end
          end
        end
        if not btn then
          return false
        end
        lastProgressAt = os.clock()
        if Atlas.Runtime and Atlas.Runtime.clickButton then
          pcall(Atlas.Runtime.clickButton, btn, optFrame, 0.12)
        elseif Atlas.Runtime and Atlas.Runtime.fireSignal and btn.MouseButton1Click then
          pcall(Atlas.Runtime.fireSignal, btn.MouseButton1Click)
        else
          return false
        end
      else
        if incDialogue then
          if Atlas.Runtime and Atlas.Runtime.invokeAsClient then
            Atlas.Runtime.invokeAsClient(incDialogue.Invoke, incDialogue)
          else
            pcall(incDialogue.Invoke, incDialogue)
          end
        else
          local overlayBtn = dialogGui:FindFirstChild("ButtonOverlay") or dialogGui:FindFirstChild("TextButton", true)
          if overlayBtn and Atlas.Runtime and Atlas.Runtime.clickButton then
            pcall(Atlas.Runtime.clickButton, overlayBtn, nil, 0.06)
            task.wait(0.08)
          else
            task.wait(0.5)
            return false
          end
        end
      end
    end
    if dialogGui and dialogGui.Visible and optFrame and optFrame.Visible then
      local okCh, children = pcall(optFrame.GetChildren, optFrame)
      if okCh and type(children) == "table" then
        for _, item in ipairs(children) do
          if item:IsA("TextButton") and item.Visible and type(item.Text) == "string" then
            local low = string.lower(item.Text)
            if string.find(low, "cancel", 1, true) or string.find(low, "nevermind", 1, true) or string.find(low, "no thanks", 1, true) then
              if Atlas.Runtime and Atlas.Runtime.clickButton then
                pcall(Atlas.Runtime.clickButton, item, optFrame, 0.12)
              end
              break
            end
          end
        end
      end
    end
    if dialogGui and dialogGui.Visible then
      task.wait(1.0)
    end
    local closedOk = (not dialogGui) or (not dialogGui.Visible)
    if closedOk then
      if Atlas.State.Quests and type(Atlas.State.Quests.ResetNpcBackoff) == "function" then
        pcall(Atlas.State.Quests.ResetNpcBackoff)
      end
      if Atlas.Features and type(Atlas.Features.WakePlanters) == "function" then
        pcall(Atlas.Features.WakePlanters)
      end
    end
    return closedOk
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
    local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}
    local farmList = {}
    local prioList = {}
    local planterList = {}
    local puffList = {}
    local specialNeeds = {
      needWindy = false,
      needSprout = false,
      needMondo = false,
      needMM = false,
      needAnt = false,
      needPuffshrooms = false,
      needShareBeans = false,
    }
    local FRUIT_TOKEN_FIELDS = {
      SunflowerSeed = { fields = { "Sunflower Field" }, icon = "1952682401" },
      Blueberry = { fields = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field" }, icon = "2028453802" },
      Strawberry = { fields = { "Pepper Patch", "Rose Field", "Strawberry Field" }, icon = "1952740625" },
      Pineapple = { fields = { "Pineapple Patch" }, icon = "1952796032" },
      Coconut = { fields = { "Coconut Field" }, icon = "3012679515" },
    }
    local ABILITY_TOKEN_ICONS = {
      inspire = { "2000457501" },
      tokenlink = { "1629547638" },
      ["token link"] = { "1629547638" },
      focus = { "1629649299" },
      haste = { "65867881" },
      melody = { "253828517" },
      ["baby love"] = { "1472256444" },
      ["red boost"] = { "1442859163" },
      ["blue boost"] = { "1442863423" },
      boost = { "1442859163", "1442863423" },
      ["red bomb"] = { "1442764904" },
      ["blue bomb"] = { "1442725244" },
      ["buzz bomb"] = { "1442700745" },
      bomb = { "1442764904", "1442725244", "1442700745" },
      mark = { "2499514197", "2499540966", "2676671613" },
      precision = { "8173559749" },
      ["target practice"] = { "8173559749" },
      rage = { "1471849394" },
    }
    local function extractIconDigits(rawIcon)
      if type(rawIcon) ~= "string" then return nil end
      return string.match(rawIcon, "(%d+)")
    end
    local function resolveFruitInfo(tagLow, descLow)
      local fKey = nil
      if tagLow == "sunflowerseed" or string.find(descLow, "sunflower seed", 1, true) then
        fKey = "SunflowerSeed"
      elseif tagLow == "blueberry" or string.find(descLow, "blueberr", 1, true) then
        fKey = "Blueberry"
      elseif tagLow == "strawberry" or string.find(descLow, "strawberr", 1, true) then
        fKey = "Strawberry"
      elseif tagLow == "pineapple" or string.find(descLow, "pineapple", 1, true) then
        fKey = "Pineapple"
      elseif tagLow == "coconut" or string.find(descLow, "coconut", 1, true) then
        fKey = "Coconut"
      end
      if not fKey then return nil end
      local spec = FRUIT_TOKEN_FIELDS[fKey]
      local icons = {}
      if spec.icon then icons[spec.icon] = true end
      local eggDef = Atlas.Modules and Atlas.Modules.EggTypes and Atlas.Modules.EggTypes[fKey]
      local liveId = eggDef and extractIconDigits(eggDef.Icon)
      if liveId then icons[liveId] = true end
      local chosenF = nil
      for _, fCand in ipairs(spec.fields) do
        if fieldTokens[fCand] then
          chosenF = fCand
          break
        end
      end
      return fKey, chosenF, icons
    end
    local function resolveAbilityIcons(tagLow, descLow)
      local icons = nil
      local function addIds(list)
        if type(list) ~= "table" then return end
        icons = icons or {}
        for _, id in ipairs(list) do icons[id] = true end
      end
      for k, idList in pairs(ABILITY_TOKEN_ICONS) do
        if tagLow == k or string.find(descLow, k, 1, true) then
          addIds(idList)
        end
      end
      return icons
    end
    local function resolveItemTokenIcon(rawTag)
      if type(rawTag) ~= "string" or #rawTag == 0 then
        return nil
      end
      local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
      if type(eggTypes) ~= "table" then
        return nil
      end
      local direct = eggTypes[rawTag]
      if type(direct) == "table" and type(direct.Icon) == "string" then
        return extractIconDigits(direct.Icon)
      end
      local normTag = string.lower((string.gsub(rawTag, "[^%w]", "")))
      if #normTag == 0 then
        return nil
      end
      for ek, def in pairs(eggTypes) do
        if type(ek) == "string" and type(def) == "table" and type(def.Icon) == "string" then
          local normKey = string.lower((string.gsub(ek, "[^%w]", "")))
          local normName = type(def.Name) == "string" and string.lower((string.gsub(def.Name, "[^%w]", ""))) or ""
          if normKey == normTag or normName == normTag then
            return extractIconDigits(def.Icon)
          end
        end
      end
      return nil
    end

    local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
    local qMod = Atlas.Modules and Atlas.Modules.Quests
    local activeQuests = (okStats and type(stats) == "table" and type(stats.Quests) == "table") and stats.Quests.Active or nil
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
                  local NON_FARMABLE_TOKEN_TAGS = {
                    ["Duped Ability"] = true,
                    ["Rage"] = true,
                    ["Wild Windy Bee"] = true,
                    ["Sprout"] = true,
                    ["Sticker"] = true,
                    ["Memory Match"] = true,
                    ["Fireflies"] = true,
                    ["Mondo Chick"] = true,
                    ["Festive Gift"] = true,
                    ["Meteor"] = true,
                    ["Ant"] = true,
                    ["Puffshroom"] = true,
                    ["Puffshrooms"] = true,
                  }
                  local taskType = nil
                  local tt = tDef.Type
                  if cfg.pollen and tt == "Collect Pollen" then
                    taskType = "Farm"
                  elseif cfg.goo and tt == "Collect Goo" then
                    taskType = "Goo"
                  elseif cfg.ants and tt == "Defeat Monsters" and beeCount >= 20 and hasAntMonster(tDef) then
                    taskType = "Ant"
                  elseif cfg.mobs and tt == "Defeat Monsters" and not hasAntMonster(tDef) then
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
                  elseif (cfg.feedbees or cfg.items) and tt == "Use Items" and tDef.Item ~= "RoyalJelly" then
                    taskType = "Items"
                  elseif cfg.levelbees and tt == "Have Bees" and tDef.Level then
                    taskType = "Level"
                  elseif cfg.planters and tt == "Collect Tokens" and type(tDef.Tag) == "string" and string.find(tDef.Tag, "Planter", 1, true) then
                    taskType = "Planter Tokens"
                  elseif cfg.planters and tt == "Collect Items" and tDef.Source == "Planter" then
                    taskType = "Planter Items"
                  elseif cfg.planters and tt == "Collect Nectar" and tDef.NectarType then
                    taskType = "Planter Nectar"
                  elseif cfg.pollen and tt == "Collect Tokens"
                    and not (type(tDef.Tag) == "string" and (NON_FARMABLE_TOKEN_TAGS[tDef.Tag] or string.find(tDef.Tag, "Planter", 1, true) or string.find(tDef.Tag, "Windy", 1, true) or string.find(tDef.Tag, "Sprout", 1, true) or string.find(tDef.Tag, "Sticker", 1, true) or string.find(tDef.Tag, "Puffshroom", 1, true))) then
                    taskType = "Tokens"
                  elseif cfg.pollen and tt == "Pop Bubbles" then
                    taskType = "Bubbles"
                  elseif cfg.pollen and (tt == "Spawn Flames" or tt == "Collect Flames") then
                    taskType = "Flames"
                  end

                  -- Track special non-farmable event quest needs so QuestDirector / Combat / Sprouts / MM react instead of dropping them
                  do
                    local spTagLow = string.lower(tostring(tDef.Tag or tDef.Source or tDef.TokenType or ""))
                    local spDescLow = string.lower(tostring(type(tDef.Description) == "string" and tDef.Description or ""))
                    if (tt == "Collect Tokens" and (string.find(spTagLow, "windy", 1, true) or string.find(spDescLow, "windy bee", 1, true)))
                      or (tt == "Defeat Monsters" and (tDef.MonsterType == "Windy Bee" or tDef.MonsterType == "Wild Windy Bee")) then
                      specialNeeds.needWindy = true
                    end
                    if tt == "Collect Tokens" and (string.find(spTagLow, "sprout", 1, true) or string.find(spDescLow, "from sprout", 1, true)) then
                      specialNeeds.needSprout = true
                    end
                    if (tt == "Collect Tokens" and (string.find(spTagLow, "mondo", 1, true) or string.find(spDescLow, "mondo chick", 1, true)))
                      or (tt == "Defeat Monsters" and tDef.MonsterType == "Mondo Chick") then
                      specialNeeds.needMondo = true
                    end
                    if tt == "Match Pairs" or (tt == "Collect Tokens" and string.find(spTagLow, "memory match", 1, true)) then
                      specialNeeds.needMM = true
                    end
                    if taskType == "Ant" or tDef.Zone == "Ant Field" then
                      specialNeeds.needAnt = true
                    end
                    if taskType == "Puffshrooms" or (tt == "Collect Tokens" and string.find(spTagLow, "puffshroom", 1, true)) then
                      specialNeeds.needPuffshrooms = true
                    end
                    if tt == "Share Jelly Beans" then
                      specialNeeds.needShareBeans = true
                    end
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
                      TaskIdx = taskIdx,
                    }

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
                    local numRem = numAmt and math.max(1, math.ceil(numAmt - numProg)) or 1

                    if taskType == "Farm" or taskType == "Goo" or taskType == "Tokens" or taskType == "Bubbles" or taskType == "Flames" then
                      if tDef.Zone == "Ant Field" and cfg.ants and beeCount >= 20 then
                        entry.Type = "Ant"
                        table.insert(prioList, entry)
                      else
                        if cfg.tools and type(tDef.Tag) == "string" and table.find(Atlas.State.Quests.tools, tDef.Tag) then
                          entry.Tool = tDef.Tag
                        end
                        if taskType == "Tokens" then
                          entry.TokenTag = type(tDef.Tag) == "string" and tDef.Tag
                            or (type(tDef.Source) == "string" and tDef.Source)
                            or (type(tDef.TokenType) == "string" and tDef.TokenType)
                            or nil
                          local tagLow = string.lower(tostring(entry.TokenTag or ""))
                          local descLow = string.lower(tostring(desc or ""))
                          if entry.TokenTag == "Honey" or string.find(descLow, "honey token", 1, true) then
                            entry.NeedHoneyToken = true
                          end
                          if entry.TokenTag == "Mark" or string.find(descLow, "mark", 1, true) then
                            entry.NeedMarks = true
                          end
                          if tagLow == "sparkles" or tagLow == "sparkle" or string.find(descLow, "sparkle", 1, true) then
                            entry.NeedSparkles = true
                          elseif tagLow == "leaves" or tagLow == "leaf" or string.find(descLow, "from leaves", 1, true) or string.find(descLow, "leaf", 1, true) then
                            entry.NeedLeaves = true
                          end
                          local fKey, fField, fIcons = resolveFruitInfo(tagLow, descLow)
                          if fKey then
                            entry.Fruit = fKey
                            entry.NeedLeaves = true
                            entry.TokenIcons = fIcons
                            if not tDef.Zone and fField then
                              entry.FruitField = fField
                            end
                          end
                          local abIcons = resolveAbilityIcons(tagLow, descLow)
                          if abIcons then
                            entry.TokenIcons = entry.TokenIcons or {}
                            for aid in pairs(abIcons) do
                              entry.TokenIcons[aid] = true
                            end
                          end
                          if not fKey and entry.TokenTag then
                            local itemIconId = resolveItemTokenIcon(entry.TokenTag)
                            if itemIconId then
                              entry.TokenIcons = entry.TokenIcons or {}
                              entry.TokenIcons[itemIconId] = true
                              entry.NeedLeaves = true
                            end
                          end
                          if not entry.TokenTag and not entry.NeedMarks and not entry.TokenIcons then
                            entry.NeedGenericTokens = true
                          end
                        elseif taskType == "Bubbles" then
                          entry.NeedBubbles = true
                        elseif taskType == "Flames" then
                          entry.NeedFlames = true
                        end
                        if tDef.Zone and fieldTokens[tDef.Zone] then
                          entry.Type2 = "Field"
                          entry.Field = tDef.Zone
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        elseif not tDef.Zone and entry.FruitField and fieldTokens[entry.FruitField] then
                          entry.Type2 = "Field"
                          entry.Field = entry.FruitField
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        elseif not tDef.Zone and tDef.Color then
                          entry.Type2 = "Color"
                          entry.Color = tDef.Color
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        elseif not tDef.Zone then
                          entry.Type2 = "Any"
                          entry.Amount = amt
                          entry.Progress = numProg
                          entry.NPC = qDef.NPC
                          table.insert(farmList, entry)
                        end
                      end
                    elseif taskType == "Donate" or taskType == "Craft" or taskType == "Share" or taskType == "RJ" or taskType == "Items" or taskType == "Level" then
                      entry.Item = tDef.Item
                      entry.Ingredient = tDef.Ingredient
                      entry.Tag = tDef.Tag
                      entry.Recipe = tDef.Recipe
                      entry.Level = tonumber(tDef.Level) or tonumber(string.match(desc, "Level (%d+)"))
                      entry.BeeType = type(tDef.BeeType) == "string" and tDef.BeeType or nil
                      entry.BeeColor = type(tDef.Color) == "string" and tDef.Color or (type(tDef.BeeColor) == "string" and tDef.BeeColor or nil)
                      entry.Amount = numAmt
                      entry.Progress = numProg
                      entry.Remaining = numRem
                      entry.NPC = qDef.NPC
                      table.insert(prioList, entry)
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
                      entry.Rarity = tDef.Rarity
                      entry.MinLevel = tonumber(tDef.MinLevel or tDef.Level)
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
                      if subCnt > 0 then
                        if fieldTokens[pField] then
                          entry.Field = pField
                          table.insert(planterList, entry)
                        end
                      else
                        if tDef.Tag ~= "Planter" then
                          entry.Planter = (tDef.Tag == "Planter Of Plenty") and "The Planter Of Plenty" or tDef.Tag
                        end
                        table.insert(planterList, entry)
                      end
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

    self.specialNeeds = specialNeeds
    local qdEnabled = Atlas.Config and ((Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) or (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled))
    if qdEnabled and Atlas.Features and Atlas.Features.QuestDirector and Atlas.Features.QuestDirector.OrderQuestList then
      local qd = Atlas.Features.QuestDirector
      local curSnap = (qd.GetSnapshot and qd.GetSnapshot()) or Atlas.State.QuestDirector
      local translatorsOwned = 0
      if type(stats) == "table" then
        if type(stats.Eggs) == "table" and tonumber(stats.Eggs.Translator) then
          translatorsOwned = tonumber(stats.Eggs.Translator) or 0
        end
        if type(stats.NPCs) == "table" then
          for _, nKey in ipairs({ "Bucko Bee", "Riley Bee", "Stick Bug" }) do
            if stats.NPCs[nKey] then translatorsOwned = translatorsOwned + 1 end
          end
        end
      end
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
            local doBeesmas = (apCfg and apCfg.enabled) and ((apCfg.do_beesmas == true) and (Atlas.State.IsBeesmas == true))
              or (cfg.xmas == true)
            local scanNow = qd.Scan(stNow, { do_beesmas = doBeesmas, checkAutoQuestCfg = cfg })
            if scanNow and type(scanNow.needs) == "table" then
              for nk, nv in pairs(specialNeeds) do
                if nv == true then scanNow.needs[nk] = true end
              end
            end
            local snapNew = qd.ScoreFields(scanNow, {
              stage = (dir and dir.stage) or 1,
              beeCount = beeCount,
              color = col,
              mode = (dir and dir.mode) or "QUEST_SYNERGY",
              stats = stNow,
              progCfg = apCfg,
              do_beesmas = doBeesmas,
              farmSnail = apCfg and apCfg.farm_snail == true,
              wantedFruits = dir and dir.wantedFruits or nil,
              translators = translatorsOwned,
            })
            if snapNew and qd.ResolveBestColorFields and type(cfg) == "table" then
              local bF, rF, wF = qd.ResolveBestColorFields(snapNew, beeCount, col)
              if bF and (not cfg.bestbluefield or cfg.bestbluefield == "Stump Field" or (apCfg and apCfg.enabled)) then cfg.bestbluefield = bF end
              if rF and (not cfg.bestredfield or (apCfg and apCfg.enabled)) then cfg.bestredfield = rF end
              if wF and (not cfg.bestwhitefield or (apCfg and apCfg.enabled)) then cfg.bestwhitefield = wF end
            end
          end
        end)
      end
      if specialNeeds.needWindy and Atlas.State and Atlas.State.Timers and type(Atlas.State.Timers.windy) == "function" then
        pcall(Atlas.State.Timers.windy, true)
      end
      qd.OrderQuestList(farmList, cfg, { translators = translatorsOwned })
    else
      local function lookupBearPrio(bpMap, npcName)
        if type(bpMap) ~= "table" or type(npcName) ~= "string" then
          return nil
        end
        local direct = bpMap[npcName]
        if direct then
          return direct
        end
        if string.find(npcName, "Bee Bear", 1, true) then
          return bpMap["Bee Bear"]
        end
        if string.find(npcName, "Gummy Bear", 1, true) then
          return bpMap["Gummy Bear"]
        end
        return nil
      end
      table.sort(farmList, function(a, b)
        local aDuped = (a.Type == "Duped")
        local bDuped = (b.Type == "Duped")
        if aDuped ~= bDuped then
          return aDuped
        end
        if self.Current then
          local function matchesCurrent(item)
            if item.Title ~= self.Current.Title then
              return false
            end
            if item.TaskIdx ~= nil and self.Current.TaskIdx ~= nil then
              return item.TaskIdx == self.Current.TaskIdx
            end
            return item.Description == self.Current.Description and item.Field == self.Current.Field and item.Color == self.Current.Color
          end
          local aCur = matchesCurrent(a)
          local bCur = matchesCurrent(b)
          if aCur ~= bCur then
            return aCur
          end
        end
        local sa, sb = 0, 0
        if cfg.bearpriority and type(cfg.bearpriority2) == "table" then
          local ba = lookupBearPrio(cfg.bearpriority2, a.NPC)
          if type(ba) == "table" and ba[1] and type(ba[2]) == "number" then
            sa = sa + (maxBearPrio + 1 - ba[2]) * 100
          end
          local bb = lookupBearPrio(cfg.bearpriority2, b.NPC)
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
        elseif a.Type == "Tokens" then
          sa = sa - 2
        end
        if b.Type == "Duped" then
          sb = sb + 20
        elseif b.Type2 == "Field" then
          sb = sb + 2
        elseif b.Type2 == "Color" then
          sb = sb + 1
        elseif b.Type == "Tokens" then
          sb = sb - 2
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
        local na = tonumber(a.Amount) or math.huge
        local nb = tonumber(b.Amount) or math.huge
        if na ~= nb then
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
  local npcLastPhaseSig = {}
  local lastGateRefreshAt = 0
  local lastGateBeeCount = -1

  Atlas.State.Quests.ResetNpcBackoff = function(npcName)
    if type(npcName) == "string" and npcName ~= "" then
      npcFailUntil[npcName] = nil
      npcLastPhaseSig[npcName] = nil
    else
      table.clear(npcFailUntil)
      table.clear(npcLastPhaseSig)
    end
  end

  local function computeNpcPhaseSig(npcName, questTitle, phase, stats)
    local qTbl = type(stats) == "table" and type(stats.Quests) == "table" and stats.Quests or nil
    local activeList = qTbl and type(qTbl.Active) == "table" and qTbl.Active or nil
    local compList = qTbl and type(qTbl.Completed) == "table" and qTbl.Completed or nil
    local activeForNpc = ""
    if activeList then
      local qTypes = Atlas.Modules and Atlas.Modules.QuestTypes
      for _, aq in ipairs(activeList) do
        local qn = type(aq) == "table" and aq.Name or nil
        local qd = qn and type(qTypes) == "table" and qTypes[qn] or nil
        if type(qd) == "table" and qd.NPC == npcName then
          activeForNpc = tostring(qn)
          break
        end
      end
    end
    local compCnt = 0
    if compList then
      for _ in pairs(compList) do compCnt = compCnt + 1 end
    end
    local actCnt = activeList and #activeList or 0
    return tostring(questTitle or "") .. "|" .. tostring(phase or "") .. "|" .. activeForNpc .. "|" .. tostring(actCnt) .. ":" .. tostring(compCnt)
  end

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
          if npcName == "Black Bear" and ev.Type == "Repeat Quest"
            and Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and not Atlas.Config.autoquest.blackbear2 then
            return nil, nil
          end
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
    local phaseSig = computeNpcPhaseSig(npcName, questTitle, phase, stats)
    local prevSig = npcLastPhaseSig[npcName]
    if prevSig and prevSig.sig == phaseSig then
      local fails = math.max(1, prevSig.fails or 1)
      local backoffSec = (fails == 1 and 30) or (fails == 2 and 120) or (fails == 3 and 300) or 600
      if (nowClk - prevSig.at) < backoffSec then
        npcFailUntil[npcName] = prevSig.at + backoffSec
        return nil
      end
    end
    if questTitle then
      local verb = (phase == "Start") and "Starting" or "Claiming"
      Atlas.UI.Console.status(nil, "Auto Quest:", verb, questTitle, "from", npcName)
    else
      Atlas.UI.Console.status(nil, "Auto Quest: Claiming", npcName)
    end
    if not Atlas.Movement.WalkTo(ctx, platform.Position, npcName) then
      if ctx and ctx.cancelled then
        return true
      end
      npcFailUntil[npcName] = os.clock() + 30
      if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
        pcall(Atlas.Telemetry.Emit, "quest_claim_fail", "warn", { npc = tostring(npcName), reason = "path_failed" }, "qclaim:" .. tostring(npcName))
      end
      return nil
    end
    pcall(Atlas.ClientStatCache, Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, model)
    local t0 = os.clock()
    local function resolveDialog()
      local d = Atlas.State and Atlas.State.GuiRefs and Atlas.State.GuiRefs.Dialog
      if d and d.Parent then
        return d
      end
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local pg = lp and lp:FindFirstChild("PlayerGui")
      local sg = pg and pg:FindFirstChild("ScreenGui")
      d = sg and sg:FindFirstChild("NPC")
      if d and Atlas.State and Atlas.State.GuiRefs then
        Atlas.State.GuiRefs.Dialog = d
      end
      return d
    end
    local dlg = resolveDialog()
    while not (ctx and ctx.cancelled) and (not dlg or not dlg.Visible) and (os.clock() - t0) < 2 do
      Atlas.Services.RunService.Heartbeat:Wait()
      dlg = resolveDialog()
    end
    if (ctx and ctx.cancelled) or (dlg and dlg.Visible) then
      npcFailUntil[npcName] = nil
      if dlg and dlg.Visible then
        local nextFails = (prevSig and prevSig.sig == phaseSig) and ((prevSig.fails or 0) + 1) or 1
        npcLastPhaseSig[npcName] = { sig = phaseSig, at = os.clock(), fails = nextFails }
        if nextFails >= 2 and Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
          pcall(Atlas.Telemetry.Emit, "quest_dialog_stalled", "warn", {
            npc = tostring(npcName),
            fails = nextFails,
            phaseSig = tostring(phaseSig),
          }, "qstalled_dlg:" .. tostring(npcName))
        end
      end
      task.wait(0.2)
      return true
    end
    npcFailUntil[npcName] = os.clock() + 30
    Atlas.UI.Console.error("Failed to open", npcName, "dialog")
    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
      pcall(Atlas.Telemetry.Emit, "quest_dialog_fail", "warn", { npc = tostring(npcName), reason = "dialog_not_visible" }, "qdlg:" .. tostring(npcName))
    end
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
    local nowG = os.clock()
    if lastGateRefreshAt == 0 or (nowG - lastGateRefreshAt) >= 60 or lastGateBeeCount ~= beeCount then
      local helpers = Atlas.Features and Atlas.Features.ProgHelpers
      if helpers and type(helpers.refreshGates) == "function" then
        pcall(helpers.refreshGates, stats)
        gates = (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates) or gates
      end
      lastGateRefreshAt = nowG
      lastGateBeeCount = beeCount
    end

    for bearName, enabled in pairs(claimCfg) do
      if enabled then
        if bearName == "Bee Bear" then
          if (npcFailUntil["Bee Bear"] or 0) <= nowG then
            local bbKey = resolveBeeBearKey()
            if bbKey then
              if tryClaimNpc(ctx, stats, bbKey) then
                return true
              end
            else
              npcFailUntil["Bee Bear"] = nowG + 60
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
          elseif bearName == "Polar Bear" then
            canReach = (beeCount >= 15)
          elseif bearName == "Honey Bee" then
            if beeCount >= 15 and (npcFailUntil["Honey Bee"] or 0) <= nowG then
              local npcTypes = Atlas.Modules and Atlas.Modules.NPCTypes
              local hbDef = type(npcTypes) == "table" and npcTypes["Honey Bee"] or nil
              local hasHoneyEq = (Atlas.Features and Atlas.Features.IsGearEquipped and Atlas.Features.IsGearEquipped("Honey Mask"))
                or (type(stats.EquippedAccessories) == "table" and stats.EquippedAccessories.Hat == "Honey Mask")
              local hbTitle, hbPhase = nil, nil
              if type(hbDef) == "table" then
                hbTitle, hbPhase = getQuestDisplayAndPhase("Honey Bee", hbDef, stats)
                if not hbPhase and not hasHoneyEq then
                  -- Probe with a shallow copy wearing Honey Mask in case GetNextEventPhase gates on Hat,
                  -- while STILL returning nil when Honey Bee has no available/completable quest!
                  local probeStats = {}
                  for sk, sv in pairs(stats) do probeStats[sk] = sv end
                  local probeEq = {}
                  if type(stats.EquippedAccessories) == "table" then
                    for ek, ev in pairs(stats.EquippedAccessories) do probeEq[ek] = ev end
                  end
                  probeEq.Hat = "Honey Mask"
                  probeStats.EquippedAccessories = probeEq
                  hbTitle, hbPhase = getQuestDisplayAndPhase("Honey Bee", hbDef, probeStats)
                end
              end
              if hbPhase then
                local hbSig = computeNpcPhaseSig("Honey Bee", hbTitle, hbPhase, stats)
                local prevHbSig = npcLastPhaseSig["Honey Bee"]
                local hbOnBackoff = false
                if prevHbSig and prevHbSig.sig == hbSig then
                  local fCnt = math.max(1, prevHbSig.fails or 1)
                  local bSec = (fCnt == 1 and 30) or (fCnt == 2 and 120) or (fCnt == 3 and 300) or 600
                  if (nowG - prevHbSig.at) < bSec then
                    hbOnBackoff = true
                  end
                end
                if not hbOnBackoff then
                  if hasHoneyEq then
                    canReach = true
                  elseif Atlas.Features and Atlas.Features.OwnsGear and Atlas.Features.OwnsGear("Honey Mask")
                    and not (Atlas.Features.IsGearOnBackoff and Atlas.Features.IsGearOnBackoff("Honey Mask"))
                    and type(Atlas.Features.EquipGear) == "function" then
                    local eqFailed = Atlas.Features.EquipGear(ctx, "Honey Mask")
                    if ctx and ctx.cancelled then
                      return true
                    end
                    if not eqFailed then
                      canReach = true
                      local okFresh, freshSt = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
                      if okFresh and type(freshSt) == "table" then
                        stats = freshSt
                      end
                      if type(stats.EquippedAccessories) ~= "table" or stats.EquippedAccessories.Hat ~= "Honey Mask" then
                        local patched = {}
                        for sk, sv in pairs(stats) do patched[sk] = sv end
                        local eqCopy = {}
                        if type(stats.EquippedAccessories) == "table" then
                          for ek, ev in pairs(stats.EquippedAccessories) do eqCopy[ek] = ev end
                        end
                        eqCopy.Hat = "Honey Mask"
                        patched.EquippedAccessories = eqCopy
                        stats = patched
                      end
                    end
                  end
                end
              end
            end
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
    ["Blueberry Dispenser"] = 0,
    ["Red Cannon"] = 0,
    ["Yellow Cannon"] = 10,
    Samovar = 10,
    ["Snow Machine"] = 10,
    ["Treat Dispenser"] = 10,
    ["Memory Match"] = 10,
    ["Red Field Booster"] = 15,
    ["Red Portal"] = 15,
    ["Blue Cannon"] = 15,
    ["Sprout Summoner"] = 15,
    ["Mythic Meteor Shower"] = 15,
    ["Mega Memory Match"] = 15,
    ["Beesmas Feast"] = 15,
    ["Strawberry Dispenser"] = 15,
    ["Honeyday Candles"] = 15,
    ["Glue Dispenser"] = 20,
    ["Free Ant Pass Dispenser"] = 20,
    ["Gummy Beacon"] = 20,
    ["Field Booster"] = 25,
    ["Free Royal Jelly Dispenser"] = 15,
    ["Sticker Printer"] = 25,
    ["Onett's Lid Art"] = 30,
    ["Night Memory Match"] = 30,
    ["Free Robo Pass Dispenser"] = 30,
    ["Extreme Memory Match"] = 35,
    ["Coconut Dispenser"] = 35,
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

  local SAFE_FORBIDDEN_DONATE = {
    Ticket = true, StarTreat = true, SpiritPetal = true,
    Diamond = true, DiamondEgg = true, Gold = true, GoldEgg = true,
    Silver = true, SilverEgg = true, Star = true, StarEgg = true,
    Mythic = true, MythicEgg = true, Basic = true,
    GiftedSilver = true, GiftedSilverEgg = true, GiftedGold = true, GiftedGoldEgg = true,
    GiftedDiamond = true, GiftedDiamondEgg = true, GiftedMythic = true, GiftedMythicEgg = true,
    Turpentine = true, SuperSmoothie = true, AtomicTreat = true,
    LoadedDice = true, SmoothDice = true, CausticWax = true, SwirledWax = true,
    StarJelly = true, MagicBean = true, FestiveBean = true, MarshmallowBee = true,
  }
  local SAFE_DONATE_ORDER = {
    "Treat", "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry",
    "FieldDice", "CloudVial", "AntPass", "Gumdrops",
  }
  local SAFE_FRUIT_ORDER = {
    "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry",
  }
  local SAFE_FEED_ORDER = {
    "Treat", "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry",
    "Bitterberry", "Neonberry", "MoonCharm",
  }
  local SAFE_GENERIC_FEED_ORDER = {
    "Treat", "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry",
  }
  local SAFE_FEED_SET = {}
  for _, fk in ipairs(SAFE_FEED_ORDER) do
    SAFE_FEED_SET[fk] = true
  end
  local SAFE_ACTIVE_MAP = {
    Gumdrops = { active = "Gumdrops", needField = true },
    FieldDice = { active = "Field Dice", needField = false },
    ["Field Dice"] = { active = "Field Dice", needField = false },
    MicroConverter = { active = "Micro-Converter", needField = false },
    ["Micro-Converter"] = { active = "Micro-Converter", needField = false },
    Whirligig = { active = "Whirligig", needField = false },
    Snowflake = { active = "Snowflake", needField = false },
    Coconut = { active = "Coconut", needField = true },
    Stinger = { active = "Stinger", needField = true },
    Enzymes = { active = "Enzymes", needField = false },
    Glue = { active = "Glue", needField = false },
    Oil = { active = "Oil", needField = false },
    BlueExtract = { active = "Blue Extract", needField = false },
    ["Blue Extract"] = { active = "Blue Extract", needField = false },
    RedExtract = { active = "Red Extract", needField = false },
    ["Red Extract"] = { active = "Red Extract", needField = false },
    CloudVial = { active = "Cloud Vial", needField = true },
    ["Cloud Vial"] = { active = "Cloud Vial", needField = true },
    TropicalDrink = { active = "Tropical Drink", needField = false },
    ["Tropical Drink"] = { active = "Tropical Drink", needField = false },
    Glitter = { active = "Glitter", needField = true },
    JellyBeans = { active = "Jelly Beans", needField = true },
    ["Jelly Beans"] = { active = "Jelly Beans", needField = true },
    MagicBean = { active = "Magic Bean", needField = true },
    ["Magic Bean"] = { active = "Magic Bean", needField = true },
    Honeysuckle = { active = "Honeysuckle", needField = false },
    PurplePotion = { active = "Purple Potion", needField = false },
    ["Purple Potion"] = { active = "Purple Potion", needField = false },
    SmoothDice = { active = "Smooth Dice", needField = false },
    ["Smooth Dice"] = { active = "Smooth Dice", needField = false },
    LoadedDice = { active = "Loaded Dice", needField = false },
    ["Loaded Dice"] = { active = "Loaded Dice", needField = false },
  }
  local SAFE_FORBIDDEN_ACTIVE = {
    Ticket = true, StarTreat = true, SpiritPetal = true,
    Diamond = true, DiamondEgg = true, Gold = true, GoldEgg = true,
    Silver = true, SilverEgg = true, Star = true, StarEgg = true,
    Mythic = true, MythicEgg = true, Basic = true,
    Turpentine = true, SuperSmoothie = true, AtomicTreat = true,
    FestiveBean = true, MarshmallowBee = true,
  }
  local RESERVE_SENSITIVE_ACTIVE = {
    Glitter = true, Enzymes = true, Glue = true, Oil = true,
    RedExtract = true, BlueExtract = true, TropicalDrink = true, PurplePotion = true,
  }
  local KNOWN_QUEST_RECIPES = {
    "Gumdrops", "RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue", "Glitter",
    "StarJelly", "FieldDice", "SmoothDice", "LoadedDice",
    "TropicalDrink", "MoonCharm", "SoftWax", "HardWax", "SwirledWax", "CausticWax",
    "PurplePotion", "SuperSmoothie", "Turpentine",
  }
  local SAFE_GENERIC_CRAFT_ORDER = {
    "Gumdrops", "RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue", "Glitter", "TropicalDrink",
  }
  local questActionBackoff = {}
  local sharePlayerMotion = setmetatable({}, { __mode = "k" })

  local function getServerNowSafe()
    if Atlas.Features and type(Atlas.Features.GetServerTimeNow) == "function" then
      local okT, t = pcall(Atlas.Features.GetServerTimeNow)
      if okT and type(t) == "number" and t == t and t > 1000000000 then
        return t
      end
    end
    if workspace and type(workspace.GetServerTimeNow) == "function" then
      local okT, t = pcall(workspace.GetServerTimeNow, workspace)
      if okT and type(t) == "number" and t == t and t > 1000000000 then
        return t
      end
    end
    return os.time()
  end

  local function getOtherPlayerRootAndAlive(other)
    if not other then
      return nil, false
    end
    local okCh, ch = pcall(function() return other.Character end)
    if not okCh or not ch then
      return nil, false
    end
    local oHum = ch:FindFirstChildOfClass("Humanoid")
    local oHrp = (oHum and oHum.RootPart) or ch:FindFirstChild("HumanoidRootPart")
    if not oHrp then
      return nil, false
    end
    local alive = (not oHum) or (tonumber(oHum.Health) or 0) > 0
    return oHrp, alive
  end

  local function clampPointToField(pt, fieldName)
    if not pt or not fieldName then
      return pt
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local zone = fz and fz:FindFirstChild(fieldName)
    if zone and zone.Position and zone.Size then
      local hx = math.max(1, zone.Size.X * 0.5 - 3)
      local hz = math.max(1, zone.Size.Z * 0.5 - 3)
      local cx = math.clamp(pt.X, zone.Position.X - hx, zone.Position.X + hx)
      local cz = math.clamp(pt.Z, zone.Position.Z - hz, zone.Position.Z + hz)
      return Vector3.new(cx, pt.Y, cz)
    end
    return pt
  end

  local function checkToyGateOk(toyName, gates, stats)
    if toyName == "Mega Memory Match" or toyName == "Blender" then
      return gates.BadgeGuild == true
    elseif toyName == "Blue Field Booster" or toyName == "Blue Portal" or toyName == "Blueberry Dispenser" then
      return gates.BlueHQ == true
    elseif toyName == "Red Field Booster" or toyName == "Red Portal" or toyName == "Strawberry Dispenser" or toyName == "Honeyday Candles" then
      return gates.RedHQ == true
    elseif toyName == "Glue Dispenser" then
      if gates.GummyLair == true then return true end
      if Atlas.Features and Atlas.Features.OwnsGear and Atlas.Features.OwnsGear("Gummy Mask") then return true end
      local gd = type(stats) == "table" and type(stats.Eggs) == "table" and tonumber(stats.Eggs.Gumdrops) or 0
      return gd >= 1 and ((Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0) >= 20
    elseif toyName == "Coconut Dispenser" then
      return not (isMonsterReady and isMonsterReady("CoconutCrab"))
    end
    return true
  end

  local function isSamePriorityQuest(cur, item)
    return type(cur) == "table" and type(item) == "table"
      and cur.Title == item.Title
      and cur.Description == item.Description
      and cur.Type == item.Type
  end

  local function isMondoAliveNow()
    local m = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo
    return m ~= nil and (m == true or m.Parent ~= nil)
  end

  local function isFieldBlockedByBoss(fieldName)
    if fieldName == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail") then
      return true
    end
    if fieldName == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab") then
      return true
    end
    if fieldName == "Mountain Top Field" and isMondoAliveNow() then
      return true
    end
    return false
  end

  local function walkToOwnHive(ctx)
    local sp = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("SpawnPos")
    local hPos = sp and sp.Value and sp.Value.Position
    if not hPos then
      return false
    end
    local hrp = Atlas.Player and Atlas.Player.HRP
    if hrp and (hrp.Position - hPos).Magnitude <= 14 then
      return true
    end
    return Atlas.Movement.WalkTo(ctx, hPos, "Hive") == true
  end

  -- === Task: questspriority ===
  local lastGateRefreshAt = 0
  local lastGateBeeCount = -1
  local function task_Questspriority(ctx)
    if ctx and ctx.nointerrupt then
      local wl = Atlas.Config and Atlas.Config.toys and Atlas.Config.toys.intwhitelist
      if not (type(wl) == "table" and wl.Quests) then
        return
      end
    end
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
    local gates = (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates) or {}
    local cfg = (Atlas.Config and Atlas.Config.autoquest) or {}
    local helpers = Atlas.Features and Atlas.Features.ProgHelpers
    local nowClk = os.clock()
    if lastGateRefreshAt == 0 or (nowClk - lastGateRefreshAt) >= 60 or lastGateBeeCount ~= beeCount then
      local okGS, stGate = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okGS and type(stGate) == "table" and helpers and type(helpers.refreshGates) == "function" then
        pcall(helpers.refreshGates, stGate)
        gates = (Atlas.State and Atlas.State.Gates and Atlas.State.Gates.gates) or gates
      end
      lastGateRefreshAt = nowClk
      lastGateBeeCount = beeCount
    end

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
          if not isSamePriorityQuest(Atlas.State.Quests.Current, item) then
            Atlas.UI.Console.status(true, "Auto Quest: Collecting rage tokens from Stump Snail", "(" .. titleStr .. ")")
            Atlas.State.Quests.Current = item
          end
          if Atlas.State.CurrentField ~= "Stump Field" then
            Atlas.Movement.GetFieldAtPos("Stump Field")
          end
          if checkDemonMask and checkDemonMask(ctx, "Stump Snail") then
            return true
          end
          ctx.ignoremask = true
          ctx.ignoremats = true
          ctx.ignoreavoidmobs = true
          return "farm"
        end

        local function findNamedTaskFn(tName)
          for _, qTask in ipairs((Atlas.TaskManager and Atlas.TaskManager.queue) or {}) do
            if type(qTask) == "table" and qTask.name == tName and type(qTask.fn) == "function" then
              return qTask.fn
            end
          end
          return nil
        end

        if not isRage then
          local bossSpecs = {
            { match = { "King Beetle" }, task = "kingbeetle", spawner = "King Beetle Cave", reqBees = 0 },
            { match = { "Tunnel Bear" }, task = "tunnelbear", spawner = "TunnelBear", reqBees = 10 },
            { match = { "Coconut Crab" }, task = "crab", spawner = "CoconutCrab", reqBees = 35 },
            { match = { "Stump Snail" }, task = "stumpsnail", spawner = "StumpSnail", reqBees = 10 },
            { match = { "Mondo Chick" }, task = "mondo", liveKey = "mondo", reqBees = 25 },
            { match = { "Vicious Bee", "Rogue Vicious Bee", "Gifted Vicious Bee" }, task = "vicious", isVicious = true, reqBees = 0 },
            { match = { "Windy Bee", "Wild Windy Bee" }, task = "windy", isWindy = true, reqBees = 0 },
          }
          local handledBoss = false
          for _, bs in ipairs(bossSpecs) do
            local matchedBoss = false
            for _, mn in ipairs(bs.match) do
              if monsterMatchesQuest(item, mn) then
                matchedBoss = true
                break
              end
            end
            if matchedBoss and beeCount >= bs.reqBees then
              local readyBoss = false
              local viciousMode = nil
              if bs.spawner then
                local bossReadyFn = (Atlas.Features and Atlas.Features.IsSpawnerReadyForHunt) or isMonsterReady
                readyBoss = (bossReadyFn and bossReadyFn(bs.spawner) == true)
              elseif bs.liveKey then
                local mObj = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers[bs.liveKey]
                readyBoss = (mObj ~= nil and (mObj == true or mObj.Parent ~= nil))
              elseif bs.isVicious then
                local vu = Atlas.Features and Atlas.Features.ViciousUtils
                viciousMode = (monsterMatchesQuest(item, "Gifted Vicious Bee")
                  and not monsterMatchesQuest(item, "Vicious Bee")
                  and not monsterMatchesQuest(item, "Rogue Vicious Bee")) and "gifted" or true
                if vu and vu.HasActionableTarget then
                  readyBoss = (vu.HasActionableTarget(viciousMode) == true)
                elseif Atlas.State.Trackers then
                  if viciousMode == "gifted" then
                    readyBoss = (next(Atlas.State.Trackers.viciousgifted or {}) ~= nil)
                  else
                    readyBoss = (next(Atlas.State.Trackers.vicious or {}) ~= nil or next(Atlas.State.Trackers.viciousgifted or {}) ~= nil)
                  end
                end
              elseif bs.isWindy then
                readyBoss = (Atlas.State and Atlas.State.Timers and type(Atlas.State.Timers.windy) == "function" and Atlas.State.Timers.windy(true) == true)
              end
              if readyBoss and not (shouldDefer and shouldDefer(25)) then
                local bFn = findNamedTaskFn(bs.task)
                if bFn then
                  if bs.isWindy then ctx.forceWindy = true end
                  if bs.isVicious then ctx.forceVicious = viciousMode end
                  local bRes = bFn(ctx)
                  if bs.isWindy then ctx.forceWindy = nil end
                  if bs.isVicious then ctx.forceVicious = nil end
                  if bRes == "farm" then
                    return "farm"
                  elseif bRes then
                    Atlas.State.Quests.lastcheck = 0
                    handledBoss = true
                    return true
                  end
                end
              end
            end
          end
          if handledBoss then
            return true
          end
        end

        local chosen = nil
        local bestMobDistSq = math.huge
        local myHrpM = Atlas.Player and Atlas.Player.HRP
        local curFieldM = Atlas.State and Atlas.State.CurrentField
        local fzM = workspace and workspace:FindFirstChild("FlowerZones")
        local isHuntReady = (Atlas.Features and Atlas.Features.IsSpawnerReadyForHunt) or isMonsterReady
        for _, sp in ipairs(MOB_SPAWNERS) do
          if beeCount >= sp.reqBees and (isRage or monsterMatchesQuest(item, sp.monster)) and isHuntReady and isHuntReady(sp.spawner) then
            local d2 = math.huge
            if sp.field == curFieldM then
              d2 = 0
            elseif myHrpM and fzM then
              local fPart = fzM:FindFirstChild(sp.field)
              if fPart and fPart.Position then
                local dx, dz = fPart.Position.X - myHrpM.Position.X, fPart.Position.Z - myHrpM.Position.Z
                d2 = dx * dx + dz * dz
              end
            end
            if not chosen or d2 < bestMobDistSq then
              chosen = sp
              bestMobDistSq = d2
            end
          end
        end
        if chosen then
          local deferred = (chosen.field ~= Atlas.State.CurrentField) and shouldDefer and shouldDefer(25)
          if not deferred then
            if chosen.field ~= Atlas.State.CurrentField and Atlas.Features and type(Atlas.Features.RefreshClientStatCache) == "function" then
              pcall(Atlas.Features.RefreshClientStatCache, 15)
            end
            local fieldMobs = {}
            local spList = {}
            for _, sp in ipairs(MOB_SPAWNERS) do
              if sp.field == chosen.field and beeCount >= sp.reqBees and (isRage or monsterMatchesQuest(item, sp.monster)) and isHuntReady and isHuntReady(sp.spawner) then
                fieldMobs[sp.spawner] = sp.monster
                table.insert(spList, sp.spawner)
              end
            end
            if next(fieldMobs) ~= nil then
              if not isSamePriorityQuest(Atlas.State.Quests.Current, item) then
                local prefix = isRage and "Auto Quest: Collecting rage tokens from" or "Auto Quest: Defeating"
                Atlas.UI.Console.status(true, prefix, chosen.monster, "(" .. titleStr .. ")")
                Atlas.State.Quests.Current = item
              end
              local zPart = fzM and fzM:FindFirstChild(chosen.field)
              local mobTarget = {
                Field = chosen.field,
                Position = zPart and zPart.Position or nil,
                Mobs = fieldMobs,
              }
              if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                pcall(Atlas.Telemetry.Emit, "quest_mob_trip", "info", {
                  quest = titleStr,
                  field = chosen.field,
                  spawners = spList,
                  isRage = isRage,
                })
              end
              local mobRes = Atlas.Features.KillMob(ctx, mobTarget, false, true, {
                collectRage = isRage,
                isQuestTrip = true,
              })
              if mobRes == "killed" or mobRes == true or mobRes == "cancelled" then
                if mobRes == "killed" then
                  Atlas.State.Quests.lastcheck = 0
                end
                return true
              end
            elseif Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
              pcall(Atlas.Telemetry.Emit, "quest_mob_skip", "info", {
                quest = titleStr,
                field = chosen.field,
                spawner = chosen.spawner,
                reason = "stale_cache_cleared_on_refresh",
              }, "qmob_skip:" .. tostring(chosen.spawner))
            end
          end
        end
      elseif tType == "Match" then
        if not (shouldDefer and shouldDefer(25)) and toysFolder then
          for _, mmName in ipairs(MM_ORDER) do
            local reqB = MM_BEE_REQS[mmName]
            local bKey = "MM:" .. mmName
            if reqB and beeCount >= reqB and checkToyGateOk(mmName, gates) and (questActionBackoff[bKey] or 0) <= nowClk then
              local okMm = true
              if mmName == "Winter Memory Match" and not Atlas.State.IsBeesmas then
                okMm = false
              elseif mmName == "Night Memory Match" then
                local ct = Atlas.Services and Atlas.Services.Lighting and Atlas.Services.Lighting.ClockTime or 12
                if type(ct) == "number" and ct > 5 and ct < 19 then
                  okMm = false
                end
              end
              if okMm then
                local toyObj = toysFolder:FindFirstChild(mmName)
                local plat = toyObj and toyObj:FindFirstChild("Platform")
                if plat then
                  local okBtn, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
                  if okBtn and btnTxt and btnCol ~= "Red" then
                    local res = Atlas.Features.DoToy(ctx, { Name = mmName, Position = plat.Position })
                    if res == "skip" or res == "failed" then
                      questActionBackoff[bKey] = os.clock() + 30
                    elseif res == true and not (ctx and ctx.cancelled) then
                      questActionBackoff[bKey] = os.clock() + 30
                    else
                      return true
                    end
                  end
                end
              end
            end
          end
        end
      elseif tType == "Toy" and type(item.Toy) == "string" then
        local bKey = "Toy:" .. item.Toy
        if (questActionBackoff[bKey] or 0) <= nowClk and toysFolder and not (shouldDefer and shouldDefer(25)) then
          local reqB = TOY_BEE_REQS[item.Toy]
          local canCannon = (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon(item.Toy))
          local toyObj = toysFolder:FindFirstChild(item.Toy)
          local plat = toyObj and toyObj:FindFirstChild("Platform")
          local zoneBeeReq = (plat and Atlas.Movement and Atlas.Movement.GetZoneBeeRequirement)
            and (Atlas.Movement.GetZoneBeeRequirement(plat.Position) or 0) or 0
          local meetsReqs = (reqB and beeCount >= reqB) or (reqB == nil and beeCount >= zoneBeeReq)
          local okStT, stToy = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          if meetsReqs and toyObj and plat and canCannon and checkToyGateOk(item.Toy, gates, okStT and stToy or nil) then
            if Atlas.Modules and Atlas.Modules.StatReqs then
              if okStT and type(stToy) == "table" then
                for _, reqName in ipairs({ "HideRequirements", "Requirements" }) do
                  local reqMod = toyObj:FindFirstChild(reqName)
                  if reqMod then
                    local okR, reqTbl = pcall(require, reqMod)
                    if okR and reqTbl ~= nil then
                      local okChk, passed = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stToy, reqTbl)
                      if okChk and passed == false then
                        meetsReqs = false
                        break
                      end
                    end
                  end
                end
              end
            end
            if meetsReqs then
              local okBtn, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, toyObj)
              if okBtn and btnTxt and btnCol ~= "Red" then
                local res = Atlas.Features.DoToy(ctx, { Name = item.Toy, Position = plat.Position })
                if res == "skip" or res == "failed" then
                  questActionBackoff[bKey] = os.clock() + 30
                elseif res == true and not (ctx and ctx.cancelled) then
                  questActionBackoff[bKey] = os.clock() + 30
                else
                  Atlas.State.Quests.lastcheck = 0
                  if string.find(item.Toy, "Cannon", 1, true) then
                    questActionBackoff[bKey] = os.clock() + 3
                    local t0 = os.clock()
                    while not (ctx and ctx.cancelled) and (os.clock() - t0) < 4 do
                      local hrp = Atlas.Player and Atlas.Player.HRP
                      if not hrp or hrp.AssemblyLinearVelocity.Magnitude <= 0.1 then
                        break
                      end
                      Atlas.Services.RunService.Heartbeat:Wait()
                    end
                  elseif item.Toy == "Sprout Summoner" then
                    questActionBackoff[bKey] = os.clock() + 15
                    if Atlas.TaskManager and Atlas.TaskManager.tasks then
                      Atlas.TaskManager.tasks.sprouts = true
                    end
                  end
                  return true
                end
              end
            end
          end
        end
      elseif tType == "Donate" and beeCount >= 35 and Atlas.Features.DonateWindShrine then
        local bKey = "Donate:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= nowClk and not (shouldDefer and shouldDefer(25)) then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local lastDon = okS and type(stats) == "table" and stats.SystemTimes and tonumber(stats.SystemTimes.WindShrine)
          if lastDon and (os.time() - lastDon) < 3600 then
            questActionBackoff[bKey] = nowClk + math.max(15, 3600 - (os.time() - lastDon))
          elseif okS and type(stats) == "table" and type(stats.Eggs) == "table" then
            local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
            local function isSafeDonateKey(k)
              if type(k) ~= "string" or k == "" or SAFE_FORBIDDEN_DONATE[k] then
                return false
              end
              if type(eggTypes) == "table" and type(eggTypes[k]) == "table" and eggTypes[k].DonatableToWindShrine == false then
                return false
              end
              return true
            end
            local donateKey, donateAmt = nil, nil
            local reqItem = (type(item.Item) == "string" and item.Item ~= "" and item.Item)
              or (type(item.Ingredient) == "string" and item.Ingredient ~= "" and item.Ingredient)
              or nil
            local reqTag = type(item.Tag) == "string" and item.Tag ~= "" and item.Tag or nil
            if reqItem then
              local cleanKey = stats.Eggs[reqItem] ~= nil and reqItem or string.gsub(reqItem, " ", "")
              local owned = tonumber(stats.Eggs[cleanKey]) or 0
              if isSafeDonateKey(cleanKey) and owned >= 1 then
                donateKey = cleanKey
                donateAmt = math.min(owned, math.max(1, tonumber(item.Remaining) or 1))
              end
            elseif reqTag then
              local pool = (reqTag == "Fruit" or reqTag == "Fruits") and SAFE_FRUIT_ORDER
                or ((reqTag == "Treat" or reqTag == "Treats") and { "Treat" } or SAFE_DONATE_ORDER)
              for _, cand in ipairs(pool) do
                local owned = tonumber(stats.Eggs[cand]) or 0
                local def = type(eggTypes) == "table" and eggTypes[cand] or nil
                local tagOk = (reqTag == "Fruit" or reqTag == "Fruits" or reqTag == "Treat" or reqTag == "Treats")
                  or (type(def) == "table" and type(def.Tags) == "table" and def.Tags[reqTag] == true)
                if owned >= 1 and isSafeDonateKey(cand) and tagOk then
                  donateKey = cand
                  donateAmt = math.min(owned, math.max(1, tonumber(item.Remaining) or 1), 10)
                  break
                end
              end
            else
              for _, cand in ipairs(SAFE_DONATE_ORDER) do
                local owned = tonumber(stats.Eggs[cand]) or 0
                if owned >= 1 and isSafeDonateKey(cand) then
                  donateKey = cand
                  donateAmt = math.min(owned, math.max(1, tonumber(item.Remaining) or 1), 10)
                  break
                end
              end
            end
            if donateKey and donateAmt then
              local donOk = Atlas.Features.DonateWindShrine(ctx, donateKey, donateAmt)
              if donOk == false then
                questActionBackoff[bKey] = os.clock() + 20
              else
                questActionBackoff[bKey] = os.clock() + 60
                Atlas.State.Quests.lastcheck = 0
              end
              return true
            else
              questActionBackoff[bKey] = nowClk + 60
            end
          end
        end
      elseif tType == "Craft" and helpers and helpers.defaultBlenderStart and helpers.defaultBlenderClaim then
        local bKey = "Craft:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= nowClk and not (shouldDefer and shouldDefer(25)) then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          if okS and type(stats) == "table" and helpers.canAccessShop and helpers.canAccessShop("BadgeBearersGuild", stats) then
            local bs, readyCnt, _, _, btnClaim = helpers.computeBlenderReadyCount(stats)
            if type(bs) == "table" and bs.Recipe then
              local totalCnt = tonumber(bs.Count) or 1
              local bsDur = tonumber(bs.Duration) or 300
              local bsElapsed = type(bs.Time) == "number" and (os.time() - bs.Time) or nil
              local bufferReady = (bsElapsed == nil) or (bsElapsed >= (totalCnt * bsDur + 5))
              if (btnClaim or (readyCnt and readyCnt >= totalCnt)) and bufferReady then
                questActionBackoff[bKey] = nowClk + 20
                if helpers.defaultBlenderClaim(ctx) then
                  Atlas.State.Quests.lastcheck = 0
                  return true
                end
              else
                questActionBackoff[bKey] = nowClk + 15
              end
            else
              local recipes = Atlas.Modules and Atlas.Modules.BlenderRecipes
              local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
              local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
              local chosenRecipe, chosenCount = nil, 1
              local curHoney = (Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
                and Atlas.Player.LocalPlayer.CoreStats:FindFirstChild("Honey")
                and tonumber(Atlas.Player.LocalPlayer.CoreStats.Honey.Value)) or 0
              local function canCraftRecipe(rName, rDef, wantCnt)
                if type(rDef) ~= "table" then
                  return false, 0
                end
                local ingList = (type(rDef.Ingredients) == "table" and rDef.Ingredients)
                  or (type(rDef.Costs) == "table" and rDef.Costs)
                  or nil
                if not ingList then
                  return false, 0
                end
                if type(rDef.Requirements) == "table" and Atlas.Modules and Atlas.Modules.StatReqs then
                  local okReq, passed = pcall(Atlas.ClientStatCache, Atlas.Modules.StatReqs, stats, rDef.Requirements)
                  if okReq and passed == false then
                    return false, 0
                  end
                end
                local maxCraft = wantCnt
                local sawCost = false
                for ingKey, ingVal in pairs(ingList) do
                  local cat, iType, needOne = "Eggs", nil, 0
                  if type(ingVal) == "table" then
                    cat = ingVal.Category or "Eggs"
                    iType = ingVal.Type or (type(ingKey) == "string" and ingKey or nil)
                    needOne = tonumber(ingVal.Amount) or 0
                  elseif type(ingKey) == "string" and type(ingVal) == "number" then
                    iType = ingKey
                    needOne = ingVal
                  end
                  if needOne > 0 then
                    sawCost = true
                    if cat == "Honey" then
                      if curHoney < needOne then
                        return false, 0
                      end
                      maxCraft = math.min(maxCraft, math.floor(curHoney / needOne))
                    elseif iType then
                      if SAFE_FORBIDDEN_DONATE[iType] then
                        return false, 0
                      end
                      local have = tonumber(eggs[iType]) or 0
                      if have < needOne then
                        return false, 0
                      end
                      maxCraft = math.min(maxCraft, math.floor(have / needOne))
                    end
                  end
                end
                return (sawCost and maxCraft >= 1), (sawCost and maxCraft or 0)
              end
              local wantQty = math.max(1, math.min(tonumber(item.Remaining) or 1, 50))
              local rawTarget = (type(item.Recipe) == "string" and item.Recipe ~= "" and item.Recipe)
                or (type(item.Item) == "string" and item.Item ~= "" and item.Item)
                or (type(item.Ingredient) == "string" and item.Ingredient ~= "" and item.Ingredient)
                or nil
              local resolvedTarget = nil
              if type(recipes) == "table" then
                if rawTarget then
                  local stripped = string.gsub(rawTarget, " ", "")
                  if recipes[rawTarget] ~= nil then
                    resolvedTarget = rawTarget
                  elseif recipes[stripped] ~= nil then
                    resolvedTarget = stripped
                  end
                elseif type(item.Description) == "string" and item.Description ~= "" then
                  for _, rName in ipairs(KNOWN_QUEST_RECIPES) do
                    if recipes[rName] ~= nil then
                      local disp = (type(eggTypes) == "table" and type(eggTypes[rName]) == "table" and eggTypes[rName].DisplayName) or rName
                      if string.find(item.Description, disp, 1, true) or string.find(item.Description, rName, 1, true) then
                        resolvedTarget = rName
                        break
                      end
                    end
                  end
                end
                if rawTarget ~= nil or resolvedTarget ~= nil then
                  -- Quest asks for a specific recipe: NEVER fall back to crafting a different recipe!
                  if resolvedTarget and recipes[resolvedTarget] ~= nil then
                    local okC, cntC = canCraftRecipe(resolvedTarget, recipes[resolvedTarget], wantQty)
                    if okC then
                      chosenRecipe, chosenCount = resolvedTarget, cntC
                    end
                  end
                else
                  for _, cand in ipairs(SAFE_GENERIC_CRAFT_ORDER) do
                    local okC, cntC = canCraftRecipe(cand, recipes[cand], wantQty)
                    if okC then
                      chosenRecipe, chosenCount = cand, cntC
                      break
                    end
                  end
                end
              end
              questActionBackoff[bKey] = nowClk + 45
              if chosenRecipe then
                Atlas.UI.Console.status(nil, "Auto Quest: Crafting", chosenCount .. "x", chosenRecipe, "(" .. titleStr .. ")")
                if helpers.defaultBlenderStart(ctx, chosenRecipe, chosenCount, false) then
                  Atlas.State.Quests.lastcheck = 0
                  return true
                end
              end
            end
          else
            questActionBackoff[bKey] = nowClk + 60
          end
        end
      elseif tType == "Share" then
        local bKey = "Share:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= nowClk then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local jbCount = okS and type(stats) == "table" and stats.Eggs and tonumber(stats.Eggs.JellyBeans) or 0
          local lastJb = okS and type(stats) == "table" and stats.PlayerActiveTimes and tonumber(stats.PlayerActiveTimes["Jelly Beans"]) or 0
          local srvNow = getServerNowSafe()
          if jbCount > 0 and (srvNow - lastJb) >= 35 then
            -- BSS "Share Jelly Beans" ONLY counts tokens picked up by OTHER players:
            -- Only throw when another alive player is genuinely inside a field; prefer current field if populated,
            -- otherwise go to the accessible field with the MOST players (tie-break: active/moving players, then nearest).
            local lp = Atlas.Player and Atlas.Player.LocalPlayer
            local playersSvc = Atlas.Services and Atlas.Services.Players
            local fieldTokens = (Atlas.State and Atlas.State.FieldTokens) or {}
            local myHrp = Atlas.Player and Atlas.Player.HRP
            local curF = myHrp and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(myHrp.Position)

            local function scanFieldPlayers(onlyField)
              local byField = {}
              local totalFields = 0
              local scanClk = os.clock()
              local hrpRef = Atlas.Player and Atlas.Player.HRP
              if playersSvc and type(playersSvc.GetPlayers) == "function" then
                local okPl, plList = pcall(playersSvc.GetPlayers, playersSvc)
                if okPl and type(plList) == "table" then
                  for _, other in ipairs(plList) do
                    if other and other ~= lp then
                      local oHrp, oAlive = getOtherPlayerRootAndAlive(other)
                      if oHrp and oAlive then
                        local oPos = oHrp.Position
                        local oField = Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(oPos)
                        if oField and fieldTokens[oField] and (not onlyField or oField == onlyField) then
                          local bossBlocked = (oField == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail"))
                            or (oField == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab"))
                            or (oField == "Mountain Top Field" and isMondoAliveNow())
                          if not bossBlocked then
                            local rec = sharePlayerMotion[other]
                            local isActive = false
                            if type(rec) == "table" and rec.pos then
                              if (oPos - rec.pos).Magnitude > 2 then
                                rec.pos = oPos
                                rec.movedAt = scanClk
                              end
                              isActive = (scanClk - (rec.movedAt or 0)) <= 90
                            else
                              sharePlayerMotion[other] = { pos = oPos, movedAt = scanClk }
                              isActive = true
                            end
                            local d = hrpRef and (hrpRef.Position - oPos).Magnitude or 0
                            local grp = byField[oField]
                            if not grp then
                              grp = {
                                field = oField,
                                count = 0,
                                activeCount = 0,
                                players = {},
                                nearestPlayer = nil,
                                nearestPos = nil,
                                nearestDist = math.huge,
                                sumX = 0,
                                sumZ = 0,
                                sumY = 0,
                                activeSumX = 0,
                                activeSumZ = 0,
                                activeSumY = 0,
                              }
                              byField[oField] = grp
                              totalFields = totalFields + 1
                            end
                            grp.count = grp.count + 1
                            grp.sumX = grp.sumX + oPos.X
                            grp.sumY = grp.sumY + oPos.Y
                            grp.sumZ = grp.sumZ + oPos.Z
                            if isActive then
                              grp.activeCount = grp.activeCount + 1
                              grp.activeSumX = grp.activeSumX + oPos.X
                              grp.activeSumY = grp.activeSumY + oPos.Y
                              grp.activeSumZ = grp.activeSumZ + oPos.Z
                            end
                            table.insert(grp.players, { player = other, pos = oPos, dist = d, active = isActive })
                            if d < grp.nearestDist then
                              grp.nearestDist = d
                              grp.nearestPlayer = other
                              grp.nearestPos = oPos
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
              for fName, grp in pairs(byField) do
                if grp.activeCount > 0 then
                  grp.centroid = clampPointToField(Vector3.new(grp.activeSumX / grp.activeCount, grp.activeSumY / grp.activeCount, grp.activeSumZ / grp.activeCount), fName)
                elseif grp.count > 0 then
                  grp.centroid = clampPointToField(Vector3.new(grp.sumX / grp.count, grp.sumY / grp.count, grp.sumZ / grp.count), fName)
                end
              end
              return byField, totalFields
            end

            local byField, totalFields = scanFieldPlayers(nil)
            local chosenGrp = nil
            if totalFields > 0 then
              local curGrp = curF and byField[curF] or nil
              local bestOther = nil
              for fName, grp in pairs(byField) do
                if fName ~= curF then
                  if not bestOther
                    or grp.count > bestOther.count
                    or (grp.count == bestOther.count and grp.activeCount > bestOther.activeCount)
                    or (grp.count == bestOther.count and grp.activeCount == bestOther.activeCount and grp.nearestDist < bestOther.nearestDist) then
                    bestOther = grp
                  end
                end
              end
              local deferOffField = (shouldDefer and shouldDefer(25)) == true
              if curGrp and curGrp.count >= 1 then
                if not bestOther or deferOffField or bestOther.count < (curGrp.count + 2) then
                  chosenGrp = curGrp
                else
                  chosenGrp = bestOther
                end
              elseif bestOther then
                if not deferOffField or bestOther.count >= 2 then
                  chosenGrp = bestOther
                end
              end
            end

            if chosenGrp then
              local bestField = chosenGrp.field
              local sameField = (curF == bestField)
              local initialTargetPos = chosenGrp.nearestPos or chosenGrp.centroid
              local arrivedOk = sameField
              if not arrivedOk and initialTargetPos then
                -- Do NOT call GetFieldAtPos(bestField, true) so we don't clobber Atlas.State.CurrentField
                arrivedOk = Atlas.Movement.WalkTo(ctx, initialTargetPos, bestField) == true
              end
              if arrivedOk and not (ctx and ctx.cancelled) then
                -- Live re-scan after arrival to chase any movement and guarantee a real player is right beside us
                local liveByField = scanFieldPlayers(bestField)
                local liveGrp = liveByField[bestField]
                if liveGrp and liveGrp.count > 0 then
                  local throwTargetPos = liveGrp.nearestPos
                  if liveGrp.count >= 2 and liveGrp.centroid and liveGrp.nearestPos and (liveGrp.centroid - liveGrp.nearestPos).Magnitude <= 20 then
                    throwTargetPos = liveGrp.centroid
                  end
                  local myHrpNow = Atlas.Player and Atlas.Player.HRP
                  if myHrpNow and throwTargetPos and (myHrpNow.Position - throwTargetPos).Magnitude > 16 and Atlas.Movement and Atlas.Movement.MoveInField then
                    pcall(Atlas.Movement.MoveInField, nil, ctx, throwTargetPos, 10)
                  end
                  if ctx and ctx.cancelled then
                    return true
                  end
                  -- Final strict guard right before consuming a Jelly Bean
                  local finalByField = scanFieldPlayers(bestField)
                  local finalGrp = finalByField[bestField]
                  local finalHrp = Atlas.Player and Atlas.Player.HRP
                  if finalGrp and finalGrp.count > 0 and finalHrp and finalGrp.nearestPos and (finalHrp.Position - finalGrp.nearestPos).Magnitude <= 24 then
                    local throwDist = (finalHrp.Position - finalGrp.nearestPos).Magnitude
                    Atlas.Events.PlayerActivesCommand:FireServer({ Name = "Jelly Beans" })
                    local postNow = getServerNowSafe()
                    if type(stats.PlayerActiveTimes) == "table" then
                      stats.PlayerActiveTimes["Jelly Beans"] = postNow
                    end
                    questActionBackoff[bKey] = os.clock() + 36
                    Atlas.State.Quests.lastcheck = 0
                    Atlas.UI.Console.status(nil, "Auto Quest: Sharing Jelly Beans in", bestField, "(" .. tostring(finalGrp.count) .. "p, " .. titleStr .. ")")
                    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                      pcall(Atlas.Telemetry.Emit, "share_beans_throw", "info", {
                        quest = titleStr,
                        field = bestField,
                        playerCount = finalGrp.count,
                        activeCount = finalGrp.activeCount,
                        sameField = sameField,
                        dist = math.floor(throwDist),
                        jbLeft = math.max(0, jbCount - 1),
                      })
                    end
                    -- Step ~22 studs AWAY from the nearest player (clamped inside FlowerZones) so they grab the shared tokens
                    local myHrpAfter = Atlas.Player and Atlas.Player.HRP
                    if myHrpAfter and Atlas.Movement and Atlas.Movement.MoveInField then
                      local away = myHrpAfter.Position - finalGrp.nearestPos
                      local flat = Vector3.new(away.X, 0, away.Z)
                      if flat.Magnitude < 1.5 then
                        local fPart = workspace and workspace:FindFirstChild("FlowerZones") and workspace.FlowerZones:FindFirstChild(bestField)
                        if fPart and fPart.Position then
                          flat = Vector3.new(fPart.Position.X - myHrpAfter.Position.X, 0, fPart.Position.Z - myHrpAfter.Position.Z)
                        end
                        if flat.Magnitude < 1.5 then
                          flat = Vector3.new(1, 0, 0)
                        end
                      end
                      local stepTarget = clampPointToField(myHrpAfter.Position + flat.Unit * 22, bestField)
                      pcall(Atlas.Movement.MoveInField, nil, ctx, stepTarget, 4)
                    end
                    return true
                  else
                    if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                      pcall(Atlas.Telemetry.Emit, "share_beans_skip", "info", {
                        quest = titleStr,
                        field = bestField,
                        reason = (not finalGrp or finalGrp.count == 0) and "left_field_before_throw" or "too_far_after_chase",
                        dist = (finalGrp and finalHrp and finalGrp.nearestPos) and math.floor((finalHrp.Position - finalGrp.nearestPos).Magnitude) or nil,
                      }, "share_skip:" .. tostring(bestField))
                    end
                  end
                else
                  if Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                    pcall(Atlas.Telemetry.Emit, "share_beans_skip", "info", {
                      quest = titleStr,
                      field = bestField,
                      reason = "left_field_before_throw",
                    }, "share_skip:" .. tostring(bestField))
                  end
                end
              end
              if ctx and ctx.cancelled then return true end
              questActionBackoff[bKey] = os.clock() + 20
            else
              if totalFields == 0 and Atlas.Telemetry and type(Atlas.Telemetry.Emit) == "function" then
                pcall(Atlas.Telemetry.Emit, "share_beans_skip", "info", {
                  quest = titleStr,
                  reason = "no_players_in_fields",
                  jbHave = jbCount,
                }, "share_skip:empty")
              end
              questActionBackoff[bKey] = os.clock() + (totalFields == 0 and 30 or 10)
            end
          else
            questActionBackoff[bKey] = os.clock() + 15
          end
        end
      elseif tType == "RJ" and helpers and helpers.applyHiveEgg then
        local bKey = "RJ:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= os.clock() and not (shouldDefer and shouldDefer(25)) then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local rjHave = okS and type(stats) == "table" and stats.Eggs and tonumber(stats.Eggs.RoyalJelly) or 0
          if rjHave > 0 and type(stats.Honeycomb) == "table" then
            local targetX, targetY = nil, nil
            local epicDupX, epicDupY = nil, nil
            local rjbl = type(cfg.rjbl) == "table" and cfg.rjbl or nil
            local evMap = (Atlas.Data and Atlas.Data.ShopItems and Atlas.Data.ShopItems.event) or {}
            local PROTECTED_SPECIAL = { Bear = true, Windy = true, Digital = true }
            local epicCounts = {}
            for _, colTbl in pairs(stats.Honeycomb) do
              if type(colTbl) == "table" then
                for _, cell in pairs(colTbl) do
                  local cellType = (type(cell) == "table" and type(cell.Type) == "string" and cell.Type ~= "") and cell.Type or nil
                  if cellType then
                    local bt = helpers.normalizeBeeName and helpers.normalizeBeeName(cellType) or cellType
                    local rar = helpers.getBeeRarity and helpers.getBeeRarity(bt) or ""
                    if rar == "Epic" then
                      epicCounts[bt] = (epicCounts[bt] or 0) + 1
                    end
                  end
                end
              end
            end
            for colKey, colTbl in pairs(stats.Honeycomb) do
              if type(colTbl) == "table" then
                for rowKey, cell in pairs(colTbl) do
                  local cellType = (type(cell) == "table" and type(cell.Type) == "string" and cell.Type ~= "") and cell.Type or nil
                  if cellType then
                    local bt = helpers.normalizeBeeName and helpers.normalizeBeeName(cellType) or cellType
                    local rar = helpers.getBeeRarity and helpers.getBeeRarity(bt) or ""
                    local isGifted = helpers.isCellGifted and helpers.isCellGifted(cell) or false
                    local isBlocked = rjbl and (rjbl[bt] or rjbl[bt .. "Bee"])
                    local isProt = evMap[bt] or PROTECTED_SPECIAL[bt] or rar == "Event" or rar == "Mythic"
                    local cx = tonumber(colKey) or tonumber(string.match(tostring(colKey), "%d+"))
                    local cy = tonumber(rowKey) or tonumber(string.match(tostring(rowKey), "%d+"))
                    local isLocked = (cx and cy and helpers.isHiveCellLocked and helpers.isHiveCellLocked(cx, cy)) == true
                    if cx and cy and not isGifted and not isProt and not isBlocked and not isLocked then
                      if rar == "Common" or rar == "Rare" then
                        targetX, targetY = cx, cy
                        break
                      elseif rar == "Epic" and (epicCounts[bt] or 0) >= 2 and not epicDupX then
                        epicDupX, epicDupY = cx, cy
                      end
                    end
                  end
                end
              end
              if targetX then break end
            end
            if not targetX and epicDupX then
              targetX, targetY = epicDupX, epicDupY
            end
            if targetX and targetY and walkToOwnHive(ctx) then
              if helpers.disableAutoJellySettings then
                pcall(helpers.disableAutoJellySettings, stats)
              end
              Atlas.UI.Console.status(nil, "Auto Quest: Using Royal Jelly (" .. titleStr .. ")")
              helpers.applyHiveEgg(ctx, stats, targetX, targetY, "RoyalJelly", "Royal Jelly (" .. titleStr .. ")")
              Atlas.State.Quests.lastcheck = 0
              questActionBackoff[bKey] = os.clock() + 3
              return true
            end
            if ctx and ctx.cancelled then return true end
            questActionBackoff[bKey] = os.clock() + 30
          else
            questActionBackoff[bKey] = os.clock() + 45
          end
        end
      elseif tType == "Items" then
        local bKey = "Items:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= os.clock() and not (shouldDefer and shouldDefer(25)) then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local eggs = okS and type(stats) == "table" and type(stats.Eggs) == "table" and stats.Eggs or nil
          if eggs then
            local reqItem = (type(item.Item) == "string" and item.Item ~= "" and item.Item)
              or (type(item.Ingredient) == "string" and item.Ingredient ~= "" and item.Ingredient)
              or nil
            local reqTag = type(item.Tag) == "string" and item.Tag ~= "" and item.Tag or nil
            local cleanReq = reqItem and (eggs[reqItem] ~= nil and reqItem or string.gsub(reqItem, " ", "")) or nil

            -- Path A: Explicit active consumable item (Use Items toggle) via PlayerActivesCommand
            local activeSpec = cleanReq and (SAFE_ACTIVE_MAP[reqItem] or SAFE_ACTIVE_MAP[cleanReq]) or nil
            if cfg.items and activeSpec and not SAFE_FEED_SET[cleanReq] and not SAFE_FORBIDDEN_ACTIVE[cleanReq] then
              local actName = activeSpec.active
              local ownedAct = tonumber(eggs[cleanReq]) or (reqItem and tonumber(eggs[reqItem])) or tonumber(eggs[actName]) or 0
              if RESERVE_SENSITIVE_ACTIVE[cleanReq] and Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled
                and Atlas.Features and Atlas.Features.AutoProg and type(Atlas.Features.AutoProg.GetIngredientReserve) == "function" then
                local okRsv, rsvVal = pcall(Atlas.Features.AutoProg.GetIngredientReserve, cleanReq, stats)
                if okRsv and type(rsvVal) == "number" and ownedAct <= rsvVal then
                  ownedAct = 0
                end
              end
              local activeTimes = type(stats.PlayerActiveTimes) == "table" and stats.PlayerActiveTimes or {}
              local ACT_COOLDOWNS = {
                Whirligig = 180,
                Stinger = 30,
                Coconut = 10,
                Gumdrops = 3,
                Snowflake = 3,
                Glitter = 905,
                ["Field Dice"] = 2,
                ["Smooth Dice"] = 2,
                ["Loaded Dice"] = 2,
                ["Cloud Vial"] = 5,
                ["Jelly Beans"] = 35,
                ["Magic Bean"] = 5,
                Honeysuckle = 30,
                ["Purple Potion"] = 900,
              }
              local minCd = ACT_COOLDOWNS[actName] or 2
              local lastActAt = tonumber(activeTimes[actName])
              local onCd = (lastActAt ~= nil and (os.time() - lastActAt) < minCd)
              local needPollenOk = true
              if actName == "Micro-Converter" then
                local lp = Atlas.Player and Atlas.Player.LocalPlayer
                local cs = lp and lp:FindFirstChild("CoreStats")
                local polObj = cs and cs:FindFirstChild("Pollen")
                local pol = polObj and tonumber(polObj.Value) or 0
                if pol <= 0 and ownedAct >= 1 and not onCd then
                  local fMicro = (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or "Sunflower Field"
                  if isFieldBlockedByBoss(fMicro) then fMicro = "Sunflower Field" end
                  Atlas.Movement.GetFieldAtPos(fMicro, true)
                  if Atlas.State.CurrentFieldPos and Atlas.Movement.WalkTo(ctx, Atlas.State.CurrentFieldPos, fMicro) then
                    local tFarm = os.clock()
                    while not (ctx and ctx.cancelled) and (os.clock() - tFarm) < 2.0 do
                      if Atlas.Events and Atlas.Events.ToolCollect then
                        pcall(Atlas.Events.ToolCollect.FireServer, Atlas.Events.ToolCollect)
                      end
                      pol = polObj and tonumber(polObj.Value) or 0
                      if pol > 0 then break end
                      Atlas.Services.RunService.Heartbeat:Wait()
                    end
                  end
                end
                if pol <= 0 then needPollenOk = false end
              end
              if ownedAct >= 1 and not onCd and needPollenOk and Atlas.Events and Atlas.Events.PlayerActivesCommand then
                local readyAct = true
                if activeSpec.needField then
                  local myHrp = Atlas.Player and Atlas.Player.HRP
                  local curF = myHrp and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(myHrp.Position)
                  if curF and (actName == "Glitter") then
                    local okGb, gStart = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, curF .. " Boost")
                    if okGb and gStart then curF = nil end
                  end
                  if curF and isFieldBlockedByBoss(curF) then
                    curF = nil
                  end
                  if not curF then
                    local f1 = (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or "Sunflower Field"
                    if isFieldBlockedByBoss(f1) then
                      f1 = "Sunflower Field"
                    end
                    if actName == "Glitter" then
                      local okGb, gStart = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, f1 .. " Boost")
                      if okGb and gStart and type(Atlas.State.FieldTokens) == "table" then
                        for candF in pairs(Atlas.State.FieldTokens) do
                          if not isFieldBlockedByBoss(candF) then
                            local okC, cStart = pcall(Atlas.ClientStatCache, Atlas.GameModules.BuffTile.GetBuffInfo, candF .. " Boost")
                            if not (okC and cStart) then
                              f1 = candF
                              break
                            end
                          end
                        end
                      end
                    end
                    Atlas.Movement.GetFieldAtPos(f1, true)
                    readyAct = (Atlas.State.CurrentFieldPos ~= nil and Atlas.Movement.WalkTo(ctx, Atlas.State.CurrentFieldPos, f1) == true)
                  end
                end
                if readyAct then
                  Atlas.UI.Console.status(nil, "Auto Quest: Using", actName, "(" .. titleStr .. ")")
                  pcall(Atlas.Events.PlayerActivesCommand.FireServer, Atlas.Events.PlayerActivesCommand, { Name = actName })
                  if type(stats.PlayerActiveTimes) == "table" then
                    stats.PlayerActiveTimes[actName] = os.time()
                  end
                  questActionBackoff[bKey] = os.clock() + math.max(5, minCd)
                  return true
                end
                if ctx and ctx.cancelled then return true end
              end
              questActionBackoff[bKey] = os.clock() + 30
            -- Path B: Feeding Treats / Fruits / Berries to a bee in Honeycomb (Feed Bees toggle)
            elseif cfg.feedbees and type(stats.Honeycomb) == "table" and Atlas.Events and Atlas.Events.ConstructHiveCellFromEgg then
              local feedKey, feedAmt = nil, nil
              if cleanReq then
                if SAFE_FEED_SET[cleanReq] and (tonumber(eggs[cleanReq]) or 0) >= 1 then
                  feedKey = cleanReq
                  feedAmt = math.min(tonumber(eggs[cleanReq]) or 1, math.max(1, tonumber(item.Remaining) or 1), 1000)
                end
              elseif reqTag == "Fruit" or reqTag == "Fruits" then
                for _, cand in ipairs(SAFE_FRUIT_ORDER) do
                  local have = tonumber(eggs[cand]) or 0
                  if have >= 1 then
                    feedKey = cand
                    feedAmt = math.min(have, math.max(1, tonumber(item.Remaining) or 1), 1000)
                    break
                  end
                end
              elseif reqTag == "Treat" or reqTag == "Treats" then
                local have = tonumber(eggs.Treat) or 0
                if have >= 1 then
                  feedKey = "Treat"
                  feedAmt = math.min(have, math.max(1, tonumber(item.Remaining) or 1), 1000)
                end
              elseif reqTag == nil or reqTag == "" or reqTag == "Any" or reqTag == "Feed" then
                for _, cand in ipairs(SAFE_GENERIC_FEED_ORDER) do
                  local have = tonumber(eggs[cand]) or 0
                  if have >= 1 then
                    feedKey = cand
                    feedAmt = math.min(have, math.max(1, tonumber(item.Remaining) or 1), 1000)
                    break
                  end
                end
              end
              local cellX, cellY = nil, nil
              if feedKey then
                local beeTypesMod = Atlas.Modules and Atlas.Modules.BeeTypes
                local wantBeeNorm = (type(item.BeeType) == "string" and item.BeeType ~= "")
                  and string.gsub(string.gsub(item.BeeType, "%s*Bee$", ""), "%s+", "") or nil
                local wantColor = (type(item.BeeColor) == "string" and item.BeeColor ~= "") and string.lower(item.BeeColor) or nil
                if wantColor == "white" or wantColor == "colorless" then
                  wantColor = "none"
                end
                local bestCellScore = -1
                for colKey, colTbl in pairs(stats.Honeycomb) do
                  if type(colTbl) == "table" then
                    for rowKey, cell in pairs(colTbl) do
                      if type(cell) == "table" and type(cell.Type) == "string" and cell.Type ~= "" then
                        local typeOk = (not wantBeeNorm) or (cell.Type == wantBeeNorm) or (string.gsub(cell.Type, "%s+", "") == wantBeeNorm)
                        local bDef = type(beeTypesMod) == "table" and beeTypesMod[cell.Type] or nil
                        local colorOk = true
                        if wantColor then
                          local bCol = type(bDef) == "table" and (bDef.ColorType or bDef.Color) or nil
                          local normCol = type(bCol) == "string" and string.lower(bCol) or nil
                          if normCol == "white" or normCol == "colorless" then normCol = "none" end
                          colorOk = (normCol == wantColor)
                        end
                        if typeOk and colorOk then
                          local cx = tonumber(colKey) or tonumber(string.match(tostring(colKey), "%d+"))
                          local cy = tonumber(rowKey) or tonumber(string.match(tostring(rowKey), "%d+"))
                          if cx and cy then
                            local favMatch = false
                            if type(bDef) == "table" then
                              local fav = bDef.FavoriteTreat or bDef.FavoriteFruit or bDef.FavTreat
                              if type(fav) == "string" and (fav == feedKey or string.gsub(fav, " ", "") == feedKey) then
                                favMatch = true
                              end
                            end
                            local isGifted = helpers and helpers.isCellGifted and helpers.isCellGifted(cell) or false
                            local lvl = tonumber(cell.Lvl) or 1
                            local sc = (favMatch and (not isGifted and 1000 or 200) or 0) + math.max(0, 30 - lvl)
                            if sc > bestCellScore then
                              bestCellScore = sc
                              cellX, cellY = cx, cy
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
              if feedKey and cellX and cellY and walkToOwnHive(ctx) then
                Atlas.UI.Console.status(nil, "Auto Quest: Feeding", feedAmt .. "x", feedKey, "(" .. titleStr .. ")")
                local okFeed, remFeed, okApply, newHc, newDisc, newUses = pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, cellX, cellY, feedKey, feedAmt, false)
                if okFeed and okApply then
                  if remFeed ~= nil then eggs[feedKey] = remFeed end
                  if type(newHc) == "table" then stats.Honeycomb = newHc end
                  if type(newDisc) == "table" then stats.DiscoveredBees = newDisc end
                  if type(newUses) == "table" then
                    stats.Totals = type(stats.Totals) == "table" and stats.Totals or {}
                    stats.Totals.EggUses = newUses
                  elseif Atlas.GameModules and Atlas.GameModules.ClientStatCache and type(Atlas.GameModules.ClientStatCache.Update) == "function" then
                    pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                  end
                  if Atlas.State and Atlas.State.Quests then
                    Atlas.State.Quests.lastcheck = 0
                  end
                end
                questActionBackoff[bKey] = os.clock() + 4
                return true
              end
              if ctx and ctx.cancelled then return true end
              questActionBackoff[bKey] = os.clock() + 30
            else
              questActionBackoff[bKey] = os.clock() + 30
            end
          else
            questActionBackoff[bKey] = os.clock() + 45
          end
        end
      elseif tType == "Level" and type(item.Level) == "number" and item.Level > 1 then
        local bKey = "Level:" .. titleStr .. ":" .. tostring(item.TaskIdx or item.Description or "")
        if (questActionBackoff[bKey] or 0) <= os.clock() and not (shouldDefer and shouldDefer(25)) then
          local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local eggs = okS and type(stats) == "table" and type(stats.Eggs) == "table" and stats.Eggs or nil
          if eggs and type(stats.Honeycomb) == "table" then
            local treatsHave = tonumber(eggs.Treat) or 0
            local honey = (Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
              and Atlas.Player.LocalPlayer.CoreStats:FindFirstChild("Honey")
              and tonumber(Atlas.Player.LocalPlayer.CoreStats.Honey.Value)) or 0
            local enoughWithoutBuy = (treatsHave > 0)
            if enoughWithoutBuy and not cfg.treats then
              local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
              local tgtBond = type(lvlMap) == "table" and tonumber(lvlMap[item.Level]) or nil
              if tgtBond then
                local minNeedTreats = math.huge
                for _, colTbl in pairs(stats.Honeycomb) do
                  if type(colTbl) == "table" then
                    for _, cell in pairs(colTbl) do
                      if type(cell) == "table" and type(cell.Type) == "string" then
                        local cLvl = tonumber(cell.Lvl) or 1
                        if cLvl < item.Level then
                          local cBond = math.max(tonumber(lvlMap[cLvl]) or 0, tonumber(cell.Bond) or 0)
                          local diffT = math.ceil(math.max(0, tgtBond - cBond) / 10)
                          if diffT > 0 and diffT < minNeedTreats then
                            minNeedTreats = diffT
                          end
                        end
                      end
                    end
                  end
                end
                if minNeedTreats < math.huge and treatsHave < math.min(25, minNeedTreats) then
                  enoughWithoutBuy = false
                end
              end
            end
            if enoughWithoutBuy or (cfg.treats and honey >= 10000) then
              if Atlas.Features and type(Atlas.Features.LevelUpHive) == "function" then
                Atlas.UI.Console.status(nil, "Auto Quest: Leveling bees to Lv." .. tostring(item.Level), "(" .. titleStr .. ")")
                questActionBackoff[bKey] = os.clock() + 15
                local lvRes, lvStatus = Atlas.Features.LevelUpHive(ctx, item.Level, cfg.treats == true, item.BeeType, item.Remaining, item.BeeColor)
                if lvRes == true or lvStatus == "fed" or lvStatus == "purchased" or lvStatus == "done" then
                  Atlas.State.Quests.lastcheck = 0
                  questActionBackoff[bKey] = os.clock() + 5
                  return true
                end
                if ctx and ctx.cancelled then return true end
              end
            end
            questActionBackoff[bKey] = os.clock() + 45
          else
            questActionBackoff[bKey] = os.clock() + 45
          end
        end
      end
    end

    -- Auto-clear Coconut Crab when a tracked quest explicitly requires Coconut Field (e.g. Spirit Bear "Tickle The Wind")
    if cfg.mobs and beeCount >= 35 and isMonsterReady and isMonsterReady("CoconutCrab") then
      local crabKey = "quest_crab_clear"
      if (questActionBackoff[crabKey] or 0) <= os.clock() and not (shouldDefer and shouldDefer(25)) then
        local farmListNow = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.list
        local blockedQuestTitle = nil
        if type(farmListNow) == "table" then
          for _, qf in ipairs(farmListNow) do
            if type(qf) == "table" and qf.Field == "Coconut Field" then
              blockedQuestTitle = tostring(qf.Title or qf.Description or "Coconut Field")
              break
            end
          end
        end
        if blockedQuestTitle then
          local crabTaskFn = nil
          for _, qTask in ipairs((Atlas.TaskManager and Atlas.TaskManager.queue) or {}) do
            if type(qTask) == "table" and qTask.name == "crab" and type(qTask.fn) == "function" then
              crabTaskFn = qTask.fn
              break
            end
          end
          if crabTaskFn then
            Atlas.UI.Console.status(nil, "Auto Quest: Clearing Coconut Crab for Coconut Field", "(" .. blockedQuestTitle .. ")")
            local bRes = crabTaskFn(ctx)
            if bRes == "farm" then
              return "farm"
            elseif bRes then
              Atlas.State.Quests.lastcheck = 0
              questActionBackoff[crabKey] = os.clock() + 30
              return true
            end
            questActionBackoff[crabKey] = os.clock() + 180
          end
        end
      end
    end
  end

  Atlas.TaskManager:Add("questspriority", task_Questspriority, nil, "questspriority", { "passive" })
end

function M.registerQuestFarming(Atlas)
  local isMonsterReady = Atlas.Features.IsMonsterReady

  local function isFieldBlockedByBoss(fieldName)
    if fieldName == "Stump Field" and isMonsterReady and isMonsterReady("StumpSnail") then
      return true
    end
    if fieldName == "Coconut Field" and isMonsterReady and isMonsterReady("CoconutCrab") then
      return true
    end
    if fieldName == "Mountain Top Field" then
      local m = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.mondo
      if m ~= nil and (m == true or m.Parent ~= nil) then
        return true
      end
    end
    return false
  end

  -- === Task: planterfield ===
  local function task_Planterfield()
    if Atlas.Config and Atlas.Config.autoquest and Atlas.Config.autoquest.enabled and Atlas.State and Atlas.State.Quests then
      if (os.clock() - (Atlas.State.Quests.lastcheck or 0)) > 1.0 then
        pcall(Atlas.State.Quests.Refresh, Atlas.State.Quests)
      end
      if type(Atlas.State.Quests.list) == "table" then
        for _, qIt in ipairs(Atlas.State.Quests.list) do
          if type(qIt) == "table" and (not qIt.Field or not isFieldBlockedByBoss(qIt.Field)) then
            return
          end
        end
      end
    end
    local activePlanters = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
      or (Atlas.Runtime and Atlas.Runtime.getUpvalue and Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1))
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
      for _, p in pairs(activePlanters) do
        if type(p) == "table" and p.IsMine and p.Active ~= false and not p.Collected and type(p.GrowthPercent) == "number" and p.GrowthPercent < 1 and p.Pos then
          local potName = p.PotModel and p.PotModel.Name or nil
          local pType = p.Type
          local def = planterMap and pType and (planterMap[pType] or (type(pType) == "string" and planterMap[pType .. "Planter"])) or nil
          local dispName = (def and def.DisplayName) or potName
          if (potName and potName == targetPlanter) or (dispName and dispName == targetPlanter) then
            local fieldName = Atlas.Movement.RawHelper(p.Pos)
            if type(fieldName) == "string" and #fieldName > 0 and not isFieldBlockedByBoss(fieldName) then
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
      for _, p in pairs(activePlanters) do
        if type(p) == "table" and p.IsMine and p.Active ~= false and not p.Collected and type(p.GrowthPercent) == "number" and p.GrowthPercent < 1 and p.Pos then
          local fieldName = Atlas.Movement.RawHelper(p.Pos)
          if type(fieldName) == "string" and #fieldName > 0 and not isFieldBlockedByBoss(fieldName) then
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
    if not enabled then
      Atlas.State.Quests.tasks = {}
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
      if Atlas.ConnectionManager.duped then Atlas.ConnectionManager.duped((enabled and aqCfg.dupedtokens) or false) end
      if Atlas.ConnectionManager.alerts then Atlas.ConnectionManager.alerts((enabled and aqCfg.dupedtokens) or false) end
      if Atlas.ConnectionManager.flowers then Atlas.ConnectionManager.flowers((enabled and (aqCfg.ants or aqCfg.pollen)) or false) end
      if Atlas.ConnectionManager.blooms then Atlas.ConnectionManager.blooms((enabled and aqCfg.nearblooms) or false) end
      if Atlas.ConnectionManager.marks then Atlas.ConnectionManager.marks((enabled and aqCfg.pollen) or false) end
    end
    local overlapTrk = Atlas._R and Atlas._R[144]
    if overlapTrk and type(overlapTrk.task) == "function" then
      overlapTrk:task((enabled and aqCfg.pollen) or false)
    end
    if Atlas.State.Timers then
      if Atlas.State.Timers.puffshrooms then Atlas.State.Timers.puffshrooms() end
      if Atlas.State.Timers.planters then Atlas.State.Timers.planters() end
      if Atlas.State.Timers.petals then Atlas.State.Timers.petals() end
    end
  end

  local toolEquipBackoff = {}

  local function isSameQuestItem(cur, item)
    if type(cur) ~= "table" or type(item) ~= "table" then
      return false
    end
    if cur.Title ~= item.Title or cur.Type ~= item.Type then
      return false
    end
    if cur.TaskIdx ~= nil and item.TaskIdx ~= nil then
      return cur.TaskIdx == item.TaskIdx
    end
    return cur.Description == item.Description and cur.Field == item.Field and cur.Color == item.Color
  end

  local function pickAccessibleColorField(pref, fallbacks, fieldTokens)
    if type(pref) == "string" and fieldTokens[pref] and not isFieldBlockedByBoss(pref) then
      return pref
    end
    for _, cand in ipairs(fallbacks) do
      if fieldTokens[cand] and not isFieldBlockedByBoss(cand) then
        return cand
      end
    end
    return nil
  end

  local function pickLiveFlowerEventField(wantKind, cfg, fieldTokens)
    local leavesTrk = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.leaves
    if type(leavesTrk) ~= "table" then
      return nil
    end
    local curField = Atlas.State and Atlas.State.CurrentField
    local nowClock = os.clock()
    local isRecent = Atlas.Movement and Atlas.Movement.IsRecentlyReached
    local counts = {}
    local curCount = 0
    for k, info in pairs(leavesTrk) do
      if k and k.Parent and type(info) == "table" then
        local partAlive = (not info.Particle) or (info.Particle.Parent and info.Particle.Enabled ~= false)
        local ttl = (info.Kind == "Sparkles") and 60 or 15
        local fresh = (not info.AddedAt) or ((nowClock - info.AddedAt) <= ttl)
        local kindMatch = (not wantKind) or (info.Kind == wantKind) or (info.Kind == nil)
        if partAlive and fresh and kindMatch and not (isRecent and isRecent(leavesTrk, k)) then
          local fName = info.Field or (k.Position and Atlas.Movement and Atlas.Movement.RawHelper and Atlas.Movement.RawHelper(k.Position))
          if fName and fieldTokens[fName] and not isFieldBlockedByBoss(fName) then
            counts[fName] = (counts[fName] or 0) + 1
            if fName == curField then
              curCount = curCount + 1
            end
          end
        end
      end
    end
    if curField and curCount > 0 then
      return curField
    end
    local bestField, bestCount = nil, 0
    for fName, cnt in pairs(counts) do
      if cnt > bestCount or (cnt == bestCount and (not bestField or fName < bestField)) then
        bestField = fName
        bestCount = cnt
      end
    end
    return bestField
  end

  local function pickAnyQuestField(cfg, fieldTokens)
    local qdActive = Atlas.Config and ((Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) or (Atlas.Config.autoquest and Atlas.Config.autoquest.enabled))
    local qdBest = (qdActive and Atlas.State and Atlas.State.QuestDirector and Atlas.State.QuestDirector.bestField) or nil
    local candidates = {
      qdBest or false,
      (Atlas.Config and Atlas.Config.autofarm and Atlas.Config.autofarm.field1) or false,
      cfg.bestwhitefield or false,
      cfg.bestbluefield or false,
      cfg.bestredfield or false,
      "Dandelion Field",
      "Sunflower Field",
    }
    for _, cand in ipairs(candidates) do
      if type(cand) == "string" and fieldTokens[cand] and not isFieldBlockedByBoss(cand) then
        return cand
      end
    end
    for fName in pairs(fieldTokens) do
      if not isFieldBlockedByBoss(fName) then
        return fName
      end
    end
    return nil
  end

  local function getCollectorRank(toolName)
    if type(toolName) ~= "string" then return 0 end
    local idx = table.find(Atlas.State.Quests.tools, toolName)
    return idx or 0
  end

  local function restorePrevQuestTool(ctx)
    local prevTool = Atlas.State and Atlas.State.Quests and Atlas.State.Quests.PrevCollector
    if type(prevTool) ~= "string" or prevTool == "" then
      return false
    end
    if (toolEquipBackoff["__restore__"] or 0) > os.clock() then
      return false
    end
    local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not (okS and type(stats) == "table") then
      return false
    end
    if stats.EquippedCollector == prevTool then
      Atlas.State.Quests.PrevCollector = nil
      return false
    end
    -- NEVER downgrade if player upgraded to a higher-tier collector (e.g. Petal Wand > Porcelain Dipper)!
    local curRank = getCollectorRank(stats.EquippedCollector)
    local prevRank = getCollectorRank(prevTool)
    if curRank > 0 and prevRank > 0 and curRank > prevRank then
      Atlas.State.Quests.PrevCollector = nil
      return false
    end
    toolEquipBackoff["__restore__"] = os.clock() + 30
    if Atlas.Features and type(Atlas.Features.EquipGear) == "function" then
      Atlas.Features.EquipGear(ctx, prevTool)
      local okS2, st2 = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
      if okS2 and type(st2) == "table" and st2.EquippedCollector == prevTool then
        Atlas.State.Quests.PrevCollector = nil
      end
      return true
    end
    return false
  end
  Atlas.Features.RestoreQuestTool = restorePrevQuestTool

  local function ensureQuestTool(ctx, item, cfg)
    if not (cfg.tools and type(item.Tool) == "string" and item.Tool ~= "") then
      return restorePrevQuestTool(ctx)
    end
    local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not (okS and type(stats) == "table") then
      return false
    end
    if stats.EquippedCollector == item.Tool then
      return false
    end
    local owned = false
    if type(stats.Collectors) == "table" then
      for _, c in ipairs(stats.Collectors) do
        if c == item.Tool then
          owned = true
          break
        end
      end
    end
    if not owned then
      toolEquipBackoff[item.Tool] = os.clock() + 120
      return "unowned"
    end
    if (toolEquipBackoff[item.Tool] or 0) > os.clock() then
      return false
    end
    if not Atlas.State.Quests.PrevCollector and type(stats.EquippedCollector) == "string" and stats.EquippedCollector ~= "" then
      Atlas.State.Quests.PrevCollector = stats.EquippedCollector
    end
    toolEquipBackoff[item.Tool] = os.clock() + 30
    if Atlas.Features and type(Atlas.Features.EquipGear) == "function" then
      Atlas.Features.EquipGear(ctx, item.Tool)
      return true
    end
    return false
  end

  local function fieldMatchesQuestColor(fieldName, qColor)
    if type(fieldName) ~= "string" or type(qColor) ~= "string" then
      return false
    end
    local qd = Atlas.Features and Atlas.Features.QuestDirector
    local meta = qd and qd.FieldMeta and qd.FieldMeta[fieldName]
    if meta and type(meta.colors) == "table" then
      return (meta.colors[qColor] or 0) >= 0.45
    end
    local fz = workspace and workspace:FindFirstChild("FlowerZones")
    local z = fz and fz:FindFirstChild(fieldName)
    local cg = z and z:FindFirstChild("ColorGroup")
    return cg and cg.Value == qColor
  end

  local function applyCoProgressQuestHelpers(ctx, targetField, primaryItem)
    if not targetField or not (Atlas.State and Atlas.State.Quests) then
      return
    end
    local cfg = (Atlas.Config and Atlas.Config.autoquest) or {}
    if not cfg.enabled then
      return
    end
    local list = Atlas.State.Quests.list
    if type(list) ~= "table" then
      return
    end
    local qTasks = Atlas.State.Quests.tasks
    if type(qTasks) ~= "table" then
      qTasks = {}
      Atlas.State.Quests.tasks = qTasks
    end
    for _, other in ipairs(list) do
      if other ~= primaryItem and type(other) == "table" then
        local colorMatch = (not other.Field) and (type(other.Color) == "string") and fieldMatchesQuestColor(targetField, other.Color)
        local sameOrAny = (other.Field == targetField) or (other.Type2 == "Any") or colorMatch
        if sameOrAny then
          if other.Type == "Goo" and cfg.goomethod == "Gumdrops" and ctx then
            ctx.Gumdrops = true
          end
          if other.NeedBubbles then qTasks.bubbles = true end
          if other.NeedFlames then qTasks.flames = true end
          if other.NeedHoneyToken then qTasks.honeytokens = true end
          if other.NeedMarks then qTasks.marks = true end
          if other.NeedSparkles then qTasks.sparkles = true end
          if other.NeedLeaves then qTasks.leaves = true end
          if other.NeedGenericTokens then qTasks.generictokens = true end
          if type(other.TokenIcons) == "table" then
            qTasks.tokenIcons = qTasks.tokenIcons or {}
            for aid in pairs(other.TokenIcons) do
              qTasks.tokenIcons[aid] = true
            end
          end
          if other.Type == "Duped" and other.Field == targetField then
            qTasks.dupedtokens = true
          end
          if other.Type == "Blooms" and other.Field == targetField then
            if cfg.nearblooms then
              qTasks.blooms = true
              qTasks.nearblooms = true
            end
            qTasks.petals = true
          end
        end
      end
    end
    if qTasks.sparkles or qTasks.leaves then
      if Atlas.ConnectionManager and Atlas.ConnectionManager.flowers then
        Atlas.ConnectionManager.flowers(true)
      end
      if Atlas.State.Trackers and type(Atlas.State.Trackers.leaves) == "table" and next(Atlas.State.Trackers.leaves) ~= nil
        and Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.leaves = true
      end
    end
  end
  Atlas.Features.ApplyCoProgressQuestHelpers = applyCoProgressQuestHelpers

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

      if tType == "Farm" or tType == "Goo" or tType == "Tokens" or tType == "Bubbles" or tType == "Flames" then
        local isGoo = (tType == "Goo")
        local target = nil
        local labelWhat = isGoo and "goo"
          or (tType == "Tokens" and "tokens")
          or (tType == "Bubbles" and "bubbles")
          or (tType == "Flames" and "flames")
          or "pollen"

        if item.Field then
          if not isFieldBlockedByBoss(item.Field) then
            target = item.Field
          end
        elseif item.Color == "Blue" then
          target = pickAccessibleColorField(cfg.bestbluefield, { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field" }, fieldTokens)
          if tType == "Farm" then labelWhat = "blue pollen" end
        elseif item.Color == "Red" then
          target = pickAccessibleColorField(cfg.bestredfield, { "Pepper Patch", "Rose Field", "Strawberry Field", "Mushroom Field" }, fieldTokens)
          if tType == "Farm" then labelWhat = "red pollen" end
        elseif item.Color == "White" then
          target = pickAccessibleColorField(cfg.bestwhitefield, { "Pumpkin Patch", "Pineapple Patch", "Spider Field", "Dandelion Field" }, fieldTokens)
          if tType == "Farm" then labelWhat = "white pollen" end
        elseif item.Type2 == "Any" then
          local lootGuardField = (Atlas.State._sparkleLootUntil and os.clock() < Atlas.State._sparkleLootUntil
            and Atlas.State._sparkleLootField and Atlas.State._sparkleLootField == Atlas.State.CurrentField
            and fieldTokens[Atlas.State.CurrentField] and not isFieldBlockedByBoss(Atlas.State.CurrentField))
            and Atlas.State.CurrentField or nil
          if item.NeedSparkles then
            target = lootGuardField or pickLiveFlowerEventField("Sparkles", cfg, fieldTokens) or pickAnyQuestField(cfg, fieldTokens)
            labelWhat = "sparkle tokens"
          elseif item.NeedLeaves then
            target = lootGuardField or pickLiveFlowerEventField("LeafBurst", cfg, fieldTokens) or pickAnyQuestField(cfg, fieldTokens)
            labelWhat = "leaf tokens"
          else
            target = pickAnyQuestField(cfg, fieldTokens)
          end
        elseif isGoo and cfg.goomethod == "Gumdrops" then
          ctx.Gumdrops = true
        end

        if target then
          local toolRes = ensureQuestTool(ctx, item, cfg)
          if toolRes == "unowned" then
            continue
          elseif toolRes == true then
            return true
          end
          local qLabel = "Auto Quest: Collecting " .. labelWhat .. " in " .. target .. " (" .. titleStr .. ")"
          Atlas.State.Quests.CurrentLabel = qLabel
          if not isSameQuestItem(Atlas.State.Quests.Current, item) or Atlas.State.LastStatusText ~= qLabel then
            Atlas.UI.Console.status(true, qLabel)
            Atlas.State.Quests.Current = item
          end
          if target ~= Atlas.State.CurrentField then
            Atlas.Movement.GetFieldAtPos(target, true)
          end
          if isGoo and cfg.goomethod == "Gumdrops" then
            ctx.Gumdrops = true
          end
          if item.NeedBubbles then
            Atlas.State.Quests.tasks.bubbles = true
          end
          if item.NeedFlames then
            Atlas.State.Quests.tasks.flames = true
          end
          if item.NeedHoneyToken then
            Atlas.State.Quests.tasks.honeytokens = true
          end
          if item.NeedMarks then
            Atlas.State.Quests.tasks.marks = true
          end
          if item.NeedSparkles then
            Atlas.State.Quests.tasks.sparkles = true
          end
          if item.NeedLeaves then
            Atlas.State.Quests.tasks.leaves = true
          end
          if item.NeedGenericTokens then
            Atlas.State.Quests.tasks.generictokens = true
          end
          if type(item.TokenIcons) == "table" then
            Atlas.State.Quests.tasks.tokenIcons = Atlas.State.Quests.tasks.tokenIcons or {}
            for aid in pairs(item.TokenIcons) do
              Atlas.State.Quests.tasks.tokenIcons[aid] = true
            end
          end
          -- OR-in co-progressable quest helpers from other active tasks matching target field, color-match, or Any field
          applyCoProgressQuestHelpers(ctx, target, item)
          return "farm"
        end
      elseif tType == "Duped" then
        if item.Field and not isFieldBlockedByBoss(item.Field) then
          if restorePrevQuestTool(ctx) then
            return true
          end
          local qLabel = "Auto Quest: Collecting duped tokens in " .. item.Field .. " (" .. titleStr .. ")"
          Atlas.State.Quests.CurrentLabel = qLabel
          if not isSameQuestItem(Atlas.State.Quests.Current, item) or Atlas.State.LastStatusText ~= qLabel then
            Atlas.UI.Console.status(true, qLabel)
            Atlas.State.Quests.Current = item
          end
          if item.Field ~= Atlas.State.CurrentField then
            Atlas.Movement.GetFieldAtPos(item.Field, true)
          end
          Atlas.State.Quests.tasks.dupedtokens = true
          return "farm"
        end
      elseif tType == "Blooms" then
        if item.Field then
          if not isFieldBlockedByBoss(item.Field) then
            if restorePrevQuestTool(ctx) then
              return true
            end
            local qLabel = "Auto Quest: Collecting petals in " .. item.Field .. " (" .. titleStr .. ")"
            Atlas.State.Quests.CurrentLabel = qLabel
            if not isSameQuestItem(Atlas.State.Quests.Current, item) or Atlas.State.LastStatusText ~= qLabel then
              Atlas.UI.Console.status(true, qLabel)
              Atlas.State.Quests.Current = item
            end
            if item.Field ~= Atlas.State.CurrentField then
              Atlas.Movement.GetFieldAtPos(item.Field, true)
            end
            if cfg.nearblooms then
              Atlas.State.Quests.tasks.blooms = true
              Atlas.State.Quests.tasks.nearblooms = true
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
              if restorePrevQuestTool(ctx) then
                return true
              end
              local qLabel = "Auto Quest: Collecting " .. string.lower(tostring(item.Color)) .. " petals in " .. chosenField .. " (" .. titleStr .. ")"
              Atlas.State.Quests.CurrentLabel = qLabel
              if not isSameQuestItem(Atlas.State.Quests.Current, item) or Atlas.State.LastStatusText ~= qLabel then
                Atlas.UI.Console.status(true, qLabel)
                Atlas.State.Quests.Current = item
              end
              if chosenField ~= Atlas.State.CurrentField then
                Atlas.Movement.GetFieldAtPos(chosenField, true)
              end
              if cfg.nearblooms then
                Atlas.State.Quests.tasks.blooms = true
                Atlas.State.Quests.tasks.nearblooms = true
              end
              Atlas.State.Quests.tasks.petals = true
              return "farm"
            end
          end
        end
      end
    end
    if restorePrevQuestTool(ctx) then
      return true
    end
  end

  Atlas.TaskManager:Add("quests", task_Quests, nil, "quests")
end

return M
