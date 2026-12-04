-- ============================================================================
-- Atlas BSS :: startup.lua
-- ConfigApply initialization and startup activation
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  Atlas.ConfigApply = function(p1, p2, keepSession)
    local i, v5, v6, i2, v8, v9, v10, v11, v12, v13, v14, v15
    local v16, v18, v20, v32
    if p2 == nil then
      p2 = Atlas.State.IsRunning
    end
    Atlas.State.SuppressConfigSave = true
    if p1 and p1.home and p1.home.stop_everything then
      Atlas.UI.Controls.ToggleSwitch(p1.home.stop_everything, true)
    end
    if Atlas.UI.ActiveBeeSelect then
      if Atlas.UI.ActiveBeeSelect[1] then
        pcall(function() Atlas.UI.ActiveBeeSelect[1]:Destroy() end)
      end
      Atlas.UI.ActiveBeeSelect = nil
    end
    local function getHoneyStatObj()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local cs = lp and (lp:FindFirstChild("CoreStats") or lp.CoreStats)
      return cs and (cs:FindFirstChild("Honey") or cs.Honey) or nil
    end
    local function getServerUptimeSec()
      if workspace then
        local st = workspace:FindFirstChild("ServerTime")
        if st and type(st.Value) == "number" then
          return st.Value
        end
        local sst = workspace:FindFirstChild("ServerStartTime")
        if sst and type(sst.Value) == "number" and sst.Value > 0 then
          local osT = workspace:FindFirstChild("OsTime")
          local nowUnix = (osT and type(osT.Value) == "number" and osT.Value > 0) and osT.Value or os.time()
          return math.max(0, nowUnix - sst.Value)
        end
      end
      return 0
    end
    if p1 and p1.home and not (keepSession and Atlas.ThreadManager:Get("stats")) then
      Atlas.State.SessionStartTime = os.clock()
      local startHoneyObj = getHoneyStatObj()
      Atlas.State.SessionStartHoney = (startHoneyObj and type(startHoneyObj.Value) == "number") and startHoneyObj.Value or 0
      if Atlas.UI.Console and Atlas.UI.Console.clear then
        pcall(Atlas.UI.Console.clear)
      end
      if Atlas.UI.Console and Atlas.UI.Console.log then
        pcall(Atlas.UI.Console.log, "Started")
      end
      Atlas.ThreadManager:Cancel("stats")
      v32 = function()
        local homeUi = p1.home
        local honeyObj = getHoneyStatObj()
        local lblUptime = homeUi.uptime
        local lblSrvUptime = homeUi.server_uptime
        local lblSessHoney = homeUi.session_honey
        local lblHph = homeUi.honey_per_hour
        while Atlas.UI and Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.Parent do
          local elapsed = math.max(0, os.clock() - (Atlas.State.SessionStartTime or os.clock()))
          if not (honeyObj and honeyObj.Parent) then
            honeyObj = getHoneyStatObj()
          end
          local curHoney = (honeyObj and type(honeyObj.Value) == "number") and honeyObj.Value or (Atlas.State.SessionStartHoney or 0)
          local sessHoney = curHoney - (Atlas.State.SessionStartHoney or 0)
          local srvSec = getServerUptimeSec()
          if lblUptime then
            lblUptime.Text = "Uptime: " .. string.format("%02i:%02i:%02i", math.floor(elapsed / 3600), math.floor(elapsed / 60 % 60), math.floor(elapsed % 60))
          end
          if lblSrvUptime then
            lblSrvUptime.Text = "Server Uptime: " .. string.format("%02i:%02i:%02i", math.floor(srvSec / 3600), math.floor(srvSec / 60 % 60), math.floor(srvSec % 60))
          end
          if lblSessHoney then
            lblSessHoney.Text = "Session Honey: " .. Atlas.Utils.FormatNumber(sessHoney)
          end
          if lblHph then
            lblHph.Text = "Honey Per Hour: " .. Atlas.Utils.FormatNumber(sessHoney / math.max(elapsed, 0.001) * 3600)
          end
          local ft = Atlas.State and Atlas.State.FarmTelemetry
          local rate, fPct, tPct, cPct, aborts = 0, 0, 0, 0, 0
          if ft then
            rate = math.max(0, math.floor((ft.pollenRate or 0) + 0.5))
            local tot = (ft.fieldTime or 0) + (ft.travelTime or 0) + (ft.convertTime or 0)
            if tot > 0 then
              fPct = math.floor((ft.fieldTime or 0) / tot * 100 + 0.5)
              tPct = math.floor((ft.travelTime or 0) / tot * 100 + 0.5)
              cPct = math.max(0, 100 - fPct - tPct)
            end
            aborts = ft.stuckAborts or 0
          end
          if homeUi.pollen_per_sec then
            homeUi.pollen_per_sec.Text = "Pollen/s: " .. Atlas.Utils.FormatNumber(rate) .. "/s"
          end
          if homeUi.farm_efficiency then
            homeUi.farm_efficiency.Text = string.format("Field %d%% | Travel %d%% | Conv %d%% | Stuck %d", fPct, tPct, cPct, aborts)
          end
          task.wait(1)
        end
      end
      Atlas.ThreadManager:Add("stats", v32)
    end
    local function applySection(sectionName, fn)
      local okSec, errSec = pcall(fn)
      if not okSec then
        warn("[Atlas.ConfigApply:" .. sectionName .. "]", errSec)
        if Atlas.UI and Atlas.UI.Console and Atlas.UI.Console.error then
          pcall(Atlas.UI.Console.error, "[ConfigApply:" .. sectionName .. "]", errSec)
        end
      end
    end
    if p1 and p1.farming then applySection("farming", function()
    v8 = p1.farming
    v9 = Atlas.Config.puffshrooms
    v10 = Atlas.Config.autofarm
    v11 = Atlas.Config.beesmas
    v12 = Atlas.Config.convert
    v14 = Atlas.Config.sprouts
    v15 = Atlas.Config.face
    v16 = Atlas.Config.misc
    for i = 1, 3 do
      local fName = v10["field" .. i]
      if not (Atlas.State.FieldTokens and fName and Atlas.State.FieldTokens[fName]) and not (i > 1 and fName == "None") then
        v10["field" .. i] = (i == 1) and "Dandelion Field" or "None"
      end
    end
    Atlas.UI.Controls.SetDropdown(v8.field1, v10.field1)
    Atlas.UI.Controls.SetDropdown(v8.field2, v10.field2)
    Atlas.UI.Controls.SetDropdown(v8.field3, v10.field3)
    Atlas.UI.Controls.SetSlider(v8.fieldinterval, v10.fieldinterval)
    Atlas.UI.Controls.ToggleSwitch(v8.autofarm, v10.enabled)
    Atlas.UI.Controls.ToggleSwitch(v8.sprinklers, v10.sprinklers)
    Atlas.UI.Controls.ToggleSwitch(v8.autodig, v10.autodig)
    Atlas.UI.Controls.ToggleSwitch(v8.scorching, v10.scorching)
    Atlas.UI.Controls.SetSlider(v8.scorchingscore, v10.scorchingscore)
    Atlas.UI.Controls.ToggleSwitch(v8.xflame, v10.xflame)
    Atlas.UI.Controls.SetSlider(v8.xflametokens, v10.xflametokens)
    Atlas.UI.Controls.ToggleSwitch(v8.pop, v10.pop)
    Atlas.UI.Controls.ToggleSwitch(v8.gummy, v10.gummy)
    Atlas.UI.Controls.ToggleSwitch(v8.blooms, v10.blooms)
    Atlas.UI.Controls.ToggleSwitch(v8.petals, v10.petals)
    Atlas.UI.Controls.ToggleSwitch(v8.bubbles, v10.bubbles)
    Atlas.UI.Controls.ToggleSwitch(v8.coconuts, v10.coconuts)
    Atlas.UI.Controls.ToggleSwitch(v8.combococonuts, v10.combococonuts)
    Atlas.UI.Controls.SetSlider(v8.comboamount, v10.comboamount)
    Atlas.UI.Controls.ToggleSwitch(v8.combofield, v10.combofield)
    Atlas.UI.Controls.ToggleSwitch(v8.dupedtokens, v10.dupedtokens)
    Atlas.UI.Controls.ToggleSwitch(v8.smileyboosts, v10.smileyboosts)
    Atlas.UI.Controls.ToggleSwitch(v8.flames, v10.flames)
    Atlas.UI.Controls.ToggleSwitch(v8.fuzzbombs, v10.fuzzbombs)
    Atlas.UI.Controls.ToggleSwitch(v8.leaves, v10.leaves)
    Atlas.UI.Controls.ToggleSwitch(v8.marks, v10.marks)
    Atlas.UI.Controls.ToggleSwitch(v8.precise, v10.precise)
    Atlas.UI.Controls.ToggleSwitch(v8.precisemark, v10.precisemark)
    Atlas.UI.Controls.ToggleSwitch(v8.precisemarkstand, v10.precisemarkstand)
    Atlas.UI.Controls.ToggleSwitch(v8.showers, v10.showers)
    Atlas.UI.Controls.ToggleSwitch(v8.clouds, v10.clouds)
    Atlas.UI.Controls.ToggleSwitch(v8.balloons, v10.balloons)
    Atlas.UI.Controls.ToggleSwitch(v8.ignorehoney, v10.ignorehoney)
    Atlas.UI.Controls.SetDropdown(v8.priority, v10.priority)
    Atlas.UI.Controls.SetDropdown(v8.dupedtokens2, v10.dupedtokens2)
    Atlas.UI.Controls.SetDropdown(v8.sprinklerpos, v10.sprinklerpos)
    Atlas.UI.Controls.ToggleSwitch(v8.honey, v12.honey)
    Atlas.UI.Controls.SetSlider(v8.honeyat, v12.honeyat)
    Atlas.UI.Controls.ToggleSwitch(v8.balloon, v12.balloon)
    Atlas.UI.Controls.SetSlider(v8.balloonat, v12.balloonat)
    Atlas.UI.Controls.ToggleSwitch(v8.wait, v12.wait)
    Atlas.UI.Controls.SetSlider(v8.waittime, v12.waittime)
    Atlas.UI.Controls.ToggleSwitch(v8.precisestand, v12.precisestand)
    Atlas.UI.Controls.SetSlider(v8.precisestandat, v12.precisestandat)
    Atlas.UI.Controls.ToggleSwitch(v8.coconut, v12.coconut)
    Atlas.UI.Controls.SetSlider(v8.coconutat, v12.coconutat)
    Atlas.UI.Controls.ToggleSwitch(v8.instant, v12.instant)
    Atlas.UI.Controls.SetDropdown(v8.instants, v12.instants)
    Atlas.UI.Controls.ToggleSwitch(v8.honeymask, v12.honeymask)
    Atlas.UI.Controls.SetDropdown(v8.defaultmask, v12.defaultmask)
    Atlas.UI.Controls.ToggleSwitch(v8.festivegift, v12.festivegift)
    Atlas.UI.Controls.ToggleSwitch(v8.convertfield, v12.convertfield)
    Atlas.UI.Controls.ToggleSwitch(v8.balloonbag, v12.balloonbag)
    Atlas.UI.Controls.ToggleSwitch(v8.balloonbloat, v12.balloonbloat)
    Atlas.UI.Controls.ToggleSwitch(v8.enzymes, v12.enzymes)
    Atlas.UI.Controls.ToggleSwitch(v8.resetconvert, v12.resetconvert)
    Atlas.UI.Controls.ToggleSwitch(v8.guiding, v10.guiding)
    Atlas.UI.Controls.SetDropdown(v8.guidingfieldsbl, v10.guidingfieldsbl)
    Atlas.UI.Controls.ToggleSwitch(v8.sprouts, v14.enabled)
    Atlas.UI.Controls.SetDropdown(v8.fieldsbl2, v14.fieldsbl)
    Atlas.UI.Controls.SetDropdown(v8.raritybl, v14.raritybl)
    Atlas.UI.Controls.ToggleSwitch(v8.plant, v14.plant)
    Atlas.UI.Controls.ToggleSwitch(v8.collect, v14.collect)
    Atlas.UI.Controls.ToggleSwitch(v8.plantday, v14.plantday)
    Atlas.UI.Controls.ToggleSwitch(v8.plantnight, v14.plantnight)
    Atlas.UI.Controls.SetTextBox(v8.amount, v14.amount)
    v8.sproutsleft.Text = "Amount Left: ?"
    if Atlas.State.IsBeesmas then
      Atlas.UI.Controls.ToggleSwitch(v8.snowflake, v11.snowflake)
      Atlas.UI.Controls.SetSlider(v8.snowflakeat, v11.snowflakeat)
      Atlas.UI.Controls.ToggleSwitch(v8.honeymaskwreath, v11.honeymaskwreath)
      Atlas.UI.Controls.ToggleSwitch(v8.coolbreeze, v11.coolbreeze)
    end
    Atlas.UI.Controls.ToggleSwitch(v8.balloons2, v15.balloons)
    Atlas.UI.Controls.ToggleSwitch(v8.gballoons, v15.gballoons)
    Atlas.UI.Controls.ToggleSwitch(v8.bubbles2, v15.bubbles)
    Atlas.UI.Controls.ToggleSwitch(v8.gbubbles, v15.gbubbles)
    Atlas.UI.Controls.ToggleSwitch(v8.blooms2, v15.blooms)
    Atlas.UI.Controls.ToggleSwitch(v8.center, v15.center)
    Atlas.UI.Controls.ToggleSwitch(v8.fires, v15.fires)
    Atlas.UI.Controls.ToggleSwitch(v8.refresh, v15.refresh)
    Atlas.UI.Controls.ToggleSwitch(v8.shiftlock, v15.shiftlock)
    Atlas.UI.Controls.SetDropdown(v8.method, v15.method)
    Atlas.UI.Controls.SetDropdown(v8.direction, v15.direction)
    Atlas.UI.Controls.ToggleSwitch(v8.puffshrooms, v9.enabled)
    Atlas.UI.Controls.ToggleSwitch(v8.highlvlpriority, v9.highlvlpriority)
    Atlas.UI.Controls.ToggleSwitch(v8.maintain, v9.maintain)
    Atlas.UI.Controls.SetSlider(v8.min, v9.min)
    Atlas.UI.Controls.SetSlider(v8.max, v9.max)
    Atlas.UI.Controls.SetSlider(v8.mintime, v9.mintime)
    Atlas.UI.Controls.SetDropdown(v8.rarity, v9.rarity)
    Atlas.UI.Controls.SetDropdown(v8.fieldsbl, v9.fieldsbl)
    Atlas.UI.Controls.SetDropdown(v8.priorityfields, v9.priorityfields)
    Atlas.UI.Controls.SetDropdown(v8.follow, v16.follow)
    Atlas.UI.Controls.SetDropdown(v8.followfieldsbl, v16.followfieldsbl)
    Atlas.UI.Controls.ToggleSwitch(v8.sprinkleronly, v16.sprinkleronly)
    Atlas.UI.Controls.ToggleSwitch(v8.badges, v10.badges)
    Atlas.UI.Controls.SetDropdown(v8.badgesbl, v10.badgesbl)
    Atlas.UI.Controls.SetDropdown(v8.badgesp, v10.badgesp)
    Atlas.UI.Controls.ToggleSwitch(v8.badgesclaim, v10.badgesclaim)
    end) end
    if p1 and p1.combat then applySection("combat", function()
    i = p1.combat
    v5 = Atlas.Config.combat
    v6 = Atlas.Config.amulet
    Atlas.UI.Controls.ToggleSwitch(i.demonmask, v5.demonmask)
    Atlas.UI.Controls.SetDropdown(i.dmwhitelist, v5.dmwhitelist)
    Atlas.UI.Controls.ToggleSwitch(i.stingers, v5.stingers)
    Atlas.UI.Controls.SetDropdown(i.stingers2, v5.stingers2)
    Atlas.UI.Controls.ToggleSwitch(i.starsaw, v5.starsaw)
    Atlas.UI.Controls.SetDropdown(i.starsaw2, v5.starsaw2)
    Atlas.UI.Controls.ToggleSwitch(i.babylove, v5.babylove)
    if i.babylovefarm then Atlas.UI.Controls.ToggleSwitch(i.babylovefarm, v5.babylovefarm) end
    Atlas.UI.Controls.ToggleSwitch(i.tunnelbear, v5.tunnelbear)
    Atlas.UI.Controls.ToggleSwitch(i.kingbeetle, v5.kingbeetle)
    Atlas.UI.Controls.ToggleSwitch(i.kbamulet, v6.kb)
    Atlas.UI.Controls.ToggleSwitch(i.kbamuletold, v6.kbold)
    Atlas.UI.Controls.ToggleSwitch(i.avoidmobs, v5.avoidmobs)
    Atlas.UI.Controls.ToggleSwitch(i.aphid, v5.aphid)
    Atlas.UI.Controls.ToggleSwitch(i.ladybug, v5.ladybug)
    Atlas.UI.Controls.ToggleSwitch(i.beetle, v5.beetle)
    Atlas.UI.Controls.ToggleSwitch(i.spider, v5.spider)
    Atlas.UI.Controls.ToggleSwitch(i.mantis, v5.mantis)
    Atlas.UI.Controls.ToggleSwitch(i.scorpion, v5.scorpion)
    Atlas.UI.Controls.ToggleSwitch(i.werewolf, v5.werewolf)
    Atlas.UI.Controls.ToggleSwitch(i.vicious, v5.vicious)
    Atlas.UI.Controls.ToggleSwitch(i.viciousdaily, v5.viciousdaily)
    Atlas.UI.Controls.ToggleSwitch(i.viciousgifted, v5.viciousgifted)
    Atlas.UI.Controls.ToggleSwitch(i.viciousignore, v5.viciousignore)
    Atlas.UI.Controls.SetSlider(i.viciousmin, v5.viciousmin)
    Atlas.UI.Controls.SetSlider(i.viciousmax, v5.viciousmax)
    Atlas.UI.Controls.ToggleSwitch(i.windy, v5.windy)
    Atlas.UI.Controls.SetSlider(i.windymin, v5.windymin)
    Atlas.UI.Controls.SetSlider(i.windymax, v5.windymax)
    Atlas.UI.Controls.ToggleSwitch(i.windydegrade, v5.windydegrade)
    Atlas.UI.Controls.SetSlider(i.windymaxkills, v5.windymaxkills)
    Atlas.UI.Controls.ToggleSwitch(i.vialsdonate, v5.vialsdonate)
    Atlas.UI.Controls.SetSlider(i.vialsmin, v5.vialsmin)
    Atlas.UI.Controls.ToggleSwitch(i.crab, v5.crab)
    Atlas.UI.Controls.SetDropdown(i.crabmethod, v5.crabmethod)
    Atlas.UI.Controls.ToggleSwitch(i.craboil, v5.craboil)
    Atlas.UI.Controls.ToggleSwitch(i.mondo, v5.mondo)
    Atlas.UI.Controls.ToggleSwitch(i.lootmondo, v5.lootmondo)
    Atlas.UI.Controls.SetSlider(i.mondotime, v5.mondotime)
    Atlas.UI.Controls.ToggleSwitch(i.mondoprep, v5.mondoprep)
    Atlas.UI.Controls.SetSlider(i.mondopreptime, v5.mondopreptime)
    Atlas.UI.Controls.ToggleSwitch(i.ant, v5.ant)
    Atlas.UI.Controls.ToggleSwitch(i.antpass, v5.antpass)
    Atlas.UI.Controls.ToggleSwitch(i.antamulet, v6.ant)
    Atlas.UI.Controls.ToggleSwitch(i.antamuletold, v6.antold)
    Atlas.UI.Controls.ToggleSwitch(i.snail, v5.snail)
    Atlas.UI.Controls.ToggleSwitch(i.snailamulet, v6.snail)
    Atlas.UI.Controls.ToggleSwitch(i.snailold, v6.snailold)
    end) end
    if p1 and p1.quests then
      local savedQuestEnabled = Atlas.Config.autoquest.enabled
      applySection("quests", function()
    i = p1.quests
    v5 = Atlas.Config.autoquest
    v6 = savedQuestEnabled
    v5.enabled = true
    Atlas.UI.Controls.SetDropdown(i.bestbluefield, v5.bestbluefield)
    Atlas.UI.Controls.SetDropdown(i.bestredfield, v5.bestredfield)
    Atlas.UI.Controls.SetDropdown(i.bestwhitefield, v5.bestwhitefield)
    Atlas.UI.Controls.SetDropdown(i.goomethod, v5.goomethod)
    if Atlas.State.IsBeesmas then
      Atlas.UI.Controls.ToggleSwitch(i.xmas, v5.xmas)
      Atlas.UI.Controls.ToggleSwitch(i.xmasprio, v5.xmasprio)
    end
    Atlas.UI.Controls.ToggleSwitch(i.pollen, v5.pollen)
    Atlas.UI.Controls.ToggleSwitch(i.goo, v5.goo)
    Atlas.UI.Controls.ToggleSwitch(i.mobs, v5.mobs)
    Atlas.UI.Controls.ToggleSwitch(i.ants, v5.ants)
    Atlas.UI.Controls.ToggleSwitch(i.ragetokens, v5.ragetokens)
    Atlas.UI.Controls.ToggleSwitch(i.puffshrooms, v5.puffshrooms)
    Atlas.UI.Controls.ToggleSwitch(i.petals, v5.petals)
    Atlas.UI.Controls.ToggleSwitch(i.nearblooms, v5.nearblooms)
    Atlas.UI.Controls.ToggleSwitch(i.dupedtokens, v5.dupedtokens)
    Atlas.UI.Controls.ToggleSwitch(i.windshrine, v5.windshrine)
    Atlas.UI.Controls.ToggleSwitch(i.memorymatch, v5.memorymatch)
    Atlas.UI.Controls.ToggleSwitch(i.sharebeans, v5.sharebeans)
    Atlas.UI.Controls.ToggleSwitch(i.craft, v5.craft)
    Atlas.UI.Controls.ToggleSwitch(i.items, v5.items)
    Atlas.UI.Controls.ToggleSwitch(i.toys, v5.toys)
    Atlas.UI.Controls.ToggleSwitch(i.tools, v5.tools)
    Atlas.UI.Controls.ToggleSwitch(i.planters, v5.planters)
    Atlas.UI.Controls.SetDropdown(i.allowedplanters, v5.allowedplanters)
    Atlas.UI.Controls.ToggleSwitch(i.bearpriority, v5.bearpriority)
    if Atlas.State.IsBeesmas then
      Atlas.UI.Controls.ToggleSwitch(i.beebear, v5.beebear)
      Atlas.UI.Controls.ToggleSwitch(i.gummybear, v5.gummybear)
      Atlas.UI.Controls.ToggleSwitch(i.stickbug, v5.stickbug)
    end
    Atlas.UI.Controls.ToggleSwitch(i.blackbear, v5.blackbear)
    Atlas.UI.Controls.ToggleSwitch(i.motherbear, v5.motherbear)
    Atlas.UI.Controls.ToggleSwitch(i.pandabear, v5.pandabear)
    Atlas.UI.Controls.ToggleSwitch(i.sciencebear, v5.sciencebear)
    Atlas.UI.Controls.ToggleSwitch(i.dapperbear, v5.dapperbear)
    Atlas.UI.Controls.ToggleSwitch(i.onett, v5.onett)
    Atlas.UI.Controls.ToggleSwitch(i.spiritbear, v5.spiritbear)
    Atlas.UI.Controls.ToggleSwitch(i.blackbear2, v5.blackbear2)
    Atlas.UI.Controls.ToggleSwitch(i.brownbear, v5.brownbear)
    Atlas.UI.Controls.ToggleSwitch(i.buckobee, v5.buckobee)
    Atlas.UI.Controls.ToggleSwitch(i.rileybee, v5.rileybee)
    Atlas.UI.Controls.ToggleSwitch(i.honeybee, v5.honeybee)
    Atlas.UI.Controls.ToggleSwitch(i.polarbear, v5.polarbear)
    Atlas.UI.Controls.ToggleSwitch(i.feedbees, v5.feedbees)
    Atlas.UI.Controls.ToggleSwitch(i.levelbees, v5.levelbees)
    Atlas.UI.Controls.ToggleSwitch(i.treats, v5.treats)
    Atlas.UI.Controls.ToggleSwitch(i.rj, v5.rj)
    Atlas.UI.Controls.SetDropdown(i.rjbl, v5.rjbl)
    Atlas.UI.Controls.ToggleSwitch(i.enabled, v6)
    Atlas.UI.Controls.SetDropdown(i.claim, v5.claim)
      end)
      Atlas.Config.autoquest.enabled = savedQuestEnabled
    end
    if p1 and p1.planters then applySection("planters", function()
    v14 = p1.planters
    v15 = Atlas.Config.planters
    Atlas.UI.Controls.ToggleSwitch(v14.enabled, v15.enabled)
    Atlas.UI.Controls.SetDropdown(v14.method, v15.method)
    i2 = v14.manual
    Atlas.UI.Controls.ToggleSwitch(i2.farmfield, v15.manual.farmfield)
    for v8 = 1, 3 do
      v9 = v15.manual["planter" .. v8]
      Atlas.UI.Controls.ToggleSwitch(i2["harvest" .. v8], v9.harvest)
      Atlas.UI.Controls.ToggleSwitch(i2["plant" .. v8], v9.plant)
      Atlas.UI.Controls.ToggleSwitch(i2["ignoresmoking" .. v8], v9.ignoresmoking)
      Atlas.UI.Controls.SetDropdown(i2["planter" .. v8], v9.planter)
      for i = 1, 4 do
        Atlas.UI.Controls.SetDropdown(i2["field" .. v8 .. i], v9["field" .. i])
      end
      Atlas.UI.Controls.ToggleSwitch(i2["harvestatpercentage" .. v8], v9.harvestatpercentage)
      Atlas.UI.Controls.SetSlider(i2["harvestat" .. v8], v9.harvestat)
      Atlas.UI.Controls.ToggleSwitch(i2["harvestaftertime" .. v8], v9.harvestaftertime)
      i = Atlas.UI.Controls.SetSlider
      v5 = "timetoharvest" .. v8
      i(i2[v5], v9.timetoharvest)
    end
    v16 = v14.nectar
    v18 = v15.nectar
    Atlas.UI.Controls.ToggleSwitch(v16.farmfield, v18.farmfield)
    Atlas.UI.Controls.ToggleSwitch(v16.ignoresmoking, v18.ignoresmoking)
    Atlas.UI.Controls.ToggleSwitch(v16.ignorefielddeg, v18.ignorefielddeg)
    Atlas.UI.Controls.SetDropdown(v16.preset, v18.preset, true)
    Atlas.UI.Controls.SetDropdown(v16.allowedplanters, v18.allowedplanters)
    Atlas.UI.Controls.SetDropdown(v16.blacklistedfields, v18.blacklistedfields)
    Atlas.UI.Controls.ToggleSwitch(v16.harvestatpercentage, v18.harvestatpercentage)
    Atlas.UI.Controls.SetSlider(v16.harvestat, v18.harvestat)
    Atlas.UI.Controls.ToggleSwitch(v16.harvestaftertime, v18.harvestaftertime)
    Atlas.UI.Controls.SetSlider(v16.timetoharvest, v18.timetoharvest)
    v11 = {}
    v5 = v11
    v5[1] = "Comforting"
    v5[2] = "Motivating"
    v5[3] = "Satisfying"
    v5[4] = "Refreshing"
    v5[5] = "Invigorating"
    for i, v5 in ipairs(v11) do
      Atlas.UI.Controls.ToggleSwitch(v16["farm" .. v5], v18[string.lower(v5)], true)
      Atlas.UI.Controls.SetSlider(v16[v5 .. "p"], v18[string.lower(v5) .. "p"], true)
      i2 = Atlas.UI.Controls.SetSlider
      v8 = v16[v5 .. "min"]
      i2(v8, v18[string.lower(v5) .. "min"], true)
    end
    i2 = v14.cycles
    for v8 = 1, 5 do
      v9 = v15.cycles["cycle" .. v8]
      Atlas.UI.Controls.ToggleSwitch(i2["harvestatpercentage" .. v8], v9.harvestatpercentage)
      Atlas.UI.Controls.SetSlider(i2["harvestat" .. v8], v9.harvestat)
      Atlas.UI.Controls.ToggleSwitch(i2["harvestaftertime" .. v8], v9.harvestaftertime)
      Atlas.UI.Controls.SetSlider(i2["timetoharvest" .. v8], v9.timetoharvest)
      Atlas.UI.Controls.ToggleSwitch(i2["ignoresmoking" .. v8], v9.ignoresmoking)
      for i = 1, 3 do
        v5 = v9["planter" .. i]
        Atlas.UI.Controls.SetDropdown(i2["planter" .. v8 .. i], v5.planter)
        v6 = Atlas.UI.Controls.SetDropdown
        i = v8 .. i
        v6(i2["field" .. i], v5.field)
      end
    end
    i = v14.rewards
    v5 = v15.rewards
    Atlas.UI.Controls.ToggleSwitch(i.enabled, v5.enabled)
    Atlas.UI.Controls.ToggleSwitch(i.swirled, v5.swirled)
    Atlas.UI.Controls.SetDropdown(i.swirledp, v5.swirledp)
    Atlas.UI.Controls.ToggleSwitch(i.caustic, v5.caustic)
    Atlas.UI.Controls.SetDropdown(i.causticp, v5.causticp)
    end) end
    if p1 and p1.toys then
      local savedToysEnabled = Atlas.Config.toys.enabled
      applySection("toys", function()
    v8 = p1.toys
    i = Atlas.Config.dispensers
    v5 = Atlas.Config.memorymatch
    v6 = Atlas.Config.boosters
    i2 = Atlas.Config.beesmas
    v9 = Atlas.Config.amulet
    v10 = Atlas.Config.misc
    v11 = Atlas.Config.toys
    v12 = Atlas.Config.hive
    v14 = savedToysEnabled
    v11.enabled = true
    if Atlas.State.IsBeesmas then
      Atlas.UI.Controls.ToggleSwitch(v8.beesmasfeast, i2.beesmasfeast)
      Atlas.UI.Controls.ToggleSwitch(v8.candles, i2.candles)
      Atlas.UI.Controls.ToggleSwitch(v8.gingerbreadhouse, i2.gingerbreadhouse)
      Atlas.UI.Controls.ToggleSwitch(v8.onettlidart, i2.onettlidart)
      Atlas.UI.Controls.ToggleSwitch(v8.samovar, i2.samovar)
      Atlas.UI.Controls.ToggleSwitch(v8.stockings, i2.stockings)
      Atlas.UI.Controls.ToggleSwitch(v8.snowmachine, i2.snowmachine)
      Atlas.UI.Controls.ToggleSwitch(v8.gummybeacon, i2.gummybeacon)
      Atlas.UI.Controls.ToggleSwitch(v8.gummybeacon2, i2.gummybeacon2)
      Atlas.UI.Controls.SetDropdown(v8.gummybeacon3, i2.gummybeacon3)
    end
    Atlas.UI.Controls.ToggleSwitch(v8.honeystorm, v11.honeystorm)
    Atlas.UI.Controls.ToggleSwitch(v8.wealthclock, v11.wealthclock)
    Atlas.UI.Controls.ToggleSwitch(v8.sproutsummoner, v11.sproutsummoner)
    Atlas.UI.Controls.ToggleSwitch(v8.meteor, v11.meteor)
    Atlas.UI.Controls.ToggleSwitch(v8.boosters, v6.enabled)
    Atlas.UI.Controls.SetDropdown(v8.allowed, v6.allowed)
    Atlas.UI.Controls.SetDropdown(v8.fieldsbl, v6.fieldsbl)
    Atlas.UI.Controls.ToggleSwitch(v8.required, v6.required)
    Atlas.UI.Controls.SetSlider(v8.min, v6.min)
    Atlas.UI.Controls.SetSlider(v8.wanted, v6.wanted)
    Atlas.UI.Controls.SetSlider(v8.dicetime, v6.dicetime)
    Atlas.UI.Controls.ToggleSwitch(v8.blueberry, i.blueberry)
    Atlas.UI.Controls.ToggleSwitch(v8.honey, i.honey)
    Atlas.UI.Controls.ToggleSwitch(v8.strawberry, i.strawberry)
    Atlas.UI.Controls.ToggleSwitch(v8.treat, i.treat)
    Atlas.UI.Controls.ToggleSwitch(v8.coconut, i.coconut)
    Atlas.UI.Controls.ToggleSwitch(v8.antpass, i.antpass)
    Atlas.UI.Controls.ToggleSwitch(v8.robopass, i.robopass)
    Atlas.UI.Controls.ToggleSwitch(v8.royaljelly, i.royaljelly)
    Atlas.UI.Controls.ToggleSwitch(v8.glue, i.glue)
    Atlas.UI.Controls.SetDropdown(v8.blacklist, v5.blacklist)
    Atlas.UI.Controls.ToggleSwitch(v8.basic, v5.basic)
    Atlas.UI.Controls.ToggleSwitch(v8.mega, v5.mega)
    Atlas.UI.Controls.ToggleSwitch(v8.night, v5.night)
    Atlas.UI.Controls.ToggleSwitch(v8.extreme, v5.extreme)
    if Atlas.State.IsBeesmas then
      Atlas.UI.Controls.ToggleSwitch(v8.wintermm, i2.wintermm)
    end
    Atlas.UI.Controls.ToggleSwitch(v8.windshrine, v11.windshrine)
    Atlas.UI.Controls.ToggleSwitch(v8.farmwinds, v11.farmwinds)
    Atlas.UI.Controls.SetDropdown(v8.windsfieldsbl, v11.windsfieldsbl)
    Atlas.UI.Controls.SetTextBox(v8.shrineitem, v11.shrineitem)
    Atlas.UI.Controls.SetTextBox(v8.shrineamount, v11.shrineamount)
    Atlas.UI.Controls.ToggleSwitch(v8.materials, v11.materials)
    Atlas.UI.Controls.ToggleSwitch(v8.stacker, v11.stacker)
    Atlas.UI.Controls.ToggleSwitch(v8.tickets, v11.tickets)
    Atlas.UI.Controls.ToggleSwitch(v8.discard, v11.discard)
    Atlas.UI.Controls.ToggleSwitch(v8.printer, v11.printer)
    Atlas.UI.Controls.SetDropdown(v8.printereggs, v11.printereggs)
    Atlas.UI.Controls.ToggleSwitch(v8.hiddenstickers, v11.hiddenstickers, true)
    if Atlas.ConnectionManager and type(Atlas.ConnectionManager.hiddenstickers) == "function" then
      Atlas.ConnectionManager.hiddenstickers(v11.hiddenstickers == true)
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("hiddenstickers", v11.hiddenstickers == true, Atlas.TaskManager.task1, "cancelled", true)
    end
    if v8.nextitem then v8.nextitem.Text = "Next item: ?" end
    if v8.hiveslot then v8.hiveslot.Text = "Next hive slot: 0?" end
    if v8.prog then
      Atlas.UI.Controls.ToggleSwitch(v8.prog, v11.prog)
    else
      local apOn = Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true
      if not apOn then
        v11.prog = false
      end
      if Atlas.TaskManager and Atlas.TaskManager.tasks then
        Atlas.TaskManager.tasks.progression = apOn and true or nil
      end
    end
    Atlas.UI.Controls.ToggleSwitch(v8.bqbuy, v10.bqbuy)
    Atlas.UI.Controls.SetSlider(v8.dapperslots, v10.dapperslots)
    Atlas.UI.Controls.ToggleSwitch(v8.bqdel, v10.bqdel)
    Atlas.UI.Controls.ToggleSwitch(v8.realpot, v10.realpot)
    Atlas.UI.Controls.ToggleSwitch(v8.waxpredictor, v10.waxpredictor)
    Atlas.UI.Controls.ToggleSwitch(v8.condenser, v11.condenser)
    Atlas.UI.Controls.SetDropdown(v8.nectars, v11.nectars)
    Atlas.UI.Controls.ToggleSwitch(v8.moonamulet, false)
    Atlas.UI.Controls.ToggleSwitch(v8.staramulet, false)
    Atlas.UI.Controls.ToggleSwitch(v8.rolldouble, v9.rolldouble)
    v8.availablerolls.Text = "Available Rolls: 0?"
    v12.bee = false
    Atlas.UI.Controls.ToggleSwitch(v8.giftedbasic, false)
    Atlas.UI.Controls.ToggleSwitch(v8.buyeggs, v12.buyeggs)
    if v8.buyall then Atlas.UI.Controls.ToggleSwitch(v8.buyall, v12.buyall) end
    Atlas.UI.Controls.SetSlider(v8.eggsamount, v12.eggsamount)
    Atlas.UI.Controls.ToggleSwitch(v8.buyrj, v12.buyrj)
    Atlas.UI.Controls.SetSlider(v8.rjamount, v12.rjamount)
    Atlas.UI.Controls.ToggleSwitch(v8.rj, false)
    Atlas.UI.Controls.ToggleSwitch(v8.rjstopgifted, v12.rjstopgifted)
    Atlas.UI.Controls.SetDropdown(v8.rjbeetypes, v12.rjbeetypes)
    Atlas.UI.Controls.SetDropdown(v8.rjrarity, v12.rjrarity)
    Atlas.UI.Controls.ToggleSwitch(v8.mutations, false)
    Atlas.UI.Controls.ToggleSwitch(v8.neonberry, v12.neonberry)
    Atlas.UI.Controls.SetDropdown(v8.feedtype, v12.feedtype)
    Atlas.UI.Controls.SetSlider(v8.feedamount, v12.feedamount)
    Atlas.UI.Controls.SetDropdown(v8.beetypes, v12.beetypes)
    if v8.buyall2 then Atlas.UI.Controls.ToggleSwitch(v8.buyall2, v12.buyall2) end
    Atlas.UI.Controls.ToggleSwitch(v8.lvlup, v12.lvlup)
    Atlas.UI.Controls.ToggleSwitch(v8.buytreats, v12.buytreats)
    Atlas.UI.Controls.SetSlider(v8.targetlvl, v12.targetlvl)
    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v14)
    Atlas.UI.Controls.ToggleSwitch(v8.interrupt, v11.interrupt)
    Atlas.UI.Controls.SetDropdown(v8.intwhitelist, v11.intwhitelist)
      end)
      Atlas.Config.toys.enabled = savedToysEnabled
    end
    if p1 and p1.rbc then applySection("rbc", function()
    v8 = p1.rbc
    v9 = Atlas.Config.amulet
    v10 = Atlas.Config.rbc
    if not v10.buydrives then
      v10.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
    end
    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v10.enabled, true)
    Atlas.UI.Controls.SetDropdown(v8.preset, v10.preset)
    Atlas.UI.Controls.SetDropdown(v8.buydrives, v10.buydrives)
    Atlas.UI.Controls.ToggleSwitch(v8.materials, v10.materials)
    Atlas.UI.Controls.ToggleSwitch(v8.quitround, v10.quitround)
    Atlas.UI.Controls.ToggleSwitch(v8.disableround, v10.disableround)
    Atlas.UI.Controls.SetSlider(v8.minround, v10.minround)
    Atlas.UI.Controls.ToggleSwitch(v8.buypass, v10.buypass)
    Atlas.UI.Controls.SetSlider(v8.passcooldown, v10.passcooldown)
    Atlas.UI.Controls.ToggleSwitch(v8.precise, v10.precise)
    Atlas.UI.Controls.SetSlider(v8.precisemin, v10.precisemin)
    Atlas.UI.Controls.ToggleSwitch(v8.rerollbees, v10.rerollbees)
    Atlas.UI.Controls.SetSlider(v8.rerollbeesmax, v10.rerollbeesmax)
    Atlas.UI.Controls.ToggleSwitch(v8.goldcog, v10.goldcog)
    Atlas.UI.Controls.SetSlider(v8.goldcogmax, v10.goldcogmax)
    Atlas.UI.Controls.ToggleSwitch(v8.boosters, v10.boosters)
    Atlas.UI.Controls.ToggleSwitch(v8.boostersrbc, v10.boostersrbc)
    Atlas.UI.Controls.SetSlider(v8.boostersround, v10.boostersround)
    Atlas.UI.Controls.ToggleSwitch(v8.stacker, v10.stacker)
    Atlas.UI.Controls.ToggleSwitch(v8.stackerrbc, v10.stackerrbc)
    Atlas.UI.Controls.SetSlider(v8.stackerround, v10.stackerround)
    Atlas.UI.Controls.SetDropdown(v8.bestbluefield, v10.bestbluefield)
    Atlas.UI.Controls.SetDropdown(v8.bestredfield, v10.bestredfield)
    Atlas.UI.Controls.SetDropdown(v8.bestwhitefield, v10.bestwhitefield)
    Atlas.UI.Controls.SetDropdown(v8.goomethod, v10.goomethod)
    Atlas.UI.Controls.ToggleSwitch(v8.homepage, v10.homepage)
    Atlas.UI.Controls.SetSlider(v8.homepagemin, v10.homepagemin)
    Atlas.UI.Controls.ToggleSwitch(v8.highestcog, v10.highestcog)
    Atlas.UI.Controls.ToggleSwitch(v8.cogconvert, v10.cogconvert)
    Atlas.UI.Controls.SetSlider(v8.highestcogmax, v10.highestcogmax)
    Atlas.UI.Controls.ToggleSwitch(v8.rerollquests, v10.rerollquests)
    Atlas.UI.Controls.SetSlider(v8.rerollquestsmin, v10.rerollquestsmin)
    Atlas.UI.Controls.ToggleSwitch(v8.cogupgrades, v10.cogupgrades)
    Atlas.UI.Controls.ToggleSwitch(v8.rerollupgrades, v10.rerollupgrades)
    Atlas.UI.Controls.SetSlider(v8.rerollupgradesmax, v10.rerollupgradesmax)
    Atlas.UI.Controls.ToggleSwitch(v8.upgrades, v10.upgrades)
    Atlas.UI.Controls.ToggleSwitch(v8.mask, v10.mask)
    Atlas.UI.Controls.SetSlider(v8.maskmin, v10.maskmin)
    Atlas.UI.Controls.SetDropdown(v8.bluemask, v10.bluemask)
    Atlas.UI.Controls.SetDropdown(v8.redmask, v10.redmask)
    Atlas.UI.Controls.SetDropdown(v8.whitemask, v10.whitemask)
    Atlas.UI.Controls.ToggleSwitch(v8.tool, v10.tool)
    Atlas.UI.Controls.SetSlider(v8.toolmin, v10.toolmin)
    Atlas.UI.Controls.SetDropdown(v8.bluetool, v10.bluetool)
    Atlas.UI.Controls.SetDropdown(v8.redtool, v10.redtool)
    Atlas.UI.Controls.SetDropdown(v8.whitetool, v10.whitetool)
    Atlas.UI.Controls.ToggleSwitch(v8.amulet, v9.cog)
    Atlas.UI.Controls.ToggleSwitch(v8.amuletold, v9.cogold)
    end) end
    if p1 and p1.webhook then applySection("webhook", function()
    i = p1.webhook
    v5 = Atlas.Config.webhook
    Atlas.State.Gates.inventory = Atlas.Webhooks.getinventory()
    Atlas.State.Gates.dashboard = nil
    Atlas.UI.Controls.ToggleSwitch(i.enabled, v5.enabled)
    Atlas.UI.Controls.SetSlider(i.interval, v5.interval)
    Atlas.UI.Controls.SetTextBox(i.url, v5.url)
    Atlas.UI.Controls.ToggleSwitch(i.balloon, v5.balloon)
    Atlas.UI.Controls.ToggleSwitch(i.nectars, v5.nectars)
    Atlas.UI.Controls.ToggleSwitch(i.planters, v5.planters)
    Atlas.UI.Controls.ToggleSwitch(i.items, v5.items)
    Atlas.UI.Controls.ToggleSwitch(i.console, v5.console)
    Atlas.UI.Controls.ToggleSwitch(i.questdone, v5.questdone)
    Atlas.UI.Controls.ToggleSwitch(i.stickers, v5.stickers)
    Atlas.UI.Controls.ToggleSwitch(i.beequips, v5.beequips)
    Atlas.UI.Controls.ToggleSwitch(i.drives, v5.drives)
    Atlas.UI.Controls.ToggleSwitch(i.dappershop, v5.dappershop)
    Atlas.UI.Controls.ToggleSwitch(i.disconnect, v5.disconnect)
    Atlas.UI.Controls.SetTextBox(i.disconnectid, v5.disconnectid)
    Atlas.UI.Controls.ToggleSwitch(i.graphenabled, v5.graph)
    Atlas.UI.Controls.SetTextBox(i.graphurl, v5.graphurl)
    Atlas.UI.Controls.ToggleSwitch(i.dashboard, v5.dashboard)
    Atlas.UI.Controls.SetTextBox(i.key, v5.key)
    end) end
    if p1 and p1.config then applySection("config", function()
    v18 = p1.config
    v20 = Atlas.Config.vars
    if v20.movement == "Tween" then
      v20.cannon = false
      v20.jumpshortcuts = false
    end
    if type(v20.walkspeed) ~= "number" or v20.walkspeed ~= v20.walkspeed then
      v20.walkspeed = 45
    elseif v20.walkspeed > 90 then
      v20.walkspeed = 90
    elseif v20.walkspeed < 1 then
      v20.walkspeed = 1
    end
    if type(v20.tweenspeed) ~= "number" or v20.tweenspeed ~= v20.tweenspeed then
      v20.tweenspeed = 6
    elseif v20.tweenspeed > 12 and not _G.unlocktween then
      v20.tweenspeed = 12
    elseif v20.tweenspeed < 1 then
      v20.tweenspeed = 1
    end
    Atlas.UI.Controls.ToggleSwitch(v18.cannon, v20.cannon)
    Atlas.UI.Controls.ToggleSwitch(v18.jumpshortcuts, v20.jumpshortcuts)
    if v18.outsidefield then Atlas.UI.Controls.ToggleSwitch(v18.outsidefield, v20.outsidefield) end
    Atlas.UI.Controls.SetDropdown(v18.movement, v20.movement)
    Atlas.UI.Controls.ToggleSwitch(v18.wsenabled, v20.wsenabled)
    Atlas.UI.Controls.ToggleSwitch(v18.smartws, v20.smartws)
    Atlas.UI.Controls.ToggleSwitch(v18.smartcombo, v20.smartcombo)
    Atlas.UI.Controls.ToggleSwitch(v18.smartcoconut, v20.smartcoconut)
    Atlas.UI.Controls.ToggleSwitch(v18.smartshower, v20.smartshower)
    Atlas.UI.Controls.SetSlider(v18.walkspeed, v20.walkspeed)
    Atlas.UI.Controls.SetSlider(v18.walkspeed2, v20.walkspeed2)
    Atlas.UI.Controls.SetSlider(v18.tweenspeed, v20.tweenspeed)
    Atlas.UI.Controls.RemoveAllDropdownItems(v18.config)
    local _okList, _cfgFiles = pcall(function()
      if type(isfolder) == "function" and not isfolder("atlas1") then
        return {}
      end
      if type(listfiles) == "function" then
        return listfiles("atlas1")
      end
      return {}
    end)
    if _okList and type(_cfgFiles) == "table" then
      local seenPresets = {}
      for _, rawEntry in ipairs(_cfgFiles) do
        local norm = (tostring(rawEntry):gsub("\\", "/"))
        if not string.find(norm, "..", 1, true) then
          local fname = string.match(norm, "([^/]+)$") or norm
          if string.sub(fname, -5) == ".json" then
            local base = string.sub(fname, 1, -6)
            local safeBase = (Atlas.Utils and Atlas.Utils.SanitizeConfigName) and Atlas.Utils.SanitizeConfigName(base, false) or base
            if safeBase and not seenPresets[safeBase] then
              seenPresets[safeBase] = true
              Atlas.UI.Controls.AddDropdownItem(v18.config, v18.settingsfolder, safeBase)
            end
          end
        end
      end
    end
    Atlas.UI.Controls.SetDropdown(v18.config, Atlas.State.ConfigName)
    Atlas.UI.Controls.SetTextBox(v18.title, v20.title)
    if (not v20.title or v20.title == "") and v18.title and type(v18.title.Callback) == "function" then
      v18.title.Callback("Atlas v1.2")
    end
    Atlas.UI.Controls.SetTextBox(v18.background, v20.background)
    Atlas.UI.Controls.SetTextBox(v18.scale, v20.scale)
    if type(v18.color) == "function" then
      local cVal = false
      if type(v20.color) == "table" and type(v20.color[1]) == "number" and type(v20.color[2]) == "number" and type(v20.color[3]) == "number" then
        cVal = Color3.fromHSV(
          math.clamp(v20.color[1], 0, 1),
          math.clamp(v20.color[2], 0, 1),
          math.clamp(v20.color[3], 0, 1)
        )
      end
      v18.color(cVal)
    end
    if v18.menukey and v18.menukey.SetKey then
      v18.menukey.SetKey(v20.menukey or "RightControl")
    end
    end) end
    if p1 and p1.debug then applySection("debug", function()
    v8 = p1.debug
    i = Atlas.Config.autofarm
    v6 = Atlas.Config.misc
    v9 = Atlas.Config.assist
    v10 = Atlas.Config.antilag
    v11 = Atlas.Config.detected
    Atlas.UI.Controls.ToggleSwitch(v8.anonymous, v6.anonymous)
    Atlas.UI.Controls.ToggleSwitch(v8.multiplefields, i.multiplefields)
    Atlas.UI.Controls.ToggleSwitch(v8.mobiletoggle, v6.mobiletoggle)
    Atlas.UI.Controls.ToggleSwitch(v8.console, v6.console)
    Atlas.UI.Controls.ToggleSwitch(v8.autorejoin, v6.autorejoin, true)
    Atlas.UI.Controls.ToggleSwitch(v8.tokens, v10.tokens)
    Atlas.UI.Controls.ToggleSwitch(v8.honeytokens, v10.honeytokens)
    Atlas.UI.Controls.ToggleSwitch(v8.particles, v10.particles)
    Atlas.UI.Controls.SetDropdown(v8.particlesbl, v10.particlesbl)
    Atlas.UI.Controls.ToggleSwitch(v8.dupedtokens, v10.dupedtokens)
    Atlas.UI.Controls.ToggleSwitch(v8.blooms, v10.blooms)
    Atlas.UI.Controls.ToggleSwitch(v8.marks, v10.marks)
    Atlas.UI.Controls.ToggleSwitch(v8.bees, v10.bees)
    Atlas.UI.Controls.ToggleSwitch(v8.flowers, v10.flowers)
    Atlas.UI.Controls.ToggleSwitch(v8.balloons, v10.balloons)
    Atlas.UI.Controls.ToggleSwitch(v8.decorations, v10.decorations)
    Atlas.UI.Controls.ToggleSwitch(v8.textures, v10.textures)
    Atlas.UI.Controls.ToggleSwitch(v8.rendering, v10.norender)
    Atlas.UI.Controls.ToggleSwitch(v8.players, v10.players)
    Atlas.UI.Controls.ToggleSwitch(v8.bssui, v10.bssui)
    Atlas.UI.Controls.ToggleSwitch(v8.main, v10.main)
    Atlas.UI.Controls.ToggleSwitch(v8.fastshower, v11.fastshower, true)
    Atlas.UI.Controls.ToggleSwitch(v8.fastcoconut, v11.fastcoconut, true)
    Atlas.UI.Controls.ToggleSwitch(v8.fastcombococonut, v11.fastcombococonut, true)
    Atlas.UI.Controls.ToggleSwitch(v8.tprare, v11.tprare, true)
    Atlas.UI.Controls.SetDropdown(v8.rares, v11.rares)
    Atlas.UI.Controls.ToggleSwitch(v8.enabled, v9.enabled)
    Atlas.UI.Controls.ToggleSwitch(v8.combococonuts, v9.combococonuts)
    Atlas.UI.Controls.ToggleSwitch(v8.showers, v9.showers)
    end) end
    Atlas.State.SuppressConfigSave = nil
    Atlas.Utils.SaveConfig()
    if p1 and p1.home and p1.home.stop_everything then
      Atlas.UI.Controls.ToggleSwitch(p1.home.stop_everything, not p2, true)
    end
    Atlas.State.IsRunning = p2
    if Atlas.Features and Atlas.Features.SyncProgressionTabControls then
      pcall(Atlas.Features.SyncProgressionTabControls, false)
    end
    if p2 and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and not Atlas.State.AutoProgApplying and Atlas.Features and Atlas.Features.AutoProg then
      Atlas.Features.AutoProg.Enable("apply")
    elseif Atlas.Features and Atlas.Features.RefreshProgressionUI then
      pcall(Atlas.Features.RefreshProgressionUI)
    end
    if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
      pcall(Atlas.UI.Controls.RefreshAllOpenFolders)
    end
    return
  end
  Atlas.ConfigApply(Atlas.UI.Elements, true)
  if Atlas.UI and Atlas.UI.MainFrame then
    Atlas.UI.MainFrame.Visible = true
  end
  if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
    pcall(Atlas.UI.Controls.RefreshAllOpenFolders)
    if type(task) == "table" and type(task.defer) == "function" then
      task.defer(function()
        if Atlas.Services and Atlas.Services.RunService and Atlas.Services.RunService.Heartbeat then
          pcall(function() Atlas.Services.RunService.Heartbeat:Wait() end)
        end
        if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
          pcall(Atlas.UI.Controls.RefreshAllOpenFolders)
        end
      end)
    end
  end
  return "__ATLAS_STOP__"
end
