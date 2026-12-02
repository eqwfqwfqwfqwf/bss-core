-- ============================================================================
-- Atlas BSS :: features/quests.lua
-- NPC dialog engine, quest refresh/parser, auto claim quests, quest priority & active quest farming
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

local M = {}

function M.initCore(Atlas)
  local _RT = Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  Atlas.State.Quests = {
    tasks = {},
    lastcheck = 0,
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
      Cyan = { "Stump Field", "Pumpkin Patch", "Pineapple Patch", "Blue Flower Field" },
      Scarlet = { "Pepper Patch", "Mountain Top Field", "Rose Field" },
      Violet = { "Rose Field", "Clover Field" },
      Merigold = { "Sunflower Field", "Mountain Top Field" },
    },
  }
  Atlas.State.Quests.Dialog = function(ctx, p2)
    local i, item, packed, v11, v13, v14, v15, visible
    local _dlgStart = os.clock()
    local _forStack = {}
    local _pc = 6
    while _pc do
      if _pc <= 84 then
        if _pc <= 49 then
          if _pc <= 36 then
            if _pc <= 26 then
              if _pc <= 6 then
                local _pg = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("PlayerGui")
                local _cam = _pg and _pg:FindFirstChild("Camera")
                local _ctrls = _cam and _cam:FindFirstChild("Controllers")
                local _npc = _ctrls and _ctrls:FindFirstChild("NPC")
                v11 = _npc and _npc:FindFirstChild("IncrementDialogue")
                v13 = p2 and p2:FindFirstChild("OptionFrame")
                _dlgStart = os.clock()
                v14 = Atlas.State.Quests.rbc
                if v14 then
                  _pc = 113
                else
                  _pc = 62
                end
              else
                if v13 and v13.Visible then
                  _pc = 69
                else
                  _pc = 146
                end
              end
            else
              if _pc <= 29 then
                if (os.clock() - _dlgStart) > 20 or not (Atlas.Player.IsAlive and Atlas.Player.IsAlive()) then
                  _pc = 120
                elseif p2 and p2.Visible and Atlas.Services.RunService.Heartbeat:Wait() then
                  _pc = 47
                else
                  _pc = 120
                end
              else
                if Atlas.Runtime.clickButton then
                  Atlas.Runtime.clickButton(visible, v13, 0.15)
                else
                  Atlas.ClientStatCache(Atlas.Runtime.fireSignal, visible.MouseButton1Click)
                end
                _pc = 29
              end
            end
          else
            if _pc <= 47 then
              if _pc <= 43 then
                visible = v13.Option2.Visible
                if visible then
                  _pc = 71
                else
                  _pc = 73
                end
              else
                if ctx.cancelled then
                  _pc = 53
                else
                  _pc = 26
                end
              end
            else
              table.remove(_forStack)
              _pc = 36
            end
          end
        else
          if _pc <= 69 then
            if _pc <= 59 then
              if _pc <= 53 then
                return true
              else
                visible = v13.Option3.Visible
                if visible then
                  _pc = 168
                else
                  _pc = 43
                end
              end
            else
              if _pc <= 62 then
                v15 = not v14
                if v14 and not string.find(p2.TextBox.Text, "BEEP", 1, true) and not string.find(p2.TextBox.Text, "Welcome User", 1, true) then
                  _pc = 84
                else
                  _pc = 29
                end
              else
                visible = not v14
                if v14 then
                  _pc = 189
                else
                  _pc = 59
                end
              end
            end
          else
            if _pc <= 73 then
              if _pc <= 71 then
                visible = v13.Option2
                _pc = 192
              else
                visible = v13.Option1
                if v15 then
                  _pc = 151
                else
                  _pc = 191
                end
              end
            else
              Atlas.UI.Controls.ToggleSwitch(Atlas.UI.Elements.rbc.enabled, false)
              v15 = true
              v14 = nil
              _pc = 29
            end
          end
        end
      else
        if _pc <= 146 then
          if _pc <= 130 then
            if _pc <= 120 then
              if _pc <= 113 then
                v14 = os.clock() - Atlas.State.Quests.rbc < 0.1
                _pc = 62
              else
                return
              end
            else
              if _pc <= 121 then
                if item:IsA("TextButton") and item.Visible and string.find(item.Text, "Cancel", 1, true) then
                  _pc = 183
                else
                  _pc = 130
                end
              else
                local _lf = _forStack[#_forStack]
                local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                if _gv0 ~= nil then
                  _lf.ctrl = _gv0
                  i = _gv0
                  item = _gv1
                  _pc = 121
                else
                  _pc = 49
                end
              end
            end
          else
            if _pc <= 145 then
              if _pc <= 142 then
                visible = v13.Option2
                _pc = 36
              else
                if v15 then
                  _pc = 151
                else
                  _pc = 191
                end
              end
            else
              if v11 then
                pcall(Atlas.ClientStatCache, v11.Invoke, v11)
              else
                _pc = 120
                continue
              end
              _pc = 29
            end
          end
        else
          if _pc <= 189 then
            if _pc <= 168 then
              if _pc <= 151 then
                packed = table.pack(v13:GetChildren())
                do local _i, _s, _c = ipairs(table.unpack(packed, 1, packed.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                _pc = 130
              else
                visible = v13.Option3
                _pc = 193
              end
            else
              if _pc <= 183 then
                visible = item
                _pc = 49
              else
                if visible then
                  _pc = 145
                else
                  _pc = 73
                end
              end
            end
          else
            if _pc <= 192 then
              if _pc <= 191 then
                if v14 and (string.find(visible.Text, "Present", 1, true) and v13.Option2.Visible) then
                  _pc = 142
                else
                  _pc = 36
                end
              else
                if visible then
                  _pc = 145
                else
                  _pc = 73
                end
              end
            else
              if visible then
                _pc = 145
              else
                _pc = 43
              end
            end
          end
        end
      end
    end
  end
  Atlas.State.Quests.CheckNpc = function(p1, p2, p3)
    local v2
    if not (p1 ~= "Black Bear" or p3.Repeatable) then
      v2 = p2.blackbear
      if v2 then
        return v2
      end
    end
    if p1 == "Mother Bear" then
      v2 = p2.motherbear
      if v2 then
        return v2
      end
    end
    if p1 == "Panda Bear" then
      v2 = p2.pandabear
      if v2 then
        return v2
      end
    end
    if p1 == "Science Bear" then
      v2 = p2.sciencebear
      if v2 then
        return v2
      end
    end
    if p1 == "Dapper Bear" then
      v2 = p2.dapperbear
      if v2 then
        return v2
      end
    end
    if p1 == "Onett" then
      v2 = p2.onett
      if v2 then
        return v2
      end
    end
    if p1 == "Spirit Bear" then
      v2 = p2.spiritbear
      if v2 then
        return v2
      end
    end
    if not (p1 ~= "Black Bear" or not p3.Repeatable) then
      v2 = p2.blackbear2
      if v2 then
        return v2
      end
    end
    if p1 == "Brown Bear" then
      v2 = p2.brownbear
      if v2 then
        return v2
      end
    end
    if p1 == "Bucko Bee" then
      v2 = p2.buckobee
      if v2 then
        return v2
      end
    end
    if p1 == "Riley Bee" then
      v2 = p2.rileybee
      if v2 then
        return v2
      end
    end
    if p1 == "Honey Bee" then
      v2 = p2.honeybee
      if v2 then
        return v2
      end
    end
    if p1 == "Polar Bear" then
      v2 = p2.polarbear
      if v2 then
        return v2
      end
    end
    if p1 == "Stick Bug" then
      v2 = p2.stickbug
      if v2 then
        return v2
      end
    end
    if string.find(p1, "Gummy Bear", 1, true) then
      v2 = p2.gummybear
      if v2 then
        return v2
      end
    end
    v2 = string.find(p1, "Bee Bear", 1, true)
    if v2 then
      return p2.beebear
    else
      return v2
    end
  end
  Atlas.State.Quests.Refresh = function(p1)
    local i, item, v3, k, v, v6, k2, v8, v9, v10, v11, v12
    local v13, v14, v18, v20, v22, v23, v25, v27
    local _forStack = {}
    local _pc = 3
    while _pc do
      if _pc <= 433 then
        if _pc <= 265 then
          if _pc <= 149 then
            if _pc <= 93 then
              if _pc <= 64 then
                if _pc <= 60 then
                  if _pc <= 56 then
                    if _pc <= 3 then
                      v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                      v11 = Atlas.Config.autoquest
                      v18 = {}
                      v20 = {}
                      v22 = {}
                      v23 = {}
                      do local _i, _s, _c = ipairs(v9.Quests.Active); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 911
                    else
                      v8 = v11.xmas
                      if v8 then
                        _pc = 236
                      else
                        _pc = 149
                      end
                    end
                  else
                    v8 = v12.Name
                    _pc = 895
                  end
                else
                  if _pc <= 63 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 790
                    else
                      _pc = 873
                    end
                  else
                    v27.Type = "Ant"
                    table.insert(v20, v27)
                    _pc = 63
                  end
                end
              else
                if _pc <= 81 then
                  if _pc <= 77 then
                    v8 = v25.Description
                    if type(v8) ~= "string" then
                      _pc = 588
                    else
                      _pc = 81
                    end
                  else
                    k2 = v8
                    _pc = 593
                  end
                else
                  if _pc <= 83 then
                    v27.Type2 = "Color"
                    v27.Color = v25.Color
                    v27.Amount = k2
                    v27.NPC = v12.NPC
                    table.insert(v18, v27)
                    _pc = 63
                  else
                    if v27.Type ~= "Puffshrooms" then
                      _pc = 198
                    else
                      _pc = 243
                    end
                  end
                end
              end
            else
              if _pc <= 127 then
                if _pc <= 105 then
                  if _pc <= 102 then
                    if _pc <= 96 then
                      k2 = v11.ants
                      if k2 then
                        _pc = 127
                      else
                        _pc = 248
                      end
                    else
                      v8 = v25.Tag[3]
                      if k2 then
                        _pc = 469
                      else
                        _pc = 899
                      end
                    end
                  else
                    v10 = Atlas.ClientStatCache(Atlas.Modules.Quests.Progress, nil, v12.Name, v9)
                    if v10 and type(v10) == "table" then
                      _pc = 158
                    else
                      _pc = 911
                    end
                  end
                else
                  if _pc <= 113 then
                    k2 = Atlas.Player.BeeCount >= 20
                    if k2 and string.find(v25.MonsterType, "Ant", 1, true) then
                      _pc = 471
                    else
                      _pc = 248
                    end
                  else
                    k2 = v25.Type == "Defeat Monsters"
                    _pc = 921
                  end
                end
              else
                if _pc <= 140 then
                  if _pc <= 132 then
                    if v27.Type then
                      _pc = 77
                    else
                      _pc = 63
                    end
                  else
                    table.insert(v20, v27)
                    _pc = 63
                  end
                else
                  if _pc <= 148 then
                    if k2 then
                      _pc = 63
                    else
                      _pc = 899
                    end
                  else
                    v8 = v12.Theme ~= "Xmas"
                    if v8 then
                      _pc = 818
                    else
                      _pc = 911
                    end
                  end
                end
              end
            end
          else
            if _pc <= 198 then
              if _pc <= 180 then
                if _pc <= 166 then
                  if _pc <= 158 then
                    if _pc <= 152 then
                      k2 = v25.Tag[4]
                      if k2 then
                        _pc = 916
                      else
                        _pc = 102
                      end
                    else
                      do local _i, _s, _c = pairs(v10); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 63
                    end
                  else
                    v8 = not v12.Hidden
                    if v8 then
                      _pc = 810
                    else
                      _pc = 911
                    end
                  end
                else
                  if _pc <= 178 then
                    v25 = v12.Tasks[k]
                    v27 = {}
                    k2 = v11.pollen
                    if k2 and v25.Type == "Collect Pollen" then
                      _pc = 619
                    else
                      _pc = 217
                    end
                  else
                    v27.Type = "Mob"
                    _pc = 132
                  end
                end
              else
                if _pc <= 188 then
                  if _pc <= 185 then
                    v27.Type = "Goo"
                    _pc = 132
                  else
                    k2 = v25.Tag
                    if k2 and table.find(Atlas.State.Quests.tools, v25.Tag) then
                      _pc = 878
                    else
                      _pc = 869
                    end
                  end
                else
                  if _pc <= 191 then
                    v27.Field = Atlas.State.Trackers.corruptedfield
                    v27.NPC = v12.NPC
                    table.insert(v18, v27)
                    _pc = 63
                  else
                    if v27.Type ~= "Ant" then
                      _pc = 569
                    else
                      _pc = 140
                    end
                  end
                end
              end
            else
              if _pc <= 243 then
                if _pc <= 236 then
                  if _pc <= 217 then
                    if _pc <= 213 then
                      v12 = Atlas.Modules.QuestTypes[item.Name]
                      if v12 then
                        _pc = 166
                      else
                        _pc = 239
                      end
                    else
                      k2 = v11.goo
                      if k2 and v25.Type == "Collect Goo" then
                        _pc = 185
                      else
                        _pc = 96
                      end
                    end
                  else
                    v8 = v12.Theme == "Xmas"
                    _pc = 920
                  end
                else
                  if _pc <= 239 then
                    v8 = v12
                    if v8 then
                      _pc = 810
                    else
                      _pc = 911
                    end
                  else
                    v27.Field = v25.Zone
                    table.insert(v23, v27)
                    _pc = 63
                  end
                end
              else
                if _pc <= 256 then
                  if _pc <= 248 then
                    k2 = v11.mobs
                    if k2 and v25.Type == "Defeat Monsters" then
                      _pc = 180
                    else
                      _pc = 433
                    end
                  else
                    k2 = v11.sharebeans
                    if k2 and v25.Type == "Share Jelly Beans" then
                      _pc = 364
                    else
                      _pc = 380
                    end
                  end
                else
                  if _pc <= 260 then
                    k2 = v25.Type == "Use Items"
                    if k2 and v25.Item ~= "RoyalJelly" then
                      _pc = 311
                    else
                      _pc = 349
                    end
                  else
                    v27.Type = "Blooms"
                    _pc = 132
                  end
                end
              end
            end
          end
        else
          if _pc <= 349 then
            if _pc <= 311 then
              if _pc <= 281 then
                if _pc <= 275 then
                  if _pc <= 271 then
                    if _pc <= 268 then
                      k2 = v25.Type == "Use Items"
                      if k2 and v25.Item == "RoyalJelly" then
                        _pc = 330
                      else
                        _pc = 328
                      end
                    else
                      if Atlas.State.FieldTokens[v25.Zone] then
                        _pc = 335
                      else
                        _pc = 275
                      end
                    end
                  else
                    k2 = v11.nearblooms or v11.petals
                    if k2 then
                      _pc = 351
                    else
                      _pc = 371
                    end
                  end
                else
                  if _pc <= 278 then
                    k2 = v25.Type == "Collect Tokens"
                    if k2 and type(v25.Tag) == "string" and string.find(v25.Tag, "Planter", 1, true) then
                      _pc = 304
                    else
                      _pc = 301
                    end
                  else
                    k2 = v25.Type == "Collect Items"
                    if k2 and v25.Source == "Planter" then
                      _pc = 298
                    else
                      _pc = 321
                    end
                  end
                end
              else
                if _pc <= 301 then
                  if _pc <= 298 then
                    v27.Type = "Planter Items"
                    _pc = 132
                  else
                    k2 = v11.planters
                    if k2 then
                      _pc = 281
                    else
                      _pc = 321
                    end
                  end
                else
                  if _pc <= 304 then
                    v27.Type = "Planter Tokens"
                    _pc = 132
                  else
                    v27.Type = "Items"
                    _pc = 132
                  end
                end
              end
            else
              if _pc <= 330 then
                if _pc <= 325 then
                  if _pc <= 323 then
                    if _pc <= 321 then
                      if v11.planters and not (v25.Type ~= "Collect Nectar" or not v25.NectarType) then
                        _pc = 325
                      else
                        _pc = 132
                      end
                    else
                      k2 = v11.planters
                      if k2 then
                        _pc = 278
                      else
                        _pc = 301
                      end
                    end
                  else
                    v27.Type = "Planter Nectar"
                    _pc = 132
                  end
                else
                  if _pc <= 328 then
                    k2 = v11.feedbees
                    if k2 then
                      _pc = 260
                    else
                      _pc = 349
                    end
                  else
                    v27.Type = "RJ"
                    _pc = 132
                  end
                end
              else
                if _pc <= 341 then
                  if _pc <= 335 then
                    v27.Type = "Puffshrooms"
                    _pc = 132
                  else
                    v27.Type = "Level"
                    _pc = 132
                  end
                else
                  if _pc <= 344 then
                    if k2 then
                      _pc = 335
                    else
                      _pc = 275
                    end
                  else
                    k2 = v11.levelbees
                    if k2 then
                      _pc = 359
                    else
                      _pc = 323
                    end
                  end
                end
              end
            end
          else
            if _pc <= 388 then
              if _pc <= 367 then
                if _pc <= 359 then
                  if _pc <= 354 then
                    if _pc <= 351 then
                      k2 = v25.Type == "Have Total"
                      _pc = 922
                    else
                      k2 = type(v25.Tag) == "table"
                      if k2 and v25.Tag[1] == "Petals" then
                        _pc = 265
                      else
                        _pc = 371
                      end
                    end
                  else
                    k2 = v25.Type == "Have Bees"
                    _pc = 923
                  end
                else
                  if _pc <= 364 then
                    v27.Type = "Share"
                    _pc = 132
                  else
                    v8 = v25.Zone
                    k2 = not v8
                    if v8 then
                      _pc = 271
                    else
                      _pc = 344
                    end
                  end
                end
              else
                if _pc <= 373 then
                  if _pc <= 371 then
                    k2 = v11.rj
                    if k2 then
                      _pc = 268
                    else
                      _pc = 328
                    end
                  else
                    k2 = v25.Type == "Defeat Puffshrooms"
                    _pc = 924
                  end
                else
                  if _pc <= 380 then
                    k2 = v11.puffshrooms
                    if k2 then
                      _pc = 373
                    else
                      _pc = 275
                    end
                  else
                    k2 = v11.memorymatch
                    if k2 and v25.Type == "Match Pairs" then
                      _pc = 419
                    else
                      _pc = 401
                    end
                  end
                end
              end
            else
              if _pc <= 410 then
                if _pc <= 405 then
                  if _pc <= 401 then
                    if _pc <= 391 then
                      k2 = v11.craft
                      if k2 and v25.Type == "Craft Ingredients" then
                        _pc = 416
                      else
                        _pc = 256
                      end
                    else
                      k2 = v11.windshrine
                      if k2 then
                        _pc = 410
                      else
                        _pc = 391
                      end
                    end
                  else
                    k2 = v11.toys
                    if k2 and v25.Type == "Use Toy" then
                      _pc = 407
                    else
                      _pc = 388
                    end
                  end
                else
                  if _pc <= 407 then
                    v27.Type = "Toy"
                    _pc = 132
                  else
                    k2 = v25.Type == "Donate To Wind Shrine"
                    _pc = 925
                  end
                end
              else
                if _pc <= 419 then
                  if _pc <= 416 then
                    v27.Type = "Craft"
                    _pc = 132
                  else
                    v27.Type = "Match"
                    _pc = 132
                  end
                else
                  if _pc <= 429 then
                    v27.Type = "Donate"
                    _pc = 132
                  else
                    k2 = v11.dupedtokens
                    if k2 then
                      _pc = 453
                    else
                      _pc = 456
                    end
                  end
                end
              end
            end
          end
        end
      else
        if _pc <= 672 then
          if _pc <= 547 then
            if _pc <= 485 then
              if _pc <= 456 then
                if _pc <= 447 then
                  if _pc <= 441 then
                    if _pc <= 435 then
                      k2 = v25.Type == "Collect Tokens"
                      if k2 and v25.Tag == "Rage" then
                        _pc = 441
                      else
                        _pc = 405
                      end
                    else
                      v27.Type = "Rage"
                      _pc = 132
                    end
                  else
                    v27.Type = "Duped"
                    _pc = 132
                  end
                else
                  if _pc <= 453 then
                    k2 = v25.Type == "Collect Tokens"
                    _pc = 926
                  else
                    k2 = v11.ragetokens
                    if k2 then
                      _pc = 435
                    else
                      _pc = 405
                    end
                  end
                end
              else
                if _pc <= 471 then
                  if _pc <= 469 then
                    if Atlas.State.FieldTokens[k2] then
                      _pc = 919
                    else
                      _pc = 148
                    end
                  else
                    v27.Type = "Ant"
                    _pc = 132
                  end
                else
                  if _pc <= 479 then
                    table.insert(v20, v27)
                    _pc = 63
                  else
                    if v27.Type ~= "Match" then
                      _pc = 491
                    else
                      _pc = 489
                    end
                  end
                end
              end
            else
              if _pc <= 510 then
                if _pc <= 506 then
                  if _pc <= 491 then
                    if _pc <= 489 then
                      table.insert(v20, v27)
                      _pc = 63
                    else
                      if v27.Type ~= "Mob" then
                        _pc = 556
                      else
                        _pc = 567
                      end
                    end
                  else
                    v27.Item = v25.Item
                    table.insert(v22, v27)
                    _pc = 63
                  end
                else
                  if _pc <= 508 then
                    v27.Planter = v25.Tag
                    _pc = 534
                  else
                    v27.Field = v13
                    _pc = 534
                  end
                end
              else
                if _pc <= 532 then
                  if _pc <= 520 then
                    if v27.Type ~= "Planter Items" then
                      _pc = 553
                    else
                      _pc = 506
                    end
                  else
                    if v14 ~= 0 then
                      _pc = 534
                    else
                      _pc = 508
                    end
                  end
                else
                  if _pc <= 534 then
                    table.insert(v22, v27)
                    _pc = 63
                  else
                    v27.NectarType = v25.NectarType
                    v27.Progress = v
                    table.insert(v22, v27)
                    _pc = 63
                  end
                end
              end
            end
          else
            if _pc <= 588 then
              if _pc <= 563 then
                if _pc <= 559 then
                  if _pc <= 556 then
                    if _pc <= 553 then
                      if v27.Type ~= "Planter Nectar" then
                        _pc = 63
                      else
                        _pc = 547
                      end
                    else
                      if v27.Type ~= "Toy" then
                        _pc = 563
                      else
                        _pc = 561
                      end
                    end
                  else
                    v13, v14 = string.gsub(v25.Tag, "Planter In ", "")
                    if Atlas.State.FieldTokens[v13] then
                      _pc = 510
                    else
                      _pc = 532
                    end
                  end
                else
                  if _pc <= 561 then
                    v27.Toy = v25.Toy
                    table.insert(v20, v27)
                    _pc = 63
                  else
                    if v27.Type ~= "Planter Tokens" then
                      _pc = 520
                    else
                      _pc = 559
                    end
                  end
                end
              else
                if _pc <= 569 then
                  if _pc <= 567 then
                    v27.MonsterType = v25.MonsterType
                    table.insert(v20, v27)
                    _pc = 63
                  else
                    if v27.Type ~= "Rage" then
                      _pc = 485
                    else
                      _pc = 479
                    end
                  end
                else
                  if _pc <= 585 then
                    k2 = v8
                    _pc = 83
                  else
                    k2 = Atlas.ClientStatCache(v8, v9)
                    _pc = 593
                  end
                end
              end
            else
              if _pc <= 619 then
                if _pc <= 612 then
                  if _pc <= 605 then
                    if _pc <= 593 then
                      if type(k2) ~= "string" then
                        _pc = 63
                      else
                        _pc = 829
                      end
                    else
                      if v25.Color then
                        _pc = 612
                      else
                        _pc = 63
                      end
                    end
                  else
                    v8 = v25.Amount
                    if type(v8) ~= "function" then
                      _pc = 585
                    else
                      _pc = 617
                    end
                  end
                else
                  if _pc <= 617 then
                    k2 = Atlas.ClientStatCache(v8, v9)
                    _pc = 83
                  else
                    v27.Type = "Farm"
                    _pc = 132
                  end
                end
              else
                if _pc <= 652 then
                  if _pc <= 639 then
                    k = function(p1_2, p2)
                      local v1, v3_2, v4, v5
                      if p1.Current then
                        local aCur = (p1_2.Title == p1.Current.Title and p1_2.Description == p1.Current.Description)
                        local bCur = (p2.Title == p1.Current.Title and p2.Description == p1.Current.Description)
                        if aCur ~= bCur then
                          return aCur
                        end
                      end
                      v4 = 0
                      v5 = 0
                      if v11.bearpriority then
                        v4 = 0
                        v5 = 0
                        if v11.bearpriority2 then
                          v3_2 = v11.bearpriority2[p1_2.NPC]
                          v4 = 0
                          if v3_2 then
                            v4 = 0
                            if v3_2[1] then
                              v4 = 0 + (v3 + 1 - v3_2[2]) * 100
                            end
                          end
                          v1 = v11.bearpriority2[p2.NPC]
                          v5 = 0
                          if v1 then
                            v5 = 0
                            if v1[1] then
                              v5 = 0 + (v3 + 1 - v1[2]) * 100
                            end
                          end
                        end
                      end
                      if p1_2.Type ~= "Duped" then
                        if p1_2.Type2 == "Field" then
                          v4 = v4 + 2
                        elseif p1_2.Type2 == "Color" then
                          v4 = v4 + 1
                        end
                      else
                        v4 = v4 + 20
                      end
                      if p2.Type ~= "Duped" then
                        if p2.Type2 ~= "Field" then
                          if p2.Type2 == "Color" then
                            v5 = v5 + 1
                          end
                        else
                          v5 = v5 + 2
                        end
                      else
                        v5 = v5 + 20
                      end
                      if p1_2.Type == "Goo" then
                        v4 = v4 + 5
                      end
                      if p2.Type == "Goo" then
                        v5 = v5 + 5
                      end
                      if v11.xmasprio then
                        if p1_2.Theme == "Xmas" then
                          v4 = v4 + 10
                        end
                        if p2.Theme == "Xmas" then
                          v5 = v5 + 10
                          if v5 < v4 then
                            return true
                          elseif v4 ~= v5 then
                            return false
                          elseif p1_2.Amount then
                            if p2.Amount then
                              return p1_2.Amount < p2.Amount
                            else
                              return false
                            end
                          else
                            return false
                          end
                        end
                      end
                      if v5 < v4 then
                        return true
                      elseif v4 ~= v5 then
                        return false
                      elseif p1_2.Amount then
                        if p2.Amount then
                          return p1_2.Amount < p2.Amount
                        else
                          return false
                        end
                      else
                        return false
                      end
                    end
                    if Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and Atlas.Features and Atlas.Features.QuestDirector and Atlas.Features.QuestDirector.OrderQuestList then
                      local qd = Atlas.Features.QuestDirector
                      local curSnap = qd.GetSnapshot and qd.GetSnapshot() or Atlas.State.QuestDirector
                      if qd.ScoreFields and qd.Scan and (not curSnap or (p1.lastcheck or 0) == 0 or (os.clock() - (curSnap.updatedAt or 0)) > 2) then
                        pcall(function()
                          local okS, stNow = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
                          if okS and type(stNow) == "table" then
                            local dir = Atlas.State and Atlas.State.ProgDirector
                            local bc = (Atlas.Player and tonumber(Atlas.Player.BeeCount)) or 0
                            local col = (Atlas.Config.autoprog and Atlas.Config.autoprog.hive_color) or "Blue"
                            local scanNow = qd.Scan(stNow)
                            local snapNew = qd.ScoreFields(scanNow, {
                              stage = (dir and dir.stage) or 1,
                              beeCount = bc,
                              color = col,
                              mode = (dir and dir.mode) or "QUEST_SYNERGY",
                              stats = stNow,
                              progCfg = Atlas.Config.autoprog,
                            })
                            if snapNew and qd.ResolveBestColorFields and type(v11) == "table" then
                              local bF, rF, wF = qd.ResolveBestColorFields(snapNew, bc, col)
                              if bF then v11.bestbluefield = bF end
                              if rF then v11.bestredfield = rF end
                              if wF then v11.bestwhitefield = wF end
                            end
                          end
                        end)
                      end
                      qd.OrderQuestList(v18, v11)
                    else
                      table.sort(v18, k)
                    end
                    v6 = function(p1, p2)
                      if p1.Type == p2.Type then
                        return false
                      else
                        return p1.Type == "Planter Items"
                      end
                    end
                    table.sort(v22, v6)
                    p1.lastcheck = os.clock()
                    p1.priority = v20
                    p1.list = v18
                    p1.planters = v22
                    p1.puffshrooms = v23
                    return
                  else
                    table.remove(_forStack)
                    _pc = 639
                  end
                else
                  if _pc <= 665 then
                    v3 = v8[2]
                    _pc = 674
                  else
                    i = v8[1]
                    if i and v8[2] > v3 then
                      _pc = 665
                    else
                      _pc = 674
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 873 then
            if _pc <= 815 then
              if _pc <= 790 then
                if _pc <= 779 then
                  if _pc <= 773 then
                    if _pc <= 674 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        v8 = _gv1
                        _pc = 672
                      else
                        _pc = 652
                      end
                    else
                      do local _i, _s, _c = pairs(v11.bearpriority2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 674
                    end
                  else
                    k2 = v25.Tag[3] == "InByColor"
                    if k2 then
                      _pc = 152
                    else
                      _pc = 803
                    end
                  end
                else
                  if _pc <= 785 then
                    table.remove(_forStack)
                    v3 = 0
                    if v11.bearpriority and v11.bearpriority2 then
                      _pc = 773
                    else
                      _pc = 639
                    end
                  else
                    if v[1] < 1 then
                      _pc = 178
                    else
                      _pc = 63
                    end
                  end
                end
              else
                if _pc <= 807 then
                  if _pc <= 803 then
                    k2 = v25.Tag[3] == "In"
                    _pc = 927
                  else
                    if v27.Type ~= "Blooms" then
                      _pc = 93
                    else
                      _pc = 779
                    end
                  end
                else
                  if _pc <= 810 then
                    v8 = v12.NPC
                    if v8 then
                      _pc = 56
                    else
                      _pc = 911
                    end
                  else
                    k2 = v27.Type == "Duped"
                    if k2 and Atlas.State.Trackers.corruptedfield then
                      _pc = 191
                    else
                      _pc = 807
                    end
                  end
                end
              end
            else
              if _pc <= 846 then
                if _pc <= 831 then
                  if _pc <= 829 then
                    if _pc <= 818 then
                      if p1.CheckNpc(v12.NPC, v11, v12) then
                        _pc = 105
                      else
                        _pc = 911
                      end
                    else
                      v27.Theme = v12.Theme
                      v27.Description = k2
                      v8 = v12.DisplayName
                      if v8 then
                        _pc = 895
                      else
                        _pc = 60
                      end
                    end
                  else
                    k2 = v25.Zone == "Ant Field"
                    if k2 then
                      _pc = 876
                    else
                      _pc = 914
                    end
                  end
                else
                  if _pc <= 834 then
                    v8 = v25.Amount
                    if type(v8) ~= "function" then
                      _pc = 866
                    else
                      _pc = 846
                    end
                  else
                    k2 = Atlas.ClientStatCache(v8, v9)
                    _pc = 857
                  end
                end
              else
                if _pc <= 866 then
                  if _pc <= 857 then
                    v27.Type2 = "Field"
                    v27.Field = v25.Zone
                    v27.Amount = k2
                    v27.NPC = v12.NPC
                    table.insert(v18, v27)
                    _pc = 63
                  else
                    k2 = v8
                    _pc = 857
                  end
                else
                  if _pc <= 869 then
                    k2 = v25.Zone
                    if k2 and Atlas.State.FieldTokens[v25.Zone] then
                      _pc = 834
                    else
                      _pc = 605
                    end
                  else
                    table.remove(_forStack)
                    _pc = 911
                  end
                end
              end
            end
          else
            if _pc <= 919 then
              if _pc <= 900 then
                if _pc <= 895 then
                  if _pc <= 878 then
                    if _pc <= 876 then
                      k2 = v11.ants
                      _pc = 928
                    else
                      v27.Type = "Tool"
                      v27.Tool = v25.Tag
                      table.insert(v20, v27)
                      _pc = 63
                    end
                  else
                    v27.Title = v8
                    k2 = v27.Type == "Farm"
                    if k2 or v27.Type == "Goo" then
                      _pc = 831
                    else
                      _pc = 815
                    end
                  end
                else
                  if _pc <= 899 then
                    if v8 then
                      _pc = 900
                    else
                      _pc = 63
                    end
                  else
                    v27.Color = v8
                    v27.NPC = v12.NPC
                    table.insert(v18, v27)
                    _pc = 63
                  end
                end
              else
                if _pc <= 914 then
                  if _pc <= 911 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 213
                    else
                      _pc = 785
                    end
                  else
                    k2 = v11.tools
                    if k2 then
                      _pc = 188
                    else
                      _pc = 869
                    end
                  end
                else
                  if _pc <= 916 then
                    v8 = v25.Tag[5]
                    if k2 then
                      _pc = 469
                    else
                      _pc = 899
                    end
                  else
                    v27.Field = k2
                    v27.NPC = v12.NPC
                    table.insert(v18, v27)
                    _pc = 63
                  end
                end
              end
            else
              if _pc <= 924 then
                if _pc <= 922 then
                  if _pc <= 921 then
                    if _pc <= 920 then
                      if v8 then
                        _pc = 818
                      else
                        _pc = 149
                      end
                    else
                      if k2 then
                        _pc = 113
                      else
                        _pc = 248
                      end
                    end
                  else
                    if k2 then
                      _pc = 354
                    else
                      _pc = 371
                    end
                  end
                else
                  if _pc <= 923 then
                    if k2 and v25.Level then
                      _pc = 341
                    else
                      _pc = 323
                    end
                  else
                    if k2 then
                      _pc = 367
                    else
                      _pc = 275
                    end
                  end
                end
              else
                if _pc <= 926 then
                  if _pc <= 925 then
                    if k2 and Atlas.Player.BeeCount >= 35 then
                      _pc = 429
                    else
                      _pc = 391
                    end
                  else
                    if k2 and v25.Tag == "Duped Ability" then
                      _pc = 447
                    else
                      _pc = 456
                    end
                  end
                else
                  if _pc <= 927 then
                    if k2 then
                      _pc = 152
                    else
                      _pc = 102
                    end
                  else
                    if k2 and Atlas.Player.BeeCount >= 20 then
                      _pc = 64
                    else
                      _pc = 914
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  return
end

function M.registerClaimQuests(Atlas)
  local _RT = Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v6, v7, task_Claimquests
  v6 = function(p1, p2, p3)
    local v3, v5, v11, v12
    v11, v12 = Atlas.ClientStatCache(Atlas.Modules.NPCs.GetNextEventPhase, p1, p3)
    v3 = p2.Events[v11]
    if v3 and not ((v3.Type ~= "Single Quest" or v12 ~= "Start" and v12 ~= "Finish") and (v3.Type ~= "Repeat Quest" or v12 ~= "Start" and v12 ~= "Finish")) then
      v3 = Atlas.Modules.QuestTypes[v3.Quest]
      if v3 then
        v5 = v3.DisplayName
        if v5 then
          return v5, v12
        else
          return v3.Name, v12
        end
      else
        return v3, v12
      end
    else
      v11, v12 = Atlas.ClientStatCache(Atlas.Modules.NPCs.ResolveOverrideEvent, p1)
      if v11 and (v11.Type == "Single Quest" and not (v12 ~= "Start" and v12 ~= "Finish")) then
        v3 = Atlas.Modules.QuestTypes[v11.Quest]
        if v3 then
          v5 = v3.DisplayName
          if v5 then
            return v5, v12
          else
            return v3.Name, v12
          end
        else
          return v3, v12
        end
      else
        return
      end
    end
  end
  v7 = (function(_c1_1)
    return function(ctx, p2, p3)
      local v2, v3, now, v5, v6, pos, v18
      now = Atlas.Modules.NPCTypes[p3]
      v2, v3 = _c1_1(p3, now, p2)
      if v3 then
        v18 = now.Model
        pos = v18.Platform.Position
        if v2 then
          p2 = Atlas.UI.Console.status
          if v3 ~= "Start" then
            v6 = "Claiming"
          else
            v6 = "Starting"
          end
          p2(nil, "Auto Quest:", v6, v2, "from", p3)
        else
          Atlas.UI.Console.status(nil, "Auto Quest: Claiming", p3)
        end
        if Atlas.Movement.WalkTo(ctx, pos, p3) then
          Atlas.ClientStatCache(Atlas.Modules.NPCsButton, Atlas.Player.LocalPlayer, v18)
          now = os.clock()
          v5 = Atlas.State.GuiRefs.Dialog
          while not (ctx.cancelled or (v5.Visible or not (os.clock() - now < 2))) do
            Atlas.Services.RunService.Heartbeat:Wait()
          end
          if ctx.cancelled or v5.Visible then
            task.wait(0.2)
            return true
          else
            Atlas.UI.Console.error("Failed to open", p3, "dialog")
            return
          end
        else
          return true
        end
      else
        return
      end
    end
  end)(v6)

  -- === Task: claimquests ===
  task_Claimquests = (function(_c1_1)
    return function(p1)
      local k, v, k2, v33
      local _forStack = {}
      local _pc = 137
      while _pc do
        if _pc <= 91 then
          if _pc <= 44 then
            if _pc <= 19 then
              if _pc <= 12 then
                if _pc <= 5 then
                  if _pc <= 1 then
                    k = Atlas.Player.BeeCount >= 15
                    _pc = 160
                  else
                    table.remove(_forStack)
                    _pc = 108
                  end
                else
                  if _pc <= 7 then
                    do local _i, _s, _c = pairs(Atlas.Modules.NPCTypes); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 15
                  else
                    k = Atlas.State.Gates.gates.DapperShop
                    _pc = 161
                  end
                end
              else
                if _pc <= 17 then
                  if _pc <= 15 then
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 97
                    else
                      _pc = 5
                    end
                  else
                    if k2 ~= "Panda Bear" or not (5 <= Atlas.Player.BeeCount) or not _c1_1(p1, v33, k2) then
                      _pc = 94
                    else
                      _pc = 145
                    end
                  end
                else
                  k = Atlas.Player.BeeCount >= 35
                  _pc = 157
                end
              end
            else
              if _pc <= 35 then
                if _pc <= 24 then
                  if _pc <= 22 then
                    if Atlas.State.Quests.beebear then
                      _pc = 108
                    else
                      _pc = 7
                    end
                  else
                    v33 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                    do local _i, _s, _c = pairs(type(Atlas.Config.autoquest.claim) == "table" and Atlas.Config.autoquest.claim or {}); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 94
                  end
                else
                  k = k2 == "Black Bear"
                  _pc = 156
                end
              else
                if _pc <= 41 then
                  if _pc <= 38 then
                    if Atlas.Config.toys.intwhitelist then
                      _pc = 60
                    else
                      _pc = 91
                    end
                  else
                    k = Atlas.Player.BeeCount >= 30
                    _pc = 152
                  end
                else
                  k = k2 == "Onett"
                  if k then
                    _pc = 41
                  else
                    _pc = 85
                  end
                end
              end
            end
          else
            if _pc <= 77 then
              if _pc <= 60 then
                if _pc <= 50 then
                  if _pc <= 46 then
                    k = Atlas.State.Gates.gates.RedHQ
                    _pc = 159
                  else
                    return true
                  end
                else
                  if _pc <= 58 then
                    k = k2 == "Science Bear"
                    if k and Atlas.Player.BeeCount >= 10 then
                      _pc = 70
                    else
                      _pc = 17
                    end
                  else
                    if Atlas.Config.toys.intwhitelist.Quests then
                      _pc = 24
                    else
                      _pc = 84
                    end
                  end
                end
              else
                if _pc <= 75 then
                  if _pc <= 70 then
                    if _c1_1(p1, v33, k2) then
                      _pc = 50
                    else
                      _pc = 94
                    end
                  else
                    if k2 ~= "Bee Bear" then
                      _pc = 89
                    else
                      _pc = 22
                    end
                  end
                else
                  k = Atlas.Player.BeeCount >= 15
                  if k then
                    _pc = 70
                  else
                    _pc = 104
                  end
                end
              end
            else
              if _pc <= 85 then
                if _pc <= 84 then
                  if _pc <= 82 then
                    k = k2 == "Bucko Bee"
                    if k then
                      _pc = 133
                    else
                      _pc = 58
                    end
                  else
                    return
                  end
                else
                  k = k2 == "Polar Bear"
                  if k then
                    _pc = 77
                  else
                    _pc = 141
                  end
                end
              else
                if _pc <= 89 then
                  if _pc <= 87 then
                    k = k2 == "Mother Bear"
                    _pc = 155
                  else
                    k = k2 == "Brown Bear"
                    if k then
                      _pc = 70
                    else
                      _pc = 35
                    end
                  end
                else
                  return
                end
              end
            end
          end
        else
          if _pc <= 141 then
            if _pc <= 111 then
              if _pc <= 103 then
                if _pc <= 94 then
                  if _pc <= 92 then
                    k = k2 == "Spirit Bear"
                    if k then
                      _pc = 19
                    else
                      _pc = 44
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      if not _gv1 then
                        _pc = 94
                      else
                        k2 = _gv0
                        _pc = 75
                      end
                    else
                      _pc = 103
                    end
                  end
                else
                  if _pc <= 97 then
                    if v.DisplayName ~= "Bee Bear" or not v.Alert then
                      _pc = 15
                    else
                      _pc = 143
                    end
                  else
                    return
                  end
                end
              else
                if _pc <= 108 then
                  if _pc <= 104 then
                    k = k2 == "Dapper Bear"
                    if k then
                      _pc = 111
                    else
                      _pc = 146
                    end
                  else
                    if Atlas.State.Quests.beebear then
                      _pc = 128
                    else
                      _pc = 118
                    end
                  end
                else
                  k = Atlas.Player.BeeCount >= 10
                  _pc = 158
                end
              end
            else
              if _pc <= 128 then
                if _pc <= 118 then
                  if _pc <= 117 then
                    return true
                  else
                    Atlas.Config.autoquest.claim[k2] = nil
                    Atlas.UI.Controls.SetDropdown(Atlas.UI.Elements.quests.claim, Atlas.Config.autoquest.claim)
                    _pc = 94
                  end
                else
                  if _c1_1(p1, v33, Atlas.State.Quests.beebear) then
                    _pc = 117
                  else
                    _pc = 94
                  end
                end
              else
                if _pc <= 137 then
                  if _pc <= 133 then
                    k = Atlas.State.Gates.gates.BlueHQ
                    _pc = 153
                  else
                    if p1.nointerrupt then
                      _pc = 38
                    else
                      _pc = 24
                    end
                  end
                else
                  k = k2 == "Honey Bee"
                  _pc = 154
                end
              end
            end
          else
            if _pc <= 155 then
              if _pc <= 152 then
                if _pc <= 145 then
                  if _pc <= 143 then
                    Atlas.State.Quests.beebear = k
                    _pc = 5
                  else
                    return true
                  end
                else
                  if _pc <= 146 then
                    k = k2 == "Riley Bee"
                    if k then
                      _pc = 1
                    else
                      _pc = 82
                    end
                  else
                    if k then
                      _pc = 70
                    else
                      _pc = 85
                    end
                  end
                end
              else
                if _pc <= 154 then
                  if _pc <= 153 then
                    if k then
                      _pc = 70
                    else
                      _pc = 58
                    end
                  else
                    if k then
                      _pc = 77
                    else
                      _pc = 104
                    end
                  end
                else
                  if k then
                    _pc = 70
                  else
                    _pc = 92
                  end
                end
              end
            else
              if _pc <= 158 then
                if _pc <= 157 then
                  if _pc <= 156 then
                    if k then
                      _pc = 70
                    else
                      _pc = 87
                    end
                  else
                    if k then
                      _pc = 70
                    else
                      _pc = 44
                    end
                  end
                else
                  if k then
                    _pc = 12
                  else
                    _pc = 146
                  end
                end
              else
                if _pc <= 160 then
                  if _pc <= 159 then
                    if k then
                      _pc = 70
                    else
                      _pc = 82
                    end
                  else
                    if k then
                      _pc = 46
                    else
                      _pc = 82
                    end
                  end
                else
                  if k then
                    _pc = 70
                  else
                    _pc = 146
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(v7)
  Atlas.TaskManager:Add("claimquests", task_Claimquests, nil, "claimquests", { "passive" })
  return
end

function M.registerQuestPriority(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v6, v7, v8, task_Questspriority
  v6 = {
    MushroomBush = "Mushroom Field",
    ["Ladybug Bush"] = "Clover Field",
    ["Ladybug Bush 2"] = "Strawberry Field",
    ["Ladybug Bush 3"] = "Strawberry Field",
    ["Rhino Bush"] = "Clover Field",
    ["Rhino Cave 1"] = "Blue Flower Field",
    ["Rhino Cave 2"] = "Bamboo Field",
    ["Rhino Cave 3"] = "Bamboo Field",
    PineappleBeetle = "Pineapple Patch",
    ["Spider Cave"] = "Spider Field",
    PineappleMantis1 = "Pineapple Patch",
    ForestMantis1 = "Pine Tree Forest",
    ForestMantis2 = "Pine Tree Forest",
    RoseBush = "Rose Field",
    RoseBush2 = "Rose Field",
    WerewolfCave = "Cactus Field",
  }
  v7 = {
    ["Memory Match"] = 10,
    ["Mega Memory Match"] = 15,
    ["Winter Memory Match"] = 15,
    ["Night Memory Match"] = 30,
    ["Extreme Memory Match"] = 35,
  }
  v8 = {
    ["Blue Field Booster"] = 0,
    ["Blue Portal"] = 0,
    ["Red Field Booster"] = 15,
    ["Red Portal"] = 15,
    ["Field Booster"] = 25,
    ["Blue Cannon"] = 15,
    ["Yellow Cannon"] = 10,
    ["Red Cannon"] = 0,
  }

  -- === Task: questspriority ===
  task_Questspriority = (function(_c1_1, _c1_2, _c1_3, _c1_4, _c1_5)
    return function(ctx)
      local i, item, k, v, now, i2, item2, v12, v13, v14, v16
      local _forStack = {}
      local _pc = 21
      while _pc do
        if _pc <= 388 then
          if _pc <= 258 then
            if _pc <= 149 then
              if _pc <= 116 then
                if _pc <= 106 then
                  if _pc <= 87 then
                    if _pc <= 21 then
                      if 0.25 < os.clock() - Atlas.State.Quests.lastcheck then
                        _pc = 87
                      else
                        _pc = 679
                      end
                    else
                      Atlas.State.Quests:Refresh()
                      _pc = 679
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i = _gv0
                      item = _gv1
                      _pc = 539
                    else
                      _pc = 656
                    end
                  end
                else
                  if _pc <= 110 then
                    v13 = next(item2)
                    i2 = item2[v13]
                    if _c1_3[v13] ~= Atlas.State.CurrentField and Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
                      _pc = 106
                    elseif Atlas.State.Quests.Current ~= item then
                      _pc = 246
                    else
                      _pc = 200
                    end
                  else
                    i2 = v
                    _pc = 557
                  end
                end
              else
                if _pc <= 136 then
                  if _pc <= 132 then
                    if _pc <= 125 then
                      if Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
                        _pc = 106
                      else
                        k = {}
                        item2 = k
                        item2[1] = "Night Memory Match"
                        item2[2] = "Memory Match"
                        item2[3] = "Mega Memory Match"
                        item2[4] = "Winter Memory Match"
                        item2[5] = "Extreme Memory Match"
                        do local _i, _s, _c = ipairs(k); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 424
                      end
                    else
                      ctx.ignoremask = true
                      ctx.ignoremats = true
                      ctx.ignoreavoidmobs = true
                      return "farm"
                    end
                  else
                    return true
                  end
                else
                  if _pc <= 137 then
                    Atlas.UI.Console.status(true, "Auto Quest: Collecting rage tokens from Stump Snail", "(" .. item.Title .. ")")
                    Atlas.Movement.GetFieldAtPos("Stump Field")
                    Atlas.State.Quests.Current = item
                    _pc = 149
                  else
                    if _c1_2(ctx, "Stump Snail") then
                      _pc = 136
                    else
                      _pc = 132
                    end
                  end
                end
              end
            else
              if _pc <= 230 then
                if _pc <= 200 then
                  if _pc <= 177 then
                    if _pc <= 162 then
                      item2.WerewolfCave = "Werewolf"
                      v = true
                      _pc = 516
                    else
                      k = item.MonsterType == "Werewolf"
                      _pc = 587
                    end
                  else
                    Atlas.Movement.GetFieldAtPos(_c1_3[v13])
                    if Atlas.Features.KillMob(ctx, { [v13] = i2 }, true, true) then
                      _pc = 228
                    else
                      _pc = 106
                    end
                  end
                else
                  if _pc <= 228 then
                    return true
                  else
                    if Atlas.State.Quests.Current ~= item then
                      _pc = 137
                    else
                      _pc = 149
                    end
                  end
                end
              else
                if _pc <= 246 then
                  if _pc <= 242 then
                    item2.ForestMantis2 = "Mantis"
                    v = true
                    _pc = 552
                  else
                    k = Atlas.UI.Console.status
                    if v12 then
                      _pc = 528
                    else
                      _pc = 500
                    end
                  end
                else
                  if _pc <= 257 then
                    i2 = nil
                    _pc = 258
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k = _gv0
                      v = _gv1
                      _pc = 510
                    else
                      _pc = 557
                    end
                  end
                end
              end
            end
          else
            if _pc <= 344 then
              if _pc <= 318 then
                if _pc <= 284 then
                  if _pc <= 265 then
                    if _pc <= 262 then
                      if _c1_1("ForestMantis1") then
                        _pc = 562
                      else
                        _pc = 295
                      end
                    else
                      k = Atlas.Player.BeeCount >= 15
                      if k then
                        _pc = 601
                      else
                        _pc = 552
                      end
                    end
                  else
                    v = nil
                    if _c1_1("WerewolfCave") then
                      _pc = 162
                    else
                      _pc = 516
                    end
                  end
                else
                  if _pc <= 295 then
                    if _c1_1("ForestMantis2") then
                      _pc = 242
                    else
                      _pc = 552
                    end
                  else
                    k = v12
                    _pc = 587
                  end
                end
              else
                if _pc <= 327 then
                  if _pc <= 322 then
                    return true
                  else
                    i2 = workspace.Toys[item.Toy]
                    k, v = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, i2)
                    if k then
                      _pc = 360
                    else
                      _pc = 478
                    end
                  end
                else
                  if _pc <= 338 then
                    now = os.clock()
                    _pc = 467
                  else
                    if item.Type ~= "Toy" then
                      _pc = 106
                    else
                      _pc = 473
                    end
                  end
                end
              end
            else
              if _pc <= 375 then
                if _pc <= 371 then
                  if _pc <= 368 then
                    if _pc <= 360 then
                      if v ~= "Red" and Atlas.Features.DoToy(ctx, { Name = item.Toy, Position = i2.Platform.Position }) then
                        _pc = 494
                      else
                        _pc = 485
                      end
                    else
                      table.remove(_forStack)
                      _pc = 106
                    end
                  else
                    k = item2 ~= "Winter Memory Match"
                    if k then
                      _pc = 381
                    else
                      _pc = 373
                    end
                  end
                else
                  if _pc <= 373 then
                    k = Atlas.State.IsBeesmas
                    _pc = 681
                  else
                    k = Atlas.Player.BeeCount >= _c1_4[item2]
                    if k then
                      _pc = 371
                    else
                      _pc = 424
                    end
                  end
                end
              else
                if _pc <= 383 then
                  if _pc <= 381 then
                    k = item2 ~= "Night Memory Match"
                    if k then
                      _pc = 388
                    else
                      _pc = 405
                    end
                  else
                    return true
                  end
                else
                  if _pc <= 384 then
                    k = Atlas.Config.vars.movement == "Tween"
                    if k or Atlas.Player.Humanoid.WalkSpeed <= 50 then
                      _pc = 388
                    else
                      _pc = 424
                    end
                  else
                    v16 = workspace.Toys[item2]
                    v13, v14 = Atlas.ClientStatCache(Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, v16)
                    if v13 then
                      _pc = 409
                    else
                      _pc = 424
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 518 then
            if _pc <= 467 then
              if _pc <= 424 then
                if _pc <= 409 then
                  if _pc <= 405 then
                    if _pc <= 399 then
                      k = Atlas.Services.Lighting.ClockTime <= 5
                      _pc = 682
                    else
                      k = Atlas.Services.Lighting.ClockTime >= 19
                      if k then
                        _pc = 384
                      else
                        _pc = 399
                      end
                    end
                  else
                    if v14 ~= "Red" then
                      _pc = 413
                    else
                      _pc = 424
                    end
                  end
                else
                  if _pc <= 413 then
                    if Atlas.Features.DoToy(ctx, { Name = item2, Position = v16.Platform.Position }) then
                      _pc = 383
                    else
                      _pc = 424
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      i2 = _gv0
                      item2 = _gv1
                      _pc = 375
                    else
                      _pc = 368
                    end
                  end
                end
              else
                if _pc <= 457 then
                  if _pc <= 456 then
                    if _pc <= 448 then
                      if os.clock() - now < 4 then
                        _pc = 457
                      else
                        _pc = 106
                      end
                    else
                      if v then
                        _pc = 448
                      else
                        _pc = 106
                      end
                    end
                  else
                    Atlas.Services.RunService.Heartbeat:Wait()
                    _pc = 467
                  end
                else
                  if _pc <= 462 then
                    v = Atlas.Player.HRP.AssemblyLinearVelocity.magnitude > 0.1
                    if v then
                      _pc = 448
                    else
                      _pc = 106
                    end
                  else
                    k = ctx.cancelled
                    v = not k
                    if k then
                      _pc = 456
                    else
                      _pc = 462
                    end
                  end
                end
              end
            else
              if _pc <= 495 then
                if _pc <= 485 then
                  if _pc <= 478 then
                    if _pc <= 473 then
                      k = _c1_5[item.Toy]
                      if k and Atlas.Player.BeeCount >= k and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon(item.Toy)) then
                        _pc = 327
                      else
                        _pc = 106
                      end
                    else
                      if string.find(item.Toy, "Cannon") then
                        _pc = 338
                      else
                        _pc = 106
                      end
                    end
                  else
                    _pc = 478
                  end
                else
                  if _pc <= 494 then
                    return true
                  else
                    item2 = {}
                    v12 = item.Type == "Rage"
                    local _allowSnailRage = not (Atlas.Config and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled) or (Atlas.Player.BeeCount >= 25 and Atlas.Config.autoprog.farm_snail == true)
                    if v12 and _allowSnailRage and 10 <= Atlas.Player.BeeCount and _c1_1("StumpSnail") then
                      _pc = 230
                    else
                      _pc = 595
                    end
                  end
                end
              else
                if _pc <= 510 then
                  if _pc <= 500 then
                    v12 = "Auto Quest: Defeating"
                    _pc = 518
                  else
                    if v.name ~= "antchallenge" then
                      _pc = 257
                    else
                      _pc = 116
                    end
                  end
                else
                  if _pc <= 516 then
                    k = not v
                    if v then
                      _pc = 639
                    else
                      _pc = 265
                    end
                  else
                    k(true, v12, i2, "(" .. item.Title .. ")")
                    Atlas.State.Quests.Current = item
                    _pc = 200
                  end
                end
              end
            end
          else
            if _pc <= 587 then
              if _pc <= 552 then
                if _pc <= 539 then
                  if _pc <= 534 then
                    if _pc <= 528 then
                      v12 = "Auto Quest: Collecting rage tokens from"
                      _pc = 680
                    else
                      k = item.Type == "Mob"
                      if k or item.Type == "Rage" then
                        _pc = 495
                      else
                        _pc = 543
                      end
                    end
                  else
                    if item.Type ~= "Ant" then
                      _pc = 534
                    else
                      _pc = 584
                    end
                  end
                else
                  if _pc <= 543 then
                    if item.Type ~= "Match" then
                      _pc = 344
                    else
                      _pc = 125
                    end
                  else
                    if v then
                      _pc = 110
                    else
                      _pc = 106
                    end
                  end
                end
              else
                if _pc <= 562 then
                  if _pc <= 557 then
                    table.remove(_forStack)
                    if i2.fn(Atlas.TaskManager.context) then
                      _pc = 322
                    else
                      _pc = 106
                    end
                  else
                    item2.ForestMantis1 = "Mantis"
                    v = true
                    _pc = 295
                  end
                else
                  if _pc <= 584 then
                    if Atlas.Features and Atlas.Features.ShouldDeferRoutineFieldInterrupt and Atlas.Features.ShouldDeferRoutineFieldInterrupt(25) then
                      _pc = 106
                    else
                      do local _i, _s, _c = ipairs(Atlas.TaskManager.queue); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 257
                    end
                  else
                    v = nil
                    if k then
                      _pc = 284
                    else
                      _pc = 516
                    end
                  end
                end
              end
            else
              if _pc <= 656 then
                if _pc <= 626 then
                  if _pc <= 601 then
                    if _pc <= 595 then
                      k = Atlas.Player.BeeCount >= 15
                      if k then
                        _pc = 626
                      else
                        _pc = 587
                      end
                    else
                      if v12 or item.MonsterType == "Mantis" then
                        _pc = 262
                      else
                        _pc = 552
                      end
                    end
                  else
                    if v12 then
                      _pc = 318
                    else
                      _pc = 177
                    end
                  end
                else
                  if _pc <= 639 then
                    if k then
                      _pc = 601
                    else
                      _pc = 552
                    end
                  else
                    return
                  end
                end
              else
                if _pc <= 680 then
                  if _pc <= 679 then
                    do local _i, _s, _c = ipairs(Atlas.State.Quests.priority); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 106
                  else
                    if v12 then
                      _pc = 518
                    else
                      _pc = 500
                    end
                  end
                else
                  if _pc <= 681 then
                    if k then
                      _pc = 381
                    else
                      _pc = 424
                    end
                  else
                    if k then
                      _pc = 384
                    else
                      _pc = 424
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady, Atlas.Features.CheckDemonMask, v6, v7, v8)
  Atlas.TaskManager:Add("questspriority", task_Questspriority, _R[5], "questspriority", { "passive" })
  return
end

function M.registerQuestFarming(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local v147

  -- === Task: planterfield ===
  v147 = function(p1)
    local i, item, v4, i2, item2, v10
    v10 = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
      or Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
    if type(v10) ~= "table" then
      return
    end
    if Atlas.Config.planters.method ~= "Nectar" then
      item = Atlas.Config.planters.manual.planter1.planter
      for i2, item2 in ipairs(v10) do
        if item2.IsMine and item2.GrowthPercent < 1 then
          v4 = Atlas.State.PlanterData and Atlas.State.PlanterData.planters and Atlas.State.PlanterData.planters[item2.Type]
          if v4 and not (v4.DisplayName ~= item) then
            i2 = Atlas.Movement.RawHelper(item2.Pos)
            if i2 ~= Atlas.State.CurrentField then
              Atlas.Movement.GetFieldAtPos(i2, true)
            end
            Atlas.UI.Console.status(true, "Farming", i2, "(" .. v4.DisplayName .. ")")
            return "farm"
          end
        end
      end
      return
    else
      for i, item in ipairs(v10) do
        if item.IsMine and item.GrowthPercent < 1 then
          i2 = Atlas.Movement.RawHelper(item.Pos)
          if i2 ~= Atlas.State.CurrentField then
            Atlas.Movement.GetFieldAtPos(i2, true)
          end
          Atlas.UI.Console.status(true, "Farming", i2, "(" .. item.Type .. ")")
          return "farm"
        end
      end
      return
    end
  end
  Atlas.TaskManager:Add("planterfield", v147, _R[5], "planterfield")
  Atlas.State.Timers.quests = function()
    local v9, v12
    v9 = Atlas.Config.autoquest.enabled
    local keepOnField = (Atlas.State and Atlas.State.AutoProgSuppressCancel == true)
      and (v9 == true)
      and (Atlas.State.FieldSession and Atlas.State.FieldSession.onField == true)
    if not keepOnField then
      Atlas.State.Quests.Current = v12
    end
    Atlas.State.Quests.lastcheck = 0
    if keepOnField then
      Atlas.TaskManager.tasks.questspriority = true
      Atlas.TaskManager.tasks.quests = true
    else
      Atlas.TaskManager:Cancel("questspriority", v9, Atlas.TaskManager.task1, "cancelled", true)
      Atlas.TaskManager:Cancel("quests", v9, Atlas.TaskManager.task1, "cancelled", true)
    end
    Atlas.ConnectionManager.duped(Atlas.Config.autoquest.dupedtokens)
    Atlas.ConnectionManager.alerts(Atlas.Config.autoquest.dupedtokens)
    Atlas.ConnectionManager.flowers(Atlas.Config.autoquest.ants)
    Atlas.State.Timers.puffshrooms()
    Atlas.State.Timers.planters()
    Atlas.State.Timers.petals()
    return
  end

  -- === Task: quests ===
  v147 = (function(_c1_1)
    return function(p1)
      local i, item, v6, v8, k, v, v15, v16, v17, v20
      local _forStack = {}
      local _pc = 727
      while _pc do
        if _pc <= 279 then
          if _pc <= 152 then
            if _pc <= 78 then
              if _pc <= 25 then
                if _pc <= 11 then
                  if _pc <= 6 then
                    if _pc <= 1 then
                      if item.Field ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo then
                        _pc = 386
                      else
                        _pc = 78
                      end
                    else
                      v17 = (type(v20.bestwhitefield) == "string" and v20.bestwhitefield) or "Dandelion Field"
                      if v17 ~= "Coconut Field" or not _c1_1("CoconutCrab") then
                        _pc = 298
                      else
                        _pc = 656
                      end
                    end
                  else
                    p1.Gumdrops = true
                    return "farm"
                  end
                else
                  if _pc <= 18 then
                    if _pc <= 14 then
                      Atlas.State.Quests.tasks.blooms = true
                      _pc = 216
                    else
                      if v20.nearblooms then
                        _pc = 69
                      else
                        _pc = 61
                      end
                    end
                  else
                    v6 = not _c1_1("StumpSnail")
                    _pc = 732
                  end
                end
              else
                if _pc <= 61 then
                  if _pc <= 55 then
                    if _pc <= 36 then
                      v15 = "goo"
                      _pc = 81
                    else
                      if item.Color ~= "Red" then
                        _pc = 315
                      else
                        _pc = 606
                      end
                    end
                  else
                    Atlas.State.Quests.tasks.petals = true
                    return "farm"
                  end
                else
                  if _pc <= 74 then
                    if _pc <= 69 then
                      Atlas.State.Quests.tasks.blooms = true
                      _pc = 61
                    else
                      do local _i, _s, _c = ipairs(v8); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 242
                    end
                  else
                    if item.Type ~= "Blooms" then
                      _pc = 247
                    else
                      _pc = 245
                    end
                  end
                end
              end
            else
              if _pc <= 103 then
                if _pc <= 98 then
                  if _pc <= 89 then
                    if _pc <= 81 then
                      k(true, "Auto Quest: Collecting", v15, "in", v17, "(" .. item.Title .. ")")
                      Atlas.Movement.GetFieldAtPos(v17, true)
                      Atlas.State.Quests.Current = item
                      _pc = 318
                    else
                      v6 = not _c1_1("StumpSnail")
                      _pc = 728
                    end
                  else
                    v6 = Atlas.State.FieldTokens[v]
                    if v6 then
                      _pc = 152
                    else
                      _pc = 242
                    end
                  end
                else
                  if _pc <= 101 then
                    if _pc <= 100 then
                      if v ~= "Mountain Top Field" then
                        _pc = 154
                      else
                        _pc = 101
                      end
                    else
                      if Atlas.State.Trackers.mondo then
                        _pc = 242
                      else
                        _pc = 143
                      end
                    end
                  else
                    v6 = v ~= "Coconut Field"
                    if v6 or not _c1_1("CoconutCrab") then
                      _pc = 100
                    else
                      _pc = 242
                    end
                  end
                end
              else
                if _pc <= 140 then
                  if _pc <= 109 then
                    if _pc <= 105 then
                      if Atlas.State.Quests.Current ~= item then
                        _pc = 109
                      else
                        _pc = 140
                      end
                    else
                      Atlas.UI.Console.status(true, "Auto Quest: Collecting", string.lower(item.Color) .. " petals in", v16, "(" .. item.Title .. ")")
                      Atlas.Movement.GetFieldAtPos(v16, true)
                      Atlas.State.Quests.Current = item
                      _pc = 140
                    end
                  else
                    if v20.nearblooms then
                      _pc = 14
                    else
                      _pc = 216
                    end
                  end
                else
                  if _pc <= 149 then
                    if _pc <= 143 then
                      v16 = v
                      _pc = 149
                    else
                      table.remove(_forStack)
                      if v16 then
                        _pc = 105
                      else
                        _pc = 247
                      end
                    end
                  else
                    v6 = v ~= "Stump Field"
                    if v6 then
                      _pc = 103
                    else
                      _pc = 89
                    end
                  end
                end
              end
            end
          else
            if _pc <= 216 then
              if _pc <= 172 then
                if _pc <= 158 then
                  if _pc <= 157 then
                    if _pc <= 154 then
                      v16 = v
                      _pc = 149
                    else
                      return "farm"
                    end
                  else
                    p1.Gumdrops = true
                    _pc = 247
                  end
                else
                  if _pc <= 165 then
                    if _pc <= 160 then
                      v17 = (type(v20.bestbluefield) == "string" and v20.bestbluefield) or "Blue Flower Field"
                      if v17 ~= "Stump Field" or not _c1_1("StumpSnail") then
                        _pc = 659
                      else
                        _pc = 276
                      end
                    else
                      k(true, "Auto Quest: Collecting", v15, "in", item.Field, "(" .. item.Title .. ")")
                      Atlas.Movement.GetFieldAtPos(item.Field, true)
                      Atlas.State.Quests.Current = item
                      _pc = 364
                    end
                  else
                    if item.Type ~= "Goo" or v20.goomethod ~= "Gumdrops" then
                      _pc = 178
                    else
                      _pc = 236
                    end
                  end
                end
              else
                if _pc <= 189 then
                  if _pc <= 181 then
                    if _pc <= 178 then
                      return "farm"
                    else
                      v6 = item.Field ~= "Coconut Field"
                      if v6 then
                        _pc = 1
                      else
                        _pc = 286
                      end
                    end
                  else
                    if Atlas.State.Quests.Current ~= item then
                      _pc = 223
                    else
                      _pc = 18
                    end
                  end
                else
                  if _pc <= 212 then
                    if _pc <= 192 then
                      k = Atlas.UI.Console.status
                      if item.Type ~= "Goo" then
                        _pc = 304
                      else
                        _pc = 36
                      end
                    else
                      k = Atlas.UI.Console.status
                      if item.Type ~= "Goo" then
                        _pc = 355
                      else
                        _pc = 248
                      end
                    end
                  else
                    Atlas.State.Quests.tasks.petals = true
                    return "farm"
                  end
                end
              end
            else
              if _pc <= 245 then
                if _pc <= 236 then
                  if _pc <= 232 then
                    if _pc <= 223 then
                      Atlas.UI.Console.status(true, "Auto Quest: Collecting petals in", item.Field, "(" .. item.Title .. ")")
                      Atlas.Movement.GetFieldAtPos(item.Field, true)
                      Atlas.State.Quests.Current = item
                      _pc = 18
                    else
                      if item.Color then
                        _pc = 478
                      else
                        _pc = 247
                      end
                    end
                  else
                    p1.Gumdrops = true
                    return "farm"
                  end
                else
                  if _pc <= 244 then
                    if _pc <= 242 then
                      v16 = nil
                      _pc = 244
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 98
                      else
                        _pc = 149
                      end
                    end
                  else
                    if item.Field then
                      _pc = 189
                    else
                      _pc = 232
                    end
                  end
                end
              else
                if _pc <= 251 then
                  if _pc <= 248 then
                    if _pc <= 247 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i = _gv0
                        item = _gv1
                        _pc = 679
                      else
                        _pc = 393
                      end
                    else
                      v15 = "goo"
                      _pc = 165
                    end
                  else
                    if item.Color ~= "Blue" then
                      _pc = 55
                    else
                      _pc = 160
                    end
                  end
                else
                  if _pc <= 276 then
                    if _pc <= 267 then
                      local _bestRed = (type(v20.bestredfield) == "string" and v20.bestredfield) or "Mushroom Field"
                      k(true, "Auto Quest: Collecting", v15, "in", _bestRed, "(" .. item.Title .. ")")
                      Atlas.Movement.GetFieldAtPos(_bestRed, true)
                      Atlas.State.Quests.Current = item
                      _pc = 172
                    else
                      if Atlas.State.FieldTokens["Pine Tree Forest"] then
                        _pc = 282
                      else
                        _pc = 279
                      end
                    end
                  else
                    v17 = "Bamboo Field"
                    _pc = 659
                  end
                end
              end
            end
          end
        else
          if _pc <= 444 then
            if _pc <= 369 then
              if _pc <= 301 then
                if _pc <= 292 then
                  if _pc <= 286 then
                    if _pc <= 282 then
                      v17 = "Pine Tree Forest"
                      _pc = 659
                    else
                      v6 = not _c1_1("CoconutCrab")
                      _pc = 729
                    end
                  else
                    p1.Gumdrops = true
                    return "farm"
                  end
                else
                  if _pc <= 298 then
                    if _pc <= 297 then
                      return "farm"
                    else
                      if Atlas.State.Quests.Current ~= item then
                        _pc = 454
                      else
                        _pc = 665
                      end
                    end
                  else
                    if Atlas.State.Quests.Current ~= item then
                      _pc = 212
                    else
                      _pc = 364
                    end
                  end
                end
              else
                if _pc <= 318 then
                  if _pc <= 315 then
                    if _pc <= 304 then
                      v15 = string.lower(item.Color) .. " pollen"
                      _pc = 81
                    else
                      if item.Color ~= "White" then
                        _pc = 394
                      else
                        _pc = 6
                      end
                    end
                  else
                    if item.Type ~= "Goo" or v20.goomethod ~= "Gumdrops" then
                      _pc = 157
                    else
                      _pc = 677
                    end
                  end
                else
                  if _pc <= 364 then
                    if _pc <= 355 then
                      v15 = "pollen"
                      _pc = 165
                    else
                      if item.Type ~= "Goo" or v20.goomethod ~= "Gumdrops" then
                        _pc = 415
                      else
                        _pc = 11
                      end
                    end
                  else
                    Atlas.UI.Console.status(true, "Auto Quest: Collecting duped tokens in " .. item.Field .. " (" .. item.Title .. ")")
                    Atlas.Movement.GetFieldAtPos(item.Field, true)
                    Atlas.State.Quests.Current = item
                    _pc = 380
                  end
                end
              end
            else
              if _pc <= 396 then
                if _pc <= 386 then
                  if _pc <= 383 then
                    if _pc <= 380 then
                      Atlas.State.Quests.tasks.dupedtokens = true
                      return "farm"
                    else
                      if item.Field ~= "Mountain Top Field" or not Atlas.State.Trackers.mondo then
                        _pc = 301
                      else
                        _pc = 251
                      end
                    end
                  else
                    if Atlas.State.Quests.Current ~= item then
                      _pc = 369
                    else
                      _pc = 380
                    end
                  end
                else
                  if _pc <= 394 then
                    if _pc <= 393 then
                      return
                    else
                      if item.Field or (item.Type ~= "Goo" or v20.goomethod ~= "Gumdrops") then
                        _pc = 247
                      else
                        _pc = 158
                      end
                    end
                  else
                    v6 = item.Type == "Duped"
                    if v6 then
                      _pc = 631
                    else
                      _pc = 78
                    end
                  end
                end
              else
                if _pc <= 415 then
                  if _pc <= 407 then
                    if _pc <= 401 then
                      v6 = not _c1_1("CoconutCrab")
                      _pc = 730
                    else
                      k = Atlas.UI.Console.status
                      if item.Type ~= "Goo" then
                        _pc = 639
                      else
                        _pc = 637
                      end
                    end
                  else
                    return "farm"
                  end
                else
                  if _pc <= 434 then
                    if _pc <= 425 then
                      v15 = "goo"
                      _pc = 444
                    else
                      v15 = string.lower(item.Color) .. " pollen"
                      _pc = 444
                    end
                  else
                    k(true, "Auto Quest: Collecting", v15, "in", v17, "(" .. item.Title .. ")")
                    Atlas.Movement.GetFieldAtPos(v17, true)
                    Atlas.State.Quests.Current = item
                    _pc = 665
                  end
                end
              end
            end
          else
            if _pc <= 650 then
              if _pc <= 606 then
                if _pc <= 478 then
                  if _pc <= 470 then
                    if _pc <= 454 then
                      k = Atlas.UI.Console.status
                      if item.Type ~= "Goo" then
                        _pc = 434
                      else
                        _pc = 425
                      end
                    else
                      v6 = item.Field ~= "Coconut Field"
                      if v6 then
                        _pc = 383
                      else
                        _pc = 401
                      end
                    end
                  else
                    v8 = Atlas.State.Quests.petalfields[item.Color]
                    if v8 then
                      _pc = 74
                    else
                      _pc = 247
                    end
                  end
                else
                  if _pc <= 599 then
                    if _pc <= 593 then
                      Atlas.State.Quests.tasks = {}
                      v20 = Atlas.Config.autoquest
                      do local _i, _s, _c = ipairs(Atlas.State.Quests.list); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 247
                    else
                      Atlas.State.Quests:Refresh()
                      _pc = 593
                    end
                  else
                    if Atlas.State.Quests.Current ~= item then
                      _pc = 407
                    else
                      _pc = 172
                    end
                  end
                end
              else
                if _pc <= 635 then
                  if _pc <= 631 then
                    if _pc <= 627 then
                      v6 = item.Field ~= "Stump Field"
                      if v6 then
                        _pc = 470
                      else
                        _pc = 650
                      end
                    else
                      v6 = item.Field ~= "Stump Field"
                      if v6 then
                        _pc = 181
                      else
                        _pc = 25
                      end
                    end
                  else
                    v6 = item.Field
                    if v6 then
                      _pc = 627
                    else
                      _pc = 251
                    end
                  end
                else
                  if _pc <= 639 then
                    if _pc <= 637 then
                      v15 = "goo"
                      _pc = 267
                    else
                      v15 = string.lower(item.Color) .. " pollen"
                      _pc = 267
                    end
                  else
                    v6 = not _c1_1("StumpSnail")
                    _pc = 731
                  end
                end
              end
            else
              if _pc <= 727 then
                if _pc <= 665 then
                  if _pc <= 659 then
                    if _pc <= 656 then
                      v17 = "Spider Field"
                      _pc = 298
                    else
                      if Atlas.State.Quests.Current ~= item then
                        _pc = 192
                      else
                        _pc = 318
                      end
                    end
                  else
                    if item.Type ~= "Goo" or v20.goomethod ~= "Gumdrops" then
                      _pc = 297
                    else
                      _pc = 292
                    end
                  end
                else
                  if _pc <= 679 then
                    if _pc <= 677 then
                      p1.Gumdrops = true
                      return "farm"
                    else
                      v6 = item.Type == "Farm"
                      if v6 or item.Type == "Goo" then
                        _pc = 635
                      else
                        _pc = 396
                      end
                    end
                  else
                    if os.clock() - Atlas.State.Quests.lastcheck > 0.25 then
                      _pc = 599
                    else
                      _pc = 593
                    end
                  end
                end
              else
                if _pc <= 730 then
                  if _pc <= 729 then
                    if _pc <= 728 then
                      if v6 then
                        _pc = 103
                      else
                        _pc = 242
                      end
                    else
                      if v6 then
                        _pc = 1
                      else
                        _pc = 78
                      end
                    end
                  else
                    if v6 then
                      _pc = 383
                    else
                      _pc = 251
                    end
                  end
                else
                  if _pc <= 731 then
                    if v6 then
                      _pc = 470
                    else
                      _pc = 251
                    end
                  else
                    if v6 then
                      _pc = 181
                    else
                      _pc = 78
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end)(Atlas.Features.IsMonsterReady)
  Atlas.TaskManager:Add("quests", v147, _R[5], "quests")
  return
end

return M
