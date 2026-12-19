-- ============================================================================
-- Atlas BSS :: startup.lua
-- ConfigApply initialization, live home telemetry updater, and startup activation
-- ============================================================================

local NECTAR_NAMES = {
  "Comforting",
  "Motivating",
  "Satisfying",
  "Refreshing",
  "Invigorating",
}

local function finiteNum(n)
  return (type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge) and n or 0
end

local function formatClockHMS(totalSec)
  local sec = math.max(0, math.floor(finiteNum(totalSec)))
  return string.format("%02i:%02i:%02i", math.floor(sec / 3600), math.floor(sec / 60 % 60), math.floor(sec % 60))
end

local function setKpiLabelText(lbl, prefix, rawText, rawPrefix)
  if not lbl then
    return
  end
  local useRaw = false
  if type(lbl) == "userdata" or type(lbl) == "table" then
    local okAttr, rawAttr = pcall(function()
      return type(lbl.GetAttribute) == "function" and lbl:GetAttribute("RawValue") == true
    end)
    if okAttr and rawAttr then
      useRaw = true
    end
  end
  pcall(function()
    lbl.Text = useRaw and ((rawPrefix or "") .. rawText) or (prefix .. rawText)
  end)
end

return function(Atlas)
  Atlas.ConfigApply = function(elements, isRunning, keepSession)
    if isRunning == nil then
      isRunning = Atlas.State.IsRunning
    end
    Atlas.State.SuppressConfigSave = true
    if elements and elements.home and elements.home.stop_everything then
      Atlas.UI.Controls.ToggleSwitch(elements.home.stop_everything, true)
    end
    if Atlas.UI.ActiveBeeSelect then
      if Atlas.UI.ActiveBeeSelect[1] then
        if Atlas.UI._pruneModalResources then
          pcall(Atlas.UI._pruneModalResources, Atlas.UI.ActiveBeeSelect[1])
        end
        pcall(function() Atlas.UI.ActiveBeeSelect[1]:Destroy() end)
      end
      Atlas.UI.ActiveBeeSelect = nil
    end

    local function getHoneyStatObj()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      local cs = lp and (lp:FindFirstChild("CoreStats") or (type(lp) == "table" and lp.CoreStats or nil))
      return cs and (cs:FindFirstChild("Honey") or (type(cs) == "table" and cs.Honey or nil)) or nil
    end

    local function getServerUptimeSec()
      if workspace then
        local st = workspace:FindFirstChild("ServerTime")
        if st and type(st.Value) == "number" then
          return finiteNum(st.Value)
        end
        local sst = workspace:FindFirstChild("ServerStartTime")
        if sst and type(sst.Value) == "number" and sst.Value > 0 then
          local osT = workspace:FindFirstChild("OsTime")
          local nowUnix = (osT and type(osT.Value) == "number" and osT.Value > 0) and osT.Value or os.time()
          return math.max(0, finiteNum(nowUnix - sst.Value))
        end
      end
      return 0
    end

    if elements and elements.home and not (keepSession and Atlas.ThreadManager:Get("stats")) then
      Atlas.State.SessionStartTime = os.clock()
      local startHoneyObj = getHoneyStatObj()
      Atlas.State.SessionStartHoney = (startHoneyObj and type(startHoneyObj.Value) == "number") and finiteNum(startHoneyObj.Value) or 0
      if Atlas.UI.Console and Atlas.UI.Console.clear then
        pcall(Atlas.UI.Console.clear)
      end
      if Atlas.UI.Console and Atlas.UI.Console.log then
        pcall(Atlas.UI.Console.log, "Started")
      end
      Atlas.ThreadManager:Cancel("stats")
      Atlas.ThreadManager:Add("stats", function()
        local homeUi = elements.home
        local honeyObj = getHoneyStatObj()
        while Atlas.UI and Atlas.UI.ScreenGui and Atlas.UI.ScreenGui.Parent do
          local elapsed = math.max(0, finiteNum(os.clock() - (Atlas.State.SessionStartTime or os.clock())))
          if not (honeyObj and honeyObj.Parent) then
            honeyObj = getHoneyStatObj()
          end
          local startHoney = finiteNum(Atlas.State.SessionStartHoney)
          local curHoney = (honeyObj and type(honeyObj.Value) == "number") and finiteNum(honeyObj.Value) or startHoney
          local sessHoney = finiteNum(curHoney - startHoney)
          local hph = finiteNum(sessHoney / math.max(elapsed, 0.001) * 3600)
          local srvSec = getServerUptimeSec()

          local fmtNum = (Atlas.Utils and Atlas.Utils.FormatNumber) or tostring
          local uptimeStr = formatClockHMS(elapsed)
          local srvUptimeStr = formatClockHMS(srvSec)
          local sessHoneyStr = fmtNum(sessHoney)
          local hphStr = fmtNum(hph)

          setKpiLabelText(homeUi.uptime, "Uptime: ", uptimeStr)
          setKpiLabelText(homeUi.server_uptime, "Server Uptime: ", srvUptimeStr, "Srv ")
          setKpiLabelText(homeUi.session_honey, "Session Honey: ", sessHoneyStr)
          setKpiLabelText(homeUi.honey_per_hour, "Honey Per Hour: ", hphStr)

          local ft = Atlas.State and Atlas.State.FarmTelemetry
          local rate, fPct, tPct, cPct, aborts = 0, 0, 0, 0, 0
          if ft then
            rate = math.max(0, math.floor(finiteNum(ft.pollenRate) + 0.5))
            local fT = math.max(0, finiteNum(ft.fieldTime))
            local tT = math.max(0, finiteNum(ft.travelTime))
            local cT = math.max(0, finiteNum(ft.convertTime))
            local tot = fT + tT + cT
            if tot > 0 then
              fPct = math.clamp(math.floor(fT / tot * 100 + 0.5), 0, 100)
              tPct = math.clamp(math.floor(tT / tot * 100 + 0.5), 0, 100 - fPct)
              cPct = math.max(0, 100 - fPct - tPct)
            end
            aborts = math.max(0, math.floor(finiteNum(ft.stuckAborts)))
          end

          local rateStr = fmtNum(rate) .. "/s"
          local effStr = string.format("Field %d%% | Travel %d%% | Conv %d%% | Stuck %d", fPct, tPct, cPct, aborts)
          setKpiLabelText(homeUi.pollen_per_sec, "Pollen/s: ", rateStr)
          if homeUi.farm_efficiency then
            pcall(function()
              homeUi.farm_efficiency.Text = effStr
            end)
          end
          if type(homeUi.updateTelemetry) == "function" then
            pcall(homeUi.updateTelemetry, {
              elapsed = elapsed,
              serverUptime = srvSec,
              sessionHoney = sessHoney,
              honeyPerHour = hph,
              pollenPerSec = rate,
              fieldPct = fPct,
              travelPct = tPct,
              convPct = cPct,
              convertPct = cPct,
              stuckAborts = aborts,
              stuckCount = aborts,
            })
          end
          task.wait(1)
        end
      end)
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

    local Controls = Atlas.UI.Controls

    if elements and elements.farming then
      applySection("farming", function()
        local ui = elements.farming
        local puffCfg = Atlas.Config.puffshrooms
        local afCfg = Atlas.Config.autofarm
        local beesmasCfg = Atlas.Config.beesmas
        local convCfg = Atlas.Config.convert
        local spCfg = Atlas.Config.sprouts
        local faceCfg = Atlas.Config.face
        local miscCfg = Atlas.Config.misc
        local ahCfg = Atlas.Config.autohop

        for idx = 1, 3 do
          local fName = afCfg["field" .. idx]
          if not (Atlas.State.FieldTokens and fName and Atlas.State.FieldTokens[fName]) and not (idx > 1 and fName == "None") then
            afCfg["field" .. idx] = (idx == 1) and "Dandelion Field" or "None"
          end
        end

        Controls.SetDropdown(ui.field1, afCfg.field1)
        Controls.SetDropdown(ui.field2, afCfg.field2)
        Controls.SetDropdown(ui.field3, afCfg.field3)
        Controls.SetSlider(ui.fieldinterval, afCfg.fieldinterval)
        Controls.ToggleSwitch(ui.autofarm, afCfg.enabled)
        Controls.ToggleSwitch(ui.sprinklers, afCfg.sprinklers)
        Controls.ToggleSwitch(ui.autodig, afCfg.autodig)
        Controls.ToggleSwitch(ui.scorching, afCfg.scorching)
        Controls.SetSlider(ui.scorchingscore, afCfg.scorchingscore)
        Controls.ToggleSwitch(ui.xflame, afCfg.xflame)
        Controls.SetSlider(ui.xflametokens, afCfg.xflametokens)
        Controls.ToggleSwitch(ui.pop, afCfg.pop)
        Controls.ToggleSwitch(ui.gummy, afCfg.gummy)
        Controls.ToggleSwitch(ui.blooms, afCfg.blooms)
        Controls.ToggleSwitch(ui.petals, afCfg.petals)
        Controls.ToggleSwitch(ui.bubbles, afCfg.bubbles)
        Controls.ToggleSwitch(ui.coconuts, afCfg.coconuts)
        Controls.ToggleSwitch(ui.combococonuts, afCfg.combococonuts)
        Controls.SetSlider(ui.comboamount, afCfg.comboamount)
        Controls.ToggleSwitch(ui.combofield, afCfg.combofield)
        Controls.ToggleSwitch(ui.dupedtokens, afCfg.dupedtokens)
        Controls.ToggleSwitch(ui.smileyboosts, afCfg.smileyboosts)
        Controls.ToggleSwitch(ui.flames, afCfg.flames)
        Controls.ToggleSwitch(ui.fuzzbombs, afCfg.fuzzbombs)
        Controls.ToggleSwitch(ui.leaves, afCfg.leaves)
        if ui.sparklesany then
          Controls.ToggleSwitch(ui.sparklesany, afCfg.sparklesany ~= false)
        end
        Controls.ToggleSwitch(ui.marks, afCfg.marks)
        Controls.ToggleSwitch(ui.precise, afCfg.precise)
        Controls.ToggleSwitch(ui.precisemark, afCfg.precisemark)
        Controls.ToggleSwitch(ui.precisemarkstand, afCfg.precisemarkstand)
        Controls.ToggleSwitch(ui.showers, afCfg.showers)
        Controls.ToggleSwitch(ui.clouds, afCfg.clouds)
        Controls.ToggleSwitch(ui.balloons, afCfg.balloons)
        Controls.ToggleSwitch(ui.ignorehoney, afCfg.ignorehoney)
        Controls.SetDropdown(ui.priority, afCfg.priority)
        Controls.SetDropdown(ui.dupedtokens2, afCfg.dupedtokens2)
        Controls.SetDropdown(ui.sprinklerpos, afCfg.sprinklerpos)
        Controls.ToggleSwitch(ui.honey, convCfg.honey)
        Controls.SetSlider(ui.honeyat, convCfg.honeyat)
        Controls.ToggleSwitch(ui.balloon, convCfg.balloon)
        Controls.SetSlider(ui.balloonat, convCfg.balloonat)
        Controls.ToggleSwitch(ui.wait, convCfg.wait)
        Controls.SetSlider(ui.waittime, convCfg.waittime)
        Controls.ToggleSwitch(ui.precisestand, convCfg.precisestand)
        Controls.SetSlider(ui.precisestandat, convCfg.precisestandat)
        Controls.ToggleSwitch(ui.coconut, convCfg.coconut)
        Controls.SetSlider(ui.coconutat, convCfg.coconutat)
        Controls.ToggleSwitch(ui.instant, convCfg.instant)
        Controls.SetDropdown(ui.instants, convCfg.instants)
        Controls.ToggleSwitch(ui.honeymask, convCfg.honeymask)
        Controls.SetDropdown(ui.defaultmask, convCfg.defaultmask)
        if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.mask then
          pcall(Atlas.State.Timers.mask)
        end
        Controls.ToggleSwitch(ui.festivegift, convCfg.festivegift)
        Controls.ToggleSwitch(ui.convertfield, convCfg.convertfield)
        Controls.ToggleSwitch(ui.balloonbag, convCfg.balloonbag)
        Controls.ToggleSwitch(ui.balloonbloat, convCfg.balloonbloat)
        Controls.ToggleSwitch(ui.enzymes, convCfg.enzymes)
        Controls.ToggleSwitch(ui.resetconvert, convCfg.resetconvert)
        Controls.ToggleSwitch(ui.guiding, afCfg.guiding)
        Controls.SetDropdown(ui.guidingfieldsbl, afCfg.guidingfieldsbl)
        Controls.ToggleSwitch(ui.sprouts, spCfg.enabled)
        Controls.SetDropdown(ui.fieldsbl2, spCfg.fieldsbl)
        Controls.SetDropdown(ui.raritybl, spCfg.raritybl)
        Controls.ToggleSwitch(ui.plant, spCfg.plant)
        Controls.ToggleSwitch(ui.collect, spCfg.collect)
        Controls.ToggleSwitch(ui.plantday, spCfg.plantday)
        Controls.ToggleSwitch(ui.plantnight, spCfg.plantnight)
        if ui.sproutsleft then
          ui.sproutsleft.Text = "Amount Left: ?"
        end
        Controls.SetTextBox(ui.amount, spCfg.amount)
        if Atlas.State.IsBeesmas then
          Controls.ToggleSwitch(ui.snowflake, beesmasCfg.snowflake)
          Controls.SetSlider(ui.snowflakeat, beesmasCfg.snowflakeat)
          Controls.ToggleSwitch(ui.honeymaskwreath, beesmasCfg.honeymaskwreath)
          Controls.ToggleSwitch(ui.coolbreeze, beesmasCfg.coolbreeze)
        end
        Controls.ToggleSwitch(ui.balloons2, faceCfg.balloons)
        Controls.ToggleSwitch(ui.gballoons, faceCfg.gballoons)
        Controls.ToggleSwitch(ui.bubbles2, faceCfg.bubbles)
        Controls.ToggleSwitch(ui.gbubbles, faceCfg.gbubbles)
        Controls.ToggleSwitch(ui.blooms2, faceCfg.blooms)
        Controls.ToggleSwitch(ui.center, faceCfg.center)
        Controls.ToggleSwitch(ui.fires, faceCfg.fires)
        Controls.ToggleSwitch(ui.refresh, faceCfg.refresh)
        Controls.ToggleSwitch(ui.shiftlock, faceCfg.shiftlock)
        Controls.SetDropdown(ui.method, faceCfg.method)
        Controls.SetDropdown(ui.direction, faceCfg.direction)
        Controls.ToggleSwitch(ui.puffshrooms, puffCfg.enabled)
        Controls.ToggleSwitch(ui.highlvlpriority, puffCfg.highlvlpriority)
        Controls.ToggleSwitch(ui.maintain, puffCfg.maintain)
        Controls.SetSlider(ui.min, puffCfg.min)
        Controls.SetSlider(ui.max, puffCfg.max)
        Controls.SetSlider(ui.mintime, puffCfg.mintime)
        Controls.SetDropdown(ui.rarity, puffCfg.rarity)
        Controls.SetDropdown(ui.fieldsbl, puffCfg.fieldsbl)
        Controls.SetDropdown(ui.priorityfields, puffCfg.priorityfields)
        Controls.SetDropdown(ui.follow, miscCfg.follow)
        Controls.SetDropdown(ui.followfieldsbl, miscCfg.followfieldsbl)
        Controls.ToggleSwitch(ui.sprinkleronly, miscCfg.sprinkleronly)
        Controls.ToggleSwitch(ui.badges, afCfg.badges)
        Controls.SetDropdown(ui.badgesbl, afCfg.badgesbl)
        Controls.SetDropdown(ui.badgesp, afCfg.badgesp)
        Controls.ToggleSwitch(ui.badgesclaim, afCfg.badgesclaim)
        if ahCfg then
          if Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.ApplyAccountConfig then
            pcall(Atlas.Features.AutoHop.ApplyAccountConfig)
          end
          local userStoppedTurbo = (_G.__ATLAS_AUTOHOP_USER_STOP == true)
            or (Atlas.Features and Atlas.Features.AutoHop and Atlas.Features.AutoHop.ConsumeUserStopFlag and Atlas.Features.AutoHop.ConsumeUserStopFlag() == true)
          if userStoppedTurbo then
            _G.__ATLAS_AUTOHOP_USER_STOP = nil
            ahCfg.enabled = false
          end
          Controls.ToggleSwitch(ui.autohop_enabled, ahCfg.enabled, true)
          Controls.SetDropdown(ui.autohop_mode, ahCfg.mode or "Solo", true)
          Controls.SetDropdown(ui.autohop_min_rarity, ahCfg.min_rarity or "Any", true)
          Controls.SetTextBox(ui.autohop_room, ahCfg.room or "atlas1", true)
          Controls.ToggleSwitch(ui.autohop_turbo, ahCfg.turbo ~= false, true)
          Controls.ToggleSwitch(ui.autohop_auto_scout, ahCfg.auto_scout_others ~= false, true)
          Controls.ToggleSwitch(ui.autohop_convert, ahCfg.auto_convert ~= false, true)
          Controls.SetSlider(ui.autohop_delay, (ahCfg.hop_delay ~= nil) and ahCfg.hop_delay or 1, true)
          Controls.ToggleSwitch(ui.autohop_tg_enabled, ahCfg.tg_enabled == true, true)
          Controls.SetDropdown(ui.autohop_tg_interval, ahCfg.tg_interval or "5 min", true)
        end
      end)
    end

    if elements and elements.combat then
      applySection("combat", function()
        local ui = elements.combat
        local combatCfg = Atlas.Config.combat
        local amuletCfg = Atlas.Config.amulet
        Controls.ToggleSwitch(ui.demonmask, combatCfg.demonmask)
        Controls.SetDropdown(ui.dmwhitelist, combatCfg.dmwhitelist)
        Controls.ToggleSwitch(ui.stingers, combatCfg.stingers)
        Controls.SetDropdown(ui.stingers2, combatCfg.stingers2)
        Controls.ToggleSwitch(ui.starsaw, combatCfg.starsaw)
        Controls.SetDropdown(ui.starsaw2, combatCfg.starsaw2)
        Controls.ToggleSwitch(ui.babylove, combatCfg.babylove)
        if ui.babylovefarm then Controls.ToggleSwitch(ui.babylovefarm, combatCfg.babylovefarm) end
        Controls.ToggleSwitch(ui.tunnelbear, combatCfg.tunnelbear)
        Controls.ToggleSwitch(ui.kingbeetle, combatCfg.kingbeetle)
        Controls.ToggleSwitch(ui.kbamulet, amuletCfg.kb)
        Controls.ToggleSwitch(ui.kbamuletold, amuletCfg.kbold)
        Controls.ToggleSwitch(ui.avoidmobs, combatCfg.avoidmobs)
        Controls.ToggleSwitch(ui.aphid, combatCfg.aphid)
        Controls.ToggleSwitch(ui.ladybug, combatCfg.ladybug)
        Controls.ToggleSwitch(ui.beetle, combatCfg.beetle)
        Controls.ToggleSwitch(ui.spider, combatCfg.spider)
        Controls.ToggleSwitch(ui.mantis, combatCfg.mantis)
        Controls.ToggleSwitch(ui.scorpion, combatCfg.scorpion)
        Controls.ToggleSwitch(ui.werewolf, combatCfg.werewolf)
        Controls.ToggleSwitch(ui.vicious, combatCfg.vicious)
        Controls.ToggleSwitch(ui.viciousdaily, combatCfg.viciousdaily)
        Controls.ToggleSwitch(ui.viciousgifted, combatCfg.viciousgifted)
        Controls.ToggleSwitch(ui.viciousignore, combatCfg.viciousignore)
        Controls.SetSlider(ui.viciousmin, combatCfg.viciousmin)
        Controls.SetSlider(ui.viciousmax, combatCfg.viciousmax)
        Controls.ToggleSwitch(ui.windy, combatCfg.windy)
        Controls.SetSlider(ui.windymin, combatCfg.windymin)
        Controls.SetSlider(ui.windymax, combatCfg.windymax)
        Controls.ToggleSwitch(ui.windydegrade, combatCfg.windydegrade)
        Controls.SetSlider(ui.windymaxkills, combatCfg.windymaxkills)
        Controls.ToggleSwitch(ui.vialsdonate, combatCfg.vialsdonate)
        Controls.SetSlider(ui.vialsmin, combatCfg.vialsmin)
        Controls.ToggleSwitch(ui.crab, combatCfg.crab)
        Controls.SetDropdown(ui.crabmethod, combatCfg.crabmethod)
        Controls.ToggleSwitch(ui.craboil, combatCfg.craboil)
        Controls.ToggleSwitch(ui.mondo, combatCfg.mondo)
        Controls.ToggleSwitch(ui.lootmondo, combatCfg.lootmondo)
        Controls.SetSlider(ui.mondotime, combatCfg.mondotime)
        Controls.ToggleSwitch(ui.mondoprep, combatCfg.mondoprep)
        Controls.SetSlider(ui.mondopreptime, combatCfg.mondopreptime)
        Controls.ToggleSwitch(ui.ant, combatCfg.ant)
        Controls.ToggleSwitch(ui.antpass, combatCfg.antpass)
        Controls.ToggleSwitch(ui.antamulet, amuletCfg.ant)
        Controls.ToggleSwitch(ui.antamuletold, amuletCfg.antold)
        Controls.ToggleSwitch(ui.snail, combatCfg.snail)
        Controls.ToggleSwitch(ui.snailamulet, amuletCfg.snail)
        Controls.ToggleSwitch(ui.snailold, amuletCfg.snailold)
      end)
    end

    if elements and elements.quests then
      local savedQuestEnabled = Atlas.Config.autoquest.enabled
      applySection("quests", function()
        local ui = elements.quests
        local aqCfg = Atlas.Config.autoquest
        aqCfg.enabled = true
        local ft = Atlas.State and Atlas.State.FieldTokens
        if type(ft) == "table" and next(ft) ~= nil then
          if type(aqCfg.bestbluefield) ~= "string" or not ft[aqCfg.bestbluefield] then
            aqCfg.bestbluefield = ft["Pine Tree Forest"] and "Pine Tree Forest" or (ft["Bamboo Field"] and "Bamboo Field" or "Blue Flower Field")
          end
          if type(aqCfg.bestredfield) ~= "string" or not ft[aqCfg.bestredfield] then
            aqCfg.bestredfield = ft["Rose Field"] and "Rose Field" or (ft["Strawberry Field"] and "Strawberry Field" or "Mushroom Field")
          end
          if type(aqCfg.bestwhitefield) ~= "string" or not ft[aqCfg.bestwhitefield] then
            aqCfg.bestwhitefield = ft["Pineapple Patch"] and "Pineapple Patch" or (ft["Spider Field"] and "Spider Field" or "Dandelion Field")
          end
        end
        Controls.SetDropdown(ui.bestbluefield, aqCfg.bestbluefield)
        Controls.SetDropdown(ui.bestredfield, aqCfg.bestredfield)
        Controls.SetDropdown(ui.bestwhitefield, aqCfg.bestwhitefield)
        Controls.SetDropdown(ui.goomethod, aqCfg.goomethod)
        if Atlas.State.IsBeesmas then
          Controls.ToggleSwitch(ui.xmas, aqCfg.xmas)
          Controls.ToggleSwitch(ui.xmasprio, aqCfg.xmasprio)
        end
        Controls.ToggleSwitch(ui.pollen, aqCfg.pollen)
        Controls.ToggleSwitch(ui.goo, aqCfg.goo)
        Controls.ToggleSwitch(ui.mobs, aqCfg.mobs)
        Controls.ToggleSwitch(ui.ants, aqCfg.ants)
        Controls.ToggleSwitch(ui.ragetokens, aqCfg.ragetokens)
        Controls.ToggleSwitch(ui.puffshrooms, aqCfg.puffshrooms)
        Controls.ToggleSwitch(ui.petals, aqCfg.petals)
        Controls.ToggleSwitch(ui.nearblooms, aqCfg.nearblooms)
        Controls.ToggleSwitch(ui.dupedtokens, aqCfg.dupedtokens)
        Controls.ToggleSwitch(ui.windshrine, aqCfg.windshrine)
        Controls.ToggleSwitch(ui.memorymatch, aqCfg.memorymatch)
        Controls.ToggleSwitch(ui.sharebeans, aqCfg.sharebeans)
        Controls.ToggleSwitch(ui.craft, aqCfg.craft)
        Controls.ToggleSwitch(ui.items, aqCfg.items)
        Controls.ToggleSwitch(ui.toys, aqCfg.toys)
        Controls.ToggleSwitch(ui.tools, aqCfg.tools)
        Controls.ToggleSwitch(ui.planters, aqCfg.planters)
        Controls.SetDropdown(ui.allowedplanters, aqCfg.allowedplanters)
        Controls.ToggleSwitch(ui.bearpriority, aqCfg.bearpriority)
        if Atlas.State.IsBeesmas then
          Controls.ToggleSwitch(ui.beebear, aqCfg.beebear)
          Controls.ToggleSwitch(ui.gummybear, aqCfg.gummybear)
          Controls.ToggleSwitch(ui.stickbug, aqCfg.stickbug)
        end
        Controls.ToggleSwitch(ui.blackbear, aqCfg.blackbear)
        Controls.ToggleSwitch(ui.motherbear, aqCfg.motherbear)
        Controls.ToggleSwitch(ui.pandabear, aqCfg.pandabear)
        Controls.ToggleSwitch(ui.sciencebear, aqCfg.sciencebear)
        Controls.ToggleSwitch(ui.dapperbear, aqCfg.dapperbear)
        Controls.ToggleSwitch(ui.onett, aqCfg.onett)
        Controls.ToggleSwitch(ui.spiritbear, aqCfg.spiritbear)
        Controls.ToggleSwitch(ui.blackbear2, aqCfg.blackbear2)
        Controls.ToggleSwitch(ui.brownbear, aqCfg.brownbear)
        Controls.ToggleSwitch(ui.buckobee, aqCfg.buckobee)
        Controls.ToggleSwitch(ui.rileybee, aqCfg.rileybee)
        Controls.ToggleSwitch(ui.honeybee, aqCfg.honeybee)
        Controls.ToggleSwitch(ui.polarbear, aqCfg.polarbear)
        Controls.ToggleSwitch(ui.feedbees, aqCfg.feedbees)
        Controls.ToggleSwitch(ui.levelbees, aqCfg.levelbees)
        Controls.ToggleSwitch(ui.treats, aqCfg.treats)
        Controls.ToggleSwitch(ui.rj, aqCfg.rj)
        Controls.SetDropdown(ui.rjbl, aqCfg.rjbl)
        Controls.ToggleSwitch(ui.enabled, savedQuestEnabled)
        Controls.SetDropdown(ui.claim, aqCfg.claim)
      end)
      Atlas.Config.autoquest.enabled = savedQuestEnabled
    end

    if elements and elements.planters then
      applySection("planters", function()
        local ui = elements.planters
        local plCfg = Atlas.Config.planters
        Controls.ToggleSwitch(ui.enabled, plCfg.enabled)
        Controls.SetDropdown(ui.method, plCfg.method)

        local manualUi = ui.manual
        Controls.ToggleSwitch(manualUi.farmfield, plCfg.manual.farmfield)
        for slot = 1, 3 do
          local slotCfg = plCfg.manual["planter" .. slot]
          Controls.ToggleSwitch(manualUi["harvest" .. slot], slotCfg.harvest)
          Controls.ToggleSwitch(manualUi["plant" .. slot], slotCfg.plant)
          Controls.ToggleSwitch(manualUi["ignoresmoking" .. slot], slotCfg.ignoresmoking)
          Controls.SetDropdown(manualUi["planter" .. slot], slotCfg.planter)
          for fIdx = 1, 4 do
            Controls.SetDropdown(manualUi["field" .. slot .. fIdx], slotCfg["field" .. fIdx])
          end
          Controls.ToggleSwitch(manualUi["harvestatpercentage" .. slot], slotCfg.harvestatpercentage)
          Controls.SetSlider(manualUi["harvestat" .. slot], slotCfg.harvestat)
          Controls.ToggleSwitch(manualUi["harvestaftertime" .. slot], slotCfg.harvestaftertime)
          Controls.SetSlider(manualUi["timetoharvest" .. slot], slotCfg.timetoharvest)
        end

        local nectarUi = ui.nectar
        local nectarCfg = plCfg.nectar
        Controls.ToggleSwitch(nectarUi.farmfield, nectarCfg.farmfield)
        Controls.ToggleSwitch(nectarUi.ignoresmoking, nectarCfg.ignoresmoking)
        Controls.ToggleSwitch(nectarUi.ignorefielddeg, nectarCfg.ignorefielddeg)
        Controls.SetDropdown(nectarUi.preset, nectarCfg.preset, true)
        Controls.SetDropdown(nectarUi.allowedplanters, nectarCfg.allowedplanters)
        Controls.SetDropdown(nectarUi.blacklistedfields, nectarCfg.blacklistedfields)
        Controls.ToggleSwitch(nectarUi.harvestatpercentage, nectarCfg.harvestatpercentage)
        Controls.SetSlider(nectarUi.harvestat, nectarCfg.harvestat)
        Controls.ToggleSwitch(nectarUi.harvestaftertime, nectarCfg.harvestaftertime)
        Controls.SetSlider(nectarUi.timetoharvest, nectarCfg.timetoharvest)
        for _, nectarName in ipairs(NECTAR_NAMES) do
          local key = string.lower(nectarName)
          Controls.ToggleSwitch(nectarUi["farm" .. nectarName], nectarCfg[key], true)
          Controls.SetSlider(nectarUi[nectarName .. "p"], nectarCfg[key .. "p"], true)
          Controls.SetSlider(nectarUi[nectarName .. "min"], nectarCfg[key .. "min"], true)
        end

        local cyclesUi = ui.cycles
        for cIdx = 1, 5 do
          local cycleCfg = plCfg.cycles["cycle" .. cIdx]
          Controls.ToggleSwitch(cyclesUi["harvestatpercentage" .. cIdx], cycleCfg.harvestatpercentage)
          Controls.SetSlider(cyclesUi["harvestat" .. cIdx], cycleCfg.harvestat)
          Controls.ToggleSwitch(cyclesUi["harvestaftertime" .. cIdx], cycleCfg.harvestaftertime)
          Controls.SetSlider(cyclesUi["timetoharvest" .. cIdx], cycleCfg.timetoharvest)
          Controls.ToggleSwitch(cyclesUi["ignoresmoking" .. cIdx], cycleCfg.ignoresmoking)
          for pIdx = 1, 3 do
            local pSlot = cycleCfg["planter" .. pIdx]
            Controls.SetDropdown(cyclesUi["planter" .. cIdx .. pIdx], pSlot.planter)
            Controls.SetDropdown(cyclesUi["field" .. cIdx .. pIdx], pSlot.field)
          end
        end

        local rewardsUi = ui.rewards
        local rewardsCfg = plCfg.rewards
        Controls.ToggleSwitch(rewardsUi.enabled, rewardsCfg.enabled)
        Controls.ToggleSwitch(rewardsUi.swirled, rewardsCfg.swirled)
        Controls.SetDropdown(rewardsUi.swirledp, rewardsCfg.swirledp)
        Controls.ToggleSwitch(rewardsUi.caustic, rewardsCfg.caustic)
        Controls.SetDropdown(rewardsUi.causticp, rewardsCfg.causticp)
      end)
    end

    if elements and elements.toys then
      local savedToysEnabled = Atlas.Config.toys.enabled
      applySection("toys", function()
        local ui = elements.toys
        local dispCfg = Atlas.Config.dispensers
        local mmCfg = Atlas.Config.memorymatch
        local boostCfg = Atlas.Config.boosters
        local beesmasCfg = Atlas.Config.beesmas
        local amuletCfg = Atlas.Config.amulet
        local miscCfg = Atlas.Config.misc
        local toysCfg = Atlas.Config.toys
        local hiveCfg = Atlas.Config.hive
        toysCfg.enabled = true

        if Atlas.State.IsBeesmas then
          Controls.ToggleSwitch(ui.beesmasfeast, beesmasCfg.beesmasfeast)
          Controls.ToggleSwitch(ui.candles, beesmasCfg.candles)
          Controls.ToggleSwitch(ui.gingerbreadhouse, beesmasCfg.gingerbreadhouse)
          Controls.ToggleSwitch(ui.onettlidart, beesmasCfg.onettlidart)
          Controls.ToggleSwitch(ui.samovar, beesmasCfg.samovar)
          Controls.ToggleSwitch(ui.stockings, beesmasCfg.stockings)
          Controls.ToggleSwitch(ui.snowmachine, beesmasCfg.snowmachine)
          Controls.ToggleSwitch(ui.gummybeacon, beesmasCfg.gummybeacon)
          Controls.ToggleSwitch(ui.gummybeacon2, beesmasCfg.gummybeacon2)
          Controls.SetDropdown(ui.gummybeacon3, beesmasCfg.gummybeacon3)
        end
        Controls.ToggleSwitch(ui.honeystorm, toysCfg.honeystorm)
        Controls.ToggleSwitch(ui.wealthclock, toysCfg.wealthclock)
        Controls.ToggleSwitch(ui.sproutsummoner, toysCfg.sproutsummoner)
        Controls.ToggleSwitch(ui.meteor, toysCfg.meteor)
        Controls.ToggleSwitch(ui.boosters, boostCfg.enabled)
        Controls.SetDropdown(ui.allowed, boostCfg.allowed)
        Controls.SetDropdown(ui.fieldsbl, boostCfg.fieldsbl)
        Controls.ToggleSwitch(ui.required, boostCfg.required)
        Controls.SetSlider(ui.min, boostCfg.min)
        Controls.SetSlider(ui.wanted, boostCfg.wanted)
        Controls.SetSlider(ui.dicetime, boostCfg.dicetime)
        Controls.ToggleSwitch(ui.blueberry, dispCfg.blueberry)
        Controls.ToggleSwitch(ui.honey, dispCfg.honey)
        Controls.ToggleSwitch(ui.strawberry, dispCfg.strawberry)
        Controls.ToggleSwitch(ui.treat, dispCfg.treat)
        Controls.ToggleSwitch(ui.coconut, dispCfg.coconut)
        Controls.ToggleSwitch(ui.antpass, dispCfg.antpass)
        Controls.ToggleSwitch(ui.robopass, dispCfg.robopass)
        Controls.ToggleSwitch(ui.royaljelly, dispCfg.royaljelly)
        Controls.ToggleSwitch(ui.glue, dispCfg.glue)
        Controls.SetDropdown(ui.blacklist, mmCfg.blacklist)
        Controls.ToggleSwitch(ui.basic, mmCfg.basic)
        Controls.ToggleSwitch(ui.mega, mmCfg.mega)
        Controls.ToggleSwitch(ui.night, mmCfg.night)
        Controls.ToggleSwitch(ui.extreme, mmCfg.extreme)
        if Atlas.State.IsBeesmas then
          Controls.ToggleSwitch(ui.wintermm, beesmasCfg.wintermm)
        end
        Controls.ToggleSwitch(ui.windshrine, toysCfg.windshrine)
        Controls.ToggleSwitch(ui.farmwinds, toysCfg.farmwinds)
        Controls.SetDropdown(ui.windsfieldsbl, toysCfg.windsfieldsbl)
        Controls.SetTextBox(ui.shrineitem, toysCfg.shrineitem)
        Controls.SetTextBox(ui.shrineamount, toysCfg.shrineamount)
        Controls.ToggleSwitch(ui.materials, toysCfg.materials)
        Controls.ToggleSwitch(ui.stacker, toysCfg.stacker)
        Controls.ToggleSwitch(ui.tickets, toysCfg.tickets)
        Controls.ToggleSwitch(ui.discard, toysCfg.discard)
        Controls.ToggleSwitch(ui.printer, toysCfg.printer)
        Controls.SetDropdown(ui.printereggs, toysCfg.printereggs)
        Controls.ToggleSwitch(ui.hiddenstickers, toysCfg.hiddenstickers, true)
        if Atlas.ConnectionManager and type(Atlas.ConnectionManager.hiddenstickers) == "function" then
          Atlas.ConnectionManager.hiddenstickers(toysCfg.hiddenstickers == true)
        end
        if Atlas.TaskManager and Atlas.TaskManager.Cancel then
          Atlas.TaskManager:Cancel("hiddenstickers", toysCfg.hiddenstickers == true, Atlas.TaskManager.task1, "cancelled", true)
        end
        if ui.nextitem then ui.nextitem.Text = "Next item: ?" end
        if ui.hiveslot then ui.hiveslot.Text = "Next hive slot: 0?" end
        if ui.prog then
          Controls.ToggleSwitch(ui.prog, toysCfg.prog)
        else
          local apOn = Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true
          if not apOn then
            toysCfg.prog = false
          end
          if Atlas.TaskManager and Atlas.TaskManager.tasks then
            Atlas.TaskManager.tasks.progression = apOn and true or nil
          end
        end
        Controls.ToggleSwitch(ui.bqbuy, miscCfg.bqbuy)
        Controls.SetSlider(ui.dapperslots, miscCfg.dapperslots)
        Controls.ToggleSwitch(ui.bqdel, miscCfg.bqdel)
        Controls.ToggleSwitch(ui.realpot, miscCfg.realpot)
        Controls.ToggleSwitch(ui.waxpredictor, miscCfg.waxpredictor)
        Controls.ToggleSwitch(ui.condenser, toysCfg.condenser)
        Controls.SetDropdown(ui.nectars, toysCfg.nectars)
        Controls.ToggleSwitch(ui.moonamulet, false)
        Controls.ToggleSwitch(ui.staramulet, false)
        Controls.ToggleSwitch(ui.rolldouble, amuletCfg.rolldouble)
        if ui.availablerolls then
          ui.availablerolls.Text = "Available Rolls: 0"
        end
        hiveCfg.bee = false
        Controls.ToggleSwitch(ui.giftedbasic, false)
        Controls.ToggleSwitch(ui.buyeggs, hiveCfg.buyeggs)
        if ui.buyall then Controls.ToggleSwitch(ui.buyall, hiveCfg.buyall) end
        Controls.SetSlider(ui.eggsamount, hiveCfg.eggsamount)
        Controls.ToggleSwitch(ui.buyrj, hiveCfg.buyrj)
        Controls.SetSlider(ui.rjamount, hiveCfg.rjamount)
        Controls.ToggleSwitch(ui.rj, false)
        Controls.ToggleSwitch(ui.rjstopgifted, hiveCfg.rjstopgifted)
        Controls.SetDropdown(ui.rjbeetypes, hiveCfg.rjbeetypes)
        Controls.SetDropdown(ui.rjrarity, hiveCfg.rjrarity)
        Controls.ToggleSwitch(ui.mutations, false)
        Controls.ToggleSwitch(ui.neonberry, hiveCfg.neonberry)
        Controls.SetDropdown(ui.feedtype, hiveCfg.feedtype)
        Controls.SetSlider(ui.feedamount, hiveCfg.feedamount)
        Controls.SetDropdown(ui.beetypes, hiveCfg.beetypes)
        if ui.buyall2 then Controls.ToggleSwitch(ui.buyall2, hiveCfg.buyall2) end
        Controls.ToggleSwitch(ui.lvlup, hiveCfg.lvlup)
        Controls.ToggleSwitch(ui.buytreats, hiveCfg.buytreats)
        Controls.SetSlider(ui.targetlvl, hiveCfg.targetlvl)
        Controls.ToggleSwitch(ui.enabled, savedToysEnabled)
        Controls.ToggleSwitch(ui.interrupt, toysCfg.interrupt)
        Controls.SetDropdown(ui.intwhitelist, toysCfg.intwhitelist)
      end)
      Atlas.Config.toys.enabled = savedToysEnabled
    end

    if elements and elements.rbc then
      applySection("rbc", function()
        local ui = elements.rbc
        local amuletCfg = Atlas.Config.amulet
        local rbcCfg = Atlas.Config.rbc
        if not rbcCfg.buydrives then
          rbcCfg.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
        end
        Controls.ToggleSwitch(ui.enabled, rbcCfg.enabled, true)
        Controls.SetDropdown(ui.preset, rbcCfg.preset)
        Controls.SetDropdown(ui.buydrives, rbcCfg.buydrives)
        Controls.ToggleSwitch(ui.materials, rbcCfg.materials)
        Controls.ToggleSwitch(ui.quitround, rbcCfg.quitround)
        Controls.ToggleSwitch(ui.disableround, rbcCfg.disableround)
        Controls.SetSlider(ui.minround, rbcCfg.minround)
        Controls.ToggleSwitch(ui.buypass, rbcCfg.buypass)
        Controls.SetSlider(ui.passcooldown, rbcCfg.passcooldown)
        Controls.ToggleSwitch(ui.precise, rbcCfg.precise)
        Controls.SetSlider(ui.precisemin, rbcCfg.precisemin)
        Controls.ToggleSwitch(ui.rerollbees, rbcCfg.rerollbees)
        Controls.SetSlider(ui.rerollbeesmax, rbcCfg.rerollbeesmax)
        Controls.ToggleSwitch(ui.goldcog, rbcCfg.goldcog)
        Controls.SetSlider(ui.goldcogmax, rbcCfg.goldcogmax)
        Controls.ToggleSwitch(ui.boosters, rbcCfg.boosters)
        Controls.ToggleSwitch(ui.boostersrbc, rbcCfg.boostersrbc)
        Controls.SetSlider(ui.boostersround, rbcCfg.boostersround)
        Controls.ToggleSwitch(ui.stacker, rbcCfg.stacker)
        Controls.ToggleSwitch(ui.stackerrbc, rbcCfg.stackerrbc)
        Controls.SetSlider(ui.stackerround, rbcCfg.stackerround)
        Controls.SetDropdown(ui.bestbluefield, rbcCfg.bestbluefield)
        Controls.SetDropdown(ui.bestredfield, rbcCfg.bestredfield)
        Controls.SetDropdown(ui.bestwhitefield, rbcCfg.bestwhitefield)
        Controls.SetDropdown(ui.goomethod, rbcCfg.goomethod)
        Controls.ToggleSwitch(ui.homepage, rbcCfg.homepage)
        Controls.SetSlider(ui.homepagemin, rbcCfg.homepagemin)
        Controls.ToggleSwitch(ui.highestcog, rbcCfg.highestcog)
        Controls.ToggleSwitch(ui.cogconvert, rbcCfg.cogconvert)
        Controls.SetSlider(ui.highestcogmax, rbcCfg.highestcogmax)
        Controls.ToggleSwitch(ui.rerollquests, rbcCfg.rerollquests)
        Controls.SetSlider(ui.rerollquestsmin, rbcCfg.rerollquestsmin)
        Controls.ToggleSwitch(ui.cogupgrades, rbcCfg.cogupgrades)
        Controls.ToggleSwitch(ui.rerollupgrades, rbcCfg.rerollupgrades)
        Controls.SetSlider(ui.rerollupgradesmax, rbcCfg.rerollupgradesmax)
        Controls.ToggleSwitch(ui.upgrades, rbcCfg.upgrades)
        Controls.ToggleSwitch(ui.mask, rbcCfg.mask)
        Controls.SetSlider(ui.maskmin, rbcCfg.maskmin)
        Controls.SetDropdown(ui.bluemask, rbcCfg.bluemask)
        Controls.SetDropdown(ui.redmask, rbcCfg.redmask)
        Controls.SetDropdown(ui.whitemask, rbcCfg.whitemask)
        Controls.ToggleSwitch(ui.tool, rbcCfg.tool)
        Controls.SetSlider(ui.toolmin, rbcCfg.toolmin)
        Controls.SetDropdown(ui.bluetool, rbcCfg.bluetool)
        Controls.SetDropdown(ui.redtool, rbcCfg.redtool)
        Controls.SetDropdown(ui.whitetool, rbcCfg.whitetool)
        Controls.ToggleSwitch(ui.amulet, amuletCfg.cog)
        Controls.ToggleSwitch(ui.amuletold, amuletCfg.cogold)
      end)
    end

    if elements and elements.webhook then
      applySection("webhook", function()
        local ui = elements.webhook
        local whCfg = Atlas.Config.webhook
        Atlas.State.Gates.inventory = Atlas.Webhooks.getinventory()
        Atlas.State.Gates.dashboard = nil
        Controls.SetSlider(ui.interval, whCfg.interval)
        Controls.ToggleSwitch(ui.enabled, whCfg.enabled)
        Controls.SetTextBox(ui.url, whCfg.url)
        Controls.ToggleSwitch(ui.balloon, whCfg.balloon)
        Controls.ToggleSwitch(ui.nectars, whCfg.nectars)
        Controls.ToggleSwitch(ui.planters, whCfg.planters)
        Controls.ToggleSwitch(ui.items, whCfg.items)
        Controls.ToggleSwitch(ui.console, whCfg.console)
        Controls.ToggleSwitch(ui.questdone, whCfg.questdone)
        Controls.ToggleSwitch(ui.stickers, whCfg.stickers)
        Controls.ToggleSwitch(ui.beequips, whCfg.beequips)
        Controls.ToggleSwitch(ui.drives, whCfg.drives)
        Controls.ToggleSwitch(ui.dappershop, whCfg.dappershop)
        Controls.ToggleSwitch(ui.disconnect, whCfg.disconnect)
        Controls.SetTextBox(ui.disconnectid, whCfg.disconnectid)
        Controls.ToggleSwitch(ui.graphenabled, whCfg.graph)
        Controls.SetTextBox(ui.graphurl, whCfg.graphurl)
        Controls.ToggleSwitch(ui.dashboard, whCfg.dashboard)
        Controls.SetTextBox(ui.key, whCfg.key)
      end)
    end

    if elements and elements.config then
      applySection("config", function()
        local ui = elements.config
        local varsCfg = Atlas.Config.vars
        if varsCfg.movement == "Tween" then
          varsCfg.cannon = false
          varsCfg.jumpshortcuts = false
        end
        if type(varsCfg.walkspeed) ~= "number" or varsCfg.walkspeed ~= varsCfg.walkspeed then
          varsCfg.walkspeed = 45
        elseif varsCfg.walkspeed > 200 then
          varsCfg.walkspeed = 200
        elseif varsCfg.walkspeed < 1 then
          varsCfg.walkspeed = 1
        end
        if type(varsCfg.walkspeed2) ~= "number" or varsCfg.walkspeed2 ~= varsCfg.walkspeed2 then
          varsCfg.walkspeed2 = 90
        elseif varsCfg.walkspeed2 > 200 then
          varsCfg.walkspeed2 = 200
        elseif varsCfg.walkspeed2 < 1 then
          varsCfg.walkspeed2 = 1
        end
        if type(varsCfg.tweenspeed) ~= "number" or varsCfg.tweenspeed ~= varsCfg.tweenspeed then
          varsCfg.tweenspeed = 6
        elseif varsCfg.tweenspeed > 12 and not _G.unlocktween then
          varsCfg.tweenspeed = 12
        elseif varsCfg.tweenspeed < 1 then
          varsCfg.tweenspeed = 1
        end
        Controls.ToggleSwitch(ui.cannon, varsCfg.cannon)
        Controls.ToggleSwitch(ui.jumpshortcuts, varsCfg.jumpshortcuts)
        if ui.outsidefield then Controls.ToggleSwitch(ui.outsidefield, varsCfg.outsidefield) end
        Controls.SetDropdown(ui.movement, varsCfg.movement)
        Controls.ToggleSwitch(ui.wsenabled, varsCfg.wsenabled)
        if ui.antiglide then Controls.ToggleSwitch(ui.antiglide, varsCfg.antiglide == true) end
        Controls.ToggleSwitch(ui.smartws, varsCfg.smartws)
        Controls.ToggleSwitch(ui.smartcombo, varsCfg.smartcombo)
        Controls.ToggleSwitch(ui.smartcoconut, varsCfg.smartcoconut)
        Controls.ToggleSwitch(ui.smartshower, varsCfg.smartshower)
        Controls.SetSlider(ui.walkspeed, varsCfg.walkspeed)
        Controls.SetSlider(ui.walkspeed2, varsCfg.walkspeed2)
        Controls.SetSlider(ui.tweenspeed, varsCfg.tweenspeed)

        Controls.RemoveAllDropdownItems(ui.config)
        local okList, cfgFiles = pcall(function()
          if type(isfolder) == "function" and not isfolder("atlas1") then
            return {}
          end
          if type(listfiles) == "function" then
            return listfiles("atlas1")
          end
          return {}
        end)
        if okList and type(cfgFiles) == "table" then
          local seenPresets = {}
          for _, rawEntry in ipairs(cfgFiles) do
            local norm = (tostring(rawEntry):gsub("\\", "/"))
            if not string.find(norm, "..", 1, true) then
              local fname = string.match(norm, "([^/]+)$") or norm
              if string.sub(fname, -5) == ".json" then
                local base = string.sub(fname, 1, -6)
                local safeBase = (Atlas.Utils and Atlas.Utils.SanitizeConfigName) and Atlas.Utils.SanitizeConfigName(base, false) or base
                if safeBase and not seenPresets[safeBase] then
                  seenPresets[safeBase] = true
                  Controls.AddDropdownItem(ui.config, ui.settingsfolder, safeBase)
                end
              end
            end
          end
        end
        Controls.SetDropdown(ui.config, Atlas.State.ConfigName)
        Controls.SetTextBox(ui.title, varsCfg.title)
        if (not varsCfg.title or varsCfg.title == "") and ui.title and type(ui.title.Callback) == "function" then
          ui.title.Callback("Atlas")
        end
        Controls.SetTextBox(ui.background, varsCfg.background)
        Controls.SetTextBox(ui.scale, varsCfg.scale)
        if not varsCfg.scale and ui.scale and type(ui.scale.Callback) == "function" then
          ui.scale.Callback(1)
        end
        local resolvedThemeName = "Honey Carbon"
        if ui.theme then
          local rawTheme = (type(varsCfg.theme) == "string" and varsCfg.theme ~= "") and varsCfg.theme or "Honey Carbon"
          resolvedThemeName = (Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.ResolvePreset) == "function")
            and Atlas.UI.Theme.ResolvePreset(rawTheme)
            or rawTheme
          varsCfg.theme = resolvedThemeName
          Controls.SetDropdown(ui.theme, resolvedThemeName, true)
          if Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.ApplyPreset) == "function" then
            pcall(Atlas.UI.Theme.ApplyPreset, resolvedThemeName)
          end
        end
        if ui.font then
          local rawFont = (type(varsCfg.font) == "string" and varsCfg.font ~= "") and varsCfg.font or "Heavy Sans"
          local resolvedFont = (Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.ResolveFontPack) == "function")
            and Atlas.UI.Theme.ResolveFontPack(rawFont)
            or rawFont
          varsCfg.font = resolvedFont
          Controls.SetDropdown(ui.font, resolvedFont, true)
          if Atlas.UI and Atlas.UI.Theme and type(Atlas.UI.Theme.ApplyFontPack) == "function" then
            pcall(Atlas.UI.Theme.ApplyFontPack, resolvedFont)
          end
        end
        if type(ui.color) == "function" then
          local cVal = false
          if type(varsCfg.color) == "table"
            and type(varsCfg.color[1]) == "number"
            and type(varsCfg.color[2]) == "number"
            and type(varsCfg.color[3]) == "number" then
            cVal = Color3.fromHSV(
              math.clamp(varsCfg.color[1], 0, 1),
              math.clamp(varsCfg.color[2], 0, 1),
              math.clamp(varsCfg.color[3], 0, 1)
            )
            ui.color(cVal)
          elseif resolvedThemeName == "Honey Carbon" then
            ui.color(false)
          end
        end
        local keyName = varsCfg.menukey or "RightControl"
        if ui.menukey and ui.menukey.SetKey then
          ui.menukey.SetKey(keyName)
        end
        if elements.home and elements.home.menukey_badge then
          pcall(function() elements.home.menukey_badge.Text = tostring(keyName) end)
        end
      end)
    end

    if elements and elements.debug then
      applySection("debug", function()
        local ui = elements.debug
        local afCfg = Atlas.Config.autofarm
        local miscCfg = Atlas.Config.misc
        local assistCfg = Atlas.Config.assist
        local antiCfg = Atlas.Config.antilag
        local detCfg = Atlas.Config.detected
        Controls.ToggleSwitch(ui.anonymous, miscCfg.anonymous)
        Controls.ToggleSwitch(ui.multiplefields, afCfg.multiplefields)
        Controls.ToggleSwitch(ui.mobiletoggle, miscCfg.mobiletoggle)
        Controls.ToggleSwitch(ui.console, miscCfg.console)
        Controls.ToggleSwitch(ui.autorejoin, miscCfg.autorejoin, true)
        Controls.ToggleSwitch(ui.tokens, antiCfg.tokens)
        Controls.ToggleSwitch(ui.honeytokens, antiCfg.honeytokens)
        Controls.ToggleSwitch(ui.particles, antiCfg.particles)
        Controls.SetDropdown(ui.particlesbl, antiCfg.particlesbl)
        Controls.ToggleSwitch(ui.dupedtokens, antiCfg.dupedtokens)
        Controls.ToggleSwitch(ui.blooms, antiCfg.blooms)
        Controls.ToggleSwitch(ui.marks, antiCfg.marks)
        Controls.ToggleSwitch(ui.bees, antiCfg.bees)
        Controls.ToggleSwitch(ui.flowers, antiCfg.flowers)
        Controls.ToggleSwitch(ui.balloons, antiCfg.balloons)
        Controls.ToggleSwitch(ui.decorations, antiCfg.decorations)
        Controls.ToggleSwitch(ui.textures, antiCfg.textures)
        Controls.ToggleSwitch(ui.rendering, antiCfg.norender)
        Controls.ToggleSwitch(ui.players, antiCfg.players)
        Controls.ToggleSwitch(ui.bssui, antiCfg.bssui)
        Controls.ToggleSwitch(ui.main, antiCfg.main)
        Controls.ToggleSwitch(ui.fastshower, detCfg.fastshower, true)
        Controls.ToggleSwitch(ui.fastcoconut, detCfg.fastcoconut, true)
        Controls.ToggleSwitch(ui.fastcombococonut, detCfg.fastcombococonut, true)
        Controls.ToggleSwitch(ui.tprare, detCfg.tprare, true)
        if not detCfg.tprare and Atlas.TaskManager and Atlas.TaskManager.tasks then
          Atlas.TaskManager.tasks.rare = nil
        end
        Controls.SetDropdown(ui.rares, detCfg.rares)
        Controls.ToggleSwitch(ui.enabled, assistCfg.enabled)
        Controls.ToggleSwitch(ui.combococonuts, assistCfg.combococonuts)
        Controls.ToggleSwitch(ui.showers, assistCfg.showers)
      end)
    end

    Atlas.State.SuppressConfigSave = nil
    Atlas.Utils.SaveConfig()
    if elements and elements.home and elements.home.stop_everything then
      Controls.ToggleSwitch(elements.home.stop_everything, not isRunning)
    end
    Atlas.State.IsRunning = isRunning
    if Atlas.Net and type(Atlas.Net.ToggleMain) == "function" then
      local wh = Atlas.Config and Atlas.Config.webhook
      local mf = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.follow
      local needMainWs = (wh and (wh.graph == true or wh.enabled == true))
        or (type(mf) == "string" and mf ~= "" and mf ~= "None")
      if needMainWs then
        pcall(Atlas.Net.ToggleMain, true)
      else
        pcall(Atlas.Net.ToggleMain, false)
      end
    end
    if Atlas.Features and Atlas.Features.SyncProgressionTabControls then
      pcall(Atlas.Features.SyncProgressionTabControls, false)
    end
    if isRunning and Atlas.Config.autoprog and Atlas.Config.autoprog.enabled and not Atlas.State.AutoProgApplying and Atlas.Features and Atlas.Features.AutoProg then
      Atlas.Features.AutoProg.Enable("apply")
    elseif Atlas.Features and Atlas.Features.RefreshProgressionUI then
      pcall(Atlas.Features.RefreshProgressionUI)
    end
    if Atlas.Features and Atlas.Features.AutoHop then
      if isRunning and Atlas.Config.autohop and Atlas.Config.autohop.enabled then
        pcall(Atlas.Features.AutoHop.Start)
      else
        pcall(Atlas.Features.AutoHop.Stop)
      end
    end
    if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
      pcall(Atlas.UI.Controls.RefreshAllOpenFolders)
    end
  end

  Atlas.ConfigApply(Atlas.UI.Elements, true)
  if Atlas.Telemetry and type(Atlas.Telemetry.Start) == "function" then
    pcall(Atlas.Telemetry.Start)
  end
  if Atlas.Features and Atlas.Features.TgRemote and type(Atlas.Features.TgRemote.Start) == "function" then
    pcall(Atlas.Features.TgRemote.Start)
  end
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
    if type(task) == "table" and type(task.delay) == "function" then
      task.delay(0.18, function()
        if Atlas.UI and Atlas.UI.MainFrame and Atlas.UI.MainFrame.Parent and Atlas.UI.Controls and Atlas.UI.Controls.RefreshAllOpenFolders then
          pcall(Atlas.UI.Controls.RefreshAllOpenFolders)
        end
      end)
    end
  end
  return "__ATLAS_STOP__"
end
